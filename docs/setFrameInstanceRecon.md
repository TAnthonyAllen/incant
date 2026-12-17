# setFrame: spec in, instance out (the look, and a design to rule on)

SEQ 896, topic forms, 2026-12-16. **RULED the same day (Tony): all five points as leaned; see section 9.** Read-only: nothing is built. Trunk at seal 615 (f27bf30e). Language: kant unless a line
says tok or C++. "Measured" means run today on that binary; "read" means read in the source only.

**In short.** The design holds up, and it removes the popup crash by construction. The whole change is smaller than it
sounds: most of setFrame stays. Three faults found on the way are cured by the ORDER, not by the link. The five points
Tony ruled are in the last section.

## 1. Who calls setFrame, and when

| caller (incant/utilities) | trigger |
|---|---|
| `placeForm` | a field holding a form (`form:=other`), from inside the host's own layout |
| `windowLay`, called by guiHost's `windowLayout` | a window opening; a resize ending; EVERY click that reaches a field; `windowRedraw`; asking for a form whose window is already open |
| `redrawForm` | `showForm` (the PDF); `redrawWindow`; a form's own listener |

- A click always lays the whole form out again, even when it changed nothing.
- A look change is a new request with another `look:=`. A data change is a write to the source, then `windowRedraw`.
- Fixtures call setFrame directly in 27 lines of incant/pop and unitTests.

## 2. What it writes on the copy

| kind | written by | what |
|---|---|---|
| geometry | setFrame, frameMembers, fitHeight, pourPlan | the top's x y width height; every member's x y width height; `noRooM`; `pourNeeds` |
| resolved style | mergeStyles, resolveLook, pourContrast | merged style attributes; placeholders re-pointed; contrast's `color` |
| picks | cardsPick, selectionPick, describePick | `isHiddeN`; the shown tab's `fill`; the selection's outline; the help text |
| stamps | setFrame, popupEachOn, pour | `laidLook`, `laidForm`, `heldIn`, `each`, the return address (`pourSource`, `pourEntry`, `pourMember` / `pourReadOnly`, `pourMake`) |
| repeats | fillDownAcross, pourRowBuild, placeForm | copied rows; derived rows; the held form's laid copy |

**Some of these re-point an attribute in place** (`*grup := *psMember` in pourResolve is one), so an instance must own its
attribute fields. It cannot simply share the spec's.

The order today: copy, frame, look, pourPlan, fitHeight, mergeStyles, cards, selection, describe, stamps, then frameMembers,
which sizes, places AND repeats the rows.

## 3. Who reads the copy

- **Drawing:** drawWalk and its parts, then the C++ floor (GroupDraw.twk). It reads each field's own attributes. drawText also climbs the parents for font, color, align, valign and italic.
- **Typesetting:** runs at draw, not at layout. It reads `laidLook`, `each`, and finds `{name}` inserts in the copy.
- **Clicks:** guiHost's hit test reads frames; clickField climbs the parents, crosses into a host by `heldIn`, and fires attributes that hold code.
- **Popups and editing:** `laidForm`, `each`, the return address; the editor finds its field in the new copy BY NAME.
- **Windows:** title, modal, the top's frame. **The PDF:** the top's width and height.

Nothing reads a path back to the spec, because there is none. Everything goes back by name.

## 4. copyDeep: callers, reach, and the popup loop

Six callers, all in utilities: a repeated row, the form itself, a merged style, a text run's style, and two small templates
(`tsRun`, `tsSpan`). The templates cannot loop. The others copy whatever is in any ATTRIBUTE'S OWN LIST, at any depth.

Measured, one show of each form (fields copied, by a debugger walk):

| form | the form itself | typesetting's span templates |
|---|---|---|
| firstLight | 37 | 342 (with descriptions' 37 for the held form) |
| colorList | 22 | 510 |
| tabForm | 57 | 60 |
| IBkant | 49 | 612 |

None loops, and no attribute in them had a list of its own. So copyDeep is not a cost in setFrame; it is a hazard.

**The link that closes the popup loop** (popupOffscreenStall; measured, all three crashing cases take the same path):

    tutorialTests > ... > tutorialTestPicker > popup > popForm > registries > ... > define > DefinE > MemberS > DefinE > ...

- **The loop is the grammar's own:** the rule DefinE holds MemberS, which holds DefinE. Nothing in the form loops.
- **The way in is the attribute `popup`.** With Utilities on the search list when the form is defined, `popup:=` lands on utilities' `popup` ACTION, whose list leads to the registries and the grammar. That is fixit popupAttrBindsAction.
- **Control, measured:** the same case with Utilities off that one search line runs to its end, exit 0.
- Why the first layout passes and the one after the click dies: inferred, not measured. The action's list is filled when it first runs.

CURED by stroke 1 (SEQ 899): popupOffscreenStall is retired. So the two fixits are one fault with two faces. The design below ends the crash. It does not cure the wrong binding: every
popup would still open the last form written.

## 5. Faults found on the way (measured)

1. **A click on one poured row outlines every row.** Four rows, a click on the third: all four outlined; with no click, none. The selection is put on the template BEFORE frameMembers repeats it. No fleet row pins it.
2. **height=fit does not see a height that comes from a style.** Four rows of 18: written on the row, the form takes 72; by `style:=`, it takes the cap, 792, and says the member names no height. The rows themselves come out 18 either way. Chati predicted this.
3. **A hidden field still takes a click.** A field with `isHiddeN` and a written width and height was selected by a click meant for the field drawn there.
4. **A form named like one of the engine's working fields hangs at its first click**, no message. `slForm` does it; the same form under another name is fine. Same family as the popup binding. Fixit formNamedLikeEngineField. (Corrected the same day: first written as "ends the run, exit 0", a probe's mistake.)
5. **An empty pour refuses and leaves the template row showing.** The playlist: 155 rows built, 116 of them past a 700-point form; emptied, 1 row.

1 and 2 are cured by the order in section 6b. 5 is cured by SEQ 905 (bought 2026-12-17, seal 620). 3 and 4 are not.

## 6. The design

### a. The instance -- BUILT, stroke 1 (SEQ 899, bought 2026-12-16, seal 617)
As built: `layInstance` in Commands.rtn. An instance of an instance keeps the first one's spec, so a repeated row's spec is the
template in the DEFINITION, not the laid template row. Attributes carry no spec. A listener list is not carried over.

One new C++ command, about the size of copyDeep, builds it: `layInstance(specField)`.
- A new field with the spec's tag, value and flags.
- Its attributes, each with a body of its OWN (passes re-point them), but an attribute's own list is **shared, never walked**.
- Its members, built the same way. **The walk follows members only.**
- One link, `spec`, holding the spec field. A poured row's link holds the template row, and `each` still holds the record.

The popup loop cannot be built: an attribute's list is never entered. A form inside itself is still refused by sfChain.
`spec` is a property, as `display` is, so nothing that walks attributes meets it.
setFrame calls it in place of copyDeep in two places (the form, a repeated row). copyDeep stays for styles.

### b. The order: resolve, measure, place -- BUILT, stroke 2 (SEQ 904, bought 2026-12-17, seal 619)
As built: `mergeStyles` is the resolve pass. For each field, top down: its styles, its look (`each` is found by climbing to the
nearest row), then the rows it asks for (`pourPlan`: a pour, or a counted `down=3`), then its members, the new rows among them.
Then the picks, `fitHeight` (a poured field measured from its real rows, its gaps and margin counted), the stamps, `frameMembers`.
Rows share their names, so a click also keeps WHICH field of that name it hit (`nthOf`), a count that stands until stroke 3's record:
if the data changes between the click and the next layout, the outline stays at that place, not with that record.

1. **Build** the instance, and take the frame and the look.
2. **Resolve**, top down. Build the poured rows first and stamp each with its record; then, for every field, its own attributes, its style, the look, contrast. Then the picks: cards, selection, describe.
3. **Measure**, bottom up: what rows need, then height=fit.
4. **Place**, top down: percents, shares, x and y, noRoom.

After step 2 nothing reads the spec. A style's 18 is on the row before anything is added up, and the selection meets real rows.
One exception: `down="*"` with NO pour repeats to fill the room, so its rows can only be counted in step 4.

### c. Lay out, or only paint

| what changed | needs |
|---|---|
| window size; any x y width height, margin, gap, direction, overlay | layout |
| number of poured rows; an entry opened or closed | layout (of that holder, see e) |
| the form held in a field; the card shown | layout of that field |
| a style or look that names any of the above | layout |
| a style or look that names none of them | resolve again, then paint |
| selection; a fill or text color; the help text; a value shown in a row already there | resolve those fields again, then paint |
| a click that changed nothing | nothing |

Text is paint because it never sets a height today. If a field ever takes its height from its text, text moves up.
"Resolve again" starts from the spec through the link. That is how an outline comes OFF: nothing has to remember what was there before.

### d. What a copy shares and what it owns
> **A copy or a result owns what will be written to it and shares the rest. What is shared is held, never walked.**

- **An instance** owns its geometry, its attributes and its member list. It shares the spec, the records, and anything an attribute holds.
- **A query result** owns its list and shares the records. Writing to a record through a result writes the source, which an edit needs.
- **A reader** owns its workspace and hands over a NEW record each row. One record reused would give a result holding the last row many times. delimitedData already does this.
- **copyDeep** owns everything, so it is only for small closed things: a style, a template.

### e. Laying out one holder again
`layHolder(field)`: keep its frame, parent, look, `laidForm` and `heldIn`; drop its members; build them again from the link;
resolve, measure, place inside the same frame; paint. If a field above it is height=fit, lay out the whole form instead.

**The next click finds the same row only if a row is known by its record.** Today a row is known by name, and that fails twice:
selection stores the field's name, which every row shares; and the return address stores the entry's name, and every record
of the playlist is named `record`. So selection and address should hold the RECORD; names stay for messages.

### f. Where view state lives
**With the view, not the instance:** an instance is thrown away at every layout. The window already keeps a request of its own
for as long as it is open; the state goes there, in one field, `viewState`, with an entry per holder. A PDF's request has none, so
everything is closed. Two trees on one source keep separate states, and closing the window drops them. Selection could
move there later; it is kept by form name today.

## 7. The tests, to be built once this is ruled

| test | today |
|---|---|
| firstLight's PDF, the same bytes | **The dates and the ID must be masked:** two runs of one binary differ in those and nothing else (measured) |
| Tree rows: 4 rows 72, 6 rows 108; height=20 gives 80 / 120; merge or `style:=` alike | 72 and 80 read right; by `style:=`, 792. Six rows not run |
| A selecting click repainted == a fresh layout with that selection | nothing to compare yet: every click is a fresh layout. Must include a poured row |
| The playlist: 155 rows, and zero | 155 right; zero shows the template row |

Add two: a click on row 3 outlines row 3 only; popupOffscreenStall reaches its end (DONE, stroke 1: popupStallT and popupStallWindowT in formsPop.sh).

## 8. Strokes, if ruled
1. The instance (6a), with the passes untouched. firstLight the same; the popup crash gone.
2. The order (6b). Cures faults 1 and 2.
3. Rows known by their record; then layHolder and viewState (6e, 6f).
4. Paint without layout (6c).

Each stands alone and can stop there.

## 9. RULED (Tony, 2026-12-16: "Setframe design ruled, all five your way")
1. **The instance as in 6a:** yes.
2. **An empty pour is zero rows, quietly.** A pour that holds no registry still refuses.
3. **A poured row is known by its record.** Selection and the return address hold the record; names stay for messages. This reverses the 2026-11-24 ruling that a return address holds names.
4. **viewState goes on the window's request.**
5. **A hidden field takes no click.** A gap filler: the hit test. Not built.

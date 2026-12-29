# Pour lines: how I would attack it (SEQ 943, assigned by Clod, 2026-12-26)

Clay's GO 1 of 2026-12-26 16:22, a read-only look. The design is ruled (Tony, 2026-12-26 16:18; `IncantForms/WorkingOn/parked`,
POUR LINES). No engine change, no branch, no build. "Read" means read in the source on trunk at seal 657; "measured" means
run today on that binary, in a scratch folder, with the trial's four files copied there.

## Summary

- **Three strokes is right, in the ruled order.** Nothing in the code fights the design. The sheet fills in one pass.
- **The month-old measure recon still reads true**, with one piece done since (the look) and one thing it missed: the text
  pre-pass cannot find the form's top before a display exists, so an insert is not found (measured). That is a small kant
  cure inside stroke 1.
- **The four trial files load today with no word said** except that `composePage` is not there (exit 4). `lineHeight=` and
  `literal` are accepted and do nothing. Every font loads, bold included. No name of ours collides.
- **The text reaches a field whole, except a line's leading spaces** (measured): kant drops them when it reads a line, and
  kant cannot build a text of spaces to put them back. So the piece that cuts the manuscript at its pour lines is a
  small C++ method; everything else is kant.
- **Three rulings needed**, at the foot. None blocks stroke 1's measure.

## 1. The measure

**The recon's pieces, today (read):**

| piece | then | today |
|---|---|---|
| A. measure without drawing | not built | **still not built.** `drawSpans` refuses a field with no display and writes nothing back (`GroupDraw.twk` 641-645, 915). Its line breaking asks Core Text with no drawing context (805), so a measure and a draw break the same lines by construction. |
| B. the text half of `drawText`, callable from layout | inside `drawText` | **still inside it** (`incant/utilities` 2204-2278); only the draw walk calls it. |
| C. the look | waited on popups stroke 0 | **done** (seal 540): the laid-out copy keeps its look. During a layout the shared look fields are this layout's own, so a measure inside layout resolves a run correctly (measured: `{term: field}` gave one run). |

**New, measured:** called before any display, `typeset` does not find `{name}` in the form ("no field of that name"). Its
climb to the top stops at the field that holds the display, and before a draw no field does. Cure: find the top by
`laidForm`, which `setFrame` already writes. Kant, a few lines, with a row.

**CORRECTED 2026-12-26, in stroke 1 (SEQ 944): that was my probe, not the engine.** Through `measureText`, the road the
stroke built, `{name}` is found before a display with no cure at all: the two stops written for it were taken out and
fixture measureT's MS-4 read the same (26 characters, no warning). The probe called `typeset` by hand from a driver
whose search list put the forms first; what differed there was not chased. Read the summary's second bullet with this.

**`lineHeight=`, its seat.** A style's `lineHeight=26` already arrives on the field as an attribute after `mergeStyles`
(measured: 26 on prose, 36 on the title). So: `drawText` climbs for it as it does for font, puts it in the request,
and `drawSpans` uses it in place of the font's own line height. No form in the tree names it, so no row moves.

**A line holding a taller run.** Today the line moves down by the difference (`GroupDraw.twk` 867). My lean, needs
ruling 1: with `lineHeight` written, baselines stay exactly that far apart and nothing moves; without it, today's
behaviour. The first line stays where it is today (inset plus the font's ascent). One blank line between paragraphs
is one `lineHeight`.

**The proof** is the recon's, unchanged: at three widths the measured height draws every character and one point less
cuts the last line; measured lines equal drawn lines; H7. Plus baseline distances read from the PDF for `lineHeight`.

## 2. literal

**Seat: the floor, with `typeset` skipped** (my lean, ruling 2). `drawText` sees `literal` on the field and hands the
text over unread; `drawSpans` cuts it at line ends only and draws each line as written. Indents, runs of spaces, braces
and tabs are then exact by construction, because nothing took them apart. The other seat, inside `typeset`, would have
to count every gap and rebuild it, and its grammar reads a tab as a space.

- **Indents and tabs:** kept as written. A tab goes to Core Text's own stops; where those are is to be measured when built. The trial's files hold no tab.
- **The cut:** a line wider than the frame is clipped at the frame (that clip exists) and warned by field and line.
- **The 48 paragraphs:** a literal field does not use the paragraph table, so the limit does not apply to it. Prose keeps it; the trial's longest prose member is 10.
- **`{{prose:}`:** un-doubled where pour lines are read, not in the floor (ruling 3).

**BUILT 2026-12-27, stroke 2 (SEQ 947, branch pour-literal), as leaned, and four things measured there:**
- **The word.** `literal` was free: no field, command or grammar word of that spelling in setup, the two grammars, utilities or the forms file (the engine's flag is spelled `isLiteraL` in kant, a different name). It is a plain attribute, read on the field itself; a style's `literal` arrives merged, as `lineHeight=` does. It is not climbed for: a sheet that says literal does not make its members literal.
- **Tabs.** A tab goes to Core Text's own stops, every 28 points from the text's left edge (read from the PDF: an H after one tab starts 28 points in). Nothing sets tab stops.
- **A line end at the very end** ends its line and starts none; two leave one blank last line. A blank line, inner or last, is a line in the measure and in the draw.
- **Without literal, typeset already keeps line ends and indents** (since the editing strokes), so the wiki's rehearsal example draws alike both ways. What literal adds is: braces are characters, runs of spaces inside a line stay, blank lines are counted as lines, nothing wraps, nothing is looked up, and the 48-paragraph limit is not used.

## 3. Pour lines

**Who reads and splits.** `composePage(reading)`, in kant: it reads the file, has it cut at its pour lines, finds each
named field through the search list, and hangs the list on the sheet. Refusals happen there, before any layout.

**The line number.** Measured: a small kant grammar counted the wiki's 94 lines exactly and told pour lines from
text (blank lines need their own rule or they are skipped; a line as one piece needs `maxLimit` above its default 100).
The cut itself goes to C++ for the indent's sake; it numbers each piece, so the refusal reads
`REFUSED opening.txt -- line 17 names example, and no form field of that name is found (composePage)`, exit 4.

**Where the members are made:** not by writing the sheet. In the resolve pass of each layout, on the laid-out instance,
where poured rows are made today (`pourPlan`): one fresh instance for each piece, its text set, appended. The sheet's
definition gains one holder and no members, so composing twice or resizing never doubles them.

**One pass: yes.** `width=100%` is still a percent until `frameMembers`, but that loop settles a member's width before it
reads its height (`incant/utilities` 1001-1031). The measure goes between the two: a pour member with no height written
takes the height its text needs. A written height is honoured. No second pass, no wishes.
The one case this does not cover is the sheet itself written `height=fit`: that sum runs before widths are known. A tall
sheet avoids it, as ruled.

**Overflow:** the first member whose foot passes the sheet is said by name and manuscript line (kant, in layout).

## 4. The four files as written (measured)

- Not kant today: `composePage` only. `lineHeight=` and `literal` are taken as plain attributes and ignored.
- Fonts: Palatino 30 bold, 22 bold, 18, 18 bold and Menlo 11 all load; bold on a font is read (`Stylish.twk` 167).
- Names: none of `paper prose example term reading bookTitle sectionHead` or the faces is defined by setup, utilities, the grammars or styles.
- `paper` has no `gap=`; the ruling adds one.
- Through `getFile` and a grammar: curly quotes, bullets, braces and inner runs of spaces arrive whole (the joined text equals the file but for leading spaces). Drawn from a field, the quotes and the bullet draw.
- `getFile` is once a field (a second call reads the text as a file name), so `composePage` reads through a field of its own.
- A title 40 points high drew no line of its 30-point face: heights must come from the measure, as designed.

## 5. The strokes

| stroke | what | C++ | kant | rows |
|---|---|---|---|---|
| 1 | the measure; `lineHeight=`; the top found before a display | about 40 lines in `drawSpans` | about 40 | about 10, a new fixture, formsPop |
| 2 | literal | about 30 | about 10 | about 8: indent, spaces, braces, the cut, tabs as read |
| 3 | pour lines: the cut, `composePage`, the members, the measure in layout, overflow said | about 40 (the cut) | about 120 | about 12: the demo, the wiki, a narrowed sheet, the two refusals, same name twice |

Stroke 1 folds the floor's two line loops into one that can also count without painting (a shape pass).

**What I would not do:** pages, flow, a sheet that grows, the help box and `height=fit` on any text field (the same
measure, a small stroke after), space above and below, hanging indents, tab stops, writing an edited member back to
the manuscript, re-reading the file when it changes.

**For `docs/languageGaps.md`:** kant cannot keep a text's leading spaces or build a text of spaces; "the text between
two marks, whole" would make the cut kant too.

## 6. The look before stroke 3: the four lines (SEQ 948, assigned by Clod, 2026-12-27)

Clay's GO 1 of 2026-12-27 15:50, read-only. Tony's four lines of 15:26: the manuscript names its paper; the paper says where
it goes (`into=`); typeset builds it and hands it over; print fires it and returns nothing. "Read" is the source on trunk at
seal 663; "measured" is a scratch run today. No branch, no build.

**Summary: they fit, and they make stroke 3 smaller in kant, not larger.** `composePage` is not wanted. One piece touches
code both roads share (print's seat), so it needs a word under the freeze.

**(1) The name `typeset`.** Read: it is an action in `incant/utilities` (line 1821), the pre-pass that takes a field's text
apart into paragraphs and runs. It has ONE caller in the whole tree, `drawText`; no fixture, form or driver calls it. No row
names it in a compared value (the 36 mentions in formsPop are labels and the fixture name typesetT). One action cannot do
both by what it is handed: both jobs are handed a field holding a text, and what tells them apart is the caller. **Lean: the
pre-pass takes a second name (`typesetRuns`), one call site and its header, and `typeset` becomes the action Tony writes.**

**(2) print handed a form.** Measured, both roads, top level and in an action: `print aForm:;` prints the form's NAME, and
`print "a" give() "b":;` where give returns a form prints `a aForm b`. A field with members and no value prints its tag,
which many prints rely on. So print cannot fire "any form": **it fires only what typeset handed over, known by a mark
typeset puts on it** (lean). `print lkForm;` then reads as today and no standing row moves.
- Where: `printWalk` (Instruct.rtn 1149), the one walk all three sinks share. An item carrying the mark is not appended; it is fired through `showForm`. About 15 lines of C++.
- `show` already does all of the firing: `showForm` (utilities 3638) lays out, decides window or PDF, writes the path, opens the viewer. So `show(typeset(manuscript));` needs nothing from print at all.
- Not new road only as it falls out: `printWalk` is run-time C++ that both roads' print statements reach. The new road cannot do it at build time, because what an item holds is known only when it runs.
- A form among other items (`print "a" typeset(m) "b";`). Lean: refused by name, exit 4: "a typeset form is printed on its own". Firing it and sending `a b` to stdout would be two answers from one statement.

**(3) The first pour line names the sheet.** Section 3 holds, and gets simpler. typeset takes a deep copy of the form the first
pour line names (`copyDeep` exists) and appends one deep copy per later pour line, its text set. The sheet's definition is
never written; the members are made once, when typeset runs, not at each layout; a resize lays out the same furnished copy,
so nothing doubles and the manuscript is not read again. What stays in layout is the measure: a member typeset made, with no
height written, takes the height its text needs, between the width and the height in `frameMembers` (read again: lines
997-1031 settle the width first). typeset marks the members it makes, so a heightless text field in any other form shares
room as today. Refusals are said by typeset, with the manuscript line, before any layout.
- A later pour line that names a form with members (`{rehearsal:}`) appends a deep copy of it, furnished. Lean: text after it, before the next pour line, is refused by line ("rehearsal is not a text field").
- The first pour line names a text field, or text comes before any pour line. Lean: refused by name and line ("a manuscript's first pour line names its sheet"). No default paper.

**(4) The manuscript: a text in hand or a `File=` field.** Measured:
- Through `getFile` on a `File=` field the text arrives whole: leading spaces, blank lines, braces.
- A text written in kant as one quoted piece keeps its leading spaces and blank lines (`"first\n    four in\n\n  two in"`).
- A text BUILT in kant from pieces keeps the spaces inside a piece, but a piece that is only spaces is no text: `string $"a\n" indent "b"$` with `indent = "    "` printed the word quoteBody where the indent was. So an indent has to ride in the same piece as its line. This is the known gap (kant has no text of spaces), not a new one.
- The cut at pour lines stays a small C++ method (section 3): reading a line through a grammar still drops its indent.

**(5) `into=` on a form.** Read: `showForm` decides. A form written `window` opens a window when `windows` is on and
`INCANT_NOVIEW` is not set; otherwise it is drawn to a PDF at the form's own `path=`, else `IncantForms/PDF/output.pdf`.
- A named PDF costs nothing new: `path="article.pdf"` does it today (43 files in the tree write `path=`). `into="article.pdf"` is three lines in `showForm`: read `into` where `path` is read. The word `into` is free.
- `windows = 0;` sends every form to its PDF, as today; with `into` written, to that file.
- "into names a window": nothing spells that today; the word `window` on the form does. Lean: `window` stays that word, and `into=` names a file only. A form saying both opens its window when windows are on, and `into` is where its PDF goes when they are off.

**Stroke 3 again.** Two strokes, each its own buy:

| stroke | what | C++ | kant | rows |
|---|---|---|---|---|
| 3a | `typeset(manuscript)`: the cut, the sheet from the first pour line, the members, the refusals by line; the measure in layout; overflow said; the pre-pass renamed. The driver is `show(typeset(manuscript));` | about 40 (the cut) | about 110 | about 12 |
| 3b | print fires what typeset made; `into=` | about 15 (`printWalk`) | about 5 | about 5 |

Against section 5's estimate: no `composePage`, no holder on the sheet, no members made in the resolve pass. 3a alone passes
the exam (the wiki page) with a one-statement driver; 3b makes that statement `print typeset(manuscript);`.

**Rulings needed, each to answer yes or no (my lean is yes to all):**
1. The pre-pass is renamed and `typeset` becomes the manuscript's action.
2. print fires only a form that typeset handed over; any other form printed still prints its name.
3. That seat is `printWalk`, which the old road's print reaches too. It is a new feature in shared code, not a cure on the old road.
4. A typeset form among other print items is refused by name.
5. A manuscript whose first pour line is not a form, or that has text before any pour line, is refused by line. No default paper.
6. Text after a pour line that names a form with members is refused by line.
7. `into=` names a file and is read where `path=` is; `path=` stays; `window` stays the word for a window.
8. Stroke 3 is cut in two: 3a with `show(typeset(m))`, then 3b for print and `into=`.

## 7. Stroke 3a as built (SEQ 951, assigned by Clod, 2026-12-28; branch `pour-typeset`)

Clay's GO 1 of 2026-12-28 15:25. Measured on the branch's binary.

**What does what.**
- `pourCut(manuscript)` (C++, `Commands.rtn`): reads the text, or the file a `File=` attribute names (the manuscript field is
  never written, so it is cut twice alike); cuts at each line that is only `{name:}`; finds each name in the current registry
  and then the search list, skipping `sTYLEs`; drops blank lines next to a pour line and keeps inner ones; un-doubles a line
  that is only `{{name:}` when the field found says `literal` (its own word or its style's). It hands back one piece a pour
  line: name, line, the field found, the words, the words' first line.
- `typeset(manuscript)` (kant, `incant/utilities`): deep-copies the form the first pour line names, appends a deep copy for
  each later one with its text set, marks each with `pourLine` (its manuscript line), says every refusal, hands the sheet back.
- `frameMembers`: a member carrying `pourLine` that says `text` and has no height takes `measureText`'s answer at the width
  just settled. One pass, as section 3 expected. The first such member past the foot of its sheet is said, a warning.
- `show` (`incant/setup`): two small things section 6 did not see. A driver that has not loaded `unitTests` gets a deferred
  show, and the deferred half looked the form up again by name in `FORMs`, so it drew the bare definition, not the furnished
  copy: it now draws the form it was handed. And handed the nothing a refused call returns, it said a second refusal about a
  field called TOKEn: it now says nothing.

**What "a form" and "a text field" mean here:** a text field is one that says `text`. The first pour line must name a field
that does not; text after a pour line must go into one that does. So text straight after `{paper:}` is refused like text
after `{rehearsal:}`.

**The size, against the estimate (about 40 C++, 110 kant, 12 rows):** C++ 73 lines of code, kant about 105, rows 21. The C++
is past the estimate by more than half. What the estimate left out: reading the file here (so the manuscript field stays as
it is and twice works), the lookup that skips styles, and the un-doubling, which has to know the field found. It is whole.

**Section 6 was wrong in one place:** "no row names it in a compared value". Three formsPop rows count the witness line
`NEWROADCALL typeset`, and three fixtures hand the action `typeset` to the jitter by name (montyJitStartT, montyJitT,
kgSwapT). All were re-aimed to `typesetRuns`; their values are the same.

**The exam** (`IncantForms/WorkingOn/readOpening`, `readingFields`, `opening.txt`, `demo.txt`): the wiki page is sixteen
members, 2,876 points high at 650 wide with `gap=12`; on the trial's 720-point paper the first member past the foot is the
prose from manuscript line 28. The paper in the copy is 2,900 high for the look.

## 8. The alongside pour as built (SEQ 954, assigned by Clod, 2026-12-29; branch `alongside-pour`)

Clay's GO 1 of 2026-12-29 15:23. Tony's ruling of 10:03: receives and continues are how a form pours text onward.

**Part one, the sizing, run.** Clay's reading held on trunk's binary: a band laid across gives its side text the width left over; the floor
stopped it at 43 of 145 characters and warned at the draw; typeset refused the text after the band ("line 21 is text after the pour line for
illustratedRehearsal which is not a text field"). The three pieces, as estimated before the build and as they came out:

| piece | estimated | as built |
|---|---|---|
| C++, the measure given a height answers where it stops | 10 lines | about 12 (`high`, `stopPara`, `stopAt`, `remains`) |
| C++, a measure and a draw that start part-way | 15 lines | about 18 (`fromPara`, `fromAt`; the valign count starts there too) |
| C++, the head is not warned | 2 to 5 lines | 2 (`hushed`) |
| kant, typeset | 25 lines | about 75 (typesetOnward, pourFind, the arm in typesetPiece) |
| kant, layout | 35 lines | about 60 (pourHeads; one line in frameMembers) |
| kant, draw and measure | 30 lines | about 50 (drawText; measureHigh) |

The C++ is inside the order's limit (about 35 lines of code and a paragraph of comment, one function, `drawSpans`). **The kant came out about
twice my estimate.** Most of the difference is marks: an attribute written from an action is three statements (new, =, :%), and there are
eleven of them. Points a to c settled as leaned: (a) receives:= reaches the copy's field by name; (b) a chain back to itself is refused;
(c) a field continues names outside the band is copied onto the sheet after the band.

**How it works.**
- **typeset** (`typesetOnward`, incant/utilities). A form that says `receives:=aField` takes the text after its pour line into that field of
  its copy, found by name at any depth. With `continues:=another`, a copy of that field follows it on the sheet. Both hold the text whole;
  nothing is cut. Marks: `pours` on the form's copy, `pourHead` on the receiving field, `pourTail` on the copy that goes on, `pourOnward` on
  the sheet. With no continues the field just takes the text, and what does not fit is cut and warned as before.
- **layout** (`pourHeads`, called first by `frameMembers` for a sheet marked `pourOnward`). For each pouring member it works out the member's
  size as frameMembers will, lays out a scratch copy at that size to learn the receiving field's frame, measures the text in that frame
  (`measureText` with `measureHigh`), and the field keeps its spans and where it stopped. The next member marked `pourTail` is linked to it
  (`pouredFrom`); with nothing left it is hidden: no room, no gap, nothing drawn. All of it is on the laid-out copy, so every layout decides
  the break afresh. **This is what the specimen did not do: its break was fixed in typeset.**
- **draw** (`drawText`). The receiving field is drawn as any text is, not warned for what does not fit, and keeps its spans and its stop
  again. The field that goes on parses nothing: it is handed those spans and the place to start, and resolves its own font, colour and line
  height. A plain span has no font of its own, so it takes the field's; a styled run carries its own.
- **the floor** (`drawSpans`). A place in the text is a paragraph of the span list and a character in that paragraph's finished string
  (marks gone, inserts filled in). The string is the same whatever the font, so one field's stop is the next one's start.

**Refused by name.** In typeset, by manuscript line, nothing handed back: a receives naming no field in the form; one that does not say
text; a continues that names no text field; a continues that names the receiving field. In layout: a pouring member whose width or height
is its neighbours' to settle (across with no height on a sheet that stacks down), and then the member that would go on is hidden, so the
text is not said twice.

**Not in it, and seen.**
- **A literal text does not pour onward.** The floor's stop is not answered for literal lines; a literal receiving field is cut and warned
  as before and the field that would go on is hidden. Not asked for; said here.
- **A continuation that is itself a form (columns, changing layouts).** What stands in the way, in the order I would meet it: (1) a field
  would be both the one that goes on and the one that receives, so it must pass the first field's spans along and keep its own stop; small.
  (2) `pourHeads` pairs a pouring member with the next member of the same sheet; a chain needs each link's frame before the next is
  measured, which is a loop over the chain with a scratch layout per link; medium. (3) The real one: how many copies a chain needs is known
  only in layout, when the frames are known, and typeset builds the member list before layout. Layout adds no member today, and the ruling
  of 2026-11-23 says typesetting adds only pages. Columns of a fixed count do not meet this; "the same layout again until the text ends"
  does. (4) Refusing a chain that comes back to itself becomes a walk of the chain, not one comparison.
- **PDF pages**: not in it.
- **Bold that takes the font of the field it lands in: built since, section 9.** As sized then: A style word `bold`, as `italic=` is: in kant a `bold` slot on
  `tsSpan` filled from the open runs' styles where italic is (about 10 lines); in the floor the same call that makes the italic face, with
  the bold trait, for the field and for a span (about 12 lines). `term` would then be `bold` in place of `font:=termFace`, and in a 14-point
  field it would stand at 14. Seen on the exam page: the bold run in the continuation is Palatino 18 in a Helvetica 14 line, as its style says.
- **Met, not chased:** at a file's top level `x := setFrame(request);` on a typeset sheet ended the run at exit 139 with nothing said; the
  same two statements inside an action run. The fleet's fixtures all call setFrame from an action.

**Rows.** `incant/pop/alongsideT`, twenty formsPop rows (840 -> 860 green): a break in plain words, in a styled run, between two
paragraphs; an insert before the break; all of it fits; a narrower and a wider sheet; one furnished sheet in two frames; two wrappers on
one sheet; twice typeset; no continues; each refusal. "Every word drawn once" is checked in the script from the drawn lines.

**The exam.** `IncantForms/WorkingOn/wikiBand/readWiki`: Chati's trial files as she wrote them, on stock utilities, no patch; the page goes
to `IncantForms/PDF/output.pdf`. The side text stops at character 88 of 308, after "down", inside the bold run; the continuation draws the other 220.

**H7** is beside the rows in `genLadder/formsPop.sh`: ten changes, each alone, each red where it should be.

## 9. Bold is a style word, as built (SEQ 955, assigned by Clod, 2026-12-29; branch `bold-word`)

Clay's GO 1 of 2026-12-29 16:17; Tony's ruling of 16:06. `bold` on a field or in a style draws the text in the bold face of whatever font
and size it stands in; `bold=off` turns it off, a bold font's too. Seat for seat as italic:

- **a field** (`drawText`, boldInherits): the nearest field naming bold decides; it goes to the floor as `textReq.bold`.
- **a run** (`typesetRuns`): the open runs' styles, outermost first, fill `tsSpan.bold`.
- **the floor** (`drawSpans`, boldTrait): the face by trait, after italic, so the two together are the bold italic face. Said on: the trait
  goes on. Said off: it comes off. Unsaid: the font stands as it is, which is how `bold` on a font entry is left alone. A family with no bold
  face is warned by name and drawn as it is. About 22 lines of C++.

The measure and the draw go through the same loop with the same faces, so they cannot disagree; the rows check it anyway. A run's face is
not in the trace, so the run rows read where one sentence stops in a side field that goes on (section 8): plain 59, bold 52, italic 65.

`term bold;` takes the place of `term font:=termFace;` in the exam (`IncantForms/WorkingOn/wikiBand/fields`). The exam's page is
`IncantForms/PDF/whatIsIncant.pdf`, a name no fleet script writes (gitignored).

**One seat left out, for a ruling:** `italic virtual;` stands in FORMs' list of form attributes (`Topics/forms`); `bold virtual;` does not.
Bold works without it. With it, two standing rows move by one each, both counts of that list: formsPop's drawFieldsT DF-1 (FORMs holds
76 entries, then 77) and pop's reference count line (attributes with no fact 1, then 2: the reference form has no fact for bold). The
order says a standing row that moves stops the stroke, so the line is out and the question is in the report.

**One thing the seat-for-seat build carries over from italic:** a field that says bold over a run whose style holds its own font makes that
run bold too (the field's word reaches every span that does not say otherwise). Italic does the same.

## Rulings needed

1. With `lineHeight` written, a taller run does not move its line. (Lean: yes.)
2. literal's seat is the floor, reading line ends only; this bends "the floor parses nothing". (Lean: yes.)
3. `{{prose:}` is un-doubled only where a manuscript is read; a literal field written in a form draws as written. (Lean: yes.)

Also for a word, not a ruling: overflow is said as a warning, exit 0, as a cut text is today.

# ibFields, Paige's first lesson: the read-only sizing

SEQ 819 (assigned by Clod), 2026-12-01. Read-only: nothing built, no branch. The order is Clay's GO 1 of 2026-12-01
11:34 (the ibFields dispatch, items A, B, C and E; item D waits in `IncantForms/WorkingOn/parked`).
Every measurement is **kant**, today's binary, run from scratch files with `INCANT_NOVIEW` set (no window).
A sizing, not a campaign: where a measurement would be long it is named and not run.

## The short answer

Nothing in place takes typed input. A window hears one event, the mouse button coming up; no key reaches kant.
So wants 2 and 4 as written (she changes the text; she enters a name) are the editing build, which is not started.
A lesson with clicks only can be built from pieces that exist, in about two strokes of kant.
One thing must be ruled before either version: **a wrong definition is mostly not refused today**, so
"the refusal beside her input" has nothing to show (item C3).

## RULED (Tony, 2026-12-01 15:59, on this sizing; recorded from Clay's GO 1 of that minute)

1. No clicks-only lesson. The ibFields lesson waits for editing; the effort goes to editing.
2. All eight mistakes in C3 are to refuse by name. Not built: a read-only census of what refusing each would move
   comes first (parked in `IncantForms/WorkingOn/parked`, after full monty step 4).
3. The name left off a define abandons the program: a real defect. Filed as fixit `defineNoNameAbandons` (Clod's
   lane); it is cured before any box Paige can type in exists.
4. A refusal's text goes to the wARNINGs registry as well as stderr (registries item 5, ruled, not built), so a form
   can show it; built with the editing work.
5. Practice is made by the lesson's own incantation and is the current registry only while her definition runs.

So the proposed first stroke at the foot of this file is not taken. The editing recon is `docs/formEditRecon.md`.

## A. What ibFields is today

`IncantForms/Windows/IBkant`, one of three page forms: a heading ("Fields") and one body field that pours the
passage `IBkantText.fields` from `IncantForms/IBkant/text`. It is text only. Of wants 1-4 it does none.
What is around it and works: the contents column swaps the page by a click (`showFields` writes `ibPage`, the
listener `ibHears` calls `show(IBkant)`); `Start(); show(IBkant);` draws (seal 568).

## B. Wants 1-4, sized

| want | today | size |
|---|---|---|
| 1. show the registry (Practice); one line on how a name is looked up | not there; plain text and one live read. `greeting.registrY` reads `Practice` (measured) | small |
| 2. a definition box holding the example; she changes the text in the quotes | showing the text: small. Changing it by typing: **not built** | waits on editing |
| 3. Run definition; show what happened | running a definition held in a field from an action: **works** (C4). Showing success: small. Showing a refusal: **nothing to show today** (C3) | half small, half needs a ruling |
| 4. look a field up by a name she enters | the lookup: works, `Practice[nameField]` finds and misses by a name held as text (measured). Entering the name: **not built** | waits on editing |

**Which wait on the editing recon (parked, on HOLD):** 2 and 4, for the typing. 1 does not. 3 does not wait on
editing; its refusal half waits on a ruling about refusals.

**Typed input, measured by reading `guiHost.mm`:** the view implements `mouseUp` and nothing else; no key event,
no text view. The old GUI's `keyUp` is in `GUI/Layout.twk`, which is not in the build. This is the user-edits
build (Topics/forms, USER EDITS, ruled 2026-11-23, not scheduled) plus Tony's direction of this morning.

**The smallest lesson with clicks only** (pieces all built: popups, `popupOk` writing the picked text into a
field, a click's action, a redraw in place):
- The definition box shows the example. She clicks the quoted text and picks one of a few prepared greetings
  from a popup. The box shows the define with her pick in it.
- She clicks Run definition. A result line says `greeting` was defined in Practice and shows its text.
- Lookup: a list of names she can click (`greeting`, `farewell`, and one that is not defined). The answer shows
  the name, the registry and the text, read from the live field, or says no field has that name.
- Second try: she picks the `farewell` example in the definition box, runs it, and finds it in the list.

**What it loses:** she never types, so she never writes her own text or her own name; and she cannot make a
mistake, so the refuse, correct and try again loop is gone.

## C. Chati's kant, measured

**C1. The example define is good as laid out.** Under `registry(Practice);` it defines `greeting` in Practice;
`greeting` and `Practice.greeting` both read `Hello, Paige`.

**C2. The lookup order.** Measured: the current registry is looked in first, then the search list.
With `greeting` defined in both Practice and Other: current Practice reads Practice's, current Other reads
Other's; with Other on the search list and Practice current, Practice's still wins; with an empty third
registry current and Other searched, Other's is found. Not measured: two searched registries holding the same
name (the "in order" half), and the lesson's "registries first, base registries last".
One thing Paige will meet: a name defined nowhere is not refused at the top level, it prints its own name.

**C3. What a wrong definition does** (each run from an action, the text held in a field):

| the mistake | printed | what is left |
|---|---|---|
| the closing quote deleted | nothing | `greeting` reads `"Hello,` |
| a quote inside the text (`"Hello, "dear" Paige"`) | nothing | `greeting` reads `Hello,` |
| the text emptied (`""`) | nothing | `greeting` reads `quoteBody` (kant has no empty string) |
| the `;` after the value left off | nothing | defined, as if it were there |
| the `=` left off | nothing | `greeting` reads `quoteBody` |
| the closing `;` line left off | nothing | defined |
| `define` misspelled | nothing | `greeting` unchanged |
| the name left off (`= "Hello";`) | ABANDONED | **the calling program stops there**: every later line of the file that ran the definition is never read, exit 0 |

So of eight mistakes none prints a refusal she could correct. Seven leave a field that looks defined; the
eighth ends the program that holds the form. In every case a good definition run afterwards works (where the
program was still running).

**C4. Can a refusal be caught and drawn in a form?** Not today.
- Running the definition from an action works: `pushInputField(text); StatemenT(); popInputField();`
  defines the field in the current registry, and a second, renamed text defines a second field.
- The rule's answer does not tell good from bad: `if StatemenT();` read 1 for every row above that came back.
- Refusals are printed to stderr only. No field holds the last refusal's text (searched: the `.rtn` and `.twk`
  sources, setup, utilities, kantGrammar). `refusalSaid` and `bodyRefused` are flags for action bodies, not text.
- Not measured: the same three lines run from a click in an open window.

## D. Not today

One line, as ordered, not measured as a lesson: Paige would run `Start();` and `show(IBkant);`, then click
Fields. Whether the lesson opens at Fields and who makes Practice belong to the build.

## E. The walk-through, as an outline (names are proposals)

One run of the definition:
1. She clicks Run definition. The click's action (`ibRunDefinition`) gets the field that was hit.
2. It makes Practice the current registry, then reads the definition box's text (`ibDefinitionBox`) as kant:
   the three lines of C4.
3. kant's own `define` rule makes `greeting` in Practice. Nothing in the form made it.
4. The action writes the result line (`ibDefinitionResult`): the name, `greeting.registrY`, the text.
5. Writing a field the page listens to redraws the window in place, as `ibPage` does today.

One lookup:
1. She clicks a name in the list (clicks only) or enters it (after editing). It lands in `ibLookupName`.
2. `ibLookUp` asks `Practice[ibLookupName]`: found or not.
3. Found: the answer field shows the tag, the registry and the text of the live field. Not found: it says so.

The later lesson (how a kant form answers its user) is this outline with the real names and the real lines.

## Close

**The size.** Clicks only: two strokes, kant only as far as measured (stroke 1 the box, the run and the result;
stroke 2 the lookup and the second try). The lesson as written: the editing build first (large, C++, its recon
parked), and a way to show a refusal (medium, and it needs rulings).

**What Tony must rule before a build:**
1. Does lesson one go out with clicks only, or wait for editing?
2. Which of the mistakes in C3 should kant refuse? Today none does, so there is no refusal to show.
3. A definition with no name stops the program that ran it; cure that before any box she can type in?
4. Where does a refusal's text go so a form can show it? Today only stderr has it.
5. Is Practice made by the lesson's file, and is it the current registry only while her definition runs?

**Proposed first stroke.** The clicks-only definition half on a branch: ibFields gains the registry line, the
definition box with a popup of prepared greetings, Run definition and the result line; a fixture with mock
clicks reads the result line and reads `greeting` in Practice. It teaches define and find without waiting on
anything, and the typing drops into the same boxes when editing is built.

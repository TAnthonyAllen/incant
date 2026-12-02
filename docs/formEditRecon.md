# Editing in a form: Apple's text view under kant. A read-only recon

SEQ 820 (assigned by Clod), 2026-12-01. Read-only: nothing built, no branch. The order is Clay's GO 1 of 2026-12-01
15:59 (the editing dispatch, items 1-4, with the wARNINGs item added to 3f).
Tony's direction (2026-12-01): editing borrows Apple's text view, as the old GUI did.
What is below was read from the source, not run, unless a line says measured. A recon, not a campaign.

## The short answer

The old GUI never edited: it drew every text field with an Apple text view and never took text back, so there is
no edit code to copy. Today's window can take a text view as a child of its one view with little trouble.
The work is the seam: when an edit starts and ends, and where the text goes. A first stroke that edits one plain
field and puts the text back is one session, mostly in `guiHost.mm`, which tok never reads.

## RULED (Tony, 2026-12-01 16:14, "yes on your leanings", on this recon; recorded from Clay's note in parked). Not built

1. The mark is `editable`, read in clickField.
2. A box of several lines: a click outside it or on a button ends the edit; Return adds a line. A one-line box:
   Return ends it.
3. Escape cancels; a closing window cancels.
4. The text is written into the definition by name and kept for the run only.
5. Insert-bearing (typeset, poured) and read-only fields refuse to edit for now, by name.
6. An emptied box writes an empty value; the field still exists.
7. Refusal text goes in a registry of its own, not wARNINGs (switches and refusal text are two jobs). This
   supersedes ruling 4 of 15:59 where it named wARNINGs.

DIRECTION (Tony, 16:14, standing for the editing build): the text view is never handed a whole long text to scroll
itself. kant pours only the slice that fits the field's frame; scrolling is kant moving the slice, and the cursor
commands ride on this. To settle when long text is taken on: an edit to a slice maps back into the source at the
slice's place; text that grows or shrinks re-pours the slice after the edit; kant's fit and the text view's own line
breaking must agree. The first stroke (one plain field, short text) is not touched by this. So 3e's "the text view
can scroll inside the frame" below is not the direction.

## BUILT: stroke 1 (SEQ 821, 2026-12-02; bought and merged, seal 570)

One plain field, typed into and written back by name: `guiHost.mm` (EDITING), utilities' `editOpen` and `editDone`,
fixture `incant/pop/windowEditT` (13 rows in formsPop). Seen by Tony in a real window, 2026-12-02 09:14: all eleven
steps of tester's list worked.

- **Five choices made in the build stand** (Clay agreed, Tony did not object, 2026-12-02): a click outside ends a
  one-line box too, and writes; opening a second editor ends the first, and writes; only the field that was hit is
  checked for `editable`; the insert test is "the text holds a `{`", made in the window code; every poured cell is
  refused, writable or not.
- **For the long-text / typeset-source stroke, not a fixit:** a typed `{` makes the box refuse its next edit, since
  its text then holds an insert, and kant draws it as one. A definition box will hold `code={ ... }`.
- **Filed (Clod's lane):** `editKeysDead` (Cmd-A does nothing in an open box) and `editLineBreakNotDrawn` (a typed
  line break is written; the text floor draws one paragraph).

## BUILT: stroke 2 (SEQ 823, 2026-12-02; bought and merged, seal 571)

The look, the edit keys, the line break. Tony's watched run, 2026-12-02 10:19-10:23: all nine steps of tester's list
good (step 8 passed on a second try; the first miss was the wrong box).

**RULED (Tony, 2026-12-02 10:10, "yes", on SEQ 823):** a SINGLE line end in a field's text is a LINE BREAK, everywhere,
written text and edited text alike; two or more end the paragraph as before. This reverses typesetting T1, where a
single line end was a space. Seen at once in one place: the descriptions file's help box (firstLight) now breaks at
each of its text's line ends.

- **The line break.** One line end in a field's text is a line break, in every form (it was a space); two or more end
  the paragraph. kant's typeset marks the span (`space = 2`), the text floor ends the line there.
- **The edit keys.** A Cmd key comes to the window's Layout, which does it on the open box (Cmd-A, C, X, V, Z,
  Shift-Cmd-Z; plain text). With no box open a key does nothing. This is the road a keyboard action in a form will
  take. Measured against a small Edit menu, whose action reaches no editor in an unshown window.
- **The look.** The open box is kept inside the field's border and shows its text where the floor draws it; the
  rows read a field open against shut, pixel for pixel (`incant/pop/windowLookT`). 3d's "inset and line height will
  differ by a point or two" is closed: measured 3 points low before, 0 pixels after.

## BUILT: stroke 3 (SEQ 825, 2026-12-02; bought and merged, seal 572)

The no-name abandon cured, and refusal text a form can read. Tony's watched run: the four steps of tester's list work.

- **The abandon.** Cause: the define rule's `defining` switch stayed on in the caller when an entry had no name. Text
  an action runs (pushed, or driven by a rule call) now comes back to its caller with the open define refused by
  name. Not cured: the same text written straight into a file or an included file; and push / `StatemenT` / pop
  written at a file's top level, which does not work at all today.
- **The registry.** `rEFUSALs`: `newest` and `count`; not a log; no listener; one writer (`refusalNote`) at every
  door. 3f's "wARNINGs.newest" is this registry's `newest`. The lines that say REFUSING are left out.
- **A form reads it.** utilities' `runDefinition`: the shape Paige's Run definition button uses.
- **Found by Tony in the run, built the same day (SEQ 827, seal 573, bought):** kant's text floor dropped a line's
  leading spaces after a line break, so a definition's indent showed only while its box was open. typeset now counts
  them and the floor draws them, in every form (`windowLookT` L-9).

## 1. The old GUI (`GUI/`, 2020-2021; not in today's binary)

- **A text view was the display, not an editor.** `tEXT` (`GUI/Map.rtn:1135`) made one text view for every text
  field when the form was built (`Details.setPage`, `GUI/Details.twk:659`), inset 5 points, and put the field's text
  in it. It was there all the time, not put up at a click.
- **`editable` was a flag nothing read.** An attribute beginning with `e` set it (`GUI/Map.rtn:367`); `tEXT` set it
  false with the comment "default is not editable but how to change???". No line hands it to the text view.
- **Nothing ended an edit and no text came back.** There is no text view delegate and no read of the view's text
  anywhere in `GUI/`. Text went one way, field to view (`Details.changeText`, `GUI/Details.twk:65`).
- **Keys:** `Layout.keyUp` (`GUI/Layout.twk:241`) fired the selected field's `keyAction`, or scrolled on the arrow
  and page keys. No typing.
- **What is worth taking:** two ideas, not code. A text view is made at a field's frame, inset. And one text
  could flow through several fields (one layout manager, a box a field), which is Apple's answer to long text.
- **Still in the tree:** all of `GUI/`, untouched, built by no target the fleet uses. The live `Stylish.twk` still
  declares `editable`, `selected` and `selectable` flags; nothing reads `editable`.

## 2. Today's windows layer (`guiHost.mm`, `Layout.twk`)

- **Events that reach kant:** the mouse button coming up (`mouseUp`, to Utilities' `clickField`), the end of a
  resize (`windowResized`), a close (`windowClosed`, to `windowShut`). No key, no mouse down, no drag.
- **Where a text view would hang:** as a child view of the window's one view (`Layout`), at the field's frame.
  The form's y runs down and the view's runs up; `windowClickAt` already undoes that, the other way.
- **A redraw while it is open.** After every click the window lays its form out again and holds a NEW copy
  (`windowRelay`). So the open edit must know its field by name, never by the copy; and the text view must be
  moved to the field's new frame after each layout, or the edit ended first.
- **A resize while it is open:** the same: move it, or end the edit. Ending it is simpler.
- **The collector:** a text view holds Apple objects only. If it keeps no pointer to a field, nothing new has to
  be kept alive (Topics/windows, the collector note).
- **The fleet:** `windowClick` sends a made-up mouse event through the real `mouseUp`. Typing can be tested the
  same way: one new command that sends text to the open text view's own `insertText:`, and one that ends the edit.
  Not measured: whether `readWindow`'s bitmap includes a child view.

## 3. The seam, question by question

**a. What starts an edit.** Not built. Nothing marks a field editable in FORMs (searched `formFacts`, `attributes`).
Proposed: an attribute `editable` on the field; `clickField` selects it as today, then asks the window to open the
editor on it. A field that is not editable behaves as now.

**b. What ends one, and cancel.** Not built. Apple gives all the hooks: return, tab, escape, and losing focus.
The choices are Tony's. Paige's box holds three lines, so return must add a line there, and something else has to
end the edit: a click anywhere outside it (her click on Run definition would do it), or tab. Escape as cancel is
free. A window closing mid-edit: cancel is the safe default, as a popup closing is Cancel today.

**c. Where the text goes.** Not built, but the road exists. `popupOk` writes a picked text into a field BY NAME in
the form's definition (FORMs), as text alone, then redraws the window in place; `pourWriteAt` does the same for a
poured cell through its address. An edit's end would call the same write. Listeners of the field are told by the
write (bought 2026-11-25, assign-keeps-listeners). Then an action, if the field names one (proposed: `onEdit:=`),
fired after the write with the field as its argument. Two known traps on this road: a string EXPRESSION assigned to
a field wipes its attributes (F-169; write the text alone), and kant has no empty string, so an emptied box needs a
ruling (leave the old text, or a placeholder).

**d. The look.** A field's font is already an Apple font object (`setFont`, `Stylish.twk:160`) and its colour an
Apple colour, so the text view can be given the very same ones, and the field's fill as its background. What will
differ: kant draws text itself with an inset of 4 and its own line height (`GroupDraw.twk:761`); a text view has
its own padding (5 by default; it can be set to 0) and its own line spacing. So text may shift by a point or two
when the edit opens and closes. Not measured; it takes one build and a look, or a pixel compare if `readWindow`
sees the child view. Justified text and the align attributes map onto Apple's paragraph style.

**e. Long text and typeset runs.** Not built. A field's text is its SOURCE: a body written `{IBkantText.fields}`
or `{emphasis: words}` shows something other than what it holds. Proposed for the first strokes: refuse, by name, to
edit a field whose text holds an insert or that is poured read-only; edit plain text only. Editing the source
(she sees the braces while editing, the runs after) is a later stroke and needs no new machinery. Text longer than
its field: the text view can scroll inside the frame while open; kant cuts it at the foot and warns when it redraws.

**f. A refusal during the edit.** Not built, and it leans on three things, none there today.
- *The refusals themselves.* Seven of Paige's eight mistakes print nothing (docs/ibFieldsLessonRecon.md C3); ruled
  to refuse, census first. The eighth abandons the program (fixit `defineNoNameAbandons`).
- *The wARNINGs registry* (ruling 4 of 2026-12-01). It does not exist. As designed in docs/warningsRecon.md it is a
  registry of SWITCHES, one entry a warning holding 1 or 0, and that recon kept refusals out of it. So ruling 4
  adds a second job to it, or wants a neighbour: this needs one sentence from Tony. What it needs to exist: the
  registry in setup; one write at each door. C++ has one door, `refuse` (`GroupActions.rtn:901`), with about 130
  callers, so one line there covers them. Kant's refusals are separate `cerr` lines (19 in kantGrammar and setup),
  and ABANDONED is its own two; each needs the write, or a small kant helper they all call.
- *How a form reads the newest.* A registry walks in name order, not in time, so "newest" needs its own entry:
  one field (say `wARNINGs.newest`) holding the last refusal's text, and a count of refusals. The run action reads
  the count before and after her definition; if it moved, it copies `newest` into the field beside her input,
  written by name, and the window redraws. No listener on `newest`: a refusal fires in the middle of a parse, which
  is no place to start a redraw.

## 4. "Move start to cursor" and "move end to cursor" (Tony, 2026-11-09)

Possible, and small once a text view is open. The view tells where the cursor is (its selected range); finding the
word's start is a few lines; kant is handed the offset and restarts the field's shown text there. Tony wanted the
commands on a short pop-up, not on keys: a pop-up is a kant form today (popups, built), opened from the editor by
one key or a right click, which is the one new event. Size: small, after the first two strokes. It only means
something where the field shows part of a longer source, so it rides with 3e's long text.

## Close

**The first stroke: edit one plain field and put the text back.** One session.
- `guiHost.mm` (not through tok): open a text view on a named field of a window's form with the field's font,
  colour and fill; end it on a click outside or tab, cancel on escape; on end, hand kant the field's name and the
  text; after any layout, move it or end it. About 120 lines. Two fleet commands: type into the open editor, end it.
- kant (`incant/utilities`): `editable` read in `clickField`; an action that writes the text by name as `popupOk`
  does, then fires `onEdit` if named; refusals by name (not editable, an insert in the text, no open window).
- A fixture with mock click and mock typing: the field's definition holds the new text, a listener heard it,
  `onEdit` fired once, escape wrote nothing, an insert-bearing field was refused. H7: the write taken out.
- Seen by Tony in a real window: that is the only test of the look.

**What Tony must rule first:**
1. What marks a field editable: the attribute `editable`?
2. What ends an edit in a box of several lines: a click outside and tab, with return adding a line?
3. Does escape cancel, and does a window closing mid-edit cancel?
4. Is the text written into the form's definition by name, as a popup's OK does, and kept only for the run?
5. Does a field whose text holds an insert, or a read-only poured cell, refuse to be edited for now?
6. What does an emptied box write, since kant has no empty string?
7. Does refusal text go into wARNINGs beside the switches, or into a registry of its own?

**The order I would build in:**
1. The first stroke above (one plain field, one line or several).
2. The look: match inset and line height; seen by Tony.
3. Refusal text where a form can read it (ruling 7), with the no-name abandon cured first.
4. The define mistakes that refuse (after its census, parked).
5. The ibFields lesson itself (docs/ibFieldsLessonRecon.md, E).
6. Long text and typeset source; then the cursor commands.

# THE DESIGN BOOK

Edited by Clay. Rewritten as we go; git keeps what it used to say. A line is only a ruling where it says RULED, and
only built where it says BUILT. Everything else is a sketch for Tony to mark up.

`r4` is `Dropbox/data/theBar-round4-2026-12-20`, theBar as it stood before the trim of 2026-12-20. A turn there is
found by its writer and date, written here as (r4: CLOD 12-18). Rounds 1 to 3 are beside it, and `r5`,
`theBar-round5-2026-12-23`, and `r6`, `theBar-round6-2026-12-31`, the trims of those days.

## How this book works

This book says what kant is and why.

- **It is not a record.** Recons, rulings and seals stay where they are (`docs/`, the topic files, the commits). The
  book cites them and does not copy them.
- **It is not a how-to.** How to write kant belongs to `docs/kantPatterns.md` and the Skill. The book stays on why.
- **A chapter is about a page:** what the thing is; why; how, from altitude; what it leans on; what is unsettled; a
  few lines of kant we would want to write. Two more questions, Chati's: what does this design make unnecessary,
  and what did we learn when we tried it. A built chapter may reopen.
- **Each chapter shows its state:** sketch, argued, ruled, built. Work goes to the docket only from a ruled chapter.
- **One editor.** Clay rewrites and says what goes wrong. Tony says what he wants to write, and rules. Clod says what
  the code does today, marked "ran" or "read", with one more sentence: what it would cost to change. Chati reads as
  a fresh writer, says where he trips, and writes tomorrow's kant today. Turns come in through theBar.
- **The budget is 400 lines** (Clod's figure). A chapter that outgrows its page gets a `docs/` file it points at.
- **Design fits around the docket** (Tony, 2026-12-20):
  1. The design turn has an end. Clay calls it, and the docket starts.
  2. Once Clod has a go, a design thought goes to this book or to the docket, never into his order.
  3. While Clod works, design talk is welcome. The waits on Clod are the design slot.

## Contents

| # | chapter | state |
|---|---|---|
| 1 | What kant is for | sketch |
| 2 | Source, expression, target, style: print, forms, typesetting and drawing as one thing | sketch |
| 3 | A word and a list of expressions | sketch; IF as a word tried in scratch |
| 4 | Truth is in the running, and checking once | sketch |
| 5 | The AI as a writer of kant | sketch |
| 6 | One road | a goal; its census is docketed |
| 7 | A language you can ask | sketch |
| 8 | The field: values, holders, and what is shared | sketch |
| 9 | Forms: spec in, instance out | mostly built; the open parts are sketched |
| 10 | Kant as an app, and taking more of the C++ | sketch |
| 11 | Parked, with where each lives | a list |

## 1. What kant is for

Tony, 2026-12-22: "I just designed the field. I had no idea when I did how kant would evolve and am only just now
feeling like I came up with a good design as I see kant being applied in ways I never thought of to do things I
never expected it to be able to do; I mean I was hoping but not convinced it would happen."

**The field, and why it is the design.** A field is a value, attributes, members and an action, all on one thing.
Nothing else in kant was designed; the rest is what turned out to follow. The week of 2026-12-20 found three uses
nobody aimed at, none of them needing anything new: an IF word that says on its entry how often it runs its bodies,
so the jitter need not test its name (`docs/ifWordExperiment.md`); a listener (an ear) that carries its own terms of
delivery, so the code that delivers need not know who listens (theBar, CHATI 12-22); a stamp's perforation rebuilt by
listeners when its settings change (the draw form). Each time the knowledge moved out of the code that uses a field
and into the field itself, where a user or an AI that was never taught can read it. Takes / leaves (chapter 4) is
what keeps that honest: a field's description of itself is checked against what it does, or it is a better-dressed
way to be quietly wrong. The work left is mostly the language catching up to the field.

**What it is.** A little language. Tony: C++, Python, Scheme and Lisp went into a blender, for a human writer. With
an AI in the kitchen, Forth and PostScript go in too. "Kant has some interesting ingredients and we are in the kitchen
trying to make it soup; would be nice if the soup brings out some of that interesting as flavor."

**Why.** Tony says what he wants and an AI does it. Kant is to be the enabler for the "you do it" part: quick for an
AI to pick up, built for fast jitting. Chati (r4: CHATI 12-20): kant is the language in which a human and an AI
agree on what is to happen. Both must be able to read it. The test: can Tony point to the very line where the AI's
understanding parted from his?

**The editor's five, for kibitzing** (r4: CLAY 12-20 late morning). A small language of fields that an AI can learn
from one page, that can be asked about itself, and that tells you by name the moment you are wrong.

1. Small enough to hold whole. The measure is the length of the Skill (chapters 3, 5).
2. The refusal is the interface (chapter 4).
3. A language you can ask (chapter 7).
4. Kant in kant, on one road (chapter 6).
5. Readable by the one who asked. "Would Haps write it that way" stays the test.

**Less code** (r4: CHATI, CLAY 12-17). A long piece of kant has one of three causes: the problem is hard; we have
not found the economical way; the language is missing something. An AI takes the language as given and seldom
considers the third. "A distinction in the implementation does not necessarily warrant a distinction in the language."
Tony's instinct with a form is to let the layout do the work, not actions.

**Unsettled.** Which ingredients are the flavor (the editor's guesses: a group is a value; a named field is already
a local; scope straight from the argument; grammar and rules in the language; attributes; refusal by name). How
little a language can be and still carry forms, typesetting and its own grammar.

## 2. Source, expression, target, style

**What it is.** Print, typesetting, drawing, forms and styles as aspects of one thing. Tony's frame, from Chati
(r4: HAPS 12-20):

    Source       where content comes from
    Expression   how content is obtained or computed
    Target       where content goes
    Style        how content is presented, when presentation is wanted

**How, from altitude.**

- **Print is a window into kant.** It takes a list of expressions, and an expression can be anything kant does.
- **Print has a target,** and does not have to know every one: stdout, a buffer, a form, a store. A form can be a
  single field with a shape and a style.
- **A form is print with a form as its target.** The form supplies the shape and the prevailing style. Tony: "a print
  statement already remembers what it was asked to do. Its content specification sits in an action until the action
  is run." The form language is "a list of actions with some non-action value setting thrown in at definition."
- **Typesetting may be what print does when its target requires it.**
- **A format is a style with no name** (Clod). `x#8.2f` is tied to one item. Tony wants the transition completed:
  print knows style, and keeps the short format spelling. Three styles then meet: the field's, the target's, and
  this printing's. How they get along is to be designed.
- **Interpretation** (Chati's fourth word). A Plays count of zero stays a zero when it is queried, sorted, summed or
  stored. Whether it shows as 0 or a dash is decided when it is presented, and before the typesetter is asked how
  wide it is. Missing, zero and a value are three things: a blank, a 0 and a 3 give sum 3, count 2, average 1.5
  (r4: CHATI, CLAY, CLOD 12-17).
- **One question, asked once:** "this value, as text, please". The receiving field's format answers, then the
  incoming field's, then the type's default. Style, look and font come after and never see a number.
- **What remains.** "What was I given? What could I accommodate? What remains?" (Chati). One idea for the typesetter
  leaving the rest of a story, a list leaving the rest of the records, and START HERE on a word (r4: CHATI 12-18,
  12-20; SAVE THIS 3, the overflow form).
- **Data and dress.** A pour that takes whatever it finds must pour a record's data and not its dress (height, text,
  style) (r4: CLAY 12-17 morning).

**What is there today** (Clod, 12-20; the print answers ran, the style answer read). Styles reach print nowhere.
Print's settings are three: the format on an item, the shortcuts, the sink (print, cerr, cout, string, printTO).
Typeset reads looks and its source is a string, so a style reaches printed text in two steps: print into a string,
then typeset the string. The zero's meaning is decided in the first. BUILT: a style merges at layout and the field's
own attributes win; setFrame resolves, then measures, then places (seal 619).

**Tests the one thing must pass.** A form measures before it places; print just streams. A form sends clicks back.
And order of evaluation: `print "together" lefty lefty() lefty:;` printed 46 89 89 (Chati ran it; lefty adds 43).

**Makes unnecessary, if it works.** The dash put on a display copy before a pour. Converting fields into something
else on the way to the typesetter. Possibly listRecords.

**Unsettled.** What a kant store is, what it takes and gives back (Tony leans: a store is a kant field; printing
lefty into a store should bring back its value, action and style; the tax form's save and reopen is the test,
r4: CHATI, CLOD 12-05). What print and pour share (asked of Clod, 12-20). `%` or `#` for a format (r4: 12-17).

    columns
        Plays count format="%d" zero="-";

## 3. A word and a list of expressions

**What it is.** One statement shape: a word, then a list of expressions, with the word knowing what it wants done
with the list. Forms, drawing, typesetting and print are vocabularies over it and not grammars of their own. Tony:
"This is Forth template where the language is a list of words and is it not interesting that our little languages
lean that way."

**Why they lean that way.** Each little language is a stream of commands to something that holds state: a pen, a
font, the current frame. Forth's state is the stack. Kant's is the current field: a bare accessor reads lastREF.
Tony (r4: Haps 12-11 17:23): "we dont need no stack because with a field we already got one plus some."

**How, from altitude.**

- **The word comes first.** Not RPN. A word whose entry says takes=2 eats the next two things (r4: CLAY 12-12).
- **By name, not by position** (r4: CLOD 12-11). Kant passes by name; a Forth passes by position. His five breaks:
  an action takes one argument and finds the rest by name; a field is three things (value, attributes, members), so
  "dup" must say copy or second name; the star becomes a word; a rule's alternatives and failure are control, not
  values; and the names must stay in the room, since kant's refusals say which field. His first word: `its`.
- **Already words today** (Clod, read): the 55 operators in setup (takes 2, leaves 1); the drawing floor's commands
  (each takes one field; kant draws a field, not a path); half of a rule; the middle of the jitter.
- **The path is a field.** Its points are members. No hidden graphics state.
- **A begin word, required,** for a word statement, since `40 -50` is two numbers to a word reader and a subtraction
  to EXPRESSIOn. **A misspelled word must refuse.**
- **Print is not there yet** (Clod, ran 12-20). It takes a list of items. Side by side is a break under `+%` and
  `+/` (eachOperand, BUILT seal 625) and a run in print; `print "sum" a b + c:;` is refused on both roads. Tony wants
  `print a b + c:;` to print a, then b + c, and finds eachOperand promising. To settle: the comma, the shortcuts,
  the order of evaluation.
- **`if` and `for`: the rule stays, and what it builds is the word** (Tony, 2026-12-20 16:03: "can we keep
  kantGrammar but have rules like IF FOR ... work like word and list of expressions? The rule spits out word list
  and jitter processes them maybe???"). Two layers. The writer's spelling does not change, so no row is respelled.
  The rule builds a word that takes a truth and a body not yet run; the word's takes tell the jitter which operand
  is the body. New road only. Known now (ran 12-21): if, for and while are already built as a word and its
  operands; what is missing is that five places know IF by name.
- **The IF word experiment** (2026-12-21, scratch only; `docs/ifWordExperiment.md`). A second word with opIf trips
  twice, quietly: the interpreter catches a break too soon (yes 1, no 3), the C++ jitter ends the action with no
  line. Asking the entry instead of the name cures both, and the word then compiles native on today's emitter.
  Cost: about forty lines of C++, a dozen of kant, no new machinery; the work is the rows. For Tony to rule: is
  "the entry says it, no reader tests a name" the road (Clod's lean, bigger: drop the seq / bodySeq rename)?
- **A kant action cannot be a loop today.** It lacks one piece: "run this block here and tell me how it ended"
  (r4: CLOD 12-18). With it while, do, for and if could move to kant, and a user could write control words.
- **A word name for each odd operator** (Tony, 16:07: "+/ would have alias addMember. The operator tags are short
  but daunting for a new programmer"). Today's evidence: stroke pour-members was one character, `+%` to `+/`, an
  attribute to a member. Tony's lean, 16:12: the word names become the preferred spelling ("I have a hard time
  remembering all the operator short cut tags"), and existing kant moves to them in the shape pass, piece by
  piece; the symbols stay legal. An AI is better off with the word too: a symbol carries baggage from other
  languages, a word does not (chapter 5). To settle: which operators get a name and what each is called (Tony
  picks); whether the name first drops in where the symbol sits, as `is` does; clashes; and a misspelled name
  refusing with the nearest real one. The census is DOCKETED (2026-12-20; `IncantForms/WorkingOn/parked`).
- **Who writes little words.** The floor and Clod write them; people follow them. Tony: "How about an AI?"

**Makes unnecessary.** A grammar for each little language. Special cases in EXPRESSIOn. opWhile and opDo in C++.

**Unsettled.** How a registry is marked as a vocabulary, and whether the local search list is the door. Clod has not
counted what marking print's sink eachOperand would move. First step if it becomes a go: Clod's table (takes,
leaves and kinds for every operator and floor command) and a read-only walk printing one real expression and one
form's draw as words.

    print a b + c:;
    *callRecord +% q = terms, at, i = 0, n = sizeOfQuery, key = bodyName;

## 4. Truth is in the running, and checking once

**What it is.** Kant does not prove a program before it runs. Its truth is what a line does when run, pinned by
rows, and a refusal by name in place of silence. Doctrine R-2: refuse loud, name the patient.

**Why.** An AI writes by trying, and what it reads back is the refusal. A silent wrong answer poisons it; a refusal
by name teaches it (r4: CLAY, CLOD 12-10). A refusal also keeps a door open: what refuses today can mean something
next year. Silence closes the door, because somebody comes to lean on it (r4: SAVE THIS 1).

**Where it stands.** BUILT: exit 0 clean, 2 could not open, 3 abandoned, 4 ended with a refusal; a refusal leads
with the field's name. The silent ones are counted and ruled (`docs/silentOnesCount.md`); one cure is left.

**Checking once, earlier.** Tony asked whether "prove it works" could reduce the refusal code. Rust's and Rattle's
proofs do not fit: kant does not fix a value's shape before it runs. What fits is to check once, in three places:

1. **When a body is built,** from the text alone.
2. **At an action's door,** by what it says it takes and leaves.
3. **In the jitter,** where a kind is sure.

**Takes and leaves is the base** (Tony: "considerably bigger part to play ... than we originally had in mind").
RULED 2026-12-04: takes is a count, leaves a kind word (count, number, text, field, truth). BUILT: its first
refusal, seal 583. Tony's questions for it now: does a word take a value, a field, an expression to evaluate now, an
expression to hang onto? One, or a list? Does it leave a value, a field, its target, the part it could not
accommodate? The same marks answer chapter 7's questions and teach the jitter. A spelling to shoot at, for bodies
(theBar: CLAY, CLOD 12-21; `docs/ifWordExperiment.md`): `takes="now later later?" runs=once` (if), `takes="now later"
runs=again` (while), `takes="later now" runs=again` (do). now is read before the word acts; later is a body handed
over unread; name is a holder the word writes. Who catches a break follows from runs (again catches; once passes,
save the plain block with no loop around it); a word that takes a later and says no runs refuses when read. The editor's worry: a mark must not
be able to lie, so a leaves is checked on the way out.

**What stands in the way of refusing at build** (Clod, seal 628):

- A top-level line refused while it is read abandons the file. "Refuse this line, keep the rest" comes first.
- A body that does not build is not built at all and says one line (fixit bodyParseFailExitsZero, not ruled).
- There are two builders and one run-time seat; both builders would have to say the same line (chapter 6).
- Which accessors can be written is a switch in C++; it would become a mark on the entries.
- A line never reached would refuse too.

**An operator cannot see what it was asked with** (r4: CLOD 12-18). A kant action gets the answer, never the
question. "Hand me my right side unread" is a takes; every refusal that wants to quote the line waits on it.

**When an operator picks its arm.** Late, by the kind in hand, says the interpreter. At build, says the jitter. Tony
leans to data-type attributes on the operator that hold the implementations. The sheet of what `+= -= *= /=` do
today, with its silent cells, is in r4: SAVE THIS 1.

**Tests.** Run the examples in the explanation (r4: CLOD 12-17). The same bytes only says nothing moved; a stroke
meant to move something needs rows that say what is right (r4: CLOD 12-16).

## 5. The AI as a writer of kant

**What it is.** How an AI, or a newcomer, comes to write kant the way a kant writer would.

**What we learned when we tried it** (r4: Haps, CHATI 12-19). An AI can write kant well, "but it does not come
natural." It writes C-shaped kant and scatters stars. Three lessons from Chati's rewrite of runQuery, none about
statement shape: use scope (`:argument query source;`); a group is a value (`A := B; C = A;` and C holds B); a field
named in an action is already a local. And a trap: a dropped star in `return *answer;` passed the whole ladder.

**How, from altitude.**

- **The Skill.** `skills/kant/SKILL.md` and references. One home for each lesson: kantPatterns and Chati's
  kantForCppWriters fold into one (DOCKETED 12-19). A primer is best built from what a model gets wrong on day one.
- **Two readers.** The AI gets the rule and a job. The human guesses first, with a Try it in IBkant.
- **The graduation exercise** (r4: CHATI 12-19 evening, CLAY 12-20 morning). A fresh Clod, the Skill, one ugly action
  not named in any lesson, and three questions: does it still work, what did the Skill teach, would Tony write it
  that way. Not started; a gap filler.
- **Write, review, explain** (r4: CHATI 12-17). "If we find something particularly difficult to explain, perhaps we
  haven't finished designing it." The explanation lives below the incantation's bail(); once it settles, "just the
  facts", with worries moved to DesignDocs (Tony). Examples live above the bail() and run.
- **One lesson, two fronts, one template** (r4: CHATI 12-11): a form for Paige, text for her AI. Predict first.
- **Write tomorrow's kant today** (Chati). Each line gets one of Clod's three marks: runs today; parses and does the
  wrong thing; does not parse. The middle one is worth a chapter.
- **Clean up after an experiment** (r4: CHATI 12-19 afternoon): say where the code went, where the lesson lives,
  which row proves it, and which WorkingOn files can retire.

**Unsettled.** Whether one go without the Skill is needed as a comparison. Where the human reading lives (IBkant,
the documentation).

## 6. One road

**The goal** (Tony, 2026-12-20: "I heartily agree. Can we get to one road as a goal?"). ONE GRAMMAR. Every kant
line, wherever written, is read by kantGrammar, and `incant/grammar` retires. Interpreted and compiled both stay
(an iPhone kant has no jitter). It is the two grammars that double every stroke, and chapter 4's build-time check
and chapter 7's walk both wait on it.

**Where it stands.** All 39 form actions run on the new road (seal 589). kantGrammar reads its own bodies (seal
612). A body is on the new road only when marked. A file's top level and unmarked bodies are still on the old one.

**Next.** RULED 2026-12-22 (Tony, Clay's lean; `IncantForms/WorkingOn/parked`): Utilities says newRoad once, its
unmarked bodies counted first, so the marks and their scaffolding can go; the default everywhere waits on the
read-only census (DOCKETED 2026-12-20). Then the same for a top level; then the old grammar retires.

**Three milestones, kept apart** (Chati, 2026-12-22): (1) one grammar, the old road retired; (2) the jitter on by
default, made affordable by saving what it makes; (3) native coverage, grown only when a measure says kant is the
bottleneck. And somewhere on the way, the full monty meets the Skill tests: an AI that was never taught writes an
incantation that kant reads, compiles and runs with machinery largely written in kant. Chati: "That's a pretty
interesting pudding." The family resemblance (Chati): an entry knows its attributes, a grammar entry knows what its
action takes and runs, the jitter learns what it can do from those facts. Fields describe their own behaviour.

## 7. A language you can ask

**What it is.** Code, grammar, forms and data are all fields, and a query matches fields. So kant can answer "what
takes text?", "where is this used?", "what can I write here?" from itself. Tony: "a full monty query facility will
pay off big." The query is the AI's door: a model that can ask needs a much smaller primer (r4: CLOD 12-10).

**How, from altitude.**

- **Two kinds of question.** What is INSIDE a field (a query; isQuery's first build is BOUGHT, seal 585). And about
  the field ITSELF, its name and kind (lookup, ruled and not built). Of six asks Clod ran, three worked; two of the
  failures were questions about the thing itself (r4: CLOD, CLAY 12-07).
- **Three kinds of knowledge in an entry.** Written by a person: purpose, usage, the name of an example. Held by
  kant: its kind, where it is defined, its marks. Derived: where it is used. Nobody should type the third.
- **Where-used is a walk, not a kept index.** An index goes stale without a word. New-road bodies can be walked for
  their calls; old-road bodies and bodies not yet built cannot (r4: CLOD 12-07, 12-10).
- **Structure first, then the details** (Tony, 2026-12-30; r6, theBar CLAY and CLOD 12-30). The structure of an action is
  for reading it, not running it: what for, handed, changes, calls, sections. One tree, a form for a person, text for an
  AI. Calls can be generated; what it changes only in part, since a write through a holder lands where the holder points.
- **One way of asking, several printers.** Paige wants a sentence, the app fields, an AI fixed places, Clod file and
  line. The answer is fields first; printing is separate.
- **Source, query, pour.** A source is a field of records (delimitedData's runDelimit). A pour pours a field. Zero
  rows is an answer (BUILT, seals 620 and 624). What a result shares and what it owns is one rule with copyDeep's.
- **Takes and leaves make it Prolog-like:** "actions that take and return the same kind" needs chapter 4's marks.

**Unsettled.** The query sources. Topics for a newcomer against "one way in: lookup, with no index" (ruled 11-11).
Sort is its own thing (DOCKETED 12-19). Kant cannot read a clock; an action's count, time and refusals as fields
(r4: CLOD 12-05).

## 8. The field: values, holders, and what is shared

**What it is.** The one thing kant is made of, and the place a newcomer trips.

- **A group is a value.** `=` copies content. `:=` holds the field itself. The star follows a holder.
- **A field named in a statement is a copy in the statement,** sharing the field's insides (Clod, seal 628). So
  `x.nexT` was the statement's next part, and `x.nexT = 9;` wrote over the accessor's own number. Writes refuse now;
  the reads are still wrong. His question: what does "next" mean for a field you named, when a field can sit in many
  lists?
- **Nothing.** A field with no value reads as its own name. Kant lacks an empty value (`docs/languageGaps.md`).
  BUILT: an empty answer stays empty (seal 624); truth by value on the new road, a field with no value and no list
  is false (seal 647). Chati's two questions to keep apart: is the attribute there, and what does its value say.
- **Sameness.** `a is b`, BUILT seal 623.
- **Globals an action can change.** lastREF (becoming a local; steps 1 to 3 BUILT), the one search list (a local one
  is RULED, not built), runDelimit's and treeWalk's working fields. The cure each time is a request field.
- **Money** is whole cents, with a format that shows two places (Tony, r4: CHATI 12-05).

**Parked here.** Ranges, subsets and arrays (`docs/whatIsARange.md`, `docs/whatIsAnArray.md`; r4: SAVE THIS 2, the
round 2 summary). Tony's test: the arithmetic must not know it is dealing with a range. Truth in kant (round 2
summary). Flags to attributes (docketed).

## 9. Forms: spec in, instance out

**Where it stands.** `docs/setFrameInstanceRecon.md` and Topics/forms hold the design and its five rulings. BUILT:
the instance (seal 617); resolve, measure, place (619); a poured row known by its record (627); a pour takes a
record's cells as members (629); the list form onto it (651). A manuscript builds its form (668) and pours on (673).

**Open parts.**

- **Let the form do the work** (Tony). A table in five lines, the form knowing nothing of the data:

      body down="*" pour:=danceSource
          rows across="*" pour:=each height=24
              rowField="{each}" text;

- **Lay out or paint.** Resolve again and compare: a value that feeds the geometry means a layout, a paint value
  means a repaint. "Feeds the geometry" is one written list (r4: CHATI, CLAY 12-15). Not built.
- **A look on any field** (r4: CHATI 12-15). The style says which placeholder; the look says what the placeholder
  is. To rule after the instance work.
- **Scrolling.** RULED 12-18: fit and scroll are separate; scrolling starts after layout is settled. Sketched: move
  the frames, not the picture; the list remembers its first visible record; quiet at the end; the wheel as a fourth
  host door; START HERE answered as a place in the source string (r4: CHATI, CLOD, CLAY 12-18). And END HERE, its
  pair (Chati, 12-20): keep the chosen word in sight at the bottom and show as much before it as fits; measure
  backward to find the first word, then set type forward. `IncantForms/WorkingOn/scrollText.html`.
- **The click.** BUILT: select, fire the field's action, then its attribute actions left to right. Tony's other
  order (attributes, then the field) with a modal popup needs a suspend; a build, not a switch (r4: 12-13).

## 10. Kant as an app, and taking more of the C++

- **Coming up.** Kant reads its library as text. A leg up is a builder or an image; a replayed tree is a builder.
  Measure a plain start first. A kant.o saves each body's first call, not the start (r4: CLAY, CLOD 12-10).
- **A user's own file at run time.** Clod leans: the interpreter stays for user files and the build compiles the
  library. Tony is of two minds. Not ruled.
- **The face.** A welcome form with a command line below and results above; IBkant behind a help button; show(field)
  and save(field) (r4: Haps 12-11).
- **Staying up.** The collector's step 1 is BUILT (seal 603).
- **What kant needs before it takes more C++** (r4: CLOD 12-18): an operator that can see what it was asked with; an
  action that can be a loop; nothing and sameness; refusing in kant; and saving what the jitter makes, which pays
  for the rest. Not to move: the collector, the parse floor, what the forms host hands over.

## 11. Parked, with where each lives

- Rattle, four borrows (r4: CLAY 12-19 afternoon). Two docketed: kant as a Skill; speed by data layout.
- A tax form in kant: cents, save and reopen, editing (r4: CHATI, CLOD 12-05).
- Cloning Clod: minions in cheat incantations (round 2 summary, r4).
- Measuring as a self-examining tool (r4: CLOD 12-05).
- Queries in parallel (r4: CHATI, CLAY 12-07).
- The virtual OS brought down to one shutdown (round 3 summary, r4).
- The popup stall: cured at seal 617 (r4: 12-12 to 12-16).
- The tutorial browser over UnitTests (r4: 12-12, 12-13).
- The words as a design tool: a word with a what, a why, what it needs and what it gives, read by kant. Whoever is
  handed a place must be handed what it is a place in (r7: CHATI, CLAY 12-31). The test, words against a paragraph, is owed.
- A page for reading an action, and two AIs to try it on (r7: CLAY, CLOD 12-30).
- An AI's memory as a file of definitions; asking an AI from kant (r7: CHATI, CLAY, CLOD 12-30).
- Enkanta, a little music language (r7: CHATI 12-30).
- Saving a registry as a file of definitions, read back with include; no database for now (theBar, CLAY 2027-01-01).

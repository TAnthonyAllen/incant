# isQuery, first cut (a read-only recon)

SEQ 845 (assigned by Clod), 2026-12-05, kant topic. Clay's GO 1 of 2026-12-05 09:00, approved by Tony 08:41. Nothing was
built and nothing in the tree changed but this file and the housekeeping lines. Every line says whether it was
**measured** today (a run of a throwaway file, on trunk at seal 583, bare build) or **read** (from the text of the tree).

**One plain line:** a query can be matched today with no C++ at all, by a body that kant builds and kant runs (measured:
`qTest compareTier irWIDE` over Operators finds the same 6 a hand loop finds); the rule path as it stands cannot carry a
query, because it reads text at three places; and the only C++ a first build clearly needs is the read of a term's `?`,
`+`, `*`.

The frame is as ruled (IncantForms/WorkingOn/parked, THE QUERY DESIGN AS IT STANDS, a to k, open 4, open 7 as ruled 08:36
and 08:42). Where this recon found the frame and the tree disagree it says so and leaves the ruling to Tony.

## 1. The rule path, walked for a query

Probe (measured): `qTest isRule compareTier irWIDE? fill="blue" kids+ any*;` in a throwaway registry, then
`parser(qTest)` with the parse trace on.

| step a rule takes today | where | what it did to qTest (measured unless marked) | a query wants it |
|---|---|---|---|
| The define line. `isRule` (or a registry of rules) raises isRule and gives the field its rule stuff | aCTionDefinE, C++; read by `incant/grammar` at top level only | qTest isRule 1 | **as is**, if the query's terms are to carry `?` `+` `*` (see 3); the define keeps a modifier only on a rule's term |
| Each word after it becomes a term: isRule on it, rule stuff of its own, its modifier into min and max, its value into its data | the same | all five terms read attribute 1, isRule 1; `fill` has data, the others none; `?` `+` `*` taken without a word and **not readable afterwards** | **as is** |
| `code={ }` becomes the rule's action, with `this`, `tempField` and `actionLabel` as its locals | the same | (no code on the probe) | **as is** (ruling k) |
| setActions publishes the action (builtinActoR); for an uncoded rule it looks for a C++ function named aCTion + the tag | GroupItem.setActions, C++ (read) | none found for qTest; nothing published | **does not need it**; harmless |
| The bootstrap: the 32 seed rules are built in C++ with their parse actions set by hand | GroupMain (read) | not reached | **does not want it**: a query is never a seed rule |
| generateParse writes the body: one call a term, joined by `&&` when the rule has attributes and by `\|\|` when it has only members | kant, `IncantForms/WorkingOn/parser`; an action body on `incant/grammar` | `return compareTier() && irWIDE() && fill() && kids() && any();` | **changed**: always `&&` (a query whose terms are all written as members would get `\|\|` today, read); and what each call is, see 2 |
| walkRules goes down into a term that has terms of its own and writes its body too | the same | (none nested in the probe) | **as is**: it is what a term that is itself a query needs (5) |
| compile turns each written body into a BlocK on the builtinParseR carrier | `compile`, C++ | "compile succeeded for qTest" | **as is** |
| setParse gives each face its parse method | Generate.rtn setParseWalk, C++ | qTest: parseRule (run through parseLoop). **Every term: parseString**, a text match of the term's own tag | **changed**: a term must get the query leaf; the root must not get parseRule as it stands (below) |
| Guard sets: built the first time a rule is asked whether the next character can start it | ensureGuard, from checkGuard, from checkInput and every leaf (read) | not built: the probe never parsed | **does not want it**. Nothing builds one unless the query goes through checkInput or a text leaf, so not going there is enough; nothing has to be switched off |
| The drive: parseLoop, then parseRule: find the input mark and skip white space, check the guard, mint a label, push a record, save the locals, run the BlocK, read its truth, then the common exit (fire the action with the label, attach the label upward) | Generate.rtn, RuleStuff.twk (read) | not run | **changed**: `inputAt` answers "checkInput: no input source" and parseRule stops when there is no text, so a query driven with a field and no text never reaches its body. The record, the saved locals and "run the BlocK and read its truth" are wanted; the mark, the skip, the guard and the text label are not |

**What isQuery would set and leave (a proposal, from the table):**
- leave an attribute `isQuery` on the field (ruling f). Measured today: a plain word on a define line outside a rule is
  already kept as an attribute, so `qTest isQuery compareTier irWIDE;` in an ordinary registry carries the mark with no
  command at all. As a word it would also be read as a term; the builder skips it by name.
- raise isRule on the field **only if** its terms are to keep `?` `+` `*` (3). That is what makes it a command and C++.
- not touch the guard, the parse method or the search list.

## 2. The heart: how a matcher written in kant gets called

**What parseAction is handed today, and by whom (read; Generate.rtn 118).** It is handed the term's own field, by the
method door (the term's method, called when the generated body names the term). It asks that field for its own
builtinActoR, calls its method with the field, takes **any non-null return as matched**, then **clears what came back**
and goes to the common exit with it as the label.

**Nothing reaches it (measured twice).** `incant/pop/paReachT` pins its count at 0 over the grammar. Today's probe tried
the obvious way in, a coded rule used as a term (`qLeaf isRule code={...}` inside `qTop isRule qLeaf;`): setParse
classified qLeaf **parseRule**, not parseAction, the leaf's code never fired, and the drive matched nothing. The one
grammar rule written `parseAction=` (PRINTing) has its C++ function installed directly and never comes here.

**So Tony's idea needs these five things changed in parseAction or a twin of it (read):**
1. *Whose action.* It asks the term for its own action. A query term has none; the matcher is one shared kant action.
   It has to be found somewhere else: the natural place is the query's mark, `isQuery:=queryLeaf` or a default name.
2. *The argument.* It calls `method(field)`, which for a kant body is processAction, and processAction runs the body
   **of the field it is handed**, with no argument. For the kant matcher to see the term as `argument` the call has to
   be runAction(term, matcher). This is "fill in its argument", and it is the one line kant cannot say: a kant action is
   called by name, and a method slot holds a C++ function.
3. *The verdict.* Non-null is matched. A kant `return 0;` hands back a field holding 0, which is non-null. It has to
   read the truth of what came back, as parseRule does.
4. *The clear.* It clears what the action returned, even on success. A matcher that handed back the attribute it found
   would have that attribute emptied. Either it stops clearing or the matcher only ever returns a count.
5. *The exit.* The common exit reads the text mark, fires the term's action a second time unless a flag is set, and
   attaches the return as a text label. A query term wants none of that.

**The candidate in hand** reaches the kant action through a declared holder (`queryAt` in incant/kantInKant, `qmAt` in
today's probes): the caller sets it, the leaf reads it. Measured working, SEQ 842 and today. It is the query's
"where is the input", as `atRuleMark` is the text's.

**What the leaf hands back and how the body reads it (measured).** A count: how many children passed. The generated
body is an `&&` chain and reads 0 as false and anything else as true. A missing term gave 0 hits of 79.

**The other way, measured working today with no C++ (route B).** The body names the matcher itself:

    { return qm(*qmQ[ 1 ]) && qm(*qmQ[ 2 ]) ; }

built by a kant loop over the query's children, compiled by `compileIn` (the kant compile command, in the tree since
SEQ 299), attached to the query, and called once a candidate. `qm` is a kant action that takes the term; `qmQ` holds the
query. Over Operators (79 candidates):

| query | hits | check |
|---|---|---|
| `qTest compareTier irWIDE` | **6** | a hand loop asking both attributes: 6 |
| `qTwo compareTier irWIDE="sitofp i32"` | 6 | (not told apart from qTest by this row; qVal below is the one that discriminates) |
| `qVal compareTier irWIDE="zzz"` | **0** | no operator carries it |
| `qThree compareTier nosuch` | **0** | |

Here setParse does nothing for a query and no method slot is written. It is not ruling b as worded ("a matcher set in
setParse"), so it is for Tony: see the rulings at the foot.

**C++ needed.** Route A (parseAction): yes. The one-line why: a method slot holds a C++ function called with one field,
and a kant action is not one, so something in C++ has to turn "this term" into "call the kant matcher with this term".
Route B: none.

Grammar and place: the body text is parsed by `incant/grammar` (compileIn's default) or by kantGrammar when the request
names its STARt rule; the matcher and the runner are action bodies and ran on `incant/grammar` today. Not tried marked
newRoad today (incant/kantInKant's own matcher read the same on both, SEQ 842).

## 3. min and max

**Is there a way to read them today? No (measured).**
- On a rule's term (`irWIDE?` under `qTest isRule`): `term["min"]` and `term["max"]` read nothing, `listLengtH` 0,
  printDefinition prints `qTest compareTier irWIDE fill=blue kids any;` with no mark, dumpField shows none. The numbers
  are in the term's rule stuff, which no accessor reads (GroupFields has 51 built accessors; none reads rule stuff
  except `noLabeL`).
- On a term outside a rule (`qOpt compareTier irWIDE?;` in an ordinary registry): the `?` is taken without a word and
  **leaves nothing at all**. The define keeps a modifier only for a rule's term.

So ruling g (the leaf honours min) needs two things, both C++: the query's terms defined as a rule's are (so the `?` is
kept), and a read. The read is two cases in opDot's switch and two lines in GroupFields (`minimuM`, `maximuM`, or one
accessor each way), about 4 lines. Until then a kant matcher can only honour min written out as an attribute
(`irWIDE min=0`), which is what incant/kantInKant does.

Grammar and place: an accessor is read by `opDot` on both roads, in any body or at top level.

## 4. By tag, attribute or member alike

Forms used: `firstLight` (9 attributes: x y width height down fill font color looks; 4 members: heading words bar
inside; `bar` has attributes across, height and members space, ok) and a throwaway `dupF kind=1 other=2` with members
`kind="member"`, `row=1`, `row=2`. tabForm loaded beside it.

**How kant finds a child by tag today (measured, the same in an unmarked body and a marked one):**

| spelling | `heading` (a member) | `width` (an attribute) |
|---|---|---|
| `f["heading"]`, `f["width"]` | found | found, value 500 |
| `f =% "..."` | nothing | found |
| `f =/ "..."` | found | nothing |

So the subscript already is "by tag, attribute or member alike": it walks the field's children in order, then its
property list (read: GroupItem.get).

**When the tag is there twice (measured on dupF):** the subscript hands back the **first in list order**, and attributes
come before members: `dupF["kind"]` is the attribute (1), `dupF["row"]` the first row. `=/ "kind"` reads **nothing**:
it asks the first `kind`, sees an attribute, and stops; the member of that name is not reachable by any by-name read.

**Any child with that tag (ruled 08:42).** No by-name read walks them all. A plain `for grup in candidate;` with a tag
guard does: it found `row` 2 times. That is what the leaf in today's probes does: every child whose tag is the term's
is tried until the term's value check or inner query passes. It needs nothing new. (The guard is written
`gT := *grup.taG; if *gT != *qlTag; continue;`.)

**Cost (measured):** on a field with 2001 members, 20 walks with a tag guard took about 40 ms more than not walking:
about 2 ms a walk, 1 microsecond a child. 20 subscript reads of the last member took less than the run-to-run noise.
A leaf that walks costs children x terms a candidate; a leaf that subscripts first and walks only when the first hit
fails would cost almost nothing on fields with no repeated tag. Operators (79 candidates, 2 terms) ran in under the
noise either way.

## 5. A term that is itself a query

Written the way a form is, the term's own terms under it:

    qWin window
        bar across
            ok text border;

**Measured over FORMs (19 candidates), by a kant leaf that, for a term with children, tries each child of the candidate
with the term's tag and runs the term's own terms against that child's children:** 1 hit, **firstLight** (it is a window,
it has a bar that has across, and that bar has an ok with text and border). With `ok text nosuch` in place of the last
line: 0 hits. The leaf keeps the candidate holder and puts it back; it recursed two deep without trouble.

**Where the inner matches go.** Nowhere: the leaf answers a count and the result stays the flat list of source fields
(ruling c). To see what matched inside a hit, run the inner query on the hit, as Clay leaned. Measured in that shape:
`qButton text border onClick` run over firstLight's `bar` finds **ok** (2 candidates, 1 hit).

**"Any member matching qButton": a second thing, and it has a natural spelling.** The ruled reading is: the term's tag
names a child, and the term's own terms are matched inside that child. "Some child, whatever its tag, matches qButton"
names no child. A rule already has the form for it: a term that is the name of another rule. So a term whose name is
itself a field carrying the `isQuery` mark would mean "some child of the candidate matches that query". The two can be
told apart at build time (does the term's name resolve to a marked query?), and they collide only when a child is tagged
with a query's name. Not built, not measured as a term; for a ruling.

## 6. Slot words

Ruled: a term may be an accessor, so the matcher asks the field. Measured on three operators:

| word on the define line | accessor that answers | `>=` | `deref` | `ifThen` |
|---|---|---|---|---|
| `operateMethod=` | `isOperatoR` | 1 | 0 | 0 |
| `ruleMethod=` | `isMethoD` | 0 | 1 | 1 |
| `jitEmitter=` | **none** | | | |
| `parseAction=` | `hasNewParsE` (read: setParseAction raises it; not measured on an operator) | | | |

Missing: any accessor for the emitter slot; and **which** method or emitter is in a slot (no accessor hands back a
name, so `jitEmitter=jitEmitGE` as a valued term cannot be checked).

One more lack, measured: kant cannot read an accessor whose name it holds in a field. `o.*acc` is refused ("unary deref
on the right of a dot is never seen by opDot") and `o . acc` reads nothing. So a matcher cannot take a term tagged
`isOperatoR` and ask the candidate for it; it would have to spell each accessor out in an if chain, or be given one
small C++ read (an accessor by its number, which the GroupFields entry already carries).

## 7. The two matchers against rulings g, i, j, k (read only; neither changed)

| ruling | incant/kantInKant | Tony's scratch |
|---|---|---|
| g. the leaf honours min | **does**, but reads `min=` and `max=` attributes on the term, not `?` `+` `*` | reads the same attributes; hands back the count and the caller fails a 0, so an optional term **fails**: must compare the count with min |
| i. a valued term needs an equal value | compares texts; a valueless attribute's text is its own tag, so it fails unless the wanted value equals the tag: **must test that the attribute has a value first** | passes a valueless attribute (`if qaWant != 0 && datA != 0`): **must change** |
| j. queryCandidate returns its verdict; qcOut and qcC go | returns a label and puts the verdict in queryOK: **must change** | builds qcOut and qcC and returns nothing: **must change** |
| k. the request keeps query:= and source:=; the action is the query's own code | request is right; the action is `fire:=` on the query: **must change** | request is right; still reads `fire`: **must change** |
| h. a plain query returns every match | stops at the first unless `max=99`: **must change** | returns all: right |
| c. a flat list of the source fields | a label a candidate, with a holder a term: **must change** | flat: right |
| 08:36, by tag, attribute or member | attributes only | attributes only |
| a. terms written as a rule's | terms are the query's **members** | terms are the query's **attributes** |
| d, 08:42. the nested term | runs a whole query over the candidate's members (the "any member" reading) | broken as it stands (reads a name it never sets) |

Also read in scratch: `qTest compareTier jitEmitter;` has one term, not two: jitEmitter is a command word and is run,
not kept (fixit slotWordNotAnAttribute, ruled as 6).

## 8. What kant lacked while I looked (to add to kantInKant's list; the file is not changed)

- **A read of a term's min and max** (3). Already first on the list.
- **A modifier kept outside a rule**: `irWIDE?` in an ordinary registry leaves nothing, silently.
- **An accessor by a held name** (6): `o.*acc`.
- **A by-name read that reaches a member behind an attribute of the same tag**, or every child of a tag (4). A walk
  does it; no single read does.
- **Calling a rule's own code from kant with a label of the caller's making.** Naming a rule fires its parse, so if a
  query is a rule (to keep its modifiers), a kant runner cannot fire the query's `code={ }` by name (ruling k). Read,
  not measured.
- **Firing a BlocK that is held, not named.** Today's probe got round it by marking the query an action and calling it
  through a holder (`*qmQ()`); that works only while the query is not also a rule. Read, not measured the other way.
- **A method slot that calls a kant action** (2). The second method slot (parseMethod) is already on the list.

## What Tony must rule before a first build

1. Whether the matcher is named in the generated body (route B: no C++, measured) or set in setParse through
   parseAction (route A, ruling b as worded: about 55 lines of C++, section 2's five changes).
2. Whether the first build carries `?` `+` `*` at all, or comes without modifiers and gains them with the accessor.
3. Whether isQuery makes the field a rule (so its terms keep their modifiers), knowing a name that is a rule fires its
   text parse when called, or stays a plain attribute mark.
4. Whether the mark may hold the matcher (`isQuery:=queryLeaf`), or there is one matcher for every query.
5. Whether a generated query body is always `&&`, whatever mix of attributes and members its terms are written as.
6. Whether a term naming a marked query means "some child matches it" (section 5), or that waits.
7. For slot words: an accessor for the emitter slot and a read by held name (two small C++ pieces), or the matcher
   spells the three accessors out.
8. Where the query's action gets what it is handed: the flat list (ruling c), once, after the walk.

## The smallest first stroke that shows qTest matching on a real source

Route B, without modifiers, kant only. `qTest isQuery compareTier irWIDE;` in an ordinary registry (the word is the
mark). Three actions in incant/utilities or a file of their own: `queryBuild` (write the `&&` body from the query's
children, skipping the mark; compileIn; attach), `queryLeaf` (any child with the term's tag; value equal when the term
has one, and the child must have a value; a term with children runs its own terms inside that child), `runQuery`
(request with query:= and source:=; every member of the source tried; a flat list of the fields that matched handed
back). Rows: qTest over Operators finds the six by name, against a hand loop; a valued term no operator has finds
none; the nested window query finds firstLight in FORMs; an H7 with the value check out.

- **C++ lines expected: 0.**
- **Kant lines expected: about 70** (leaf 30, build 20, runner 20), plus the fixture.

With modifiers (ruling g) afterwards: about 20 lines of C++ (the isQuery command raising isRule and leaving the mark,
about 15; two accessor cases and two GroupFields lines, about 4), and the runner changed to fire a held BlocK.

Route A instead: about 55 lines of C++ (the command 15, a setParseWalk arm 3, a query leaf in place of parseAction 15,
a query root in place of parseRule 20, the accessors 4) and about 50 of kant.

## How it was measured

Five throwaway incantations outside the tree, each run once or twice on trunk at seal 583, bare build, and deleted with
the session: a query-shaped rule through `parser()` with the trace on; a coded rule as a term, to try to reach
parseAction; a query body built and run in kant over Operators, with the by-tag reads and duplicate tags; the nested
term over FORMs, the `?` outside a rule, and the cost on 2001 members; an accessor by held name. No form was shown and
`IncantForms/PDF/output.pdf` was not written.

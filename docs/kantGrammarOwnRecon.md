# kantGrammar's own bodies built on kantGrammar: step 0, read-only

SEQ 862 (assigned by Clod), 2026-12-10, kant. Clay's GO 1 of that morning (Tony's yes, 09:01). Nothing built, nothing wired,
nothing swapped in, nothing run; trunk unchanged. The picture this serves is in `IncantForms/WorkingOn/parked`, KANTGRAMMAR
ON ITS OWN GRAMMAR, THE TWO PASSES.

**In one line:** 7 of the 23 bodies build on kantGrammar as written; the other 16 are stopped by three spellings, and with
those three changed in scratch copies all 23 build.

## The count is 23, not 25

`incant/kantGrammar` holds 23 bodies written `code={`: 18 rule actions and 5 helpers (makeInstruct, makePrint, kgBindOne,
kgBindAction, kgBindAll). Seventeen more rules (WHILe, Do, If, the FOR and ITER family, BREAk, RETURn and the rest) carry
`ruleMethod=OPERATOr` and share OPERATOr's body; they have none of their own. "Twenty rule actions" in the milestone's
note was loose.

## How it was measured (kant, trunk at seal 592, the fleet binary, a bare build)

Each body was handed to `compileIn` with `rule := KantGrammar["STARt"]`, one process each, search list
`KantGrammar Grokking Utilities`, the way group 7 was first read. The owner was the one the warm-up at kantGrammar's foot
uses (a rule's CodE, an action itself), and the result was never attached. A body counts as built when `compileIn`
answers true AND `bodyRefused` reads 0 AND the probe reaches its sentinel.

Controls: a body holding `kpSq = kpX *;` is refused by name and reads `bodyRefused 1`; a field with no code reads NO CodE.
Then every top-level statement was built alone to find the first that fails, and the failing ones were re-run behind a
plain first statement (below, "An artifact").

## Per body

Lines are the body's lines in the file / those that are code (comment and blank lines out). "First failing" is verbatim.

| body | lines | builds | first statement that fails | why |
|---|---|---|---|---|
| makeInstruct | 9 / 9 | no | `instruct    +% *miOp;` (line 37) | B |
| makePrint | 33 / 29 | no | `instruct    +% *mpOp;` (line 71, inside `if mpCount == 3;`); then `miArgs      +% mpOp itemsMint;` (77) | B, A |
| INVOKEr | 29 / 24 | no | `instruct    +% *op;` (line 207, inside `if *INVOKEd.listLengtH;`) | B |
| STARt | 14 / 13 | no | `miArgs      +% op stmtsMint;` (230) | A |
| SHORTCUt | 7 / 7 | no | `miArgs      +% op scText;` (244) | A |
| PRINt | 5 / 5 | no | `mpArgs      +% stuff op;` (252) | A |
| STRINGXp | 6 / 6 | no | `mpArgs      +% stuff op sjBare;` (261) | A |
| LOOPRESTRICt | 4 / 4 | yes | | |
| FORWORd | 6 / 6 | yes | | |
| OPERATOr | 34 / 29 | no | `miArgs      +% opR armsMint;` (312) | A |
| SEARCh | 7 / 7 | no | `miArgs      +% op lMint;` (349) | A |
| DEBUg | 7 / 7 | no | `miArgs      +% op lMint;` (358) | A |
| SCOPEVALUe | 7 / 7 | no | `miArgs      +% op lMint;` (368) | A |
| SCOPEXp | 7 / 7 | no | `miArgs      +% op lMint;` (377) | A |
| CERr | 5 / 5 | no | `mpArgs      +% stuff op;` (385) | A |
| COUt | 5 / 5 | no | `mpArgs      +% stuff op;` (393) | A |
| BLOCk | 10 / 10 | no | `miArgs      +% op stmtsMint;` (406) | A |
| TOPSTATEMENt | 24 / 20 | yes | | |
| XPRESs | 5 / 4 | yes | | |
| EXPRESSIOn | 270 / 243 | no | `instruct    +% pfOp pfBase;` (490), in the 220-line `while cur.datA != 0;` | A, B, C |
| kgBindOne | 13 / 13 | yes | | |
| kgBindAction | 9 / 9 | yes | | |
| kgBindAll | 4 / 4 | yes | | |

For makeInstruct, makePrint, INVOKEr and EXPRESSIOn the build does not hand back at all: after the first refusal the
builder's own actions go on with an operand that is nothing and are refused at run (`REFUSED instruct -- Operator +% -- an
operand that is nothing`), which ends the probe's action. That is the first refusal's follow-on, not a fourth cause: with
the spelling changed it is gone.

## The three causes

**A. `f +% a b c`: one target, several operands.** 22 lines in 14 bodies (13 one-line `miArgs +% op x;` or `mpArgs +% stuff
op;`, and 9 in EXPRESSIOn, `instruct +% op target arg;` and its kin). The new road says `REFUSED +% -- a list of adjacent
operands is not built on the new road yet` (EXPRESSIOn's adjacentRefused; "parked, not forbidden", SEQ 467 and 468). On
the old road this is the list arm Tony ruled on 2026-10-22: each entry that is a holder is unwrapped one level.

**B. The name `instruct`.** The builder tells a built instruct from a field by its TAG reading `instruct`
(`if *target.taG == "instruct";`). kantGrammar's own working field is named `instruct`, so a line that names it as the
left of `+%` is read as "an instruct on the left" and refused: `REFUSED +% -- the left of +% is an instruct, not a field:
its op is tTopT`. Control: in a probe body `instruct +% *kpQ;` is refused and `kpInst +% *kpQ;` builds. 34 lines in
EXPRESSIOn name it, 5 in makeInstruct, 4 in makePrint, 5 in INVOKEr. Any user's body that names a field `instruct` meets
the same refusal today.

**C. The name `ADJACENt`, as a call's argument.** The same family as B: a call whose argument's tag reads `ADJACENt` is
taken for a run of operands. `opnd := copyOf(ADJACENt);` and `clear(ADJACENt);` in EXPRESSIOn are refused (`REFUSED call
-- a list of adjacent operands is not built on the new road yet`). `ADJACENt +% *cur;` builds. 7 lines name it.

B and C are one fault seen twice: the builder knows its own products by their tags, so it cannot read code that names
its own two working fields. It is the family lastREF and the query repair belong to (state in a shared named field).

## What hides behind them: nothing, by this measure

Scratch copies of each body, never written to the tree: A's lines split into one `+%` per operand, `instruct` changed to
another name, and for EXPRESSIOn `ADJACENt` changed too.

| changed | build clean |
|---|---|
| nothing | 7 of 23 |
| A only | 19 (the 7, and the twelve stopped by A alone) |
| B only | 9 (the 7, makeInstruct, INVOKEr) |
| A and B | 22 (all but EXPRESSIOn) |
| A, B and C | 23 |

This says the bodies BUILD. It does not say the scratch spellings mean the same: the split of A drops the list arm's
one-level unwrap, and a working field under another name hands back instructs under another tag. Neither was run.

## An artifact of reading one statement alone

A star-led statement built as the first thing in a source does not build (`*actionLabel := *built;`, `*lMint.methoD =
"aCTionSearch";`: `ERROR processCode: CodE parse failed`). That is fixit newRoadStarBeforeAnyAssign, already filed. Behind
one plain statement every one of them builds, and no body of the 23 opens with a star, so it stops none of them.

## The sort

**A respell both roads read (Clod's, later):**
- A, if it is to be a respell: `miArgs +% op; miArgs +% stmtsMint;` and so on. Each operand must be looked at once: a
  holder is written `*h` to keep the unwrap, a plain field stays plain. 22 lines.
- B and C, if they are to be respells: the two working fields take other names and each mint is tagged where it is made.
  The tags `instruct` and `ADJACENt` are what kantGrammar's own tests read, so the tags must
  stay; only the working fields' names would change. Not measured: how many readers lean on the working field's name.

**A cure in the language (a ruling for Tony, one at a time):**
1. A: does the new road build `f +% a b c` (the list arm, with its unwrap), or do kantGrammar's 22 lines get respelled?
2. B and C: does the builder go on telling an instruct and a run by tag (then the working fields are renamed, and a
   user's field named `instruct` stays refused), or does it tell them some other way?

**My call: a small stroke, not a campaign, for the building.** Two spellings and two names stop 16 bodies; nothing else
does. The campaign, if there is one, is after: step 2's rows (one body through pass two, the same chains), since pass two
is the first time these chains are RUN, and the three bodies the builder itself calls while it builds (makeInstruct,
makePrint, EXPRESSIOn) are swapped while in use.

**Not measured:** whether a body built this way makes the same chain as its old-road build (step 2); the kant jitter on
these bodies; `kantJitter`'s own bodies (not in the order).

**RULED (Tony, 2026-12-10; `IncantForms/WorkingOn/parked`, STEP 0's TWO RULINGS):** (1) 09:16, the 22 lines are respelled, one `+%` per operand; operators taking a list stay parked. His idea, docketed, not ruled: spread `f +% a b c` under the covers instead. (2) 09:17, the two working fields are renamed in kantGrammar's bodies, the tags kept; fixit `builderKnowsByTag` filed for the fault that stays. Step 1, the respells, comes after lastREF's step 1.

## Step 1, the respells: built on branch kg-respell (SEQ 867, 2026-12-11), not bought

- **A, done as ruled.** The 22 lines are one `+%` per operand. Which operands take a star was measured, not read: a
  witness line before each of the 22 printed each operand's isGrouP over 167 fixtures (190,543 readings). Every operand
  was a holder every time but `sjBare`, a plain count, which stays plain. Four lines no fixture reaches (SEARCh, DEBUg,
  and the subscript pair inside the prefix loop) were read by eye: the same holders as their measured twins.
- **B and C, done, with one thing the ruling did not know: a tag cannot be written in kant** (`x.taG = v` has no write
  case and is refused by name). So "each mint is tagged where it is made" is spelled `x := new("instruct"); *x = kgInst;`
  and, where the working field had been bound, `*x.methoD = "testOP";` after it (`=` carries no method). The same for the
  run: `opnd := new("ADJACENt"); *opnd = kgRun;`. The working fields are `kgInst` and `kgRun`. 14 mints.
- **Both roads.** Old road (the bodies that run today): the fleet reads as banked but for two re-pins by sentence, both
  expected: the jitter's walk line of OPERATOr's body is native 4, not 3 (one statement more), 36 rows; and a refused
  call's attach names `kgInst`, not `instruct`, 2 rows. New road: `incant/pop/kgOwnT`, this file's look kept as a
  fixture: 40 bodies seen, 40 built (the 23, and OPERATOr's once more for each of the 17 rules that share it).
- **Not measured, as before:** whether a body built on kantGrammar makes the same chain as its old-road build. That is
  step 2. Nothing is wired: the bodies that run are still the warm-up's, built on incant/grammar.


## Step 2, one body through pass two: read-only (SEQ 878, assigned by Clod, 2026-12-13)

Clay's GO 1 of 2026-12-13 10:04 (Tony's yes). Nothing built, nothing wired, nothing swapped in; trunk's code is
unchanged. Measured in kant with scratch probes, the fleet binary at seal 603, a bare build.

**In one line:** the two builds of XPRESs are not the same chain and cannot be: each road builds its own form. Statement
for statement they hold the same operators and the same operands in the same order.

### The body: XPRESs

Four code lines, the fewest of the seven with LOOPRESTRICt and kgBindAll. Picked over those two because it has no print
(the two roads build a print in very different ways), calls no helper, was not touched by the respells, and runs for
every expression statement of every new-road body, so when it is swapped it is the body with the most use.

    :actionLabel EXPRESSIOn;
    xi := **EXPRESSIOn;
    *actionLabel := *xi;
    return  *actionLabel;

### How it was read

(a) Pass one: the BlocK the warm-up attached under XPRESs's builtinActoR, printed with `labelSpans`; its expressions
are held, not listed, so their trees were read with the accumulator's own trace (`INCANT_ACCUM_TRACE=1`, the ACCUM TREE
lines). (b) Pass two: XPRESs's CodE handed to `compileIn` with `rule := KantGrammar["STARt"]`, as `kgOwnT` does
(`compileIn` 1, `bodyRefused` 0), the result printed with `labelSpans` and never attached. LOOPRESTRICt was printed the
same way as a second look; it reads the same story and is not written up.

### The two, side by side

| statement | pass one (old road) | pass two (new road) |
|---|---|---|
| wrapper | BlocK, one StatemenT per statement | BlocK holding `seq` and `blockStmts`, one instruct per statement |
| `:actionLabel EXPRESSIOn;` | StatemenT > scopeList (actionLabel, EXPRESSIOn) | instruct: `runRule`, SCOPEXp > scopeList (actionLabel, EXPRESSIOn) |
| `xi := **EXPRESSIOn;` | ExpressioN holding acA: xi, `:=`, acU (`*`, acU (`*`, EXPRESSIOn)) | instruct [4]: `:=`, xi, instruct (deref, instruct (deref, EXPRESSIOn)) |
| `*actionLabel := *xi;` | ExpressioN holding acA: acU (`*`, actionLabel), `:=`, acU (`*`, xi) | instruct [4]: `:=`, instruct (deref, actionLabel), instruct (deref, xi) |
| `return *actionLabel;` | StatemenT > BrancheS, ExpressioN holding acU (`*`, actionLabel) | instruct: `returnValue`, opArms > instruct (deref, actionLabel) |

### Every difference, and whether it changes what the body does

1. **The form.** Old road: operand, operator, operand, in tier nodes (acA an assign, acU a prefix), each run by its
   tier's executor. New road: operator first, then its operands, every node an instruct run by testOP. This is the
   two roads themselves. By reading it changes nothing: same operator, same operands, same order, in all three
   expressions.
2. **The star.** Old road: the Operators entry `*` in a prefix seat. New road: the entry `deref`. Both end in opDeref
   (`deref unary ruleMethod=opDeref` in incant/setup; the old road's prefix star, by reading). No change expected.
3. **The scope statement.** Old road: the statement itself. New road: a `runRule` instruct over a mint of the
   statement's label, which runs the same C++ scope method when the chain runs (kantGrammar's SCOPEXp, bridgeRun). The
   same method on the same list; when it runs is the same place in the body.
4. **The return.** Old road: a branch statement and its expression. New road: `returnValue` over its one arm. The 39
   marked bodies return this way today, but none of them is a RULE's action: a rule's action returning through
   `returnValue` has never run. This is the difference I would watch first.
5. **The number 4 on the two assign instructs.** EXPRESSIOn writes the tier number into an instruct it parks
   (`kgInst = kind;`, 4 is assign). It is on every new-road assign already. Not a difference in what runs.
6. **The wrapper** (`seq`, `blockStmts`). The new road's body is one seq instruct; `compileIn` binds its BlocK to testOP.
   As for every marked body.

Counted as noise: the lines `labelSpans` prints under an operator (assignTier, irCOUNT and the like). They are the
Operators entry's own members in incant/setup, the same entry on both roads, not part of the chain. No addresses print.

**NOT RUN.** Every "no change" above is by reading. Running the pass-two XPRESs means putting it where the warm-up's
sits, which is the swap this order leaves out. Two scratch tries at a twin rule (the same four lines on a rule of
another name, one bound from each road, both driven on `twX = 7 + 2;`) did not get as far as running either twin's
action, so they say nothing and are not evidence.

**No fixture row.** `labelSpans` walks into each operator's entry, so a pin of the pass-two tree would move whenever
incant/setup's operator attributes do. A row waits for a printer that stops at an operator (below).

### What "same chain" should mean (proposed, not ruled)

A pass-one body and a pass-two body will never print alike, for any of the 23. So the comparison has to be one of:

- **A. Same work.** A pass-two body is the same as its pass-one self when the chains IT BUILDS for other bodies are the
  same. For XPRESs: build the 39 marked bodies (and kantGrammar's own 23) once with the warm-up's XPRESs and once with
  the pass-two XPRESs in its place, in a scratch process, and compare the printed chains, which are both new-road chains
  and can match line for line. This is step 2 of the picture as first written ("same chains built for the 39").
  It needs the swap, in a scratch process only.
- **B. Same again.** Pass two read by pass two prints the same as pass two read by pass one. Both are new-road chains.
  This is step 4, the proof; it cannot be done for one body alone until that body is swapped.
- **C. Same statements.** The table above, done by a script for all 23: per statement, the operators and operands in
  order, each road's form flattened to one line. It never runs anything, so it cannot see difference 4.

My call: A, one body at a time, XPRESs first, in a scratch process; C is cheap and worth having beside it but is not
proof. Both want one small thing first: a chain printer that stops at an operator entry, so the print holds only the
chain. That printer is tok (a sibling of labelSpans in measure.twk), so it is a build and needs its own order.

## Step 2 continued: "same chain" ruled, and XPRESs through pass two (SEQ 879 and 880, 2026-12-13)

**RULED (Tony, 2026-12-13 10:16):** a pass-two body is the same as its pass-one self when the chains IT BUILDS for other
bodies are the same. The comparison of the two roads above (SEQ 878) was the wrong question; it stays as a record of
what each road builds.

**The printer (SEQ 879, bought, seal 604).** `chainSpans(x)` prints a built chain's own nodes only: an Operators entry
(op), any other registry's own entry (entry) and an action's local (local) are named, not walked, and print no value.
Fixture `incant/pop/chainSpansT`.

**In one line:** with the pass-two XPRESs in the warm-up's place, in a scratch process, all 81 bodies build the same
chains, byte for byte.

### What was run (kant; trunk at seal 604, a bare build; `incant/pop/kgSwapT`)

One file, run twice. The swapped run builds XPRESs's own CodE on kantGrammar's STARt and puts that chain into the BlocK
the warm-up bound under XPRESs (its content, then the method testOP). The plain run leaves the warm-up's. Each run then
builds 81 bodies with `compileIn` on STARt, attaches nothing, and prints every chain with `chainSpans`:

- kantGrammar's own: the 5 helpers and the 35 rules with a coded action (the 23 bodies, OPERATOr's once for each rule
  that shares it), 40;
- the marked bodies: 33 marked `newRoad` in incant/utilities and the 8 marked at kantGrammar's foot, 41. (The plan's
  count is 39 and showNow; the files hold 41 marks today. The difference was not chased.)

Nothing on disk is swapped: incant/kantGrammar still binds the warm-up's XPRESs.

### The result

| | plain run | swapped run |
|---|---|---|
| bodies seen / built | 81 / 81 | 81 / 81 |
| exit | 0 | 0 |
| XPRESs run from a new-road chain (the call witness) | 0 times | 1,677 times |
| the print | 37,146 lines, 36,766 of them chain lines | the same bytes |

**Differences: none.** Noise taken out before comparing, and why: the witness's own NEWROADCALL lines (they are the
measurement of which XPRESs ran), and the swapped run's section that prints XPRESs's bound BlocK before and after (the
plain run has no such section). Nothing else was filtered; stdout is the same too.

**The return.** XPRESs's `return *actionLabel;` is a `returnValue` instruct in a RULE's action, which had never run.
It ran, 1,677 times. Each time it handed back the rule's label holding the expression's instruct: no fire was refused
as "the rule ran off its end" (0 lines), and every expression statement in the 81 bodies reached its place in its
body's chain exactly as with the warm-up's XPRESs.

**Control, run:** a wrong XPRESs swapped in the same way (one star, `xi := *EXPRESSIOn;`) builds 21 of 81 and the print
differs in 48,110 lines. So the comparison does read what XPRESs hands back.

**Pinned:** pop.sh, kgSwapT KS-1 to KS-6.

**Not measured:** XPRESs built by a pass-two XPRESs (pass two read by pass two, step 4); any body but XPRESs; a show
with the swapped XPRESs (the PDF); the swap made at kantGrammar's foot, where it would live. The 81 chains are built
and printed, never run.

### Step 3, proposed, not ruled

The other 22 the same way, in the same file: a list of bodies to swap, one more each time, the print compared with the
plain run's after each. Order, smallest first and the builder's own three last: LOOPRESTRICt, FORWORd, then the small
rule actions (PRINt, CERr, COUt, SHORTCUt, STRINGXp, SEARCh, DEBUg, SCOPEXp, SCOPEVALUe, BLOCk, STARt), TOPSTATEMENt,
INVOKEr, OPERATOr, the kgBind three, then makePrint, makeInstruct, EXPRESSIOn. Three things to settle as it goes:

1. A body that the 81 builds never fire (LOOPRESTRICt and FORWORd only refuse; TOPSTATEMENt runs at a file's top level;
   the kgBind three run once at the foot) passes the comparison without having run. Each needs a row that fires it.
   The call witness says which ran.
2. makeInstruct, makePrint and EXPRESSIOn are in use while the swap itself builds. The swap puts new content into a
   BlocK that may be running.
3. Still a scratch process. Where pass two lives in kantGrammar, how it is switched on, and what a body that fails in
   pass two does are the picture's open questions and want rulings before anything is swapped on trunk.

## Step 3, the other 22: every body through pass two, scratch-only (SEQ 881, assigned by Clod, 2026-12-13)

Clay's GO 3 of 2026-12-13 10:55; Tony's three rulings of 10:55 (each of the bodies that never fire gets a row that fires
it; the builder's own three last, stop if one cannot be swapped safely; where pass two lives on trunk is not now).
Nothing swapped on trunk. No engine code changed.

**In one line:** all 23 bodies, each built on kantGrammar and put in the warm-up's place one more at a time, build the
same chains for the 82 bodies, byte for byte, at every one of the 23 stages; every one of them ran.

### What was run (kant; trunk after seal 604, a bare build)

Twenty-four runs of one file: the plain run, then 23 stages, stage k swapping the first k bodies of the order below
(XPRESs is stage 1, as in step 2). A swap is step 2's: the body's own CodE built on STARt, its chain put into the BlocK
the warm-up bound (content, then testOP). A later swap is built by the bodies already swapped, so the last stages are
partly pass two read by pass two. Each run then builds and prints 82 bodies (step 2's 81 and SWTWIn, a scratch rule)
and runs a firing section for the bodies those builds never reach. Each stage's print, whole, was compared with the
plain run's; stdout too.

The last stage is the fixture `incant/pop/kgSwapT` (rows KS-1 to KS-8). The 22 stages before it were run once and are
not pinned (23 more runs in the fleet).

### Body by body

"Ran" is the new-road call witness's count for that body in the last stage (the plain run reads 0 for every one).
At each stage the body added there ran in that stage.

| stage | body | pass two built / refused | ran | where it fires | difference |
|---|---|---|---|---|---|
| 1 | XPRESs | 1 / 0 | 2062 | the builds and the firing section | none |
| 2 | LOOPRESTRICt | 1 / 0 | 1 | the firing section only | none |
| 3 | FORWORd | 1 / 0 | 1 | the firing section only | none |
| 4 | PRINt | 1 / 0 | 1 | the builds | none |
| 5 | CERr | 1 / 0 | 92 | the builds and the firing section | none |
| 6 | COUt | 1 / 0 | 8 | the builds | none |
| 7 | SHORTCUt | 1 / 0 | 200 | the builds and the firing section | none |
| 8 | STRINGXp | 1 / 0 | 49 | the builds | none |
| 9 | SEARCh | 1 / 0 | 1 | the firing section only | none |
| 10 | DEBUg | 1 / 0 | 1 | the firing section only | none |
| 11 | SCOPEXp | 1 / 0 | 7 | the builds | none |
| 12 | SCOPEVALUe | 1 / 0 | 4 | the builds | none |
| 13 | BLOCk | 1 / 0 | 600 | the builds and the firing section | none |
| 14 | STARt | 1 / 0 | 95 | the builds and the firing section | none |
| 15 | TOPSTATEMENt | 1 / 0 | 2 | the firing section only | none |
| 16 | INVOKEr | 1 / 0 | 640 | the builds | none |
| 17 | OPERATOr | 1 / 0 | 1041 | the builds and the firing section (as CONTINUe 9, ELSEIf 9, FORATTRs 3, FORMEMBERs 7, FORWARd 12, If 805, RETURNVALUe 126, RETURn 26, WHILe 44) | none |
| 18 | kgBindAll | 1 / 0 | 1 | the firing section only | none |
| 19 | kgBindAction | 1 / 0 | 3 | the firing section only | none |
| 20 | kgBindOne | 1 / 0 | 68 | the firing section only | none |
| 21 | makePrint | 1 / 0 | 144 | the builds and the firing section | none |
| 22 | makeInstruct | 1 / 0 | 1976 | the builds and the firing section | none |
| 23 | EXPRESSIOn | 1 / 0 | 3270 | the builds and the firing section | none |

**Differences: none, at any stage.** 38,067 lines a run, 37,667 of them chain lines. Taken out before comparing, as in
step 2: the witness's NEWROADCALL lines and each swap's own before-and-after section.

OPERATOr's one body is shared by 17 rules; the witness names the rule that fired. Nine of the 17 fired (the table);
the other eight (Do, FORBACk, the ITER three, BREAk and the rest) hold the same BlocK and did not fire here.

### The ones that never fire in the builds (ruling 1)

Each is fired in the firing section, in the plain run and the swapped run alike, and what it did is read, not only that
it ran (rows KS-4, KS-7, KS-8):

- LOOPRESTRICt, FORWORd: a body with a trailing `attributes`, and one with `for bogus x in y;`, are built; each
  refuses by its own line.
- SEARCh, DEBUg (not on the list of six; they do not fire in the 82 builds either): a body with `search Utilities;`
  and one with `debug swLR;` are built.
- TOPSTATEMENt: `FILe("...")` reads two top-level statements; the first writes 5 into a field, the second prints it.
- kgBindAction: binds a scratch action (its BlocK is absent before, present after).
- kgBindAll, kgBindOne: `kgBindAll();` is called again; it walks KantGrammar and kgBindOne binds the one rule left
  unbound, SWTWIn (absent before, present after).

### The builder's own three (ruling 2)

makePrint, makeInstruct and EXPRESSIOn swapped with no trouble, and the reason is the place of the swap, not luck:
the new chain is built first, by the bodies as they stand, and the content is put in afterwards, between two
statements of the driving file, when no kantGrammar body is running. Nothing is ever swapped while it is in use. No
workaround was needed and none was made.

### What bears on where pass two lives (ruling 3; nothing here is decided)

- **At kantGrammar's foot, nothing of kantGrammar is running**, which is the condition the swap needs. A swap made
  from inside one of its own actions (kgBindOne swapping while EXPRESSIOn is on the stack) was not tried.
- **The old road's compile of a kant body failed for me with KantGrammar in the search list** (`ERROR processCode: CodE
  parse failed` at the body's first statement, in step 2's twin try). With the list reset, as it is at the foot, it
  compiles. Cause not isolated. It matters if pass one is ever re-run later than the foot.
- **Order did not matter here**: every prefix of this order gave the same chains. Other orders were not tried.
- **kgBindAction has no guard**: called again on a bound action it binds a second BlocK beside the first (kgBindOne
  skips a bound rule). Read from its code when kgBindAll was fired again; which of the two then runs was not read.
- **A failing body**: none failed, so what one does is still unmeasured. The swap as written keeps the pass-one
  BlocK when the pass-two build hands back false.
- **Exit status**: the fixture exits 4 only because it fires two refusals on purpose.

### Not measured

A show with the 23 swapped (the PDF, the 39 run and not only built); the kant jitter on the swapped bodies; pass two
read by a fully pass-two kantGrammar from a clean start (step 4: here the first swaps are built by pass-one bodies);
the swap at kantGrammar's foot itself; timing (what pass two adds to start-up).

## Step 4, pass two on trunk behind a switch: built on branch kg-pass-two (SEQ 883, assigned by Clod, 2026-12-14), not bought

Clay's GO 1 of 2026-12-14 09:55; Tony's three rulings of 09:52 (pass two in its own file, run at kantGrammar's foot after
the warm-up; one switch, off by default; a failing body is refused by name and keeps its pass-one chain). kant only:
no C++, no rebuild, canary 504.

**In one line:** with the switch on, from a clean start, all 23 bodies are swapped at kantGrammar's foot, and built
again by that grammar they print the same chains, byte for byte, as before and as step 3's last stage.

### What was built

- **`incant/kantPassTwo`** (73 live lines): `kpRule` and `kpAct` are step 3's swap (the body's own CodE built on STARt,
  the chain's content put into the BlocK the warm-up bound, then the method testOP); `kpAll` names the 23 in step 3's
  order. It guards itself by its mark in `loadedFiles`. Its actions live in Utilities and are read on incant/grammar.
- **The switch:** pROPERTIEs' `kgPassTwo`, 0 as shipped (incant/setup). Set `kgPassTwo = 1;` before utilities loads, as
  kantJit is set. One line at kantGrammar's foot, after `kgBindAll();`: `if kgPassTwo == 1;   include(kantPassTwo);`.
- **kgBindAction's guard** (step 3 (c)): it leaves an action that already carries a BlocK alone, as kgBindOne leaves a
  bound rule. Four lines. The swap never calls it.

### What was measured (the fleet binary, a bare build)

| | reads |
|---|---|
| the 23, four prints each (bound and fresh, before and after a second swap built wholly by pass-two bodies) | the same bytes, all 23 (P2-2) |
| the same against step 3's last stage (kgSwapT's swapped run) | the same bytes, all 23, kgSwapT's scratch rule SWTWIn taken out of its side (P2-3) |
| step 3's whole comparison with the swap made by the foot (82 bodies) | the same print but for 105 lines: the pass-two file's own five names where a chain lists Utilities' entries (P2-6) |
| every one of the 23 ran from its new-road chain | 23 of 23 by name (P2-5); switch off, none (KS-4) |
| show(firstLight), switch on, both shapes | the PDF the same bytes as with the switch off (formsPop, montyPassTwoT, montyPassTwoStartT) |
| a body broken on purpose (DEBUg's list line put back, a scratch copy) | `REFUSED DEBUg -- its body did not build on kantGrammar in pass two; it keeps the chain pass one built`; DEBUg runs from pass one, the rest from pass two, the run goes on, exit 4 (P2-8) |
| a second include of the file | builds nothing (P2-10) |
| the warm-up taken out, switch on | 23 refusals by name ("pass one bound no chain for it"), exit 4; it was exit 139 before the guard |
| start-up, `Start(); include(utilities); stop();`, best of 9 | 61 ms off, 89 ms on |
| H7, the file's `kpAll();` line out | P2-4 reads 0 witness lines in round 1; P2-5 reads 0 of 23 |

### The fleet

Switch off: pop.sh 4523 green (4511 and the 12 new rows), the bank's 63 red by name; ladder passed; formsPop 825
(822 and 3) with F-149; printPop passed; ddPop, decodePop and frontier as their captures.

Switch on (the default flipped in incant/setup for one run, then put back): 4459 green. 64 rows read red that are
green or differently red with it off, and one banked-red row reads green. A report, not a pin:

| rows | what | why |
|---|---|---|
| 44 | ruleDoorT 9, ruleExprT 8, ruleForT 12, ruleIfT 15: the "jitter rule walk" line | the rule door (C++) prints no walk line for a swapped body. What the rules answer did not move. Not in this stroke. |
| 1 | termCountT jitted, banked red | red both ways; its md5 differs |
| 10 | defineNotEndedT 9, iterOpT IO-8 | **exit 139.** A star handed nothing: testOP calls opDeref with a null. The old road refuses the same statement by name. It is the new road's fault, not pass two's: a plain newRoad body does it with the switch off (fixit newRoadStarOnNothingCrash). |
| 3 | sentinelT ST-2 (2), warmupT's ST-2 row | opRem's refusal needs the shared scratch field never written. It moves the same way with the switch OFF once any new-road body has run arithmetic (measured: reads 12). The warm-up's old caution. |
| 2 | warmupT WU-4, WU-H7 | the control takes the warm-up out; with the switch on pass two then refuses all 23 by name |
| 2 | kgSwapT KS-4, kgPassTwoT P2-6 | they are the switch-off siblings: their plain run is no longer plain |
| 2 | baselineTestsNew "runs" (exit 0, pinned 4), the newRoad-refused foot row | **BN-4, banked red, reads GREEN:** after parser(Start) a marked body builds, because kantGrammar's own actions are already chains. The refusal the two rows pin is gone. |

### Not as the ruling's letter, for Tony's word

- **The file missing.** R2 asks for a refusal by name and, by its example, a run that goes on. What happens: the include
  ends the run, exit 2, with the engine's line `getFile: could not open file: incant/kantPassTwo` (P2-9). kant cannot ask
  whether a file is there, so going on would be C++.
- **The switch set late.** It is read once, at kantGrammar's foot. Set after utilities has loaded it does nothing and
  nothing says so.

### Not measured

The kant jitter (kantJit) with the switch on; any order but step 3's; a swap made while a kantGrammar body is running;
what the rule door does with a swapped body beyond its missing walk line.

### What stands between this and the switch on by default

The star-on-nothing crash (10 rows; proposed cure in the fixit, one refusal in testOP, C++); the rule door on swapped
bodies (44 rows); opRem's scratch-field refusal (3 rows); then the rows that are the switch's own siblings get re-pinned.

## After step 4: the star on nothing refuses on the new road (SEQ 884, assigned by Clod, 2026-12-14), on branch star-nothing, not bought

Clay's GO 1 of 2026-12-14 10:38. The first of the three things that stand before kgPassTwo can be on by default.

**The cure:** two lines of tok in testOP (GroupActions.rtn, `nullDeref`), after the two followArgument lines: a unary
deref with neither operand returns the old road's refusal, word for word ("REFUSED deref -- a star on an operand that
is nothing -- the inner read yielded null (the accumulator candidate, SEQ 327 D3)"). The words fit: the refusal names
the operator, as the old road's does. Canary 504, no extern added.

**Rows:** the fixit newRoadStarOnNothingCrash came into the fleet as `incant/pop/starNothingT`, SN-1 (the old road),
SN-2 (a plain newRoad body, the switch off: the refusal, exit 4, the sentinel, neither body went on), SN-3 (the control:
a star on a holder that holds something still reads 7; two refusals in the run).
**H7** (the two lines out, retokked, rebuilt): after PIN 2 nothing, exit 139. Put back from git; the .mm read the
committed md5 and the fixture exit 4 again.

**Switch off:** pop.sh 4526 green (4523 and SN-1 to SN-3), the bank's 63 red by name; ladder passed; formsPop 825,
F-149; printPop passed; ddPop and frontier as their captures; decodePop as its capture but for the binary's date.

**Switch on, one run, a report:** 4472 green (it was 4459). The ten read as banked: iterOpT IO-8 `[4 |4 |4 |9 |] r1 ...
x4 s1`, defineNotEndedT exit 4 with its sentinel and all of NE-10 to NE-15 and both H7 rows green. 54 rows still move,
the same as before less the ten: the rule door's walk line 44; sentinelT ST-2 2 and warmupT's ST-2 row 1 (opRem's
scratch field); warmupT WU-4 and WU-H7 2; kgSwapT KS-4 and kgPassTwoT P2-6 2 (the switch's own siblings); termCountT's
banked-red md5 1; baselineTestsNew 2 (runs at exit 0, the refused-bodies foot row), with BN-4 reading green.

## What stands before kgPassTwo can be on by default: read-only (SEQ 887, assigned by Clod, 2026-12-15)

Clay's GO 1 of 2026-12-15 09:19 (Tony: "yes"). Nothing built, no branch. Measured in kant on trunk at seal 610 with the
fleet binary (a bare build, Dec 14 16:23); the fleet run in a clone outside Dropbox, the switch off and then flipped in
the clone's incant/setup: 4553 green off (trunk's number), 4500 on. 54 rows read red with it on that are green or
differently red with it off, the same 54 as seal 608, and BN-4 reads green.

**In one line:** neither group is pass two's fault. The rule door does compile the swapped chain and only its witness
line reads the wrong counters (one line of C++); opRem hands back the last arithmetic's answer on either road, with the
switch off too (four lines of C++).

### 1. The rule door's walk line on swapped bodies (44 rows)

**It is not (c).** With the switch on the door sees the swapped chain and compiles it. Read by keeping the door's
silenced compile output (INCANT_JITTER_ERR), ruleDoorT RD-1, `jitterRule(ITERATe);`:

| | switch off | switch on |
|---|---|---|
| what the rule answers | `1 2 3` | `1 2 3` |
| the exit report | `ITERBOTh built 1 fired 1` | `ITERBOTh built 1 fired 1` |
| the door's line | `jitter rule walk: ITERBOTh native 4 handed 8` | `jitter rule walk: ITERBOTh native 0 handed 0` |
| the walk that built it | the old road's (aCTionBlocK under jitting) | the new road's: `jitter walk: ITERBOTh walked 12 handed 8 native 4` |

So the line IS printed; the rows count lines carrying the pinned numbers and find none. Seal 608's "prints none" was
loose.

**Why.** A swapped body's BlocK is a chain bound to testOP. jitBuildFunction sees that (`chainWalk`,
jitEmitters.rtn:368) and builds it with jitWalkChain, the frozen C++ new-road walk, as it does a marked newRoad action
under `jitter;`. That walk keeps its own counters (gJitWalkNative, gJitWalkHanded) and its own witness line. The door's
line (jitterReady, jitEmitters.rtn:4701) prints the OLD walk's two counters (gJitOldNative, gJitOldHanded), which only
aCTionBlocK writes, so for a chain-walked body they stay at the 0 the build set. The chain walk's own witness goes to
the silenced stream and is lost.

**Which it is: (a), a small fault in the door's witness, and for one rule a re-pin on top.** A line reading
`native 0 handed 0` for a body that was compiled says something false, so re-pinning to it would pin a wrong reading:
the rows exist to show the compiled road did work (their own comment: compiled = interpreted alone would pass with the
interpreted road doing everything).

What the new road's walk counts for each body, switch on:

| rule (rows) | body | old walk, switch off | new-road walk, switch on |
|---|---|---|---|
| ITERATe's shapes (ruleDoorT 9), FORBACk / FORWARd (ruleForT 12), If (ruleIfT 15) | OPERATOr's | native 4 handed 8 | native 4 handed 8 |
| EXPRESSIOn (ruleExprT 8) | its own | native 8 handed 2 | native 3 handed 7 |

All 44 are walk-line rows. No value row, no stdout or stderr compare, no built / fired row moved in the four fixtures
(88 compiled-against-interpreted rows green with the switch on).

**Proposed cure, C++, 1 line:** at jitWalkChain's foot, beside its witness, copy its two counters into the two the door
prints (`gJitOldNative = gJitWalkNative; gJitOldHanded = gJitWalkHanded;`). Switch off nothing is expected to move: the
door's line is printed for opted rules only, and no row in pop.sh or the jit ladder pins a walk line at 0 (grepped). Switch on: the 36 OPERATOr rows read
as pinned again; the 8 ruleExprT rows read `native 3 handed 7` and are re-pinned by sentence in the stroke that flips
the default ("the count is the new road's walk of EXPRESSIOn's own body, which hands over more of it"). The option
with no C++ is to re-pin all 44 to `native 0 handed 0`; not proposed, for the reason above.
Directive anchors: none on jitWalkChain or jitterReady (grepped Directives/ and groupDirectives; processCode found
there as the control).

**Seen on the way, not chased:** the silenced compile of a swapped body prints `nextGroup: ERROR <name> does not contain
a list` lines (21 for OPERATOr's body, 158 for EXPRESSIOn's) and one JIT DEGRADE line ("a condition with no boolean
value"); the old walk printed 28 and 7 degrade lines and no nextGroup line. Nobody sees the stream. EXPRESSIOn through
the door goes from 8 native statements to 3; no speed was measured.

### 2. sentinelT ST-2 (3 rows): opRem's scratch field

**The field** is GroupRules' `tempField`, the one node every arithmetic operator answers in.
**The fault is a value left behind, and it is not about roads.** opRem (Instruct.rtn:1509) writes tempField only when
both operands are lawful, then decides whether it produced a value by asking `tempField.data`. Once any arithmetic
anywhere in the run has written a count or a number there, that test is true for good, and a `%` on operands it cannot
apply hands back the LAST computation's answer with no refusal, and the statement after it runs. Measured on sentinelT
with one line added before `stRun();`, the switch off:

| run before `stRead2 = 7 % stBag;` | ST-2 caller read (pinned 222) | statement after (pinned 0) | refused |
|---|---|---|---|
| nothing (the fixture as it is) | 222 | 0 | yes |
| an old-road action: `stK = 3 + 4;` | 7 | 1 | no |
| an old-road action: `stK = 3 * 4;` | 12 | 1 | no |
| a newRoad action: `stK = 3 + 4;` | 7 | 1 | no |
| a newRoad action: `stK = 3 * 4;` | 12 | 1 | no |
| a top-level statement: `stRead = 3 + 4;` | 7 | 1 | no |
| an old-road action: `stK = 9 % 4;` | 1 | 1 | no |

So "once any new-road body has done arithmetic" (step 4) was too narrow: any arithmetic does it. The fixture is green
today because nothing computes before it; pass two's bodies compute, and the warm-up's rule (no arithmetic) was a
caution around this, not a cure. opDiv, the minus, times and plus operators and the unary minus were cured of the same
thing at F-144 (SEQ 432, `ownWrite`: a local flag set by the operator's own write this call). opRem was not.

**Proposed cure, C++, 4 lines in opRem:** opDiv's shape. `int wrote = 0;`, braces around the write with `wrote = 1;`,
and the refusal asks `!wrote`. The compiled road calls this same function (jitEmitRem), so it is cured with it. No
kant cure exists: the operator is C++. Rows: with the switch on it moves back sentinelT's two ST-2 rows and warmupT's
ST-2 row; with it off nothing is expected to move (the fleet says at the build). No re-pin expected. A silent one
closes: `%` on operands it cannot take refuses every time. Directive anchors: none on opRem (same grep).

### 3. The cures side by side

| group | cure | size | moves back | re-pinned by sentence | anchors |
|---|---|---|---|---|---|
| the door's walk line | jitWalkChain hands its counts to the door's line | C++, 1 line | 36 (ruleDoorT 9, ruleForT 12, ruleIfT 15) | ruleExprT's 8, at the flip (native 3 handed 7) | none |
| opRem | its own write decides, as opDiv | C++, 4 lines | 3 (sentinelT ST-2 two, warmupT's ST-2 row) | none | none |

Both can be built and bought with the switch off: neither changes a row there.

### 4. What else must be true to turn it on by default (said, not chased)

- **The seven rows left are the switch's own bookkeeping**, re-pinned in the stroke that flips it: warmupT WU-4 and
  WU-H7 (their control takes the warm-up out, and pass two then refuses the 23 by name); kgSwapT KS-4 and kgPassTwoT
  P2-6 (the switch-off siblings: their plain run is no longer plain); termCountT's banked-red md5; baselineTestsNew's
  exit (0 where 4 is pinned) and the newRoad-refused foot row (9 lines where the bank has 10). BN-4 turns green and
  leaves the bank (63 becomes 62).
- **Start-up:** 61 ms off, 89 ms on (`Start(); include(utilities); stop();`, best of 9, step 4). Every run that loads
  utilities pays the 28 ms.
- **kantJit with the switch on:** not measured. The kant jitter would be handed chains built by pass-two bodies;
  step 4 showed those chains are the same bytes, which is likely enough and is not a run.
- **formsPop, the jit ladder, printPop, decodePop, ddPop and frontier with the switch on:** not run. Step 4 ran only
  formsPop's two pass-two rows (firstLight's PDF the same bytes).
- **The fixits that name pass one:** newRoadAfterParserStart is the fault BN-4 pins; with the switch on it reads cured.
  Whether the fixit retires is a ruling.
- **A body added to kantGrammar** must be named in kpAll (P2-0 fails until it is); that stays true.
- **What "on by default" does to the off road:** whether the switch stays as a way back, and whether a row keeps the
  off road pinned, is not ruled.

## The two cures: the door's walk line and opRem's own write (SEQ 888, assigned by Clod, 2026-12-15), on branch door-walk-oprem, not bought

Clay's GO 1 of 2026-12-15 09:38; Tony's rulings on SEQ 887 (yes to both; one branch, one commit per cure, one buy).

**Cure 1, the walk line** (32330c38; jitEmitters.rtn, `doorCounts`, one line of C++): jitWalkChain copies its two counts
into the two the rule door's line prints. With pass two on, ITERBOTh, FORWARd and If read `native 4 handed 8` again and
EXPRESSIOn reads `native 3 handed 7`; with it off every line reads as before.
**Cure 2, opRem** (93b90a7c; Instruct.rtn, `ownWrite`, four lines of tok): a local flag set at opRem's own write decides;
the refusal no longer asks tempField. Canary 508 for both, no extern added, the .h the same bytes; each retok changed
only its own lines in the .mm. Directive anchors: none on jitWalkChain, jitterReady or opRem.

**Rows (pop.sh, 9):**
- ruleDoorT PW-0 to PW-3, the switch set in the fixture's text: RD-1's statement interpreted and compiled reads 1 2 3;
  the door's line reads `ITERBOTh native 4 handed 8` and no line reads `native 0 handed 0`; the silenced compile's own
  witness says the new-road walk built it (the anti-vacuity row: there is no such line with the switch off);
  EXPRESSIOn's own body reads `native 3 handed 7`.
- sentinelT RM-1 to RM-5, sentinelT with one line added before its run: after an old-road `3 + 4`, a newRoad `3 + 4`
  and a top-level `3 + 4`, ST-2 reads 222, the statement after 0, one refusal; RM-4, a `%` it can apply still computes
  (`9 % 4` is 1); RM-5, the old compiled road (`jitter;`), pinned as read.
- **The compiled road, as asked:** a row reaches it, and it reads something of its own. Under `jitter;` the refusal is
  said, the store reads 0 and the statement after runs, with or without arithmetic before it. The cure reached it: on
  trunk the same run after a `3 * 4` reads 12 with no refusal, and with nothing before it reads the 0 it reads now.
  What is left (0 where the interpreter keeps 222, and the statement after running) is the compiled road's own and not
  this stroke's; pinned as read in RM-5 with the intended reading (222, 0) beside it.

**H7.** Cure 2: at the branch's first commit (cure 1 only, built), the three read 7 and the statement after ran.
Cure 1: trunk before the stroke, pass two on, reads `native 0 handed 0` (SEQ 887, and again on the trunk rebuild).

**Switch off, the checklist on the branch:** pop.sh 4562 green (4553 and the 9), the 63 red identical by name to
trunk's; ladder passed; formsPop 825, F-149; printPop passed; ddPop 5 green and 1 red; decodePop as its capture but for
the binary's date; frontier as its capture; output.pdf unchanged.

**Switch on, one run in a clone of the branch, a report:** 4548 green. 15 rows move where 54 did: ruleExprT's eight
walk-line rows (they read `native 3 handed 7`; re-pinned at the flip, by ruling), and the seven that are the switch's
bookkeeping (warmupT WU-4 and WU-H7, kgSwapT KS-4, kgPassTwoT P2-6, termCountT's banked-red md5, baselineTestsNew's exit
and the refused-bodies foot row). BN-4 reads green. The 36 door rows and the three ST-2 rows read as pinned.

## The flip: kgPassTwo on by default (SEQ 889, assigned by Clod, 2026-12-15), on branch kg-flip, not bought

Clay's GO 1 of 2026-12-15 10:00 (Tony's four rulings) and Tony's rulings a to d of 10:19 on the first report.

**What changed.** `incant/setup` ships `kgPassTwo=1`. No engine code: no retok, no rebuild, canary 508, no directive
anchor touched. `kgPassTwo = 0;` before utilities loads is the way back.

**The way back is kept running (ruling 2, ruling d).** kgSwapT's two runs carry `kgPassTwo = 0;` in their text, so
KS-1 to KS-5 and kgPassTwoT P2-6 read the off road with their pins unchanged. Two new rows say it as a pair: OFF, the
82 bodies build and none of the 23 ran from a new-road chain (0 witness lines); DEFAULT, the same file with no switch
line, all 23 by name ran from chains.

**Re-pinned by sentence (pop.sh).** ruleExprT's eight walk lines, native 8 handed 2 to native 3 handed 7.
baselineTestsNew's exit 4 to 0, and its two setFrame lines out of the refused-bodies bank (10 lines to 9). warmupT WU-4
runs with the switch off in its text (it asks about the warm-up); WU-H7's makeInstruct refusals 7 to 8, the eighth pass
two's own, with pass two's 23 by-name refusals counted beside it.

**termCountT, not bookkeeping (ruling a).** I had called its row a banked-red md5 at seal 608 and in SEQ 887; it was
green. With the old whole-program `jitter;` ahead of utilities, pass two does not build: 22 of the 23 bodies fail and
stay on pass one. The row is pinned as read (the extra refusals by name: BlocK 23, XPRESs 22, kgInst 8, miArgs 1; 22
CodE parse failed), the intended reading beside it. Fixit jitterFirstStopsPassTwo, Clod's lane. With the switch off
the same shape already refuses a newRoad body, so it is older than the flip and wider with it.

**newRoadAfterParserStart (ruling 3, ruling b): pass two hides it, it does not cure it.** With the switch on, an
old-road action reading `Operators.listLengtH` reads 79 before parser(Start) and nothing after it. kantGrammar's own
bodies no longer hit it, because their chains were built before parser(Start). BN-4 is green and left the bank (63 to
62); the fixit stays open, narrowed to kant code other than kantGrammar's own.

**formsPop (ruling c).** envT EN-1 and EN-6: the loaded list holds kantPassTwo. montyNewT is the default now, so its
witness names kantGrammar's own bodies. The three montyJit rows pin "no witness line names a compiled body" and
"witness lines, more than 0". With kantJit on, firstLight's PDF is the same bytes in all three.
**frontier:** one more `stop: ending input divert` line, the one more included file; its capture is re-banked.

**The checks, all with the switch on by default, on the branch:** pop.sh 4565 green, 62 red (trunk's 63 less BN-4, by
name); jit ladder passed; formsPop 825, F-149 as banked, output.pdf unchanged; printPop passed; decodePop as its
capture; ddPop 5 green 1 red; frontier as its new capture. The count: 4562 + BN-4 + the two way-back rows = 4565; the
15 re-pinned rows and termCountT's read green.

## Can the warm-up retire now that pass two is the default? Read-only (SEQ 894, assigned by Clod, 2026-12-16; Clay's GO 2 of 09:48)

**It can for the default road, with a small change to pass two, and it would save about 1 ms of 95. It cannot for the way back.** Nothing is built. Measured in scratch clones outside Dropbox, proven first (the clone's pop.sh equals the live one, row for row), the fleet binary.

### What the warm-up still does that pass two needs

One thing by design: pass two puts its chain in the place of the one the warm-up bound (kpRule and kpAct refuse a body with no BlocK: "pass one bound no chain for it"). It does not need the warm-up's chains to build with. A kantGrammar rule whose body is not built is read on incant/grammar at its first use, and kantPassTwo runs with Utilities the current registry, so makeInstruct, makePrint and the rest bind there as they do in the warm-up.

### What breaks

| the shape | pop.sh | what |
|---|---|---|
| the call line out, pass two as it is | 1,160 more red | all 23 swaps refuse by name, nothing is built, and every file that searches only its own registry is back to fixit newRoadBodyNeedsUtilities |
| the call out, pass two attaches its chain where none is bound | 9 more red | six are kgSwapT and kgPassTwoT P2-3: they run on the way back (`kgPassTwo = 0`), which has no bound bodies then. A newRoad body there refuses on makeInstruct when only its own registry is searched |
| the same, with `if kgPassTwo == 0;   kgBindAll();` at the foot | 4 more red; formsPop's rows and the jit ladder unmoved | kgOwnT KO-4 and two warmupT rows look for the line `kgBindAll();` and would be re-pinned; termCountT jitted, below |

In the last two shapes all 23 chains are built: 11 are read on incant/grammar first, because pass two's own reading fires them (XPRESs, CERr, SHORTCUt, SCOPEXp, BLOCk, STARt, INVOKEr, OPERATOr, makePrint, makeInstruct, EXPRESSIOn), and 12 never are. In the third, kgPassTwoT P2-3 says the chains are the same bytes as today's. One mark moves: two rules sharing an action (BREAk, RETURNVALUe) swap which of them carries isActioN; no row reads it.

The old whole-program jitter ahead of utilities (fixit jitterFirstStopsPassTwo) gets worse: 134 refusals where there are 57, and the newRoad body does not run and is not named, where today it is refused by name.

### What the way back needs

The warm-up, whole. So the line can become conditional, not go, for as long as `kgPassTwo = 0` is kept. If the way back retires, the warm-up goes with it, and so do kgBindAll, kgBindAction and kgBindOne (three of the 23), and kgSwapT's and warmupT's off-road rows.
One more thing the warm-up gives: a body that does not build in pass two keeps its pass-one chain (Tony's ruling 3 of step 4). Without it such a body is left unbound, and is read at its first use under whatever the caller searches. A cure is one line: kgBindOne or kgBindAction for that body, there.

### Where the start-up goes (median of 60 runs each, in ms, `Start(); include(utilities); stop();`)

| part | ms |
|---|---|
| Start() alone | 28 |
| utilities without kantGrammar | 13 |
| kantGrammar's text read | 14 |
| the warm-up | 8 |
| pass two | 32, of which EXPRESSIOn alone is 16 (325 of kantGrammar's 831 live lines) |
| today | 95 |
| the third shape above | 94 |

Dropping the warm-up saves 1 ms, not 8: pass two then reads the 11 bodies it needs itself, and they are the long ones.

### Proposed; 1 is RULED (Tony, 2026-12-16: "leave the warm-up in")

1. **Leave the warm-up in.** It costs about 1 ms, it is what the way back runs on, and it is the fallback when a body fails pass two.
2. **The time is in pass two**, and half of that in EXPRESSIOn. Saving the built chains (the docketed jitter-save gap filler is the same idea) is what would take off most of the 40 ms the two passes cost together.
3. **Retire the warm-up when the way back retires,** in one stroke, with pass two attaching as in the second shape and the one-line fallback.

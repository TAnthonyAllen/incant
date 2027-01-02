# The one-road census (2026-12-26, read-only; the road's step 4; Clay's GO 1, SEQ 942 assigned by Clod)

Trunk 4fe9a9f0 (seal 656). Nothing in the tree changed. Measured in a scratch clone (`~/Library/Caches/incantCensus`) with a
tap in its generated `GroupRules.mm` only: every body build, drive and push logged; then the three fleets run three times:
PLAIN (log only), TRY (every unmarked body built on kantGrammar first, silenced, then read on the old road as today) and
USE (a body that builds on kantGrammar is used: step 5 as it would be). 1,893 process runs in each pass.

## Summary

- **Step 5 is mostly there.** Of 1,868 distinct unmarked bodies the fleets build, **1,758 build on kantGrammar (94%) and 110 refuse.**
  Of the library's 58 unmarked bodies that the fleets reach, 54 build; the 4 that refuse are one spelling (a trailing `members`).
- **Building is not the cost; answering the same is.** Used, the built bodies turn **pop 4754 green to 4269** (92 more fixtures red),
  **the ladder 239 green to 52**, **formsPop 795 to 778**. Three causes carry almost all of it: the old C++ jit cannot compile a
  new-road body; nine fixtures crash (exit 139); bodies that push text to the old rules (`StatemenT()`) read differently.
- **The finding that needs a ruling: the old jit.** `jitter;` and `testing()` compile old-road bodies. Flip the default and the whole
  ladder and 31 jit fixtures in pop go red. The road retires the old jit AFTER incant/grammar; step 5 has to keep those bodies on
  the old road (a way back per body) or retire the ladder by mapping first.
- **My order of attack:** by groups, behind a switch that ships off, with an `oldRoad` mark as the way back. First stroke: the
  switch and the mark, about fifteen engine lines, no row moved.

## (1) What incant/grammar still reads (RUN: the PLAIN pass; READ where it says so)

| kind | count (run) |
|---|---|
| action bodies built on the old road, kantGrammar loaded, unmarked | 5,406 builds, **1,869 distinct bodies** (about 1,810 in fixtures, 58 in library files, split by name) |
| action bodies built before kantGrammar is loaded in that run (the bootstrap: kgBindAll, kgBindAction, kgBindOne, kgSayRoad, kpAll, kpGo, kpRule, kpAct) | 19,184 builds, **8 distinct**, every run |
| action bodies in runs that never load kantGrammar (Start-only: show, showCheckFiles, showLoadFiles and fixtures' own) | 984 builds, 63 distinct, 48 runs |
| rule actions (always the old road; step 7) | 6,920 builds, 152 distinct |
| for scale: bodies marked newRoad | 12,006 builds, 380 distinct |
| a file's top level: fixture and driver files | 2,613 pushes, **1,915 distinct files**, 6.5 MB |
| a file's top level: library files, each run: setup, stash, grammar, utilities, forms, kantGrammar; some runs: unitTests 868, generate 357, styles 11, directives 4, kantPassTwo 2 | 16,300 pushes |
| pushed text and text handed to an old rule by kant (`define` 31,678 drives, `StatemenT` 28,235, `Search` 4,455, `Start` 2,541) | about 67,000 drives |
| body drives: old `BlocK` 97,016; new `STARt` 73,751 | |
| the parser incantation's generated rules driven by name (NumbeR, QuotE, StringXP, ANYorNum, tsText and the rest) | about 420,000 drives |

READ, not run: `code={` in the live part of each library file: utilities 117 (all said newRoad by one line), kantJitter 36, generate 53
(reference only), unitTests 34, kantGrammar 24, setup 8, lookup 7, tutorial 7, the Windows forms 18 (draw's 3 marked), parser 4,
kantPassTwo 4, query 4 (marked). Fixtures: 480 files, 376 with a body, 2,474 bodies, 245 mark words.
The known three, as run: the parser incantation's four bodies build on kantGrammar in most runs and refuse in some (they are
among 11 bodies that built in one run and failed in another: the build depends on what the run loaded); kantJitter's own bodies
were reached unmarked twice only (both build); the bootstrap is the eight above, not three.

## (2) Step 5 tried in scratch

**Build:** 1,868 distinct bodies tried; 1,758 build, 110 refuse (5,396 builds: 5,058 and 338). The refusals, by spelling:

| count | the refusal | one example |
|---|---|---|
| 42 | a trailing `attributes` / `members` on a `for` (the filter goes before the cursor on the new road) | printDefinition, tsfCount, tsfLine (unitTests); a frameMembers body |
| 17 | a keyword inside an expression | kO1 (a generated case file) |
| 15 | the left of `=`, `+=`, `-=`, `*=`, `/=` is an instruct (a negate, a `<`, a `+`), not a field | vt1 (valueTargetT), ofAct (opEqFoldT) |
| 11 | a list of adjacent operands is not built on the new road yet | woAct (listOperandsT) |
| 8 | an operator takes two and was given one (`=`, `%`, `*`, `+`, `==`) | cfBad (compileFloorT), ttO1 (takesTwoT) |
| 5 | `If`: its EXPRESSIOn or its ELSe handed up nothing | aonWalkRules (anyOrNumT), esSemi (fixit elseSemicolonCrash) |
| 4 | the parse stopped with no word | cfAfter (compileFloorT) |
| 3 | a define in a body (refused on both roads) | dbOne (defineBodyT) |
| 5 | one each: an empty subscript; a < b < c; an operator in a prefix position; `+%` with an operand that is nothing; a rule-door line | oF, E2, UT, frStation1, ctReEmit |

All but 4 of the 110 are fixture bodies, and most of those fixtures ask about the refusal itself.

**Build and answer differently, as far as the fleets show** (USE against PLAIN; TRY against PLAIN is the noise of trying: 19 pop
rows, no forms or ladder row):

| what | rows |
|---|---|
| pop | 4754 green to 4269; fixtures with a red row 28 to 120 |
| the ladder | 239 green to 52; 120 red, the rest not reached. Every rung that compiles a body |
| formsPop | 795 to 778: refusalsT 14, windowGcT 4 (a crash) |
| printPop, decodePop | unmoved |

By cause, read off the rows, not chased:
1. **The old C++ jit on a new-road body**: the ladder, and 31 jit-named fixtures in pop (jitValueTargetT 26 rows and the rest).
2. **Crashes, exit 139**: exprPinT (102 rows), opMixT (34), numCompareT, baselineTests, baselineTestsNew, holdCallT, notifyT, warmupT,
   gcOffMainT, and windowGcT in forms. Each is a new-road defect to find before the flip.
3. **A body that hands text to an old rule** (`StatemenT()` after a push): redefineCodeT, defineKeepT (22), defineNotEndedT (18),
   attrEmptiedT, unknownNameT, refusalsT say "a rule called with no argument". It is step 6's matter met early.
4. **The roads differ on purpose or by a known gap**: loopAccessorT, shortCircT (69 rows: `false && X` as an assignment's right side
   reads differently, interpreted and compiled), replaceFlagT (`:%`), traitFlagsT, the kind tables. Each wants a look.

The PLAIN pass reads pop 4754 green and 64 red against the bank's 4759 and 59: the tap unbuffers stdout, which moves five rows.
The passes are compared with each other, not with the bank.

## (3) The spellings only one road takes

| spelling | old | new | my lean |
|---|---|---|---|
| `for x in y; members` (trailing filter) | takes | refuses, naming the cure | respell the kant: 42 bodies, 4 in the library |
| `f +% a b c`, a list of adjacent operands | takes (ruled, SEQ 399) | refuses | teach kantGrammar: it is a ruled spelling |
| a keyword form inside an expression | takes, by accident | refuses | leave refused; the fixtures that ask it go with the old road |
| `-x += 1`, `a < b += 1` (a write to an expression) | builds something | refuses | leave refused |
| an operator with one operand | varies | refuses by name | leave refused |
| `StatemenT();` on pushed text, called bare in a body | takes | builds, then refuses at run time | teach, at step 6, with the top level |
| `for members x in y`, `f()` with no argument, truth by value, a loop giving lastREF back | no | yes | nothing owed: the new road's own (READ from ergoCensus.md and the seals, not run today) |

## (4) The rows

| | pop (4,818 rows) | formsPop (796) | ladder (239) |
|---|---|---|---|
| rows whose label names the old road | 551 | 3 | not counted (3 script lines) |
| of them, naming both roads ("old = new") | 131, in 39 fixtures | 4 | not counted |
| at step 5, with the way back | they stay: 526 of the 551 stayed green in USE because their fixtures put the body on its road themselves | stay | all stay only if compiled bodies keep the old road |
| at step 5, re-pinned or cured | about 485 rows in 92 fixtures move if nothing is done; with the old jit's bodies kept back and the crashes cured, my GUESS, not measured, is under 150 rows in about 40 fixtures, re-pinned by sentence or given the way back | 17 | 0 |
| at step 6 | the six pushed-text fixtures above, and every fixture's own top level (1,915 files) | refusalsT | 0 |
| go at step 8 | the 551, the 13 milestone rows' kin, the twins left | 3 | the ladder, with the old jit |

The 13 "new road PDF = old road PDF" milestone rows went with the sweep (seal 654); none is left to count.

## (5) My order of attack for step 5

1. **The switch and the way back** (first stroke, small): a pROPERTIEs word, off as shipped; on, an unmarked body is read on
   kantGrammar once kantGrammar is loaded; a body marked `oldRoad` stays, and so does a body handed to the old jit. A refusal names
   the action, with no fallback (Tony's ruling of 2026-11-20 for marked bodies). About fifteen lines in processCode; rows: the
   switch off moves nothing; one fixture for on, off and the mark.
2. **The crashes**, one stroke each or together: nine fixtures, new-road defects, cured on the new road (the freeze allows it).
3. **The library**: respell the four trailing-`members` bodies; then unitTests, generate's readers, the Windows forms, tutorial, by
   one say each (`kgSayRoad`), as utilities was done.
4. **The fixtures by cause**: the old-road-question fixtures take the `oldRoad` mark (they go at step 8); the rest are re-pinned by
   sentence, a cause at a time.
5. **Turn the switch on by default**; the mark's reader and the newRoad marks retire.

Not one flip: 92 fixtures would move at once with four causes mixed. The way back at every stage is the switch.

**Open, for Tony and Clay:** the old jit. Keep compiled bodies on the old road until the jitter's turn (then incant/grammar
cannot retire at step 8 while the ladder stands), or retire the ladder by mapping before step 8.
**RULED 2026-12-26 11:03, before** (Tony, "yes" to Clay's lean): the old C++ jit retires BEFORE incant/grammar, by mapping, as
step 7b; during step 5 a body handed to the old jit stays on the old road. The map starts from keep (`IncantForms/WorkingOn/parked`).

## How it was measured

The tap: `censusPatch.py` on the clone's `GroupRules.mm` (processCode, driveStep, pushInput, runRefused), armed by
`INCANT_CENSUS`. A tried build is silenced (stdout and stderr to a file, the refused mark and the rEFUSALs registry put back).
What it does not cover: `compileIn` called from kant (counted as drives only); a body no fleet reaches; names a failed try may
have left in an action. The clone and the logs are scratch and are not kept.

## (6) Stroke 1 measured: the switch on, the old jit's bodies kept back (2026-12-27, branch one-road-switch; Clay's GO 1)

Scratch: `oneRoad=1` written into `incant/setup` for the runs and put back; the three fleets once; then every file in
`incant/pop` and `incant/pop/jit` (577) run once with the switch on and once off, exits and stderr kept.
Unlike the census's USE pass, a body that does not build REFUSES here (no fallback), so the refusing bodies count too.

| | off (as shipped) | on |
|---|---|---|
| pop | 4767 green, 59 red | 4495 green, 330 red: **271 rows in about 80 fixtures** (three are oneRoadT's own switch-off rows) |
| the ladder | 239 green | 237 green, 2 red (JPl: its body `jitJPlI` is a list of adjacent operands, refused) |
| formsPop | 806 green, 1 red | 693 green, 114 red: **113 rows in 31 fixtures** |

My guess of under 150 pop rows was wrong: it left out the bodies that refuse.

**The crashes are one fault, and the way back removes it.** None of the census's crashing fixtures crashes now. In the
577-file sweep the only exits 134 and 139 are gcOffMainT and xpLocT, which read the same with the switch off. The
fault was the old C++ jit handed a new-road body: with the two old-jit tests taken out of processCode (oneRoadT's
H7), `testing()` on a switched body ends exit 139. One crash is left, of another kind: warmupT WU-4's control, a scratch
kantGrammar WITHOUT its warm-up call, ends exit 139 with the switch on. Not looked into; no shipped file is in that state.

**What moves the rows, by the sweep** (38 files change exit: 35 from 0 to 4, upToSetT 0 to 3, dotChainT and refuseLastT 4 to 0):
- **Three library bodies refuse, all in incant/unitTests, all a trailing members / attributes on a for**: printDefinition
  (in 76 runs), tsfLine (51), tsfCount (4). 21 fixtures refuse on these alone (baselineTests, baselineTestsNew, descT,
  drawFieldsT, frameStoreT, layoutQuietT, lookCopyT, replaceFlagT, resizeT, resizeLightT, shadowT, starTwoT and others).
- **73 fixture bodies refuse** (42 files): a trailing members / attributes 30, a keyword inside an expression 11, a list of
  adjacent operands 6, the left of an assignment is an instruct 9, an operator given one operand 7, `If` handed nothing 4,
  one each for the rest. Section (2)'s table, smaller.
- **Bodies that build and answer differently**: pushed text handed to `StatemenT()` (defineKeepT 22 rows, defineNotEndedT 18,
  redefineCodeT 12, attrEmptiedT 10, unknownNameT, redefineLocalsT, defineBodyT, collectStmtT: "a rule called with no
  argument"); and the roads' own differences (dotChainT's `a.*b`, refuseLastT's three old-road refusals, callTruthT,
  ruleResultT, ifElseShapeT, loopAccessorT, valueTargetT, sayRoadT, the kind tables).

## (7) Stroke 2 measured: unitTests onto the new road (2026-12-27, branch unittests-newroad; Clay's GO 1 of 09:25)

**How the three bodies get there with the switch off: the mark, by hand** (`printDefinition newRoad code={`, tsfCount, tsfLine),
not a say and not a both-roads spelling. A say (kgSayRoad) is not there yet where unitTests loads before utilities; a
both-roads spelling would be a plain `for` with a test inside, less plain than what is there. The mark is read at the first
call, so load order is no matter. **Measured cost, switch off: no row moves** in pop, the ladder or formsPop (the five pop
files that include unitTests with neither utilities nor kantGrammar never call the three; no jit row moved).

**Switch on, the fleets once and the 577-file sweep again:**

| | stroke 1 | stroke 2 |
|---|---|---|
| pop rows that move | 271 | **244** |
| formsPop | 113 | **66** |
| the ladder | 2 | 2 |

Of the 21 fixtures that refused on the library alone, **20 are back**; replaceFlagT still moves (it answers differently).
No library body refuses now. No new crash (the same two exits, 134 and 139, on and off).

**The rows that still move, by cause** (a fixture is placed by what its own stderr says in the sweep; counts are rows):

| cause | pop rows (fixtures) | formsPop rows (fixtures) |
|---|---|---|
| pushed text handed to `StatemenT()`: "a rule called with no argument" (step 6 met early) | 82 (10): defineKeepT 22, defineNotEndedT 18, redefineCodeT 12, attrEmptiedT 10, unknownNameT 5, defineBodyT 5, heldFieldEndT 3, upToSetT 3, redefineLocalsT 3, attrEmptiedKT 1 | 14 (1): refusalsT |
| a fixture body refuses: a trailing members / attributes on a for (30 bodies) | 26 (8): noRoomT 8, forMembersT 6, and six with 2 | 49 (11): pourMembersT 10, rowRecordT 7, climbT 7, clickKeysT, layOrderT, mergeNoListT, pourEmptyT, pourDeriveT 4 each, envT 2, noRoomT 2, pourT 1 |
| a fixture body refuses: a keyword inside an expression (11 bodies) | 20 (6): kindLiftT 9, kindJ1T 5, ctlStampT 2, iterT1m 2, iterT1, iterT3 | |
| a fixture body refuses: the left of an assignment is an instruct (9) | 15 (3): valueTargetT 8, opEqFoldT 5, refuseScopeT 2 | |
| a fixture body refuses: a list of adjacent operands (6) | 6 (2): exprPinT 4, postfixT 2; and the ladder's 2 (JPl) | |
| a fixture body refuses: an operator given one operand (7) | 6 (3): takesTwoT 3, compileFloorT 2, percentT 1 | |
| a fixture body refuses: If handed up nothing (4); others, one each (6) | 6 (4): queryT 3, chainTruthT, emptyCallT, unaryNoTargetT | |
| builds and answers differently, or not placed by the sweep | 80 (43): reference 6, loopAccessorT 5, replaceFlagT 5, plusUnwrapT 4, traitFlagsT 4, callTruthT 3, dotChain 3, refuseLastT 3, warmupT 3, the rest 1 or 2 | 3 (1): cheatShow |
| oneRoadT's own switch-off rows | 3 | |

The last-but-one line is the one not read: 43 fixtures with a row or two each. Four pop rows are not printed at all with
the switch on (iterT3's exit row, the short-circuit pair, a dot row, the marked-bodies foot).

**shortCircT does not move** (86 rows green on and off). The census's 69 were the old jit: the file calls `jitter;` or
`testing()` 43 times, and those bodies are kept back now.

**The hole** (a body first called plainly, switch on, then met by the old jit): it does NOT end at exit 139. Measured:
after `jitter;` the old jit says `=== jitter: X NOT JITTABLE (compile returned -2) -- it runs interpreted from now on ===`
and the answers are right; as a callee of a `testing()`'d body it is a named degrade line ("a call of a new-road action
from an old-road body") and its statement runs at run time, right answer. The 139 in oneRoadT's H7 is a body built on
kantGrammar DURING the old jit's walk, which the way back prevents. So a refusal by name is already there and costs nothing.

Left as found, Tony's: IncantForms/Windows/tree has two trailing-members loops (lines 110 and 127).

## (8) Stroke 3, part 1: the fixtures that build and answer differently, placed (2026-12-28, read-only; Clay's GO 1 of 10:45; SEQ 949 assigned by Clod)

Trunk dfcdbb44. Nothing in the tree changed. Measured in two scratch overlays of the tree (every file a link, `incant/setup`
a copy with `oneRoad=1` in one and as shipped in the other), pop once in each with every row's files kept: **off 4768 green
and 59 red, as banked; on 4527 green and 299 red**, the same 244 rows as section 7. Then each fixture below run both ways
and read, with a small probe where the cause was not plain. A probe marked "as shipped" ran with the switch OFF in a body
marked newRoad: what it shows is true on trunk today.

**The letters:** A, a new-road defect; B, a difference already ruled; C, a row that asks about the old road (it takes
oldRoad and goes at step 8); D, a difference nobody has ruled.

**The count, by fixture file: A 7, B 5, C 15, D 10; five more are not their own difference** (three follow another cause,
two never moved). Section 7 said 43: its list went by the first word of a row's label, so dotChainT counted twice.

### A: new-road defects (named, not cured)

| defect | fixtures (rows) | what was read |
|---|---|---|
| **A1. `&&` and `||` do not skip their right side.** | shortCircuitT (1; the "short-circuit" pair, not printed) | As shipped: `if f && loud();` with f 0 runs loud; `if t || loud();` runs loud; `if f && ++n;` bumps n; `if f && bag.noSuch.deeper;` refuses on the right side. The same in a `while` and on the right of `=`. The old road skips. No fleet row asks the new road this: shortCircT's bodies are all unmarked. incant/utilities has no line with a call after `&&` or `||`. |
| **A2. A field flagged `isList` that holds no list.** | replaceFlagT (5), flagNearT (1) | `twoAttrs isList;` then `twoAttrs +% copyOf(vv);` in a body: "nextGroup: ERROR twoAttrs does not contain a list", then REFUSED vv, Operator +%, an operand that is nothing; the action ends there. Without the flag the same line works. `l := cD.listLengtH;` on such a field reads 20 where the old road reads 0. |
| **A3. `return argument;` hands back a field named argument, not the caller's field.** | prefixDotT (2), argWriteT (1), and two of loopAccessorT's five rows | As shipped: `-echo(pw).seven` refuses "instruct has no part named seven"; `@echo(x)` reads "argument"; `r = read(holder);` reads the held field's name with no value. The old road reads -7, x's own tag, 99. |
| **A4. `a.*b` says nothing.** | dotChainT (4: DC-9's three and "runs") | The old road refuses it by name (the ruling of 2026-09-17: write `a[*b]`). The new road builds it, reads nothing, prints the receiver's own name, exit 0. |
| **A5. A kantGrammar without its warm-up call ends at exit 139 with the switch on.** | warmupT (3) | The control only (WU-4, WU-H7): a scratch kantGrammar with the warm-up call taken out. With the switch off it refuses by name, exit 4. No shipped file is in that state. Not looked into further. |

### B: already ruled

| fixture (rows) | the ruling | one line |
|---|---|---|
| plusUnwrapT (4) | Tony, 2026-12-19, seal 625: operands side by side under `+%`, "no hidden unwrap" | The old road's list arm unwraps a holder one level (SEQ 399); the new road attaches the holder, and the star is written out. |
| traitFlagsT (4) | Tony, 2026-12-23, seal 647: a holder is true while it holds something | `tfA := hasAttributeS; if tfA;` is always true now; the fixture wants `*tfA` or the test written straight. |
| clearHolderT (2) | SEQ 561 R3, 2026-11-08: `clear(h)` empties the holder | The rows pin the old road's "today: target emptied"; the new road does what the rule says. |
| baselineTestsNew (2), and baselineTests' formatTest row | Tony, 2026-11-18 (docs/fixIts.md, the format question): a body takes the format FIRST | unitTests' formatTest is written format-after; on the new road `#12s` pads the item after it. |
| retProbe (1; the "bare return" row) | A3 of SEQ 509: a bare return hands back nothing | The row pins the old road handing back the statement before (44). |

### C: the row asks about the old road

| fixture (rows) | one line |
|---|---|
| loopAccessorT (5) | One body written twice, O unmarked and N marked; three rows compare them. The other two are A3 (its helper laEcho is `return argument;`). |
| callTruthT (3), ruleResultT (2), ifElseShapeT (1), holdCallT (1), listOperandsT (1) | Each row is labelled old road and pins the old road's answer beside a new-road twin that is green. |
| kwExprT (2) | KO-2 pins the old road's parse failure on a keyword inside an expression; the new road refuses it by name. |
| whileOpT, ifOpT, forOpT, doOpT (1 each) | The control "the old road's WhilE, a refused body in an action" (`qa qb + 1`): refused naming xl1. The new road refuses the body by name instead. |
| unaryClassT (1) | Its body holds two prefixes on one name, an old-road question (bear-trap 52); the new road refuses the body (a list of adjacent operands). |
| kgSwapT (2) | Counts new-road call lines in a run it expects to have none; with the switch on every body is one. |
| emptyStaysT (1) | ES-5 is the old C++ jit's answer (its two bodies are no longer handed to it); goes at step 7b. |
| ruleExprT (1) | RE-6 counts EXPRESSIOn's fires, 2; its helper fId is read on kantGrammar now, so 3. The value is the same. Re-pinned by a sentence at the flip, or fId takes oldRoad. |

### D: not ruled (both answers, and my lean)

| | fixtures (rows) | old road | new road | my lean |
|---|---|---|---|---|
| **D1.** `if x["name"];` where what is found is a registry's entry or an action's local, with no value | reference (6), newLocalT (2), compileInT (1) | true: it is there | false: it holds nothing (truthT 4b, pinned as read) | TRUE. A subscript in an if asks "is it there". The reference table prints 1 row of 33 otherwise. |
| **D2.** a holder handed to a call (`dumpField(h)`) or returned (`return h;`) | ruleThisT (1), ruleReturnT (1), newReturnKindT (1) | what it holds | the holder itself | Keep the new road's (the star law: write `*h`), once A3 is cured. |
| **D3.** a lookup that finds nothing, printed | dotNameT (1), pointerT (1) | prints 0 | prints nothing | Keep the new road's. |
| **D4.** `if x; ;` `while x; ;` `do; while x;` (no statement) | refuseLastT (3) | refuses by name, exit 4 (seal 635) | runs, says nothing, exit 0 | The new road refuses too. |
| **D5.** `++x` as a print item (`print a, ++x, ++x:;`) | baselineTests (2; with formatTest above) | bumps x and prints it (4 5) | reads the two signs as print's indent, prints x as it was (3 3), and leaves the indent two deeper for the rest of the run | The new road bumps, or refuses; it does not indent. |

### Not their own difference

| fixture (rows) | why |
|---|---|
| scopeValueNewT (2) | Compared line by line with scopeValueT, whose body refuses on a trailing members. Back with part 2. |
| the marked-bodies foot (1) | Follows sayRoadT's refusing body (a trailing members). Back with part 2. |
| collectStmtT (1) | Pushed text handed to `StatemenT()`: step 6's. |
| acceptStartT (1), chanT (1) | Never moved. Their labels carry a number that differs from run to run (an address; a count of binds). |
| cheatShow (formsPop, 3) | Its own body frameMembers is a trailing members: one more fixture for part 2. |

**The four pop rows not printed with the switch on:** iterT3's exit row (its body refuses: a keyword inside an expression),
the short-circuit pair (A1), the dot row (D3), the marked-bodies foot (above).

## (9) Stroke 3, part 2: the trailing members / attributes in fixture bodies (2026-12-28; branch `fixtures-members`, not bought)

**Respelled (`for members x in y;`) and marked newRoad: 14 files, 21 bodies, 23 loops.** clickKeysT (ckTracks, plWalk), climbT
(climb), envT (envList), kgOnceT (koLoaded), layOrderT (loDump, loFindNth, loFillSay), mergeNoListT (mnKids), noRoomT (nrLine),
pourDeriveT (pdDefn), pourEmptyT (peSay, peFill), pourMembersT (pmWalk, pmOrder), pourT (ptDefCount), registryHomeT (rhCount),
rowRecordT (rrRowsIn, rrFindNth, rrSameIn), and IncantForms/WorkingOn/cheat (frameMembers, three loops; cheatShow's rows).

**The question is the old spelling: marked oldRoad, not respelled (5 fixtures, 7 bodies).** bareAccessorT (baWalkO, the old-road
twin of baWalkN), scopeValueT (viaCursor, the old-road half that scopeValueNewT is compared with), newRoadMarkT (nmBadOld, the
unmarked control), sayRoadT (srBuilt and srLate, "built on the old road" and "defined after the say"), forMembersT (its two
oracle bodies, renamed fmOld and fmOldAttrs: they were named oldRoad and oldRoadAttrs, and the mark is that word).

**Left as they are, on purpose.** Bodies whose row is the REFUSAL of the trailing spelling: forMembersT's trailing (FM-9),
newRoadMarkT's nmBad, sayRoadT's srBad. oneRoadT, oneRoadStartT and kgSwapT: the switch's own fixtures. describeT and lateAttrT
do not load kantGrammar, so the switch does not reach them; they did not move and wait for step 8.

**Switch off (the tree, the branch): pop 4768 green and 59 red, formsPop 819 green and 1 red. No row moves and no pin changed.**
(Two labels carry a number that changes by itself: an address, and the count of fixture names.)

**Switch on, in scratch, the fleets once:**

| | stroke 2 | now |
|---|---|---|
| pop rows that move | 244 | 221 |
| formsPop rows that move | 66 | 20 |
| ladder rows that move | 2 | 2 |

Fewer pop rows went than section 7's 75 because the five oldRoad fixtures and the three refusal bodies were never going to
move, and some of the 75 were counted under two causes.

**By cause, pop's 221:** a define inside an action (defineKeepT 22, defineNotEndedT 18, redefineCodeT 12, defineBodyT 5,
redefineLocalsT 3 and kin: the "other refusing bodies", about 120 rows with attrEmptiedT, kindLiftT, valueTargetT, optFlagsT,
unknownNameT, opEqFoldT, kindJ1T, exprPinT); section 8's A, B, C and D fixtures (about 75 rows); the switch's own fixtures
(oneRoadT 3, kgSwapT 2, sayRoadT's control 1); pushed text (collectStmtT 1).
**formsPop's 20:** refusalsT 14 (a define inside an action); pourMembersT 6, a body I did not own: `makeFieldList` in
IncantForms/WorkingOn/delimitedData is a LIBRARY body with a trailing members (not a fixture, so not respelled here).
**The ladder's 2:** JPl, as stroke 2.

## (10) A1 cured on the new road: && and || skip their right side (2026-12-28; branch `logic-skip`; Clay's GO 1 of 11:25; SEQ 950 assigned by Clod)

**One seat, in the ops; none in the builder.** `testOP` (GroupActions.rtn, `logicSkip`) used to run an instruct's right
operand before it looked at the op. For `&&` and `||` it now waits: the left runs, its truth (truthByValue, unchanged) is
read, and the right is run only if `&&` saw true or `||` saw false. The answer when both run is what it was.

**Rows:** `incant/pop/logicSkipT`, 33 shapes, each written on both roads and run again after `jitter;`: if, while,
do ... while, the right of =, an argument, inside a for, a print item, the two chains and the two mixed, a `++` and a lookup
past a miss on the right. All agree: old road, new road, new road compiled. 15 pop rows (4783 green, 59 red).
**H7:** on trunk's sealed binary, without the cure, the twelve value rows are all red.
**The kant jitter:** it never builds `&&` or `||` natively (its native expressions are + - * /); the statement is run by
testOP inside the compiled body, so it takes the cure with no change. 31 of the fixture's 33 bodies were built; two (a lookup
two parts deep) were handed back whole by name, and answer the same.
**Standing pins:** none moved, in pop, the ladder or formsPop.

**The read: shipped bodies on the new road that hold && or ||.** `incant/utilities`: one line (listRules,
`if !length || grup IN listed;`). `incant/query`: queryBuild writes `return queryLeaf(a) && queryLeaf(a) ...` as text and
compiles it; queryLeaf counts its calls in the call record, and runQuery sets that count to 0 before each candidate, so a
skipped leaf is not missed. (`incant/kantGrammar` has four `&&` lines, plain compares, in rule actions, which stay on the
old road.) **None leaned on the right side running.**

**A3 sized (`return argument;`), not started:** no shipped body on the new road says `return argument;` (utilities,
kantGrammar, kantJitter, kantPassTwo, query, queryFile, Controls, Windows, tutorial, IBkant, delimitedData: none). In the
fleet: prefixDotT (2 rows), argWriteT (1), loopAccessorT (2) with the switch on. The cure looks like one seat where a
new-road return hands back its value: follow the argument binding there, as testOP already does for operands.

## (11) A3 on the new road: `return argument;` hands back the caller's field (2026-12-29; branch `return-argument`; Clay's GO 1 of 09:17 and of 09:46; SEQ 952 assigned by Clod)

**One seat interpreted: `opReturnValue`** (Instruct.rtn, `returnedArgument`). A returned argument was followed to the
caller's field only when that field held a plain value and no parts (the ruling of 2026-11-19, so a returned 0 reads
false); a field with parts, a list or a holder went back as the binding, a field named argument. Now the binding is
always followed, one step. Where the caller handed in a holder, the holder comes back (D2). `incant/grammar` and the old
road are untouched.

**What "the caller's field" is, measured:** `runAction` hands every call's answer back as a copy, on both roads: the
field's name, its value, and its parts, which are the caller's own parts (so `++echo(bag).up;` arrives at the caller).
Its body is new, so `echo(x) is x` says no on both roads (RA-15, pinned as read).

**Rows:** `incant/pop/returnArgT`, 19 shapes, each on both roads and again after `jitter;`; 13 pop rows. A plain field,
a count, a call inside a call, a part read through the call, the minus, `@` on the call, a holder, a list, a return from
inside an if and from inside a loop, a write through the call. **H7** (trunk's sealed binary, 112120d2): the new road
reads a field named argument or refuses on the part, minus, `@`, two-call, if, loop, write and list shapes; ten refusals.

**D2's rows, not a defect:** RA-6 (`g := echo(h); **g` reads 99; the old road, which hands back what the holder holds,
reads nothing) and RA-7 (`echo(h) is h`: yes on the new road, no on the old). `r = echo(h);` reads 99 on both, because
`=` from a holder reads what it holds.

**THE STOP: the compiled form is a second seat, and it is not the argument's.** After `jitter;` a compiled body's return
of a field that holds a COUNT hands back the bare count: the count rides the compiled function's integer
(`jitStmtRTValueRT`, `countOrNode`) and is boxed fresh on the way out, so the field's name and parts are gone. RA-2, 3, 4,
10, 12 and 13 still fail after `jitter;`, with two refusals. On trunk today `return bag;` of a NAMED field holding a
count loses its parts compiled in the same way, with no argument in sight. A field holding text, a list and a holder are
cured compiled too (RA-5, 14, 16 to 19). The seat is in the C++ statement jitter's return channel, which the freeze covers.
**RULED (Tony, 2026-12-29 09:45): (a). It is LEFT, pinned as read in the one row, no cure; it goes when the C++ jitter
goes (step 7b),** as the counted loop under `jitter;` was left (seal 653). (The other answer, a cure in that return
channel so a field leaves a compiled function as its node, was not taken.)

**Switch off:** no standing pin moved. pop 4796 green (4783 + 13) and the same 59 red; the ladder passed; formsPop 840
green and its one red. Canary 526. No directive anchor on opReturnValue.

**Switch on, in scratch (pop, the overlay of section 8):** trunk's binary 280 red, the branch 266. The 14 are the five
waiting rows (prefixDotT 2, argWriteT 1, loopAccessorT 2) and nine of returnArgT's own; no row is red on the branch
only. Left of the three fixtures: nothing of prefixDotT or argWriteT; loopAccessorT's three rows that compare its O body
with its N body (section 8, C).

**D1, D4, D5, A4 sized by reading only.** D1 (`if x["name"];` true when found): one helper beside truthByValue, asked by
opIf, opWhile, opDo and testOP's `!`, `&&`, `||`; about ten lines of C++. D4 (an if, while or do with no statement
refuses): the same three ops, a line each. A4 (`a.*b` refuses by name): kantGrammar's builder, where a `*` after a dot
becomes deref; a few lines of kant, the old road's sentence. D5 (`++x` as a print item): kantGrammar's print item, where
the two signs are read as an indent; kant, and the one whose size I am least sure of. They sit as two pairs that share
no file: D1 with D4 (the condition ops), A4 with D5 (the grammar). One stroke is fair; D5 is the one to split off if it grows.

## 12. Three of the four small ones, built; D5 split off (2026-12-29, SEQ 953, assigned by Clod)

Branch `four-small`; Clay's GO 2 of 2026-12-29; Tony's yes of 2026-12-28 11:27. New road only: `incant/grammar` and the
old jit are untouched.

**D1, a thing found by `x[k]` is true when it is there.** One helper, `truthAsked` (Instruct.rtn, beside truthByValue):
it is told what was asked as well as the answer, and when the question was a subscript and the thing found holds no
value it is true. Everything else is truthByValue's, unchanged: a miss is false, a found count is false at zero, a plain
field on its own keeps the rule of 2026-12-23. It is asked by opIf, opWhile, opDo and testOP's `!`, `&&` and `||`. So a
registry's own entry and an action's local, found by name, are true (they read false before: found, but "a plain field
with no value").

**The count first (the order's):** with the switch off exactly one standing row moved, truthT 4b, the row pinned as read
on 2026-12-24. Re-pinned 0 1 to 1 1 by one sentence: a declared field attached with `+%` is there.
(I built D1 before I counted; the count is of the built branch against the bank, and it came out as the order expected.)

**D4, an if, a while or a do with no statement refuses by name** (opIf, opWhile, opDo; refusedSay, so exit 4), and the
action goes on, as on the old road. An empty statement builds nothing, so for a `do` the condition arrives alone in the
first place; opDo reads that as the missing statement.

**A4, `a.*b` refuses by name with the cure** (`a[*b]`), the old road's sentence, in kantGrammar's builder where a dot's
right side is looked at (dotStar). As every refusal the builder makes, it is said when the body is BUILT, and the body
is then refused as one that does not build; the old road says it when the statement runs and goes on to the next. A
star after a dot's operand (`a.b * 2`) is still times.

**Rows:** `incant/pop/fourSmallT`, 12 pop rows, each value read on the new road and again after `jitter;`. H7: on
trunk's sealed binary the nine D1 values that matter read 0 0 1 0 0 0 0 0 1 and nothing refuses; with trunk's
kantGrammar the `a.*b` body builds, says nothing and both its lines print. Switch off: pop 4808 green (4796 + 12), the
same 59 red; the ladder passed; formsPop 840 green and its one red. Canary 527 (truthAsked). No directive anchor on
opIf, opWhile, opDo or testOP.

**Switch on, in scratch:** pop 266 red before, 255 now; no row red on the branch only. The eleven: dotChainT's four
(DC-9, `a.*b`: A4), refuseLastT's two (D4), newLocalT AL-1h's two and compileInT CI-2 and reference's two (D1: a local
or an entry found by name).

**D5 (`print a, ++x:;`) is split off, not built.** What I found:
- A print item is tried as a shortcut before it is tried as an expression, and `++` is two indent shortcuts, so
  `print a, ++x:;` prints x unbumped and moves the indent twice. The old road reads 4 (shortcutTest, C++: a run of
  exactly two characters that is an operator is not a shortcut).
- The cure has to look three characters ahead (two signs and a letter) and then let EXPRESSIOn read the whole item, so
  the prefix binds as it does anywhere else. In the grammar that is a lookahead on a RULE, and on the new road a rule
  reference does not hold its place: `<` on it still advanced (the item then read "pX"), and `!` on a term broke
  kantGrammar's own load. A set term can look one character ahead and no more.
- So it is one of: (a) a match test on the shortcut's set term in C++, the shape of SEQ 462 (a few lines, not kant);
  (b) in makePrint, kant only, about twenty lines: a shortcut that is exactly `++` or `--` and is followed by an
  expression item becomes that item's prefix. (b) cannot see the space, so `print ++ qa:;` would bump too: shortcutOpT
  SC-15 and SC-16 (Tony, SEQ 469 R2: 2 and 2) would move to the old road's 3 and 1.
- The question under both is Tony's: is `++ x`, with a space, the indent (SEQ 469) or the bump (the old road)?
- Seen on the way, context only, no row red: `print "text" --:;` takes the `--` as a postfix on the quoted text on the
  new road and shortens the text itself, again on each run.

**D4, one more shape (Clay's check of 2026-12-29 10:47; it was so).** An empty statement hands up no slot, so on the new
road `if x; ; else foo;` put the else in the then arm: x true ran foo, x false ran nothing, and nothing was said. The
same with `if x; ; or y; foo;`, and with the or's statement empty (`if x; a; or y; ; else foo;`: x false and y true ran
foo). The old road refuses by name when the arm whose statement is missing is the one taken, and otherwise runs the
other arm. **Cured:** an if or an or with no statement and an else or an or after it refuses by name (`REFUSED If`, or
`ELSEIf` for an or), when the body is built, as A4's does, so the body is refused whole and neither arm runs. With
nothing after it (`if x; ;`) it is still opIf's, when it runs. **The seat is ruleOpOf** (ruleActions.rtn, emptyThen), the
C++ helper kantGrammar's default action asks for its operator (Tony's pick, 2026-12-29). Built first as seven lines of
kant in that default action, it moved the action's walk-line counts in 39 standing rows (ruleDoorT 11, ruleForT 12,
ruleIfT 15, termCountT 1; what SEQ 867 re-pinned); in ruleOpOf no row moves. Rows: the three shapes and a control in
fourSmallT, two pop rows; pop 4810 green, the same 59 red. H7: with trunk's kantGrammar and binary the three bodies
build and say nothing. Seen on the way, context only: `if argument;` in a new-road action called with 0 is true (the
argument is a holder), on trunk too.

## 13. `++` in a print (D5), and a field flagged isList with no list (A2) (2026-12-30, SEQ 956, assigned by Clod)

Branch `plusplus-print`; Clay's GO 1 of 2026-12-30 09:29 and 09:47; Tony's ruling of 09:26 and his two picks of 09:46.
New road only: `incant/grammar` and the old jit are untouched.

**D5, the ruling (Tony, 2026-12-30 09:26):** ambiguity from shortcuts is gated by the comma. `++ qa` bumps qa, space or
not; `,++ qa`, the comma glued to the signs, is shortcuts and indents. `--` the same; cerr, cout and string too.

**The seat is the grammar, as SEQ 462 had it.** SHORTCUt's term names a second rule, `SHORTCUTs=[-+~`$_:,]+`, which
carries a C++ match test as its ruleMethod. A run the test fails is no shortcut, so PRINTXp goes on to EXPRESSIOn and the
whole item is read there: the prefix binds as it does anywhere else (`++x + 1` is the bump, then the sum; `++x.y` bumps
y). Section 12's two obstacles (a rule reference that does not hold its place; `!` on a term) do not arise: nothing looks
ahead, the run itself is tested.

**The test is `shortcutBumpTest`, `++` and `--` only (Tony's pick (b)).** Built first with the old road's own test
(`shortcutTest`: any run of two that is an operator), which needs no new C++. The count first, as ordered: no shipped
print line, on either road, has `++`, `--`, `$$`, `:+` or `:-` as a run of its own (read over every kant file, quoted
text taken out; unitTests' xpTest is the one shipped line with `, ++result`, an old-road body). But two standing rows
moved that pin a ruling: prefixOpT PX-44 and PX-45, `:- qv` and `:+ qv` as a print item, shortcuts on the new road by
Tony's SEQ 599 A3 (2026-11-10), refused by name with the whole test. So the refusal is kept to `++` and `--`: seven
lines in ruleActions.rtn beside shortcutTest, which the old road keeps. `:+`, `:-` and `$$` read as they did.

**Rows:** `incant/pop/printBumpT`, 15 pop rows, each case on the new road and again after `jitter;`: the item, the names
after it, and the indent. Re-pinned by one sentence (Tony, 2026-12-30: ++ alone bumps, ,++ glued indents): shortcutOpT
SC-15 and SC-16 (2 and 2 to 3 and 1), and prefixOpT PX-52 and PX-56, which pin the same two statements a second time
(new road print item 3 and 3 to 2 and 4). warmupT WU-3's expected count is read off kantGrammar's text, one for each
`ruleMethod=`; it no longer counts a ruleMethod that is a C++ test. H7: the sealed binary of seal 675 with trunk's
kantGrammar reads 2 2 2, "9 3", 4, 7 and 92, and the indent climbs two at each `++`.

**Pinned as read, not ruled: `print ++x ++y:;` prints 6 only** and leaves x 4 and y 6. After an operand, a `++` with
another operand after it is built as an operator between the two (the rule of 2026-11-12: "an operand next keeps the old
reading"), and the left value is lost with no word. `x ++ y` reads the same way and did before today. The old road
prints 5 and leaves 5 5. `docs/silentOnes.md`, 8.

**A2, the cause.** kantGrammar's builder attaches every operand of a statement to the instruct it is building with `+%`.
`+%` is opAddAttribute, and its list arm walks an argument flagged isList and attaches each item in its place (the old
road's list of operands side by side is such a field, made in C++). A field whose define writes `isList` carries the
same flag. With no list the walk printed "nextGroup: ERROR ... does not contain a list" when the body was BUILT and
attached nothing, so the operand was gone from its statement: `x.listLengtH` had no left side and read lastREF's (the
20 of section 8, 11 in my probe: an honest number, of another field), and `x +% y` had no target ("an operand that is
nothing"; the action ended there).

**The cure, one line (Tony's pick):** opAddAttribute's list arm asks for a list as well as the flag (Instruct.rtn,
flaggedNoList). A flagged field with no list attaches as the field it is. It is shared C++; no old-road row moved.
Rows: `incant/pop/listFlagT`, 7 pop rows, new road and after `jitter;`: listLengtH 0; a loop over it runs no times;
`+%` attaches to it (1, then 2); as the operand of `+%` it is attached itself; no nextGroup line, nothing refused. H7:
on the sealed binary the flagged listLengtH reads 11, nine nextGroup lines print and the first `+%` refuses, exit 4.

**Not cured, filed (`incant/fixits/isListHeldSpreadAtBuild`, Clay's order):** a flagged field that HOLDS a list is still
replaced by its items in any new-road statement built after that: listLengtH reads a name, a loop over it runs no
times, `clear(x)` clears the items and leaves the list. Only a define that writes isList by hand makes one: two fixtures
(replaceFlagT, flagNearT), no shipped line. The seat to look at is the builder's `+%`.

**Switch on, in scratch** (two trees, `oneRoad=1` in a copy of `incant/setup`; trunk with seal 674's binary, the branch
with its own): pop 255 red before, 247 now; no row red on the branch only. The eight: baselineTests' two (xpTest's
`, ++result, ++result` reads 4 5 again: D5), flagNearT's one and replaceFlagT's five (A2).

## 14. The fixtures that ask about the old road take oldRoad, and what is left (2026-12-30, SEQ 957, assigned by Clod)

Branch `oldroad-fixtures`; Clay's GO 2 of 2026-12-30 10:35. Fixtures and rows only: no engine change, no library change.
**Switch off: no row moves** (pop 4839 green, 4832 + 7 new rows, and the same 59 red).

### ONE. What was marked

A body whose QUESTION is the old road now carries the mark `oldRoad`, nothing respelled. These rows go at **step 8**,
when `incant/grammar` retires (emptyStaysT's ES-5 at **7b**: its question is the old C++ jit's).

| what | fixtures |
|---|---|
| section 8's C: the O twin of a body written twice, or the old road's control | loopAccessorT (5 bodies), callTruthT, ruleResultT, ifElseShapeT, holdCallT and holdCallJitT (9 each), listOperandsT (2), kwExprT (kO1), whileOpT, ifOpT, forOpT, doOpT (one control each), unaryClassT, emptyStaysT (esO1 to esO7, and esEmpty for ES-5) |
| section 8's B, where the row pins the old answer | plusUnwrapT (the new road's is listOperandsT LO-8), clearHolderT (chClrIn, chClrLate), retProbe (tailBare; the new road's is newReturnT RT-5) |
| section 8's D2 and D4, the old road's side | newReturnKindT (the ten o bodies), ruleReturnT (3), ruleThisT (rtAct), refuseLastT (4; the new road's is fourSmallT) |
| not in section 8, but the same case: a twin named for the old road | takesTwoT (ttO1 to ttO8), postfixT (pxO1 to pxO9, pxK1), emptyCallT (the seven o bodies), newRoadMarkT (nmGoodOld) |

callTruthT's old-road body is written by pop.sh, and ruleResultT and ifElseShapeT run one file twice: there pop.sh marks
the OLD-ROAD COPY (`_oldTwin`: every plain action body; a rule's body is left alone) and the new-road copy is the file
as written. Seen on the way: a RULE's body given the mark refuses (ruleResultT RR-19 went red until the helper left
rules alone). Not looked into; no fixture marks a rule.

**New rows, new road, for answers that were ruled and that nobody asked the new road for:** `incant/pop/holderMissT`
(7 rows). D2 (Tony, 2026-12-28 11:27): `dumpField(h)` dumps the holder and `dumpField(*h)` what it holds; `return h;`
hands back the holder. D3: a lookup that finds nothing prints nothing, the hit beside it prints. `clear(h)` empties the
holder and leaves the target (SEQ 561 R3).

**Named, not marked** (their question is not the old road):
- **ruleExprT RE-6** (my pick of the two): re-pinned at the flip by a sentence, 2 fires to 3. The row asks the new
  road's rule door; fId is only a helper whose own body is read through EXPRESSIOn once more. Marking fId would hide a
  count that changes anyway the day the mark goes.
- **traitFlagsT (4)**: its walk tests a holder (`tfA := hasAttributeS; if tfA;`), true while it holds something (Tony,
  2026-12-23). The fixture's question is the trait flags; it wants `*tfA`, a respell.
- **pointerT X and the dot's right-operand row (2)**: D3, the pin holds the old road's printed 0. Re-pinned at the flip.
- **kgSwapT (2)**: counts new-road call lines in a run it expects to have none; every library body is one with the
  switch on. It cannot be marked from inside the fixture. It goes at step 8 with the way back it tests.
- **unaryNoTargetT (1)**: intended on both roads; with the switch on the body's refusal is two lines, not one.

### TWO. What is still red with the switch on, beyond the bank, by cause (read-only; scratch)

Two overlays of the tree, `oneRoad=1` in a copy of `incant/setup`; pop, the ladder and formsPop once each.
**pop 151 rows** (188 before this stroke, 255 less the bank's 59 at seal 675); **formsPop 20; the ladder 2.**

| cause | rows | fixtures | step |
|---|---|---|---|
| pushed text handed to `StatemenT()`, "a rule called with no argument" | pop 83, formsPop 14 | defineKeepT 22, defineNotEndedT 18, redefineCodeT 12, attrEmptiedT 10, unknownNameT 5, defineBodyT 5, heldFieldEndT 3, upToSetT 3, redefineLocalsT 3, attrEmptiedKT 1, collectStmtT 1; refusalsT 14 | **6** |
| a body refuses: a keyword inside an expression | pop 19 | kindLiftT 9, kindJ1T 5, ctlStampT 2, iterT1m 2, iterT1 1 (iterT3's exit row is not printed) | 5: each body read, then the mark (7b where it is the old jit's) or a respell |
| a body refuses: the left of an assignment is an instruct | pop 15 | valueTargetT 8, opEqFoldT 5, refuseScopeT 2 | 5, the same |
| a body refuses: a list of adjacent operands | pop 3, ladder 2 | exprPinT 3; JPl | 5, the same (JPl: 7b) |
| a body refuses: an operator given one operand | pop 3 | compileFloorT 2, percentT 1 | 5, the same |
| a body refuses, one of a kind | pop 5 | queryT 3 (If handed up nothing), chainTruthT 1, unaryNoTargetT 1 | 5 |
| a body I do not own has a trailing members | formsPop 6 | pourMembersT (`makeFieldList` in IncantForms/Windows) | 5, Tony's file |
| the format is written after its item (ruled 2026-11-18: the format first) | pop 6 | reference 4 (the table's columns), baselineTests 1, baselineTestsNew 1 (unitTests' formatTest) | 5: a respell in a library and in WorkingOn/reference |
| a holder tested for truth | pop 4 | traitFlagsT | 5: a respell |
| D3's old pins | pop 2 | pointerT X, the dot's right-operand row | 5: re-pinned at the flip |
| A5: a kantGrammar without its warm-up call ends at exit 139 | pop 3 | warmupT (its controls) | 5: not looked into |
| re-pinned at the flip | pop 1 | ruleExprT RE-6 | 5 |
| rows about the switch or the way back themselves | pop 7 | oneRoadT 3 (its own switch-off rows), kgSwapT 2, sayRoadT 1 (the say line out), the marked-bodies foot 1 (it follows sayRoadT) | 8 |

151 = 83 + 19 + 15 + 3 + 3 + 5 + 6 + 4 + 2 + 3 + 1 + 7. **Step 6's 83 are more than half of it.** The five "a body
refuses" lines are 45 rows in 14 fixtures: the next stroke of step 5 is to read each body and say mark or respell.

## 14b. Two computed sides: a wrong sum on the new road, cured (2026-12-31, branch `two-sides`, SEQ 962, assigned by Clod)

Clay's GO 1 of 2026-12-31 10:07 (Tony's yes of 10:03). Found the same morning reading valueTargetT with the switch on (SEQ 961).
Section 15 is kept for the redone table of section 14 (GO 2).

**The defect.** Every arithmetic operator answers in one scratch field (`ruler.tempField`). `testOP` runs an instruct's right
side (field[3]), then its left (field[2]). Nothing owned the right side's answer, so when BOTH sides were computed the left's
answer stood in both: `-a + -b` read -6 for a 3, b 4. The old road copies the first answer out (copyOut in runAccCompare and
runAccFold).

**The count, before the cure** (trunk at seal 682; a 3, b 4, c 10, e 12, x 1.5, y 2.5; the old road's answer is the right one;
the new road read the same interpreted, compiled by the kant jitter, and after `jitter;`):

| shape | right | new road read |
|---|---|---|
| `-a + -b` | -7 | -6 |
| `-a * -b` | 12 | 9 |
| `a * b + -c` | 2 | 24 |
| `a + b - -c` | 17 | 0 |
| `a - b - -c - -e` | 21 | 0 |
| `-a - -b` | 1 | 0 |
| `a - b > -c` | 1 | 0 |
| `a - b <= -c` | 0 | 1 |
| `a * b == -c`, `a * b == -e` | 0 | 1 |
| `a * b != -c` | 1 | 0 |
| numbers `-x + -y` | -4 | -3 |
| `x * y + -x` into a count | 2 | 8 |
| a print item `,a * b + -c` | 2 | 24 |
| `bag.one = -a + -b` | -7 | -6 |
| `neg(a) + -b` (a user's action on the left) | -7 | -6 |
| `-bag.two + -bag.one` (5 and 6) | -11 | -12 |

Right before the cure too: `a - b < -c` and `a - b >= -c` (by luck: the wrong pair compares the same way), `if -a + -b == -7`
(a literal side), `-a + neg(b)`, `neg(a) + neg(b)`, `dbl(a) * dbl(b)` (what a call hands back is a copy when it ran LAST; the
right side runs first, so a call on the right is owned and a call on the left is not), `bag[one] = -a`, `bag.one += -a`,
`bag[two] += a * b`, text (`s + -a`, `s + t + s`), and every shape with one computed side.

**Does a shipped body write one?** The witness (`measureTwoSides`, armed by INCANT_TWOSIDES_PROBE) over 639 files (every
fixture in incant/pop, incant/pop/jit and incant/fixits, tester, chati, scratch, runList, frontier, which load utilities,
unitTests, kantGrammar, the jitter and the forms they show): two files reach the seat, twoSidesT and prefixDotT (one `==`, twice;
its rows did not move). No shipped body does today. With the switch on every unmarked body is on this road, so that census is
owed again in GO 2's proof.

**The cure, one seat** (`testOP`, GroupActions.rtn, `twoSides`): when the right side's answer IS the scratch field and the left
side is an instruct still to run, the answer is copied out first (`ownAnswer`: a new field, setContent, jitCarryCopy; the old
road's copyOut). The compiled half needed no second seat: the kant jitter emits `call ptr @testOP` for a nested instruct, and the
C++ walk after `jitter;` reads the same. A body with one computed side copies nothing. Extern canary 528 to 530.

**A computed target is still refused by name:** valueTargetT, refuseScopeT and unaryNoTargetT's rows did not move.

**What a show costs:** see the commit message of the stroke (chati alone, and the forms fleet, before and after).

**The order of the sides, LOOKED AT, NOT CURED, Tony rules** (pinned as read in twoSidesT TS-41 to 45):

| shape | old road (left first) | new road (right first), interpreted, compiled, after jitter |
|---|---|---|
| `next() - next()` (a counter) | -1 | 1 |
| `next() * 10 + next()` | 12 | 21 |
| `next() < next()` | 1 | 0 |
| `++k - k` (k 5) | 0 | 0 |
| `k - ++k` | 0 | 0 |

Clod's lean: left first, as the old road and as the line reads. It is a change in testOP's order and in what the kant jitter
emits, and argument-before-target is assumed in more seats than this one (the assignment family wants its right side first),
so it is a stroke of its own with a census, not a line.

**Seen beside it, not cured:** after `jitter;` a new-road body holding a chain of three that starts with text
(`q = s + t + s;`) ends exit 139 in runOPslots with no target. The old C++ jit's path (pinned, not cured; step 7b retires it).
Interpreted and compiled by the kant jitter it reads abcdab.

**Two fixits filed, Clod's lane, not cured, both needed before the switch is on:** `incant/fixits/failedBuildSpoilsNext`
(compileFloorT's 2 rows wait on it) and `incant/fixits/operatorsNameHandsUpNothing` (queryT's 3 rows wait on it).

## 15. The bodies that refuse, and the small ones: what is left with the switch on (2026-12-31, branch `bodies-refuse`, SEQ 961, assigned by Clod)

Clay's GO 2 of 2026-12-31 (GO 1 of 09:21, with the lines added at 10:07). Fixtures, rows and spellings only: no engine change,
no kantGrammar change. Built on trunk at seal 683 (two-sides).

### ONE. The 14 fixtures whose bodies refuse

**Marked `oldRoad`, 27 bodies in 12 fixtures, nothing respelled** (the row's question is the old road's, or the old C++ jit's):

| fixture | bodies | why | goes at step |
|---|---|---|---|
| kindLiftT | kiWalk, klShow | the old jit's kind lift, a keyword inside an expression | 7b |
| pop/jit/kindJ1T | kjWalkI, kjShow | the same, the jitted twin | 7b |
| ctlStampT | ctContOp | reads the old road's control stamp | 8 |
| iterT1m, iterT1, iterT3 | walkA, walkB; walk; twice, rebind, resetSame, reIterate | the old road's iterate / while ++ walk | 8 |
| valueTargetT | vt1 to vt8 | the old road's refuseValueTarget by name | 8 |
| opEqFoldT | ofAct | the old road's op= fold | 8 |
| refuseScopeT | rsBody, ruBody | what a refusal in the old jit's emit walk reaches | 7b |
| exprPinT | C5, ST1 | pins of the old road's juxtaposition | 8 |
| pop/jit/jitJPl | jitJPlI | the ladder's JPl, the old jit's print list | 7b |
| chainTruthT | ctReEmit | the old parser road's re-emit | 8 |

**unaryNoTargetT:** its row now counts the named refusal (Clay, 10:07), nothing marked.

**Named, left, waiting on a fixit or a ruling (6 rows):**
- queryT QT-1h, QT-3h and the run row (3): `incant/fixits/operatorsNameHandsUpNothing`.
- compileFloorT CF-2 and its run row (2): `incant/fixits/failedBuildSpoilsNext`.
- percentT `w = 50%;` (1): refused as "% takes two, it was given one", not as "a % after a value". Not ruled; left.

### TWO. The small ones (their own commit, f088340e)

| what | respelled | rows that came back |
|---|---|---|
| IncantForms/WorkingOn/reference, refGroup | the format before its item, both print lines; newRoad; the last column given `#s` | pop 4 |
| incant/unitTests, formatTest | `Is #12s "Formatted" #s maybe`; newRoad | pop 2 (baselineTests, baselineTestsNew) |
| incant/pop/traitFlagsT, tfProbe | `*tfA`, `*tfB`; newRoad | pop 4 |
| IncantForms/WorkingOn/delimitedData, makeFieldList | `for members grup in header;` and the mark newRoad | formsPop 6 (pourMembersT) |

Each reads byte for byte the same with the switch off and on.
**Seen in the respell, kant's and not a defect:** on the new road a format stands for every item after it until the next
format (`print #-5s a b c` pads all three). So "the format first" needs a closing `#s` where the last item is not to be padded.
**makeFieldList took two lines, not one:** the old grammar does not read the filter before the cursor ("makeFieldList parse
failed"), so with the switch off the respelled body needs the mark newRoad.

**warmupT's exit 139 (A5), LOOKED AT ONLY.** It is a stack overflow, an endless recursion, not a bad pointer. With the switch
on and a kantGrammar that has not run its warm-up: building a body on kantGrammar fires a rule action; the action calls a helper
(makeInstruct and its kin) whose own body is not built; with the switch on that body is read on kantGrammar too, which fires the
same rule action, which calls the same helper. The cycle, from the stack (28 turns in the top 700 frames): parse,
fireLabelMethod, processAction, aCTionBlocK, aCTionXpress, runAccAssign, runOPaccum, opCall, runAction, processCode, driveStep,
parse. With the switch off the helper's body is read on the old grammar and the cycle never closes. **Size of a cure:** small,
one seat. Either processCode refuses by name a body whose build is already under way (a mark on the action for the length of
its build; it also turns any other such loop into a refusal), or the switch is not asked of a body while the warm-up has not
run. Clod's lean: the first. It is reached only by a kantGrammar with its warm-up line taken out, which is warmupT's control.

### PROOF

**Switch off, no row moves:** pop 4854 green 59 red (the banked 59 by name), the ladder 239 ok, formsPop 882 green 1 red,
printPop, ddPop, decodePop and frontier as banked.

**Switch on, in scratch** (a copy of the tree with `oneRoad=1`; pop, the ladder and formsPop once each), beyond the bank:
**pop 102 rows (151 in section 14), formsPop 14 (20), the ladder 0 (2). 116 for 173: 57 fewer.** About 64 was expected: the
six rows that wait on a fixit or a ruling and warmupT's three (looked at only) are the difference, less the ladder's two.

| cause | rows | fixtures | step |
|---|---|---|---|
| pushed text handed to `StatemenT()`, "a rule called with no argument" | pop 83, formsPop 14 | defineKeepT 22, defineNotEndedT 18, redefineCodeT 12, attrEmptiedT 10, unknownNameT 5, defineBodyT 5, heldFieldEndT 3, upToSetT 3, redefineLocalsT 3, attrEmptiedKT 1, collectStmtT 1; refusalsT 14 | **6** |
| a body refuses, waiting on a fixit | pop 5 | queryT 3 (operatorsNameHandsUpNothing), compileFloorT 2 (failedBuildSpoilsNext) | 5: the fixit, then nothing |
| a body refuses, not ruled | pop 1 | percentT `w = 50%;` | 5: Tony or Clay |
| D3's old pins | pop 2 | pointerT X, the dot's right-operand row | re-pinned at the flip |
| A5: a kantGrammar without its warm-up ends at exit 139 | pop 3 | warmupT (its controls) | 5: cause known (above), cure not ordered |
| re-pinned at the flip | pop 1 | ruleExprT RE-6 | at the flip |
| rows about the switch or the way back themselves | pop 7 | oneRoadT 3, kgSwapT 2, sayRoadT 1, the marked-bodies foot 1 | 8 |

102 = 83 + 5 + 1 + 2 + 3 + 1 + 7. **Step 6 is now 97 of the 116.**

**The two-sides census, owed from section 14b, with the switch on:** the witness over 642 files finds the seat reached by
twoSidesT, prefixDotT and valueTargetT. No library, form or driver body reaches it.

## 16. A rule called with no argument reads the input: step 6's pushed-text rows come back (2027-01-01, branch `bare-rule-reads`, SEQ 965, assigned by Clod)

Clay's GO 3; Tony's ruling of 2026-12-31 (10:11, 10:14). `StatemenT();` reads whatever the input is now, the file or a
pushed text, and so does any rule; `StatemenT(argument);` diverts to the argument's text and puts the input back.

**Seats, new road only.** `Instruct.rtn` opCallTest (`bareReads`): a rule call that arrives with no argument runs the
rule with no field, which driveStep already takes (its `commandRoot` arm reads on in the caller's input). `GroupActions.rtn`
testOP (`writtenCameToNothing`): a rule call whose instruct HAS a third slot and whose argument came to nothing refuses by
name there, because opCallTest sees the same null for both. An argument with no text refuses as before. The kant jitter
compiles a call as a testOP call, and the old C++ jit does not compile a call to a rule from a new-road body, so the two
seats cover the compiled runs (bareRuleT runs all three ways).

**The count, switch on, no fixture touched** (two overlays of the tree, `oneRoad=1` in a copy of `incant/setup`; trunk's
binary 1a8d3898 and the branch's, pop and formsPop once each):

| | trunk's binary | the branch's | came back |
|---|---|---|---|
| pop | 4752 green, 161 red | 4833 green, 80 red | **83** |
| formsPop | 901 green, 15 red | 915 green, 1 red (F-149) | **14** |

**All 97 of section 14's pushed-text rows come back; none is left by this cause.** Red on the branch only: the two rows
that pinned the refusal itself (callTruthT's bare call, ruleResultT RR-20), re-pinned by sentence. With the switch on,
beyond the switch-off reds, pop now has 19: warmupT 3, queryT 3, oneRoadT 3, kgSwapT 2, compileFloorT 2, and one each of
sayRoadT, the marked-bodies foot, ruleExprT, pointerT, percentT (section 15's list, less step 6).

**Switch off:** exactly those two rows moved, and they are the ruling's own; nothing else.

**As read, both roads:** a statement read by a bare rule call is READ, not run (a define takes effect as it is read; an
assignment or a print does not run). BLOCK 4 of bareRuleT pins it (brN stays 0). **Old road, not cured:** the trap itself
(`StatemenT(x.noSuch);` reads the file's next line in silence).

**No input at all** refuses by name in opCallTest; no kant line reaches that state (the input mark is never emptied
once a file is being read), so there is no row for it.

## 17. The last of step 5: three cures, and what is then left with the switch on (2027-01-01, branch `switch-on-rows`, SEQ 966, assigned by Clod)

Clay's GO 4. The switch is NOT turned on by this.

**ONE, three cures, each its own commit and rows.**

| | what it was | cause | seat | rows |
|---|---|---|---|---|
| (a) | no warm-up and the switch on: exit 139 | building a body needs makeInstruct, whose body is then read on kantGrammar and needs makeInstruct: no end | `GroupActions.rtn` processCode (`buildUnderWay`): a body whose build is under way refuses by name | warmupT, 1 |
| (b) | after a body that did not build, the next body built was refused with no line of its own | kantGrammar's `refusalSaid` is cleared only by STARt's action; a body whose text does not PARSE never reaches it | processCode (`saidStartsClean`): each build starts with it 0, and it is put back after | `incant/pop/failedBuildT`, 2 (the fixit, promoted) |
| (c) | the bare name `Operators` handed up nothing in a new-road body | the registry is itself marked an operator (GroupControl.twk), and EXPRESSIOn tells operator from operand by that mark | `incant/kantGrammar` EXPRESSIOn (`registryIsAName`), no engine change | `incant/pop/operatorsNameT`, 2 (the fixit, promoted) |

Switch off: ONE standing row moved, and it is cure (b)'s own: the foot that lists the marked bodies allowed to refuse held `dbo.e dbGoodN`, a good body of defineBodyT's H7 control that was refused only because it was built right after a failed parse. It builds now; the list is 19 lines, re-pinned by sentence. pop 4870 green, the same 59 red by name (4865 + 5 new rows).

**TWO, read only: left with the switch on.** pop 72 red: the 59, and 13 more (19 before; queryT's 3, compileFloorT's 2 and the marked-bodies foot came back). formsPop: none beyond F-149.

*Heap 1, rows that ask about the switch or the old road themselves (9). None is a defect; each needs its pin said.*

| rows | why red with the switch on | how to pin when the switch ships on |
|---|---|---|
| oneRoadT 3 (OFF AS SHIPPED; A BUILT BODY STAYS; the run row) | they make "off" by taking the fixture's own switch line out, and the setup underneath is now on | the off arm writes `oneRoad = 0;` instead of removing a line; "as shipped" becomes the on arm |
| kgSwapT 2 (KS-4; OFF, THE WAY BACK) | they count new-road call lines and want 0 from plain bodies; with the switch on plain bodies are new-road (213) | count only the 23 swapped bodies' own lines, or mark the fixture's plain bodies `oldRoad` |
| sayRoadT 1 (CONTROL, the say line out) | wants the new spelling NOT to parse in an unmarked body; it parses | the control's body carries `oldRoad` |
| warmupT 3 (WU-4, WU-H7, the ST-2 pair) | the no-warm-up controls: with the switch on every body then refuses by name (exit 4; before cure (a), exit 139) | the control directory carries a setup with the switch off; the new row of (a) is the on arm |

*Heap 2, waits for a ruling (1).* percentT: `w = 50%;` in a body, born red (SEQ 345), intended to refuse; the new road reads 0 refusals of 2.

*Heap 3, new-road reads that differ (3 rows). Measured, not respelled, cause not looked into.*
- pointerT X "star binds tightest" reads 0 and its witness line is missing (F2 beside it is a banked red).
- the dot's right-operand rows: DN-2, a miss (`dnBag.zzNoSuchMember`), prints nothing where the old road prints 0.
- ruleExprT RE-6 "through the door: built 1 fired 2" reads 0.

**THREE, read only: what shipping the switch on would need beyond green rows.**
- **Cost.** Five runs each, same binary: a start (`Start(); include(utilities);`) 0.11 s off and 0.11 s on; a show of IBkant to the test PDF 0.22 s off and 0.22 to 0.28 s on, nothing refused, the same three show lines. No cost that these runs can see.
- **What is built before kantGrammar is loaded.** By the code (processCode, `oneRoadSwitch`) the switch is asked at a body's FIRST build and only once kantGrammar has joined loadedFiles: a body built before that is read on the old grammar and stays there (oneRoadT's "A BUILT BODY STAYS" is that row). Not counted here: no tap was made of which bodies those are in a start.
- **The order in which a sum's two sides run** (section 14b): Tony's to rule, not in this order.
- The nine rows of heap 1 re-pinned as said, heap 2 ruled, heap 3 looked into.

## 18. The left side runs first on the new road (2027-01-02, branch `left-first`, SEQ 969, assigned by Clod)

Clay's GO 4 of 2027-01-02 10:15. RULED (Tony, 2027-01-01 09:17; it closes section 14b's open question): "left first works.
It is a simple rule that will not surprise anyone". When both sides of an operator are computed the left runs first, as the
old road does; an assignment works out its right side first, then stores.

**The seat, one** (`testOP`, GroupActions.rtn, `leftFirst`). When both slots of an instruct are instructs still to run, the
op is not unary and it does not carry `assignTier`, the left runs, then the right. Everything else runs as before: the right,
then the left. `&&` and `||` already ran their left first (logicSkip). Seal 683's cure is kept with the order turned round:
whichever side ran first is owned (`ownAnswer`) when its answer stands in the scratch field and the other side is still to
run. A left side that refuses ends the statement before the right runs. The kant jitter and the C++ walk after `jitter;`
needed no second seat: a nested instruct is a `call ptr @testOP`. Extern canary 530 to 531 (the witness).

**The assignment family, by its own mark:** every Operators entry that carries `assignTier` in `incant/setup`, read off the
op at the seat (as refuseLookupMiss reads it), not a list of names: `=` `:=` `<:` `<-` `:+` `:%` `/=` `:.` `-=` `-%` `+=`
`+*` `+%` `+<` `+/` `*=`, and `call`. So a call finds its argument first, then what it calls, as before.

**The count** (the witness `measureSideOrder`, armed by INCANT_SIDEORDER_PROBE, names the op and which side ran first; 649
files: every fixture in incant/pop, incant/pop/jit and incant/fixits, frontier, tester, chati, scratch, the three list
drivers, belleBook, runBigify, printLab, inspectorLab). Fires with both sides computed:

| | switch off | switch on |
|---|---|---|
| left first now: `=[` (a subscript) | 11,860 | 11,867 |
| `>=` | 8,332 | 8,332 |
| `!=` | 2,582 | 2,582 |
| `==` | 793 | 794 |
| `is` | 407 | 411 |
| `+` `<=` `-` `<` `*` `>` | 32, 28, 12, 4, 4, 2 | 34, 28, 12, 4, 4, 2 |
| right first, as before: `:=` | 1,057,043 | 1,088,144 |
| `+%` `:%` `=` `+/` `:.` `call` `+<` `+=` `-=` `-%` | 248,948; 47,994; 34,460; 8,197; 2,387; 2,008; 54; 6; 0; 1 | 253,033; 47,973; 34,771; 11,005; 7,820; 2,028; 1,937; 6; 3; 1 |

This is wider than section 14b's count, which saw only a side that answered in the scratch field (three files): 89 files
reach the seat left first with the switch off, 90 with it on, nearly all through utilities' layout and drawing bodies
(subscripts and compares whose two sides are both lookups). **None depends on the order:** with the switch off the one row
that moved in any instrument is the order row itself (twoSidesT TS-41 to 45), and with the switch on, in scratch, pop is
red on the same 13 rows as section 17 and formsPop on none.

**A computed target.** `bag[key()] = x` does not build (refused by name: the left of = is a call; valueTargetT's rows did
not move). What does build is a target found by a stepped subscript: `bag[++i] = i * 100 + 7;` stores 7 on both roads, and
`+=` makes a 5 into 12: the right side ran while i was still 0. Pinned, TS-47 and 48; they read the same before the change
(the control: the family did not move).

**Rows.** twoSidesT TS-41 to 45 re-pinned by sentence (1 21 0 0 0 on the new road's three readings became -1 12 1 0 0,
the old road's). New: TS-46, 49, 50 (the order read off a trail: a sum, a chain of three, two products under a minus) and
TS-47, 48. H7 on trunk's binary at seal 694: TS-41, 42, 43, 46, 49, 50 read 1 21 0 21 221 21 on the three new-road
readings. pop 4870 to 4872 green, the same 59 red; every other instrument as banked.

**Time.** Five runs each, the sealed binary and this one: ibkantT 0.24 to 0.25 s both; chati 0.83 s both.

**Seen beside it, not changed.** With the switch on, in scratch, eight of the 649 files end with a different exit than
with it off (fixits codedFlagClears, elseSemicolonCrash, multiArgLosesBody, opEqFoldsMidRun; frontier; containerT;
printLab; runClickList: 0 or 139 off, 4 on). Not this stroke's; GO 5's first item reads them.

## 19. The switch ships on (2027-01-02, branch `switch-on`, SEQ 970, assigned by Clod)

Clay's GO 5. `incant/setup` now reads `oneRoad=1`. Two commits: the print format (item THREE), then the switch.

**ONE, read only: every incantation outside the fleet, switch off against on, the finished binary.** 144 files (IncantForms Windows, Controls, IBkant, Tests, WorkingOn with belleBook, wikiBand and inspectorLab; incant/fixits; frontier, containerT, lookup, decoder, designDocs), each run alone, stdout, stderr and exit compared. **131 the same.** Among them: tester, scratch, chati, runBigify, runList, runPlaylist, runSortedList, every belleBook and inspectorLab file, every Windows form, tutorial, stash, IBkant. None of Tony's or Chati's files was changed.

| file | off | on | cause |
|---|---|---|---|
| WorkingOn/runClickList | 0 | 4 | `playlistCounts` spells the for filter the old way (`for x in y; members`); refused by name, with the new spelling in the line |
| WorkingOn/testClickList | 0 | 4 | the same, `playlistCounts` and `shownTracks` |
| WorkingOn/ergoSpecimen | 4 | 4 | the same, `ergoLook` |
| WorkingOn/printLab (Chati's) | 0 | 4 | not a refusal of a body: a print of a label argument reads the label's name (below); `mode(kind)` then sets "kind", nothing is shown, and `windowClose` refuses for want of a shown form |
| (after THE FINISH) | | | printLab 0 and 0, the same output; runClickList and testClickList 0 on, respelled; ergoSpecimen as above, Chati's, left |
| incant/lookup | 0 | 0 | `lookupIndex` prints `grup -- 0 [ 0 ]` off and `grup -- [ ]` on: a lookup that misses prints nothing (D3). The line was wrong before (it prints the cursor's own name) |
| incant/pop/containerT | 0 | 4 | `tilGrup` holds `zed ~~grup`, which parses on neither road: off it says ERROR and exits 0, on it is refused by name. containerPop.sh is not on the checklist |
| seven fixits (bodyParseFailExitsZero, codedFlagClears, elseSemicolonCrash, multiArgLosesBody, oldRoadForStarWalk, opEqFoldsMidRun, silencedCompileSucceeds) | | | each shows an old-road defect in an unmarked body; on, the body is read on the new road, which refuses the spelling by name or reads it right. Candidates to retire by mapping |

A form file run alone builds only the bodies its show reaches; a body reached by a click is built at the click. Not forced here.

**Found on the way, cured in kant: a rule named as a call's argument.** `incant/frontier` station 1 calls `parser(frRule)` and did not build. EXPRESSIOn took a rule that carries an action for an operator (its action is its method, so it has an instruct type). One line in `incant/kantGrammar` (`ruleIsAName`); `incant/pop/ruleArgT`, 3 rows, H7 run. The frontier reads exit 0 as banked.

**Found on the way, cured in THE FINISH (below): a print of a label argument** read the label's name. `incant/pop/strLabelArgT`. One customer found: printLab.

**TWO, the 13 rows.** Heap 1, nine, pinned as section 17's table says: oneRoadT's second line is `oneRoad = 0;` (the way back, before any body is built), its off run keeps that line and is the row that keeps the way back running, and a new run with both switch lines out is the shipped state; kgSwapT counts the 23 bodies' own lines and says every other line is one of the fixture's ko and sw bodies; sayRoadT's control marks its two bodies `oldRoad`; warmupT's no-warm-up directory carries a setup with the switch off. Heap 3: DN-2 prints nothing (D3), RE-6 fires 3 for 2, both re-pinned by sentence.

**pointerT X: the star still binds before the subscript.** Measured with a subscript-first-by-hand control in one body, both roads:

| spelling | old road | new road |
|---|---|---|
| `*bag["k"]`, the bag a plain field | 0, and the ERROR line | nothing |
| `bag["k"]` | the value | the value |
| `e := bag["k"]; *e` (subscript first, by hand) | the value | the value |
| `*bag` alone | 0 | nothing |

Row 1 reads as row 4 on both roads, never as row 3. The new road prints nothing and says no line (a star on a field that holds no group yields null, Tony's star ruling); the old road printed 0 and `ERROR unary * on ptBagP`. X is pinned at nothing with X2, the by-hand row, as its discriminator by value. The witness row was red in the bank already and stays.

**THREE.** (a) A print format covers one item only, the one after it (Tony, 2027-01-02 10:16). The seat is `printWalk` (`Instruct.rtn`, `oneItemOnly`): the three slots are cleared after each item; a shortcut is spacing, not an item. Count first, 733 files with a probe armed (not kept): ONE print relied on a format lasting past one item, kgOnceT's `cerr "KO-BODY [" 7 #5d "]" koV`, respelled with the format before its item. The closing `#s` is out of unitTests' formatTest and reference's two lines. printFormatT PF-9 to PF-12, with the old reading as the "today" column (H7, seal 695's binary). (b) `w = 50%;` in an action keeps the new road's wording, "% takes two, it was given one" (Tony, 10:20); percentT's row re-pinned by sentence.

**FOUR. Cost, five runs each, the same binary, seconds.** A start 0.13 off, 0.13 on. A show of IBkant to the test PDF 0.30 off, 0.29 to 0.30 on. chati 0.84 both. tester 0.73 both.

**What a user reads when a body does not build.** Two lines, then the engine's:

    REFUSED FOr a trailing attributes / members -- on the new road the filter goes before the cursor: for members x in y; or for attributes x in y;
    REFUSED playlistCounts -- does not build on kantGrammar, and oneRoad is on; it is not read on the old grammar (the mark oldRoad keeps a body there) [line 98]
    ERROR processCode: playlistCounts parse failed

The first line is the one to act on and it carries the cure when the grammar has a named refusal for the spelling. The second names the body and the line of the call. A reader who has never heard of two roads cannot act on the second line: "kantGrammar", "oneRoad", "the old grammar" and "the mark oldRoad" are all ours, and "[line 98]" is where it was called, not where it is written. Where the first line is missing or is about the machinery (`kgInst -- Operator +% -- an operand that is nothing`, the rule-as-argument case before its cure), the reader has nothing. Proposed wording, not built: `REFUSED playlistCounts -- this action's body could not be read; the line above says what it met`.

**Fleet, the switch on as shipped.** pop 4890 green, 59 red: the banked 59 by name. formsPop 929 and 1 (F-149). Ladder PASSED, printPop 0, ddPop 5 and 1, decodePop 0, frontier 0: as banked. Canary 531.

**FIVE, once bought.** Clod need not: mark a new body `newRoad`; say `kgSayRoad` for a new registry; write an old-road twin row for a new fixture; run anything twice with the switch off and on. The marks still in the tree: `newRoad` 492 under incant (464 in incant/pop over 77 files, 11 in fixits, 4 in unitTests), 14 in IncantForms/Windows, 68 in WorkingOn; `oldRoad` 219 over 47 files. Proposed sweep, NOT done: (1) take `newRoad` off every body, a directory a commit, the fleet unmoved as the certificate (a mark on a body that is new-road anyway changes nothing); (2) take out the two `kgSayRoad` lines and the action; (3) list the 219 `oldRoad` marks by reason (a reference arm a row reads; a spelling the new road refuses; the old jit's) as the work list for step 7b and step 8; (4) retire the seven fixits above by mapping.

### 19b. THE FINISH (Clay's GO 5 THE FINISH of 2027-01-02 12:00; the same branch, before its buy)

**ONE, the label argument, cured.** The cause in a line: the print walk follows one holder from any field, `argument` is a binding that is itself a holder, and a rule's label is a holder of what it matched, so a label handed to a call printed as its own name. The other operators read the binding first (`followArgument`); print did not.

| where the label argument is printed | old road | new road before | new road now |
|---|---|---|---|
| alone (`cerr argument`, `print argument`, `string $argument$`) | what it matched | the name | what it matched |
| beside another item (`cerr "x" argument`) | the name | the name | what it matched |
| `= argument` | what it matched | what it matched | what it matched |
| handed on to a second action and printed there | not run | not run | what it matched |
| the body compiled by the kant jitter | | not run | what it matched |

The old road is left as it reads (the freeze). With `jitter;` before a body's first call the body is the old C++ jit's, on the old grammar, and reads as the old road's column.

**The cut.** First cut: read every binding before printing. It moved four rows: holderMissT's two D2 rows (`dumpField(h)` printed `hmH=5` for the ruled `hmH=hmLeaf`: a holder handed to a call is the holder itself, Tony 2026-12-28), ruleReturnT RR-0 and RR-2. Narrowed to a binding bound to a LABEL (the label's own mark): the four rows read as banked, and a holder still prints as the holder. Seat: `printWalk`, `Instruct.rtn`, `printedArgument`, one line. Not looked at: a label in a form's `{text}`; a `{name}` there is read by its path in a registry, and no call hands it an argument.

printLab: exit 0, its output byte for byte the switch-off output.

**TWO, the wording.** With the switch on, a body that cannot be read says `REFUSED name -- this action's body could not be read; the line above says what it met`, and where nothing was printed while it was read, `... no hint was given` (the engine's `parse failed ... failed at` lines follow either). Seat: processCode, `plainWording`. The hint is the grammar's own mark (`refusalSaid`, `bodyRefused`) or an engine refusal during the read. A body marked `newRoad` keeps its old wording. Rows: oneRoadT's three and percentT's read the first wording; a new row reads the second.

**THREE.** runClickList and testClickList respelled (`for members x in y;`), three lines; both exit 0 with the output they had with the switch off. ergoSpecimen is Chati's and is left.

**Fleet.** pop 4890 green, 59 red, the banked 59 by name. formsPop 929 and 1, ladder PASSED, printPop 0, ddPop 5 and 1, decodePop 0, frontier 0. Canary 531. Outside the fleet, 144 files off against on: 132 the same; the two respelled drivers now differ the other way round (their new spelling is refused with the switch off).


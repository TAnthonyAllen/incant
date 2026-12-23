# lastREF becomes a local: the read-only look

Read-only, 2026-12-09 (kant; SEQ 856, assigned by Clod; Clay's GO 3 of 2026-12-09 10:20; Tony's ruling of 2026-12-07 11:31 to 11:39, docketed; the note is in IncantForms/WorkingOn/parked, lastREF BECOMES A LOCAL).
Nothing was built on trunk. Item 6 was measured on a scratch clone (the three repos at seal 589, a bare retok there equal to the committed files first), since deleted with the session.

**One plain line:** nothing is broken by looking; if a call puts lastREF back on return, seven rows move (five in pop.sh, two in the jit ladder), all named below; and the new road's bare accessor does not read lastREF at all today, it reads the accessor's own number.

## What the engine does today (read, and each line checked against the text)

One field, `lastREF`, made in GroupControl.twk as a pROPERTIEs entry and held in GroupRules. Its writers, all of them (searched `*.rtn` and `*.twk` for lastREF; the search covers every engine source the build reads):

| who | where | what it writes |
|---|---|---|
| a call | `runAction`, GroupActions.rtn | the argument; the action itself when there is none. Never put back |
| the old road's loops | `aCTionFOR` and kin, ruleActions.rtn | each walked member; at the loop's end what it found before the loop, or cleared |
| the iterate steps | `opPlusPlus`, `opMinusMinus`, Instruct.rtn | the member stepped to |
| `@` | `opLastREF`, Instruct.rtn | its operand |
| the kantJit door | GroupActions.rtn | saves and puts back by hand around its two calls |

Its readers: `opDot` and `opSetFlag` with no left operand (the bare and leading-dot forms), `accBare` (the old road's bare accessor), `measure.twk`'s witness, `opDebug`.

## The six questions

**1. At a file's top level, outside any action, what is lastREF?**
Measured: before any call a bare `taG` reads 0, lastREF holds nothing. After a call it holds whatever that call, or the last thing inside it, left: after `lOld(lArg)` whose last line was `@lArg`, the top level read lArg.
With the put-back (item 6) the top level reads 0 before and after every call. So "nothing gets left behind" makes the top level always nothing, and fixit setFlagTopLevel (a `:.` at the top level works only after some call primed lastREF) stops being hidden by any call. **For a ruling:** at the top level a bare accessor reads nothing, or refuses by name.

**2. In a rule's action, fired on a label.**
Read, not run. No rule machinery writes lastREF: the population above is every writer. A rule's built-in action (the aCTion methods) and a rule's coded action that is bound directly (processAction, not runAction) run with lastREF as the last call or loop left it. A coded action reached through runAction gets the argument, as any action. So today it is "whatever was there", which is the leak itself. **For a ruling:** in a rule's action lastREF is the label it fired on (its input), or nothing.

**3. After a loop ends.**
Measured, old road, in an action called with lArg: at entry lArg; inside `for lk in lBox;` one, then two; after the loop lArg again. So the old road's loops already put back what they found. That stays. (On the new road a bare accessor cannot show it today: item 5. lastRefT's W row reads the walked member on both roads through its own witness.)

**4. Kant that names lastREF itself.**
Searched incant/setup, utilities, kantGrammar, kantJitter, kantInKant, grammar, query and the fixtures for lastREF. Live uses are exactly two pairs, both at a file's foot, outside any action: `kgKeep := *lastREF; kgBindAll(); lastREF := *kgKeep;` (incant/kantGrammar) and the same with kjKeep (incant/kantJitter). The rest are comments (setup, utilities). No action body names it.
Once a call leaves nothing behind, both pairs and the door's two lastREF saves have nothing to do and go. At a file's top level the name would no longer be a field at all, so the pairs must go in the same stroke; left in place, `kgKeep := *lastREF;` would mint or refuse. Inside an action, naming lastREF stays lawful as the local's name if Tony wants `@` and a read of it to have a spelling; nothing today needs one.

**5. What the new road's bare accessor reads today, and why it is 1.**
It is not 1 for every accessor. Measured in a marked body called with a field that has three children and the text hello:

| bare | old road | new road |
|---|---|---|
| taG | lArg | 1 |
| texT | hello | 4 |
| listLengtH | 3 | 5 |
| datA | 13 | 6 |
| isMembeR | 0 | 35 |
| noPrinT | 0 | 29 |

The new road reads the accessor's own number: its entry in GroupFields. The name resolves as an ordinary name, to the registry entry, and the entry's value is its place in the table. The old road's expression builder has an arm for a GroupFields name standing alone (`accBare`, ruleActions.rtn: the dot with no left operand, through lastREF); the builder incant/kantGrammar uses has no such arm. So it is not a wrong lastREF on the new road: lastREF is not asked. `x = listLengtH;` stores 5 the same way. The dotted form (`argument.taG`) is right on both roads.
The jitter: with the kantJit door on, the same body printed the same numbers. incant/kantJitter names lastREF only in its foot's pair and has no bare accessor arm. Whether the body ran native in that run was not checked. The old jit's accessor arm (`jitEmitDot`) calls opDot, so it reads lastREF as the old road does.

**6. How many fleet rows move when a call puts lastREF back on return.**
The change, in the clone: `runAction` keeps what lastREF held at entry (the held field and its data flag) and writes it back at its one exit. Two lines. Canary 492 before and after. A switch in the same binary left the leak on as a control: with it, pop.sh read 4359 green, the same as the unchanged binary, so the rows below moved for the put-back and nothing else.

| instrument | unchanged | with the put-back |
|---|---|---|
| pop.sh | 4359 green, 63 red | 4354 green, 68 red: the same 63 and five more |
| jit ladder | passed | two rows red |
| formsPop | 813, F-149 red | 813, F-149 red |
| printPop | 0 | 0 |

**Seven rows, by name:**

| row | read | was | what it is |
|---|---|---|---|
| pop.sh lastRefT X after a call in the item | lrAlpha lrBeta | lrOther lrOther | PINS the leak: in a walk, after a call in the print item, lastREF was the call's argument; now it is the walked member again |
| pop.sh lastRefT Y before a call in the item | lrAlpha lrBeta | lrOther lrOther | the same pin (the whole item is evaluated before the read) |
| pop.sh lastRefT Z the next statement | lrAlpha lrBeta | lrOther lrOther | the same pin, one statement later |
| pop.sh prefixOpT PX-49 `.` (a unary, pinned), the new road's print item | r1 | r0 | LEANED on the leak: a `.` with no left operand read what an earlier call left; now there is nothing and it refuses |
| pop.sh prefixOpT PX-50 `:.` new road, print item | r1 | r0 | the same, for `:.` |
| jit ladder JC, the jitted walk matches the oracle | the jitted half prints nothing | 8 lines | LEANED: the old jit's recursive walk (jitDfProbe) reads a bare accessor after its own call returns. Not chased further |
| jit ladder JC never reached depth 3 | red | green | the same failure seen by the depth guard |

The three lastRefT rows read, after the change, exactly what Tony's ruling says they should (the walked member). No forms row moved: utilities and the forms do not lean on the leak, by this measure. What it does not cover: a form only shown by hand, tester, and incant++.

## 7. Is queryAt the same fault, and did GO 1's cure point at a general one?

Yes, the same family, and it showed two faces. queryAt, queryNow, queryN, queryKey, queryReq and queryBuf were fields in a registry that an action wrote while it ran, so anything else that ran in between (a query inside a query, or the walk itself when the registry was the source) could change them behind the action's back, or meet them as data: that is lastREF's fault exactly, one shared field written by every call. The cure in GO 1 was to give each run its own record, made when the run starts and handed on as the argument, so the state belongs to the activation and to nothing else; no skip list, no save and put back. That is the general cure Tony's 11:34 line names ("it uses global fields and those fields can be changed in an action"), and lastREF as a local is the same move made in the engine. One more link: lastREF is itself a pROPERTIEs entry and a holder, as currentMETHOD is, so a query over pROPERTIEs met it as a candidate; GO 1's rule that a holder is no candidate passes over both. Once lastREF is a local it is no registry entry at all. The census this suggests, not run: the other fields kant actions write in Utilities and pROPERTIEs as working state (tempField is the engine's own example).

## The try and buy I would propose, smallest first

1. **A call puts lastREF back on return** (runAction, two lines, as measured). In the same stroke: the two foot pairs (kgKeep, kjKeep) and the door's lastREF saves go; lastRefT X, Y, Z are re-pinned by sentence to the walked member; PX-49 and PX-50 re-pinned to the refusal or respelled; JC looked into before the buy (the one row I cannot yet explain). This alone is "nothing gets left behind".
2. **The new road's bare accessor reads lastREF**, as the old road's does (an arm in kantGrammar's builder; kant, no C++ expected). Cures fixit newRoadBareTagInFor; scopeValueNewT SV-9 and emptyCallT rows b and c, pinned as read today, are re-pinned to the old road's answers. kantClearWalked, as Tony respelled it, is the specimen: after this step it reads right on both roads.
3. **The loops and `@` on the new road** checked against the old road's, one fixture, both roads, by value (lastRefT widened); cured where they differ.
4. **lastREF becomes a true local**: a slot of the action, as argument is, set on entry; the GroupRules member and the pROPERTIEs entry retire (a groups.ext line, a tokall, the old jit's reads re-aimed). The largest step, and the only one that needs rulings 1 and 2 below settled first.

Each step is its own buy. Steps 1 and 2 do not depend on each other; 1 is the engine, 2 is kant.

**Tony must rule:**
- (a) At a file's top level: a bare accessor reads nothing, or refuses by name (question 1).
- (b) In a rule's action: lastREF is the label it fired on, or nothing (question 2).
- (c) The seven rows: the three lastRefT pins move to the walked member (they then say what the ruling says); PX-49 and PX-50 become refusals; JC is looked into first.
- (d) Whether naming lastREF inside an action stays lawful (question 4).
- (e) The order: step 1 first, as proposed, or step 2 first since it is what his respelled kantClearWalked needs.

**RULED (Tony, 2026-12-10, 08:49 to 09:00, one at a time; as taken down in `IncantForms/WorkingOn/parked`, lastREF, TONY'S FIVE RULINGS):**
- (a) At a file's top level a bare accessor REFUSES BY NAME (no warning channel exists yet; if one is built, this may move to it). Shape: `REFUSED taG -- a bare accessor at a file's top level has no field to read; write the field: x.taG`.
- (b) In a rule's action lastREF is the label it fired on (actionLabel), as any action's is its argument on entry; a bare taG there reads the label's tag.
- (c) lastRefT X, Y, Z are re-pinned to the walked member; prefixOpT PX-49 and PX-50 become refusals by name, as (a); the jit ladder's JC is looked into and reported before any buy.
- (d) Naming lastREF stays lawful inside an action, as the local's name (as argument is); at a file's top level the name refuses by name, as (a). The foot pairs (kgKeep, kjKeep) and the door's saves go in step 1.
- (e) Step 1 (a call puts lastREF back, the engine) before step 2 (the new road's bare accessor reads lastREF, kant).

Step 1 is built and bought (seal 593, SEQ 863). Step 2 is built and bought (seal 614, SEQ 892):

## Step 2, as built (SEQ 892, 2026-12-16; Clay's GO 1 of 09:01)

- **The arm:** incant/kantGrammar, EXPRESSIOn (`bareAccessor`): a name out of GroupFields standing alone becomes the instruct `. name`, the dot with no left operand, which opDot already reads through lastREF. Kant only. EXPRESSIOn is a body pass two rebuilds; the arm is in its one source, so pass one and pass two both carry it, and the fixture reads the same with kgPassTwo off.
- **C++ it did need:** the new road's `for` never wrote lastREF, so a bare taG in a loop read the action's argument. Instruct.rtn forWalk now sets it to each member walked and writes back what it held at the walk's end (`walkedIsLastREF`). This is part of step 3 above; iterate already did it.
- **The rider (ruling d):** ruleActions.rtn aCTionNamE (`lastRefAtTop`) and the new extern atFileTop.
- **The fleet, run before any pin was touched:** four rows moved, all in pop.sh: scopeValueNewT SV-9 and emptyCallT b and c (named in the order, re-pinned), and emptyCallT g, which the order does not name: it holds b's value twice, compiled and interpreted. g was left red for Tony, who had it re-pinned with b at the buy.
- **After a prefix** (`-listLengtH`, `!noPrinT`) the name reads its own number on BOTH roads: the old road's accBare is not asked after a prefix. The arm keeps the old road's answer; as read, not ruled.
- **Known gaps** (filed as fixits topForLeavesLastREF and ifLastREFArmRuns at the buy; the first is cured, SEQ 895, seal 615): on the old road a `for` at a file's own top level leaves lastREF on the last member, so after one a bare taG reads that member, and naming lastREF is not refused (aCTionFOR writes back only what it found, and it found nothing). `if lastREF;` at the top level refuses by name and its arm still runs, as after any refusal raised while a condition is read (`if .5;` does the same).
- **The specimens:** kantClearWalked's `hasTraitS + hasMemberS` read 50 for every field on the new road and now reads as the old road does; kantSetTargetFlag's bare reads are right on both roads, but it always answers 0 for a member: `ktfUp.datA` is the holder's own kind, 6, not the parent's. fillDownAcross's line 133 reads right with a bare taG again. None is respelled.

## Step 3, as measured (SEQ 893, 2026-12-16; Clay's GO 1 of 09:48). Rows only, bought, seal 615

- **The loops and `@` agree on both roads; nothing needed curing.** incant/pop/loopAccessorT: 70 lines, the same on the old road, the new road and compiled. A counted `while` or `do` writes nothing on either road; a cursor's `++` and `--` write the member, and both roads run the same two methods (opPlusPlus, opMinusMinus); `@` is opLastREF on both.
- **After a cursor loop** lastREF keeps the last member after `++`, and holds nothing after `--`. So a bare accessor after a `while --c` that ran out refuses, and in the words for a file's top level though it is in an action. Both roads.
- **`@x.y` differs, and so does every prefix but `*` before a dot.** The old road takes the prefix of y, the new road binds it to x. `++x.y` bumps y on the old road and x on the new, with no refusal; `-x.y` and `!x.y` refuse on the new. The two rulings point two ways: R1 of 2026-10-06 (a prefix binds its name first, every prefix) is what the new road does before a dot; the operator classes (only `*` is accessClass) are what the old road does, and what the new road itself does before a subscript (`-x["y"]` is -(x["y"])). Pinned as read. RULED (Tony, 2026-12-16): only `*` binds its name first, so `++x.y` bumps y; the new road's cure is docketed (Topics/kant).
- **`print "item" @x:;`** loses one of the two on each road: the old road drops x, the new road drops item. `!` and `@` both, so it is the prefix after a print item, not lastREF. Pinned as read.

## Step 4, the census before the build (2026-12-23; Clay's GO 2 of 09:40). Read-only; stopped at a fork

Nothing built. Counted in a scratch clone of trunk (516cb965) with a witness at each read and write, over pop.sh, formsPop
and the jit ladder; the clone's fleets read as banked (pop 4722 green and 59 red, formsPop 884 and 1, the ladder passed).

**Every writer of the global today** (engine source; `*.rtn`, `*.twk`, searched by name):

| who | where | what |
|---|---|---|
| a call | runAction, GroupActions.rtn | keeps what it held, sets the argument (the action when none), writes back at its one exit |
| a rule's action | processAction, GroupActions.rtn | keeps, sets the label it fired on, writes back |
| the old road's for | aCTionFOR, ruleActions.rtn | keeps, sets each member, writes back |
| the new road's for | forWalk, Instruct.rtn | the same |
| a cursor's `++` and `--` | opPlusPlus, opMinusMinus, Instruct.rtn | the member stepped to; nothing written back |
| `@` | opLastREF, Instruct.rtn | its operand |
| the new road's top statement | Instruct.rtn (topHoldsNothing) | keeps, empties, writes back |
| a compiled call | jitChanPushRT and jitChanPopRT, jitEmitters.rtn | keeps, sets the argument bound, writes back |
| the old jit's three ways in | jitEmitters.rtn (enteredAsACall, three sites) | keeps, sets the action, writes back |
| the field itself | GroupControl.twk (the pROPERTIEs entry), GroupRules.twk (the member), groups.ext (its mirror) | made once |

**Every reader:** opDot with no left operand (the bare accessor and the leading dot, both roads; the old jit's jitEmitDot
and the kant jitter's code both reach it by calling opDot at run time); opSetFlag with no left operand (never ran in the
three fleets: 0 reads); aCTionNamE and atFileTop (the refusal at a file's top level); `lastRefOf`, the fixtures' witness
(measure.twk); opDebug (reads it into a local nothing uses).

**Kant:** no live line of setup, utilities, kantGrammar, kantJitter, kantPassTwo, query, the forms, the tutorial or
IBkant names lastREF (comments only; one mention in Controls/styles, a comment). kantGrammar's bareAccessor arm builds the
dot with no left operand and names nothing. Seventeen fixtures name lastREF or lastRefOf.

**The count** (events in the three fleets): 5,870,777 reads and writes. All but 486 happen with an action running.

| where it happened | writes | reads | reads that found a field |
|---|---|---|---|
| inside a call or a rule's action | 5,661,132 | 209,159 | not counted apart |
| the new road's top level (inside TOPSTATEMENt's action) | 13 | 7 | 0 by ruling (a) |
| no action at all | 401 | 65 | 56 |

The 56 reads with no action that found a field:

- **52 are the old jit's**: jitDfProbe (40 over pop and the ladder) and jitIterTwice (12). They run a compiled body
  through `testing()` and its kin, and the engine already treats that as a call of that action (enteredAsACall). They
  belong to an action; the witness only counts runAction.
- **4 are one fixture, topForRefT TF-1**: `for g in tfL; cerr "TF member" taG:;` at an old-road file's own top level.
  The old road's top-level statements are run by the engine's built-in rule actions; no kant action is running, so
  **there is no action for that member to be a slot of.** No form and no library file does this (formsPop: no read and
  no write outside an action but 12 cursor steps nobody reads).

The 401 writes with no action are top-level loops and cursor steps in 76 fixtures of pop and formsPop and the ladder's rungs; nobody reads them.

**The fork, Tony's:** inside a `for` at an old-road file's top level, a bare accessor
- (i) goes on reading the member: the top level keeps one slot of its own, held by the engine, with no name and no
  pROPERTIEs entry. Nothing moves. The new road's top level needs nothing: TOPSTATEMENt's action has a slot.
- (ii) refuses, as a bare accessor does anywhere else at a file's top level (ruling a). TF-1 is re-pinned; the two
  roads' top levels then differ unless the new road's for refuses there too (pop rows fo.FO-7 and ar.AR-8 loop there;
  none reads a bare accessor in the loop).

**What "a slot of the action, as argument is" runs into.** `argument` is found by name when a body is built. lastREF's
readers and writers are operators at run time (the dot, for, `++`, `@`), and an operator is not handed the action it
runs in. So they must reach the slot through "the action running now", which the engine keeps in currentMETHOD: a
pROPERTIEs holder of exactly lastREF's kind, set by processAction only (a compiled call does not set it). The other way
is to put the slot into each instruct when the body is built: both grammars' builders and both jits.

**The split I propose** (each its own buy):

- **4a. Rows only.** Chati's recursion (a bare taG, listLengtH and hasMemberS before and after a recursive call inside a
  for) as a fleet row on the old road, the new road and after `jitter;`. Measured today in a scratch fixture: the two
  roads agree, 10 lines each, and after the call returns the bare names read the caller's member; dpFind finds its
  winner. (After `jitter;` the walker is not jittable, -8, and runs interpreted: the same lines.)
- **4b. One door, no behaviour change.** Every site above reaches lastREF through one engine function. The generated
  diff is the re-aim and nothing else; every fleet reads the same.
- **4c. The slot moves behind the door.** The action's slot, made at entry and kept by the frame's save and restore, so
  recursion holds by construction; "the action running now" is set by every way in (runAction, processAction, the
  compiled call, the old jit's three); the member, the pROPERTIEs entry and the groups.ext line retire; a tokall and the
  full-tree diff. Needs the fork ruled first.

4b and 4c together are more than what is left of a morning; 4a and 4b are a morning.

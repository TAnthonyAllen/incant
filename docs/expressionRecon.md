# Expression recon

Dispatch: clay-to-clod expression recon, step 1 (Tony's rulings 2026-10-06). **A map, no design, no proposal; the order of
what follows is Tony's to set after reading it.** Two read-only passes (one traced and ran probes, one read every builder
and reader); the probes that carry a claim were re-run by Clod on trunk `7f7dcac` and agree. Probe files:
`scratchpad/expr/p1..p5` (session scratch, not in the repo); each runs with `traceParse();` on and reads the TOKENARM /
RULEDISPATCH callouts. **(read, not run)** marks what was read only.

## ⚠⚠ THE RULED DIRECTION (Tony, 2026-10-06, D1-D6) -- read this first

Ruled at the shutdown of 2026-10-06, on the step 1 map and the step 2 probes below. **The direction is ruled; the
executor kinds and the instruction layout are not -- they are designed on a try-and-buy branch (D5).**

- **D1. Expressions walk LEFT TO RIGHT.**
- **D2. No arithmetic precedence: arithmetic folds strictly left to right.**
- **D3. Tiers by split, loosest first: assignment, then `&&`/`||`, then comparison, then the arithmetic fold; left to right
  within a tier.** Tiers are expected to live in grammar rules, with each operator's tier as data in incant/setup.
- **D4. An operand is prefix, name, postfixes; prefixes bind to the name first.** `*block(code)` is `(*block)(code)`
  (the uniform form of the 10-05 `*a.b = (*a).b` ruling; R1 of 2026-10-06; narrowed 2026-12-16, only `*` binds first: section 4).
- **D5. Structural dispatch is fixed at instruction build, one executor per kind; run-time choices live inside the
  executor.** Executor kinds and instruction layout are designed on a try-and-buy branch, whose first measurement is P1's
  open question -- does one instruction ever switch arm -- answered with a code tap on the instruction node itself.
- **D6. Before the branch: pin on TRUNK, at today's values,** the KANT-43 split fixture (`qa * qb + qc` = 23 against
  `2 * 10 + 3` = 26, and the `-` pair: `qa - qb + qc` = -5), P2's seven sites (jitAttrPop:69-70, utilities:67, 70, 72, 75,
  302), and the utilities `&&` lines -- **wrong today, expected to move** under D1-D3.

**The migration this implies, from P2/P3:** seven sites in three files change value; two are pinned by jitLadder rung JA
(25 / 75 / 125), whose fixture comment already expects the left-to-right 17; the five utilities comparisons are wrong today
under either strict direction and come right only with D3's comparison tier.

## Candidates (D5 try-and-buy) -- recorded, nothing built

### C1 -- Tony's accumulator runOP, walked left to right (SEQ 310 R3, Tony 2026-10-06; verbatim from the dispatch)

Tony's runOP from an earlier interpreter, turned to walk left to right. The walk feeds
runOP one field at a time: the first operand becomes the running value, an op is
parked, the next operand fires (running op operand) and the result becomes the running
value. Assignment: `A =` at the head is parked and fires last. && and || decide on the
running value and reset rather than combine: && false -> skip to the next looser op
(or the end) with false; true -> start a fresh running value on what follows. || is
the mirror. Operands arrive finished per D4 (prefix, name, postfixes). The running
value belongs to the expression being executed, not to a shared field (nesting).
The exercise: simplified interpretXP and TokenXP feeding a separate runOP, beside
today's trio behind a switch, run over the difficult list. A design exercise and proof
of concept; careful coding only on a buy.

**Its measuring stick is on trunk:** `incant/pop/exprPinT`, pinned in `genLadder/pop.sh` at today's values with the
intended value beside each row (SEQ 310 R1/R2). `a = b = c` is HPDL and not on the list (R4); kant has no parenthetical
expressions (R5). **Open edge, Tony's to rule:** `qa > qb + qc` -- refuse by name, or the left fold.

**New from the pins (measured 2026-10-06, kant, trunk):** `!f(x)` loses its call the way `*block(code)` does -- neither
`!fTrue(qa)` nor `!fFalse(qa)` runs its action, and both leave a tag echo (rows O3, O3b, and the RAN count). `fFalse() &&
gSay()` runs `gSay` (S3). `utilities:302`'s `across > 0 || down > 0` reads 0 for across 0, down 5 (U302a).

### ⚠⚠ C1 BOUGHT IN PRINCIPLE (Tony, 2026-10-06, SEQ 312 R1) -- branch `expr-accum` stays pushed and UNMERGED

**`expr-accum` (Groups `31069dc`, support `fc72698`) is the reference for a careful build in a clean session; it is a
PoC and is not merged.** Built beside today's trio behind `INCANT_EXPR_ACCUM`: one gate atop aCTionTokenXP hands the label
up untouched; ExpressioN's actor is `interpretXPaccum`, which flattens each TokenXP label to raw pieces and decides by
position into ONE flat list; `runOPaccum` runs it, recursing at the parked head and at `&&`/`||`. Full report
clod-to-clay SEQ 222.

**Rulings with the buy:** print lists keep the position rule -- a prefix after a print item needs a separating
shortcut (`,*x`, `:*x`, any non-operator shortcut, multi-character included); the 10 fixtures' respell belongs to the
careful build (R2). `return falseResult;` reading truthy is banked as Clod's fixit `falseResultTruthy` (R3). `a = b = c`
stays HPDL (R4).
⚠⚠ **SUPERSEDED 2026-10-27 (Tony, SEQ 435 R1): CHAINED ASSIGN IS ACCEPTED -- `a = b = c` is no longer parked.** It
assigns right to left, as kant's road already does (`righty = kv = qa + qb` leaves both 5, measured), and testerChainT
TC-16 pins it on the chain. This replaces the 2026-10-06 park (SEQ 310 R4 / SEQ 312 R4) above, which stands as the record.

**M1 -- exprPinT, switch on** (qa=2 qb=10 qc=3):

| expression | today | candidate | intended |
|---|---|---|---|
| qa * qb + qc | 23 | 23 | 23 |
| 2 * 10 + 3 | 26 | 23 | 23 |
| qa - qb + qc | -5 | -5 | -5 |
| qa + qb - qc | 9 | 9 | 9 |
| qa / qb + qc | 0.153846 | 3.2 | 3.2 |
| bgSpec * 3 + 2 (jitAttrPop:69) | 25 | 17 | 17 |
| lt + bk * sc, 1 17 3 (:70) | 52 | 54 | 54 |
| utilities:70/72/75 forms at 20 | 1 | 0 | false |
| across > 0 \|\| down > 0: 0 5 / 5 0 / 0 0 | 0 / 1 / 0 | 1 / 1 / 0 | true / true / false |
| x > px && x < pxw: x 5 / 0 / 20 | 1 / echo / 1 | 1 / 0 / 0 | true / false / false |
| a && b \|\| c, 0 1 1 | 0 | 1 | true |
| a \|\| b && c, 0 1 0 | 0 | 0 | false |
| fFalse() && gSay() | 1, g runs | 1, g runs (a) | false, g does not run |
| fId(qa + qb) * qc | 36 | 36 | 36 |
| qa + fNest(qb) + qc | 37 | 37 | 37 |
| *block(src) | pz 0, r3 echo | pz 0, r3 echo (b) | pz 7 |
| -qa + qb | 8 | 8 | 8 |
| !fTrue(qa) | echo, not run | echo (null = false), fTrue runs | false |
| !fFalse(qa) | echo, not run | echo, fFalse runs (a) | true |
| *ph.pMid + 1, pMid 41 | 42 | 42 | 42 |
| hz += qa * qb, hz 1 | 21 | 21 | 21 |
| hw := qa * qb + qc | 23 | 23; its print line lost (c) | 23 |
| hx.noPrinT = hy.noPrinT | 1 | 1 | 1 |
| qa > qb + qc | echo (false) | REFUSED by name | refuse |

(a) `return falseResult;` reads truthy on BOTH roads, and so does a bare `if falseResult;` -- fixit `falseResultTruthy`;
with a body returning 0 both roads skip g. (b) Two causes, apart: on trunk the call is LOST; under the candidate it
reaches BlocK, which drives the HOLDER's name text `[pSrc]` (driveStep). (c) `" star " *hw` -- a prefix after a print item
is binary under the position rule; `,*hw` is the spelling (R2).

**M3 -- P1 answered, on trunk's road** (a tap on the instruction node, reverted md5-identical): 201 fixtures, 10,231
instruction nodes, 30 arm switches. **ONE INSTRUCTION DOES TAKE TWO ARMS**, and only one kind: a call (`op false`) whose
target is a BIN with an installed parse (`Operators`, `UnaryOPS`: isRule 0, hasNewParse 1) takes `runRule` at emit time
and the target's method when interpreted, because arm 3's door is `isRuleTerm() || (jitting && hasNewParse)` (opLenT 20,
tokJitT 6, sweepT 4). The switch is the jitting PHASE, never a change in the target.

**Switch on, the fleet (M2, information):** 1022 -> 757 green; families are the jit road refusing (R4), the
generated-parse road ("no carrier" / "no compiled body"), unescaped print stars, and value movers (pointerT, omModT,
hasActionT ...); spacingT exits 139.

**The careful build opens with a PLAN AND RECON, not a build** (SEQ 312; order Tony's to set): (a) generated-parse bodies
compiling and running under the candidate (the largest); (b) the jit road: a flat list's emit, and the one door that
checks jitting (M3); (c) D5 per road: executor kinds and instruction layout; (d) tier tests from setup data (D3), not
spelled operator names; (e) triage of the value movers and spacingT's 139; (f) the print-list respells (R2); (g) the
switch reading any value as on; (h) separately: driveStep driving a holder's name text. **After the buy lands:** the
TokenXP rule and InvokeArg's UnaryXP alternative leave the grammar, and KANT-43 retires with a dated note.

### ⚠⚠ THE CAREFUL BUILD: PLAN AND RECON (SEQ 313, Clod, 2026-10-07) -- NOTHING BUILT; TONY RULES THE ORDER FIRST (R5)

**Rulings carried (Tony, 2026-10-07):** R0 `opAddAttribute`'s `prior` -> `next` rides the walk turnaround on the
careful-build branch, never trunk. R1 the call is bound in `interpretXPaccum`'s operand build, beside the prefix; `opCall`
takes the method, action and rule cases inside itself. R2 juxtaposition wraps by default (`A += B C D` takes one list);
a per-operator "distributes" property is **banked as a later candidate, not in this plan**. R3 the `opAssign` tap. R4 a
direct runOP entry `(op, target, arg)` retires the per-step `acStep` list; a step node is always fresh, never the running
value. R5 Tony rules the order below before any build.

#### R3 -- the opAssign tap (measured 2026-10-07, trunk, kant, reverted md5-identical)

A tap on both `=` roads (`opAssign` and `jitAssignNodeRT`) printed every call and every call whose argument carries a
non-empty `groupList`. **Population:** every file in `incant/pop` and `incant/pop/jit`, every fixture the checklist
scripts name through `ip()`, and `incant/jit*` -- 209 runs, all exit 0. It would have found a list-carrying `=` in any
fleet fixture, because each fleet fixture is in that population.

| | calls | argument carries a list |
|---|---|---|
| interpreted `=` | 9,534 | **47**, in 10 fixtures |
| jitted `=` | 5 | 0 |

The 47, by what the argument is (target's own list was empty in all 47):

| argument | n | fixtures | the list is |
|---|---|---|---|
| no data, list only (`JSONblock`, `JSONvalue`, decoder records `H4` `H7` `blastRadius` `byteIdentical` `parked`, `BlocK`) | 36 | jsonTest 27, decodeT 5, decode 3, exprPinT 1 (O1's `r3 = *block(src)`) | **the whole value** -- under setData alone the target gets nothing (a tag echo) |
| a string with a `stuff` list (StringXP products) | 8 | printFamily 4, printFamilyNew 2, baselineTests 1, baselineTestsNew 1 | StringXP's parts; setData keeps the string and drops the parts |
| a count with a list (`k7Self`, `Token`) | 2 | kant8T, faceT | members beside a value |
| `xl1`, a juxtaposition list | 1 | printFamilyNew (`n4`) | a list value (R2's shape) |

⚠⚠ **RULED (Tony, 2026-10-07, SEQ 314 R2): setData is PARKED. `=` keeps setContent, and the 47 calls below are the
reason** -- the JSON reader and the decoder assign whole structures with `=`.

So `=` copying a list is **rare (0.5% of calls) but load-bearing where it happens**: the JSON reader and the decoder
assign whole structures with `=`, and under setData-only those 36 would need another spelling. The ruling is Tony's.

#### STEP (c) RECON AND PLAN -- EXECUTOR KINDS (SEQ 317, Clod, 2026-10-07; NOTHING BUILT -- R0)

Measured on `expr-accum` `020672e` in the clone (switch on, `INCANT_ACCUM_TRACE`), unless marked read.

**1. The PoC's instruction shape: ONE FLAT LIST, each operator carrying its tier mark** -- not tiers nested as sub-lists.
The operator nodes in the list are the Operators entries themselves, so their setup flags ride with them. On
`r = *blk(cv) + n * 2 > lim && ok;` (blk := fId, cv 5, n 3, lim 8, ok 1) the trace reads:

```
acX  r · = [assignTier] · acC(false, acU(*, blk), cv) · + · n · * · 2 · > [compareTier] · lim · && [shortCircuit] · ok
```

Prefix and call are already NODES inside the operand slot (acU, acC), built at instruction build. The tiers are not:
they are discovered at run time, op by op. **Value: r = 1, correct**, and every prefix of it is right (5, 8, 16, 1). On
the trunk road `x1 = *blk(cv)` reads a tag echo and the action stops there -- the known lost call. (A first probe named a
field `code`, which is a Keyword, and read wrong on both roads; it measured the probe, not the candidate.)

**2. The executor kinds that shape needs, and what each does at run time** (read, `runOPaccum`, `runOPaccumFrom`,
`runOPaccumOperand`, `interpretXPaccum`):

| kind | node | run time |
|---|---|---|
| FOLD (with the head) | `acX` | if slot 2 is `assignTier`, evaluate the tail from slot 3 and assign it to slot 1; else fold from slot 1. The fold loop: running value = first operand; for each (op, operand): `shortCircuit` -> decide on the running value, skip or recurse on the tail; `compareTier` -> refuse if arithmetic follows before the next connective; else build an `acStep [op, run, operand]` and `runOP` it |
| PREFIX | `acU` | evaluate the operand, apply the prefix entry's method (`-` -> `negate`, `*` -> `deref` by SPELLING, `GroupActions.rtn:1043-1044`) |
| CALL | `acC` | evaluate a built target (acU/acDot/acSub/acC), then `runOP [false, target, arg]` -- runOP's ladder picks rule, action or method |
| BINARY postfix | `acDot`, `acSub` | `method = runOP` on the node itself: today's runOP with the node as its instruction |
| (value) | `xl1` | a juxtaposition list; not executed -- an operand that is a list |

**3. Can the logic and compare tiers share the arithmetic fold's executor?** They do today: one loop, two flag tests per
operator per run. The two answers, with cost:

| | SHARED (today's flat list) | SPLIT AT BUILD (D3 "tiers by split", D5 "dispatch fixed at build") |
|---|---|---|
| shape | `acX` flat, tier read per op at run time | ASSIGN `[target, op, rhs]` -> LOGIC `[part, &&, part, ...]` -> COMPARE `[fold, op, fold]` -> FOLD `[operand, op, operand, ...]`, built once by `interpretXPaccum` |
| executors | one loop with two in-loop branches | four small ones, each with no tier test inside |
| run-time cost | two named attribute lookups per operator per fire (`op["shortCircuit"]`, `op["compareTier"]`), plus a scan for the next connective at each compare | none for tiers; the split is paid once at build |
| build cost | none | ~40 lines in `interpretXPaccum` to split loosest-first; the executors are today's loop cut into parts |
| D5 | the tier is a STRUCTURAL choice made at run time -- against D5's letter | fixed at build -- D5 as written |
| jit road (b) | the emitter re-derives tiers while walking | LOGIC maps to branches and FOLD to straight-line IR directly |

**R4 -- what E1 `qa > qb + qc` (qa 2, qb 10, qc 3) reads under each layout:**

| layout | E1 | how |
|---|---|---|
| SHARED, as built | **refused by name** (row reads empty) | the compareTier guard at `runOPaccumFrom` (`GroupActions.rtn:1098`) sees arithmetic after `>` |
| SHARED, no guard | **3** | `(qa > qb) + qc` = 0 + 3 -- MEASURED (seal 93's H7) |
| SHARED, with a run-time split | **0 (false)** | the split happens IN `runOPaccumFrom`'s compareTier branch: evaluate the right side as its own fold up to the next `shortCircuit` op (a recursion with a stop index), then compare -- the same move the `&&` branch already makes |
| SPLIT AT BUILD | **0 (false)** | COMPARE `[fold(qa), >, fold(qb + qc)]` = 2 > 13 -- by construction (computed from D3, not run) |

The refusal is **not** taken as the intended answer (R4); by D3 the intended value is false, and either split gives it.

**Clod's recommendation for Tony's ruling: SPLIT AT BUILD.** It is what D3 and D5 say in words, it answers E1 without a
guard, it removes the per-operator lookups, and the jit road inherits a shape it can emit. Open edge for the same ruling:
a chained comparison `a < b < c` (COMPARE with three parts) -- refuse, or fold left.

⚠⚠ **RULED (Tony, 2026-10-07, SEQ 318):** layout SPLIT BY TIER AT BUILD, the fold executor runs arithmetic only (R0);
`a < b < c` REFUSED BY NAME, pinned (R1: exprPinT E2 on trunk -- today it refuses by ACCIDENT, a null operand from the
right-to-left fold; the candidate refuses it with E1's message); C5 reads `2 10` plus a length row (R2); c1 and c2 build,
c3 and c4 wait (R3); c4 opens with a census of every reader of the `tag + "InSet"` set (R4).

**c1 LANDED on `expr-accum` `d46aa45` / support `28f0342` (2026-10-07).** Built as three functions, not two, because
measurement said so: `runOP(field)` unpacks into **`runOPslots(op, target, arg)`** -- the instruction's half: follow, refuse a
rebound argument, invoke, the virtual fork, and under jitting the term call, which bakes the RAW slots and replays
`runOPslots` at run time -- and **`runOPdirect(op, target, arg)`** fires on FINISHED operands (D4). The accumulator finishes
its own operands and builds no step list. **The finding that forced the split:** with `runOPdirect` still resolving its
operands, holderT recursed to a stack overflow (exit 139) -- the head's value was the unevaluated `acDot` (`htKid.parenT`,
invoke 1), and `runOPdirect` invoked it again; the old step list had hidden this, because `+%` handed runOP a copy that had
lost its invoke (measured in lldb). That run is c1's H7. **Certificate:** switch off row for row with seal 93 (1073, 0
differ); switch on 757 -> **772**, fifteen rows red -> green (jsonTest JT-2/3/5/TREE, omModT OM-1 x2 / OM-2 x4, ruleTermT
RT-1..4), none green -> red. That those fifteen were the step list's copies is INFERRED, not measured. jitLadder, printPop,
decodePop PASSED; canary 317.

**c2 LANDED on `expr-accum` `2600a8a` / support `7d06fad` (2026-10-07).** `opCall(target, arg)` -- rule, action, method, in
runOP's old order; `callIsRule` is M3's door in ONE predicate, read by opCall and by runOPslots' jitting term-call
intercept, so no instruction changes executor between phases. runOPdirect's ladder: operator, method op,
`isCallable(target)` -> opCall, else the unknown-operator refusal. The accumulator's `acC` goes straight to opCall, with
the dispatch witness kept at its seat (without it `searchNewParseT SNP-0` went red -- measured). **Certificate:** switch off
and switch on both row for row with c1 (1073 / 1075 rows, 0 differ; on 772). **H7:** opCall's action case removed ->
every action call refuses by name through opCall (A1, A2, ... and no values); restored md5-identical. Canary 320.
**Next is c3, the layout -- a real design build (SEQ 318's note): check with Tony before it opens.**

**c3 LANDED on `expr-accum` `15f8b28` (2026-10-07, SEQ 319).** The flat list is consumed left to right and rebuilt
loosest first, ONE NODE AND ONE EXECUTOR PER TIER, set at build: `acA` (runAccAssign, a single step), `acAnd`/`acOr` (left
side, early-out, right side if needed; nested to the left, so `a && b || c` is `(a && b) || c`), `acK` (runAccCompare, a
single step), `acKchain` (a second comparison in one part -- refused by its own name at run time), `acX` (runAccFold, which
asks no operator for a tier). Every item is DETACHED from the flat list before it is re-attached (`accPop`), because
`addGroup` copies a node that already has a parent -- c1's hidden-copy lesson, designed out. `runOPaccumFrom` is gone;
`runOPaccum` keeps the prefix and the call. Canary 331.
**Certificate:** switch off row for row with c2 (1073, 0 differ); switch on row for row with c2 but for **E1, refused ->
false** (reads `qr`, trunk's pin; 772 -> 773). **E2** now refuses as *"a chained comparison (a < b < c) -- refused by name"*
(its rows are trunk-only, read directly). No other mover. Call rows and C3 hold (12, 15, 36, 5, `xl1InSet`, -2); the sample
`r = *blk(cv) + n * 2 > lim && ok` reads 1. jitLadder, printPop, decodePop PASSED.
**H7 -- the ruled one is MASKED (H17), and the masker is named.** Giving the compare node the fold executor stays GREEN:
the compare node already holds two FINISHED folds, so folding `[left, >, right]` is the same single step. The structure,
not the executor, carries the answer. **The unmasked control:** the builder stops splitting at a comparison -> E1 reads
**3** (the left fold) and E2 no longer refuses -- red. Both runs restored md5-identical.

**4. The rest of (c) -- the plan (R2), in build order, each a stroke with its own certificate:**

**(c1) runOPdirect(op, left, right).** runOP's body moves into it; `runOP(field)` becomes the three-slot unpacker for every
existing caller (acDot, acSub, the trunk road). **Snag, from the read:** runOP's rule arm under jitting is
`jitEmitTermCall(field)`, which bakes the INSTRUCTION NODE's address into IR (`jitEmitters.rtn:977-991`) -- so that arm
cannot live in a function that has no field. It moves to opCall (c2), which keeps its call node. The accumulator then calls
runOPdirect with no step list (retires `acStep`; R4 of SEQ 313). Certificate: switch off and on row for row with seal 93.

**(c2) opCall, the CALL executor.** `acC` stops going through `runOP [false, ...]`. Inside opCall, in TODAY's order (runOP's
ladder, so the certificate can be row for row): **rule** -- `isRuleTerm()`, or `hasNewParse` under jitting, which is M3's
door, now inside one executor (interpreted: `runRule`; jitting: `jitEmitTermCall` on the call node); **action** --
`actionType`, `runAction(arg, target)`; **method** -- `isMethod`, `target.method(arg)`, with the target as its own argument
when there is none (`field()`). The invoked-field resolution runOP does first (`target.invoke` -> `target.method(target)`) and
`followArgument` come with it. (h) is NOT in this stroke: it is step 4, inside opCall's rule case.

**(c3) the layout** -- SPLIT AT BUILD if ruled: `interpretXPaccum` splits loosest-first; FOLD / COMPARE / LOGIC / ASSIGN
executors; the compareTier guard retires; E1 moves to false (its pin moves, with a sentence). If SHARED is ruled: the
run-time split in `runOPaccumFrom`'s compareTier branch, and the guard retires the same way.

**(c4) the turnaround.** ⚠ **THE READERS ARE SHARED BY BOTH ROADS, SO BOTH BUILDERS TURN TOGETHER.** Trunk's interpretXP
builds `xl1` right to left (`ruleActions.rtn:1446-1450`, appending the left term after the right), and so does the PoC on
purpose (`interpretXPaccumWrap`'s reverse loop). Flipping the readers while the switch-off road still builds reversed would
reverse every list on that road -- the switch-off certificate could not hold. **So c4 is one stroke:** the PoC builds in
source order (drop the reverse loop), the old interpretXP PREPENDS instead of appending (same source order, still walking
backward), and every reader below flips `prior` -> `next`, in one commit.

**The readers** (census: every `isLIST` in `*.rtn`, `*.twk`, `incant/setup`, `incant/utilities`, `incant/grammar` on trunk,
plus the branch's builder):

| site | reader | walk today | at c4 |
|---|---|---|---|
| `Instruct.rtn:60` | opAddAttribute (`+%`) | prior | **next** (R0 of SEQ 313) |
| `Instruct.rtn:319` | opDivEQ | prior | next |
| `Instruct.rtn:743` | opMinusEQ | prior | next |
| `Instruct.rtn:875` | opMultiplyEQ | prior | next |
| `Instruct.rtn:1333` | opAddMember (`+/`) | prior | next |
| `Instruct.rtn:1352` | opReplaceAttribute (`:%`) | prior | next |
| `Instruct.rtn:1374` | opReplaceMember (`:+`) | prior | next |
| `Instruct.rtn:1073` | opPlusEQisSTRING | `appendGroup(argument, ...)` | read appendGroup's walk at c4 |
| `Instruct.rtn:1129` | opPlusEQstruct | `copyListTo` -- STORED order, i.e. reversed today | becomes source order (a mover, with a sentence) |
| `GroupActions.rtn:70` | printField | prior, or next under `reversePrint` | next; `reversePrint` inverts |
| `jitEmitters.rtn:2627` | jitPrintList (from `ruleActions.rtn:725`) | prior | next |
| `Instruct.rtn:1042/1058/1097/1114` | `+=` kind members | refuse a list | order-free |
| `GroupActions.rtn:592` | pickKindOP | shape test | order-free |
| `ruleActions.rtn:1449`, `interpretXPaccumWrap` | the two BUILDERS | -- | source order |

⚠ **The population's limit, said out loud:** this census finds code that TESTS `isLIST`. Code that walks an argument list
WITHOUT testing the flag is not in it. The c4 certificate (fleet row for row on both roads, movers named) is what covers
that gap.

**C5 red -> green (R2 of SEQ 317):** C5 `fId(qa qb)` reads `xl1InSet` for a reason the turnaround alone does not touch:
`xl1` carries a SET -- the GroupList constructor names a bin-typed item's list `tag + "InSet"` and gives it a character set
(`GroupList.twk:21-26`), and SEQ 313's tap read `xl1` with `data=3` (isSET) -- and `=` copies that across. So C5 goes green
when (i) the list is in source order (c4), (ii) `xl1` stops carrying a set, and (iii) a printed list prints its members.
**The intended printed form is Tony's to state** (the pin asserts one token today); Clod's proposal: the members' values in
source order, `2 10`, plus a row for the list length.

**Context, left alone (Tony):** the `+`, `*` and `?` Operators entries carry `repeatClass`, which is the Modifiers
registry's flag (trace above; seal 92's walk counted it in their list lengths). No row fails on it.

#### STEP (d) RECON -- TIERS FROM SETUP DATA (SEQ 315, Clod, 2026-10-07; recon only, NOTHING BUILT -- R0)

**(a) Where the candidate decides a tier by spelled name** (`expr-accum` `5868d69`, read; every `tag eq "` and
`opFields["` in `runOPaccum*` and `interpretXPaccum*`):

| site | decides | how |
|---|---|---|
| `GroupActions.rtn:1055` (runOPaccum) | **assignment tier** -- a head op is parked and fires last | **15 spellings**: `=` `:=` `+=` `-=` `*=` `/=` `<-` `:%` `:+` `+%` `+<` `+/` `+*` `:.` `<:` |
| `GroupActions.rtn:1099` (runOPaccumFrom) | **comparison tier** -- refuses a comparison whose right side continues into arithmetic | **8 spellings**: `>` `>=` `<` `<=` `==` `!=` `~=` `IN` |
| `ruleActions.rtn:1892/1900` (opIsShortCircuit, opIsOR), called from runOPaccumFrom | **logic tier** and its skip direction | **already data**: `shortCircuit` and `isOR` flags on `'&&'`/`'||'` in setup |
| everything else | **arithmetic fold** | the default: whatever is not in the three above |

Not tiers, recorded so the census is whole: `GroupActions.rtn:1043-1044` map a prefix `-`/`*` to the `negate`/`deref` entries
(spelled, a prefix question, not a tier); `ruleActions.rtn:1554/1602` find the `.` postfix (structural); `acU`/`acC`/`acX`/
`acDot`/`acSub`/`acJux`/`acPostCall`/`acPostSub` are the candidate's own node kinds, not operators. **Untiered entries that
fold by default today:** `=[` `=/` `=%` `=<` (the opGet family), `modedOP`, `%`, and the unbound `|` `^` `?` `>>` `<<` `:>`
`:<` `:-` `GO` `&`.

**(b) Operators entries that carry members** (measured, trunk binary, a walk over Operators reading `hasMemberS` and
`listLengtH` through `:=` captures): **53 entries; exactly one has members -- `'+='`** (hasMembers 1, seven kind members).
Five others have a non-empty list made only of flag attributes (`||` 2, `*` 2, `&&` 1, `+` 1, `?` 1), and `'+='` is the
positive control the walk had to find.

**(c) Does a tier attribute on an entry with members trip bear-trap #56?** Scratch probe: five copies of `incant` in the
scratchpad (setup edited, `IncantForms` linked read-only), each run with a read-back (`dumpContents` of `'>='` and `'+='`)
and an lldb hit count of the `+=` methods, from a fixture whose `:=` holder target falls to the PARENT's own method
(`pickKindOP` has no `+=isGROUP` member) and whose count target takes `+=isCOUNT`. `'>='` carries `tier=compare` in V1-V4 as
the no-members control.

| variant | `'+='` spelling | `tier` reads back | parent method hit | `+=isCOUNT` hit |
|---|---|---|---|---|
| V0 control | today's setup | -- | **opPlusEQ** 1 | 1 |
| V1 | `tier=assign` on the FIRST mention, members on the reopened one | `assign` | **opPlusEQ** 1 | 1 |
| V2 | `tier=assign` on the REOPENED mention, with the members | `assign` | **opPlusEQ** 1 | 1 |
| V3 | bare flag `tierAssign` on the reopened mention | present | **opPlusEQ** 1 | 1 |
| V4 | ONE mention: `operateMethod=opPlusEQ tier=assign` + members | `assign` | **opPlusEQstruct** 1, opPlusEQ **0** | 1 |

**#56 does not bite the tier; it bites the binding.** The tier attribute reads back as written in all four shapes. The one
that fails is V4, #56's own hazard-2 shape (attributes and members on one mention), and what fails is `operateMethod=`: the
parent binds to its LAST member's method (`opPlusEQstruct`; #56 recorded `opPlusEQisCOUNT` under the member order of the
day). Today's two-mention shape is safe whichever mention carries the tier. `'>='` read back `compare` in every variant.

**(d) Candidate spellings, each with its cost:**

| | spelling in setup | reader | cost |
|---|---|---|---|
| **T1** | **bare flags**, the `shortCircuit`/`accessClass` precedent: `assignTier` on the 15, `compareTier` on the 8; the logic tier IS `shortCircuit` (no third flag -- two flags for one fact is two channels, one meaning) | `op["assignTier"]` / `op["compareTier"]` presence, as opIsShortCircuit reads today | 23 setup edits; two 4-line helpers (`opIsAssign`, `opIsCompare`) beside opIsShortCircuit; the two spelled lists go. `'+='` takes its flag on the FIRST mention (V1 shape) |
| **T2** | **one valued attribute** `tier=assign` / `tier=compare` (arithmetic = absent) | `op["tier"]` read, then its TEXT compared | same 23 edits; one helper returning a tier number -- but it compares text against tier names, so a spelling survives in the reader, and a typo in setup (`tier=asign`) silently folds as arithmetic |
| T3 | off the attribute entirely: a bin per tier in `pROPERTIEs`, the `UnaryOPS bin` shape (`AssignOPS bin` listing the 15) | `AssignOPS[op.tag]` | **not needed -- #56 does not bite the tier (c)**; it names every operator a second time, so adding an operator and forgetting its bin drifts silently |

**Clod's recommendation, for Tony's ruling: T1.** It is the shape the tree already uses for this exact question one tier
over (`shortCircuit`), it is a presence test with no text in the reader, and a misspelled flag is a missing flag -- which the
fixture rows (exprPinT's U70/B-rows and the `=` rows) see as a value move rather than a silent fold.

⚠⚠ **RULED T1 (Tony, 2026-10-07, SEQ 316) and LANDED on `expr-accum` `020672e` / support `3d0d354`:** `assignTier` on
the 15, `compareTier` on the 8, `shortCircuit` the logic tier, everything else (the `=[` family included) folds as
arithmetic. `opIsAssignTier`/`opIsCompareTier` beside `opIsShortCircuit`, mirrored in groups.ext; the two spelled lists are
gone. `'+='` keeps two mentions, flag on the first, the reopened one naming #56. **Certificate:** switch on 757 row for row
with seal 91's switch-on run (1075 rows, 0 differ); switch off 1022 row for row with seal 91's switch-off run (1073, 0);
canary 313 -> 315. **H7:** `compareTier` dropped from `'>'` -> E1 `qa > qb + qc` stops refusing and folds to **3**, the one
row that moves; restored md5-identical.

**Carried (R2): C5 `fId(qa qb)`** stays RED in step (c)'s certificate (pinned today at `xl1InSet`; intended a two-member list)
until the turnaround builds the juxtaposition list in source order, and is **not re-pinned as a mover**.

#### R1 -- where the call binds, and whether its argument is one entry

**Read on `expr-accum` (Groups `31069dc`):** pass 1 of `interpretXPaccum` wraps a TokenXP's `InvokeArg` that is
neither a UnaryXP (`.b`) nor a subscript (`fLAG`) in an `acPostCall` piece holding the InvokeArg node; pass 2 builds
`acC` from it with `handleCall(node, cur, term[1])` -- **already in the operand build, beside the prefix**, so R1's seat
exists. `handleCall` hands on `[false, target, arg]`, with `arg` the InvokeArg's group, or the node itself if it has a
list or data, and **no third operand for an empty `()`**.

**The argument is one entry by grammar:** `Parens leftParen-="(" ExpressioN? rightParen-=")"` (`incant/grammar:130`) --
one optional ExpressioN, and `,` is in ExpressioN's guard, so `f(a, b)` cannot arrive at all. Under the candidate that
ExpressioN is built by `interpretXPaccum` like any other, so `f(a + b)` arrives as one acX, `f(a b)` as one xl1 (R2),
`f()` as nothing. ⚠ **Grade: read, plus seal 87's measured N1/N2 (`fId(qa + qb) * qc` = 36, `qa + fNest(qb) + qc` = 37
on the candidate). The C rows below were NOT run on the candidate** -- a branch build was declined this session (see
SEQ 224), so they carry trunk values only. **The stop condition did not fire on anything read or measured.**

**Call rows, trunk (2026-10-07, a copy of exprPinT with six rows added; qa 2 qb 10 qc 3):**

| row | expression | trunk | intended |
|---|---|---|---|
| C1 | `qa + fId(qb)` | 12 | 12 |
| C2 | `qa + fId(qb) + qc` | 15 | 15 |
| C3 | `fId(qa + qb * qc)` | 32 | 36 |
| C4 | `fNone()` (empty argument, returns 5) | 5 | 5 |
| C5 | `fId(qa qb)` | `xl1InSet` | a two-member list (R2) |
| C6 | `fId(-qa)` | -2 | -2 |
| O1 | `*block(src)` | pz 0, r3 echo | pz 7 |

**How the two required shapes come out under the plan:**
- **`a + f(x)`:** flat list `[a, +, acC]`; the running value is `a`; the operand `acC` runs `opCall(f, x)`, the call
  executor picks the action case, and its value is the right operand of `+`. Measured shape: N2 = 37.
- **`*block(code)`:** `*` is an access prefix, so it binds to the name first (D4): `acU(*, block)`; the call postfix then
  makes `acC(acU(*block), code)`. The acU evaluates to the `BlocK` rule and `opCall`'s **rule case** drives it. That
  reaches BlocK today on the candidate -- and then **(h)**: driveStep drives the HOLDER's name text `[pSrc]`, because
  `code` is a `:=` holder and `followArgument` follows only `isArgument` holders. **`*block(code)` comes out right only
  when (h) lands with the call executor**: the rule case reads a holder argument through to what it holds before driving.
- **`!f(x)`:** `!` is not an access prefix, so it wraps the finished operand: `acU(!, acC(f, x))`, and the call runs.

**The call executor (`opCall`), one kind, cases inside (D5):** method (`target.isMethod`), action (`target.actionType`),
rule (`isRuleTerm()`, or `hasNewParse` under jitting -- **M3's one door that reads `jitting` moves inside this executor**,
so no instruction switches executor between phases; the phase is a run-time choice inside it, which is what D5 allows).
`field()` is the same executor with no argument; the method case then hands the target as its own argument, as runOP's
last arm does today.

#### R4 -- the direct entry, and the step list

`runOPaccumFrom` mints a fresh `acStep` per step and `runOP` unpacks it as `field[1..3]`. **Plan:** split runOP's body
into `runOPdirect(op, target, arg)`; `runOP(field)` becomes a three-line unpacker for every existing caller, and the
accumulator calls the direct entry, so **no step list is built at all**. Tony's sketch's `result +% *op *result *grup`
attaches the running value to itself; the PoC already used a fresh node, and the direct entry retires the question --
where any list must still be built, it is a fresh node. The running value's copy-out of `tempField` stays. ⚠ **One
correction to carry into the build: operand order.** runOP's target is the LEFT operand; a right-to-left sketch must hand
`[op, left, right]`, not `[op, running, next]`.

#### R0 and R2 together -- the list's order

The PoC holds juxtaposition lists **right to left on purpose** (`interpretXPaccumWrap`'s `acJux` -> `xl1` loop) so that
`opAddAttribute`'s `prior` still yields source order (probe 2026-10-07: `aoBag +% aoA aoB aoC` reads aoA, aoB, aoC on
trunk). The turnaround stroke builds `xl1` in source order and flips `prior` -> `next` in the same commit. **Owed in that
stroke: a census of every other reader of an `isLIST`/`xl1` operand** (`jitPrintList`, `GroupActions.rtn:70`, any
`iterate` over an argument), because each one walks the order it was built for.

#### R5 -- the proposed order for (a)-(h)

⚠⚠ **RULED AS WRITTEN (Tony, 2026-10-07, SEQ 314 R0).** Step 0 LANDED 2026-10-07: C1-C6 pinned in exprPinT, pop.sh
1029 / 51 (H7: C1's argument and fNone's line mutated -> both rows red by value; restored md5-identical).

**Step (g) LANDED on `expr-accum` 2026-10-07 (`5868d69`, built and measured in a clone outside Dropbox, SEQ 314 R1):**
`exprAccumOn()` in `jitContext.h` reads the switch's VALUE -- `1` on; unset, empty or `0` off; anything else off with one
stderr line. Before it, `INCANT_EXPR_ACCUM=0` switched the candidate ON (pop.sh 757 at `=0`). After: `=0` reads 1022 row for
row with switch-off before; `=1` row for row with switch-on before; the before-binary's `=0` run differs by 556 lines.

**The call rows on the candidate (owed from SEQ 313, measured the same day in the clone, switch on):** C1 12, C2 15,
**C3 36** (trunk 32; intended 36), C4 5 with one fNone line, **C5 `xl1InSet`** (unchanged; intended a two-member list),
C6 -2; N1 36, N2 37, O1 pz 0 / r3 echo as seal 87. The argument arrived as one entry in every row; R1's stop did not fire.

| step | item | why here |
|---|---|---|
| 0 | **pin C1-C6 into exprPinT on trunk**, at today's values with the intended beside (D6's pattern) | the call rows are the measuring stick for step 3; today they live only in scratch |
| 1 | **(g)** the switch reads its value, not its presence | every later measurement is taken through the switch; one line, and an `INCANT_EXPR_ACCUM=0` that reads as ON would void a control run |
| 2 | **(d)** tier tests from setup data (D3) | removes the spelled operator lists from `runOPaccum`/`runOPaccumFrom`; small, and step 3's executors read the tiers |
| 3 | **(c)** executor kinds and instruction layout, interpreted road: `opCall` (R1), `runOPdirect` (R4), the walk turnaround with R0 and its `isLIST` census | the core; everything after it reads its layout |
| 4 | **(h)** the call executor's rule case reads a holder argument through | finishes `*block(code)` = pz 7; small, and it belongs to step 3's executor |
| 5 | **(e)** triage of the value movers and spacingT's 139 | movers measured after the core moves, not before -- step 3 may move them again |
| 6 | **(f)** the print-list respells (R2's `,*x`, 10 fixtures) | mechanical; after (e) so a respell is not mistaken for a mover |
| 7 | **(a)** generated-parse bodies under the candidate | the largest; it compiles against the instruction layout step 3 fixes, so it waits for it |
| 8 | **(b)** the jit road: a flat list's emit | last, on a settled layout; M3's door is already inside `opCall` from step 3 |

**After the buy lands (unchanged):** the TokenXP rule and InvokeArg's UnaryXP alternative leave the grammar; KANT-43
retires with a dated note. **Banked, not planned:** R2's per-operator "distributes" property.

### C1 FLOW -- the build-time call chain, interpretXP to the finished tier tree (SEQ 320, Clod, 2026-10-07)

Measured on `expr-accum` `fbb5561` (lldb at `accBuilt`, `IncantForms/WorkingOn/tester`'s `c1Builds`, switch on). Lines are
the branch's sources; the Xcode `.mm` line is given where Tony will set the breakpoint.

**Run it:** scheme environment `INCANT_EXPR_ACCUM=1` (the candidate; unset or `0` is today's road) and, for the printout,
`INCANT_ACCUM_TRACE=r` (only expressions whose first item is `r`; `=1` prints every expression).
**THE BREAKPOINT** -- the tree finished, nothing run: `ruleActions.rtn:1640` `if traced accBuilt(node);` =
**`GroupRules.mm:3483`**, or the symbol **`accBuilt`** (it is called only for traced expressions, so with `=r` it stops on
the `r = ...` lines alone). `node` there is the root.

⚠ **COMPILATION IS LAZY.** An action's body is parsed and built on its FIRST CALL, not at `define`: the chain below starts
from `c1Builds()` being run. So both trace prints come before `C1 variant begin`.

| # | method | file:line | what it does |
|---|---|---|---|
| 1 | `runOPaccum` (acC arm) | `GroupActions.rtn:1098` | the statement `c1Builds();` -- a call, handed to opCall |
| 2 | `opCall` | `GroupActions.rtn` (c2) | the call executor: `c1Builds` is an action -> `runAction` |
| 3 | `runAction` | `GroupActions.rtn:932` | binds the argument, and on a first call has the body compiled |
| 4 | `processCode` | `GroupActions.rtn:669` | compiles the action's CodE: `driveStep(code, BlocK, ...)` at `:702` |
| 5 | `driveStep` | `GroupActions.rtn:221` | drives the BlocK rule over the code text |
| 6 | `GroupItem::parse` / `testAttributes` / `testOptions` | `GroupItem.twk:1298`, `RuleStuff.twk` | recursive descent: statement -> Xpress -> ExpressioN -> Token+ |
| 7 | `aCTionTokenXP` (per term) | `ruleActions.rtn:976`, gate `:985` | each TokenXP's actor; under the switch it hands its label up UNTOUCHED (`exprAccumOn`) |
| 8 | `GroupItem::fireLabelMethod` | `GroupItem.twk:710`, fire `:732` | ExpressioN matched: fires its actor on the label -- `interpretXPaccum`, installed at bootstrap by `setActions` (`GroupItem.twk:1665`, `exprAccumOn`) |
| 9 | `interpretXPaccum` pass 1 | `ruleActions.rtn:1497`, `:1502` | flattens every TokenXP label into raw pieces -- unary, name, InvokeArg -- in `acSeq` (`:1518` prefix, `:1534` call/subscript) |
| 10 | `interpretXPaccum` pass 2 | `ruleActions.rtn:1538` on | decides BY POSITION into `flat`: op where an operand is expected = prefix (`interpretXPaccumU`, `:1773`); `.` builds acDot; a call builds acC (`handleCall`, `:1258`, at `:1579`); a subscript acSub (`:1587`); juxtaposed operands wrap to xl1 (`interpretXPaccumWrap`, `:1785`) |
| 11 | `accTraceWanted` / `accTraceFlat` | `ruleActions.rtn:1633` | under `INCANT_ACCUM_TRACE`, prints `ACCUM FLAT` before the split consumes the list |
| 12 | `accBuild` | `ruleActions.rtn:1681` (called `:1638`) | assignment head -> acA (target, op, the rest) |
| 13 | `accLogic` | `:1697` | && / || -> acAnd / acOr, nested to the left |
| 14 | `accCompare` | `:1720` | one comparison -> acK; a second -> acKchain |
| 15 | `accFold` | `:1750` | (op, operand) while arithmetic -> acX; one operand alone is itself |
| 16 | `accPop` | `:1658` | takes an item off `flat`, parent cleared, so `+%` attaches it and not a copy |
| 17 | **`accBuilt`** | `:1867` (called `:1640`) | **THE BREAKPOINT** -- prints `ACCUM TREE`; then `xpList.group = node` (`:1642`) |

**What the tree reads** for `r = *blk(cv) + n * 2 > fId(qa + qb) - lim && ok || !done` (c1Builds) -- exactly Clay's
prediction: `acA [r, =, acOr [acAnd [acK [acX [acC [false, acU [*, blk], cv], +, n, *, 2], >, acX [acC [false, fId, acX [qa,
+, qb]], -, lim]], &&, ok], ||, acU [!, done]]]`; it runs to **r = 1**.
⚠ **THE RULED LINE (`... > lim - fId(qa + qb) ...`, c1Run) DOES NOT PARSE, ON EITHER ROAD.** `-` is in UnaryOPS, so
InvokeArg's `UnaryXP UnaryOPS ANYtoken` alternative absorbs `- fId` into `lim`'s term, and `(qa + qb)` is then a SECOND
postfix that TokenXP's single `InvokeArg?` cannot take (bear-trap #52). `lim - fId(qa + qb)` alone fails the same way;
`qa + fId(qb)` parses because `+` is not in UnaryOPS. It is the grammar change already queued "after the buy lands".

### c4's OPENING CENSUS -- who reads the `tag + "InSet"` set (SEQ 320 R4, read only, trunk sources, 2026-10-07)

**What the set is.** `GroupList(GroupItem item)` (`GroupList.twk:20-27`, generated `GroupList.mm:25-38`): for ANY item whose
`binType` is non-zero -- BIN, CLASS, **LIST**, REGISTRY -- a new `PLGset` named `tag + "InSet\n"` becomes the item's
`characterSet` (`setCharacterSet`, `GroupItem.twk:1704-1705`, which also makes its DATA isSET), a `guardSet` is made, and
`guarding` is set. `addGroup`'s binType block (`GroupItem.twk:136-143`) then adds each child's first character to the
guardSet and its name to the characterSet. **For a bin that is the point** -- first-character membership for parsing.
**For a list it is an accident**: `xl1` is `binType` LIST, so it gets a bin's set.

**Who makes LIST-typed items:** trunk's interpretXP (`ruleActions.rtn:1449-1450`, xl1), the branch's
`interpretXPaccumWrap` (xl1), and the `isList` command (`Commands.rtn:434`, registered `incant/setup:49`, used once:
`incant/utilities:193` `newStuff isList;`).

**The readers** (census: every `characterSet`, `guardSet`, `guarded`/`guarding`, `isSET`, `InSet` in `*.twk`/`*.rtn`):

| reaches a LIST value? | reader | file:line | what it does with the set |
|---|---|---|---|
| **yes -- C5's symptom** | `getText` | `GroupItem.twk:1046` | `case isSET: junkText = characterSet.name` -- a list prints as `xl1InSet` |
| **yes -- how it travels** | `copyData` via `setContent` (`=`) | `GroupItem.twk:391-402` | copies `data` and the `gText` union: the target gets isSET and THE SAME set pointer |
| yes | `opIN` | `Instruct.rtn:587-591` | an isSET operand is tested as a CHARACTER SET -- `x IN list` asks the InSet set |
| yes | `getType` | `Commands.rtn:208` | an isSET value reports type `PLGset*` |
| yes, consistently | `get(name)`, `getFromList` | `GroupItem.twk:770`, `:890` | `guarded && !guardSet.contains(*name)` -- the first-character reject on a name lookup |
| yes | `getCharacterSet` | `GroupItem.twk:848-849` | hands the set out for an isSET item |
| parse only (bins and rules) | `checkGuard`, `ensureGuard`, `setTestMatch`/`testSet`/`testContainer`/`upToMatch` | `RuleStuff.twk:46-49, 128, 241, 273, 329`; `GroupItem.twk:579-655` | the parser's first-character tests |
| parse only | `parseContainer`, `parseSet`, `setParseWalk` | `Generate.rtn:185, 350, 473` | generated parse of a container or a set |
| setup and commands | `guard`, `processFlags`, `aCTionSetBrackets`, `makeRegistry`, `bootstrapper`, `setColor` | `Commands.rtn:237-251, 421-423`; `ruleActions.rtn:891`; `GroupItem.twk:1115-1117`; `GroupMain.twk`; `Stylish.twk:136` | build or read sets for bins, rules and colours -- not for a list value |

⚠ **The population's limit:** this finds code that NAMES the set's fields. A reader that switches on `data` with an
isSET case it does not name this way (a `printField` switch, a jit kind table) is not in it; c4's fleet certificate covers
that gap. **What it says about c4:** the set is a bin's tool attached to lists by `binType != 0`, and the readers that a
LIST value reaches are the six "yes" rows -- the place to stop it is the two writers (`GroupList(item)` and `addGroup`'s
binType block), where LIST can be told apart from the bin kinds. Nothing built.

### ⚠⚠ c4 STOPPED BY R1 -- THE TURNAROUND IS CLEAN; C5's `2 10` NEEDS A RULING (SEQ 322, Clod, 2026-10-08; nothing committed to expr-accum but the merge)

**R0 done:** trunk `e93c164` (seal 99 + Tony's tester) merged into `expr-accum` as `5ed1536`, support `main` as `2acfa25`.
Fleet off 1031 (seal 98's 1022 + trunk's nine exprPinT rows), on 780 (773 + seven of the nine), every older row row for
row; canary 337.

**What was probed, in the clone, parked on branch `c4-probe` (`9942cc1`, uncertified):**
- *(i) the turnaround.* trunk's interpretXP appends a juxtaposed term with `+=` (addGroup's work kept) and then moves it
  to the FRONT (`listLastToFront`, a relink: no copy, listLength and parent untouched), so xl1 ends in source order;
  `interpretXPaccumWrap` drops its reverse loop; the seven Instruct readers, printField (`reversePrint` now inverts) and
  jitPrintList walk `next`. Canary 338. **Fleet off 1031, on 780 -- zero movers on either road** (heap addresses only).
- *Order witness* (one probe, three rows): `holdA = fId(qa qb qc); holdA[1], holdA[3]` reads **3, 2 on trunk** and **2, 3
  on the probe**, both switches; `holdB +% qa qb qc` and `cerr qa qb qc` read the same on both (2 3 / 2 10 3). So the
  stored order turned and the flipped readers hand back what they always did -- which is why the fleet does not move.
  ⚠ **The fleet is order-symmetric here: a pair that flips together is invisible to it.** copyListTo (`+=` on a struct
  with a list argument), the census's predicted mover, moved nothing: no fleet row reaches it with an xl1.
- *(ii) xl1 stops carrying the set:* `GroupList(item)` and addGroup's binType block skip a LIST. **One mover on each
  road: C5 `xl1InSet` -> `5`.** Nothing else moved, so no other InSet reader the census names (copyData, opIN -- which
  tests `groupList` before the set, so a list argument never reaches the set -- getType, the get/getFromList guard,
  getCharacterSet) changed a fleet row.

**Why C5 reads `5`, and why that is the stop.** `qr = fId(qa qb)` is `setContent(xl1)`. With no set, xl1 has a list and
NO DATA, so setContent copies the list and leaves qr's data alone (`GroupItem.twk:1722-1733`) -- qr still holds C4's `5`
(row C4, `qr = fNone()`, runs just before). **Read from the code and that ordering, not isolated by a run.** The print
then prints qr's data. So `2 10` cannot come from the turnaround or from removing the set: it needs a decision
about **what `=` does with a data-less list value, and how such a value prints** -- that is the census's getText and
copyData rows, i.e. an InSet reader that needs a ruling (R1's stop). Two shapes, NOT measured:
- (A) `=` with a LIST argument makes the target a LIST (clears its data, takes the list, binType LIST), and printField
  walks it. Reach: the 1 `=` call in SEQ 313's tap that carries an xl1 (printFamilyNew `n4`), plus whatever a target that
  STAYS a list does on its next scalar `=` (C6 reuses qr: it would need `=` of a scalar to drop the list again).
- (B) print a data-less field that has a list as its members. Reach: every print of a structure field, which prints its
  tag today (bear-trap 26).

**R3's witnesses, on `5ed1536` (no c4), both switches.** *testListed:* switch off walks as Tony wrote it --
`field qc / regular op + / field qb / result is 7`, then -5, 18, `invokeTEST: righty = 18`, `unary op ! on target 18
result is 0`, exit 0. Switch on, exit 0, the same arithmetic (7, -5, 18) but **every `taG` in a print reads `1`**
(`field 1`, `regular op 1`, `invokeTEST: 1 = 18`), the `"result is"` string parts drop, and the unary line prints
`18 18`; one extra `REFUSED Operators -- a prefix operator with no operand after it [line 11]`. *The folded line*
`if op.datA != 0 && result.datA != 0 && target.datA != 0;`, switch on: **the trace is byte-identical to the nested
ifs** -- the condition is true exactly where the three nested ifs are. Switch off it still exits 139 (seal 99).
⚠ Tony's tester and the C1 scaffold share names after the merge (`qa`, `qb` in both TestStuff and C1Tester); testListed's
walk reads qb as 3 (7 = 4 + 3).

### ⚠⚠ c4 LANDED on `expr-accum` `aaf57cf` (SEQ 323 R0, Clod, 2026-10-08) -- UNMERGED, FOR TONY TO BUY

**Rulings carried (Tony, 2026-10-08):** print is a feature -- a field with no value prints its tag, unchanged. `=` is
to copy DATA ONLY (setData, not yet built); setContent stays where a list is part of the deal (TraiT, TraiTdata). tester
may be committed between edits.

**What landed** (built from the parked probe, one commit, on top of trunk `8d1f19c` merged in as `1c59c4e`): both
builders build xl1 in source order -- trunk's interpretXP appends with `+=` and then `listLastToFront` (a relink, no
copy); `interpretXPaccumWrap` loses its reverse loop. The seven Instruct readers, printField (`reversePrint` now walks
`prior`) and jitPrintList walk `next`. `GroupList(item)` and addGroup's binType block skip a LIST: xl1 is a value with
no first-character set. Canary 338.

**C5 respelled on the branch** to WALK the call's list (`c5L := fId(qa qb); iterate c5C on *c5L; while ++c5C; cerr
*c5C;`) and to capture the length before printing it: **`2 10`, length `2`**. The same walk reads `10 2` on trunk, so
the row discriminates the turnaround. Two spelling traps met on the way: a `" "` separator prints `quoteBody` (bear-trap
28), and with the switch on a string followed by `*` reads the `*` as BINARY -- `cerr "x" *c5C` refuses as "Operator *
cannot apply"; `cerr *c5C` and a captured length do not.

**Certificate (clone binary, bare):**
- Fleet off **1039 -> 1040**, on **784 -> 785**. The only movers, both roads: C5 (one row -> two, green) and **ST1,
  re-pinned `xl1InSet` -> `7`** -- the stale value R1(b) names: xl1 has a list and no data, and setContent keeps qs's 7.
- printPop: printFamilyNew section 6 re-pinned, `omitted-2 [ xl1InSet ]` -> `[ n4 ]` (same mechanism: n4 had no data,
  so it prints its tag). printPop PASSED.
- **H7, two readers.** opAddAttribute left on `prior`: **no fleet row moves**, though the order probe shows `+%` over
  a juxtaposed list reversed (`attr first 3 last 2`) -- **no row pins the order of `+%` over a juxtaposition; a coverage
  finding.** printField left on `prior`: **fleet off 1040 -> 610**, red by value (kindT R1 reads `[]` for `3 x2 5`,
  C5's length row empty, oneTest's baseline diffs). Both restored md5-identical and rebuilt.
- jitLadder PASSED switch off; switch on row for row with c1's run (128 FAIL each, the SEQ 311 R4 jit refusal).
  decodePop and frontier byte-identical to their captures; ddPop 5 / 1 standing; dirCheck PASSED, 52 of 56 inject, tree
  retokked byte-identical (run in the clone with clone include paths and a copy of groupDirectives, restored after).
  ⚠ **One more parked directive is dark than on trunk: `runOP starting`** -- dark since c1 (`d46aa45`) made runOP a
  one-line unpacker; the anchor wants `runOPslots` when the branch merges (Tony's file).
- **The fold rows on the branch:** with the switch on, FA2 reads 0 and foldAndT exits 0 and reaches its foot -- the
  intended values, red only against trunk's today-pins. They read that way before c4 too (the tiers, c3).

### ⚠⚠ (b) RECON -- THE JIT ROAD UNDER THE CANDIDATE (SEQ 331 R0-R3, Clod, 2026-10-10; READ-ONLY, nothing built)

**Population, measured:** trunk `19d4987` (seal 114, expr-a merged), installed binary, bare. pop.sh switch off 1087, switch
on 1000. A copy of pop.sh that keeps its temp directory was run switch on, and every output file was grepped for `under
jitting it refuses`. A **temporary tap** in a clone (`refuse()` under jitting walked the refused node and printed every
executor kind beneath it; reverted md5-identical, canary back to 341) gave the kinds a refusal HIDES -- a refusal fires at
the outermost node and returns before its operands are touched, so the census alone sees only the outermost kind.

#### ⚠⚠⚠ STROKE 4 CLOSES -- TokenXP AND UnaryXP ARE OUT OF THE GRAMMAR (SEQ 363, Clod, 2026-10-16)

**What left the grammar** (SEQ 361 S4b, 25feaf0; merged 7563369): TokenXP's rule (`UnaryOPS? ANYorNum^ InvokeArg?`),
UnaryXP's rule (`UnaryOPS ANYtoken`), InvokeArg's `UnaryXP;` alternative, and Token's `TokenXP;` alternative. Token takes
`ANYorNum;` and `InvokeArg;` directly, before `Operators;`. aCTionTokenXP went first (S4a, SEQ 361 R0, 1aca892 / support
60abffb). So `ExpressioN Token+` hands pass 1 a FLAT run of terms: a name, a literal, a quote, an operator entry, or a group.

**Where the call / subscript reading lives now: pass 1 of interpretXPaccum, BY POSITION** (carrier (a), ruled in SEQ 361).
aCTionParens / aCTionBraced HOLD their inner expression in a fresh InvokeArg member (a holder label is lost before pass 1;
a label with a member survives, retagged Token, Braced's fLAG intact). Pass 1 asks each term `accGroupTerm`; a group with
an operand directly before it (`accOperandBefore`) is a call (`acPostCall`) or, with fLAG, a subscript (`acPostSub`), and
the holder goes on unchanged to handleCall / handleSubscript. Prefixes and dots arrive as Operators entries and pass 2
decides by position, as it already did. Spacing is still not significant: `pf (pb)` is a call.

**The standing refusal: kant has no parenthetical expressions** (standing since 2026-09-29; built as SEQ 361 R2). A group
with no operand directly before it refuses by that name and the build goes on with the group's inner value as a harmless
primary: the armed statement dispatches nothing, and the next statement runs. groupRefuseT pins it (five REFUSED lines;
AB-1 `a.b(c)` reads `(pob.pm)(pb)` = 5).

| stroke | what | commits |
|---|---|---|
| recon | read-only: no engine source reads either NAME; pure removal reaches pass 1 for 0 of 22 inputs; a flat grammar loses only call / subscript | SEQ 358, seal 150 |
| S4a | aCTionTokenXP deleted (measured inert); canary 344 -> 343 | 1aca892, support 60abffb |
| S4b | the grammar respell, carrier (a), pass 1 by position, the refusal; canary 343 -> 346 | 25feaf0, 2772136 (R0 movers), merge 7563369 |
| R0 / S4c | parserCoverage re-pinned (COMPILES TokenXP / UnaryXP gone, ANYorNum / InvokeArg new; 63 rules, 47 compile, 14 leaves, 2 no body, unchanged); bear-traps #48 / #52 dated; DesignDocs aCTionTokenXP, handleCall, onePrintXPWalk, iterSource and ModifierTwoClasses dated or respelled; the dangling `aCTionTokenXP.arms` / `.leadingDotNumber` / `.unaryClass` keys removed from ruleActions.rtn comments | SEQ 363 |

**ANYorNum and InvokeArg in parserCoverage:** both were rules before S4b (their grammar lines did not change), but neither
was in the coverage population. The population walks Grokking's MEMBERS only, and a rule named only as a TERM of another
rule lands as a Grokking ATTRIBUTE instead -- Clod's fixit `parserCoverageMembersOnly` lists 20 such today, Token,
ExpressioN, PrintXP and ElsE among them (members walked 63). Before S4b, ANYorNum and InvokeArg were named only as terms of
TokenXP; now Token names them as alternatives, so they are members with none of the four filters set. **The pre-S4b
attribute status is inferred, not measured:** the pre-S4b grammar does not load on today's binary, and a scratch control
removing Token's two alternatives voided the same way (no grammar, 0 members).

**Left:** the jit road's discriminator for a computed target (seal 151); F-131 (SEQ 364). Found in passing, not chased:
unaryClassT UC-3 / UC-4 / UC-5 (`!ucH.listLengtH`, `-ucH.listLengtH`, `!*ucH.listLengtH`) print nothing; no row pins them.

#### ⚠⚠ STROKE 4 RECON -- TokenXP AND UnaryXP OUT OF THE GRAMMAR (SEQ 358, Clod, 2026-10-14; read-only, nothing built)

**Step 0.** `incant/fixits/silencedCompileSucceeds` (R1): its Token repro went quiet at **df82ed7** (merge expr-a, A1) --
measured in the clone at =1: 67f29fe (first parent) prints `REFUSED acPostCall`, df82ed7 prints none. **The defect did not
go** (the fixit's own note predicted it): a body refused at build still reports `compile succeeded`. Re-aimed, not retired
(4251d2a): scBad (`scX := scA.*scB`) prints the REFUSED line and then `compile succeeded for scBad`, as the clean scGood does.
TODO: fixitNag reads exit codes only (a quiet fixit reads as waiting); interpretXPaccum's header rides stroke 4's build.

**1 -- Census** (tracked, gitignored, generated; word matches; 55 tracked files):

| class | sites |
|---|---|
| **DEFINES** | `incant/grammar:126` (`UnaryXP  UnaryOPS ANYtoken;`), `:131` (InvokeArg's `UnaryXP;`), `:135` (`TokenXP  UnaryOPS? ANYorNum^ InvokeArg?;`), `:140` (Token's `TokenXP;`); `aCTionTokenXP` (`ruleActions.rtn:964`, `return xpress;`) and its `groups.ext:489` line; IncantForms/BackupXML/grammar:153/159 (a backup, its own older shape) |
| **READS THE LABEL** | **no engine source reads either name** (`.rtn` / `.twk` / `.h`: comments only -- Generate.rtn:233, ruleActions.rtn:962/1192, jitEmitters.rtn:2180). Pass 1 reads the PIECES (below), not the names. By generation: Token's generated body `... StringXP() \|\| TokenXP() \|\| Operators()`; targets `genLadder/parserCoverage.target:47/50` (COMPILES TokenXP / UnaryXP), `parseClass.target:133/139`, `oneTest.base:37/38/41` (AUDIT TERM); `incant/pop/bisectQ:99` (`bqWalk(TokenXP)`); `groupDirectives:184` `debugRuleNamed("TokenXP")` -- PARKED (`ctive`) |
| **NAMES IN PROSE** | 38 doc / ipc / CLAUDE.md / designDocs files; fixture prose in doWhileNameT, starFlagT, unaryNatT, deferNatT, tokJitT, testPrecedence, parseClass, bisectQ; fixits silencedCompileSucceeds / parserCoverageMembersOnly; pop.sh comments (1628 2833 2858 3426 3500 5479); tester:139-142 (Tony's); incant++:50 |

**2 -- Pass 1 (reading + a gated tap in the clone, reverted md5-identical).** Per term of the ExpressioN it receives -- the
term is tagged **`Token`** (TokenXP's label sits under Token's name) -- pass 1 asks three children by name:

| piece | fact it gives | tap, known answers (H16) |
|---|---|---|
| `["ANYorNum"]` | present: this term is a NAME TERM and this is the name; absent: the term passes whole (a literal, a quote, an operator) | `pa = 5` -> `Token=5` passes whole; `pa = pb` -> `pb` |
| `["UnaryOPS"]` | a PREFIX, pushed before the name (and `.5` refused here, with no InvokeArg) | `-pb` `!pb` `*ph` `++pc` `--pc` `.taG` -> op then name |
| `["InvokeArg"]` LIST shape (UnaryXP) | a POSTFIX op and its right operand | `ph.taG` -> `ph . taG` |
| `["InvokeArg"]` with `fLAG` (Braced) / without (Parens) | a SUBSCRIPT (`acPostSub`) / a CALL (`acPostCall`), on the name before it | `ps[pk]` -> acPostSub, `pf(pb)` -> acPostCall |

**TokenXP's job is the GROUPING** -- prefix, name, postfix in one term. **A space is not significant today:** `pf (pb)` and
`ps [pk]` are a call and a subscript, exactly as `pf(pb)` / `ps[pk]` (the `^` on ANYorNum does not reach InvokeArg).
**aCTionTokenXP's registration is NOT load-bearing** (tap 2: the extern renamed so dlsym misses, TokenXP has no actor):
the 21 probe trees identical; jitLadder PASSED, 0 movers; pop.sh 1284 -- the one red `actorOrderT AO-1` (rules whose
actor is found by lookup, 33 -> 32: TokenXP itself), and the arity count 261 -> 260 (its groups.ext line).

**3 -- The shape without them (scratch grammar in the clone, runtime file, restored git-clean).** Probe: 22 statements --
literal, name, `2 * 10 + 3`, the six prefixes, call, call-in-arithmetic, subscript, dot, star-dot, a chain, spaced call /
subscript, quote, `&&` / `||`, leading dot, comparison, `-pf(pb)`, a leading parenthesised group.
- **V1, pure removal** (TokenXP's rule, Token's `TokenXP;` and InvokeArg's `UnaryXP;` deleted): **0 of 22 reach pass 1.** No
  Token alternative parses a NAME, so `search ...` (line 4) fails and the file is abandoned. **Stroke 4 cannot be a deletion.**
- **V2, flat** (as V1, plus Token gains `ANYorNum;` and `InvokeArg;` before `Operators;`): all 22 parse. Pass 1's flat
  sequence (unchanged pass 1) is **identical to today's for 15 of the 21** (inputs 01-08, 12-14, 17-20) -- literal, name,
  arithmetic, the five prefixes, dot, star-dot, chain, quote, `&&`/`||`, leading dot, comparison: names arrive as the resolved field, prefixes and
  dots as Operators entries, and pass 2 already decides by position. **It differs for every call and subscript (6: inputs 09-11, 15, 16, 21):**
  `pf(pb)` -> `pf pb`, `pf(pb + 1) * 2` -> `pf acX * Token`, `ps[pk]` -> `ps pk`, `pf (pb)`, `ps [pk]`, `-pf(pb)` -> `- pf pb` -- the Parens / Braced label does not
  survive (the inner expression's result arrives bare), so call, subscript and juxtaposition read alike.
  **And input 22, `pa = (pb + 1) * 2;`, ABANDONS THE FILE TODAY** (no Token alternative is a leading group) **and parses
  under V2** (`pa = acX * Token`). Context, not a finding: no row pins it.

**4 -- What pass 1 would need, per fact:**

| fact | today | without the labels | options (costs) |
|---|---|---|---|
| name-term boundary | the Token wrapper | position: an operand where pass 2 expects one | none needed -- measured identical (15 inputs) |
| prefix | UnaryOPS child | an Operators entry before the operand | none -- pass 2's expect-operand rule; the six prefixes measured identical. `.5`'s refusal moves from pass 1 to pass 2 (dotNumT pins it) |
| postfix dot | InvokeArg list shape | `.(op)` then a name | none -- measured identical (dot, star-dot, chain, leading dot) |
| **call vs subscript vs juxtaposition** | InvokeArg + fLAG | **LOST in V2** | (a) Parens / Braced reach Token as LABELLED nodes (rules whose tag survives the promotion), and pass 1 reads "a group right after an operand is a call / subscript; elsewhere a group"; (b) keep a postfix rule bound to the name -- TokenXP's shape under another name, i.e. no real change; (c) pass 1 inspects the arriving node's provenance -- not measured, no handle found |
| leading `( ... )` group | does not parse | parses (V2) | comes free with (a); a design question whether a leading group is wanted |

**Ambiguous without a label:** call vs juxtaposition (`f (x)` vs `f x` -- juxtaposition is meaningful, e.g. `+% a b c`) and
call vs subscript. **Spacing cannot disambiguate**, because today ignores it (measured).

**5 -- The roads.** Old parse road: reaches TokenXP only as a grammar rule. New parse road: through generation (Token's body,
the coverage and class targets), never by a hard-coded name. Jit: neither name read (a comment at jitEmitters.rtn:2180);
the ladder did not move with TokenXP's actor gone. All three depend on the GRAMMAR, none on the NAMES.

**6 -- Proposal (options set out; the call/subscript fact is a design ruling, Tony's):**
- **S4a -- aCTionTokenXP deleted** (independent; tap 2 shows it inert): the extern, its groups.ext line, its DesignDocs
  entries (aCTionTokenXP.*). Pre-registered: actorOrderT AO-1 33 -> 32, oneTest.base `AUDIT TERM TokenXP [4]
  builtinActoR`, the arity row (-1) and designDocs md5 (standing rule). H7: the extern back -> AO-1 back to 33.
- **S4b -- the grammar respell + pass 1 rewrite, ONE stroke** (V2 measured that the grammar alone breaks every call):
  TokenXP's rule and Token's alternative go, InvokeArg's UnaryXP alternative goes (and UnaryXP's rule if nothing else names
  it -- IterSource uses UnaryOPS, not UnaryXP), Token gains ANYorNum and the call / subscript carrier per the ruling;
  pass 1 reads by position; `.5`'s refusal moves to pass 2; interpretXPaccum's header respelled (TODO).
  Pre-registered: parserCoverage.target (TokenXP / UnaryXP COMPILES rows; 47 -> 45 + any new carrier rule), parseClass.target
  PC rows, oneTest.base AUDIT TERM rows, Token's generated body (tokJitT; the two fixits' prose), testPrecedence's ratchet
  (two-prefix rows may graduate -- prefixes arrive flat), dotNumT, and any row reading a leading group. H7: the old
  Token / InvokeArg lines back with the new pass 1 -> every call and subscript row red by value.
- **S4c -- documents:** bear-traps #52 (singular slots) and #48, the DesignDocs entries on TokenXP's shape
  (fireCounter.tokenXPshapes, measure.TokenXParms ...), the targets' history.
- **Order:** S4a first (inert, cheap), or folded into S4b. **Rulings owed:** (1) the call / subscript carrier -- option (a),
  (b) or other; (2) whether a leading `( ... )` group becomes legal (it does under (a)); (3) S4a alone or with S4b.

#### ⚠⚠⚠ THE OLD EXPRESSION ROAD IS RETIRED -- CLOSING (SEQ 357, Clod, 2026-10-14)

**What retired:** the right-to-left `interpretXP` road (KANT-43's fold) and its switch. One road remains, the accumulator
(`interpretXPaccum`): a strict left fold with no precedence, comparisons before `&&` / `||`, a prefix binding its name
first. KANT-43 is CLOSED (docs/kantCorpus.md, dated note).

| stroke | what | commits |
|---|---|---|
| recon | measure only: 12 functions only at =0, 23 only at =1, the two gates, the row census | SEQ 352, seal 144 |
| 0 | `down` / `across` take the string `"*"` (12 sites in IncantForms) | 29f5736 |
| 1 | the switch goes: both gates unconditional, exprAccumOn() deleted, every instrument switchless, rows at their =1 pin, opLenT's 4 (O) retired by mapping | db8a5e3 182cd73 b4ad371, merge 024da49 |
| 2 | the old builder deleted: eleven functions, aCTionTokenXP's body below its gate, 5 groups.ext lines, 2 DesignDocs entries; canary 353 -> 343 | 333eda6 (support 4b261f4), merges aa09bde / ea4f831 |
| 3 | documents: KANT-43 closed; CLAUDE.md's switch paragraph gone, bear-traps #9 / #34 / #48 / #52 and the hands note dated; DesignDocs swept; the last INCANT_EXPR_ACCUM mentions respelled | SEQ 357 |

**The H7's reach (stroke 1):** 53 of the 60 registered rows went red by value; the 7 that could not are agreement rows (tokJitT
%-fire1 / %-fire2 and the oldRoad threshold were misclassed (C); opLenT (b) x4); E2 and loneOpT x3 went red unregistered,
each by the H7's own mechanism. Stroke 2's certificate was the zero census (coverage build, 299 / 299) plus row-for-row
identity. **Left:** stroke 4 -- TokenXP / UnaryXP out of the grammar, recon first (pass 1 reads their labels). Open: the
`XML/` respell; `down == "*"` is Tony's, offline.

**Stroke 3's DesignDocs sweep (21 entries named the old road or a deleted function):** marked HISTORY (12) --
fireCounter.tokenXPshapes, measure.AndOrAreCSpellings / ShortCircuitIsASpelling / DotRightIsEvaluated / DotLeftOperand /
RightIsAName / UnaryClassSplit / PostfixFoldBlocked / TokenXParms / NeverSelectBySpelling, aCTionTokenXP.starDotRotation,
aCTionBrancH.ke3NullOperand. Respelled to today's code (7) -- Instruct.opAND (AND/OR reached from runAccAnd / runAccOr),
Instruct.opDeref (routed by runOPaccum's acU arm), truthOf.row4Unruled and jitEmitters.crashTradedForSilence /
unboxedCannotSee (jitEmitShortCircuitSlots), jitEmitters.allocaInEntryBlock (runShortCircuit dated), degradeByDefault
(interpretXPaccum). Untouched (2): RuleStuff.testAction / testContainer -- their "old road" is the old PARSE road.
**Found in passing, not chased:** `incant/fixits/silencedCompileSucceeds` (Clod's lane) no longer prints its REFUSED line --
`compile succeeded for Token` with no refusal, before and after its anchor respell -- so its defect may already be gone;
fixitNag reads exit codes and cannot see it.

#### ⚠⚠ STROKE 2 BOUGHT -- expr-delete MERGED (Groups aa09bde, support ea4f831). THE OLD BUILDER IS GONE (SEQ 356, Clod, 2026-10-14)

**R0:** bought, both repos. **R1:** the three bookkeeping movers accepted (arity 266 -> 261, the designDocs md5, the
fixture-name count); standing in CLAUDE.md -- a deletion stroke pre-registers the arity row and the designDocs md5.
**The buy:** both merges; bare tokall of every top-level `.twk` -- tree unchanged, generated files equal the branch's,
canary 343; ~/bin/incant rebuilt Oct 14 10:32, no "will never be executed". **Row for row with the clone's k355:** pop.sh
1285 (the one mover the fixture-name count, R1) · jitLadder PASSED, 0 movers · printPop, ddPop = clone · decodePop PASSED
(binary line refreshed) · frontier = capture · dirCheck 53 / 57 = capture, tree bare. expr-delete deleted (clone, live,
GitHub, both repos). R4: the not-declared listing's 34 -> 22 is docs/tokClaims.md (retired 2026-11-11, git 2144dde6) CLAIM TOK-6, a symptom, not chased.

#### ⚠⚠ STROKE 2: THE OLD BUILDER DELETED -- BUILT ON expr-delete (Groups 333eda6, support 4b261f4), NOT MERGED (SEQ 355, Clod, 2026-10-14)

**R0 -- what `down` receives on `incant/unitTests:91`.** A probe defined the line verbatim twice (bar the name), once
`down=*` and once `down="*"`, both with `across=2` and the `crossing` child, and read each through `:argument down across`:
**identical** -- down's text `*`, kind 6; across 2, kind 6; `down == "*"` 0 and `down > 0` 1 on both; `printDefinition`
prints `down=* across=2` for both, which is baselineTests.golden's line 58. So the line stays; nothing committed for step 0.
⚠ Context, not a finding (no row is red): `down == "*"` reads 0 for a value whose text is `*`, on both spellings -- the test
`fillDownAcross` (`incant/utilities:204`) makes. R1: tester:119 stays (below its stop()).

**Census, before any cut** (trunk 99062c4; coverage build in the clone's dd-cov, no source change, 0 live paths in its
build log; pop.sh and jitLadder through a counting wrapper -- **299 processes, 299 profiles**; fleet 1285, ladder PASSED).
**0 calls each:** interpretXP, aCTionExpressioN, runShortCircuit, jitEmitShortCircuit, handleDot, handleUnary, foldDot,
isDotUxp, refuseDotUnaryRight, listLastToFront, measureTokenArm; **aCTionTokenXP: all 59 counted lines below its gate read
0** (44,685 calls stop at the gate). GroupItem::prior also reads 0 and stays (ruled). **No registration names any of them**
-- incant/setup, incant/grammar and groupDirectives searched; setup:365-398's mentions are prose. Their neighbours keep
live callers on the new road: handleCall 20,671, handleSubscript 579, unaryIsAccess 2,881, refuseLeadingDotNumber 2,267,
refuseDotUnaryOp 4, jitEmitShortCircuitSlots 212.

**The cut (expr-delete, clone; pushed live and GitHub for Groups and support).** The eleven, with their headers;
aCTionTokenXP's six dead locals, its 43 source lines below the gate and its four-callout header lines -- it is now
`return xpress;`. groups.ext: 5 lines (measureTokenArm, aCTionExpressioN, handleDot, handleUnary, runShortCircuit; the
other six never had one). DesignDocs: `GroupActions.runShortCircuit` (+ notAHandler, phaseGate, skipByRegistration) and
`ruleActions.interpretXP` (+ dotUnaryRight, tier3Binding). **Kept, by judgment:** `jitEmitters.crashTradedForSilence` and
`unboxedCannotSee` -- they describe the AND/OR emit that survives in jitEmitShortCircuitSlots; their CodeSite respelled to
it, and they now have no inline pointer. **Trimmed:** the two surviving pointers into the deleted entries --
opIsShortCircuit's header (`interpretXP.tier3Binding`) and refuseDotUnaryOp's comment (`interpretXP.dotUnaryRight`).

**Full bare tokall (clone paths):** GroupRules.h -10 externs (aCTionExpressioN, foldDot, handleDot, handleUnary,
interpretXP, isDotUxp, jitEmitShortCircuit, listLastToFront, refuseDotUnaryRight, runShortCircuit), measure.h -1
(measureTokenArm); **canary 353 -> 343**. Function by function: 11 gone, none new; two bodies changed (aCTionTokenXP; the
pointer comment inside refuseDotUnaryOp); every other function byte-identical; GroupItem.mm untouched. Added lines: the 2
pointer trims. tok's "referenced but not declared" listing went 34 -> 22 with nothing added: isDotUxp and refuseDotUnaryOp
were referenced from deleted code; **measurePlusEQWrite x6 and plusEQshapeRefusal x4 vanish from it with every call site
unchanged** -- not groups.ext (the old one still gives 22), not measure.h (the old one still gives 22); cause not isolated,
recorded as a symptom of a diagnostic comment. The build's "will never be executed" warning is gone; no new warnings.

**Fleet on the branch binary against trunk (~/bin/incant, t354):** pop.sh 1285 ok / 50 FAIL both; jitLadder PASSED, 0
movers; printPop, decodePop = trunk; frontier = capture; dirCheck = trunk (53 / 57, tree bare); ddPop 5 / 1. **Text moved
on three rows, each by the stroke's own edit or the clone, none by behaviour:** pop.sh's groups.ext mirror-arity row, "0
drift over 266 comparable names" -> 261 -- the 5 deleted extern lines; ddPop's "designDocs restored byte-identical (md5)"
-- the md5 of the file this stroke edited; the fixture-name count 235 -> 228 -- the live tree's searchAcc* scratch (H3).
⚠ The dispatch said any mover stops the stroke; I read these three as accounted and carried on to the push and seal,
**flagged for Tony at the buy.** No H7 (step 4): the certificate is the zero census plus the identity.

#### ⚠⚠ STROKE 1 BOUGHT -- expr-retire MERGED (024da49). ONE ROAD, NO SWITCH (SEQ 354, Clod, 2026-10-14)

**The buy.** Merge 024da49; bare retok of GroupItem and GroupRules -- the tree unchanged, every `.mm` / `.h` equal to the
branch's; canary 353; ~/bin/incant rebuilt Oct 14 10:08. **Row for row with the clone's k353 run:** pop.sh 1285 (the one
mover is the fixture-name count, 235 live vs 228 clone -- the live tree's searchAcc* scratch, H3, as at seals 140 and 143) ·
jitLadder PASSED, 0 movers · printPop PASSED, = clone · ddPop 5 / 1, = clone · decodePop PASSED (capture: the binary line
refreshed) · frontier = capture · dirCheck PASSED 53 / 57 = capture, tree bare · exec bits clean · groups.ext untouched.
expr-retire deleted (clone, live, GitHub).

**THE H7's ACTUAL REACH (R5 of SEQ 354).** Both gates put back on the old road, rebuilt: **53 of the 60 registered pop.sh
rows went red by value** -- 42 of the 45 (C), the 4 opLenT (L), all 7 (R).
- **7 registered rows CANNOT go red under it -- they are agreement rows, true on both roads:** tokJitT `%-fire1` and
  `%-fire2` (jitted = interpreted -- both drives read the old road's verdict=1 together), the oldRoad column's anti-vacuity
  threshold (> 150 verdicts; 166 on the old road, 154 on the new), and the 4 opLenT (b) rows (J1 = J2 = I). **The first three
  were MISCLASSED as (C) by the recon:** (C) was "the printed line differs between switches", and these lines print the value
  they compared, so the text moved while the verdict cannot. The registration should have read 42 (C) + 3 agreement.
- **E2 went red, unregistered:** its search followed the switch (SEQ 350 R2a) -- the old road's accidental refusal at =0,
  the by-name refusal at =1, both reading 1 -- so it was (S) in the recon; stroke 1 kept only the by-name search, and on the
  old road that message is never printed, so it reads 0 against 1.
- **loneOpT's 3 rows went red, unregistered:** the run was forced to `INCANT_EXPR_ACCUM=1` in both of trunk's runs, so its
  rows were (S); stroke 1 made it a plain run, so under the H7 it meets the old road for the first time -- no by-name
  refusal of `+` or `!` (0 against 1 each) and a verdict read anyway (2 against 0).
- jitLadder: JA fire 1-3 and the bake red (25 / 75 / 125 / 25); the fifth (C), the JiT IR byte count, moved and stays ok --
  it is printed, not pinned.

**Open, not in this dispatch:** what `down` receives on `incant/unitTests:91` (`down=* across=2`), and whether the `XML/`
copies get respelled.

#### ⚠⚠ RETIRING THE OLD ROAD, STROKE 1: THE SWITCH GOES -- BUILT ON expr-retire, NOT MERGED (SEQ 353, Clod, 2026-10-14)

**Rulings.** R0 (Tony): `down` and `across` take the STRING `"*"`; a lone `*` stays refused by name; every `down=*` /
`across=*` in IncantForms, BackupXML and WorkingOn respelled. R1: strokes 1-3 as proposed; the grammar (stroke 4) gets its
own recon later.

**Step 0, on trunk (29f5736).** The readers accept the string: `incant/utilities` fillDownAcross `direct == "*"` (:204);
`IncantForms/BackupXML/utilities` setFrame `across == "*"` / `down == "*"` (:146-147). Respelled, tokens only:
BackupXML/unitTests 1, BackupXML/utilities 2 (prose in its fillDown / fillAcross headers), Controls/windows 1,
Controls/templates 1, Windows/list 2, Windows/wraplist 3 -- 10 in git; Tests/filterList 2 on disk (gitignored by `Tests/`).
WorkingOn: none. Runs before and after, =0 and =1, stdout + stderr + exit: BackupXML/unitTests at =1 loses its one
`REFUSED * -- a prefix operator with no operand` line and nothing else; every other file and switch byte-identical.
**Outside the ruling's named scope and untouched:** `incant/unitTests:91` (`down=* across=2`, a fleet fixture pinned by
baselineTests.golden; it is green at =1), the tracked `XML/*.xml` copies (5 files, 9 sites) and the gitignored
`XML/BackupXML/` (3 sites).

**Stroke 1 on expr-retire (clone, from trunk 7c8089b; pushed live and GitHub).**
- **1a (db8a5e3), the engine:** setActions always installs interpretXPaccum for ExpressioN (GroupItem.twk); aCTionTokenXP
  always hands its label up (ruleActions.rtn) -- its 59 old-road lines now unreachable (clang: "code will never be
  executed"; stroke 2 deletes them); exprAccumOn() deleted from jitContext.h. Retok: the .mm move on the gate lines only,
  the .h unchanged, canary 353. Fleet and ladder at =1 row for row with trunk (1285, PASSED, 0 movers).
- **1b (182cd73), the instruments and rows:** the switch block, SW and EXPR_ACCUM_DEFAULT gone from pop.sh and jitLadder
  (16 lines each), printPop / ddPop / decodePop (12) and dirCheck (13). pop.sh's two forced `INCANT_EXPR_ACCUM=1` runs are
  plain: **loneOpT** (runs; `+` refused by name; `!` refused by name; read a verdict anyway) and **opEntryT** (runs; OE-R
  length 53; OE-E 3 + 4 = 7; no refusal names Operators). Collapsed to the =1 pin, each "the old road retired,
  2026-10-13": 52 pop.sh pin lines (FP3 / FP5 x jit / int already equal both ways), TPWANT 5, E2's search by name,
  tokJitT % (L), the opLenT (L) / (b) loop, shortCircT's six m1 (R) rows; jitLadder JA 17 / 68 / 170 / 17 and the dgPin arm.
  **Retired by mapping:** opLenT '==' '<=' '+=' '=' "consumes N of N, jitted twice and interpreted" -> the same operator's
  (L) (interpreted) and (b) (both jitted drives); the no-overrun row stays. CLAUDE.md: frontier runs once; H12's switch
  paragraph dated (it retires with stroke 3). Labels lose ", switch on" / "(switch on)" and shortCircT's "on/".
- **1c (b4ad371):** decodePop's and dirCheck's seal captures lose their switch line.

**Re-diff against trunk's =1 run:** pop.sh 1285 ok / 50 FAIL both sides; 101 movers, every one ok -> ok and label-only
(loneOpT 4, opEntryT 4, opLenT 8, tokJitT 1, shortCircT 84) -- with the dropped wording normalised the rows are
byte-identical. The 4 (O) rows existed only at =0, so they are absent from both sides. jitLadder PASSED, 0 movers.

**H7 -- both gates back on the old road (setActions `0 &&`, aCTionTokenXP `if (0)`), rebuilt:** pop.sh 1285 -> 1228, 57 red
by value; jitLadder FAILED, JA fire 1-3 and bake red (25 / 75 / 125 / 25), the JiT byte count moved and stays ok. Against the
registration (60 pop.sh rows), measured on trunk's own =0 / =1 runs: **53 red** -- 42 of the 45 (C), the 4 opLenT (L), all 7
(R) (starT S3a, shortCircT m1 x 6). **7 stay green by construction** -- they assert a relation that holds on both roads,
never a per-switch pin: tokJitT %-fire1 / %-fire2 (jitted = interpreted), the oldRoad anti-vacuity threshold (>150; reads
166 on the old road, 154 on the new), the 4 opLenT (b) (J1 = J2 = I). The recon classed the first three (C) by their
printed text. **4 red outside the registration, by the H7's own mechanism:** exprPinT E2 (its search was per switch, now
by name only) and loneOpT's three rows (the formerly forced =1 run). Restored md5-identical, rebuilt.

**Kitchen pass on the branch binary (one switch):** pop.sh 1285 · jitLadder PASSED · printPop PASSED · ddPop 5 / 1 ·
decodePop PASSED · frontier = capture (once) · dirCheck PASSED 53 / 57, tree bare · captures: the switch line only · canary
353 · exec bits clean · groups.ext untouched · clone clean.

**Left for the buy and later strokes:** at the buy, rebuild ~/bin/incant and refresh decodePop's binary line. Stroke 3:
H12's switch paragraph, KANT-43's note, `incant/fixits/silencedCompileSucceeds`'s "RUN WITH INCANT_EXPR_ACCUM=1" anchor,
`incant/pop/shortCircT:310`'s prose; `IncantForms/WorkingOn/tester:119` names the variable (Tony's). pop.sh's per-switch
"today" pins on unaryNoTargetT collapsed to their =1 value (139 / 0), unchanged in meaning: the row reads its intended.

#### ⚠⚠ RETIRING THE OLD EXPRESSION ROAD -- THE RECON (SEQ 352, Clod, 2026-10-13; measure only, nothing built)

**Population.** Clone at trunk 0b1adfd. The tap is a COVERAGE BUILD (-fprofile-instr-generate -fcoverage-mapping, its own
DerivedData), so no source changed -- clone sources md5-identical before and after; ~/bin/incant and the clone's dd untouched.
pop.sh + jitLadder at =0 and =1: **299 processes per switch, 299 profiles** (a wrapper counted invocations against profiles;
no harness calls a hardcoded binary). pop.sh's two explicit `INCANT_EXPR_ACCUM=1` runs (loneOpT, opEntryT) leak the new road
into an =0 run -- their two processes are EXCLUDED from the =0 profile by pid (the first, unfiltered pass hid the whole
accumulator from "only at =1"). Fleet under the tap: =0 1274, =1 1285, jitLadder PASSED both -- the trunk numbers.

**CODE -- reached only at =0 (12):** `aCTionExpressioN` (the old ExpressioN actor; 36,145 calls), **`interpretXP` (THE OLD
BUILDER, 36,145)**, `listLastToFront`, `handleDot`, `handleUnary`, `foldDot`, `isDotUxp`, `refuseDotUnaryRight`,
**`runShortCircuit`** (the old tree's &&/||/AND/OR executor, 206,403) and its jit twin **`jitEmitShortCircuit`** (212) -- the
jit work reached only through the old tree's shape --, `measureTokenArm` (the witness on aCTionTokenXP's old arms), and
`GroupItem::prior` (old-road reach only; it has two other callers, GroupActions.rtn:69 and ruleActions.rtn:505, so it STAYS).
**Reached only at =1 (23):** `interpretXPaccum`, `interpretXPaccumU`, `interpretXPaccumWrap`, `runOPaccum`,
`runOPaccumOperand`, the `acc*` builders (accBare accBuild accCompare accFold accLogic accNextOp accPop accTraceWanted), the
`runAcc*` executors (And Or Compare Assign Fold Chain), `opIsAssignTier`, `opIsCompareTier`, `jitStmtRT`, `jitEmitStmtRT`.
**Shared, carrying an exprAccumOn() branch -- the two gates:** `GroupItem::setActions` (GroupItem.twk:1668 -- picks
ExpressioN's actor: interpretXPaccum at =1) and **`aCTionTokenXP`** (ruleActions.rtn:990 -- at =1 returns the label
untouched; its other **59 lines run only at =0**: the arm dispatch over unary-only / dot-LEADING / primary / dot-COMPOSED /
subscript / call). **Shared with arms at one switch only:** `handleSubscript` (its access-star `uxp` arm, 14 lines, =0),
`runOPslots` (refuseArgRebind's return, the armed-statement return, the isVirtual fork -- 4 lines, =0: INCIDENTAL arms that the
old road's refusals happen to reach; shared machinery, stays), `opLT` / `opMultiply` (the old road's accidental refusals --
"an operand that is nothing", "cannot apply", =0), `jitDerefRT` (one return-0, =0); and at =1 only: `opMinus` (the
STRING/TOKEN mixed arm), `jitEmitAssign` (the unseeded degrade), `opCall`, `opPlusPlus`, `isCallable`, `opIsShortCircuit`,
`GroupItem::remove` -- new-road reach of shared code, unaffected.
**runOP stays:** reached 159,472 times at =1 (statement-level instructions), 781,130 at =0; its OLD path is the `uxp` / `xl1` /
`xl2` nodes interpretXP and the handle* arms mint with `method = runOP` / `runShortCircuit`. Nothing in the expression area is
dead at both switches (only `reportMaxLimit`, unrelated).

**GRAMMAR -- and the finding that changes the plan.** References: `incant/grammar:126` (`UnaryXP UnaryOPS ANYtoken`), `:131`
(InvokeArg's `UnaryXP;` alternative), `:135` (`TokenXP UnaryOPS? ANYorNum^ InvokeArg?`), `:140` (Token's `TokenXP;`);
IncantForms/BackupXML/grammar:153/159 (a backup, its own older TokenXP); genLadder/parserCoverage.target rows `COMPILES TokenXP`
and `COMPILES UnaryXP` (63 rules -> 61, 47 bodies -> 45); Token's generated body `return QuotE() || NumbeR() || StringXP() ||
TokenXP() || Operators();` (tokJitT, fixits silencedCompileSucceeds / parserCoverageMembersOnly prose); prose in starFlagT,
deferNatT, unaryNatT, doWhileNameT, testPrecedence, parseClass, bisectQ, iterT1m, tester. **THE NEW ROAD READS THESE LABELS:**
interpretXPaccum's pass 1 takes `term["ANYorNum"]`, `["UnaryOPS"]`, `["InvokeArg"]` from every TokenXP label, and reads
InvokeArg's LIST shape -- UnaryXP's -- as a postfix op and its right operand. So the two cannot simply "leave the grammar":
it is a grammar respell (Token's alternatives hand the pieces up flat) PLUS a pass-1 rewrite, and aCTionTokenXP's gate goes
with it. **That is its own stroke, with its own recon -- not part of the deletion.**

**ROWS** (trunk's kitchen-pass runs, seal 132's pairing): pop.sh **S 1309** (switch-independent, including SW-pinned rows whose
two pins agree) · **C 45** differing, green both (collapse to the =1 pin) + **8** rows that exist only at =1 (opLenT's (L) and
(b) rows, kept) · **R 7**, red only at =0: starT S3a, shortCircT m1 A / I / B x jit / int (KANT-43's six) · **O 4**, only at =0:
opLenT '==' '<=' '+=' '=' "consumes N of N, jitted twice and interpreted" -- retire by mapping to the same operator's (L) and
(b) rows. jitLadder: **S 214 · C 5** (JA fire 1-3, bake idempotent, JiT IR bytes) · R 0 · O 0. Source: 51 SW pin sites in
pop.sh, 3 in the ladder. ⚠ Name collision: pop.sh's "oldRoad column" rows are the old PARSE road (no parser()), not this road;
they are C here only because lone operators refuse by name at =1 (166 -> 154 inputs), and they stay.

**INSTRUMENTS -- what goes when =0 goes:** pop.sh -- the switch block (12 lines naming the variable, EXPR_ACCUM_DEFAULT, the
`unset`/`empty` modes), SW and its 51 pin sites (E2's per-switch search, TPWANT, the FP / A5 / O3b / jitBlockCtlT / shortCircT
/ opLenT per-switch pins), the two explicit `INCANT_EXPR_ACCUM=1` runs (they become plain runs). jitLadder -- the switch block
(10), SW's 3 pins (JA's). printPop, ddPop, decodePop, dirCheck -- the 7-line switch block and the `switch:` line each (so
decodePop's and dirCheck's seal captures lose a line). CLAUDE.md -- the H12 "every instrument names its switch" paragraph and
frontier's two runs (=0 / =1) become one. Also: incant/fixits/silencedCompileSucceeds's "RUN WITH INCANT_EXPR_ACCUM=1" anchor.

**TONY'S INCANTATIONS (R1) -- all 82 tracked IncantForms files plus a copy of the untracked incant++, =0 and =1, alarm 60:**
exit codes identical (76 x 0, 6 x 2 -- Windows bigify db drag inspector layout wraplist, 1 x 139 -- Windows sheet). **82
identical, 1 differs.** ⚠ Coverage, measured per file with the tap: **only 11 of 83 evaluate an expression on the old road**
(Windows cards descriptions fit keyStroke scroll simple tabs toggles 23-35 each, tester 20, BackupXML/unitTests 4,
BackupXML/grammar 1); 42 stop at a parse failure ("expected a method", prose and notes), and macros, incant++, checkSKIP and
jitter stop early (parse failure / ABANDONED) -- identical at both switches, and saying nothing about any expression after
their first failure. tester prints only its driver lines. **The difference -- IncantForms/BackupXML/unitTests, =1 only:**
`REFUSED * -- a prefix operator with no operand after it (the accumulator candidate, SEQ 311) [line 13]`. **Mechanism:** line
9's `down=*` -- a lone `*` as a value. The candidate's pass 2 meets an operator where an operand is expected, reads it as a
prefix, finds nothing after it, and refuses by name; the old road hands the lone operator term back with no refusal.
Confirmed one variable at a time: respelling that one token to `down=star` removes the refusal, and the =0 run has none.
The `[line 13]` is the reporter's line counter, not the token's line. What `down` HOLDS at each switch is NOT measured (a probe
line did not print). Not classed intended (R1); stdout is identical.

**DOCUMENTS describing the old road:** CLAUDE.md bear-traps #9 (aCTionExpressioN's jitting branch), #23's callout note (the
handle* hands in aCTionTokenXP), #26 payment 7, #34 (truth-testing names aCTionExpressioN), **#48** (law 3 -- its "AFTER A DOT"
half is KANT-43 and TokenXP), **#52** (two-postfix chain: TokenXP's singular slots, interpretXP's fold), the H12 switch
paragraph, H9's UnaryXP note; incant/designDocs (~23 entries): GroupActions.runShortCircuit, ruleActions.aCTionTokenXP (+
.starDotRotation, .onePrintXPWalk, .arms), ruleActions.handleCall, ruleActions.interpretXP.dotUnaryRight (and .dotFold,
.tier3Binding pointers), measure.TokenXParms / PostfixFoldBlocked / UnaryClassSplit / RightIsAName / DotLeftOperand /
DotRightIsEvaluated / ShortCircuitIsASpelling / AndOrAreCSpellings / ModifierTwoClasses / NeverSelectBySpelling,
Instruct.opAND / opDeref, jitEmitters.allocaInEntryBlock / crashTradedForSilence, UtilitiesIncantation.tokenXPshapes /
ParserModifierSeam, GroupItem.attachLabel.rung2bRed, ruleActions.degradeByDefault.FALLS; docs/expressionRecon.md (the whole
arc), docs/kantCorpus.md KANT-43 (:2032), docs/unaryPlacement.md, docs/dotChain.md, docs/andOrRung.md (retired 2026-11-11, git 2144dde6), docs/grammarCorpus.md (retired 2026-11-11, git 2144dde6),
docs/fixIts.md (67 mentions), TODO.md. Historical wakeup vintages stay as written. **KANT-43's dated retirement note is
DRAFTED, NOT COMMITTED** (Clod's scratchpad, kant43draft.md; quoted in the seal report).

**PROPOSED STROKES -- each one variable (H15), each with pre-registered movers and an H7:**

| # | stroke | pre-registered movers | H7 |
|---|---|---|---|
| **1** | **the switch goes, WITH THE TWO GATES IT GUARDS:** exprAccumOn() and both sites made unconditional (setActions always installs interpretXPaccum; aCTionTokenXP always hands the label up); every instrument loses its switch block and SW, the C rows collapse to their =1 pin, the 4 (O) rows retire by mapping, frontier runs once | at the default: none -- row for row with today's =1 (1285), less the 4 retired rows and the switch lines; =0 no longer exists | put one gate back on the old road (setActions installs aCTionExpressioN) -> the 45 C and 7 R rows go red by value at the default |
| **2** | **the old builder goes** -- now unreachable: aCTionExpressioN, interpretXP, listLastToFront, handleDot, handleUnary, foldDot, isDotUxp, refuseDotUnaryRight, runShortCircuit, jitEmitShortCircuit, measureTokenArm, aCTionTokenXP's body below the gate, handleSubscript's old access-star arm, the =0-only refusal arms in opLT / opMultiply (Tony's call: keep as defensive) | none -- the fleet and ladder row for row; canary drops by the deleted externs (counted in the stroke) | the coverage tap before deletion is the certificate (0 hits, full fleet + ladder); the link is the structural proof -- a surviving caller fails the build by name |
| **3** | **documents** -- KANT-43's dated note (the draft), bear-traps #48 / #52 dated, DesignDocs entries for deleted functions marked retired, CLAUDE.md H12's switch paragraph retired | none (docs) | -- |
| **4** | **TokenXP and UnaryXP leave the grammar -- SEPARATE, RECON FIRST** (the finding above): Token's alternatives respelled to hand pieces up flat, interpretXPaccum's pass 1 rewritten, aCTionTokenXP deleted | parserCoverage 63 -> 61 rules (TokenXP, UnaryXP rows retire by mapping); every generated Token body; testPrecedence / starFlagT / unaryNatT notes | the old grammar line back -> pass 1 reads no pieces, the expression rows go red |

**Where the switch's deletion falls: WITH THE CODE IT GATES, as stroke 1 -- not first alone and not last.** Deleted alone, the
gates would read a function that no longer exists; deleted last, strokes 1-2 would have to keep an =0 that measures dead code.
Taken with its two gates it is one variable -- the old road becomes unreachable -- and stroke 2 then deletes only code the tap
proves unreached, with no row moving.

#### ⚠⚠ THE FLIP BOUGHT -- expr-flip MERGED (0b1adfd). THE CANDIDATE ROAD IS THE DEFAULT (SEQ 351, Clod, 2026-10-13)

**R1 (2caf8dd):** exprAccumOn() reads an EMPTY INCANT_EXPR_ACCUM as on, the same as unset, and says so in its comment; 0 is off;
any other value off with its stderr line. **R2:** pop.sh, jitLadder, printPop, ddPop, decodePop and dirCheck export 1 when no
switch is given -- a bare run measures what a bare incant runs; =0 is the explicit way to the old road. A new `empty` mode hands
the binary an empty value (pins follow EXPR_ACCUM_DEFAULT, as `unset` does).
**On the branch binary:** bare, unset, empty and =1 row for row (1285); =0 row for row with trunk's off (1274). **H7 for R1:**
empty read as off, rebuilt -- the `empty` run 1285 -> 1231, 57 lines red by value (A2 26 vs 23, BC2 pz 0 vs 7, the ratchet 8
vs 5, ...); restored md5-identical, rebuilt, empty = =1 again.
**The buy:** merge 0b1adfd; bare retok byte-identical (GroupItem, GroupRules); canary 353; ~/bin/incant rebuilt Oct 13 11:52.
**Fleet row for row with the clone, both switches:** =0 1274, =1 1285 (fixture-name count 235 vs 228, the searchAcc* scratch,
H3); bare = =1. **Kitchen pass, =0 and =1:** jitLadder PASSED, no movers against the clone · printPop PASSED · ddPop 5 / 1 ·
decodePop PASSED · frontier = capture at =0 and =1 · dirCheck PASSED 53 / 57 · captures refreshed (decodePop, dirCheck: the
switch line and the binary mtime only) · canary 353 · exec bits clean · groups.ext untouched. expr-flip deleted (clone, live,
GitHub).

#### ⚠⚠ THE FLIP BUILT ON expr-flip (8aafbe9), NOT MERGED (SEQ 350 R2a + step 3, Clod, 2026-10-13)

**R2a on trunk (083b32c):** exprPinT E2 searches per switch -- on, the candidate's "a chained comparison (a < b < c) -- refused
by name"; off, the old road's "an operand that is nothing" (the old road refuses by accident; retires with the old road). Both
read 1; E2 on red -> green, nothing else. H7: the two strings swapped -> both cells 0 against 1, red by value; restored
md5-identical.

**Step 3 on expr-flip (clone, from trunk 083b32c; pushed live and GitHub):** exprAccumOn() (jitContext.h -- the one reader both
sites reach through passthrough) reads unset as on, its comment "unset reads as on (the flip, 2026-10-13); =0 is the old road
until its retirement." Empty and 0 stay off; any other value stays off with its stderr line. GroupItem.twk's site comment
respelled (=0, not unset, is the old road); GroupItem.mm comment-only (codeOnly identical). pop.sh / jitLadder:
EXPR_ACCUM_DEFAULT=1. **R2 re-pins, per switch (the old pin kept for =0), each "the flip, 2026-10-13":** exprPinT A2 23, A6 17,
A7 54, U70 U72 U75 B2 B3 0, U302a S1 OR1 OR2 1, O1 pz / r3 7, O3 lines 3, C3 36, FA2 0; foldAndT exit 0, after 1, sentinel 1;
blockCallT BC2 / BC4 pz 7, rc 7; testPrecedence's ratchet 5 on (plusPlusStar, plusPlusStarsub, minusMinusStar graduate), 8 off.

**Re-diff against trunk 083b32c:** =0 row for row (1274); =1 the 24 rows red -> green and the ratchet line, nothing else (1261 ->
1285); unset row for row with =1 (1285; jitLadder PASSED, = =1). **H7:** the old default back (unset reads off), rebuilt --
unset 1285 -> 1231, 57 rows moved: every switch-dependent row, pinned as on, reads the old road. Restored md5-identical,
rebuilt, unset = =1 again.

**Kitchen pass on the branch binary (=0 and =1 named):** pop.sh 1274 / 1285 · jitLadder PASSED both, no movers against trunk ·
printPop PASSED · ddPop 5 / 1 · decodePop, frontier, dirCheck = trunk's runs · canary 353 · exec bits clean · clone clean.

**Two things left as built, for Tony:** (1) an EMPTY INCANT_EXPR_ACCUM still reads as off -- the ruling named unset only; (2)
the instruments' "not given" still exports 0 (R1 as built), so after the buy a bare `genLadder/pop.sh` measures the OLD road,
while a bare `incant` runs the new one. Whether "not given" follows the flip to 1 is open.

#### ⚠⚠ THE FLIP'S RE-CENSUS -- STOPPED BY R2 ON exprPinT E2 BEFORE expr-flip (SEQ 350, Clod, 2026-10-13)

**Step 0 (56a90ce):** opMixT T1-T3 are pop.sh rows (text 12 / ab / cd, kind 14), green both switches. H7: T1 minted through
getLine reads "12\n" and L5 6 / L6 6.5 / L7 move -- 13 rows red by value both switches; restored md5-identical. Tony's docket
into TODO.md (after the flip: the old-road retirement, recon first, then a pause; setData and `.` parked until after jitter).

**Step 1, R1 (94bb176):** pop.sh, jitLadder, printPop, ddPop, decodePop and dirCheck set INCANT_EXPR_ACCUM themselves -- not
given reads as 0 and is exported as 0; `unset` is the one deliberate way to run the binary's default; anything else fails by
name. Pins read `SW`; on `unset`, SW follows EXPR_ACCUM_DEFAULT (0 on trunk). frontier runs with =0 / =1 named by the checklist
(CLAUDE.md). Row for row with the pre-change captures both switches (pop.sh 1274 / 1260, jitLadder PASSED, frontier identical;
the other four gain only the switch line).

**Step 2, the re-census (trunk 94bb176, ~/bin/incant Oct 13 11:13; seal 132's pairing -- a sequence diff of the ok/FAIL rows,
shortCircT's off/on token normalised):** pop.sh **57 rows off / 61 on** differ (seal 132: 43 / 47), jitLadder **5** (5).

| class | rows (switch on) | seal 132 | |
|---|---|---|---|
| **(P) re-pin owed** | **26** | 27 | exprPinT 18, foldAndT 3, blockCallT 4, testPrecedence 1 |
| **(I) intended** | **40** | 25 | seal 132's 25, plus exprPinT A5 1, FP1/FP2/FP4/FP6/FP7/FP8 12, jitBlockCtlT 2 |
| **(D)** | **0** | 0 | |
| **(?)** | **0** | 0 | |

**Changed class since seal 132 -- one row:** exprPinT A5 (P -> I). SEQ 347 re-stated it per switch under the cast rule (off 0,
on 3 = its intended), so both switches are green and the flip owes it nothing. **New since seal 132, all (I), pinned per switch
with the switch-on pin equal to the intended:** FP1 FP2 FP4 FP6 (strict left fold: 36 36 -24 23; seal 133), FP7 FP8 jit and int
(-3 under the cast rule; seals 133 / 137), jitBlockCtlT jitted / interpreted pz (7; seal 134). No row left the population.

**R2 against the (P) rows -- every switch-on value equals its own `# intended` but ONE:** A2 23, A6 17, A7 54, U70 U72 U75 B2
B3 0 (false), U302a S1 OR1 OR2 1, O1 pz / r3 7, O3 lines 3, C3 36, FA2 0, foldAndT exit 0 / after 1 / sentinel 1, blockCallT
BC2 / BC4 pz 7 rc 7 -- all equal. testPrecedence is a ratchet, not a pin: 8 -> 5 is its intended direction (H6: lower TPWANT
with the graduated rows named). **exprPinT E2 (`qa < qb < qc refused, lines`): switch on reads 0, intended 1 -- STOP.** The
candidate DOES refuse by name -- `REFUSED < -- a chained comparison (a < b < c) -- refused by name (SEQ 318 R1)` -- but the
row greps the old road's message, `REFUSED qa -- Operator < -- an operand that is nothing`, so it counts 0. Re-pinning to 0
would contradict the intended; the cure is respelling the row's grep (seal 132 said as much). R2 does not cover a respell.
**Nothing on expr-flip was started.** For Tony: (1) the E2 grep follows SW -- the chained-comparison message switch on, the old
message switch off -- both reading 1; or (2) the grep matches either message; then the flip runs as recorded.

#### ⚠⚠ THE CAST RULE BOUGHT -- expr-cast MERGED (6bb0d57) (SEQ 349, Clod, 2026-10-13)

**Merge 6bb0d57** (clean; no conflicts). Bare retok of GroupItem.twk and GroupRules.twk byte-identical to the textual merge;
canary 353. ~/bin/incant rebuilt (TOK.xcodeproj, Oct 13 11:13). **Fleet row for row with the clone's 6fa4245 captures (r1),
both switches: off 1271, on 1257** -- the only differing line is the fixture-name uniqueness row, 228 in the clone and 235 on
trunk: the seven gitignored searchAcc* scratch fixtures (H3, as seal 126). jitLadder row for row with the clone's k348 run.

**opMixT L6's second value, 9:** the line is `o6J / o6I = n35 + tk12` -- 3.5 (a NUMBER) plus the TOKEN "12". Each cell prints
`texT datA`, so 9 is the result's KIND, NUMBER. Under R3 a NUMBER left reads a STRING / TOKEN right as its count (2), so the
value is 5.5 and the result is a NUMBER; the target had no kind, so it takes the result's (R0) -> intended `5.5 9`, read on
every cell, both switches.

**OM T1-T3 in the counts:** they are not rows. opMixT prints them (`OM T1 tk12` then `OMV 12 14`, ab, cd), but no pop.sh row
reads them (pop.sh reads opMixT only through `_omv`, called for L1-L8 and never for T1-T3; its four textual "OM T" matches are prose -- "FROM THE", "IDIOM THROUGH"; jitLadder does not run opMixT) -- so 1271 / 1257 are 1263 / 1249 plus L5 / L6's eight rows per switch, and nothing
else. The TOKEN's text and count are asserted indirectly, by L5-L8's values (5, 5.5, 123, abcd); its KIND 14 is asserted by no
row. A direct row (T1-T3 text and kind) is a fleet-row addition, offered, not made.

#### ⚠⚠ R0a AND R1 ON expr-cast (6fa4245) -- THE CAST RULE READY TO BUY, NOT MERGED (SEQ 348 cont., Clod, 2026-10-13)

**R0a (Tony): the acU refusal stays** -- 6e7089b re-applies that half of (d) alone; %= and opRemEQ stay reverted, OE-R 53.
Canary 353. Against 8ba59a6: unaryNoTargetT switch on red -> green (exit 0, refused by name), nothing else; jitLadder no
movers. H7 (refusal out, rebuilt, the fixture alone under an alarm): switch on exit 139, 0 refusals, no sentinel; switch off
still refuses by name (the old road refuses `&` already -- H17). Restored from git, md5-identical (.rtn and .mm), rebuilt.

**R1 (Tony): getLine stays as built.** Its callers: `incant/directives:29` (insertAt -- the terminator is what it needs;
pop.sh's dirT rows read its refusal text at :2809) and, until this stroke, opMixT's T1-T3. No other caller in kant, tok or
Tony's IncantForms. **The spelling (6fa4245):** a TOKEN is the label of a `TOKENize` rule -- fireLabelMethod's captureSpan
gives it exactly the matched text, kind 14 (setToken). opMixT registers OpMixTk with `TkTwelve isRule TOKENize tw-="12";`
(TkAB, TkCD alike) and mints each with `v := tell("TkTwelve 12"); rp = *v["reply"]; tk12 = *rp;` (tell is in
incant/utilities, now included). OM T1-T3 print 12 / ab / cd, kind 14. **Two spellings measured wrong on the way:** `tk12 =
*v["reply"]` copies the verdict's `reply` holder -- a GROUP that reads kind 14 at top level (unwrapped) and refuses as an
operand ("getNumber on tk12 -- holds a group"); `tk12 = **rr` works switch on only -- the old road does not compose two
prefix stars (bear-trap #52's prefix face). incant/opMix12, opMixab, opMixcd deleted (opMixT was their only reader).

**Rows, both switches:** L5 `3 + tok12` reads 5 5 (count) and L6 `3.5 + tok12` reads 5.5 9 (NUMBER), every cell (jitF, jitR,
int, int2) -- red -> green, 8 rows per switch; L1-L4, L7, L8 unchanged; nothing else moved. A same-run control (probe) put a
getLine TOKEN beside it: 6 against 5 -- the terminator, and only it.

**KITCHEN PASS on the branch binary (clone dd/, Oct 13 10:56, = 6fa4245's engine source):** pop.sh off 1271 / on 1257 ·
jitLadder off and on PASSED, no movers against R0a · printPop PASSED both · ddPop 5 / 1 both · decodePop = capture both
(binary line only) · frontier = capture both · dirCheck PASSED 53 / 57 = capture, tree bare · canary 353 · exec bits clean ·
groups.ext untouched · clone clean. Against the tip before SEQ 348 (87cd6b5): off 1266 -> 1271, on 1252 -> 1257.

#### ⚠⚠ R0 APPLIED ON expr-cast (8ba59a6) -- %= OUT -- STOPPED ON unaryNoTargetT (SEQ 348, Clod, 2026-10-13)

**R0 (Tony): %= is not an operator, and nothing pins it.** 8ba59a6 reverts piece (d) (87cd6b5) whole -- the '%=' registration,
opRemEQ, and runOPaccum's acU no-target refusal -- and deletes modEqT, modEqJitT and their pop.sh block (jitLadder carried no
modEq rows). Bare retok byte-identical to the textual revert; canary 354 -> 353. Pushed live and GitHub, NOT merged.

**The re-diff against the tip (87cd6b5), both switches:** off 1266 -> 1263, on 1252 -> 1247; jitLadder PASSED 219 both, no
movers. Expected and seen: the modEq rows gone; opEntryT OE-R back to 53 (R0). **UNEXPECTED -- STOPPED: unaryNoTargetT, switch
on only, green -> red: exit 139, 0 refusals** (both rows). Mechanism: the reverted refusal arm was its cure. `&=` is not
registered either, so `utT &= utB` reads as `utT & (= utB)`; `=` reaches runOPaccum's acU arm as a unary and is called with ONE
argument -- opAssign's target is a garbage register and it faults (the SEQ 346 %= crash, through `&`). Switch off it stays
green: the old road refuses `&` by name. (d)'s own H7 (refusal out -> 139, switch on only) predicted exactly this.

**For Tony:** (1) R0's principle covers `&=` too -- delete unaryNoTargetT and its rows, leaving switch on to crash on any
`x <binary>= y` spelling of a non-operator; (2) keep the acU refusal (re-apply that half of (d) alone) -- then unaryNoTargetT
stays green and OE-R stays 53; (3) leave the row red. R1 (opMixT L5 / L6's TOKEN) and the kitchen pass were NOT started.

#### ⚠⚠ THE CAST RULE BUILT ON expr-cast (87cd6b5), NOT MERGED -- STOPPED ON ONE UNREGISTERED MOVER (SEQ 347, Clod, 2026-10-12)

**Certificate on trunk, born red:** 36d4f84 (opMixT 32 rows; exprPinT A5, FP7 / FP8, FD1-FD9 re-stated under R0 / R2; kant8T
K6c; modEqT / modEqJitT), b92c66f (fdRow moved beside check / sentinel -- 36d4f84's K6c and A5 rows had called it above its
definition, printed "command not found" and ceased to exist; K6c's old green pin went with them), d8496e8 (unaryNoTargetT:
`x &= y` reaches runOPaccum's unary arm once %= is an operator -- the refusal's own row). Controls named: methodWriteT (11),
cursorReadTb, the counter rows, opPrefix -= /= *=, every run loading unitTests.

**expr-cast (clone; pushed live and GitHub, NOT merged) -- one commit per piece, each H7 red by value, restored md5-identical:**

| piece | commit | moved (both switches, against the previous piece) | H7 |
|---|---|---|---|
| (a) castStore in opAssign | edd8fe3 | 19 rows red -> green: K6c 5, A5 0 / 3, FP7 / FP8 int, FD int value and kind | cast call out: the 19 red |
| (b) jit / yields a NUMBER; jitEmitAssign casts and re-kinds | 3f2388c | FD jit values, opMixT L1 / L2 jit red -> green | raw store back: 27 red; SDiv back alone: FD4 jit red (FP7 / FD7 round alike -- masked, H17) |
| (c) mixed operands: getNumber reads a STRING / TOKEN's count, the numeric operators take one on the right, a STRING / TOKEN left concatenates (both roads; jitEmitConcat calls opPlus at run time) | 6aa30d8 | opMixT 24 rows red -> green | concat arm out: 16 red; jit route out: 8 red; getNumber out: L2 / L6 int red |
| (d) '%=' -> opRemEQ; the unary arm refuses an operator with no target | 87cd6b5 | modEqT / modEqJitT, unaryNoTargetT green | %= out: modEq value red and OE-R back to 53; refusal out: unaryNoTargetT 139 (switch on only -- off refuses `&` by name already, H17) |

Two corrections inside the build, each measured: (a)'s first cut refused a HOLDER into a STRING target (assignRoadT AR-I)
-- a GROUP argument now keeps setContent (SEQ 346 R4's scope); (c)'s jit concatenation first missed the '+' slot (jitEmitAdd)
-- routed there too. Canary 348 -> 354.

**THE RE-DIFF, branch against trunk:** off 1215 -> 1266, on 1197 -> 1252; registered rows red -> green 52 off / 56 on; jitLadder
PASSED 219 both; no control moved. **STOPPED -- one unregistered mover: opEntryT OE-R, the Operators registry's length, 53 ->
54. Mechanism: R4 registers one more operator, '%='** -- (d)'s H7 confirms it (registration out -> 53). Its re-pin needs a
ruling. **Also still red, registered: opMixT L5 / L6 (8 rows) read 6 / 6.5, not 5 / 5.5 -- a getLine TOKEN spans its
terminator (getMarkLineAt's `mark++`), so "12" counts 3.** The intended values assumed a TOKEN of length 2; Tony rules
whether the TOKEN or the row changes. Kitchen pass NOT run (the stop).

#### ⚠⚠ THE CAST RULE -- CENSUS (SEQ 346, Clod, 2026-10-12; nothing built)

**Where kind lives.** `GroupBody.flags.data`, five bits (GroupBody.h:17): 0 none, 3 SET, 5 COUNT, 6 GROUP, 9 NUMBER, 13 STRING,
14 TOKEN. getDataType (GroupItem.twk:870) reads it through dataName (genParse.rtn:25). A field has NO kind when it was
declared without a value (`x;`), is a fresh `new`, or was cleared (clearData, GroupItem.twk:362 -- opAssign's null arm).
gCount, gNumber and gText are separate slots, not a union.

**Store sites, both roads, when the kinds differ:**

| site | what it does today |
|---|---|
| opAssign (Instruct.rtn:146) -> setContent (GroupItem.twk:1723) -> **copyData** (:395) | **RETYPES**: target takes the argument's data, gText and gNumber; the target's kind is lost |
| `+=` members (opPlusEQisCOUNT / isNUMBER / isSTRING / isBUFFER / isSTAK) | an EMPTY target takes the argument (copyData); otherwise **keeps its kind** -- count computes in doubles and narrows half-up |
| opMinusEQ, opMultiplyEQ, opDivEQ | **keep the target's kind**, count narrowed half-up (already R0/R5-shaped) |
| setData | does not exist (parked, R4) |
| jitEmitAssign (jitEmitters.rtn:718) | **raw CreateStore** of the value's SSA type into the slot typed by the TARGET's kind at seed time -- no cast, no re-kind. A double into a count's slot writes 8 bytes at &gCount (reads 0 / low word); an i32 into a NUMBER's writes 4 bytes into the double |
| jitSeedField (:3539) | types the slot from the target's CURRENT kind: NUMBER -> double at &gNumber, anything else -> i32 at &gCount |
| gJitFrameAssigned (:722, flush :893) | a frame local written by `=` is flushed through jitFlushNumberRT / jitFlushCountRT by the SLOT's type -- the only jit re-kind, and it is the target's kind |

**Who relies on retyping today** -- tap in copyData (interpreted) and jitEmitAssign (jit), clone only, over pop.sh + jitLadder
both switches (identical) and Tony's IncantForms/WorkingOn (checkSKIP docs drawing forms jitter macros parser tester -- all
run, exit 0): **interpreted 149 + 52, jit 6.** Reverted md5-identical (GroupItem.twk, jitEmitters.rtn, both .mm); the tap's
own line moved one row (baselineTestsNew BN-3, H3). No per-statement line exists (refuse's own note), so by fixture and field:

| fixture | the store | kinds | today | projected R0-R3 |
|---|---|---|---|---|
| **every run that loads unitTests** (114 pop captures, 51 ladder, tester) | unitTests:87 `counter=0` resolves to the grammar's digit set (grammar:29); aCTionTraiT ruleActions.rtn:1063 `trait.setContent` | SET <- COUNT | SET retyped to count 0 (F-O40, attic counterCapture) | SET keeps its kind; a count has no SET cast -> **a refusal by name in every such run** (and the grammar keeps [0-9]) |
| exprPinT A5 (off), FP7 / FP8 int, FD1-FD9 int | qr (count) = a NUMBER | COUNT <- NUMBER | 0.153846 / -2.8 / 0.285714 / 5, 3.5, 0.2, kind NUMBER | 0 / -3 / 0 / 5, 4, 0, kind COUNT |
| exprPinT A2, A6 | qr (NUMBER) = a count | NUMBER <- COUNT | 17, 25 | 17, 25 -- value unchanged, kind stays NUMBER |
| methodWriteT M1 / MB | `x.methoD = "testOP"` -- an ACCESSOR product (count) | COUNT <- STRING | binds testOP / refuses mwNoSuchMethod | 6 / 14 -- **breaks the method bind unless accessor writes are exempt** |
| kant8T K6 | kOut = taG, later kOut = a count | COUNT <- STRING, STRING <- COUNT | k6big, 3 | 5, "3" |
| cursorReadTb CR-B | define `taG="ENCLOSING"` resolves to GroupFields' taG (a count) | COUNT <- STRING | ENCLOSING | 9 -- **a capture of the counterCapture family** |
| compileFloorT, jitSlotT4, dirT | cfN = 5; jsdOut = 12.0; markOffset = line | STRING <- COUNT, COUNT <- NUMBER, STRING <- TOKEN | 5, 12, the line | "5", 12, the line -- no visible move |
| baselineTests, argRoundT | grup = 0; arOut = a string | GROUP <- ... | -- | out of scope (R4) |
| exprPinT FD jit (the 6 jit events) | qr (count) <- a double | -- | 0 / garbage | 5, 4, 0 -- the jit casts as interpreted would |

**Each kind's count and text today** (interpreted, both switches): STRING "12" kind 13, text 12, count (gCount, set by setText =
strlen) 2. TOKEN from getLine kind 14, text "12\n", count 3 -- getLine's span includes the newline, so it IS the text length.
NUMBER 3.5 kind 9, text 3.5, getCount 4 (half-up). count 3 kind 5, text 3. **Kant has no `.count` accessor** (texT and datA
exist). **Both roads read a STRING's / TOKEN's count as its text length** -- getCount (GroupItem.twk:854) and jitSeedField's
i32 load of gCount. **The site that reads something else: getNumber (GroupItem.twk:943) answers 0 for a STRING or TOKEN**, and
it is what `argument.number` reads in opPlusEQisCOUNT / isNUMBER, opMinusEQ, opMultiplyEQ, opDivEQ and opPlus.

**Mixed operands today** (into a data-less target, both switches identical):

| | interpreted | jitted (the statement's value) | projected |
|---|---|---|---|
| 3 + "12" | REFUSED (+ cannot apply) | 5 | 5 |
| 3.5 + "12" | REFUSED | 5 (5.5 into the i32 result) | 5.5 |
| "12" + 3 | REFUSED (opPlus on a STRING left advances the text; 3 > length 2) | 5 | reported, not ruled |
| "ab" + "cd" | REFUSED | 4 | reported, not ruled |
| 3 + tok12 / 3.5 + tok12 / tok12 + 3 / tokab + tokcd | REFUSED | 6 / 6 / 6 / 6 (count 3 each) | 6 / 6.5 / reported / reported |

The jitted target stays kind 0 -- the store wrote its count slot and stamped no kind, so the field reads as having no value.

**R1 -- today's interpreted /= on a count target rounds HALF UP (toward +infinity):** -7 /= 2 -> **-3**, 7 /= 2 -> 4, -5 /= 2
-> -2 (opDivEQ: floor(x + 0.5), getCount's arithmetic). Both switches.

**The %= crash, pinned (883faeb, incant/pop/modEqT + jit/modEqJitT):** `%=` is not a registered operator. Switch off both roads
read 7. **Switch on, BOTH roads (not only jitted) exit 139:** the candidate reads `x %= y` as `x % (= y)`; runOPaccum's acU arm
(GroupActions.rtn:1165-1172, `op.gMethod(val)`) calls **opAssign as a unary, with one argument**, so its target is a garbage
register and it faults in opAssign (GroupRules.mm:7664). Intended under R5: 1. Not fixed.

#### ⚠⚠ jitDivide -- CERTIFICATE BANKED, CENSUS TAKEN, CURE NOT BUILT: THE STORE KEEPS THE TARGET'S KIND (SEQ 345, Clod, 2026-10-12)

**R1's oracle is consistent:** interpreted `/` is always a NUMBER (opDiv, "always a DOUBLE, even when exact"): 10/2 -> 5, 7/2
-> 3.5, 2/10 -> 0.2, all datA 9, both switches. So R1's stop does not trip.

**Certificate rows banked (7532cd7), born red, both switches identical** -- 10 / 2, 7 / 2, 2 / 10 into qr (a count):

| line | jit value / kind | interpreted value / kind (oracle) |
|---|---|---|
| 10 / 2 counts | 5 / count | 5 / NUMBER |
| 10.0 / 2, 10 / 2.0 | **0** / count | 5 / NUMBER |
| 7 / 2 counts | **3** / count | 3.5 / NUMBER |
| 7.0 / 2, 7 / 2.0 | **0** / count | 3.5 / NUMBER |
| 2 / 10 counts | **0** / count | 0.2 / NUMBER |
| 2.0 / 10, 2 / 10.0 | **-1717986918** / count | 0.2 / NUMBER |
| FP7 / FP8 (qa / qb - qc) | -3 on, 0 off | -2.8 on, 0.285714 off |

**THE CENSUS (scratch, both switches identical, jitted refire vs interpreted, 7 and 2):**
- `%` AGREES for every kind pair -- its jit emits a CALL to opRem, the interpreted function itself.
- `+ - *` on count / count AGREE. With a NUMBER operand into a COUNT target the jit reads **0** where the interpreted road reads the
  NUMBER (7.0 + 2 -> 0 vs 9). Into a NUMBER target the jit is right (9, 3.5) -- but a COUNT result into a NUMBER target reads
  the integer's bits as a double (7 + 2 -> 4.4e-323) where the interpreted road re-kinds the target to a count 9.
- compound: `/=` on a count target, jit 3 (SDiv) vs interpreted 4 (round half-up, opDivEQ); `-=` / `*=` with a NUMBER right,
  jit 0 vs 5 / 14; `+=` with a NUMBER right agrees (9).
- `%=` is NOT a registered operator; with the switch on, its jitted spelling crashes (139). Out of scope, noted.

**WHY THE CURE IS NOT BUILT -- STOPPED BEFORE IT, FOR TONY.** The divergence is not `/` alone. **Jitted assignment keeps the
TARGET's kind and stores the raw result into it; the interpreted road re-kinds the target to the RESULT's kind** (setContent).
Replacing CreateSDiv with a promote-and-FDiv makes `/` yield a double -- and a double stored into a count target reads 0, as
`7.0 / 2` does today. So a /-only cure leaves every count-target row red and moves FP7's jit cell from -3 to 0; R1's "same
kind and same value" needs the jitted STORE to re-kind its target (a double -> gNumber + NUMBER, an integer -> gCount +
COUNT), which touches every operator's assignment -- beyond SEQ 345's "don't fix anything beyond /".
**The shape, for Tony to rule:** (1) `/` promotes and emits FDiv (jitEmitBinary, matching opDiv), AND jitted assignment re-kinds
its target as setContent does (jitEmitAssign and the compound emitters) -- which also cures the `+ - *` NUMBER cells and `-=`/
`*=`; `/=`'s round-half-up is a separate line. (2) `/` only, accepting count-target rows stay red. (3) hold.

#### ⚠⚠ jitExecBlock CURED -- A BARE BlocK NO LONGER CRASHES THE JIT (SEQ 344, Clod, 2026-10-12)

- Certificate (7065517): incant/pop/jit/jitBlockCallT (BlocK(code);), jitBlockNameT (nm := BlocK;, never called) -- born red at
  exit 139 both switches, 8 rows; jitBlockCtlT, the control (Grokking["BlocK"]) -- exit 0, pz 0 off / 7 on, green.
- Cure (320b0d3, R1): jitExecBlock reads the body as `input.actionBlocK()` -- the artifact on the property list -- in place of
  tok's `BlocK:;` (getLabelGroup, a search through terms). Generated diff: comment + three lines; canary 348.
- Before commit, both switches: the 8 rows red -> green (exit 0, sentinel, pz 7 jitted and interpreted), the control unchanged,
  nothing else; jitLadder PASSED both, row for row. H7 (the tag search put back alone): the 8 rows red, exit 139, both
  switches; control green; restored md5-identical (.rtn and .mm), rebuilt.
- dirCheck flickered (F-141): three runs on one tree darkened parseString, then setRuleStuff (GroupItem.twk, untouched), then
  matched the capture; one run also logged a tok Bus error in the final bare-retok loop while its byte-identity check held.

#### ⚠⚠ FOLD OR PRECEDENCE -- exprPinT FP1-FP8 (SEQ 343, Clod, 2026-10-12; measure and pin only)

**R0 (Tony):** arithmetic is a strict left fold, no precedence. **R1:** SEQ 342's "`*` `/` bind before `+` `-`" for A2 A5 A6 A7 C3 described precedence and is WITHDRAWN -- their re-pin sentence is "the strict left fold" (A2 2 * 10 + 3 -> 23, A5 qa / qb + qc -> 3.2, A6 -> 17, A7 -> 54, C3 fId(qa + qb * qc) -> 36: each is the left fold, measured).

| expression | off/interp | off/jit | on/interp | on/jit | intended |
|---|---|---|---|---|---|
| a + b * c (qa qb qc = 2 10 3) | 32 (I) | 32 (I) | **36** | **36** | 36 |
| 2 + 10 * 3 | 32 (I) | 32 (I) | **36** | **36** | 36 |
| a - b * c | -24 | -24 | **-24** | **-24** | -24 |
| 2 - 10 * 3 | -28 (I) | -28 (I) | **-24** | **-24** | -24 |
| a * b + c (control) | 23 | 23 | 23 | 23 | 23 |
| 2 * 10 + 3 (control) | 26 (I) | 26 (I) | 23 | 23 | 23 |
| a / b - c (control) | 0.285714 (I) | 0 | -2.8 | **-3** | -2.8 |
| 2 / 10 - 3 (control) | 0.285714 (I) | 0 | -2.8 | **-3** | -2.8 |

**The candidate folds left everywhere: no cell reads a+(b*c) = 32 or a-(b*c) = -28 with the switch on, so no (D) of the
stop's kind.** Switch off is the old road's right-to-left fold, (I) -- with one curiosity, recorded not diagnosed: the old
road reads the NAMED `a - b * c` as -24 but the LITERAL one as -28. **One finding off the fold's axis: jitted `/` truncates.**
FP7 / FP8 jitted read -3 (switch on) and 0 (switch off) where the interpreted road reads -2.8 / 0.285714: jitEmitBinary
(jitEmitters.rtn:1088) emits CreateSDiv for two count operands -- an integer divide -- while the interpreted road promotes to
a NUMBER. Switch-independent, a jit-road numeric-type defect; not fixed. The jit and the oracle agree on every + - * cell.

#### ⚠⚠ THE SWITCH-ON CENSUS -- INPUT TO THE DEFAULT-ON RULING (SEQ 342, Clod, 2026-10-12; measure only, nothing re-pinned)

**R0 recorded:** J4b and J4c are CLOSED -- census labels J4a absorbed; the jit step (b) of the C1 build order is complete.
**R1:** `*f(x)` stays refused by name under jitting, rows as pinned; TODO.md Pending item 4, "emit the built-target call".

**Population:** trunk 8aa3cf1 (seal 130), installed binary, bare. Rows paired switch off against switch on by a sequence diff
with the switch token in shortCircT's labels normalised. pop.sh: **43 rows off / 47 on** differ (the 4 extra are opLenT's
switch-specific rows); jitLadder: **5** (rung JA). Nothing re-pinned or fixed.

| class | rows (switch on) | |
|---|---|---|
| **(P) re-pin owed** | **27** | exprPinT 19, foldAndT 3, blockCallT 4, testPrecedence 1 |
| **(I) intended** | **25** | shortCircT m1 6, opLenT 8 (off 4), tokJitT 3, starT S3a 1, exprPinT O3b 1, oldRoad anti-vacuity 1, jitLadder JA 5 |
| **(D) candidate defect** | **0** | |
| **(?) unexplained** | **0** | |

| fixture | rows | class | off -> on | the sentence (P) / the reason (I) |
|---|---|---|---|---|
| exprPinT A2 A5 A6 A7 C3 | 5 | P | 26 0.153846 25 52 32 -> 23 3.2 17 54 36 | ~~the candidate binds `*` `/` before `+` `-`~~ (precedence -- withdrawn, SEQ 343 R1): **the strict left fold**; KANT-43's right-to-left fold retires |
| exprPinT U70 U72 U75 B2 B3 | 5 | P | 1 1 1 goodToGo 1 -> 0 0 0 0 0 | comparisons bind before `&&`: `x > a && x < b` is two comparisons |
| exprPinT U302a S1 OR1 OR2 | 4 | P | 0 0 0 0 -> 1 1 1 1 | comparisons first, then `&&` / `\|\|` fold left |
| exprPinT FA2; foldAndT x3 | 4 | P | 1; 139 0 0 -> 0; 0 1 1 | a folded `&&` over comparisons reads each `a != 0`; foldAndT runs to its foot |
| exprPinT O1 x2; blockCallT BC2 x2, BC4 x2 | 6 | P | pz 0, rc/r3 tag echo -> 7, 7 | a prefix binds its name first (R1, 2026-10-06): `*block(x)` is `(*block)(x)`, the call is kept |
| exprPinT O3 (lines) | 1 | P | 1 -> 3 | `!fTrue(x)` runs fTrue -- the prefix binds the name, the call applies |
| exprPinT E2 (refused, lines) | 1 | P | 1 -> 0 | the row greps the old road's ACCIDENTAL refusal; the candidate refuses `a < b < c` BY NAME (SEQ 318 R1) -- re-pin the grep to that message |
| testPrecedence | 1 | P | 8 -> 5 of 35 not yet true | ratchet 8 -> 5: `++*x` / `--*x` act on the dereferenced field (prefix binds the name first) |
| shortCircT m1 x6 | 6 | I | red -> green | the strict left fold; the old road's a \|\| (b && c) is KANT-43 |
| opLenT x4 / x8; tokJitT x3 | 7 / 11 | I | switch-specific pins | a lone operator is not an ExpressioN, refused by name (SEQ 327 R1) |
| starT S3a | 1 | I | FAIL -> ok | `**x` one-deep: the old road reads LEAF; the candidate refuses (stD), the fixture's stated want |
| exprPinT O3b | 1 | I | nr -> 1 | the old road's `!` is separate (SEQ 340 R1); already pinned per switch |
| oldRoad anti-vacuity | 1 | I | 166 -> 154 inputs | the six lone operators (@ + * ? ! %) x two roots refuse by name; row stays green (> 150) |
| jitLadder JA x5 | 5 | I | 25/75/125 -> 17/68/170, IR bytes | the strict left fold, pinned per switch (SEQ 335 R0) |

**The acceptance lines (SEQ 309)** -- a scratch probe with blockCallT's spellings (`code := pSrc`, pSrc = "{ pz = 7; }"),
each line jitted (testing, then a refire) and interpreted, each crash isolated in its own process:

| line | off / interp | off / jit | on / interp | on / jit |
|---|---|---|---|---|
| `result = *block(code);` | pz 0, result 9 (unwritten) | pz 0, result 9 | **pz 7, result 7** | **pz 7, result 7** -- via the by-name acC refusal and fault B (the statement run interpreted, degrade 1) |
| `BlocK(code);` | **pz 7** | **exit 139** | **pz 7** | **exit 139** |
| alongside: BC2 / BC4 / O1 (interpreted) | pz 0, rc tag echo | -- | pz 7, rc 7 | -- |

**`BlocK(code);` jitted is a JIT-ROAD DEFECT ON BOTH SWITCHES, not a candidate one.** Site: **jitExecBlock**
(jitEmitters.rtn:2237, GroupRules.mm:5611) hoists the action's body as `input->getLabelGroup("BlocK")` and calls its gMethod.
A bare `BlocK` in the action body mints a child of the action TAGGED `BlocK` with no gMethod, and the lookup by tag returns it:
lldb at the call -- node tagged BlocK, parent AL2, gMethod 0x0; the crash is a call to address 0. Control, one variable each:
`nm := BlocK; pz = 7;` (the name, no call) -> 139 both switches; `blk := Grokking["BlocK"]; blk(code);` (the call, no bare
name) -> exit 0. Not fixed.

#### ⚠⚠ J4b -- NOT DEFINED; THE CENSUS FINDS NO POPULATION. STOPPED BY R0, NOTHING BUILT (SEQ 341, Clod, 2026-10-12)

**R0: the record does not define J4b.** "J4b" / "J4c" appear only as labels in the census table of 2026-10-10 (`| opLenT,
tokJitT | ... | J4b |`, `| probeDoorT, site1RoadsT, sweepT | ... | J4b + J4c |`), written before J4a took the R3 plan's J4
(acOr) AND J5 (acAnd) together with faults A and B. J4a's certificate already read "no accumulator refusal left anywhere".
**R1, the census on today's trunk** (8aa3cf1, seal 130; clone, censusTap.patch applied, reverted md5-identical, rebuilt):
pop.sh 1171 / 1156 and jitLadder PASSED 219 / PASSED 219 = trunk. Switch off: no ac refusal, no tap line. **Switch on, pop.sh:
no fixture carries a jit refusal or a degrade (66 runs entered jitRunAction across both instruments).** jitLadder: jitXscRT
refuses `acC` x2 -- "a call whose target is built", the `*fId(x)` star-call JXD-4 was written around -- with its two pinned
degrades (AND/OR operand produced no value, run interpreted); jpd degrades `cerr under jit` once (JPd, by design). The search
is not blind: the same grep over the pre-J4a census (a4.pk1) finds 108 lines.
**Proposal, for Tony -- nothing built:** (1) J4b closes EMPTY: no registered row exists to cure. (2) If a J4b is wanted, the only
expression kind still refused under jitting is the **built-target call** (`*f(x)`, acC refused by name since J1): emit it, and
register jitLadder JXD-4's degrade row (pinned 2, intended 0) and the two acC refusals (2 -> 0); the values already hold (fault
A runs the operand interpreted). `cerr under jit` is a statement, not an expression kind, and is not proposed.

#### ⚠⚠ SHORT-CIRCUIT, THE TWO LOOSE ENDS (SEQ 338, Clod, 2026-10-12; nothing built, 0c889d6)

| expression | off/interp | off/jit | on/interp | on/jit | intended |
|---|---|---|---|---|---|
| exprPinT S3: fFalse() && gSay() (interpreted only) | g ran, v 1 | -- | g ran, v 1 | -- | g not run, v false |
| k1 fF() && X, fF returns 0 | a1 X0 v0 | a1 X0 v0 | a1 X0 v0 | a1 X0 v0 | a1 X0 v0 |
| k2 fT() \|\| X, fT returns 1 | a1 X0 v1 | a1 X0 v1 | a1 X0 v1 | a1 X0 v1 | a1 X0 v1 |
| k3 fF() && X, fF returns falseResult | **a1 X1 v1** | a1 X0 v0 | **a1 X1 v1** | a1 X0 v0 | a1 X0 v0 |
| k4 fT() \|\| X, fT returns trueResult | a1 X0 v1 | **a1 X1 v1** | a1 X0 v1 | **a1 X1 v1** | a1 X0 v1 |
| nested if a; if b; (d1 n1 c1 k1 k3) | = folded `if a && b;` | = folded | = folded | = folded | = folded |

**A call on the left is not the difference** (k1 / k2 agree everywhere, all seats). **The returned sentinel is, and it splits
by ROAD, not by switch:** the node kant's `falseResult` / `trueResult` resolve to carries no count (fixit falseResultTruthy).
The jit seeds it through **jitSeedField** (jitEmitters.rtn:3570-3575), which loads its gCount -- 0 -- so BOTH sentinels read
false (k4 runs X). The interpreted road asks **truthOf** (Instruct.rtn:1164), which answers 1 for any non-count -- so BOTH read
true (k3 runs X; exprPinT S3 is this row). The short-circuit itself is sound on every road: each road skips or runs X exactly
as its own reading of the left operand says. Not fixed. **"Folded" respelled:** I is the folded `if a && b;`, N the nested
`if a; if b;` with the same counter reads -- they agree in every cell, both roads, both switches. The two-statement-body
rows stay as seat B (were F). pop.sh rows: 76 per switch; off 13 born red (m1 x6, k3 int x4, k4 jit x3), on 7.

#### ⚠⚠ THE SHORT-CIRCUIT MEASUREMENT -- incant/pop/shortCircT (SEQ 337, Clod, 2026-10-12; measure and pin only, 746ab48)

| expression (each in 3 seats: =, if, folded if) | off/interp | off/jit | on/interp | on/jit | intended |
|---|---|---|---|---|---|
| false && X | X0 v0 | X0 v0 | X0 v0 | X0 v0 | X0 v0 |
| true \|\| X | X0 v1 | X0 v1 | X0 v1 | X0 v1 | X0 v1 |
| true && X (control) | X1 v1 | X1 v1 | X1 v1 | X1 v1 | X1 v1 |
| false \|\| X (control) | X1 v1 | X1 v1 | X1 v1 | X1 v1 | X1 v1 |
| false && X && Y | X0 Y0 v0 | X0 Y0 v0 | X0 Y0 v0 | X0 Y0 v0 | X0 Y0 v0 |
| true \|\| X \|\| Y | X0 Y0 v1 | X0 Y0 v1 | X0 Y0 v1 | X0 Y0 v1 | X0 Y0 v1 |
| a \|\| b && c (a1 b1 c0) | **a1 b0 c0 v1** | **a1 b0 c0 v1** | a1 b0 c1 v0 | a1 b0 c1 v0 | a1 b0 c1 v0 |

All three seats agree in every cell, and the testing() fire agrees with the jitRefire cell everywhere. Degrade 0 on all 21
jitted drivers, both switches; all 21 entered jitRunAction. **The on/jit column exits early, and the candidate's
interpreted road agrees with it cell for cell.** The IR shows it structurally: the inlined callee's counter add sits inside
`scRhs`, which the left operand's `br` skips (INCANT_JIT_DUMP=2; both switches reach jitEmitShortCircuitSlots -- the
tree emitter unpacks into it). Switch off also exits early: `&&` / `||` carry `shortCircuit` (incant/setup:100,102; KANT-34's
both-arms line was retired, docs/andOrRung.md (retired 2026-11-11, git 2144dde6)). **The only red is m1 switch off, all six cells: the old road's
right-to-left fold, a || (b && c) (KANT-43)** -- given that fold it short-circuits correctly (a decides, b and c skipped). Born
red (R2); retires when the switch flips. H7: the x column read from scNa -- all 12 control rows red by value on both
switches (x 1 -> 0), the deciding rows stayed green (which is why the control is required); restored md5-identical.

#### ⚠⚠ J4a MERGED (68ea8fb) -- BOUGHT UNDER OPTION (1); THE FIVE (L) ROWS RE-PINNED TO 3 (SEQ 336, Clod, 2026-10-12)

**R1 (Tony):** a lone operator's by-name refusal count is 3 with the switch on -- SEQ 327 R1 holding on all three drives.
Re-pinned in bfde51e, merged in 68ea8fb (GroupActions.rtn's conflict with 70cbb80's alpha order resolved by re-applying the
two jitting arms; GroupRules.mm retokked bare, code-only identical to the textual merge). Against the clone's run: pop.sh
off 1091 row for row, on 1065 -> 1070 (the five rows only); jitLadder PASSED both switches, row for row. H7: tokJitT's pin
back to 1 -> red by value (refusals 3). expr-j4a deleted. **Next: the short-circuit measurement, then J4b / J4c.**

#### ⚠⚠ J4a BUILT (expr-j4a 14b4295), NOT MERGED -- FIVE (L) ROWS GO GREEN -> RED (SEQ 335, Clod, 2026-10-11)

**R0, JA:** jitAttrPop on the candidate's INTERPRETED road (the fixture with `jitFieldMethod(bgColor)` replaced by
`bgColor()`, switch on, no jitting) reads **17 / 68 / 170, bake 17**; switch off 25 / 75 / 125, bake 25. Re-pinned switch on
(c17b0ff, "the strict left fold, ruled 2026-10-06"). H7: each switch's pins fed the other road's values go red, all four rows.
**R1, census** (trunk c17b0ff, under the cap, no timeouts): **acAnd 42** (pop.sh 40 -- probeDoorT, site1RoadsT, sweepT;
jitLadder 2 -- jitXand, jitXand2), **acOr 15** (pop.sh 14 -- opLenT, probeDoorT, site1RoadsT, sweepT, tokJitT; jitLadder 1 --
jitXor). Beneath them only connectives and acC; no followed callee shows a kind. = the opener's line. Register: pop.sh 24
(probeDoorT 6, site1RoadsT 3, tokJitT 8, sweepT 3, opLenT 4), jitLadder 10 (JXD-1/2/3).
**R2, the faults, each its own commit ahead of the kinds:**
- **A (a0560d8):** jitEmitShortCircuit clears gJitResult before each operand; an operand with no value is ONE run-time call,
  jitScOperandRT (interpreted, as runShortCircuit evaluates it; truth as i32) -- the right side's call stays inside its branch.
  ⚠ **No row reached that arm**, so a fixture first: `incant/pop/jit/jitXscRT` + rung **JXD-4** (14b4295) -- `*fId(x)` has no
  emit, one such operand per connective (`xrL && *fId(xrR)`, `*fId(xrL) || xrR`), both fires against the oracle on both inputs.
  It found a live defect on SWITCH OFF: trunk's jit reads 9 9 on both fires where the oracle reads 0 0 / 0 1.
  H7 (A out, full stack): switch off 9 9 -- red by value; switch on the values HOLD (fault B runs the unseeded statement
  interpreted -- the masker, H17) and only the degrade row goes red (1, want 2).
- **B (b938ca3):** aCTionBlocK publishes the statement under emission (gJitStmt, restored at the foot); jitEmitAssign's
  unseeded arm still degrades by name and hands the WHOLE statement to one run-time call (jitStmtRT), once per statement.
  H7 at its own commit (B out = a0560d8): JXD's 7 value rows red (9); with B green, only the degrade rows at 1. On the full stack
  B is masked -- the kinds leave no unseeded operand.
**R3, the kinds:** jitEmitShortCircuit becomes the tree unpacker into **jitEmitShortCircuitSlots(op, left, right, resultNode)**
(the (b) recon's split, runOP / runOPslots once more). acAnd (230ca00) and acOr (7b54cd2) call it as (field[2], field[1],
field[3], field); a connective with no right side refuses by name under jitting. H7: acOr out -> opLenT 4, probeDoorT 1,
site1RoadsT 3, sweepT 3, tokJitT 8, JXD-2 red; acAnd out -> probeDoorT 5, site1RoadsT 3, sweepT 3, JXD-1, JXD-3 red.
**R4, certificate:** switch off pop.sh 1091 and jitLadder 215 (219 with JXD-4) row for row. Switch on: pop.sh 1046 -> 1065, ALL
24 registered rows cured; jitLadder **PASSED** (205 -> 215, then 219) -- all 10 JXD rows; no accumulator refusal left anywhere.
printPop, ddPop, decodePop, frontier identical to trunk both switches; no directive targets a touched function. Canary 348.
**THE STOP: five rows green -> red, switch on -- tokJitT `%` (L) and opLenT `==` `<=` `+=` `=` (L).** Their interpreted value is
unchanged and right; what moved is the count of "a prefix operator with no operand", 1 -> 3. The rows count it over the whole
file, and the file drives each message three times (two jitted, one interpreted). Before J4a the jitted drives refused at the
outer acOr and never reached the operator; now they reach it and refuse it by name exactly as the interpreted drive does --
the (b) rows beside them now agree. **The pinned 1 was the jit refusal leaking into the (L) row.**
**Options for Tony:** (1) merge with the five re-pinned to 3 (one per drive), sentence above; (2) re-scope the (L) rows to the
interpreted drive's own refusal (still 1), then merge; (3) hold.

#### ⚠⚠ J6 MERGED (e3abe6b) -- acK AND acX ON THE JIT ROAD (SEQ 334, Clod, 2026-10-11)

**Census (R1), trunk at seal 122, tap from `genLadder/censusTap.patch`, under the cap:** acK **36** refusals (pop.sh 1 --
argRoundJ; jitLadder 35 over 20 rungs), acX **32** (pop.sh 1 -- argJitT; jitLadder 31 over 16 rungs); none beneath another kind,
and **no timeout** on either switch (J3 had cured them). The clone's kept-run harnesses were stale copies from before seal 122's
pins (totals one row short); censusrun.sh now regenerates them each run, and an untapped run matched trunk exactly.
**Recon (R2): neither kind needs a new executor.** `runAccCompare` already finishes both sides and fires `runOPdirect`, which
seeds unseeded operands and reaches `jitEmitCompare` through the op's gate. `runAccFold` is a left-to-right loop of
`runOPdirect` steps -- the old road's nested-instruction shape a step at a time: an emitter writes its result into the target's
`jitData` and returns the target, and `jitSeedOperands` does not re-seed an operand that already carries one. Both are J2's
shape: the refusal goes, the body stays. One guard added to each: under jitting a side that produced nothing refuses BY NAME,
where the interpreted body substitutes falseResult (a substituted constant would be seeded and emitted).
**What moved:** see the merge commit (counts, H7s). In short: switch off row for row on both harnesses; switch on pop.sh 1044 ->
1046, jitLadder 116 -> 201 ok, 85 rows red -> green, all in census rungs; the five degrade rows read 0; no row green -> red.
⚠ **acK ALONE IS UNSAFE, measured on the intermediate commit:** with the IF conditions emitting, their arms emit too, and the
arms' acX assignments degrade "unseeded" and emit nothing -- a loop counter that never moves. JS exit 139, J3 / J5 timed out,
JR / JRt2 nonzero exits. The two kinds land together or not at all.
**Named, not fixed:** JA (jitAttrPop) stays red at 17 / 68 / 170 against old-road pins 25 / 75 / 125 -- the candidate's fold is
left to right (exprPinT A6 17, A7 54 interpreted) and the jit agrees with it; a switch-on pin is Tony's. The seal-120 faults
survive only in acAnd / acOr territory: "unseeded" in jitXand / jitXand2 / jitXor, and JXD-1/2/3's values (jitEmitShortCircuit's
guard) -- J4 / J5.

#### ⚠⚠ J3 BUILT (expr-j3 df260c7), NOT MERGED -- TWO UNREGISTERED FIXTURES MOVED RED -> GREEN (SEQ 332, Clod, 2026-10-11)

**The stroke:** runOPaccum's jitting arm takes acU -- map `-` / `*` to negate / deref, finish the operand, `runOPdirect(op,
val, null)`. Clone binary, bare, canary 343.
**Registered, all cured:** assignRoadT 2, JU 3. **Hang rule (R1): all four now COMPLETE** -- kindJ1T, kindLiftT, JUi and JI
(jitIterTwice) run alone under a 60 s alarm to exit 0 with no refusal and degrade 0, and their rows go green by value (kindJ1T 7,
kindLiftT 13, JUi 2, JI 7). So the hang WAS the refused acU: the unary under an iterate never advanced.
**Switch off:** pop.sh 1090 row for row; jitLadder PASSED 215. **Switch on:** pop.sh 1020 -> 1043, jitLadder ok 99 -> 115.
**No row green -> red on either switch.** H7 (the arm out, rebuilt): switch on 1020 / 99 ok, row for row with trunk; J3
restored md5-identical. printPop and frontier identical to trunk both switches; ddPop and decodePop differ only in the binary
line; dirCheck cannot move (no directive targets runOPaccum).

**THE STOP (R3): two fixtures the census did not register moved red -> green.**
- **argRoundJ, JIT argument column (1 row).** The census said acK holds it. With acU through, the acK is an IF CONDITION,
  and the safe guard (8b90151) runs that whole IF interpreted -- degrade #1 "IF condition produced no value", by name. The
  values come out right; argRoundJ asserts no degrade count, so the row goes green on a sound fallback.
- **JD, four rows** (sentinel, `--` advance emitted, null-test condition, interpreted oracle 4). The census said acX holds it.
  The acX is an assignment operand (`jdCount`), which jitEmitAssign degrades as "unseeded" -- the seal-120 fault, R4's to
  name, not fix. JD's degrade row stays red, `''` -> `'1'`.
**The census was right about the kinds and wrong about the rows:** a refusal that lands in an IF condition or an assignment
operand now falls back by name, so the rows that assert values cure and only a degrade row can still see it.
**Options for Tony:** (1) merge J3 with argRoundJ and JD's four as named movers (no green -> red; JD's degrade row re-pinned
`1`, intended 0, J6); (2) hold J3 and go on to J6 on top of it, merging the two together.

#### ⚠⚠ J3 R0 -- THE acU CENSUS ON TRUNK 9f37bea (SEQ 332, Clod, 2026-10-11; clone tap, reverted md5-identical)

**Binary:** trunk `9f37bea` (includes `124de97`, Tony's opMinus / opUnaryMinus `ruler` local), built in the clone, bare,
canary 343. The tap is seal 117's (refuse() under jitting walks the refused node's subtree and follows each acC's ACTION
target into its built BlocK), rewritten because its source was not kept; totals with the tap in: pop.sh off 1090 / on 1020,
jitLadder off PASSED 215 / on 99 ok, 114 fail -- the same as without it. Switch off: no `ac*` refusal anywhere.

**Switch on: 22 acU refusals in 8 fixtures, and no acU sits beneath another kind's refusal or inside a followed callee.**

| population | acU | other kinds in the same run | rows red on switch on | register |
|---|---|---|---|---|
| pop.sh assignRoadT | 1 | -- (the "assign operand unseeded" degrade beneath is acU's operand) | 2 (AR-J value, degrade count) | **cure: 2** |
| pop.sh kindJ1T | 2 | -- | 8, TIMED OUT | **hang rule (R1)** |
| pop.sh kindLiftT | 2 | -- | 14, TIMED OUT | **hang rule (R1)** |
| pop.sh argRoundJ | 1 | acK 1 | 1 (JIT argument column) | not registered: acK holds it (J6) |
| jitLadder JU | 3 | -- | 3 (fire 1, fire 2, unary ops in IR) | **cure: 3** |
| jitLadder JUi | 2 | -- | 1 + the cap line, exit 137 (switch off: 2 rows) | **hang rule, as R1** |
| jitLadder JI (jitIterTwice) | 6 | -- | 1 + the cap line, exit 137 (switch off: 7 rows) | **hang rule, as R1** |
| jitLadder JD | 1 | acX 1 | 6 + two cap lines, TIMED OUT | not registered: acX holds it (J6) |

**The register for J3: 5 rows to cure (assignRoadT 2, JU 3), plus kindJ1T, kindLiftT, JUi and JI under the hang rule**
(JUi and JI are iterator rungs that time out on exactly the kindJ1T shape, so R1's rule is applied to them too). Anything else
that moves on either switch is outside the register and stops the merge.
⚠ **The blind spot is unchanged and named:** an IF whose condition degrades now runs whole and interpreted (8b90151), so its
arms are not walked at emit time and not seen by the tap.

#### ⚠⚠ J2 BUILT (expr-b a9bbdca), NOT MERGED -- jitLadder MOVED ROWS NO CENSUS HAD REGISTERED (Clod, 2026-10-10)

**pop.sh, as registered:** switch off 1087 row for row; switch on 1002 -> 1018 = **exactly the 16 registered rows**, nothing
else. H7 (the refusal put back): switch on 1002, row for row. **The stop is jitLadder**, which the census never covered: switch
on ok 69 -> 75. Green: JP x3, JPd, JPl, JE fire 2, JS R3 x2, JRt4 degrade, JM3 unary-refused. **Green -> red:** J6 and JRt1
degrade count (the assignment now emits, its right side is a refused acX, and jitEmitAssign degrades the unseeded operand by
name); and **JS exits 139** -- a RUN-TIME stack overflow (jitSaveFrameRT -> saveLocalFields): the recursive callee's base-case
IF has an acK condition that the J1 guard degrades, so the jitted recursion has no working stop. JS's pinned degrade row moves
with it. ⚠ **That is the degrade doctrine's own case:** the guard's line says a fallback occurred, never that it was sound, and
for a base case it is not. All three reds sit on acK / acX -- J6's layer.

**THE CENSUS ON THE J2 BINARY, NOW OVER pop.sh AND jitLadder** (tap as before, reverted md5-identical). Top refusals and the
named fall-throughs beneath them:

| population | blocked by | named fall-throughs |
|---|---|---|
| pop.sh: argJitT | acX | assign operand unseeded |
| pop.sh: argRoundJ | acK x2, acU x2 | -- |
| pop.sh: assignRoadT | acU | assign operand unseeded |
| pop.sh: kindJ1T, kindLiftT | acU x2 | operator-with-members, TARGET has no run-time producer; **both still TIME OUT** |
| pop.sh: opLenT, tokJitT, probeDoorT, site1RoadsT, sweepT | acOr / acAnd over acC | **return operand produced no value** (new: a generated body returning a refused chain) |
| jitLadder: J1, J6, J7, JF, JRt1, jitSlotT | acX | assign operand unseeded |
| jitLadder: J2, JR, JRL, JRt2, JRt4, jitSlotT3, JC | acK | IF condition produced no value |
| jitLadder: J3, J4, J5, JE, JRt3, jitAttrPop, jitSlotT4, jitXtemplate, JS, JV | acK + acX | both |
| jitLadder: jitXe2, jitXnest, jitSlotT2 | acK | assign operand unseeded |
| jitLadder: JU, JUi, jitIterTwice | acU | -- |
| jitLadder: JD | acU + acX | assign operand unseeded |
| jitLadder: jitXand, jitXand2 / jitXor | acAnd / acOr | assign operand unseeded |
| jitLadder: JPd | -- | cerr under jit (standing) |

**What it means for the order:** jitLadder's population is mostly **acK and acX**, so J6 is the ladder's main stroke, and J2's
reds are J6's to restore. A crash cannot be pinned the house way (an exit 139 is not a value), so J2 merging alone would put a
139 on the ladder until J6 lands. ⚠ **kindJ1T and kindLiftT still time out on the J2 binary**, before J3.

#### ⚠⚠ THE CENSUS THAT SEES THROUGH CALLS, ON THE J1 + GUARD BINARY (expr-b f7607f4, Clod, 2026-10-10; clone tap, reverted)

**The tap:** at a refusal under jitting, `refuse()` walked the refused node's whole subtree (skipping rules and registries)
and printed every executor kind; at each acC beneath it, it followed the target, if an ACTION, into `actionBlocK()` and did
the same there (calls within calls bounded). Reverted md5-identical, canary 341. A callee the jit already walks shows its own
refusals at top level, so top + beneath is the population. Rule targets are TERM CALLS (jitEmitTermCall replays them
interpreted at run time), so their bodies are not on the jit road and are not counted.

| fixture | refused at top | beneath (hidden) | needs |
|---|---|---|---|
| kindJitT, kindHolderJitT, kindJ2T | acA | -- | J2 |
| kindSRT | acA x7 | -- | J2 |
| jitDotAssignT | acA x4 | -- | J2 |
| assignRoadT | acA | acU | J2 + J3 |
| kindJ1T, kindLiftT | acA, acU | acU | J2 + J3, then the hang rule |
| argJitT | acA | **acX** | J2 + J6 |
| argRoundJ | acA, acK, acU | -- | J2 + J3 + J6 |
| opLenT, tokJitT | acOr | acOr, acC | J4b |
| probeDoorT, site1RoadsT, sweepT | acAnd, acOr | acAnd, acOr, acC | J4b + J4c |

**So J6 is acK AND acX** (argJitT's callee folds). **Registration for J2 from this census: kindJitT 3, kindHolderJitT 3,
kindJ2T 3, kindSRT 4, jitDotAssignT 3 = 16.** J3 then: assignRoadT 2, kindJ1T 8, kindLiftT 14 (hang rule). J6: argJitT 2,
argRoundJ's red rows.
⚠ **One blind spot is left and named:** an `if` whose condition degrades (the J1 guard) does not walk its arms, so what sits in
them is still unseen. Each stroke's binary re-takes the census, which is where it would show.

#### ⚠⚠ J1 + GUARD: CERTIFIED ON pop.sh, NOT MERGED -- TWO jitLadder ROWS GO GREEN -> RED (2026-10-10)

acC refusals 13 -> 0. pop.sh switch off 1087 row for row; switch on 1000 -> 1002, no row green -> red; movers named in
`f7607f4`. Guard H7: argRoundJ 139 with the guard alone removed. **jitLadder switch on: JC "reached depth 3" and JS "degrade
count 0" go green -> red** -- both were green only because the refused call left the callee unwalked: JC's jitted walk now stops
at the callee's acA / acK, and JS's count is now the guard's named fall-through. 9 ladder rows cured, 33 newly run. The go
word's certificate says no row green -> red, so the merge waits for Tony.

#### ⚠⚠ CORRECTED BY J1 (expr-b 9f68322, 2026-10-10): THE CENSUS BELOW WAS A FIRST-BLOCKER CENSUS -- A REFUSED CALL HID ITS CALLEE

The tap walked the REFUSED NODE, so it could not see a callee's body, which the jit reaches only through the call (runAction's
jitting arm inlines it). With acC through (J1), all 13 acC refusals are gone and two callees show what they hold: **argJitT's
callee refuses acA**; **argRoundJ's callee refuses acU, acA and acK**, and then crashes -- `jitIfBegin` dereferences the null
condition the refused acK left (GroupRules.mm:5730, jitEmitGIF <- aCTionIF; a trunk emitter with no null guard, exposed by
J1). So "no acK in the jitted population" below is **wrong**, and J6 is not empty. Refusals on the J1 binary, switch on:
acA 21, acAnd 40, acOr 14, acU 3, acK 1, acC 0.

**What J1 moved, against what it registered:** registered argJitT 2 + argRoundJ 2 -- argJitT unmoved, argRoundJ 0 -> exit 139.
Unregistered: probeDoorT ExpressioN #1 / #2 green; site1RoadsT agree 3 -> 11, degrade 1 of 8; sweepT agree 0 -> 9 of 49 (still
red). Fleet switch off 1087 row for row, switch on 1000 -> 1000. **Not merged.** R1's per-kind needs and R2 stand; R3's row
counts do not, and a re-registration needs the census re-taken stroke by stroke (each stroke's binary shows the next blocker).

#### R0 -- THE CENSUS: 5 refused kinds, 15 fixtures, 70 rows

Outermost refusals on switch on: **acAnd 40, acA 19, acOr 14, acC 13, acU 2**. **No acX (fold), acK (compare) or
acKchain** is refused or sits beneath a refusal anywhere in the jitted population. Beneath (tap): acAnd > acC, acAnd > acAnd,
acOr > acC, acOr > acOr, acA > acU (a star target), acA > acDot (a dot target). No acC has a built target (acU / acDot / acSub /
acC) beneath it.

| fixture | rows held | kinds (outermost; beneath) |
|---|---|---|
| argJitT | 2 (AJ fire 1, fire 2) | acC |
| argRoundJ | 2 (local column, JIT argument column) | acC |
| assignRoadT | 2 (AR-J, degrade count) | acA; acA > acU |
| jitDotAssignT | 3 (JD-1, JD-2, JD-3) | acA x4; acA > acDot |
| kindJitT | 3 (R3 values, arms, degrade) | acA |
| kindHolderJitT | 3 (fire 1, refire, degrade) | acA |
| kindJ2T | 3 (values, arms, degrade) | acA |
| kindSRT | 4 (local, field, EMPTY local, degrade) | acA x7 |
| kindJ1T | 8 (TIMED OUT, runs, sentinel, fire 1/2 values, interpreted values, arms, degrade) | acA, acU; acA > acU -- **HANGS** after the refusals |
| kindLiftT | 14 (TIMED OUT, runs, sentinel, 4 values, list args, stak depth, 4 arms, degrade) | acA x3, acU; acA > acU -- **HANGS** |
| opLenT | 4 (the `(b) jitted twice = interpreted` rows) | acOr; acOr > acC, acOr > acOr |
| tokJitT | 8 (7 `jitted = interpreted`, degrade) | acOr; acOr > acC, acOr > acOr |
| probeDoorT | 8 (`jitted = interpreted` x8) | acAnd x4, acOr, acC; acAnd > acC / acAnd, acOr > acC / acOr |
| site1RoadsT | 3 (pairs, sr69-sr72, degrade) | acAnd x5, acOr x2, acC; the same beneath |
| sweepT | 3 (MOVED, AGREE, degrade line) | acAnd x31, acOr x9, acC x9; the same beneath |

**Reconciles with seal 107's 44:** the first ten fixtures sum to **44**, which is that bucket exactly. **+20** arrived from (a)
when A1 let Token compile and the jitted halves met real values (probeDoorT 8, tokJitT 7, sweepT 3, site1RoadsT 2); **+2**
went red the same way (tokJitT's degrade row, site1RoadsT's pairs row, both green on trunk switch on before A1); **+4** are
opLenT's jitted halves, split into their own rows by seal 114's re-pin. 44 + 20 + 2 + 4 = **70**. argRoundT carries an acA
refusal and holds no row (its output file name, `art`, is reused by assignRoadT -- the refusal read there is assignRoadT's).

#### R1 -- WHAT EACH KIND NEEDS, AND WHERE TODAY'S EMIT ASSUMES THE TREE

Every executor opens `if ruler.jitting return refuse(...)` (GroupActions.rtn, runOPaccum and the five tier executors). What
each needs once that line goes:

- **acC** `[falseResult, target, arg]` -- **the call instruction's own shape** (handleCall builds both). Under jitting it
  should hand its RAW slots to `runOPslots`, which already emits the term call (rule target) and reaches runAction's jitting
  arm (action target) on trunk. It must NOT go through its interpreted body, which follows and copies the target and
  evaluates the argument at emit time, then calls `opCall` -- and `opCall` refuses a term call under jitting by name. A built
  target (`(*block)(code)`) has no jitted population today; refuse it by name in this stroke.
- **acA** `[target, op, right]` -- its body is already runOPslots' order (refuseArgRebind, follow, invoke the target, copy a
  virtual, `runOPdirect`). Two run-time-only lines need the `!jitting` gate runOPslots carries: `if ruler.refused return
  null` (storeRuling: emit time must reach every statement). The right side is emitted by runOPaccumOperand's method call.
- **acU** `[op, operand]` -- calls `op.method(val)` directly, which skips runOPdirect's jitting work (jitSeedOperands for
  isUnary, the slot fork). Under jitting it should go through `runOPdirect(op,val,null)`; the null-deref refusal is a run-time
  fact and must not be taken at emit time.
- **acAnd / acOr** `[left, op, right]` -- emit is `jitEmitShortCircuit`, which reads **`field[1]` as the OP and `field[2]` as
  the left operand: the tree shape** (`jitEmitters.rtn:1909`, xl2 `[op, target, arg]`). The candidate puts the op in the
  middle. Cure by the runOP / runOPslots split, done once more: `jitEmitShortCircuitSlots(op, left, right)`, the tree wrapper
  unpacking into it, the candidate's executors calling it as `(field[2], field[1], field[3])`. Nested connectives need nothing
  more: the operand test is `isMethod && invoke`, which the acAnd / acOr nodes carry.
- **acX / acK** -- no population. Their bodies hold run-time copy-outs (tempField, isVirtual, `!run -> falseResult`) that
  must be gated off under jitting; per step they already fire through `runOPdirect`, which is how trunk emits a nested xl2.

**Where the emit assumes the tree, the whole list:** `jitEmitShortCircuit(field)` (above) is the only emitter that reads a
node by position. `runOP(field)` unpacks `[op, target, arg]` too, but the candidate builds acDot and acSub in that shape on
purpose, so it holds. `jitEmitTermCall`, `jitTermCallRT`, `jitEmitOpFire` and the slot emitters take slots, not nodes.

**Seal 94's note -- "jitEmitTermCall bakes the instruction node, so the jitting rule arm moves to opCall" -- is CORRECTED,
both halves.** Since c1 (`d46aa45`, SEQ 318) `jitEmitTermCall(op, target, arg)` bakes the **three raw slots** and
`jitTermCallRT` replays `runOPslots` on them at run time (jitEmitters.rtn:973-991). And the arm **did not move**: c2
(`2600a8a`) kept it in `runOPslots`, because only runOPslots holds the slots raw, and made `opCall` refuse a term call under
jitting by name (`opCall reached a term call under jitting -- runOPslots owns that emit`, GroupActions.rtn:1080). So the
candidate's call reaches the jit through runOPslots, not opCall.

#### R2 -- M3's DOOR SURVIVES AS IT IS

`callIsRule(target)` (GroupActions.rtn:1048): interpreted, `isRuleTerm()`; jitting, also `hasNewParse`. Read by runOPslots'
term-call intercept (the emit), `opCall` (interpreted dispatch, and the refusal under jitting) and `isCallable`. With acC
routed to runOPslots under jitting (R1), the candidate reads the door exactly where trunk does -- emit in runOPslots,
interpreted in opCall -- and the run-time replay (`jitTermCallRT` -> runOPslots, jitting off) reads the interpreted half.
**No split.** It would split only if the emit moved into opCall, which R1 rejects: opCall receives finished operands.

#### R3 -- STROKES, ONE KIND EACH, ROWS PRE-REGISTERED

Ordered so each stroke's rows need only kinds already landed. Every H7 is that stroke's jitting arm put back to the refusal.

| # | stroke | should cure (pre-registered) | H7 |
|---|---|---|---|
| J1 | **acC** -> runOPslots on the raw slots; a built target refused by name | argJitT 2, argRoundJ 2 = **4** | the arm out: the 4 red, `REFUSED acC` back |
| J2 | **acA** -- guard out, `refused` gated `!jitting` | kindJitT 3, kindHolderJitT 3, kindJ2T 3, kindSRT 4, jitDotAssignT 3 = **16** | guard back: the 16 red |
| J3 | **acU** -> runOPdirect(op,val,null) under jitting | assignRoadT 2, and **if the hang is downstream of the refusal**, kindJ1T 8 and kindLiftT 14 = **2 to 24** | arm out: assignRoadT red. Run kindJ1T / kindLiftT ALONE under an alarm first (H5's other half) -- the hang is a cause of its own until shown otherwise |
| J4 | **acOr** -- jitEmitShortCircuitSlots, the tree wrapper unchanged | opLenT 4, tokJitT 8 = **12** | arm out: the 12 red. Control first (H15): jitLadder switch off row for row, since the wrapper split touches trunk's emitter |
| J5 | **acAnd** -- the same emitter, the AND direction | probeDoorT 8, site1RoadsT 3, sweepT 3 = **14** | arm out: the 14 red |
| J6 | **acX / acK** -- copy-outs gated off under jitting | **none in the fleet** -- needs a new jitted fixture first (`a + b * c` and `a < b` in a jitted action, values on two fires) | the gate out: the new rows red |

4 + 16 + 24 + 12 + 14 = **70**. J3's upper bound carries the hang: if kindJ1T and kindLiftT still time out after J3, their 22
rows are a NEW cause and J3 cures 2. J6 cures nothing measured today. jitLadder switch on (126 FAIL, one acC refusal in its
own output) is a separate instrument and is not in the 70.

### ⚠⚠ (e) TRIAGE -- THE SWITCH-ON MOVERS, BUCKETED BY CAUSE (SEQ 326 R1-R3, Clod, 2026-10-09; READ-ONLY, nothing re-pinned)

**Population, measured:** trunk `ed1089d` (expr-h merged), installed binary, bare. `pop.sh` switch off **1052 / 51 / 1**,
switch on **791 / 314 / 1**. A row-sequence diff (heap addresses normalised) pairs **275 moved rows**. Each is mapped to the
fixture that produced it. A wrapper binary logged the fleet's 174 invocations (36 of them pop.sh's generated `.twk`
snippets, kept aside), and each was run both ways under a 90s alarm: **119 differ in output**, four in exit status (foldAndT
139 -> 0, kindJ1T and kindLiftT 0 -> killed, spacingT 0 -> 139). **No source tap:** every probe was a scratchpad copy of a
fixture plus counting lines (bear-trap 43), and one lldb batch run.

| bucket | rows | what it is |
|---|---|---|
| **(a)** generated-parse bodies | **116** | `parseRule: X has a parse method but no compiled body` / `PROBE REFUSED: X has no carrier`; the new-road column reads 0/0 while the old road holds |
| **(b)** the jit road | **44** | `the accumulator candidate is interpreted only -- under jitting it refuses (SEQ 311 R4)`; jitted columns move, interpreted ones hold. **kindJ1T and kindLiftT HANG** after the refusals of `acU`/`acA` in `kjWalk` |
| **(f)** print-list position rule | **46** | a prefix after a print item reads as binary: `Operator * -- cannot apply`, and the refusal ENDS THE ACTION, so every later row in it disappears (pointerT loses L2-F1 and all of L4-L6). Two use `~taG` (iterRefuseT, starIdiomT), not `*` |
| **(L)** the ruled direction | **28** | moves to the intended value |
| **(D)** candidate defect | **40** | four causes, below |
| **(?)** not classifiable | **1** | below |

**Seal 88's named movers:** **pointerT** -- (f), 10 rows: `print "... =" *ptNamed` refused at L2 ends the action.
**omModT** -- NOT a mover today: identical output on both switches. **hasActionT** -- (D) bare accessor, 6 rows:
`HA 1 -> 36` (the rule's tag reads `1`). **spacingT's 139** -- (D), a crash: `runOPaccum`'s `acU` fires `op.method(val)`
with `val` null, `opDeref(null)` dereferences it (lldb: opDeref <- runOPaccum <- runOPaccumOperand <- runAccAssign). Trunk
refuses that row (`* *x`) by name.

**⚠⚠ RULED (Tony, 2026-10-09, SEQ 327):**
- **R0 -- THE BARE ACCESSOR STAYS.** A bare `taG` / `noPrinT` / `isRulE` resolves through `lastREF` on BOTH roads. The
  candidate not doing so is **defect D1**, its own stroke next (SEQ 328). Cause 1 below is D1.
- **R1 -- A LONE OPERATOR IS NOT AN ExpressioN.** The (?) row is **(L)**: checked, every one of orc_old's 12 lone-operator
  inputs (`@ + * ? ! %`, as StatemenT and as ExpressioN) is refused BY NAME (`REFUSED + -- a prefix operator with no
  operand after it`), none silent. The 166 -> 155 is those 12 lost, plus one GAINED: **or067, `.5`**, which switch off
  gets F-117's by-name refusal and switch on reads `m=1 c=2` -- D4's family. Pinned: `incant/pop/loneOpT`, run by pop.sh
  WITH THE SWITCH ON -- `+` and `!` each refused by name once, no verdict read (switch off it prints two verdicts, the
  rows' negative control).

#### ⚠⚠ RULED (Tony, 2026-10-09, SEQ 330) -- the two (a) causes are CANDIDATE DEFECTS; built NEXT session, not today

- **A1. A name matches as an operator only if it is an ENTRY in the Operators registry, never the registry's own name; a
  name followed by `(` is a call.** (Cause 1: the `Operators` bin read as a prefix operator in Token's body.)
- **A2. A bare rule name as an argument passes the rule; only `name(...)` fires it.** (Cause 2: `parser(list)` -> `labelNO`.)
- **Opener:** A1 and A2 on branch `expr-a`, one commit each, with H7s, then re-diff the switches.
- **Banked as fixits, owner Clod:** `incant/fixits/silencedCompileSucceeds` -- a compile that silences a statement reports
  success (specimen: switch on, `parser(Grokking["Token"])` prints the refusal and `compile succeeded for Token`); and
  `incant/fixits/parserCoverageMembersOnly` -- ⚠ **re-aimed at filing**: banked as "parserCoverage skips bins", but measured,
  Token is NOT a bin (the bin skip drops only BrancheS and Operators). parserCoverage walks Grokking's MEMBERS (63, its own
  count) and never its 22 ATTRIBUTE rules, ExpressioN and Token among them. The "skips bins" sentence in "(a) RECON" below
  is struck by that measurement: the subject (it cannot see Token) stands, the mechanism was wrong.
- R1 stands as built: PG-3 / PO-3 / PO-9 were a misnaming in the dispatch.

#### ⚠⚠ THE (a) LEDGER AFTER A1 + A2 (expr-a 1574516, Clod, 2026-10-10; clone binary, switch on)

Seal 107's 66 (a) rows, rebuilt from the recon table below (its per-fixture counts) by diffing today's trunk switch off
against switch on, then read on A1 + A2. Switch on: trunk 968, A1 982, A1 + A2 995; switch off row for row throughout.
**41 green, 25 still red. None is held by A1's four exposures** -- A2 cured all four (a fired rule stopped the new road's
parse of the rest of the file) -- **and none by anything new.** With Token compiling, each red row reaches its NEXT
blocker (H9's corollary), and every one is a known bucket:

| rows | now | what holds it |
|---|---|---|
| the 22 exposed by D1 (unary/nest/quoteNatT road checks x16, BN-2, BN-4, PT-2, paReachT, DW-9, CT8) | **green** | -- |
| probeDoorT reads x6, BN-3, definerT x2, orc se x2, loopVerdict, tripwire count, driveCompileT C, leafClassT LC-1, carrierT CT-4, adoptT x2, tokJitT `:` | **green** (19) | -- |
| probeDoorT jitted = interpreted x8 | red | **(b)**: interpreted now reads the real verdicts; jitted refuses (acAnd / acOr / acC, SEQ 311 R4) |
| tokJitT jitted = interpreted x7 | red | **(b)**, same refusals |
| tokJitT `%` | red | **(L)**: a lone `%` is refused by name (SEQ 327 R1), so the row's old-road "accepts 1 of 1" is owed a re-pin; jitted half (b) |
| opLenT `==` `<=` `+=` `=` x4 | red | **(L)**: each message is a lone operator, refused by name (R1); the rows pin the old road's verdict=1. Jitted half (b) |
| sweepT x3 | red | **(b)**: 49 certified, 0 agree (31 acAnd, 9 acC, 9 acOr refusals); its lone-operator refusals are (L) |
| site1RoadsT x2 | red | **(b)**: sr69-sr72 2 of 4 drives, 0 of 8 compiles at degrade 0 |

Standing, not a cause: `nextGroup: ERROR builtinParseR does not contain a list` prints 6 times in probeDoorT on trunk and on
expr-a, both switches.

#### (a) RECON -- THE GENERATED-PARSE ROWS, BY CAUSE (SEQ 329 R2, Clod, 2026-10-09; READ-ONLY, nothing built)

**Population, measured, not estimated:** trunk `827cb1c` (D1 merged, the miss-prints respelled), installed binary.
Fleet switch off 1069 / 51 / 1, switch on **955**. A row-sequence diff pairs **137 movers: (a) 66, (b) 44, (L) 26**, plus
orc's anti-vacuity row, now (L) by SEQ 327 R1 -- **not ~137 (a) rows**: D1 cured most of the old (a) bucket, and the 22
exposed rows are among the 66. The fixtures behind them (26 tracked, 32 of pop.sh's generated snippets) were each run on
both switches, and every REFUSED / ERROR / ABANDONED line that appears only switch on was tallied. **49 of 58 carry one
line**, `REFUSED acPostCall -- a call with nothing to call`.

| cause | (a) rows | specimen |
|---|---|---|
| **1. Token's generated body: the candidate reads the call target `Operators` as an OPERATOR** | **65** (the 22 exposed, probeDoorT 14, tokJitT 9, opLenT 4, sweepT 3, site1RoadsT 2, adoptT 2, definerT 2, orc's oldRoad se 2, BN-3, the tripwire and loopVerdict counts, driveCompileT C, leafClassT LC-1) | below |
| **2. A rule with an action, passed as a call ARGUMENT, is fired** | **1** (carrierT CT-4) | below |

**Cause 1, the specimen.** `parser()` generates, for the bin `Token` (`incant/grammar:136`, `QuotE NumbeR StringXP TokenXP
Operators`), the SAME body on both switches:
```
Token = CodE {
	return QuotE() || NumbeR() || StringXP() || TokenXP() || Operators();
	}
```
and the candidate refuses it: `REFUSED acPostCall -- a call with nothing to call`. A temporary tap at that refusal (clone,
reverted md5-identical) printed interpretXPaccum's sequence, `:OP` marking an item whose registry is `ruler.opFields`:
`[QuotE] [acPostCall] [||:OP] [NumbeR] [acPostCall] [||:OP] [StringXP] [acPostCall] [||:OP] [TokenXP] [acPostCall] [||:OP]
[Operators:OP] [acPostCall]`. **`Operators` IS `ruler.opFields`** (`GroupControl.twk:189`, `opFields = getRegistry("Operators")`),
and its own `registry` is that registry, so pass 2's `if term.registry == ruler.opFields` takes the bin for a PREFIX
operator, parks it in `pend`, and the call after it arrives with an operand still expected. **Trunk** reads the same
instruction as a TokenXP with an InvokeArg -- the `call` arm -- whose target is the Operators bin with its installed parse
(M3: interpreted, it takes the target's method); `compile succeeded for Token` on both switches, so the refusal does not
fail the compile -- it silences the statement inside Token's body, and every new-road expression drive fails behind it.
⚠ **It is the FIRST blocker, not proven the only one** (H9's corollary): rows behind it are counted here because their
fixture carries this refusal and nothing else new; what each needs once Token compiles is unmeasured. probeDoorT and
site1RoadsT also carry (b)'s jit refusals (`acAnd`, `acOr`, `acC`) for their jitted halves. **Why parserCoverage cannot see
it:** ~~its population walk skips bins, and Token is a bin~~ -- CORRECTED at filing (SEQ 330): Token is an ATTRIBUTE of
Grokking and the walk takes MEMBERS only; every rule it walks compiles, 47 of 47, on both switches.

**Cause 2, the specimen.** carrierT's `parser(list);`. Switch off it generates `list = CodE {...}`; switch on it prints
`Generating parse code for labelNO`. Measured with an action that shows its argument: `apShow(list)` receives `list`
(isRulE 1) switch off and **`labelNO` (isRulE 0)** switch on -- the candidate marks a term with an action invocable (`if
term.actionType || term.instructType  term.invoke = true;`), so the argument is DRIVEN and its label handed over. `Start`
and `Grokking["list"]` arrive unchanged on both switches. CT-4 then reads no parked carrier (`0`, switch off `1`).

**Context, not (a):** orc's lone operators (`REFUSED + -- a prefix operator ...`) ride in the same orc runs and are (L).

#### ⚠⚠ D1 BUILT on `expr-d1` `75c7969` (SEQ 328 R3, Clod, 2026-10-09) -- UNMERGED, FOR TONY TO BUY

**The STOP check, pinned on trunk first (`0f9fbc4`, `incant/pop/lastRefT`).** A read-only report verb, `lastRefOf("label")`
(measure.twk; a command, so calling it does not move lastREF), sits in the slot a bare read takes. **lastREF names the SAME
field on both roads** at every slot measured: in a walk the member; after or before a call in the same print item, and
the next statement, the call's argument; outside a walk the argument, else the action itself. A follow-up probe put the slot
in binary expressions and conditions (`a() && slot`, `slot || a()`, `a() + f(slot)`, `f(slot) + a()`, `a() == slot`): same
on both roads. **So the STOP did not trip.** Only the bare READ differed (switch on `1`).

**The change.** `accBare(term, next)` builds what trunk's `dot-LEADING` arm builds -- the dot with no left operand, which
opDot resolves through lastREF -- for a GroupFields name with no prefix and no postfix (no call, subscript or `.` after
it), at BOTH operand sites of interpretXPaccum: an item's first operand, and a juxtaposed one. ⚠ The first cut covered
only the first site and left `print "x" taG` reading `1` -- the parser incantation's `Generating parse code for 1` is
what showed it. Canary 340. `~taG` needs nothing more: in a print list `~` is a separator, and `~taG` takes the same
dot-LEADING arm as bare `taG` (traced).

**Certificate (clone binary, bare):** switch off **row for row** with trunk (1066 / 51 / 1; the fixture-name census
differs, 218 against 225, the clone carrying no untracked files). Switch on **856 -> 946**. **All 26 D1 rows** (the 24
bare-accessor rows, iterRefuseT's and starIdiomT's `,~taG`) read their switch-off values, and lastRefT's two bare rows
read `lrAlpha lrBeta` / `lrSolo lrOut`. 103 rows cured in all, 32 move between two wrong values. **H7** (both `accBare`
calls back to `cur = term`): switch on 946 -> 856, exactly trunk's, the D1 rows reading `1` again; restored md5-identical.
jitLadder switch off PASSED; switch on row for row with trunk's but ONE cure -- JC now reaches depth 3 (its walk reads a
bare accessor). printPop PASSED; ddPop 5 / 1; decodePop binary echo only; frontier identical; dirCheck identical, retok
byte-identical.

**⚠ 22 ROWS REGRESS SWITCH ON -- EXPOSED, NOT CAUSED, AND THEY ARE STEP (a)'S.** unaryNatT x6, nestNatT x4, quoteNatT x6
road checks; baselineTestsNew BN-2/BN-4; parserTest PT-2; paReachT's anti-vacuity; doWhileNameT DW-9; chainTruthT CT8. On
trunk switch on these passed on generated bodies built from bare reads of `1` (`Generating parse code for 1`): a parse
method was installed, the drive ARRIVED at parseRule and then refused "no compiled body" -- an arrival the road checks
count. With bare reads right, `parser()` generates the real bodies (about 158 rules), the candidate refuses one at compile
-- `REFUSED acPostCall -- a call with nothing to call` (a generated `return do() && followedBy() && ...`) -- so nothing is
installed and the drive takes the old road: 0 arrivals. Every one of these fixtures shows that refusal once; chainTruthT
instead abandons at the `();` of a call statement once a generated body is installed. Same road, same step.

#### THE THREE MISS-PRINTS, MEASURED (SEQ 328 R2, Clod, 2026-10-09; trunk, kant; nothing re-pinned -- Tony rules first)

`propGetT:13` `cerr "PG-2 ... = " *pgZ.taG:;`, `propOpT:19` `*poM.taG`, `propOpT:48` `*poSp.taG` -- each prints a MISS.

**Deref or multiply? DEREF.** A `traceParse` run: every star spelling of `*pgZ.taG` -- bare, after a comma, captured --
takes aCTionTokenXP's `dot-COMPOSED` arm with `unary=*`, i.e. `(*pgZ).taG`; and `cerr "V5num" 5 *pgZ.taG` prints `5 0`,
where a multiply would print one value. The parse is the same in every spelling; only the PRINT ITEM differs.

**Where the 0 comes from: NOT the lookup.** The miss holds nothing (`if *pgZ` takes its else arm), so `(*pgZ).taG` is
null in every spelling. What prints depends on where the null sits:

| spelling | the null is | prints |
|---|---|---|
| `cerr *pgZ.taG:;` | its own print item | nothing |
| `cerr "x" ,*pgZ.taG:;` | its own print item (the comma starts one) | nothing |
| `cerr "x" *pgZ.taG:;` | a member of the juxtaposed item `"x" *pgZ.taG` | `0` |
| `cerr "x" ,*pgZ.taG " end":;` | a member of the juxtaposed item `*pgZ.taG " end"` | `0 end` |

A juxtaposed item prints its members through **`printField`, whose first line is `if !field  field = falseResult;`**
(`GroupActions.rtn:604`) -- so the `0` is falseResult's count standing in for a null. A null that is its own item goes
to `appendGroup` and prints nothing. So the three rows pin falseResult's rendering, not the lookup.

**Proposed spelling (measured, NOT applied):** pin the miss explicitly, with its hit as the control --
```
        if *pgZ;    cerr "PG-2 absent name via subscript = HIT":;
        else        cerr "PG-2 absent name via subscript = MISS":;
```
Reads `MISS` on BOTH switches (the present name reads `HIT`), and with no refusal in the action PG-3 shows switch on too.
Same shape for PO-2 (`*poM`) and PO-8 (`*poSp`); the rows' pins would move `0` -> `MISS`.

#### ⚠⚠ D2-D4 BUILT on `expr-d` `faeb649` (SEQ 327 R3/R4, Clod, 2026-10-09) -- UNMERGED, FOR TONY TO BUY

Off trunk `5c10142` (after R2), in the clone, one commit each; Groups only (support untouched). Canary 338 -> **339**
(one new extern, `refuseDotUnaryOp`).

| commit | defect | the change | switch on, rows that move | H7 (the fix reverted alone) |
|---|---|---|---|---|
| `5ead5f0` | **D2** a.*b refused at build abandoned the file / action | interpretXPaccum no longer returns `refuse()`'s null from the actor: it refuses with TRUNK'S WORDS through `refuseDotUnaryOp(op, aop)` -- refuseDotUnaryRight's tail split out, one hand for both roads -- and keeps building; the armed statement dispatches nothing | abandonT AB-1..AB-5, stopPreT SP-1/SP-3/SP-4, truncT TR-4, dotChainT DC-9 x2 -- **11 rows** to their switch-off values | 846 -> 835, the same 11 red by value |
| `e324736` | **D3** spacingT's 139 | runOPaccum's prefix case: a STAR handed a null refuses by name before opDeref (`REFUSED deref -- a star on an operand that is nothing`). Only the star: `!` of a false compare is a lawful null | spacingT runs (139 -> 0) and sentinel -- **2 rows** | 848 -> 846, the 2 red (exit 139) |
| `faeb649` | **D4** `.5` by name | interpretXPaccum's first pass hands a unary over a name to `refuseLeadingDotNumber`, trunk's F-117 hand; a refused `.5` keeps its name as a harmless primary and drops the `.` | dotNumT -- **1 row**; and the oldRoad anti-vacuity count 155 -> 154 (orc_old's or067 `.5` is refused again, as switch off) | 849 -> 848, dotNumT red, the count back to 155 |

Each H7 was committed-first (SEQ 293 R3), restored md5-identical and rebuilt.

**Certificate (R4, clone binary, bare):** switch off **row for row with trunk after R2** (1057 / 51 / 1; the one line that
differs is the fixture-name census, 217 against 224 -- the clone carries no untracked files). Switch on **835 -> 849**, and
the ONLY movers are D2's 11, D3's 2, D4's 1 and the oldRoad count. jitLadder switch off PASSED; switch on ROW FOR ROW with trunk's (128 FAIL each);
printPop PASSED; ddPop 5 / 1 standing; decodePop binary echo only; frontier byte-identical; dirCheck identical to trunk's
capture (run in the clone with clone include paths and a copy of groupDirectives, removed after) and its bare retok left
the clone tree byte-identical. Context: with the switch on, D3's refusal ends spacingT's action, so its A-D print lines do
not appear (no pop.sh row reads them).

**R5 -- the order after this, and the caps.** D1 (lastREF, with rows checking the same field reads the same through
`lastREF` on both switches, inside a walk), then (a), then (b). **kindJ1T and kindLiftT are capped**: only pop.sh runs
them, under `POPCAP` (90s), and the switch-on run reports `TIMED OUT after 90s -- KILLED, not failed.` and `runs (exit
124)` for each -- a hang costs 90 seconds per switch-on fleet run, never the run. (jitLadder has its own `JITCAP`, 90s.)

#### (f) RESPELLED ON TRUNK (SEQ 327 R2, Clod, 2026-10-09) -- fixtures only, no source change

**The house form, checked first** (a scratchpad probe, both switches): `cerr "x=" ,*h " y"` prints exactly what
`cerr "x=" *h " y"` prints switch off (`x= 7 y`), and switch on it parses where the bare form refuses; `,~taG` likewise.
**The census:** a scanner over every tracked `incant/` file's live region (above `stop();`/`bail();`), skipping strings,
flagging a `*` or `~` tight to an operand after the first print item -- validated on a probe in both directions (flags the
four bare forms, none of the comma forms). 99 raw hits, of which the comment banners and prose (`*****`, `**WRONG**`, the
`* *x` notes) are noise; the live hits are in 24 fleet fixtures, plus the attic, a probe and a fixit (not respelled, below).

**45 respells on 42 lines** (`,` inserted before the prefix, nothing else touched):

| file:line | before | after |
|---|---|---|
| `incant/pop/altShadowT:53` | `print "C guard poisoned rule carries attribute" ~taG:;` | `print "C guard poisoned rule carries attribute" ,~taG:;` |
| `incant/pop/altShadowT:59` | `print "A ok    poisoned" ~taG "with one noPrint attribute":;` | `print "A ok    poisoned" ,~taG "with one noPrint attribute":;` |
| `incant/pop/assignRoadT:24` | `print "AR-J jitted      : *arOut =" *arOut " (want ARV)":;` | `print "AR-J jitted      : *arOut =" ,*arOut " (want ARV)":;` |
| `incant/pop/assignRoadT:28` | `print "AR-I interpreted : *arOut =" *arOut " (want ARV)":;` | `print "AR-I interpreted : *arOut =" ,*arOut " (want ARV)":;` |
| `incant/pop/bisectQ:88` | `cerr "SEQ" bqSeen ~taG:;` | `cerr "SEQ" bqSeen ,~taG:;` |
| `incant/pop/compileInT:20` | `print "CI-4a currentMETHOD before compileIn -> " *currentMETHOD:;` | `print "CI-4a currentMETHOD before compileIn -> " ,*currentMETHOD:;` |
| `incant/pop/compileInT:27` | `print "CI-4b currentMETHOD after compileIn  -> " *currentMETHOD:;` | `print "CI-4b currentMETHOD after compileIn  -> " ,*currentMETHOD:;` |
| `incant/pop/ctlStampT:47` | `cerr "CT LV-1 action returned value " *ctGot:;` | `cerr "CT LV-1 action returned value " ,*ctGot:;` |
| `incant/pop/dotChainT:103` | `cerr "DC-S seed: mid=" *dcQ1 " leaf=" *dcQ2 " twig=" *dcQ3:; };` | `cerr "DC-S seed: mid=" ,*dcQ1 " leaf=" ,*dcQ2 " twig=" ,*dcQ3:; };` |
| `incant/pop/dotNameT:37` | `cerr "DN-1 member   dnBag.dnKid       taG   = " *dnRes.taG " (want dnKid)":;` | `cerr "DN-1 member   dnBag.dnKid       taG   = " ,*dnRes.taG " (want dnKid)":;` |
| `incant/pop/dotNameT:39` | `cerr "DN-2 miss     dnBag.zzNoSuchMember    = " *dnRes.taG " (want 0 -- a miss mints nothing)":;` | `cerr "DN-2 miss     dnBag.zzNoSuchMember    = " ,*dnRes.taG " (want 0 -- a miss mints nothing)":;` |
| `incant/pop/exprPinT:69` | `H2 code={ hw := qa * qb + qc; cerr "EP H2 " hw " star " *hw:; };` | `H2 code={ hw := qa * qb + qc; cerr "EP H2 " hw " star " ,*hw:; };` |
| `incant/pop/f31:68` | `cerr "INSTALL " fbCount " " ~taG:;` | `cerr "INSTALL " fbCount " " ,~taG:;` |
| `incant/pop/f31:92` | `cerr "COMPILING " ~taG:;` | `cerr "COMPILING " ,~taG:;` |
| `incant/pop/iterRefuseT:65` | `print "W member" ~taG:;` | `print "W member" ,~taG:;` |
| `incant/pop/jit/kindJ1T:30` | `cerr "J1 value " *h:;` | `cerr "J1 value " ,*h:;` |
| `incant/pop/kindT:18` | `cerr "R1 value " *kShC:;` | `cerr "R1 value " ,*kShC:;` |
| `incant/pop/memberLitT:15` | `cerr "ML-1 length = " *mlLen " (want 1)":;` | `cerr "ML-1 length = " ,*mlLen " (want 1)":;` |
| `incant/pop/memberLitT:24` | `cerr "ML-3 length AFTER the refusal = " *mlLen " (want 1 -- nothing was attached)":;` | `cerr "ML-3 length AFTER the refusal = " ,*mlLen " (want 1 -- nothing was attached)":;` |
| `incant/pop/opRoadT:15` | `cerr "ROAD-A registered +% len = " *orLenA:;` | `cerr "ROAD-A registered +% len = " ,*orLenA:;` |
| `incant/pop/pointerT:61` | `print "pointerT L2 name-then-star =" *ptNamed "  want CHANGED -- LAW 4, the lawful read":;` | `print "pointerT L2 name-then-star =" ,*ptNamed "  want CHANGED -- LAW 4, the lawful read":;` |
| `incant/pop/pointerT:63` | `print "pointerT L3 assign-then-star =" *ptAssigned "  want CHANGED -- = with a holder on the right carries its group across":;` | `print "pointerT L3 assign-then-star =" ,*ptAssigned "  want CHANGED -- = with a holder on the right carries its group across":;` |
| `incant/pop/pointerT:104` | `print "pointerT X  star binds tightest =" *ptBagP["ptSrc"] "  want 0 -- LAW 3, the star took ptBagP":;` | `print "pointerT X  star binds tightest =" ,*ptBagP["ptSrc"] "  want 0 -- LAW 3, the star took ptBagP":;` |
| `incant/pop/propGetT:12` | `cerr "PG-1 property via subscript = " *pgA.taG:;` | `cerr "PG-1 property via subscript = " ,*pgA.taG:;` |
| `incant/pop/propGetT:14` | `cerr "PG-3 term via subscript = " *pgT.taG:;` | `cerr "PG-3 term via subscript = " ,*pgT.taG:;` |
| `incant/pop/propOpT:18` | `cerr "PO-1 =< reads the filed property = " *poP:;` | `cerr "PO-1 =< reads the filed property = " ,*poP:;` |
| `incant/pop/propOpT:20` | `cerr "PO-3 =% the same name = " *poA.taG:;` | `cerr "PO-3 =% the same name = " ,*poA.taG:;` |
| `incant/pop/propOpT:39` | `cerr "PO-5 host[BlocK] = " *poSub:;` | `cerr "PO-5 host[BlocK] = " ,*poSub:;` |
| `incant/pop/propOpT:40` | `cerr "PO-6 host =< BlocK = " *poGet:;` | `cerr "PO-6 host =< BlocK = " ,*poGet:;` |
| `incant/pop/propOpT:47` | `cerr "PO-7 StatemenT[BlocK] = " *poSt.taG:;` | `cerr "PO-7 StatemenT[BlocK] = " ,*poSt.taG:;` |
| `incant/pop/propOpT:49` | `cerr "PO-9 StatemenT =< builtinActoR = " *poSa.taG:;` | `cerr "PO-9 StatemenT =< builtinActoR = " ,*poSa.taG:;` |
| `incant/pop/ruleCount:37` | `if isRulE;  print "  rule    " ~taG:;` | `if isRulE;  print "  rule    " ,~taG:;` |
| `incant/pop/ruleCount:38` | `else        print "  NOTRULE " ~taG:;` | `else        print "  NOTRULE " ,~taG:;` |
| `incant/pop/ruleCount:48` | `if isRulE;  print "  attrRule " ~taG:;` | `if isRulE;  print "  attrRule " ,~taG:;` |
| `incant/pop/ruleCount:49` | `else        print "  attrNOT  " ~taG:;` | `else        print "  attrNOT  " ,~taG:;` |
| `incant/pop/shadowCensus:74` | `print " " ~scTag:;` | `print " " ,~scTag:;` |
| `incant/pop/shadowCensus:96` | `print " " ~scTag:;` | `print " " ,~scTag:;` |
| `incant/pop/shapeBodyT:14` | `if rp == 1;     cerr "LABEL " argument " text=[" *lt "]":;` | `if rp == 1;     cerr "LABEL " argument " text=[" ,*lt "]":;` |
| `incant/pop/starDotNullT:13` | `print "SD-1 the temporary spelling reads through -> " *blk:;` | `print "SD-1 the temporary spelling reads through -> " ,*blk:;` |
| `incant/pop/starIdiomT:45` | `cerr "ROW1 member" ~taG:;` | `cerr "ROW1 member" ,~taG:;` |
| `incant/pop/testPrecedence:40` | `cerr "ROW" *tpName "WANT" argument "GOT " *tpRead:;` | `cerr "ROW" ,*tpName "WANT" argument "GOT " ,*tpRead:;` |
| `incant/pop/unaryClassT:30` | `cerr "UC-1 access   *ucH.listLengtH         = " *ucH.listLengtH " (want 3 -- deref bound to the PRIMARY)":;` | `cerr "UC-1 access   *ucH.listLengtH         = " ,*ucH.listLengtH " (want 3 -- deref bound to the PRIMARY)":;` |

**NOT respelled, and why:**
- `incant/pop/spacingT:64`, `print "spacingT E value    =" * *spWrap:;` -- the SPACED star is spacingT's subject (the
  spelling law: spaced is binary). Respelling it deletes the row's question.
- **Three respells REVERTED because they moved a switch-off value** (the ruling: such a respell is a mistake, not a
  mover): `propGetT:13` `*pgZ.taG`, `propOpT:19` `*poM.taG`, `propOpT:48` `*poSp.taG`. Each is a MISS that yields null:
  the bare form prints `0` on trunk, the comma form prints nothing, so PG-2 / PO-2 / PO-8 read `=` instead of `0`. They stay
  bare and stay (f) -- and they take PG-3, PO-3, PO-9 with them switch on (the refusal ends the action). **A spelling that
  keeps the `0` is owed a ruling.**
- Off the fleet, reported only: `incant/attic/derefAllT:15,17,18`, `attic/membersFlagCapture:11`,
  `attic/traitDataCapture:11` (x2), `incant/probes/unrunIf:40,42`, and Clod's fixit `incant/fixits/defineCapture:22`
  (x2), `:38`.
- **Tony's incantations, reported only:** `IncantForms/WorkingOn/tester:37` ``print `"unary op" taG "on target" *target;``,
  `:40` ``... "on result" *result;``, `:43` `print " result is" *result:;`, `:48` ``if *grup.isLiteraL == 1;    print `"number"
  *grup:;``, `:60` `print "result is" *target:;`. Nothing else under `IncantForms/` (the other hits are banners and prose).

**Certificate.** Switch off **row for row** with the pre-respell run (1057 / 51 / 1). Switch on 796 -> **835** green.
**38 of the 46 (f) rows** now read their switch-off values; the other 8: `,~taG` reads `1` in iterRefuseT and starIdiomT
(**D1** -- the comma form goes through the bare accessor), and the three reverted rows plus their three collaterals.
**Re-diff of the two switches: 236 rows move, NO NEW MOVER** -- a row a refused print hid was already counted as moved,
so revealing it either cured it or left it moved under the same switch-off text. One correction to the triage: row 162,
shapeBodyT's OLD-road label (`aaac`), was bucketed (a) and is cured by the respell at `shapeBodyT:14` -- it was (f).

| bucket | before R2 | after R2 |
|---|---|---|
| (a) | 116 | 115 |
| (b) | 44 | 44 |
| (f) | 46 | 6 |
| (L) | 28 | 29 (orc_old's row, R1) |
| (D) | 40 | 42 (D1 24 -> 26) |
| (?) | 1 | 0 |
| **moved** | **275** | **236** |

**The four (D) causes:**
1. **Bare accessor -- 24 rows.** Inside a walk, `taG`, `noPrinT`, `isRulE`, `hasAttributeS` read their own GroupFields
   value (`taG=1`, `isRulE=23`, `noPrinT=29`): the candidate never takes the accessor road through `lastREF` that
   aCTionTokenXP's `dot-LEADING` arm gives trunk. Measured on parseClass's own walk: switch off 11 members seen and 11 pass,
   switch on 65 seen and **0 pass** `if noPrinT; continue;`. Switch-on reads: traitFlagsT 87 / 87 / 87 / 0, walkRefT `1`,
   cursorReadT A `bare= 1`, B `bare= ENCLOSING`, artifactSkipT `1 isRulE 23 noPrinT 29`, actorOrderT 1, parserCoverage
   `0 rules`, shadowCensus nothing, propOpT PO-4 `1`, propGetT PG-4 `1 1`, iterT1/iterT1m `at 1 trunk`. ⚠ Stroke 6b's ruling
   retires the bare accessor in favour of the explicit `cur.taG`, which today reads the CURSOR (cursorReadT); whether these
   rows are a candidate defect or a respell owed is Tony's.
2. **`a.*b` refused at BUILD -- 11 rows** (abandonT 5, stopPreT 3, truncT 1, dotChainT DC-9 2). The candidate's
   `REFUSED * -- an operator on the right of a dot` fails the statement's parse, so the run abandons the file
   (`ABANDONED ... the parse STOPPED with input left over`) or the action (`processCode: dcR9 parse failed`). Trunk refuses at
   RUN time and carries on -- the refusal is scoped to its statement, which is what these fixtures pin.
3. **The prefix on a null -- 2 rows** (spacingT runs, sentinel): the 139 above.
4. **`.5` by name -- 1 row** (dotNumT): F-117's by-name refusal lives in aCTionTokenXP, which the candidate bypasses;
   `opDot` refuses with "the left of this dot holds nothing" instead. (The `un*`/`sr*` `.5` rows are (a): their new road
   refuses first.)

**(?) -- 1 row:** oldRoad anti-vacuity, 166 -> 155 inputs read a verdict. orc_old drives lone operators (`+ ! ? @ * %`) as
an ExpressioN; the candidate refuses each as `a prefix operator with no operand after it`. Still green either way. **What
would classify it:** whether a lone operator is an ExpressioN (then (D)) or not (then (L)).

**The (L) rows**, each moving to the intended value: exprPinT A2 23, A5 3.2, A6 17, A7 54, U70/U72/U75 0, B2/B3 0, U302a 1,
S1 1, C3 36, FA2 0, O1 pz 7 / r3 7, O3 3 lines, E2 (refused by its new name -- the row counts the old message); foldAndT
exit 0, after 1, sentinel 1; blockCallT BC2 and BC4 (pz 7, rc 7); testPrecedence 8 -> 5 rows not yet true; starT S3a `stD`;
setFlagTopT SFT-1 1 and the noPrint dump (top-level `:.` keeps its operand). exprPinT H2 is (f) (`" star " *hw`).

**Per-row detail** (generated; numbers are the row's position in the paired diff):

*** *x: runOPaccum acU hands null to opDeref -- crash 139** (2 rows)

| # | fixture | switch off | switch on | intended |
|---|---|---|---|---|
| 23 | spacingT | spacingT runs | spacingT runs (exit 139) | exit 0, row C refuses by name |
| 24 | spacingT | spacingT sentinel (no truncation) | spacingT sentinel MISSING -- F-36 regressed to a crash | exit 0, row C refuses by name |

**bare accessor reads its GroupFields value (taG 1, isRulE 23, noPrinT 29)** (24 rows)

| # | fixture | switch off | switch on | intended |
|---|---|---|---|---|
| 36 | parseClass | anti-vacuity: parseRule carries 11 parked actions (must be > 0) | anti-vacuity: parseRule carries NO parked actions -- the extractor | 11 parked actions |
| 37 | traitFlagsT | traitFlagsT TF-2 carrying hasAttributeS       =  49 -- PINNED BY VALUE | traitFlagsT TF-2 carrying hasAttributeS       =  49 -- MOVED. TF-5 is the TraiT packet | 49 / 49 / 49 / 38 |
| 38 | traitFlagsT | traitFlagsT TF-3 carrying hasTraitS           =  49 -- PINNED BY VALUE | traitFlagsT TF-3 carrying hasTraitS           =  49 -- MOVED. TF-5 is the TraiT packet | 49 / 49 / 49 / 38 |
| 39 | traitFlagsT | traitFlagsT TF-4 carrying BOTH                =  49 -- PINNED BY VALUE | traitFlagsT TF-4 carrying BOTH                =  49 -- MOVED. TF-5 is the TraiT packet | 49 / 49 / 49 / 38 |
| 40 | traitFlagsT | traitFlagsT TF-6 no attributes                =  38 -- PINNED BY VALUE | traitFlagsT TF-6 no attributes                =  38 -- MOVED. TF-5 is the TraiT packet | 49 / 49 / 49 / 38 |
| 46 | iterT1 | iterT1 (per-frame locals, deep) | iterT1 (per-frame locals, deep) | trunk walk |
| 47 | iterT1m | iterT1m (mutual recursion, each node once) | iterT1m (mutual recursion, each node once) | trunk walk |
| 147 | artifactSkipT | artifactSkip term numberSet    is a rule -- PINNED BY VALUE | artifactSkip term numberSet    is a rule -- MOVED. The 1 1 0 0 census is the | 1 1 0 0 |
| 148 | artifactSkipT | artifactSkip term FloaT        is a rule -- PINNED BY VALUE | artifactSkip term FloaT        is a rule -- MOVED. The 1 1 0 0 census is the | 1 1 0 0 |
| 149 | artifactSkipT | artifactSkip artifact builtinActoR is NOT -- PINNED BY VALUE | artifactSkip artifact builtinActoR is NOT -- MOVED. The 1 1 0 0 census is the | 1 1 0 0 |
| 152 | cursorReadT/Tb | cursorRead A: bare reads the MEMBER, explicit reads the CURSOR -- PINNED BY VALUE | cursorRead A moved -- the two spellings no longer read what they read on 2026-09-10: | trunk value (the member / the shadow) |
| 153 | cursorReadT/Tb | cursorRead B: a declared same-named field SHADOWS both spellings -- PINNED BY VALUE | cursorRead B moved -- the shadowing changed: | trunk value (the member / the shadow) |
| 155 | shadowCensus | shadowCensus walked 87 rules, 14 members-shaped, 19 data-shaped (non-vacuous) | shadowCensus walked nothing, or a COLUMN went inert | 87 rules walked |
| 175 | parserCoverage.sh | parserCoverage.target (parser() over the whole grammar: 47 compile of 63) | parserCoverage.target (parser() over the whole grammar: 47 compile of 63) | 47 compile of 63 |
| 176 | walkRefT | W bare taG = aa -- PINNED BY VALUE (invariant, both arms) | W bare taG = aa -- moved | the member tag (aa, bb, wrHeld) |
| 177 | walkRefT | W bare taG = bb -- PINNED BY VALUE (invariant, both arms) | W bare taG = bb -- moved | the member tag (aa, bb, wrHeld) |
| 178 | walkRefT | walkRefT row 3 = wrHeld -- THE FLIP HAS LANDED, or the binary is | walkRefT row 3 is neither wrTarget nor wrHeld -- a third answer | the member tag (aa, bb, wrHeld) |
| 234 | actorOrderT | actorOrderT AO-1 rules whose builtinActoR is found by lookup (non-zero sibling) = [33] | actorOrderT AO-1 rules whose builtinActoR is found by lookup (non-zero sibling) -- got [1] want [33] | 33 |
| 245 | hasActionT | hasActionT HA IF has an action, at rest = [1] | hasActionT HA IF has an action, at rest -- got [] want [1] | 1 / 0 per rule |
| 246 | hasActionT | hasActionT HA DO has an action, at rest = [1] | hasActionT HA DO has an action, at rest -- got [] want [1] | 1 / 0 per rule |
| 247 | hasActionT | hasActionT HA FOR has an action, at rest = [1] | hasActionT HA FOR has an action, at rest -- got [] want [1] | 1 / 0 per rule |
| 248 | hasActionT | hasActionT HA ExpressioN has an action, at rest = [1] | hasActionT HA ExpressioN has an action, at rest -- got [] want [1] | 1 / 0 per rule |
| 249 | hasActionT | hasActionT HA NamE has an action, at rest = [1] | hasActionT HA NamE has an action, at rest -- got [] want [1] | 1 / 0 per rule |
| 250 | hasActionT | hasActionT HA SemI control: no actor, no action = [0] | hasActionT HA SemI control: no actor, no action -- got [] want [0] | 1 / 0 per rule |

**a.*b refused at BUILD: dcR9 parse failed** (2 rows)

| # | fixture | switch off | switch on | intended |
|---|---|---|---|---|
| 56 | dotChainT | dotChain DC-9 a.*b is REFUSED, by message not by absence | dotChain DC-9 a.*b -- NO REFUSAL. Actual: | refused once, by message |
| 57 | dotChainT | dotChain DC-9 refuses EXACTLY ONCE (seat is inside the target guard) | dotChain DC-9 refused 0 times, want exactly 1 -- a count of 2 means | refused once, by message |

**.5 by-name refusal lost (lives in aCTionTokenXP); opDot refuses instead** (1 rows)

| # | fixture | switch off | switch on | intended |
|---|---|---|---|---|
| 62 | dotNumT | dotNumT old road refuses .5 by name | dotNumT old road did not refuse .5 by name | .5 refused by name (F-117) |

**lone operator driven as ExpressioN refused by the candidate -- is a lone operator an ExpressioN?** (1 rows)

| # | fixture | switch off | switch on | intended |
|---|---|---|---|---|
| 115 | orc_* | oldRoad column anti-vacuity: the old road reads a verdict on 166 inputs | oldRoad column anti-vacuity: the old road reads a verdict on 155 inputs | ? |

**a.*b refused at BUILD: the statement fails to parse, the file is abandoned** (9 rows)

| # | fixture | switch off | switch on | intended |
|---|---|---|---|---|
| 138 | truncT | truncT TR-4 the resume point quotes the first UNPARSED statement | truncT TR-4 no resume text -- the report names no place | trunk: resume text |
| 139 | abandonT | abandonT AB-1 ran TWICE -- the refusal is scoped to its statement | abandonT AB-1 ran 1 times, want exactly 2 -- a 1 means the refusal | trunk: scoped refusal, run continues |
| 140 | abandonT | abandonT AB-2 a plain statement after the refusal RAN | abandonT AB-2 did not run -- execution did not survive the refusal | trunk: scoped refusal, run continues |
| 141 | abandonT | abandonT AB-3 the refusal fired -- without it AB-1 and AB-2 are vacuous | abandonT AB-3 NO REFUSAL -- every row above passes trivially now | trunk: scoped refusal, run continues |
| 142 | abandonT | abandonT AB-4 the run ended properly -- stop() fired with a refusal behind it | abandonT AB-4 stop() did not fire | trunk: scoped refusal, run continues |
| 143 | abandonT | abandonT AB-5 not abandoned (0) -- read WITH AB-4, never alone | abandonT AB-5 ABANDONED 1 times -- a refusal reached end of file | trunk: scoped refusal, run continues |
| 144 | stopPreT | stopPreT SP-1 execution is NOT halted by a refusal | stopPreT SP-1 did not run -- the refusal halted execution | trunk: scoped refusal |
| 145 | stopPreT | stopPreT SP-3 stop() FIRED -- the positive that makes SP-2 readable | stopPreT SP-3 stop() never fired, so SP-2's zero means nothing | trunk: scoped refusal |
| 146 | stopPreT | stopPreT SP-4 the refusal was standing -- without it the fixture is vacuous | stopPreT SP-4 NO REFUSAL -- nothing here is being tested | trunk: scoped refusal |

**bare taG in the walk reads 1** (2 rows)

| # | fixture | switch off | switch on | intended |
|---|---|---|---|---|
| 224 | propGetT | propGetT PG-4 QuotE's terms, walked = [QuotE1 QuotE2 ] | propGetT PG-4 QuotE's terms, walked -- got [1 1 ] want [QuotE1 QuotE2 ] | QuotE1 QuotE2 |
| 228 | propOpT | propOpT PO-4 host's terms are the +% child only -- +< is not on groupList = [poTerm] | propOpT PO-4 host's terms are the +% child only -- +< is not on groupList -- got [1] want [poTerm] | poTerm |

**(L) rows**

| # | row (switch off pin) | switch on |
|---|---|---|
| 19 | setFlagTopT -- wanted: SFT-1 top-level :. read-back  ->  1 | setFlagTopT SFT-1 top-level :. read-back  ->  1 -- PINNED BY VALUE |
| 20 | setFlagTopT -- dumpContents shows sfTop WITHOUT noPrint | setFlagTopT dumpContents shows sfTop noPrint |
| 25 | starT S3a **x  ONE-deep   = stD -- moved | starT S3a **x  ONE-deep   = stD -- PINNED BY VALUE |
| 51 | testPrecedence 8 of 35 rows not yet true (ratchet: 8) | testPrecedence 5 of 35 rows not yet true (ratchet: 8) |
| 251 | exprPinT A2 2 * 10 + 3 (KANT-43 split) = [26] | exprPinT A2 2 * 10 + 3 (KANT-43 split) -- got [23] want [26] |
| 252 | exprPinT A5 qa / qb + qc = [0.153846] | exprPinT A5 qa / qb + qc -- got [3.2] want [0.153846] |
| 253 | exprPinT A6 bgSpec * 3 + 2 (jitAttrPop:69) = [25] | exprPinT A6 bgSpec * 3 + 2 (jitAttrPop:69) -- got [17] want [25] |
| 254 | exprPinT A7 lt + bk * sc, 1 17 3 (jitAttrPop:70) = [52] | exprPinT A7 lt + bk * sc, 1 17 3 (jitAttrPop:70) -- got [54] want [52] |
| 255 | exprPinT U70 xw > px && xw < pxw, xw 20 = [1] | exprPinT U70 xw > px && xw < pxw, xw 20 -- got [0] want [1] |
| 256 | exprPinT U72 y > py && y < pyh, y 20 = [1] | exprPinT U72 y > py && y < pyh, y 20 -- got [0] want [1] |
| 257 | exprPinT U75 yh > py && yh < pyh, yh 20 = [1] | exprPinT U75 yh > py && yh < pyh, yh 20 -- got [0] want [1] |
| 258 | exprPinT B2 utilities:67, x 0 = [goodToGo] | exprPinT B2 utilities:67, x 0 -- got [0] want [goodToGo] |
| 259 | exprPinT B3 utilities:67, x 20 = [1] | exprPinT B3 utilities:67, x 20 -- got [0] want [1] |
| 260 | exprPinT U302a across > 0 // down > 0, 0 5 = [0] | exprPinT U302a across > 0 // down > 0, 0 5 -- got [1] want [0] |
| 261 | exprPinT S1 a && b // c, 0 1 1 = [0] | exprPinT S1 a && b // c, 0 1 1 -- got [1] want [0] |
| 262 | exprPinT O1 *block(src) -- pz = [0] | exprPinT O1 *block(src) -- pz -- got [7] want [0] |
| 263 | exprPinT O1 *block(src) -- r3 = [r3] | exprPinT O1 *block(src) -- r3 -- got [7] want [r3] |
| 264 | exprPinT O3 the called action runs, lines = [1] | exprPinT O3 the called action runs, lines -- got [3] want [1] |
| 266 | exprPinT E2 qa < qb < qc refused, lines = [1] | exprPinT E2 qa < qb < qc refused, lines -- got [0] want [1] |
| 267 | exprPinT C3 fId(qa + qb * qc) = [32] | exprPinT C3 fId(qa + qb * qc) -- got [36] want [32] |
| 268 | exprPinT FA2 folded &&, the middle one 0 = [1] | exprPinT FA2 folded &&, the middle one 0 -- got [0] want [1] |
| 269 | foldAndT folded && with an empty clause, exit = [139] | foldAndT folded && with an empty clause, exit -- got [0] want [139] |
| 270 | foldAndT reached the line after the if, lines = [0] | foldAndT reached the line after the if, lines -- got [1] want [0] |
| 271 | foldAndT sentinel, lines = [0] | foldAndT sentinel, lines -- got [1] want [0] |
| 272 | blockCallT BC2 rc = *block(holder) -- pz = [0] | blockCallT BC2 rc = *block(holder) -- pz -- got [7] want [0] |
| 273 | blockCallT BC2 rc = *block(holder) -- rc = [rc] | blockCallT BC2 rc = *block(holder) -- rc -- got [7] want [rc] |
| 274 | blockCallT BC4 rc = *block(pSrc), no holder -- pz = [0] | blockCallT BC4 rc = *block(pSrc), no holder -- pz -- got [7] want [0] |
| 275 | blockCallT BC4 rc = *block(pSrc), no holder -- rc = [rc] | blockCallT BC4 rc = *block(pSrc), no holder -- rc -- got [7] want [rc] |

**(a)**: probeDoorT 15, tokJitT 10, f122NatT 7, opLenT 7, df* 6, modSeamT 6, leafClassT 6, shapeBodyT 5, searchNewParseT 4, un* 4, site1RoadsT 4, orc_* 4, qn* 3, sweepT 3, doWhileNameT 3, zeroWidthT 3, ownerT 3, driveCompileT 3, termCountT 3, failPointT 3, adoptT 2, treeRowT 2, definerT 2, baselineTestsNew 1, leafLabelT 1, chainTruthT 1, df*/nn*/un*/qn* 1, nn*/un*/qn* 1, sr* 1, carrierT 1, driveDoorT 1

**(b)**: kindLiftT 14, kindJ1T 8, kindSRT 4, jitDotAssignT 3, kindJitT 3, kindHolderJitT 3, kindJ2T 3, argJitT 2, assignRoadT 2, argRoundJ 2

**(f)**: pointerT 10, propOpT 8, compileInT 6, ctlStampT 4, opRoadT 3, propGetT 3, starDotNullT 2, memberLitT 2, assignRoadT 1, starIdiomT 1, dotChainT 1, dotNameT 1, unaryClassT 1, iterRefuseT 1, kindT 1, exprPinT 1


### ⚠⚠ (h) BUILT on `expr-h` `fabb4a2` (SEQ 325 R2/R3, Clod, 2026-10-09) -- UNMERGED, FOR TONY TO BUY

**Ruled (Tony, 2026-10-09): both roads, in driveStep.** driveStep's unwrapTheHolder moves to ENTRY, before anything
reads the field -- still the single dereference; `intoField` reads the already-unwrapped field. Generated diff: exactly
the moved lines, nothing re-aimed (bear-trap 42); canary 338. Groups only -- support untouched.

**Certificate (clone binary, bare; baseline = the trunk-source binary):**
- Fleet switch off 1052 -> 1052 with the re-pins: movers **BC1 pz/rc and BC3 pz, 0/rc -> 7** (re-pinned to their
  intended 7). Switch on 795 -> 791 (the four: BC2 x2 and O1 x2 now read their intended 7, red only against the switch-off pins): movers BC1, BC3, **BC2 and exprPinT O1 -> 7** -- the acceptance line
  `result = *block(code);` works switch on. Nothing else moves on either road.
- Switch off, BC2 and O1 stay 0 / tag: their call never happens (the star-call defect, BC4) -- not (h).
- **H7, the entry unwrap removed:** off 1052 -> 1049, BC1 x2 and BC3 red by value (`0`, `rc`); on, BC1 and BC3 red and
  BC2 and O1 back to 0 / tag. Restored md5-identical, rebuilt.
- jitLadder PASSED switch off, switch on row for row with c4 (128 FAIL each); printPop PASSED; ddPop 5 / 1 standing;
  decodePop binary echo only; frontier identical; dirCheck identical to trunk's capture (52 of 56, run in the clone with
  clone include paths and a copy of groupDirectives, removed after), and its bare retok of every `.twk` left the tree
  byte-identical.

### (h) RECON -- A RULE CALLED WITH A HOLDER (SEQ 325 R0/R1, Clod, 2026-10-09; READ-ONLY, nothing built)

**R0, pinned on trunk `3888016`: `incant/pop/blockCallT`.** pSrc holds `{ pz = 7; }`, so `pz` reads 7 only if the
SOURCE TEXT was driven; `rc` is what came back (its tag = nothing). Switch off today, intended, [switch on today]:

| row | spelling | pz | rc |
|---|---|---|---|
| BC0 control | `rc = BlocK(pSrc)` | 7 -> 7 [7] | 7 -> 7 [7] |
| BC1 | `src := pSrc; rc = BlocK(src)` | 0 -> 7 [0] | rc -> 7 [rc] |
| BC2 (O1's shape) | `block := Grokking["BlocK"]; rc = *block(src)` | 0 -> 7 [0] | rc -> 7 [rc] |
| BC3 | `BlocK(src);` as a statement | 0 -> 7 [0] | -- |
| BC4 | `rc = *block(pSrc)`, no holder | 0 -> 7 [**7**] | rc -> 7 [**7**] |

**BC4 separates BC2's two defects.** Switch off the star-call is lost before any drive (step 1 section 3: the call
node never gets a method); switch on, `(*block)(pSrc)` calls. So BC2 is (h) AND the star-call switch off, and (h)
alone switch on. Fleet 1041 -> 1052 / 51 / 1; switch on, BC4's two rows read 7, nothing else differs.

**R1 -- THE DOORS. There is ONE.** Every road a kant rule call takes reaches `driveStep` through `opCall`'s rule case
(`GroupActions.rtn:1077-1081`, `callIsRule` -> `runRule(arg,target)` -> `driveStep(arg,rule,null,null)`):

| road | how it gets to opCall |
|---|---|
| trunk (switch off) | `runOPslots` -> `runOPdirect` -> `isCallable` -> `opCall` |
| candidate (switch on) | `runOPaccum`'s `acC` (the call, target finished first) -> `isCallable` -> `opCall` |
| jit | `runOPslots` under jitting emits `jitTermCallRT`, which at run time replays `runOPslots` on the raw slots -> the trunk row |

**What driveStep reads off the argument** (`GroupActions.rtn:221`): `field.data` as the gate -- a holder passes, its
data is the isGROUP kind; `pushInput(field)`, i.e. **`field.getText()`, which for a holder is the HELD field's NAME**
(`driven=[pSrc]`, not the holder's own tag `src`, and not pSrc's text); `measureMarkArm(field)`; and only after the
push, `intoField = field.gGroup` (unwrapTheHolder) -- read solely by the old-road `noDataMeansLabel` arm. So the held
field's TEXT is never read.

**Other drive doors, for the record -- none is a kant rule call:** RunRulE's action (`ruleActions.rtn:800`) already
unwraps ONE level before `runRule`; `compileIn` (`:745-746`) unwraps every level (`while ... isGROUP`); `compile`
(`:702`) drives the action's CodE property; `aCTionTell` builds a fresh message node from `message.getText()` (a
holder message would hand it the held name the same way -- not a call, not in (h)); `treeOf` (`genParse.rtn:137`)
drives its argument unwrapped (a command, not a call).

**Census (temporary tap in driveStep, clone, every drive handed a holder, reverted md5-identical).** Population: every
file in `incant/pop`, `incant/pop/jit`, `incant/jit*`, the top-level corpus files and `walkRefT` -- 204 files, both
switches, 408 runs. A holder drive anywhere in the fleet would have been seen, because every fleet fixture is in it.

| switch | holder drives | where | outcome |
|---|---|---|---|
| off | 2 | blockCallT BC1, BC3 | result 0 |
| on | 4 | blockCallT BC1, BC2, BC3; exprPinT O1 | result 0 |

All six are `BlocK` holding `pSrc`, and **every one fails -- no caller relies on the name text being driven** (R1's
STOP not met). Switch on, 19 jit fixtures crash (14 x 139, 5 x 142) identically on the untapped binary: standing
switch-on behaviour (the SEQ 311 R4 jit refusal family), not the tap.

**What it means for R2's open question.** Because the door is shared, the one-line unwrap -- in `opCall`'s rule case
before `runRule`, or `driveStep`'s unwrapTheHolder moved above the push -- fixes BOTH roads (and the jit replay) at
once; a candidate-only fix would need a switch test added at the door. BC1 and BC3 turn green on both switches; BC2 turns
green switch on only, because switch off its call never happens (the star-call defect, BC4).

### ⚠⚠ c4 BOUGHT AND MERGED (SEQ 324, Clod, 2026-10-09) -- the switch stays OFF by default

**R1 first -- the +% order row, which seal 101's H7 showed nothing pinned.** exprPinT **PA1**: `holdB +% qa qb qc;`
then holdB's length and its entries 1, 2, 3, captured with `=` and printed one per line: **`3: 2 10 3`**, intended the
same (source order). The first spelling read through `:=` holders and printed `cerr "x" *p`: on expr-accum with the
switch on that star reads as BINARY and refuses the rest of the action (the trap c4 met), so the row printed nothing;
`cerr *p1 *p2 *p3` in one line exits 139 on trunk (context, not chased). Last action in exprPinT, so a crash there
can take only the sentinel.

**Certificate:**
- trunk (installed binary): fleet 1039 -> **1040** / 51 / 1, PA1 green (`9099b08`, respelled `2d90c05`).
- expr-accum (clone binary, trunk merged in as `d25a3e8`, rebuilt from the committed `.mm`): switch off 1040 -> **1041**,
  on 785 -> **786**; PA1 the ONLY mover against c4's runs on both roads.
- **H7, opAddAttribute left on `prior`** (`Instruct.rtn:61`, built into a second DerivedData): off 1041 -> 1040, on
  786 -> 785, **PA1 red by value, `3: 3 10 2`**, and nothing else moves. Restored md5-identical (Instruct.rtn,
  GroupRules.mm, GroupRules.h).

**R2 -- merged.** Groups: trunk `d0c0d7b` merges expr-accum `d25a3e8` (tree identical to the branch). Support: main
`4394d53` merges expr-accum `2acfa25` (groups.ext +7, globals +1). Branch deleted local and remote in both repos. Full
bare tokall on trunk byte-identical, canary **338**. Trunk fleet **1041 / 51 / 1** -- row for row with the clone's
switch-off run but for two counts the live tree owns (fixture names 222, the clone lacks untracked fixtures; groups.ext
arity 258 -> 265, the merged mirror lines), and against this morning's trunk the only movers are c4's own (C5 one row
-> two, `2 10` and `2`; ST1 `xl1InSet` -> `7`). dirCheck 52 of 56: **`runOP starting` dark** (parked; R3, no worry).
Context: one dirCheck run printed `Bus error: 10` from a tok in its bare retok loop and still came out byte-identical;
three further bare passes and a re-run were clean.

### The fold and the stale value, pinned on trunk (SEQ 323 R1, Clod, 2026-10-08; kant, trunk binary)

**(a) folded `&&` in an if.** exprPinT FA1 (`fpA fpD fpC` all set) reads 1, intended 1; **FA2 (the middle one 0)
reads 1, intended 0** -- with no tiers, right to left, the line reads `a != (0 && ...)`, i.e. `a != 0`. A plain folded
line does NOT crash; Tony's 139 is the BODY running on an empty field after that misfire. `incant/pop/foldAndT`
reproduces it in his shape (`kop=1`, `kres` empty, `ktgt=5`, body `testOP([kop, kres, ktgt])`): **exit 139, `FC before`
1, body 0, `FC after` 0, sentinel 0**; intended exit 0 and `FC after` 1. The nested-if spelling of the same fields
exits 0 with the body not run. Its own fixture because a crash would void every exprPinT row after it (H5).
**(b) the stale value.** exprPinT ST1, `qs = 7; qs = fId(qa qb);` reads **`xl1InSet`** on trunk, intended `qs` (its
tag: `=` copies data only, and a list has none). On expr-accum since c4 it reads **`7`**.
**H7:** FA1, FA2, ST1, and foldAndT's exit and FC-after pins mutated -> five reds by value; restored md5-identical.
Trunk fleet 1031 -> 1039 / 51 / 1.

### setData RECON -- every `=` whose source carries a list (SEQ 323 R3, Clod, 2026-10-08; READ-ONLY, nothing built)

**The tap:** SEQ 313's, re-run on trunk `8d1f19c` in the clone -- both `=` roads (opAssign and jitAssignNodeRT) print
every call, and every call whose source has a non-empty `groupList`, with its data kind and binType; reverted
md5-identical. **Population:** every file in `incant/pop`, `incant/pop/jit`, `incant/jit*`, the top-level `designDocs
grammar directives utilities frontier decoder lookup`, and every fixture a checklist script names through `ip()` (the
one not already in, `incant/walkRefT`, was run too) -- 203 runs, all exit 0 but foldAndT's pinned 139. A list-carrying
`=` in any fleet fixture would have been seen, because every fleet fixture is in it. **No per-statement line exists at
run time** (`GroupActions.rtn:765`), so each hit is mapped to its line by its target and source tags in the run's own
source and includes.

| | calls | source carries a list |
|---|---|---|
| interpreted `=` | 9,376 | **51**, in 12 fixtures |
| jitted `=` | 5 | 0 |

**LIST ONLY (source has no data) -- 38:**

| file:line | statement | n | does a name or comment say a list is the deal? |
|---|---|---|---|
| `incant/utilities:106` (JSONfield) | `*jfOut = *JSONvalue;` | 14 (jsonTest: keys `a` 5, `files` 3, `variants` 3, `subsets` 2, `items` 1) | nothing says; JSONvalue's alternatives are JSONblock / JSONarray, so a structure is what arrives |
| `incant/pop/jsonTest:24` | `field = JSONblock(argument);` | 13 | nothing says; the next lines read `field.listLengtH` and iterate `field` |
| `incant/decoder:346` | `hit = decodeCorpus[argument.taG];` | 3 (decode) | nothing says; the next line reads `hit.definition`, an attribute |
| `incant/pop/decodeT:66, 67, 68` | `h4 = / h7 = / br = decodeCorpus[...]` | 3 | nothing says; the print reads `.definition` ("three spot values") |
| `incant/pop/decodeT:139, 140` | `pk = / bi = decodeCorpus[...]` | 2 | nothing says; reads `.definition` |
| `incant/lookup:58` | `luD = decodeCorpus[argument.taG];` | 1 | nothing says; reads `luD.definition` |
| `incant/lookup:62` | `luP = ProblemRecords[argument.taG];` | 1 | nothing says; `luFull(luP)` walks it |
| `incant/pop/exprPinT:61` (O1) | `r3 = *block(src);` | 1 (a BlocK) | its row says intended "the BlocK's result" -- not a list |

**LIST AND DATA -- 13:**

| file:line | statement | data | n | does a name or comment say a list is the deal? |
|---|---|---|---|---|
| `incant/pop/printFamily:105, 107, 109, 125` | `vDef = #"..." 1 2 3;` and three `$`/`_` strings | string | 1-5 (StringXP parts) | no -- "a string expression"; the parts build the string |
| `incant/pop/printFamilyNew:204, 206` | `n1 = #"PN-O-one";`, `n2 = #"PN-O" "two";` | string | 1 | no -- spelled strings |
| `incant/unitTests:244` (baselineTests, baselineTestsNew) | `whatsIt = #"is what" 'I am talking about';` | string | 1 | no -- a string |
| `incant/pop/printFamilyNew:210` | `n4 = "PN-O" "two";` | SET (xl1) | 2 | no -- its comment says it MUST BECOME `n4 == n2`, a string |
| `incant/pop/exprPinT:81` (C5) | `qr = fId(qa qb);` | SET (xl1) | 2 | **yes** -- its row says intended "a two-member list" |
| `incant/pop/exprPinT:88` (ST1) | `qs = 7; qs = fId(qa qb);` | SET (xl1) | 2 | no -- intended: nothing left behind, qs prints its tag |
| `incant/pop/faceT:34` | `faP1 = faSrc.parenT;` | count | 3 | no -- "want faP1 -- NOT READABLE" (its note, :94: a field with no data) |
| `incant/pop/kant8T:545` | `kOut = k7Self();` | count | 4 | no -- "want 46; a NAME here = the bracket ate the value" |

Since SEQ 313 (47): +2 `incant/lookup` (not in that population), +2 C5/ST1 (rows written since). ⚠ Context, not a
finding: C5's and ST1's `xl1` arrives at opAssign with **binType 0** (through the call's argument carrier) where
printFamilyNew's `n4` arrives with binType 3 -- the carrier hands `=` a node that is not itself the LIST.

**Kant operators that already copy or attach a list (read, trunk sources):**

| operator | method | with a list on the right | reaches |
|---|---|---|---|
| `=` | opAssign / jitAssignNodeRT | `copyListFrom`: clears the target's list, adds each entry (an entry with its own list via `new(entry)`) | **setContent** |
| `+=` | opPlusEQstruct (struct target) | `copyListTo`: each entry added to the target (addGroup copies a parented entry) | addAttribute / addMember |
| `+=` | opPlusEQisSTRING | concatenates the list's printed parts (appendGroup); no list copy | -- |
| `+=` | isCOUNT / isNUMBER / isBUFFER / isSTAK | refuse a LIST argument | -- |
| `+%` `+/` | opAddAttribute / opAddMember | a LIST argument: each item added; otherwise the argument added whole (a copy, `new(group)`, when it already has a parent) | addAttribute / addMember |
| `:%` `:+` | opReplaceAttribute / opReplaceMember | each item of a LIST replaced in, else the argument | `replace` |
| `-=` `*=` `/=` | opMinusEQ / opMultiplyEQ / opDivEQ | the op applied per item; no list copy | -- |
| `+<` | opAddProperty | the argument (copied if parented) onto the property list; its list rides with it | addProperty |
| `+*` | opAddPointer | an attribute POINTING at the argument; nothing copied | -- |
| `:=` | opSetGroup | holds the argument; nothing copied | **setGroup** |
| `<-` | opRebind | `target.group = argument`; nothing copied | **setGroup** |

Not operators, recorded so the list is whole: the `copyOf` command (wraps copyListTo). Whether a `new(group)` copy
carries the source's list by SHARING the body (C18) or by copying it is read from the docs, not measured here.

#### ⚠⚠ setData PARKED (SEQ 324 R0, Tony, 2026-10-09) -- a design decision is owed; NOTHING BUILT

**The proposal on the table, NOT ruled:**

| operator | becomes | does |
|---|---|---|
| `=` | **setData** | copies data only; **CLEARS** the target when the argument has none |
| `<-` | **setContent** | copies content, list included |
| `:=` | setGroup (unchanged) | the holder |

**It opens with a census of every `<-` use** (kant and fixtures): which sites rely on holder/rebind behaviour, and
whether `:=` covers them unchanged. **ST1 stays pinned** -- `7` on trunk since the c4 merge (intended `qs`) -- until then.

### `&&` in an `if` on trunk -- CONTEXT, not a finding (seal 99, Clod, 2026-10-08; kant, trunk binary of seal 99)

Tony's `testListed` (tester) folded three nested ifs into `if op.datA != 0 && result.datA != 0 && target.datA != 0;` and
the clauses "never ran". Measured: **`&&` and `||` are right between plain values** (0/1 flags: 1&&0, 1&&1, 0||1, 0||0 all
correct). **What fails is binding:** with no tiers and right-to-left, the line reads `op.datA != (0 && (...))`, i.e.
`op.datA != 0`, so the body ran with `result` empty (exit 139). `zero == 0 && one == 0` takes its branch the same way;
rows that happen to agree under that reading discriminate nothing. Add seal 86's half: **no short-circuit** --
`fFalse() && g()` runs g (exprPinT S3). Spellings that do NOT work around it today: grouping parens (`r = (a == b) && ...`
fails to parse), and `=`-capturing a comparison (a false comparison leaves a data-less field, which reads its tag and is
truthy, bear-trap 26). Spellings that do: nested ifs, or the 0/1 flag idiom (`fa = 0; if a == b; fa = 1;`). The cure is
the tier work on expr-accum (compareTier above the `&&`/`||` tier); exprPinT's B, U and S rows are its yardstick.

## Step 1 -- what exists, end to end, for one expression

### 1. `a = b + c;`, interpreted

**Grammar, in match order** (`incant/grammar`): `Start StatemenT-+` (:181) -> StatemenT's `Xpress` alternative (:175-180)
-> `Xpress ExpressioN SemI- defer` (:174) -> `ExpressioN Token+` (:142). Each `Token` (:136-141) is `QuotE | NumbeR |
StringXP | TokenXP | Operators`, NumbeR before TokenXP. A name goes through `TokenXP UnaryOPS? ANYorNum^ InvokeArg?` (:135)
-> `ANYorNum` (:132) -> `ANYtoken NamE@`; `=` and `+` match `Operators`. Trace (p1): NamE -> ANYtoken -> ANYorNum ->
TokenXP -> Token for `a`, Operators -> Token for `=`, the same for `b`, `+`, `c`, then ExpressioN (5 kids), SemI, Xpress,
StatemenT.

**How the actions fire.** A term's exit (`exitFromParse`, Generate.rtn:59, or old-road `parse()`) calls
`fireLabelMethod` (GroupItem.twk:710), which calls the rule's `builtinActoR.method(label)` (:732). A `defer` rule under a
deferred ancestor is stashed instead (`fireLab.method = actor; deferred`, :724-726).

**What is built, in order:**
1. **`aCTionTokenXP`** (ruleActions.rtn:976), once per name. Reads `UnaryOPS`, `InvokeArg`, `ANYorNum`, then
   `xpress.clear()` (:984). No InvokeArg and no unary: the `primary` arm, `xpress.group = ANYtoken` (:999-1000).
   p1: `TOKENARM primary primary=a|b|c`.
2. **The label hands up** (`attachLabel`, GroupItem.twk:220). TokenXP -> Token (isTarget) is retagged Token. Token ->
   ExpressioN has `max=100` and the label holds a group, so `dest +% lab.group; lab.clear(); lab.fLAG = true`
   (:280-285): **ExpressioN's list receives the term's GROUP** (the bare field, or a `uxp`), not the TokenXP node. A label
   that is not a group (a bare call) goes in whole (:286).
3. **`aCTionExpressioN`** (ruleActions.rtn:441) is `return interpretXP(xpList)` (:444).
4. **`interpretXP`** (:1398) walks `[a, =, b, +, c]` BACKWARD (section 2) and builds `xl2 = [+, b, c]`, then
   `xl2 = [=, a, xl2(+)]`, each with `method = runOP` (`runShortCircuit` for a `shortCircuit` op) and `invoke = true`
   (:1464-1474); then `xpList.clear(); xpList.group = root` (:1479-1480).
5. **`aCTionXpress`** (:1147): `getLabelGroup("ExpressioN")` is the root; outside a compile it fires
   `ExpressioN.gMethod(ExpressioN)` -- runOP (:1151-1152); under a deferred owner it returns the value (:1154); in a
   compile it parks it (`input.group = ExpressioN`, :1156-1158). Inside an action body the statement fires later, from
   `aCTionBlocK`'s loop.
6. **`aCTionStatemenT`** (:908) records `lastStatement` and clears refusal. It builds nothing.

**Firing: `runOP`** (GroupActions.rtn:981). `op = field[1]`, `target = field[2]`, `arg = field[3]` (:984-987);
`refuseArgRebind` (:989); `followArgument` on both operands (:990-991); a refused statement stops here, interpreted only
(:993-994); `op.instructType && target.isMethod && target.invoke` fires the target (:995); `arg.isMethod && arg.invoke`
fires the arg (:996-997) -- **this is where the inner `+` runs first**; `isVirtual` copies (:1000); `op.hasMembers` ->
`pickKindOP` (:1002-1004); jit seed and slot (:1006, :1008); `measureRuleDispatch` (:1010); then the ladder (:1012-1024):
`op.isOperator` -> `op.operat(arg,target)` (gOp); `op.isMethod` -> `op.method(target)`; otherwise the target decides --
`isRuleTerm` -> `runRule`; `actionType` -> `runAction`; `isMethod` -> `target.method(arg or target)`; else
`refuseUnknownOperator`. gOp/gMethod are bound by `ruleMethod` (GroupActions.rtn:908) from `operateMethod=` /
`ruleMethod=` in incant/setup: `'+' operateMethod=opPlus jitEmitter=jitEmitAdd` (:155), `'=' operateMethod=opAssign`
(:118). `opPlus(c, b)` (Instruct.rtn:931) writes `tempField` and returns it; `opAssign(tempField, a)` (:116) is
`setContent`.

p1 (`pa = pb + pc;`): `RULEDISPATCH pb ... arm=operator`, then `RULEDISPATCH pa ... arm=operator` -- the inner `+` first.

### 2. Where interpretXP walks backward, and why

`while token = xpList.prior(token)` (ruleActions.rtn:1408). Each `[op, target]` pair that arrives takes the finished
RIGHT-hand subtree as its `arg`, so `a OP1 b OP2 c` builds `OP1(a, OP2(b, c))` -- right to left, no precedence. The code
says so in its own warning (*"THE ACCUMULATOR IS THE RIGHT-HAND SIDE HERE, NOT THE LEFT … The loop walks `xpList.prior` --
BACKWARD -- so the term already in `arg` sits further RIGHT in the source"*, ruleActions.interpretXP.dotFold). The rule
it implements is **KANT-43** (docs/kantCorpus.md:2032-2050): *"`a * 10 + b` is `a * (10 + b)`"* -- Tony, 2026-09-04,
*"That is how kant do… I do not want to deal with precedence"*. The dot-fold is the one left-associative exception, by
construction (foldDot, with the chain-fold stack for `a.b.c`). Juxtaposed terms with no operator collect into an `xl1`
list (`isLIST`, :1448-1452).

⚠ **interpretXP's header comment says "build the left-associative runOP tree" (:1394); only the dot-fold is.**

⚠⚠ **MEASURED: KANT-43 IS NOT UNIFORM TODAY.** `InvokeArg` has a `UnaryXP` alternative, `UnaryOPS ANYtoken` (grammar :126,
:131). So a BINARY operator whose spelling is also in the UnaryOPS bin (`-- - ++ @ ! $$ * .`, setup:181), when it follows a
NAME, is taken as that name's InvokeArg: the term takes the `dot-COMPOSED` arm and `handleDot` builds `[op, left, right]`
inside the one term, before interpretXP sees it. Literals are NumbeR tokens, so it never happens to them. Re-run by Clod,
`qa=2 qb=10 qc=3`:

| spelling | arms | reads | right-to-left would be |
|---|---|---|---|
| `qa * qb + qc` | `dot-COMPOSED primary=qa` | **23** (qa*qb first) | 26 |
| `qa - qb + qc` | `dot-COMPOSED primary=qa` | **-5** ((qa-qb)+qc) | -11 |
| `qa + qb - qc` | `dot-COMPOSED primary=qb` | 9 | 9 |
| `2 * 10 + 3` | no TokenXP terms | 26 | 26 |
| `qa / qb + qc` | all `primary` (`/` is not a UnaryOPS spelling) | 0.153846 = 2/13 | 2/13 |
| `qa + qb + qc` | all `primary` | 15 | 15 |

### 3. `result = *block(code);` and `BlocK(code)` -- where the call never happens

TODO.md:483-490 records both as kant acceptance lines, neither working; Tony's attempt is `IncantForms/WorkingOn/tester`
(`block := Grokking["BlocK"]; result = *block(code);`).

**`*block(code)`** (p3, re-run):
1. InvokeArg is Parens -- not a groupList, not fLAG -- so aCTionTokenXP takes the **`call` arm** (:1009-1011):
   `handleCall` (:1255) sets `op = falseResult` (the falsy op is the call marker, :1260) and builds the xpress LIST
   `[falseResult, block, code]` (:1266-1268).
2. Back in aCTionTokenXP, `xpress.invoke = true` (:1012); no arm set `xpress.method`, so `unaryOwed = 1` (:1018-1020).
3. **`handleUnary(xpress, *, ANYtoken)`** (:1022): `*` -> `opFields["deref"]`, builds `uxp = [deref, ANYtoken]` where
   ANYtoken is the bare `block`, not the call, and sets **`xpress.group = uxp`** (:1384-1389). `goto endToken` (:1023)
   skips `if xpress.invoke xpress.method = runOP` (:1024) -- the call node never gets a method.
4. **The line where the chain stops: GroupItem.twk:280-283.** The label now holds a group, so `dest +% lab.group` hands
   ExpressioN the `uxp`, and `lab.clear()` wipes the call list `[falseResult, block, code]`.
5. runOP on `[=, result, uxp]` fires the uxp (`arg.isMethod && arg.invoke`): op `deref` is isMethod -> `opDeref(block)`
   (Instruct.rtn:1609) -> the held field or null (:1625-1626) -- never invoked; then `opAssign` stores it.
   Contrast: handleSubscript rotates `*a[b]` (:1351-1365), and its comment says the rotation is *"gated on `=[` so an
   INVOCATION `*fn(x)` is left alone"* -- the call arm has no rotation.
   p3: `TOKENARM call primary=blk ... unary=*` -> `P3-A star res= res` (a tag echo) and no "PACT RAN"; the same action
   called without the star runs (`PACT RAN arg= hello`). On the jit road (p5) the call is lost the same way (same tree).

**`BlocK(code)`:** the `call` arm, the label goes in whole (:286) with `method = runOP`; runOP: op `falseResult`, target
`BlocK` is a rule term -> `runRule` (:1030) -> `driveStep` (:221). driveStep pushes **the field it was handed**
(`pushInput(field)`, :258; `atRuleMark = text`, GroupRules.twk:331) and unwraps the holder only one line later (:270-271),
so with `src := pSrc; BlocK(src);` **it drives the holder's own name text, "pSrc"** (p3 re-run: `MARKARM drive len=4
text=[pSrc]`, `P3-D pz= 0`). Handed the source field itself (`BlocK(pSrc)` inside an action), the body runs (p3c:
`text=[{ pz = 7; }]`, `P3-G rc= 7 pz= 7`). A top-level `tb = BlocK(pSrc)` stored nothing (p3c). The name `BlocK` resolves
to a separate instance each time it is written -- same body, its own rStuff (p3b: three nodes, one body).

### 4. Unary operators

**aCTionTokenXP's arms** (ruleActions.rtn:976-1027): a leading `.5` is refused (:987); no InvokeArg + a unary ->
`unary-only` (:993) -> handleUnary; no InvokeArg, no unary, ANYtoken in groupFields -> `dot-LEADING` (:995-997); with
InvokeArg: `.groupList` -> `dot-COMPOSED` -> handleDot (:1002); `.fLAG` -> `subscript` -> handleSubscript (:1006); else
`call` -> handleCall (:1009). **If an arm set `xpress.method` (a rotation finished the term), the unary is not applied
again (:1013-1020); otherwise handleUnary runs (:1021-1023).**

**handleUnary** (:1375-1391): `-` -> `opFields["negate"]` (setup:106, `opUnaryMinus`); `*` -> `opFields["deref"]`
(setup:107, `opDeref`); every other unary keeps its own entry -- `!` opNOT (:162), `++` opPlusPlus (:150), `--`
opMinusMinus (:137), `@` opLastREF, `$$` opDebug. All become `uxp = [op, ANYtoken]`, runOP, invoke, set as
`xpress.group`. The binary `-`/`*` slots (opMinus/opMultiply, with jit emitters) are separate entries.

**The star rotation (starDotRotation).** handleDot (:1308-1325): when `unaryIsAccess(unary)` (the `accessClass`
attribute, setup:157) and the op is `.`, it builds `[., uxp[deref, ANYtoken], arg]` -> `(*a).b`. Any other unary with a
composed op builds a separate `xp` returned as a swap and wrapped by handleUnary -> `-(a.b)`. handleSubscript does the same
for `=[`. A call is not rotated. A dot's right operand is re-minted as a data-less name unless it is a groupFields entry
(:1304-1307); `a.*b` is refused in interpretXP (`refuseDotUnaryRight`, :1524).

**At run time** runOP(uxp): op is isUnary + isMethod -> `op.method(target)` (GroupActions.rtn:1013). `opUnaryMinus`
(Instruct.rtn:1650) `tempField = 0 - operand`; `opNOT` (:892) trueResult if falsy, else **null**; `opDeref` (:1609) group
or null; `opPlusPlus` (:1140) / `opMinusMinus` (:753) work **in place** -- the iterator arm steps `result.group` and
`lastREF`, the scalar arm refuses a field with no data ("zero is not absent") and bumps gCount.

p4 (Clod's re-run agrees on the arms):

| statement | arm | result |
|---|---|---|
| `x1 = -py;` | `unary-only ... unary=-` | -5 |
| `x2 = !py;` | `unary-only ... unary=!` | tag echo -- opNOT returned null and `=` cleared x2 |
| `pp := pTarget; x3 = *pp;` | `unary-only ... unary=*` | TGT |
| `++cur;` / `--cur;` | `unary-only ... unary=++` / `--` | 2 / 1 |
| `ph := pRoot; x6 := *ph.pMid;` | `dot-COMPOSED primary=ph ... unary=*` | MIDVAL -- `(*ph).pMid` |
| `x7 := *ph["pMid"];` | `subscript primary=ph ... unary=*` | MIDVAL |

⚠ **`*a.b` is ONE term today** (dot-COMPOSED with `unary=*`, rotated to `(*a).b`). CLAUDE.md bear-trap #48 and
docs/unaryPlacement.md said it was two terms associating to `*(a.b)`; both carry a dated correction now (2026-10-06).

⚠⚠ **BINDING, RULED (Tony, 2026-10-06, R1): the 10-05 ruling `*a.b = (*a).b` stands, made UNIFORM. A prefix unary binds
to its NAME first, then the postfixes (`.`, call, subscript) apply in order. So `*block(code)` is `(*block)(code)`.** This
supersedes SEQ 218's kibitz that "postfix binds tighter than prefix". Today the subscript and dot rotations already give
`(*a)[i]` and `(*a).b`; the call arm is the one that does not (section 3).
⚠⚠ **NARROWED BY TONY, 2026-12-16 (seal 615): ONLY `*` BINDS ITS NAME FIRST. Every other prefix takes the whole operand, postfixes included: `++x.y` bumps y, `-x.y` is -(x.y), `@x.y` is @ of y.** The old road reads so today; the new road does before a subscript or a call, not before a dot (DOCKETED, Topics/kant).

### 5. The jit emit path

**Entry:** `testing(action)` (Commands.rtn:567) -> `jitRunAction` (jitEmitters.rtn:2968) -> `jitBuildFunction` (:130):
`ruler->jitting = 1` (:243), `processCode` (:254) builds the same trees, the frame prologue, then `jitExecBlock` (:2104)
runs `BlocK.gMethod(BlocK)` -> aCTionBlocK -> each Xpress -> runOP **under jitting**; `jitting = 0` (:326). It is
emit-on-walk: the tree executes and each op's jitting gate emits IR.

**runOP under jitting, in order:** the refused check is skipped (:993-994); inner nodes fire first through the same
`arg.method(arg)` (:997); `op.hasMembers` -> `jitEmitOpFire(op,arg,target)` (:1003; jitEmitters.rtn:878, a call to
`jitOpFireRT` :866 that runs pickKindOP and gOp at run time); `op.isOperator || op.isUnary` -> `jitSeedOperands`
(:1006, :397) -> `jitSeedLiteral` / `jitSeedField`; `jitSlotTaken(op)` (:413) -> `op.gJitEmitter(arg,target)` (:1008) --
slots installed by `jitEmitter=` (setup: `+ - * /` and the compares); a unary op carrying a slot is refused and counted
(`gJitSlotUnaryRefused`); then the ordinary ladder, each op with its own gate: opAssign -> `jitEmitAssign`, opUnaryMinus ->
`jitEmitUnary(jitNeg)`, opPlusPlus/MinusMinus -> `jitEmitUnary(jitInc/jitDec)` or `jitEmitIterStep(Back)`, opDeref ->
`jitEmitDeref` (a call to `jitDerefRT`, published on `gJitResultNode`, `jitDegrade` if it fails), opDot -> `jitEmitDot`,
a rule target -> `jitEmitTermCall` (re-runs runOP at run time, :970), an action target -> runAction's jitting arm
(`jitEmitSelfCall`, or `jitInlinePush` / processAction / `jitInlinePop`, GroupActions.rtn:947-956). Short circuit:
`runShortCircuit` -> `jitEmitShortCircuit(field)` (jitEmitters.rtn:1902): left, `jitScBegin`, right, `jitScEnd`.

p5 (testing): `ja = jb + jc` -> 5 (one slot, jitEmitAdd); `jx = -jy` -> -5; `++jcur` -> 2 (`PPWRITE ... jitting=1`);
`jr2 = *jq(jArg)` -> the call is lost, as interpreted. ⚠ **jitEmitUnary's header comment says "not wired yet … no gate
currently reaches opPlusPlus/opMinusMinus under jitting"; p5 shows it reached -- stale.** Not run: jitEmitOpFire,
jitEmitShortCircuit, jitEmitDot, jitEmitTermCall (read, not run).

### A. The instruction node

**Shared facts.** `field[n]` is `get(int)`: it walks from `firstInList` in insertion order and ignores attribute vs member
(GroupItem.twk:782). `addGroup` copies a node that already has a parent (`if group.parent group = new(group)`, :129), and
the copy shares the body -- so an operator, `falseResult` or a registered field lands in a slot as a fresh GroupItem over
the original's body (inferred), and `invoke` (a body flag) is shared with it.

**Builders:**

| site | node | how | entries, in order | missing slot? | method / invoke |
|---|---|---|---|---|---|
| aCTionTokenXP primary :998-1000 (and the `.5` refusal :987) | xpress | -- | none: `xpress.group = ANYtoken` | n/a | none |
| handleDot, no InvokeArg :1285-1291 | xpress | `+%` | `.`, ANYtoken | **no 3rd** (opDot then uses `lastREF`) | invoke; runOP at :1024. Only a bare groupFields name reaches it |
| handleDot composed :1334-1337 | xpress | `+%` | op = InvokeArg first, ANYtoken, arg = InvokeArg last (re-minted for `.`) | 3 | invoke :1012, runOP :1024; op can be any UnaryOPS entry |
| handleDot, access unary + `.` :1313-1325 | uxp + xpress | `+%` | uxp `[deref, ANYtoken]`; xpress `[., uxp, arg]` | uxp: no 3rd | both runOP + invoke |
| handleDot, other unary :1327-1333 | xp | `+%` | op, ANYtoken, arg | 3 | runOP + invoke; returned as a swap, wrapped by handleUnary |
| handleSubscript :1366-1369 | xpress | `+%` | `=[`, ANYtoken, arg | 3 | invoke, runOP |
| handleSubscript, access unary :1354-1365 | uxp + xpress | `+%` | uxp `[deref, ANYtoken]`; xpress `[=[, uxp, arg]` | uxp: no 3rd | set here |
| handleCall :1255-1270 | xpress | `+%` | **`falseResult`** (the op), ANYtoken, arg | **empty `()`: no 3rd** | invoke, runOP |
| handleUnary :1375-1391 | uxp | `+%` | op, ANYtoken | **never a 3rd** | runOP + invoke; `xpress.group = uxp` |
| foldDot plain :1240-1247 | xdot | `+%` | `.`, left, right | 3 | runOP + invoke |
| foldDot chain :1218-1239 | xdot x2 | `+%` | lower `[op, left, operand[2]]`; upper `[operand first, lower, operand last]` | 3 | runOP + invoke |
| interpretXP :1464-1474 | xl2 | `+=` | op, target, arg | always 3 | runShortCircuit if `shortCircuit`, else runOP; invoke |
| interpretXP :1448-1452 | xl1 | `+=` | juxtaposed terms, collected backward | -- | **not an instruction node** (no method); `binType=3`; can sit in an xl2's arg slot |

**A mixed shape (read, not run):** a non-access unary on a call or plain subscript (`!f(x)`, `-a[1]`): handleCall has
already added three attributes and set invoke, no method is set, handleUnary then sets `xpress.group = uxp` over the
primary and `goto endToken` skips the runOP bind -- the xpress keeps `[op, target, arg]` AND a group, invoke = 1, no method.
`*block(code)` (section 3) is this shape, which is why the call list is what `lab.clear()` wipes.

**Readers:**

| reader | where | reads | assumes |
|---|---|---|---|
| runOP | GroupActions.rtn:981-1026 | [1] op, [2] target, [3] arg | op and target non-null (`op.instructType`, `target.isMethod` read unguarded, :995); arg may be null; a call (op falseResult) reaches the `target.isMethod` arm, where `if !arg arg = target` (:1022) |
| runShortCircuit | :1041-1060 | [1] [2] [3] | target unguarded; arg guarded |
| jitEmitShortCircuit | jitEmitters.rtn:1902-1934 | [1] [2] [3] | target AND arg unguarded (xl2 always has both) |
| jitEmitTermCall / jitTermCallRT | :977 / :970 | the node by address | re-runs runOP on it at run time |
| jitEmitOpFire / jitOpFireRT | :878 / :866 | op, arg, target as runOP passes them | null operands fall back to `gJitResultNode`, else degrade |
| gJitEmitter slot emitters | runOP :1008 | the operands | unary ops refused at the fork, so a 2-slot uxp never reaches a binary emitter |
| foldDot | ruleActions.rtn:1204-1226 | `dotUxp` first/last; operand first, [2], last when `listLength == 3` | dotUxp is a 2-slot uxp; splices only when the inner first entry is the `.` |
| handleDot | :1292-1295 | InvokeArg first/last | a 2-entry UnaryXP label, not an instruction node |
| isDotUxp / refuseDotUnaryRight | :1494-1505 / :1524-1552 | `tag eq "uxp"`, `firstInList` | first entry is the `.` |
| interpretXP | :1405-1477 | the ExpressioN label list (`listLength`, `firstInList`, `prior`, `registry == opFields`) | the list, not instruction nodes |
| aCTionTokenXP | :1020, :1024 | `xpress.method`, `xpress.invoke` | -- |
| opDot | Instruct.rtn:332 | operands; `!argument` -> lastREF (:341-346); case 11 reads `invoke` (:379) | -- |
| callers that fire `node.gMethod(node)` | aCTionXpress :1151, aCTionIF :550, loopCondition :386-391, aCTionBrancH :105, appendPrintXP :1178, aCTionPrinT's jit arm :730, jitEmitGIF | the node's method | no slot reads |
| generic walkers | labelTree / labelSpans (measure), showTree (genParse), dumpField, jitPrintProbe, jitPrintList (`prior()` over an xl1) | the whole list | no positional assumption |

**Who reads `invoke`:** runOP (:995, :997), runShortCircuit (:1051, :1057), jitEmitShortCircuit (:1910, :1926),
aCTionTokenXP (:1024), opDot case 11 (Instruct.rtn:379). interpretXP also WRITES it on an operand that has `actionType ||
instructType` (:1456) -- the shared body flag (inferred).

### B. The tag's first letter

**As an OPCODE (a switch or compare on the first character):**

| site | node | decides |
|---|---|---|
| processFlags, Commands.rtn:416-453 | `command = item.tag` (read before the `if item` null check) | sets a flag on `target` (`item.parent` if `fLAG`, else item) or on the ruler -- letters below |
| processFlags' `s` arm, :447 | first char of `item.TEXT` == `d` | sort descending, else ascending |
| ruleMethod, GroupActions.rtn:917 | the define-attribute instance | `r` (`ruleMethod`) -> `parent.setMethod`, instructType 1; anything else (`operateMethod`) -> `setOperat`, instructType 2 |
| makeDataType, GroupActions.rtn:469-492 (via setInternalType, Commands.rtn:510) | the attribute instance | `b` buffer (by string) else bitmap; `f` file; `r` regex; `s` stack (setup:25, 27, 44, 66, 78) |
| aCTionBrancH, ruleActions.rtn:112-121 | the BrancheS bin label (its tag is the keyword) | `b`/`c`/`r` -> branchKind 1/2/3; under jit `c` -> jitEmitContinue, `r` -> the return path |

**processFlags' letters, and the spellings that depend on them:** `n` noPrint (`noPrint`); `M` addingMembers (`MEMBERs`);
`D` toggles `defining` (`DEFINing`); `P` `isPRINTING` (`PRINTing`); `v` isVirtual (`virtual`); `b` isBIN + a new guardSet
(`bin`); `c` isCondition (`condition`); `d` deferred (`defer`); `e` prints "Exiting parse" and exits (`exit`); `f`
notifyFail (`fail`); `i` by full string -- isIndexed / isList / isRule (`index`, `isList`, `isRule`); `m` -- `macro` ->
isMacro, any other m-word -> mergeOn (`macro`, `merge`); `s` sort (`sort`); `T` tokened (`TOKENize`); `t` tokened (no
spelling found); `u` isUnary (`unary`); **`B` has no case** -> `processFlag: invalid argument` (`BLOCKing`, setup:26 --
unused in the grammar now, so probably never fired, inferred). Which node's tag is switched on depends on the path: a
define attribute's own tag; a parse action's node (MEMBERs, DEFINing, PRINTing); and a command call through runOP's
`target.isMethod` arm, where `item` is the ARGUMENT if there is one -- so the switch runs on the argument's tag (inferred).

**As a GUARD CHARACTER:**

| site | what |
|---|---|
| addGroup, GroupItem.twk:137-142 | a node with `binType` (bin, class, list, registry) adds `*group.tag` to its guardSet. That includes bin members, registry entries, and **`xl1` juxtaposition lists** (isLIST gives binType 3) (inferred) |
| makeRegistry, :1113-1117 | the first character of every existing member |
| ensureGuard, :595-597 | an opFields node, or one with no data and no list, guards on its own tag's first character (`negate` -> `n`, inferred) |
| ensureGuard, :620 | `set(*tag)` -- **unreachable** (:595 already took `!data && !groupList`, inferred) |
| ensureGuard, :625 | a bin rule takes each member's first character |
| readers | `get(String)` :770 and `getFromList` :890 refuse a name whose first character is not in a guarded bin's set; `checkGuard` (RuleStuff.twk:49) tests the input character |

Not tag reads (excluded): resolveName's `alphaSet` test on a name (ruleActions.rtn:1642), loadDirectory's filename
characters, ensureGuard's data-text first char (:618), and the shortcut, modifier and escape strings.

### Stale text found along the way (recorded, not fixed)

- interpretXP's header (ruleActions.rtn:1394) says "left-associative"; only the dot-fold is.
- CLAUDE.md #48 and docs/unaryPlacement.md say `*a.b` is two terms; it is one, `(*a).b`.
- jitEmitUnary's header says no gate reaches opPlusPlus/opMinusMinus under jitting; one does.
- KANT-43 (docs/kantCorpus.md) states uniform right-to-left; the UnaryOPS-spelled binary operators are absorbed left.

## Step 2 -- probes (2026-10-06, read-only; Tony leads the design, R0)

**R2, the direction under study (NOT ruled):** left to right, arithmetic folded strictly left to right, with a few tiers
by split rather than a precedence engine -- assignment, comparison, and possibly short-circuit. Nothing was built; every
probe ran in the scratchpad (`scratchpad/expr3/`), the tree untouched.

### P1 -- arm stability: does an expression node take two different arms in runOP across fires?

**How:** every `incant/pop` and `incant/pop/jit` fixture (198 run; 1 has no `Start();` and was skipped) was copied to the
scratchpad with `traceParse();` inserted after `Start();`, run under a 60 s alarm, and every `RULEDISPATCH` line kept:
**480,524 dispatches**. ⚠ **Instrument limit, named:** `measureRuleDispatch` prints the TARGET's address, not the
instruction node's, so a "node" here is (fixture, target address) -- **30,952 of them**; and its `arm=` string RE-DERIVES
runOP's ladder (it does not see `hasMembers`/pickKindOP, the refused or null early returns, or the virtual copy). The
instruction node's own identity would need a tap, which R0 rules out today.

| arms seen | dispatches |
|---|---|
| runRule | 278,552 |
| operator | 119,807 |
| opMethod | 49,269 |
| method | 24,474 |
| runAction | 8,412 |
| NONE | 10 (the refusal fixtures: argRetiredT, leafLabelT, opPrefixT x5, opRoadT, testPrecedence) |

- **Targets that switch between the TARGET-decided arms (runRule / runAction / method): ZERO.**
- **1,766 targets take two OP-decided arms** -- every one `operator` + `opMethod` (one also `runRule`: anyOrNumT's
  ANYorNum). That is the signature of **two different instructions sharing one target** (a unary op and a binary op on the
  same holder, e.g. `*cur` and `x := cur`), which this instrument cannot tell from one instruction switching. An
  instruction's op slot is built once, so its op-decided arm can only change if the op node's own kind changes (inferred).
- **The target's state DOES change between fires, without changing its arm:** `actionType` 2 -> 1 (97 targets -- coded
  becoming action: generateParse 42, walkRules 9, compileRules 9 ...), `actionType` 0 -> 2 (7) and 0 -> 1 (4),
  `hasNewParse` 0 -> 1 (7 -- parser() installing), `isMethod` 0 -> 1 (7). So a design that fixes the dispatch kind at build
  time is consistent with every arm the fleet took, but the kind's DETAILS (which action road, an installed parse) move
  after build.

### P2 -- left-to-right census

**How:** a scratch census (`census.py`) over the live region (above the first column-0 `stop();`/`bail();`) of every kant
file under `incant/` and `IncantForms/WorkingOn/`, excluding the grammar and the data registries (designDocs, decoder,
jigcorpus); comments and string literals stripped; print/cerr/cout statements skipped; each statement split at its first
assignment operator; parenthesised groups, calls and subscripts treated as one operand; `.` joined into its operand.
Each expression with two or more binary operators was evaluated three ways with random operand values: **strict left to
right**, **strict right to left** (KANT-43 as written), and **today** (right to left after the measured absorption -- a
NAME followed by `-` or `*` and another NAME folds first; a number is not absorbed: `qa*3+2` = 25, `qa*qb-qb` = 40,
`qa-qb-qb` = -15, all measured). **Control (H11):** an independent line grep for code-shaped lines with two binary
operators returned the same real population (its other hits were two statements on one line, a unary `*` counted as
binary, grammar modifiers and paths). Static and approximate: each textual site counts once however often it runs.

**12 expressions in kant have two or more binary operators. 9 mix kinds.** By file:

| file | expression | ops | changes under strict left vs TODAY? |
|---|---|---|---|
| incant/pop/jit/jitAttrPop:69 | `bgBaked = bgSpec * 3 + 2` | `* +` | **YES**: today `bgSpec * (3+2)` = 25, left 17. **Pinned by jitLadder rung JA (25 / 75 / 125, bgBaked 25)**, and the fixture's own comment already says 17 |
| incant/pop/jit/jitAttrPop:70 | `layoutTotal = layoutTotal + bgBaked * applyScale` | `+ *` | **YES**: today `bgBaked*applyScale` is absorbed, then added; left would be `(layoutTotal+bgBaked)*applyScale`. Same rung |
| incant/utilities:67, 70, 72, 75 | `goodToGo = x > px && x < pxw` (and the `xw`, `y`, `yh` forms) | `> && <` | **YES** -- and see P3: today this reads `x > (px && (x < pxw))`, strict left `((x > px) && x) < pxw`; neither is the intended `(x > px) && (x < pxw)` |
| incant/utilities:302 | `if across > 0 \|\| down > 0` | `> \|\| >` | **YES** -- same shape |
| incant/utilities:253, 263 | `width = width * sideRoom / 100` (and height) | `* /` | no: today absorbs `width*sideRoom` first, which IS the left fold (strict right to left would differ) |
| incant/utilities:117 | `if !length \|\| grup IN listed` | `\|\| IN` | not evaluated (IN) |

Same kind, no change: `incant/pop/connectiveT` (`&&` x4 over calls), `incant/probes/subscriptShapes` (`+ +`).
**Total: 7 sites in 3 files change value under a strict left fold** -- 2 of them pinned by a fleet rung (jitLadder JA),
5 in incant/utilities (a display-bounds helper; no fleet row found reading it -- inferred from the census of fixtures).

### P3 -- tier census

| candidate tier | sites | where |
|---|---|---|
| (a) comparison mixed with arithmetic in one expression | **0** | none in live kant |
| (b) `&&` / `\|\|` mixed with comparison | **6** | incant/utilities:67, 70, 72, 75 (`> && <`), :302 (`> \|\| >`), :117 (`\|\| IN`) |
| assignment over a compound right side | every assignment above; today's right-to-left already puts `=` last because it is leftmost | -- |

⚠ **What (b) shows about today, recorded and not ruled:** with no tiers, the five `utilities` comparisons combine as
`x > (px && (x < pxw))` under today's right-to-left, and as `((x > px) && x) < pxw` under a strict left fold -- **neither
direction alone gives the reading the code was written for; a comparison tier above the short-circuit one does.**

## Ruling A -- where the new road's names live (Tony, 2026-11-01, SEQ 502 R0)

**A name the new road meets inside an action body that resolves to nothing becomes a local of that action, created when
the action is built, once.** It is the same set the old road creates through `aCTionNamE` (`resolveName`,
`ruleActions.rtn`) and the frame bracket (`saveLocalFields` / `restoreLocalFields`) saves.

It stands beside the 2026-09-27 ruling that **an action body's names become locals at COMPILE time, once** -- recorded in
that day's seal (`docs/wakeup.md`, "Tony's rulings recorded") and not in this file before today. Ruling A is that ruling
carried to the new road. Rung 5's measurement that asked for it: TODO, SEQ 498.

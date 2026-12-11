# A non-zero exit when a run is abandoned or refused: the count

SEQ 866 (assigned by Clod), 2026-12-11, kant. Clay's GO 2 of that morning. RULED that kant shall do it (Tony, theBar
2026-12-11); this is the read-only count before any build. Nothing on trunk changed. It ends with four rulings for Tony.

**In one line:** exiting non-zero for an ABANDONED run moves 11 fleet rows and is ready to build; exiting non-zero for a
refusal moves 7 more rows if "standing" means the last statement, and 476 more (487 in all) if it means any refusal
in the run.

## How it was measured (kant; a scratch clone of the three repos outside Dropbox, trunk at 725095ea)

The clone was proven first: a bare retok there equals the committed generated files, canary 499. Then an experimental
binary: three counters at `refusalNote` (the one place every REFUSED and ABANDONED line is noted) and at the top-level
statement's end (`aCTionStatemenT`), and an exit hook switched by an environment variable. Switched off it only writes a
census line per run. Three modes: **a** (exit 3 if the run was abandoned), **last** (a, and exit 4 if the last top-level
statement that finished had refused), **any** (a, and exit 4 if any refusal was noted in the run).

Control: with the switch off, every instrument in the clone read exactly as trunk (pop.sh 4453 green and the same 63 red
rows by name, formsPop 813 and F-149, ladder 236, printPop 9, decodePop 22, ddPop 5 / 1, frontier as its capture). So
whatever moved under a mode, the mode moved it.

## The census (switch off: what the 2,557 kant runs the instruments make are today)

| | runs | distinct files |
|---|---|---|
| all runs | 2557 | 1837 |
| end ABANDONED | 58 | 48 |
| at least one refusal noted | 665 | 542 |
| last top-level statement refused (abandoned ones aside) | 25 | 18 |

27 of the 58 abandoned runs are fleet fixtures made to abandon. The other 31 are files a sweep hands to kant as if they
were programs (libraries, forms, a png, the parked notes); no row reads their exit status.

## What moves, by mode

| instrument | a | last | any |
|---|---|---|---|
| pop.sh (4453 green) | 11 rows | 18 rows (the 11 and 7) | 471 rows, 130 fixtures |
| formsPop (813 green) | 0 | 0 | 15 rows, 9 fixtures |
| jit ladder (236 green) | 0 | 0 | 1 row (JXD-5), and the ladder fails |
| printPop, decodePop, ddPop, frontier | 0 | 0 | 0 |
| fixitNag's repro lines | 1 (showInWhileLoop) | 2 (and termValueNeverEqual) | 10 |
| dirCheck | runs no kant: cannot move | | |

**Mode a, the 11 rows, all of them rows that pin "exit 0" on purpose** (their labels say so: "an abandoned file is
silent to the shell"): abandonPlainT, defineNotEndedF4, F6, F8 and I, truncT, truncLitT, ruleThisTopT, kwExprT KO-1,
quoteNatT qnHi, and "top-level failed statement runs". Each becomes "exit 3" and its sentence turns round.

**Mode last, 7 more:** the "runs" rows of actionLocalT, anyOrNumT, opPrefixT, opRoadT, parseClass, iterT1 and iterT1m.
Each ends on a statement that refuses and has no stop() after a good one.

**Mode any:** every moved row I read pins an exit status one way or another ("runs (exit 4)", "x4" inside a pinned
value, "exit / sentinel"). No row moved for another reason: output is unchanged, only the status. pop.sh by fixture:
prefixOpT (176), notBuiltT (25), ruleResultT (22), ifElseShapeT (12), refusedCondT (11), staleTempT (10), chainCmpT 
(10), topLevelT (8), instructTargetT (8), ruleIfT (6), ruleForT (6), quoteNatT (6), kwExprT (6), iterOpT (6), forOpT 
(6), arrowRetiredT (6), arrowExprT (5), kindResolveT (4), ifOpT (4), whileOpT (3), oldRoad (3), doOpT (3), warmupT 
(2), unaryNatT (2), termCountT (2), sureKindT (2), ruleExprT (2), ruleDoorT (2), queryT (2), newJitCallT (2), 
kantSlotT (2), kantJitWalkT (2), kantJitCallT (2), jitInlineBindT (2), jitCursorLifeT (2), itRT (2), itBackRT (2), 
callTruthT (2), argRoadsT (2), valueTargetT (1), undefCallT (1), unaryNoTargetT (1), unaryClassT (1), truncT (1), 
truncLitT (1), trigDO (1), traitFlagsT (1), top-level (1), tokJitT (1), testPrecedence (1), testerChainT (1), 
takesTwoT (1), sweepT (1), stringPointerT (1), storeT (1), stopPreT (1), stmtRejT (1), starIdiomT (1), starDotNullT 
(1), spacingT (1), site1RoadsT (1), setFlagTopT (1), sentinelT (1), searchAtBuild (1), ruleThisTopT (1), refuseScopeT 
(1), refusalEndsT (1), putBackT (1), postfixT (1), pointerT (1), percentT (1), pass1SeqT (1), parserCoverage.target 
(1), parseClass (1), opRoadT (1), opPrefixT (1), opLenT (1), notifyT (1), newRoadMarkT (1), newRoadMarkNoKgT (1), 
newJitIfUnsetT (1), modSeamT (1), methodWriteT (1), memberLitT (1), loneOpT (1), lineNoT (1), kantJitArgT (1), 
jitValueTargetT (1), jitRefuseScopeT (1), jitParseRefuseT (1), iterT1m (1), iterT1 (1), iterT (1), iterRefuseT (1), 
irDoor (1), ifT (1), holdCallT (1), holdCallJitT (1), groupRefuseT (1), forMembersT (1), flagRetiredT (1), flagNearT 
(1), flagAttrT (1), fireSeatT (1), exprPinT (1), emptyCallT (1), doWhileNameT (1), dotNumT (1), dotChainT (1), 
directives (1), defineRefuseT (1), defineRefT (1), defineNotEndedT (1), defineNotEndedI (1), defineNotEndedF8 (1), 
defineNotEndedF6 (1), defineNotEndedF4 (1), defineKeepT (1), compileFloorT (1), codeBraceT (1), branchT (1), 
branchOpT (1), baselineTestsNew (1), argRetiredT (1), argBindT (1), anyOrNumT (1), actorOrderT (1), actionLocalT (1), 
abandonT (1), abandonPlainT (1), 
formsPop: envT (2), pourT (2), stashT (2), refusalsT, jitDoorNoJitterT, montyShow7cT, montyShow7cOldT,
montyShowRefuseT, montyShowRefuseOldT, and the degrade-count row.

## What the scripts do with a status

No script treats non-zero as fatal for itself: each run's status is captured and compared in a row. pop.sh names `$?`
on 434 lines, formsPop 95, the ladder 26. The helpers `run1` / `check ... 0 $?` are the "runs" rows; the newer rows pin
the status inside a value (`x0`). So a build's work in the fleet is re-pinning rows, not repairing scripts.

## Not counted, and why

- A crash (139, 138) is already non-zero and is not touched.
- Exits from a window closing (Layout.twk, GUI/) went through the same hook; no instrument closes a window.
- The exit hook is the experiment's shortcut. A build would set the status where the run ends: stop() and main's end.
- A refusal the jit's emit walk does not announce is not noted, so not counted (it is announced at run time instead).
- kant's own `print "REFUSED ..."` lines are noted as refusals (Instruct.rtn:273), so a fixture printing that word counts.

## For Tony: four rulings, and my call on each

1. **One exit code or two?** My call: two. 3 when the run ended ABANDONED, 4 when it ran to its end with a refusal;
   abandoned wins when both. (2 is already "could not open the file".) A tool then knows whether the rest of the file
   was read at all, which is the first thing it needs.
2. **What does "standing" mean?** My call: ANY refusal in the run. "The last statement refused" is cheap (7 rows) and
   wrong for the customer it serves: one good print after the refusal hides it, and a file always ends with a good
   stop() or print. A refusal means a statement did not do what it said; the run's status should say so wherever it was.
3. **Where does a fixture that refuses on purpose say so?** My call: in its ROW, not in the fixture. The row's pin
   changes from exit 0 to exit 4, and then the row also asserts that the refusal happened, which it does not today.
   I would not add a kant spelling that turns the status back to 0: it is the first thing a newcomer would copy to
   make a red run green. (If kant programs are later to handle their own refusals and exit clean, that is its own
   ruling: a call that says "I have dealt with them", after rEFUSALs is readable enough to deal with them.)
4. **One stroke or two?** My call: two. First ABANDONED alone (11 rows and one nag line, an hour). Then refusals (476
   more rows, in about 140 fixtures, the ladder's JXD-5 among them; the re-pin is by rule, exit 0 to exit 4 where the fixture
   refuses, and each fixture's count is in this file's table to check it against).

The experiment lives only in the scratch clone and is not kept.

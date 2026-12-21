# The IF word experiment (2026-12-21)

Bar talk made into runs, all in scratch; the shared tree was not touched. Chati wrote the kant and the private
build; Clod ran it under the C++ jitter and the kant jitter; Clay wrote the criteria and the spelling. Nothing here
is ruled. The turns: theBar, 2026-12-20 evening (CHATI, two) and 2026-12-21 (CLAY, CHATI, CLAY, CLOD).
Chati's files: `~/Documents/Codex/2026-12-18/i-restarted-you-read-thebar-it/outputs/` (IF-FOR-experiment.zip,
IF-FOR-results.txt). Clod's four scratch lines: GroupRules.mm (generated) 9055, 9607, 9895; incant/kantJitter 331.

## The question

The rules already build if, for and while as a word and its operands (ran, chainSpans):
`ifThen opArms [test] [seq] [seq]`, `forLoop opArms cursor source [bodySeq]`, `whileLoop opArms [test] [bodySeq]`.
Give IF a second spelling (whenTest) that builds a second word (chooseArm) with the same method (opIf). Can the
entry alone tell every reader what the word does, with no second name test anywhere?

## What ran

- **The first trip, the interpreter.** A second word inside a loop, its arm holding a break and one more statement:
  yes 1, no 3 where if gives 1 and 1, exit 0. ownStatement walks through ifThen by name; it missed chooseArm, so
  the arm's plain seq caught the break and the loop never heard it. Cured by one mark on the entry (passesLoop,
  Chati's temporary name): 102 runs agree (17 cases, two spellings, three ways of running), nested loops too.
- **The second trip, the C++ jitter.** The same word in a compiled while, with a break: no line printed at all,
  exit 0. jitWalkBranches looks for a break by the name ifThen. Cured the same way (ran).
- **Native.** With the kind pass (krShape) and jitWalkStmt asking the entry, the second word compiles as if does:
  marks 1 1 1 0, walked 10, handed 0, native 10. Today's emitter, no new code (ran).
- **Not done.** Test 3, the full pop on a patched build: it wants a clone and an order.

## Where IF is known by name today (read)

| place | what it asks | a second name, uncured |
|---|---|---|
| Instruct.rtn loopOwnsBody / ownStatement | is this block under a loop | a break caught too soon (ran) |
| jitEmitters.rtn jitWalkBranches | is there a break inside | the action ends silently (ran) |
| jitEmitters.rtn jitScanArmsChain | which locals an arm writes | not tripped in one case; not proven safe |
| jitEmitters.rtn jitWalkStmt | is this the native if | handed back, right answer, safe |
| incant/kantJitter krShape | which kind of statement | a plain statement, right answer, safe |

## What each reader wants, as Clod read it

- **The break walk:** does the word take a body, and does it run it once or again.
- **The write scan:** which operands are taken now and which later (a write under a later may not happen), and
  which is a holder the word writes itself (a for's cursor gets no slot).
- **The kind pass:** the shape. `takes="now later later?" runs=once` is the if; `takes="now later" runs=again` the
  while; `takes="later now" runs=again` the do.
- **The native emitter:** the shape is not enough. It bakes in how opIf chooses (true takes the first body); an
  "unless" of the same shape would compile wrong. Clod's lean: the emitter asks the method, ruleMethod=opIf.

## Corrections made on the way

- **The plain block catches a break.** Clay said only C's switch runs once and catches. Wrong: kant's own block
  catches a break when no loop is around it (ruled, SEQ 516); under a loop it is renamed bodySeq, which passes.
- **ownsBody is one fact.** Nothing is copied; ownsBody renames each block the loop owns from seq to bodySeq. But
  "a break stops here" is said in three places: the rename, the loop's method (opWhile clears the signal), and the
  jitter (by name).

## Cost (Clod, after the runs)

The IF half: four conditions in C++ and one line of kant. The whole (if, while, do, the for cursor, setup reading
takes= and runs= into marks, a refusal for a word that takes a body and does not say runs): about forty lines of
C++ and a dozen of kant, no new machinery. The work is the rows, with the two reds as controls: Chati's 1 and 3,
and Clod's B1 that prints nothing.

## Still a new idea

- **for** is handed over whole by the C++ walk and not built by the kant jitter; a second for word loses nothing.
- **A word whose method is kant** has no emitter, and a kant action still cannot run a body and learn how it ended.
- **A hand-back gives no reason**, only a count in a witness line.
- **Clod's lean, not costed:** drop the rename. If a block asked, when it runs, whether a loop is around it, there
  would be no bodySeq and no walk for a new word to slip past.

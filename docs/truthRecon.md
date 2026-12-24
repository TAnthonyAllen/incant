# Truth in kant: what would move if a field's value decided its truth (2026-12-23, read-only)

**2026-12-24: BUILT, on the new road only (Tony's ruling of 2026-12-23 10:25, reading 7 below; branch truth-newroad).**
`truthByValue` (Instruct.rtn) is asked by the new road's `if`, `while`, `do`, `!`, `&&` and `||`; the old road and the
parser's seats keep `truthOf`. Rows: `incant/pop/truthT`. The plain rule is `docs/kantPatterns.md`, pattern 19. What
follows is the count as it was taken on 2026-12-23, with both roads changed at once.

Clay's GO 1 of 2026-12-23, on Chati's request at the bar (dpFind: a recursive miss leaves `dfChild` empty, yet
`if dfChild;` takes the arm). Nothing is built. Trunk is 516cb965. Every number below was run today: part (a) on trunk's
binary, part (b) in a scratch clone outside the tree whose control run read exactly as banked (pop 4722 green and 59 red,
formsPop 884 and 1).

## (a) Today's rule, as it runs

The rule is one function, `truthOf` (Instruct.rtn): nothing is false; a count or a number is false at zero; anything
else is true because it is there. `if`, `while`, `do`, `&&`, `||` and `!` all ask it, on both roads.

What `if x;` reads today, 1 = the arm is taken. "Old" and "new" are an old-road and a new-road action body; the top level
of a file reads as the old body does. "Compiled" is the same one-line body after `jitter;`.

| x is | old | new | compiled old | compiled new |
|---|---|---|---|---|
| **Chati's dpFind (kantSkill.md, 23 December): `dfChild = dpFind(*grup); if dfChild;` after a branch that found nothing** | not run | **1: the arm is taken, the winner in the second branch is never visited** | not run | not run |
| the zero-length list beside it: `if listLengtH;` on a member with no list | not run | 0 | not run | not run |
| a field declared and never given a value (Chati's case) | 1 | 1 | **0** | 1 |
| a field set and then cleared | 1 | 1 | not run | not run |
| a count holding 0 | 0 | 0 | 0 | 0 |
| a count holding 1; a text (the text "0" too, interpreted) | 1 | 1 | 1 | 1 |
| a field with members and no value of its own | 1 | 1 | 1 | 1 |
| a field whose members were cleared | 1 | 1 | **0** | 1 |
| a holder (`h := x`) of an empty field | 1 | 1 | **0** | 1 |
| a holder of a count holding 0 | 0 | **1** | 0 | **1** |
| `*h`, the same two holders | 1, 0 | 1, 0 | 1, 0 | 1, 0 |
| a name never seen before in the body | 1 | 1 | not compiled | not compiled |
| `x["k"]`, k not there | 0 | 0 | 0 | 0 |
| `x["k"]`, k there holding 4 | 1 | 1 | not run | not run |
| `x["k"]`, k there holding 0 | 0 | 0 | 0 | 0 |
| `x.datA` of an empty field; of a count holding 0 | 0; 1 | 0; 1 | not run | not run |
| an action that returns nothing | 0 | 0 | not run | not run |
| an action that returns an empty field | 1 | 1 | **0** | **0** |
| an action that returns a count 0 (`false` the same, interpreted) | 0 | 0 | 0 | 0 |
| an action that returns a field with members | 1 | 1 | **0** | 1 |
| in a rule's action, `if actionLabel;` | 1 | not run | not run | not run |

So today's rule is already not one rule. The four places disagree in six rows. The compiled old road reads an empty
field as false, which is what Chati asked for, by accident (its test is on the number in the field). The two roads
disagree on a holder of zero: the old road follows the holder, the new one does not. Compiled, an action's empty answer
is false on both roads (the count 0 comes back; pinned as emptyStaysT ES-5).

Not measured: `""` (kant has none; `x = "";` in a define refuses by name), and a rule's label beyond the one row
(`*actionLabel` refused in my probe and I did not chase it).

**The case that started it, run as Chati wrote it** (a new-road dpFind that returns the field; a root with two
members, the first holding a member with no `describe`, the second carrying `describe`). With `if dfChild;` it visits
the first branch and its member and stops: the second member is never looked at. With `if dfChild.datA;` it visits all
three and finds the winner. In the scratch build under readings 7 and 6 below, the bare spelling visits all three too.
`if listLengtH;` on a member with no list reads 0 today and under every reading: it is a count.

## (b) The count

The scratch build changes `truthOf` only, switched by an environment variable, so one binary ran every reading. It
covers `if`, `while`, `do`, `&&`, `||`, `!`, both roads, interpreted. A rule's success in the parser stayed on today's
rule. The compiled tests the jit writes itself were not changed.

| reading of "its value" | pop rows that move (of 4781) | formsPop rows that move (of 885) |
|---|---|---|
| 1. an empty field is false, everywhere | kant does not start (exit 139) | the same |
| 4. as 1, but a valueless part of a field stays true, told by where it lives (first try) | 14 | 13 |
| 7. as 4, the part told better (not a registry's own entry, not a local) | 14 | **0** |
| 6. as 4, and a holder answers by what it holds | 14 (the same 14) | 45 |
| 5. as 4, and a field with members and no value is false | more than 90 by half way, fixtures hanging; cut | not run |

What each line says:

- **Reading 1 cannot be had.** Kant's own grammar asks "is this word there" with `if`: the operators carry valueless
  words (`assignTier`, `compareTier`, `ownsBody`, `shortCircuit` in incant/setup) and the run had asked about them
  1,080 times when it died, before the first statement of the file. Forms do the same: `border`, `bottomBorder`, `across`, `down`.
  **A valueless word that is a part of a field is a marker: being there is its value.**
- **Reading 7, the one I would take, moves 14 pop rows in six fixtures and no forms row.** Every one of the 14 asks
  "is it there" of something that is there and empty:
  - `reference` (IncantForms/WorkingOn/reference), six rows, one cause: its table walks 32 attribute facts that are
    valueless entries of a registry.
  - newLocalT AL-1h (two rows, `if nl1n["lvNew"];`), compileInT CI-2, flagAttrT FA-10 and FA-11 (`if FaR["faN"];`),
    flagNearT's refusal row: a lookup that finds a local or a registry entry holding nothing.
  - callTruthT CT-6, both roads: `while` on a label with no value, handed back by an action. This one is pinned by
    Tony's ruling of 2026-11-16 (F-160) and is the only row of the 14 that is an answer and not a lookup.
- **No row anywhere pins Chati's case.** Nothing in pop or formsPop goes red because an empty local now reads false.
  Nothing relies on it reading true, as far as the two fleets can see.
- **A holder followed (reading 6) costs 32 forms rows** in eleven fixtures (tabClickT 7, windowClickT 5, pourT 4 and
  the rest). The forms ask "does this field name a pour, a colour, a tabs state" through the holder: `color:=contrast`
  1,215 times, `pour:=each`, `tabs:=tabSelected` where tabSelected holds 0 for "nothing selected".
- **A list with no value false (reading 5) breaks the engine's own bookkeeping** (pendingParseR read differently
  148,636 times before I stopped it).

The grep, live text only (above each file's stop or bail) of utilities, kantGrammar, kantJitter, the forms in
IncantForms/Windows and Controls, the tutorial and IBkant: 280 conditions that are one term.

| kind | count | under reading 7 |
|---|---|---|
| a lookup, `if x["k"];` | 199 | unchanged when k is a part; changes only when what is found is a local or a registry's own entry |
| an accessor, `if x.listLengtH;` and the like | 42 | unchanged (they answer a count) |
| a step, `while ++c;` | 17 | unchanged (the member walked is a part) |
| a call, `if envSet(x);` | 12 | changes only if the action returns an empty field; eight are engine commands |
| a bare name | 2 | `if JSONlist;` and `if *shDone;` in utilities: these are dpFind's kind |
| the rest (`is`, `!`, compounds) | 8 | not judged |

So the library hardly ever writes `if name;`. Its authors already avoid it: the usual spelling is a flag set to 0 or 1
and `if flag == 1;`. That habit is the cost of today's rule.

## (c) My lean, and the forks

**Lean: reading 7.** A field standing on its own (declared, a local, an action's answer) is false when it holds no
value and no list. A count is false at zero, as today. A part of a field found there with no value is true, as today.
A list with members is true. A holder is true, and `*h` asks what it holds, as today.

The forks, Tony's to rule:

1. **Zero.** Unchanged in every reading: a count 0 is false, the text "0" is true, and a part that is there holding 0
   reads false (so `height=0` reads as not there; F-168's ruling let that stand).
2. **A list with members and no value of its own.** True (my lean). False is not affordable.
3. **A holder.** My lean leaves it. But the two roads disagree today on a holder of zero, and that needs one answer
   whatever else is ruled.
4. **The marker.** A valueless part is true. Without this kant does not start.
5. **The 14 rows.** Twelve of them are lookups. If the rule were written at the `if` (a bare name or a call's answer
   goes by value; a lookup asks "is it there"), only callTruthT CT-6's two rows would move, and those are the F-160
   ruling meeting this one: a label with no value handed back by an action. The scratch could not test this spelling
   rule, because truthOf sees the field and not how the `if` reached it.
6. **The compiled roads** must be made to agree with whatever is ruled; today they agree with neither road in five rows.

A language gap this shows (for docs/languageGaps.md if Tony wants it there): kant has one test for two questions, "is it
there" and "what does its value say". Chati named them on 2026-12-19. A word for the first would let the second be
plain.

## How to run it again

The probe is the table above written as `tr = 0; if <x>; tr = 1; cerr ...` lines, in an old body, a new body and after
`jitter;`. The scratch change is one function in the generated GroupRules.mm of a clone made by
`SEALROOT=<dir> genLadder/seal.sh setup`: `truthOf` reads INCANT_TRUTH and, for a field that is not a count, not a
holder, has no method, no value and no list, answers by the reading; the three parser seats (`callOK`, the probe count,
the drive's verdict) keep today's function. Then pop.sh and formsPop.sh with INCANT pointing at the clone's binary.

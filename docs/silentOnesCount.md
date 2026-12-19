# The silent ones: the count

Read-only, 2026-12-17 (SEQ 903, assigned by Clod; Clay's GO 2 of 09:20). Nothing is built. The language is kant throughout; the
places named are tok. The page for a newcomer is `docs/silentOnes.md`.

**How it was measured.** Each statement ran in four places: a file's top level on the old road (`incant/grammar`), the top level on the
new road (kantGrammar through `FILe`), an action body on the old road, and one marked `newRoad`. "What would move" was measured, not
guessed: a copy of the tree outside Dropbox, built with one refusal at a time behind a switch, and the whole of pop (4633 green with the
switch off), the jit ladder and formsPop run on each. For every change below no row of the ladder or formsPop moved at all. The copy stood on branch prefix-before-dot, so its 4633 is trunk's 4625 and that
branch's 8 rows.

| | old road, top and body | new road, top and body | left behind | moves if it refused |
|---|---|---|---|---|
| 1 `x = 5 *;` | silent, exit 0 | refuses by name already, exit 4 | x is 5 | 23 rows if refused while the line is read (below) |
| 2 `x.taG = "zz";` | one line on stderr, exit 0 | the same | x unchanged | 3 rows |
| 3 `print y.listLengtH +;` | prints 2, silent | refuses by name already, exit 4 | nothing | the same change as 1 |
| 4 a late `kgPassTwo` | silent, exit 0 | the same | the switch holds the new value, pass two stays as loaded | 0 rows expected, see below |
| 5 `=` from an empty result | silent, exit 0 | the same | the old members, and the text `result` | 1 row (below) |

## 1 and 3. A sign with nothing after it

The old road's siblings: `+`, `-`, `y * ;`, `if x *;` (runs as true) and `return x *;` are silent the same way. `x = 5 &&;` writes 0. `x = ;` takes x's value
away. `x = 5 ==;` and a trailing `+%` refuse already. `x += ;` **ends the run at exit 139**. On both roads `x = 5 .;` is silent.

Refusing in the old road's pass 1 (`ruleActions.rtn`, where a trailing `%` refuses today) moves 23 rows in 5 places: defineKeepT 14,
compileInT 4, takesTwoT 3, kwExprT 1, and the old-road column's anti-vacuity row. The reason for the 14: at a file's top level a line that
refuses while it is read does not parse, so **the rest of the file is abandoned, exit 3**. For a newcomer that is worse than the silence.
Tony ruled on 2026-12-04 (ruling 6, `docs/takesLeavesRecon.md`): refuse on the new road only, the old road pinned as it reads.

## 2. A write to something that can only be read

56 accessors, each written with a number and with a word:

- 30 say "has no write case" on stderr and the run exits 0 (taG, texT, listLengtH, datA, the has- and is- facts). Not silent, but not a refusal.
- 3 refuse by name: numbeR, processingCodE, methoD.
- 23 say nothing. Most are lawful writes: a flag (noPrinT, invokE), and firsT or lasT, which write into that member. Three reach no
  neighbour and say so nowhere: `x.nexT = 9;`, `x.prioR = 9;`, `x.parenT = 9;`. `x.registrY = 9;` writes into the registry itself. isLisT
  and byReF were not judged.

Where: `accessorWriteValue`, `Instruct.rtn`. Both roads and compiled code use it. Making its line a refusal moves 3 rows: fieldSetT FS-7
and its exit, and valueTargetT's count of refusals (7 to 8). No utility, form or grammar file in the tree writes one.

**Worse, found on the way: a write to a part that is not there ends the run at exit 139, both roads, no word.** `x.noSuch = 9;`,
`x["noSuch"] = 9;`, `x.noSuch += 9;`. `opAssign` reads its target before asking whether there is one. A refusal there moves 1 row,
instructTargetT OR-12, and that row pins the crash.

## 4. The late switch

`kgPassTwo` is read once, at the foot of `incant/kantGrammar`. `kantJit`, the other switch of this kind, already speaks: set late, the first
newRoad body to be built refuses by name ("kantJit is on, and incant/kantJitter is not loaded"), exit 4.

A cure needs no C++: a field with `listenTo:=kgPassTwo`, defined at that foot, hears a late write in all four places (measured), and can refuse. It also hears a
late write of the value the switch already has. Every fixture that sets the switch sets it before the include, so no row should move; that was read off the files, not run.

## 5. An empty list

On both roads, top level and body alike, `two` starts with two members:

| the line | two's members after | two reads |
|---|---|---|
| `two = none;` (a field with nothing in it) | 2 | none |
| `two = runQuery(...)`, nothing found | 2 | result |
| `two = num;` (num is 9) | 2 | 9 |
| `two = nothing();` (the action returns nothing) | 2 | its value is cleared |
| `two := ...` | the holder leads to the empty answer, which is right | |
| `two += none;` or `two +/ none;` | 3, the empty field is added | |
| `clear(two);` | 0 | |

A field holding a count takes the **length of the name**: `cnt = runQuery(...)`, nothing found, makes cnt 6, for "result". `<-` refuses (it is retired).
Chati's case reads 79 then 79 at the top level, in a body and in a newRoad body.

**The cause is in two places, and neither is the query.**

- An action's answer is copied on its way out (`runAction`, `GroupActions.rtn`), and copying an empty field writes the field's own name in
  as its value (`setContent`). So "nothing found" reaches the `=` as the word `result`: hence the text, and hence the 6.
- `=` copies a list only when there is one, so it never empties the receiver's (`setContent`, `GroupItem.twk`).

The change measured, both together: an empty answer stays empty, and `=` from a field with no value and no members empties the receiver's
list. Chati's case then reads 79 then 0 in all three places, and cnt reads as the word `result`, not 6. **It moves 1 row in the whole of pop**,
newReturnT RT-5f, marked context and not intended (a bare `return` read 6, the length of the word); the jit ladder and formsPop do
not move. The second half alone moves nothing and does not cure Chati's case.
The wider change, a plain value (`two = 9;`) also emptying the list, cannot be taken: kantGrammar's own instructs are built
that way and utilities stops loading.

## Ruled (Tony, 2026-12-17: "Silent ones ruled, all six your way")

1. A trailing sign on the old road: left as it reads.
2. "No write case" becomes a refusal, with the three that reach no neighbour.
3. As 1: left.
4. A late `kgPassTwo` refuses by name, through a listener in kant.
5. Cured: an empty answer stays empty, and `=` from an empty field empties the receiver's list. 79 then 0. **Built 2026-12-19, branch `empty-stays-empty` (SEQ 910), not bought:** rows `incant/pop/emptyStaysT`; the one row that moved is RT-5f, as counted. Compiled, an action's `return` of an empty field hands back the count 0 and the receiver keeps its members: pinned as read, not judged.
6. **First:** a write to a part that is not there refuses by name, and in the same stroke so do `-x.noKey` and `++x.noKey`.

6 is built on branch `part-not-there` (SEQ 906, 2026-12-18, not bought): `refuseNoPart`, `GroupActions.rtn`; rows `incant/pop/partNotThereT`. 2, 4 and 5 are not built, their order not ruled. The docket line is in `Topics/kant`'s plan.
## As asked

1. A trailing sign on the old road. **Lean: leave it, as ruled on 2026-12-04.** The new road refuses; refusing on the old one abandons the file.
2. "No write case" becomes a refusal (exit 4). **Lean: yes**, 3 rows. With it, the three that reach no neighbour. And the exit 139: **yes, first**, 1 row.
3. The same as 1. **Lean: the same answer.**
4. A late `kgPassTwo` refuses by name, through a listener in kant. **Lean: yes**, as kantJit does.
5. An empty answer stays empty, and `=` from an empty field empties the receiver's list. **Lean: yes, both together**, 1 row.

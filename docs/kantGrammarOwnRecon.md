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


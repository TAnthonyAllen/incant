# The F-169 root recon: where a string expression's three parts come from

Read-only, 2026-12-09 (forms; the engine is kant ground; SEQ 855, assigned by Clod; Clay's GO 2 of 2026-12-09 10:20, after Tony's re-ruling of 10:10: cure F-169 at the root, "opAssign should just change data").
No cure was built on trunk, nothing was retokked there. Item 3 was measured on a scratch clone, since deleted with the session.

**One plain line:** the three parts are written on the old road only, and not by opAssign: the old road's string expression hands back the grammar's own parse node, parts and all. Three lines in one function cure it, and with them no row moves in any instrument.

## 1. Where the three parts are written

**Not one place both roads reach. The new road does not write them at all.**

| road | the function | what it hands back | parts on the target after `= string $x$` |
|---|---|---|---|
| old (incant/grammar: unmarked bodies, every file's top level) | `aCTionStringXP`, `ruleActions.rtn` | `stuff`, the StringXP rule's own label, with the text put on it | 3 |
| new (incant/kantGrammar: bodies marked newRoad) | `opStringList`, `Instruct.rtn` | a fresh field, `new("string")`, with the text put on it | 0 |

Both end in `opString` (`Instruct.rtn`), which only sets the text. The difference is the field they give it.
`stuff` is the label the rule `StringXP "#"- stuff=PrintXP+ defer;` parsed: its children are the three parts the census counted (`PrintXP=$`, a `PrintXP` holding the terms, `PrintXP=$`).

`opAssign` (`Instruct.rtn`) then does what it does for any field: `setContent`, which copies the argument's data and its list.
So the target takes the three parts because the argument had them. opAssign is not where they are made.

Measured today, one probe, one member written `="first" height=40`, the same lines in an unmarked body, a marked body and at the top level:

| where | target's parts after | height | a local given `string $zV "x"$` holds |
|---|---|---|---|
| old road body | 3, the first is PrintXP | gone | 3 parts |
| new road body | 1 (its height) | 40 | 0 parts |
| top level | (a declared field) 3 | | |

So Tony's assumption, one cure for both roads, holds in this way: the new road is already as he wants it (since full monty step 1, when the join got its own op), and the cure is to make the old road do the same.
**It is not a change to opAssign.** If opAssign itself is to stop copying a list from any argument, that is a different and far larger change (every `a = b` between two fields with children); it was not measured here and nothing in F-169 needs it.

Under the old jit a string expression is handed over to run when the action runs (`jitHandOver`), through the same function, so the same cure reaches it. The jit ladder did not move.

## 2. Who reads the three parts on purpose

**No one.**

- By name. The parts are tagged PrintXP. Searched: every tracked file under `incant/`, `IncantForms/`, `genLadder/` and `jitLadder/` for PrintXP. The hits are the two grammars (the rule itself), `incant/generate` (reference only), prose in designDocs, the decoder, two fixits and three fixture notes. No kant statement reads a child named PrintXP. This search would have found a reader by name: the tag is the only name the parts have.
- Without a name (a for over the field, its listLengtH, a print that walks it, a later string that leans on them). A search cannot find these; the fleet can. Item 3 is that search: with the parts gone, 4359 pop.sh rows, 813 formsPop rows, the jit ladder and printPop read as before. What that does not cover: a form shown by hand that no fixture shows, and the untracked scratch (incant++).
- In the engine. `aCTionStringXP` is the only writer; `appendPrintXP` reads `stuff`'s children to build the text, before the hand-back, and still does. Nothing reads them off a target afterwards (searched `*.rtn`, `*.twk` for PrintXP: ruleActions.rtn's print walk and two prose lines in jitEmitters.rtn).

## 3. What moves

The smallest change, on a scratch clone (the three repos at seal 589; a bare retok there gave the committed files byte for byte before the edit; canary 492 before and after):

```
aCTionStringXP, ruleActions.rtn:
    GroupItem   joined;                      (added to the declarations)
    ...
    appendPrintXP(stuff,buffer);
    joined = new("string");                  (added)
    return opString(joined,buffer);          (was: opString(stuff,buffer))
```

The generated GroupRules.mm changes by those three lines and nothing else.

The probe on the changed binary: old road body, target's parts 1, height 40; the local 0 parts; top level 0 parts. The new road rows unchanged.

| instrument | baseline binary, in the clone | changed binary |
|---|---|---|
| pop.sh | 4359 green, the 63 banked reds by name | 4359 green, the same 63 by name |
| formsPop | 813, F-149 red | 813, F-149 red |
| jit ladder | passed | passed |
| printPop | 0 | 0 |

**No row moves.** So no row pinned the stray parts and no row leaned on them. (The header of each run names the binary it ran; the changed one was used.)
The 178 sites and the 48 fixture and forms files that write a string expression all read as before.
That includes windowOkT K-4, the row beside F-169's one cured site: popupOk writes from `.texT`, which works on either binary.

A row the stroke would have to add, since none sees the change: one fixture that writes a string expression onto a field with an attribute, in an unmarked body, a marked body and at the top level, and reads the attribute back. Its H7 is the hand-back put back to `stuff`.

## 4. The size of the real stroke

- C++ (tok): three lines in `aCTionStringXP`, `ruleActions.rtn`. Retok `GroupRules.twk` only. No new extern, no new field: no `groups.ext` line, canary unmoved, no tokall.
- A header comment line on the function and a short DesignDocs note (the parse node is never handed out; bear-trap #22 is the same node's earlier fault).
- One fixture and its rows, in pop.sh (kant) with the K-4 neighbour noted.
- docs/fixIts.md F-169 closed with its attempt log; the census's 16 sites need nothing; popupOk's `.texT` write may stay (it is right on both).
- **One stroke.** A try and buy is the usual form, since it is the engine.

## 5. The two neighbours

- **stringIntoCountStaysCount** (a slot declared a count, written a string, reads 3): **untouched.** It read 3 on both binaries, and its fixit's output is byte for byte the same. The 3 is the length of the text ("red", "abc"), made by the cast into a count (`castStore`, in opAssign), not the three parts; that the census's example also had three parts is a coincidence of the word. It is still its own ruling.
- **newRoadTextAssignCrash** (`a.text = "9.5"` in a marked body, exit 139): **untouched, and not in the way.** It has no string expression in it (the right side is a literal) and it is on the new road, which this cure does not change. Exit 139 on both binaries, the same output.

## What Tony must rule

1. The cure as measured (the old road hands back a fresh field, as the new road does), in place of a change to opAssign: yes or no.
2. If yes, a try and buy, one stroke.

# Takes / leaves attributes on operators and words (a read-only recon)

SEQ 839 (assigned by Clod), 2026-12-04, kant topic. Clay's GO 1 of 2026-12-04, approved by Tony 09:41. Docketed by Tony
2026-12-03 16:15, first of three. Nothing was built and nothing in the tree changed but this file. Every line below says
whether it was **measured** today (a run) or **read** (from the text of the tree).

**One plain line:** nothing in the tree is named `takes` or `leaves` today, an attribute of either name can be written
on an operator, an accessor or an action right now with no new code and it prints, and the two candidate first strokes
are not the same size: the refusal for `sq = x *;` is the small one, and it does not need the attribute to exist.

## 1. What is there today: the operators

`incant/setup`'s Operators registry holds **79** entries: 69 built, 10 reserved (`opNotBuilt`). Read from setup and from
each method's `return` lines in `Instruct.rtn`; not measured cell by cell.

**How many each takes is already data.** An entry written `unary ruleMethod=` takes one; an entry written
`operateMethod=` takes two. `postfixToo` (on `++` and `--`) says the one operand may come before. Nothing else says a
count. So `takes` for an operator would restate what `unary` already says.

**What each leaves is known only in C++**, with one exception: the kant jitter's measured table (`krResultKind`, in
`incant/kantJitter`) for `+ - * /`.

| family | operators | takes | leaves (read from the method) | could be a plain attribute? |
|---|---|---|---|---|
| arithmetic | `+ - *` | 2 | a count from two counts, a number if either is a number; `+` on text leaves text | **no**: depends on the operands |
| division | `/` | 2 | a number, always (7 / 2 is 3.5) | yes |
| remainder | `%` | 2 | a count | yes (read, not measured) |
| compare | `== != < > <= >=` | 2 | true (a count 1) or nothing | yes: "a truth" |
| match, membership | `~=` `IN` | 2 | `~=` true or nothing; `IN` what it found | `~=` yes; `IN` no |
| logic | `&&` `\|\|` | 2 | true or false, the two registry fields | yes |
| not | `!` | 1 | true or nothing | yes |
| assign | `=` | 2 | its left side (the target) | **no**: the kind of the target |
| compound assign | `+= -= *= /=` | 2 | the target | no, as `=` |
| bind and attach | `:=` `<:` `:+` `:%` `:.` `+%` `+/` `+<` `+*` `-%` | 2 | the target | "the field it took on the left": a position, not a kind |
| reads | `=[` `=/` `=%` `=<` `.` | 2 | what it found, or nothing | no: whatever is there. For `.` with an accessor on the right, see section 2 |
| star | `deref` (written `*`) | 1 | what the holder holds, or nothing | no |
| minus sign | `negate` | 1 | the kind it took | no |
| step | `++` `--` | 1, before or after | the field stepped | no |
| last referenced | `@` | 1 | a field | no |
| debug | `$$` | 1 | (not read) | -- |
| call | `call`, `runRule` | 2, 1 | whatever the action or rule returns | **no**: it is the callee's `leaves`, section 2 |
| control | `ifThen`, `seq`, `bodySeq`, 3 loops x forms (`whileLoop doLoop forLoop forBack forMembers forBackMembers forAttrs forBackAttrs`), 3 `iterate`, 4 signals | 1 (a list of arms) | an arm's value, a body's value, or nothing | no |
| print | `printList cerrList coutList stringList printShortcut` | 1 (a list of items) | `stringList` leaves text; the others what `opPrint` hands back | `stringList` yes |
| file mode | `modedOP` | 2 | (not read) | -- |
| retired | `<-` | 2 | refuses by name | -- |
| reserved | `\| ^ GO ? >> << :> :< :- &` | 2 | refuse by name, not built | -- |

Tier attributes that exist today and what they say: `assignTier` (17 entries: this operator writes its left side),
`compareTier` (8: it is a comparison), `shortCircuit` (2), `ownsBody` (8 loops), `accessClass` (`*`), `postfixToo` (2).
None of them says a kind. `irCOUNT=` / `irNUMBER=` / `irWIDE=` (11 entries) are the jitter's IR text per kind: they say
which kinds an operator can run natively, not what it leaves.

**Counted:** of the 69 built, a plain constant would be honest for about 13 (the 6 compares, `/`, `%`, `~=`, `&&`, `||`,
`!`, `stringList`). For the arithmetic three, the assigns and every read,
what is left depends on what was taken.

## 2. The words: accessors and actions

**Accessors.** `GroupFields` in `incant/setup` holds **56** entries; 51 carry a number and are built (`opDot`'s switch,
`Instruct.rtn` 399-465), 5 have none (`isConditioN isFilE isIndexeD isInitializeD noSkiP`: they answer the text
"access to ... not supported yet").

| leaves | how many | which |
|---|---|---|
| a count, always (0 when the flag is off: `opDot` writes the 0 itself) | **42** | every flag (`isHiddeN`, `isMembeR`, `noPrinT`, ...), `listLengtH`, `datA`, `numbeR`, `actionTypE`, `instructTypE`, `lastIndenT`, `processingCodE` |
| text | 2 | `taG`, `texT` |
| a field, or nothing | 7 | `parenT registrY nexT prioR firsT lasT firstMembeR` |

One catch, read at `Instruct.rtn` 393: when the left of the dot holds nothing (`*x.isHiddeN` with x holding nothing) the
accessor leaves **nothing**, not a count. So "leaves a count" is true of the accessor and not of every read of it.

**Where a line would be written.**
- An operator: on its own line in Operators, beside `irCOUNT=`, as `leaves=`. Measured today (added at run time to `+`):
  the entry reads `takes` 2 back, `3 + 4` still reads 7, and it prints (section 4c).
- An accessor: on its own line in GroupFields, `isHiddeN=49 leaves=count;`. Measured as an attribute added at run time:
  the entry reads it back and `x.isHiddeN` and `x.listLengtH` still read as before. **Not measured as written in setup.**
- An action: on its define line, `dup takes=1 leaves=2 code={`. Measured: it parses, `tlWord.leaves` reads `count` from
  another body. A header word is the action's own attribute (bear-trap 61), so inside the body a bare `takes` or
  `leaves` reads that value: a body could not also use either word as a local.
- A command (`copyOf`, `new`, `clear`: C++ behind an `immediateAction` line in cOMMANDs): on that line. Not measured.

Actions in number: `incant/utilities` holds 107 coded bodies, `incant/setup` 8.

## 3. The spelling (a proposal)

**Does either word mean anything today?** No. Searched: every tracked file under `incant/`, `IncantForms/`, `genLadder/`,
`jitLadder/`, every `.twk` and `.rtn`, `groups.ext`, and the shared keyword table `OCframe`. 427 lines hold one of the
words; every one is prose. No field, attribute, local, keyword or C++ name is `takes` or `leaves`. (This search would
have found one: it matched by word, in every language the tree holds.)

**Proposed: one attribute each way, and they are not the same sort of thing.**
- `takes=<a count>`: how many operands. `takes=2`.
- `leaves=<a kind word>`: `count`, `number`, `text`, `field`, `truth`, `nothing`. Words, not the engine's numbers (5, 9):
  a reader and a query see the word.
- Elvis's `dup leaves=2` uses `leaves` as a count. That is the Forth sense (how many values are left). Kant has no value
  stack, so for everything but `dup` the useful `leaves` is a kind. If both senses are wanted they are two attributes
  (say `leaves=` for the kind and `leavesN=` for the count); one name cannot carry both.
- What kind each operand must be (`takes` as kinds) is a third thing. Not proposed for the first cut.

**"Leaves the kind it took": the problem, named and not solved.** For `+`, `-`, `*`, `negate`, `=` and every read, the
honest value of `leaves` is not a constant. It refers to an operand: "the kind of my left", "the wider of my two",
"whatever is there". Writing that needs a name that stands for a kind in `takes` and is used again in `leaves`. That is
the capture that constrains, in small: the same problem isQuery's shared variables have. Until it has a spelling, the
choice for those entries is to leave `leaves` off (an absence that means "depends") or to write a word such as `same`
that only one reader understands.

## 4. Who would read it

### (a) krResolve, the jitter's kind pass. COUNTED.

How: the kind pass was written out again as a Python model over yesterday's dump of the 26 bodies (the same dump as
the mixed-if census; group 8's three are not in it, so the numbers compare with yesterday's). **The model's check:**
with nothing added it marks **437** operators, the jitter marked 437, none missing and none extra. Then the model was
run twice more, each with one change.

The 26 bodies hold 295 ifs whose condition is a compare. 158 are marked today. 137 are not: yesterday's 118 and the 19
that have a star in them.

| if the pass knew that... | if-compares newly marked | still not marked | while-compares marked (of 12) |
|---|---|---|---|
| nothing new (today) | -- | 137 | 3 |
| the 42 count accessors leave a count | **62** | 75 | 9 |
| every call leaves a count (an upper bound: no call was looked at) | **0** | 137 | 3 |
| both | 62 | 75 | 9 |

- The 62: 28 are a dotted read against a literal (`across.datA != 0`); 34 are a local against a literal where the local
  was written from a dotted read (`faHid = *grup.isHiddeN; if faHid == 0;`). All 62 are among the 118; none of the 19.
  So of the 118, **62 would be marked and 56 would not**. My guess of this morning said 34 and "some of the 47"; the
  count is 28 and 34.
- Calls: none. No if-compare in the 26 bodies has a call on either side, and no local compared in one is written from a
  call's result.
- What stays (75): a declared field against a literal count 30 (`swBad == 1`: its kind is the field's, no word leaves
  it); a local against a literal 19; a star 15; `taG` against text 4; the rest 7.

Two limits, said plainly. A mark is not native code: the jitter's compile reads a marked compare's operands as locals
and literals, so a dotted operand needs a native read written before a single one of the 62 runs natively. And these
are marks on conditions; yesterday's finding still holds, that a native condition alone moves almost no statements.
**For the record only: native coverage is set aside.**

Grammar: neither. It reads the finished chain of a marked body. It works only where the jitter does: a `newRoad` action
body with `kantJit` on.

### (b) The build-time check. MEASURED.

Each line was run in an action body on each road (old: the body unmarked; new: marked `newRoad`), `x = 7` first.

| the statement | old road (incant/grammar) | new road (kantGrammar) |
|---|---|---|
| `sq = x *;` | runs, **sq is 7**, nothing said | runs, **sq is 7**, nothing said |
| `sq = x +;` | the same, 7 | the same, 7 |
| `sq = * x;` | runs, sq left with no value, nothing said | the same |
| `sq = x * 3 4;` | REFUSED: "Operator * -- cannot apply to these operands" | REFUSED: "a list of adjacent operands is not built on the new road yet"; the body does not build |

At the top level of a file, `sq = x *;` leaves sq with no value, again silently. (Different from the 7 in a body. Found,
not chased.)

So today an operator with one operand missing is **dropped without a word**, on both roads.

Where the check would sit on the new road: in `EXPRESSIOn`'s action in `incant/kantGrammar` (the walk from about line
446 to 700 that pairs each operator with its operands and already refuses a keyword in an expression, an operator in a
prefix position, a chained compare and a run of adjacent operands). It is kant; no C++.

Grammar reach: **kantGrammar only**, so it works in a marked action body and nowhere else. The top level of a file, an
unmarked body and a form all parse on `incant/grammar`, whose expression builder is C++ (`interpretXPaccum`). The same
refusal there is C++.

The check does not need `takes=` to exist: "this operator is not unary and has nothing on its right" is already
readable from the entry. `takes=2` would let the refusal say the number and would make words (`dup`) checkable the same
way.

### (c) describe and lookup. MEASURED.

- **`printDefinition`** (`incant/unitTests`) prints them today with no new code. The word:
  `tlWord takes=1 leaves=count does=a second reference to what it took ...`. The `+` entry with two attributes added:
  `+ irCOUNT=add i32 irNUMBER=fadd double irWIDE=sitofp i32 repeatClass takes=2 leaves=the kind it took;`
- **`describe`** does not. It is the form attribute that shows `dESCRIPTIONs[name]`: a text kept by name. It never reads
  the attributes of the field it describes. (Read: `incant/utilities` 3093.)
- **`lookup`** does not. It reads the decoder and the problem records by id. (Read: `incant/lookup`.)

Grammar: none for the print. The attribute itself is written on a define line, which `incant/grammar` reads today.

### (d) isQuery. CONFIRMED, by measurement of the read.

A term asking `leaves=count` needs the field to carry an attribute tagged `leaves` whose value is `count`. Both reads
work today: `*entry["takes"]` read 2 off the `+` entry, `tlWord.leaves` read `count` off an action, and
the `isHiddeN` entry of GroupFields, given the attribute, read `count`. Nothing else is needed for the first cut as Tony described it (tag
required, value checked only if the query gives one). isQuery itself is not built; its own grammar is its own recon.

## 5. dup itself

Could `EXPRESSIOn` read a word after its operand today? **No, measured.** `sq = x dup *;` with `dup` defined as an
action: on the old road it runs and leaves sq with no value, silently; on the new road it refuses ("a list of adjacent
operands is not built on the new road yet") and the body does not build. Two names side by side are a run of adjacent
operands on both roads, which is how a print's items are told apart, so a word after its operand would have to be
recognised before the run is formed: by something on the word itself that says it is a word (its `takes`). Not proposed
for building.

## 6. A claim is not a check

`leaves=count` on a line is what the author said. What if the field leaves text? Options only:

1. **Trust it.** The reader (the jitter) believes the line. A wrong line gives a wrong answer silently. The jitter
   already has the pattern that avoids this for locals: it checks a local's kind when it reloads it and falls back by
   itself when the kind is not what the pass said.
2. **Check where it is used.** Every native read of a claimed kind is followed by a kind check and falls back (or
   refuses by name) when it is wrong. Costs one test a read. This is the reload check, applied to a claim.
3. **Check once, by a fixture.** A fleet row runs each accessor and each claimed action and compares what came back
   with the line. A wrong line fails a row, not a user's run. Costs nothing at run time; covers only what the row runs.
4. **Do not let it be written for accessors: derive it.** The 42 / 2 / 7 table in section 2 is `opDot`'s switch. A
   fixture can generate it by reading every accessor once. Then the line cannot be wrong, only stale.
5. **For readers that only show it** (printDefinition, a query): nothing happens. A wrong line is a wrong description.

One case no option removes: the accessor read through a holder that holds nothing leaves nothing (section 2).

## RULED (Tony, 2026-12-04 09:59, "yes on your leans"; copied in 2026-12-05, SEQ 844)

1. `takes` is a count; `leaves` is a kind word. (dup's "leaves 2" is a second meaning: its own attribute if wanted.)
2. Kinds are said as words: count, number, text, field, truth.
3. An operator's `takes` stays derived from `unary` for now: one source, no setup change.
4. An entry whose result depends on its operands carries no `leaves` for now; no `same` yet.
5. What stands behind a `leaves` the jitter reads: deferred, native coverage being set aside.
6. `sq = x *;` refuses by name, on the NEW ROAD ONLY; the old road is pinned as it reads today.
7. The first try-and-buy is this refusal.

**Built on ruling 6 and 7 (SEQ 844, branch `takes-refusal`; BOUGHT by Tony 2026-12-05, who ruled at the buy that `* x` stays a lawful read):** the `takesTwo` block in `EXPRESSIOn`'s
action in `incant/kantGrammar`; rows `incant/pop/takesTwoT`. Of section 4(b)'s four statements, `sq = x *;` and
`sq = x +;` now refuse as "REFUSED * -- * takes two, it was given one"; `sq = * x;` does not, because it is a star read
of x and lawful; `sq = x * 3 4;` refused already and still does. The same test catches `if x ==;` and `sq =;`.

## What Tony was asked to rule (answered above)

1. Whether `takes` is a count and `leaves` a kind word (the proposal), or `leaves` is a count as in Elvis's `dup`.
2. Whether the kinds are said as words (`count`, `number`, `text`, `field`, `truth`) or as the engine's numbers.
3. Whether an operator's `takes` is written on its line, or stays derived from `unary` (one source, as today).
4. What an entry whose result depends on its operands carries for now: no `leaves`, or a word such as `same`.
5. Which of section 6's options stands behind a `leaves=` that the jitter reads.
6. Whether `sq = x *;` should refuse by name at all, and if so whether on the new road only or on both (the old road
   is C++).
7. Which first try-and-buy, below.

## The smallest first try-and-buy

**The refusal is the smaller of Clay's two, and it pays more.**

- **`takes=` with the refusal by name.** New road only. One refusal in `EXPRESSIOn`'s action where an operator has
  nothing on its right; `takes=2` on the two-operand entries if ruling 3 says to write it (about 48 lines of setup
  touched, each gaining one attribute), or no setup change at all if it stays derived. Rows: the four statements of
  4(b) on the new road, the old road pinned as it reads today. It pays at once: a statement that today computes the
  wrong thing silently refuses with its name. **C++ expected: none.** (Both roads: C++, in `interpretXPaccum`.)
- **`leaves=` on the accessors, read by krResolve.** 42 lines of setup gain `leaves=count`; `krKindOf` gains one arm
  (a dot whose right side carries `leaves`); and, before any of the 62 marks can be allowed, the jitter's compile needs
  a native read of a dotted operand with its kind check (section 6, option 2), or the mark makes wrong code. That last
  part is the size. It pays nothing a user sees while native coverage is set aside. **C++ expected: none** (the read
  goes through the existing helpers; not designed here).

A third, smaller than both, if the aim is only that the description exists and prints: write `leaves=` on the 51
accessor lines and stop. `printDefinition` shows it, isQuery can match on it later, nothing reads it yet. Kant only, no
jitter, no grammar; one fixture row per kind (section 6, option 3 or 4) keeps the lines honest.

## How it was measured

Scratch incantations and one Python script, all outside the tree and thrown away: the mixed-if dump of 2026-12-03
(`genLadder/mixedIfDump`) with each call's callee named; a model of `krScan` / `krDoubt` / `krMark` checked against the
jitter's own 437 marks; four statements times two roads; a word and an operator entry given the two attributes and
printed. `IncantForms/PDF/output.pdf` was put back after each run that drew.

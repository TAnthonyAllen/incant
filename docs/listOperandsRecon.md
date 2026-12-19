# The list operands: what was measured (read-only, 2026-12-19)

Clay's GO 2 of 2026-12-19, after Chati's bar entry of that morning and Tony's lists. Nothing is built. Every reading below is **kant**,
run on the binary of branch `empty-stays-empty` (which does not touch `+%`). The probes were scratch files; none is in the tree.

The customer, five working lines from Chati's `IncantForms/WorkingOn/cheatQuery` (a `newRoad` body):

    *callRecord +% q = terms;
    *callRecord +% at;
    *callRecord +% i = 0;
    *callRecord +% n = sizeOfQuery;
    *callRecord +% key = bodyName;

What Tony would like to write:

    *callRecord +% q = terms              *callRecord +% q = terms, at, i = 0,
                   at                                    n = sizeOfQuery, key = bodyName;
                   i = 0
                   n = sizeOfQuery
                   key = bodyName;

## How the two roads read these today

Each line was run in an old-road body and in a `newRoad` body. "5 right" means the record has q, at, i, n, key with the right values.

| the statement | old road | new road |
|---|---|---|
| five separate lines | 5 right | 5 right |
| the newline form, no commas | **runs, says nothing, 1 attribute, reading `body`** | refuses by name: `REFUSED = -- a list of adjacent operands is not built on the new road yet` |
| the comma form | does not parse (`parse failed`) | does not build |
| `r +% q at i n key;` (plain names) | 5 attributes | refuses by name, the same words for `+%` |
| `r +% q, at, i;` | does not parse | does not build |

A comma means nothing in either grammar today: no rule or operator uses it. So it is free to take.

**The old road reads a mix of names and assignments silently and wrongly.** Three more readings, old road:

| the statement | what the record holds |
|---|---|
| `r +% q = loTerms at;` | 1 attribute, q, with no value (it reads its name) |
| `r +% at q = loTerms;` | 2 attributes, at and q; q has no value |
| `r +% q = loTerms i = 0;` | 1 attribute, reading 0 |

No refusal, exit 0. Cause not chased. This is one for the silent ones' list: seen, not judged.

Other things read off today's tree:

- **The old road's list arm reads its target once.** `loBox[loIdx()] +% q at i;` called `loIdx` once and attached three.
- **`+%` hands back its target, on both roads.** `x := *r +% q;` leaves x holding the record. `+/` is written the same way (`return target`).
- **An attached local is the local's own field.** After `r +% q at;`, `q = 9;` shows 9 in the record. This is why Chati's `at = grup;` works.
- **The old road's list arm unwraps a holder one level** (Tony, 2026-10-22). One `+%` per operand does not; the star is written out.
- **The new road refuses a call as the target of `+%`** (`the left of +% is an instruct, not a field`). Kant has no parentheses.
- **The assign tier nests to the right.** `r +% q = terms` is built as `r +% (q = terms)`, and `=` hands back q. That is why line 1 works.
- **Where the new road stops a list today:** one place, EXPRESSIOn's walk in `incant/kantGrammar` (`adjacentRun`, `adjacentRefused`). Two operands
  side by side become one operand, an ADJACENt run; a run touching any operator is refused by name.
- **`+%` is already compiled natively** by the jitter (`jitEmitters.rtn`, the rung test names `opAddAttribute` and `opSetGroup`).

## Chati's four questions

### 1. Where one operand ends and the next begins

Not measured as a build; this is the design the readings point to.

With plain names, side by side is enough: `q at i` is already a run. The trouble starts when an operand is an expression.
In `q = terms at`, nothing says whether `at` is the next operand or part of q's value. The old road's three readings above are that
confusion, answered silently.

A rule that settles it without a comma: **on the right of an operator that says "split me", two operands side by side end one operand and
start the next; they never make a run.** An assignment inside takes one name on its left. So

    q = terms  at  i = 0  n = size + 1  key = name

is five operands. `size + 1` stays together because `+` joins it; `1 key` side by side is the break. A newline is then only white space,
and the newline form works as Tony wrote it.

The comma is the same break, written out. It is needed nowhere under that rule and helps the eye when operands are expressions.
What is given up: inside such a list an operand's value cannot itself be a side-by-side run (`q = a b`).

### 2. How often the target is read

The old road's list arm reads it once (measured). Split into one instruction per operand, it would be read once per operand.
On the new road a target is a field reached by a star, a dot, a subscript or a lookup, never a call, so reading it again costs time
and changes nothing.

It can still be read once, with no new machinery, because `+%` hands back its target: build the chain nested to the left,

    ((((t +% q = terms) +% at) +% i = 0) +% n = size) +% key = name

Each `+%` takes what the one before handed back.

### 3. What the statement hands back

The target, as one `+%` does today on both roads (measured). The nested chain above hands back the same thing with no extra work.
If an operand is refused, the operands before it are already attached and the ones after are not; five separate lines in a body
behave the same way, since a refusal ends the action.

### 4. How much testOP, the jitter and kantGrammar must know

| | split at build | an operator that takes a list |
|---|---|---|
| kantGrammar | the walk's side-by-side arm gains one case: under a marked operator, close the operand and build one instruct | the walk hands the run through as one operand |
| testOP | nothing: each is an ordinary two-operand instruct | must evaluate each member of the run, in order, some of them assignments |
| the jitter | nothing: `+%` is native already | must learn the list arm, and the holder unwrap, per operator |
| the operator's C++ | nothing | each operator needs a list arm (`+%` and `+/` have one) |
| the comma | one token in the grammar | the same |

## Which operators would say "split me", and how

The ones that attach something to their target and hand the target back: `+%` and `+/` first. Candidates after them, not measured:
`+*`, `+<`, `-%`. Not `=` or `:=`: `a = b c` has a meaning of its own on the old road.

How they say it: a bare word on the Operators entry in `incant/setup`, beside `assignTier` (Clay's note). The walk already reads
`assignTier` off the entry the same way. A bare word adds no entry, so no registry count moves.

## Lean

Split at build, in kantGrammar, new road only, chained to the left so the target is read once; side by side is the break and the comma is
the same break written out; `+%` and `+/` marked.

Cost, estimated, not measured: about 30 lines of kant in EXPRESSIOn's walk, one comma token in `incant/kantGrammar`, two words in
`incant/setup`. No C++. About 12 rows: the customer both ways equal to the five separate lines; the target read once; what comes back;
an expression operand; an unmarked operator still refusing; compiled equal to interpreted; the old road's readings pinned as they read.

## For Tony to rule

1. Split at build, or a list-taking operator.
2. Side by side as the break (so the newline form needs no comma), or the comma required between operands that are expressions.
3. Which operators are marked first.
4. The holder: the old road's list arm unwraps one level; does the split form do the same, or is the star written out as on separate lines.
5. The old road: left as it reads (silently wrong on a mix), refused by name, or given the same split.

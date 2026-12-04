# The jitter as Clod sees it

For Tony, 2026-12-04 (Clay's GO 2; kant topic). Read-only: nothing was built. Numbers are yesterday's and today's
measurements unless a line says "read".

**One plain line:** the jitter works and is safe, but on the forms it has almost nothing to speed up: it costs about two
thirds of a second once, and then saves about a hundredth of a second a show.

## 1. The road, in order

**The door (C++, about 15 lines).** When a body marked `newRoad` has just been read, and the switch `kantJit` is on, the
reader hands the finished body to two kant actions, one after the other. In: the body's chain (its statements as a
tree). Out: the same body, now with a compiled function behind it.

**The kind pass (kant, `krResolve`).** It decides which values it can be *sure* are a count or a number. It walks the
body, notes what each local is first given, then takes back every local that something could change behind its back
(a call's argument, a `:=`, a store of something unknown). Then it puts a mark on each operator whose two sides are
both sure. In: the chain. Out: the chain with marks. It writes no code.

**The compile (kant, `kwCompile`, then C++).** Kant writes one function for the body as text in LLVM's language.
Each statement becomes one of two things: a **native** statement (the arithmetic written out directly) or a
**fallback** (my word for "call the interpreter for this one statement, exactly as before"). The text goes through
one C++ door, `compileIR`, the only C++ here that touches LLVM. In: marked chain. Out: machine code, kept by name.

**The run (machine code, calling C++ helpers).** An ordinary call to the action now runs the function. Native
statements compute in the processor; fallback statements call the interpreter and then check whether to go on.

## 2. One body walked: fitHeight (3 native of 21)

Goes native (which three: read from the body, not measured one by one):

    fhM = 0;          becomes     store 0 into fhM's slot

A **slot** is my word for a local the function keeps in its own memory in place of the field while it runs.

Does not go native:

    fhM2 = fhM * 2;   becomes     call the interpreter on statement 13; go on?

Why: two lines above it is `if argument["margin"]; fhM = argument["margin"];`. The pass cannot know what kind
`argument["margin"]` is, so `fhM` is no longer sure, so nothing computed from it is. The other seventeen are subscripts
of `argument`, calls, a print, and ifs that hold one of those.

## 3. What native buys and what it does not

- **A native statement skips** the interpreter's walk of that statement: finding the operator, checking the operands'
  kinds, making a new field for the result. For a slot it also skips the write into the field.
- **A fallback statement costs** what it cost before, plus a little: a call out, and a check afterwards.
- **Write-back and reload** keep the two worlds agreeing. Before a fallback statement the function writes each changed
  slot back into its field, so the interpreter sees the right values. After it, the function reads every slot again,
  and checks its kind; if a callee changed the kind, the function gives up on native for the rest of that call and
  runs interpreted. That check is why it is safe.

So native only pays where several native statements sit together, best of all in a loop. One native statement between
two fallbacks pays for a write-back and a reload and saves nothing.

## 4. Where it stands

62 statements native of 409, in 29 bodies. What holds the rest back, largest first:

1. **Most statements are not arithmetic.** They read an attribute, call an action, attach, print. The jitter has
   nothing native for those, and their real work is in C++ already.
2. **The mixed if.** An if is native all or nothing; one call or print inside it sends the whole if to the
   interpreter. Yesterday's count: fixing this alone moves almost no statements, because of 1.
3. **`argument` and dotted reads have no kind.** `x = grup.isHiddeN` makes `x` not sure. (This morning's count: giving
   accessors a kind would mark 62 more conditions. Marks, not yet native code.)
4. **Declared fields** (the counters shared between actions) are never slots; only locals are.

## 5. What I would want you to know before ruling again

- **The forms are the wrong load for it.** A repeat show takes about 53 ms; about 7 of that is kant, the rest is
  drawing and C++. If the jitter made all of kant free, a show would get about a tenth faster.
- **It costs before it pays.** With the door on, the first show goes from 382 ms to 1130. The second goes from 77 to
  64. That is about 60 shows to break even, each run.
- **More than half of the cost is the kind pass itself** (393 of 673 ms), and it is kant being interpreted. LLVM is
  about 175.
- **Where it does win** is a loop of arithmetic on locals: there it runs at the speed of the old C++ JIT. Nothing in
  the forms looks like that. Typesetting's line breaking might; nobody has measured it.
- **My view:** setting native coverage aside was right. If it comes back, the first step is to find a real body that
  is slow *in kant*, and measure it. Raising 62 of 409 as a goal in itself buys nothing a user would see.

## 6. Is anything worth a refactor, to have less code? Candidates only

Sizes are read, and rough.

| candidate | saves | puts at risk |
|---|---|---|
| **Retire the old C++ JIT** (the walk that emits from inside each operator). It is frozen; the kant jitter replaced it by design. | by far the most: about 5,600 lines of `jitEmitters.rtn`, most of `jitContext.h` (900), about 200 gate lines inside the operators, and the jit ladder (a 1,800-line script, 92 fixtures) | the ladder is on the seal checklist; the `jitter;` command and `testing()` use it; it is the only native road for bodies not marked `newRoad`. Needs a ruling and a recon of what else leans on it. |
| **Drop the older native text for "narrowing" locals** (a number stored into a count). Two spellings of a native store live side by side for this one case. | about 70 lines of kant | those few locals go back to fallback; a handful of rows re-pin |
| **Make the kind table data.** "+ of two counts leaves a count" is written in kant code; with a `leaves` attribute (this morning's recon) it is a line in setup. | about 15 lines of kant | waits on the takes / leaves rulings |
| **Fold the pass's walks.** It walks the chain twice to note writers, then again and again to find doubt, then to mark. | few lines (perhaps 40); the gain is time, maybe a third of the 393 ms | the sureness rule is subtle and has bitten once; every kind row would need to hold |
| **One kant entry for the door** in place of two looked up from C++ | about 8 lines of C++ | almost nothing |
| **Move the C++ helpers into kant** | nothing: they cannot move | they exist because LLVM text cannot read a field; that is a fact of the design |

`kwCompile` is one body of 165 lines. Splitting it would help a reader and save no lines.

If the one objective is less code, the first row is the only one that matters; the rest together are under 150 lines.

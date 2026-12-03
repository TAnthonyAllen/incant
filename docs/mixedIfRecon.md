# The mixed if: native coverage, step 1 (a read-only design)

SEQ 834 (assigned by Clod), 2026-12-03, kant topic. Clay's GO 1 of 2026-12-03 (parked 10:16, moved to Go orders 15:32,
Tony's yes). Nothing was built. Every count below was read today off the 26 marked bodies as the kant jitter left them
after a show done twice with `kantJit` on.

**One plain line:** the mixed if can be designed with no new C++, but on these 26 bodies it will not make anything
faster, and it only means something if a condition may run on testOP (item 3); a native condition alone (item 2) moves
3 statements.

## How the counts were made

`genLadder/mixedIfDump` is an incantation (not a fixture, on no checklist): it shows firstLight twice with the jitter on
and prints every node of each marked body's chain, with its operator and its marks. `genLadder/mixedIfCensus.py` reads
that print and classifies. Run: `INCANT_NOVIEW=1 incant genLadder/mixedIfDump 2> d.e; python3 genLadder/mixedIfCensus.py d.e`.

Two checks that the model is the jitter's: it counts **335** top-level statements and **55** native, which is
`montyStep4.sh`'s table exactly; and 105 ifs at the top, 264 below, which is the dispatch's "264 below".

One thing the model leaves out: the jitter reads a local natively only if an earlier statement at the same level or
above wrote it (`krSeen`). The census takes the kind mark (`KinD`) as enough. So the "after" numbers are upper bounds.

A correction to my own instrument, said because it nearly went into this file: the first run of the dump dropped 14 of
the 26 bodies (it stopped on any body with no sure local). The 55 still matched, because those 14 have nothing native,
so the check that should have caught it did not. The 335 caught it.

## 1. The shape today

369 ifs, 12 whiles, 15 for loops in the 26 bodies. 811 leaf statements (stores, calls, `:=`, prints, returns) at any
depth; 595 of them sit inside some if or loop. 265 of the 811 are stores the kind pass has marked native.

**What holds each if back** (369):

| ifs | held back by |
|---|---|
| 29 | nothing: every part is native. But only **2** of these run natively, because the other 27 sit inside a statement that is not |
| 129 | the condition is a marked native compare; an arm holds something that is not native (a nested if 42 alone; a call, a `:=`, a non-native `=`, a `cerr`) |
| 118 | the condition is a compare the kind pass did not mark (see below) |
| 55 | the condition is a subscript (`if FORMs[n];`) |
| 19 | the condition is a compare with a star in it (`if *xA == 0;`) |
| 13 | the condition is a dotted read |
| 4 | the condition is a call |
| 2 | a bare field, or a star alone |

No condition is a `:=`. (opIf refuses one by name; none is written.)

The 149 compares not marked, by their two sides: a local the pass is not sure of against a literal count, 47; a dotted
read against a literal count, 34; a declared field against a literal count (`swBad == 1`), 30; a local against literal
text, 9; a star against text or a count, 13; the rest 16. The 47 are mostly locals first written inside an arm: the
pass keeps a local's kind only when its first writer is a top-level statement (seal 495, accepted then).

**If only the condition had to be native and each arm could mix:** 158 ifs have a native condition (29 + 129). Counting
only those reachable from the top through native conditions all the way down: **59 ifs** would branch natively, where 2
do today. But the native statements they would reach go from 55 to **58**.

That gap is the finding of this section. The bodies are written with flags, as kant asks them to be:
`if FORMs[n]; has = 1;` and then `if has == 1; <the real work>`. The cheap native store sits under a condition that is
a subscript; the native condition guards calls and `:=`. So the native conditions and the native statements are in
different ifs. 86 ifs have a condition that is not native and arms that are native stores and nothing else.

Arms: 12 ifs have an else; 167 have a block arm. Depth: 105 at the top, 102 one down, 81, 45, 24, 11, 1.
Inside if arms: 13 returns, 3 continues (all three inside for loops), no break.

## 2. The mix

**Today.** `kwCompile` walks the top-level list once. A statement tagged native (`KnaT`) gets `krEmit`. Any other gets
one block: write back the slots stored since the last read (`krBack`), `testOP`, the go-on check (`irGoOn`), then read
every slot again with its kind check (`krReload`). A kind mismatch jumps into the `X` chain, an all-testOP copy of the
top-level list, entered at the next statement.

**The change, kant only.**

1. *The planner.* `krPlan` and `krNatStmt` answer two ways today: native or not. A third answer, MIXED, for an if whose
   condition can be branched on natively and whose arms are planned statement by statement. The planner tags the if
   (a new mark, say `KmiX`) and tags each native statement inside its arms `KnaT`, as it tags top-level ones now. The
   level bookkeeping for arms is already there (`krLevel`, `krLeave`).
2. *The emitter.* The body of `kwCompile`'s loop (one statement: count it, emit it native or as a testOP block) becomes
   an action of its own that takes a statement, its path and the label to go to afterwards. The top-level loop calls
   it; so does a mixed if, once per arm statement. Labels are named by path (`t3_2_2_1`, as `krFetch` already names
   operands) instead of by the counter. That is the whole of "one level down, and at any depth": the same action
   calling itself.
3. *Operands are still fetched once, at the top of the function,* for every native statement at any depth. They have
   to be: a slot's field pointer must be defined before every block that uses it.
4. *Slots need nothing new to be written back and reloaded inside an arm.* The dirty flag is a run-time flag per slot,
   so `krBack` and `krReload` already work wherever they are placed.
5. *One thing does need to move to run time: "was this slot ever written".* The reload excuses a field with NO DATA
   only for a slot no earlier statement stored (`krWrit`, seal 498). That list is built in emission order, which is the
   run order only when there are no branches. With arms, a store in a then-arm may not have run. One more flag per
   slot, set by a native store, read by the reload. Guessing either way at compile time is wrong in one direction
   (a native read of 0 where the interpreter refuses) or slow in the other (every else-path falls to the X copy).
6. *The X copy at depth.* A mismatch found inside an arm has to continue interpreted from the next statement **of that
   arm**, then go on after the if. So each mixed if gets an all-testOP copy of its arms, entered at any statement, that
   joins the top-level X chain at the statement after the if. It is the same emitter with native switched off. The
   text of a body that has slots roughly doubles. Entering the X chain *at* a mixed if (from the statement before it)
   runs the whole if on testOP, as today.

**A return or a stop inside an arm.** A return is a testOP statement. After it `irGoOn` reads 0 and the text leaves
through `done`, with the returned value in `%last`, exactly as a top-level return does now; the write-back has already
happened before the call. `stop()` is a call and ends the process. A refusal inside an arm leaves the same way.
Nothing new. The 13 returns in arms are covered.

**A break or a continue inside an arm** is different: a block catches a break when no loop is around it (`opSeq`), and
a continue belongs to a loop. None of the 369 ifs has one outside a for loop. Proposed: an if with a break or continue
in its arms (not inside a nested loop) is not mixed; it stays whole on testOP.

**What an if hands back** (its arm's value, or nothing) is only ever read on the return path, where the return
statement itself stored it. Nothing needed.

## 3. A condition that is not native

Evaluate it on testOP and branch on its truth:

    write back the dirty slots          (the condition may read any local)
    %c = testOP(condition)
    irGoOn == 0  ->  leave              (a refused condition takes neither arm: opIf's rule)
    reload the slots, kind check        (the condition may have called anything)
    %t = truthOf(%c)                    (the engine's own truth: absent false, a number by value, else true)
    branch on %t

`truthOf` is the function opIf itself calls, so F-160's rules hold with no work: a call's truth is the truth of what
it handed back, and assigning nothing yields nothing, both inside `testOP`. The text calls `truthOf` by name. **Expected
C++: none.** To check first at the build: that the door resolves `truthOf` by name as it resolves `irGoOn`.

A bare field as the condition (1 case) is `truthOf` on the fetched field, no testOP.

A `:=` as the condition is refused by name by opIf. Leave such an if whole on testOP so the refusal stays the engine's.

**The reload kind check covers it.** It is the same reload as after any testOP statement. The mismatch target is the X
copy of this if *after* its condition, so the truth is kept in a one-bit slot the X copy reads.

**What it costs.** Against today's whole-if testOP call: opIf already does testOP(condition), truthOf, testOP(arm). So
for an if with nothing native inside, mixing saves nothing and adds a go-on check and a reload of every slot (two
helper calls per slot) at each new testOP site. **So the planner should mix an if only when something inside it, at any
depth, is native.** 132 ifs outside the for loops qualify; 173 ifs hold nothing native and should stay as they are.

## 4. While

It carries over, with one addition and one cost. The addition: after its body a loop must know *which* signal stopped
it (a break ends the loop, a continue goes back to the condition, a return leaves) and clear it; `irGoOn` only says
"some signal", and `irSeqEnd` clears a break only. That is one small C++ helper, about 6 lines, because the text
cannot read the ruler. The cost: reloads would then run inside a loop, every pass. 9 of the 12 while conditions are
not native, so while needs item 3 too. Not in the first stroke.

The for loops (15, holding 149 leaf statements and 84 ifs) are a separate design: they walk lists.

## 5. The payoff

Counted on the 26 bodies, upper bounds (see "How the counts were made"):

| | native leaf statements, of 811 | ifs that branch natively, of 369 |
|---|---|---|
| today | 55 | 2 |
| item 2 alone (native condition, mixed arms) | 58 | 59 |
| items 2 and 3 | 109 | 162 |
| and while the same way | 226 | 285 |
| and the for loops | 265 | 369 |

In the dispatch's own measure, top-level statements that need no testOP call of their own: 55 of 335 today, at most
158 with items 2 and 3 (fewer under "mix only when something inside is native").

**The speed, said plainly: I expect none, and a small loss would not surprise me.** Three reasons.

- What goes native is almost all `flag = 0` and `flag = 1`. The saving is one boxed assign, and the slot's write-back
  does that same assign before the next testOP statement anyway.
- The compiled bodies are already slower than the interpreted ones where nothing is being built: the second show
  alone read 46 ms with the door off and 55 with it on today (68 and 85 at seal 576). Every testOP statement pays a
  go-on check, a dirty check per slot and a reload of two helper calls per slot. Mixing turns one testOP site (the if)
  into several (its condition, each arm statement).
- The work in these bodies is field work: 159 `:=`, 129 stores that are not native (a field target, a text value),
  68 calls. None of that is touched.

What the mixed if buys is not speed now. It is that 595 of the 811 leaf statements live inside an if or a loop, so
nothing later (a direct call, a native `:=`, a native subscript) can reach them until control flow can mix. And the 27
all-native ifs that today run interpreted because of where they sit would run natively.

**Measured since (SEQ 835, "Where the time goes", below):** the 9 ms is not there. Over 199 repeat shows the door on and off read the same. What follows was written before that:

**Not measured:** where the 9 ms goes. If it is the reload after each testOP statement, a cheaper reload (mark the
slots stale with one store, and read a slot again only when a native statement next needs it) would matter more to the
clock than the mixed if, and the mixed if would make it matter more.

## What Tony must rule

1. **Items 2 and 3 together in the first stroke, or item 2 alone?** Recommended: together. Of the 23 top-level ifs the
   first stroke could cover, 22 have a condition that is not native.
2. **Mix an if only when something inside it is native** (132 ifs), every other if staying one testOP call as today?
   Recommended: yes.
3. **Accept that the text of a body with slots roughly doubles** (the all-testOP copy at depth), as the price of the
   reload kind check staying exact inside arms? Recommended: yes; the alternative is a native read that can be wrong.
4. **"Ever written" becomes a run-time flag per slot.** Recommended: yes.
5. **An if with a break or a continue in its arms is not mixed.** Recommended: yes; none exists outside a for loop.
6. **Go at all, knowing it buys no speed on these bodies?** Or first measure where the door-on time goes (a read-only
   sampling stroke), and decide between this and the cheaper reload. Recommended: measure first; it is an hour.
7. **Later, not now:** let a local first written inside an arm keep its kind (47 conditions and their stores hang on
   it). It changes the sure rule of seal 495.

## The smallest first stroke

Top-level ifs only, with no else; the condition a marked compare or evaluated on testOP (ruling 1); the arm one
statement or a block; each arm statement a native store or one testOP call; a nested if inside the arm goes whole to
testOP; no break or continue. With the run-time written flag and the X tail for each such arm.

It covers **23 ifs** in the 26 bodies: 27 native stores and 6 testOP statements in their arms; 1 of the 23 has a
native condition.

Rows it would need: each shape against its interpreted twin (the way `kantCondT` and `kantSlotT` do); a return inside
a mixed arm; a refused condition takes neither arm; a refusal inside an arm; a callee that changes the caller's local
from inside an arm (the X tail, seal 498's case one level down); a store in a then-arm that did not run, then a
reload (the written flag); firstLight's PDF the same bytes; `montyStep4.sh`'s table.

**C++ lines expected: 0** for the first stroke (`truthOf` by name, to be checked first). About 6 later, for while.
**kant lines expected:** 120 to 160 in `incant/kantJitter`, most of it the emitter turned into an action that calls
itself and the X copy.

## Where the time goes

SEQ 835 (assigned by Clod), 2026-12-03, Clay's GO 1 of 15:45 on SEQ 834's ruling 6 ("measure first"). Read-only: no
build, nothing in the tree changed but this section. The binary is the one seal 578 measured.

**One plain line:** a show's time is the picture, not kant. On a repeat show kant running is about 7 ms of 53; the
compiled bodies neither save nor cost anything measurable; the only large kant number is the 665 ms the jitter costs
once, and most of that is the kind pass, which is kant running kant.

### How it was measured

- **Stamps.** `cerr` lines in a scratch incantation, each timed from launch by a small perl wrapper that reads the
  pipe. Best of 5. No measuring hook exists in `measure.twk` for time, and none was added.
- **The sampler.** `/usr/bin/sample Groups <seconds> 1 -wait`, started before the run. It attaches a little late
  (it misses launch and most of `include(utilities)`) and takes a sample about every 1.3 to 1.6 ms, so a sampled
  number is a share of the sampled window turned into ms by the stamps; read those to about 10%.
- **The split of A by name** cannot be read from samples: `krResolve` and `kwCompile` are kant, and in C++ every kant
  action looks the same. So the door was left OFF, the form shown once, and `krResolve` and then `kwCompile` called by
  hand on each of the 26 bodies with a stamp after each. That is the same work as the door does, in a different
  order. 25 of the 26 compiled; showNow had no built chain in that run (show(firstLight) does not call it).
- The scratch files are not in the tree (the dispatch said no tree change). They are gone at the next reboot.

### A. The door on

First show, door off 264 ms, door on 917 ms: **653 ms more, and 20 ms more in `include(utilities)`** (which loads
the jitter when `kantJit` is 1). 673 ms in all today (670 at SEQ 831).

| what | ms | share |
|---|---|---|
| loading `incant/kantJitter`: its file and its foot's binding | 20 | 3% |
| `krResolve`, the kind pass | 393 | 58% |
| `kwCompile` writing the IR text (with `krPlan`) | about 25 | 4% |
| `compileIR`, LLVM | about 175 | 26% |
| not placed | about 60 | 9% |

The 393 and the 200 for `kwCompile` whole are stamped. The split of the 200 into text and LLVM is from samples
(LLVM is 17% of the sampled door-on run). The 60 not placed is the difference between the door and the hand run;
the collector is the likely home (about 85 ms of the door-on run against under 10 with the door off, spread over
every row above). Not chased.

Per body, the nine largest (ms, best of 5):

| body | kind pass | compile |
|---|---|---|
| typeset | 154 | 7 |
| frameMembers | 60 | 26 |
| show | 26 | 38 |
| showForm | 23 | 25 |
| drawText | 20 | 17 |
| resolveLook | 20 | 1 |
| setFrame | 19 | 25 |
| fillDownAcross | 15 | 10 |
| mergeStyles | 9 | 6 |
| the other 17 | 48 | 45 |

typeset alone is 154 of the kind pass's 393. Why was not measured (the pass walks the chain twice and then loops
while it is unsure of a local; typeset is the longest body).

### B. The door off

One run of `show(firstLight)`, 388 ms from launch to exit:

| the five biggest | ms |
|---|---|
| 1. the picture, first use: Apple loading its image code, asking the display, opening the file (inside `displayImage`) | about 117 |
| 2. the picture itself: decoding the JPEG and writing it into the PDF | about 60 |
| 3. `include(utilities)`: reading and defining the file | 58 |
| 4. startup: launch, `incant/setup`, the grammar, up to the first statement | 53 |
| 5. building bodies at their first call (parsing each action's code into its chain) | about 51 |

Then: kant running, about 22; the collector, about 7; text and PDF through Apple (`drawSpans`, `setFont`,
`closePDF`), about 7; the shell call (below), about 5.

Rows 3 and 4 are stamped. The others are shares of the first show's 264 ms from 856 samples over 5 runs.

**Within running**, read on a repeat show, where nothing is built (9,145 samples over 199 shows, 53 ms each):

| | ms per show | share |
|---|---|---|
| the picture (decoded again and hashed into the PDF, every show) | 40.2 | 71% |
| `system()`: a shell started to ask whether `INCANT_NOVIEW` is set (`incant/utilities` 3225, 3249) | 7.0 | 12% |
| kant running: everything in the interpreter | 6.8 | 12% |
| text and PDF through Apple | 2.0 | 4% |
| the collector | 0.6 | 1% |
| building a body | 0.3 | 1% |

The dispatch asked for calls, subscripts and testOP's own overhead within running. All of kant is 6.8 ms, so each is
small: `testOP` itself 1.1 ms; reading a list member by position 0.9; walking a list 0.5; comparing names and looking
up by name 0.7; binding and following `argument` 0.4; saving locals at a call 0.1. Nothing in the interpreter is
above 1.2 ms a show. Action dispatch has no line of its own: its time is spread through these.

### C. The second show, door on and off

199 repeat shows in one run, five runs each: **door off 53.2 to 54.5 ms a show, door on 53.1 to 54.2.** No
difference. The 68 and 85 at SEQ 831 (and the 46 and 55 I read this morning) were one show each; the gap does not
survive repeating. In the samples kant running is 6.8 ms off and 6.6 ms on, which is inside the noise.

So the compiled bodies save nothing and cost nothing that can be measured, once compiled. 55 native statements of
811 is too few to see, and the testOP sites pay their go-on check and reload out of what the native ones save.

### D. What the numbers point to

- **The mixed if: not for speed.** All of kant running is 12% of a repeat show; the mixed if could touch a small part
  of that. Build it only as groundwork, if native calls are wanted later.
- **Native calls or subscripts: not now.** The same ceiling: 6.8 ms.
- **A faster compile: the one kant number that is large, and only if the door is to stay on.** 673 ms once per run,
  58% of it the kind pass. Caching the compiled text, or a cheaper pass (typeset first), would be the stroke. With
  the door off as shipped it costs nothing.
- **None of these for now, while groups 8-11 are marked: my lean.** The jitter is correct and buys no time on the
  one form measured; the marking is what moves the plan.

Two things the numbers point to that the dispatch did not ask about, both outside kant and Tony's to weigh:
the picture is decoded again at every show (40 of 53 ms), and a shell is started at every show to read one
environment variable (7 ms, as much as all of kant).

**Limits.** One form, firstLight, which holds a picture; a form without one would show kant as a larger share of a
smaller total. A Debug build. No measure of a form with heavy typesetting, where typeset's own running would count.

# The collector, a re-look (SEQ 872, assigned by Clod; GO 1 of 2026-12-12 11:10)

Read-only. Nothing built, no branch, no fleet row moved. Road: **kant** fixtures on today's bare `~/bin/incant`
(built 2026-12-11 16:02, trunk at seal 600); **tok** and C++ where a line reads source. The run files are in
`docs/gcRelookRuns/` (four loops; the loop count is the one number to edit). Every number below was taken today with
`GC_PRINT_STATS=1` and `/usr/bin/time -l`, exit status read from the binary, sentinel checked.

## ONE PLAIN LINE

The collector works: a copy loop and a relayout of firstLight now give back everything they make. What is still kept
is **every statement kant parses**, about 1.7KB each and never freed; that, not the redefine itself, is what grows when
an action is redefined in a loop. The records that say "frees no field" are stale since seal 422 (2026-11-10).

## 1. What is true today, measured

"Heap" is the collector's heap after the last collection; "freed" is the sum of every collection's freed bytes.
libgc never hands heap back to the system, so a flat heap is the sign that garbage is being reused.

| run | passes | collections | freed | heap at the end | peak footprint | exit |
|---|---|---|---|---|---|---|
| **copy loop** `m := copyOf(v);` (KE-5's control) | 20,000 | 13 | 1.0 MB | 3.9 MB | | 0 |
| | 200,000 | 20 | 27.4 MB | 6.9 MB | | 0 |
| | 2,000,000 | 89 | 304.3 MB | **6.9 MB** | 11.5 MB | 0 |
| **relayout** `l := setFrame(req);` on firstLight | 200 | 24 | 26.4 MB | 12.3 MB | | 0 |
| | 1,000 | 59 | 139.9 MB | 12.3 MB | | 0 |
| | 5,000 | 231 | 688.4 MB | **12.3 MB** | 20.5 MB | 0 |
| **redefine in a loop** (a define block pushed and parsed inside an action, then the action called) | 2,000 | 19 | 3.7 MB | 9.2 MB | | 0 |
| | 10,000 | 33 | 11.3 MB | 22.1 MB | 30.1 MB | 0 |
| | 20,000 | 43 | 20.0 MB | **37.7 MB** | 49.0 MB | 0 |

- **Copy loop: cured.** KE-5 recorded 415MB at 2,000,000 passes and nothing freed. Today 7MB, flat from 200,000 on.
- **Relayout: cured, on firstLight.** About 138KB of garbage a layout, all of it given back; the heap does not move
  between 200 and 5,000 layouts. (KE-5's 300KB a layout was the 110-field form; that form was not re-run. Its loop
  is the same calls, so I expect the same, and that is an expectation, not a measurement.)
- **Redefine: grows about 1.6KB each, and about 1.0KB each is freed.** So the dropped body and its locals are partly
  collected, and something else is kept.

### What the redefine loop is really keeping

The loop was split, one change at a time (H15), 5,000 and 20,000 passes each:

| the loop body | freed | heap at 5,000 | heap at 20,000 | grows? |
|---|---|---|---|---|
| push the text field and pop it, nothing parsed | 0.0 MB | 2.9 MB | 2.9 MB | no |
| call the action only | 7.3 MB | 3.9 MB | 6.9 MB | no (the copy loop's plateau) |
| **parse a plain statement, `g3X = 5;`, with `StatemenT()`** | **0.0 MB** | 12.4 MB | **37.8 MB** | **yes, 1.7KB a statement** |
| redefine, action never called | 0.0 MB | 9.3 MB | 29.8 MB | yes, 1.4KB each |
| the same redefine as 20,000 blocks at a file's top level, each followed by a call | 18.2 MB | | 70.3 MB | yes, 3.3KB (two statements a pass) |

**So the keeper is the parse, not the define.** A one-token assignment parsed 20,000 times keeps as much as 20,000
redefines, and frees nothing at all. Every top-level statement of every file, and every command a form's Run line
parses, is kept for the life of the process. The redefine's own garbage (the old body, the locals dropBodyLocals took
off) looks collected: the redefine-and-call loop frees 1.0KB a pass, where parsing alone frees nothing and
calling alone frees 0.4KB.

### Which record is stale

| record | says | verdict |
|---|---|---|
| `Topics/kant` State, "collector" | the four node classes are collected (seals 421-422) | **true** |
| `docs/knownErrors.md` KE-5 header | "never frees a GroupItem ... Status: open" | **stale since 2026-11-10**; dated in this commit |
| `Topics/kant` plan line and `docs/wakeup.md` DOCKETED | "it frees no field today" | **stale**; dated in this commit |
| `IncantForms/WorkingOn/parked` (bar notes of 12-10/11) | "the collector frees no field today (KE-5)" | **stale**; Clay's notes, named here and not edited |
| CLAUDE.md, Core Architecture | "inherits from `gc`" | the base is `gcEngine` (gcEngine.h); left, one word off |
| Clod's memory note | "the collector frees no GroupItem" | stale; corrected |

## 2. What holds what is not freed

By kind. "Measured" means a number from today; the rest is read from source.

- **The parse (measured: 1.7KB a statement, 0 freed).** The holder is **not named yet.** It is collectable memory that
  stays reachable: a debugger tally of every never-freed allocation (`GC_malloc_uncollectable`, by caller, 100 against
  300 passes) showed none growing with the parse. Candidates, none measured: the labels a parse mints, attached under
  their rule or its home list; label reuse; the statement left in a rule's result slot; `lastREF`. Naming it is the
  next stroke (section 5).
- **Registries and home lists.** The controller is a root and reaches every registry, so anything defined lives until
  it is removed. That is by design. A redefine replaces the entry in place, so it does not grow.
- **Parent and member links.** A list keeps its members; a member's `parent` keeps the parent. dropBodyLocals removes
  a local and then **puts its `parent` pointer back** (`ruleActions.rtn`, `m->parent = was`), so a dropped local still
  points at the action. That direction keeps the action alive, not the local; harmless unless something holds the local.
- **defineKeep's copy (measured in the tally).** A redefine makes two `Kept` records (a copy of the body and of its
  rStuff, plus the two lists' membership) in two static vectors. Their storage is plain `new`, so it is a root while it
  exists. They are let go when the define ends (`what == 5`) or put back when it refuses, so they are short-lived:
  11 small allocations a redefine, 336 bytes, freed by `delete`. Not a leak. A define that never ends would keep them.
- **The two jitters' baked pointers.** The C++ JIT has 96 direct bake sites and 59 calls through the bake helpers today
  (95 and 57 at seal 417). Since stroke 2 each `gJitCache` slot carries `pins`, the list of collector objects its code
  bakes in, and the vector's storage is a root: baked nodes live as long as the slot. A slot is never removed, so a
  compiled action's old body is kept by its slot after a redefine. Count not taken (needs a tap). The kant jitter
  (`incant/kantJitter`) writes IR as text; a grep of it for `inttoptr` and for long integer constants found none, so
  by that search it bakes no addresses itself. Not searched: the C++ door it hands the text to.
- **Statics.** Scanned (F-153, SEQ 747: an open window does not hide our globals; the roots already registered stay).
  Counts of static pointer and container declarations: GroupRules.mm 12, guiHost.mm 10, jitContext.h 3. Each is a root
  for whatever it holds. `guiHost.mm` keeps a window's form in an uncollectable three-slot block on purpose.
- **Listeners.** Held by the field listened to; copies carry none since seals 549-550. Not counted.
- **Call records (`incant/query`).** Not measured. The action-call-only loop is flat, so an ordinary call keeps nothing.

## 3. What is still outside the collector

| class | allocator | freed? |
|---|---|---|
| GroupItem, GroupBody, GroupList, RuleStuff | `gcEngine` → `GC_malloc` | **collected** |
| `Stak` / `GroupStak` arrays | plain `new` → uncollectable, scanned (stroke 2, R4) | only by `delete`; they are roots |
| JitData, Buffer, PLGset, BitMAP, Frame's hash and link nodes, every `std::` container | plain `new` → `GC_malloc_uncollectable` | only by an explicit `delete`; roots meanwhile |
| strings: `tag`, `gText`, set text | `malloc` / `calloc` / `strdup` (93 call sites in the top-level `.mm`) | **never.** No class has a destructor, so collecting a field leaves its strings behind |
| a window's text copies | `GC_MALLOC_ATOMIC` (guiHost.mm, two sites) | collected |
| LLVM's objects | plain `new` → uncollectable; code memory is LLVM's own `mmap` | never (a compiled function is never dropped) |
| Apple's objects (windows, fonts, PDF contexts), off-main threads | Apple's allocators | Apple's rules; a collected field that held one leaks it |

Roughly: the node graph is collected, and what hangs off a node that is not itself a node (its strings, a JitData, a
Buffer) is left behind when the node goes. In the copy loop that shows as the process footprint, not the heap: flat at
11.5MB over 2,000,000 passes, so the strings a copy shares or reuses are not growing there.

## 4. What moved since docs/gcRecon.md (2026-11-10)

- **Strokes 1 and 2 were built and bought** (seals 419-422): the instruments (`collect`, `poisonProbe`, `GCSTRESS`),
  the base class, the pin list, the Stak arrays. gcRecon's "nothing is collectable" is the state before them.
- **F-153 (SEQ 747, 2026-11-22):** `GC_set_no_dls` does not hide our globals once a window is open.
- **Windows became real** (2026-11-22 to 12-02): the window loop, clicks, popups, the editor. guiHost.mm now holds the
  form in an uncollectable block and copies text into atomic collector memory. gcRecon's "no window opens while the
  JIT runs" no longer holds as a reason for safety; windowGcT pins the roots.
- **The kant jitter** (seals 493-498 and after) is newer than the 152-site count; see section 2.
- **defineKeep (12-10) and dropBodyLocals (12-11):** two new short-lived holders and one new source of garbage.
- **listeners no longer travel with a copy** (seals 549-550): fewer accidental holders.
- **Exit 3 on an abandoned run** (seal 597): a harness for section 5 must read the exit status with that in mind.

## 5. The smallest next stroke, proposed, NOT BUILT

**Name what holds a parsed statement, then let it go when the statement is finished.** Two steps, the first read-only.

- **Step 0, a measurement, no trunk change.** In a clone outside Dropbox, link a libgc built with back pointers
  (`KEEP_BACK_PTRS`) and run `docs/gcRelookRuns/parseOnly`; `GC_generate_random_backtrace` on a handful of kept
  objects prints the chain from each to its root. That names the holder by structure, where today there are four
  guesses. If the chains disagree with each other, there is more than one holder and the stroke is sized again.
- **Step 1, the try-and-buy.** Cut that one link at the point a top-level statement (or a statement run by
  `StatemenT()`) has finished. What it changes: where the holder is cleared; no layout, no grammar.
- **The number that shows it worked** (H4, a value and not an absence): parseOnly at 20,000 reads heap 37.8MB and
  freed 0.0MB today; after, the heap is flat between 5,000 and 20,000 and freed is above 20MB. Redefine-in-a-loop at
  20,000 goes from 37.7MB to flat. The copy loop and relayout stay at 6.9MB and 12.3MB (the controls, run first).
  H7: put the link back and parseOnly grows again.
- **How it could bite.** A freed field that something still points at is a crash, not a leak. The readers to check
  before cutting: an action body's cached BlocK (held by its action, so it should be safe, and it is the case to
  prove); a label a caller captured with `:=` and reads later; a refusal's `[line N]`; `lastREF`; a listener or a
  form's command that fires after the statement that made it; and compiled code, whose pins keep what it bakes but
  not what a statement merely passed through. The witness is the stroke-1 instrument: the fleet and the JIT ladder
  under `GCSTRESS` with the poison armed, so a missed reader faults at its first read instead of later.

**Not proposed now:** freeing strings with their field (a finalizer or a collector-owned string), and dropping a
redefined action's `gJitCache` slot. Both are real; neither is the growth measured here.

## 6. Step 0: what holds a parsed statement (SEQ 873, GO 2 of 2026-12-12 11:28)

Read-only again, and no special collector build was needed: the chain was read with the debugger on today's bare
binary. `docs/gcRelookRuns/whoHolds.py` is the script (lldb; it stops at pass 150 of a 300-pass parseOnly, records
every engine allocation of one pass, runs to the end, forces a collection, asks the collector which of those objects
are still marked, then searches all writable memory for pointers to them).

### ONE PLAIN LINE

A parsed statement is held by **the member list of the label above it**. It is one holder, not several. Each
statement's label is attached as a member of the label of whatever was parsing when it ran, and nothing ever takes it
off: at the top of a file that is the file's root label `Start`; inside an action it is the label of the top-level
statement that called the action.

### The chain, root first (300-pass run)

| what | tag | members | held by |
|---|---|---|---|
| the root | label `Start`, no parent | 41 (every top-level statement run so far, setup's and utilities' included) | **the C stack**: the live parse of rule Start (two stack slots), for as long as the run lasts |
| the statement that is running | label `StatemenT` (the file's `g3Loop();`) | **301**: one per `StatemenT()` call the action made, plus its own | `Start`'s member list (`nextInParent` / `priorInParent` from its siblings) |
| one kept statement | label `StatemenT` (`g3X = 5;`), 1 member | | the running statement's member list, the same two sibling slots |
| under it | label `ExpressioN`, its members `g3X`, `=`, `Token`, and the built instruct `acA` with its own `g3X`, `=`, `Token` | | `parent` and member lists, all inside the kept statement; `acA` sits in ExpressioN's body, slot `gGroup` |

301 members after 300 passes is the check that this is the growth and not a look-alike.

### What one pass makes and keeps

One pass makes **45 engine objects, 3,440 bytes**. **16 stay, 1,160 bytes** (the collector rounds each up, and the
tags and text are malloc'd beside them, which is where 1.7KB a statement comes from). The other 29 are freed: the
labels of `ANYtoken` and `Token` terms, the accumulator's scratch (`acSeq`, `acX`, `acPend`, `acRest`) and a `g3X`
from resolveName.

Every one of the 16 is reached only through the kept statement's label, except one pointer worth a line of its own:
**a RuleStuff (or GroupList, both are 32 bytes) of that pass is also pointed at from memory the collector does not
own** (malloc memory, address not identified). It is kept alive today by a `Token` label's `rStuff`. If the statement
were freed, that outside pointer would be left pointing at freed memory. It may be a stale copy in a freed malloc
block; not chased.

### A lead, read and not measured

Both grammars spell the root `Start StatemenT-+;` (`STARt STATEMENt-+;`), and `-` is noLabel. The labels are attached
under `Start` all the same: mintLabel is called from `GroupItem::parse`, and `attachLabel` (GroupItem.twk:223) puts
a label under the nearest live record's label. Whether the `-` is meant to stop exactly this is Tony's to say.

### Step 1, said again now that the holder has a name. NOT BUILT

**Let go:** when a statement has finished running, take its label off the member list it was attached to. Two seats,
one mechanism: the `StatemenT+` repetition under `Start`, and a `StatemenT()` called as a command from an action.
Nothing else is cut. Whatever a finished statement made that something still holds (a defined field in its registry,
a holder made with `:=`, a cached body) stays alive through that holder, because the collector follows it.

**Which of the five bites this holder actually serves:**

| bite | does the member list serve it? |
|---|---|
| a cached BlocK | **No.** A body is held by its action's CodE; in the kept pass nothing of a body hangs under `Start`. |
| a label captured with `:=` | **No.** The holder keeps its own pointer and the collector sees it. But the captured label's `parent` still points up at the statement, so a capture keeps its whole statement alive: memory, not a crash. |
| a refusal's `[line N]` | **Not by the finished ones.** The line is the running top-level statement's, which is still attached while it runs. To check before cutting: that nothing reads it after the detach. |
| `lastREF` | **No.** Its own pointer. |
| a listener or a form command that fires later | **No.** They live on fields in registries. |

**What it does serve, and so what could bite:** anything that walks the root's members after the fact. Candidates to
census before the build, none measured: a test driver that reads the whole tree of a parse (`labelTree`, treeOf,
parser's coverage rows), a rule other than Start that is run as a command and whose caller then reads the label it
returned (that label must stay attached, or at least alive: the returned pointer keeps it alive, the detach only
removes it from the list), and the abandoned-run report. And the outside pointer above.

**The number, unchanged:** parseOnly at 20,000 from heap 37.8MB and freed 0 to a flat heap; the top-level redefine
run flat; the copy loop and relayout unmoved. H7: put the attach back and the running statement's label reads
passes + 1 members again.

## What was not done

The 110-field form was not re-run (firstLight was the subject). No count of pins, listeners or call records. The
parse holder was not named in SEQ 872; section 6 names it. A first debugger tally ran on an emptied fixture and reported no growth; it was caught by
its sentinel being absent, re-run, and only the second tally is cited.

## 7. Who reads that member list after a statement has finished (SEQ 876, Tony's order of 2026-12-12 afternoon)

Read-only, on trunk at seal 602. Road named per row. Searched: every `.twk`, `.rtn`, `jitContext.h`, `guiHost.mm`,
`measure.twk`; `incant/`, `IncantForms/`, `genLadder/`, `jitLadder/` (attic aside); `Directives/` and `groupDirectives`.
Positive controls: the `.label` grep returns attachLabel's own read; the kant grep returns kantGrammar's `STARt` walk.

### ONE PLAIN LINE

Nothing reads the two lists after the fact, so nothing breaks, provided the cut is made at exactly two places and
nowhere else. Two readers WOULD break if the cut were made at every statement list; each has a one-line fix, which is
to leave its list alone.

### The two lists, exactly

- **Seat 1, the file's root (tok).** `Start StatemenT-+;` parsed by `parseOnFloor` (`GroupActions.rtn:656`; callers
  `GroupMain.twk:452` and `groups.twk:29`, both drop the result). Each statement's label reaches
  `attachLabel`'s last line, `dest +% lab;` (`GroupItem.twk`), with `dest` the label in Start's record.
- **Seat 2, a rule run as a command with no text (tok).** `StatemenT();` after `pushInputField` reaches driveStep's
  old-road arm, `rule.parse(ruler.stuffOf(ruler.gParseActive),0,null)` (`GroupActions.rtn`, oldRoadAttach), and its
  label is attached under whatever record is running. `StatemenT(text)` pushes a floor and is not attached today.

### The readers

| reader | road | reads the list after the statement? | breaks? | fix |
|---|---|---|---|---|
| `attachLabel` | tok | it is the writer | | the cut is here |
| Start's own action | kant | Start has none (`incant/grammar:178`); parseOnFloor's result is dropped twice | no | |
| **kantGrammar's `STARt` action** (`incant/kantGrammar:229`) | kant | **yes**: it walks `actionLabel.firsT` / `.nexT` over its statements and builds the seq instruct; 131 `STARt(` / `FILe(` calls in the fleet rely on it | **only if the cut were at every statement list** | cut only under the record that sits on parseOnFloor's floor; `STARt` and `FILe` are driven on a drive's floor and never match |
| **a generated body that calls an old-road rule** (F-120, F-116: every print shortcut) | tok | **yes**: the new-road activation reads the label attached into it | **only if seat 2 were cut for every caller** | keep the attach when the running record is new-road (`instance.hasNewParse`); drop it when it is old-road |
| `incant/query` | kant | no: no read of a label's parent, sibling or of a statement rule (0 hits) | no | |
| show, showNow, a form's Run line (`incant/utilities` runPushed, runDefinition) | kant | no: `StatemenT();` is a bare call, result dropped; `StatemenT(rnStmt)` has text, so it is on a floor | no | |
| `lastREF` | tok | no: it holds its own pointer in a collector node | no | |
| the loops (`iterate`, `while ++`, backward walk `Instruct.rtn:760`) and the accessors `.parenT` `.nexT` `.prioR` | tok / kant | only through a field holding a statement's OWN label; census: 0 captures of a `StatemenT(` / `Start(` result, 0 reads of `actionLabel.parenT/.nexT/.prioR` | no | such a holder would read null where it read Start or a neighbour: an answer, not a crash |
| a label captured from INSIDE a statement (`:=`) | kant | no; its `parent` still points up at its statement | no | it keeps its one statement alive: memory, not a crash |
| a refusal's `[line N]` | tok | no: `sourceLINE`, a counter | no | |
| the ABANDONED report | tok | no: the input mark and the file name | no | |
| `labelTree`, `labelSpans`, `treeOf` | tok | no: they print the label they are handed; `treeOf` drives on a floor | no | |
| measure callouts, the directive bodies | tok | no: each reads the record or label it is handed (`measure.twk:481, 647`); no directive names `gParseActive` | no | |
| defineKeep, dropBodyLocals, an action's cached BlocK | tok | no: held by the action's CodE and by registries | no | |
| the jitters | tok / kant | no: pins hold what code bakes; no statement label is baked | no | |
| Tony, in Xcode | | **yes, by eye**: Start's label will no longer list the file's statements | a debugging habit, not a run | none; named so it is not a surprise |

### The outside pointer, chased

The one pointer from memory the collector does not own (section 6) was read again with malloc stack logging on:
it sits in a table of pairs, `(address, 0x28)`, three in a row, each address a 32-byte node of a different pass
(`0x101106810`, `...960`, `...ab0`). malloc has no record of the block. **Best reading, not proven: the collector's own
mark stack**, whose entries are (start, length) pairs and which is scratch memory left as it was after a collection.
If so it is not a reader. The try settles it the hard way: the fleet and the ladder under `GCSTRESS` with the poison
armed, so any reader of a freed node faults at its first read.

### Two things the cut must not do

- **It must not call `remove()`.** Removing the last member takes the `clearList` branch and leaves the node's
  `parent` and sibling pointers set (`GroupItem.twk` remove). One kept statement would then hold its neighbours. The
  cut is to NOT ATTACH at the two seats, which leaves the label with no parent and no siblings.
- **It leaves the new road's file root alone.** `FILe TOPSTATEMENt+` (kantGrammar) gathers every top-level statement
  under FILe's label in the same way. That is a third seat, not in this order; named, not cut.

## 8. Step 1, built on branch collector-step1 (SEQ 877, 2026-12-12; a try-and-buy, BOUGHT by Tony the same day, seal 603)

### ONE PLAIN LINE

A statement that has finished is no longer kept. The heap stops growing with the number of statements parsed: from
about 1.78KB a statement to nothing the collector owns, with about 45 bytes a statement left in strings.

### What section 7 had wrong, found by the first build

Seat 1 is not the record on parseOnFloor's floor. A file's first line, `Start();`, runs the grammar's `Start` **as a
command** (RunRulE, no text), and that Start parses the rest of the file. The bootstrap Start on parseOnFloor's floor
only ever holds that one `Start();` statement. So the first build cured seat 2 and left a top-level file growing
exactly as before; the debugger showed the record below the file's Start was RunRulE's, not the floor. Both roots are
marked now.

### The cut (tok and C++; no kant, no grammar, no layout)

- `jitContext.h`: two globals, compared and never followed. `gFileRootFloor` (the floor parseOnFloor pushed) and
  `gCommandRoot` (the old-road rule being run as a command with no text of its own).
- `GroupActions.rtn` parseOnFloor sets and restores the first. driveStep's old-road arm sets and restores the second
  around `rule.parse(null,0,null)`, and takes that arm whenever the running record is old-road: the command's label is
  handed back and attached nowhere (seat 2). A new-road running record still takes the label (F-120).
- `GroupItem.twk` attachLabel, before its two attaching lines: a label arriving through a **repeating noLabel term**
  (`StatemenT-+`) under one of the two roots is not attached (seat 1). Nothing else is skipped: a driven `STARt` or
  `FILe`, a rule's own children, a block's statements all attach as before.
- Not `remove()`: the label is never attached, so it has no parent and no siblings to leave behind.

### The numbers (same runs as SEQ 872, same day, both binaries; `GC_PRINT_STATS=1`, `/usr/bin/time -l`)

"Heap" is the collector's heap after the last collection. Every run exit 0, sentinel present.

| run | trunk: freed / heap / peak | branch: freed / heap / peak |
|---|---|---|
| copy loop, 200,000 (control) | 27.3 MB / 7,056 KiB / 11.5 MB | 27.3 MB / 7,056 KiB / 11.5 MB |
| relayout, 1,000 (control) | 138.3 MB / 12,576 KiB / 18.0 MB | 139.9 MB / 12,576 KiB / 18.1 MB |
| parseOnly, 5,000 (`StatemenT();` in an action) | 0.0 MB / 12,656 KiB / 17.5 MB | 11.2 MB / 7,056 KiB / 11.8 MB |
| parseOnly, 20,000 | 0.0 MB / 38,704 KiB / 44.3 MB | 55.2 MB / 7,056 KiB / 12.4 MB |
| redefine in an action, 20,000 | 20.1 MB / 38,624 KiB / 49.1 MB | 263.0 MB / 7,056 KiB / 17.1 MB |
| a file of 5,000 top-level statements | 0.0 MB / 12,656 KiB / 17.5 MB | 11.3 MB / 7,056 KiB / 11.8 MB |
| a file of 20,000 top-level statements | 0.0 MB / 38,704 KiB / 44.5 MB | 55.2 MB / 7,056 KiB / 12.5 MB |

**Per statement**, from 5,000 to 20,000 (15,000 statements):

| | trunk | branch |
|---|---|---|
| collector heap | 26,048 KiB more: **1.78KB a statement** (the 1.7KB of section 1) | 0 KiB more: **0** |
| the process's peak footprint | 26.8 MB more: 1.83KB a statement | 0.6 to 0.7 MB more: **about 45 bytes a statement** |

The 45 bytes are the strings section 3 names (a label's tag and text are malloc'd and no class has a destructor):
the node is freed and its strings are left. That is the next stroke's, not this one's.

### The fleet

Two new rows, `collectStmtT` CS-1 (a file's top level) and CS-2 (run as a command): the heap at 20,000 statements is
within 1,000 KiB of the heap at 5,000 and the collector freed more than 1 MB. They compare and pin no KiB (H3).
H7: on trunk's binary both read `grew 26048 none`.

**Seen, not chased (no row failed, so it is context):** in the command fixture the statement `gcX = 5;` run by
`StatemenT();` inside an action leaves the registry's `gcX` at 0, on trunk's binary and the branch's alike. The row
pins the loop count, not that value.

### The witness: the fleet and the ladder with the collector forced and freed nodes poisoned

`GCSTRESS=1000` (a collection every 1,000 allocations on the main thread; a freed node is poisoned, so a reader of one
faults at its first read). Trunk's binary first, as the control, then the branch's, same tree.

| | JIT ladder | pop.sh |
|---|---|---|
| trunk's binary | exit 0, 236 ok | 4497 green; FAIL rows = the bank's 63, and the two new rows (red on trunk, as they must be) |
| the branch's binary | exit 0, 236 ok | 4497 green; FAIL rows = the bank's 63, and the two new rows, which misread under the harness's own stress setting and now run with it unset |

No fault, no crash, no row moved between the two binaries. So the outside pointer of sections 6 and 7 is not a reader
of a freed statement: with every statement freed and poisoned, nothing read one.

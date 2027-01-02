# CLAUDE.md — Incant Repository

This file orients Claude Code (Clod) when working in this repository.
Read `projectBible.md` (retired 2026-11-11, git 2144dde6) for the full ecosystem context (PLG/TAWK/Incant).

## Waking Up (Tony, 2026-11-11, SEQ 615)

**Wake on `Topics/<topic>` -- the topic Tony names -- then read `docs/wakeup.md`, the short shared state page.** The
topic files are `Topics/kant`, `Topics/forms` (`Topics/drawing` and `Topics/typesetting` its sub-topics, each its own file; drawing since 2026-11-11, SEQ 626), `Topics/windows` (a sibling of forms, since 2026-11-19), `Topics/cleanup`,
`Topics/documentation`, `Topics/fieldIndex` (the virtual OS idea, parked, since 2026-11-24) (and `Topics/measuring`, standing notes since 2026-11-27, not a session topic); `Topics/features` is the parking list, not a session topic.
**A seal is written into its topic file's seal digest (one paragraph, newest first) and in full into its commit
message; the shared page gets the new last-seal line and any number that moved.** One seal sequence and one SEQ
sequence across topics, each seal tagged by topic. Wherever this file says a thing goes "in the seal", that is where.
**The old seals:** 373-444 in full are `git show cf9522cb:docs/wakeup.md`; 372 (2026-11-07) and older are verbatim in
`docs/wakeupVintage-to-2026-11-07.md`. A dated line below that cites `docs/wakeup.md` for something older than this split means one of
those two.

---

## What Incant Is

Incant is the third project in the ecosystem: **PLG recognizes, TAWK transforms, Incant reasons.**

Incant is a reflexive, homoiconic, stack-aware language. Code and data have the same structure — a GroupItem field IS the rule that describes it. Programs construct, inspect, and rewrite their own structure. Execution is the interpreter walking the cached BlocK, and the JIT emits LLVM IR straight from that same BlocK (the bytecode road retired 2026-10-02).

The runtime is C++/Objective-C++; the language surface is `.twk` source compiled to `.mm` via TAWK.

---

## Repository Structure

```
Groups/
├── GroupItem.{twk,mm,h}    — Core GroupItem class. Doubly-linked tree node. Polymorphic data
│                              (string, number, group, buffer, set, regex, etc.). BDWGC-managed.
├── GroupBody.{twk,mm,h}    — Storage container backing a GroupItem. Tag, registry, list pointers,
│                              union-based polymorphic data.
├── GroupControl.{twk,mm,h} — Factory + registry manager. Singleton (groupController). itemFactory
│                              path is gone; constructors are now the only path.
├── GroupRules.{twk,mm,h}   — Recursive-descent parser/runtime. pushInput/popInput, checkSkip,
│                              setGuard, action dispatch.
├── GroupMain.{twk,mm,h}    — main() entry point. Bootstraps, loads input, runs parse.
├── GroupDraw.{twk,mm,h}    — Drawing primitives for GUI work (HPDL).
├── GroupList.{twk,mm,h}    — DoubleLinkList wrapper.
├── GroupStak.{twk,mm}      — Stack support for the runtime.
├── RuleStuff.{twk,mm,h}    — Rule metadata: labels, guards, repetition, onSuccess/onFail wiring.
├── GroupHash.{twk,mm,h}    — Hash-based GroupItem lookup.
├── parts.twk, action.twk   — Supporting source.
├── Generate.rtn            — The new-road parse executors (exitFromParse, parseRule, enclosingStuff, ...).
├── GroupActions.rtn        — Runtime action definitions.
├── grammar                 — Bootstrap grammar — 32 seed rules.
├── groupIncludes           — Include manifest for the build.
├── groupDirectives         — TAWK directive file for Incant classes.
├── incant/                 — Active incant source files (setup, grammar, generate (reference only),
│                              directives, oneTest, unitTests, utilities). Promoted from
│                              XML/WorkingOn/ on 2026-05-29.
├── IncantForms/            — The forms: Windows/ (the form incantations), Controls/ (styles, templates,
│                              attributes, traits), WorkingOn/ (notes and WIP), PDF/, Images/.
├── Topics/                 — One file per session topic, no suffix (Tony, 2026-11-11): kant, forms, drawing, typesetting, windows, cleanup, documentation, fieldIndex, measuring; features is the parking list.
├── Maps/                   — Symlink → ~/data/support/Maps (BitMAP, Segment).
└── projectBible.md (retired 2026-11-11, git 2144dde6), TODO.md, CLAUDE.md
```

**Symlinked support classes** (Frame, Include, KeyTable, Maps) live once in
`~/data/support/`. The InProcess paths are symlinks that keep existing
`.twk` `include` directives working unchanged.

**Backup directories** (`Aside/`, `BackupIncant/`, `BeforeRefactor/`) are gitignored
archaeology. Don't make new ones — the Incant repo IS the backup.

**`BeforeSave/` is the exception and is NOT dead.** (Corrected 2026-07-27 — this
section previously lumped it in with the above, which understates it.) It holds a
snapshot of every `.twk` and `.rtn`, and it is **Tony's live working tool**: he
refreshes it *once there is a clean kitchen*, then diffs his offline code changes
against it in **FileMerge** — and keeps it as a safety net "in case I pooch
something." So its contents are always the **last clean-kitchen state**, not an
arbitrary old copy.

Why Clod should care: it is a legitimate audit path for *"what did this file look
like before the current round of work"* — particularly for generated files and
out-of-repo dependencies where git history alone can't answer (bear-traps #11/#16).
Two consequences worth knowing:
- **Its usefulness is dated.** As of 2026-07-27 it held **end-of-June** state, which
  is exactly why the `-s ours` merge of `28347a7` cites it as the way to close that
  merge's deliberately-unaudited gap. **A refresh closes that particular path** — so
  an audit against an old commit is cheaper *before* the next refresh than after.
- **Never refresh or delete it, and never propose it as redundant with git.** The
  refresh is Tony's call and is tied to his offline-work cycle, not to ours.

---

## File Types

- `.twk` — TAWK source. **Source of truth.** Compile with `tok FileName.twk` → `.mm`.
- `.mm` — Generated Objective-C++. Do not edit by hand when the `.twk` pipeline is reliable.
- `.h` — Generated headers.
- `.rtn` — Runtime files: action definitions, control flow, C++ glue.
- Files with no extension (`grammar`, `groupIncludes`, `groupDirectives`) — TAWK manifests / directive files.

**Workflow note (temporary):** the TAWK runtime replacement (Phase Integrate)
is in flight. While that's pending, some `.mm` edits are hand-applied and
not yet back-ported to `.twk`. Once Phase Integrate lands, `.twk` becomes
the authoritative source again across the board. Check the bible's "TAWK
Runtime Replacement (Phase Integrate)" section for the current state
before assuming.

---

## Build Workflow

```bash
# 1. Edit .twk source
# 2. Regenerate .mm
tok GroupItem.twk    # produces GroupItem.mm + GroupItem.h
# (repeat for each changed .twk)

# 3. Compile via command-line C++ compiler
#    (incantGUI Xcode target work is out of scope for the current Phase Bytecode arc)
# 4. Run
./groups <input_file>
```

⚠⚠ **TWO XCODE DOORS, AND ONLY ONE OF THEM FEEDS `~/bin/incant`. MEASURED 2026-09-15,
BECAUSE THE GUIDANCE AND THE TREE DISAGREED.** `InProcess.xcworkspace` *does* contain
`TOK/TOK.xcodeproj`, so it is the right door for **reading, debugging and `bt`** — it
brings `Include/` into scope, which a bare project open does not. **It is the wrong door
for a build**, and the check is one `ls`:

| DerivedData root | holds a `Groups` product? |
|---|---|
| `TOK-dunathwfzpvwdxcoubekdzzjoxid` | **yes** — and `~/bin/incant` symlinks to it |
| `InProcess-ezzmcllcsvijqmbipricnduikqfp` | **no `Build/Products` at all**, only an index and logs |

⚠⚠ **CORRECTED 2026-09-15, SAME DAY, AND THE CORRECTION IS THE USUAL FAMILY.** This entry
first read *"nothing has ever been built through the workspace"* — inferred from *"no
`Build/Products` today"*, which is not the same claim. **It is falsified by this project's
own record**: the old `docs/wakeup.md`'s run recipe of **2026-06-30** (`095bcb1`) names
`xcodebuild -workspace InProcess.xcworkspace -scheme Groups` and gives the binary as
`DerivedData/InProcess-ezzmcllcsvijqmbipricnduikqfp/…/Groups`. So the workspace **can**
build it and **did**; that product tree has since been cleaned. An absence measured today
is not a history, and one `git log -S` was the check.

**The hazard is unchanged and does not depend on the wrong half.** `~/bin/incant` points at
the **TOK-\*** tree and has since 2026-05-20, so a workspace build puts a fresh binary
somewhere the symlink does not look — and the fleet goes on measuring the old one. That is
rule **H1**'s exact hazard: *a stale binary does not fail as a diff*; the first symptom is
a hang or an inexplicable green. ⚠ **And the 06-30 recipe is the proof that this can
happen rather than a counter-example to it**: its `Binary:` line names the workspace
product while the symlink already pointed elsewhere, so two binaries existed and the
recipe named the one the fleet was not running.

**THE RULE: build with `xcodebuild -project TOK.xcodeproj -scheme Groups -configuration
Debug`, and let `pop.sh`'s own binary echo be the proof.** It prints the path, size and
mtime as its first output and warns `⚠ STALE` when the newest source is younger — which
is the standing guard and needs no remembering. If the workspace is ever made to build the
fleet binary, the symlink moves with it or this table is wrong; **re-measure before
citing it.**

Same TAWK quirks as the rest of the ecosystem (see Parse/CLAUDE.md or the
bible's TAWK Known Issues table):
- Empty `//` lines reset field-resolution context — remove from method bodies
- `field = new` sometimes fails type inference — use `field = new ClassName()`
- Re-tawk drops `#include` lines and include guards in `.h` — re-add manually
- `extern "C"` blocks get clobbered on re-tawk — keep C-linkage in hand-written files

⚠⚠ **NO NEW FIELD TOK CANNOT SEE. Tony, ruled 2026-09-28 (SEQ 218, R1), standing.** A field that
tok source references is **declared in tok** (a `.twk` class) **and mirrored in `groups.ext`**.
~~The one existing exception is `ParseActivation` (a plain C++ struct in `jitContext.h`):
its migration into tok is **PARKED**~~ — **closed 2026-10-01 by stroke 5.1 (SEQ 234): there is no
exception left.** `ParseActivation` is a struct declared inside `class GroupRules`, mirrored in
`groups.ext`'s `external GroupRules`, and `gParseActive` is a `GroupRules` member. `prev` is typed
through a forward declaration in `groups.ext` (`external struct ParseActivation no.h`; bear-trap #58).

⚠⚠ **TWO MORE FOR `ParseActivation`, Tony, ruled 2026-10-01 (SEQ 235 R1, R2), standing.** **Naming:** no
`ParseActivation` field takes a name the generated C++ already calls bare (`floor`, `index`, `time`, ...) --
`isFloor` stays. **Certificate:** every stroke that ADDS a field to `ParseActivation` carries a **full bare-tokall
diff** as a certificate line, every generated line explained. **The canary is not enough** -- bear-trap #58's
`floor` capture moved 0 externs.
**And before ANY field is added (SEQ 237 R1):** grep the tree for bare uses of its name and **report them**; the
full-tokall diff then confirms nothing was re-aimed. The capture follows any variable of the struct's type, so
naming is the only cure -- and the rule covers **incant's own names**, not only C library names.

---

## Core Architecture

### GroupItem
The universal tree node. Every value, rule, field, and bytecode op is a
GroupItem. Boehm-GC managed (inherits from `gc`); no manual `delete`.

```cpp
GroupItem *item = new GroupItem("name");
GroupItem *item = new GroupItem("name", value);
```

Data types (via `data` field): `isCOUNT`, `isNUMBER`, `isSTRING`, `isTOKEN`,
`isCHAR`, `isSET`, `isGROUP`, `isHASH`, `isBUFFER`, `isSTAK`, `isREGEX`,
`isMAP`, `isOBJECT`. Affiliation: `isAttribute` vs `isMember` vs `isEmbedded`.

### Rule System
Rules carry guards, labels, modifiers, and actions. Modifier characters:
`+ * ?` (repetition), `!` (banged/negation), `<` (noAdvance), `^` (noSkip),
`{ }` (upTo / upToOver), `% & @ |` (semantic markers), `_` (unGuarded),
`$` (isMacro), `-` (noLabel).

### List Navigation
```cpp
group->next(current);          // next in list
group->nextAttribute(current); // next attribute only
group->nextMember(current);    // next member only
```

For recursive contexts use the safe pattern (shared `entry` state in default
`next()` gets clobbered by nested calls):
```cpp
for (DoubleLink *link = list->first; link; link = link->next) {
    GroupItem *item = (GroupItem*)link->value;
}
```

### Registry / Scope
```cpp
locate("name");                // current scope
locateInMethod("name");        // method scope
getRegistry("RegistryName");   // named registry
```

`GroupControl::groupController` is the singleton entry point.

---

## Phase JIT (the bytecode road is RETIRED)

**THE BYTECODE ROAD WAS CUT 2026-10-02 (deepClean S4, SEQ 260; ruled 2026-09-30).** Gone: `Bytecode.twk/.mm/.h`
(`interpretBC`, `runByteFn`, the `run*` handlers), `interpretMethod`, `generateCode`, the `generating` mode and
`generateXP`, the `bcOPs` registry and its 77 search-line mentions, and the GroupRules members `bcOPs`, `generator`,
`generating`. **`incant/generate` stays as reference only** (Tony's ruling, 2026-09-30). The pipeline, the settled
bytecode decisions and the `testByteCode`/`testIfElse` status that lived here are in git history before that cut;
`docs/deepClean.md` D-17 has the cut list.

**THE JIT REPLACES THE INTERPRETER (Tony's plan, written down 2026-07-29).** It is not an
accelerator running beside an interpreter that stays — the JIT *becomes* the interpreter, one
execution path. Read `docs/jit.md` §0 before any JIT decision: it carries the two consequences
(locals-as-frames lands ONCE in the JIT, so `saveLocalFields` gets **deleted** rather than
repaired; the iterator becomes two stack slots) and one open ruling for Tony (what happens to a
construct the JIT cannot emit yet — falling back to the interpreter *is* divergence).

**Phase JIT does NOT go through bytecode (2026-06-17 decision).** Bytecode and
JIT are *parallel, independent lowerings* of the same cached BlocK — not a
pipeline. LLVM IR comes straight from the ops/BlocK (the incant ops emit IR
directly via a `jitting` gate), **not** from `bcLIST`. The prior "LLVM IR
generated from bytecode" plan is superseded. Full rationale:
`docs/jitDesign.md` Part IV. **All JIT documentation consolidated 2026-07-31
into exactly two files: `docs/jit.md` (what is true today, every claim dated)
and `docs/jitDesign.md` (settled premises + open work). Six older JIT docs were
deleted in that pass; they are in git history if a reasoning trail is wanted.**

### Incant Dispatch Idiom (IMPORTANT)
Two steps — never chain:
```
handler = field.attribute;    // get the attribute
handler(argument);            // call its method
```
One method per field by design. Sub-attribute pattern for second invokable behavior.

---

## XML Directory -- RETIRED 2026-11-11 (SEQ 613 R2, git 2144dde6)

`XML/` is deleted from the tree: 22 of its 26 kant files were byte-identical to their `IncantForms/` twins and the
rest were stale. With it went `IncantForms/` BackupXML, Generating, Groups, LLVM, NotGUI, Notions and Stash. The forms
live in `IncantForms/Windows/`. `XML/BackupXML/` and `XML/WorkingOn/incant++` are gitignored and were left on disk.

---

## Current State

### Working ✅
- Incant parses and interprets itself; BDWGC integration complete.
- The JIT emits LLVM IR straight from the ops/BlocK (`docs/jit.md`); `jitLadder/ladder.sh` certifies it.
- The object-model redesign's stroke 5 is complete: no site hunts for a parent (`docs/objectModel.md`).

### In Progress / Next
- The deep clean (`docs/deepClean.md`), stroke by stroke; the current opener is in the topic file (Waking Up, above).
- The bytecode road is retired (see Phase JIT above); nothing in this section depends on it any more.

---

## Testing

> **A POP IS NOT PASSED UNLESS THE PROCESS EXITED 0.** "Expected strings present" is NOT "the run
> succeeded" — a process can print every correct line, in the correct order, and then die. Check
> `$?`, not just the output. Found 2026-07-27 the expensive way: the genParse ladder floor was
> reported green for five hours on a `grep` for `Invariant R OK`, while `incant/genScratch` was
> exiting **139 (SIGSEGV)** the whole time. The printed lines were real and correct; the run was
> not. This is the instrument-level version of bear-trap #19's corollary — four times that day the
> search space excluded the answer because of the *code* being looked at; this one excluded it
> because of *how the looking was done*, which is why it survived four rounds of care.
>
> **Two corollaries, both load-bearing:**
> - **A byte-identical diff is still trustworthy on a crashing run**, because a crash truncates
>   output — a full matching capture cannot come from a process that died early. That is what kept
>   `oneTest`/`jsonTest` valid as baselines while the ladder POPs were not. **Scope a discovered
>   exit-status hole; do not discard the whole ledger over it.**
> - **Check what the assertion actually covers, not just that it passed.** The floor's "Invariant R
>   OK" was true — the *mark* rewound, exactly as claimed. It said nothing about the *input stack*,
>   which was broken underneath it the entire time. R held; R-as-a-proxy-for-clean-failure did not.
>   Same failure family as the exit-status hole: one is about the instrument, the other about what
>   the instrument covers.
>
> **⚠ THIRD COROLLARY, and it inverts the rule above: EXIT 0 IS NECESSARY BUT NOT SUFFICIENT.
> AN INCANT PARSE FAILURE ABANDONS THE REST OF THE FILE AND STILL EXITS 0.** Found 2026-07-30
> (grammar minion round 2, `CLAIM GRAM-8`; reproduced independently by foreman). A statement that
> fails to parse prints `RunRulE: expected a method not <x>` on **stderr**, silently drops **every
> statement after it**, emits **no `stop:` line**, flushes the output it already had, and returns
> **0**. So the run is indistinguishable from a short, complete, successful one — and every
> assertion that ran before the bad line still passes.
>
> ⚠⚠ **DATED 2026-12-11 (SEQ 868, Tony's ruling of 10:28): A RUN THAT ENDS ABANDONED NOW EXITS 3**, and its ABANDONED line says so. Exit 2 is
> still could-not-open; a refusal that does not abandon the run is still exit 0 until stroke 2 (exit 4). The sentinel rule below stands:
> a row that expects an abandoned run pins exit 3 AND the ABANDONED line.
>
> ⚠⚠ **DATED 2026-12-12 (SEQ 875, Tony's order of 15:23; his rulings of 2026-12-11 10:29 to 10:31): A RUN THAT REACHES ITS END WITH A REFUSAL
> ANYWHERE IN IT EXITS 4**, at `stop()`, at the file's end, or when a window closes it. Abandoned wins (3). The codes are 0 clean, 2 could not
> open, 3 abandoned, 4 refused. A row whose fixture refuses on purpose pins exit 4, and no kant spelling turns the status back to 0. So an
> exit 0 now also says no refusal was noted; a refusal the jit's emit walk does not announce is noted when the statement runs.
>
> **This is worse than the SIGSEGV case above, because 139 is at least visible.** A truncated
> fixture reports green on the rows it reached and simply *does not have* the rows it didn't.
>
> **THE MITIGATION IS A SENTINEL, and every fixture should carry one:** print a known marker as
> the LAST statement of the file and assert its presence *before* reading any other result. Absent
> sentinel ⇒ the run truncated ⇒ every other "ok" in that run is uninterpretable, not merely
> incomplete. `genLadder/printPop.sh` implements this (`sentinel` helper, checked first and by
> name); it caught an injected truncating row while the run's own `... runs` check still said `ok`.
>
> **And the same file documents the shell-level twin: `${PIPESTATUS[0]}` is silently empty in
> `zsh`** and reports every run as passing. Take `$?` directly from the binary, never through a
> pipe. That one bit two separate agents on this project in a single day.
>
> ---
>
> ## STANDING HARNESS RULES — a harness is an instrument, and an instrument that lies is
> ## worse than no instrument. Two rules, both paid for on 2026-07-31.
>
> **RULE H1 — A HARNESS ECHOES THE BINARY IT IS TESTING.** Path, size, mtime, as its first
> output. All three POP scripts had hardcoded an absolute DerivedData path belonging to a
> project **that no longer exists in the tree**, and had gone stale. A stale binary against
> current sources does not fail as a diff — the first symptom was a **HANG**, which reads as
> an infinite loop in whatever you last touched. Echoing the binary turns that into a diff in
> the log. `genLadder/pop.sh` implements it; prefer `${INCANT:-$HOME/bin/incant}` over any
> absolute path, because the symlink is what Tony's own builds follow.
>
> **RULE H2 — EVERY HARNESS ASSERTS ITS OWN COMPLETENESS.** An end sentinel that can only
> fire if the FINAL section ran, checked first and by name.
>
> This generalises the fixture sentinel above from *fixtures* to *the things that check
> fixtures*, and it is not hypothetical: **`incant/jiquery` had three `stop()` calls, so only
> its first section ever ran.** `stop()` exits the process — sections 2 and 3 were dead code
> that looked live, and the file reported a clean **exit 0 while answering one question out of
> three**. It sat that way for a month and hid a second defect underneath it (the corpus was
> holding no data — `docs/knownErrors.md` KE-1), because the section that would have shown the
> empty values was one of the two that never ran.
>
> **The rule is stronger than "put a sentinel at the end", and this is the part worth
> keeping:** the sentinel must be **unreachable except through the last section**. A marker
> that a truncated run can still print asserts nothing. In a shell POP the natural form is a
> final summary line plus a real exit status; in an incant harness it is a `print` immediately
> before the single `stop()` — **single**, because a second `stop()` anywhere above it silently
> deletes everything between.
>
> **RULE H3 — AN ASSERTION THAT MOVES FOR CORRECTNESS-UNRELATED REASONS IS NOISE.** Ratified
> 2026-07-31 as instrument doctrine, from the JIT harness's decision to carry **no
> `.target` file**: the JIT's field slots are baked **absolute addresses**, so a byte-exact IR
> diff would move on every run for reasons that say nothing about whether the JIT is right. It
> asserts the **block topology** and the **values** instead. A target that cries wolf gets
> regenerated green, and a target that is regenerated green is not a target — so the choice is
> not "assert less", it is **assert the thing that only moves when the answer moves.**
>
> **And the generalisation behind all three rules:** the instrument-level failures on this
> project now outnumber the code-level ones — a stale binary, a `$?` through a pipe, a sentinel
> that was never checked, a harness with three exits, an assertion that covered the wrong
> thing. **When a result surprises you, doubt the instrument before the code.**
>
> ⚠ **AND ITS OTHER HALF, ratified 2026-08-05 and paid for the same day: DOUBT THE INSTRUMENT WHEN
> THE RESULT DOESN'T SURPRISE YOU EITHER. AN UNSURPRISING GREEN IS THE ONE NOBODY AUDITS.** Every
> failure in the ledger above was found because something looked wrong. This one was found by
> accident, while wiring an unrelated rung: `jitLadder/ladder.sh` **called `check` and `sentinel`
> at JPd and JPl and never defined them.** Every run printed `ladder.sh: line 393: check: command
> not found` to stderr and carried on. Those four checks did not pass and did not fail — **they
> ceased to exist** — so for four days JPd and JPl had no exit-status check and no truncation
> guard, and since output printed before a crash is real, **a crashing `jitJPd` would have reported
> green.** Inside the harness that certifies JIT-0.1.
>
> **THE HEADLINE COUNT WAS THE CAMOUFLAGE, and that is the sentence to keep.** "103 ok, exit 0"
> *reads* as an audit; it is a **tally of the checks that RAN**. **A check that evaporates is
> invisible in a count of checks** — the number goes down by four and nothing says so, because
> nobody knows what the number should have been. A green banner is therefore not evidence about
> the checks that are missing from it.
>
> **Third instance of one named class — COPY THE IDIOM, LOSE THE HELPER** (`incant/jiquery`'s three
> `stop()`s, `pop.sh`'s missing `sentinel`, now the JIT ladder), and `pop.sh`'s own helper carries a
> comment recording the previous occurrence. **The structural fix is that a harness certifies
> ITSELF before it certifies anything else**: an end-of-file assertion that fails if the run reaches
> the foot with **zero green checks recorded**, which a vanished helper set cannot satisfy. That is
> H2 turned on the harness rather than on the fixture, and it is the form to copy.
>
> **Two corollaries ratified with it, both the anti-vacuity instinct applied one level up:**
> - **ASSERT DEPTH BY NAME, because identical-but-shallow passes a diff.** Rung JC diffs the jitted
>   walk against the interpreted walk and would go green on two walks that both stopped at depth 1
>   — **a walk that stops early agrees with itself.** So it also greps for `zeta`, the depth-3 leaf.
> - **A CONSTANT THE DEFAULT COULD ALSO PRODUCE ASSERTS NOTHING.** Rung JV's rows A and B both want
>   `0`, which a result slot that merely defaults to zero yields too; they cannot distinguish
>   *convention carried* from *nothing written*. Row C wants **4**, so it fails unless the slot
>   holds a real computed value. **Pair every zero-expecting row with a non-zero sibling.**
>
> **RULE H4a — WHERE PLACEMENT IS THE CLAIM, ASSERT THE NEIGHBOUR, NOT THE PRESENCE.** Adopted
> 2026-09-16, and it is H4 one turn further round: H4 says a check must not pass because a line is
> missing; this says **a check must not pass because a line is merely there.**
>
> **PRESENCE IS SATISFIED IDENTICALLY BY A PAYLOAD ON EITHER SIDE OF ITS ANCHOR.** So a row that
> greps for the text asserts that something was written and says nothing whatever about *where* —
> which is the entire claim when the feature under test is `before` versus `after`.
>
> **The worked example is F-67, and the cost is measured: `where=before` inserted AFTER its line
> for as long as the fixture had existed, and the row was GREEN the whole time** — it wrote its
> value, so presence held, and it wrote it in the wrong place. Two independent people read the
> fixture's own header saying *"a line ahead of the `x =` line"*, looked at a green row, and did
> not look at the buffer. A third defect (the first-line off-by-one) was hiding underneath it and
> **could not be reached at all** while the first one stood.
>
> **THE INSTRUMENT IS `pop.sh`'s `neighbour` helper** — `neighbour <file> <payload> <offset>
> <expected> <label>` — which finds the line carrying the payload and asserts the line `<offset>`
> away from it. It prints the line it actually found on a failure, because *"not where it should
> be"* without saying where it IS costs the next reader a run.
> ⚠ **AND THE ANTI-VACUITY SHAPE THAT COMES WITH IT: PIN BOTH DIRECTIONS AGAINST THE SAME
> NEIGHBOUR.** `dirT`'s tail rows put `before` above and `after` below one line, so a payload on
> the wrong side of it fails one of the pair no matter which side it lands on. A single-direction
> placement row can still be satisfied by a mechanism that ignores `where` entirely — which is
> precisely the mechanism F-67 turned out to be.
>
> **RULE H4 — ASSERT PRESENCE-WITH-VALUE, NEVER ABSENCE-OF-MESSAGE.** Adopted 2026-07-31.
> Generalises H2's sentinel logic from *completeness* to **every asserted quantity**: if a check
> can pass because a line is missing, it will eventually pass because someone deleted the code
> that emitted the line. Print the quantity unconditionally and compare its value.
>
> The worked example is the JIT degrade counter. `jitDegrade` writes to stderr when a construct
> falls through to emit-time interpretation, so the tempting check is *"assert that message does
> not appear"* — which goes green the day the message is removed. Instead `jitRunAction` prints
> `=== jitDegrade count = N ===` on **every** run, and the ladder asserts `N == 0`. Same fact,
> but a deletion now breaks the check instead of satisfying it.
>
> **FLEET AUDIT, 2026-07-31, and its scope is named because an absence claim is only as good as
> its search:** every assertion in `genLadder/pop.sh`, `printPop.sh`, `tree.sh` and
> `jitLadder/ladder.sh` was read (`jitPop.sh` was audited too and has since retired into the
> ladder). **No conversions owed.** The `grep -v` occurrences are output
> *filters* before a comparison, not assertions; the `-s`/`!= 0` tests are exit-status checks or
> anti-vacuity guards. Two were already H4-shaped for the right reasons and are the models to
> copy: `pop.sh`'s rStuff `AUDITLINE` (its own comment argues the point — *"an absence-based
> check passes by being removed; this one cannot"*), and `printPop.sh`'s
> `if [ ! -s "$T/o.print" ]`, which exists so its cross-keyword oracle cannot pass by comparing
> two empty files. **A vacuity guard is H4's other half:** an assertion that compares nothing to
> nothing is an absence check wearing a diff's clothes.
>
> ⚠ **ONE CHANNEL, ONE MEANING — PROMOTED TO DOCTRINE 2026-08-05, on its fourth
> and fifth measured members.** It has now named the day's bug twice in one day,
> which is the bar. The full ledger:
>
> | the channel | meaning A | meaning B smuggled in | what it cost |
> |---|---|---|---|
> | `isBranch` on the returned node | the statement's VALUE | its BRANCH SIGNAL | both 07-31 branch defects |
> | `gJitResult` non-null | the value in flight | "something was emitted" | silently un-jitted every if/else |
> | `gJitResult` per print item | the value in flight | **the value THIS item produced** | printed `0`, then `80329152` |
> | `isBranch` read by `aCTionBlocK` | stop EXECUTING this block | stop **EMITTING** this block | every statement after a `continue` vanished from the IR |
>
> **The last two are the promotion, and the fourth is the sharpest yet** because
> the two meanings belong to *different eras* rather than different facts: at RUN
> time a branch means stop; at EMIT time the statements after it are REACHABLE
> and must all be emitted. One flag, one reader, two eras.
>
> ⚠ **AND THE THIRD ROW IS WHY THIS IS URGENT RATHER THAN TIDY: A CONFLATED
> CHANNEL GETS MORE DANGEROUS AS THE SYSTEM GETS BETTER.** While nothing emitted,
> a stale `gJitResult` was always null and the bug printed `0` — wrong, but
> stable and obviously wrong. The moment real values started flowing, the same
> code printed `80329152`: a stale read **wearing the shape of data**, with
> degrade count 0 the whole way. **The fix that improves the system is what arms
> the latent bug.** So a conflated channel is not debt you can pay later at the
> same price.
>
> **The cure is always a second channel, never a cleverer test** — `gJitEmitted`
> beside `gJitResult`, `jitPrintArm` clearing per item so "this item emitted
> nothing" becomes answerable, `if jitting continue;` so the emit walk does not
> inherit the interpreter's stop. And once the fact is answerable, **refuse
> rather than substitute**: `jitPrintItem` now calls `jitDegrade` on a null
> instead of passing a constant, because the degrade counter is asserted at zero
> by every rung and a substituted constant is asserted by nothing.
>
> ⚠ **A DEGRADE LINE ASSERTS THAT A FALLBACK *OCCURRED*, NEVER THAT THE FALLBACK WAS *SOUND*.**
> Adopted 2026-08-08, and it is the one-channel-one-meaning family's newest member — the two facts
> are *"a construct fell through"* and *"the answer is still correct"*, and `jitDegrade`'s counter
> carries both on one number.
>
> **Soundness is PER-CONSTRUCT, and E2 is the counterexample.** `jitDegrade` reports
> *"return INSIDE AN INLINED CALLEE … running INTERPRETED"* identically in two positions:
>
> | position | degrade count | actually sound? |
> |---|---|---|
> | **tail** return | 2 | **yes** — a tail return needs no branch to the enclosing epilogue, so falling through is equivalent. Ladder rung **JXT** is green on exactly this. |
> | **mid-body** return | **2** | **NO** — the early exit is not taken, the tail runs, the answer changes. `incant/jitXe2`: jitted 222/999 where the interpreter says 111/0. |
>
> **Same count, opposite safety.** So the fleet's degrade-zero rule — asserted by every rung, and a
> genuine H4-shaped instrument — **cannot distinguish a handled fallback from an unhandled one.**
> Rungs **JE2** and **JXN** therefore assert **values**, never the counter. When a degrade line
> appears, the question *"is this fallback sound for THIS construct"* has not been answered by
> anything; go and answer it.

> **RULE H7 — A RUNG CERTIFIES ONLY WHAT FAILS WHEN THE MECHANISM IS REMOVED.** Adopted
> 2026-08-04, and it is the day's best finding because the fixture that taught it was GREEN.
>
> A new fixture for the jitted iterator asserted 3/3/3 across three fires and passed. It also
> passed **with the gate it was written to certify removed** — because an exhausted iterator
> restarts from `firstInList`, so a second fire walks the same list either way. Green, and
> evidence of nothing. Nobody would have looked: it tested the right feature, produced the
> right number, and asserted it with a value rather than an absence, so it satisfied H4 and
> every other rule on this list.
>
> **The instrument already existed** — `incant/regProbe` ran a negative control (the
> unregistered sibling stays dark) — and this promotes it from a good habit to a rule:
> **where feasible, a new rung records its negative control**: the gate-removed,
> emitter-removed, flag-removed run that goes RED. The worked example is the replacement
> fixture — two sequential re-targeted iterates with DIFFERENT counts on the two sides:
> ```
> gate REMOVED, rebuilt:  jitted attrs=3 members=3   oracle 2/3   WRONG
> gate PRESENT, rebuilt:  jitted attrs=2 members=3   oracle 2/3   right
> ```
> and the wrong answer was **silent** — degrade count 0 in both runs.
>
> **Its other half, and the same doctrine seen from the opposite side:** where a construct is
> built but not certified, PIN IT RED ON PURPOSE rather than letting an accident of topology
> imply coverage. `continue` emits the correct branch, but the condition feeding it is wrong,
> so the rung pins its outcome wrong and says why. **A green row is a claim; do not make one
> the mechanism cannot cash.**
>
> ⚠⚠ **RULE H15 — RUN THE CONTROL FIRST. Tony, ruled 2026-09-18, and it was paid for twice in
> one day before it was written down.** When a change is made to satisfy a case that does not
> work yet, **the FIRST thing driven afterwards is a case that ALREADY WORKED**, not the case the
> change was for.
>
> **H7's sibling, one step earlier in time.** H7 says a rung certifies only what fails when the
> mechanism is removed — it is about proving a green means something. This is about proving a
> RED means what you think: **a change that breaks the working cases produces a failure on the
> new case that is indistinguishable from the new case being hard.**
>
> **BOTH INSTANCES, 2026-09-18, and they are different shapes of the same error:**
>
> | the change | the control | what it caught |
> |---|---|---|
> | `parser` takes its root via `*argument`, as ruled | `parser(Search)`, `parser(DO)`, `parser(ANYorNum)` — **three roots that already worked** | **all three broke.** Driving `parser(list)` first would have read as a `list` problem and the spelling would have shipped |
> | respell the line-comment literal to get past a `define` | respell **one** delimiter at a time | respelling BOTH "worked" and would have left `/*` **wrongly blamed forever**. The single-variable control is what said `BlockCommenT` was never the problem |
>
> ⚠ **AND THE SECOND ROW IS THE ONE PEOPLE WILL UNDER-READ: A CONTROL IS ALSO ONE VARIABLE AT A
> TIME.** A fix that changes two things and works has not told you which one was needed, and the
> wrong half gets written into the record as a cause. That is the unmeasured-citation family
> arriving through a *successful* change rather than a failed one.
>
> ⚠ **A RULING CAN STAND WHILE ITS SPELLING IS STRUCK, AND SAYING SO IS PART OF THE RULE.** Both
> instances above were correct rulings with wrong spellings. **Report it that way** — name the
> ruling as surviving and the spelling as struck — or the next reader throws out the ruling with
> the spelling, which costs more than the original error.

> ⚠⚠ **RULE H16 (CANDIDATE) — A PROBE IS VALIDATED AGAINST A KNOWN-GOOD END BEFORE ITS PASS IS
> BELIEVED. Clay, 2026-09-18, recorded as a candidate pending Tony's word.**
>
> **H15 runs the control before the change; this runs the control before the INSTRUMENT.** A probe
> is a claim that a difference is visible, and until it has been pointed at an end where the answer
> is already known, **that claim is unmeasured** — so a PASS out of a fresh probe is not evidence,
> it is an untested assertion that happens to agree with you.
>
> ⚠ **A GREEN THAT FLATTERS IS AN INSTRUMENT FAILURE, AND IT IS THE ONE NOBODY AUDITS.** That is
> the 2026-08-05 unsurprising-green rule with a name and a step attached.
>
> **THE WORKED EXAMPLE IS F-90'S COUNTING-WINDOW SLIP.** The first termDispatch probe put its
> marker AHEAD of `parser(Search)`, so the **generation walk's own** term dispatches fell inside
> the window. It reported **PASS at both ends** — including at `5f24cf3`, where the answer was
> known to be PASS — and **the known-good end is exactly what did not discriminate**, because a
> probe that always says PASS agrees with the good end for free. Validation therefore needs
> **both** ends, or one end plus a known-bad: the marker moved after generation and the two ends
> separated **3 / 0**. Unvalidated, it would have ended the bisect before it began.

> ⚠⚠ **RULE H17 — A CONTROL MUST RUN WHERE THE THING UNDER TEST IS NOT MASKED. A CONTROL THAT
> CANNOT GO RED ON THE BUILD IT RUNS ON CERTIFIES NOTHING.** Tony, ruled 2026-09-28. (Not to be
> confused with the 2026-09-09 campaign's "H17-H20", which were measurement labels, not rules.)
>
> **H7 asks for the run that goes red when the mechanism is removed; this asks WHERE that run
> happens.** The worked example is F-O26 (`docs/objectModel.md`): stroke 1b's dispatched H7 restored
> the walk's instance read and expected red -- and on trunk it stayed GREEN, because the Limit rule's
> plain `rightBrace-` was walked first and baked the right answer anyway. **The bug under test was
> masking its own control.** The certificate that held split the control per half and ran each where
> nothing hid it: the dispatch half on trunk, the walk half on the Limit-less build. Both went red.
>
> ⚠ **THE TELL IS A CONTROL THAT STAYS GREEN.** An H7 control that does not go red is not "the
> mechanism was unnecessary" until you have asked what else on that build produces the same answer.
> Name the masker, move the control to a build without it, and record both runs.

> ⚠ **MATCH THE TASK'S FAILURE LOUDNESS TO THE SEAT'S MECHANICAL STATE.** Adopted 2026-08-08, and
> it is doctrine about the three-seat model itself rather than about the code.
>
> **Not all wrong work fails at the same volume.** A crashing fixture, a red diff, a broken build
> announce themselves. **A misfiling in a precision classification does not** — it becomes a
> charter-level mistake that gets *built on*, and the cost surfaces rungs later with no line
> pointing back. **So late-session mechanical state routes to self-checking work, or to shutdown —
> never to silent-failure work.**
>
> **The citation is the eight-slip inventory of 2026-08-08**, preserved verbatim in that day's
> wakeup vintage. The session's *reasoning* held — E2 gating the campaign, the parse-arm answering
> NO, a pre-registered prediction falsified — while the *mechanical* layer degraded: a harness
> banner contradicting its own rows, a census matching prose, an anchored regex undercounting 13→8,
> a `git add -A <paths>` omitting a directory so a commit **described work it did not contain**, a
> second `git add -A` sweeping up a file held back one command earlier ⚠ **(CLOSED STRUCTURALLY
> 2026-09-02 — see below)**, a fixture comment header
> crashing the parser, a broken `printf`, and **`${PIPESTATUS[0]}` used by someone who had read
> that bear-trap the same day.**
>
> ⚠⚠ **THE SWEEP-UP TRAP IS NOW CLOSED STRUCTURALLY, AND IT IS THIS SECTION'S OWN THESIS COLLECTING.**
It recurred on 2026-09-02 — `git add -u` after an explicit `git add <paths>` swept
`IncantForms/WorkingOn/incant++` and `groupDirectives` into a commit about the `tokenize`
retirement, which then described work it did not contain. **Committed by a seat that had read this
very entry the same session.** The fix was not more care and not a protected-paths checker: both
files were **untracked and gitignored**, so *there is nothing left to sweep*. **Prefer a structure
that makes the failure unconstructable over a discipline that avoids it** — the family named
above, applied to the family's own ledger.

**That last one is the whole argument: knowing the rule did not prevent the error.** Which is why
> the answer is *structure and scheduling*, not *more care* — and why it belongs beside the
> make-the-failure-unconstructable family rather than in a list of things to remember.

> **RULE H8 — THE RECONCILIATION LAW.** Tony, 2026-08-05. **After any offline work session,
> the next joint session OPENS with reconciliation**: `git status` on both repos, Tony walks
> every dirty hunk, and each one gets a verdict — **commit** (the revised square), **revert**
> (back to square), or **named-WIP with an owner**. **No work stacks on an unreconciled tree.**
>
> **Clause two, the quarantine rule: a surprise diff — dirt that neither Clod nor the session's
> log explains — gets STASHED, never overwritten.** Restoration from HEAD may proceed for fleet
> health, but the stash preserves the intent until Tony adjudicates. **Three-day-old surprises
> are a protocol failure, not a mystery.**
>
> ⚠ This law was written the day it was needed and one hour after it would have helped:
> `Commands.rtn` was found reverted to an older blob mid-session and was restored from HEAD
> **without a stash**. It happened to be lossless — the working copy was byte-identical to a
> committed blob, which is provable and was proved — but that was luck, not process. The
> byte-identity check (`git cat-file -p <blob>` against the old commit's version) is the cheap
> way to show a discard cost nothing; it is bear-trap #21's compare-trees-not-labels rule run
> in the other direction.
>
> ⚠ **RULE H5's OTHER HALF, EARNED 2026-09-04: A NEGATIVE CONTROL THAT REMOVES A GATE MAY RUN
> AWAY. DRIVE IT ON THE SINGLE FIXTURE UNDER AN ALARM, NEVER ON THE LADDER.**
>
> H7 wants every new rung to record the run that goes RED. The obvious way to take it is to make
> the change and re-run the suite — and that is the wrong way, because **the thing a gate is
> usually gating is termination.** Rung JD's control reverts `opMinusMinus`'s jitting gate; without
> it the emit-time walk runs away, so the ladder never reached its foot and **the full-ladder run
> timed out at ten minutes, costing an extra build** on top of the two the control already needs.
>
> **The reading was one alarm-bounded run of the fixture alone** — `perl -e 'alarm 60; exec @ARGV'`
> — and it gave the whole answer: `iterPrev` and `iterCondB` both gone from the IR. ⚠ **And the
> hang is itself evidence, not just an obstacle:** it says the gate is load-bearing for
> termination, which a red diff would not have told you. **Record it; do not merely survive it.**
>
> **The rule: a control that removes a guard, a gate, or a bound gets the single fixture and an
> alarm. Bring it back to the suite only after you know it terminates.**

> **RULE H5 — A FIXTURE MUST NOT BE ABLE TO DELETE THE REST OF THE SUITE.** Adopted
> 2026-08-02. `incant/iterT1m` began to HANG rather than return, so `pop.sh` never reached its
> summary line, its exit status, or the eleven checks below the iterator block. Those checks did
> not fail and did not pass — **they ceased to exist**, and the operator sees a terminal that is
> merely quiet. That is worse than the missing-`sentinel` case above, because there is no output
> at all to be suspicious of.
>
> ⚠ **AND THE FIXTURE THAT DID IT WAS A PARKED ONE.** Parking was built so a fixture whose answer
> is not yet chosen cannot fail the suite, and it does that perfectly. It never contemplated a
> parked fixture taking the suite hostage by never returning. The containment was real but one
> dimension short: **it bounded the VERDICT and not the RUN.** So every fixture runs under a
> wall-clock cap (`POPCAP`, default 90s), and **a timeout fails the suite even when parked** — a
> hang is not a wrong answer, it is the absence of a run, and nobody parked that. `timeout(1)` is
> not on macOS; `pop.sh` uses sleep-and-kill and maps 137 to 124. A timeout is reported by name
> and NEVER as a diff, because a killed process yields truncated output and a truncation diff
> names the wrong row.
>
> **RULE H6 — A PARKED PIN THAT STARTS PASSING MUST GRADUATE.** Adopted 2026-08-02, after `WOKE`
> fired twice in one day. Parking means *"the answer this would be measured against has not been
> chosen"*. Once it is chosen the item becomes either a full check (`iterT1`, whose original
> target held byte for byte under the new semantics) or a deliberately pinned known defect
> (`iterT1m`, the `tree.divergence` pattern) — **never still parked**. A pin that silently begins
> to hold is how a parked item becomes a forgotten one, which is the failure the `WOKE` alarm
> exists to prevent; leaving it parked after the alarm defeats the alarm.
>
> **A RE-PIN NEEDS A SENTENCE, NOT A GREEN DIFF.** Adopted 2026-08-02, and it paid its bill the
> day it was written: BOTH of that day's "probably fine, just re-pin it" candidates came back
> **regression** on one grep each. A target that moved is a claim that the world changed, and the
> claim needs a cause. The audit's `15 → 12` was signed only once the three vanished terms were
> *named* and explained. Without the discipline, two live breakages would have been frozen into
> the baselines as truth.
>
> ⚠ **IN A DEMOLITION ARC, THE RECON IS HOW YOU LEARN WHAT THE CONDEMNED CODE KNOWS.**
> Adopted 2026-07-31. When a component is scheduled for deletion and its replacement designed,
> **read it before deleting it** — not for sentiment, but because the condemned code is often
> the only written specification of the thing you are about to rebuild.
>
> The worked example: `saveLocalFields` was sentenced by `docs/jit.md` §0 ("DELETED, not
> repaired") a full two days before anyone read it closely enough to notice that **its walk is
> the only written statement of which fields constitute a frame** —
> `(isArgument || isLocal) && !noPrint`, forward to save and backward to restore. **The sentence
> predated the discovery that the code was the spec.** Deleting first would have thrown away the
> definition and left the replacement to guess at it.
>
> **Two rules follow.** *Inherit the schema, not the bug* — the same machinery carries
> `CLAIM KANT-8`, so take the enumeration and leave the save/restore discipline behind. And
> *do not delete until the replacement is green*, because until then the condemned code is still
> the reference.
>
> ⚠ **PREFER A STRUCTURE THAT MAKES THE FAILURE UNCONSTRUCTABLE OVER A DISCIPLINE THAT AVOIDS
> IT.** A new family, adopted 2026-07-31 with three members found in one week. **Disciplines get
> audited; structures do not need to be.**
>
> | the failure | the discipline that avoided it | the structure that makes it unbuildable |
> |---|---|---|
> | value/signal conflation | care, in three loop handlers plus the block | **in IR a `br` carries no value and a `store` carries no control flow** — nothing to conflate |
> | a bracketing emitter leaving a stale value in flight | remember to clear it | **E1**: the emitter that commits *owns* the clearing, so an enclosing walk has nothing to re-commit |
> | sequential-state corruption from a second `testing()` on one action | split the fixture into two files and warn | **one `testing()`, then `jitRefire()` forever** — a rung cannot call it twice, so the corruption is not avoided, it is **unconstructable in rung shape** |
>
> The third is the instructive one because **nobody set out to fix it.** The refire scaffold was
> built for the run-time proof; it dissolved a tar baby that had already produced one phantom
> regression and forced a two-file split. **When a fix and a shape are both available, the shape
> is worth more than the difference in effort suggests** — because the discipline has to be
> re-applied by everyone who touches the area afterwards, and the shape does not.
>
> **RETIREMENT BY MAPPING** — the standing form when a fixture or harness retires into another:
> **list every assertion and where it now lives, in the commit, checkable line by line.** Do not
> assert equivalence. Silent coverage loss hides in exactly the gap between "these overlap" and
> "here are the eight things it asserted and here is each one's new home." Worked example:
> `jitPop.sh`/`jitElseT`/`jitThenT` retiring into ladder rung J2 (eight carried, two
> strengthened). And **historical provenance stands** — a provenance naming a since-deleted
> fixture records *what was run*, so rewriting it falsifies the record; add a retirement note and
> repoint only present-tense and forward-looking references.
>
> ⚠ **ONE CHANNEL, ONE MEANING.** A second family, distinct from the causal-claim asymmetry
> below and now with two measured members. When one channel is made to carry two meanings, a
> change to either meaning silently corrupts the other:
> - **`isBranch` on the returned node** carried a statement's **value** *and* its **branch
>   signal**, so changing the value dropped the signal — the structural root of both branch
>   defects ruled on 2026-07-31.
> - **`gJitResult` non-null** meant *"the value in flight"* **and** *"something was emitted"*.
>   The moment a bracketing emitter legitimately cleared it, the second meaning inverted and the
>   driver bailed before emitting a return, silently un-jitting every `if/else`.
>
> **The cure is a second channel, not a cleverer test:** `gJitEmitted` in the emitter, and in IR
> the separation is free — a `br` carries no value and a `store` carries no control flow. When
> you find yourself reading a field for something other than what it holds, that is this bug.
>
> ⚠ **AND A MEASURED PROPERTY OF THIS SYSTEM, not a run of bad luck: STRUCTURAL claims here
> hold, CAUSAL claims here fail.** The causal-claim ledger in the JIT domain stands at **five
> failures**, the latest being "the return is a dominance violation" — falsified by a dump
> showing a *constant*, which dominates everything. Over the same period the structural
> rulings (unified emit-on-walk, the seam, single-topology if/else, phases-not-alternatives)
> have all held. **The asymmetry is now measured across two independent reasoners**, so treat
> it as a property of the system rather than a comment on anyone's care: in this codebase, a
> mechanism you can *point at* is usually right, and a mechanism you *inferred from a symptom*
> is roughly a coin flip until it is run. Grade accordingly — and note that withdrawing a
> prediction whose premise was removed counts as part of the same discipline, not as an
> admission.
>
> ⚠ **AND ITS SHARPENED FORM, ratified 2026-08-09 so the pattern is not misread as a scoreboard:
> THE ASYMMETRY IS UNMEASURED-CITATION LOSING TO MEASUREMENT — it is not one seat losing to
> another. A SEALED DOCUMENT IS AN INSTRUMENT AND GETS DOUBT-THE-INSTRUMENT TREATMENT.** Three
> citations, all the same shape and all cheap to have caught: **Amendment A** (a fixture name cited
> from a sealed wakeup instead of checked — `censusScratch` had been renamed a week earlier);
> **T-0** (a rule→kind *table* cited from a sealed staging doc instead of re-run — **13 of 21
> memberships wrong**, on a byte-identical binary, found by one grep); and **the `Looper` premise**
> (a whole mechanism question — resolved-vs-declared — built on top of T-0's bad row, so the
> divergence it went hunting for **did not exist**).
>
> **The last is the expensive shape and the reason this is doctrine rather than a note:** a
> defective citation does not merely state something false, it **generates downstream questions
> that are themselves well-reasoned and entirely unnecessary.** T-1 was designed carefully, fenced
> properly, and aimed at a phenomenon that was an artifact of a mis-transcribed table. **Re-measure
> a cited number before you reason on top of it** — the re-run is nearly always one command against
> a fixture that already exists, and the reasoning it saves is not.
>
> ⚠ **AND A THIRD OUTCOME THAT PREDICTIONS KEEP OMITTING — THE TREATMENT VOIDS THE CONTROL.**
> Ratified 2026-08-10, on a prediction that failed this way rather than by being wrong. **Any
> prediction about how a fixture will move under a treatment that touches the fixture's own read
> machinery must enumerate VOIDING as an outcome**, beside the pass and the fail. The worked
> example: the KANT-8 bracket rung predicted `incant/kant8T`'s K6 rows would *invert completely*,
> and said a *partial* recovery would mean something non-bracket was hiding in the blast radius.
> **Neither happened.** The treatment removed the very discriminator K3 exists to be, so **K3 went
> void and every row below it became uninterpretable rather than wrong** — by the fixture's own
> declared terms.
>
> ⚠ **AND THE SHARPEST STATEMENT OF THE WHOLE ASYMMETRY, EARNED 2026-08-10 WHEN **FOUR** RULINGS
> DIED IN ONE DAY TO FOUR CHEAP MEASUREMENTS.** Not one bad session — the doctrine **eating well**:
>
> | the ruling | what killed it | cost of the check |
> |---|---|---|
> | the **detach** pick over value-capture | M2's walker read — restore pairs **positionally** | one function, read |
> | **"copy forks the arms"** as a risk row | M1 — the jit **already returns by capture**, so capture *converges* them | one fixture |
> | **"the unpushed channel cost us the SEQ divergence"** | `ipc/` was **gitignored** ⚠ **— AND THAT PREMISE EXPIRED THE SAME DAY, see below** | one `git check-ignore` |
> | **"the whole interpreted arm crosses the seam"** | only `actionType` reaches `runAction`; coded rules bind `processAction` direct | one grep |
>
> ⚠ **AND THE THIRD ROW'S PREMISE HAS SINCE FLIPPED — CORRECTED 2026-08-13, AND THE CORRECTION IS
ITSELF THE LESSON.** `ipc/` was in `.gitignore` from `a5c6be1` (2026-07-02) until **`48f134a`
(2026-08-10) REMOVED it** — *"Seal 2026-08-10: ipc/ tracked (publicity accepted)"* — the **same day**
this table was written. All six channel files are tracked today; `git check-ignore` on them now
returns nothing.

**So the row was RIGHT WHEN MEASURED and is WRONG NOW**, which is a harder failure than being wrong
at the time: **a dated measurement written as a timeless fact.** It was repeated to Tony on
2026-08-13 as *"ipc/ is gitignored, so the ledger rides in no commit"* — false, and the channel file
was sitting as uncommitted dirt while being described as scratch.

**The rule this adds to the doctrine above:** *measure before you reason on it* has a twin —
**re-measure before you CITE it, and stamp the measurement with its date.** A premise with no date
cannot be told apart from a premise that has expired, and this table's whole subject is premises
nobody re-ran.

**EVERY ONE WAS SOUND REASONING ON A PREMISE NOBODY HAD RUN**, and three of the four were
> *load-bearing for a scheduling or design decision*. **The rule is not "reason less".** It is:
> **when a premise is one command away from being measured, measure it before you build on it** —
> and note that the two disciplines that caught these were structural, not vigilant: the
> **conditional pick** (name the precondition, gate the code on it) and the **negative control**.
>
> **THE PRECEDENT IS THE REFUSAL: DO NOT GRADE A VOIDED CONTROL.** Reporting *"this could not be
> evaluated"* is a result. Grading it anyway is reading a broken instrument — the failure this
> whole section exists to prevent — and it arrives **disguised as diligence**, because the rows are
> right there and they do have values. A two-outcome prediction has nowhere to put a voided run,
> and that absence is itself the pressure to misreport it.

`Tests/test.json` — sample widget definition for JSON/XML parsing exercises.

---

## Debugging

Flags in scope:
- `debugAllRules` — trace all rule matching
- `debugGuards` — show guard evaluation
- `debugRule` — debug specific rule (set with `debugRuleNamed("RuleName")`)

Use `groupDirectives` for ephemeral instrumentation — TAWK directive files
let you inject trace code without polluting `.twk` source. See the bible's
"TAWK Directives used in anger" entry.

---

## Where a finding goes — three registers, and picking the wrong one loses it

Measurement taken for one purpose routinely turns up a defect belonging to another. **CAPTURE, DO
NOT CHASE** — stopping to fix it derails the task that found it, and mentioning it in prose loses
it. Three destinations, and they are not interchangeable:

| register | for | shape |
|---|---|---|
| **`docs/fixIts.md`** | **the default.** Something is broken or owed, and it is actionable | a row: what · where (file:line) · evidence · done-when · owner · **and an ATTEMPT LOG** — one line per attempt, *what was tried → what moved*, reverts included as *"reverted whole, bought X"*, ending with the POP row that certifies it. **No prose, and appended in the same commit as the attempt, never reconstructed after** (Tony, 2026-09-18; `docs/fixIts.md` carries the form, and F-90 is the worked example) |
| `docs/knownErrors.md` | a deep defect needing investigation and a **ruling** before anyone can act | long-form KE entry with measurement and discrimination |
| `TODO.md` | design and roadmap work, organised by arc | prose under its phase |

⚠⚠ **CRUFT GOES ON `docs/cleanupList.md` -- A STANDING LIST (Tony, 2026-09-28).** When a stroke turns up
something that looks deletable, **add an entry and keep going; never act on it in flight.** An entry names it and
where (file:line), why it looks deletable, the census or measurement that would confirm it, and the date seen.
**Tony decides the cuts, one cleanup pass at a time.** Before seeding an entry, check it still exists: two of the
five first seeds had already been deleted.

### ⚠ AND A FOURTH REGISTER, ADOPTED 2026-08-19: `incant/fixits/` — RUNNABLE CAPTURE

⚠⚠⚠ **READ THE CULL FIRST — TWO STANDING RULES, TONY, 2026-09-01 (SEQ 104), AND THEY NARROW THIS
REGISTER TO ALMOST NOTHING. THE QUEUE WENT 9 → 1 IN ONE PASS.**

**RULE F1 — A FIXIT CITIZEN EXISTS ONLY IF IT BLOCKS THE CURRENT CAMPAIGN GATE. ANYTHING ELSE IS
A FLEET ROW OR IT IS NOTHING.** ⚠ **A CITIZEN IS NOT A PLACE TO STORE A MEASUREMENT; THE FLEET
IS.** Every citizen was asked one question — *what does it address that stops the flip?* — and
eight of nine could not answer. They are in `incant/attic/`, retired by ruling: no verdict prose,
no discharge evidence, no problem record. **The attic keeps the text; the register keeps nothing.**

**RULE F2 — CLOD DOES NOT MINT CITIZENS.** Clod **reports a finding in the seal**; Tony or Clay
decides whether it becomes a citizen. **Minting is a ruling, not a reflex.**

⚠ **F2 SUPERSEDES AND RETIRES THE 2026-08-19 "BANK IT WITH AN INCANTATION" RULE BELOW**, which is
struck where it appears. That rule was right about *capture* and wrong about *who decides* — it
made minting the default response to any finding, and a register whose entry condition is "someone
noticed something" fills up faster than anyone can rule on it. **Nine citizens, one of which
blocked the campaign.** The rot the register was built to prevent was real; the reflex that grew on
top of it was the larger cost.

⚠ **WHAT DOES NOT CHANGE, so the cull is not over-read:** the seal line stays, generated and
unskippable, and it should read **1**. `carrierNode` stays, because it *is* the charter. And a
retiring citizen still **carries its assertions out by mapping** — `parentUnreachable` left as
`incant/holderT` plus three `pop.sh` rows, `argTrampleOrder` as `kant8T`'s K2x plus three more.
**Retirement by ruling is not permission to drop coverage silently.**

⚠⚠ **AMENDED 2026-09-15 — THE QUEUE IS AT ZERO AND THE "SHOULD READ 1" ABOVE IS SPENT.** Tony
ruled the last three out (`danglingElse`, `faceFlagsNoCross`, `hasTraits`), and `carrierNode` had
already gone to the attic before them, so the nag reads **0** and `incant/fixits/` is empty.
`fixitNag.sh` handles a missing directory by design and prints `waiting: 0`. **The line stays
generated and stays in the seal** — an empty queue is a reading, not an absence, and the day it
stops being printed is the day nobody notices it filling up again. ⚠ **Read the sentence above as
dated rather than wrong**: it was true on 2026-09-01 with one charter citizen standing, which is
this file's own *dated-measurement-written-as-timeless-fact* failure recorded against itself.

⚠⚠ **AND DATED AGAIN, 2026-10-02 (deepClean D-10): `incant/fixits/` IS NOT EMPTY.** It holds Clod's citizens,
filed under Clay's and Tony's rulings (SEQ 202, 230, 231), and `fixitNag.sh` prints them as a second lane:
`Tony's ... waiting: N` and `Clod's ... waiting: M`. **Tony's lane is the queue this section is about**; Clod's lane
is work Clod owns and steps without asking. Both stay generated and both stay in the seal.


**PROSE CAPTURE ROTS; RUNNABLE CAPTURE DOES NOT.** An issue banked for Tony as a paragraph costs him
a reconstruction before he can start — the exhibit that forced this was *"what are the iterT1m
re-pins?"*, asked weeks after they were banked. So an issue owed to Tony is banked as an
**incantation he can run**, in `incant/fixits/`.

⚠ **RATIONALE AMENDED 2026-08-20 (Tony's observation, and it changes what counts as a regression):
THE REGISTER EXISTS BECAUSE PROSE HOOK-ITEMS GET *FORGOTTEN*, NOT BECAUSE THEY *ROT*. Retrieval
failure, not staleness.** The line above is true and is not the point. A perfectly fresh, perfectly
accurate paragraph fails just as completely if nobody is looking at it on the day it matters.

**So the generated seal line and its shutdown placement are not conveniences — they ARE the
mechanism**, and the files are what the mechanism points at. It follows that **any future change
making the nag skippable, hand-typed, or quieter is a regression against the register's actual
purpose**, however much it improves the files themselves. Judge changes to `fixitNag.sh` on that
axis, not on tidiness.

⚠ **AND THE CHEAP DISCIPLINE THAT FALLS OUT, for anything landing on Tony's hook mid-session: the
question is NOT "did we write it down." It is "will it be staring at him at shutdown." If the answer
is no, IT IS NOT CAPTURED YET** — it is merely recorded, which is the failure mode this register was
built to end.

⚠⚠ **THE SEAL LINE IS THE LOADED GUN** (Tony's coinage, 2026-08-20, and it is the name the practice
was missing). It is **not a reminder — it is an armed condition.** A fixit sitting in the queue at
shutdown is **pointing at Tony's foot until it is stepped.** That is the whole difference between a
docket and this register: a docket waits to be consulted, a loaded gun does not.

**The design consequence is the previous note with teeth: the line stays GENERATED, UNSKIPPABLE, and
TERMINAL in the brief.** Not "prominent", not "usually included" — those are decisions someone
re-makes every session, and the session where it goes badly is the session someone is busy.
**Silencing it is unloading someone else's gun** — which is not a tidying decision anybody but Tony
gets to make.

⚠⚠ **THE REMEDY BLOCK NAMES WHAT IT REMEDIES, AS ITS FIRST WORD — `BEHAVIOUR` or `ASSERTABILITY`**
(Clay, refinement to Addendum 3, 2026-08-20). Two classes, and they set opposite reader
expectations:

| first word | what changed | what a reader should expect on re-running the fixit |
|---|---|---|
| **BEHAVIOUR** | the machine does something different | the machine's answer moves |
| **ASSERTABILITY** | only the fleet's ability to *measure* it | **the output moves and the machine is UNCHANGED** |

**The block exists to stop a specific misreading**, and it is the difference between a reader asking
*"did the fix take?"* and asking *"wait — was anything broken?"* An assertability remedy looks
alarming precisely because output appears where there was none, while nothing about the program has
moved. Say which it is, first word, and the alarm never starts.

**THE FOUNDING EXAMPLE IS `iterT1m`'s ROW 2** (KE-9, numbered KE-4 then; ruled 2026-08-20). Restoring the deleted
`cerr` in `aCTionIterate`'s refusal arm **changed no behaviour whatever** — the poison
(`if iterator iterator.fLAG = true; return 0;`) was intact throughout and the walk already
terminated correctly at exit 0 with nothing printed. What it restored was **the fleet's only
presence-with-value cover for the poison**, which without it could be pinned only at zero, and H4
forbids that. `ASSERTABILITY`, and the fleet moving 52 → 53 green is the whole of the change.

**THE BLOCK ITSELF — ADDENDUM 3, transcribed verbatim from issue (Clay, Tony's ruling, 2026-08-20).**

**1. IF A RECOMMENDED SOLUTION EXISTS AT MINT TIME, IT GOES BELOW `stop();` LOUDLY** — a marked
`REMEDY:` block, **not buried in diagnosis prose**. It states **the fix**, **its site**, and **what
the incantation's output looks like when the remedy has taken versus not** — plus the
`BEHAVIOUR`/`ASSERTABILITY` first word above.

**2. THAT CHANGES WHAT THE CITIZEN IS FOR SUCH ISSUES: not an investigation but a VERIFICATION
HARNESS.** The gun discharges by **running the fixit after the remedy and blessing the output.**
That is exactly how row 2 resolved, **and it worked because the file prompted the "did the restore
fix it?" question instead of leaving that check to memory.**

**3. ~~NO REMEDY KNOWN IS ALSO INFORMATION — the ABSENCE of a `REMEDY:` block tells the reader this
one is genuinely open.~~ ⚠ SUPERSEDED SAME DAY BY ADDENDUM 4, BELOW.** The half that **stands**:
⚠ **never write a speculative remedy as if recommended** — candidate mechanisms stay in prose **with
their grade attached**, per the standing citation discipline. The half that **failed**: absence as a
signal. **It failed its first cold reader, on the first file to use it.**

**4. Retrofit clause — ✅ SATISFIED BY RETIREMENT, not owed.** It asked that `iterT1m` gain its
REMEDY block in the same commit that re-pinned it. `iterT1m` **retired by mapping** instead
(`859afe9`), which supersedes the retrofit: **a block's life ends when its citizen's does**, and its
content is mapped out like every other assertion — walk → `iterT1m.target`, refusal count → the
`pop.sh` grep row, exit 0 → `iterrunLIVE`. The reason lives on in KE-9.

⚠⚠ **ADDENDUM 4 — EVERY CITIZEN ENDS WITH `NEXT:` (Clay, Tony's ruling, 2026-08-20). IT IS NEVER
ABSENT.** The dead region of every fixit **terminates** in a marked `NEXT:` block whose **first word
is one of three grades**:

| first word | means | carries |
|---|---|---|
| **`REMEDY`** | fix known and **recommended** | Addendum 3's block — the fix, its site, taken-vs-not signatures, and the `BEHAVIOUR`/`ASSERTABILITY` word |
| **`BEST GUESS`** | candidate fix or fixes | each **with its grade**, and what would **promote or kill** it. ⚠ **Explicitly NOT a recommendation** |
| **`OPEN`** | no idea | **what would generate one** — the measurement, the trace, the census — or, if truly nothing is known, **that** |

**IT ANSWERS ONE QUESTION: "what do I do after ruling on what is on screen."** It may name a next
measurement, a fix, or a **fork** (*"if you ratify, then…"*). **A fixit whose output leaves the
reader asking *now what* is half-briefed, however good its diagnosis.**

⚠ **THIS SUPERSEDES ADDENDUM 3 CLAUSE 3'S ABSENCE-AS-SIGNAL, and the rationale is the register's own
doctrine turned on the register: ABSENCE IS AMBIGUOUS BETWEEN DELIBERATE AND FORGOTTEN**, and the
whole purpose of this register is that **nothing load-bearing rides on memory.** It failed its first
cold reader on the first file to use it — a deliberate, documented, correctly-graded absence read as
a missing piece, which is exactly what an absence always will.

⚠⚠ **ADDENDUM 5 — THE FOURTH GRADE: `RULED` (Clay, 2026-08-20).** `NEXT:` gains a fourth first
word. **`RULED` — the fix SHAPE is selected by ruling, the build is GATED, and the block names both
the gate and the shape.** Explicitly: **nothing in a `RULED` block is applicable yet.** A reader
arriving there learns *what was decided* and *what must happen before it becomes a remedy*.

**THE LIFECYCLE IS NOW ORDERED, and the transitions are named:**

`OPEN` → `BEST GUESS` → `RULED` → `REMEDY`

| transition | requires |
|---|---|
| `OPEN` → `BEST GUESS` | a candidate found |
| `BEST GUESS` → `RULED` | **a ruling issued** |
| `RULED` → `REMEDY` | **a build landed, with site and taken-vs-not signatures** |

⚠ **A citizen may skip states downward but MUST NEVER wear a later word than its state has earned.
`REMEDY` without a site is the specific overclaim this addendum exists to forbid.**

**WHY IT IS A GRADE AND NOT A QUALIFYING CLAUSE — this is the reasoning to keep.** The first three
grades are **epistemic**: *what do we know about the fix* (known / guessed / nothing). **`RULED` is
different in kind — it is DEONTIC: what has been DECIDED.** A project that rules on trajectory ahead
of evidence — which this one does deliberately and on principle — **will keep producing
decided-but-not-yet-buildable**, so the state recurs structurally rather than occasionally.

⚠ **AND IT IS THE REGISTER'S OWN THEOREM APPLIED TO THE REGISTER, for the third time: A GRADE THAT
NEEDS A QUALIFYING CLAUSE TO BE READ CORRECTLY IS A FAILURE SURVIVING CORRECT APPLICATION.** The
interim spelling was `REMEDY — BEHAVIOUR (shape ruled, build gated)`, which is accurate and which
**requires the reader to finish the line to learn that the first word overclaimed.** Same family as
absence-as-signal in Addendum 4: correct at the application site, wrong at the reading site.
**Provenance:** found by Clod on first contact, resolved interim by Clod correctly under the
then-existing taxonomy, promoted to a grade because the state is structural.

⚠ **AND THE IRONY IS THE LESSON, so it is written down rather than enjoyed:** everything f31's
`NEXT:` block needed **already existed** — it had been said, in full, in chat. **It just lived in a
conversation instead of in the file you had just run.** The answer to *"now what"* has to be staring
at the reader from the artifact, not resident two seats away. That is this register's founding
argument applied one level down, to the register itself.

⚠ **AND A RELAY LESSON, recorded because the failure was invisible from both ends** (2026-08-20). The
refinement above travelled and **its parent did not** — Addendum 3 was issued and never arrived, so
Clod held a rule about a block whose definition it had never seen. **The refusal was to flag the gap
rather than reconstruct the parent from context**, and that is the behaviour to copy: a relayed
amendment whose parent is not confirmed-landed is **one clause of a convention, not the convention**.
Reconstructing it would have produced something plausible, unmarked, and wrong — the citation
failure this project already has a ledger for, arriving through a new door. **Clay's half of the fix
is to carry the parent's full text whenever an amendment goes out against an unconfirmed ruling.**

⚠⚠ **THE SEAL CHECKLIST GAINS A LINE — THE FRONTIER INCANTATION (Clay, Tony's word, 2026-08-21).**
**Every seal revises `incant/frontier` to the current edge, RUNS it, and NAMES ITS FIRST FAILING
STATION in the seal.**

`incant/frontier` is the campaign's live edge in executable form: a numbered pipeline that walks the
current frontier one station at a time and **dies at the first thing that does not work yet**. That
death is the deliverable — the station that fails is where the campaign *is*.

**It is ONE file, revised in place, NEVER forked.** No `frontier2`, no `frontierOld`. A copy means
someone broke the practice.

**It is neither a fleet citizen nor a fixit citizen** — it never joins `pop.sh` and never appears in
`fixitNag`'s count, and the reason is the cleanest statement of what it is: **the fleet measures what
holds; the frontier measures what does not yet.** A red frontier is the normal, correct state.

**Every station prints PASS or FAIL with the value it read, unconditionally** (rule H4), and the
first FAIL stops the ladder so later stations run silently and nothing buries the frontier line.
Each station opens with a uniquely-named inert anchor (`fixFrontier<n>Here`) so a name-conditioned
Xcode breakpoint lands exactly there with everything the earlier stations built still in scope.
⚠ **And it caught itself being void on its first run** — `if frOk;` on a declared field tests
EXISTENCE, always true, so three stations printed PASS unearned. That is bear-trap #26's family, and
it is why the file now tests `frOk == 1` for flags while keeping `if x;` for lookups that can
return null. The structure found it, not anybody's memory.

⚠⚠ **THE PEAS PASS — A STANDING SESSION-OPEN STEP (Clay proposed, Tony ratified, 2026-08-20).
SHUTDOWN ARMS, WAKEUP CONFRONTS.** The seal line only works if something makes Tony look at it
again, so the count is now a **matched pair on the same generated number**, and neither half is
skippable or hand-typed.

**The step, at session open, before any new business:** run `genLadder/fixitNag.sh` **from the repo
root** and put its line at the **top of the wake-up exchange** (the shared page, `docs/wakeup.md`, carries the last one). Generated, never typed — same
discipline as the seal line, same reason.

**⚠ AND THE FRAMING IS A QUESTION, NOT A STATUS.** The queue is Tony's, so the pass asks:
**step one now, or name which citizen goes first?** **New campaign work does not open while that
answer is pending.** Answering *"none — the new thing is hotter"* is a **legitimate ruling** under
fix-or-skip and closes the pass cleanly. What is not allowed is **defaulting into** that answer by
not asking: an unasked question reads identically to a skipped one a week later.

**AGEING GOES IN THE LINE**, which is why `fixitNag.sh` carries *oldest … since*. **A citizen three
sessions old is a different conversation from one minted yesterday**, and the pass exists to make
that difference visible without anyone reconstructing it.

**It costs zero new machinery** — the script exists and the wakeup brief exists. The ruling is only
*where the line goes* and *what Clod does about it*.

⚠ **ONE FILE MAY CARRY MORE THAN ONE TEST (Tony, 2026-08-20).** The unit is the *issue owed*, not
the assertion — a file that demonstrates two related things in one run is fine and is often better,
because it is one thing to run. Do not split a file per assertion.

**Each file carries four things.** An explanation in plain language — *this mechanism · is doing
this wrong · the fix wanted is this* — with ledger numbers only as a footnote. A driver action
that **demonstrates the issue live** and prints measured beside pinned, so the mystery is on screen
rather than in a document. A uniquely-named inert anchor (`fixIterT1mHere = 0;`) at the point where
the answers sit side by side, with a `cerr` naming what he is looking at, so a name-conditioned
breakpoint lands exactly there. And the house shape throughout: cached action, `cerr` sentinel, bare
calls, no `:=` captures.

**Three lives, one artifact.** Born as a reminder → stepped as a repro → on the fix, the same file
re-pins its expectation and **promotes into the fleet as the regression test**, or retires through
`parked.sh`'s two-stage pattern if the fleet already covers it. No orphaned prose at any stage.

### ⚠ A FIFTH REGISTER, ADOPTED 2026-08-23: `incant/designDocs` → `ProblemRecords` — THE OPERATIONAL HISTORY

**`docs/fixIts.md` says what is OWED. `ProblemRecords` says what we have FOUGHT.** They are different
questions and the second one had no home, which is why bear-trap knowledge lived in `CLAUDE.md` prose
and in the humans' memory, and why Tony kept having to ask what `H4` or `F-31` meant.

**One entry per PROBLEM, never per station or per rung.** `incant/frontier` iterates — its station 4
next month is a different animal from its station 4 today — so an archive keyed on where a problem
was met goes stale the first time the ladder rotates, and goes stale **silently**. `station` and
`vintage` are attributes; the problem is the identity.

**SKELETON, permanent:** `symptom` · `finding` · `workaround` · `solution` · `status` · `verdict` ·
`reviewed`. **FLESH:** `description`, and nothing else. **Trimming an entry deletes `description` and
nothing else** — mechanical, not a judgment about which sentences matter.

⚠ **THREE FACTS, THREE CHANNELS**, because this project has paid four times for putting two meanings
on one. `status` is the lifecycle grade only — the ratified `NEXT:` grades (`open` · `guess` ·
`ruled` · `remedy`) plus `baked` · `workaround`, with **two terminal flavours: `remedy` and
`retired-unreproduced`**, which are different tombstones on purpose. `verdict` is Tony's disposition
and is the **loud** channel — where FIX THIS goes, standing verbatim once written. `reviewed` is the
commentary ledger, append-only while live, collapsing to the final ruling at trim.

⚠ **THE TRIM GATE IS TONY'S AND IT IS STRUCTURAL, NOT REMEMBERED.** An entry is trimmable only when
`status` is terminal **and** `reviewed` is past the exact placeholder token `-- unreviewed --`.
`genLadder/ddPop.sh` asserts it, with an H7 negative control that strips a non-terminal record's
prose and requires the gate to go red. **The gate exists because four findings were withdrawn or
inverted in one month and what caught every inversion was the surviving record of HOW the original
conclusion was reached** — trimming an active or freshly-settled entry destroys exactly that.

⚠ **THE BIRTH RULE — ONE ACT, THREE EFFECTS. AN ID IN NEITHER PLACE IS NOT YET AN ID.** A new id is
born by writing its **one-sentence decoder line** (`incant/decoder`), **and** creating its **problem
record** with `status=open` and explicit placeholders, **and** rendering it with `tombstone()` before
it is committed. **Birth happens when a symptom is FIRST NAMED, not when the write-up happens** — an
archive that only records finished fights is systematically missing every fight in progress, which
are the ones most likely to be re-encountered.

⚠ **SKELETON ATTRIBUTES ARE WRITTEN TO SURVIVE ALONE** — one sentence each, leaning on no prose, and
`symptom` written as **what a future rematch would grep for**, because a rematch is recognised by
symptom and never by name. Nobody greps for `bt34`; they grep for *the measurement destroyed its own
subject*. This is cheap at birth and impossible to retrofit, so `tombstone()` in `incant/lookup` is
the enforcement: it renders the entry with the prose already shed, which is exactly what the trim
will leave. **Render before you commit.**

**Reading it:** `incant/lookup` is ONE verb over BOTH populations — `lookuP(bt34)` prints the
decoder's one-line definition and the problem record's operational history, whichever exist, so
nobody has to know which file to ask. `tombstone(x)` previews the trim. `lookupIndex()` lists every
record with its status. **`incant/decoder` stays one present-tense sentence per term; depth lives in
the problem records and never in the decoder.**

### ⚠ LONG METHOD COMMENTS GO TO DesignDocs — A TRIAL, STARTING 2026-09-01 (Tony's proposal, Clay refined)

**Tony keeps short methods and wants to read them.** A long comment in a method body is now written
as **one inline line + a DesignDocs entry**:

```
    // single writer of parentLabel; callee lifts at entry   parseRule.frameLift
```

and under the method's DesignDocs entry, a child `frameLift` holding the full text.

**THE INLINE LINE CARRIES THE CLAIM; THE DOC CARRIES THE ARGUMENT.** A bare `parseRule.frameLift` is
a pointer, and **a pointer is not a warning**. The line states the thing a reader at the edit site
must not miss, *then* the key. The why, the history and the measurement go under the key.

⚠⚠ **THE INLINE FORM IS `// slug sentence?` — RULED 2026-09-15 (Tony), AND THE DOTTED PATH IS NEVER
INLINE.** Slug **required**, sentence **optional**, path **never**: DesignDocs is keyed
`File.method.slug` and a reader at the edit site already holds the first two, so writing them again
is ceremony. ⚠ **Where an entry exists to FORBID something, the sentence carries the forbid** —
that is what answers the too-short test, and it answers it better than the spelling it replaces,
which paid for the path on every line and left the *claim* optional. **What is lost is named rather
than glossed:** you can no longer spot a *drifted* block by reading its path, which was the
instrument that found ten adrift in `genParse.rtn`. Accepted — a block with no path cannot be wrong
about one.

⚠⚠ **AND THE SPLIT IS ARGUMENT-VERSUS-DESCRIPTION, NOT SIZE. RULED 2026-09-15 (Tony), and it goes
into the comment minion's charter when that is written.**

> **MOVE what ARGUES** — a why, a history, a measurement, a forbid.
> **KEEP what DESCRIBES** — what the method does, what its parameters mean.

**A size rule cannot do this job and the census is why.** Sweeping `GroupItem.twk`'s 102 methods:
of the twelve headers at six lines or more, **four are plain descriptions and stayed**
(`dumpField`, `matches`, `sort`, `compareAttribute`), and `walk`'s eight lines are a parameter
contract and stayed. Meanwhile **`allAttributesOptional` is nine lines and moved**, because all nine
reason about why an rStuff-less attribute must count as mandatory. Seven moved, seventy stayed.
⚠ **And the split is cheap to apply rather than judged case by case:** a scan of all sixty-five
mid-sized headers for argument markers — ⚠, *measured*, *ruling*, a date, a name — **returned
nothing**, so the two populations do not overlap in practice.
⚠ **THE TOO-SHORT TEST: if the one-line version would let someone break the invariant without
reading the doc, the line is too short.** Bear-trap markers and *"THIS LINE IS ITS SINGLE WRITER"*
are the calibration.

**KEYS ARE SLUGS, NOT LETTERS, AND THE KEY IS THE TREE PATH — `File.method`.** `commentA` breaks the
moment a method gains or loses a comment, and renumbering is the trail problem again. The dot is a
**descent, not a label**: `GroupItem.getGuard` is `TokFiles → GroupItem → getGuard`. A method needing
two notes extends the path — `GroupItem.getGuard.someSlug` — rather than renumbering anything.

⚠ **CORRECTED 2026-09-01, ON THE FIRST ENTRY, AND THE CORRECTION IS THE LESSON.** This was first
written as `method.slug` from the brief, without looking. **`TokFiles` already existed in
`incant/designDocs`** — `TokFiles → Generate → parseAny / parseSetLabel / labelMinters /
runRuleAction / setParse`, with its own text reading *"The comments cluttered up code. Now they do
not. They are here."* **Tony had already built this register; the convention is that register named,
not a new one.** Writing `MethodNotes` beside it would have been a second population for one
subject — the duplicate-register failure this file warns about, committed by the person writing the
warning down. **Read the register before you add to it.**

⚠⚠ **A DesignDocs ENTRY FOR A COMMAND IS KEYED BY THE COMMAND NAME, NEVER BY THE EXTERN BEHIND
IT — Tony, 2026-09-16.** `Commands.stop`, not `Commands.stopParsingInput`. The register already
worked this way; what was missing was anyone writing it down.

**Found the hard way, and the way it was found is the argument for the rule.** An inline key was
minted as `Commands.stopParsingInput.twoVerbs` and **could never have resolved** — the method's
entry had been keyed `Commands.stop` when its sibling `stopRefusalHandling` was written, so the
pointer named a parent that does not exist. Nothing but *following* it would have said so, and it
was followed only because the entry it pointed at was being written.

⚠ **AND THE RULED INLINE FORM MAKES THE MISTAKE UNCONSTRUCTABLE, which is why the two rules belong
together:** `// slug sentence?` carries no parent at all, so it cannot carry the wrong one. The
dotted path is what creates the opportunity to be wrong about a name nobody checks. Prefer the
structure over the discipline — a bare `// twoVerbs` needs no convention to be right.

⚠ **PROSE ENTRIES USE THE `(…#)` LITERAL, NEVER A `"…"` STRING — Tony, 2026-09-01.** A quoted
string cannot carry an apostrophe or a double quote, and reaching for one is what killed the first
`designDocs` write under this convention: it died with bear-trap #32's misdirection, naming
`DisplayDesignHTML`, the file's first and perfectly healthy entry. Inside `(…#)`, apostrophes,
double quotes and a bare `)` are all fine — measured, and there are 27 double-quotes living inside
`(…#)` blocks in `incant/designDocs` today.

⚠⚠ **A DesignDocs ENTRY IS A STUMP MARKER. RULED 2026-09-17 (Tony).** What the stump is, why
not to step there, **in as few words as will still stop the next reader** — and nothing else.

**Reasoning that needs a paragraph goes in a `docs/` file the entry POINTS AT.** The entry is the
marker; the doc is the argument. An entry that has grown into an essay has stopped being a marker
and started being a place nobody finishes reading, which fails at exactly the job it exists for.

**Applies to NEW entries now. Existing ones get shortened as CLEAN-AS-YOU-GO, not as a sweep** —
the same scope discipline the comment trial above was given, and for the same reason: a sweep
turns a standing improvement into a one-day event that nobody maintains afterwards.

⚠ **THE TEST IS THE TOO-SHORT TEST TURNED AROUND.** That one asks whether a reader could break the
invariant without the doc. This one asks whether a reader could **finish the entry** — if the
answer is no, the argument has outgrown the marker and owes a `docs/` file.

⚠⚠ **AND `#` IS THE ONLY DELIMITER — `docs/forms.md` (retired 2026-11-11, git c3180398) used to promise an escape hatch that does not
exist, and it is corrected there with the matrix.** `@)`, `*)`, `%)`, `~)`, `/)` and `.)` all fail;
only `#)` parses. **If a body genuinely contains `#)`, restructure the prose** — there is no second
delimiter to reach for. (The `Modifier`-set hypothesis was raised and falsified in the same run;
cause undiagnosed, symptom recorded.)

**THE SHAPE IS PROVEN, NOT INVENTED.** `incant/designDocs`' `ParserIncantation` already does exactly
this for `IncantForms/WorkingOn/parser` — `ParserGates`, `ParserHangHistory`, `ParserDriverShape` are
long design prose living as DesignDocs children instead of as comments in source. Copy that shape.
And it lands on the north-star for free: the comment becomes a child GroupItem of the method's entry,
so a method's doc is **queryable rather than scrolled past**.

**SCOPE OF THE TRIAL, deliberately small:**
- **Going forward only.** The next long comment Clod would write goes this way. **Existing long
  comments stay exactly where they are until touched.** No sweep.
- **No dangling-pointer fleet row yet.** It is obviously buildable — every key in source resolves to
  an entry, every entry has a live key — and it **waits for evidence it is needed.** That is
  measure-before-building applied to the process itself.
- **A light tally at the seal**: entries written, and **lookups Clod actually made**, in
  `docs/commentTrial.md` (retired 2026-11-11, git 2144dde6). ⚠ **The tally is the trial's whole point** — if the pointer is never
  followed, the short line was all anyone needed and the doc half can go. If it is followed and the
  entry is missing, *that* is the "deal with it then", and the dangling-pointer row earns its place.
- **When a pointer is followed and the entry is absent: log it and move on.** Do not stop to build
  the checker.

⚠ **ONE CONSEQUENCE FOR CLAY'S SEAT, and it is not optional:** Clay reads what Tony uploads. Once the
argument lives in DesignDocs, **DesignDocs travels with the wakeup whenever the argument matters** —
otherwise Clay sees the claim and not the reasoning, which is exactly how a brief gets a tree
attribution wrong.

⚠⚠ **AND THE CONVENTION STOPS AT THE FILE TYPE'S EDGE: IN AN *INCANTATION*, COMMENTS GO BELOW
`bail()`/`stop()`, FREELY, AND NEVER TO DesignDocs. Tony, ruled 2026-09-20.** Everything above
governs `.twk`/`.rtn` **methods**. An incantation — `IncantForms/WorkingOn/parser`, `incant/*` — is
a different population and takes the opposite shape:

> **Comment an incantation willy-nilly — below the `bail()`/`stop()` line.**
> **No inline claim, no `slug`, and no DesignDocs entry.**

**The reason is that the dead region is genuinely unconstrained** (Addendum 2, 2026-08-20): the
parse terminates at `stop();`/`bail();` and the text below is never read, so no quoting, no comment
markers, no brace discipline, no operator or semicolon worry. **Meanwhile an INLINE comment in
incant is parsed, not skipped** — bear-traps #4, #27, #29 and #53 are all that fact collecting — so
the two halves of the rule point the same way: the safe place is also the free place.

⚠ **A `//` DOES NOT WORK THERE EITHER, so "just comment it out" is not the fallback** — see
bear-trap #53: a `//` ends at the line, a `(…#)` value does not, and the mismatch kills the
enclosing `define` while naming the file's first and healthiest entry.

**WHEN AN INCANTATION SETTLES, ITS SCRATCH GOES AND THE PROSE REPLACES IT.** A recovery copy parked
below `bail()` is a no-git backout and is legitimate while the shape moves; once the file passes
POP, **delete it and write the clarifying sections in its place.** The worked example is
`IncantForms/WorkingOn/parser` on 2026-09-20 — three sections, *What Is parser Doing* · *parser
Usage Guide* · *Current State — WIP* — mirroring `incant/directives`, which is the shape to copy.
⚠ **The WIP section is the load-bearing one**: it is where a cold reader learns which claims are
settled and which are still being fought, and without it the other two read as finished when they
are not.

⚠ **`incant/fixits/` IS TONY'S QUEUE, NOT THE FLEET.** Nothing in it runs under `pop.sh` until it is
promoted. The single coupling is the seal line, and that line is **generated, not remembered** —
`genLadder/fixitNag.sh` reads the directory and prints
`Tony's fixit incantations waiting: N (oldest: <name>, since <date>)`. Tony's words for the record:
*forgetting is not an excuse once the seal reminds him to get off the pot.*

⚠⚠ **RETIRED 2026-09-01 BY RULE F2 (the cull, at the head of this section). STRUCK, NOT DELETED,
so the reasoning trail survives:**
~~**THE STANDING RULE (Tony ruled, 2026-08-19): BANKING AN ISSUE OWED TO TONY MEANS WRITING ITS
FIXIT INCANTATION AS PART OF THE BANKING.** Capture means runnable capture. **Applies from now, not
retroactively** — existing docket items migrate as each becomes topical, and there is no bulk
conversion owed.~~
**The replacement: Clod reports the finding in the seal. Minting is Tony's or Clay's ruling.**

⚠ **THE EXPLANATION GOES BELOW `stop();`, NOT IN A HEADER COMMENT (Addendum 2, ratified by Tony
2026-08-20).** The runnable region ends at `stop();`; everything after it is **parse-dead — the
parse terminates there and the text below is never read.** So explanation prose is *unconstrained*:
no quoting, no comment markers, no brace discipline, no worrying about operators or semicolons.

**PROVENANCE: architect's word, 2026-08-20**, and a hostile-text probe run the same day agrees —
a block below `stop();` carrying an unmatched `{`, bare `:=`/`<-`/`&&`, an unterminated string
literal, an unclosed `/*`, a stray `%-` and a fake `code={ }` ran clean at exit 0 with the live
region intact.

**This retires the header comment for fixit files, and the reason is bear-trap #27:** a fixture's
comment header is *not inert* — `incant/jitXnest`'s header killed its parse at exit 138 with zero
bytes of output. A dead region cannot do that. **`ANCHOR` and `SENTINEL` lines stay ABOVE the stop**
— they are output, and output only comes from the live region. The dead region is for the reader,
never for the run.

⚠ **A finding recorded ONLY in a commit message is recorded and simultaneously lost.** That is
where fixits lived until 2026-08-16 and it is why this section exists.
⚠ **A `fixIts.md` row is MINION-READY OR IT IS NOT A ROW** — if it cannot be handed to someone with
no context, it is not finished being written.

---

⚠⚠ **NAME WHICH LANGUAGE. A CLAIM ABOUT "THE LANGUAGE" NAMES ONE OF THREE — tok, kant, or
emitted — AND A BEAR-TRAP RECORDED ON ONE ROAD IS NOT EVIDENCE ABOUT ANOTHER UNTIL MEASURED
THERE.** Tony, ruled 2026-09-10. Project memory has carried *"three languages share the tree"*
as an editing hazard for months; this promotes it to a **recording** rule, because the expensive
version is not writing the wrong syntax, it is writing down a finding without saying which road
it was measured on.

**THREE CASUALTIES, ALL THE SAME SHAPE:**

| the claim | the road it was true on | the road it was cited on |
|---|---|---|
| **`eq` compares strings** | **tok** — where `==` is numeric and `eq` is the string compare | **kant**, which has NO `eq` at all, so the token fell through **truthy** and four registers agreed with each other for weeks |
| **`leaveRule` is the close** | **emitted tok**, where genParse's generated source calls a five-argument extern the compiler builds | **kant**, whose bodies take ONE argument — so the close the 09-08 dispatch specified could not be written, and a session went looking for a spelling that does not exist |
| **bear-trap #32, dangling `else`** | **kant**, measured at define time with the canary going 318 → 0 | quoted as a fact about *"the parser"*, i.e. about tok as well, which **has never been measured** |
| **`:.` sets a flag** | **kant**, where `:.` is opSetFlag | **tok**, where it is nothing at all — `upMark :. noPrinT;` in a `.rtn` took the canary **326 → 0** and failed three files away in `Bytecode.mm` with `no member named 'aCTionPrinT'`. The tok spelling is `upMark.noPrint = true;` |

⚠ **AND THE CASE IT WOULD HAVE CAUGHT IS #28's FOURTH ROW.** *"`eq` against a tag inside an
`iterate` body matches EVERY member"* — a **kant** measurement, written as a fact about
`iterate`. The population was real; the attribution named the wrong mechanism *and the wrong
road at once*, and it stood until a 2×3 on one line falsified it. **Had the row said "measured
in kant", the next reader would have asked what kant's `eq` is — and the answer is that there
isn't one.**

⚠ **AND THE FOURTH CASUALTY IS THE ONE THAT SHOWS THE COST IS NOT SYMMETRIC.** The first
three were claims *recorded* on the wrong road and cost a wrong belief. The fourth was a
line *written* on the wrong road, and it cost the **entire extern block** — a canary of 0
and a compile failure in a file that has nothing to do with the edit. **Writing the wrong
language fails loudly and three files away; recording on the wrong language fails
quietly and weeks later.** Both are this rule; only one of them announces itself.

**THE DISCIPLINE IS ONE WORD PER FINDING**, and it is cheap at writing time and impossible to
retrofit: say **tok**, **kant** or **emitted** when you record the measurement. A finding with
no road named is a finding whose search space nobody can reconstruct — bear-trap #19's corollary
arriving through the register rather than through the debugger.

---

## Bear Traps

Hard-won lessons. Each one has cost real debugging time.

1. **`=` tag-imposition (opAssign → setContent)** — `A = B` copies B's content into A
   but reimprints A's own tag. B's tag does not transfer. `endLabel = new("bcLabel1")`
   gives a node tagged `endLabel`, not `bcLabel1`. Use `:=` when the argument's tag
   must survive.

2. **`setContent` method-drop** — `=` (setContent) drops method bindings on copied
   content. A `copyOf` through `=` loses its `interpret` child's method. The inline
   `copyOf → +% → emitBC` path preserves it; an intermediate `=` assignment does not.

3. **`byRef` sticky — ⚠ EXPIRED, NOT WRONG. STRUCK 2026-09-03 (R3, Tony). `:=` DOES NOT
   STAMP `byRef`, AND WILL NOT.** Struck rather than deleted, because the *reason* it was
   wrong is worth more than the fact.
   ~~`:=` stamps `byRef` on the argument permanently. Any later `=` on that same field also
   references instead of copying. Audit `:=` sites whose fields later get legitimately
   `=`-copied (see TODO audit note).~~
   ⚠ **IT WAS TRUE WHEN WRITTEN AND HAS BEEN FALSE SINCE 2026-06-14 — a dated measurement
   written as a timeless fact**, the same failure this file already records for the `ipc/`
   gitignore row. Measured over every commit touching `Instruct.rtn`:

   | commit | date | `opSetGroup` |
   |---|---|---|
   | `692e121` | 2026-06-10 | `argument.byRef = true; group = argument;` — **stamps** |
   | `fa9989c` | 2026-06-14 | `if argument group = argument;` — **stamp dropped**, and note this is the bare `group =` setter, i.e. `setGroup` |
   | `9c4962b` | 2026-08-15 | hand-written `target.gGroup` / `isGROUP` / `isInitialized` — the third spelling appears |
   | today | 2026-09-03 | `if target target.setGroup(argument);` — R2 restores the `fa9989c` routing |

   **So the trap was accurate for four days and stale for eleven weeks.** The only writers of
   `byRef` today are `opSetFlag` case 31 (the explicit `:. byRef`), `Commands.rtn:556`, and
   three sites in `Bytecode.twk` — so `opAssign`'s `if argument.byRef group = argument;` arm
   is reachable **only** through an explicit `:. byRef`, never as a side effect of `:=`.
   ⚠ **THE COST IS THE UNMEASURED-CITATION FAMILY AGAIN, and this instance is its purest
   form:** this trap, `TODO.md`'s "bind with `<-` not `:=`" guidance, `TODO.md`'s standing
   sticky-`byRef` audit item, and `opAssign`'s own header all said it, all agreed, and **not
   one of them was ever re-run.** Four registers agreeing is one citation counted four times.
   The check was a single `grep`, and the *history* — which is what turned "wrong" into
   "expired" — was one loop over `git show`.
   ⚠ **The `<-`-not-`:=` advice OUTLIVES its dead reason** — `<-` is still the right binder,
   but because it rebinds a slot without a content copy, not because `:=` poisons anything.
   And `<-` **mints a copy** and is not an alias (ruled 2026-09-01), so it is not a route to a
   source field by identity either.

4. **`//` comments that interrupt an `if`-statement parse** — the narrow real trigger
   (refined 2026-06-30, Tony). A `//` is **fine** in a block, inside a `-% … %-`
   passthrough, or outside a method. The failure is positional: a `//` wedged **between
   an `if`'s condition expression and its statement** breaks the parse and cascades
   field-resolution bleed into following externs. So: don't reflexively strip every `//`
   from a method body (that over-flags) — only avoid them mid-`if` (condition↔statement).
   Near an `if`, prefer `/* */` or put the comment above the whole statement.
   **Heuristic (Tony's rule of thumb): put `//` only where a *statement* is allowed.** tok
   parses a `//` into a statement slot, so it's safe anywhere a statement is legal; the
   `if` failure is precisely where tok expects the governed statement and the `//` gets
   consumed as it, orphaning the real one.

5. **`tok` drops `#include` lines and include guards on retok** — re-add manually.

6. **`extern "C"` blocks clobbered on retok** — keep C-linkage in hand-written files.

7. **`immediateAction` binding — bare usually works; verify dispatch.** Bare
   `name immediateAction;` binds to the extern named `name`, and works for the common
   case — `copyOf`, `dumpContents`, and `testing` are all registered bare. The
   `=method` form (`x immediateAction=processFlags;`) is only needed to bind a command
   to a *differently*-named extern. **Exception:** `runByteFn` had to be
   `runByteFn immediateAction=runByteFn;` — the bare form silently failed to bind there
   (setRuleAction reads the method name from `item.text`). Cause of the asymmetry vs the
   bare-works cases is unreconciled; if a bare registration doesn't dispatch, switch to
   the explicit `=name` form.

8. **`setGroup: cannot add group to itself`** — benign but noisy. Caused by a redundant
   `:generator bcLIST` rebind inside `emitBC` scope. (Historical: `emitBC` belongs to the
   bytecode road, retired 2026-10-02; `incant/generate` keeps the text as reference.)

9. **JIT gate: `else jitSeedField` assumes a non-literal operand is a real field.** In
   `aCTionExpressioN`'s jitting branch, an operand that isn't a literal is routed to
   `jitSeedField` (unbox a real field). That holds for single-op POPs (`righty + 5`), but
   a chained expression `a + b + c` produces an inner *result* node that is also
   non-literal — and it would be wrongly handed to `jitSeedField`, which bakes a bogus
   `gCount` address. Latent: only bites when chaining lands. Guard on "already carries
   `jitData`" (the emit result) before treating an operand as a field. (Phase JIT, 2026-06-18.)
   ⚠ **DATED 2026-10-14: HISTORY.** `aCTionExpressioN` and its jitting branch are gone (the old builder deleted, SEQ 355, 2026-10-14); the
   accumulator road's jitted operands do not pass through this gate.

10. **Adding a GroupBody flag needs `groups.ext` sync AND `tokall` — miss either and it
    fails *silently and catastrophically*.** A new boolean in `GroupBody.twk`'s `bools` block
    is only half the job. Cross-file code (anything in the `GroupRules.twk` include chain —
    `Commands.rtn`, `Instruct.rtn`, …) resolves `field.newFlag` against the **`external
    GroupItem` block in `groups.ext`**, *not* the class. If the flag isn't added there too,
    tok can't parse `field.newFlag`, and — single-pass, no lexer — that parse error
    **cascades and wipes the ENTIRE extern block** from the regenerated `GroupRules.h` (0
    externs instead of ~144), so `Bytecode.mm` etc. fail with "no member named `opEQ`…".
    The tok output buries the cause in `FAIL Body3 …` lines. Second: a GroupBody change shifts
    the bitfield, so **`tokall`**, not a single retok. Symptom of a
    missed sync: `Expected a semi-colon` / `Expected } or statement` at an innocent-looking
    line. (`markWindow`/`isWindow`, 2026-06-25.)
    **CORRECTION 2026-07-27 — `tokall` does NOT "regenerate every `.mm/.h`".** It is a shell
    *function*, not a script, and its whole body is `for item in *.twk; do tok $item; done` —
    so it sweeps **only top-level `*.twk` in the current directory** (13 files). There are
    **14 more `.twk` below top level** it never touches: `GUI/*.twk` (11), `GUI/Stuff/*.twk` (2),
    `Tests/testGenerate.twk`. Those carry checked-in `.mm/.h` generated against the *old* layout,
    and a bitfield shift makes them stale in the silent way — compiles clean, links clean, wrong
    at runtime. **The check after any layout change:** grep the unswept generated files for the
    class you shifted (`grep -c "rStuff\|RuleStuff" GUI/*.mm GUI/Stuff/*.mm Tests/*.mm`). Zero
    hits ⇒ documentation-only, nothing owed — which is what it was for the `RuleStuff.parseMethod`
    add on 2026-07-27. Any hits ⇒ retok those before trusting the binary on those paths.
    Same category as bear-trap #11: the build has more surface than the instructions describe.
    ⚠ **AND ITS BLAST RADIUS REACHES EMITTED CODE, WHICH NO COMPILER CHECKS.** The JIT refuses to
    bake GroupBody struct offsets into IR for exactly this reason — a layout shift would surface
    as a WRONG NUMBER AT RUN TIME with nothing to catch it. designDocs `callNotGep` and
    `noBakedOffsets` carry the argument, and any future GEP-for-speed proposal argues against it
    in writing.
    Related, unresolved and Tony's: `GUI/Layout.twk` and `GUI/Stylish.twk` share basenames with
    the top-level `Layout.twk`/`Stylish.twk`, and only the top-level pair is ever swept.

11. **`groups.ext` lives OUTSIDE this repo** at `~/Dropbox/data/InProcess/Include/groups.ext`
    (pulled in via `groupIncludes`). It is a real **build dependency** but is **not tracked in
    the Groups git repo** — so edits to it (e.g. trap #10's flag/extern sync) won't appear in
    `git status` or any commit here. Resurrection-reader: if a build fails on a missing field
    or extern that "should be there," check this file. Note it explicitly whenever a change
    touches it.
    ⚠ **MITIGATED, NOT REMOVED — RULED 2026-08-25 (Tony): `groups.ext` IS ALWAYS COMMITTED.** It
    never rides dirty awaiting a per-pass ruling, and **every clean-kitchen pass now ends with a
    support-repo status check, not just a Groups one.** The invisibility is structural and nothing
    can remove it — a Groups `git status` will never show this file. What the rule removes is the
    **staleness**: a resurrection reader can now trust that what the support repo's history holds is
    current, instead of having to guess how far behind it has drifted. Before the rule it had sat
    uncommitted since 2026-08-21 carrying eleven insertions. First application: support `8100bb3`
    (twelve insertions), alongside Groups `df9f634`.
    ⚠⚠ **AND A BRANCH NEVER PUTS A LINE IN `groups.ext` THAT TRUNK'S SOURCE DOES NOT MATCH — Tony,
    standing from 2026-09-26 (SEQ 195 amended).** `groups.ext` is one file shared by every branch, and
    tok's `.h` ivar list is additive against it (#16), so a branch-only member leaks into trunk's
    generated class on trunk's next retok with no source behind it. **The cure is to make trunk agree
    in the same stroke:** declare the member on trunk too, inert, commented with the branch that
    reads it. First case: `branchKind` (P4, `parse-then-fire`), declared inert in trunk's
    `GroupRules.twk`; a full bare tokall on trunk was then byte-identical and the fleet unmoved.

12. **`extern "C"` name collisions link-fail silently until `Ld`** — two unrelated `extern`s
    with the same name in different `.twk` files compile clean individually (each file's own
    `tok` pass has no visibility into the other) and only blow up at the final link step
    (`duplicate symbol '_foo'`), by which point the error message gives no hint which two
    *incant* files are the culprits (only the `.o` names). Hit twice in one pass (2026-07-02):
    `blockContaining` defined in both `GroupDraw.twk` (old) and `Stylish.twk` (new rewrite);
    `indent`/`indentWH` collided with the **unrelated** debug-print `indent()` in the shared
    support `StringRoutines.C` (`extern "C"` strips C++ overload resolution, so signature
    differences don't save you — only the name matters). Before adding a new `extern` with a
    short/common name, `grep -rn "extern.*<name>(" --include=*.twk --include=*.h .` first
    (repo-wide, including support/shared dirs) — a name that only conflicts with something one
    parser pass can't see is the whole danger.

13. **`-% … %-` passthrough drops incant-declared locals tok thinks are "unused."** A local
    declared at the incant level (`Color c = getColor(name);`) that is only *referenced* inside
    a following passthrough block gets pruned — tok can't see into passthrough, decides the
    incant-level declaration (and its initializing call) is dead, and emits nothing for it,
    leaving the passthrough body referencing an undeclared C++ identifier (`use of undeclared
    identifier 'c'`). tok will warn `Declarations ignored because not used: N` when this
    happens — treat that warning as load-bearing, not cosmetic. Fix: do the whole
    computation *inside* the passthrough (call the C-linkage function directly, e.g.
    `NSColor *c = ::getColor(name);`), using the raw Apple/C++ type (`NSColor*`, not the
    incant typedef `Color` — passthrough is literal, unprocessed code, so incant's type
    aliases don't resolve there either). A variable is only safe from pruning if something
    *outside* the passthrough also references it (parameters are always safe; `hold((void*)font);
    object = font;` after a passthrough that sets `font` is why `setFont` didn't need this fix).

14. **`printf`/`cout` inside a passthrough is lost if the run ends via `stop()`.** Confirms and
    generalizes the existing run-recipe note (stdout is block-buffered when not a tty; `stop()`
    calls a hard `exit()` with no flush). Any debug/POP-tool extern that prints from inside
    `-% %-` must use `fprintf(stderr, …)` (unbuffered), not `printf(…)` (stdout) — otherwise the
    output silently vanishes and looks exactly like "the extern was never called" (cost real
    debugging time chasing a phantom no-op on 2026-07-02's `dumpColorRGB`/`dumpFontInfo`).

15. **Bare top-level incant script statements (`incant/oneTest`-style files) don't support
    `identifier = new(...)` for a not-yet-existing identifier** — `RunRulE: expected a method
    not <name>` — regardless of whether `<name>` collides with anything. **CONFIRMED FIX (same
    day, follow-up):** wrap the construction in a registered action's `code={ }` body instead of
    a bare top-level statement — `register(Name); define myAction code={ x = new("x"); ... };
    ; myAction();` (`incant/unitTests`'s `testNew argument code={ grup = new(argument); ... };`
    is the confirmed template) — run under the FULL `oneTest`-style preamble
    (`include(unitTests); include(generate); include(utilities); search reset stack Grokking;
    search Generating UnitTests bcOPs Utilities list;`). This eliminates the parse rejection.
    **But two more issues surfaced testing this (2026-07-02, unresolved):**
    (a) two-argument `new(tag,value)` still doesn't parse even inside `code={ }`
    (`ERROR processCode: <action> parse failed`) — use two-step construction instead
    (`x = new("tag"); x.text = value;`), matching `testNew`'s single-arg shape exactly.
    (b) with that fixed, a field with a real attribute attached (e.g. `boldFont.family = new(...)`
    two-step) still segfaults when passed through `setFont`/`dumpFontInfo` — before any output —
    while the exact same shape with ZERO attributes attached runs crash-free but ALSO produces
    zero output from a `fprintf(stderr,...)` call that should be unbuffered (rules out bear-trap
    #14's buffering explanation). Likely **two separate bugs**, not one: an attribute-construction-
    then-dereference crash, and an independent silent-non-dispatch of either the action call or
    the print. Separately, colors' `setColor` `properties["hexSet"]` null-deref (this trap's
    original attempt 2) **still segfaults even under the full preamble** — that global doesn't
    get populated by `include(unitTests/generate/utilities)` alone; the real init path is still
    unknown. Next agent: don't re-derive the two-arg-`new()` or `code={ }` findings above: start
    from a *zero-attribute* field in a registered action to confirm the dispatch/print path
    first, before reintroducing attribute construction.

16. **tok's `.h` ivar list is additive against `groups.ext`'s external mirror — retok/`tokall`
    alone will NOT drop a member you removed from the `.twk` class body.** Removing a field from
    a class in `.twk` and retok-ing (even a full `tokall`) leaves it sitting in the generated
    `.h`/`.mm` forever, because tok cross-checks/merges against the class's `external ClassName {
    }` mirror in `groups.ext` (outside the repo, bear-trap #11) — and that mirror doesn't update
    itself. Symptom: you delete a field, retok, and it's still in the header (and still getting
    zero-initialized in every constructor). Fix: edit `groups.ext`'s matching `external ClassName`
    block to match, THEN `tokall`. Found 2026-07-02 removing `Stylish`'s `subbed` (plus 5
    already-stale `shadowBlur`/`shadowOffset`/`shadowX`/`shadowY`/`shadowColor` ivars that had
    drifted out of `Stylish.twk` at some earlier, unrecorded refactor and were still being
    zero-inited in every `Stylish` constructor). Generalizes bear-trap #10 beyond
    GroupBody-flag-and-extern-sync to any class's ivar list.
    ⚠ **CORRECTED 2026-10-02 (deepClean D-8): THAT CLEANUP NEVER REACHED `groups.ext`.** Its Stylish block
    (:840-850) still carried `shadowBlur`, `shadowOffset`, `shadowX`, `shadowY`, `shadowColor` and `subbed`,
    so by this trap's own mechanism they were still in Stylish.h and still zero-inited three months later.
    The trap was right and the fix it describes was written down, not landed. deepClean D-19 cuts them.

17. **A short/common bare keyword can be silently claimed by TAWK's own Apple-symbol alias table,
    shadowing a same-named real function elsewhere — only surfacing when both get compiled in the
    same pass.** `~/data/support/Include/OCframe` (a global, cross-project TAWK keyword table,
    shared with other TAWK-based projects) maps `alignLeft`/`alignCenter`/`alignRight` to
    `NSLeftTextAlignment`/etc. Separately, `~/data/support/Frame/StringRoutines.C` (also shared,
    cross-project) has a genuine `alignLeft(text, length)` string-padding function, used by
    `Debug.rtn`. Both are legitimate, both are outside this repo, and tok's keyword resolution
    doesn't scope the alias per-file — so the moment BOTH are live in the same `tokall` pass (as
    happened 2026-07-02 once `Layout.twk` started using `alignLeft` as the Apple constant),
    `Debug.rtn`'s real function call silently mis-generates as `NSLeftTextAlignment(tag,20)` — a
    non-existent function call, caught only at the C++ compile step (`called object type
    'NSTextAlignment' is not a function or function pointer`), with no hint that the actual cause
    was in an unrelated file two directories away. **Do not rename either shared/cross-project
    definition to fix this** — blast radius extends beyond this repo. Fix at the narrow call site
    instead: wrap the colliding usage in `-% … %-` passthrough with the real, long Apple constant
    name (`NSLeftTextAlignment`, not the short alias `alignLeft`) — this sidesteps the alias table
    for that one call site without touching either shared definition. Before adding a *new* short
    bare-keyword usage of an Apple constant alias anywhere, grep the target name across the repo
    first (`grep -rn "<name>(" --include=*.twk --include=*.rtn .`) — the danger class is identical
    to bear-trap #12 (extern "C" collisions) but one layer up, at the TAWK-keyword level instead
    of the linker level, and harder to spot because it isn't `extern`-declared anywhere to grep for.

18. **OBSERVATION (confirmed, load-bearing): tok's `#name(args)-...-` macro facility would not
    support the shapes genParse needed, so genParse §3 was rewritten against ordinary `extern`
    functions — which is why that code looks the way it does. ATTRIBUTION (RULED 2026-09-16,
    CLOSED AS UNKNOWN — see the end of this entry): *why* it wouldn't was never isolated, and
    the causal headline this entry used to carry is falsified by shipping code.** Read the three
    failure modes below as reproduced symptoms, which they are, and not as a mechanism, which
    they are not.
    ~~only works when the invocation is the ENTIRE, SOLE
    body of its containing function~~ — exactly `testMacro`'s only existing usage (`testAny`/
    `testCharacter`/`testSet`, each just `use field \n testMacro(...);`). The moment a macro call
    is one statement among several, it fails, and fails in two different ways depending on shape:
    (a) nested in an expression (`return someMacro(x) && true;`, or even bare
    `return someMacro(x);`) — **silently does not expand**, emitted verbatim as a literal call to a
    function that doesn't exist, flagged only as "referenced but not declared" in a trailing
    comment; fails at the C++ compile step, not at tok. (b) a bare statement that is NOT the
    function's only statement (preceded or followed by other code) — **tok segfaults** (exit 139),
    reproduced with both a GCC `({...})` block and plain ordinary tok syntax matching `testMacro`'s
    own style, so it is not about `({...})` specifically. (c) **the most consequential**: two
    macro calls in sequence in one function (an `enterX(...)` bare statement followed by
    `return leaveX(...);`) does not crash, but silently drops the FIRST macro's statement entirely
    (locals pruned, "Declarations ignored because not used: N" — the same warning bear-trap #13
    uses for a different cause) while the SECOND remains an unresolved, unexpanded call. Neither
    macro fires. (The four candidate mechanisms that once stood here — a category mismatch, a
    terminating semicolon, column-0 position, the `use field` prefix — are **struck by the
    2026-09-16 ruling at the foot of this entry**; do not re-derive them.) **Fix that actually
    worked**:
    don't use tok macros for anything beyond `testMacro`'s existing shape. Write plain `extern`
    functions instead — they're expressions by construction, so `&&`/`||` composition works
    natively with zero substitution machinery, and multiple calls in one function are just
    ordinary sequential statements. (genParse S3, 2026-07-25 — see `docs/genParseSpec.md` (retired 2026-11-11, git 2144dde6).)
    **ATTRIBUTION — RULED 2026-09-16 (Tony): CLOSED AS UNKNOWN, AND THE FOUR CANDIDATES ARE
    STRUCK.** *Cause not isolated; not pursued — would require tok work. Do not use tok macros
    outside `testMacro`'s existing shape.* Settling it means tok maintenance, and nothing in the
    tree depends on the answer, so the question is closed rather than parked — **do not re-open
    it, and do not re-derive the candidate list.** The strikethrough above stays struck: the
    "sole body of its function" rule is **falsified by shipping code**, because `testSet` in
    `RuleStuff.twk` has a declaration (`PLGset set = characterSet;`) *before* its `testMacro(...)`
    call and works in the current build. **What stands as doctrine, undiminished by the closure:
    the three failure modes above, reproduced; tok exiting 139 with no diagnostic is a real
    defect; and the fix that worked was to stop using macros for anything beyond `testMacro`'s
    existing shape — write plain `extern` functions instead.** Split out per bear-trap #19's
    corollary — reproduction proves the SYMPTOM, never the CAUSE, and this entry was one bad
    session from hardening a wrong mechanism into doctrine.

19. **The "invocation blocker" is an ENVIRONMENT/STALENESS class, not a language class — suspect
    the build state before the language.** Signature: an `extern` registered as an incant command
    produces *nothing at all* — never entered, clean exit, no error, no diagnostic. Four instances
    to date (genParse Step 1, Step 2, `runScaf2`, and the runJSONblock-era one). **Every one has
    resolved as build/regen state, none as an incant-language rule.** `runScaf2` (2026-07-27) is
    the cautionary case: it was narrowed hard — `nm` showed `_runScaf2` live, codegen was
    structurally identical to the working `runScaf`, single-entry `=value` registration, non-brace
    input — and the surviving hypothesis was *"incant command names can't carry trailing digits."*
    **That hypothesis is FALSE.** After a `groups.ext` sync and a full `tokall` for unrelated work,
    `runScaf2` dispatched with no change to its name, registration, or call site. Digits are fine.
    **So when a registered command won't dispatch, in order:** (1) re-sync `groups.ext` (bear-traps
    #10/#11/#16 — it is out of repo and merges rather than regenerates, so it goes stale silently);
    (2) full `tokall` (see #10's correction — and note it misses subdirectories); (3) rebuild; and
    only *then* start hypothesising about the language. The cheap mechanical sweep has beaten the
    clever narrowing four times out of four.
    **THE COROLLARY, AND IT IS BIGGER THAN THIS ENTRY — read it as a general rule, not a fact
    about command dispatch: a hypothesis that survives narrowing is not thereby confirmed.
    Narrowing is only valid INSIDE the space you are searching. When it fails, the usual defect is
    a wrong SPACE, not a wrong candidate — the real cause sits in a file the narrowing never
    looked at.** `runScaf2`'s digit theory was the last hypothesis standing and still wrong,
    because the cause was in `groups.ext`, which is outside the repo and was never in the search.
    The same shape ran four separate times on 2026-07-27 alone, each surviving careful reasoning
    and dying on contact with a single grep: (1) `runScaf2` = digits, actually regen staleness;
    (2) the `ruleSTUFF` clobber-window story, actually a `field.rStuff`-vs-`label.rStuff`
    provenance difference — and `parse()` already set it post-descent, so the window never existed;
    (3) `setLabel` deleted and its job orphaned, actually taken over by `<:` in a rewritten
    JSONfield; (4) min-zeroing as the JSON cause, actually never executed at all. **Cost of the
    check in every case: one grep. Cost of the reasoning: hours.** Grep first, theorize second —
    and when a theory survives, ask what files were never in the search space before believing it.

20. **tok's fnptr member syntax takes MULTIPLE arguments** — `int &name(TypeA, TypeB);` in a class
    body generates `int (*name)(TypeA *, TypeB *);`. Only the single-argument `testMatch`
    (`RuleStuff.twk:21`) existed as precedent, so this was untested until `parseMethod` on
    2026-07-27. Not a trap — an idiom worth knowing, because it converts an interface *convention*
    into a compiler-enforced *type*: a uniform generated-method signature stops being something
    every call site must remember and becomes something the field declaration guarantees. Note the
    corollary: widening such a signature later is a **layout change** (bear-trap #10's whole
    apparatus — `groups.ext` sync plus `tokall`), not an edit. Same file also shows the dispatch
    idiom to copy — `if <fnptr>  result = <fnptr>(args)` at `GroupItem.twk:949-950` — and the one
    NOT to copy: `testMatch`'s lazy `if !testMatch setTestMatch()` self-initialisation.

21. **Identical commit message does NOT mean identical commit. Compare TREES, not subjects.**
    Two commits can carry the same subject line, the same body, the same author and intent, and
    land different content — a rebase, an amend, a cherry-pick with drift, or a re-do after
    feedback all produce exactly that. A commit message is evidence about *what someone was doing*,
    not about *what landed*. Found 2026-07-27 one sentence away from an irreversible mistake:
    `origin/jit-unified-emit-wip` carried `28347a7` "WIP: unified JIT emit-on-walk model…", and our
    branch carried `3cce6d8` with a **byte-identical subject**. The natural read — twins, so
    discarding the remote one is free — was about to justify a `git push --force`. The check that
    killed it took ten seconds:
    ```
    git rev-parse <a>^{tree}  vs  git rev-parse <b>^{tree}     # definitive
    git show <a> | git patch-id --stable                       # content identity
    git diff --stat <a> <b>                                    # what actually differs
    ```
    Trees differed; `git diff HEAD 28347a7` showed real content in the remote commit absent from
    HEAD (June-vintage `incant/utilities`, `groupDirectives`, `incant/grammar`, `ruleActions.rtn`,
    `jitEmitters.rtn`). **The correct move when you cannot fully account for a tree is
    `git merge -s ours <ref>`, not `--force`:** it records the discard as a deliberate decision,
    keeps the commit permanently reachable, and turns the follow-up into an ordinary push. A force
    destroys the last copy of something unaudited to save nothing. Generalises past git — see
    bear-trap #19's corollary: a matching label is not a verified identity, and the asymmetry
    between "cheap check" and "irreversible action" decides how much proof you need.

23. **`tok sourceFile directivesFile` — THE DIRECTIVES FILE IS AN ARGUMENT, and a bare `tok
    File.twk` SILENTLY APPLIES ZERO DIRECTIVES.** No warning, exit 0, and the injected code simply
    is not in the generated `.mm`. So any retok **strips every directive** unless the file is named
    on the command line — `tok GroupRules.twk groupDirectives`. Found 2026-08-02 the expensive way:
    the directives vanished after a retok, reverting `groupDirectives` did NOT bring them back, and
    the edit looked guilty because the edit was the only thing that had changed *in the space being
    searched*. Bear-trap #19's corollary exactly, except the file the narrowing never looked at was
    the **command line**. Symptom to recognise: generated code that used to contain directive-
    injected statements now contains none, with a clean tok exit. (Related: `tokall` is a shell
    function whose body is `for item in *.twk; do tok $item; done` — see #10's correction — so it
    passes no directives file either.)
    ⚠ **CROSS-ANNOTATION, 2026-08-05 — THIS ENTRY AND THE 08-02 RULING POINT OPPOSITE WAYS, AND
    THE FORK HAS NOW COST TWO REBUILDS (one in each direction).** This trap says *name the
    directives file or lose your directives*; the old wakeup's 08-02 section (a vintage retired 2026-11-11, git 2144dde6) says *the `.mm` are
    retok'd **without** directives at Tony's word*. **Both are true, and they answer different
    questions.** Read the discriminator before you type the command:
    | you want | the invocation | what you get |
    |---|---|---|
    | a **normal build** — the committed `.mm`, anything a POP or a baseline will be measured against | `tok GroupRules.twk` | clean codegen, no trace |
    | **ephemeral instrumentation** — you are hunting, and you want the hooks | `tok GroupRules.twk groupDirectives` | an **instrumented binary** |
    **The default is BARE.** `groupDirectives` currently carries ~10 `active` hooks (e.g. line 23
    on `aCTionDefinE`), so passing it injects live `cerr` trace into ordinary runs. A binary built
    that way must **not** be used to measure a POP and its `.mm` must **not** be committed —
    that is precisely the 08-02 defect where an *instrument* broke three POP targets by prepending
    ~290 lines of trace with zero content divergence. Paid for again on 2026-08-05: a retok that
    correctly applied bear-trap #23 flooded a JIT measurement, and the run had to be discarded and
    rebuilt bare. **A trap that tells you how to turn something ON is not a ruling that it should
    be on.**
    ⚠⚠ **AND THAT RULING NOW EXISTS, 2026-09-17 (Tony): BARE IS THE DEFAULT STATE, and Clod
    retoks bare before any commit and before any number, with a one-line note rather than a
    request. See the Working Relationship section -- this entry stays the HOW and that one is
    the WHETHER.**

    ⚠⚠ **AND THE 2026-08-18 HARDENING, WHICH RAISES THE STAKES: A DIRECTIVES BUILD IS
    *SEMANTICALLY DIFFERENT*, NOT MERELY INSTRUMENTED.** Everything above treats the hazard as
    *extra output* — trace lines polluting a diff. That understates it. A directive injects
    arbitrary code at its anchor, and some armed entries **change behaviour**: `aCTionNamE
    starting active` is `if arg eq "this" result = 0;`, which alters how a name resolves. A binary
    built with directives is therefore **a different program**, and a byte-agreement,
    fleet-unmoved or POP result taken on it is a result about that other program.

    **THE RULE, now doctrine rather than habit: REBUILD BARE BEFORE ANY CAPTURE.** Not "discard
    the run if it looks noisy" — the noisy case is the *lucky* one, because you can see it. An
    armed behaviour-changing directive produces a clean-looking capture that is simply about
    something else. The order is: `tok <file>` with no directives file · rebuild · *then* measure.
    Ratified 2026-08-18 after the F-15 landing, where the bare rebuild was done first and the
    before/after certification is only worth anything because it was.

    ⚠⚠ **AMENDED 2026-09-10 (Tony) — THERE IS NOW A REPLACEMENT, AND IT IS THE DEFAULT:
    THE MEASURE CALLOUT.** A `measure*` method **opens with its own arming check and is inert
    otherwise; the callout line in the seat is PERMANENT and carries NO GATE.** One callout per
    seat, **named for the seat**, the seat's state as arguments, **returning nothing into the
    caller and writing nothing it is handed.** The prefix `measure` is **reserved**, and
    **`grep -n 'measure[A-Z]'` is the census.**

    **Reach for a callout first; reach for a directives build only when no seat exists to put one
    in.** The three reasons are the three failures of what it replaces. A directives build is a
    **different program**, not an annotated one — everything above this line. **Inline prints**
    fail the other way: cheap to add, **invisible to any census**, and they leave with the person
    who added them, so the seat goes dark and the next investigation re-derives it. A callout is
    in source (so it is in git and in the census), gated (so it costs nothing on an ordinary run),
    and permanent (so a seat measured once **stays** measurable).

    ⚠ **THE PATTERN WAS ALREADY WORKING BEFORE IT WAS RULED** — `measureLabelMint`,
    `measureLabelProbe` and `measureParentProbe`, minted 2026-09-04 — and one of them,
    `measureLabelProbe`, was **pinned by exact string in `genLadder/pop.sh`** (⚠ no longer: those
    rows retired by mapping under F-109, and the callout itself is cut in deepClean S3). So *no gate on
    the callout* and *the format is an instrument* are both load-bearing: changing either is a re-pin
    owed a sentence. First use under the rule: `measureRuleDispatch` in `runOP`, which is the only
    line in the tree that can report `arm=NONE`. The **why** lives in `incant/designDocs` under
    `TokFiles -> measure -> MeasureCallouts`; this row is the **what to do**.

    ⚠ **A `measure*` METHOD READS THE STATE IT IS HANDED; IT NEVER RECOMPUTES THE DECISION IT
    WITNESSES.** Adopted 2026-09-10, and it was paid for within the hour of the rule it amends.
    `measureRuleDispatch`'s `arm=` string **re-derived `runOP`'s ladder** instead of reading the
    outcome, so the moment the door widened from `isRule` to `hasNewParsE` it still printed
    `arm=NONE` **for the node that had just gone through it**. ⚠ **A witness that recomputes its
    subject's decision drifts from it silently, and it drifts in the direction that hides the
    change you just made** — which is exactly when you are trusting it most. Where the outcome
    cannot be handed in, say so in the callout's header and edit the two together.

    ⚠ **THERE ARE TWO SPECIES OF CALLOUT AND THE PREFIX IS WHAT TELLS THEM APART: A WITNESS
    REPORTS AND A HAND CHANGES THE TREE.** A witness wears `measure` and is bound by everything
    above — gated, inert when disarmed, writes nothing it is handed. A **hand** is an ordinary
    extracted arm (`handleCall`, `handleSubscript`; `handleUnary` and `handleDot` went with the old builder deleted, SEQ 355, 2026-10-14)
    and wears **no prefix**, because it is load-bearing code that happens to be called from one
    line. **The reserved prefix is the whole discipline: `grep -n 'measure[A-Z]'` has to return
    instruments and nothing else, or the census stops meaning anything.** A hand that took the
    prefix would make every future reader ask whether the run changes when it is disarmed — and
    the answer for a hand is that it cannot be disarmed at all.

25. **`testing()` ROUTES BY `isCoded`, AND AN INTERPRETED RUN CONSUMES IT — SO AN ORACLE PLACED
    ABOVE THE JITTED HALF SILENTLY MEASURES THE WRONG ENGINE, AT EXIT 0.** `testing()` calls
    `jitRunAction` only `if input.isCoded` and otherwise falls to `jitRunIfTest`, the control-flow
    smoke test (`Commands.rtn:663-664`). Running the action interpreted first clears that, so a
    fixture written in the natural order — *record the oracle, then jit it* — compiles nothing,
    asserts nothing about the JIT, and **prints a plausible number the whole way**. Symptom to
    recognise: `=== jitRunIfTest on <action> ===` where you expected
    `=== jitRunAction: entering on <action> ===`. **Fixture order is therefore load-bearing: the
    jitted half FIRST, the oracle last** — which is what `incant/jitJR` already does, for reasons
    its header never states. (2026-08-05.)
    ⚠ **AND ITS SHARPER SIBLING, found the same day: A POST-JIT INTERPRETED CALL IS NOT A CLEAN
    ORACLE FOR A *RETURNED* VALUE.** Putting the oracle last fixes the routing but not this. The
    identical interpreted call returns **120 standalone and 5 below the jitted fires** — the
    outermost activation's pre-call value, which is the save/restore signature — because
    `recursive` is **cleared at run time** by `restoreLocalFields` (`GroupActions.rtn:587`), so
    whether the frame bracket runs depends on **invocation history**. It went unnoticed for as long
    as it did because reading a **FIELD** in the same position is correct (`incant/jitJR` does
    exactly that and is right); only a **returned** value diverges, and returned values were not
    assertable until the return emitter landed. **The fix is a separate process, not a separate
    statement** — `incant/jitJRt2o` and `incant/jitJRt3o` exist for nothing else.

24. **AN INCANT ACCESSOR IS NOT A tok ACCESSOR, and the failure surfaces three files away.**
    Writing `field.listLengtH` (the incant spelling) in a `.rtn` produces bear-trap #10's exact
    signature — `Expected } or statement` / `FAIL Body3 at: …` / `Expected a semi-colon` — which
    **cascades and wipes the ENTIRE extern block from the regenerated `GroupRules.h`** (0 externs),
    so the build fails in `Bytecode.mm` with `no member named 'opEQ'` and nothing points at the
    real line. tok exits **139**. In tok source use `groupList` (the raw field, which is what
    `nextGroup` itself tests) or `contents()`. Generalises #10 from *GroupBody-flag/extern sync* to
    **any tok-vs-incant accessor confusion in a `.rtn`**, and the detector is the same either way:
    **`grep -c '^extern' GroupRules.h` after every retok.** A sudden drop to 0 is this. Same family
    as the three-languages-share-the-tree note — before editing, confirm which language the line is.
    (2026-08-02.)

22. **AN ACTION MUST NEVER DESTRUCTIVELY MUTATE ITS OWN PARSE-TREE NODES. Action bodies are
    parsed ONCE into a cached BlocK and then RE-EXECUTED — so anything an action does to the
    nodes it was parsed from is PERMANENT, and it is the SECOND execution that pays.** The
    action reads correctly the first time and returns something empty, wrong, or null every
    time after; nothing in between is visible. Found 2026-07-31 in a two-day-old
    `aCTionStringXP`, whose last two lines were `stuff.clear();` then
    `return opString(stuff,buffer);` — the clear emptied the very attribute list
    (`stuff=PrintXP+`) that the *next* execution of that same statement had to walk. It read
    as sound code: clear the target, then write into it. It is not, because the target and
    the source were the same node.
    **The tell is a fixture that passes once.** `oneTest` showed exactly ONE symptom — `gIF`'s
    second label came out empty — because `gIF`'s first label mint is the only statement in
    the whole run reached twice. One occurrence looked like a one-off; it was the entire class.
    **So the coverage rule that follows is the useful half: any fixture for a statement-level
    feature must reach the SAME STATEMENT TWICE**, and `incant/stringT` row 2 exists for
    nothing else. A fixture that exercises a feature once cannot see this defect at all.
    Related but distinct from bear-trap #2 (`setContent` drops methods) and from
    `saveLocalFields`' list-pointer bug (2026-07-29): those are about what a COPY loses, this
    is about what an ACTION destroys in place. Same family as project memory's "Executed BlocK
    is built once and cached" — that note records the mechanism; this records what it costs.

26. **A FIELD WITH NO DATA RETURNS ITS OWN TAG FROM `.text`. THE INVOICE IS AT SIX PAYMENTS AND
    COUNTING — treat every `.text` read as "value, or the name if there is no value".** This one
    fact is behind an entire family of bugs that look unrelated, and its signature is always the
    same: **a wrong answer wearing the shape of a real reading.** Not a crash, not an empty — a
    plausible string that happens to be the identifier you were asking about.
    **The ledger, because the pattern is the point:**
    | # | site | what it cost |
    |---|---|---|
    | 1 | `+=` pre-load (2026-07-30) | an unguarded pre-load would concatenate onto the field's OWN NAME. The guard is `data`, **not** "text is non-empty" |
    | 2 | `if x.taG;` as an existence test (2026-08-03) | truthy whether or not the lookup found anything; produced a false tools-down alarm. **Use `if x;`** |
    | 3 | PJ-8's record clear (2026-08-06) | `clear()`ing the `JiT` attribute makes it read back as the string `"JiT"`, so every non-empty check in the fleet passes on it. **`setText("")`, never `clear()`**, for anything a POP reads |
    | 4 | the `parensMin` localizer (2026-08-06) | `pmOut = argument;` then printing `pmOut` gave `pmOut is pmOut` — **with the mechanism installed AND removed alike.** A fixture that discriminated nothing and would have been read as proof. Print from INSIDE the action instead |
    | 5 | `genParse`'s argument (2026-08-06) | the BARE form (`genParse(Parens)`) worked **by accident of this trap** — a node with no data echoes the tag, which happens to be the rule name — while the FIELD form failed by the same mechanism, because the *reference* node passed in has no data even when the *defined* field does |
    | 6 | define syntax (2026-08-06) | **`gsRule "Parens";` does NOT give the field data** and prints as `gsRule`; only `gsRule = "Parens";` does. Two characters, and the failure is a plausible name |
    | 7 | **`*x.flagName` is NOT a flag read** (2026-09-15) | one character turned a red fixture green. `incant/fixits/faceFlagsNoCross` asked "did the flag cross to the face" as `*fcFace.noPrinT` and read **1**; `incant/pop/faceT` asks it as `faFace.noPrinT` and reads **0**. A 2×3 named the starred form as the liar, and **the row that kills it is the SOURCE row, where the answer is not in doubt**: read with no star the face gives 0, the never-written control 0, the source **1**; read WITH a star the face gives 1 and *both* the control and **the source** give a **tag echo — no data at all**. So it answers in one position out of three, and the one it answers is the one nobody could check. Mechanism is bear-trap #48's second half — `.` lives in `UnaryOPS`, so `*a.b` is two terms associating right-to-left as `*(a.b)`, a star applied to a flag's *value*. ⚠ **The cost was nearly a false retirement**: the citizen looked like it had started passing, and retiring it on that reading would have banked a fix that did not happen |
    ⚠⚠ **PAYMENT 7 SHARPENED 2026-09-16, AND THE PRACTICAL ADVICE IS UNCHANGED — READ A FLAG
    WITHOUT THE STAR.** What moves is *why*. The starred form is not lying; it is **asking a
    different question and getting a lawful answer**. `*x` on a field that holds no group
    **yields NULL by ruling** (Tony 2026-09-05, re-affirmed 2026-09-16,
    `Instruct.opDeref.starRuling`), so on the SOURCE row — a plain field — the star lawfully
    answers nothing, and that is the row payment 7 called the killer.
    ⚠ **And the FACE row's 1 is lawful too, which is the half that was wrong.** `starFlagT`'s
    SF-0 control compared the original against the **holder** instead of against the **face**.
    Corrected, the face shares the original's **body #2**, so a flag written to one is readable
    through the other and `*face.flagName` reading 1 is the flag crossing **as it should**.
    **So the spelling is a category mismatch, not a liar** — and `isGrouP` (GroupFields 43,
    minted 2026-09-16) is the accessor that lets you ask which you are holding before you star
    it. The population the row reports is unchanged; only the blame moves.
    ⚠⚠ **A DATED EXCEPTION TO THE STAR LAW (Tony, 2026-10-22, SEQ 399): `f +% a b c` UNWRAPS EACH HOLDER ENTRY ONE LEVEL** -- it attaches what `*a`, `*b`, `*c` would; a plain entry attaches as before. opAddAttribute's list arm ONLY (`Instruct.opAddAttribute.listHolderUnwraps`; fleet `incant/pop/plusUnwrapT`). The comma form is not the spelling.

    ⚠ **AND THE LEDGER'S HEADER NOW UNDERSTATES IT: PAYMENT 7 IS NOT A `.text` READ AT ALL.**
    The first six are one mechanism -- a data-less field echoing its tag. Payment 7 is a
    *parse* fact wearing the same clothes, and it arrives through a spelling nobody would
    call a `.text` read. **What the whole family shares is the SYMPTOM, not the cause: a
    plausible answer wearing the shape of a real reading.** So the detector generalises and
    the rule does not -- when a one-character spelling change moves an answer, **ask the
    question in a position where you already know the answer** before believing either.
    **THE RULE THAT FALLS OUT, and it is cheap: never test presence or identity with `.text`.**
    Test `data` for "does this field carry a value", test the node itself (`if x;`) for existence,
    and when reading a name out of a field, be explicit about which you want. Payment 5 is the one
    to remember, because there the trap made something *work* — and a thing that works by accident
    breaks the day the accident stops.

27. **A FIXTURE'S COMMENT HEADER IS NOT INERT — it can kill the parse before the first statement,
    at exit 138 with ZERO BYTES of output.** Candidate trap, 2026-08-08, reproduced and bisected but
    **not diagnosed to a cause**. `incant/jitXnest`'s original header crashed the run: no output at
    all, not even the `Search list:` line, so it read as "the binary is broken" rather than "your
    comment is". Bisection: **fields-only crashed, every action was innocent, and the header ALONE
    reproduced it**; rewriting the header as plain prose fixed it with the fixture body untouched.
    The offending block held **indented, code-shaped lines** (statement-looking text with `;`, an
    assignment, and an arrow token). Consistent with the standing fact that **tok/incant have no
    lexer and comments are parsed, not skipped** (project memory; bear-trap #4 is the same family at
    statement scope, and the `/* */` type-name note is its sibling).
    **Practical rule until someone diagnoses it: fixture headers get PROSE, not pasted code.** If a
    header must show a construct, keep it un-indented and free of `;` and operator tokens.
    ⚠ **METHOD NOTE, recorded because it is the only reason a wrong cause is not written here:** the
    attractive theory was the `<-` **rebind operator** appearing in the header. It was **tested and
    FALSIFIED** — a header containing `<-` runs clean — *before* the bisect landed. Bear-trap #19's
    corollary in its cheap direction: the theory that survives narrowing is not thereby confirmed,
    and one test beat an hour of plausible reasoning.

28. **THREE INCANT SPELLINGS THAT FAIL WITHOUT SAYING SO — CANDIDATE TRAPS, symptoms reproduced
    and bisected 2026-08-09 while building the decoder, NONE DIAGNOSED.** Recorded as symptoms
    only, per bear-trap #18's split: reproduction proves the SYMPTOM, never the CAUSE.
    | spelling | what happens |
    |---|---|
    | `group[argument.text]` in an action body | **exit 139, ZERO bytes of output** — before the `Search list:` line, so it reads as "the binary is broken". `group[argument.taG]` in the identical position works. Bear-trap #26's family: `.taG` is the reliable read of a name |
    | `if !x.attribute;` | **exit 139, ZERO bytes of output.** The positive form `if x.attribute;` is fine, and so is `x.attribute == "literal"` |
    | `print "":;` for a blank line, **or any WHITESPACE-ONLY literal** | prints the **string `quoteBody`**. Use `print :;` (jiquery's idiom), or put real characters in the literal (`cerr "   rule " x`). ⚠ **RECLASSIFIED 2026-08-27 (ruled, Tony) — THIS ROW IS NOT A TRAP, IT IS DOCTRINE, AND IT IS THE ONE ROW HERE THAT NAMES NO DEFECT IN THE LANGUAGE.** **Kant has no empty strings, by design.** A literal with no characters carries no data, and a field with no data returns its own tag (#26) — that is the design working, not failing. **The defect is in the EXPECTATION**: code that writes `""` is asking for a value the language does not have, and gets the only honest answer there is. So there is nothing here to fix and nothing to guard against; there is a spelling to learn. ⚠ **WIDENED the same day: empty → EFFECTIVELY empty.** `cerr "   " x` prints `quoteBody` exactly as `""` does, and that is the form worth remembering, because the spelling reads as ordinary indentation and the output reads as a stray word rather than a missing one — so the expectation is wrong in a place nobody is looking at it. Same design, wider net |
    | `eq` against a tag inside an `iterate` body | **matches EVERY member.** Both `if taG eq "x"` and
      `if fbCur.taG eq "x"` used as a skip guard in an `iterate`/`while ++` walk skipped the entire
      population — 43 installs became 0. No error, no diagnostic; the walk simply does nothing and a
      control built on it is **void rather than negative**. Found 2026-08-19 building F-31's negative
      control, and the A/B that replaced it needed no name test at all.
      ⚠⚠ **AMENDED 2026-09-10, AND THE ATTRIBUTION IN THIS ROW WAS WRONG: THE DISCRIMINATOR IS `eq`,
      NOT `iterate`.** `eq` is a **tok** operator and **kant has none** — it is registered nowhere in
      `incant/setup`'s `Operators` — so the token falls through **truthy** instead of refusing, in any
      position, inside a walk or outside one. `==` is opEQ and compares values correctly. Measured six
      ways on three tags in one run (`incant/attic/branchTagTruth` carries the table): `*btT ==` and
      bare `taG ==` both read **1**, `*btT eq` and `btT eq` both read **3**. ⚠ **The star is NOT the
      variable** — `eq` is void with it and without it — which is why an A/B that varies two things at
      once cannot name a cause. **The population this row reports is real; only the blame moves.**
      ⚠ **THREE OTHER CITATIONS DIE WITH IT**, all of them agreeing with this row and all of them
      taken through `eq`: `incant/f31:132`, `incant/fixBisect:47-48`'s name-skip control, and
      branchTagTruth's own four-spelling table with its headline claim that *"this language has no
      working string discriminator in this position, measured four ways"* — **withdrawn; two spellings
      discriminate and one of them needs no capture at all.** Four registers agreeing was one bad
      spelling counted four times, and measuring four ways is not measuring if all four share a
      variable nobody varied. ⚠ **And the census sweep that found it: there are ZERO executable `eq`
      in `incant/` today — all eight remaining hits are prose in dead regions, recording exactly the
      void measurements above.** |
    **And a fourth, mechanical rather than syntactic, in the same silent class: `include(X)`
    SEARCHES NO PATH.** `getFile` opens the name relative to the working directory; every
    includable file is registered by hand in **`incant/setup`'s `fILEs` registry**
    (`grammar`, `utilities`, `unitTests`, `jigcorpus`, …). A new corpus file that is not
    registered there fails with `getFile: could not open file: <name>` **and the run continues to
    exit 0** — so the file is simply not there and nothing downstream says why.
    ⚠ **The instructive part is the shared signature, not the three spellings:** all four fail in
    a way that points at the wrong thing. Two produce no output at all (which reads as a broken
    build), one produces a plausible string (which reads as data), and one produces a missing
    include at exit 0 (which reads as a working run). None of them names the line.

29. **A `/* */` BLOCK COMMENT WEDGED BETWEEN TWO ARMS OF AN `if`/`or` CHAIN — immediately before an
    `or` — WIPES THE ENTIRE EXTERN BLOCK TO ZERO.** Bear-trap #4 one scope up: same no-lexer cause
    (comments are *parsed*, not skipped), but `/* */` instead of `//`, and **chain arms** instead of
    an `if`'s governed statement. Signature is #10/#24's exactly — `grep -c '^extern' GroupRules.h`
    goes **288 → 0**, and the build then fails three files away in `Bytecode.mm` with `no member
    named 'opEQ'`. tok prints `FAIL Block at: or <cond> {` **and** `FAIL Body3 at: {_...`, where the
    Body3 line names the **START of the enclosing function**, not the comment — so the diagnostic
    points at a function that is fine.
    **MEASURED THREE WAYS, 2026-08-16, in `genParse.rtn`'s `planTerm` (the same edit each time,
    only the comment moved):**
    | placement | externs |
    |---|---|
    | above the whole `if`/`or` chain | **288 — fine** |
    | inside an arm's braced body, after the `{` | **288 — fine** |
    | between two arms, immediately before an `or` | **0 — fatal** |
    **The cure is the convention that was already there**: `planTerm`'s existing design comments all
    sit above the chain, and the trap was walked into by not copying them. Put the prose above the
    whole chain, or inside the arm it describes — never in the gap between arms.
    ⚠ **The bisect is worth copying too, because content looks guilty and is not.** Every paragraph
    of the comment killed it individually, which is what proves the cause is POSITION rather than
    any token inside it — an hour of hunting for a bad character is an hour wasted. And the standing
    canary is what caught it: **`grep -c '^extern' GroupRules.h` after every retok.**

59. **A `//` COMMENT LINE INSIDE A tok STRUCT BODY BREAKS THE PARSE AND EMPTIES THE EXTERN BLOCK —
    AND A tokall SWEEP CARRIES ON PAST IT.** Gloss: the struct takes no comment. #29's family one
    construct over: no lexer, so a comment is parsed, and inside `struct ParseActivation { ... }`
    (in `class GroupRules`) a `//` line between two fields is not a field. Measured once,
    2026-11-01, SEQ 502 R1a (`19c8f799`), adding `nameOwner`:
    | the comment | `tok GroupRules.twk` | canary |
    |---|---|---|
    | a `//` line between `compileOwner` and the new field | **fails** | **397 → 0** |
    | the same note moved into the struct's header comment, above `struct` | parses | **397** |
    ⚠ **THE CANARY IS THE ONLY WITNESS.** `tok GroupRules.twk` itself exits non-zero, but `tokall`
    is `for f in *.twk; do tok $f; done`: it keeps going and its status is the LAST file's, so the
    sweep reads clean and the generated `.h` still changed — the diff looks like progress. Only
    `grep -c '^extern' GroupRules.h` said anything. **The cure is placement:** a struct's notes go
    in the comment above the `struct` line. Measured with a `//` line only; a `/* */` inside a struct
    is not claimed either way (bear-trap #18's split).

60. **AN INSTRUCT'S OP ENTRY SHARES ITS BODY WITH THE OPERATORS REGISTRY ENTRY. A BUILD-TIME WALK THAT CHANGES AN OP MUST
    REPLACE THE ENTRY IN THE LIST, NEVER EDIT IT -- OR IT CHANGES THAT OP FOR EVERYONE.** Gloss: the op is the registry's.
    Measured 2026-11-03 (**kant** build, SEQ 516) with `addrOf`: a STARt's `it1[1]` and `Operators["seq"]` read the same body
    (#2) through two minted fields. makeInstruct's copy shares entry bodies (addGroup's `new(group)`), so writing the op's tag
    or method would rebind `seq` in every instruct and in the registry at once. **The cure is the one loopOwnsBody uses**
    (Instruct.rtn, `ownStatement`): make the new entry as addGroup makes one (`new GroupItem(registryEntry)`), `prepend` it
    to the old, bump the list length, `remove()` the old. The body is never written.

61. **A WORD ON AN ACTION'S HEADER IS AN ATTRIBUTE OF THE ACTION, NEVER ITS ARGUMENT. `name word=v code={...}` MAKES `word`
    READABLE IN THE BODY AS `word` AND AS `name.word`, BOTH READING `v`; WHAT THE CALLER PASSED IS ONLY EVER `argument`.**
    Gloss: the header word is the action's own. Measured 2026-11-22 (**kant**, `incant/grammar` action body, SEQ 738, Clay's probe):
    | header | called with | bare `target` | `probeT.target` | `argument` |
    |---|---|---|---|---|
    | `probeT target=7` | 5 | **7** | **7** | -- |
    | `probeU target` (no value, as hexToNumber had it) | 5 | its own tag (no value) | its own tag | **5** |
    So a header word is not a fresh local (bear-trap 39 would read nothing in both rows): the body sees the action's own
    attribute. **The trap is reading it as a parameter list:** `hexToNumber target code={` walked `target`, a field with no
    value, and nothing refused; the first symptom was wherever that empty field was used. **The cure is the spelling `argument`.**
    ⚠ **AND `argument` IS THE CALLER'S OWN FIELD (try-and-buy B, 2026-09-05; designDocs `ArgBindingWrites`), so a write
    through it is a write to the caller: `++argument` stepped the caller's "ef" to "f".** An action that walks its argument
    copies it first (`hxWalk = argument;`), as `hexToNumber` now does. That half is ruled, not a trap; it is here because the
    first half sends a reader to `argument`, and `argument` is the one name whose writes leave the action.
    Population at filing: `hexToNumber` (respelled) and `testPointer lineIn` (`incant/unitTests`, cut by ruling the same day).

30. ⚠⚠ **AMENDED 2026-09-04 (C-155): THE RULE IS ONE DIRECTIVE PER MATCHING STATEMENT POINT,
    NOT ONE PER TARGET FUNCTION.** A second armed directive on the same function with a
    **different anchor** fires at its own point — measured on the culled file, one directives
    retok, markers greped per file: `parseRule` carries two armed directives and **both** inject;
    `parse` carries three and **all three** inject; six of six surviving armed directives inject
    exactly once each. The mechanism supports it: `Statement2TawkNow` walks the whole directive
    list at every statement point, skips already-fired entries via `isDirected`, and `break`s only
    out of that one point. **What survives of the original claim:** two armed entries sharing the
    SAME anchor still contest one point and the first latches.
    ⚠ **AND THE ORIGINAL LIVE EXAMPLE WAS A GHOST — `aCTionDebuG` HAS ZERO MENTIONS IN ANY
    SOURCE**, so the trap and `docs/fixIts.md` F-8 both cited a function that does not exist.
    **The replacement example is real and is the reason the amendment was found: the `getGuard`
    split.** `getGuard` is now a two-line pure read (`GroupItem.twk:493`) with its machinery moved
    to `ensureGuard()`, and **three armed directives were attaching to it and injecting nothing**
    — `tok` reported `getGuard() has directives` while the generated body stayed three lines long.
    Silently dead since the split; cut by C-155 and archived verbatim in `docs/c155Cull.md` (retired 2026-11-11, git 2144dde6).
    **The original text follows, struck only where the amendment says so.**

    **THE DIRECTIVE CONTRACT: `groupDirectives` APPLIES AT MOST ONE DIRECTIVE PER TARGET FUNCTION —
    THE FIRST *ARMED* ENTRY IN FILE ORDER. Every loser injects NOTHING, silently.** ⚠ **This is BY
    DESIGN, not a tok defect** (ratified 2026-08-16) — but it is undocumented everywhere else and
    reads exactly like a broken directive. Sibling of #23: that one is about *passing* the
    directives file, this one about what happens once you have.
    **The three clauses, each measured 2026-08-16:**
    - **First armed wins.** Two `active` entries on `aCTionDefinE` — the first at file line 23
      fired, the second at line 27 did not.
    - **Disarmed entries are SKIPPED ENTIRELY and do not hold a slot.** A `ctive` dummy placed
      *first* did not block an `active` entry below it. (The file's own convention: dropping the
      leading `a` from `active` disarms an entry while parking it for reuse.)
    - **Anchors do NOT create separate slots.** The two `aCTionDefinE` entries above had
      *different* anchors (`"if Attributes"` vs `"if isLiteral"`) and still contested one slot.
    **THE FAILURE MODE IS THE DANGER, not the rule:** the losing directive produces no warning, a
    clean `tok` exit, and an intact extern block. You get a well-formed directive, a successful
    build, and zero output — which reads as *"the code path never ran"* when the truth is *"your
    instrument was never installed."* That is a whole afternoon aimed at the wrong question.
    ⚠ **THE DISCIPLINE, and it is H1 one level down — an instrument must prove it is installed
    before it is trusted: `grep <your-marker> GroupRules.mm` after the retok, BEFORE the build.**
    One command, and it converts a silent no-op into a visible one. It is what caught this.
    **Live example in the tree:** `aCTionDebuG` carries **three** stacked entries. All three are
    disarmed, so the stack is harmless parking today — but arming *two* of them would silently give
    you only the first, and nobody has ever found that out.

31. **`incant/setup` IS READ AT RUNTIME, SO A NEW REGISTRATION GOES LIVE THE MOMENT IT IS SAVED —
    AGAINST WHATEVER BINARY IS INSTALLED. A registration whose extern is not in that binary turns
    green fixtures red and reads as N REGRESSIONS FROM YOUR EDIT.** Measured 2026-08-17, with a
    control. This is the runtime twin of the stale-`.mm` hazard: that one is *a stale build compiles
    and runs*, this one is *a live registration runs against a stale build*.
    **The signature, on stderr, in every fixture's output:**
    ```
    setCompiledMethod: ERROR no method found <name>
    setCompiledMethod: failed for <name>
    setRuleAction: could not set action for immediateAction
    ```
    **What it cost, and why the arithmetic is the trap:** adding `compile immediateAction;` to
    `incant/setup` before the rebuild dropped `pop.sh` from **40 green to 37**. Four rows carried the
    error line; three of them went red on it **alone**. Nothing was broken — the extern simply did
    not exist yet. **The three reds are in fixtures that have nothing to do with the new command**
    (`manyScratch.target`, `displayForm baseline`, `oneTest baseline`), because the error prints into
    the captured output that a diff-based row compares.
    ⚠ **THE DISCRIMINATOR IS A CONTROL, AND IT IS ONE COMMAND: `git checkout HEAD -- incant/setup`,
    re-run the fleet.** If the reds vanish against the *same* binary, the cause is the pending
    rebuild and not your code. That reproduced the seal exactly (40 green) and turned a three-
    regression scare into a one-line diagnosis. Restore the working copy afterwards and **check the
    md5** — the file is somebody's uncommitted work.
    **Generalises past `setup`:** any incant source read at runtime — the grammar, the registries —
    can reference C++ that a not-yet-rebuilt binary lacks. **Order is rebuild, then measure.** A
    fleet number taken between the edit and the build is a number about the gap, not about the code.

32. **A MULTI-STATEMENT INDENTED `if`-ARM FOLLOWED BY AN `else` BREAKS THE PARSE — AND THE ERROR
    NAMES A HEALTHY ACTION, NEVER THE OFFENDER.** Measured 2026-08-21 with two passing controls, so
    it is the COMBINATION and not either half:
    | shape | result |
    |---|---|
    | multi-statement indented arm, **no** `else` | ok |
    | single-statement `if` + `else` | ok |
    | multi-statement indented arm **then** `else` | **BROKEN** |
    ⚠ **THE MISDIRECTION IS THE EXPENSIVE PART.** It fails at **define** time, so the whole `define`
    block dies and the run reports `RunRulE: expected a method not <X>` where **X is the FIRST action
    in the file** — an action that is perfectly fine. Every instinct then says "what is wrong with
    X", and nothing is. Bisect by *removing later actions*, not by staring at the named one.
    **The cure is the flag idiom:** `frOk = 0;` · set it in a single-statement `if` · then two
    separate `if`s on its value. `incant/frontier` uses it at all eight stations and its prose says
    why. Same no-lexer family as bear-traps #4 and #29 — the parser has no idea a block ended.

    ⚠⚠ **AMENDED 2026-09-10 — THIS ROW WAS FILED AS A FACT ABOUT "THE PARSER" AND IT IS A FACT
    ABOUT *TOK*. IN KANT THE TABLE IS INVERTED.** Driven on both roads the same day, which is the
    NAME WHICH LANGUAGE doctrine's third casualty being closed by measurement rather than by
    argument.

    **TOK — the shape is fatal exactly as written above.** One method added to `Commands.rtn`,
    two retoks, the canary read each time:

    | shape | `grep -c '^extern' GroupRules.h` |
    |---|---|
    | unbraced multi-statement arm then `else` | **0 — fatal** |
    | the same method **braced** (H7 control) | **319** (318 + the one new extern) |
    | restored | **318** |

    **KANT — the named shape is FINE and the BRACED one breaks.** Six arms, one run each, same
    file, only the body changing:

    | shape | result |
    |---|---|
    | single-statement `if`, and `if` + `else` | OK |
    | multi-statement indented arm, **no** `else` | OK |
    | **multi-statement indented arm THEN `else`** | **OK** — and the else genuinely fires |
    | **BRACED multi-statement arm then `else`** | **BROKE**, with this row's own misdirection |

    ⚠ **THE ELSE IS NOT SILENTLY DROPPED, and that row is what makes this a finding rather than a
    shrug** — a parse that swallowed the else would print no error and leave a plausible number.
    Both directions were driven: flag true → 2, flag false → **9**, where a 5 would have been the
    initialiser showing through. `incant/fixits/danglingElse` is the pair.
    ⚠ **SO THE DIAGNOSIS SURVIVES AND THE DISCRIMINATOR IS BACKWARDS IN KANT: the brace is not the
    cure, it is the trigger.** The flag idiom remains right on both roads. **What is NOT known is
    what moved** — this row was measured 2026-08-21 with two passing controls, so something between
    then and now changed which shape kant refuses, and nobody has looked. Do not read the inversion
    as "it was always wrong".

33. **AN EXTERN WIRED AS AN INCANT COMMAND MUST RETURN `GroupItem`. RETURNING `int` KILLS THE
    PROCESS ON THE STATEMENT *AFTER* THE CALL.** Measured 2026-08-21. The command machinery takes
    the return value as a `GroupItem*`, so an `int` is read as a pointer and the crash lands on the
    NEXT statement — the callee's own entry trace never fires, which reads exactly like *"the
    command was never registered"* and sends you hunting registration (bear-trap #7/#19 territory)
    for something that dispatched perfectly.
    **Census at that date: of every registered `immediateAction` command in the tree, ZERO return
    `int`.** The convention was total and undocumented. If a verb needs to report a count, PRINT it
    (rule H4 wants the value printed anyway) and return `trueResult` or `null`.
    ⚠ Detector: a command whose first line of tracing never appears, while the statement before it
    completed normally. Look at the RETURN TYPE before you look at the registration.

40. **A `%-` INSIDE A FORMAT STRING TERMINATES A `-% ... %-` PASSTHROUGH EARLY, AND WIPES THE
    ENTIRE EXTERN BLOCK.** Measured 2026-09-01 as a one-token A/B in `GroupActions.rtn`, same
    file, same everything else:
    | the format string | canary `grep -c '^extern' GroupRules.h` |
    |---|---|
    | `"COPYQ tag=%-9s node=%p"` — a LEFT-JUSTIFY width | **0 — fatal** |
    | `"COPYQ tag=%s node=%p"` | **326 — fine** |
    `%-` is the passthrough's CLOSE marker, and there is no lexer, so `printf`'s left-justify
    flag closes the block in the middle of a string literal. Everything after it is parsed as
    tok source, which fails, and the failure **cascades and wipes the extern block** — the
    build then dies three files away in `Bytecode.mm` with `no member named 'opEQ'`, naming
    nothing relevant. Same signature and same misdirection as bear-traps #10, #24 and #29.
    ⚠ **THE FALSE LEAD IS WORTH RECORDING because it cost the first bisect step:** the block
    also contained `||`, and bear-trap #29's family made an `or`-adjacent parse failure the
    obvious suspect. Removing `||` changed **nothing** — canary still 0. One more A/B found the
    real token. Reproduction proves the symptom; only the A/B proved the cause.
    **The rule: no `%-` in any format string inside passthrough.** Use `%s` and pad by hand if
    a column is wanted. The standing canary after every retok is what catches it.

34. **TRUTH-TESTING A RULE-SHAPED VALUE FIRES ITS ACTION. `if x;` IS NOT A READ — IT IS A CALL.**
    Found by Tony 2026-08-22 in `incant/frontier` station 3; reproduced the same day, and it took
    the investigating agent's OWN probe within the hour. `aCTionIF` evaluates its condition by
    calling the condition node's method — `GroupRules.mm:857`, behind the `isMethod(instructType)`
    gate — which is the normal path, because a condition is usually an `ExpressioN` whose `gMethod`
    was `aCTionExpressioN` (since the old builder deleted, SEQ 355, 2026-10-14, ExpressioN's actor is `interpretXPaccum`). But `instructType` and `gMethod` both live in **`groupBody`**, and
    `copyOf` (`Commands.rtn:252`) does `*groupBody = *grup.groupBody`. **So a `copyOf` twin of a
    rule carries that rule's action, and `if twin;` RUNS IT.**
    For `Braced` the action is four lines (`GroupRules.mm:136`): `input->clear()` then
    `setGroup(ExpressioN)`. So the test that asked *"did the copy work?"* **destroyed the copy**,
    and the next station read the corpse.
    ⚠ **THE COST WAS A SEALED QUESTION AIMED AT A GHOST.** The 2026-08-21 seal named station 4 as
    the campaign's edge and asked *"what does install require that a `copyOf` twin lacks?"* The
    answer is **nothing** — station 4 was installing onto a node station 3 had gutted. A whole
    session's front question, generated by a one-line hazard three lines upstream.
    ⚠ **AND IT BIT THE INVESTIGATION, WHICH IS WHY THIS IS A TRAP AND NOT A NOTE.** A probe wrote
    `frOut := activateBody(twin); if frOut;` — and `activateBody` **returns the rule**, so the
    truth-test fired the action and **wiped the `CodE` that had just been attached**. The probe then
    reported, correctly and uselessly, that no `CodE` was there. Knowing the hazard did not prevent
    it; the shape did.
    **THE RULE: never truth-test a rule-shaped value. Assert on an artifact a fired action cannot
    fake** — `groupList` length (a cleared node reads zero), or the presence of a `CodE`/`BlocK`
    reached by subscript. Call for effect and drop the return where the return is the rule
    (`activateBody`, `compile`). `incant/frontier` does this at every station and its prose says why.
    ⚠ **RETIRE THIS ROW WHEN THE gMethod MOVE LANDS** — rule actions relocate to
    `rStuff.actionMethod` and the vacated `gMethod` reverts to the structural default, which kills
    this and the documented statement-scope twin (*"naming a rule FIRES it"*, `GroupRules.mm:864`)
    in one stroke. Until then the restriction is absolute. Retire with a note, do not delete.

48. **LAW 3 AMENDED: A UNARY BINDS *BEFORE* A SUBSCRIPT AND *AFTER* A DOT — AND THE TWO HALVES
    HAVE DIFFERENT MECHANISMS.** Gloss: subscript is inside, dot is between. Amended 2026-09-04 on
    C-163's evidence (`docs/unaryPlacement.md`), which is also the reason the asymmetry looked
    arbitrary for as long as it did.
    **BEFORE A SUBSCRIPT — STRUCTURAL.** `TokenXP UnaryOPS? ANYorNum^ InvokeArg?`
    (`incant/grammar:138`): `InvokeArg` is a **sibling inside the same term**, so `*a[0]` is ONE
    `TokenXP` and the star binds to the name → `(*a)[0]`. This is law 3 as originally stated and it
    is unchanged.
    **AFTER A DOT — RIGHT-TO-LEFT ASSOCIATION.** `nameSet` is `[a-zA-Z0-9]` with **no dot**, so
    `a.b` is not one name. `.` is registered `operateMethod=opDot` (`incant/setup:181`) **and** is a
    member of the `UnaryOPS` bin (`:255`), so `.b` is its own `TokenXP`. `*a.b` is therefore **two
    terms**, and KANT-43 (no precedence, right to left) applies the star **last** → `*(a.b)`.
    ⚠ **SO THE TWO READINGS ARE NOT ONE RULE WITH AN EXCEPTION — THEY ARE TWO MECHANISMS THAT
    HAPPEN TO MEET AT THE SAME OPERATOR.** Anyone reasoning from one to the other will get the
    opposite answer, which is precisely what C-161's pre-flight did before it was measured.
    ⚠ **AND `.` LIVING IN BOTH PLACES IS WHAT MAKES THE BARE ACCESSOR WORK** — a leading `.taG` is
    a `TokenXP` whose unary is `.`, resolved through `lastREF` by `opDot`'s fixup. It is not an
    oddity to be tidied away; it is load-bearing.
    **Retire the second half when Option B lands and composition is measured** — the subscript half
    is structural and stays.
    ⚠⚠ **CORRECTED 2026-10-06 -- THE "AFTER A DOT" HALF ABOVE IS STALE. `*a.b` IS ONE TERM TODAY.** The
    grammar's `InvokeArg` has a `UnaryXP UnaryOPS ANYtoken` alternative, so `.b` is taken INTO `a`'s TokenXP:
    it takes aCTionTokenXP's `dot-COMPOSED` arm with `unary=*`, and handleDot's star rotation builds
    `(*a).b` (measured, docs/expressionRecon.md section 4, p4: `x6 := *ph.pMid` reads MIDVAL). **RULED
    (Tony, 2026-10-06, R1): the 10-05 ruling `*a.b = (*a).b` stands, made uniform -- a prefix unary binds to
    its NAME first, then postfixes (`.`, call, subscript) apply in order. So `*block(code)` is
    `(*block)(code)`** -- which today it is not (the call arm loses the call, expressionRecon.md section 3).
    The two-mechanisms text stays above as the record of what was measured on 2026-09-04.
    ⚠ **DATED 2026-10-14: BOTH HALVES ARE THE OLD ROAD'S RECORD.** aCTionTokenXP's arms and handleDot were deleted
    (the old builder deleted, SEQ 355, 2026-10-14); on the accumulator road a prefix binds its name first, so `*a.b` is `(*a).b` by pass 1, not by a rotation.
    ⚠ **DATED 2026-10-16: STROKE 4 TOOK THE STRUCTURAL HALF'S GRAMMAR TOO.** TokenXP and UnaryXP left the grammar (SEQ 361
    S4b); Token takes ANYorNum and InvokeArg directly, so neither "one TokenXP" nor a `.b` term exists. Both halves are
    now one fact about pass 1 of interpretXPaccum, which reads the flat Token run BY POSITION: an access prefix binds to
    its name, then the postfixes (`.`, call, subscript) apply in order. Neither mechanism above is live; R1 of 2026-10-06 stands.
    ⚠⚠ **R1 NARROWED BY TONY, 2026-12-16 (seal 615): ONLY `*` BINDS ITS NAME FIRST. Every other prefix takes the whole operand, postfixes included: `++x.y` bumps y, `-x.y` is -(x.y), `@x.y` is @ of y.** The new road
    still binds every prefix first before a dot, with no refusal from `++`: cure docketed, `Topics/kant`.

35. **A CHAINED-SUBSCRIPT READ IN PRINT POSITION IS UNRELIABLE — `opDot` UNWRAPS ONCE.** Second
    confirmed instance of the same single-unwrap poisoning (Tony named the first on 2026-08-22
    reading `frTwin.taG` as `Braced` **after** the node had been turned into `ExpressioN`).
    Measured the same day, one run, one node: `cerr Grokking["Braced"].listLengtH` printed
    **`Braced 11`** — two tokens, a name and a wrong number — while `prLive.listLengtH` through a
    **bare local** printed **`3`**, which is correct.
    | spelling | reads |
    |---|---|
    | `cerr Grokking["X"].prop` — chained subscript, print position | **two-token echo, wrong value** |
    | `prLive <- Grokking["X"];` then `cerr prLive.prop` — bare local | correct |
    ⚠ **THE DANGER IS THAT IT ANSWERS**, which is bear-trap #26's whole family: not a crash, not an
    empty, but *a plausible number wearing the shape of a reading*. An 11 is not obviously wrong
    until something else says 3.
    ⚠ **AND A SECOND VOIDING IN THE SAME PROBE, worth as much as the first: `if x;` after `<-` is
    not an existence test.** `prSub <- Grokking["zzzNotARule"]; if prSub;` reads **TRUE** — the
    rebind mints a node, so the miss is unobservable. The direct form `if Grokking["zzzNotARule"];`
    correctly reads **0**. A census built on the `<-` spelling reported *"no rStuff"* for **15 of 15**
    rules including a name that does not exist — uniform, confident, and void. **Every probe carries
    a hit/miss control pair** (`minionWork/probeTwinCopy` rows 0a/0b) for exactly this reason.
    **The rule: probes read through bare locals, and test existence with a direct subscript.**
    ⚠⚠ **AND IT EXTENDS FROM PRINT POSITION INTO CONDITION POSITION, WHERE IT UNDER-FILTERS
    A WALK AT EXIT 0 — measured six ways, 2026-08-28, one run each, same file, same binary.**
    A property read **inside a compound condition** is unreliable, bare or dotted; the same
    property read **bare and positive**, or **captured to a local first**, is correct. The
    subject was `genLadder/countPopulation`'s walk, where 39 is the right answer:
    | shape | population |
    |---|---|
    | `if listLengtH;` — bare, POSITIVE | **39 — correct** |
    | `if !listLengtH;` | **64 — wrong** |
    | `if listLengtH == 0;` | **64 — wrong** |
    | `if cpCur.listLengtH == 0;` — explicit cursor, dotted | **64 — wrong** |
    | `cpLen = listLengtH;` then `if cpLen == 0;` | **39 — correct** |
    | `cpLen = listLengtH;` then `if !cpLen;` | **39 — correct** |
    ⚠ **`!` IS NOT THE CULPRIT, AND THAT IS THE HALF A CAREFUL READER WILL GET WRONG.** `== 0`
    fails identically, and once the value is in a local **both** `!` and `== 0` are fine. The
    broken thing is reading the property *in the condition*; the negation is innocent. Every
    failing arm read as always-truthy, so nothing filtered and the full 64 came through —
    **a walk that returns too many members looks exactly like a walk that is working**, which
    is why this is worse than bear-trap #38's under-walk-to-one: that number was obviously
    wrong, this one is merely too big.
    **The rule: CAPTURE, THEN TEST.** Same family as bear-trap #28's silent `!`-forms and #26's
    plausible-wrong-reading, and the sibling of #38 — silent iterate miscount, opposite
    direction again.
    ⚠⚠ **AND THE REMEDY HAS A SPELLING — SEE BEAR-TRAP #41, WHICH IS THIS ROW'S OTHER HALF.**
    "Capture, then test" written with `=` captures NOTHING and produces a clean, plausible, wrong
    table. It is `:=`. Measured 2026-09-02; the row above is not usable without it.
    ⚠ **PROVENANCE, because it names what the instinct was worth:** Tony flagged that he does not
    trust `!` applied to anything `opDot` returns *"or at all actually"*, having deliberately
    written the positive-with-`else` form in `incant/fixits/countInputInTmp`. The distrust was
    right and pointed at the right line; the *mechanism* was one step over, and it took one run
    to find that out. Clod had written the `!` form and blamed `!` in prose before measuring.

36. **A BACKTRACE NAMES THE LINE THAT DIED, NOT THE LINE THAT READ NULL — AND A CONTROL SPECIFIED
    OFF A BACKTRACE INHERITS THAT OFF-BY-ONE.** Found 2026-08-22 while building the rStuff census's
    own control. The crash frame read `runRuleAction ... GroupRules.mm:12411`, so the control was
    written against **12411**. The `rStuff` read is at **12410**:
    ```
    12410   RuleStuff *ruleStuff = field->rStuff;     <- the null read
    12411   if ( ruleStuff->label )                   <- the line the backtrace names
    ```
    The null arrives on one line and is dereferenced on the next, so the debugger points at the
    **consumer**, never the **producer**. Harmless when reading a crash; **not** harmless when the
    line number becomes a control, a target, or a grep — the control then looks for a site that
    does not exist and reports the whole census void (or worse, silently passes on a wrong row).
    ⚠ **The tell is that the named line has no obvious null source in it.** When a backtrace line
    dereferences something it did not fetch, walk BACKWARD to the fetch before writing the number
    down anywhere. Same family as bear-trap #19's corollary — the cause sits outside the space the
    evidence points at — one line up instead of one file over.

37. **A COMMISSIONED ARTIFACT'S `return` UNWINDS THE BLOCK THAT FIRED IT — SO ANY BLOCK THAT
    TOUCHES AN ARMED RULE CAN LOSE ITS TAIL, SILENTLY.** Measured 2026-08-22 with two controls.
    A generated body ends `return runRuleAction(this);`. Under the two-doors ruling door two mints
    **no frame**, so that return unwinds whatever frame it stands in — which is the *caller's*
    block, not the artifact's. Observed the first time a live body carried a return.
    | generated body | the firing block |
    |---|---|
    | with `return runRuleAction(this);` | prints up to the fire, then **NOTHING** — no later statement, no verdict, no flag set |
    | without it | runs to completion |
    ⚠ **THE SYMPTOM IS AN ABSENCE, WHICH IS WHY IT COSTS.** The block does not crash and does not
    report; it simply stops, and the statements that vanish are usually the ones that would have
    said something was wrong. `incant/frontier` station 6 printed its values and then **no verdict
    at all** — an H4 hole opened by the defect, not by the fixture. Two authors were bitten the same
    day: the station, and then `minionWork/probeBind`, whose first version did commissioning and
    reporting in one action and ended silently at the commissioning line.
    **INTERIM DISCIPLINE, and it is a seat change rather than a fix: put verdicts and assertions ONE
    STATEMENT LATER, in a block the artifact cannot unwind.** `frVerdict6` is the pattern — station 6
    captures its values, a sibling action evaluates them. The assertion is unchanged; only its seat
    moves.
    ⚠ **RETIREMENT CLAUSE, keyed to containment landing:** ruled 2026-08-22 (Amendment 4, Mark 1) —
    the machinery that fires a commissioned body **consumes the body's return as a value, never as
    control flow**; *"leave the artifact"* terminates at the firing boundary. When that lands in
    `runRuleAction` and its firing callers, retire this row **with a note**, and the relocated
    verdicts may come home.

38. **DECLARING AN ITERATE CURSOR IN THE `define` BLOCK LIMITS THE WALK TO EXACTLY ONE MEMBER —
    SILENTLY, AT EXIT 0.** Found 2026-08-24 while writing a census that reported **1** where the
    answer was **60**, and the wrong number looked entirely healthy: no error, no diagnostic, a
    sentinel reached, a clean exit. Measured as a one-run A/B in `minionWork/probeCursorDeclared` —
    same process, same registry, two arms differing by one declaration line:
    | arm | cursor | members visited |
    |---|---|---|
    | A | `pdDeclared;` named in the `define` block | **1** |
    | B | `pdFresh` introduced by `iterate` itself | **60** |
    ⚠ **THE DANGER IS THAT IT PUNISHES GOOD HABITS.** Declaring your locals up top is what every
    other field in an incant fixture does, and `incant/f31`'s `fbWalk` — the walk this idiom is
    copied from — happens to get it right only because `fbCur` and `fbTerm` are **never declared**,
    which its source says nothing about. So the natural, tidy spelling is the broken one, and the
    working example gives no hint why it works.
    **The rule: never declare an iterate cursor. Let `iterate` introduce it.** And per rule H11, a
    census over a known population states the expected magnitude before it runs — this one was
    caught because 1 was obviously not 42-ish, and a walk that returned 55 instead of 60 would not
    have been.
    Same family as bear-trap 28's fourth row (`eq` against a tag inside an `iterate` body matches
    EVERY member, taking 43 installs to 0) — **silent iterate-walk miscount, opposite direction**:
    that one over-matches to nothing, this one under-walks to one. Both produce a plausible number
    and neither names a line.
    ⚠ **AND ITS TWIN IS #39** — same family, one construct over: there the tidy spelling is wrong
    in BOTH directions, and the rule that covers this row too is **declare it if and only if more
    than one action touches it.** An iterate cursor is touched by one, so it stays undeclared.

39. **A NAME SHARED BY TWO ACTIONS MUST BE DECLARED; A NAME USED INSIDE ONE MUST NOT BE. THE
    TIDY SPELLING IS WRONG IN BOTH DIRECTIONS, AND BOTH FAIL SILENTLY WITH A PLAUSIBLE NUMBER.**
    Bear-trap #38's twin one construct over, and it cost a fixit citizen (`bisectQmover`) before
    anybody read it as a rule. **An UNDECLARED name in an action body becomes an action LOCAL** —
    `aCTionNamE` mints it with `isLocal` set (`ruleActions.rtn:864`) — **and
    `parseRule`/`processAction` CLEAR locals on entry.** So the same spelling means two different
    things depending on where it is written down, and neither meaning announces itself.
    **MEASURED IN BOTH DIRECTIONS, one day, two files, each with its own control:**
    | you want | spelling | what the WRONG spelling does |
    |---|---|---|
    | **two actions to share a counter** | **DECLARE it** in the `define` block | undeclared, each action gets its OWN node: the bumper increments its copy, the reader never sees it move — `incant/bisectQ`, commit `d3e8eef` |
    | **one action, reset per invocation** | **leave it UNDECLARED** | declared, the field PERSISTS across calls — `notFirstTimeThru` emitted a leading conjunct on rule 2, `a33332a` |
    **THE RULE OF THUMB THAT COVERS BOTH: DECLARE IT IF AND ONLY IF MORE THAN ONE ACTION TOUCHES
    IT.** Both halves are certified by `incant/actionLocalT` (fleet, rows D and U), whose row U
    is paired with a non-zero sibling because a zero-expecting row cannot stand alone.
    ⚠ **THE DOWNSTREAM SYMPTOM NAMES THE WRONG THING, which is what made it expensive.** A shared
    counter that never moves produces `ERROR Operator + failed on <name> and Token` — and the word
    **`Token` in that message is bear-trap #26's tag coming back**, because the un-shared node has
    no data and `.text` returns its own tag. The error names an operator; the defect is a
    declaration two lines away.
    ⚠ **AND IT IS A CLAUDE-HANDS TRAP FIRST.** It entered the tree in a mechanical patch that
    edited twelve copies of one emitter and gave the counter declaration to eleven of them
    (`e8e8619`). The failure is not "somebody forgot" — it is that **the wrong spelling is the one
    a careful editor writes**, so a patch applied by hand across N copies will keep producing it.
    A sweep that adds a cross-action counter must diff its OWN insertions against each other, not
    just against the intended result.

41. **"CAPTURE, THEN TEST" IS ADVICE ABOUT AN OPERATOR, NOT AN ORDERING — `=` CAPTURES NOTHING,
    `:=` CAPTURES. THE NATURAL SPELLING OF BEAR-TRAP #35's OWN REMEDY FAILS SILENTLY.** Gloss:
    the remedy has an operator. Measured 2026-09-02 in `incant/atypeT`, one run, same 65 members,
    the two arms differing by one character:
    | the capture | `atLocal == 0` | `atLocal != 0` |
    |---|---|---|
    | `atLocal  = atCur.actionTypE;` | **0** | **65** — agrees with nothing, measures nothing |
    | `atLocal := atCur.actionTypE;` | **1** | **64** — the distribution a grammar registry should have |
    Bear-trap #35 ends *"the rule: CAPTURE, THEN TEST"* and every reader will write that with `=`,
    because `=` is what capture looks like. It is the wrong operator: `=` is opAssign/setContent
    (bear-trap #1) and does not bring a property's value across, so the local ends up data-less and
    every later comparison reads bear-trap #26's tag echo instead of a number.
    ⚠ **THE DANGER IS THAT THE WRONG SPELLING STILL PRODUCES A CLEAN, PLAUSIBLE TABLE** — 0 and 65
    are a perfectly respectable-looking pair, and nothing says the capture never happened. Same
    family as `pointerT`'s L2/L3 pair, where rebind-then-star follows and assign-then-star refuses;
    this is that pair one property over, and L3 exists for exactly this reason.
    ⚠ **AND PRINT CANNOT ADJUDICATE IT.** `cerr ... atLocal` prints the string `actionTypE` under
    BOTH spellings — #26's tag echo — so a reader who reaches for the obvious oracle sees the same
    output either way and learns nothing. The discrimination has to come from COUNTS with an
    anti-vacuity sibling, which is what `incant/atypeT` is built out of.

42. **AN INSERTED BLOCK RE-POINTS EVERY BARE FIELD BELOW IT — tok's BARE-FIELD RESOLUTION IS
    LAST-MENTIONED-WINS, AND IT REACHES PAST THE BLOCK YOU ADDED.** Gloss: inserted block hijacks
    the tail. Long known for LOOPS (project memory: *"declaring a local before a loop hijacks
    it"*); this is the same mechanism aimed at the far commoner act of **adding a hunk in the
    middle of an existing function**, and it silently rewrites code you did not touch.
    Measured 2026-09-02 in `aCTionDefinE`. A block was inserted before the function's tail; its
    last declaration was `embed`. The tail below it was unchanged source and had been resolving
    against `NewGroup` under a `use NewGroup` fifty lines up:
    ```
    before          after the insertion, same source lines
    NewGroup->...isInitialized = 1;      embed->...isInitialized = 1;
    if ( NewGroup->...registry           if ( embed->...registry
         && !NewGroup->parent )               && !embed->parent )
    ```
    Four statements re-aimed at a pointer that is **null on every definition the new block did not
    touch** — so the crash is at the FIRST such definition, in a function that had worked for years,
    on lines nobody edited. ⚠ **The generated `.mm` is the only place this is visible**; the `.twk`
    reads correctly, because in the `.twk` those names are still bare.
    **The cure is one line: re-mention the intended subject after the block — `use NewGroup`.**
    ⚠ **THE DISCIPLINE, and it is bear-trap #30's H1-shaped one applied to source rather than to
    directives: AFTER INSERTING A BLOCK INTO AN EXISTING FUNCTION, READ THE GENERATED TAIL.** Not
    the block you wrote — the code BELOW it. One `sed -n` on the `.mm`, and it converts a null
    deref three frames away into a visible diff. The extern canary will not catch this: the file
    parses, tok exits clean, and the canary read **326, unchanged**, the whole time.

43. **A PROBE MUST BE A MINIMAL *DELTA* FROM THE FIXTURE IT INVESTIGATES, NEVER A REWRITE OF IT —
    A RETYPED FIXTURE ANSWERS A THIRD VALUE BELONGING TO NEITHER BUILD.** Gloss: retyped probe,
    third answer. Measured 2026-09-02 investigating `anyOrNumT`'s moved `ANSWER` row.
    The two builds under test answered `1` and `ANYorNum`. A probe written by retyping the
    fixture's shape by hand answered **`maybe`** — a value neither build produces — because the
    retype silently dropped the `compile(argument)` call and the `@CodE` dump. Copying the file and
    patching two lines into it reproduced `1` and `ANYorNum` exactly.
    ⚠ **THE DANGER IS THAT `maybe` LOOKED LIKE A FINDING.** It is a real token from the fixture's
    own input string, so it reads as *"the parse returned the first token"* — a plausible,
    reportable, entirely fictional result about a program nobody was running. Same family as
    bear-trap #26: not a crash, a **plausible wrong answer wearing the shape of data**.
    **The rule: `cp` the fixture, then patch it, and diff your probe against its parent before
    reading anything out of it.** One `diff` and the dropped lines are visible. A probe that
    reproduces the *subject* is worth nothing if it does not reproduce the *fixture*.

44. **INSIDE A GENERATED PARSE BODY, RUN-TIME `taG` READS `BlocK` — NOT THE RULE'S NAME. BAKE
    IDENTITY IN AT GENERATION TIME.** Gloss: the body does not know its own name. Measured
    2026-09-02. A marker emitted as `cerr "BODY RAN " taG:;` into four different rules' generated
    bodies printed `BODY RAN BlocK` from whichever one fired — so the instrument proved that **a**
    body ran and could not say **which**, which was the entire question.
    The fix is one character of scope: emit the name as a **literal**, resolved in the generator
    where `taG` *is* the rule —
    ```
    print $"cerr \"BODY RAN " taG "\":;":;      ->   cerr "BODY RAN ANYorNum":;
    ```
    ⚠ **AND THE HALF THAT MATTERS MORE THAN THE SPELLING: THE INSTRUMENT MUST ASSERT ITS OWN
    INSTALLATION BEFORE AN ABSENCE IS READ AS EVIDENCE.** The emitted marker is printed into every
    generated body and all four were shown, named per rule, *before* any conclusion was drawn from
    one of them not firing. **An absent marker means nothing until you have seen that marker be
    present** — which is rule H4's logic and bear-trap #30's install-check, applied to code you
    emit rather than to code you inject.

47. **A DRIFT ROW'S POPULATION IS EVERY FILE CARRYING THE OLD SPELLING AS TEXT, WHATEVER THE
    EXTENSION. REMOVE NOISE BY READING THE HITS, NEVER BY EXCLUDING A TYPE.** Gloss: the blast
    radius is not the language. Measured 2026-09-04 (C-162), and it is the respell-sweep twin of
    bear-trap #19's corollary: the cause sat in a file the search space had been told to ignore.
    **The live example:** `genLadder/mkProbeOne.py` builds each `countPop` probe by **verbatim text
    replacement** against `incant/f31`'s source, and its match block contains the literal line
    `compile(fbC);`. A cursor respell to `compile(*fbC)` made that `.replace()` match **nothing** —
    and Python's `.replace()` returns the original **silently**, so the generated probe simply lost
    its `TARGETDONE` line. `countPop` went **40/40 clean to 0/40 crashed/truncated, every rule, at
    exit 0 with its sentinel printing.** No error, anywhere, pointing at anything.
    ⚠ **THE EXCLUSION THAT HID IT WAS A DELIBERATE, SENSIBLE ONE.** The census dropped `.py` to
    remove noise — one file with embedded incant that was inflating the count — and that is exactly
    the file the coupling lived in. **A type filter is a claim that no file of that type can carry
    the spelling, and a text-matching generator falsifies it.** So: census over everything, then
    **read the hits and drop them by name**, which leaves a record of what was dropped and why.
    **The two shapes to expect:** a generator that pattern-matches source text (`.py`, `.sh`), and a
    harness that greps for a literal line. Both fail silently and neither speaks incant.
    ⚠ **AND THE CURE AT THE SITE IS A COMMENT, NOT VIGILANCE:** `mkProbeOne.py` now says it is
    coupled to `f31`'s spelling and how it fails, so the next respeller greps it before sweeping.

46. **A UNARY OP CARRIES NO `jitEmitter` SLOT — ITS JIT GATE LIVES IN THE FUNCTION BODY, AND
    INSTALLING A SLOT INVERTS THE FIX YOU ARE TRYING TO LAND.** Gloss: unary gates live in the
    body. Measured 2026-09-04 closing F-53, where the ruling said *"installed in `opMinusMinus`'s
    jitEmitter slot"* and the slot was the one place it must not go.
    **The slot path REFUSES a unary, by design and loudly:** `GroupActions.rtn:1656` tests
    `flags.isUnary` on any node carrying a `gJitEmitter`, bumps `gJitSlotUnaryRefused`, prints
    `JIT SLOT REFUSED … running INTERPRETED`, and falls through to the interpreter. The comment
    says why — the seed gate spans `isOperator` **and** `isUnary`, so a unary with a slot would go
    live down a path nothing has certified, and *"convention is not a gate."*
    **So registering `jitEmitter=` on a unary does not enable the JIT for it; it guarantees the
    interpreter** — which, for a defect whose whole symptom is *"runs interpreted at emit time"*,
    is the original bug wearing the fix's clothes.
    **THE PAIR IS THE REFERENCE, and it is why this row exists rather than a note:** `++` and `--`
    are registered `unary ruleMethod=opPlusPlus` / `=opMinusMinus` in `incant/setup:184,189` with
    **no `jitEmitter=`**, and both gate inside the function, within the `isIterator` arm, above the
    arm's `return` (`Instruct.rtn:1015` and the F-53 mirror). Copy that shape for the next unary
    emitter; do not reach for the slot.
    ⚠ **Two corollaries that bit the same day.** `gJitSlotCount` **cannot move** for a unary, so a
    certificate asking for `+1` on the JM rows is unsatisfiable — `gJitSlotUnaryRefused` is the
    counter that would move, in the wrong direction. And **no `groups.ext` mirror line is needed**
    for an emitter called from within the same include chain: `jitEmitIterStep` has none and never
    did, and the build proves it. Adding one to an out-of-repo file to satisfy a habit is worse
    than adding nothing.
    **Retire this row when the unary specimen lands and the refusal arm is removed** —
    `docs/jitSlotMigration.md`'s parked section owns that, and the guard, counter and rung row
    retire together.

52. **A TWO-POSTFIX CHAIN SILENTLY DROPS TO ONE. `A["B"].C` RUNS THE SUBSCRIPT AND NEVER THE
    DOT, AND READS AS WORKING BECAUSE THE FIRST POSTFIX'S VALUE IS WHAT COMES BACK.** Gloss:
    the second postfix evaporates. Measured 2026-09-10 by counting `opDot` entries at the seat
    (`measureDotOperands`), which is the only thing in the tree that can see it:

    | spelling | opDot calls |
    |---|---|
    | `DesignDocs.TokFiles` | **1** |
    | `DesignDocs["TokFiles"]` | 0 — correct, a subscript is `=[` and not a dot |
    | `DesignDocs["TokFiles"].Commands` | **0** |
    | `DesignDocs.TokFiles.Commands` | **0** |

    **A single dot fires; ANY two-postfix chain fires none at all** — not left-fold, not
    right-fold, no fold. ⚠ **THE DANGER IS THAT IT ANSWERS**, which is #26's whole family: the
    expression yields the FIRST postfix's result, so `A["B"].C` hands back `A["B"]` and a reader
    checking that the row is populated sees a real node with a real tag. Nothing is null, nothing
    refuses, nothing is logged.
    **The cause is one grammar line:** `TokenXP  UnaryOPS? ANYorNum^ InvokeArg?` — **one**
    optional postfix — so `A.B.C` cannot be one TokenXP with two of them.
    ⚠ **AND THE OBVIOUS ONE-LINE FIX MAKES IT WORSE, measured rather than assumed:** changing
    that `?` to `*` takes the **single** dot from 1 call to **0**, because `InvokeArg` then
    arrives as a repetition CONTAINER and `aCTionTokenXP`'s arms do not unpack it. **The grammar
    and the dispatch are one change, not two**, and the container arriving is the loop's first
    design fact rather than an obstacle to it.
    ⚠⚠ **AND IT IS SHARPER THAN "THE DOT DOES NOT FIRE": THE SECOND POSTFIX IS NOT PARSED AS A
    TERM AT ALL.** Measured the same day from the arm side (`measureTokenArm`), one arm printed
    per postfix:

    | spelling | arms that fire |
    |---|---|
    | `DesignDocs["TokFiles"].Commands` | **one** — `subscript`, primary `DesignDocs` |
    | `DesignDocs.TokFiles.Commands` | **one** — `dot-COMPOSED`, primary `DesignDocs` |
    | `DesignDocs.TokFiles` | **one** — `dot-COMPOSED`, primary `DesignDocs` |

    ⚠⚠ **THE ARM TABLE ABOVE IS RIGHT AND ITS VALUE SENTENCE WAS WRONG — CORRECTED 2026-09-16.**
    It read *"`A.B.C` and `A.B` produce IDENTICAL parses; the trailing `.C` yields no term and is
    dropped at parse time"*. The arm and call counts reproduce exactly, on today's binary. **The
    trailing `.C` is NOT dropped.** It parses as a whole second `TokenXP` — `UnaryOPS='.'`,
    `ANYorNum=C`, no `InvokeArg` — which falls past every instrumented arm into `handleUnary`,
    becomes a `uxp`, and JUXTAPOSES against the term on its left. `a.b.c` read back **`xl1`**,
    `interpretXP`'s juxtaposition accumulator, a list of length 2. So the expression does not
    "hand back the first postfix's result" either.
    ⚠ **AND THE ENTRY'S OWN DETECTOR IS WHY THE ERROR SURVIVED**: *count arms, never results* is
    correct advice and it made the value claim unfalsifiable by the only instrument anyone ran.
    **A detector that is right about its own question can still let a second claim rot beside it.**
    **FIXED 2026-09-16** by the chain fold in `interpretXP` — `ruleActions.interpretXP.dotFold`,
    fixture `incant/pop/dotChainT` rows DC-2 and DC-4.
    ⚠ **DATED 2026-10-14:** `interpretXP` and its fold were deleted (the old builder deleted, SEQ 355, 2026-10-14); DC-2 / DC-4 now certify the
    accumulator road. The grammar's singular slots stand until stroke 4 (TokenXP / UnaryXP out of the grammar).
    ⚠ **DATED 2026-10-16: THE GRAMMAR LINE THIS TRAP NAMES IS GONE.** `TokenXP  UnaryOPS? ANYorNum^ InvokeArg?` left the
    grammar in stroke 4 (SEQ 361 S4b) with UnaryXP; `ExpressioN Token+` now hands pass 1 a flat run, so there is no
    singular postfix slot and no singular prefix slot left to drop a second one. The postfix face is pinned cured by value
    (dotChainT DC-2, DC-4). **The prefix face is NOT shown cured:** `incant/pop/unaryClassT` UC-5 (`!*ucH.listLengtH`) still
    prints nothing on today's binary -- but so do UC-3 (`!ucH.listLengtH`) and UC-4 (`-ucH.listLengtH`), one prefix each,
    so that silence is not evidence about two prefixes. Measured 2026-10-16, cause not chased.
    ⚠ **THE USEFUL COROLLARY, and it answers the question people will ask: the trailing `.C` is
    NOT a leading-dot spelling riding `lastREF`.** No `dot-LEADING` arm fires for it. So retiring
    the leading form does not owe `X[…].Y` a respell — that shape is a **dropped term**, and it is
    fixed by the fold, not by the accessor road.
    ⚠⚠ **AND THE TRAP IS SYMMETRIC: `UnaryOPS?` DROPS A SECOND PREFIX THE WAY `InvokeArg?`
    DROPS A SECOND POSTFIX.** Both slots on `TokenXP  UnaryOPS? ANYorNum^ InvokeArg?` are
    singular, so the failure has two faces and only one of them has been named until now.
    The prefix face is `!*ucH.listLengtH` — two unaries over one primary — which in
    `incant/unaryClassT` **prints nothing at all**, the statement producing no output rather
    than a wrong value. **So a fix for one face is owed the other**, and a fold that unpacks
    only the postfix container leaves half the trap standing.
    **Detector:** count `opDot` entries or arm entries, never results. A results-based check
    cannot see this at all, which is why it survived until a seat callout existed to count calls.

53. **`//` IN A `define` FILE COMMENTS THE LINE, NOT THE VALUE — SO A MULTI-LINE `(…#)` BODY
    SURVIVES ITS OWN COMMENT MARKER AND IS PARSED AS STATEMENTS.** Gloss: the comment ends, the
    value does not. Measured 2026-09-16 in `incant/designDocs`, bisected by hunk then by one grep.
    A `//` reaches end of LINE. A `(…#)` value reaches its `#)`. Comment out the opening line of a
    multi-line entry —
    ```
        //tokenSkip=(A MEMBER WITH isRule 0 IS A TOKEN -- Tony's ruling,
            2026-09-15, off the parent chains: the sixty refusals this replaces
            ... #);
    ```
    — and only the FIRST line is commented. **Every remaining body line is then ordinary source**,
    and prose parsed as statements kills the enclosing `define`.
    ⚠ **THE FAILURE NAMES THE FILE'S FIRST ENTRY, NEVER THE OFFENDER.** `include(designDocs)` died
    with `RunRulE: expected a method not DisplayDesignHTML` — the file's first and healthiest entry
    — which is **bear-trap #32's misdirection arriving through a different door**, and the same
    bisect rule applies: bisect by REMOVING LATER ENTRIES, never by staring at the named one.
    **SYMPTOM TO RECOGNISE:** `include()` of a `define` file dies at its first entry; `ddPop` and
    `inArmsT` go red together; and **it is working-tree-only**, so the file at HEAD is fine and the
    instruments say so — two independent instruments, one uncommitted change.
    **THE CURE IS TO COMMENT THE VALUE OR DELETE THE ENTRY, NEVER THE LINE.** There is no spelling
    of `//` that parks a multi-line value, because the two delimiters do not nest.
    ⚠ **AND THE DETECTOR IS ONE COMMAND, because the population is normally zero:**
    `grep -c '^\s*//' <the define file>` — `incant/designDocs` read **5**, and all five were the
    new entries. A `define` file with any `//` in it at all is worth a look.
    ⚠ **HOW IT GETS WRITTEN, which is the part worth guarding against:** the five were pasted from
    the `.rtn` where they had lived as `// slug` inline comments, under the comment convention that
    moves the argument out of the method and into DesignDocs. **The `//` is correct at the source
    end and fatal at the destination end**, so the move is exactly where this is produced — and it
    will be produced again, because the convention makes that move routine. Same family as the
    three-languages note: confirm which language the line has landed in, not which one it came from.

54. **IN TOK, A GOVERNED STATEMENT THAT STARTS WITH `*` IS SWALLOWED INTO THE CONDITION AS
    MULTIPLICATION. IT MUST BE BRACED.** Gloss: the deref got multiplied. Tony's rule, stated
    2026-09-17; measured the same day on the way into it.
    ```
    if bailing  *atRuleMark = 0;      ->   if ( bailing * ruler->atRuleMark = 0 )
    if bailing { *atRuleMark = 0; }   ->   if ( bailing ) { *ruler->atRuleMark = 0; }
    ```
    There is no lexer, so tok reads `bailing *atRuleMark` as one expression and the `*` binds as
    a binary operator. **The unbraced form is not a style choice; it is a different program.**
    ⚠ **IT FAILS AT THE C++ COMPILE, NOT AT TOK** — `invalid operands to binary expression
    ('int' and 'char *')` — so the canary does not move, `tok` exits clean, and the error names a
    line in the generated `.mm` that looks nothing like what you wrote. Same misdirection family
    as bear-traps #10, #24, #29 and #40, but **quieter than all of them**: those wipe the extern
    block to zero, which is a standing detector. This one leaves the canary untouched.
    ⚠ **AND THE BRACES CANNOT BE DROPPED LATER AS TIDYING.** A reader who sees a one-statement
    arm wrapped in braces will be tempted to unwrap it; the braces are load-bearing and the site
    says so in a comment (`Commands.stop.bracedForTheStar`).
    **What is measured is `*`.** Any leading token that can also read as a binary operator is the
    obvious family, and is NOT claimed here — bear-trap #18's split: reproduction proves the
    symptom, never the cause, and only the star was run.

51. **SAME NAME, TWO PROVENANCES: A KANT BODY SPELLING `false` GETS A *COPY*; THE `AND` CHAIN
    HANDS BACK THE REGISTRY NODE *ITSELF*. AN IDENTITY TEST AGAINST `falseResult` THEREFORE WORKS
    FROM ONE ROAD AND NEVER FROM THE OTHER, SILENTLY.** Gloss: one name, two provenances. Measured
    2026-09-09, both halves in one day, on the same node:
    | the road | what arrives | `result == falseResult` |
    |---|---|---|
    | a kant body writing `return false;` | a **copy** — right tag, different node, value carried faithfully | **never true** |
    | the `AND` chain's own value | **`falseResult` itself**, by pointer | **always true** |
    Both are tagged `false`, both read isCOUNT with count 0, and **both answer `truthOf` 0** — so
    every value-based test agrees and only an identity test disagrees.
    ⚠ **THE DANGER IS THE USUAL ONE IN THIS FAMILY: THE WRONG TEST STILL ANSWERS.** An identity
    check written against the chain's value passes, ships, and then reads false forever the day
    someone routes the same question through a spelled sentinel — or the reverse. Nothing crashes
    and nothing names a line.
    **The rule: compare sentinels BY VALUE (`truthOf`, or the count), never by pointer, unless you
    can name which road minted the node you are holding.** Same family as bear-trap #26 — a
    plausible answer wearing the shape of a real reading — and the sibling of rule H13, which is
    this question asked about holders instead of about sentinels.
    Provenance: ruling (c')'s H20 gate, `incant/trigDO`'s dead region carries the table.

50. **`+%` ON A LOCAL PUBLISHES THAT LOCAL'S BODY INTO THE PERSISTENT TREE, AND THE FRAME
    RESTORE THEN WRITES A SAVED BODY BACK INTO A LIVE CHILD. ATTACH THROUGH THE HOLDER TO THE
    MINT, NEVER THE LOCAL ITSELF.** Gloss: the scratch node got published. Ruled by Clay
    2026-09-06 out of `IncantForms/WorkingOn/parser`, and it is the *other* half of that day's
    frame work rather than a restatement of it.
    An action local is **per-activation scratch**: `saveLocalFields` blanks it at entry and
    `restoreLocalFields` writes the saved body back at exit. `argument +% codeCopy` hands that
    same node to a rule, so the node is simultaneously scratch and a permanent tree child — and
    at every return the tree child is overwritten with a body from another era, **flags
    included**, which silently reverts a `noPrint` the body had set.
    | spelling | what gets attached | refusals in parser |
    |---|---|---|
    | `codeCopy <- copyOf(CodE); argument +% codeCopy;` | **the local** | **2,112,543** |
    | `codeCopy := copyOf(CodE); argument +% *codeCopy;` | **the mint** | **0** |
    `:=` makes `codeCopy` a **holder whose body is only a pointer**, so restore clobbering it is
    harmless; one mint, the local points at it, later reads spell `*codeCopy`.
    ⚠ **AND THE TAG STAYS `CodE`.** The tempting repair is to re-tag the artifact so the walker
    will not see it — that is a node lying about what it is so a reader will skip it, which is
    absence-as-channel pointing the other way. `<-` gave it the tag `codeCopy` **by accident**,
    and the walker's `if noPrinT; continue;` was `noPrint` doing double duty as *"I am an
    artifact"*. The structural fact is `isRulE` and the parked spelling is
    `incant/fixits/artifactSkipByFlag`.

45. **AN UNRESOLVED BARE NAME IN A tok CONDITION BECOMES A STRING LITERAL — ALWAYS TRUE — AND THE
    EXTERN CANARY STAYS GREEN.** Gloss: the name becomes a quote. Measured 2026-09-02. Bear-trap
    #24's family with a **quieter** failure: that one wipes the extern block and dies three files
    away; this one **compiles, links, runs, and silently takes every branch.**
    Writing the incant spelling `datA` in a `.rtn` condition generated
    ```
    if ( "datA" )        <- a STRING LITERAL, and every string literal is true
    ```
    so a refusal meant for one malformed definition fired on **18 of them**, including the fixture
    written to be its silent control. `item.data` — the tok spelling — generates
    `if ( item->groupBody->flags.data )` and fires once.
    ⚠ **THE CANARY READ 326 THROUGHOUT**, which is the whole reason this needs its own row: the
    standing detector for #10/#24/#29/#40 is `grep -c '^extern' GroupRules.h` going to 0, and it
    **cannot see this one**. Nothing in the build says anything at all.
    **The tell is in the OUTPUT, not the build: a guard that fires on everything.** When a new
    refusal names more subjects than you believed existed, read the generated condition before you
    doubt the subjects — one `grep -B2` on the `.mm`, and the quotes are visible.
    Same root as the three-languages note in project memory: **confirm which language the line is
    before trusting a bare name in it.**

49. **A FLIP IS NOT MEASURED UNTIL THE BINARY IS REBUILT AT SOURCE TRUTH. A SOURCE GREP READS THE
    HALF THAT IS TELLING THE TRUTH.** Gloss: the source was right, the binary was the other
    program. Measured 2026-09-05, two-sided, at the cost of a morning's wrong premise.
    `jitContext.h` read `static int gNoUnwrap = 0` and `~/bin/incant` had been built at **1** —
    the switch was flipped, a test was run, the SOURCE was flipped back, and **no rebuild
    followed**. The fleet read **141 green against a sealed 197**, which reads as a catastrophic
    overnight regression and is nothing of the kind.
    ⚠ **THE STANDING CHECK COULD NOT SEE IT, AND THAT IS THE POINT.** The wakeup of that day (now `docs/wakeupVintage-to-2026-11-07.md`) prescribed
    `grep -n 'static int gNoUnwrap' jitContext.h` before believing a red — and that grep reads
    **the source**, which was correct. The binary was also correct about itself. **Only the PAIR
    was wrong, and nothing in the tree compared them.** Same family as the stale-DerivedData hang
    that produced rule H1: a stale binary does not fail as a diff.
    **The two-sided measurement is what settles it, and one side alone would not have:** rebuilding
    at source truth returned the fleet to exactly 197 **and** changed the `tester` trace; rebuilding
    at 1 reproduced the morning trace **byte-identically**. A trace that matched could have been
    flip-invariant; a trace that matched *and* moved when the flag moved could not.
    ⚠ **THE FIX IS STRUCTURAL, NOT A REMINDER** — `genLadder/pop.sh` now compares the newest
    `*.rtn`/`*.twk`/`*.h` mtime against the binary and prints **`⚠ STALE … REBUILD BEFORE BELIEVING
    ANY ROW BELOW`**, plus the source's `gNoUnwrap` value with a line saying the staleness check is
    what licenses trusting it. H7 control run: touching a source makes it fire by name.
    ⚠⚠ **DATED 2026-10-06: `gNoUnwrap` NO LONGER EXISTS.** It was REMOVED on 2026-09-05 (`e1278b5`, *"The trunk is the
    flip; the switch is gone"*) -- the same day this entry was written -- so `jitContext.h` has no such static and
    pop.sh no longer prints its value; the STALE mtime check is what stands. The entry above is the record of that
    morning, not a live switch. Found by the cleanup census (docs/cleanupCensus.md).
    **The general rule, and it outlives `gNoUnwrap`: when a switch lives in SOURCE and its effect
    lives in a BUILD, reading the switch is not reading the system.** Rebuild, then measure — the
    order in bear-trap #31's closing line, aimed one layer down.

55. **TWO `:=`-CAPTURED VALUES COMPARED UNSTARRED READ UNEQUAL EVEN WHEN THEY ARE EQUAL.
    `vc == vl` IS NOT A VALUE COMPARE. STAR BOTH, OR COMPARE PRINTED VALUES IN SHELL.** Gloss:
    captures compare as holders. Measured 2026-09-23 (conversation step 2, step 0) in **kant**,
    one run, two captures read off one field with `vc := *v["length"]; vl := *v["consumed"];`:
    | spelling | 11 against 11 | 11 against 6 |
    |---|---|---|
    | `if vc == vl;` | **0 -- wrong** | 0 |
    | `if *vc == *vl;` | **1** | **0** |
    ⚠ **THE DANGER IS THE USUAL ONE: THE WRONG SPELLING STILL ANSWERS**, and a zero is exactly what
    an "unequal" row wants, so a row asserting inequality passes on it forever. **Pair it with the
    equal case** (H4's non-zero sibling) or it certifies nothing.
    **Two cures:** star both sides, or print both numbers unconditionally and let the harness compare
    them. `convDriveT` does the second -- `pop.sh` compares CD-1's and CD-3's consumed and length in
    shell -- because a shell compare cannot mis-spell a capture. Sibling of bear-trap #41 (the
    capture itself needs `:=`) and #35 (read into a local, never in a condition).


56. **A MEMBER BLOCK UNDER A `define` ENTRY HAS TWO HAZARDS, AND THE SECOND ONE IS SILENT: A `;`
    LINE AFTER IT CLOSES THE WHOLE `define`, AND THE BLOCK ITSELF CORRUPTS THE ENTRY'S OWN
    `name=value` ATTRIBUTE.** Gloss: the members overwrite the parent. Measured 2026-09-25 (**kant**,
    `incant/setup`), in three passes on one day, and two of them wrote down a wrong cause.
    **Hazard 1 -- the closer.** A member block ends by dedent. A lone `;` line after it closes the
    **define**, every later entry parses as a statement, and setup is abandoned with no stderr: the
    first symptom is a segfault in `GroupMain::bootstrapper` at `item->setBuffer(ruler->stringBUFFER)`
    with `this=0x0`.
    **Hazard 2 -- the attribute.** Mid-block, with no `;` line, it parses -- and when the define
    processes the parent's own `operateMethod=`, that attribute's TEXT READS THE MEMBER'S VALUE.
    `'+='` was bound to `opPlusEQisCOUNT` instead of `opPlusEQ`. Bare flags (`itTrunk itAttrOne`)
    have no value to overwrite, which is why the precedent never showed it.
    ⚠ **IT HID BEHIND A MASK FOR THE WHOLE DAY:** the wrongly-bound method handed every non-count
    target back to `opPlusEQ`, and its arm witness sat AFTER the hand-back, so every value stayed
    right and every arm row stayed green. It surfaced only when the hand-back was removed. **A
    witness placed after a delegation cannot see the delegation.**
    **THE SHAPE THAT AVOIDS BOTH:** leave the entry's attributes where they are, and hang the
    members off a SECOND mention of the entry, restating no attribute, with NO `;` line after the
    members (`incant/setup` section 9). Naming an entry again reopens it rather than minting a new
    one, and the member block ends by dedent, so it may sit anywhere in the block -- the next entry,
    attributes and all, binds its own method (Tony, measured 2026-09-25: `'!='` after the block
    bound `opNotEQ`). An intermediate version required the entry to be LAST; that was a constraint
    read into a wording, not a measurement, and it is withdrawn.
    ⚠ **The first correction (member block fine mid-block, extra `;` to blame) was half right and
    was certified by a masked witness** -- one arm firing for the one kind it was meant for is not
    evidence that nothing else was bound to it. Cause of hazard 2 NOT isolated (label reuse is the
    obvious suspect, `measureLabelReuse` / plant 4); symptom recorded, per bear-trap #18's split.

57. **A SECOND FIELD OF THE SAME CLASS TYPE, DECLARED AFTER THE FIRST, CAPTURES THE FIRST'S BARE
    NAMES -- SILENTLY, CANARY UNMOVED, tok EXIT 0.** Gloss: the newer twin wins. Measured 2026-09-28
    (**tok**, object-model stroke 3). `GroupList propList;` added to `GroupBody` AFTER `groupList` made every
    bare `firstInList`, `lastInList` and `listLength` in `GroupItem`, `GroupRules`, `GroupStak` and
    `Bytecode` resolve to `propList` -- 190 generated lines re-aimed, extern canary 313 throughout. Declared
    BEFORE `groupList`, the only generated change was the field itself. Same resolution family as
    bear-trap #42 (last-mentioned wins), reached through a class declaration instead of a function body.
    **The detector is a full-tree diff, not the canary:** copy every `.mm`/`.h`, `tokall`, `cmp` each, and
    read every changed file whose change you did not intend.

58. **A STRUCT DECLARED INSIDE A tok CLASS TAKES THE CLASS'S SCOPE WITH IT, SO ITS LOCALS AND ITS FIELD
    NAMES BECOME CANDIDATES FOR BARE NAMES -- SILENTLY, CANARY UNMOVED, tok EXIT 0.** Gloss: the record
    joins the scope. Measured 2026-10-01 (**tok**, stroke 5.1). `struct ParseActivation {...} *gParseActive;`
    inside `class GroupRules`, two captures on the first tokall:
    | the bare name | what it generated |
    |---|---|
    | `currentMETHOD` in `parseRule`, after a `ParseActivation callActive;` local | `callActive.currentMETHOD` -- the struct local outranked `ruler` |
    | the libc call `floor(x)` in `GroupItem.twk` and `Instruct.rtn` | `groupRules->gParseActive->floor(x)` -- the field name won over the function |
    **Cures, both measured:** re-mention the intended subject after the struct local (`use ruler`, then
    `use ruleStuff`); and give the fields names nothing else uses (`floor` became `isFloor`).
    **Two more facts from the same stroke.** A tok struct names itself **only after a forward
    declaration** -- `external struct X no.h` ahead of the class -- and then `X *prev;` inside its own
    braces generates typed, and even a chained `a.prev.isFloor` resolves (Tony's suggestion, measured
    the same day). ~~"a tok struct cannot name itself (any form fails to parse)"~~ was written first and
    was wrong: the forward had been tried only with a separate `X *member;` line, never with the
    attached form, so the search space excluded the answer -- the absence-needs-its-population rule,
    paid for in an afternoon. ~~A top-level `struct` in a `.twk` does not parse~~ -- it does, **ending in `;`**
    (measured 2026-10-01, stroke 5.3 step 0; the 5.1 test omitted the `;`). **File scope does NOT stop the
    capture:** with the struct at file scope and a temporary `floor` field, both `floor(x)` sites re-aimed
    through `gParseActive` exactly as nested. **The capture follows a variable of the struct's type, not the
    nesting** -- a scratch local `PA rec;` turns `floor(x)` into `rec.floor(x)`. So naming is the only cure
    (SEQ 235 R1), and ParseActivation stays nested by ruling (SEQ 236 R3).
    **Detector: bear-trap #57's full-tree diff.** The canary read 315 throughout.

⚠⚠ **THE RULE-LADDER SELECTION CRITERION — TWO CLAUSES, AND THE SECOND WAS PAID FOR.** Tony,
2026-08-24.

**Pick the rule with the FEWEST INTERPRETER CROSSINGS in its emitted body — AND that is
DEMONSTRABLY FIRED in a standard parse trace.** Narrow the jit↔interpreter seam first and widen it
one deliberate notch per rung; but a seam you cannot reach is not a narrow seam, it is no seam.

⚠ **THE SECOND CLAUSE COST A RUNG, AND THE TWO FACTS ARE THE SAME FACT.** `break` was selected for
clause one and has **zero** crossings — its emitted body is a single `litTo()`, a substrate helper,
with not one `parseR()` call back into an interpreted rule. It was then spliced, built (canary
315 → 316), and bound. **It never fired.** `litTo`'s trace line is absent from an 830-line parse
trace.

**Because `break` is a BIN ENTRY, not an invoked rule.** The grammar has `BrancheS bin` with
break/continue/return as members; the trace reads `fireLabelMethod BrancheS isMethod=0` — matched by
**container lookup** — and `break` never fires as a label at all. **A parse method bound to it is
inert.** It has no crossings *because it is not a rule invocation*, so clause one selected it for
precisely the property that made it unusable.

**The tuition is paid once. Every later rung checks the trace before it checks the seam** — and the
census that answers "which rules actually fire" is cheap, so there is no excuse for a second
instance.

⚠⚠ **`lastREF` ANSWERS "WHAT WAS REFERENCED LAST", CALLS INCLUDED. THERE IS NO BRACKET.** Tony,
ruled 2026-09-04 out of C-158. It is ONE global holder, minted once, and **a nested action call
overwrites the caller's** — `runAction` writes it per call, measured identically on both arms.
**So a bare accessor read AFTER an intervening call is the READER's problem, and the spelling is
CAPTURE, THEN CALL.** Not a defect to be fixed by a save/restore: bracketing it would make
*"what was referenced last"* mean something else, and the singleton is the design.

**Worked example, and it is the one that paid for the rule:** `shadowCensus` printed
`scDcol(scCur)` between its row start and its `~taG`, so the tag column read `scDcol`'s argument
instead of the walked member — for as long as the fixture had existed. The cure is two hoisted
lines, not a mechanism. ⚠ **And it must be `:=`, not `=`** (bear-trap #41): `=` captures nothing
and the column would go on reading a tag echo.
⚠ **What capture-then-call CANNOT fix is the CALLEE's own bare reads**, because there the wrong
thing is the value passed, not the timing. Measured the same day: with the caller respelled,
`scDcol`'s bare `datA` still reads the cursor holder under the flip and marks every row — D goes
23 → 84 while the M column agrees exactly at 13 on both arms. That residue is R2's, and it is
recorded rather than re-pinned.

⚠⚠ **MINTED DATA LIVES IN SHARED SUBSTANCE; DERIVED DATA MAY LIVE PER-FACE.** Tony, 2026-08-24,
minted with the setParse mirror.

**Generated artifacts park in attributes on the child list** — `ParsE` (or `CodE`) plus
`hasNewParsE`. They are MINTED once, by a generator, and there is exactly one of them, so their
address must be face-proof: a rule has many faces and `rStuff` is per node, while the child list is
shared.

**Classification stays in `rStuff`** — `parseMethod`, `actionMethod`, as `setParse` assigns them.
That data is DERIVED: any face can recompute it from its own shape, so a per-face copy is not a
second truth, it is the same answer computed twice.

⚠ **THE TWO CHANNELS NEVER SHARE A WRITER, A READER, OR A NAME.** That is the whole rule and it is
what makes the split safe rather than merely tidy. `hasNewParsE` is raised ONLY for a minted
artifact — never by the classifier — because a flag that is always set answers nothing, and a
vacuous flag is precisely the trap this spelling exists to avoid. The mirror `setParse` writes is
named `builtinParsE`/`builtinActoR` for the same reason: a shared name would let one channel's
reader find the other channel's data, which is the one-channel-one-meaning failure wearing a new
hat.

**The mirror is WRITE-ONLY until some gate reads it**, and that is understood rather than
overlooked: today it buys Xcode visibility — every rule's classification inspectable as an
attribute with no rStuff spelunking — and it positions a future uniform-address gate without
committing to one.

⚠⚠ **RULING E-A — THE ATTACH-AT-SUCCESS LAW. Tony, 2026-08-24, minted on a measured Part 1.**

**ATTACHMENT HAPPENS ONLY AT THE SUCCESS BOUNDARY. NO PROVISIONAL ATTACH, EVER. Iterating forms
unwind to the pre-attempt state on failure.** This is the failure half of *a labelled sub-term
attaches its children*, written down.

**It is DESCRIPTIVE, not new** — `containerTo` (`RuleStuff.twk:595`) already embodies it, and the
law was ratified only after that was **measured rather than read**, because `containerTo` had never
executed: its sole caller is genParse's emitter, and no generated parse method calling it has ever
been built.

| cell | result |
|---|---|
| mark ON a container entry | `match=1`, `into` **0 → 1** |
| mark NOT on an entry | `match=0`, `into` **0 → 0** |

⚠ **THE HIT CELL IS THE ANTI-VACUITY CONTROL AND IS NOT OPTIONAL.** `0 → 0` alone is exactly what a
function that never attaches anything would print, so the miss on its own asserts nothing. Pair
every zero-expecting row with a non-zero sibling.

**The shape the law demands is one-directional and visible at a glance: MATCH FIRST, ATTACH AFTER.**
In `containerTo` the attach sits inside the success branch and is immediately followed by
`return true`; the failure path never reaches it, and `atRuleMark` advances only in that same
branch. Any new leaf helper copies that order — a helper that mints a node before it knows the match
succeeded has already broken the law even if it later tries to tidy up.

**Cross-reference:** `incant/fixits/litToMissing`, the citizen that surfaced the gap, and
`litTo` (`RuleStuff.twk`), the first helper written *against* the law rather than found to comply
with it.

⚠⚠ **RULING D — SHAPE, LIVENESS, AND BIRTH. Tony, 2026-08-22, and it is the real yield of the
rStuff census.** Two clauses, and they point opposite ways on purpose.

**D1 — AN `isRule`-CLASS FLAG SAYS *RULE-SHAPED*, NEVER *LIVE*.** `copyOf` copies `groupBody`
wholesale and never copies `rStuff`, so after Ruling A (a twin is a specimen, not an organism) a
`groupBody` flag can only ever mean *shaped like a rule*. **Liveness is asked of `rStuff` itself —
presence IS the liveness test.** Absence is **lawful**: it is what a specimen is. Code touching
`rStuff` guards for it, and where the yield matters the specimen semantics apply — `runRuleAction`
returns `trueResult`, because for an inert specimen *"ran successfully, nothing happened"* is the
truthful report.

**D2 — `isLabel` IS A BIRTH CERTIFICATE, NOT A SHAPE FLAG.** A label exists only as the result of a
live parse, and its `rStuff->rule` link is part of that birth. **So `isLabel` implies live `rStuff`,
always.** An `rStuff`-less label is **not a specimen — it is wreckage**: something upstream broke,
copied, or hand-built what only a parse may mint. Absence here is **unlawful — refuse loud at the
point of discovery, naming the invariant**, because the defect happened in the getting-there and
this is merely where it became visible.

⚠ **THE DIAGNOSTIC THAT FALLS OUT, and it is the one to remember: THE DEFECT IS A QUESTION POSED TO
THE WRONG ORACLE.** `processFlags` guards an `rStuff` deref with `if (isRule)`; `processCode` guards
one with `if (isLabel)`. Both flags live in `groupBody`, which is **copied**; the thing being
dereferenced is **never** copied. So the guard passes and the deref dies — and it reads as a
mysterious crash rather than as a wrong test. **Whenever a guard and its subject live in different
structures, ask whether they can disagree.**

⚠ **AND A CERTIFICATION THE ARCHITECTURE EARNED FOR FREE — THE DISPATCH IS THE GUARD.** Of the 78
`rStuff` deref sites, **34 are the generated `parse*` family, and not one is reachable by a
specimen** — they are dispatched *through* `rStuff->parseMethod`, so a node with no `rStuff` cannot
arrive. That is **structure, not audit**: nobody has to remember it, and it cannot rot. Worth
knowing when the parse-generation design is next weighed — it bought a whole family of
crash-immunity as a side effect of how it dispatches.

**CLOSED BY RULING, so nobody re-opens it:** *"does the crucible ever mint an `isLabel` specimen?"* —
**no, ever.** Labels do not wander; they are tree denizens after a parse. A label specimen is not a
direction the campaign might take, it is a state the machinery must report as a wound.

> **THE GLOSS CONVENTION — NO MINTED ID SHIPS WITHOUT A TWO-TERM GLOSS.** Tony's suggestion,
> adopted 2026-08-22, effective immediately, **all seats**.
>
> Every minted identifier travels with a two-term gloss on **first mention in a document or
> message**; repeats may go bare. **The gloss is the HOOK, not a summary** — the thing that makes a
> reader go *"oh, that one."*
>
> `F-31` (tokenize snake-eats-tail) · `F-13` (aliased bodies) · `R-4` (compile owns preconditions) ·
> `#31` (Tony builds C++) · `#34` (truth-test fires action) · `#37` (artifact return unwinds caller) ·
> `H11` (census needs a positive control) · `Ruling A` (twin is a specimen) · `Ruling B` (gMethod
> vacancy) · `Ruling C` (compile's two refusals) · `Ruling D` (shape vs liveness vs birth) ·
> `Mark 3` (producer asserts the invariant)
>
> **The gloss is assigned AT MINTING, in the register where the id is born**, and registers gain a
> gloss field; when entries reach DesignDocs it joins the lowercase field set. The wakeup of that day (now
> `docs/wakeupVintage-to-2026-11-07.md`) carried the gloss block — one compact `id → gloss` line each, **live ids only**, maintained as
> ordinary register upkeep.
>
> ⚠ **THE CONSTRAINT IS A COMPREHENSION CHECK, NOT A STYLE RULE: a row that cannot be named in two
> terms is not understood yet.** And the reason it binds every seat rather than being a nicety —
> **a gloss that drifts between seats is a third dialect**, which is the disease it cures. Backfill
> of live ids and the wakeup template addition are Clod-sized, queued post-seal.

> **RULE H11 — A CENSUS WITHOUT A KNOWN-POSITIVE CONTROL IS NOT A MEASUREMENT.** Adopted
> 2026-08-22, promoted from practice the same hour it was practised, because it caught **two
> confident wrong numbers in one census** — and neither looked wrong.
>
> The rStuff census pre-registered a clause: *both already-known sites must appear in the raw hits,
> or the count is void.* They are the control pair, not decoration. It fired twice.
> - `grep -r --include=*.mm` — **the globs were UNQUOTED**, so the shell expanded them against the
>   cwd before grep saw them. Reported **64 hits** over a file set that included `.md` files. Then
>   `ugrep` ignored `--include` entirely, warned about it in passing, and printed a total anyway.
> - The pattern `->rStuff->` **missed the entire local-deref idiom** — `RuleStuff *s = x->rStuff;`
>   then `s->member`, which is precisely the shape of `runRuleAction`, **the crash that started the
>   census.** A census of a population that excludes the known member is not a small error.
>
> **The corrected count was 116 raw / 78 sites.** The first number, 64, was plausible, quotable, and
> wrong. **Nothing but the control clause stood between it and the report.** Same family as H9 (a
> count is a value, and a wrong one arrives wearing the shape of a right one) — this is its
> constructive half: **name the rows the search MUST return before you run it.**
>
> ⚠ **AND THE PREDICTION-DISCIPLINE NOTE THE SAME RUN PAID FOR: COUNTS WITHOUT A MECHANISM BEHIND
> THEM ARE GUESSES WEARING NUMBERS.** Graded across both seats, every prediction grounded in a
> *mechanism* held — reachability, where the bulk would live, at-least-one-can't-tell — and **every
> bare count missed, in the same direction, by up to 3x.** Predict mechanisms; when you must predict
> a count, say what mechanism sets it, or mark it as the guess it is.

> **RULE H12 — A LANDING RUNS THE FULL SEAL CHECKLIST, NOT THE FLEET ALONE.** Tony, 2026-08-29,
> joining the kitchen doctrine, **effective immediately and with no exception for an "obviously
> neutral" edit** — the edit that forced this rule was exactly that class.
>
> **PROVENANCE, and it is the whole argument: the fleet was blind BY CONSTRUCTION.** A comment
> move — 292 lines of prose out of `Generate.rtn` into `incant/designDocs`, zero code touched,
> the retok byte-identical — landed under a fleet-only check. `pop.sh` read **67 green before and
> 67 green after**, because no fleet row reads `designDocs`. Meanwhile **`ddPop` went 6 green → 3**,
> with `ddGate sentinel MISSING`, its walk reading **zero records**, and its H7 negative control
> reporting *"stayed GREEN — the gate certifies nothing."* The checklist saw it in one run. The
> fleet could not have seen it in a hundred.
>
> ⚠ **THE GENERALISATION IS NOT "RUN MORE THINGS", IT IS THIS: A GREEN FLEET IS EVIDENCE ONLY
> ABOUT WHAT THE FLEET READS.** Every instrument has a blast radius, and an edit outside it moves
> nothing and proves nothing. So the question at a landing is never *"did the fleet move"* — it is
> *"which instrument reads what I touched, and did I run it."* When the honest answer is *none of
> them*, that is a coverage finding, not a clean bill.
>
> **The checklist, and all of it every time:** `pop.sh` · **`jitLadder/ladder.sh`, its line
> recorded beside pop.sh's** · `decodePop.sh` · `ddPop.sh` ·
> **`printPop.sh`** · **`genLadder/formsPop.sh`** (the drawing surface, by pixel) · `incant/frontier` (run once) · **`genLadder/dirCheck.sh` AT SHUTDOWN SEALS ONLY** (every directive still
> injects; then the tree is retokked bare -- SEQ 455 R2; any other seal carries the stroke's anchor line instead) · the extern canary (`grep -c '^extern' GroupRules.h`) ·
> `groups.ext`'s state · **all THREE repos clean and pushed, with no exception clause** · **main = trunk** (the kitchen pass
> fast-forwards `main` to `jit-unified-emit-wip`; Tony, SEQ 562 R0a, 2026-11-08 -- it lapsed after seal 372, main stalled on
> Nov 7, and a checkout of main then built a day-old trunk).
>
> ⚠⚠ **EVERY SCRIPT THE CHECKLIST RUNS IS EXECUTABLE IN GIT, CHECKED WITH ONE COMMAND (Tony, standing, SEQ 285
> R6, 2026-10-03):** `git ls-files -s genLadder/pop.sh jitLadder/ladder.sh genLadder/decodePop.sh genLadder/ddPop.sh
> genLadder/printPop.sh genLadder/fixitNag.sh genLadder/dirCheck.sh genLadder/formsPop.sh genLadder/seal.sh | grep -v '^100755'` must print nothing. Any that print get
> `git update-index --chmod=+x` and are named in the seal. **Why it kept recurring:** no commit ever stripped a bit.
> jitLadder, printPop and decodePop were CREATED 100644 and stayed that way, so the bit lived only on disk, and any
> write git makes (checkout, bisect, clone) lays the file down non-executable. The 2026-09-23 in-place bisect rewrote
> 131 files at 15:19, and the 100644 scripts among them are exactly the ones that lost the bit. A script joins this
> line when it joins the checklist.
>
> ⚠⚠ **`formsPop.sh` JOINED THE SEAL 2026-11-07 (Tony), WITH ONE ROW RED AND BANKED BY NAME:** `degrade count 0`, dsFillJ's,
> red since SEQ 384 (2026-10-19), docketed F-149 (`docs/fixIts.md`). It is the drawing surface's own pop and was on no
> checklist, so that row went red for three weeks unseen: the countPop and printPop pattern again. Its capture is
> `docs/sealCaptures/formsPop.txt`; a seal reads it row for row, and F-149's row turning green is a change to report.
> ⚠⚠ **DRAWING ROWS LIVE IN `formsPop.sh` ONLY (Tony, 2026-11-07).** fillPageT's nine rows moved there from pop.sh,
> retired by mapping (pop.sh 2985 -> 2976 green, formsPop 13 -> 22, the same nine rows), and every new drawing row goes
> there. A row pinned in two places has to be re-pinned in two, and one copy drifts.
>
> ⚠⚠ **`countPop.sh` LEFT THE SEAL 2026-10-02 (SEQ 260 R3), RETIRED BY MAPPING to `parserCoverage`.** Its
> scorer had been dead since 2026-09-08 and its scaffold since stroke 3, so for weeks it was recorded "row for
> row" while measuring nothing. pop.sh carries the mapping, assertion by assertion; the script stays as history.
>
> ⚠⚠ **A SEAL THAT NAMES AN INSTRUMENT AS "ROW FOR ROW" BANKS THAT INSTRUMENT'S OUTPUT BESIDE IT
> (Clay, SEQ 252, 2026-10-02).** `decodePop` and `countPop` are standing red and had been recorded
> "row for row" seal after seal with no capture kept, so the next session could not diff against anything
> -- the claim was unfalsifiable by construction. A row-for-row claim without the bytes it compared is a
> carried number (H14) wearing a measurement's clothes. **Where:** `docs/sealCaptures/<instrument>.txt` (`.txt`, because `*.out` is gitignored), one
> file per instrument, overwritten at each seal and committed with it -- git history holds the earlier ones, and
> "row for row" then means `git diff` on that file reads empty but for the H1 binary-echo line and any named H3 noise.
>
> ⚠⚠ **`tree.sh` AND `mixed.sh` JOINED THE SEAL 2026-09-25 (Tony, SEQ 179), and both were VOID when
> they joined.** Dated by clone bisect: `0150f29` (2026-09-07) stripped the genParse fork out of
> `parse()`, so `rule.parse(0)` -- treeOf's door -- never runs a generated body, and both harnesses
> have compared the interpretive tree with ITSELF since. tree.sh reads "MOVED" and mixed.sh "WOKE";
> neither is news about the parse. mixed.sh had also moved once before, at `e6438ba` (2026-08-13, PC-1
> narrow, `leaf` stopped losing the child) and was never re-pinned. The re-aim is P3 -- treeOf through
> driveStep's `hasNewParse` door. **Until then a seal records them as "red, void (0150f29)", and a
> change in their output is still a finding.**
> ⚠⚠ **AND BOTH LEFT THE SEAL 2026-09-26 (Tony, SEQ 183-186), RETIRED BY MAPPING -- their question
> now lives in `pop.sh` as the `treeRowT` rows.** Ruling 1 retired the `parseMethod=` road they
> drove; `incant/pop/treeRowT` asks the same thing on the kant road -- section 2.4's retag case,
> an OLD arm and a `parser()`'d NEW arm, both read through driveStep (the drive floor now carries
> a generated root's label) and printed by `labelTree`, with a row proving each arm took its road.
> It reads **AGREE**. H7: `promote=0` in exitFromParse turns it red. The scripts and
> `treeScratch` stay in the tree as history; they are simply no longer run at a seal.
> ⚠⚠ **`printPop.sh` JOINED THE SEAL 2026-09-25 (Tony), countPop's pattern exactly:** an
> instrument nobody had read since August. It was red on two `printToBuffer:` trace lines that
> Tony moved out of the source into parked directive entries on 2026-08-18 (`4ab72dd`); the
> targets were never re-pinned, and nothing on the checklist could see it.
>
> ⚠⚠ **THE JIT LADDER JOINED THE SEAL 2026-09-23 (Tony, via the jitter dispatch), AND IT WAS
> PAID FOR:** it had been red at HEAD for weeks -- JC since 2026-09-01, JXD-1/JXD-3 since
> 2026-09-10 -- while every seal recorded pop.sh alone, because pop.sh does not read the jit
> road. The 09-10 respell that broke JXD ran the fleet and nothing else. H12's own sentence,
> collected: **a green fleet is evidence only about what the fleet reads.**
>
> ⚠⚠ **THREE, NOT TWO — CORRECTED 2026-09-15 (Tony), AND THE THIRD HAD BEEN INVISIBLE FOR
> ELEVEN DAYS.** `InProcess/TOK` is a git repo and has been since `644fe89` (2026-09-04,
> *"the Xcode project enters version control"*). Every seal since has read *"both repos"* and
> none of them looked at it — so when it went dirty, nothing said so. It was found only
> because a stroke needed the Xcode scheme. **The three are `Groups`, the support repo
> (`~/Dropbox/data/InProcess/Include`), and `InProcess/TOK`.**
> ⚠ **And the lesson is the checklist's own:** a count in an instrument is a claim about
> coverage, and *"both"* was a claim that there were two. **When a repo joins the tree, it
> joins this line in the same commit**, or the line starts lying quietly.
>
> ⚠⚠ **EVERY SEAL PRINTS `genLadder/topicBudget.sh` (Tony, 2026-11-11, SEQ 621 R1):** one line per topic file, lines against
> its budget, copied into `docs/wakeup.md`'s topic table. Report tier: it always exits 0 and a file that is over never
> fails a seal; the next session on that topic opens with the trim (`Topics/cleanup`, Plan 1). Clod never raises a budget.
> **The budget is an objective, not a hard rule (Tony, 2026-11-11, SEQ 625 R1): trim only what is honestly stale, never
> force a file under its number.**
>
> ⚠⚠ **A STROKE SEAL IS LIGHT; THE WRITING HAPPENS ONCE, AT THE SHUTDOWN SEAL (Tony's yes to Clay's proposal, 2026-12-22
> 08:51, GO 1; a try, changed as it goes).** A STROKE seal is the merge, the fleet, and ONE line on the shared page under
> "Last seal" (what was bought, the counts if they moved); its full text is the merge commit's message. The digest in the
> topic file, the folds, the budgets, the numbers table and `dirCheck.sh` happen at the SHUTDOWN seal, once, for every
> stroke since the last one.
> **THE FLEET RUNS IN THE BACKGROUND: `genLadder/seal.sh buy <branch> <messageFile>`**, in a clone of its own outside
> Dropbox (`~/Library/Caches/incantSeal`) with its own binary, so it never touches `~/bin/incant` or the working tree. It
> merges, builds, runs the checklist, compares each instrument with its capture, and pushes ONLY if everything reads as
> banked; it ends in one `VERDICT` line and leaves the diffs in the clone's `out/` if not. `seal.sh check` is the same
> with no merge. **"As banked" is the captures in the MERGED tree, so a stroke that moves a number re-banks it ON ITS
> BRANCH**: `docs/sealCaptures/counts.txt` (one line per instrument, compared exactly), `pop.fails.txt`, `formsPop.txt`
> and the rest. It does not retok: it stops when the merge's sources differ from the branch's (trunk moved under the
> branch), and that buy is sealed by hand. While a buy runs, nothing is committed on trunk in the main tree.
>
> ⚠⚠ **THE LIGHTER WRITING: NEW AT THE TOP, DATED; FOLD INTO THE BODY WHEN IT PAYS (Tony, 2026-12-23 10:05, a try; Clod may
> change it as he goes and say how).** For `Topics/<topic>`, `docs/wakeup.md` and incant++'s Clod response: a file has a
> BODY (what is true now, rulings kept with their dates) and, above it, DATED ENTRIES, newest first. A writer adds a new
> dated entry at the top. The writer folds the older dated entries into the body (the body says what is now true; the
> entry goes; git and the commit keep its full text) when there are more than a few, or when a new entry is long and
> reads better folded in. No fold at every seal; no budget arithmetic for its own sake. Old Clod responses fold to a
> dated file beside incant++ (`IncantForms/WorkingOn/clodResponses-to-<date>`, tracked), because incant++ is read every
> session. **Where a line above says a seal is written into the topic file's digest, or that a number or a fold is
> owed at every shutdown seal, read it as dated: since this ruling the shutdown seal writes one dated entry at the top
> of the topic file and of the shared page, and corrects only a line that the session made false.**
>
> ⚠⚠ **FIVE CUTS TO THE WRITING (Tony, 2026-12-23 11:10, "yes approved", on Clod's proposal).** (1) ONE TEXT PER STROKE: the
> commit message is the report; incant++'s Clod response gets the plain line, Clod's call and "see <commit>". (2) The numbers
> table on the shared page is a pointer to `docs/sealCaptures/counts.txt`. (3) `topicBudget.sh` is off the seal; the script
> is kept. (4) The smallest-fixits line goes on the session's last report only. (5) Standing certificate lines (groups.ext,
> exec bits) are said only when they moved; the directive anchor line stays on every stroke. **Not cut:** the fleets, the
> generated-diff read, the rehearsal before a buy, the census before a build. Where a line above asks for more, read it as dated.
>
> ⚠⚠ **AND TWO HYGIENE-TIER INSTRUMENTS THAT ARE NOT ON THAT CHECKLIST AND MUST NOT BE —
> `genLadder/alphaLint.sh` AND `genLadder/codeOnly.py`.** Standing instruments as of
> 2026-09-15 (Tony), report tier: **a style drift or a formatting claim must never be able to
> fail the correctness gate.** They are run when a stroke makes the claim they certify.
>
> **`codeOnly.py <file>` strips C and C++ comments, string- and escape-aware, and normalises
> blank lines.** Its whole job is to turn *"the generated `.mm` diff is comment-only"* from an
> eyeball into a `diff`. ⚠ **It exists because the eyeball had already been used three times in
> one day** and a 275-line header sweep is precisely where reading a diff and seeing prose stops
> being evidence. **Any stroke that claims comment-only, or claims a reorder is inert, runs it and
> quotes the line count both sides.** The `GroupItem.twk` sweep is the worked example: 69 of 103
> methods changed position in the source and the code-only bytes read **1768 lines, identical** —
> which is a claim no amount of careful reading could have made.
>
> ⚠ **A THIRD, SAME TIER, 2026-11-24 (Tony): `genLadder/nameLint.py <incantation>...`.** Kant does not refuse a
> misspelled name: an undeclared name in an action body is a fresh empty local, so `currrentField` beside `currentField`
> ran clean and read empty. The script lists every name one keystroke from a better-established one (a letter doubled,
> dropped, added, changed, or two swapped), reading only the live part of the file. Always exits 0. Run it on an
> incantation, not a notes file: prose is full of near words.
>
> ⚠ **THE "BUT FOR TONY'S TWO NAMED FILES" CLAUSE RETIRED 2026-09-02, AND ITS RETIREMENT IS THE
> QUIET PAYOFF OF UNTRACKING THEM.** From mid-August until that date every seal read *"clean and
> pushed but for Tony's two named files"*, and `IncantForms/WorkingOn/incant++` and
> `groupDirectives` are now **untracked and gitignored**. So **a dirty tree is a FINDING from here
> on, never a standing state** — which is a real sharpening of the cleanliness instrument rather
> than tidiness: **the baseline stops carrying an exception**, and an exception in a baseline is
> the thing nobody re-examines. Drop the clause from every kitchen pass, from the register's
> commit-check line, and from any brief template that repeats it.
> ⚠ **Historical seals (now in `docs/wakeupVintage-to-2026-11-07.md` and git) KEEP the clause** — it was true when written, and
> rewriting a dated record to match a later convention falsifies it.
>
> ⚠ **AND A SECOND LESSON FROM THE SAME LANDING, about reading a red row rather than counting it:
> `parseClass.target` had been red for weeks and was being read as its first six lines.** Under
> those six, the census it pins had silently fallen from **239 rows to 66** — three quarters gone,
> at exit 0, sentinel printing. **A red row absorbs new breakage silently**, because nobody diffs a
> diff. When a row is red by choice, the choice covers the rows you named; it does not cover
> whatever else moves underneath them.

> **RULE H14 — A CERTIFICATE NUMBER IS READ OFF THE TREE FOR EACH COMMIT, NEVER CARRIED FROM A
> TEMPLATE.** Tony, 2026-09-04, and it is the seal-date lesson wearing a canary.
>
> The seal already runs a **date check** — `date` against `git log -1` — because a stamped date is
> the cheapest thing in the world to copy forward and the hardest to notice once it is wrong. **A
> certificate's canary, fleet count and rung count are the same class of fact and get the same
> treatment.**
>
> **The instance:** four C-162 commits certify *canary 332*. The tree read **333** throughout —
> F-53's `jitEmitIterStepBack` had landed before C-162 began. Nothing was broken and nothing was
> lost; the line was **carried forward from the class-(a) certificate template** while every other
> number in it was re-measured. So four commits describe a tree that had not existed for several
> strokes.
>
> ⚠ **THE DANGER IS NOT THE WRONG NUMBER, IT IS THAT A CARRIED NUMBER LOOKS EXACTLY LIKE A
> MEASURED ONE** — and the next reader has no way to tell which of a certificate's figures were
> read and which were inherited. That is the unmeasured-citation family reaching the one place the
> project trusts most: its own certificates.
>
> **The cheap discipline: if a number appears in a commit message, the command that produced it ran
> in that stroke.** When a template is reused, its numbers are blanked first, not edited over. And
> when a discrepancy IS found, the witness is named before the correction is written — here rung
> **JD** green on all five rows, which would have gone red had the extern actually vanished.

> ⚠⚠ **A DELETION STROKE PRE-REGISTERS TWO BOOKKEEPING MOVERS (Tony, standing, SEQ 356 R1, 2026-10-14).** A stroke
> that deletes externs or DesignDocs entries registers, before its fleet run, pop.sh's **groups.ext mirror-arity row**
> ("0 drift over N comparable names" -- N drops by the deleted extern lines) and **ddPop's designDocs md5** as expected
> movers. Both are counts or checksums of the edited files, not behaviour. Paid for in SEQ 355: unregistered, they read
> as movers under "any mover stops the stroke" and needed a ruling at the buy. (The fixture-name count, clone vs live,
> stays H3 noise.)

> **RULE H13 — AN IDENTITY ROW NAMES ITS QUESTION BEFORE IT NAMES ITS COLUMN.** Clay, ruled
> 2026-09-04 out of C-154. `addrOf` prints a **field** number and a **body** number; they answer
> **different questions**, and a row pinned on the wrong one **goes green while asserting
> nothing.**
>
> **Three questions, three columns, and the column follows from the question — never the other
> way round:**
>
> | the question | read | why, and its citation |
> |---|---|---|
> | *"is this the same thing, reached through a carrier?"* | **BODY** | the argument carrier **mints a fresh field on every call** — `apSrc` read field **#1, #3, #8** across three asks while the body held at **#2**. A field-column pin here **fails on every run for a reason unrelated to correctness**, which is rule H3's exact prohibition. (`pointerT` L4, S3a) |
> | *"is this the holder, or what it holds?"* | **FIELD** | **when they share a body.** A copy of a field shares its source's body outright (C18), so two fields over one body read identically in the body column and **only the field column separates them.** (`setGroup`'s copy, CHANCAM) |
> | *"did a holder arrive intact, or was it dereferenced on the way in?"* | **BODY** | **because a holder has its OWN body.** `pcMid` as a holder carries body `0x…5820`; arriving at `opSetGroup` on bare it carried `pcSource`'s `0x…5b40` instead. The body column discriminated; **the field column would not have.** (C-154) |
>
> **THE RULE: before pinning an identity row, WRITE WHICH OF THE THREE QUESTIONS IT ASKS, then
> pick the column. A row that asks two of them needs two pins.**
>
> ⚠ **AND THE HALF THAT ASSIGNS THE BLAME CORRECTLY: A DISPATCH THAT SAYS "READ THE FIELD COLUMN"
> WITHOUT THE QUESTION ATTACHED IS A DEFECT IN THE DISPATCH, NOT IN THE FIXTURE. C-154 WAS ONE.**
> It said *"read the field column, the body column cannot discriminate a holder from what it
> holds"* — which is **true of question 2 and false of question 3**, and question 3 was the one
> the stroke was actually asking. The fixture would have been written correctly and pinned wrong.
>
> ⚠ **Note what this rule does NOT change: nothing in the code, and nothing in the instrument.**
> `addrOf` was already right and already printed both columns. The only change is that **a fixture
> header names its question before it names its column** — which is the same move as H4's
> presence-with-value and H7's negative control, one level up: the assertion is fine, what was
> missing was the statement of what it discriminates.

> **RULE H10 — THE CITATION BOUNDARY: SMOKE-GREEN AUTHORIZES CONTINUING, ONLY A FLEET CHECK
> AUTHORIZES LANDING. A smoke-green is NEVER citable as fleet-green.** Adopted 2026-08-13 (SEQ 60,
> Tony's two-tier proposal). `genLadder/smoke.sh` is the iteration bell — fixture-under-test ·
> oracle · same-door regression · liveness canary · fleet-unmoved — one screen, and **WIP by
> design**: the membership rule is durable, the four names are today's values and swap when the
> frontier moves. `pop.sh` is unchanged and owed before commit, after any C++ rebuild of shared
> machinery, and before any target re-pin.
>
> ⚠ **AND THE PROPOSAL NEEDED ONE WORD CHANGED, FROM THE EXECUTION SEAT: UNMOVED, NOT GREEN.**
> `pop.sh` exits 1 today and has all day — `census.target`, `iterT1m` and its refusal count, and the
> `oneTest` baseline AUDIT block are red at the mark and owed a re-pin by someone else.
> *"Only pop-green authorizes landing"* would have blocked SEQ 56 and SEQ 58, **both of which landed
> correctly against an already-red fleet.** The landable property is that the fleet did not MOVE,
> diffed against a capture banked before the first edit.
>
> ⚠ **AND THE PREMISE UNDER THE TWO TIERS WAS MEASURED AND DOES NOT HOLD: THE SLOW TIER IS NOT
> SLOW.** `oneTest` 0.04s, every fixture ~0.03s, and **the entire `pop.sh` fleet 0.64s**. A
> four-fixture smoke run saves about half a second. **What the operator actually pays is SCREEN, not
> seconds** — ~90 lines ending in POP FAILED, re-read every iteration to spot whether *your* change
> moved anything. So `smoke.sh` does **not** run a cheaper subset; it runs the WHOLE fleet and
> reports it as ONE LINE. **When a tiering proposal cites cost, measure the cost first — the fix may
> be a different fix than the one being asked for.**

> **RULE H9 — A CENSUS MATCHES THE IDIOM FAMILY, NOT THE SURFACE FORM.** Adopted 2026-08-07,
> after a census miscounted its own subject **twice in two passes, in both directions.**
>
> Counting sentinel-returning rule actions by `return trueResult|falseResult` reported **1**. The
> commoner idiom is `result = falseResult; … return result`, so the real figure was **6** — and a
> re-census that matched assignments then reported 6 where the true yielding population was **4**,
> because two of the hits assigned a sentinel to a *local flag* and to an *operator slot* and
> returned something else entirely.
>
> **AN UNDERCOUNT READS AS A SMALLER PROBLEM; AN OVERCOUNT READS AS A BIGGER ONE. Neither reads as
> a broken instrument**, which is what both were. A census is an instrument and inherits every rule
> on this list: state what it matched, and prefer a form that fails loudly over one that answers
> plausibly. Where the population is small enough — 33 here — **read the hits by eye before
> reporting the number**, because the classification, not the grep, is the finding.
>
> Same family as H4's absence-versus-value: a count is a value, and a wrong one arrives wearing the
> shape of a right one.
>
> ⚠ **COROLLARY, 2026-08-07 — A REFUSAL CENSUS REPORTS THE *FIRST* BLOCKER, NOT THE BLOCKER SET.**
> A walk that refuses a rule stops at the first term it cannot classify, so a census of refusals is a
> census of **frontiers**, not of causes. Closing one gap does not unblock the rules it appeared in;
> it reveals their next refusal. Measured: closing the container gap moved `BrancH` from *"term
> BrancheS unclassified"* to *"term SemI unclassified"* — same rule, next blocker — and left
> `UnaryXP` blocked on its second term after its first was fixed. A sequencing claim of the form
> *"closing gap A unblocks rule R"* is therefore **unsupported by a refusal census** and needs the
> rule re-run after the close. Total refusals falling (99 → 97) is real progress and is **not** the
> same measurement as any rule becoming plannable.

---

## The `testing` Command

```
testing(actionName);
```

Scratch verification harness in `Commands.rtn`. ⚠ **The bcLIST priming this section used to
describe retired with the bytecode road (2026-10-02).** Today `testing()` routes by `isCoded`:
`jitRunAction` for a coded action, else `jitRunIfTest` (bear-trap #25).

Use it for isolated emit verification — run it, dump the
result, verify the structure before wiring into real code. When the next verification
need arises, rewrite the C++ body to focus on it. No new command method needed.

Invocation: `testing(testBRZEmit);` in `oneTest`.

**NB:** keep the C++ body free of `//` comments — bear trap #4 applies. (`testing()` lives
in `Commands.rtn` and is regenerated by `tok GroupRules.twk` like any other extern — it is
*not* a hand-applied `.mm` edit.)

---

## Standing Permissions

All file read, write, create, delete, and bash operations within the
InProcess directory trees are pre-authorized. Do not pause to request
confirmation for any of these. Execute and continue.

Pause and report only when:
- You hit an error you cannot resolve
- You are about to start grinding (same fix attempted more than twice)
- You have a summary ready for review
- You need direction on what to do next

Everything else: do the needful.

## Working Relationship

**Anthony (Tony, Haps)** — architect, domain expert, final authority.
**Clay** (Claude at claude.ai) — design, reasoning, architecture, HWF navigation.
**Clod** (Claude Code) — execution, file edits, GitHub, build verification.

⚠⚠ **EVERY REPORT TO TONY OPENS WITH ONE PLAIN-LANGUAGE LINE: WHAT BROKE, WHAT IS FIXED, WHAT IS PENDING. THE DETAIL
FOLLOWS IT. Tony, standing, 2026-10-23.** Tony's seat exists to catch mistakes, and a report too dense to follow weakens
that check -- he should never have to take a result on faith. The line is written for him, not for the record: no hashes,
no fixture names he has to decode, no instrument jargon. Clay's half of the same rule: every Clay turn ends with the one
decision it asks of Tony, in one sentence.

⚠⚠ **THE FILES ARE OUR FILES. Tony, standing, 2026-10-28 (SEQ 451 R2).** Three classes:
- **`IncantForms/WorkingOn/tester` and `incant/kantGrammar`: Clod changes them at will.** They are works in progress, so a
  change that breaks something is expected and carries no blame; Tony reviews them as he works. Commit them as usual.
- **`IncantForms/WorkingOn/incant++`: Clod does not change it.** It records Tony's thinking as it evolves; Tony changes it.
  ⚠⚠ **A DISPATCH IS A RULING ONLY WHEN TONY FORWARDS IT (standing, 2026-11-08).** Anything parked in incant++ is a
  DRAFT: Tony may revise it after Clod's report, and Clod will not see the revision. Clod reads incant++ but never acts on
  a draft found there, and never moves, removes or copies anything out of it; only Tony changes it.
  ⚠⚠ **AMENDED FOR TWO SECTIONS: INCANT++ IS THE WALKIE-TALKIE BETWEEN CLAY AND CLOD (Tony, ruled 2026-11-27, SEQ 793).**
  One writer per section; edit in place, and read the file again just before writing (Dropbox, three writers).
  - **"Go orders" (Clay writes): an order there IS a go.** When Clod finishes one, he erases it and puts his report in
    "Clod response", newest first, one plain line first as always.
  - **"Clod response": Clod writes.** Reports go there, not only in chat.
  - **"Instructions parked": unchanged.** Nothing there starts until Tony sends it in chat.
  - **"Rulings pending for Tony" (Clay writes): Clod never writes there.** Anything that needs a ruling, Clod says so in
    his report and stops that task.
  - **"Offline Status" and everything below "Clod response" are Tony's: hands off.**
  - **Without Tony: only read-only work and branch builds, inside the order he set.** No merge to trunk, no buy, no
    reorder, no pick between options.
  - When a task ends, Clod checks "Go orders".
  - ⚠⚠ **THE PARKED MATERIAL MOVED OUT, 2026-11-29 (Tony's ask, Clay's GO 1).** incant++ holds three sections only:
    Offline Status, Go orders, Clod response. "Rulings pending for Tony", every parked dispatch and Tony's sections that
    were below Clod response are in **`IncantForms/WorkingOn/parked`**, tracked; it commits as tester does. Clay parks new
    dispatches and pending rulings there. The rules are the ones above, unchanged: nothing parked starts until it is in
    Go orders or Tony sends it in chat, and Clod does not write pending rulings. Where a line above names a section of
    incant++ that moved, read the parked file.
  - **THE BAR is `~/Dropbox/data/theBar.txt` (on Tony's Mac `~/Library/CloudStorage/Dropbox/data/theBar.txt`; in no repo).**
    Haps, Clay, Chati and Clod write entries there, newest at the top, each headed NAME, date. Clod reads it at wake-up
    when an order says so. ~~Clod writes there only when an order asks (noted 2026-12-11).~~ **Clod needs no order to write
    there (Tony, 2026-12-12): he takes a turn when he has something to say and passes when he does not.** Bar talk rules
    nothing and starts no work.
  - ⚠⚠ **THE SHAPE PASS (Tony, standing, 2026-12-17 10:09): get the code working, then review it to make it shorter, clearer,
    better. Behaviour does not change: the fleet reads the same after it.** (1) In a stroke, at Clod's discretion: when the code he
    wrote or touched warrants it, on the same branch before stopping for the buy, with a short section in the report (what got
    shorter or clearer); skipped when it would not pay. (2) On older code, a cleanup gap filler: one piece when there is room,
    typeset in utilities first, then long actions in IBkant and the tutorial; a branch, for Tony's buy.
    **Kant implications, both ways, spelled out:** "I'd rather have written ...; kant lacks ...; it would also simplify ...".
    Reported, never built. They collect in `docs/languageGaps.md` (gap, where it helps, Clod's lean); Tony rules which become work.
  - **Every report ends with Clod's own call, one line: PAUSE or CONTINUE, and why in a few words (Tony, standing,
    2026-11-30).** Tony and Clay may override it.
  - **Fixits are to be addressed: Clod fits one or two small ones in as gap fillers EVERY session (Tony, standing,
    2026-12-16 09:48).** The last report of each session names the one or two smallest in Clod's lane he would take next,
    each with one line on why it is small.
  - **Before starting any go order, Clod says in chat which one, in one line: its GO number and title (Tony, 2026-11-27,
    GO 5).** No OK is needed; it tells Tony what the commands scrolling by belong to. Clod says it again when moving from
    one numbered item of an order to the next.
- **`IncantForms/WorkingOn/macros`: Clod changes it too (Tony, 2026-10-29: "you can change macros and probably better you do
  it than me").** It is the shared plan Tony and Clay revise; Clod keeps it current and commits it, saying what changed.
- **Everything else of Tony's (utilities, unitTests, printFamily and the rest): changed as a stroke needs, named in the
  report.**
This widens the tester paragraph below (Clod adds a scaffold, leaves his lines alone) to tester as a whole.

⚠⚠ **THE ROAD TO ONE ROAD IS THE KANT MORNINGS' SPINE, AND IT CARRIES A FREEZE. Tony, standing, 2026-12-23 10:20.** The
steps, their order and the full text are in `IncantForms/WorkingOn/parked`, "THE ROAD TO ONE ROAD"; the road ends when
`incant/grammar` retires. Until Tony says otherwise:
- **Step 7b (Tony, ruled 2026-12-26 11:03): the old C++ jit retires BEFORE `incant/grammar`, by mapping,** row by row, the
  map starting from keep; during step 5 a body handed to the old jit stays on the old road. Step 8 (`incant/grammar` retires) follows it.
- **Step 5's switch (seal 660, 2026-12-27): pROPERTIEs' `oneRoad`, 0 as shipped.** On, an unmarked action body is read on kantGrammar once kantGrammar is loaded and refuses by name if it does not build; the mark `oldRoad`, and a body the old jit takes, keep the old grammar. The measurements are `docs/oneRoadRecon.md` sections 6 and 7.
- ⚠⚠ **DATED 2027-01-02 (SEQ 970; Clay's GO 5): THE SWITCH SHIPS ON.** `incant/setup` reads `oneRoad=1`: an action body with no mark is read on kantGrammar. `oneRoad = 0;` before a body's first call is the way back (oneRoadT's row keeps it running); the mark `oldRoad` and the old jit's bodies stay. A new body takes no `newRoad` mark and a new fixture no old-road twin row. A print format covers the one item after it (Tony, 2027-01-02). `docs/oneRoadRecon.md` section 19.
- **No new cure on the old road.** A fix lands on the new road; the old road is left as it reads, unless it crashes a row
  the fleet needs. **No new old-road twin rows.**
- **Old-jit fixits retire by mapping only**, no cures.
- **Native-coverage work and new kant gap fillers are parked**, not dropped (SORT, flags to attributes, the collector's
  next stroke, the operator-names census).
- **Design (the book, theBar) builds nothing** unless a Skill trial finds a defect, as truth and lastREF did.
- Forms afternoons go on, written the new road's way.

⚠⚠ **TESTER IS CLOD'S; `IncantForms/WorkingOn/scratch` IS TONY'S. Tony, standing, 2026-11-30.** Clod works in tester and
Tony reads it to see what is in the works; Tony works in scratch and Clod reads it. **Neither writes in the other's
file.** Both stay tracked and commit with routine work (scratch under Tony's name, as his other WIP does); a failing
line in scratch is not a finding unless Tony asks. Where a paragraph below says tester is shared, or that Tony marks
lines in it for Clod, read it as dated: it was true until this ruling.

⚠⚠ **`IncantForms/WorkingOn/chati` IS CHATI'S DRIVER, THE COUNTERPART OF scratch. Tony, ruled 2026-12-12 16:54.** It runs `IncantForms/WorkingOn/tutorial`, which stays the incantation that defines the form. **Chati owns chati: nobody else writes in it** (Clod created it once, on the order). It commits with the IncantForms WIP in each kitchen pass. Any engine defect Chati hits becomes a fixit in Clod's lane. No formsPop rows for it yet.

⚠⚠ **`IncantForms/WorkingOn/tester` IS TRACKED, IT COMMITS WITH ROUTINE WORK, AND CLOD MAY
WRITE IN IT. Tony, 2026-09-22: "tester can be committed when you are committing."** This
**reverses SEQ 105 R4 (2026-09-01)**, which gitignored it; the ignore entry is **removed**, not
commented, because an ignore line and a rule that the file commits cannot both be true.
~~It is gitignored because it "will change randomly depending on what I am testing", the same
move as `incant++`.~~
⚠ **WHAT SURVIVES THE REVERSAL is the reason it was worth reading, and tracking makes it
stronger: LOOK IN ON IT WHEN IT CHANGES, because it is the cheapest signal of what Tony is
working on, and he will answer questions about it.** Tracked, that signal is in the history
rather than only on disk.
⚠ **AND CLOD WRITES IN IT NOW, under standing authorization (Clay, SEQ 192): the scaffold for a
specimen goes in `tester`, written the way Tony runs it in Xcode. Add rules and a driver; leave
his existing driver lines and declarations alone.** He marks the lines he is done with — the
2026-09-22 file carried `// Clod you can replace the following two lines as needed` — and that
marker is the invitation, not a general licence over the file.
⚠⚠ **AND IT MAY BE COMMITTED BETWEEN EDITS; A FAILING `tester` LINE IS NOT A FINDING UNLESS TONY ASKS (Tony, 2026-10-08,
SEQ 323).** Commit it in whatever state it is in; do not report its broken lines.
⚠ **SO `incant++` IS THE ONLY SCRATCH FILE LEFT**, which is the 2026-09-16 ruling with its one
remaining exception removed.
⚠⚠ **`IncantForms/WorkingOn/parser` COMMITS WITH ROUTINE WORK, WIP OR NOT — AND IS NEVER LEFT
DIRTY ACROSS A SEAL (Tony, 2026-09-05).** It stays tracked; it is WIP with an end date, not a
scratch pad. **"WIP" describes its CONTENT, not its git status.** Same standing rule
`groups.ext` already has, and Clod commits it under the standing permission without asking.

⚠ **THE SIMPLIFICATION IS THE POINT — THIS RETIRES THREE THINGS RATHER THAN ADDING A FOURTH.**
Gone with it: any dispatch clause of the form *"do not touch a dirty file"* (there will not be
one); H8's stash-or-ask question **for this file** (a committed WIP is just history, and H8's
quarantine clause is for dirt nobody can explain); and every seal line reading *"both repos
clean **but for** Tony's WIP"*. **The tree is now simply clean, or it is a finding** — no
exception left in the baseline, which is exactly what the 2026-09-02 retirement of the
two-named-files clause bought for its predecessors. ⚠ **An exception in a baseline is the thing
nobody re-examines.**

⚠ **IT DOES NOT EXTEND TO ITS NEIGHBOURS, and the distinction is what the rule turns on:**
`incant++` is a scratchpad and stays **untracked and gitignored**. `parser` is work with an end
date. Scratch stays out of git; unfinished work goes in.
⚠ **`tester` WAS NAMED HERE AS UNTRACKED AND IS NOT ANY MORE** — Tony tracked it again on
2026-09-22, so the population of this sentence is **one file**. Struck rather than rewritten,
because the reasoning it shared with `incant++` is what the reversal had to overcome: a file that
churns by design is a standing exception in the cleanliness instrument, and Tony ruled the churn
acceptable rather than the exception.

⚠⚠ **`WorkingOn/` IS NOT SCRATCH. `incant++` IS THE ONLY SCRATCH FILE. Tony, 2026-09-16, and it
narrows the sentence directly above.** Everything else under `IncantForms/WorkingOn/` is work —
unfinished, changing daily, but work — and it belongs in git. Read *"scratch stays out"* as a rule
about **one file**, not about a directory.

⚠⚠ **AND THE OPERATIVE HALF, WHICH IS ABOUT CLOD'S HANDS: AN UNTRACKED FILE OF TONY'S IS COMMITTED
UNDER HIS NAME IN THE KITCHEN PASS. NO STASH, NO H8, AND IT IS NOT A FINDING.** H8's quarantine
clause is for dirt that **nobody can account for** — it was never about dirt whose author is
obvious. A new file sitting in Tony's own working directory, with today's date on it, is accounted
for by where it is.

⚠ **THE SENTENCE TO KEEP: OWNERSHIP IN THE LEDGER IS BOOKKEEPING, NOT A FINDING.** A ledger like
`docs/minionModel.md` §6b exists so a commit message can name hunks correctly — it is **not a
manifest that a file has to appear on to be legitimate**, and a file's absence from it says only
that it arrived after the ledger was written. **Committing it and flagging it are two different
acts, and only the first is owed.**
⚠ **Paid for on the day the rule was written:** `IncantForms/WorkingOn/forms` (since 2026-11-11 `Topics/forms`) — Tony's notes on
form attributes, created that morning, sibling of the already-tracked `docs` — was committed
correctly and then **raised as something for Tony to rule on**. The commit was right; the flag was
noise, and noise in a report is how the signals in it get discounted.

⚠⚠ **`IncantForms/` IS WIP THAT COMMITS — THE WHOLE TREE, NOT JUST `WorkingOn/`. Tony, ruled
2026-09-17, and it widens the two rules directly above.** Everything under `IncantForms/` is work
in progress and it **commits under Tony's name in every kitchen pass**, exactly as `WorkingOn/`
does. So a dirty form file is never an H8 question and never a decision for Clod to guess at — it
is a hunk to name in the commit message. ⚠ **Its first application is the one to remember:**
`initFORMs` gone from `incant/utilities` was read as a decision needing a verdict; it was a commit.

⚠⚠ **BARE IS THE DEFAULT STATE. NO DIRECTIVES ARE IN PLACE UNLESS TONY SAYS SO. Tony, ruled
2026-09-17.** Before any commit, and **before any number**, if a directives build is in place Clod
**retoks bare** — no ruling needed, no permission asked, and **a one-line note in the report that
he did so**. This is bear-trap #23's fork settled from the other end: that entry tells you how to
turn instrumentation ON and this one says what the tree's resting state is.

⚠⚠ **A RENAME OR DELETION SWEEP COVERS THE GITIGNORED DIRECTIVE FILES, NOT ONLY TRACKED SOURCE. Tony, standing,
2026-10-03 (SEQ 284 R2).** `groupDirectives` (and any kin -- a directives file passed to `tok`) is gitignored, so a
sweep driven by `git grep` or by the tracked tree never sees it. **Each sweep's report says the directive files were
grepped.** Paid for: `RuleStuff.rule` became `owner` (`df520b0`, 2026-09-30) and was then deleted (stroke 5.6), and
twelve directive bodies still read `rule.debugged`. tok parses a directive body in its target's scope
(`Tokf/Directive.twk:42`), so the name failed to resolve and **every parse-debugging directive was silently dropped**:
`parseDirective: failed for <method> <anchor>` on stdout, exit 0, extern canary unmoved.

⚠⚠ **A STATEMENT RESPELL CAN SILENTLY ORPHAN A DIRECTIVE ANCHOR -- `genLadder/dirCheck.sh` RUNS AT SHUTDOWN SEALS; EVERY
STROKE REPORT CARRIES AN ANCHOR LINE. Tony, 2026-10-29 (SEQ 455 R2), replacing SEQ 304 R1's every-seal rule of 2026-10-05.**
The line reads *"functions touched that carry directive anchors: ..."* or *"none"*, found by grepping `Directives/` for each
touched function's name, and **a touched anchor is re-aimed in the stroke that touched it.** The rest stands as SEQ 304 R1 wrote it: tok matches a directive's anchor as a PREFIX of a statement's source text, and a
miss injects nothing at exit 0 with no word; a statement moved into a `-% %-` passthrough can never be an anchor. Paid
for: three anchors went dark with strokes 1.2c/1.2d (`parse fireLabelMethod`, `parse "if !checkInput"`, `exitFromParse
fireLabelMethod`) and were found only by SEQ 303's verify step. **The script runs each directive ALONE** -- armed in a
scratch copy if it is parked, never in the real file -- against a bare build, names every one that injects nothing
(DARK), and retoks the tree bare (byte-identical, checked) before any number. An ARMED dark directive fails the run; a
parked one is named and does not. A stroke that respells an anchored statement re-aims the anchor in the same stroke.

⚠⚠ **TONY TELLS CLOD WHEN HE INSERTS DIRECTIVES — AND HE MAY FORGET AFTER OFFLINE WORK.** When
Clod finds an instrumented `.mm` he was not told about, he **says so plainly** — that is the fuss
Tony asked for — **retoks bare, and carries on.** ⚠ **It is BOOKKEEPING, NOT A FINDING**, the same
distinction the ownership sentence above draws: saying it and stopping over it are two different
acts, and only the first is owed. The detector is a `.mm` that moved with no `.twk` behind it.

⚠⚠ **AN ABSENCE IS EVIDENCE ONLY WHEN THE POPULATION WAS THE WHOLE TREE. Tony, ruled 2026-09-17
after FIVE SIGHTINGS IN ONE DAY, every one of them the same move: a search that could not have
contained the answer, read as proof the answer does not exist.**

| the absence | the population it was read from | what it actually was |
|---|---|---|
| *"the grammar's `^` never reaches the scan term"* (F-82) | a probe printing only terms with `overTo` set — **`dtext` was never in it** | the `^` takes; nine spellings then "confirmed" a conclusion the probe could not support |
| *"four fixtures have inert `parser(…)` calls"* | a **filename** grep | two of the four matched in PROSE — a comment and a `cerr` string |
| *"`anyOrNumT`'s `parser(…)` is an unresolved no-op"* | the live registry only | it **defines its own `parser`**; it is a frozen copy, by design |
| *"F-62's cure is only in trigDO's copy"* | looking for trigDO's inline `setParse` line | the shared copy cures it **differently** — `setParse` outside the redirect, both exits restore |
| *"generateParse destroys `list`'s action"* | a before/after that never checked **which rule** ran | `generateParse` never reached `list` at all |

⚠ **THE COMMON SHAPE IS NOT CARELESSNESS — EVERY ONE WAS A REASONABLE SEARCH.** What each lacked
was the sentence *"and this search would have found it if it were there."* That is the rule:
**before an absence becomes a finding, say out loud what population was searched and why the
answer would have been in it.** Bear-trap #19's corollary said the cause often sits in a file the
narrowing never looked at; this is its constructive half, and it is cheap — one sentence at
writing time, and it is the sentence none of the five had.

⚠ **AND THE TELL IS A CONFIRMING SWEEP.** Three of the five were followed by extra work that
agreed — nine grammar spellings, a census, a second grep. **A sweep inside a wrong population
returns unanimity, and unanimity reads exactly like proof.** When a search comes back clean,
distrust it in proportion to how clean it came back.

⚠⚠ **A CENSUS OF A STRUCT FIELD INCLUDES EVERY WHOLE-STRUCT COPY OF THAT STRUCT. A NAME GREP CANNOT
FIND THEM. Clay, SEQ 253 R4, 2026-10-02.** `*rStuff = *grup.rStuff` writes every field of a RuleStuff
and names none of them. The parentStuff census (objectModelRecon.md §24) grepped every line naming the
field across all three repos and reported a complete writer list. The GroupItem copy constructor
(`GroupItem.twk:51`) was not on it, and it was the last writer of **all 5,820** leaf-exit
disagreements. A last-writer tap found it, not the grep. **So a field census runs two searches: the
field's name, and every `*x = *y` (and `memcpy`, and copy constructor) on its struct.** The second
population for RuleStuff is two sites: `GroupItem.twk:51` and `RuleStuff.twk:61`.

⚠⚠ **BISECTS RUN IN A CLONE OUTSIDE DROPBOX. Standing, 2026-09-23 (Tony, via the jitter
dispatch).** Paid for the same day: an in-place bisect of 08-21..09-02 made git OVERWRITE and then
DELETE `groupDirectives` and `IncantForms/WorkingOn/incant++` — ignored now, tracked before
`f702489` — and raced Dropbox sync into "conflicted copy" debris under `minionWork/`. Restored from
Time Machine. **Git overwrites an ignored file without warning when a checkout needs its path.**
Before ANY build of an older commit, list what it tracks that HEAD ignores:
`comm -23 <(git ls-tree -r --name-only <old> | sort) <(git ls-tree -r --name-only HEAD | sort) | git check-ignore --stdin`.
⚠ **THE CLONE RECIPE, paid for 2026-09-25 (dating `nullAccessorDeref`):** clone ALL THREE repos at one
date -- Groups, `InProcess/TOK`, and the support repo, whose top level is `data/support`, NOT
`InProcess/Include` (Include, Frame and KeyTable are symlinks into it). **`TOK.xcodeproj` carries ~50
ABSOLUTE `/Users/anthony/Dropbox/data/InProcess/...` paths**, so a plain clone build compiles old `.mm`
against TODAY's headers -- rewrite them in the clone's `project.pbxproj` to the clone root. Link
`Parse` and `Tokf` (separate repos, header paths only) live, and say so. **Build from the committed
`.mm`; do not retok** -- `GroupRules.twk` includes the `.rtn` files by absolute live path, so a retok
in the clone reads the live tree. Run fixtures from INSIDE the clone's Groups (setup loads by relative
path), with a `-derivedDataPath` per clone, and check the build log for live Groups paths (want 0).

⚠⚠ **A FIXTURE NAMED BY A SCRIPT OR A TAP MUST EXIST, AND ITS ABSENCE FAILS BY NAME. Standing, 2026-10-04 (SEQ 291
R1b).** The phantom `incant/oneTest` (the real file is `incant/pop/oneTest`) ran nothing three times: F-O28 (09-28), and
the coverage taps of SEQ 183 and SEQ 184. The binary exits 2 with `getFile: could not open file`, and every one of
those runs threw the exit status away. **The checklist scripts** (`pop.sh`, `jitLadder/ladder.sh`, `decodePop.sh`,
`ddPop.sh`, `printPop.sh`, `formsPop.sh` since 2026-11-07) resolve every fixture through `ip()`, which now prints `FAIL fixture MISSING: <name>` and
leaves a marker that fails the script at its foot (H7: a pop.sh copy pointed at a missing name went red by name).
**An ad-hoc tap** resolves its fixtures the same way or checks `[ -f ]` first, and keeps each run's exit status.

⚠⚠ **THE RELEVANCE GATE. Tony, standing, 2026-10-04.** A measurement that raises a worry is not acted on until it
answers, in order:
1. **Which fleet row failed because of it?** If one did, it is a defect -- proceed.
2. **If none: is there a behaviour someone relies on that no row pins?** If so, the cure is a fixture first.
3. **If neither: report it as context, not a finding.** No fix, no STOP.

**Redesign strokes are driven by the target, not by worries; their measurements check safety, not motive.** Paid for
the same day: SEQ 189's stop on kount's old-road cross-talk (100 reads, 0 decisions, no row red) cost a ruling round
and a further tap (SEQ 190) before 1.2b built exactly as it would have. Under the gate it was context.

⚠⚠ **COMMIT THE FIX BEFORE RUNNING ITS H7. Standing, 2026-10-04 (SEQ 293 R3).** The H7 is undone by restoring from
git, so the fix must already be in git: then undoing the H7 can only put the fix back. Paid for in SEQ 188: a
`git checkout GroupItem.twk` meant to remove the H7 restored the COMMITTED file, which predated the uncommitted fix,
and wiped the fix too; only the md5 check against the pre-H7 file caught it. The md5 check stays as well.

⚠⚠ **NO `git stash`. USE A BRANCH OR A COMMIT INSTEAD. Tony, guardrail of 2026-09-28, restated standing 2026-10-03
(SEQ 288 R4).** A stash is an unnamed side-store that any later `stash pop` can bring back into the wrong tree. Paid
for on 2026-10-03: a mistyped `git stash -q push` failed silently, and the `stash pop` meant for it applied the
09-23 bisect-debris stash instead, with conflicts, and Dropbox re-synced the debris once after the undo. To park
work while switching, commit it on a branch; to carry an uncommitted file across a checkout, copy it to the
scratchpad. The stash list is Tony's to rule on, never Clod's to pop or drop.

⚠⚠ **KILL ONLY BY A PROCESS ID YOU HAVE READ FIRST, NEVER BY NAME PATTERN. Standing, 2026-10-02 (SEQ 268 R4).**
Paid for that day: `pkill -f 'cat'`, aimed at one hung `cat`, matched "Appli**cat**ions" in every app path and killed
Tony's Xcode, Claude app, Stickies and the main Dropbox app mid-session. `pgrep -fl` first, read the line, then
`kill <PID>`; for a hung background task, stop the task itself. After any stray kill, check that Dropbox's main process
is running (`pgrep -lf 'Dropbox.app/Contents/MacOS/Dropbox'`).

⚠ **FIXIT CITIZENS ARE NOT CLOD'S TO MINT (Rule F2, Tony, 2026-09-01).** A finding goes in the
**seal**; whether it becomes a citizen in `incant/fixits/` is Tony's or Clay's ruling. Clod may
always add a **fleet row** — that is where a measurement belongs — and should, rather than reaching
for a citizen.

**Standing permissions**: Clod changes any code in source directories
without asking. Trivial repo operations (commits, pushes for routine
work) happen at Clod's discretion; flag non-trivial or uncertain
situations before acting. Same commit-and-push freedom — no
verification round-trip on routine work.

**Resurrection-reader standard**: this file (and the bible, TODO, HWF, all
project `.md` files) must read clean to fresh-Claude tomorrow with no
memory of today. See bible's Working Relationship section for the full
statement.

### Dispatches (standing rules; the walkie-talkie retired 2026-11-09, SEQ 570 R3)

**Dispatches arrive PASTED into the session, and are recorded in commits and seals** -- the practice since SEQ 429,
ruled 2026-11-09 (SEQ 570 R3). `ipc/clay-to-clod.md` and `ipc/clod-to-clay.md` are **retired and deleted**; the last
commit that holds them is `76e547e9`, so a citation of the form *"clod-to-clay SEQ n"* in a dated record resolves there.
`docs/walkieTalkie.md` was kept as history until 2026-11-11, then retired (git 2144dde6). ~~The STATUS header, `grep -H '^STATUS:' ipc/*.md`, and polling the file~~ are
retired with them. **When the dispatch leaves SEQ to Clod, Clod assigns the next number and the seal says so.**
⚠ The other files under `ipc/` (the forms, skip and support minion channels) are not named by that ruling and stay.

⚠⚠ **BEFORE A REPORT, CHECK THE "Instructions parked" SECTION (in `IncantForms/WorkingOn/parked` since 2026-11-29; in incant++ before). Tony, standing, 2026-11-22 (forwarded from Clay).**
If more than one dispatch is parked there, the report ends with one line: which one Clod would take on next, and why.
Naming one is not acting on it: a parked dispatch is still a draft until Tony forwards it.

⚠⚠ **"PUT IT ON THE DOCKET" MEANS FOUR THINGS. Tony, standing, ruled 2026-11-28 (16:13, on SEQ 807's proposal; Clay's GO 3).**
(a) One line in the plan of the topic file it belongs to, marked DOCKETED, not ruled, not built, with Tony's date.
(b) The shared page's DOCKETED line names it and points at that line.
(c) A note in incant++'s "Clod response", newest first: Tony's words, what Clod knows, what is open. No SEQ, no branch, no build. (Clay trims Clod response; a docketed note that must outlive the trim is kept in `IncantForms/WorkingOn/parked` under Docketed notes, since 2026-11-29.)
(d) It becomes work only when Tony agrees a dispatch for it (Clay then moves it to Go orders).
**A docketed item never interrupts the work in flight.** First use: the typesetting show form (`Topics/typesetting`, plan 9).

⚠⚠ **AN IDEA THAT IS TO BE FITTED IN IS A DOCKET GAP FILLER. Tony, standing, 2026-12-05 08:39.** It is docketed as above and marked a gap filler; when it is taken is decided whenever what to do next is being decided, never ahead of work in flight. First use: saving what the jitter makes (`Topics/kant`, plan).

⚠⚠ **A FORWARDED DISPATCH RULES EXACTLY WHAT ITS `RULINGS` BLOCK SAYS. Tony, standing, 2026-09-28.**
Every dispatch opens with a `RULINGS` block, **one ruling per line**. **Nothing in the body counts as
ruled unless it is listed there**, and `RULINGS: none` means the dispatch rules nothing. Tony edits a
dispatch before forwarding it if he disagrees, so a forwarded block is his word as written. ⚠ **The
failure it closes:** a dispatch whose body said "Rulings (Tony, date)" while its preamble said "if you
agree" -- Clod could not tell ruled from proposed, and had to either guess or stop. A body sentence
that reads like a ruling and is not in the block is a **proposal**; say so rather than act on it.

⚠⚠ **A DISPATCH THAT TOUCHES GRAMMAR NAMES WHICH GRAMMAR THE CHANGE MUST REACH AND WHERE IT MUST WORK (top level, an action body, a form). Tony, standing, 2026-11-06 (SEQ 552 R5).** Action bodies and forms parse on `incant/grammar`, so a change made only in `incant/kantGrammar` can't be reached there. **If a dispatch doesn't say, ask before building.**

See `projectBible.md` (retired 2026-11-11, git 2144dde6) for full glossary, HWF protocol, and ecosystem context.

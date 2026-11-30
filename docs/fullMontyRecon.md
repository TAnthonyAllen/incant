# The full monty: recon (2026-11-18, measure only)

**Goal (Tony, 2026-11-18):** tester (`Start(); show(firstLight);`) runs every action body on kantGrammar, with the kant
jitter on. A mix of native and testOP statements is the first cut; full native coverage comes later. The plan of record is
in `Topics/kant`, Plan. This file is the recon's evidence; nothing in it was built.

## Ten items between today and the goal (as measured)

1. **A body reader for the new road.** `processCode` reads every body through `driveStep` on `grokking/BlocK`, the old
   grammar's BlocK, by a fixed path, on the action's first run. The only new-road door is `compileIn` with
   `rule := KantGrammar["STARt"]`, called by hand per action (fixtures' `nlNew`). Choices named: a per-action mark; a
   per-registry or per-file mark; a global switch with no fallback; a global switch falling back to the old road
   (divergence). RULED: a per-action mark, no fallback (plan step 2).
2. **`string $...$`** does not parse on kantGrammar; the whole body is lost. Fixit `newRoadStringJoin`.
3. **The scope statement `=:argument a b c;`** (old grammar ScopeValue) does not parse on kantGrammar; the whole body is
   lost. Fixit `newRoadScopeStatement`.
4. **`for x in y; attributes / members`** is refused on the new road ("not built on the new road yet"); the statement is
   dropped. Fixit `newRoadForFilter`.
5. **A dotted read after another print item** (`cerr "a" x.taG "b":;`) is refused ("a list of adjacent operands is not built
   on the new road yet"); a lone dotted item prints. Fixit `newRoadPrintDotItem`.
6. **A file's top level on kantGrammar.** `search reset stack KantGrammar ...` does not change how a file's own statements
   parse (a road-proof print read `[     7 ]`, the old grammar, before and after show). The new road's top level is only
   `FILe("<text>")`. setup, utilities, styles, the form files and show's continuation all parse on the old file driver.
   A campaign; partly Topics/features 36.
7. **`jitter;` crashes tester.** Fixit `jitterCrashTester`, pinned not cured (ruled).
8. **The kant jitter on for every action.** `jitter;` sets `gJitter`, the old C++ JIT. The kant jitter is `kwCompile`
   (incant/kantJitter), called by hand on a new-road action. Turning it on means calling `krResolve` and `kwCompile` at
   the reader's door (plan step 4).
9. **Native coverage**: 16 of 125 top-level statements native on the 17 bodies that build (table below).
10. **New-road bodies answering as the old ones**: unmeasured; the bodies were built and compiled, never run on the new
    road. Plan step 3 does it per body.

## Step 1: tester on the new road

Through `FILe("print \"RP [\" 7 #5d \"]\":; show(firstLight); print \"RP2 [\" 7 #5d \"]\":;")`: both road proofs read
`[ 7 ]` (the new road), show deferred, loaded and drew, nothing refused, exit 0. The PDF equals the old road's byte for
byte once the two things that change every run are blanked: `/CreationDate` and `/ModDate` (to the second) and the
trailer `/ID`. Only that statement ran on the new road; every body and every included file parsed on the old grammar.

## Step 2: the 22 actions tester reaches, and whether each body builds on kantGrammar

Counted with a one-line trace directive in processAction (a directives build, retokked bare after, byte-identical):
22 distinct actions, 134 calls. Each body was driven through `compileIn` with `STARt`, one process each, with a control
(a name with no code refuses).

| action | calls | on kantGrammar | kant jitter, top-level statements native / testOP |
|---|---|---|---|
| resolveLook | 17 | builds; loses 2 (for-filter, dotted print) | 0 / 1 |
| mergeStyles | 16 | builds; loses 3 (2 for-filter, 1 dotted print) | 0 / 3 |
| drawText | 16 | builds clean | 7 / 18 |
| drawImage | 16 | builds clean | 0 / 2 |
| drawFill | 16 | builds clean | 0 / 1 |
| drawBorder | 16 | builds clean | 0 / 1 |
| drawKids | 8 | builds; loses 1 (for-filter) | 0 / 1 |
| frameMembers | 7 | FAILS whole body (=: scope) | -- |
| typeset | 5 | builds clean | 4 / 6 |
| fillDownAcross | 3 | builds; loses 2 (for-filter) | 1 / 5 |
| setLook | 2 | builds clean | 0 / 8 |
| setFrame | 2 | builds; loses 3 (dotted print) | 2 / 17 |
| tsBoxWarn | 1 | builds; loses 1 (for-filter) | 0 / 1 |
| showStage | 1 | builds clean | 0 / 6 |
| showSearch | 1 | builds clean | 0 / 8 |
| showForm | 1 | FAILS whole body (string $...$) | -- |
| showFinish | 1 | FAILS whole body (string $...$) | -- |
| show | 1 | FAILS whole body (string $...$) | -- |
| redrawForm | 1 | builds; loses 1 (dotted print) | 1 / 12 |
| placeForm | 1 | builds clean | 1 / 12 |
| frameWhole | 1 | FAILS whole body (=: scope) | -- |
| drawWalk | 1 | builds clean | 0 / 7 |

By cause: string $...$ 3 bodies; =: scope 2 bodies; for-filter 7 statements in 5 bodies; dotted print item 6 statements
in 4 bodies. A whole-body failure reports only the body's start, so each cause was confirmed on one-statement bodies:
`:%`, `**holder`, `cout`, `:= x["path"]`, `return;` and a lone dotted print item all build.

The native column: each body moved to the new road (`nlNew`'s recipe), then `krResolve` and `kwCompile`, and each
top-level statement's `KnaT` mark read (kantSlotT's `slMarks`). Compiled, not run. Totals: 16 native, 109 testOP.

## Step 4: the jitter today

`jitter;` then tester: show, showFinish, showSearch and showForm report NOT JITTABLE (compile returned -8) and run
interpreted; then the run dies at exit 139, `EXC_BAD_ACCESS` at `opAssign`'s `target->groupBody` with a null target. lldb
shows one frame (its caller is compiled code). The action trace's last entry is showForm, so the dying action is a
compiled one below it, entered without passing the interpreter's door. With utilities included first the run does not
crash (redrawForm, frameMembers, fillDownAcross and placeForm are then not jittable too): the crash is on the bootstrap
path. No statement ran native.

## Step 1 after strokes 1-4 (2026-11-20, seal 514, branch print-dot)

The step 2 census re-run on the same 22 bodies, one process each through `compileIn` with `STARt`, control `zzNoCode`
(refused, "carries no code"). **All 22 build; 16 build clean.** The other 6 lose only old-spelling for-filter statements,
refused by name ("REFUSED FOr a trailing attributes / members"): resolveLook 1, mergeStyles 2, drawKids 1, frameMembers 3,
fillDownAcross 2, tsBoxWarn 1 -- **10 statements, 7 members and 3 attributes.** frameMembers' three were not in the step 2
count above because its whole body failed then (=: scope, stroke 2). Ruled (Tony, 2026-11-20): they respell at step 2.

## Step 3, what group 1 found (2026-11-27, SEQ 796-799)

Group 1 (drawFill, drawBorder, drawImage) stopped on two things the recon above could not see, because it built the
bodies and never ran them.
- `*held["name"]` crashed on the new road (drawImage). Cured and bought: a star binds to the name before a subscript
  (seal 555, incant/pop/starSubT).
- A mark in utilities needs kantGrammar wherever utilities draws, under show or not, and kantGrammar loaded twice
  crashed. Cured on branch kantgrammar-once: kantGrammar's first line leaves the file when it is already loaded, and
  utilities includes it (incant/pop/kgOnceT).
Measured with drawFill and drawBorder marked: tester's firstLight PDF equals the old road's byte for byte.

## Tony's idea for the LATER step: one grammar loaded, never both (2026-11-27; recorded, not ruled, not built)

The search list names a holder, `Grammar`, set by the user (`Grammar := Grokking;` or `Grammar := KantGrammar;`), and
kantGrammar carries its own copies of the leaf rules it borrows today, with their C++ methods and no kant actions.
- Blocked until every body and every file's top level run on kantGrammar.
- The precedent to read first: rung 1's failed copy (2026-10-27).
- A later measurement, not now: tester with only kantGrammar loaded, on a scratch copy, to see how far it gets.
- What it would save, measured 2026-11-27: loading kantGrammar beside the old grammar costs about 0.03 s a process.

## Group 7, read-only (2026-11-30, SEQ 813; nothing marked, nothing built)

The five: show, showStage, showSearch, showFinish (incant/setup) and showForm (incant/utilities). Measured in two scratch
clones outside Dropbox, on the fleet binary; the live tree was not changed.

**1. Do they build on kantGrammar.** Through `compileIn` with `STARt`, one process each, search list
`KantGrammar Grokking Utilities`, control `zzNoCode` refused ("carries no code"): **all five build clean.** The helpers
show calls build too, three of them losing one old-spelling filtered loop each (`for grup in argument; attributes`):
showAddRegs, showCheckFiles, showLoadFiles. showNow and showPathRoot build clean.

**2. Do they run, marked, through the real door** (show(firstLight), `INCANT_NEWROAD_CALLS` armed; PDF blanked as formsPop does):

| marked | utilities included before show | tester's shape, `Start(); show(firstLight);` |
|---|---|---|
| showForm alone | runs new road, 1 call; PDF = old road's, byte for byte; stdout and stderr unchanged | the same |
| show, showSearch, showStage | run new road, 1 call each; PDF the same bytes | show refused: KantGrammar's STARt is not loaded |
| showSearch alone, or showStage alone | refused: `REFUSED makeInstruct -- a call to a name with nothing to call`; nothing drawn | -- |
| showFinish | **exit 139** at `if sfHas == 1; *sfShow(*sfF);` after `opCallTest: sfShowhas no method` | -- |

- **showFinish: a call through a local holder does not reach the action on the new road.** `sfShow := Utilities["showForm"];`
  then `*sfShow(*sfF)` ends at exit 139; `sfShow(*sfF)` says "has no method" and draws nothing; a declared holder does
  the same either way; `Utilities["showForm"](*sfF)` does not build ("a keyword inside an expression"). showNow has the
  same spelling (`*snF(argument)`). This is pending ruling 1 (what a call through a holder means).
- **The first new-road body a process builds must be built where Utilities is reachable** (on the search list, or the
  current registry). kantGrammar's own actions call makeInstruct, which lives in Utilities, and bind it when they are
  first built. Built first under show (after include(utilities) the current registry is Utilities) everything after
  works; built first in showStage or showSearch, makeInstruct is nothing and stays nothing for the process. This is fixit
  newRoadBodyNeedsUtilities, and it is why "showSearch alone" fails where "show, showSearch, showStage" works.

**3. Before marking (holder, subscript, bare accessor, filtered loop).**
- Bare accessor: none in the five (read from the text: every accessor has a name before its dot).
- Filtered loop: none in the five (text). The three helpers above have one each.
- Subscript on a declared holder: none in the five. Measured with isGrouP after a show: showReq 0 and showPath 0 (plain
  fields; showForm subscripts both); showSearchKeep, showSearchUse, showFilesUse, showFormNow, showSaved 1 (holders:
  written with := or starred as an argument, never subscripted or called in the five); showPending 0.
- Call through a holder: showFinish, above (a local, not a declared one). The other four call actions and commands by name.

**4. The setup question, measured.**
- **(a) setup includes kantGrammar.** As the files stand it does not load: kantGrammar's first line is a top-level
  `if ...; bail();` and its foot a top-level `+%`, and setup is read before Start, where only commands run
  (`RunRulE: expected a method not if`); the file is abandoned and KantGrammar is not there. A scratch shape that does load:
  setup includes a copy without those two lines, and kantGrammar's guard asks `registries["KantGrammar"]`. With that,
  and no new mark: tester's PDF unchanged; **pop.sh 3 rows move** (kgOnceT, newRoadMarkNoKgT, and the refused-bodies
  foot row for nk.e nkGood), **formsPop 2 rows** (envT EN-1 and EN-6); all five are rows about the loaded mark or about
  kantGrammar being absent; no drawing row moves. With the marks on four (not showFinish): `Start(); show(firstLight);`
  still refuses show on makeInstruct; with `search Utilities;` or `register(Utilities);` before the show all four run
  new road and the PDF is the same bytes. Tony's one-grammar idea: (a) is the other direction until the old grammar
  retires -- both grammars in every process, where today only a process that loads utilities has both.
- **(b) the marks wait.** A mark set at run time works (an action at utilities' foot adding a `newRoad` attribute): with
  utilities included first, show, showSearch, showStage and showForm run new road, PDF the same. In tester's shape
  show's first call is already built on the old road before utilities loads, and stays old for the process; showStage,
  the first new-road body built, is refused on makeInstruct (Utilities not reachable there), with or without a search line.
- **(c) a third: cure what (a) and (b) both stop on.** kantGrammar's helpers (makeInstruct and its kin) reached by
  the grammar's actions without the caller's search list. Not designed here. With it, (b) needs nothing in setup, and
  (a) needs only the load.

**5. The 22 is out of date.** A debugger trace of show(firstLight) today (a breakpoint on the call witness, no build)
shows 17 unmarked bodies the 2026-11-18 census did not have, beyond the five: pourPlan 16, pourContrast 16, cpBars 7,
cpCards 7, drawOver 7, fitHeight 2, setLookByName 2, cardsPick 2, selectionPick 2, describePick 2, popupEachOn 2,
showAddRegs 2, lookFirst 1, tsLookFind 1, showCheckFiles 1, showLoadFiles 1, showPathRoot 1 (and showNow when the form
is already loaded). Seven of them have a filtered loop to respell (pourPlan, cpBars, cpCards, lookFirst, and the three
show helpers). None was built or run on the new road here except the five helpers in item 1.

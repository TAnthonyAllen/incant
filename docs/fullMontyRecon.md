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

**5. The 22 is out of date: the count is 39.** A debugger trace of show(firstLight) today (a breakpoint on the call witness, no build)
shows 17 unmarked bodies the 2026-11-18 census did not have, beyond the five: pourPlan 16, pourContrast 16, cpBars 7,
cpCards 7, drawOver 7, fitHeight 2, setLookByName 2, cardsPick 2, selectionPick 2, describePick 2, popupEachOn 2,
showAddRegs 2, lookFirst 1, tsLookFind 1, showCheckFiles 1, showLoadFiles 1, showPathRoot 1 (and showNow when the form
is already loaded). Seven of them have a filtered loop to respell (pourPlan, cpBars, cpCards, lookFirst, and the three
show helpers). None was built or run on the new road here except the five helpers in item 1.

## Group 7a and the design of (c) (2026-11-30, SEQ 814)

Ruled by Tony, 2026-11-30: group 7 is split in three (7a showForm; 7b show, showSearch, showStage; 7c showFinish and
showNow); the setup question is (c), cure what (a) and (b) both stop on; on the new road `*h(x)` calls what is held now
and a bare `h(x)` refuses by name, its cure its own order. 7a is on branch monty-group7a for the buy (its rows:
genLadder/formsPop.sh, "group 7a").

### The design of (c): fixit newRoadBodyNeedsUtilities (read-only; measured in a scratch clone on the fleet binary; nothing built)

**1. What kantGrammar's actions bind.** By text, 17 of the 18 coded actions in the KantGrammar define name one or more of
four things outside their own registry, and nothing else that is not in incant/setup (always loaded):

| name | what | lives | used by |
|---|---|---|---|
| makeInstruct | action | defined in incant/kantGrammar, under `registry(Utilities)` | STARt, SHORTCUt, OPERATOr, SEARCh, DEBUg, SCOPEVALUe, SCOPEXp, BLOCk |
| makePrint | action | the same | PRINt, CERr, COUt, STRINGXp |
| refusalSaid | field | the same | INVOKEr, STARt, LOOPRESTRICt, FORWORd, OPERATOr, TOPSTATEMENt, EXPRESSIOn |
| bodyRefused | field | the same | STARt; and C++ reads it from the Utilities registry by name (GroupActions.rtn, the mark's reader) |

Each action binds them when it is first built, which is when its rule first fires, with whatever the caller of that
first new-road build can reach. A call that misses refuses by name (makeInstruct, makePrint: the refusal seen). A FIELD
that misses becomes a fresh local, silently (bear-trap 39): refusalSaid and bodyRefused would then be one local per
action, and a refused statement would no longer refuse its body. Expected from the rule, NOT measured.
Other users of the four names: pop.sh (rows), ruleIfT, IncantForms/WorkingOn/skipperReproGrammar, macros (prose).

**2. Can the four live with kantGrammar itself (Clay's question).** They already are defined in its file; they sit in a
registry named Utilities, which kantGrammar's own `registry(Utilities)` line creates when it is not there (measured:
with only kantGrammar loaded, the Utilities registry exists). So the file depends on no other file. What it depends on
is the caller's reach at the first build.
- **Moved into the KantGrammar registry: no.** Measured: with the four in KantGrammar's own define, montyNewT (Utilities
  searched) refuses on makeInstruct at the first marked body. A rule's action does not see its own registry when it is
  built (SEQ 494's finding, measured again).
- **The cheapest cure seen: kantGrammar binds its own actions at its own foot.** A warm-up: at the foot, with the current
  registry set to Utilities, one compileIn through STARt of a throwaway body that uses every construct, so all the
  actions are built there and bind the four once. kant only, no C++, on today's binary. Measured with a warm-up that
  covers 15 of the 17 (not SEARCh, not DEBUg): the fixit's repro runs all five bodies (today five refusals); montyNewT's
  PDF is unchanged; "showSearch alone" no longer depends on who built first.
  **What the fleet feels (clone, both suites): formsPop unmoved (640); pop.sh five rows.** Three go red (chanT
  ARGCHANNEL, jitRefuseFlagT JRS-F, prefixOpT PX-49) and setFlagTopT's two banked red rows go green. All five are one
  family: the warm-up is an action call at a file's foot, and a call at a foot primes lastREF (SEQ 726; it is why the
  feet mark loadedFiles with no call, and it hides fixits setFlagTopLevel and jitSetFlagTemp). So the warm-up is not
  free: it wants those five rows re-read, or the `:.` cure (docketed 2026-11-21) first.
- **Others, not measured.** (i) An action's body is built with its own registry searched (C++, the reader): then the four
  move into KantGrammar and the answer to Clay's question is yes; it changes what every action body can reach, the whole
  fleet would need reading. (ii) Qualified reach in the 17 actions (`KantGrammar["makeInstruct"]` through a holder,
  about 30 sites): kant only, heavy, and the fields become starred holder writes. (iii) A search line in each action:
  by F-164 it runs at the build and stays on the caller's search list, so every new-road caller would gain Utilities.

**3. Under the warm-up, what tester's shape needs for 7b.** Measured (warm-up, and the marks set at kantGrammar's foot
by an action adding the `newRoad` attribute to show, showSearch, showStage):

| driver | show | showSearch | showStage | showForm | PDF |
|---|---|---|---|---|---|
| `Start(); show(firstLight);` | old road | new, 1 | new, 1 | new, 1 | the same bytes |
| the same, two shows | old road both times | new, 2 | new, 1 | new, 2 | the same bytes |
| `Start(); include(utilities); show(firstLight);` | new, 1 | new, 1 | new, 1 | new, 1 | the same bytes |

- kantGrammar is loaded by utilities, as today; nothing loads it from setup (setup is read before Start and cannot run
  kantGrammar's guard, foot or warm-up). The marks on setup's bodies cannot be written in setup (a static mark refuses
  show wherever kantGrammar is not loaded: every Start-only file that shows); kantGrammar's foot sets them.
- **show's own first call stays on the old road in a Start-only file**: it is the bootstrap, built before anything is
  loaded, and a built body is not rebuilt. It is new-road only where utilities (or kantGrammar) is included before the
  first show. Whether tester should include utilities first, or show stays the one old-road body until a file's top
  level runs on kantGrammar, is Tony's.
- One grammar: the warm-up makes kantGrammar bind itself whoever includes it, which the one-grammar idea needs anyway
  (kantGrammar loaded alone). It does not load both grammars anywhere they are not loaded today.

**4. The 17 bodies the census did not have: groups proposed (8 on).** Counts are calls in show(firstLight). A filtered
loop to respell is marked (loop). Not read yet for any of them: bare accessors, holders.

| group | bodies |
|---|---|
| 7b, with show, showSearch, showStage | showAddRegs 2 (loop), showCheckFiles 1 (loop), showLoadFiles 1 (loop): setup's helpers, the same cure |
| 7c, with showFinish | showNow (reached when the form is already loaded) |
| 8, the layout helpers setFrame calls | pourPlan 16 (loop), pourContrast 16, fitHeight 2 |
| 9, the look helpers | setLookByName 2, lookFirst 1 (loop), tsLookFind 1 |
| 10, the picks | cardsPick 2, cpBars 7 (loop), cpCards 7 (loop), selectionPick 2, describePick 2, popupEachOn 2 |
| 11, the small two | drawOver 7, showPathRoot 1 |

The seven with a filtered loop: pourPlan, cpBars, cpCards, lookFirst, showAddRegs, showCheckFiles, showLoadFiles.
The count: 22 (2026-11-18) + 17 = 39 bodies, 40 with showNow; 17 marked on trunk, 18 with 7a.

**5. Proposed as its own try-and-buy (not started): the warm-up.** Branch; kantGrammar's foot builds a warm-up body
covering all 17 actions (SEARCh and DEBUg included). Rows: the fixit's repro retired by mapping (five bodies run with
only their own registry searched); a refused statement still refuses its body there (refusalSaid and bodyRefused bound:
the silent half); a completeness row that fails when an action is added and the warm-up does not reach it; H7 with the
warm-up call removed. Stop first on the five lastREF rows above: they want Tony's word (re-pin by sentence, or the `:.`
cure first).

## The warm-up, measured (2026-11-30 afternoon, SEQ 816; scratch clone, fleet binary; NOT built, stopped on chanT)

GO 1's item 1, answered yes: a foot can leave lastREF as it found it. `kgKeep := *lastREF;` before the call and
`lastREF := *kgKeep;` after put it back, whether it held a field or nothing (lastRefOf reads (null) before the include
and after it; with a field held, the same field after). `clear(lastREF)` does not do it: it clears what is held.

The warm-up is a different shape from SEQ 814's. It fires nothing: it builds each body directly, with compileIn on the
old road (owner and source the action's CodE, as processCode does for a rule), and attaches the BlocK. Firing cannot
cover the set: LOOPRESTRICt and FORWORd only refuse out loud, and TOPSTATEMENt is reached only from FILe. The loop
walks KantGrammar, so every coded rule is reached by construction (18 built), and it prints nothing.
**Two more bodies must be built there, which SEQ 814's count missed: makeInstruct and makePrint themselves.** They are
plain actions, built at their own first call, and makePrint calls makeInstruct: with only the 18 rule actions built,
a body with a cerr or print line still refused on makeInstruct. With the 20 built: the fixit's five bodies run with only
their own registry searched; a refused statement (`for bogus x in y;`, a trailing `members`) refuses its body and the
next good body runs (refusalSaid and bodyRefused bound: the silent half, measured). The current registry set to
Utilities is enough; a temporary `search Utilities` changed nothing (one variable).

```
registry(Utilities);
define
    kgKeep;
    kgReq owner source result;
    kgBindOne code={
        kgH := argument =< "builtinActoR";
        if kgH.isGrouP == 1;
            kgC := *kgH =< "CodE";
            if kgC.isGrouP == 1;
                kgB := *kgH =< "BlocK";
                if kgB.isGrouP == 0;
                    kgReq.owner  := *kgC;
                    kgReq.source := *kgC;
                    if compileIn(kgReq);
                        kgBlk = kgReq.result;
                        *kgBlk :. noPrinT;
                        argument :. isActioN;
                        *kgH +< *kgBlk;
        };
    kgBindAction code={
        kgAC := argument =< "CodE";
        if kgAC.isGrouP == 1;
            kgReq.owner  := argument;
            kgReq.source := *kgAC;
            if compileIn(kgReq);
                kgBlk = kgReq.result;
                *kgBlk :. noPrinT;
                argument :. isActioN;
                argument +< *kgBlk;
        };
    kgBindAll code={
        kgBindAction(makeInstruct);
        kgBindAction(makePrint);
        for kgR in KantGrammar;
            kgBindOne(*kgR);
        };
    ;
kgKeep := *lastREF;
kgBindAll();
lastREF := *kgKeep;
registry(KantGrammar);
```

**What the fleet reads with it (clone, both suites, whole): formsPop 640, F-149 as banked. pop.sh 4296 green; the FAIL
rows are the bank by name plus ONE: chanT ARGCHANNEL, binds = 74 same = 74 where the row pins 4 / 4.** The other four of
the five read as banked (jitRefuseFlagT JRS-F, prefixOpT PX-49 ok; setFlagTopT's two banked reds still red).
- **chanT's row is not a lastREF row.** It counts every action call a process makes (runAction's bind; the invariant it
  asserts is same = binds, which holds). The warm-up makes 70 calls at the foot of a file chanT includes. Any warm-up
  that calls an action moves it; restoring lastREF cannot help.
- **A sixth sensitivity, found and avoided:** a first draft counted its builds with `n = n + 1`, which left tempField
  holding a value for the rest of the process; sentinelT's two ST-2 rows went red (opRem then hands back the stale
  value). The warm-up above does no arithmetic and those rows read as banked.
- **A warm-up with no action call, tried once, not working, not chased:** the same statements at the foot's top level
  (commands and assignments only; binds stayed 0). Three faults on the first try: `*kgReq.result` refuses at the top
  level, the top-level `for` built nothing, and a top-level `for` itself leaves lastREF moved (it read `return`).

## The warm-up, built (2026-12-01, SEQ 818; branch kant-warmup, for Tony's buy)

Built as measured above, at incant/kantGrammar's foot (the kant in that section, unchanged), under Tony's ruling of
2026-11-30 14:08: chanT's row now asserts same = binds and more than 0, the count unpinned. Fixture incant/pop/warmupT,
twelve rows in pop.sh ("kantGrammar binds itself"). The fixit citizen is in incant/attic, retired by mapping (WU-1 and WU-H7).
- **The coded count is 35, not 18:** 18 rules have their own `code={ }` and 17 more share OPERATOr's by `ruleMethod=`; the
  walk reaches all 35 (one body, built once). WU-3 computes the 35 from the file's text.
- **Three controls, one change each on a scratch copy:** the three call lines out (nothing built, seven bodies refuse on
  makeInstruct; run every time as WU-H7); the lastREF keep and restore out (lastREF reads makePrint after the include);
  refusalSaid's definition renamed (the body holding a refused `for` runs: the silent half).
- **Read on the branch:** pop.sh 4309 green (4297 + 12), FAIL rows the bank by name; the four other named rows as banked
  (JRS-F and PX-49 ok, setFlagTopT's two red); formsPop 644 with F-149; jit ladder passed; printPop, decodePop, ddPop,
  frontier as banked; fixits 33 (34 less this one).

## Group 7b, built (2026-12-02, SEQ 829, assigned by Clod; branch monty-group7b, for Tony's buy)

Clay's GO 1, approved by Tony 16:30 with option (a): tester stays `Start(); show(firstLight);`.

- **The marks.** Six top-level lines at incant/kantGrammar's foot, `pROPERTIEs["show"] +% new("newRoad");` and five more
  (showSearch, showStage, showAddRegs, showCheckFiles, showLoadFiles). No action call, so nothing primes lastREF. The
  helpers take a foot mark the same way as the three measured at SEQ 814. incant/setup writes no mark.
- **The loops: one spelling for both roads.** The three helpers run on the old road wherever kantGrammar is not loaded
  yet (a Start-only show builds showCheckFiles and showLoadFiles before anything is loaded), and on the new road once
  marked. Neither filtered spelling is read by both: the old one is refused on the new road, and
  `for attributes grup in argument;` does not parse on the old one (measured: "showCheckFiles parse failed", the files
  check silently skipped). Respelled to a plain loop with a guard, `xA := *grup.isAttributE; if *xA == 0; continue;`.
  Measured on a list of two attributes and two members: the guard walks the two attributes on both roads; a plain loop
  with no guard walks all four.
- **Calls in show(firstLight), utilities included first:** show 1, showCheckFiles 1, showLoadFiles 1, showStage 1,
  showSearch 1, showAddRegs 2. In tester's shape: show 0, showCheckFiles 0, showLoadFiles 0 (built before the load, old
  road for that process), showStage 1, showSearch 1, showAddRegs 2. A show done twice: 2 2 1 1 2 3.
- **Before marking** (isGrouP after a show): showSearchKeep, showSearchUse, showFilesUse, showFormNow, showSaved are
  holders; loadedFiles, queuedFiles, fILEs, registries, sTASh, FORMs, environment are not. One subscript on a declared
  holder, showAddRegs' `if *showSearchKeep[arN];`, which reads the same on both roads (searchOnceT, and the twin).
- **Rows:** genLadder/formsPop.sh, "group 7b", 23 rows. Seven twins the 7a way (the mark taken off the real body), the
  PDF the same bytes each time; montyStartOnlyT, montyShowTwiceT, montyShowRefuseT and its twin (the three refusals,
  the same lines on both roads); searchOnceT, cheatShow, ibStashT, stashT, envT armed; showT, viewerT, windowLoopT,
  showPathsT counted. H7 (the showSearch mark line out): 16 rows red by name, the PDF rows hold.
- **Read on the branch:** formsPop 714 green (691 + 23), F-149 as banked; pop.sh 4309 green, the 63 FAIL rows the bank by
  name; jit ladder passed; printPop 0; decodePop = its capture but for the binary line; frontier = its capture; ddPop
  5 / 1; canary 491. No C++ touched, no retok.
- **Twenty-four of the 39 are marked.** Not in this stroke: showFinish and showNow (7c).

## Group 10, built (2026-12-07, SEQ 849, assigned by Clod; branch monty-group10, for Tony's buy)

Clay's GO 1 of 2026-12-07; Tony's ruling of 2026-12-05 16:18, "group 10 first".

- **The marks.** cardsPick, cpBars, cpCards, selectionPick, describePick and popupEachOn each carry a bare `newRoad` on
  their own definition in incant/utilities (thirty there now). kantGrammar's foot is unchanged (eight). No grammar file
  changed, no C++, no retok.
- **Before marking, per body** (read from the text; then run):
  - cardsPick: no accessor, no holder, no subscript; two calls by name (cpBars, cpCards); one cerr of five items.
  - cpBars: a filtered loop (respelled); `*grup.listLengtH` and `*grup.hasMemberS` (named, starred); `*grup["tabs"]`;
    calls cpBar and itself by name.
  - cpCards: the same shape (`*grup["cards"]`; calls cpOne and itself).
  - selectionPick: `selections.listLengtH` and `argument.taG` (named); `selections[slTop]` on a declared list that is no
    holder; `*spField[...]` on a := local; `*lkLook[...]` and `*lkBase[...]` on declared holders, starred; calls spFind
    and spPaint by name.
  - describePick: `describedNames.listLengtH`, `*dpBox.taG` (named); `describedNames[slTop]`, `registries[...]`,
    `*dpWords[dpName]`, `*dpBox["describe"]`; `-%` and `+%` on describedNames; `*dpNew = string $spName$;` and
    `*dpTo = *dpEnt;` (starred held writes); calls dpFind by name; one cout.
  - popupEachOn: `popupTargets.listLengtH` (named); `popupTargets[slTop]`, `*peoE["each"]`, `registries[peoR]`;
    `*peoA := *pefAt;` and `argument :% *peoA;`; calls pourEntryFind by name.
  No bare accessor, no call through a holder, in any of the six. Nothing needed a cure.
- **The respells, two, verbatim.** cpBars: `for grup in argument; members` became `for grup in argument;` followed by
  `cbM := *grup.isMembeR;` and `if *cbM == 0;           continue;`. cpCards: `for grup in argument; members` became
  `for grup in argument;` followed by `ccM := *grup.isMembeR;` and `if *ccM == 0;           continue;`.
- **Calls in show(firstLight):** cardsPick 2, cpBars 7, cpCards 7, selectionPick 2, describePick 2, popupEachOn 2; the
  same in tester's shape (montyStartOnlyT).
- **How a row reaches a body.** None of the six is called by a click: setFrame calls them at every layout, and a click
  only changes what the next layout finds. A show with nothing clicked (firstLight, cardsT), a mock click (tabClickT's
  clickShow, windowSelectT's click) and a click from a point (windowClick in windowSelectT, windowDescribeT,
  popupAttrT) all reach the same call, and each reads the same with the mark as before it.
- **Rows:** genLadder/formsPop.sh, "group 10", 18 rows: montyNewT and montyStartOnlyT counted; six single twins and
  montyOld10T the 7a way, the PDF the same bytes each time; cardsT, tabClickT, windowSelectT, windowDescribeT and
  popupAttrT armed (the paths firstLight never reaches: a selected tab and the three tab refusals, a selection outlined
  and described, a popup told its each). Measured beside them: all 135 fixtures formsPop names under incant/pop write
  the same stdout, stderr and exit before the marks and after (montyJitT and montyJitTwiceT gain the six compileIR
  lines); 112 reach all six.
- **kantJit:** all six compile (thirty-seven in one show, thirty-four in tester's shape, thirty-eight in two shows), the
  PDF the same bytes. Native: cardsPick 0 of 5 top-level statements, cpBars 0 of 1, cpCards 0 of 1, selectionPick 4 of
  22, describePick 3 of 23, popupEachOn 2 of 20 (9 of 72); 78 native of 509 top-level in all (was 69 of 437).
- **H7** (selectionPick's mark off, committed file): 18 rows red by name; montySelectionPickOldT, montyOld10T and the
  PDF rows hold.
- **The count.** Thirty-eight bodies are marked: thirty in utilities, eight at the foot. One of the eight is showNow,
  which is not among the 39 (it is the 40th, reached only when a form is shown twice). So 37 of the 39 are marked, 38 of
  the 40 with showNow; group 11's two (drawOver, showPathRoot) make 39 of 39, 40 of 40.

## Group 11, the last two: drawOver, showPathRoot (SEQ 853, 2026-12-09; branch monty-group11, for Tony's buy)

- **The marks.** A bare `newRoad` on each definition in incant/utilities. Forty bodies are marked: thirty-two in
  utilities, eight at incant/kantGrammar's foot. That is 39 of the 39, and showNow, the 40th.
- **Read before marking, then measured.** drawOver is one line: `if argument["outlineOver"];     drawBorder(argument);`
  (a subscript on argument with no star, a call by name). showPathRoot: `spRel = string $showPath["path"]$;`,
  `spR := environment["root"];`, `spRoot = string $*spR$;`, `if spRoot != ".";   showPath.path = string $spRoot "/" spRel$;`.
  No loop, no bare accessor, no call through a holder in either.
- **The respells: none.** Both bodies built and ran on kantGrammar as written. Nothing needed a cure; no grammar change.
- **Calls in show(firstLight):** drawOver 7, showPathRoot 1, the numbers this file gave on 2026-11-30; the same in
  tester's shape (montyStartOnlyT). A show done twice: 14 and 2.
- **The arms firstLight never takes.** firstLight selects nothing and runs with root ".", so drawOver's test is false
  seven times and showPathRoot leaves the path as written. The other arms are read on the new road through
  windowClimbT (a selected field holding a form: drawOver calls drawBorder, 234 border calls to 228 fills, and row C-3o
  reads the outline over the held form by pixel, unmoved) and envT (root "elsewhere": the path reads
  elsewhere/IncantForms/PDF/output.pdf, then the plain path with root "." again; pinned now, it was printed and not read).
- **Rows:** genLadder/formsPop.sh, "group 11", 11 rows: montyNewT and montyStartOnlyT counted; two single twins and
  montyOld11T the 7a way, the PDF the same bytes each time; windowClimbT and envT armed; the anti-vacuity row; no loop.
  Re-pinned by sentence: utilities marks thirty-two; the jitter rows read thirty-nine, thirty-six (tester's shape) and
  forty (two shows); the count of compiled bodies whose name begins with show is nine (showPathRoot is one).
  Measured beside them: all 146 fixtures formsPop names under incant/pop write the same stdout, stderr and exit before
  the marks and after (montyJitT and montyJitTwiceT gain the two compileIR lines); 77 reach both.
- **kantJit:** both compile; drawOver 0 native of 1 top-level statement, showPathRoot 0 of 4; 78 native of 514 in all.
- **H7** (drawOver's mark off, committed file): 11 rows red by name; montyDrawOverOldT, montyOld11T and the PDF rows hold.

## The milestone, measured (SEQ 853, 2026-12-09, read-only)

The question: with 39 of 39 marked (40 with showNow), is the PDF the old road's, byte for byte, with every body the
show reaches on the new road?

- **Every body of the 39 runs on the new road.** A debugger trace of one show (a breakpoint on the call witness's
  entry, printing every action call and whether its body is a new-road chain; no build), utilities loaded first
  (montyNewT): 39 bodies, 205 calls, all 39 new road, by name the 39 of this file. In tester's shape (Start(); show(firstLight);):
  36 new road, 202 calls, and show, showCheckFiles, showLoadFiles on the old road, one call each: the bootstrap three
  (Tony, option a). showNow, the 40th, is reached by a second show and is new road there (montyJitTwiceT).
- **The PDF is the same bytes**, by the chain of group checks, each green in the same formsPop run today: twelve
  milestone rows (groups 1 to 11, 7 in three), each showing firstLight with that group's bodies on the old road and
  reading the bytes montyNewT writes (dates and trailer ID blanked).
- **What falls short, named.** (1) The bootstrap three in tester's shape, known. (2) ONE RUN WITH ALL FORTY ON THE OLD
  ROAD CANNOT BE MADE ANY MORE: with every mark taken off, drawKids, frameMembers and mergeStyles do not parse on
  incant/grammar (they hold `for members x in y;` / `for attributes x in y;`, which only kantGrammar reads; their
  group's twins carry the old spelling as a copy). So the old road's picture is established group by group, not in
  one run. (3) Not form bodies, and never among the 39: the new road's own reader. One show makes 5,355 calls of
  actions that are still read on incant/grammar -- kantGrammar's twenty rule actions (EXPRESSIOn 1847, makeInstruct 1030,
  XPRESs 943, If 465, INVOKEr 309, BLOCk 276 and the rest) and its helpers makeInstruct, makePrint, kgBindAll,
  kgBindOne, kgBindAction. They run while a body is being built, once per body per process. (4) tester itself no
  longer shows firstLight (it holds the editing run); "tester's shape" here is montyStartOnlyT.

## What the scaffolding sweep would take and leave (read-only, for Tony's ruling on its timing; nothing removed)

Tony's list of 2026-11-20: the marks, bodyRefused, measureNewRoadCall with its callout, the monty rows.

- **It would take:** the 40 marks (32 `newRoad` words in incant/utilities, 8 lines at incant/kantGrammar's foot) and
  the reader of the mark (processCode's newRoadMark arm, GroupActions.rtn 860-882); bodyRefused (incant/kantGrammar,
  the declaration and STARt's two lines; GroupActions.rtn reads it at 872); measureNewRoadCall (measure.twk, 8 lines)
  and its callout (GroupActions.rtn 805-806; the extern canary 492 -> 491); the monty rows: thirteen blocks in
  genLadder/formsPop.sh (groups 1 to 11) and 60 of the 63 monty fixtures under incant/pop.
- **It would have to re-aim, not drop:** the step 4 rows (montyJitT, montyJitStartT, montyJitTwiceT and the door's
  three), which count NEWROADCALL lines at 0 and name the compiled bodies; the foot rows of pop.sh and formsPop.sh that
  bank the "is marked newRoad, and its body does not build" lines; the 19 places formsPop arms INCANT_NEWROAD_CALLS
  (1 in pop.sh); eleven other fixtures that write a `newRoad code={` body of their own (compoundT, holdCallT, starSubT,
  starHeldIfT, warmupT, kgOnceT, newRoadMarkT and the rest) and incant/query's four marked actions.
- **It would leave:** the 'parse failed' lines (ruled); the guard loops and the other respells (both roads read them);
  kantJit and the door; fixits newRoadAfterParserStart, newRoadBareTagInFor, newRoadStarBeforeAnyAssign.
- **THE OPEN QUESTION THE SWEEP TURNS ON, a ruling:** with the marks gone, what says a body is read on kantGrammar?
  The plan's LATER line names "a global switch once most bodies are marked". Until that switch exists the marks are
  what puts the 40 on the new road, so the sweep cannot come before it; and three bodies no longer parse on the old road.

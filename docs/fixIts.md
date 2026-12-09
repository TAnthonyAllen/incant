# fixIts — the capture queue

**Created 2026-08-16, Tony's call.** *"Measurement generates these, but then we stop what we are
doing when it makes more sense to stash them on a fixit list and maybe sic a minion at it."*

## WHY THIS FILE EXISTS, AND WHY THE OTHER TWO DID NOT COVER IT

| file | what it is | why a fixit does not fit |
|---|---|---|
| `docs/knownErrors.md` | the **deep-defect register** — KE-1..KE-6, long-form, each with measurement, discrimination and a ruling owed | too heavy. A KE entry is an investigation; most fixits are two lines and a file reference |
| `TODO.md` | the **roadmap** — 699 lines organised by arc and phase | organised by *design intent*, not by *what is broken now*. A fixit has no arc |
| commit messages | where fixits have actually been living | ⚠ **unreadable as a queue.** A finding in a commit message is recorded and simultaneously lost |

**THE RULE THIS FILE ENCODES: CAPTURE, DO NOT CHASE.** A measurement taken for one purpose
routinely turns up a defect belonging to another. Stopping to fix it derails the task that found
it; mentioning it in prose loses it. **It comes here, with enough evidence that nobody has to
re-derive it, and the finder goes back to what they were doing.**

## ⚠⚠⚠ THE CULL — TWO STANDING RULES, TONY, 2026-09-01 (SEQ 104). READ BEFORE ADDING ANYTHING.

These govern `incant/fixits/`, the RUNNABLE register that grew out of this one. **The queue went
9 → 1 in a single pass**, and the rules are what stop it growing back.

**RULE F1 — A FIXIT CITIZEN EXISTS ONLY IF IT BLOCKS THE CURRENT CAMPAIGN GATE. ANYTHING ELSE IS A
FLEET ROW OR IT IS NOTHING.** ⚠ **A CITIZEN IS NOT A PLACE TO STORE A MEASUREMENT; THE FLEET IS.**
Every citizen was asked one question — *what does it address that stops the flip?* — and eight of
nine could not answer. They sit in `incant/attic/`, retired by ruling: no verdict prose, no
discharge evidence, no problem record. **The attic keeps the text; the register keeps nothing.**

**RULE F2 — CLOD DOES NOT MINT CITIZENS.** Clod **reports a finding in the seal**; Tony or Clay
rules on whether it becomes a citizen. **Minting is a ruling, not a reflex.** This **retires the
2026-08-19 "banking an issue means writing its fixit incantation" rule**, which is struck in place
in `CLAUDE.md`.

⚠ **THE DIAGNOSIS, because the 08-19 rule was not wrong about the thing it was aimed at.** Prose
capture does rot, and runnable capture does not. What the rule got wrong was **who decides**: it
made minting the default response to any finding, so the register's entry condition became
*"someone noticed something"* — which fills faster than anyone can rule on it. Nine citizens, one
of which blocked the campaign. **The reflex cost more than the rot it was curing.**

⚠ **AND THE HALF THAT SURVIVES, so the cull is not over-read.** A retiring citizen still **carries
its assertions out by mapping**: `parentUnreachable` left as `incant/holderT` plus three `pop.sh`
rows, `argTrampleOrder` as `kant8T`'s K2x plus three more, both pinned at the WRONG answer on
purpose so the fix cannot land silently. **Retirement by ruling is not permission to drop coverage.**
The seal line stays, generated and unskippable, and it reads **1**.

⚠ **WHERE THESE RULES LIVE, and it is a correction:** SEQ 104 asked for them in
`docs/hookRules.md`. That file is the **grammar hook-rule registry** — rules the reading machinery
invokes — and has nothing to do with fixits. Putting them there would have been a second population
for one subject, which is the duplicate-register failure `CLAUDE.md` warns about. **They live here
and in `CLAUDE.md`.** Flagged to Tony rather than silently redirected.

---

**A ROW IS MINION-READY OR IT IS NOT A ROW.** Every entry carries: what is wrong, WHERE (file:line),
the EVIDENCE that it is real, and what "done" means. If a row cannot be handed to someone with no
context, it is not finished being written.

**Status vocabulary:** `open` · `parked <by whom>` · `closed <how>`. A closed row stays for one
cycle so the trail survives, then moves out.

---

## ⚠⚠ EVERY ROW CARRIES AN ATTEMPT LOG — TONY, RULED 2026-09-18

**PROBLEM STATEMENT, THEN ONE LINE PER ATTEMPT: WHAT WAS TRIED, THEN WHAT MOVED. NO PROSE.**
The log **ends with the POP row that certifies the close**, so the last line of a row is always
the instrument that catches the defect coming back.

⚠ **A REVERT IS AN ATTEMPT AND GETS ITS LINE** — *"reverted whole, bought X"*. An attempt that
was thrown away still bought a measurement, and that measurement is the cheapest thing in the
register and the first thing lost when it is not written down.

⚠⚠ **APPENDED IN THE SAME COMMIT AS THE ATTEMPT, NEVER RECONSTRUCTED AFTERWARDS.** A log written
at the end is a log written from memory, and memory keeps the attempts that worked. The value is
in the ones that did not.

**THE FORM:**

```
ATTEMPT LOG
  1. <what was tried>  ->  <what moved>
  2. <what was tried>  ->  <what moved>
  POP: <the row that certifies the close>
```

⚠ **F-90 IS THE FIRST ROW IN THE FORM, AND IT IS THE ONE EXCEPTION TO "NEVER RECONSTRUCTED"** —
backfilled from the 2026-09-18 bisect because it is the worked example, and marked as backfilled
where it stands. Nothing else is backfilled.

---

## OPEN

### F-170 — ✅ CLOSED 2026-11-25, cured and bought (SEQ 782, seal 549, merge 789be45d; ruled by Tony the same day: B = A gives B the value of A and nothing else); docketed SEQ 781 — assignCarriesListeners: `B = A`, with A listened to, puts A's listener list on B in place of B's own

**What:** (kant) assigning a listened-to field to another field copies the notifier's listener list along with the value. B's own listeners are gone and A's listeners now hang on B too.
**Where:** GroupItem.twk `setContent`: `copyListFrom(item)` copies item's whole list, and the listener list (notifyLIST) is an attribute on it. Read, not proven by a control: the mechanism is inferred from the symptom below.
**Evidence:** measured 2026-11-25, scratch probes since deleted. pA listened to by pL, pB listened to by pC. `pB = 4;` -> pC fired. `pB = pA;` -> pC did not fire, pL fired, pB's list length went 1 -> 2. `pB = 6;` -> pC did not fire, pL fired again. In a chain, B's action `if mA > 5; mB = mA;` ran twice for one write to A and C never fired; the same action written `mB = mB + 1;` ran once per write and C fired each time B changed.
**Done when:** a field assigned from a listened-to field keeps its own listeners and gains none; a row beside `incant/pop/listenT` pins it, with its H7. The source / pour middleman (docs/sourcePourRecon.md, Extensions) will write `B = A` as its ordinary move.
**Owner:** not assigned; Tony or Clay rules whether it is a stroke. **Size:** not measured.
**Attempt log:** SEQ 782, measure: a dump of B after `B = A` shows two notifyLIST attributes, the source's ahead of B's own -> cause confirmed; a source with an attribute and no listeners leaves B's listeners firing (the control).
SEQ 782, build: copyListFrom skips notifyLIST; setContent copies a list only when the source has an entry besides its listener list -> C fires, A's listeners do not, B's own attributes stay. Certified by pop.sh's seven assignListenT rows (AL-1 to AL-5); H7, the cure out: AL-1, AL-2, AL-4, AL-5 red, AL-3 green.
SEQ 782, read only, not changed: copyOf and copyDeep carry the listener list and the hasListeners flag onto the copy (a write to the copy fired the original's listener once; the original's value did not move); `hold +/ A` adds A itself, so its listeners are still A's.
SEQ 783, on branch copy-no-listeners: copyOf and copyDeep give the copy no listeners (Tony's ruling) -> a write to either copy fires none of the original's listeners. Certified by pop.sh's seven copyListenT rows.

### F-169 — CLOSED 2026-12-09 (SEQ 858, seal 591; bought, Tony: 'bought: assign-text'; on trunk): THE THREE-LINE CURE (Tony, 10:10 at the root, 11:08 "yes on the three line cure"; built as measured; the root recon is `docs/assignTextRecon.md`, SEQ 855: the old road's string expression hands back its parse node; three lines in aCTionStringXP; no row moves), docketed 2026-11-24 (SEQ 769, seal 541; Clay's dispatch, ruled by Tony: a docket row and a census at a later session, not a stroke) — stringAssignWipesAttributes: assigning a string expression to a field replaces the field's attributes with the expression's own parts

**What:** (kant) `*field = string $x$;` writes the text and also carries the string expression's own parts onto the target: the target's attributes are gone and three others stand in their place. Assigning from `x.texT` writes the text alone and the attributes stay.
**Where:** not known beyond the one cured site (popupOk's write in `incant/utilities`, textOnly); that is the census. The spelling is common in utilities for fields that have no attributes (selectKeep, the popupTargets entries), where it does no harm.
**Evidence:** measured 2026-11-24 (scratch probe, since deleted): a member written `zA="first" height=40` read 1 attribute and height 40; after `*zf = string $zV$;` it read text red, 3 attributes, no height. After `*zf = zV;` (a plain field), `*zf = zSrc.texT;` and `*zf = zs.texT;` (zs itself assigned from a string expression): text red, 1 attribute, height 40. `x.texT = y` has no write case and says so. In stroke 3 the target field lost its height and the form's layout broke. formsPop windowOkT K-4 reads the height, with its H7 (the write from the string expression: the height is lost, 2110 pixels differ).
**Done when:** a read-only census lists every assignment from a string expression whose target can carry attributes, each with what is lost; the cures are ruled from it.
**Owner:** Clod, at a later session; read only. **Size:** not measured.
**Attempt log:** SEQ 768: popupOk writes from .texT -> the target keeps its height (windowOkT K-4).
SEQ 852: the census (docs/attrCensusRecon.md) -> 16 sites where the target can carry attributes, none loses one today, all leave three stray parts; a plain copy out of a string-assigned local wipes too.
SEQ 855: the root recon (docs/assignTextRecon.md) -> the parts come from aCTionStringXP handing back its parse node, not from opAssign; the new road already hands back a fresh field.
SEQ 858: aCTionStringXP hands back a fresh field (three lines, ruleActions.rtn) -> an old-road target keeps its attributes, a string-assigned local and a slot hold no parts, the top level the same; no other fleet row moved. The 16 sites and popupOk's .texT write stay as written. Certified by pop.sh's assignTextT rows (AT-1 to AT-9), H7 the binary before the cure.

### F-168 — CLOSED BY RULING 2026-12-09, no build (Tony, 09:49: italic=off is the spelling, italic=0 is not; height=0 and space=0 stay as they read; nothing owed at the five sites; the truth rule itself stays with the parked truth-rule census), docketed 2026-11-23 (SEQ 767, seal 540; Clay's dispatch, ruled by Tony: a docket row and a census at a later session, not a stroke) — zeroTestsAbsent: kant tests an attribute's presence by its truth, and an attribute holding 0 tests false

**What:** (kant) `if field["name"];` is false both when the attribute is absent and when it is there holding 0. Code that means "is it there" and is handed a real 0 takes the absent arm. Found in keepFrame and setFrame's frame store (cured there, SEQ 766): a kept frame lost its x or y at 0, so a window at the screen's left edge or top fell back to its declared place.
**Where:** not known beyond the two cured sites; that is the census. Candidates named by the dispatch: frames, sizes, counts, colour parts.
**Evidence:** measured 2026-11-23 (scratch): a field written `x=0 y=7`, `if argument["x"]` reads false, `if argument["y"]` true, an absent name false. Presence read as `d = 0; d = *attr.datA; if d > 0` reads 1 for the 0 and 0 for the absent one. formsPop windowPopupT P-4, with its H7 (the old value test: x lost).
**Done when:** a read-only census of `incant/utilities` and the forms lists every presence-by-truth test where 0 is a real value, each with what goes wrong at 0; the cures are ruled from it.
**Owner:** Clod, at a later session; read only. **Size:** not measured.
**Attempt log:** SEQ 766: framePart (presence from datA) in keepFrame and setFrame's store read -> a frame part of 0 is kept (windowPopupT P-4).

### F-167 — OPEN, docketed 2026-11-22 (SEQ 747, found by windows stroke 0; row only, no fix) — jitterSetFrameHoldsItself: with `jitter;` on, setFrame compiles and then refuses every later layout of the same form

**What:** (emitted; kant source `incant/utilities` setFrame) after `jitter;`, the first layout of a form draws; every later one is refused: `setFrame: REFUSING <request> -- the form firstLight holds itself, directly or through another form`, with `REFUSED sfChain -- Operator remove-attribute -- an operand that is nothing` once. Interpreted, the same run lays out four times. No window is involved. Read, not traced: compiled, setFrame's removal of the form's name from sfChain at its foot does not happen, so the next layout meets the name still on the list.
**Where:** `incant/utilities` setFrame, the sfChain bookkeeping (the refusal is at :885); the compiled road's handling of that removal. The jitter's exit report: `setFrame built 1 called 5`; redrawForm, fitHeight, frameMembers, fillDownAcross, placeForm NOT JITTABLE (-8).
**Evidence:** measured 2026-11-22, trunk source, binary built 2026-11-22: `incant/pop/resizeLightT` with one line `jitter;` added before RG-1 and nothing else (no window command): 5 refusals, pages differ from resizeLightT's; without the line, 0 refusals. GCSTRESS=1000 both ways.
**Done when:** resizeLightT with `jitter;` on reads its four pages as it does interpreted, and a formsPop row pins it, with an H7.
**Owner:** Tony to rule whether it is worked now; no fleet row runs layout under `jitter;` today (F-149's dsFillJ row is the nearest, and is red for its own reason). **Size:** not measured.
**Attempt log:** none.

### F-166 — OPEN, docketed 2026-11-20 (SEQ 725, Clay's ruling: file, not fixed) — showPathWriteCrash: a bare top-level `showPath.path = ...` after a bootstrap `show(...)` crashes

**What:** (kant, the old road, top level) after `Start(); show(firstLight);` -- the bootstrap show, which loads utilities by continuation -- the next top-level statement `showPath.path = "IncantForms/PDF/test.pdf";` kills the process with exit 139 (SIGSEGV), no message. The same write after a direct `include(utilities)` works (stashT, viewerT, tabFormT do it).
**Where:** not located. The write is opDot/opAssign on an attribute of a field defined in a file the continuation loaded.
**Evidence:** measured 2026-11-20 on trunk 507a00fa (the specimen: `Start(); show(firstLight); showPath.path = "IncantForms/PDF/test.pdf"; cerr "MARK end":; stop();` -- exit 139, MARK absent), and the same on branch kant-environment. A print of `showPath["path"]` in the same position works.
**Done when:** the specimen exits 0 and the write takes; a row with its H7.
**Owner:** Clod, when ruled. **Size:** not measured.
**Attempt log:** none. envT (kant-environment) draws to output.pdf instead of re-pointing showPath, and says why.

### F-165 — OPEN, docketed 2026-11-20 (SEQ 725, Clay's ruling: file, not fixed) — nameWritesExistingField: a member, or a request attribute, that shares its name with an existing field writes onto that field

**What:** (kant, a define) the member or attribute is not a new field of its parent: it is located on the search list and written. Measured three ways building the environment (SEQ 724): a member named `show` under `environment.forShow` copied the show action into environment (it printed `show this=show tempField`); a member line `search "FORMs" ...` wrote its attributes onto the `search` command, and every later `search` statement failed (`RunRulE: expected a method not search`, styles refused colour by colour); a request attribute `search:=envShort` wrote onto the same command, so two requests' lists collapsed into the last one defined. A member line naming a registry (`FORMs;`) copies the whole registry in.
**Where:** the define's name resolution (aCTionNamE's located-field arm). Same family as fixit `defineAttrWritesField` (an attribute named like a field writes it; describe's clash), which was measured on attributes only.
**Evidence:** the three runs above, 2026-11-20; the environment respelled around them: `forShow`, `searchNames`, `fileNames`, `stageNames`, and a request's `searchNames:=` / `fileNames:=` (branch kant-environment, incant/setup section 11).
**Done when:** Tony rules what a member or attribute named like an existing field means (a new field of its parent, or refused by name); then rows for member, attribute and request attribute, each with an H7.
**Owner:** Tony to rule; then Clod, with defineAttrWritesField. **Size:** not measured.
**Attempt log:** none.

### F-164 — RULED 2026-11-18 (Tony: how kant works; nothing to build), docketed 2026-11-18 (SEQ 688, Clay's stash dispatch; row and specimen only, no cure) — searchAtBuild: a `search` line in an action body runs when the body is built, not when its line runs

**What:** (kant, the old road: an action body) a body's `search X;` line runs once, when the body is first built -- at its first call, before its first statement -- and never when the line is reached. A body that is never called never runs it. **And its sibling, found the same day:** every bare name in the body binds at that same build, against the search list of that moment. In the bootstrap show (incant/setup) `showForm(...)` was built before Utilities was searched, so it bound to a fresh local (bare `showForm` read length 0, a resolved action reads 2) and the call did nothing: no draw, no refusal, exit 0.
**Where:** the body build (resolveName and the search command, run at build); the silent call is runOPaccum's call arm, whose foot hands an uncallable target to refuseUnknownOperator, which says nothing for a non-operator.
**Evidence:** measured 2026-11-18: a body with `search ArmT SrA list;` between two reads of the search-list length reads 5 before the line and 5 after it on its first call (the line had already run); a never-called sibling never printed its `Search list:`. the specimen IncantForms/WorkingOn/searchAtBuild walks both halves (moved out of tester, SEQ 690): (a) `fxSearchAtBuild` reads 10 before and after its line against 7 at the top level; (b) `fxBindAtBuild`, first built before FixLater exists, calls `fxLaterOne` and nothing runs; (c) with FixLater searched it still does nothing, while its twin `fxBindFresh`, first built then, runs it. Breakpoint: fixSearchHere. Compare the debug ruling of 2026-11-16 (Topics/kant: `debug` in a body fires at parse; ruled to act when its line runs).
**Done when:** Tony rules what a search line in a body means (when its line runs, or refused by name), and whether names bind at build or at run; then a row for each, with an H7.
**Owner:** Tony to rule (kant topic, after a recon); then Clod. **Size:** not measured.
**Attempt log:** none. The bootstrap show works around it by name (Utilities["showForm"]), SEQ 688.
**RULED 2026-11-18 (Tony):** this is how kant works. A body's names bind when the body is first built, with the search list of that moment; a search line in a body is a declaration that applies at that build; a name that missed refuses by name at the call (undefined-call, seal 504). A search line appends to the list by design; `reset` as its first argument replaces it. The specimen IncantForms/WorkingOn/searchAtBuild stays.

### F-163 — RETIRED 2026-11-18 (Tony, SEQ 689: did not reproduce), docketed 2026-11-18 (SEQ 688, Clay's stash dispatch; row and specimen only) — armBindingEmpty: a `:=` made inside an if arm was read empty after the arm

**What:** (kant, the old road) reported at SEQ 687 building the bootstrap show: `swEnt := fILEs[swN];` inside an if arm read nothing after the arm, so the binding was moved to the body's top level.
**Where:** incant/setup's show, at branch forms-show-load b702fa90.
**Evidence:** measured 2026-11-18, it does not reproduce. Seven shapes in one specimen all hold after the arm (a plain field, a subscript, a subscript by a computed name, a nested arm, an arm holding a return); and show itself with `swEnt := sTASh[swN];` put back inside its arm draws exactly as with it outside. The likelier cause of the SEQ 687 reading is F-164's build-time binding or the fILEs trap the 2b guard stopped on, not the arm. The tester specimen fxArmBinding is gone with the retirement; armBindT carries the shapes.
**Done when:** Tony rules: retire the row, or name a shape to try.
**Owner:** Tony. **Size:** none.
**Attempt log:** none.
  RETIRED (Tony, 2026-11-18): did not reproduce. The seven shapes are fleet rows: incant/pop/armBindT, AB-1..AB-7 with the control AB-0 (pop.sh).

### F-162 — BUILT on branch f162-rule-call 2026-11-18 (SEQ 691), waiting on Tony's buy; docketed 2026-11-16 (SEQ 670, Clay's dispatch; row only, no cure) — newRoadRuleCall: a rule cannot be called from the new road

**What:** (kant, the new road, `incant/kantGrammar`) a call of a rule written in a new-road text, `it1 = If("if ctX = ctBare(ctAb); ctR = 5;"); testOP(it1);`, prints `opCallTest: ctBarehas no method` and the call hands back nothing. A rule that carries `code={ }` fails differently: `ERROR processCode: ctVal parse failed ... reached end of input`. On the old road the same calls run the rule on the argument's text and hand back its label.
**Where:** `Instruct.rtn` `opCallTest` (it runs `target.actionType` through runAction, else `target.method`; a rule is neither).
**Evidence:** measured 2026-11-16 (SEQ 669) building `incant/pop/callTruthT`; its four direct-rule rows (CT-5D..CT-8D) are old road only for this reason.
**Done when:** Tony rules what a rule call means on the new road; then a callTruthT-shaped row calls a rule from a new-road text and reads its label, with an H7.
**Owner:** Tony to rule; then Clod. **Size:** not measured.
**Attempt log:** none. Not to be used in step 3a's fixtures (dispatch of 2026-11-16).
**RULED 2026-11-18 (Tony):** a rule called from the new road works as on the old road: it runs on the argument's text and hands back its label, or nothing when it fails.
**Attempt log:**
  1. SEQ 691, measured first: the old road (opCall -> runRule) reads CT-5D..CT-8D as ab / ctU / nothing / 0, if true but on the failure; the new road read all four false (a rule with code={ } failed in processCode, reached end of input; a bare rule, "has no method") -> opCallTest asks callIsRule first, as opCall does, and runs runRule on the argument; no argument, or an argument with no data, refuses by name -> the new road reads as the old on all four, on a bare rule (CT-9D) and on quoted literals (CT-10D, CT-11D). The old road reads both errant cases false in SILENCE: reported, not copied.
  2. H7: the rule arm out -> 14 new-road D rows red (!R) and both refusals 0. Restored from git.
  POP: pop.sh callTruthT (60 call rows, the count, four errant rows).

### F-161 — BUILT on branch newroad-empty-call 2026-11-16 (SEQ 673), waiting on Tony's buy; docketed 2026-11-16 (SEQ 670, Clay's dispatch) — newRoadEmptyCall: on the new road `f()` with empty parentheses drops its statement in silence

**What:** (kant, the new road, `incant/kantGrammar`) `it1 = STARt("ctX = ctThree(); ctR = 5;"); testOP(it1);` leaves ctX and ctR untouched: no refusal, no error, exit 0. With an argument, `ctThree(ctR)`, both statements run (ctX 3, ctR 5). In an If text, `if ctThree(); ctR = 1;` reads false. At the top level and in an action body (the old road) `f()` is an ordinary call.
**Where:** `incant/kantGrammar:94`, `INVOKEd  startBox=[([] EXPRESSIOn endParen-?=")" ...` -- the expression inside the parentheses is not optional.
**Evidence:** measured 2026-11-16 (SEQ 669) building `incant/pop/callTruthT`; every call in that fixture carries an argument for this reason.
**Done when:** Tony rules: it runs as a call with no argument, or it refuses by name. Then a row for the ruled behaviour on the new road, with an H7.
**Owner:** Tony to rule; then Clod. **Size:** not measured; a kantGrammar change (SEQ 552 R5: the new grammar only).
**RULED 2026-11-16 (Tony):** f() runs f with no argument, as the old road does. An empty subscript is not ruled and not to change.
**Attempt log:**
  1. SEQ 673: `incant/kantGrammar` INVOKEd `EXPRESSIOn` -> `EXPRESSIOn?`; INVOKEr builds the call instruct with no third slot when the parentheses are empty and refuses an empty subscript by name; EXPRESSIOn's adjacent-run check reads slot 3 only when there is one -> f() runs from a new-road action, a new-road callee and a top-level text, as on the old road; a compiled action holding f() equals its twin. Correction to **What**: in a new-road ACTION body f() was not silent, the action failed to build by name (ERROR processCode); only a STARt text dropped it in silence.
  2. H7: the `?` taken back out -> the top-level rows are empty and 12 actions fail to build (want 1, the old road's empty subscript); the new-road action rows keep their values, because an action whose new-road build fails runs its old-road body -- the build-error count is what certifies them. Restored from git.
  POP: pop.sh `emptyCallT` rows (13).

### F-160 — CLOSED 2026-11-16 (SEQ 669; bought and merged, 1565ddfe); docketed 2026-11-15 (Clod, found building tester's comma-delimited draft) — loopConditionNoTruthOf: `while <call>;` never re-tests the callee's return value for truthiness

**What:** (kant) `loopCondition` (`ruleActions.rtn:456`) only calls `truthOf(cond)` when `cond` has NO `gMethod`. Every `ExpressioN` carries `gMethod=aCTionXpress`, so a call-expression condition always takes the `cond.gMethod(cond)` branch instead, and whatever that call returns is handed straight back as the loop's continue signal with no truthOf re-check. So `while someAction(); ...;` where `someAction` legitimately `return 0;`s never stops — only a NULL return stops it. Separately, in the same draft: `if x = someCall();` reads truthy every time regardless of what `someCall()` returned, because `opAssign` (`Instruct.rtn:197`) returns `target` (the assignment's left side, a field that always exists), and that existing-field pointer is what gets truth-tested — not the value just copied into it.
**Where:** `ruleActions.rtn:456` (`loopCondition`); `Instruct.rtn:197` (`opAssign`, `return target;`).
**Evidence:** two-arm probe `IncantForms/WorkingOn/loopProbe` (scratch, uncommitted): `while 0; ...` never enters the loop (correct); `while returnsZero(); ...` (action body is only `return 0;`) spins forever at 100% CPU — confirmed via `lldb` backtrace sampling three times during the hang, each sample at a different PC inside real interpreter work (not a tight spin), all rooted in `aCTionWhilE` → `loopCondition`. Same symptom reproduced independently in `IncantForms/WorkingOn/tester`'s `loadRecords`/`getRecord` (the comma-delimited-file draft): `cerr`-instrumented, `getRecord` ran 96,000+ times in 5 seconds, `hasInput` reading truthy every time with `hasInput.text` = "0" on every field, `getRecord` legitimately `return 0;`-ing every call, and the outer `while getRecord(); continue;` never stopping.
**Done when:** Tony rules whether `loopCondition`/`aCTionIF` should re-apply `truthOf` to a method-bearing condition's result, or whether the documented idiom is instead "return a sentinel (`trueResult`/`falseResult`), never a bare literal, and test that" — in which case this is a usage-doc gap rather than an interpreter defect. Then either fix the dispatch, or write the idiom down where `while`/`if` are documented. A pop.sh row showing `while returnsZero(); ...` terminating, with an H7 (revert, confirm it hangs again).
**RULED 2026-11-16 (Tony), not yet built, dispatch held by Tony:** A, a loop's call condition is tested for truth; B1, assigning nothing yields nothing.
**Owner:** Tony to rule; then Clod. **Size:** not measured — depends on whether the fix is local to `loopCondition` or touches every `if`/`while` on a call expression.
**Attempt log:**
  1. Added `pushInputField`/`popInputField` incant commands wrapping `GroupRules::pushInput`/`popInput` (named apart from the ruler methods they call, per bear-traps #42/#57/#58), wired into tester's `loadRecords` -> built clean, canary 463->465, full-tree `.mm`/`.h` diff showed only the two new functions, no existing `pushInput`/`popInput` callsite changed.
  2. Ran tester -> hung at 100% CPU, zero stdout (block-buffered, never flushed). lldb attach during the hang showed the stall inside `getRecord`'s own field walk, not inside pushInput/popInput.
  3. Instrumented `getRecord` with `cerr` traces (unit-buffered, visible mid-hang) -> showed the pattern above.
  4. Built the isolated `loopProbe` two-arm reproducer -> confirmed the hang is a general `while <call>;` property, not specific to tester's code; read `loopCondition` and `opAssign` to name the mechanism.
  5. SEQ 669 (Tony's ruling A and B1, 2026-11-16): measured first with `incant/pop/callTruthT`, twelve calls in an if-assign and a while on both roads -> the new road already read a call's truth (opWhile, opDo and opIf use truthOf); the old road's while entered on a zero count (CT-1, CT-3, CT-7) and `if x = <a rule that fails>` read true (CT-7D). Correction to **What** above: `if x = f();` was already false when f hands back a zero count (the count is copied into x and x is tested); it was true only when f hands back nothing, and an action never hands back nothing (a `return null;` arrives as a zero count), only a directly called rule does.
  6. `loopCondition` tests what a method-bearing condition hands back with truthOf; `opAssign` and `jitAssignNodeRT` hand back nothing when the right side is nothing -> the table reads as ruled; pop.sh FAIL rows identical by name to the bank, no mover; jitLadder exit 0.
  7. H7, one variable each: loopCondition reverted -> CT-1, CT-3, CT-7's while back to 3 and CT-H runs to the 30 s alarm (exit 142), CT-7D unmoved; opAssign reverted -> CT-7D's if back to 1, the whiles unmoved. Fix restored md5-identical.
  POP: pop.sh `callTruthT` rows (42).

### F-159 — PARKED until the old road retires (Tony, 2026-11-18), docketed 2026-11-14 (SEQ 661, Clay's dispatch; row only) — formatAfterOnly: in an action body a print format parses only after its expression

**What:** (kant, the old grammar, `incant/grammar`) in an action body `print name #-13s:;` pads name, and `print #-13s name:;` does not parse: the whole action is lost (`ERROR processCode: <action> parse failed`). At top level on the kant grammar the rule is the other way round: a format applies to what follows it (SEQ 449 R4, `incant/pop/printFormatT`). So one spelling works in each place and neither works in both. A second fact from the same measurement: a format after an expression pads every item of that expression, so two items written side by side share it (`print "[" fa #-8s` pads both).
**Where:** `incant/grammar:123`, `PrintField  ExpressioN FormaT?;` (the format is only tried after an expression). The kant grammar's PRINTXp takes a format as an item of its own.
**Evidence:** measured 2026-11-14 (SEQ 659) writing `IncantForms/WorkingOn/reference`: the format-first row print failed with `ERROR processCode: refGroup parse failed`, five times, and the table printed 0 rows; format-after printed the padded table. pop.sh's reference rows run the format-after spelling.
**Done when:** Tony rules which spelling an action body takes (format first, as the kant grammar; or both); then a pop.sh row prints one padded item from an action body in the ruled spelling, with the other spelling pinned as ruled, and an H7.
**Owner:** Tony to rule; then Clod. **Size:** not measured; a grammar change, so the dispatch names which grammar (SEQ 552 R5).
**Attempt log:** none.
**RULED 2026-11-18 (Tony):** an action body takes the format FIRST, as the kant grammar; format-after refuses by name.
**Attempt log:**
  1. SEQ 691, the count first, no build: 26 bodies plus the reference walk's 2 lines carry format-after on the old grammar -- above the dispatch's 10, so STOPPED, nothing built. 15 are road-proof bodies (print "[" 7 #5d "]"), whose whole job is that the two grammars read the format differently: chainCmpT, kantJitArgT, newCallBindT x2, newJitCallT, newLocalArgT, newLocalT x2, newReturnSelfT x2, newReturnT x2, postfixT, prefixNestT (every body is parsed on the old grammar at define, the n ones re-parsed on the new road after); 8 are optFlagsT's OF-1..OF-8; 1 is unitTests' formatTest (pinned in pop.sh as "old road: the format applies to the expression before it", and BN-3).
**PARKED 2026-11-18 (Tony), replacing the same day's refuse-format-after ruling (not built):** format-after stays legal on both grammars until the old road retires; the road-proof bodies, optFlagsT and formatTest stay as they are.
  2. SEQ 692: the Reference walk's 2 lines respelled format-first -> refGroup does not parse on the old grammar (processCode: refGroup parse failed, x5) and the table goes 56 lines -> 9. Left as they were; restored byte-identical.

### F-158 — ✅ CLOSED 2026-11-23 (SEQ 762, popups-look bought and merged), docketed 2026-11-14 (SEQ 656, Clay's dispatch; row only) — lookInSharedFields: typeset reads the look of the last layout from shared fields; its home is the layout context

**What:** (kant) setLook writes the look a layout resolves through into four shared fields in `incant/utilities` (`lkLook`, `lkHas`, `lkBase`, `lkBaseHas`). mergeStyles reads them during that layout, and typeset reads them later, at draw, when a run opens. So a run is resolved through whichever form was laid out last. That is right while a form is laid out and drawn straight away (redrawForm), and wrong if two laid-out copies under different looks are ever drawn after both are laid out.
**Where:** `incant/utilities`: setLook, resolveLook, and typeset's `runsOwnStyle` block.
**Evidence:** read; the failing order (lay out A, lay out B, draw A) is not built anywhere today and was not run.
**Done when:** the look rides in the layout context (Topics/typesetting, RULED 2026-11-12: typeset's state moves into its own layout context), handed to typeset with the text; a row lays out two copies under two looks, draws the first after the second is laid out, and reads the first's look in its run; H7.
**Owner:** Clod, with the layout context stroke. **Size:** not measured.
**Attempt log:** none. SEQ 723 (looks by name, read, not run): a held form may now be laid out under a look of its own (R4's fallback), so the failing order exists inside ONE layout -- a typeset run in a held form that fell back resolves at draw through the top form's look. placeForm keeps and restores the host's look around the held form, so the host's own runs are right; the held form's runs are this row. No fixture has a held form with a run naming a placeholder. MEASURED 2026-11-23 (SEQ 760, the resurrection dispatch, piece 1; a scratch probe, nothing built): two offscreen windows under two looks, each with a run naming color:=accent. The first, read again after the second was laid out, differs in 470 of 30000 pixels: its run is drawn in the second's accent (red became green). The same after a click in a third window. typeset's own six fields (tsOut, tsRuns, tsRunCount, tsWho, tsSpan, tsRun) carry nothing: overwritten with junk before a draw, every text line and pixel is unchanged. RULED (Tony, 2026-11-23): not cured now; it is stroke 0 of the popups work (docs/popupsRecon.md, section 4): the laid-out copy's top field keeps its look and typeset reads it from there. BUILT 2026-11-23 (SEQ 762, branch popups-look, the buy Tony's): setFrame writes laidLook on each laid-out copy's top (a holder to the look, or the word none), after mergeStyles and before frameMembers; typeset's tsLookFind climbs from the field it draws to the nearest one and resolves the run through it, the shared look fields put back after. Moved: the two-window case 470 -> 0 differing, the run red again; a held form that fell back to its own look draws its run in its own (blue), where it drew the host's (green). Certified by formsPop lookCopyT LC-1, LC-2, LC-3; H7 red on all three with the tsLookFind call removed. kant only, no rebuild. The four shared fields remain for layout; the layout context as its own group is not built. BOUGHT 2026-11-23 on one check (Clay, ruled by Tony): nothing between typeset's set and put-back of the shared look fields can leave the put-back unrun -- read whole (the bracket, resolveLook, pourContrast, hexToNumber): a refusal there prints only, or ends the action that raised it and not its caller; measured once in scratch. Not covered: the compiled road (F-167).

### F-157 — RETIRED 2026-11-21 (G3 item 1, SEQ 727, branch g3-one-direction): bothDirections is deleted, a field naming both down and across is refused by name; docketed 2026-11-14 (SEQ 655, Clay's rider; row and a warning, no fix) — bothDirectionsShallow: a field written both down and across still rebuilds its members as shallow copies

**What:** (kant) `bothDirections` in `incant/utilities` builds a cell, fills it in the scratch field `bothStuff` from the field's members (`bothStuff +/ ...`), then `clear(argument); argument = bothStuff;`. That is the shape `fillDownAcross` had until seals 484 and 486: members rebuilt through a scratch field, so a field under one of them climbs to the scratch field and not to its parent, and copies made from them may share one set of children.
**Where:** `incant/utilities`, `bothDirections` (the `bothStuff isList;` block above `frameMembers`); called from `frameMembers` when a field holds both `across` and `down` values.
**Evidence:** read, not measured: no fixture has a field three levels down under a both-directions parent. The single-direction case was measured (climbT CL-1 to CL-5, with their H7s) and cured by adding deep copies to the field itself.
**Until fixed:** setFrame warns by name when it meets one: `setFrame: WARNING <field> -- it is written both down and across; ...` (climbT CL-6).
**Done when:** bothDirections builds its cell in the field itself from deep copies; a climbT row shows a field three levels down under a both-directions parent climbing to its own parents and laid out once per copy, with an H7; the warning and CL-6 retire by mapping to that row.
**Owner:** Clod, when Tony rules it. **Size:** small, by the single-direction fix; not measured.
**Attempt log:**
- 2026-11-21 (SEQ 727, G3 item 1, Tony ruled one direction per field): RETIRED, not fixed. bothDirections and the warning deleted from `incant/utilities`; frameMembers refuses a field naming both by name and lays out none of its members (pop.sh reframeT RF-15, with H7). The grid is written as a row level; climbT's clBoth so respelled, with a leaf under each cell, answers this row's done-when question: all eight leaves climb clCross, clRow, clBoth (formsPop CL-6, which retired the warning row by mapping).

### F-156 — DONE 2026-11-14: branch f156-floor-style bought (Tony, via Clay) and merged at seal 489; docketed 2026-11-14 (SEQ 654, Clay's dispatch; row only, do not remove now) — floorReadsStyle: the floor's own read of a held style's box properties is redundant after the merge

**What:** (tok) since seal 485 setFrame merges every `style:=` into its field on the laid-out copy, so a field's fill, border, rounded, shadow and opacity are its own attributes by the time it is drawn. The floor still looks in the held style itself when the field has none of its own. On a laid-out form that second look can only find what the merge already gave, or nothing.
**Where:** `GroupDraw.twk:287` and `:391` (`style = field["style"]`), and kant's `drawFill` in `incant/utilities` (`or argument["style"]; displayFill(argument);`).
**Evidence:** measured 2026-11-14 on `incant/pop/lookT` and `styleMergeT`: a field holding a style that names no fill, with no fill of its own, prints `displayFill: REFUSING lkC -- its style names no fillColor component` on every draw. That line is the redundant read firing. Not measured: whether any fixture draws a hand-framed form (no setFrame, no mergeStyles) and relies on the floor for a style's box properties; roundedT, shadowT and opacityT call drawWalk and were not read for this.
**Done when:** the floor reads box properties from the field only, `drawFill` drops its style arm, the REFUSING line above is gone from lookT and styleMergeT, and every formsPop row reads as banked (hand-framed fixtures calling mergeStyles first, as textT, styleScopeT and italicT do). Engine code: on a branch.
**Owner:** Clod, when Tony rules it. **Size:** not measured.
**Attempt log:**
- 2026-11-14 (SEQ 656) STOPPED BEFORE BUILDING, on the dispatch's own condition (a banked row would move). Read, not built, no branch made. Two things. (1) THE READ IS NOT REDUNDANT FOR A FILL: a style spells its fill `fillColor` and a field spells it `fill` (`GroupDraw.twk:422`, `comp = field["fill"]; if !comp comp = styleComponent(field,"fillColor")`), so the merge puts `fillColor` on the field and the floor's read of the held style is still what paints it. For strokeColor, rounded and opacity the names agree and the read is redundant on a laid-out form. (2) EIGHT FIXTURES take a style's box properties through the floor with no layout and no merge: fillReadT, fillHeldT, stylesT, fillCostT (pop.sh, 64 lines name them), dsFill, dsFillJ, opacityT, roundedT (formsPop). fillReadT pins the read by ruling (SEQ 549 R0, R1: own fill first, then the style's fillColor). To rule: does a style spell its fill `fill` (fillColor retired), or does the floor read the field's own `fillColor` after the merge; and are those fixtures respelled to merge first.
- 2026-11-14 (SEQ 657) RULED (Tony): a style spells its fill `fill`; fillColor retires. BUILT, the engine half on branch `f156-floor-style`. Fixture half (trunk): ten fixtures respell and merge before drawing (the eight, styleScopeT, and drawWalkT, found by its row moving); dsFillJ's second fire rewrites the field's own fill. Engine half: `GroupDraw.twk` reads a field's own fill, strokeColor, rounded and opacity only; `drawFill` drops its style arm; the unheld-style refusal moved to mergeStyles. Re-pinned for wording: fillReadT's two no-fill rows and its miss-through-a-style row, formsPop's dsNoFill marker ("it names no fill"). Certified by lookT LK-8: lkC, a style with no fill, 0 refusals; lkBad 1.

### F-155 — OPEN, docketed 2026-11-14 (SEQ 652, Clay's dispatch; row only, no fix; Tony rules it later) — repeatedAttribute: a define keeps a repeated attribute and reads the first

**What:** (kant) a field written with one attribute name twice in a define keeps both, and every read by name gets the first. `pPlain color:=red color:=green zork=1 zork=2;` prints both of each and a subscript reads red and 1. Nothing warns. The proposed cure is a warning by name on a repeated attribute in a define.
**Where:** the define's attribute add (aCTionDefinE, `ruleActions.rtn`); not read for this row. GroupItem's merge is not the cause: it skips a name already there (`GroupItem.twk` mergeAttributes).
**Evidence:** measured 2026-11-14, `IncantForms/WorkingOn/styleProbes/p1b`: `pPlain color=red color=green zork=1 zork=2 fill=white fill=wall width=20 width=10;` and `subscript reads color #ef2b2d fill #ffffff zork 1 width 20`. Virtual and plain names behave the same. Templates rely on repeats (Topics/forms: `DowN=GaP ... DowN=StridE` keeps each value, drawFieldsT DF-5), so a warning must spare them or be ruled against them.
**Done when:** Tony rules it; if a warning, a pop.sh row pins the warning by name and a second row pins that a drawing template's repeats do not warn (or do, as ruled), with an H7.
**Owner:** Tony to rule; then Clod. **Size:** not measured.
**Attempt log:** none.

### F-154 — OPEN, docketed 2026-11-13 (SEQ 650, Clay's dispatch; row only, no fix) — listenerNotItsArgument: a listener's action is not handed the listener as its `argument`

**What:** `Commands.rtn:308` says a listener's method or action is "handed the listener". For an action that is not what the body sees: inside the listener's `code={ }`, `argument` is not the listener. A request that is also the listener (`ibReq path=... form:=IBkant listenTo:=ibPage code={ redrawForm(argument); }`) is refused by setFrame: "its request holds no form". So a request and its listener cannot be one field, and IBkant needs both `ibReq` and `ibHears`.
**Where:** `GroupItem.twk:1639` runNotified, the action arm: `or notified.actionType  processAction(notified);`. processAction is handed the listener as the action to run; nothing on that line sets the action's argument. Read, not traced: which field `argument` is in that body was not measured.
**Evidence:** measured 2026-11-13 (kant, trunk binary, a scratch copy of tester). The listener fired once on `click(ibClickFields)`; `argument.taG` printed `argument`; `redrawForm(argument)` and `redrawForm(*argument)` both gave `setFrame: REFUSING argument -- its request holds no form` and no PDF. The same request passed by name (`redrawForm(ibReq)`) draws.
**Done when:** either the comment says what the action is handed, or a listener's action reads its own listener through `argument` and a formsPop row pins it: a field that is both request and listener redraws on one write, with an H7.
**Owner:** Clod, when Tony rules which. **Size:** not measured.
**Attempt log:** none.

### F-153 — NOT A DEFECT, MEASURED 2026-11-22 (SEQ 747, windows stroke 0, on branch windows-f153; Tony buys) — windowHidesGlobals: docketed 2026-11-10 (SEQ 589 R6) as "once a window opens, the collector scans no global but the controller". It still scans them.

**What:** `openWindow` (`guiHost.mm`) calls `GC_set_no_dls(1)` to dodge AppKit's root-set limit, which stops libgc scanning EVERY image's data segment, ours included. It roots `GroupControl::groupController` and (SEQ 589) the form, nothing else. With the node classes collectable (GC stroke 2, branch gc-collect), any engine object held only by a raw-pointer global is then collected while the window is open: the JIT globals in `jitContext.h` (`gJitLastAction`, `gJitCurrentAction`, `gJitArgOrigin`, `gJitDotSeeded`, `gJitProbeCarrier`, `gChanPendGroup`, `gChanStkGroup[]`, docs/gcRecon.md 3a), `gParseActive` while its frames are off the stack, and any `static GroupItem*` in a .mm. The std::vector / map globals are safe (their storage is uncollectable and scanned).
**Where:** `guiHost.mm` (openWindow, the `GC_set_no_dls(1)` line); the globals above.
**Evidence:** read, not run -- windows are not a target yet (R6: do not certify a window run), and no fleet fixture opens a window.
**Done when:** a window run with the node classes collectable, under GCSTRESS, survives a relayout with the JIT active, and a row says so.
**Owner:** Clod, when windows become a target. **Size:** not small -- the candidates are a census of every raw-pointer global holding an engine object plus one `GC_add_roots` range each, or one uncollectable root table they all live in, or a narrower no-dls (register our image's data segment by hand after the switch).
**Attempt log (SEQ 747, 2026-11-22, branch windows-f153; no cure built, none needed):** the row's What was read from guiHost.mm's own comment, never run. A probe (`windowRootProbe`, guiHost.mm: 8 collectable blocks held only by bss globals of ours, 8 by data globals, 8 by hidden pointers as the known-bad end, 8 by an uncollectable array as the known-good end; one collection) reads 8 / 8 / 0 / 8 kept before any window -> the same 8 / 8 / 0 / 8 under an open offscreen window with `GC_get_no_dls()` 1: the switch stops libgc registering images loaded from then on (197 load when the window opens, 476 to 673) and keeps the roots it has, ours among them -> control `WINDOW_CLEAR_ROOTS=1` (every static root dropped at the open, the controller re-rooted: the state this row described): 0 / 0 / 0 / 8, on 15 runs of 15, so the probe sees the feared state -> the done-when run: resizeLightT's two relayouts under the open offscreen window with a compiled action fired before and after (`testing`, `jitRefire`), GCSTRESS=1000 and 20: exit 0, pages and points = resizeLightT's by value, compiled count 3 then 6 -> THE SAME RUN UNDER THE CONTROL ALSO PASSES (GCSTRESS 1000 and 20), so the relayout run cannot see a hidden global (H17); the probe rows carry the claim -> rows: `genLadder/formsPop.sh` windowGcT (7), the control run on every pass. Not measured: a VISIBLE window inside `[NSApp run]` (stroke 5). Also measured: `WINDOW_KEEP_DLS=1` (no switch at all) aborts nothing offscreen -- the root-set storm the switch was for did not appear (docs/cleanupList.md).
**Attempt log:** SEQ 589 (branch gc-collect): Layout->base, the small half, fixed -- openWindow holds the form in a GC_MALLOC_UNCOLLECTABLE cell (a Layout is an Objective-C object in malloc memory, never scanned; `selection` is declared and never written). This half docketed.

### F-152 — CURED, BOUGHT 2026-11-09 (SEQ 573; cause SEQ 572; on trunk at seal 401) — pdfHeapStomp: a CoreGraphics thread allocates through our single-threaded collector; the free list ends up holding text

**What:** `incant/pop/firstPdfT` exits 139 (once 134) on about 4 runs in 10, at random points, so formsPop's firstPdfT rows read anything from all green to exit/sentinel and PD-2..PD-4 red. Seals 394 and 397 recorded formsPop row for row on lucky runs. The crash is in `GC_generic_malloc_uncollectable` under an ordinary `operator new` (`GroupItem::addGroup` from `interpretXPaccum`), on a free-list pointer that is TEXT: the two captured fault addresses decode as `pdfRead` and `driveRep`. Heap corruption: something writes a string into a freed or uncollectable block, and a later allocation trips on it.
**Where:** ~~The likeliest writer is forms step 4's GroupDraw code ... inferred from the bytes, not measured.~~ **MEASURED 2026-11-09 (SEQ 572): no writer in our code. A system thread allocates through the collector, which is built single-threaded.** `-lgccpp` (`Groups/lib/libgccpp.a`) replaces the global `operator new` / `operator delete` for the WHOLE PROCESS (gc_cpp: GC_malloc_uncollectable / GC_free), and `Groups/lib/libgc.a` carries no thread support (no GC_allow_register_threads, GC_pthread_create, GC_register_my_thread; no GC_THREADS in the project), so its allocator takes no lock. `readPDF`'s CGPDFDocument starts CoreAnalytics, whose dispatch-queue thread calls our `operator new` (lldb, first try: thread #3, queue `com.apple.CoreAnalytics::Client`, `FrameworkConfiguration::create`) while the main thread allocates. Two threads on an unlocked free list: the link words end up holding text. **STOPPED by SEQ 572's clause "the cause is the collector itself"**: every cure is in the collector's build or replaces the process-wide allocator (TODO line 651's ruling).
**Evidence:** measured 2026-11-09 in **kant** (fixture), trunk binary built bare 09:41: firstPdfT alone 10 runs, `0 139 139 0 139 0 0 0 0 139`; with kantGrammar put back to `76e547e9` (before SEQ 571; firstPdfT does not load kantGrammar), `139 139 0 0 0 0 139 0 139 139` -- not SEQ 571's. formsPop three runs: 44, 43, 42 green. lldb: `EXC_BAD_ACCESS address=0x64616552666470` ("pdfRead"), frame 0 `GC_generic_malloc_uncollectable + 116`, frame 2 `GroupItem::addGroup GroupItem.mm:310`.
**Done when:** firstPdfT exits 0 with its sentinel on 20 runs of 20, and the writer is named.
**Owner:** Clod, on Tony's word. **Size:** small once ruled (either cure below is one build setting or ~20 lines).
**Cures, for Tony's ruling (none built):** (a) rebuild libgc with threads (GC_THREADS) and call GC_allow_register_threads at start, so the allocator locks; a foreign thread's uncollectable blocks are never freed anyway, so its unscanned stack costs nothing on that path. (b) our own global operator new / delete in place of libgccpp's: off the main thread go to malloc / free, and delete sends a non-GC pointer to free (GC_base) and leaks a GC block freed off-main. (c) neither, and keep CoreGraphics' PDF reader out of the process -- not available: the system starts the thread.
**Attempt log (SEQ 572, 2026-11-09, trunk binary built bare 09:41, rates over N=40, firstPdfT copied and patched, each variant diffed against its parent):** baseline 24 / 40 crash (23 x 139, 1 x 134) -> drawWalkT (bitmap only) 0 / 40 -> no readPDF and no pixel reads 0 / 40; and also no closePDF 0 / 40; also no drawWalk 0 / 40; no openPDF 0 / 40 -> readPDF with NOTHING after it 0 / 40; readPDF then only `fpdX = ...` assignments 22 / 40; readPDF + fpdAt, no pixelAt 27 / 40 (pixelAt not needed; readPDF plus later allocation is) -> pdfRead holds no data before or after readPDF, so gText / gPointer sharing a union destroys nothing here (falsified) -> GC_DONT_GC=1 (no collection at all) still 26 / 40: not a collection freeing a live block, so a pointer the collector cannot see is NOT the cause (falsified) -> lldb: operator new entered off the main thread during readPDF, CoreAnalytics -> libgc.a has no thread symbols. STOPPED, nothing reverted (nothing changed).
**Attempt log (SEQ 573, option (b) ruled):** `gcThreads.mm` (Groups `2044e819`, TOK `39c7f61`, branch f152-cure): our ten global new / delete operators in place of libgccpp's; main thread = libgccpp's calls (GC_malloc_uncollectable, GC_throw_bad_alloc, GC_free when GC_base), other threads = malloc / free by malloc_size, collector never called off-main -> firstPdfT 0 / 120 crash; off-main per run: 36 new, 34-35 delete (once 1 / 1), collector blocks deleted off-main 0 in 23 runs (none leaked) -> H7 (every thread to the collector again): 25 / 40 crash; restored md5-identical (ed518966), rebuilt, 0 / 40 -> pop.sh row for row (3218, FAIL = bank), formsPop = capture on 20 of 20 runs. Done-when's 20 of 20 met six times over.

### F-151 — CURED, BOUGHT 2026-11-09 (SEQ 575, option E; on trunk at seal 404) — expressionLosesAssign: EXPRESSIOn compiled through the rule door assigns nothing, silently

**What:** with F-146's cure in, every assignment EXPRESSIOn handles reads QR 0 compiled, with no refusal and no degrade line, where the interpreted rule assigns. `qr = qa < 3;` also refuses `+% -- an operand that is nothing` compiled. This is the recon's "second mechanism" (`docs/f146Recon.md` section 2); F-146 removed the guard that used to sit on top of it.
**Where:** ~~not read ... the chain walk of a compiled rule.~~ **MEASURED 2026-11-09 (SEQ 574 recon, read-only): ONE mechanism.** The chain loop runs identically compiled (tapped per pass: same tokens, `target` = the instruct at its end). What breaks is the closing slots, `incant/kantGrammar:595/598/601/602`, `target = cmpP;` / `logP` / `asgP` / `asgO`: compiled, `target` holds NOTHING after the `=`, though the slot itself is right (asgP `instruct`, length 3 after its `+%`). cmpP, logP and asgP are holders written by `:=` inside the loop's arms, which hand over whole at build, so their writes are never noted (operatorRungRecon section 10's ITERATe miss); the compiled `=` (`jitEmitAssign`, `jitEmitters.rtn:1160`) then takes its scalar path (`:1302`) instead of the node path (`jitAssignNodeRT`, `:58`), and a holder's group does not cross -- read from the source, not traced in IR. The compare shape's `+% -- an operand that is nothing` is the same loss one step later (`target = cmpP` empties target, then `*asgP +% *target` reads null). **One-variable test, scratch copy only:** the four lines respelled `target := *X;` -> all eight shapes compiled = interpreted, walk unchanged.
**Evidence:** measured 2026-11-08 in **emitted** (kant source), branch `f146-cure` binary, `incant/pop/ruleXpresT`'s preamble with `jitterRule(EXPRESSIOn);`, `qa=2`, one process per road. All exit 0, sentinel present, `built 1 fired 1`:

| statement | interpreted | compiled |
|---|---|---|
| `qr = qa;` | QR 2 | QR 0 |
| `qr = qa + 1;` | QR 3 | QR 0 |
| `qr = - qa;` | QR -2 | QR 0 |
| `qr = 4;` | QR 4 | QR 0 |
| `qr = qa < 3;` | QR 1 | QR 0, plus `REFUSED instruct -- Operator +% -- an operand that is nothing` |

**Done when:** each shape compiled = interpreted by value, exit and sentinel, as fleet rows beside ruleXpresT's. EXPRESSIOn is F-146's first customer (SEQ 555), so this gates it.
**Owner:** Clod, when EXPRESSIOn's gate opens. **Size:** not known.
**Attempt log:** SEQ 574 recon (2026-11-09, trunk bare, scratch only, tree md5-identical): today's trunk, through jitterRule(EXPRESSIOn), qa 2 qb 3: `qr = qb` 3 / pre, `qa + qb` 5 / pre, `- qb` -3 / pre, `4` 4 / pre, `qa < qb` 1 / pre + `REFUSED instruct -- Operator +% -- an operand that is nothing`, `qr = fId(qa)` 2 / pre, `- - qb` 3 / pre -- all silent (exit 0, no refusal but the compare's); `qa < qb < qc` refuses alike on both. Walk native 7 handed 2 (Q4: 6 / 2). Build degrades: `:=` no emitter, two derefs of `cur`, a bare read of acU. None of the five original shapes cured by stroke 2, F-146, SEQ 570 or SEQ 571; F-146 only removed the guard lines that sat on top. Scratch respell of 595-602 to `target := *X;` cures all eight.
SEQ 575 (option E, branch f151-cure `d00a0e79`): census first, temporary tap restored md5-identical -- compiled = with a named, uncomputed, non-frame source holding neither a count nor a number at build: fleet 3 sites, all `incant/pop/jit/jitSelfFn` (sf / sfDrive), jitLadder the same 3 twice; 0 movers registered -> rows on trunk `2ae993d0` (ruleExprT 8 shapes, jitAssignHolderT: compiled `t = h` read a pointer's bits, 52032688), 9 born red -> cure in `jitEmitAssign`: such a source goes through jitAssignNodeRT at run time -> pop.sh 3278 -> 3287, exactly the 9; jitLadder row for row (jitSelfFn's values unmoved) -> H7 (cure removed): unwritten, the +% refusal and the address back; restored md5-identical (342c3b1f).


### F-150 — ✅ CLOSED 2026-11-08 (merged de2a8905, bought by Tony, SEQ 562 R0; cure 95dbaa2f, rows d5964914) — argumentReadsPreStore: an inlined callee's `argument` reads the caller's field from before its `=` stored

**What:** a caller passes `kk=1` to a callee the jitter inlines; the callee's `if argument == 1` compiles against kk's value from BEFORE the store. jitEmitAssign's scalar arm stores into kk's slot and leaves kk's build value as the seed's load; followArgument's jitting arm follows the inlined `argument` to kk and the compare reads that load (the slot at entry). Silent: exit 0, no refusal, degrade 0. It is what jitterT's JTT showed under stroke 2's route (1 against 2); on trunk JTT's compare hands over (`*jtRead`, a holder a handed-over `:=` wrote), which hides it.
**Where:** `jitEmitters.rtn` jitEmitAssign, the scalar arm's `b->CreateStore(v, target->jitData->jitSlot)`.
**Evidence:** trunk `678e718c`: incant/pop/jitArgStaleT (on the branch) jitted 0 hits, interpreted 2. Scratch build with the route on (flag out, inline guard out, walk admits `:=` `+%` `*`): JTT 1; the route restricted to `:=` alone, 1; to `+%` alone, 2; the pre-mem2reg IR's compare reads `%frame`, the load before `store i32 1`.
**Done when:** jitArgStaleT's jitted row reads 2, and with the route on JTT reads 2.
**Owner:** Clod. **Size:** one line.
**Attempt log:**
- 2026-11-08: clearing the node in flight after a routed fire -> JTT still 1; not the mechanism, reverted (scratch only).
- 2026-11-08: the target's build value set to the stored v in jitEmitAssign's scalar arm (95dbaa2f) -> jitArgStaleT 2, route-on JTT 2. H7 (cure out, single fixture): route off, jitArgStaleT 0 and JTT 2; route on, JTT 1 and jitArgStaleT 0. Branch pop.sh 2981 green = 2976 + 5, FAIL rows identical to R00's by name; route-on scratch moves only pc's witness and nh (F-146), the census's other two.
- 2026-11-08: merged to trunk (de2a8905); bare tokall = the branch, pop.sh = the branch's run row for row but acceptStartT's address (H3) -> certified by `jitArgStaleT jitted: an inlined callee's argument after the caller's kk=1` = [2].

### F-149 — DOCKETED (Tony, SEQ ___ R0, 2026-11-07) — jitAwareCommandHandedOver: displayFill's own jit emitter is never reached; the call runs at run time

**What:** `displayFill` is a jit-aware command: under jitting it emits a native call to displayFillRT (`jitEmitFill`). Since SEQ 384 R1 (`b258208e`, 2026-10-19) `jitOpEmits` decides before dispatch whether a call emits, and for a command it admits only `jitTrace`. So `displayFill` is handed over: `JIT DEGRADE #1: a command call -- its statement runs at RUN time ... displayFill`, `jitDegrade count = 1`. The pixels stay right (the statement runs per fire, at run time); what is lost is the native emit.
**Where:** `jitEmitters.rtn` jitOpEmits, the command branch (`return (void*)tb->gMethod == (void*)&jitTrace;`); `displayFill`'s gate, `jitEmitters.rtn:43`.
**Evidence:** measured 2026-11-07 on trunk's binary and on fill-page's alike: `genLadder/formsPop.sh` 13 green, 1 red, the dsFillJ row "degrade count 0" (marker `jitDegrade count = 0` absent). formsPop is not on the seal checklist, which is why it went unseen for three weeks. The fill-page step did not move it.
**Done when:** dsFillJ reads `jitDegrade count = 0` and its two fires keep their pixels, with an H7: the command's admission removed, the degrade returns. A likely shape is a list of jit-aware commands beside jitTrace; not ruled.
**Owner:** Clod, when Tony rules it in. **Size:** probably one line, not measured.
**Attempt log:** none.

### F-148 — DOCKETED (Tony, 2026-11-07) — refusalNamesTheList: F-147's refusal names the internal list, not the rule and the part that refused

**What:** `REFUSED ifArms -- Operator +% -- an operand that is nothing` names kantGrammar's internal list. It should name the rule and the part that refused, for example If's condition.
**Where:** `Instruct.rtn` opAddAttribute's `nullAttach` line, which has only the target to name.
**Evidence:** `incant/pop/refusedCondT`'s rows pin the list names: ifArms, whileArms, doArms, forArms, retArms, instruct.
**Done when:** those rows read the rule and the part, re-pinned with a sentence. It gets fixed when refusal contents get their turn; not now.
**Owner:** Clod, when refusal contents get their turn. **Size:** not known.
**Attempt log:** none.

### F-147 — ✅ CLOSED 2026-11-07 (`1acd2557`, landed by the rule-for merge; null-attach bought by Tony) — refusedConditionCrash: a refused condition or value crashes the new road's build, interpreted, at exit 139

**What:** a rule that reads a child EXPRESSIOn which refused gets null from `**EXPRESSIOn`, attaches it, and dies. `if qa qb + 1; print 1:;` prints `REFUSED + -- a list of adjacent operands ...` and then exits 139, with every later statement gone.
**Where:** kantGrammar's If (`ifArms +% *cond`), and the same shape in ELSEIf (its action), WHILe, Do, FOr's source, BRANCh's return value, INVOKEr's argument. The crash is in `opAddAttribute`, argument null. **New road only** (kant build); the old road not measured for this. Not a compile defect: no jitter involved.
**Evidence:** measured 2026-11-07, scratch parses at each of the seven rules' roots, exit 139 on all seven, and four shapes through STARt, exit 139 on all four; the then, else and statement arms of the same rules refuse cleanly at exit 0, because they already check.
**Done when:** each refuses by name and the next statement runs, with a fleet row at each rule. Blocks a compiled-equals-interpreted row on that shape (`docs/ruleJitCensus.md`).
**Owner:** Clod. **Size:** one line, by ruling (SEQ 556 R1).
**Attempt log:** `opAddAttribute` refuses a null by name, rather than a guard in each rule -> refusedCondT's 33 rows green, 11 shapes, all exit 0 with the next statement run. H7, refusal removed: all 11 exit 139, restored md5-identical. Certified by pop.sh's refusedCondT rows.
**Census, who passes null:** the operator is reached only by dispatch (`'+%' operateMethod=opAddAttribute`, incant/setup:173; no direct caller in tok source). Over the whole fleet and the ladder the refusal fired 11 times, all refusedCondT's: ifArms (If, ELSEIf), whileArms, doArms, forArms, retArms, instruct (INVOKEr). Nobody can rely on attaching null: before the cure it was an unconditional null deref at `argument.isLIST`.

### F-146 — DOCKETED (Tony, SEQ 554 R2, 2026-11-07) — compiledRuleEnding: a compiled rule can only hand back its label, so a refusal, running off the end, and a label holding a count all end in the guard's refusal

**What:** a rule compiled through the door (`jitterRule(X);`) that refuses mid-body or runs off its end finishes with return kind 1, a boxed count. The door's guard refuses by name and adopts nothing, so nothing wrong is adopted, but the rule does not match the interpreted road: running off the end interpreted adopts the last statement's value. Separately, read and not run: `jitStmtRTValueRT` follows a returned holder and boxes it if what it holds is a count, so a compiled `return *actionLabel` over a count-holding label would hit the same guard. `EXPRESSIOn` is the rule that can (`instruct = kind`, kantGrammar:554).
**Where:** `GroupActions.rtn` processAction's door (`ruleDoorGuard`); `jitEmitters.rtn` `jitStmtRTValueRT`, and the kind 1 start in `jitBuildFunction`.
**Evidence:** `incant/pop/ruleDoorT`'s RG rows in pop.sh: FELLOFf interpreted reads `ANS 1`, compiled `ANS untouched` with one guard line; REFUSEs reads `ANS untouched` on both, compiled with one guard line. H7: guard removed, FELLOFf compiled reads `ANS 1`.
**Done when:** a compiled rule ends every way the interpreted one does, and the guard is deleted or unreachable, with FELLOFf's compiled row re-pinned. Needed before `EXPRESSIOn` or a wider gate.
**Order (Tony, 2026-11-07):** follows the operator rung and comes before If. If, ELSEIf, WHILe, Do and BRANCh stay safe meanwhile, with the guard's extra refusal pinned, as FOr's RF-O is. **Tony, SEQ 555:** F-146 is the gate to the rest of the grammar, EXPRESSIOn first. Whether both roads should refuse a rule that runs off its end belongs to its cure. Branch merged (aa25fc3c). Blocked rules, per the census: XPRESs, INVOKEr, TOPSTATEMENt, EXPRESSIOn.
**Owner:** Clod, when the gate widens. **Size:** not known.
**Attempt log:**
- 2026-11-08 (SEQ 567 R3, branch `f146-cure`, cure 0c85b12c): a label holding a group leaves as itself and a new-road holder as the holder (jitStmtRTValueRT, the i32 unchanged); a native return of a label leaves as the node (IR-only); a second channel, gJitRetEnding (0 returned, 1 ran off its end, 2 refused), beside the kind; an armed exit leaves kind 0; the guard and nh's refusal deleted; a rule that runs off its end is refused by name on both roads, and a compiled refusal is re-armed at the door. -> pop.sh 3003 -> 3013: exactly the 10 registered born-red rows went to their intended values; FAIL rows otherwise identical by name. jitLadder exit 0, printPop exit 0, decodePop / formsPop / frontier = captures but the binary echo, ddPop 5 / 1, canary 447.
- First build moved 3 unregistered rows, all mine: RO-6 (`ruleOffEnd` matched `ruleOf` -- renamed); newReturnKindT RS (a string literal in an action body is itself a parse label, so "a label leaves as itself" changed the i32 -- narrowed to "never follow a label to a count", i32 unchanged); ruleDoorT REFUSEs compiled read `ANS it1` (the epilogue clears the arm, so the caller saw no refusal -- the ending channel's 2 and the door's re-arm). Second build: 0 unregistered movers.
- H7-1 (the follow and the label decay restored, single fixtures): nh 7:5, XPRESs `qr = qa + 1` compiled QR 0 (interpreted 3), now silent. H7-2a (the armed exit's kind 0 removed): a compiled action that refused adopts a box, `ANS 1` (interpreted `ANS it1`); the rule door stayed green, masked by the ending channel (H17), so the new ruleDoorT RA rows (e406b792) carry it and go red on that build. H7-2b (the refused ending removed): compiled REFUSEs gains a false "ran off its end" refusal, 0 -> 1. Cure restored md5-identical each time; pop.sh 3016 = 3013 + 3 RA rows.
- EXPRESSIOn still wrong compiled, silently: docketed F-151.

### F-145 — PARKED (Tony, SEQ 539 R1, 2026-11-06: recorded, not cured; the old road is retiring) — oldRoadLoopHang: the old road hangs on a refusal in a loop with a literal condition

**What:** `while 1; x = hz - 1;` and `do x = hz - 1; while 1;`, with `hz` a holder, refuse once and never end on the old road. Measured 2026-11-06 in **kant**, on the old road: exit 142 under a 6 second alarm, one refusal printed. The new road ends the action (SEQ 537 R1, on branch `refusal-ends-action`).
**Where:** the old road's `aCTionWhilE` / `aCTionDO`, not read. `oWhile1` and `oDo1` stand defined and uncalled in `incant/pop/refusalEndsT`.
**Evidence:** each shape alone under an alarm; the `for` and `if` twins end.
**Done when:** both shapes end the action, and `refusalEndsT` gains their old-road twin rows.
**Owner:** parked by ruling. **Size:** not known.
**Attempt log:** none.

### F-144 — ✅ CLOSED 2026-10-27 (merged 4f0937ca, SEQ 433) — staleTempField: an arithmetic operator's "cannot apply" guard asks the SHARED tempField whether THIS call wrote, so it hands back the previous computation's value

**What.** When no arm of `opPlus` writes (an operand it cannot add, e.g. an unrun instruct), its guard
`if !tempField.data` reads the shared `ruler.tempField`, which still holds the LAST interpreted computation's
value -- so it returns that value instead of its named refusal. **Severity: wrong answer at exit 0, silent** --
and it masked TC-9's H7 (SEQ 431). One channel, two meanings: "the value in flight" and "this call wrote".
**Where.** `Instruct.rtn` -- opPlus (:778), and the same guard shape in opDiv (:279), opMinus (:598), opMultiply
(:695), opUnaryMinus (:1121). Measured on opPlus only (**road: interpreted**, reached from testOP's
`op.operat(argument,target)`, GroupActions.rtn testOP). The other four share the text, not a measurement.
The kant road (a plain kant statement handing `+` a group) is NOT measured: two probes truncated before the row.
**Evidence.** 2026-10-27, trunk 06638791, TC-9's input with testOP's two run lines removed (H7, reverted, md5 =
trunk, rebuilt): fNest never runs and the chain still reads 10 -- the kant line's own result. Varying only the
kant line: `kv = 70 + 7` -> chain 77; `kv = qa + qc` -> 6; `kv = fNest(70)` -> 71; a literal `kv = 77` (no
computation) -> 0 with `REFUSED instruct -- Operator + -- cannot apply to these operands`. TC-8 under the same H7
reads 0 with no refusal: opMultiply's count arm wrote, so the stale guard was not reached.
**Done when.** A `+` whose arms write nothing refuses by name whatever ran before it, pinned by a row that runs a
computation first and then hands `+` an unrun instruct (TC-9's H7 red by value is the natural H7 for it).
**Owner.** Clod (SEQ 432 R0: (A) ruled -- each operator decides by its own write; (B) not taken). Closed on the buy.
```
ATTEMPT LOG
  2026-10-27 filed (SEQ 431) from TC-9's masker hunt; measured only, nothing changed. The parse-time suspect
    (fNest firing during the build, bear-trap #34) is FALSE on live code: traced, fNest runs only at chain time.
  2026-10-27 SEQ 432: the kant road DOES reach every stale check -- `qa + gg`, `qa - gg`, `qa * gg`, `qa / gg`,
    `- sab` after `sx = 70 + 7` read 77 silently; after `sx = 77` they refuse. No operator is "no road".
    Pinned on trunk, born red: incant/pop/staleTempT ST-1..ST-5, controls SC-1..SC-5 (d57e5a32).
  2026-10-27 built on op-own-write (ccd71b04): a local `wrote` in each of the five, set in the arm that writes;
    opPlus also refuses a null target (R1). Generated diff: those five functions only; canary 374.
    -> ST-1..ST-5 green (9, one refusal), SC unmoved; TC-10 139 -> named refusal; TC-3 moved too (same refusal).
    H7 own-write -> tempField read: ST-1..5 back to 77, no refusal. H7 testOP's run removed: TC-9 refuses by name
    (was the leaked 10). md5 = fix after each.
  2026-10-27 BOUGHT (SEQ 433 R0): merged 4f0937ca; bare tokall changed nothing; rebuilt; pop.sh 1859 and jitLadder
    = the branch certificate run row for row; canary 374. Branch deleted (live, GitHub; no clone existed).
  POP: staleTempT ST-1..ST-5 sr / refusals = [9 1]
```

### F-143 — labelHolder: a rule's label reaches its code as a HOLDER, so bare `iterate x on lab` refuses and `$$lab` shows a label inside a label

**What.** In a rule's `code={ }`, the name of a labelled term (`lizted` in `lizted=entries+`) is not the label; it is
a code local that HOLDS the label. `iterate grup on lizted;` refuses `it holds a pointer, not a list; write *lizted`;
`*lizted` walks. In Xcode `$$lizted` shows a node tagged `lizted`, isLabel, no list, whose group is ANOTHER node tagged
`lizted`, isLabel, with the list -- Tony: "beyond confusing". **Severity: design question, not urgent** -- `*lab` is
the working spelling today.
**Where.** `GroupActions.rtn:648-649` (processAction, labelToLocals): `result.group = grup; result.isLabel = true;`.
The `isLabel` there is not a label claim -- it exempts the local from the entry clear at `:659`, so one flag carries
two meanings (one channel, one meaning). The iterate refusal is `ruleActions.rtn:596-602`, which follows a holder
only for `isArgument` (ArgBinding, ruled 2026-09-05).
**Evidence.** 2026-10-07, Tony's tester `testListed` (`IncantForms/WorkingOn/tester`), lldb at the refusal
(GroupRules.mm:778) on the renamed control: the code's `lizted` (parent CodE) has groupList nil and isGROUP; its group
is the minted label (labelOf = the term, parent testListed) with 3 children -- `righty`, a label still tagged `entries`
(the 22, never unwrapped by attachLabel's repeat branch), `++`. `iterate grup on *lizted;` walks 3, exit 0, sentinel.
**Options, none ruled.** (1) ArgBinding for labels: widen its THREE sites (runOP's followArgument, aCTionIterate's
argumentBINDING, jitEmitBareRead) from `isArgument` to `isArgument || isLabel` -- bare reads work, `$$` still shows the
pair. (2) Make the local a FACE of the label (share its groupBody) -- `$$` shows one node, but recursion's frame save
(`GroupActions.rtn:1078`, content copy + clear) would clear the caller's label and its restore (`:903`) writes a saved
body into a live label (bear-trap #50) unless label locals save the body POINTER; the local's own body needs a new
tok-declared field; and every existing `*lab` in rule code changes meaning (census owed). (3) Leave it; give the
don't-clear exemption its own flag so the local stops wearing isLabel -- the `$$` view then reads as a plain holder.
**Done when.** Clay and Tony rule on bare label reads; then the ruled option with a fleet row (bare iterate over a label
local) and its H7.
**Owner.** Parked, Tony -- ruling needs Clay (2026-10-07).
```
ATTEMPT LOG
  2026-10-07 filed from Tony's tester; measured only, nothing changed.
```

### F-142 — labelCollision: a rule term named like a global SHARES the global's body, and the label binding then writes into it

**What.** `testListed isRule listed=entries+ ...` with `Utilities` in the search list: the term `listed`, the global
`Utilities.listed` (incant/utilities:130, listRules' visited set) and the code's `listed` local are three nodes on ONE
groupBody. So `entries` lands in the global's list, and at each fire processAction's binding (`result.group = grup`)
writes the label pointer into the global and into the grammar term too. **Severity: real defect** -- a rule term
silently mutates a global it merely shares a name with.
**Where.** Code side: `resolveName` (`ruleActions.rtn:1632`) -- in the rule's CodE, `owner.getAttribute` misses,
`locate("listed")` returns the Utilities global, and `owner.addAttribute(result)` adds that global. Define side (how
the term came to share the body): NOT measured.
**Evidence.** 2026-10-07, lldb at GroupRules.mm:778: `locate("listed")->groupBody == source->groupBody` true, and
`source->groupBody == labelOf->groupBody` (the term in testListed) true; Utilities.listed listLength 1 (`entries`).
At resolveName (GroupRules.mm:9924, owner CodE) the found `listed` has parent Utilities. Control: the term renamed
`lizted` -- the code local is fresh (no list, own body).
**Done when.** A rule term whose name matches a global in the search list leaves the global untouched (fleet row: the
global's listLength before and after a define plus a fire), H7 red with the fix removed.
**Owner.** Unassigned -- Tony to rule (2026-10-07).
```
ATTEMPT LOG
  2026-10-07 filed from Tony's tester; measured only, nothing changed.
```

### F-141 — dirCheckFlicker: `dirCheck.sh` reports DIFFERENT disarmed directives dark on the same tree

**What.** On one unchanged tree, run to run, the set of PARKED (disarmed) directives `genLadder/dirCheck.sh` reports as
injecting nothing varies. **Severity: instrument noise** -- no armed directive has ever read dark, so no seal has been
wrong; but a dark reading that flickers cannot be trusted to mean "the anchor matches nothing".
**Where.** `genLadder/dirCheck.sh` (its per-directive loop: tok the target with one armed scratch directive, count `>`
lines against the bare snapshot). Whether the variance is tok's or the script's is NOT measured.
**Evidence.** 2026-10-05, trunk 5cbd9b3, four back-to-back runs: 3, 4, 3, 3 dark. Always dark: `generateCode generating`
(method gone), `processCode processingCode`, `addGroup starting`. Sometimes dark: `parseContainer starting` (1 of 4),
`copyOf starting` (an earlier run that day), `runRule if` (once, seal 64).
**Done when.** Repeated runs on one tree give one dark set, pinned by running the script N times and comparing.
**Owner.** Clod (SEQ 307 R1). Until fixed, a dark DISARMED directive is a WARNING (the script prints `WARN dark`); an
ARMED dark directive still fails the seal.
```
ATTEMPT LOG
  2026-10-05 filed (SEQ 307 R1) from seal 67's four runs; measured only. dirCheck now labels a parked dark directive
    `WARN dark` and says so at its foot; its exit rule is unchanged (it already failed only on an armed dark).
  Not a citizen in incant/fixits: the repro is a shell instrument run N times, and incant has no `system` command
    (cut, deepClean) -- an incantation could not run it, so fixitNag would count it MISFILED.
  2026-10-26 seal 221's checklist (trunk d84fc89a): ONE pass read 52 of 57 inject (53 is the capture); output NOT kept, so
    which directive went dark is unknown. Two reruns on the same tree read 53 = docs/sealCaptures/dirCheck.txt byte for
    byte. Measured only (SEQ 422 R-C).
  2026-10-26 seal 223's checklist (trunk 98b359dd): 52 of 57 again, OUTPUT KEPT this time -- the one extra dark is the
    PARKED `push if before` (groupDirectives line 307, GroupItem.twk; "injected NOTHING"), which the capture reads as +2.
    The immediate rerun on the same tree read 53 = capture. A new member of the sometimes-dark set; measured only.
  2026-10-28 seal 242's checklist (trunk 0fc18ad9 + TODO.md only): 51 of 57, and for the FIRST time an ARMED directive
    read dark -- `ensureGuard "if isCondition" before` (groupDirectives line 241, GroupItem.twk; capture +7) -- so
    dirCheck FAILED (exit 1); with it the parked `setGroup starting` (line 316, GroupItem.twk; capture +2). Output KEPT:
    docs/sealCaptures/dirCheck.flicker-2026-10-28.txt. Two reruns on the same tree read 53 = capture, exit 0. The
    severity line above ("no armed directive has ever read dark") is dated by this entry. Measured only (SEQ 444 R2).
  2026-10-28 seal 244 (SEQ 446), two more first-pass flickers, both PARKED, both clean on rerun, output kept in
    docs/sealCaptures/dirCheck.flicker-2026-10-28b.txt: seq-stroke c7c6078f read 52 (`ensureGuard endSetGuard`, line 247,
    GroupItem.twk -- untouched by the branch), its rerun 1 read 53 with `generateCode generating`'s dark REASON worded
    differently ("tok found ... injected NOTHING" for "method not found"), rerun 2 = capture byte for byte; trunk 01dc6329
    read 52 (`checkSkip stacked before`, line 343, GroupRules.twk), rerun = capture. Three seals today, a different
    directive each time -- the flicker is now one per seal or so, not rare. Measured only.
  2026-10-28 seal 246, dirCheck now over Directives/* (114 directives, SEQ 448 R2): first run of the session 106 of 114,
    the seal run 105 (`runRule if`, parked, line 223 of Directives/GroupRules), rerun 106 = capture. Same tree, no .twk
    touched between. dirCheck.flicker-2026-10-28c.txt. Measured only.
  2026-10-28 seal 248: first run 104 of 114 -- TWO parked dark at once (`ensureGuard endSetGuard`, `ensureGuard returnGuard
    before`, Directives/GroupItem lines 31 / 34), rerun 106 = capture. dirCheck.flicker-2026-10-28d.txt. Measured only.
  2026-10-28 seal 250: first run 104 again, two parked dark (`pushInput sourceFILE before`, groupDirectives line 351;
    `remove if before`, Directives/GroupItem line 97), rerun 106 = capture. dirCheck.flicker-2026-10-28e.txt. Measured only.
```

### F-140 — ✅ CLOSED 2026-10-04 (merged 8e02d65, SEQ 293) — the new road never writes `failedAt`, so `tell`'s `stoppedAt` reads 0 for every new-road failure

**What.** A drive that fails on the new road reports no failure point: `tell`'s verdict says `stoppedAt 0` where the
old road reports the real offset. **Severity: wrong answer at exit 0** -- the reply is silent about where it stopped.
**Where.** `failedAt`'s only writer is `parse()` (`GroupItem.twk:1338`, old road); `exitFromParse` (`Generate.rtn`)
never writes it. Read by `reportDrive` (`GroupActions.rtn:802`), which `tell` turns into `stoppedAt`.
**Evidence.** 2026-10-03, binary e6952d0d: `incant/probes/failedAtfasP1` and `failedAtfasP2` -- the old road fails
"(a]" at 2 and reports 2; the new road fails "(x)" at 1 and "(a]" at 2 and reports 0 for both, in both processes.
**Done when.** A new-road failure reports its own point, pinned by a row that fails at two different offsets.
**Owner.** Unassigned -- nothing ruled (SEQ 287 R2).
```
ATTEMPT LOG
  2026-10-03 filed (SEQ 287 R2) from failedAtStale's repro; measured only, nothing changed.
  2026-10-03 SEQ 288 R3: waits for stroke 1.2 (per-call state onto the activation) -- a result read after the drive
    returns, not a 1.1 handoff.
  2026-10-04 SEQ 292 item 1 -> STOP: 15,693 old-road failedAt writes had no floor (all under InitiatE). SEQ 186 R1:
    the top-level parse runs on a floor (parseOnFloor, branch stroke12a-floor) -- fleet row for row, no mover.
  2026-10-04 stroke 1.2a on branch stroke12a: ParseActivation.failPoint on the floor, written by the ROOT's own
    failure exit on both roads (SEQ 186 R2); reportDrive, aCTionFailed and reportCodeFail read it; RuleStuff.failedAt
    gone -> incant/pop/failPointT FP-A 0 -> 1 and FP-B 0 -> 2 (new road, two offsets), FP-C 0 -> 1 (old road, a getStuff
    copy); born red on trunk; H7 (root writes nulled) red. Closes on the merge (SEQ 292).
  2026-10-04 SEQ 187 R1-R2 on stroke12a: aCTionFailed handed its own point (ownPoint); failNotRootT FP-N QZ.
  2026-10-04 MERGED 8e02d65 (support 7aa909c), SEQ 293 -> CLOSED. Certifying row: pop.sh `failPointT FP-A new road: a
    failing drive reports its point = [1]` and `FP-B ... = [2]`, on trunk 908 / 1.
```

### F-139 — the baselineTests golden's unpinned lines (SEQ 274 R11): three movers left stale on purpose

**What.** `incant/pop/baselineTests.golden` differs from today's output on both roads (they agree, BN-3/BN-4) at
three places, each left UNPINNED by ruling (SEQ 286 R1) -- goldenDrift clause 2: attribute first, then pin.
  - **lines 44-45** `Saw lightGreen` / `Saw rounded` -> `Saw grup` x2. Attributed: `incant/unitTests:204` prints
    ``Saw grup.taG``, which reads the for cursor's own tag (the cursor is a holder, O7). The respell rides with the O7
    respells, under Tony's name (SEQ 286 R2); re-bless after it.
  - **lines 65-66** `second=56;` / `third=WTF? ...` -> `second;` / `third ...` -- values gone. Unattributed.
  - **lines 70-71** `width=50%` / `stuff text` -> `width=50` / `stuff text=one`. Unattributed
    (`incant/attic/goldenDrift`).
Line 5 (`ifTest test:`, a4422c4's text edit) was re-blessed 2026-10-03 (SEQ 286 R1). **Severity: none today** -- no
row reads the golden's content (pop.sh checks exit code and last line).
**Where.** `incant/pop/baselineTests.golden`; `incant/unitTests:204`; the two clusters' producers unknown.
**Evidence.** 2026-10-03, binary e6952d0d: `diff` of the golden against the old road's stdout (stop lines stripped)
shows exactly these six lines.
**Done when.** Each mover is attributed and re-blessed with its sentence, or ruled a defect and cured.
**Owner.** Tony (the respell); unassigned (the two clusters).
```
ATTEMPT LOG
  2026-10-03 filed (SEQ 286 R1): line 5 re-blessed; 44-45, 65-66, 70-71 listed, nothing pinned.
```

### F-134 — ✅ CLOSED 2026-10-02 (T2, SEQ 263 R4) — RETAGCARRY's trunk road: adopting an action's return and retagging it at attach renamed shared nodes

**CURE, LANDED:** attachLabel's promote arm still installs the adopted node as the parent's label, but RENAMES it only when
the parse owns it -- `lab.labelOf` (a minted label) or `!lab.registry && !lab.parent` (a fresh node nobody else holds).
It never renames a shared sentinel, a registry member or a live field. Census at landing (temporary tap, three
instruments): 3,172 retags of `true`, 19 of registry members and 65 of parented fields stop; 155 fresh parentless
nodes and every minted label are renamed as before. Certificate: pop.sh `retagOwnT` (RT TWO's CerR returns `true`, was
"StatemenT"); H7 -- the unguarded retag put back reads StatemenT. Fleet otherwise unmoved.

**What.** fireLabelMethod adopts an action's return as the label (`stuff.label = stuff.actionMethod(stuff.label)`),
and attachLabel's promote arm then renames whatever was adopted (`pStuff.label = lab; lab.tag = pStuff.ruleName`).
When the action returns a SHARED node, the shared node is renamed for the rest of the run: CerR and PrinT return the
singleton `true`, which becomes "WardeD" and then "StatemenT"; Iterate returns the live field s2C, which becomes
"StatemenT". A silent wrong answer: anything later reading the node's tag reads the rule's name. It is the trunk road
of step 1's RETAGCARRY (which the replay did explicitly); values ruling 1-5 (2026-09-25) makes it unconstructable at
parse-then-fire step 2, where no ordinary action fires before attach.
**Where.** `GroupItem.twk` fireLabelMethod (the adoption, ~:715) and attachLabel's promote arm (~:234-237).
**Evidence.** `incant/probes/retagSharedNode` under traceParse: `RT ONE` -- `ADOPTION kind=PROPERTY rule=CerR
returned=true`, then `attachLabel lab=true ... pRule=WardeD`, `attachLabel lab=WardeD ... pRule=StatemenT`; `RT TWO` --
`ADOPTION ... rule=CerR returned=StatemenT`. And incant/pop/adoptT's trace: `ADOPTION kind=FIELD rule=Iterate
returned=s2C`, then `attachLabel lab=s2C ... pRule=StatemenT`.
**Done when.** A shared or live node returned by an action keeps its own tag through the attach (a fixture reads
`true`'s tag after a top-level cerr, and s2C's after an Iterate), with an H7 -- or the row closes with step 2's value
handoff, named as its certificate.
**Owner.** Clod (SEQ 262 R3).
```
ATTEMPT LOG
  2026-10-02 found by the SEQ 261 re-read (an agent probe), re-run by Clod and banked as incant/probes/retagSharedNode.
    Not fixed.
```

### F-135 — plant 4: `fLAG` read as "recycle this label" can catch Braced's "this InvokeArg is a subscript"

**⚠ RECLASSIFIED 2026-10-02 (SEQ 263 R2): A STEP-1 REPLAY ITEM, NOT A TRUNK DEFECT.** Unreproduced on trunk across six
shapes; it showed only under step 1's replay. Its cure (T3: a second bit, or the opGet rewrite) rides the step-1
rebuild on trunk's model (port shape (ii)), not a trunk stroke.

**What.** aCTionBraced sets fLAG on its own label to mean "subscript" (read by aCTionTokenXP's subscript arm);
attachLabel's unwrap arm sets fLAG to mean "recycle this label in place"; checkInput's label mint reads fLAG as
"recycle", reusing the stored label instead of minting one. If Braced's flagged label is still its rule's stored label
at the next Braced match, the second subscript reuses the node already attached as the first's InvokeArg. Step 1's
plant 4 on the parse-then-fire branch (deferNatT's "stale parent" turned out to be this). deepClean D-23 path C->D.
**Where.** `ruleActions.rtn` aCTionBraced (~:89, `input.fLAG = true`); `GroupItem.twk` attachLabel unwrap arm (~:266);
`RuleStuff.twk` checkInput's label mint (~:97, `if !label || !label.fLAG`, else recycle).
**Evidence.** Pointable by reading (above). **NOT REPRODUCED ON TRUNK:** `incant/probes/twoSubscripts` and
`incant/probes/subscriptShapes` read right on six shapes (two subscripts in one expression both orders, three in one
statement, a subscript as an index, one inside a call argument, top level and in an action run twice), 2026-10-02.
On the branch it showed only under step 1's replay. The cure is Tony's choice (branch jitDesign P8, A7): a second bit
for "subscript", or the opGet shape rewrite (`field[x]` -> `opGet field x`), which retires Braced's subscript arm.
**Done when.** Either a reproducing input on trunk is found and pinned red, or the cure lands and the "subscript" and
"recycle" meanings no longer share a bit (a zero-overlap census of fLAG's writers and readers by meaning).
**Owner.** Clod (SEQ 262 R3).
```
ATTEMPT LOG
  2026-10-02 two probes, six shapes, all green on trunk (twoSubscripts, subscriptShapes). Filed as ruled; the
    reproduction is owed.
```

### F-136 — `traceParse(0)` turns tracing ON: the argument is ignored and there is no off

**What.** `traceParse` sets `parseTrace = true` whatever it is handed, and nothing turns it off. Two fleet fixtures write
`traceParse(0)` and get tracing on. **Severity: nit.**
**Where.** `genParse.rtn:87-92` (`traceParse`); callers `incant/pop/chainTruthT:84`, `incant/pop/searchAcc:97`,
`incant/pop/driveDoorT:42` (`traceParse(1)`).
**Evidence.** Read 2026-10-02 (SEQ 269 rider): the extern body is the one assignment; no other writer of `parseTrace`
in `*.twk`/`*.rtn`.
**Done when.** Tony rules it: honour the argument, rename to a bare `traceParse()`, or let it retire with
`parseTrace` (cleanupList). Fleet rows that read trace output must not move unless mapped.
**Owner.** Tony's call.
```
ATTEMPT LOG
  2026-10-02 filed (SEQ 270 R2); nothing changed.
```

### F-138 — ✅ CLOSED 2026-10-03 (merged a342b75, SEQ 285 R2) — testUnitTests' `printDefinitions` prints differently after `parser(Start)`: the `for` loops' `attributes`/`members` restriction looks lost

**What.** `incant/pop/baselineTests` run as-is (old road) and with `parser(Start);` ahead of `testUnitTests();` (the
new road, as Tony's `tester` does) disagree in the `printDefinitions` block. Old road: `sumple=... across=2` then
`crossing height=50;` on its own line. New road: `sumple=... across=2 crossing` (a member on the attribute line), then
the attributes again as member-style lines (`height=200;`, `width=251;`, ...). Every definition in the block moves the
same way. **Severity: wrong output at exit 0**; no fleet row reads it (pop.sh checks baselineTests' exit code and last
line only). Blocks SEQ 274 R11's both-roads re-bless.
**Where.** `incant/unitTests` `printDefinitions` (`for grup in argument; attributes` / `...; members`), parsed lazily
at first call, i.e. after `parser(Start)` installs the generated `FOR` (`LoopRestrict = loopOnAttributes ||
loopOnMembers`). **Unmeasured guess:** the generated road loses or swaps the loop restriction. The new road also
prints `rules should not have data and a list; one or the other` on stderr.
**Evidence.** 2026-10-03, one binary (seal 24's bare build), two runs: `diff` old vs new = the parser(Start)
generation trace plus six moved definition blocks (old output lines 60-75).
**Done when.** pop.sh's `baselineTestsNew BN-4` turns green (both roads print `printDefinitions` identically); the
baselineTests golden re-bless is a separate question (SEQ 274 R11).
**Owner.** Unassigned -- reported in the SEQ 274 seal.
```
ATTEMPT LOG
  2026-10-03 filed (SEQ 274, found running R11); measured only, nothing changed.
  2026-10-03 SEQ 275: Tony's tester (printDefinition x3 before parser(Start), x3 after) prints identical halves --
    the after-calls replay the BlocK compiled on the old road at the first call. Moving only the first call after
    parser(Start) (scratch copy) brings F-138 back. So F-138 is a fact about a body PARSED by the new road; Tony's
    run never parsed printDefinition there. Same binary both runs (TOK DerivedData Groups, md5 3adbebd0...).
  2026-10-03 SEQ 276 (taps reverted md5-identical, bare rebuild row for row): on the new road aCTionFOR's input has
    NO LoopRestrict child (old road: LoopRestrict text=attributes/members), so `restrict` stays 0 and the loop walks
    every child. The word is consumed; the label is not attached. The BrancheS warning is unrelated: BrancheS's data
    is addMember's bin guard set, written at define time (datA=3 before any parser call), and the warning prints in
    Tony's matching run too. Suppressing that write voids the new road (walkRules, lrRun fail to compile).
    Smallest shape: a `for x in bag; members` compiled after parser(Start) visits attributes too.
  2026-10-03 SEQ 277 (taps reverted md5-identical): the leaf MINTS (loopOnAttributes/loopOnMembers) and attachLabel
    DROPS it (IA2 DROP, GroupItem.twk attachLabel's `if !pStuff.label` return): LoopRestrict, a members container,
    gets label 0 from checkInput (RuleStuff.twk:95, hasMembers && !binType), and a container yields only by
    PROMOTING a member with isTarget set. The node that runs is the CALL TOKEN in LoopRestrict's generated body
    (builtinParseR > BlocK > StatemenT > ExpressioN > Token > loopOnAttributes, aff attribute, followed 0, isTarget 0),
    never re-resolved to LoopRestrict's member; every other container's member arrives AS the member (aff member,
    followed 1, isTarget 1). Only LoopRestrict has inline literal members. Row: pop.sh baselineTestsNew BN-4,
    pinned red under this name.
  2026-10-03 SEQ 278 (tap reverted md5-identical): Tony's hypothesis CONFIRMED. loopOnAttributes/loopOnMembers get
    parseString (setParseWalk, Generate.rtn: string data -> default); parseString has no enclosingFace re-resolve
    (only parseRule, parseContainer, parseLoop do), so it runs the call token (isTarget 0) where the re-resolve would
    hand it LoopRestrict's member (isTarget 1). ShortcuT is not a counterexample: the node PrintXP's call reaches has
    hasNewParse 0 and runs the old road's parse(). Cures proposed in clod-to-clay SEQ 172; grammar respell ruled out.
  2026-10-03 SEQ 279, branch f138-setparse-first: cure (g) -- setParse(argument); moved ahead of compile(argument); in
    the parser file's compileRules -> REVERTED WHOLE, bought nothing. lr_new: `ERROR processCode: Start parse failed`,
    `lrRun parse failed` (compile cannot run after setParse); lr_old unchanged. The premise was WRONG: the call token
    is not a copy of LoopRestrict's member. It copies a GROKKING TWIN -- aCTionDefinE registers each in-place member
    definition in the current registry (ruleActions.rtn:263) as well as on LoopRestrict; compile resolves the name
    through the search list to the twin (ruleOf = twin, parent Grokking, isTarget 0). setParseWalk never reaches the
    twin, so no ordering marks it. Two taps, reverted md5-identical; bare rebuild row for row. Next: (c), on a new
    dispatch; its owed check is labelOf on a promoted LoopRestrict label and who reads it.
  2026-10-03 SEQ 280, branch: Tony's lead CONFIRMED -- the call resolves in aCTionNamE (ruleActions.rtn:630) via
    resolveName(arg, owner), NOT locateInMethod; owner = gCompileOwner = currentMETHOD = the generated body's CodE (processCode:
    `if isRule action = code;`), never LoopRestrict. resolveName's only local search is owner.getAttribute (CodE), then
    locate -> the Grokking twin. Cure (r) NOT BUILT (R4): reaching LoopRestrict needs either owner = the rule (mints
    locals onto the shared grammar rule -- O6, SEQ 214) or a second search in the container (a new lookup). Tap
    reverted md5-identical; bare rebuild row for row.
  2026-10-03 SEQ 281, branch: cure (r) BUILT AND REVERTED WHOLE, bought nothing. currentFIELD (GroupRules + groups.ext;
    #58 grep 0, full bare tokall diff = ivar + zero-init + the processCode and resolveName lines only, canary 300),
    set by processCode, searched first by resolveName via getMember. lr_new UNCHANGED (still walks every child). Tap:
    the lookup hits LoopRestrict's MEMBER (aff member, parent LoopRestrict) -- but with isTarget 0 at compile time
    (setTargetFlag runs in setParse, after compile); and at parse time the call token still has ruleOf = the Grokking
    twin, parent Token -- resolveName's answer is not the node that runs (unmeasured: the owner CodE already holds a
    twin copy, which addAttribute likely hands back). Source, groups.ext and generated files restored to the pre-281
    snapshot; binary md5-identical (3adbebd0); fleet row for row.
  2026-10-03 SEQ 282, scratch branch (deleted, never pushed): R3 -- containers mint a label, collapse at exit. LoopRestrict
    now reaches FOR, but BN-4 stays RED: the second loop's failed loopOnAttributes() runs parseString's
    `if label && !sukcess label.clear()` on the leaf's lingering rStuff.label -- the label already under the first FOR --
    so it reads its tag. jitLadder JC moves: StatemenT's own empty label on the old road -> `nextGroup: ERROR StatemenT
    does not contain a list`. pop.sh and printPop row for row. Cost +493,371 container mints (+51% on 974,430).
    Finding: a leaf's per-call label lingers on rStuff with no bracket -- A5 stroke 1/2's subject.
  2026-10-03 SEQ 283, branch f138-cure: CURED, awaiting Tony's merge. 551e8a7 stroke 1.1a (HANDBACK in exitFromParse:
    leaves leave no per-call value on rStuff) + cb141b2 cure (c) (a labelless member container takes its member's label,
    new road only). BN-4 GREEN; pop.sh 890 / 1, the only mover BN-4; tester prints printDefinition as the old road does.
    H7: (c) reverted -> red by the drop (IA2 DROP into LoopRestrict, both loops wrong); 1.1a reverted -> red by the wipe
    (attributes loop wrong, members loop right). Close with the golden re-bless and BN-4's un-pin after the merge.
  2026-10-03 SEQ 284 R3, f138-cure: both halves SAID IN TOK, no -% %- left in exitFromParse -- one exit (result local,
    the three clears once) replaces the four HANDBACK uses; cure (c) inline in tok, locals declared first and ruler/field/
    ruleStuff re-mentioned after each cTop use (first try captured rStuff, atRuleMark, trueResult; #42/#58, canary blind).
    Full bare tokall: only exitFromParse moved. pop.sh 890 / 1 row for row, BN-4 green; lr_new, lr_old, testerA, the
    printDefinition tester, old-road baselineTests byte-identical; jitLadder, printPop PASSED; canary 300. H7 on the tok
    spelling: cure removed -> red by the drop; clears removed -> red by the wipe.
  2026-10-03 SEQ 285 R1: f138-cure merged into trunk (a342b75), branch deleted local + remote. Bare rebuild from
    trunk, e6952d0d (same md5 as the branch); full checklist row for row with seal 29.
  2026-10-03 SEQ 285 R2: BN-4 UN-PINNED -- the pinned if/else became a plain diffcheck. The golden re-bless is NOT
    part of this close (Done when, above): the cure moved none of R11's lines (SEQ 285 R3).
    CERTIFYING ROW, pop.sh at trunk 890 / 1: `ok    baselineTestsNew BN-4 printDefinitions agrees with the old road`.
```

### F-137 — a copy of a label loses `labelOf`

**What.** The copy constructor zeroes `labelOf` (and copies `rStuff`), so a label added to a second parent becomes a
copy with no link to the rule that minted it. **Severity: latent** -- no failing row is known. Bears on the draft
amendment's O4 and O5 (objectModel.md A4).
**Where.** `GroupItem.twk:42-52` (the copy constructor; the generated `labelOf = 0` at `GroupItem.mm` in the ctor);
callers making label copies: `addGroup` (91,644), `aCTionTraiTdata` (2,084), `aCTionTraiT` (1,820), `embedRule`
(1,602), `copyListFrom` (13).
**Evidence.** Census tap 2026-10-02 (clod-to-clay SEQ 167, reverted md5-identical): **97,163 label copies per fleet
run** (pop.sh + jitLadder + printPop).
**Done when.** Either a copy carries its source's `labelOf` (and a row pins it), or the draft amendment's label shape
(A2e) is ruled and makes the question moot.
**Owner.** Clod (filed under SEQ 270 R2).
```
ATTEMPT LOG
  2026-10-02 filed (SEQ 270 R2); measured only, nothing changed.
```

### F-131 — ✅ CLOSED 2026-10-16 (first closed 2026-10-02, live again 2026-10-15) — a count whose generic flag is set from kant stops incrementing: `x :. flaG; ++x` leaves x unchanged

**What.** `opPlusPlus` reads the iterator poison (`fLAG`) for EVERY operand at its top, before it tests isIterator, so a
plain count whose generic flag was set from kant (opSetFlag case 12, `x :. flaG`) silently does not increment. It is
deepClean D-23's path B<-E: `fLAG` carries five meanings and this one reads "the last iterate on this node was refused"
off a node that is not an iterator. Same family as F-7, whose "move below the jitting gate" left this top copy dominant.
**Where.** `Instruct.rtn`, `opPlusPlus`: `if result.fLAG      return 0;` directly above `if isIterator {`. The arm's own
second copy, below the jitting gate, is the one the 2026-08-05 census meant to keep.
**Evidence.** `incant/probes/flagPlusPlus` (2026-10-02): `PFI-1 flagged x after ++ = 5 (want 6)`; control
`PFI-2 y after ++ = 6 (want 6)`; exit 0, sentinel reached. The control is the same prefix ++ on an unflagged twin.
**Done when.** The flagged count reads 6 and the poisoned-iterator rows (iterT1m's map: iterrunLIVE, the pop.sh refusal
row) are row for row -- or Tony rules what kant's generic flag (opDot / opSetFlag case 12) is for first (SEQ 260 R9
defers that, and the fLAG split waits for it).
**Owner.** Clod (SEQ 260 R9).
```
ATTEMPT LOG
  2026-10-02 probe flagPlusPlus written. First spelling (x++, values from define) was VOID -- its control did not
    increment either; the count arm is prefix ++ on a count set in the body. Second spelling: RED as above. Not fixed.
  2026-10-02 SEQ 267 R1 -> CLOSED BY CONSTRUCTION: kant's generic flag retired -- `flaG=12;` gone from incant/setup
    (and BackupXML/setup), opDot's and opSetFlag's case-12 arms cut. `x :. flaG` now refuses by name through refuse()
    ("`:. flaG` -- not a groupField ..."), so kant cannot set the bit that steers ++. probes/flagPlusPlus: PFI-1 5
    (red) -> the refusal. Fleet fixture incant/pop/flagRetiredT FR-1/FR-0/FR-2; H7: `flaG=12;` restored in setup ->
    no refusal, FR-0 prints, red. The engine's fLAG meanings A-D stay held for step 1.
  2026-10-15 LIVE AGAIN (seal 151): Tony's offline work made flaG a GroupField again (case 46), so `x :. flaG` sets
    fLAG once more and a flagged count does not ++. Reported, not fixed.
  2026-10-16 SEQ 364 census, read-only (temporary tap in the .mm, removed md5-identical): across pop.sh and jitLadder,
    0 flagged hits on either opPlusPlus copy; no kant `:. flaG` in the fleet; the engine writers (aCTionIterate's
    poison W4 1 / W7 90, Braced, define attributes, attachLabel) never reach ++. No STOP. H16: the tap fired on the
    fixture (W9 then HIT1, interpreted and emit-time).
  2026-10-16 fixtures incant/pop/flagPlusT and incant/pop/jit/jitFlagPlusT, born red: FP-1 5, FP-3 0, JFP-1 5 (want 6,
    3, 6); controls 6 / 3 / 6, flag reads 1. No jit iterator row: `:. flaG` in a jitted action refuses (jitSetFlagTemp)
    and iterate clears fLAG. Committed before the cut.
  2026-10-16 R0: both `if result.fLAG return 0;` cut (9bf5714). Bare retok: exactly the six lines. FP-1 6, FP-3 3,
    JFP-1 6; everything else row for row. H7, one copy back at a time: copy 1 alone -> FP-1 5, FP-3 0, JFP-1 5 (red on
    both roads); copy 2 alone -> FP-3 0 only -- it lives inside the iterator arm, so it cannot turn a count row red,
    and on the jit road it sits below the gate where no jitted iterator carries the flag. Restored md5-identical.
  CERTIFIED BY pop.sh flagPlusT FP-1 / FP-3 and jitFlagPlusT JFP-1.
```

### F-132 — ✅ CLOSED 2026-10-02 (no road, by design) — opDot on `a.<null>` silently swaps its operands instead of refusing

**What.** opDot's `if !argument` means both "called as the leading-dot unary" (`.taG`, the left side from lastREF) and
"the right operand evaluated to null". In a binary `a.<null>` it takes the unary reading: the LEFT operand becomes the
property name, `lastREF.group` becomes the target, and nothing is refused. deepClean D-26. To refuse loud per R-2 (as
dispatched in SEQ 260 R9), the binary null case needs its own channel -- a distinct leading-dot op, or a marker the
leading arm sets -- and then a named refusal.
**Where.** `Instruct.rtn` opDot, `if !argument` (~:362); the leading arm in handleUnary/handleDot (ruleActions.rtn);
jitEmitDot's null convention; runOP if it carries the marker.
**Evidence.** Static, from the two-meaning census (deepClean D-26, 2026-10-02). Reachable only through an isArgument
or invoked right operand, because the right of `.` is normally a data-less name token from handleDot. Not yet run.
**Done when.** A fixture drives `a.<null>` through an invoked operand that returns null and reads a named refusal, with
the leading `.taG` form unmoved beside it (H7 pair).
**Owner.** Clod (SEQ 260 R9).
```
ATTEMPT LOG
  2026-10-02 filed from deepClean D-26; no attempt yet.
  2026-10-02 SEQ 265 R2 -> NOT BUILT, THE CERTIFICATE CANNOT BE CASHED: no kant spelling reaches opDot with a binary
    null right. Seven spellings on trunk 7661b11, parseTrace on (measureDotOperands): `a.(*b)`, `a.f()`, `a . f()` do
    not parse (processCode parse failed); `a . *b` is refused upstream by refuseDotUnaryRight; `a . f` and `a.f`
    (f an action returning *plain, i.e. null) arrive with right=f, the NAME -- f never ran ("dnNull ran" absent);
    `a . plain` the same. Population and why it would have held the answer: every road into opDot's binary arm goes
    through handleDot or foldDot, and both hand opDot the right operand as `new(arg.tag)` (rightIsAName) unless it is
    a groupFields entry -- a fresh node, never null and never invoked; runOP's isMethod&&invoke evaluation does not
    fire on it. So `!argument` today means ONLY the leading form. Building the refusal would add an arm that fires 0
    times and a row that cannot go red (H7). Open for Tony: pin F-132 dead (the two meanings never meet), or name the
    road that should carry a value to the right of a dot.
  2026-10-02 SEQ 267 R2 -> CLOSED AS NO ROAD BY DESIGN: the right operand of `.` is a literal tag (ruled 09-16). One
    inline slug at opDot (`leadingOnly`) records that !argument means the leading-dot form only. No refusal built.
```

### F-133 — ✅ CLOSED 2026-10-02 — a rule action's read of a declared global comes through data-less, and the global then reads as its tag

**What.** Inside a rule's action body, `frWitness = frMark;` -- where `frMark` is a declared Frontier global holding
987654 -- assigns nothing, and after the fire `frMark` itself prints as its tag (bear-trap #26). Found by the deep-clean
recon as the cause of incant/frontier's station 4 failure; the frontier's witness now reads a literal (D-1), so the
defect is no longer masked by an instrument but is unfixed.
**Where.** Unknown; the 2026-09-19/20 frame-member change (`fa15fe6` / `9b4d81c`, "argument is BOTH a term and a frame
member") is the likely window -- unmeasured.
**Evidence.** `incant/probes/globalReadInAction` (2026-10-02; a minimal delta of incant/frontier): `F133 before the drive
frMark= 987654`, `F133 after the drive frMark= frMark frWitness= frMark`; the body ran and walked 3 terms. With the witness respelled to the literal,
all six stations PASS.
**Done when.** A fixture reads a declared global from inside a rule action and gets the value, and the global still
holds it after the fire; H7 on the frame-member change.
**Owner.** Clod (SEQ 260 R9).
```
ATTEMPT LOG
  2026-10-02 filed; the frontier's witness was respelled to a literal (D-1) so the station measures again. Not fixed.
  2026-10-02 SEQ 265 R3 MECHANISM: processAction's labelToLocals loop (GroupActions.rtn), on a rule's fire, ran
    clear() on EVERY attribute of the rule's code that the label did not carry, with no isLocal gate (the action loop
    below it has one). The code's attributes include every name the body mentions, and a resolved name SHARES the
    named field's body -- so the clear wiped the global (tap: gMark, gWit isLocal=0 cleared) AND the GroupFields
    accessors the body names (isLocaL, isArgumenT, listLengtH, taG -- inside the body they then read "access to X not
    supported yet"). The window guess (fa15fe6/9b4d81c) was not needed and is not confirmed. Name resolution untouched:
    the cure changes which attributes are cleared at entry, not how a name binds.
  2026-10-02 CURE: the clear is gated `if result.isLocal || action[result.tag]` (rulesOwnOnly) -- the rule's own
    locals and terms only. Canary 300; generated diff is the gate alone. probes/globalReadInAction: frMark 987654
    before and after, STATION 4 PASS. New fleet fixture incant/pop/ruleGlobalT, rows RG-1..4 (987654, 987654, 2, 0).
    H7, measured: the ungated clear put back, rebuilt -> all four RG rows vanish (sentinel prints), red; restored ->
    green. Fleet 874 -> 880, the six new rows and fixture names 201 -> 202 only, row for row.
  2026-10-02 NAMED MOVER: incant/frontier STATION 6 PASS -> FAIL. Its PASS was manufactured by this defect: the wiped
    listLengtH accessor read truthy, so `if frEntries.listLengtH;` passed; intact, it reads 0 (frEntries HOLDS the
    match as a group; listLengtH reads the holder's own list). Guard respelled to `if frEntries.isGrouP;` (walks 3);
    frontier 6 / 6 again, now earned. CLOSED.
```

### F-130 — ✅ CLOSED 2026-10-01 — two `RuleStuff.owner` readers run under no fleet row (coverage): aCTionFailed pinned, processCode's label branch unreachable

**What.** Stroke 4.4b renamed `RuleStuff.rule` to `owner` at every reader, including two that recon 22's tap measured
at **0 calls** across pop.sh, jitLadder and printPop. The rename touched them and nothing ran them, so their
certificate is the generated diff alone, not a run.
**Where.** `processCode`'s label arm, `if isLabel  field = owner;` (GroupActions.rtn:725), and `parse()`'s
`if !sukcess && notifyFail   aCTionFailed(owner);` (GroupItem.twk:1448; notifyFail is never set in the fleet).
**Evidence.** Recon 22 (docs/objectModelRecon.md §22b, rows E4 and E16): 0 of 3,504 + 624 processes reached either.
The 4.4b generated diff is rename-only at both (43 lines, each identical to HEAD with owner mapped back to rule).
**Done when.** Each site has a fleet row that reaches it and prints the node it read, with an H7 control that goes
red when the read is broken -- or Tony rules either site dead and it goes to the cleanupList.
**Owner.** Unassigned.
```
ATTEMPT LOG
  2026-09-30 aCTionFailed: fixture incant/pop/failNotT -- `FnA isRule fail "a"-;` rejected through tell -> parse() calls
    aCTionFailed(owner), prints "Rule FnA" / "Failed at:" and ends the run. pop.sh rows FN-3 and FN-1/FN-2 (control:
    no flag, no Rule line). H7 on a fixture copy with the flag removed: Rule FnA 0 -> red. HALF DONE.
  2026-09-30 processCode label branch: NOT REACHED, not forced. Every caller of processCode either maps a label to its
    owner first (processAction, GroupActions.rtn:692) or gates on isCoded / a pending carrier (runAction, compile,
    generateCode, jitRunAction) -- and a parse-minted label (RuleStuff.twk:115, `new(tag)`) has a fresh body that is
    never coded. The other isLabel writer (processAction's locals, GroupActions.rtn:702) marks action-body locals, which
    are not passed to processCode. So the arm looks dead by structure, and D2's tripwire above it with it. Open for
    Tony: pin it dead (cleanupList) or name a road that should reach it.
  2026-10-01 processCode label branch PINNED DEAD (SEQ 246 R3 / SEQ 247 R4, stroke 5.6b): re-tapped across pop.sh,
    jitLadder and printPop -- 0 calls. The arm is now a named refusal through refuse(): "processCode: the label arm was
    reached -- a label was handed in where an action belongs (F-130)", naming the label's labelOf (or the label itself
    when labelOf is null), then return false. Fires 0 times in the fleet. CLOSED unless the refusal ever prints.
```

### F-129 — OPEN 2026-09-27 — an action whose body holds a BARE-NAME statement crashes on its SECOND call

**What.** `oneA code={ tsX; };` called twice: the first call runs, the second dies at exit 139 in `aCTionXpress`
-- its `ExpressioN` label is null. Old road, trunk. Bodies without a bare-name statement (`tsY = 2;`,
`cerr tsX:;`) run twice cleanly; `tsX; tsY = 2;` crashes like `tsX;`.
**Where.** `aCTionXpress` (ruleActions.rtn), `input->getLabelGroup("ExpressioN")` read and dereferenced with no
null check (GroupRules.mm:1577 in that build) -- the SECOND run of the cached BlocK finds no ExpressioN label under
the Xpress statement. Not located further; bear-trap #22's family (a first run changing its own parse tree) is the
obvious suspect and is unmeasured.
**Evidence.** 2026-09-27, clone of trunk f228702 (also branch 442d0d4): the four bodies above, each called twice
from top level -- `tsX;` 139, `tsY = 2;` 0, `tsX; tsY = 2;` 139, `cerr tsX:;` 0. lldb: EXC_BAD_ACCESS address 0x0,
frame #0 aCTionXpress. Found running SEQ 214's H15 control.
2026-10-22 (SEQ 394 R0), trunk 72416b70: the same crash with ONE call under `jitter;` -- the net refuses the body
(-8, the bare name is a local with no writer) and that refused compile's walk is the first run. Same site, address 0x0;
the twin called twice exits 139, once clean; `xLoc = 1;` instead compiles and runs. Fleet row: `incant/pop/xpLocT`,
pinned at 139, intended beside.
**Done when.** A bare-name statement in an action body runs on every call, and a fixture pins it (two calls, both
run, same answer).
**Owner.** Unassigned.
```
ATTEMPT LOG
  (none yet)
```

### F-128 — ✅ CLOSED 2026-09-27 — an action COMPILED after BlocK is installed REFUSES, and the refusal has no patient

**What.** Once any `parser()` call has installed BlocK's generated parse, every later compile of a coded body --
an action's first call, or a second `parser()` call's compileRules -- refuses at `checkInput`:
`REFUSED BlocK -- checkInput: no enclosing activation to take the label`. The refusal is thrown on the old road,
inside the compile's own parse, so it ends whatever activation is running: an action's body never runs (rsRun,
SEQ 202), and a second `parser()` loses its `setParse` mid-walk.
**Where.** `GroupActions.rtn` processCode, `blockRULE.parse(0)` -- the compile runs BlocK on the OLD road while
BlocK carries `hasNewParse`, so `RuleStuff.twk` checkInput's enclosingActivation arm finds no drive floor and no
enclosing parse to take the label.
**Evidence.** 2026-09-27: rsRun compiled after `parser(BlocK)` or `parser(Start)` -- rsN stays 0 (SEQ 202);
`parser(DO); parser(ExpressioN)` -- 13 corpus readings, 160 ExpressioN refusals under ruling A (SEQ 211);
`parser(StatemenT)` alone and `parser(ExpressioN); parser(StatemenT)` -- 171 / 0.
**Done when.** An action compiled after `parser(Start)` fires its body, and a second `parser()` after BlocK is
installed completes its setParse with no refusal. Named site: processCode's parse becomes a `driveStep` drive
(SEQ 202 item 4).
**Owner.** Clod. **Closed** by the merge of seq212-drive-compile (24cd9fe); POP entry `incant/pop/driveCompileT`.
```
ATTEMPT LOG
  2026-09-27 4c6c76c ruling A landed (every rule body through parseLoop) -> the refusal became VISIBLE: under a
             second parser() it aborted compileRules mid-walk and left ExpressioN's children pointing at a stray
             occurrence, which definingRule() then returned. It was a refusal with no patient.
  2026-09-27 f33d395 ruling A REVERTED on that finding -- no clean fix at the definer; the root is this row.
  2026-09-27 (this commit) the enclosing-face lookup moved off currentMETHOD onto gParseActive (Generate.rtn,
             enclosingFace) -- fleet row for row; a prerequisite for the driveStep change, not the fix.
  2026-09-27 branch seq212 2a29a4b: processCode compiles through driveStep + the compile owner channel -> an action
             compiled after parser(Start) runs (rsN 1, both statements). Stopped at a second parser(): generateParse's
             `:. isCodeD` wiped the rule's isAction, so its own recompile found it uncompiled.
  2026-09-27 branch seq212 (SEQ 215): the compile is STAGED -- generateParse builds a pendingParseR carrier and no
             longer marks the rule; compile() compiles the carrier and installs it in one step when green, or drops it
             and names it. -> the second parser()'s compile SUCCEEDS. What remains is NOT this row's: a drive
             afterwards refuses at runLeafParse because definingRule() returns a stray face.
             ⚠ CORRECTION to the first log line: the stray face is NOT left by the aborted compile. compile()'s own
             tail loop does `grup.parent = field` over the SHARED child list before recursing into each term, so
             definingRule() drifts to whichever face compile() visited last (measured: the second parser leaves
             ExpressioN's list pointing at a Token-side face that setParse never installed).
  2026-09-27 branch seq212 2bc15f9 (SEQ 216): compile() and setParseWalk stop re-pointing the shared list ->
             definingRule() answers the registry's entry (definerT); the certificate clears in both orders.
  2026-09-27 24cd9fe MERGED to trunk (SEQ 217, merge commit): trunk == branch row for row, 787 ok; jitLadder 215;
             old-road column green in both orders. Pre-merge check: checkInput's enclosing-activation branch is
             reached 61,332 times across the fleet.
  POP  incant/pop/driveCompileT -- A rsRun compiled after parser(Start) fires once (rsN 1); B a two-statement
             action runs both (11/22); C a second parser(ExpressioN) after BlocK: no refusal, ExpressioN still 1/5.
```

### F-127 — OPEN 2026-09-24 — a `define` driven on the NEW road stops SHORT OF ITS CLOSING `;`

**What.** Driven through `tell` (convDriveT's shape), StatemenT on `define xq isRule; ;` consumes 17 of 19 and on
`define xq=5; ;` 12 of 14 on the new road; the old road consumes 19 of 19 and 14 of 14. Through the door, the define
family's terms never fire even when the input carries their construct: Limit, TraiTdata, DatA, Attributes (verdict 1,
the carrier never fires), CodeBody, SetBrackets, MemberS (verdict 0). A grammar-changing statement, so its failure
leaves process state behind: the unterminated define is what left `defining` set in F-125.
**Where.** Not located. `define  DEFINing-^ definitions=DefinE+ endDef-=DEFINing ';'-;` -- the trailing `endDef`/`;`
is where the new road stops.
**Evidence.** 2026-09-24, ca3a4ff: the tell pair above, both roads; F-114 entry 23's per-carrier drives.
**Done when.** Both defines consume their whole message on the new road, as on the old; the seven carriers fire and
enter the sweep.
**Owner.** Unassigned. Holds seven carriers out of station 2.
```
ATTEMPT LOG
  (none yet)
```

### F-126 — OPEN 2026-09-24 — a FORMATTED print is rejected on the NEW road

**What.** `print s2N#5d;` is valid input: the old road consumes it whole through `tell` (13 of 13), and a plain
`print s2N;` passes on both roads (10 of 10). On the new road the formatted form fails -- through the door StatemenT
reads verdict 0, consumed 0 (and `print s2N#5.2f;` the same), and through `tell` the calling statement prints NOTHING.
The same class as today's print pass (valid input rejected on the new road).
**Where.** Not located. PrintField is `ExpressioN FormaT?`; FormaT and Precision never fire, so the failure is at or
before the `#`.
**Evidence.** 2026-09-24, ca3a4ff: the tell pair both roads; F-114 entry 23.
**Done when.** `print s2N#5d;` and `print s2N#5.2f;` pass on the new road with the old road's output, and FormaT and
Precision fire in the sweep.
**Owner.** Unassigned. Blocks certifying FormaT and Precision.
```
ATTEMPT LOG
  (none yet)
```

### F-125 — ✅ CLOSED 2026-09-24 — TWO `define aa isRule` DRIVES in one process ABANDONED the file that ran the sweep

**What.** After F-123 the one-process sweep (incant/pop/sweepT) completed -- certified=45 agree=45 diff=0 -- but the
file's next statement failed to match and the rest was ABANDONED at exit 0, so its sentinel never printed. Minimised
to two pairs, `ExpressioN|define\n  aa isRule;\n  ;` and `StatemenT|define aa isRule; ;`; either alone was fine.
**Where.** driveStep (GroupActions.rtn), and jitProbeDrive which copies its lines: a drive restored inputFloor at its
pop but not lastIndent or defining. The ExpressioN drive over an indented message left lastIndent 2; the StatemenT drive
stopped before the define's closing `;` and left defining 1 (processFlags case D toggles it). The caller breaks only
with BOTH set.
**Done when.** Met: sweepT reaches its exact-line sentinel in one process on the full pairs.sweep; sweepT is a fleet row.
**Owner.** Closed.
```
ATTEMPT LOG
  0. 2026-09-24 direct repro, no sweep: probeDrive(fxE); probeDrive(fxS); abandons; E alone, S alone, E E and S S do not.
     Both drives report exactly as they do alone. A temporary state witness after each drive (currentDefine,
     registry, defining, divert, stak, floor, block, gParseActive, lastIndent, mark, search list): E leaves indent=2;
     S leaves defining=1; S S toggles it back to 0; only E then S leaves both.
  1. restore lastIndent and defining at the drive's pop, in driveStep and jitProbeDrive. H15, one variable at a time on
     the repro and on the two-pair sweep: neither -> abandoned; lastIndent only -> ok; defining only -> ok; both -> ok.
     Each was a real leak (the witness shows each value leaving the drive) and each alone was sufficient here; both kept.
     -> sweepT: SWEEP END carriers=65 skipped=4 nopick=16 certified=45 agree=45 diff=0, SW END and SWEEP SENTINEL as exact
     lines, no degrade line, every carrier degrade=0. Rows: driveLeakT (the repro) and sweepT (4 rows). Fleet 650 (643 + 7),
     reds identical to HEAD; jitLadder 214 PASSED; decodePop 14, ddPop 5/1, countPop 47/47, frontier station 4; canary 358.
```

### F-123 — ✅ CLOSED 2026-09-24 — JITTED Token SUCCEEDED WITHOUT CONSUMING on an input it cannot start, and ran to 100 fires

**What.** Driven through the door (probeDrive, root ExpressioN, armed Token): `%` interpreted consumed=1 fires=1;
JITTED consumed=0 terms=402 fires=100. `: bb cc` interpreted REJECTS; JITTED ACCEPTS at consumed 0, fires 100. Inputs
Token can start agreed. In the one-process sweep the same jitted fire was exit 139 in interpretXP.
**Where.** runOP's (GroupActions.rtn) term call-through under jitting tested `isRule` only. Token's body is
`return QuotE() || NumbeR() || StringXP() || TokenXP() || Operators();`, and Operators is a bin that carries a
generated parse but is not a rule (isRule 0, hasNewParse 1, binType 4). It fell to the `isMethod(target)` arm and was
PARSED AT EMIT TIME; it left no value, jitEmitShortCircuit degraded ("AND/OR RIGHT operand produced no value", count 1)
and still closed the OR, whose slot then read TRUE.
**Done when.** Met: `%` and `: bb cc` agree jitted against interpreted on every field, both fires; the three controls
unchanged; the sweep passes carrier 28.
**Owner.** Closed.
```
ATTEMPT LOG
  0. 2026-09-24 FIRST MEASUREMENT, a temporary probe in runRule (the seat both roads' rule terms pass): QuotE, NumbeR,
     StringXP, TokenXP all fail at moved 0 on BOTH roads; Token then reads true moved 1 interpreted on `%`, true moved 0
     jitted. The last term, Operators, is not a runRule call on either road; jitted term calls run 402/100 = 4 per fire,
     so Operators NEVER reached jitTermCallRT. measureRuleDispatch: Operators isRule=0 hasNewParse=1 binType=4
     isMethod=1; the generated arm tests target.isRule, so it took isMethod. The solo jitted run's degrade line names it.
     THE DOOR HISTORY, read not assumed: 822e149 (09-10) made the door hasNewParse; Tony's 5f24cf3 (09-14, the
     hasNewParse split) returned it to isRule; e3001a9 (station 1) added the jitting call-through to the isRule arm only.
     The comment above the arm still cites the 09-10 ruling and is stale for the interpreted road.
  1. NO-PROGRESS STOPS: parseLoop runs `while kount < max` with none -- it stops silently at max (100 for `+`) and
     succeeds; the old road's parse loops to maxRepeat with none and names it (reportRepeatLimit). The leaf loops (Any,
     Character, Set) advance the mark on every pass, so only those two can repeat without progress. Recorded in
     docs/parseSiblings.md (retired 2026-11-11, git 2144dde6). Not changed.
  2. `or isRule || (jitting && hasNewParse)` -- interpreted dispatch unchanged; under jitting a bin with a generated parse
     emits a term call, and jitTermCallRT's runOP then takes the same isMethod arm at run time the interpreted road takes.
     -> `%` and `: bb cc` agree on every field, both jitted fires, degrade 0; abc, 42 rest, the iterate line unchanged.
     (First try put the comment between two `or` arms: tok 139, canary 0 -- bear-trap #29; moved inside the arm.)
     H7: arm back at isRule alone -> `%` JITTED consumed 0 fires 100, `: bb cc` JITTED verdict 1, degrade 1. Certified by
     incant/pop/tokJitT (12 pop.sh rows). Fleet 643 (627 + 16 new), reds identical to HEAD; jitLadder 214 PASSED.
```

### F-124 — ✅ CLOSED 2026-09-24 — a two-character operator ADVANCED THE MARK PAST ITS OWN TEXT, and on the new road `==` ASSIGNED

**What.** Driven through the door, `==`, `<=` and `+=` read consumed=-1 (the mark left the message) on both engines;
`=` read 1 of 1. On the NEW road it was a wrong VALUE, not just a wrong mark: `if s2N == 3; s2Y = 5;` set s2N to 3 and
ran the arm, and `s2Y += 4;` did nothing (s2Y 1 where the old road gives 5). The old road was right throughout.
**Where.** parseContainer (Generate.rtn), both lookup loops: neither stopped after a hit, so `shorten(1)` found the
one-character prefix and advanced again -- and in the main branch `label.group = grup` then relabelled `==` as `=`.
**Done when.** Met: ==, <= and += consume exactly 2 of 2 on both engines, = unchanged, no mark past the end, and the
new road's values match the old road's.
**Owner.** Closed.
```
ATTEMPT LOG
  0. 2026-09-24 MECHANISM MEASURED BEFORE FIXING, a temporary hit probe in both loops: `==` -> main branch hit `==`
     advance 2, then hit `=` advance 1, mark past the end; `<=` -> `<=` then `<`; `+=` -> `+=` then `+`; `=` one hit;
     `== b` -> the second hit eats the space. The no-rStuff registry branch has the same shape and was not reached by
     these inputs. Baseline values, same file both roads: new road oEqNo s2Y 5 s2N 3, oPe 1; old road 0/2 and 5.
  1. `break` after the first (longest) hit in both loops. Controls first (H15): f122NatT, tokJitT, probeDoorT unchanged.
     -> ==, <=, += consume 2 of 2 jitted twice and interpreted; = 1 of 1; new road oEq 5/2, oEqNo 0/2, oLe 0/2, oPe 5,
     oAs 6 = the old road. `= b`, `+ b` and `== b` all consume the operator and its space and fail on `b`: uniform,
     not this defect. H7: without the break, opLenT reads consumed -1 on all nine two-character drives, oEqNo 5/3, oPe 1.
     Certified by incant/pop/opLenT (12 rows). Fleet 662 (650 + 12), reds identical to HEAD; jitLadder 214 PASSED;
     decodePop 14, ddPop 5/1, countPop 47/47, frontier station 4; canary 358.
```

### F-122 — ✅ CLOSED 2026-09-24 — a control statement whose body is a BARE ASSIGNMENT crashes: its action calls a null body method

**What.** `do s2Y = 1; while 1 < 0;` exits 139 on BOTH roads (top-level old road, and a native new-road drive);
`if 1 < 0; s2Y = 1; else s2Y = 2;` and `for s2C in s2L; s2Y = 1;` crash the same way on the new road. The same
statements with a `print` body, or with the body in braces (`do { s2Y = 1; } while 1 < 0;`), are fine, and so is
`if 1 < 0; s2Y = 1;` alone. Frame 0 is address 0 called from aCTionDO / aCTionIF: `StatemenT->groupBody->gMethod`
is NULL on the body's label.
⚠ STATE-DEPENDENT: `if s2N; s2Y = 1;` passes when driven alone, one process per input, but crashes in aCTionIF when
the station-2 sweep reaches it after other drives in the same process. So excluding inputs cannot make a
one-process sweep safe.
**Where.** Not located. The body label is the StatemenT that wraps `s2Y = 1;` (an Xpress); whatever should set its
gMethod (the statement's action, via fireLabelMethod's `label = actionMethod(label)`) does not, or it is lost.
**Evidence.** 2026-09-24: the old-road top-level repro; the native prescan of jitLadder/station2/pairs (3 of 177
crash, jitLadder/station2/pairs.sweep.excluded); the sweep's crash at carrier StatemenT, pair `if s2N; s2Y = 1;`.
Same item as the 2026-09-22 seal's banked "top-level `do x = x + 1; while x < 3;` exits 139 on HEAD".
**Done when.** The three statements run on both roads, and a one-process sweep gets past `if s2N; s2Y = 1;`.
**Owner.** Unassigned -- it blocks the one-process station-2 sweep.
```
ATTEMPT LOG
  0. 2026-09-24 reads before building. try-fire-root (ce046dc) is ALREADY MERGED as 24d6e9c (heldAbove,
     firedInLabel, loopCondition, loopRefuseLoudly all in HEAD); its loopCondition fixed a bare WHILE CONDITION,
     not a null BODY method, so it does not address F-122. DW-4's runaway is gone on today's tree (doWhileNameT
     green: DW-6 dwN == 2, DW-9 new road).
  1. FIRST MEASUREMENT, one run, aCTionDO's body node: `print 1;` -> a StatemenT label whose gMethod IS its
     action (aCTionPrinT, bound); `s2Y = 1;` -> a StatemenT label with gMethod NULL while its rStuff.actionMethod
     is set: a label WAITING ON AN ACTION IT NEVER GOT. Cause: fireLabelMethod binds an action for later only
     when the rule is `defer` AND something above defers (held); PrinT is `defer`, Xpress is NOT -- so under
     DO/IF/FOR the assignment ran ONCE AT PARSE TIME and handed its owner nothing to run. Measured wrong value,
     old road: `if 1 < 0; s2Y = 5;` leaves s2Y = 5.
  2. `Xpress ExpressioN SemI- defer;` (incant/grammar, runtime-read). -> all eight F-122 cases RIGHT on both
     roads (do 3, if/else 7, for 3, if-false 0, if-true 9, braced 3, print control prints 1, top-level 4) when
     each runs alone. But the fleet moved one row and the ladder one (bare return yields the prior statement's
     value; JV C's interpreted oracle): a BOUND Xpress returned its LABEL, not the expression's value.
  3. aCTionXpress returns the value when run deferred -> fleet and ladder restored exactly (601 / 214), BUT the
     value can be a LIVE FIELD (an assignment returns its target): run in sequence, `s2Y` LOST ITS DATA (tag echo).
  4. Return it in a fresh holder -> unbraced cases right; the BRACED do still wipes s2Y: aCTionBlocK unwraps a
     group-holding result (result = result.gGroup, which bare return relies on), aCTionDO returns it, and
     fireLabelMethod's `label = actionMethod(label)` ADOPTS the live field as DO's label and attaches/retags it.
  STOPPED FOR A RULING: what a statement run by its owner hands back as its value (its label, its value, or a
  holder), given that loop/block actions pass their body's result up and fireLabelMethod adopts it as the
  label. Attempts 2-4 saved as docs/patches/f122-xpressDefer-2026-09-24.patch; tree at HEAD.
  5. Tony's ruling (a) built on attempt 2 (Xpress `defer`, a deferred Xpress returns its value) with DO/WhilE/FOR
     returning their own label and IF its own label unless the arm's result carries a branch signal. -> ALL EIGHT
     CASES RIGHT IN ONE PROCESS, IN SEQUENCE, ON BOTH ROADS (do 3, if/else 7, for 3, if-false 0, if-true 9, braced 3,
     print control prints 1, top-level 4). Fleet unchanged (601; bare return yields 44). BUT jitLadder's JV rung
     goes red: it pins that an action ENDING in a loop/branch is worth 0 when nothing ran (A: while never runs, B:
     if with no arm) or the body's value when it did (C: do yields 4), on BOTH engines. Under (a) the interpreted
     values become the labels (gWhilE, gIF, gDO) while the jitted engine keeps 0/0/4. STOPPED FOR A RULING.
     Proposed refinement: return the own label only when FIRED DIRECTLY (fireLabelMethod adopts the return), the
     value when RUN BY AN OWNER (the input carries `deferred`, as aCTionXpress already reads). Build saved as
     docs/patches/f122-rulingA-2026-09-24.patch, fixtures f122T/f122NatT in docs/patches/f122-fixtures; tree at HEAD.
  6. THE REFINEMENT, RULED (Tony): ONE RETURN, TWO MEANINGS, TOLD APART BY `deferred` -- a loop or IF FIRED DIRECTLY
     yields its own label (IF still passes a branch signal through); RUN BY AN OWNER it returns the value, as before.
     The clean split waits for the crossover. -> the eight cases right in ONE process on BOTH roads (f122T, f122NatT);
     JV green, both engines 0/0/4; bare return unchanged. DISCRIMINATOR PAIR (incant/pop/yieldT): the same do-while
     fired directly (s2Y reads 3) and as an action's last statement (value 3). H7: forced to always the value, DIRECT
     reads the tag s2Y; forced to always the label, OWNER reads gDO. Fleet 627 (+26), jitLadder 214 PASSED.
     (The fixtures named in 5 as docs/patches/f122-fixtures are committed as incant/pop/f122T and f122NatT; the
     byte-identical copies were deleted 2026-09-24.)
  7. THE (b) GUARD CENSUS, NOT ARMED (2026-09-24, dd3e7fa, temporary uncommitted probe at fireLabelMethod's adoption
     `stuff.label = stuff.actionMethod(stuff.label)`, printing when the return is non-null, not the label handed in,
     and not isLabel). HITS EVERYWHERE, so the guard is not armed: fleet 314 lines (CerR->StatemenT 126, PrinT->
     StatemenT 77, CerR->true 57, PrinT->true 45, list->true 4, tell->verdict 3, JSONarray->labelNO 2, wzNum->true 1,
     JSONfield->JSONtoken 2); ladder 275 (PrinT->StatemenT 225, PrinT->true 50); sweepT 155 (Iterate->s2C 62,
     BlocK->s2Y 33, CouT->StatemenT 29, PrinT->StatemenT 29, BrancH->break 1, CerR->true 1). SHAPES: pROPERTIEs
     nodes (StatemenT, true, labelNO), a keyword (break), and LIVE FIELDS (s2C, s2Y, verdict, JSONtoken) -- the last is
     attempt 4's hazard, adopted today on the new road. ⚠ CORRECTED THE SAME DAY: the StatemenT that PrinT/CerR/CouT
     hand back is the pROPERTIEs node, NOT the grammar rule -- measured isRule 0, hasNewParse 0 by measureAdoption. The
     first write-up and commit 830f125 called it the grammar rule from its tag alone.
     A RULING IS OWED AT A PAUSE (Tony, 2026-09-24): what the yield channel may receive. The (b) guard stays UNARMED.
     ⚠⚠ RULED 2026-09-25 (Tony, on ipc SEQ 121's seven cases). LANDS WITH PARSE-THEN-FIRE STEP 2; NOTHING CHANGES NOW.
       1-5  A construct hands its parent a VALUE. The label tree never holds a field, a property node, or a stand-in
            label. An IF whose arms did not run hands back nothing (labelNO's meaning). adoptT's FIELD pin goes 1 -> 0
            at step 2 -- and its PROPERTY sibling with it, so that row needs a new non-zero sibling then.
       6    break / continue / return are CONTROL, on a channel of their own: the keyword action writes it, the action
            firing children reads it after each child. NEVER on the value channel.
       7    Unchanged: a parse-deciding null return fails the parse; exempt.
     The (b) guard is not armed and will not need to be: ruling 1-5 makes the hazard unconstructable.
     Standing visibility: measureAdoption (Generate.rtn, parseTrace-gated) at the adoption seat, and pop.sh's adoptT
     rows pin the live-field count at 1 (Iterate -> s2C) with PROPERTY as the non-zero sibling. The probe's stderr cost four
     captured rows (manyScratch.target, convDriveT CD-1/3/5); bare HEAD reads 627 again.
```

### F-121 — ✅ CLOSED 2026-09-24 — a REJECTED `StatemenT` drive on the NEW road abandons the file that ran it

**What.** Driving `StatemenT(x)` natively, where x fails to parse, returns, but the calling file's NEXT statement
then fails to match (`RunRulE: expected a method not cerr`) and the file is ABANDONED at exit 0 -- no ran-marker,
no sentinel. 31 of 31 rejected StatemenT drives do it; accepted StatemenT drives and rejected ExpressioN drives
do not. THE OLD ROAD RECOVERS: the same drives (`else s2Y = 2;`, `if ;`) without `parser(DO)` return and reach
the sentinel.
**Where.** Not located. The failed new-road StatemenT leaves the parser's input state (divert stack, floor, or
mark) such that the caller's statement stream no longer parses. driveStep's pop loop and inputFloor are the
first places to read.
**Evidence.** 2026-09-24 native re-measure, jitLadder/station2/nativeRemeasure-2026-09-24.results (F-114 entry 19).
**Done when.** A rejected StatemenT drive returns and the calling file continues, as on the old road, pinned
by a row with a line-exact ran-marker and sentinel. **Owner.** Unassigned.
```
ATTEMPT LOG
  1. 2026-09-24, measured (lldb breakpoint callbacks on a native run), no code changed:
     - Clay's hypothesis on StatemenT's rStuff: FALSIFIED as stated. The caller's old-road StatemenT activation
       has its OWN rStuff (not the drive's); its sukcess reads 1 before and after, nothing moves.
     - Input state at driveStep's return is IDENTICAL for a rejecting and an accepting drive (stack 1, floor 0,
       mark at the caller's next statement), so the pop loop and inputFloor are not it.
     - driveStep returns NULL for a rejected drive on BOTH roads; the old road's caller survives it.
     - THE FLIP, read off every old-road GroupItem::parse frame on the stack: the caller's XPRESS activation
       goes sukcess 1 -> 0 across the rejecting drive, NEW ROAD ONLY (old road stays 1). The drive tried
       StatemenT's alternatives, Xpress among them, and the failed attempt wrote sukcess=0 into the rStuff the
       caller's in-progress Xpress holds. The caller reads its own flag as failed, retries the statement (a
       SECOND drive of the same field), and the file is abandoned. So it IS Clay's mechanism, on Xpress.
     Fix location is a ruling: the drive boundary cannot see the caller's old-road rStuffs (they are not on the
     activation list); options in the 2026-09-24 report.
  2. Tony's ruling: option 1, gated on a census. CENSUS of post-return sukcess reads: exitFromParse, the leaves,
     checkInput read their own flag INSIDE the call; runRule/driveStep/jitProbeDrive/jitted bodies read the
     RETURNED value; parse() has no new-road fork; the old road's GroupItem::parse reads its OWN activation's flag
     -- the victims, not dependents. The one post-return reader is measureLoopVerdict, a witness whose question IS
     the flag, exempt by purpose. -> sukcess joined parseRule's per-call bracket with the other five.
  POP: stmtRejT, seven copies (six rejecting + srOk) -- exact-line ran-marker and sentinel, and the caller's
     Xpress flag via the new measureOldFireFlag witness (OLDFIREFLAG rule=Xpress sukcess=1). All 59 re-measure
     inputs: rc 0, ran-marker and sentinel on every one, no verdict changed
     (jitLadder/station2/nativeRemeasure-2026-09-24-afterF121.results). Old road unchanged.
     loopVerdict RE-PINNED WITH A SENTENCE: the bracket makes the post-loop flag stale by construction, so
     DISAGREE became reachable (13 zero-match loops reading a restored 1) -- its positive control; the count
     decides, and the value rows on those drives stay green. H7: sukcess out of the bracket -> srElse loses its
     ran-marker and sentinel, the Xpress flag reads 0, loopVerdict DISAGREE returns to 0.
```

### F-120 — ✅ CLOSED 2026-09-24 — the `$` print shortcut does nothing on the NEW road

**What.** `print $ "a" "b";` prints `ab` on the old road (`$` flips useDefaultSpace) and `a b` on the new road --
the toggle never takes effect, and no `$` is printed either. Not caused by deferredAbove: under ruling (b)
ShortcuT reads held=1 inside the drive and the output is unchanged.
**Where.** Not located. The toggle lives in GroupActions.rtn appendGroup's isShortcut arm; the question is
whether the new road's PrintXP item for `$` arrives there carrying isShortcut.
**Evidence.** 2026-09-24, native, both roads, one process each (F-114 entry 17).
**Done when.** `print $ "a" "b";` prints `ab` on the new road, pinned by a value row -- which also makes
deferNatT's dfLeak/dfLeakW rows discriminating. **Owner.** Unassigned.
```
ATTEMPT LOG
  1. 2026-09-24, one mechanism with F-120/F-116: on the new road EVERY print shortcut was dropped -- `$` `_` `::`
     backtick, and `:` on cerr. ShortcuT is the one rule the new road hands to the old road mid-drive, and
     driveStep called rule.parse(0): no parent stuff, so attachLabel returned at `!pStuff` and ShortcuT's
     isShortcut label never reached PrintXP. driveStep's old-road fallback now passes the enclosing activation's
     stuff (top of the activation list, when it is not a floor); a real drive has pushed its floor and still
     passes 0. -> all six shortcut cases print as the old road does; cerr ends its line.
  POP: deferNatT dfLeak1 (if 1: `abc d `) and quoteNatT qnCe (`hi` ends its line); dfLeak/dfLeakW now
     discriminate. H7: the fix removed -> dfLeak1 prints `a b c d `, qnCe's line does not end.
```

### F-117 — ✅ CLOSED 2026-09-24 — `print .5;` on the NEW road prints NOTHING (ranked above the old road's crash on it)

**What.** A StatemenT drive of `print .5;` returns at exit 0 and prints nothing -- a silent wrong answer
on valid input. The OLD road crashes on the same statement at top level (exit 139). Ranked ABOVE the
crash, because a crash announces itself and an empty print does not.
**Where.** Not located. `.5` is TokenXP with the `.` unary and NumbeR `5`; the value never reaches the
print sink. Check whether `.` is being read as the leading-dot accessor rather than a number.
**Evidence.** 2026-09-24, native, after c7c9e6c: `StatemenT((print .5;#))` prints no line; the old-road
twin `print .5;` in a plain file exits 139. `ExpressioN(".5")` returns at exit 0 (unaryNatT unDot).
**Done when.** `print .5;` prints 0.5 (or what Tony rules `.5` means) on the new road, pinned by a
value row. **Owner.** Unassigned.
```
ATTEMPT LOG
  1. 2026-09-24, Tony's ruling (a): A NUMBER NEEDS A LEADING DIGIT; `.5` is not a number. Located first: the old
     road read `.5` as a leading-dot ACCESSOR on 5 with no target and died in opDot (GroupRules.mm:8754,
     `target->get` unguarded); the new road took the same path and printed nothing. refuseLeadingDotNumber
     (ruleActions.rtn), called from aCTionTokenXP's unary-only arm, refuses a leading `.` on a LITERAL number by
     name -- REFUSED ANYorNum -- `.5` is not a number -- a number needs a leading digit; write 0.5 -- and leaves
     the term a harmless primary so the statement is silenced, not the file abandoned. A `.` on a FIELD (the
     accessor road) is untouched: every lastREF row unchanged.
  2. The old road then refused AND printed `5`: a refusal stops runOP (operators) but a primary goes straight to
     appendPrintXP. appendPrintXP -- the one print walk -- now stops at a raised refusal, so a refused statement
     prints nothing on either road.
  POP: unaryNatT unDot/unPrDot (refuse by name, print nothing), unPr05 (control, 0.5), dotNumT (old road:
     refuses, only 0.5 printed, sentinel). H7: both changes removed -> dotNumT exits 139 with no sentinel, and
     the new road prints nothing with no REFUSED line.
```

### F-118 — `print -1;` prints `1` on BOTH roads: `-` is a print-list ShortcuT (language design, Tony)

**What.** `print -1;` prints `1` and `print -s2Y;` prints the positive value, old road and new alike.
`s2Y = -7;` stores -7, so negation itself works; inside a print list the `-` is taken first.
**Where.** incant/grammar: `ShortcuT=[-+~`$_:,]+;` and `PrintXP ShortcuT; PrintField ExpressioN FormaT?;`
-- the ShortcuT alternative comes first and consumes the `-`.
**Evidence.** 2026-09-24, native, both roads (see F-114 entry 12).
**Done when.** Tony rules what `print -1;` means. This is a language-design question, not a defect
until ruled. **Owner.** Tony.
```
ATTEMPT LOG
  (none)
```

### F-119 — `dumpRuleTerms` reports `onGroup` by visit history, not by grammar

**What.** `onGroup` is written only by the old road's getWhatFollows (lazily, on the faces the old road
parses through), and nothing on the new road writes it. So `dumpRuleTerms`'s `onGroup=NONE` means "the
old road never visited this face" and can change with what a fixture happened to parse first.
**Where.** genParse.rtn dumpRuleTerms (the rule line and each term's line); noted at the instrument
with a one-line comment (`visitDependent`).
**Evidence.** 2026-09-24 census (F-114 entry 13): onGroup has no new-road reader on the parse path.
**Done when.** The dump reads a grammar fact or labels the field as visit-dependent in its output.
Low priority: dumpRuleTerms is diagnostic. **Owner.** Unassigned.
```
ATTEMPT LOG
  (none)
```

### F-116 — ✅ CLOSED 2026-09-24 — `cerr "hi":;` driven on the NEW road prints no trailing newline

**What.** A StatemenT drive of `cerr "hi":;` prints `hi ` to stderr and the NEXT stderr line runs on
after it (`hi QN RETURNED`). `print "hi";` and `print s2N "and" s2Y:;` on the same road end their line.
**Where.** Not located. The `:` is the newline marker in a print list; the cerr sink on the new road
(aCTionCerR -> opCerr) is where to look first.
**Evidence.** 2026-09-24, incant/pop/quoteNatT's qnCe copy, native, after 22da97b.
**Done when.** qnCe's cerr ends its line, pinned by a value row beside quoteNatT's print rows.
**Owner.** Unassigned.
```
ATTEMPT LOG
  1. 2026-09-24, one mechanism with F-120/F-116: on the new road EVERY print shortcut was dropped -- `$` `_` `::`
     backtick, and `:` on cerr. ShortcuT is the one rule the new road hands to the old road mid-drive, and
     driveStep called rule.parse(0): no parent stuff, so attachLabel returned at `!pStuff` and ShortcuT's
     isShortcut label never reached PrintXP. driveStep's old-road fallback now passes the enclosing activation's
     stuff (top of the activation list, when it is not a floor); a real drive has pushed its floor and still
     passes 0. -> all six shortcut cases print as the old road does; cerr ends its line.
  POP: deferNatT dfLeak1 (if 1: `abc d `) and quoteNatT qnCe (`hi` ends its line); dfLeak/dfLeakW now
     discriminate. H7: the fix removed -> dfLeak1 prints `a b c d `, qnCe's line does not end.
```

### F-115 — END OF INPUT eats a repetition's last match: one family, two spellings

**What.** A repetition whose NEXT attempt meets end of input loses the match it already has.
(1) 2026-09-22 seal, banked: `"ab"+` on `"ab"` returns true with the mark unmoved; the name-side
spelling does it too. (2) 2026-09-24, F-114 site 1: a trailing ONE-CHARACTER name is not consumed --
`ExpressioN` on `d` fails, on `5d` consumes 1, on `5 d` consumes 2, while `ab` consumes 2.
**Where.** (2) is traced: NamE's `first` takes the character, `nameSet*` then runs checkInput, which
fails at `if !*atRuleMark goto checkFailed` (RuleStuff.twk checkInput), and exitFromParse's
min-zero rescue (`Generate.rtn`, minZeroIsSatisfied) covers only `max <= 1`, so a `*` set at end of
input returns 0. (1) is not traced; same family by symptom, not yet by mechanism.
**Evidence.** new road, lldb station-2 drive, one process per input; `jitLadder/station2/f114site1`.
**Widened 2026-09-24, and it is NEW-ROAD ONLY:** `x + 1` reads 1/5 on the OLD road (GroupItem::parse
driven directly, abc 1/3 as control) and 0/0 on the NEW road -- so a one-character name fails MID-input
too, not only at end of input, and the old road does not share it. `xy + 1` is 1/6 on the new road.
**Done when.** `d` matches 1/1 and `5d` consumes 2 on the new road, and `"ab"+` on `"ab"` advances
the mark -- each driven, both roads compared. **Owner.** Tony (a min-zero rule at end of input is a
ruling on what `*` means there).
```
ATTEMPT LOG
  (none)
```

### F-114 — a new-road drive of ExpressioN on `)`, `#` or `"` crashes in `interpretXP`

**What.** Driving `ExpressioN` on the NEW road (after `parser(DO)`) with the single-character message
`)`, `#` or `"` dies at EXC_BAD_ACCESS, address 0x10. `}` and `;` refuse cleanly (verdict 0, consumed
0) and `@` matches, so it is those three characters, not single characters in general.
**Where.** `interpretXP`, GroupRules.mm:4043 on the 2026-09-23 build (frame 0 of the crash). Interpreted
road -- no jitted code is involved.
**Evidence.** 2026-09-23, jitter station 1: `jitProbeDrive(ExpressioN, ")", 0)` under lldb with
`expr -u false`, one process per character. Station 2's calibration meets the same 0x10 signature on
statement-shaped inputs across many rules; not yet shown to be this site.
**Widened 2026-09-23 (jitter station 2), measured, one process per input, frame 0 by lldb:** the
new road SEGFAULTS WHERE A PARSE SHOULD FAIL. 40 inputs driven from the two roots (StatemenT,
ExpressioN) with `jitProbeDrive(root, root, msg, 0)`; **38 crash at THREE sites, 2 hang**:

| site | fault | inputs |
|---|---|---|
| `interpretXP`, GroupRules.mm:4043 | null+0x10 | **29** -- every near-miss statement through StatemenT: `if 1 < 0`, `if 1 < 0;`, `if ;`, `if 1 < 0 s2Y = 1;`, `while 1 < 0`, `while 1 < 0;`, `while 1 < 0 s2Y = 1;`, `print`, `print ;`, `print }`, `print 1`, `search ;`, `search Utilities list`, `search Utilities list;`, `else`, `else s2Y = 2;`, `else if 1 < 0; s2Y = 1;`, `for s2C s2L;`, `(1)`, `#5.2d`, `#-5s`; and through ExpressioN: `)`, `#`, `"`, `print 1;`, `if s2N; s2Y = 1;`, `if 1 < 0; s2Y = 1; else s2Y = 2;`, `while 1 < 0; s2Y = 1;`, `for s2C in s2L; s2Y = 1;` |
| `aCTionQuotE`, GroupRules.mm:1024 | null+0x0 | **7** -- every quoted input: `'q'`, `'q`, `="q"`, `aa isRule tt="q";`, `cerr "hi":;`, `print "hi";`, `print s2N "and" s2Y:;` |
| `aCTionTokenXP`, GroupRules.mm:1367 | null+0x0 | **2** -- a leading unary: `-1`, `.5` |
| HANG (90s alarm) | -- | `s2L(1)`, `s2L[1]` |

⚠ **THE IF/WhilE/PrinT REJECTS IN THE STATION 2 CERTIFICATE ARE BLOCKED HERE**: every near-miss that
makes those rules fire and fail lands on the first row. The fields are declared (`s2N`, `s2Y`, `s2L` in
`jitLadder/station2/driveS2`), so none of this is an undefined name. Three sites is likely three fixits,
not one -- split on Tony's word. Inputs, harness and list: `jitLadder/station2/` (crashpairs, pairs).
**Done when (widened).** Each input above fails its parse cleanly with consumed 0 -- a parse that should
fail must fail, not segfault. **Owner.** Tony opens 2026-09-24 on it; the full jitter sweep waits.
**Site 1 residue, 2026-09-24 -- SAME-RULE RE-ENTRANCY, and it is a ruling, not a fix.** A rule's label
lives in its rStuff -- one per rule, not one per activation -- so a nested activation of the SAME rule
mints into the outer one's slot and the outer fires on an empty list. Traced on `#5d` (ExpressioN ->
StringXP -> PrintField -> ExpressioN): the second inner ExpressioN's Token mints `into=ExpressioN
intoAt=<the first inner's slot>`. Predicted and confirmed: `(1)` FAILS on the new road (v=0; should match
3), and `s2L[1]`/`s2L(1)` still hang. Where per-activation parse state lives is the frames question
(docs/jit.md §0) -- Tony's.
```
ATTEMPT LOG
  1. aCTionBrancH (ruleActions.rtn): a null `return` operand substituted the `return` KEYWORD NODE --
     truthy -- so `return Token();` with Token failed read as a MATCH and the rule's action fired on an
     empty list. Interpreted road now substitutes ruler.falseResult (the flag still rides it, as it
     already rides trueResult); jitting keeps BrancheS (KE-3). -> 27 of site 1's 29 fail cleanly (v=0 c=0).
  2. checkInput (RuleStuff.twk) stops writing sukcess, reports via a local -> fleet 465 -> 28 green:
     the OLD road's GroupItem::parse relies on the gate's write for rules with no match arm.
     REVERTED WHOLE; bought the fact that the fix belongs in the new-road leaves.
  3. The six new-road leaves (Generate.rtn: parseAny, parseCharacter, parseContainer, parseSet,
     parseString, parseUpTo) clear sukcess after the gate passes. checkInput sets it TRUE on a guard
     pass and a leaf set it only on a match, so a guard-passing MISS was a success: `do print 1;
     whale 1 < 0;` was accepted in full (24) like `while`; now 11, same as `xhale`. `d` no longer
     matches zero-width through Operators (and Token+ no longer spins 9999 times on it).
  CONTROLS (jitted-free, one process per input): abc 1/3, 42 rest 1/7, print 1; 1/8, DO 1/24,
     IF 1/18, WhilE 1/21 -- station 2's certified numbers, unmoved through both fixes.
  POP: pop.sh 465 green / 2 parked, rows identical; jitLadder 214 ok, PASSED; canary 348.
  STILL CRASHING at site 1: `#5.2d`, `#-5s` (and `#5d`, `#5d s2N`, `#5d;`) -- the re-entrancy above.
  NEW, not chased: a TRAILING ONE-CHARACTER NAME is not consumed -- `d` fails, `5d` consumes 1.
     `first` takes the character, then `nameSet*` meets end of input, checkInput fails, and
     exitFromParse's min-zero rescue covers only max <= 1.
  Sites 2 (aCTionQuotE) and 3 (aCTionTokenXP): not started.
  4. 2026-09-24 SITE 2 IS THE INSTRUMENT, NOT THE PARSER (H16). No rule re-enters on the crash stack
     (StatemenT > WardeD > PrinT > stuff > PrintXP > PrintField > ExpressioN > Token > QuotE), so it
     was checked as independent -- and then it would not hold still: the crash VANISHES under a
     breakpoint stop at aCTionQuotE, under a conditional breakpoint, and under traceParse, and the
     label that fires has its children in those runs and none in the crashing one. GC_DONT_GC=1
     does not change it. NATIVE drives (no lldb, `DO("...")`-style, one process each, exit status
     taken directly): `"hi"`, `print "hi";`, `cerr "hi":;`, `print s2N "and" s2Y:;` all exit 0 with
     QuotE firing once. So the seven quote "crashes" belong to jitProbeDrive-under-lldb; nothing
     landed. Site 3 (`-1`, `.5`) and `#5d` DO crash natively (139) -- those rows stand.
  5. ⚠ ENTRY 4 IS VOID, AND SITE 2 IS REOPENED (2026-09-24, same day). The native drives it cites
     were spelled `ExpressioN(("hi"#));` -- an inline literal that does NOT parse as a statement. The
     file was ABANDONED at exit 0 and the drive never ran; the "after" marker I counted matched the
     text inside the ABANDONED message's resume line. So "exit 0, QuotE fired once" measured nothing.
     Re-driven with the input held in a define field (`qnHi=("hi"#); ExpressioN(qnHi);`), every quoted
     input CRASHES natively at aCTionQuotE (GroupRules.mm:1030, quoteBody null), exit 139 -- plain,
     under MallocScribble=1, and traced -- deterministic, not a scribble-exposed read. Native stack at
     the crash: QuotE > Token > ExpressioN, no rule twice, so it is NOT the re-entrancy and does not
     wait on the bracket. One QuotE fire in the drive; the trace shows both terms attach into QuotE's
     label (pLabel=1 pRule=QuotE), yet the label that fires has no list. Lead, not a cause: under lldb,
     tik's attached `lab` was a grammar-range node, not a minted label (fireLabelMethod's
     `label = actionMethod(label)` returned the rule node).
     What survives of entry 4: under the lldb jitProbeDrive the crash DOES vanish when a breakpoint
     stops or traceParse is on -- measured, unexplained, and a reason to trust native rows over lldb ones.
     FLEET: genLadder/pop.sh quoteNatT -- five inputs born red (qnHi qnPr qnCe qnPs qnEq), one process
     each, road checks green; qnAbc is the green control.
  6. THE CALL BRACKET (Tony's ruling, 2026-09-24). parseRule lifts its OWN rStuff state -- label,
     parentLabel, parentStuff, hereAt, kount -- into C++ locals at entry and puts it back after
     exitFromParse, before its single return. sukcess and the guards stay out; the container's
     label is NOT bracketed (checkInput:1222's handoff is deliberate). The locals are declared in a
     `-% %-` passthrough, not a separate function: every existing passthrough lives inside a function,
     so a file-scope struct would have needed a new header (bear-trap #5); tok never sees a passthrough
     declaration, so #42 cannot fire -- the generated diff against HEAD is the two blocks and nothing else.
     -> `#5.2d`, `#-5s` fail cleanly (v=0 c=0); `#5d` 1/2; `#5d s2N` 1/2 (the `d` is F-115).
     CONTROLS unmoved: abc 1/3, 42 rest 1/7, print 1; 1/8, DO 1/24, IF 1/18, WhilE 1/21.
     FLEET: genLadder/pop.sh nestNatT -- nnFmt, nnFmtN, nnFmtS green, nnAbc the control; native, one
     process each. H7, bracket removed and rebuilt: the three nested copies exit 139, nnAbc stays green.
     NOT cleared, measured: `s2L[1]`, `s2L(1)` still hang (native, killed by alarm at 30s, 3 arrivals).
     `(1)` reads v=0 c=0 on the new road. ⚠ The "(1) should consume 3" in entry 5's residue note was
     MINE and UNMEASURED: the grammar has Parens only as an InvokeArg (a postfix), so a bare `(1)` may
     not be an expression on either road. An old-road reading was attempted and is VOID (H16): the lldb
     replica of the drive read abc 0/0.
     NOT built: a direct H19 row (outer label survives an inner same-rule call) -- nestNatT witnesses it
     by crash/no-crash only; and the self-container control row -- no rule with itself as container is
     known, so the row needs a shape ruled first.
  7. Rulings, 2026-09-24: the -% deviation in entry 6 is ACCEPTED. The self-container control row is
     DROPPED -- that edge (a rule whose container is itself, where a put-back after exitFromParse could
     undo a promotion) is COVERED BY H7: the bracket-removed rebuild is the only control it gets.
     `(1)`'s "consumes 3" is RETRACTED (Clay's error, carried from entry 6); measure (1) only if it is
     legal on the old road, with a control that scores abc correctly.
  8. SITE 2 FIXED -- THE TERM LABELS ARRIVED EMPTY. Measured natively, lldb breakpoints armed at the
     drive: the node QuotE's terms attach into and the label aCTionQuotE fires on are the SAME node
     (and body), and it carries both children -- but both have data 0, so `*tik.gText` is a null read
     (GroupRules.mm:1030). Five leaves -- parseAny, parseCharacter, parseSet, parseString, parseUpTo
     (Generate.rtn) -- wrote the match into their label and then ran an unconditional `label.clear()`
     before exitFromParse attached it. parseContainer already carried keepTheMatch; the five now clear
     only on failure. -> `"hi"` 1/4, `print "hi";` 1/11 and prints hi; `print s2N "and" s2Y:;` prints
     0 and 0. Station 2's accepting controls unmoved. Fleet: only the ten quoteNatT runs/sentinel rows
     moved (red -> green), plus two new value rows; jitLadder 214. H7 = the preceding build (identical
     but for the five conditions), where those rows were red at 139.
     Seen, not chased: `cerr "hi":;` on the new road prints hi with no trailing newline.
     NOT the frontier's station 4 (CT-5) -- it still fails identically.
  9. THE DIRECT OUTER-LABEL ROW. measureFireLabelActionIn now also prints `LABELKIDS <rule> n=<k>` --
     the child count of the label the action receives, at the fire (parseTrace-gated; no pinned
     target moved). nestNatT asserts the LAST ExpressioN fire in each drive -- the outermost -- has
     n >= 1. H7, bracket removed and rebuilt: nnFmt's last fire reads n=0 and then exits 139; nnAbc
     reads 1 either way, so on nnAbc the row is the control. Restored .mm byte-identical.
     `(1)` ON THE OLD ROAD, measured with a valid control (GroupItem::parse driven directly: abc 1/3,
     42 rest 1/7, `}` 0/0): `(1)` 0/0, `(1) + 2` 0/0. Not legal on either road -- the new road's
     0/0 agrees, and nothing further is owed on it.
  10. SITE 3 IS NOT SITE 2's MECHANISM -- IT IS THE 09-20 SHAPE, AND THE CAUSE IS A FACT ONLY THE OLD
     ROAD COMPUTES. Native `-1`, lldb armed at the drive: TokenXP's label holds two children, UnaryOPS and
     one tagged **NumbeR** -- no `ANYorNum` -- so `xpress->get("ANYorNum")` is null and GroupRules.mm:1373
     dereferences it. Trace: NumbeR attaches into ANYorNum with isTarget=0 (so no promote, no retag), and
     ANYorNum then hands a NumbeR-tagged label up to TokenXP. isTarget is set only by getWhatFollows
     (RuleStuff.twk:238: a member of a non-bin parent is a target), which is called only from getStuff,
     which only the OLD road's GroupItem::parse calls. Measured at the drive: ANYorNum's NumbeR face
     followed=0 isTarget=0 -- the old road never visits it while parsing the file, because numbers take
     Token's NumbeR first -- while ANYorNum's ANYtoken face, which it does visit, reads 1/1. `42` is fine
     because Token reaches NumbeR before TokenXP. Not fixed: WHERE the new road should compute what
     getWhatFollows computes is a ruling.
  11. SIBLING CENSUS of Generate.rtn's parse* methods, read-only, 2026-09-24 -- the table is in the
     2026-09-24 report and in docs/parseSiblings.md (retired 2026-11-11, git 2144dde6). Nothing fixed from it.
  12. SITE 3 FIXED (Tony's ruling, 2026-09-24). setTargetFlag (Generate.rtn) is a NEW-road function that
     computes isTarget and nothing else -- getWhatFollows' target rule, never its onFail/onGroup/hasMacro/
     testMatch -- called from setParseWalk on every face with rStuff, before the installed/re-entry exits.
     getWhatFollows is called at neither time. §7.1 CHECKED: getWhatFollows NO LONGER writes the parent's
     rStuff.min = 0 -- that promotion was retired 2026-09-03 (SEQ 152, RuleStuff.getWhatFollows.
     promotionRetired), so there was nothing to leave out.
     AGREEMENT, via the parseTrace-gated witness measureTargetAgree at generation (driveS2 + traceParse):
     201 faces -- 129 agree, 69 the old road never visited, 3 differ old=1 new=0: TraiT under NewGroup,
     NamE under ANYtoken, StatemenT under BasicElse. All three are `@` in the grammar -- the modifier set
     the flag, not getWhatFollows, and setTargetFlag never clears -- so it agrees with getWhatFollows on
     every visited face. Known positive: ANYorNum's ANYtoken 1/1. ANYorNum's NumbeR goes 0 -> 1.
     -> `-1`, `.5`, `-s2N` exit 0 natively; TokenXP's label carries UnaryOPS and ANYorNum. `s2Y = -7;` via
     StatemenT stores -7. FLEET: unaryNatT (unNeg, unDot, unSet + value, unAbc control). H7: the call
     removed and rebuilt -> unNeg, unDot, unSet exit 139, unAbc green. Restored .mm byte-identical.
     Seen, not chased: `print -1;` prints 1 on BOTH roads (`-` is a ShortcuT in a print list), and
     `print .5;` crashes the OLD road (139) while printing nothing on the new.
  13. CENSUS, read-only: new-road readers of onFail, onGroup, hasMacro. NONE on the parse path. onFail has
     no reader anywhere, either road. onGroup and hasMacro are read only by the old road's GroupItem::parse
     (GroupItem.twk:1309, 1315, 1318). The one new-road-side reader is dumpRuleTerms (genParse.rtn:361,
     387), a diagnostic print -- so its "onGroup=NONE" reflects which faces the old road happened to visit.
  14. parseLoop DECIDES ON THE COUNT (Tony, 2026-09-24; SEQ 195's countNotFlag). `if sukcess return
     trueResult;` is REMOVED. Evidence that no measured row could move: a temporary probe for the only
     case where it decided anything -- flag set, kount < min -- fired 0 times over 171 pop.sh captures,
     the jit ladder and 52 station-2 drives (docs/parseSiblings.md (retired 2026-11-11, git 2144dde6)). A permanent trace-only witness,
     measureLoopVerdict, prints the flag beside the count at every verdict; pop.sh's loopVerdict row pins
     DISAGREE at 0 over 48 witnessed verdicts in the native drives, with the total as anti-vacuity.
     ⚠ THE ROW IS UNCONTROLLED UNTIL REACHABLE (the kant8N precedent): no fixture produces a stale flag
     with a short run, so no fixture can make the row go red. The WITNESS itself was validated by lldb
     injection -- flag preset to 1 and the first Token attempt made to fail without writing it -- and
     printed `LOOPVERDICT rule=Token flag=1 kount=0 min=1 DISAGREE`. That validates the instrument, not
     the row, and the row's comment and label say so.
  15. THE HANGS ARE ONE MECHANISM: A CYCLE IN THE parentStuff CHAIN (2026-09-24, native, lldb attached to
     the hung process). `s2L[1]` and `s2L(1)` spin in GroupItem::deferredAbove, which walks
     stuff->parentStuff upward until null. The chain, read in the live process:
         numberSet > NumbeR > Token > ExpressioN > Braced (Parens) > InvokeArg > TokenXP > Token > ...
     -- the SAME Token rStuff revisited, forever. The inner Token call (inside the subscript) runs on the
     same face as the outer one, and parseRule's parentRepair points that shared rStuff's parentStuff at
     the INNER ExpressioN for the length of the inner call. The bracket restores it at exit, but the walk
     happens during. Stack depth is only ~87: a loop, not runaway recursion.
     ⚠ A SECOND DEFECT RIDES WITH IT, and a cycle guard alone would not fix it: once Token's parentStuff
     points at the inner ExpressioN, every activation OUTSIDE the recursion (the outer ExpressioN, the
     statement, any `defer` rule above) is gone from the chain, so deferredAbove cannot see a deferred
     ancestor there. The chain is not the activation stack whenever a face recurses.
     NOT FIXED -- where the parent chain lives is a ruling. Options named in the 2026-09-24 report.
  16. THE HANGS FIXED (Tony, 2026-09-24: option 1, ruling (a)). jitContext.h holds a ParseActivation list
     (WHO IS ACTIVE ABOVE). parseRule pushes its activation in the bracket's passthrough and pops it right
     after exitFromParse, before its single return; driveStep pushes a FLOOR around a real drive (a field
     carrying data). deferredAbove: a NEW-road fire (exitFromParse raises a one-shot gFireFromNewRoad, which
     deferredAbove consumes on read) walks the list to the floor, skipping its own top entry; an OLD-road
     fire keeps the parentStuff walk. parentStuff is unchanged and means WHERE TO ATTACH -- both sites say so.
     Measured before building: today's walk at a top-level drive ended at the drive root (ExpressioN ->
     null), so the floor preserves it; deferredAbove's one caller, fireLabelMethod, serves BOTH roads.
     -> s2L[1], s2L(1) exit 0 natively; `print s2L[1];` prints aa, and its NumbeR, reached THROUGH the
     same-face Token recursion, reads held=1 end=deferred (PrinT); PrinT under the drive root reads
     end=floor. FLEET: deferNatT (4 copies + through-recursion, floor and value rows). H7: the change set
     removed and rebuilt -> dfSub, dfCall, dfPrint hang again (alarm, 142), dfAbc returns. Restored .mm/.h
     byte-identical.
     ⚠ THE (b) TRIPWIRE IS BORN RED, AND IT RETRACTS A CLAIM IN THE 2026-09-24 REPORT. I said ShortcuT, the
     one old-road rule the new road dispatches mid-drive, had no action -- read off actionType=0 alone. It
     HAS one, aCTionShortcuT (ruleActions.rtn:942), and it fires inside the print drives with the old-road
     answer held=0 end=empty, while the same rule under PrinT in the file's own parse reads held=1. Outputs
     are still right (print drives print 0 and 0 and hi). The row fails with Tony's message: rule on (b).
     DEBTS: (i) THE INLINE RUNG inherits the activation list as well as the bracket -- an inlined parse
     body skips parseRule, so it must push/pop its activation itself or the frame model must replace it.
     (ii) UNMEASURED: a drive started from INSIDE a new-road action (the floor would then hide new-road
     activations below it); no fixture reaches it.
  17. RULING (b) REFINED (Tony, 2026-09-24): a fire walks the activation list whenever an activation sits
     above the drive floor, EITHER road, and parentStuff otherwise. The one-shot road flag is gone -- the
     rule no longer needs the road. Discriminating fixture, run first: `if 0; print $ "a" "b";` (and
     `while 0;`) then `print "c" "d";` in one drive process prints `c d` -- NO LEAK SEEN, but NON-
     DISCRIMINATING: `$` has no effect on the new road at all (old road `ab`, new road `a b`) -- banked as
     F-120. -> ShortcuT inside the print drives reads walk=list held=1 (was held=0); the tripwire (a chain
     walk inside a drive on a rule with an action) is GREEN at 0 over 356 in-drive fires. FLEET: the
     ShortcuT held=1 row, dfLeak/dfLeakW value rows (labelled non-discriminating), deferNatT's rows re-pinned
     from `road=` to `walk=` because the witness's format changed with the rule. H7: rebuilt at ruling (a)
     -> ShortcuT reads held=0 inDrive=1 and its row goes red (the tripwire row itself would read a vacuous 0
     there, since (a)'s witness prints road=, not walk=). Restored .mm/.h byte-identical.
  18. THE (b) TRIPWIRE ROW HAS NO WORKING NEGATIVE CONTROL OF ITS OWN (Tony, 2026-09-24). Under ruling (a) the
     witness printed `road=`, not `walk=`, so rebuilt at (a) the tripwire's grep reads a vacuous 0. The
     ShortcuT held=1 row carries the control instead: at (a) it reads held=0 and goes red.
  19. NATIVE RE-MEASURE OF THE CRASH CENSUS (2026-09-24, Tony: the lldb drive gave false readings). All 28 banked
     crashpairs plus F-114's originals, 59 inputs, one native process each, define-held `(…#)` input, line-exact
     ran-marker and sentinel, alarm 30s. Results: jitLadder/station2/nativeRemeasure-2026-09-24.results.
       CRASHES 0, HANGS 0 (this morning: 38 crashes over three sites + 2 hangs). Every site-1/2/3 input and
       both hang inputs now exit 0.
       REFUSES: `.5`, by name, on both roots (F-117).
       ⚠ NEW: 31 of 31 REJECTED StatemenT drives ABANDON THE CALLING FILE -- the drive returns, then the file's
       next statement fails to match and the run ends at exit 0 with no sentinel. New road only (the old road
       recovers). Banked as F-121. Rejected ExpressioN drives are clean.
       ⚠ INSTRUMENT NOTE: the first grading was void -- its sentinel check matched the words inside the
       ABANDONED message's resume text. Every check is line-exact now.
  20. THE NATIVE JITTED DRIVE (Tony, 2026-09-24). probeDrive (jitEmitters.rtn, registered in incant/setup) wraps
     jitProbeDrive from incant: one argument whose attributes name root, armed, msg and jitted; the rules are
     found BY NAME STRING (bear-trap #34). CONTROL (incant/pop/probeDoorT, fleet rows): the interpreted arm
     reproduces the certified native readings (abc 1/3, 42 rest 1/7, print 1/8, DO 1/24, IF 1/18, WhilE 1/21,
     the stmtRejT rejects 0/0) and the jitted arm station 2's jitted rows -- every pair agrees on EVERY field.
     ⚠ ONE MOVE, NAMED, NOT EXPLAINED: DO accept's term count reads 53 on BOTH roads where station 2 certified 54
     on 2026-09-23. A shared change today, not the door; the absolute count is left unpinned until explained.
     SINGLE-CHANGE TEST (Tony, 2026-09-24): only 5cbe369's leaf sukcess reset removed -> DO accept reads 55 on both
     roads (DO reject 1053: the Token+ zero-width spin the reset stops). So the reset is -2 and something else today
     +1; neither 54 nor 53. BISECT PARKED for a jitting pause -- verdict, consumed and engine agreement unaffected.
     FROM HERE THE lldb PROBE (jitLadder/station2/probe.py) IS FOR DEBUGGING ONLY.
  21. THE SITE-1 BOTH-ROADS COMPARISON, PAID (2026-09-24). incant/pop/site1RoadsT drives the 29 site-1 rejects (the
     27 plus #5.2d and #-5s) through the native door, each armed on its root carrier and, where it opens with a
     keyword, on IF/WhilE/PrinT/Search/ElsE/FOR: 47 jitted/interpreted pairs, ALL AGREE on every field, EVERY
     verdict 0, 8 compiles each degrade 0. First run found an instrument limit, not an engine difference: the
     door recompiled a carrier whenever the armed one changed back, and a carrier's symbol can be defined once
     (20 drives refused, duplicate _jit_StatemenT_builtinParseR); the door now keeps one compiled function per
     carrier. The debt below is discharged for the site-1 rejects.
  22. THE ONE-PROCESS SWEEP IS BLOCKED BY F-122 (2026-09-24). probeSweep (jitEmitters.rtn, registered) walks the 65
     carriers from DO, skips the 4 stuff faces, calibrates interpreted over the pairs, picks as pick.py does and
     certifies jitted against interpreted. Prescan of the 177 pairs natively, one process each: 3 crash (F-122's
     assignment-body family) and 1 returns without its sentinel (the multi-line define), so
     jitLadder/station2/pairs.sweep keeps 173. The sweep then certified DO -- AGREE, degrade 0 -- and crashed at
     carrier StatemenT on `if s2N; s2Y = 1;`, which PASSED the one-process-per-pair prescan: F-122 is
     state-dependent, so input exclusion cannot make a one-process sweep safe. Stopped there.
  OWED AT THE SWEEP: compare both roads on the 27 site-1 rejects -- fix 1 was interpreted-only,
     so engine agreement there is a reading, not a measurement. And the station-2 crash census was
     taken through the same lldb drive: re-measure it natively before any row is believed.
  OWED BY THE INLINE RUNG: the parseRule bracket (ruled 2026-09-24) lives in parseRule; an inlined
     parse body skips parseRule, so the bracket must then be EMITTED, or replaced by the frame model.
  23. STATION 2's COVERAGE IS 45 OF 61, NOT 45 OF 45 (2026-09-24, after F-123/F-125; aad2b46). The sweep walks 65 carriers,
     skips 4 stuff faces, certifies 45 (all AGREE) and picks NOTHING on 16. Each of the 16 has ZERO fires across all 169
     calibration drives; all 16 are installed as parseRule (measureParseClass; CodeBody printed no install line), so the
     door could see them -- nothing reached them. Each then driven alone, interpreted, armed, with an input built to reach it:
       PAIRS GAP (reachable, pairs.sweep has no such input): ElsE, BasicElse (`if 1 < 0; s2Y = 5; else s2Y = 7;` fires 1/1),
         ElseIf (`if 1 < 0; s2Y = 5; or 1 > 0; s2Y = 7;` 1/1), LoopRestrict (`for s2C in s2L; attributes s2Y = 1;` 1/1).
         pairs.sweep's else lines are all bare `else ...`, which no root reaches.
       FORMATTED PRINT REJECTED on the new road: FormaT, Precision -- `print s2N#5d;` and `print s2N#5.2f;` read verdict 0,
         consumed 0, so the print fails before FormaT is tried. Not chased.
       NOT A GROKKING NAME: formatWIDTH (`formatWIDTH?=NumbeR`, an attribute-named term of FormaT) and endDef
         (`endDef-=DEFINing`, of define) -- probeDrive refuses to arm them by name; reachable only through FormaT and
         define, which do not fire their terms here.
       THE DEFINE FAMILY DOES NOT REACH ITS TERMS on the new road: Limit (`define xq[2 3]; ;` consumed 15 of 17), TraiTdata
         and DatA (`define xq=5; ;` 12 of 14), Attributes (`define xq isRule; ;` 17 of 19) -- verdict 1, the carrier never
         fires; CodeBody (`define xq={ }; ;`), SetBrackets (`define xq=[a-z]; ;`), MemberS (`define xq: yq; ;`) -- verdict 0.
         Every define drive stops short of its closing `;`, which is also what left `defining` set in F-125. Not chased.
       HARNESS: DelimText -- its input needs `(hi#)` inside a `(...#)` message, and `#)` ends the define value early; the
         repro file was abandoned, so no reading. Needs a pairs-file line (probeSweep reads `\n`-escaped text) instead.
  24. A RULING OWED AT A PAUSE (Tony, 2026-09-24): parseLoop's silent success at max. A term that succeeds without
     consuming repeats to max (100 for `+`) and the loop returns success with nothing said -- F-123's 100 fires were this.
     The old road names the limit (reportRepeatLimit). The choice: REPORT a zero-progress pass, or REFUSE it. Not changed;
     docs/parseSiblings.md (retired 2026-11-11, git 2144dde6) carries the measurement.
  25. THE CHAIN STILL CYCLES, MEASURED FLEET-WIDE (2026-10-01, stroke 5.5a's tap, SEQ 243 R3). A tap walking the
     parentStuff chain on EVERY deferredAbove call (not only where deferredAbove uses it) hung deferNatT dfSub, dfCall,
     dfPrint, probeDoorT, sweepT and oldRoad column do; bounded at 100k steps it found 458 walks that never end, in 10
     processes, across pop.sh + jitLadder + printPop. deferredAbove itself no longer walks the chain on those calls
     (in-drive -> list walk), so nothing hangs; the cycles remain in the data. HANG SOURCE RETIRED BY 5.5b, which
     switches E14 off the chain.
  26. CHAIN WALK DELETED (2026-10-01, stroke 5.5b, SEQ 245, f92428d). deferredAbove walks only the activation list;
     no code walks the parentStuff chain any more, so the 458 cannot run. Reading: a tap on the seal tree entered
     deferredAbove 7,425,628 times (pop + jitLadder + printPop) and the chain path ran 0 times -- after 5.5a the top of
     the list is always an activation. The cycles remain in the DATA (parentStuff still links them); its readers are
     listed in docs/objectModel.md's 5.5b status (R4 census). Fleet row for row; no fixture hangs.
```
Inputs and results: `jitLadder/station2/f114site1` (pairs) and `f114site1.results`.

### F-113 — a standalone `Limit` has never parsed: it fails at `min` straight after the `[`, on both roads

**What.** Driving `Limit` directly on `[1 2]`, `[1 2]]`, `[1]`, `[1]]`, `[12]` or `[12]]` fails every time
with consumed 0 -- before and after f97227d removed its stray second `rightBrace`, so the braces were
never the issue. (Its brackets are `[ ]`, per GroupMain.twk's own note, not `{ }`.)
**Where.** `Limit`'s C++ construction, GroupMain.twk (the `min` term: `item = new("min"); ...
item.embedRule(grok/counter); item = item.group; modify(item,"+");`). Mirror: incant/grammar:58.
**Evidence.** 2026-09-23, traceParse window of the `[1 2]` drive: `CAPFIRE fireLabelMethod leftBrace`
is the last success line; the next term, `min`, prints none, and the mark reads the drive's base at the
2b-before-pop seat. Read BY POSITION -- the trace carries no failure line -- but every term that
succeeds prints CAPFIRE, the noLabel `leftBrace` included, so `min`'s silence is a failure.
~~**Met again 2026-09-24 (F-114 follow-up, parseLoop's missing rewind):** `{2,3}` fails in `define` ... so no
source can create a min >= 2 face.~~ ⚠ **WITHDRAWN THE SAME DAY: `{2,3}` IS NOT LIMIT'S SPELLING.** Limit is
`[min max]` -- leftBrace is `[`, rightBrace is `]` (GroupMain.twk) -- and `{` is an upTo modifier. The real
spelling PARSES in define: `lpS isRule lpA[2 3];`, `lpS isRule lpA[2];`, and a member line `lpA[2 3];` all
reach a clean sentinel. So F-113 is only the STANDALONE Limit drive. Whether `[2 3]` actually sets min 2 on
the face was not measured (dumpRuleTerms printed nothing for it).
**Removal attempted 2026-09-24 (Tony: remove Limit from the grammar) -- NOT LANDED: it breaks `print s2L[1];` on
the NEW road.** Census clean (no live `name[n m]` term anywhere). The removal (grammar, GroupMain bootstrap,
aCTionTraiT/aCTionTraiTdata, setLimits + its groups.ext line) builds at canary 352.
- **What breaks:** the new-road drive `print s2L[1];` prints NOTHING (HEAD prints `aa`; deferNatT's floor and
  dfPrint value rows go red): after `stuff` succeeds the mark sits at `];`, so PrinT's SemI fails. Bisected to the
  two `Limit?` terms in GroupMain's bootstrap TraiT/TraiTdata alone.
- ⚠ **CORRECTED: THE OLD ROAD IS FINE.** An earlier entry here said the old road CRASHES (139). That reading was
  taken on a build carrying MY OWN bisect lines -- a direct `modify(grok/rightBrace,"-")` meant to restore Limit's
  side effects. It marked the shared rightBrace noLabel, emptied SetBrackets' label, and crashed startup in
  aCTionSetBrackets on `hexSet=[0-9a-fA-F];` (incant/setup:200). With the clean removal the old road prints `aa`.
  It also settles the alias question: Limit's `strap +% grok/rightBrace` must have COPIED -- a real alias would
  have crashed HEAD at startup the same way.
- **The bounded pass (Tony, 2026-09-24), none of which names the mechanism:** (1) backtrace -- no crash remains to
  trace; (2) positional reads in aCTionTraiT/aCTionTraiTdata -- one, `trait = input[1]`, which the removal does not
  move; the rest read by name; (3) the fixture's defined fields -- `s2L` (in Utilities, attributes aa bb cc)
  dumps IDENTICAL in both builds but for its address; a dump of every Grokking rule's terms differs only in
  Limit, TraiT and TraiTdata.
- Moved fleet rows, named: census.target, traitFlagsT TF-1..4 (TF-5 moved), paReachT 124 -> 121 faces,
  groups.ext names 334 -> 333, shadowCensus 86 -> 85, genParse odometer, deferNatT floor + dfPrint value.
- **Re-run 2026-09-24 on top of 0e52f8b** (old-road rules inside a new-road activation now attach into it): the
  patch applies cleanly and builds; the new road's `print s2L[1];` STILL prints nothing, the old road still `aa`.
  So that fix is not the missing piece.
- **Limit stays in place; the tree is at HEAD.** The clean change is docs/patches/limitRemoval-2026-09-24.patch
  (+ -groupsext-). The min=/max= amendment waits with it.
**Done when.** A standalone Limit on `[1 2]` wins and consumes 5, or Tony rules Limit is only meant
to parse inside TraiT and pins that instead. **Owner.** Tony (Limit is in every define term).
```
ATTEMPT LOG
  (none)
```

### F-112 — three JSON rules have two `GrouP` faces: JSONfield, JSONarray, JSONblock

**What.** dupCensus (352527c), run to completion (987 nodes, 195 rules), names three offenders, each
"two terms are both GrouP": `JSONfield isRule JSONtoken ":"- JSONvalue ","?-` (incant/utilities:104),
`JSONarray isRule "["- JSONlist? "]"-` (:111), `JSONblock isRule fail "{"- JSONfield* "}"-` (:116).
**Why.** The 09-22 bare-literal spelling fault: a bare `"x"-` in an isRule rule takes `GrouP` as its tag,
so two literals are two GrouP faces, and generateParse refuses the rule (F-110 shape B).
**Done when.** They are respelled with labelled literals. **Owner.** Tony -- they WAIT on the ruled
bare-literal respell campaign and on JSON leaving the parking lot. None is in DO's reach.
```
ATTEMPT LOG
  (none)
```

### F-109 — ✅ CLOSED 2026-09-23 (`79b7f30`) — trigDO's arm-1/arm-2 rows pin a `LABELPROBE` line that nothing prints any more

**What.** `genLadder/pop.sh` pins `LABELPROBE DO minted=DO mintedLen=2 ...` (arm 1) and
`... mintedLen=1 ...` (arm 2). `measureLabelProbe` has **no caller** in any `.rtn`/`.twk`/`.mm`;
`git log -S` puts the last caller's removal at `5f24cf3`/`2fc1cfe`. So those two rows **cannot go
green whatever the road does**; their "Actual:" line prints empty.
**Where.** `genLadder/pop.sh` trigDO block (`LABELPROBE` greps); `measure.twk:486`.
**Evidence.** 2026-09-23, `grep -rn 'measureLabelProbe(' --include=*.rtn --include=*.twk --include=*.mm`
→ the extern alone. trigDO run on `3da00e0`: 0 `LABELPROBE` lines.
**Done when.** The rows are re-pinned to a live instrument (with a sentence, H6), or the probe is
called again from `parseRule`. **Owner.** Tony (a re-pin is a ruling).
```
ATTEMPT LOG
  1. 79b7f30 (Clay's merge dispatch, Tony's ruling): both rows RETIRED BY MAPPING in pop.sh --
     arm 1 -> doWhileNameT DW-6 + DW-8; arm 2 -> trigDO's kept attach-count row (RED today:
     StatemenT has no compiled body in trigDO, so arm 2's home is not a green one)
  POP: trunk 447 green unmoved, FAIL lines 58 -> 56 (the two retired rows)
```

### F-108 — ✅ CLOSED 2026-09-23 (workaround RETIRED; the cause fixed by the parseContainer re-resolve) — on the NEW road `Operators` matches but attaches nothing: `dwN < 2` arrives as `xl1 [dwN, 2]`, and DW-4 loops forever

**What.** On `try-fire-root` rebased onto `3da00e0`, `doWhileNameT` DW-4 still never returns.
The `deferredAbove` gate is NOT misjudging: the DO fires from `exitFromParse` → `fireLabelMethod`
(nothing defers above a top-level drive), runs its body, and loops because its condition is truthy.
DO's label reads `StatemenT=gPrinT`, `ExpressioN=xl1` holding `dwN` and `Token=2` — **the `<` is
gone**, so `interpretXP` juxtaposes the two terms, `xl1` has no method, and `loopCondition` takes
`truthOf` = 1.
**Where (candidate, pointed at, NOT probed).** `parseContainer`'s `!ruleStuff` arm
(`Generate.rtn`, `noStuffLawfulSkip`): `Token`'s body ends `|| Operators()`, `Operators` is a
registry with no rStuff, and that arm matches, advances the mark and returns `trueResult` with
*"no label to fill"*. That is the UnaryOPS drop (fixed `3da00e0`) one arm over.
**Evidence.** lldb, process interrupted mid-hang: `aCTionDO` at `GroupRules.mm:353`, `cond` tag
`xl1`, `gMethod` 0, `truthOf` 1; `dumpContents(input)` as above. Output counts `3 4 5 … 57…`
(DW-1 leaves `dwN=2`).
**Done when.** DW-4 terminates on the rebased branch and DW-4's `dwN AFTER` reads 3 (one pass from 2).
**Owner.** Tony/Clay — the arm is a ruled lawful skip (Tony, 2026-09-20), so giving it a label is a ruling.
**RULED 2026-09-23 (Tony):** the 09-20 skip stands in both halves (no refusal, no rStuff on the
registry); on success the arm mints a free-standing label and attaches it into `currentMETHOD.rStuff`.
```
ATTEMPT LOG
  1. step 0, read-only (try-fire-root-rebased binary)  ->  old road: Operators label minted,
     attachLabel ... pRule=Token, interpretXP gets ExpressioN len 3 [dwN, <, Token=2];
     new road: no label, no fireLabelMethod, interpretXP gets len 2 [dwN, Token=2]
  2. 5136e05: registry arm mints a label (tag Operators, group = matched entry) on a TRANSIENT
     RuleStuff, attachLabel promote=1 into currentMETHOD.rStuff  ->  new road prints
     attachLabel lab=Operators promote=1 isTarget=1 pLabel=0 pRule=Token (== old road);
     interpretXP len 3 [dwN, <, Token=2] verbatim on both roads; main fleet 447 unmoved
  3. 5136e05 cherry-picked onto try-fire-root-rebased  ->  DW-4 TERMINATES, exit 0, dwN AFTER = 3
     (from the oracle's 2); like-for-like scratch drive from dwN=0 reads 2 on BOTH roads
  POP: on main, none moved (DW-4's hang is branch-only). On the branch, doWhileNameT runs to its
     sentinel; its oracle (want 1) and DW-6 (want 2) pins are keyed to main's ONE-PASS old road and
     read 2 / 3 there -- re-pin owed at the try-fire-root merge, with that sentence (H6).
  Closes on main by 5136e05; the DW-4 half certifies only on try-fire-root-rebased (not merged).
  4. 3ac7aed (F-110, Tony's ruling): parseContainer re-resolves a registry reached by name
     to the calling rule's face; Operators at `<` reaches Token's face, rStuff non-null, and
     the ORDINARY bin arm attaches the label -- noStuffLawfulSkip is no longer reached for it
  5. THIS COMMIT: 5136e05's minting arm REMOVED from noStuffLawfulSkip -- the free-standing
     label was a workaround and it is RETIRED. The skip itself stays (no rStuff on the
     registry, as ruled 09-20).  ->  interpretXP [dwN, <, Token=2] on both roads, DW-4 2,
     fleet 459 unmoved. One-variable control (step-2 try, 2026-09-23): arm bypassed WITHOUT
     the re-resolve drops the `<` again and DW-4 loops -- the re-resolve is what replaces it.
  POP: doWhileNameT DW-6 (dwN == 2) and the dwN < 2 interpretXP read.
```

### F-110 — the emitted `Operators()` reaches the REGISTRY, not the term in `Token`'s list (F-89's seam; F-108 does NOT close it)

**What.** `Token`'s generated body calls `Operators()` by bare name, and that resolves to the
registry (`isRule 0`, binType isREGISTRY, no rStuff) rather than to the `Operators` TERM in `Token`'s
member list, which carries its own rStuff (min/max/isTarget, and any modifier). F-108's
free-standing label is the narrow fix: it gives the match a label on a transient stuff, so a
modifier or limit on that term still never reaches the generated body.
**Where.** Emission of term calls in `IncantForms/WorkingOn/parser` / `generateParse`; the landing
site is `parseContainer`'s `noStuffLawfulSkip` arm (`Generate.rtn`). See F-89 (the 09-20 link).
**Done when.** A generated body's container call reaches the term (rStuff present, `ruleStuff`
non-null in `parseContainer`), and the free-standing arm is either unreachable from emitted bodies
or retired. **Owner.** Tony/Clay (design).
```
ATTEMPT LOG
  1. step 0, read-only, 2026-09-23 (tester carries the specimen)  ->  NARROWER THAN FILED.
     A single reference term's ? and + survive the new road: parseRule and parseLoop
     re-resolve the called name to the parent's own face (field = currentMETHOD.get(tag),
     Generate.rtn). wOpt/wMan agree across roads; wRepEnd = s wR+ consumes 5 and
     wOneEnd = s wR consumes 3 on BOTH roads (consumed read off the mark trace).
     WHAT REPRODUCES: the same rule referenced TWICE in one rule. get(tag) finds the FIRST
     face, so the second call borrows its modifier: wDup = wR+ s wR on "w w s w w" OLD 7
     NEW 9; wDup2 = wR s wR+ on "w s w w" OLD 7 NEW 5. Grokking population of that shape: 0.
     Not re-resolved at all: parseContainer (bins and registries), which is where the
     Operators() case lives.
     Confound recorded, NOT F-110: on the new road a rule succeeds once its FIRST term
     matches (lOne = w s-literal on "w y" reads true) -- F-95's exit half, still open.
```

### F-111 — `tell` into a GENERATED root is refused: driveStep hands parseRule the registry's own definition

**What.** `tell("refOpt x")` after `parser(refOpt)` prints `REFUSED refOpt -- checkInput: no enclosing
activation to take the label` and the enclosing action is aborted, so no verdict comes back. A direct
call `refOpt("x")` from an action is not refused.
**Where.** `aCTionTell` (`GroupActions.rtn`) finds the target with `locate()`, which returns the
registry member -- its parent is `Utilities`, which lawfully has no rStuff -- and `checkInput`'s
enclosingActivation arm (`RuleStuff.twk`) refuses it. A direct call reaches `parseRule` with a node
whose parent is `Token`. Measured with lldb, 2026-09-23.
**Done when.** `tell` into a generated root returns a verdict. convDriveT's lamp is OLD road only,
which is why its rows did not see this. **Owner.** Tony/Clay -- whether the verb should drive a face,
or the arm should lawfully skip a top-level root, is a ruling.
```
ATTEMPT LOG
  (none)
```

### F-107 — `measureLabelMint` reads `parentLabel`, which the attach ignores (nit — but it misled the 09-22 table)

**What.** `LABELMINT ... into=` prints `parentLabel`. On the new road the attach runs through
`parentStuff` (`attachLabel(ruleStuff,parentStuff,1)` in `exitFromParse`), so `into=` reports a slot
nothing reads — and reports it with a **tag** that can be stale (see F-105). The 09-22 evening
table read `(none)` rows off it and concluded the attach was wrong; the attach column agreed with
the old road on every row but UnaryOPS.
**Where.** `measure.twk:470` (`measureLabelMint`); call site `Generate.rtn` in `parseRule`.
**Done when.** It prints `parentStuff.ruleName` and `parentStuff.label` (the attach channel), or its
header says in one line that it reads `parentLabel` and the attach does not. **Owner.** Clod.
```
ATTEMPT LOG
  (none)
```

### F-106 — `parseContainer` keeps shortening after a hit (wrong-if-live, needs a specimen)

**What.** The match loop `while advance = length() { if grup = get(string()) {… advance mark …} shorten(1); }`
has no `break` after a hit, so a shorter prefix that is also an entry matches again and advances the
mark a second time. A bin holding both `--` and `-` would move the mark 3 on `--x`.
**Where.** `Generate.rtn` `parseContainer`, both arms (the `!ruleStuff` registry arm has the same shape).
**Evidence.** Read only, 2026-09-23. `UnaryOPS` holds `--`, `-`, `++` (no bare `+`), so `++pN` is
unaffected — which is why the drive that found F-105/F-108 cannot see it.
**Done when.** A specimen drive of `--x` on the new road shows the mark after `--`, not after `--x`'s
`x` — or shows it already does, and this row closes as not-a-defect. **Owner.** Clod.
```
ATTEMPT LOG
  (none)
```

### F-105 — `parentRepair` syncs `parentLabel` only when `parentStuff` CHANGED (latent: harmless while unread)

**What.** `if currentMETHOD && currentMETHOD.rStuff != parentStuff { parentStuff = …; parentLabel = parentStuff.label; }`
— when the constructor already set the same `parentStuff`, `parentLabel` keeps whatever label that
stuff held at construction, i.e. a label from an EARLIER parse.
**Where.** `Generate.rtn:252` (`parseRule`), and the copy in `parseContainer` (`binParentRepair`, `3da00e0`).
**Evidence.** 2026-09-23, `print ++pN;` new road: ANYorNum's `LABELMINT into=Token intoLen=3`
(`0x…bf40`, a pre-existing node) while lldb at the same entry reads TokenXP's live slot as
`0x…b7c0` tagged `TokenXP`. Harmless today: on the new road nothing reads `parentLabel` except
`measureLabelMint` (F-107); `exitFromParse` re-syncs it unconditionally.
**Done when.** The sync runs whenever `parentStuff` is set, or `parentLabel` is retired from the
new road. **Owner.** Clod, when something starts reading it.
```
ATTEMPT LOG
  (none)
```

### F-104 — a LABELLED term chain that fails part-way exits 139 at `GroupItem::parse` with `pStuff=0`

**What.** A rule spelled with labelled terms and a MANDATORY second term crashes when the drive
satisfies the first term and not the second. It does not report a failed parse; the process dies.

**Where.** `GroupItem::parse`, `GroupItem.mm:1704`, with `pStuff=0x0000000000000000`. Single
`lldb` frame; the unwinder gives nothing above it.

**Evidence.** Measured 2026-09-22 on a bare build, canary 337, as the H7 negative control for
`modSeamT`'s `?` rows — which is why it was found at all:

```
ctlT isRule one-="a" two-="b" ;      <- the SAME root as modSeamT's optT, ? removed
ctlT("a")   ->  CAPFIRE fireLabelMethod one     (the first term matches)
                NO CAPFIRE for ctlT             (the rule correctly refuses to win)
                exit 139
ctlT("ab")  ->  never reached
optT("")    ->  does NOT crash: `one` fails at position 0, the run exits 0
```

⚠ **THE DISCRIMINATOR IS "MATCHED PART-WAY, THEN FAILED", NOT "FAILED".** `optT("")` fails at the
FIRST term and exits cleanly; `ctlT("a")` matches the first and fails the second and dies. So it is
not simply the refusal path.

⚠ **IT IS A DIFFERENT SITE FROM F-103's**, which is `getText()` on a null `this` at
`GroupItem.mm:1322`. Two distinct crashes; do not merge the rows.

⚠ **AND IT IS WHY THE `?` ROWS CARRY NO IN-FLEET NEGATIVE CONTROL.** The H7 control for
`modSeamT` MS-1/MS-3 is exactly this spelling, and installing it would let one fixture take the
rest of the suite down with it (rule H5). The control is RECORDED in `incant/pop/modSeamT`'s dead
region and run by hand; that is the most it can be until this row closes.

**Done-when.** A labelled chain that fails a mandatory term after matching an earlier one returns
a refusal instead of crashing, and `modSeamT`'s dead-region control can be promoted to a row.

**Owner.** Unassigned.

**ATTEMPT LOG.**
- **2026-09-22, Clod, SEQ 193.** Found while building Part A's negative control; reproduced, site
  taken with `lldb`, and separated from F-103 by site. No attempt made — capture, not chase.

---

### F-103 — ✅ FIXED 2026-09-29 (0f24004) — a LABELLED repetition (`repT isRule "a"+ ;`) exits 139 on both roads

**What.** `repT("aaa")` dies. `"a"+-` — the same repetition marked `noLabel` — does not.

**Where.** `GroupItem::getText()` on a null `this`, `GroupItem.mm:1322`, reached through
`ACTFIRE fireLabelMethod GrouP`.

**Evidence.** Measured 2026-09-22 on a bare build, canary 337, and **measured PRE-EXISTING at
`b5e1557`** — the seal immediately before the `attachLabel` conversion — where it exits 139 too,
with `optT`'s four cells reading identically. The control was run because SEQ 191's identity guard
sits immediately above `attachLabel`'s labelled-repetition branch, which is this exact shape.

⚠ **IT IS NOT THE MODIFIER SEAM AND MUST NOT BE RE-ATTRIBUTED TO IT.** The seam is closed and was
a spelling fault (SEQ 193 ruling); this crash is older than the conversion and independent of it.
It has its own row for that reason.

⚠ **IT IS ALSO WHY `modSeamT` CANNOT ASSERT A GENERATED BODY.** `generateParse` prints to cout,
which is block buffered and flushed at exit; MS-5 crashes before that flush, so **no** body reaches
that fixture's capture — `optT`'s included, though `optT` is generated long before the crash. The
bodies are read in `IncantForms/WorkingOn/tester`, which stops cleanly.

**Done-when.** `repT("aaa")` returns instead of crashing; `modSeamT` MS-5 is re-pinned with a
sentence (H6) and MS-6/MS-7 and its sentinel stop being unreachable.

**Owner.** Unassigned.

**ATTEMPT LOG.**
- **2026-09-22, Clod, SEQ 193.** Split out of the modifier-seam work at Tony's instruction so the
  crash is not re-attributed to the seam. Site re-confirmed with `lldb` on the bare build. No
  attempt made.
- **2026-09-29, Tony (offline), 0f24004 -- QuotE respelled as two fixed-close members → FIXED.**
  The crash frame was `aCTionQuotE` (frame #1, getText(null) on a missing `tik`), fired on repT's
  `"a"` term labelled GrouP (DEFERABOVE `action=1`). After the respell GrouP reads `action=0` and
  `repT("aaa")` OLD wins, consumed 3. Certified by `modSeamT` MS-5 re-pinned (H6); MS-7 now reachable
  and pinned to the bare-literal spelling fault (new road refuses GrouP, consumed 0). H7: the
  pre-0f24004 binary turns the four new rows red.

---

### F-102 — a parse-time `DatA` label under `ShortcuT` has `hasTraits`/`hasMembers` set with NO `groupList`

**What.** A node tagged `DatA`, parented to `ShortcuT`, carries the term flags of a rule that has
terms while having **no list at all**. The flag and the list disagree on one node, so a test written
on `groupList` and a test written on `hasTraits || hasMembers` give **opposite answers about the
same field**.

**Where.** Found through `REFUSED parseRule: DatA has a parse method but no compiled body`. It is
**not** the registry rule `DatA` and **not** a holder's group slot:

```
the refused field   field 0x…2764c0  body 0x…c84780   isLabel=1  listLengtH=0  datA=3 (isSET)
                    rStuff 0x…211000, ruleName = SetBrackets, parent = ShortcuT, definingRule = itself
registry rule DatA  field 0x…20ec40  body 0x…20fcd0   listLengtH=7   rStuff 0x…20d630
```

Different field, different body, different rStuff. ⚠ **It is a parse-time LABEL wearing the rule's
tag, and its rStuff names a DIFFERENT rule — `SetBrackets`.** Ruling D2 makes a label's `rStuff`
part of its birth, so a label whose `rStuff` names someone else is the thing to explain.

**Evidence.** Measured from the other side too: with the CONVERSION predicate reading
`hasTraits || hasMembers`, three fields whose group is `DatA` convert with **`groupLen = -1`** — the
group has no `groupList` whatsoever while its body carries the flags set. Those three are
`ANYstring`, `ShortcuT` and `FormaT.flags`.

⚠ **THIS IS WHY THE CONVERSION PREDICATE WAS NOT CHANGED.** SEQ 189 narrowed the try to the two
FIELD-side tests and left `embedAttribute` asking the group's real `groupList`, exactly as bought.
The flag/list disagreement is the reason that split matters, and it is unexplained.

**Done-when.** Either the node carries a list consistent with its flags, or the flags are not set on
a listless node, or a ruling says which of the two a reader should believe.

**Owner.** Unassigned — banked under SEQ 189 at Clay's instruction. Not chased.

**ATTEMPT LOG.**
- **2026-09-21, found while attributing the SEQ 188 fleet move.** No attempt made.

---

### F-101 — `aCTionQuotE` dereferences a null on the NEW road: exit 139 at `GroupRules.mm:1005`

**What.** A quoted literal driven through a generated parse crashes in `aCTionQuotE`. **Pre-existing
at HEAD** — not caused by any conversion work — and **exposed** by F-98's fix, which let the parse
get far enough to reach it.

**Where.** `GroupRules.mm:1005`, `if ( *tik->groupBody->gText != '"' )`. Two lines above,
`quoteBody = input->getLabelGroup("quoteBody")` and `body = quoteBody->getText()`; `input->clear()`
and `quoteBody->clear()` run before the read. ⚠ Bear-trap #36 — the producers are the two
`getLabelGroup` calls at `:1000-1001`, and which of them is empty is **not measured**.

**Evidence, with its control.** Binary bare, canary 337.

```
QC-1 ORACLE RETURNED               old road, prints `alpha`
QC-2 parser generates for StatemenT
QC-3 target -- the same drive, NEW road     <- dies here, nothing after it   EXIT 139

frame #0  aCTionQuotE      GroupRules.mm:1005      #1 fireLabelMethod  GroupItem.mm:953
frame #2  exitFromParse    GroupRules.mm:2784      #3 parseRule        GroupRules.mm:10139
frame #4  runRule :12059   #5 runOP :11998   #6 runShortCircuit :12184   #7 aCTionBrancH :148
```

⚠ **THE CONTROL IS WHAT MAKES THIS A ROW AND NOT A REGRESSION REPORT.** The SEQ 187 try was
reverted and the tree rebuilt, and `quoteCtl` **still exits 139 with the same frames**.

**Done-when.** `quoteCtl` reaches `QC-3 TARGET RETURNED` and prints `bravo`, `parserTest` still at
four roots.

**Owner.** Unassigned — banked under SEQ 188, re-banked on trunk's line under SEQ 189 because the
original sits on the unmerged `holder-attribute` at `caf4e8f`. Not chased.

**ATTEMPT LOG.**
- **2026-09-21, found while certifying the SEQ 187 try; controlled at HEAD the same hour.** None.

---

### F-100 — `parseLoop` repeats to the limit on a refusal that consumed nothing

**What.** A leaf whose parse cannot run is refused by name once per iteration, and `parseLoop`
keeps going to `max`. A refusal consumes no input, so the repeat is pure noise: **100 identical
lines** for a `max=100` term, 200 across two drives.

```
REFUSED parseRule: ShortcuT has a parse method but no compiled body
    at ++result; while result < 2;              ... x100, one per iteration
```

**Where.** `Generate.rtn`, `parseLoop` — `while kount < max / if !runLeafParse(field) break;`.
`runLeafParse` (added SEQ 186) returns `refuse(...)`, which is falsy, so the loop **does** break
on the first one. The 100 lines are therefore **not** one loop spinning: they are 100 separate
entries to `parseLoop` from the enclosing repetition. **Which loop repeats is NOT measured** and
this row does not claim it.

**Evidence.** Branch `holder-attribute` at `b3c06d9`, binary bare, canary 337.
`~/bin/incant incant/pop/doWhileNameT` → exit 0, sentinel reached, `DW-5 target drive carries
100 refusal(s)`. Row `doWhileNameT DW-8` reads the count.

⚠ **THE COUNT IS THE USEFUL PART AND SHOULD NOT BE SUPPRESSED BY SILENCING THE REFUSAL.** The
refusal is F-98's named-refusal half and is what replaced a jump to address 0. A fix that quietens
it must keep the naming; deduplicating the *print* is not the same as fixing the *repeat*.

**Done-when.** One refusal per drive, or a stated reason why a consumed-nothing refusal should be
retried at all.

**Owner.** Unassigned — banked under SEQ 187 at Clay's instruction.

**ATTEMPT LOG.**
- **2026-09-21, found while certifying SEQ 186.** No attempt made.
- **2026-09-22, Clod, SEQ 195 — MEASURED TWO-SIDED AS INDEPENDENT OF F-95's FIX, AND
  CURRENTLY UNREACHABLE.** Asked because SEQ 195 changed `parseLoop`'s return and the two
  rows live in one function. Probe: `incant/pop/doWhileNameT` copied and patched to SKIP
  DW-4, which crashes before DW-5 can be reached (bear-trap #43 — copy then patch, never
  retype). Both arms built bare, canary 337, one build each:

  | arm | DW-5 window | total refusals | exit |
  |---|---|---|---|
  | **without** the count read | 0 | **0** | 139 |
  | **with** the count read | 0 | **0** | 139 |

  ⚠ **IDENTICAL, SO THE CHANGE IS NOT THE VARIABLE — AND THE SYMPTOM IS GONE FOR SOME
  OTHER REASON.** The 100 refusals this row was opened on, measured at `b3c06d9`, do not
  reproduce on either arm: the drive now **crashes before emitting a single refusal**.
  **Nothing here says the over-repeat is fixed** — it says the instrument that measured it
  no longer reaches it. ⚠ **DO NOT READ THE ZERO AS A CURE.** The row needs a drive that
  survives to DW-5 before it can be graded at all, and finding one is its own work.
- **2026-09-22, Clod, SEQ 196 — THE DRIVE SURVIVES TO DW-5 FOR THE FIRST TIME, AND THE
  COUNT IS ZERO.** The min-0 return (F-95 attempt 6) stopped `doWhileNameT` crashing, so
  `DW-5` now runs in the unmodified fixture: exit 0, sentinel printed, **`DW-8`'s window
  closes**, and the row reads **0 refusals** where this entry was opened on 100.
  ⚠ **THIS IS NOT YET A CLOSE, AND THE DISTINCTION IS THE WHOLE POINT.** Zero refusals can
  mean the over-repeat was fixed, OR that the refusing seat is simply no longer reached on
  this path because a satisfied-by-min term now returns before it. **Those are different
  facts and nothing measured here separates them.** What changed is that the row is
  **gradeable** for the first time since it was opened. Grading it is its own work.

---

### F-99 — `jsonTest` and `oneTest` baselines carry lines that are PRE-EXISTING ON TRUNK

**What.** Two fleet baselines have been red since before the holder-attribute work and were
repeatedly mis-attributed to it. `jsonTest` carries two extra lines; `oneTest` carries three.
**Neither is caused by the conversion.**

```
jsonTest   0a1,2
           > nextGroup: ERROR JSONlist does not contain a list
           > nextGroup: ERROR JSONlist does not contain a list
oneTest    47a48,50
           > AUDIT TERM     list [5] builtinActoR -- rule TERM, not isRule, has rStuff
           > AUDIT TERM     JSONarray [6] builtinActoR -- rule TERM, not isRule, has rStuff
           > AUDIT TERM     JSONfield [7] builtinActoR -- rule TERM, not isRule, has rStuff
```

**Where.** The `jsonTest` emitter is `aCTionFOR` — `for grup in JSONlist;` at
`incant/utilities:104`, guarded only by `if JSONlist;`, an existence test where project memory
wants `if JSONlist.listLengtH;`. `pop.sh`'s own prose at the baseline rows already recorded both
populations before this branch existed.

**Evidence, and it is the control that settles it.** Sources checked out at `9475ae0` — the
branch's setup commit, trunk plus carried rows, **with no conversion code in the tree at all** —
built bare, canary 335: `oneTest` and `jsonTest` produce the **identical** diffs, 4 and 3 lines.
Confirmed twice over: the branch-baseline `pop.sh` capture taken before any conversion was
written already shows both rows FAIL with these exact lines.

⚠ **Four sequences of attribution were spent on this and every one was wrong** — first named as
movers of the holder-attribute change, then attributed to `compile()`'s `this` being converted,
then bisected to GroupMain's two born-converted sites. Each step's controls said "still differs",
which was read as "not the cause" when it meant "the diff was never yours". **The control that
ends it — rebuild at the pre-change commit — was available from the first hour and was not run.**

**Done-when.** Either the `JSONlist` guard becomes a length test and the two lines stop, or the
lines are pinned into `jsonTest.base` with a sentence. `jsonTest baseline` is PARKED as of
2026-09-21 by Tony's ruling — out of the line of fire until fonts — and parking is not skipping:
`parkdiff` still runs it and goes loud if it starts passing.

**Owner.** Tony — parked until fonts.

**ATTEMPT LOG.**
- **2026-09-21, mis-attributed three times, then controlled.** No fix attempted; the row records
  the attribution failure so the next reader does not repeat it.

---

### F-98 — `parseLoop` calls a null `parseMethod` unguarded, where `runRule` refuses the same class by name

**What.** `parseLoop` fires `ruleStuff->parseMethod(field)` with no null check. `runRule` guards the
sibling case and **refuses out loud**. One of the two dispatch doors has the guard and the other
does not, so the same missing-method condition is a named refusal down one road and a jump to
address 0 down the other.

```
Generate.rtn:185      if !parseMethod(field) break;            <- no guard
GroupActions.rtn:1148 if !rule.gMethod  result = refuse(rule,"runRule: hasNewParse is set
                                        but no method is installed to fire");
```

⚠ **The two doors do not even read the same slot, which is why `runRule`'s guard cannot cover
this.** `gMethod` and `hasNewParse` live on the **GroupBody**, which faces SHARE. `parseMethod`
lives on **`rStuff`**, which is **per field** (Ruling D). So a face can carry `gMethod =
parseLoop` inherited from the shared body while its own `rStuff->parseMethod` is null — a
combination `runRule`'s `!rule.gMethod` test reads as healthy.

**Where.** `Generate.rtn:185`, in `parseLoop`. The producing gate is `Generate.rtn:365`,
`if hasNewParse { ... return null; }` in `setParseWalk` — it returns **before** the tail that would
set this face's `parseMethod`, and `parseWalked` (`GroupBody.twk:95`) is on the body too, so the
same thing happens within a single walk.

**Evidence.** Branch `group-descent` at `4191dc2`, binary bare, canary 335, SEQ 177 recon.
`~/bin/incant incant/pop/doWhileNameT` → exit 139.

```
frame #0  0x0000000000000000
frame #1  parseLoop(field=PrintXP)  GroupRules.mm:10008   ruleStuff->parseMethod(field)
frame #2  runRule :12021   frame #3 runOP :11960   frame #4 aCTionBrancH :148
frame #5  aCTionBlocK :60  frame #6 parseRule :10107
```

Four `PrintXP` faces reach `setParseWalk`, all sharing **body #147**, each with its own `rStuff`.
Read off an instrumented `setParseWalk` (`addrOf` plus a gate marker, reverted after):

| face | gate reached | own `rStuff->parseMethod` |
|---|---|---|
| field #146 | **tail — INSTALLED** | `parseRule` |
| field #255 | `hasNewParse` gate | **0** |
| field #265 | `hasNewParse` gate | **0** |
| field #275 | `hasNewParse` gate | **0** |

All four read `gMethod = parseLoop` and `hasNewParse = 1` off the shared body.

**Done-when.** `parseLoop` cannot reach address 0 — either it refuses by name the way `runRule`
does, or the condition is made unconstructable. ⚠ **A guard alone changes a crash into a silent
wrong answer**, which is what `GroupActions.rtn`'s own `noSilentFallthrough` comment forbids one
line above the sibling refusal, so a bare `if parseMethod` is not the fix.

**Owner.** Unassigned — banked under SEQ 177 item 6. **Not chased and not fixed;** the recon was
read-only and the tree is byte-identical to `4191dc2`.

**ATTEMPT LOG.**
- **2026-09-21, found and measured.** No attempt made.

---

### F-97 — a generated ALTERNATION reads true above a failing arm: `WardeD` succeeds while `PrinT` and `DO` fail

**What.** In one `PARSERESULT` sequence from a single drive, `stuff` returns null, `PrinT` reads
`truthOf=0`, and then `WardeD` and `StatemenT` — both of which reached that failure through
`PrinT` — read `truthOf=1`. `DO`, the outermost, reads `0`. So the two rules in the middle of the
chain report success over a failure, and the chain still ends in failure. **Banked, not chased.**

**Where.** The reading seat is `measureParseResult` (`measure.mm:556`), printed under `traceParse`.
`WardeD` is an ALTERNATION, so its emitted body is `DEBUG() || DEF() || DO() || IF() || … ||
PrinT() || …` — the `||` arm of `generateParse` (`IncantForms/WorkingOn/parser`). The candidate
mechanism is F-95's family — a generated rule succeeding on a term that matched — but F-95 is
about the FIRST term of a sequence and this is an alternation, so **it is not the same row and
nothing here claims it is.**

**Evidence.** `incant/pop/doWhileNameT`, `traceParse('on')` armed across the DW-4 drive only,
2026-09-21, branch `group-descent`, binary bare, canary 335. Verbatim, in order:

```
PARSERESULT rule=stuff     result=0x0   tag=(null)  truthOf=-1
PARSERESULT rule=PrinT     result=...   tag=false   truthOf=0
PARSERESULT rule=WardeD    result=...   tag=true    truthOf=1
PARSERESULT rule=StatemenT result=...   tag=true    truthOf=1
PARSERESULT rule=DO        result=...   tag=false   truthOf=0
```

⚠ **NOT MEASURED, and the row must not be read as claiming it:** which arm of `WardeD` produced
the `true`, and whether `StatemenT`'s `true` is its own reading or `WardeD`'s carried up. Both need
a per-arm read, not an exit status.

**Done-when.** Either a measurement names the arm that returns true and the behaviour is ruled
correct, or `WardeD` reads `truthOf=0` when every arm it tried failed. Wants a fleet row either way.

**Owner.** Unassigned — banked under SEQ 176 step A at Clay's instruction, from a SEQ 175 reading.

**ATTEMPT LOG.**
- **2026-09-21, found.** Surfaced while answering "is TokenXP entered" and recorded without
  investigation, per capture-do-not-chase. No attempt made.

---

### F-96 — the label channel: a term's label never attaches, so `aCTionTokenXP` reads a null `ANYorNum`

**What.** On the new parse road a sub-term's label is never attached to its parent's label, so a
seat that reads a term out of its own label gets null. `aCTionTokenXP` is where it lands first.

**Where.** The **crash** is `GroupRules.mm:1265` — `if (isGROUP(ANYtoken->groupBody->flags.data))`.
⚠ Bear-trap #36: that is the line that **died**. The **producer** is `GroupRules.mm:1249` /
`ruleActions.rtn:987` — `GroupItem ANYtoken = xpress["ANYorNum"];`. `xpress` is **not** null; its
`ANYorNum` member is absent.
The **channel** is `exitFromParse` (`Generate.rtn:6`, `GroupRules.mm:2769`): it attaches with
`parentLabel->addAttribute(label)`, and `parentLabel` is synced from `parentStuff->label`, which
nothing binds. `checkInput` (`RuleStuff.twk:199`) deliberately sets `label = 0` for a members-rule.

**Evidence.** `parser(DO); DO("do print ++dwN; while dwN < 2;")` → exit 139. Old road: exit 0,
prints `1`. Ladder, one run each, same generated parse, drive string the only change: every drive
whose `while` expression routes through `TokenXP` dies; a `while` of pure literals does not.
⚠ `!1` — a **present** unary on a literal — dies too, so "an absent optional unary short-circuits
the chain" is not the whole cause.

**Done-when.** `incant/pop/doWhileNameT` reaches its sentinel at exit 0, with `parserTest` still
at four roots and the fleet's red column unmoved row for row.

**Owner.** Tony — the STOP clause fired; Clay's SEQ 171 step 2 says he walks `parseRule` in Xcode.

**ATTEMPT LOG.**
- **2026-09-20, attempt 1 — ported (a)+(b) from `checkinput-state` (minus the carrier fire).**
  `ruleStuff.label = myLabel` before the body, plus `checkInput` made road-blind. Built bare,
  canary 335, code-only diff exactly the two edits. → **H15 control failed: `parserTest` 4 roots →
  2, and `doWhileNameT`'s own literal-while control stopped returning.** The target did not move.
- **2026-09-20, attempt 2 — (a) alone**, `checkInput` reverted to HEAD. → **identical breakage**:
  `parserTest` 2 of 4, control still dead. **So (a) is the breaker and (b) is not.** Bought the
  attribution, which attempt 1 could not give.
- **2026-09-20, attempt 3 — the bind BRACKETED round the body**: `priorLabel = ruleStuff.label`
  before, `ruleStuff.label = priorLabel` after, so `exitFromParse` sees exactly what it saw
  before. This is also Clay's (c) recursion save, tightened from the call to the body. →
  **still breaks the control**, and the crash MOVES: `interpretXP` at `GroupRules.mm:3759`,
  `xpList->groupBody->groupList` null. So the bind really does reshape the tree; it is not inert.
- **Reverted whole.** Fleet back to 428 green / 62 red with the red column **identical row for
  row**. Three attempts, so the STOP clause fired and this goes to Tony.

- **2026-09-22, attempt 4 — TONY'S EDIT, AND IT TOOK. `exitFromParse` calls `attachLabel` instead
  of hand-rolling its own `addAttribute`** (`Generate.rtn:21`), with an identity guard added to
  `attachLabel` (`GroupItem.twk:263`). Bare build, canary **337** unmoved. → **the label channel
  fills.** Trace, `parser(PrinT)`: `attachLabel lab=PrintField promote=1 isTarget=1 pLabel=0
  pRule=PrintXP` — **PrintXP holds a label at exit**, which is the row Tony's dispatch asked for.
  Fleet **429 green / 63 red, red column identical row for row** against a capture banked before
  the first edit.
- ⚠ **`promote=0` WAS TRIED FIRST, per the 08-07 IT-ruling note, AND IT IS INERT HERE. The value
  it took is 1.** The promote arm reads `(promote || !pStuff.label) && stuff.isTarget`, so at
  `promote=0` it needs an EMPTY parent slot — and `checkInput`'s `enclosingActivation` arm
  (`RuleStuff.twk:208`) has **already filled that slot by hand, unretagged**, for any
  `hasNewParse` member. The disjunct is false in exactly the cell where the retag is owed.
  Measured, one variable, same fixture: at `promote=0` the trace reads `attachLabel lab=ANYtoken
  … pRule=TokenXP`, so **TokenXP's label carried a member named `ANYtoken`** and
  `xpress["ANYorNum"]` found nothing; at `promote=1` the same line reads `lab=ANYorNum`. **The
  missing half was never the attach — it was the RETAG**, `lab.tag = pStuff.ruleName`, which is
  the promote arm's second statement and the thing a hand-rolled `+%` cannot do.
- ⚠ **THE DONE-WHEN IS NOT MET AND THE ROW STAYS OPEN.** `doWhileNameT` still exits 139 at the
  **same code site** (`GroupRules.mm:1265`, confirmed by backtrace), but the parse now reaches
  **further into the input** — the mark moves from `[; while dwN < 2;]` to `[dwN < 2;]`, i.e. the
  body parses and the death is now inside the `while` EXPRESSION. **The mechanism there is
  different and it is F-95's, not this row's**: `PARSERESULT rule=TokenXP tag=false truthOf=0`
  followed by `fireLabelMethod TokenXP` — a rule whose chain FAILED firing its label method on an
  empty label. One site per stroke; handed on.

**⚠ THE READING THAT SURVIVES ALL THREE.** `checkInput`'s `label = 0` for a members-rule is not an
oversight to be overridden — every attempt that overrides it, in place or under a bracket, breaks
rules that already worked. Whatever gives the terms a parent to attach into has to be a channel
`exitFromParse` does not already read, or `exitFromParse` has to learn the difference.

### F-95 — ✅ CLOSED 2026-09-23 (the assign, on a term that returns one bit) — a generated rule succeeds whenever its FIRST term matches, and `truthOf` alone does not fix it

⚠ **BANKED BESIDE THIS ROW, 2026-09-22 (Tony, SEQ 192), NOT CHASED.** `checkInput`'s
`enclosingActivation` arm and `attachLabel`'s promote arm are **two writers of the parent's label
slot**, and SEQ 191's `alreadyIsParentLabel` guard is the tell — the guard exists only because the
two writers can reach the same node. It is a one-channel-one-meaning question and it belongs to
**whenever the exit is reworked**, which is this row's work. Recorded here so it is found then.

**Measured 2026-09-20 on a bare build, witness `incant/pop/chainTruthT`, born red.** `Search
search- followedBy GrouP+ SemI-` reports success for the input `"search"` — three required terms
unmatched — with the mark landing past the drive string entirely. Six rows, one variable each:

| drive | outcome |
|---|---|
| `"search list;"` | match — correct |
| `"search list"` | **match** — `SemI` required and absent |
| `"search ;"` | **match** — `GrouP+` required and absent |
| `"search"` | **match** — three required terms absent |
| `"nonsense"` · `"xearch list;"` | no match — the first term fails |

**The rule succeeds iff its first term matches.** `GrouP` and `SemI` are not merely failing — a
trace shows they are **never attempted**, which is also what `searchNewParseT`'s standing
*"SemI did NOT dispatch"* row has been reporting.

⚠ **THERE IS NO INTERPRETED CONTROL BY THIS ROUTE.** A bare `Search(...)` without `parser()` gives
`RunRulE: expected a method not list` — the name does not dispatch as a rule until a parse is
installed. Recorded rather than invented.

```
ATTEMPT LOG
  1. 2026-09-20, Clay SEQ 165: restore ruling (c') -- `sukcess = truthOf(result);` at
     Generate.rtn:229, nothing else touched. The presence test `if result sukcess =
     true;` was DELETED by that 09-09 ruling and came back in the September rework.
     Pre-registered before running, in chainTruthT's dead region.
        -> ROWS 2, 3, 4 WENT GREEN. The fix does its job.
        -> ⚠ ROW 1 WENT RED. "search list;" -- a CORRECT full match -- now FAILS.
        -> Row 7, the zero-label hazard probe, STAYED GREEN. That hazard did not bite.
        -> Fleet UNMOVED at 416/60, which says the fleet does not cover this at all.
        -> REVERTED WHOLE. Generate.rtn and GroupRules.mm clean against HEAD after.
  CAUSE, isolated by one control on CORRECT input both sides:
        one term   `return NumbeR();`             on "7"   -> FIRES
        two terms  `return NumbeR() && SemI();`   on "7;"  -> DOES NOT FIRE
     THE && CHAIN'S SUCCESS VALUE IS NOT truthOf-TRUE. A single term's label reads
     true; the chain's return does not. So truthOf is right at the READER and the
     chain is wrong at the SOURCE.
  2. 2026-09-20, Clay SEQ 169 (step 2 of 4), RE-RUN ON THE POST-GUARD BUILD. Step 1's
     parseContainer guard had landed, so the control had moved and the re-run was
     right. Expectation on the dispatch: "the six Search rows should now come out
     correct".
        -> NOT CORRECT. ROW 1 IS STILL RED, identically: "search list;", a correct
           full match, fails. Step 1 DID NOT TOUCH IT.
        -> The ARITY CONTROL REPRODUCES UNCHANGED on this build: one term FIRES, two
           terms DOES NOT, both on correct input. So the && chain's success value is
           still not truthOf-true and the guard was not the variable.
        -> ⚠ AND IT COSTS A SECOND SITE THAT STEP 1 HAD JUST FIXED.
           WHAT FAILED: `parser(DO)` -- the rule passed in is DO. PT-1 parser(Search)
                        completes; PT-2 prints its marker and the crash is inside it.
                        ANYorNum and list never run.
           WHERE:       ruleActions.rtn:1482, interpretXP, `xpList.listLength` on a
                        node with NO groupList. The rule at the three frames above it
                        is `ExpressioN` -- its own parse and its own action.
           ⚠ NOT the pre-guard crash. That was parseContainer/Operators; this is a
           different site, so step 2 does not merely re-open step 1's hole.
           THE FRAMES SAY IT IS A GENERATED BODY EXECUTING, which ties it to row 1
           rather than making it a separate downstream accident:
               aCTionBlocK -> aCTionBrancH -> runShortCircuit x5 -> runOP
                 -> runRule(field=0x0, rule=ExpressioN) -> parseRule(ExpressioN)
                 -> exitFromParse -> fireLabelMethod -> aCTionExpressioN -> interpretXP
           aCTionBlocK/aCTionBrancH is a `return ...;` inside a code body, and the five
           stacked runShortCircuit frames ARE the emitted `a() && b() && ...` chain. So
           under truthOf a term inside a generated chain reaches fireLabelMethod and
           FIRES ITS ACTION WITH AN EMPTY PAYLOAD.
           ⚠ BANKED, NOT CHASED: `runRule(field=0x0)` means ExpressioN is invoked BY
           BARE NAME WITH NO INPUT -- the reference-versus-registry shape linked to
           F-89 the same day. Second bare-name term dispatch at a crash site today. No
           claim that it is the same defect.
        -> SEVEN ROWS MOVED: CT2/CT3/CT4 red->green (the fix working), CT1
           green->red, parserTest runs/sentinel/roots green->red. Fleet 426/61 ->
           425/62.
        -> REVERTED WHOLE. Generate.rtn and GroupRules.mm clean against HEAD; fleet
           back to 426/61 with parserTest 3/3 green.
        -> ⚠ A CRASH AND A FAILING CORRECT PARSE ARE NOT "FAILING HONESTLY", which is
           what the dispatch expected the red movement to be. That is why it did not
           land, and it is the same call as attempt 1 with two more pieces of
           evidence: it survives step 1, and it opens a second crash site.
  NEXT: Clay's own label recommendation is the companion change and it is now load-
        bearing rather than contingent -- a term inside a chain should return
        trueResult and leave the label to the label channel. truthOf cannot land
        without it. ⚠ The trigger was the CHAIN, not the numeric-zero label, so the
        recommendation is right for a different reason than the one that predicted it.
  POP: incant/pop/chainTruthT, WIRED and born red -- CT2, CT3, CT4. CT1 is the
       anti-vacuity sibling and is what caught the trial; CT7 is the hazard probe.
  3. 2026-09-22, Clod, RE-RUN ON THE POST-LABEL-CHANNEL BUILD (F-96 attempt 4 landed,
     canary 337). Reached by walking into it: the DW-4 crash had moved forward into the
     while expression and the trace named this row's mechanism at the seat --
     `PARSERESULT rule=TokenXP tag=false truthOf=0` followed by `fireLabelMethod TokenXP`.
        -> REPRODUCES ROW FOR ROW. `sukcess = truthOf(result);` takes CT2/CT3/CT4 GREEN
           and CT1 RED, exactly as attempts 1 and 2. The label channel was not the
           variable and this row is untouched by it.
        -> SECOND SITE REPRODUCES: parserTest 4 roots -> 2, exit 139, and doWhileNameT's
           own literal-while control stops returning. Fleet 429 -> 426.
        -> REVERTED WHOLE. Red column identical row for row afterwards.
  ⚠ NEW, AND IT NARROWS THE SPELLING: THE TEST IS INERT, ONLY THE ASSIGN MOVES ANYTHING.
     `if truthOf(result) sukcess = true;` was built, bare, and driven on its own --
     fleet 429/63 IDENTICAL row for row, doWhileNameT unchanged at the same site. It
     buys NOTHING, because `sukcess` is already 1 by then: `parseRule` writes
     `sukcess = 0` and then calls `checkInput()`, which SETS it true (RuleStuff.twk:186
     onward), and a set-only result test can never CLEAR it. So the presence-vs-truthOf
     swap is not the defect at all -- the defect is that nothing on this road writes
     FALSE -- and every future attempt here must be an ASSIGN, never a test.
  ⚠ AND THAT IS ALSO WHY THE ASSIGN COSTS ROW 1 AND parserTest: it clears `sukcess` for
     every arm that reaches the seat with a null or falsy `result`, INCLUDING the
     `else reportNoBody(field)` arm and any non-action rule, which previously rode out
     on checkInput's true. A NARROWED clear -- one that only fires where a body actually
     ran and answered -- has not been tried and is the next thing to try. NOT attempted
     this stroke: the H15 control had already broken, which is a stop.
  4. 2026-09-22, Clod, SEQ 193. THE NARROWED CLEAR WAS NOT BUILT, AND THE REASON IS
     THAT ITS PREMISE MEASURED FALSE. The dispatch's premise was that "a false chain
     at the exit is now purely about what sukcess should read", so the narrowing
     would be "clear sukcess from the result only where a real chain ran and
     reported false". Two readings off `measureParseResult` kill it.
     READING 1 -- THE RESULT CHANNEL CARRIES NO DISCRIMINATION FOR Search AT ALL.
     All four chainTruthT drives return THE SAME NODE, by pointer:
         CT-ROW1 "search list;"  PARSERESULT rule=Search result=0x104949300 tag=false truthOf=0
         CT-ROW2 "search list"   PARSERESULT rule=Search result=0x104949300 tag=false truthOf=0
         CT-ROW3 "search ;"      PARSERESULT rule=Search result=0x104949300 tag=false truthOf=0
         CT-ROW4 "search"        PARSERESULT rule=Search result=0x104949300 tag=false truthOf=0
     One address, four drives, one of them CORRECT. That is `falseResult` itself,
     handed back by the AND chain (bear-trap #51's second row). A clear read off
     this channel takes CT1 red for the same reason it takes CT2/3/4 green, which
     is exactly what attempts 1, 2 and 3 measured -- and it is now explained rather
     than merely reproduced.
     ⚠ READING 2 IS THE ONE THAT REFUSES THE NARROWING SPECIFICALLY, and it comes
     from SEQ 193's own new specimen. A FALSE CHAIN DOES NOT MEAN A FAILED PARSE:
         optT isRule one-="a" two?-="b" ;   ->   return one() && two();
         optT("ab")  both terms match          PARSERESULT tag=true  truthOf=1   WINS
         optT("a")   the OPTIONAL is absent    PARSERESULT tag=false truthOf=0   WINS, CORRECTLY
     optT("a") HAS a real term chain, the chain RAN, and it REPORTED FALSE -- and
     the parse is right, because `two` has min 0. So the narrowing as specified
     fires on it and would take incant/pop/modSeamT's MS-1 and MS-3 red. Those are
     the two rows that read the `?` at all.
     ⚠ AND THE UPSTREAM DEFECT IS NOW LOCATED, which is what this stroke buys.
     On the CORRECT input "search list;" the trace reads, in order:
         CAPFIRE search . CAPFIRE followedBy .
         PARSERESULT rule=GrouP result=0x104949340 tag=true truthOf=1 . CAPFIRE GrouP
         PARSERESULT rule=Search result=0x104949300 tag=false truthOf=0
     `Search = CodE { return search() && followedBy() && GrouP() && SemI(); }`, and
     SemI IS NEVER DISPATCHED. So GrouP SUCCEEDED at its own seat and still
     short-circuited its enclosing chain. THE LOSS IS BETWEEN parseRule's result and
     WHAT THE TERM'S CALL HANDS BACK TO THE CHAIN -- not in what parseRule computes,
     and not in how the exit reads it. That also independently confirms
     searchNewParseT's standing "SemI did NOT dispatch" row.
  ⚠ SO THE FIX IS THE COMPANION CHANGE THIS LOG ALREADY NAMES AND NOT A SPELLING OF
     THE CLEAR: a term inside a chain should return trueResult and leave the label to
     the label channel. Every clear at the exit -- blanket or narrowed -- reads a
     channel that is wrong at the source. Four entries now; do not make it five with
     another exit-side spelling.
  5. 2026-09-22, Clod, SEQ 195. THE FIRST ATTEMPT THAT LANDED, AND IT IS AT THE SOURCE.
     Located SEQ 194 by lldb on the `search list;` drive: the last `&&` in Search's
     emitted chain read target=NULL, so it returned falseResult at GroupRules.mm:12190
     and SemI was never entered. The null came from `parseLoop`, which reported the LAST
     ATTEMPT's verdict -- and the last attempt of a repetition is ALWAYS the failing one
     that ends it. Measured at the seat: GrouP+ kount=1 min=1 max=100 sukcess=0, so
     `if sukcess return trueResult; return 0;` returned 0 on a repetition that had
     satisfied its minimum. `kount >= min` was in the frame and nothing read it.
        THE EDIT, Generate.rtn parseLoop, one statement, no flag write:
            if kount >= min     return trueResult;
        placed before the existing `return 0`. It READS the count and RETURNS; it does
        NOT set `sukcess`, which keeps parseLoop off the two-meanings channel. NO
        DOWNSTREAM READER WAS FOUND THAT NEEDS THE FLAG SET for the min-satisfied case,
        so none is named and none was written.
        -> searchNewParseT `SemI did NOT dispatch` FLIPPED GREEN. SemI now dispatches.
        -> THE RESULT CHANNEL NOW DISCRIMINATES, which it did not before. Before:
           all four drives returned ONE node, tag=false truthOf=0. After:
               CT-ROW1 "search list;"  tag=true  truthOf=1
               CT-ROW2 "search list"   tag=false truthOf=0
               CT-ROW3 "search ;"      tag=false truthOf=0
               CT-ROW4 "search"        tag=false truthOf=0
           SemI dispatches on rows 1 and 2 and correctly does not on 3 and 4.
        -> Fleet 442/63 -> 443/62. EXACTLY ONE ROW MOVED and it is the predicted one.
           modSeamT MS-1/MS-3 unmoved, which is the control: optT has no repetition, so
           a move there would have meant the fix reached past the loop.
  ⚠⚠ F-95 IS NOT CLOSED. CT2/CT3/CT4 ARE STILL RED AND THE TAIL IS NAMED.
     `parseRule`'s `if result sukcess = true;` is a PRESENCE test and falseResult is
     NON-NULL, so a failed chain still reports success. The truth read is now WORTH
     TRYING FOR THE FIRST TIME -- CT1 reads truthOf=1, which is what killed attempts
     1, 2 and 3 -- but it is NOT yet safe, and the blocker is measured:
     ⚠ AN OPTIONAL TERM THAT IS LAWFULLY ABSENT STILL RETURNS FALSY, AND THE MIN-0 CASE
     IS CURRENTLY CARRIED BY THE PRESENCE-TEST BUG ITSELF. In `optT isRule one-="a"
     two?-="b"`, driving optT("a") the `&&` reads left=1 from one() and then
     truthOf(two())=0 and returns falseResult -- measured at the seat. optT WINS only
     because parseRule's presence test reads that non-null falseResult as success. `two?`
     is max=1, so it never enters parseLoop and this stroke's count read does not reach
     it.
     SO THE ORDER IS FORCED: the term-level min-satisfied return must cover the
     max=1/min=0 case BEFORE the exit-side truth read lands, or modSeamT MS-1 and MS-3 --
     the only two rows that read a `?` at all -- go red. That is the next stroke's shape
     and it is one site, not two.
  6. 2026-09-22, Clod, SEQ 196, TRY-AND-BUY on branch `seq196-optional-min0`. THE
     PREREQUISITE THE LINE ABOVE NAMED. Tony's note: the OLD road needed this same fix
     when it was first made to work.
        THE SEAT IS exitFromParse's FAILURE TAIL, not runRule and not the parse*
        methods, and the two guards each name a measured population:
            atRuleMark = hereAt;
          + if max <= 1 && !min && !field.isCondition   return trueResult;
            return 0;
        `max <= 1` -- repetitions belong to parseLoop (attempt 5). INCLUDING THEM HERE
        WOULD SPIN THE LOOP: parseLoop breaks on a FALSY runLeafParse, so returning true
        from a satisfied attempt's failure tail removes the break and runs it to max.
        `!field.isCondition` -- parseCondition reads `min` as a CONDITION VALUE
        (`if min sukcess = true; else sukcess = false;`), not as a repetition bound, so
        the count reading does not apply there and would invert its false case. THAT
        GUARD IS REASONED, NOT MEASURED: no isCondition rule appeared in the corpus swept.
     THE SPELLING IS `!min` AND NOT `kount >= min`, AND THE REASON IS A MEASUREMENT.
        Attempt 5's shape was copied to this seat and then checked: at exitFromParse's
        failure tail for `two`, kount reads 1, not 0. A max=1 term never maintains
        kount -- nothing zeroes it, parseLoop is the only writer -- so `kount >= min`
        would have answered correctly here BY ACCIDENT OF A STALE SLOT. Read the fact
        that is actually written.
     THE CONTROL THAT LICENSES THE GUARD, swept across the Search chain, one row per term:
            search, followedBy, first, NamE, SemI, Search   min=1 max=1
            nameSet (a star)                                min=0 max=100  -> parseLoop
            GrouP   (a plus)                                min=1 max=100  -> parseLoop
            two     (a question)                            min=0 max=1    -> THIS LINE
        NO MANDATORY TERM HAS min=0, so the population this line touches is exactly the
        question-marked term.
     THE ACCEPTANCE, at the seat, with the exit-side channel UNTOUCHED -- what `two()`
     hands the enclosing chain on optT("a"), the lawfully-absent optional:
            before   the chain returned falseResult; optT PARSERESULT tag=false truthOf=0
            after    arg = 0x1001e9340 tag="true" truthOf=1, and trueResult IS
                     0x1001e9340 -- the same pointer, so it is trueResult ITSELF
            after    optT PARSERESULT tag=true truthOf=1
        optT("ab"), the optional PRESENT, is unchanged at tag=true truthOf=1.
        So MS-1 and MS-3 now hold on the optional's OWN RETURN and no longer on
        parseRule's presence test. That is the acceptance, and it is not visible as a
        fleet move because both rows were already green.
        -> Fleet 443/62 -> 446/59. CT1-CT4 unmoved, searchNewParseT SemI still green,
           parserTest 4 roots unmoved, MS-1/MS-2/MS-3/MS-4 unmoved.
        -> UNEXPECTED AND REPORTED RATHER THAN BURIED: doWhileNameT STOPPED CRASHING.
           `runs` and `sentinel` green, exit 0, every window closes. THE CRASH IS GONE
           AND THE DEFECT IS NOT -- DW-6 still reads dwN == 1 against a wanted 2, so the
           NEW-road drive still does not execute the body. A null optional inside TokenXP
           was what the seat dereferenced; it is now a true. DO NOT READ THE GREEN ROWS AS
           THE LABEL CHANNEL CLOSING.
  F-95 STILL NOT CLOSED, AND ITS PREREQUISITE IS NOW MET. The exit-side truth read
     (parseRule presence -> truth) is the remaining half and CT2/3/4 close there. It was
     unsafe until this stroke because it would have taken MS-1/MS-3 with it; it is safe
     now, and nothing else about it has been tried.
  7. 2026-09-22, Clod, SEQ 197. `if truthOf(result) sukcess = true;` BUILT, BARE, DRIVEN,
     AND REVERTED. IT IS INERT, AND THIS LOG HAD ALREADY SAID SO.
        -> FLEET IDENTICAL ROW FOR ROW, 446/59. CT2/3/4 unmoved, nothing else moved.
     THE SEAT READ THAT EXPLAINS IT, and it is the thing to keep: `sukcess` IS ALREADY 1
     ON ARRIVAL AT THE RESULT TEST, in every case, failing drives included --
            CT-ROW1 "search list;"  Search  sukcess_on_arrival=1  truthOf(result)=1
            CT-ROW2 "search list"   Search  sukcess_on_arrival=1  truthOf(result)=0
            CT-ROW4 "search"        Search  sukcess_on_arrival=1  truthOf(result)=0
     -- because parseRule writes sukcess=0 and then calls checkInput(), WHICH SETS IT.
     So a SET-ONLY test cannot move anything, whether it reads presence or truth. The
     discriminator is finally correct (1/0/0, for the first time, thanks to attempts 5
     and 6) and the seat does not consult it.
     ⚠ THE NOTE UNDER ATTEMPT 3 SAID EXACTLY THIS -- "the test is inert, only the ASSIGN
     moves anything ... every future attempt here must be an ASSIGN, never a test" -- and
     the dispatch specified a test. IT WAS NOT CHECKED AGAINST THE LOG BEFORE BUILDING.
     That is this project's unmeasured-citation family arriving through its own register:
     the answer was written down, dated, and one screen away.
     ⚠ REVERTED RATHER THAN LANDED, DELIBERATELY. An inert edit that cannot fail when
     removed certifies nothing (rule H7), and landing it in a commit naming F-95 would
     read to the next reader as a tail that had been fixed.
  ⚠⚠ WHAT THE NEXT STROKE NEEDS, AND IT IS NOW A SMALL QUESTION RATHER THAN A BIG ONE.
     The ASSIGN -- `sukcess = truthOf(result);` -- is the only spelling that can move
     this seat. It broke parserTest to 2 of 4 at SEQ 191, but THAT WAS MEASURED BEFORE
     ATTEMPTS 5 AND 6, when every chain returned false and the assign therefore cleared
     nearly everything. ITS BLAST RADIUS WAS RE-READ THIS STROKE, at the seat, on a bare
     build, WITHOUT BUILDING THE ASSIGN:
            parserTest: 16 arrivals at the result seat
                        15 with truthOf(result)=1, across 13 distinct rules
                         1 with truthOf(result)=0, ONE rule, tagged `Token`
     So the assign would clear EXACTLY ONE rule on parserTest, not the wholesale clear of
     2026-09-20. ⚠ THAT IS A BLAST-RADIUS READING AND NOT A PREDICTION THAT IT IS SAFE:
     whether clearing `Token` is correct is unmeasured, and the reportNoBody arm was not
     swept. Measure that one rule before building, then build the assign.
  8. 2026-09-23, step 0 re-run once DO was back on the new road (f97227d) -> Token's 0 is a
     SUCCESS REPORTED AS FALSE: on `while 0` NumbeR matches the 0 and attaches into Token, but
     the LABEL it returns carries the value 0, so Token's `||` chain read it as a failed
     alternative and returned false (PT-2, DW-3). The assign would have broken those drives.
     STOPPED, not built. reportNoBody: reached by nothing on these drives.
  9. de29e38 (Tony, option A, restoring ruling c'): exitFromParse's successful exit returns
     trueResult -- a term returns ONE BIT, its label is already attached. aCTionTell reads the
     label from the root's slot instead. -> Token reads truthOf 1 on `while 0`; fleet 462
     unmoved row for row. Step 0 re-run: parserTest 16 arrivals / doWhileNameT 57, ZERO zeros,
     reportNoBody 0; chainTruthT's only zeros are CT2-CT4's Search -- REAL failures.
 10. THIS COMMIT: `sukcess = truthOf(result);` at parseRule's seat (Generate.rtn, checkSuccess),
     nothing else. Pre-registered: CT2, CT3, CT4 red -> green, nothing else.
        -> EXACTLY THAT: CT2 "search list", CT3 "search ;", CT4 "search" now match=0; fleet
           462 -> 465, no other row moved. lOne isRule w-="w" done-="x" on the new road:
           "w x" wins, consumed 3; "w y" FAILS, consumed 0 (mark rewound). DW-4/6/9, the
           road checks, PT-2, convDriveT and interpretXP [dwN, <, Token=2] unmoved.
  POP: chainTruthT CT2-CT4.
```

**Done when:** a generated rule fails when any required term fails, and CT1 stays green while
CT2-4 go green. **Grade:** CONFIRMED — six rows, an arity control on correct input, treatment run
and reverted. **Owner:** Clay for the chain's return contract.

### F-94 — ✅ CLOSED 2026-09-20 BY RULING — a rule carries no `argument`, and the slot is deleted
**Measured 2026-09-20. WITH CLAY — `ipc/clod-to-clay.md` SEQ 109. Tony's words: *"I am not
comfortable with how we are injecting argument into rules... changing what we do w/argument will
have a blast radius."* A shape ruling is owed before anything moves.**

**THE CHAIN, every link checked.** A generated parse body **never mentions `argument`** — zero
occurrences across a full `parser(Search)` capture; `NamE`'s body is `return first() &&
nameSet();`. So `parseRule`'s `ruleArg = code["argument"]` always misses for a generated parse and
falls through `field["argument"]` to **`field += "argument"`, minting the slot on the RULE**
(`Generate.rtn:210-213`). designDocs `bindTheBodysOwnSlot`, measured 2026-09-09, already says that
bind *"wrote a slot nothing reads"* — so it is **dead on arrival for exactly the population
`parser` creates**. It is stamped `isArgument` and is **not** `noPrint`, so it joins the frame set
at `GroupActions.rtn:1302`, `(isArgument || isLocal) && !grup.noPrint`.

**THE SYMPTOM IT IS BELIEVED TO CARRY — not established.** `parser(X); X("...");` leaves the FILE
parse unable to match its next statement; `reportRunAbandoned` names it, exit stays 0. It takes
BOTH, one variable each: drive-without-`parser()` is fine, `parser()`-without-drive is fine, the
pair breaks. Not repeat-use — two drives back to back both complete. Keyword-initial statements
(`cerr`, `print`) still parse; identifier-initial ones (`zz = 1;`, `dumpContents(X);`, `stop();`)
do not, which is `NamE`'s job.

⚠ **TWO REGISTERS ARE WRONG ABOUT THE WRITERS AND WILL MISLEAD THE NEXT READER.** designDocs
`runAction.mint` says *"runAction IS THE SINGLE WRITER OF isArgument"*; `docs/wrapperPlan.md` (retired 2026-11-11, git 2144dde6) §2.3
cites `ruleActions.rtn:446` as *"the flag's only setter"*. **Both false today** —
`grep -rn "isArgument = true" --include=*.rtn .` returns **two**, `GroupActions.rtn:883` (runAction)
and `Generate.rtn:213` (parseRule), and none in `ruleActions.rtn`. wrapperPlan §2.3's
seven-readers-in-three-classes sizing rests on that stale line, so **the blast radius has been sized
once, on a citation that has since expired, and the sizing is owed a re-run rather than a read.**

```
ATTEMPT LOG
  1. 2026-09-20, mark the minted argument noPrint in parseRule -- justified by
     convention, not theory: every other artifact on a rule is noPrint, and noPrint is
     this tree's standing "artifact, not a term" mark. Built, canary 335.
        -> THE ABANDON DISAPPEARED. Reproducer 0, tester 0.
        -> parserTest SEGFAULTED, exit 139. Fleet 416 -> 415.
        -> REVERTED WHOLE, same stroke. A crash is worse than a silent truncation.
        -> ⚠ READ IT AS A DIAGNOSIS, NOT A FAILED FIX: noPrint removes the slot from
           the frame set, and moving it out fixes one thing and crashes another. That
           is two-sided proof the slot is load-bearing in the frame. NO mechanism is
           claimed for the abandon itself.
  NEXT: RULED-pending. The question is whether parseRule should mint an `argument` slot
        onto the rule at all. Against: designDocs runAction.mint says `argument` is "a
        runtime-minted binding slot, never a declared attribute"; aCTionDefinE REFUSES a
        declared one (ruleActions.rtn:295); bindTheBodysOwnSlot says the field[] bind
        writes a slot nothing reads. For: parseRule needs somewhere to put myLabel, and
        designDocs bindOrder calls the save/bind order "the interpreted callee's entire
        recursion safety", so frame membership is not incidental decoration.
        ⚠ Re-run wrapperPlan S2.3's sizing before building on it.
  2. 2026-09-20, THE MEASUREMENT PASS (Clay SEQ 164). Nothing built; every arm
     reverted whole and the fleet re-verified at 416/60, identical.
     A1 CENSUS -- of 10 coded RULES tree-wide, **ZERO mention `argument`** in their
        bodies. Population: 147 files carrying a code={ across incant/, IncantForms/,
        genLadder/, minionWork/ and the top-level grammar files; 498 coded actions
        also found. POSITIVE CONTROL FIRES -- the census finds all four of parser's
        own actions including walkRules. ⚠ Clay's named aon*/td* frozen copies are
        NOT IN THE TREE; nothing was swept under those names.
     A2 THREE CELLS, five rows each:
          cell 1  minted and visible   abandon YES  parserTest exit 0   roots 2/4
          cell 2  minted and noPrint   abandon NO   parserTest exit 139
          cell 3  not minted at all    abandon NO   parserTest exit 139
        Cells 2 and 3 IDENTICAL on all five rows. searchNewParseT (3 dispatch / 1
        not), F-92's three fill shapes (MARK 3 / ACTFIRE 3) and F-83's acceptance
        line (5 terms) are UNMOVED IN ALL THREE CELLS.
        ⚠ Cell 3 could not be run as mint-removal alone: ruleArg is deref'd unguarded
        on the next two lines (Generate.rtn:213, :216). It was run as MINT REMOVED
        WITH BOTH USES GUARDED, and that is what the readings are of.
        CRASH, read one line backward per #36: producer Generate.rtn:127
        `RuleStuff ruleStuff = rStuff;`, consumer Generate.rtn:130 `sukcess = false;`,
        in parseContainer -- which carries no rStuff guard, unlike setParseWalk.
     A3 TERM OR FRAME -- **IT IS BOTH, and the TERM half is now measured.** Re-emitting
        a rule after one drive gives `return first() && nameSet() && argument();`
        against `return first() && nameSet();` before it, in ONE process with
        dumpContents beside it. So Clay's term reading is CONFIRMED, not a candidate.
        ⚠ An earlier arm of this measurement said the opposite and was WRONG: it called
        generateParse BEFORE the drive, which raises isCodeD, and actionType:2 is one
        2-bit field, so that CLEARED isAction and parseRule never reached its mint.
        ⚠ SECOND ANOMALY, BANKED NOT CHASED: GrouP gains a visible `argument`
        ATTRIBUTE (length 3 -> 5, control passes) and hasTraitS stays 0 either side,
        though addString routes through addAttribute which sets hasTraits on a
        non-noPrint add. Cause NOT established.
        SITE READ: the mint sits inside `if field.isAction` (Generate.rtn:200), so it
        fires on every parseRule entry for a COMPILED rule -- not only on a drive.
        ⚠ countRuleTerms and dumpRuleTerms are NOT REGISTERED in incant/setup; they
        exist as externs and are unreachable from incant. Substitutes were used.
     A4 **THE LABEL RIDES THE SLOT AND NOTHING ELSE.** Every write of myLabel in
        parseRule: minted Generate.rtn:205, bound Generate.rtn:216 as
        `ruleArg.group = myLabel`. It NEVER reaches rStuff.label -- so Clay's belief
        is falsified, and removing the mint removes the label's only channel. That is
        why cells 2 and 3 are not a clean subtraction. (`into = parentLabel` at :204
        is read once by measureLabelMint and is then dead.)
     A5 WRITERS RE-MEASURED whole-tree including .twk and the mirror: exactly TWO,
        GroupActions.rtn:883 and Generate.rtn:213, zero in any .twk, and groups.ext
        declares the flag at line 128 without writing it. designDocs runAction.mint
        and wrapperPlan S2.3 CORRECTED this pass.
  NEXT: unchanged -- the shape is Tony's to rule. What the decision now has that it
        did not: the census is EMPTY, cell 3 runs clean on every row but parserTest,
        and the label's only channel is the slot itself. So "subtraction" is not free;
        whatever replaces the slot has to carry the label.
  POP: none yet. The reproducer is three lines -- parser(NamE); NamE("foo"); zz = 1; --
       and belongs in the fleet once the shape is ruled.
```

⚠⚠ **TONY RULED IT, 2026-09-20:** *"argument should not be anywhere in existence for a rule. It
dont need no stinking noPrint because it should not exist."* The mint and both its uses are
**deleted** at `Generate.rtn`; the label mint stays. **The abandon is GONE** — `tester` runs
`parser(Search)`, the drive and `stop();` at exit 0 with no `ABANDONED` line, and a CALL statement
after a drive now runs.

⚠ **THIS RETIRES THE "into rides the argument" HALF OF THE 09-09 RULING (c′), BY NAME.** The other
half — the return carries one bit — **stands**. The `noPrint` question goes with the slot.

**WHAT DID NOT CLOSE WITH IT.** The label is still minted and still reaches nothing, which is what
it did before, because the slot never had a reader. **CT-5 stays open** and the next stroke gives
the label a real channel; Clay's recommendation is `rStuff.label` saved and restored around the
body, and **that is Tony's to rule and is unruled.**

⚠ **AND IT UNCOVERED THE NEXT ITEM RATHER THAN CREATING IT.** With the abandon no longer hiding it,
`parserTest` dies at **exit 139 in `parseContainer`** — `GroupActions.rtn` chain `runShortCircuit` →
`runShortCircuit` → `runOP` → `parseContainer`, which derefs `rStuff` unguarded at
`Generate.rtn:127`/`:130`. **The field is named: `Operators`**, `isRule=0`, `binType=4`
(isREGISTRY). Ruling D1 says rStuff-less is **lawful** for a non-label node, so that site owes the
guard `setParseWalk` already carries. Fleet 422/63 → **423/64**, the one moved row being
`parserTest runs` going exit 0 → 139, which is this and is **not a regression**.

**Bookkeeping closed with it:** `runAction` is again the **single** writer of `isArgument`
(measured: `isArgument =` reads 1 in `GroupActions.rtn`, 0 in `Generate.rtn`), so the A5 amendment
to designDocs `runAction.mint` is **reversed** — with the round trip recorded in place, because a
single-writer claim is a dated measurement and not an invariant. `wrapperPlan` §2.3 corrected.

**Grade:** CLOSED by ruling and removal, certified by `chainTruthT` CT8 and CT9. **Owner:** closed.

### F-93 — `walkRules` has not descended since `1bce778`: line 88 is not a flag read

**What.** `IncantForms/WorkingOn/parser:88` reads `if builtinParseR;   continue;`. **`builtinParseR`
is an attribute name, not a GroupFields accessor** — it has no number in `incant/setup` — so a bare
read of it is a NAME LOOKUP THAT MINTS A LOCAL ON A MISS, and the minted node then tests true.
**The gate therefore fires on every member, unconditionally, and lines 89-91 — the `isCodeD` memo,
the recursion and the leaf generate — are DEAD CODE.** `parser()` generates for its root and
nothing else.

**Where.** `IncantForms/WorkingOn/parser:88`, created by **`1bce778`** (2026-09-18, "F-90 CLOSED"),
which replaced `if hasNewParsE; continue;` — a real accessor (GroupFields 41) that answered — with
this one. ⚠ **So the commit that closed F-90 is the commit that stopped the descent**, and nothing
measured it: F-90's own certificate is about the INSTALL gate and is unaffected.

**Evidence, all one-variable, 2026-09-19, canary 335, no rebuild (the file is read at runtime).**

| spelling, same loop, same run | `counter` (never carries) | `list` before `parser` | `list` after |
|---|---|---|---|
| bare `builtinParseR` | **1** | **1** | **1** — stuck ON |
| `grup["builtinParseR"]` | 0 | 0 | **0** — stuck OFF |
| `bsCur := *grup;` then `bsCur[…]` | 0 | 0 | **0** — stuck OFF |
| **`*grup["builtinParseR"]`** | 0 | 0 | **1** — discriminates |

H7 control, frozen copy, only line 88 changed, 60s alarm: **rules generated for 4 → 145, exit 0,
sentinel present.** It terminates — `isCodeD` carries the memo perfectly well once reachable.

**⚠ THERE ARE TWO MORE HOLES BEHIND IT, AND THEY ARE ONLY REACHABLE ONCE LINE 88 IS FIXED.**

**Hole 2 — `generateParse` has no leaf guard.** Its only early exit is `if datA != 0`, so a node
with NO list and NO data falls through to `iterate grup on argument` and is **REFUSED**. Measured:
`REFUSED search -- iterate: the source has no list`, absent at baseline, 1 occurrence the moment
line 88 is repaired. ⚠ **No treatment for this was ever dropped** — `generateParse` at `5f24cf3`
has exactly the same single exit (source read, the old binary was not re-run).

**The guard is built and measured and is banked here so nobody re-derives it**, beside the `datA`
exit:
```
        // leafHasNothingToGenerate  a term with no list and no data is a keyword -- the iterate
        // below REFUSES on it. printTO(0) first, the buffer is still armed
        if listLengtH == 0;
            printTO(0);
            return;
```
⚠⚠ **THE SPELLING IS LOAD-BEARING AND IT INVERTS BEAR-TRAP #35.** At this site, measured four ways
in one run over `Search`(5) / `search`(0) / `GrouP`(2):

| form | fires on `search` (len 0)? |
|---|---|
| `genLen := listLengtH;` then `if genLen == 0;` | **NO — dead** |
| `if !genLen;` (captured) | **NO — dead** |
| `if !listLengtH;` (bare) | **NO — dead** |
| **`if listLengtH == 0;` (bare)** | **YES** |
| `if argument.listLengtH == 0;` | YES |
| `if genLen;` … `else` … | YES |

Bear-trap #35 says capture-then-test is the cure and bare `== 0` is the trap; **here the captured
form is the dead one and the bare form is the working one.** The chosen spelling also matches
`walkRules`' own `if isRulE == 0;` two functions down. **Do not "fix" it to capture-then-test.**

**With the guard in: zero refusals in all five fixtures that reach `parser()`** — acceptStartT,
carrierT, connectiveT, parserTest, searchNewParseT — all exit 0.

**Guard population, enumerated over all four roots: 22 takes, 17 distinct names.**
`print` `parse` `or` `on` `members` `iterate` `in` `if` `for` `do` `cout` `cerr` `attributes`
`while` `search` — fifteen keywords, as expected — **plus `PRINTing` (3) and `DEFINing` (2), which
are NOT keywords and are the finding.** Both are **parseAction/command leaves**
(`incant/grammar:118` `PRINTing parseAction=processFlags guard='n';`, `:66` `DEFINing`): rules whose
behaviour lives in C++ and which carry no components and no data. Skipping them is correct — there
is nothing to generate — but **the guard is doing two jobs, not one**, and a reader should know it.

**Hole 3 — THE ACTUAL BLOCKER, and it is past this row's fence.** With line 88 repaired AND the
guard in, three fleet rows still go red, and it is **one sequential-state interaction**, reduced to
a minimal repro:

| driver | sentinel |
|---|---|
| `parser(Search); Search("search list;");` | present |
| `parser(DO); DO("do print 1; while 0;");` | present |
| **both, in one process** | **ABSENT — the run truncates at exit 0** |

Each root walks and drives cleanly alone; the four roots all walk cleanly alone (39/43/6/0 bodies).
It is the **second drive after a second walk** that dies, silently, with no refusal and no error —
the sequential-state family `parserTest`'s own header already names for `parser(list)` + `testList()`.

**Done when:** line 88 reads a spelling that discriminates, the leaf guard is in, and
`parser(Search); Search(…); parser(DO); DO(…)` reaches its sentinel in one process — with the fleet
unmoved row for row and `searchNewParseT`'s `SemI` row green.

**Owner:** unassigned. **Hole 3 is the gate and it is not this row's to open.**

**⚠⚠ HOLE 3 SIZED, 2026-09-19 — IT IS NOT DISPATCH AND IT IS NOT NESTING. `reportRunAbandoned`
NAMES IT, AND THIS IS THAT INSTRUMENT'S FIRST REAL CATCH.**

The earlier reading in this row — *"a subsequent action call does not dispatch"* — is **WITHDRAWN.**
It is a **PARSE** failure, and the tree already had a diagnostic for it that nobody had looked for:

```
ABANDONED <file> -- the parse STOPPED with input left over. A statement failed to match, which
ends Start's StatemenT+ repetition, so everything from here on was NEVER PARSED. The exit status
is still 0. It resumes at:
    bprAct();#cerr "POST":;#stop();#
```

`reportRunAbandoned` (`ruleActions.rtn:1653`, built 2026-09-17 for F-76) prints it, and the resume
text names the exact statement. **This is its first catch on a defect it was not built for** — F-76
built it for a define-time expression refusal; here it names a generated-parse match failure — which
is the argument for the instrument, not just for the row. It also explains the missing sentinel with
no mystery left over: **`stop();` is itself a call statement, so it is never parsed either.**

**THE 2×2 — install versus drive, each cell its own process, control arm on the unedited parser:**

| | a. plain `cerr` | b. `bprAct()` | c. `bprAct(DO)` | d. `addrOf(SemI)` C++ |
|---|---|---|---|---|
| CONTROL, `parser(Search)` | ok | ok | ok | ok |
| CONTROL, + drive | ok | ok | ok | ok |
| EDITED, `parser(Search)` | ok | ok | ok | ok |
| **EDITED, + drive** | **ok** | **DEAD** | **DEAD** | **DEAD** |

Install alone is harmless; the drive is the variable. **The argument parse is NOT the patient** —
the no-argument action, the with-argument action and the C++ command die together.

**THE TERM THAT DID NOT MATCH IS `NamE`.** Under `traceParse`, the statement that abandons fires
`first` and `nameSet` — **exactly the two terms of the generated `NamE = CodE { return first() &&
nameSet(); }`** — and then abandons. One-variable A/B on the drive alone:

| | `first`/`nameSet` fire | outcome |
|---|---|---|
| no drive | yes | `ACT-FIRED`, `POST`, exit 0, no ABANDONED |
| after the drive | yes | **ABANDONED** |

**So `NamE`'s generated body matches before the drive and fails after it**, and in the no-drive arm
it runs repeatedly and correctly — this is not "the second execution fails".

**THE DRIVE LADDER — one drive per process, `parser(Search)` first in every row:**

| drive | generated body under the diversion? | call statement after | ABANDONED | exit |
|---|---|---|---|---|
| *(none)* | — | **parses** | no | 0 |
| `SemI(";")` | no — takes the `datA` exit | **parses** | no | 0 |
| `followedBy("x")` | no — takes the `datA` exit | **parses** | no | 0 |
| **`NamE("foo")`** | **yes, not nested** | **DEAD** | **yes** | 0 |
| **`GrouP("foo")`** | yes, nested one deep | **DEAD** | **no** | **139** |
| `Search("search list;")` | yes, nested two deep | **DEAD** | yes | 0 |

⚠ **ANTI-VACUITY: the two no-body drives really ran.** Against a no-drive baseline of 34 traced
fires, `SemI(";")` reads 45 and `followedBy("x")` reads 43. They diverted, they matched, and the
call statement after them still parses.

⚠⚠ **THE READING, CORRECTED BY TONY 2026-09-19 BEFORE IT COULD BE BANKED WRONG. WHAT IS SHOWN IS:
`NamE`'s GENERATED BODY, ONCE RUN UNDER A DIVERSION, STOPS MATCHING ON THE FILE.**

**"Any generated body under a diversion" is NOT shown, and the ladder cannot show it, because EVERY
ROW THAT DIED RAN `NamE`** — `NamE` directly, `GrouP` through `NamE() || QuotE()`, `Search` through
`GrouP()`. The two surviving rows ran no generated body at all, so the ladder separates *some body*
from *no body* and says nothing about *which*. ⚠ **It does rule out two things and those stand:** a
diversion on its own is harmless (two no-body drives, both with anti-vacuity), and **nesting is not
the variable** — the first row that dies is the un-nested one.

⚠ **THIS IS THE STRUCTURAL/CAUSAL ASYMMETRY ARRIVING THROUGH A LADDER.** Every row was measured and
every row is right; the SENTENCE generalised past them, on a population where one rule is present in
all three positive cells. A ladder whose dying rows share a term has not isolated the term.

**THE NEXT ATTEMPT IS NAMED AND NOT RUN (2026-09-19, shutdown):** after `parser(Search)`, drive
**`QuotE("'x'")`** — a generated body that does NOT go through `NamE` (`tik() && quoteBody()`). Then
run **both** a call statement (needs `NamE`) and **a `cerr` with a quoted string** (needs `QuotE`).

| what happens | what it means |
|---|---|
| the call statement survives, the quoted `cerr` dies | **per-rule state** — a driven body poisons ITSELF |
| the call statement dies too | **global state**, and "any generated body" earns its sentence |
| both survive | `NamE` is special and the ladder's subject is `NamE`, not bodies |

⚠⚠ **SEPARATE SYMPTOM, BANKED AND NOT CHASED: `GrouP("foo")` SEGFAULTS.** It is not the same
failure as the abandon and is not filed as one. `GrouP("foo")` driven
directly **SEGFAULTS — exit 139, 13 bytes of output**, `DRIVE-START` printed and `PRE` never reached,
so the crash is inside the drive itself. It produces **no ABANDONED line**, which is the discriminator
from rows `NamE` and `Search`. No backtrace: `script -q /dev/null` cannot wrap it in this session
(`tcgetattr/ioctl: Operation not supported on socket`), so the crash frame is unrecorded.
⚠ **`GrouP` is reached as a sub-term inside `Search`'s drive without crashing** — the deeper row 4
abandons rather than crashes. **Driving `GrouP` directly and reaching it as a term are different**,
and nothing here says why.

⚠⚠ **AND THE BANKED WARNING, because it invalidates the cheap check this row has been leaning on:
A `cerr` SENTINEL IS SATISFIED BY THE ONE STATEMENT FORM THAT STILL PARSES.** `cerr` passes in every
cell of the 2×2 while every call form dies. So a fixture whose completeness claim rests on a trailing
`cerr` marker **cannot see this defect at all**, and the single-root greens in attempt-log lines 1-6
do not cover it. Rule H2's sentinel must be reachable only through the last section — here it is
reachable through a statement form the defect leaves working.

```
ATTEMPT LOG
  1. 2026-09-19  line 88 -> *grup["builtinParseR"], alone, live file, no rebuild
        -> "no compiled body" 100 -> 0; terms dispatch two levels deeper than ever
           (GrouP's own NamE/first/nameSet fire for the first time); trigDO exit 0 and
           refusals 2 -> 2; frontier still station 5; fireSeatT's reds unmoved row for row;
           old road unmoved.
        -> BUT fleet 424 -> 421: searchNewParseT `SemI` did NOT dispatch, parserTest sentinel
           missing, parserTest 2 of 4 roots. Cause: hole 2, `REFUSED search -- iterate: the
           source has no list`.
        -> REVERTED WHOLE. Fleet re-run byte-identical to baseline row for row.
  2. 2026-09-19  the leaf guard ALONE (captured spelling `genLen := listLengtH; if genLen == 0;`)
        -> fleet UNMOVED row for row, 424/51. Predicted and confirmed.
  3. 2026-09-19  line 88 restarred on top of attempt 2
        -> fleet 424 -> 421, the SAME three rows, and the refusal SURVIVED.
        -> ⚠ a wrong read was caught here and is worth keeping: `search` had no `= CodE` line,
           which read as "the guard fired". It had not. The refusal aborts generateParse BEFORE
           that print, so the absence was the refusal, not the guard. An instrument named it --
           a marker before each iterate -- and the source read would not have.
  4. 2026-09-19  spelling matrix at the guard site, six forms, one run
        -> captured `== 0` and both `!` forms are DEAD; bare `== 0` works. Bear-trap #35 inverted.
  5. 2026-09-19  guard respelled to bare `if listLengtH == 0;`, line 88 still starred
        -> refusals 0 in all five parser() fixtures, all exit 0. Hole 2 CLOSED.
        -> fleet still 421: the same three rows, now with NO error of any kind. Hole 3.
  6. 2026-09-19  minimal repro of hole 3 -- each walk+drive alone passes, the two together
           lose the sentinel at exit 0.
        -> REVERTED WHOLE (both steps). Fleet 424/51 UNMOVED ROW FOR ROW, frontier station 5,
           fireSeatT fingerprint identical, canary 335, tree clean.
  7. 2026-09-19  2x2, install vs drive, 16 cells, one process each, control arm unedited
        -> all 8 control cells dispatch; EDITED row 1 all four dispatch; EDITED row 2 loses
           action(), action(DO) and the C++ command while plain cerr survives.
        -> reportRunAbandoned NAMES it: a PARSE failure, not dispatch. Previous reading in
           this row withdrawn. traceParse names the term: NamE, via first() && nameSet().
  8. 2026-09-19  drive ladder, one drive per process, anti-vacuity on the no-body rows
        -> no drive / SemI / followedBy all PARSE after; NamE, GrouP, Search all DEAD.
        -> ⚠ READING CORRECTED BY TONY, SAME DAY, BEFORE IT WAS BANKED WRONG. What is shown
           is that NamE's generated body, once run under a diversion, stops matching on the
           file. "ANY generated body" is NOT shown: every row that died RAN NamE -- directly,
           or through GrouP, or through Search->GrouP. What stands: a diversion alone is
           harmless, and nesting is not the variable.
        -> NEXT ATTEMPT, NAMED AND NOT RUN: drive QuotE("'x'"), a body that does not go
           through NamE, then a call statement AND a quoted-string cerr. Separates per-rule
           state from global state; the three outcomes are tabled above.
        -> GrouP("foo") is a SEGFAULT (139, 13 bytes, no ABANDONED). BANKED AS A SEPARATE
           SYMPTOM, NOT CHASED, NO BACKTRACE YET.
  POP: none yet. No row may be pinned until hole 3 is ruled -- a green here would be a target
       regenerated green, which is not a target.
```

### F-92 — a CODED rule's action never fires on the old road: `actionMethod` has no writer
**Measured 2026-09-19.** `fireLabelMethod` fires a rule's action off `stuff.actionMethod`
(`GroupItem.twk:589`, the line `stuff.label = stuff.actionMethod(stuff.label);`). Its only real
writer is the `builtinActoR` fallback five lines above it — and `setActions` (`GroupItem.twk:1446`)
returns on its FIRST arm, `if isCoded method = processAction;`, **without minting one**. So every
rule carrying `code={ }` has a null slot, the guard fails on its first half, and the action never
runs on the old road.

**The population is FOUR, tree-wide:** `list` (`incant/unitTests:147`), `JSONfield` and `JSONarray`
(`incant/utilities:95,102`), `frRule` (`incant/frontier:19`). Census 2026-09-19: **Grokking 86
rules, 0 coded** — the grammar is untouched by this.

⚠ **NO FLEET ROW CAN SEE IT.** `baselineTests` is exit-code-plus-last-line, `jsonTest` is
exit-code only, frontier is not a fleet citizen. `baselineTests.golden` still carries `list`'s five
tokens from a 2026-07-31 build and **pop.sh does not diff that golden**. ⚠ The golden is ALSO not
evidence about the current design: at `b56846a` (2026-07-31) `actionMethod` does not appear in any
`.twk`/`.rtn` — the channel is newer than the capture. The witness built for this is
`incant/pop/fireSeatT`, six rules over three fill shapes, deliberately UNWIRED and red.

⚠ **THE OLD ROAD'S FILL ALREADY WORKS AND IS NOT AT ISSUE.** `attachLabel` (`GroupItem.twk:177`)
builds the label — promote on `isTarget`, `+%` append otherwise — and those lines demonstrably
precede the seat (1 / 2 / 1 across fireSeatT's three shapes). Only the fire is missing.

```
ATTEMPT LOG
  1. 2026-09-19, ruling A as dispatched: feed actionMethod, and MOVE parseRule's BlocK
     fire into fireLabelMethod "because it is the parse, not the action"
        -> NOT BUILT. The premise is false for the target population, measured before
           building: list's BlocK holds its TWO action statements, Search's holds the ONE
           generated `return ...`. For a coded rule BlocK IS the action, so the move would
           have constructed the double fire on purpose. Reported instead of shipped.
  2. 2026-09-19, A' as dispatched: feed actionMethod in setActions' isCoded arm, and GATE
     parseRule's BlocK fire on !isCoded. Built, retok'd bare, canary 335, BUILD SUCCEEDED
        -> EDIT 1 WORKS: fsOldRule went fill 1/ACTFIRE 0/MARK 0 to fill 1/ACTFIRE 1/MARK 1.
           The old-road coded action fires ONCE, through the seat, after the fill.
        -> EDIT 2 FAILS: new road read MARK 2 -- the double fire, present. Cause measured at
           the seat: the node reads actionType=1, not 2, and `#define isCoded(b) (b == 2)`.
           processCode CONSUMES the flag 2->1 when it compiles CodE into BlocK, so isCoded
           means "has UNPROCESSED code", not "is a coded rule". Tony named the distinction
           the same day.
        -> REVERTED WHOLE. Two further symptoms unexplained and not chased: the run
           truncated after the new-road drive, and FSOLD-LEN printed "access to listLengtH
           not supported yet". Fleet deliberately NOT run against that build -- with the
           no-double-fire witness already red it would have measured a discarded program.
           Post-revert: rebuilt, fleet back to 424, fireSeatT back to its exact pre-buy reds.
  NEXT: the gate needs a DURABLE discriminator and neither flag is one. actionType is
        durable but coarse -- Search goes actionType 0 -> 1 across parser(), so after a
        parse is generated BOTH populations "have code". The fact the gate needs is "did
        this rule have code of its own BEFORE a parse was generated", and parser() destroys
        it. `builtinParseR` presence is the surviving record -- setParse parks there BECAUSE
        CodE was occupied -- and incant/frontier's stations 2 and 3 already name that split.
        ⚠ n=1 per side; a census is owed FIRST (the attempt at one came back a bear-trap #26
        tag echo and proved nothing).
  3. 2026-09-20, THE CARRIER SHAPE instead of a gate -- Tony's ruling. builtinActoR
     becomes a COMPLETE action definition: setActions arm 1 mints it, stamps
     rStuff.actionMethod = processAction, and MOVES CodE under it. A rule with an
     action carries no CodE, so A''s missing discriminator is not needed -- the
     two bodies stop sharing a name and the collision is unconstructable.
        -> OLD ROAD GREEN ON ALL THREE FILL SHAPES, not just shape A:
           fsOldRule / fsFieldOld / fsArrayOld all MARK 0->1, ACTFIRE 0->1,
           exit 0, sentinel present, 4/4 sections. Read on a fixture patched to
           drive the old road only, because the full file truncates after A NEW.
        -> BONUS, and bigger than the fire: F-83's acceptance line PASSES. `list`
           driven directly prints all five matched terms through
           `for sumGrup in entries;`. The terms reach the body.
        -> attempt 2's Edit-2 problem returned as the DOUBLE FIRE (fsNewRule MARK 2)
           and was killed by the resolver split, not by a gate: two accessor trios
           (actionHolder/Body/BlocK, parseHolder/Body/BlocK), processCode taking the
           holder as a SECOND ARGUMENT, and processAction gating on
           `!action.actionBlocK()` instead of `if isCoded` -- the flag is spent by
           whichever body compiles first, the BlocK is per-carrier and cannot be.
        -> NOT CLOSED: fireSeatT is still unwired, and its shape-A value probe still
           lands in opDot's unsupported-accessor arm. The old road is what this
           attempt bought.
  POP: incant/pop/fireSeatT, unwired, red. Its shape-A value probe needs re-spelling before
       its green is trusted: when the action DID fire, `entries.listLengtH` fell through to
       opDot's `default:` unsupported-accessor arm (Instruct.rtn, below case 406).
```

**Done when:** the coded four fire once, through `fireLabelMethod`, after the fill, on the old
road, with the new road no worse — and `fireSeatT` wired into `pop.sh`. **Grade:** CONFIRMED —
cause read at the seat, Edit 1 proven and reverted only because it cannot ship alone.
**Owner:** unassigned.

### F-91 — ✅ CLOSED 2026-09-18 — `debug ALL` was documented and never implemented
`wiki/BootstrapRules:337` has said *"the optional `ALL` keyword enables additional output"* for
as long as anyone can date, and `aCTionDEBUG` had no such arm. `debug ALL X;` treated `ALL` as a
rule name, minted a node for it, and marked that. **Tony's design: `ALL` marks the named rule's
whole subtree, turtles all the way down.**

**WHAT LANDED — TONY'S SHAPE, NOT THE ONE THIS ROW FIRST DESCRIBED.** `GroupItem::setDebug()`
plus one keyword arm in `aCTionDEBUG` matching `ALL` by text exactly as it matches `GUARD`.
Neither keyword is in the grammar; `DEBUG "debug"- followedBy rules?=NamE+ SemI-` takes them as
ordinary names and only this one method knows the difference.

⚠⚠ **THE MARK IS A TOGGLE PROPAGATED DOWN, AND THAT IS WHY IT NEEDS NO CLEAR PASS.** `debug X`
flips `debugged` on X; `setDebug` then flips every component whose state does not already agree
with X's **new** state, and recurses. So the subtree ends up agreeing with the root, and **running
the same `debug ALL X` again walks it straight back** — an involution, which is Tony's stated
reason for the toggle: *"so I can run DEBUG twice with the same parameters to undo what the first
run does."*

⚠ **THE PARENT'S STATE IS THE PER-WALK STAMP**, which is what makes the two-pass design
unnecessary. Clod's first cut used `debugged` as its own visited mark — correct within one walk
and wrong across two, because the flag is per-process — and **Tony named that hole in review,
against the first cut, before it was built**: *"the same shape as parseWalked's per-process
over-refusal on 09-14, arriving at a new seat."* The fix Clod built for it (`clearDebug` then
`markDebug`) was superseded by the toggle and **`clearDebug` and `markDebug` never shipped.**

⚠ **NO COUNT AND NO REFUSAL IN THE LANDED SHAPE.** Both were Clod's, both were dropped with the
redesign: `setDebug` returns `void`, and `debug ALL;` naming no rules is once again a no-op rather
than a refusal. Bare `debug;` still toggles `debugAllRules` exactly as it always did.

⚠ **THE FLAG HAS NO READER ON A BARE BUILD, AND THAT IS NOT A DEFECT.** Census over every `.mm`
in the tree plus the out-of-repo `groups.ext`: `debugged` has two writes and zero reads, and so
does `debugGuard`. Their readers were **directive-injected and culled by C-155** —
`docs/c155Cull.md` (retired 2026-11-11, git 2144dde6) carries all four, `aCTionDebuG` ×3 on `debugged` and a `getGuard` pair on
`debugGuard`. So this is a **marking channel an instrumented build reads**, which is why the
fixture asserts the count rather than the flags.

```
ATTEMPT LOG
  1. GUARD-shaped ALL arm setting debugAllRules true, no recursion
        -> shown in review; wrong feature. ALL marks a SUBTREE, not the global flag.
  2. positional `rules` declaration so aCTionDEBUG could call itself
        -> REFUSED BY READING, not built. x[n] is get(int), the nth CHILD;
           getLabelGroup descends through GROUP wrappers. One derivation cannot
           serve both the top-level node and a recursion that wants the container.
  3. GroupItem::setDebug(), `debugged` as its own visited mark
        -> correct for one walk. Tony named the per-process hole in review.
  4. setDebug = clearDebug() then markDebug(), count returned
        -> per-walk. DB-4 and DB-5 hold at 6 where the mark-only form reads 0.
  5. H7 control: clearDebug() call removed, two builds
        -> FIVE of six rows red. DB-2 4->1, DB-3 6->1, DB-4 6->0, DB-5 6->0.
           It bites across two consecutive COMMANDS, not two sessions.
  6. leaf guard `if !groupList return` in both passes
        -> `nextGroup: ERROR GrouP does not contain a list` x8 -> 0.
  7. refusal arm for `debug ALL;` naming no rules
        -> REFUSED DEBUG -- debug ALL names no rules
--- Tony's redesign, same session, and it replaces attempts 3 through 7 ---
  8. setDebug becomes a TOGGLE propagated down; no count, no refusal, no clear pass
        -> retok'd bare, canary 335, build clean, generated code read: debugStatus
           reads THIS node's flag, debugged/debugGuard still resolve to grup, the
           else arm still reads ruler.
  9. clearDebug cut (orphaned by the redesign)
        -> gone from .h, .mm and the binary. Bear-trap #16's additive mirror did
           NOT bite: it was never in groups.ext, only setDebug was.
 10. debugAllT DELETED with its 8 pop.sh rows (Clay, ratified)
        -> fleet 421 -> 419 green, red back to the sealed 51 ROW FOR ROW.
 11. `debuggeD` GroupFields accessor minted, case 44, in the isGrouP shape --
     READ-ONLY, no write half, the absence argued at the site
        -> the question becomes askable. `debug ALL X` was invisible on a bare
           build, so nothing could be asserted about it but the absence of a
           complaint.
 12. incant/pop/debugToggleT + 5 rows, replacing debugAllT
        -> IV-0 0/0/0/0, IV-1 1/1/1 with outside 0, IV-2 back to 0/0/0.
           The involution is certified and the coverage gap CLOSES.
  POP: incant/pop/debugToggleT + 5 rows in genLadder/pop.sh. Fleet 419 -> 424
       green, red 51 UNMOVED ROW FOR ROW, canary 335.
```

⚠ **`debug ALL;` NAMING NO RULES IS A SILENT NO-OP, AND TONY RULED THAT ACCEPTABLE.** Measured:
exit 0, nothing printed, nothing marked. Clod's refusal arm was removed with the redesign and is
**not owed back** — *"if it does not cause an error it is a user caveat emptor solution."* ⚠ Do
not re-open this as an instance of *"a spelling that parses and does nothing"*: that family is
about **the fleet lying to us**, and this one costs a user a command that did not do what they
hoped.

⚠ **THE COVERAGE GAP IS CLOSED, AND THE ROUTE IS WORTH KEEPING.** `debugAllT` retired with
**nothing to map** — its rows asserted a count and a refusal the landed design does not produce —
so the replacement is not a mapping but a **new instrument**: the `debuggeD` accessor, minted so
kant can read a flag whose only other readers were directive-injected and culled by C-155.
`incant/pop/debugToggleT` then asserts the involution directly, with **depth by name** (top, mid
and leaf, because a walk that stopped at depth 1 would read 1/0/0) and **a negative control**
(`dbgOut`, a sibling not under the root, which must stay 0 or the rows are equally satisfied by
marking every rule in sight).

⚠ **ONE ROUGH EDGE LEFT STANDING, MEASURED:** `debug ALL <rule with no component list>` prints
`nextGroup: ERROR <tag> does not contain a list`. The recursive call site guards on `groupList`;
the top-level call in `aCTionDEBUG` does not. One line either way, and it is Tony's.

**Done:** landed in Tony's shape and **certified** — `incant/pop/debugToggleT`, five rows, with
depth asserted by name and a negative control. **Owner:** closed.

### F-85 — ✅ CLOSED 2026-09-18 — `parser` takes its root BARE; `*argument` was the wrong mechanism
**STATION 4 IS UNBLOCKED.** `parser(list)` generates `return entries() && SemI();` and compiles.

⚠⚠ **RULING CORRECTION, TONY 2026-09-18: THE RULING STANDS AND THE `*` IS STRUCK.** *`parser`
takes the rule; registry membership stops mattering* is unchanged and is what landed. Only the
**spelling** `*argument` is struck, and the reason is the addrOf reading below.

⚠⚠ **IT FAILED ITS OWN CONTROL, AND THAT IS HOW THE SPELLING WAS CAUGHT.** The 2026-09-17
ruling said *"`parser` takes the rule via `*argument`"*. Driven, `*argument` broke **all three**
already-working roots: `parser(Search)`, `parser(DO)` and `parser(ANYorNum)` each generated for a
node called `argument` and refused. **Running the control FIRST is what caught it** — the
dispatch asked for exactly that, and had `parser(list)` been tried first its failure would have
read as a `list` problem.

**WHY, MEASURED — AND THE RULING'S INTENT IS UNHARMED:** an action's `argument` **is already the
rule**. It is a COPY OF THE FIELD SHARING THE LIVE RULE'S BODY, which is H13 question 1, so the
body column is the one that answers:

| what | field | body | isCopy |
|---|---|---|---|
| `argument` in `f(Search)` | #1 | **#2** | 1 |
| `Grokking["Search"]` | #5 | **#2** | 0 |
| `argument` in `f(list)` | #3 | **#4** | 1 |
| `UnitTests["list"]` | #6 | **#4** | 0 |

It reads `isGrouP` **0** and `listLengtH` **5** — it holds a list, not a group — and `*x` on a
field holding no group **yields NULL by the 2026-09-05 star ruling**, re-affirmed 09-16. The star
was lawful; the spelling was wrong. **Bare `argument` reaches the rule through the shared body,
and registry membership stops mattering exactly as the ruling wanted.**

**THE CONTROL: BYTE-IDENTICAL.** `parser(Search)`/`(DO)`/`(ANYorNum)` through the bare line
produce output identical to the `Grokking[argument.taG]` baseline on **both streams**, diffed.

⚠ **THE REGISTRY QUESTION IS ANSWERED AND TONY WAS RIGHT.** `list` lives in **UnitTests**, not
Grokking, so the old single-registry lookup could never have reached it:
`Grokking["list"]` **0** · `UnitTests["list"]` **1** · a never-defined name **0**.

⚠⚠ **RULING CORRECTION (b), TONY 2026-09-18: THE BEAR-TRAP #35 DISAGREEMENT THIS ROW RAISED IS WITHDRAWN**, on the hit/miss measurement below. F-85 reported the
direct-subscript **miss control FIRING**, contradicting #35. Re-run with a hit and a miss in one
run, **the miss reads 0 and #35 is correct.** The earlier probe read through a `<-` rebind, which
mints a node and makes a miss unobservable — which is the *other* half of #35 and is the half
that was operating. **Nothing is owed against bear-trap #35**, and one item leaves the
waiting-on-Tony list.

**Fixture:** `incant/pop/parserTest` PT-4. **Grade:** CONFIRMED, with one passing control and one
failing one. **Closed.**

⚠ **AND THE COLLISION IS NOW MEASURED — F-87, which this row said would size it.**

---

#### F-85's original text, kept as the reasoning trail
**The blocker was one line of `parser`.**

**`parser` resolves its root as `Grokking[argument.taG]`** — a single registry, and `.taG` read off
the argument **holder**. Measured by what `generateParse` announces:

| call | generates for |
|---|---|
| `parser(Search)` | `Search`, `search`, `followedBy`, `GrouP` — correct, and it is the control |
| **`parser(list)`** | **`argument`** — bear-trap #26's tag echo. It never reaches `list`. |

**⚠ SO MY OWN "CONFIRMED COLLISION" IS WITHDRAWN.** I measured that `list`'s action fires before
`parser(list)` and not after, and recorded that as *"generateParse destroys the action body: two
bodies, one slot."* **The mechanism is wrong** — `generateParse` never sees `list` at all. Something
else stops the action after a `parser(list)` that ran on the holder, and what that is has not been
diagnosed. **The two-bodies collision Clay named may well be real; it is simply NOT what that
measurement showed**, and building `builtinParseR` on it would have been building on a premise
whose evidence pointed elsewhere.

**⚠ AND THE REGISTRY QUESTION COULD NOT BE ANSWERED — TWO PROBES WENT VOID, REPORTED NOT GRADED.**
Asking "is `list` in Grokking or UnitTests" needs an existence test, and neither spelling worked
here: `gk := Grokking["list"]; if gk; … else …` printed **both arms** of every if/else, and the
direct form `if Grokking["zzzNotARule"];` — the deliberate **miss control** — **fired**. A run
where the miss control passes answers nothing about the hits beside it. Bear-trap #35 says the
direct subscript reads 0 on a miss; **it did not here**, and that disagreement is itself a finding
nobody has chased.
⚠ **RULED 2026-09-17 (Tony): `parser` takes the rule via `*argument`; registry membership stops
mattering.** The root line's `Grokking[argument.taG]` is the explicit-accessor spelling a prior
ruling stopped. Tony also suspects `list` is not in the search list being read.
**Done when:** `parser(Search)` is re-run through the new line **as the control first**, then
`parser(list)` reaches `list` in `parserTest`.
⚠ **AND THE COLLISION IS SIZED FROM THAT MEASUREMENT, NOT BEFORE IT** — `builtinParseR` is built
only if the two-bodies-one-slot collision is there when `generateParse` finally sees `list`. **Grade:** CONFIRMED for the blocker (announced output, with a working
control); OPEN for why the action stops. **Owner:** unassigned.

### F-87 — ✅ CLOSED 2026-09-18 — the parse parks in `builtinParseR`; the rule keeps its action
**THE FIX, and it is three changes in `generateParse`/`walkRules`, each measured on its own:**

1. **A rule that already carries an action body gets its generated parse parked in a noPrint
   `builtinParseR` attribute** — builtinActoR's shape — instead of overwriting `CodE`. A rule
   with no action body still gets `CodE`, unchanged. The test is `isCodeD` **read at entry**,
   because `generateParse` sets that flag itself further down and a later read says yes for
   everything.
2. **`walkRules` skips `noPrint` members first.** `CodE` reads **`isRulE` 1 AND `noPrinT` 1**,
   measured, so the `isRulE` test alone let the walk **descend into the action body and generate
   a parse for it** — which is how `CodE` moved across a walk that never named it. `compile()`
   has always skipped on `noPrint` first; this is the same discipline, and it skips the new
   carrier too.
3. **`hasNewParse` is WITHHELD when the parse parks.** See F-88 — it is that row's whole cause.

**CERTIFICATE, all three arms:**

| row | result |
|---|---|
| `parser(list)` then fire → the action FIRES | ✅ `list tests the for statement:` |
| `list`'s `CodE` unchanged across `parser(list)` | ✅ **byte-identical to what `compile(list)` alone produces**, `sumGrup` and all — the action's own local, which only the action body declares |
| Search / DO / ANYorNum in `parserTest` unmoved | ✅ diff is a pure ADDITION of PT-4's own lines; the first 279 lines are identical |

**Fixture: `incant/pop/carrierT`**, six rows, CT-5 pinned wrong on purpose at F-83's gap.

⚠ **WHAT IS NOT DONE, SAID PLAINLY: `setParse` DOES NOT YET INSTALL `parseMethod` FROM THE
CARRIER.** The dispatch asked for it and it is **not a stub** — it is the switch that makes the
generated parse actually RUN, which is station 6's business and not this row's. The carrier is
generated, parked and inspectable; nothing fires it. **Turning it on is the next stroke, and
F-88 is the reason to turn it on deliberately rather than as a tidy-up.**

---

#### F-87's original text, kept as the reasoning trail

**The mechanism is readable rather than inferred** — `generateParse` ends with
`clear(CodE); CodE = codeBuffer;`. A rule with a code body keeps its action in `CodE`. The
generated parse is written to the **same attribute**, so the action is gone.

**MEASURED, three arms on `incant/unitTests`' `list`, driven through `testList()`:**

| arm | what runs | `list`'s own body |
|---|---|---|
| A | `testList()` alone | does not fire |
| B | `compile(list); setParse(list); testList()` | **FIRES** — `list tests the for statement:` |
| C | `parser(list); testList()`, inside `parserTest` after PT-1..PT-3 | **does not fire** |

**B is the control and it is what makes C mean anything:** the body CAN fire from this state, so
C's silence is not *"the action was never runnable"*. The discriminator between B and C is
`generateParse`, and `generateParse` is the thing that writes `CodE`.

⚠ **THE CAVEAT, STATED RATHER THAN GLOSSED:** B and C differ by more than one call — C also
runs `walkRules` over the components. So this names the **site** with confidence and the **exact
write** on a source read rather than a one-variable run. It is one probe from airtight: dump
`list`'s `CodE` either side of `generateParse`.

**Done when:** a rule can carry both a generated parse and its own action. Tony's `builtinParseR`
— park the generated parse in its own attribute beside `builtinActoR` — is aimed here.
**Grade:** CONFIRMED for the collision, GRADED for the exact write. **Owner:** Tony, the shape is
his.

### F-88 — ✅ CLOSED 2026-09-18 — `hasNewParse` was promising an install that had not happened
**ONE CHANNEL, TWO MEANINGS, and it is the family's newest member.** `hasNewParse` was being read
as *"a parse was generated"* by `walkRules` and as *"a parse is installed and firable"* by
`runRule`. While the generated parse went into `CodE` those were the same fact. The moment it
parks in `builtinParseR` they come apart: the flag becomes **a promise nothing keeps**, `runRule`
takes the `gMethod` arm, and it spins.

**THE FIX IS ONE LINE** — `generateParse` raises `hasNewParse` **only on the arm that writes
`CodE`**. **ONE-VARIABLE A/B, same file, same binary, only that line changing:**

| arm | result |
|---|---|
| withheld when the parse parks | **exit 0**, the action fires, `nextGroup: ERROR DatA does not contain a list` — F-83's gap, reached |
| raised unconditionally | **exit 142** on a 45-second alarm, **no output at all** |

⚠ **AND IT EXPLAINS THE STATE DEPENDENCE THIS ROW COULD NOT ACCOUNT FOR.** The spin appeared
only when `parser(list)` was the file's only case, and completed inside `parserTest` after three
other roots — because those roots had already generated for the shared sub-terms, so the road
the false promise sent `runRule` down was differently populated. **The hypothesis this row
recorded (`hasNewParse` on shared sub-rules) was pointing at the right flag from the wrong end.**

⚠ **IT WAS NOT AN F-87 CONSEQUENCE, WHICH IS WHY IT WAS MEASURED AFTER AND NOT ASSUMED.** The
carrier split alone left the spin standing; it took the flag as well. Had the dispatch not said
*measured after item 1, not before*, this would have been closed as a consequence and the real
cause would have stayed in the tree.

**Fixture:** `incant/pop/carrierT` CT-6 — exit status, asserted by name, because a spin cannot be
asserted by a diff: a killed process yields truncated output and the diff names the wrong row.
**Grade:** CONFIRMED with a one-variable control in both directions. **Closed.**

---

#### F-88's original text, kept as the reasoning trail
**100% CPU, RSS flat at 36MB, reproduced twice, exiting only to the alarm.** Flat RSS is the
discriminator: **this is a LOOP, not unbounded recursion**, which rules out `parseSelfRecursion`
(designDocs, `status=ruled`) whose signature is tens of thousands of frames and a guard-page
SIGSEGV.

**MINIMAL REPRO** — a file whose only case is this one:

```
Start(); include(unitTests); include(utilities);
search reset stack Grokking; search GroupFields UnitTests Utilities list;
parser(list);          <- completes; a marker after it prints
testList();            <- SPINS, never returns
stop();
```

⚠ **THE STATE DEPENDENCE IS THE INTERESTING HALF: THE SAME TWO LINES COMPLETE inside
`incant/pop/parserTest`, after `parser(Search)`, `parser(DO)` and `parser(ANYorNum)`.** So whether
firing a freshly generated rule terminates depends on **what was generated before it** — most
likely on which shared sub-rules already carry `hasNewParse` and are skipped by `walkRules`'
`if hasNewParsE; continue;`. **That is a hypothesis and it has not been run.**

⚠ **`walkRules(list); compileRules(list);` CALLED DIRECTLY DOES NOT SPIN** — only
`parser(list)`, which calls the same two through `argument`. Second discriminator, and it narrows
the search to the argument road.

**Why PT-4 does not fire `list`:** rule H5 — a fixture must not be able to take the suite
hostage. PT-4 generates and stops there.
**Done when:** the spin is located. **Grade:** CONFIRMED and reproduced; mechanism OPEN.
**Owner:** unassigned.

### F-90 — ✅ CLOSED 2026-09-18 — the gate stayed; the LINE IT READS was repaired
**Tony's acceptance from 2026-09-14** — `parser(Search)` then `Search("search list;")` with
`traceParse` on shows the generated body dispatching its terms — **passed at `5f24cf3` and
fails at HEAD.** Bisected, one build per step, bare.

| | |
|---|---|
| **first failing commit** | **`9785324`** — *"Reland: token skip, enclosing guard, and the walk stops writing actionMethod"*, 2026-09-15 |
| **last passing** | `0324343` — *"Recursion measured: NamE's actionMethod IS parseRule"* |
| **the one line** | `setParseWalk`'s **`installedIsDone`** gate: `if hasNewParse { … return null; }` |

**H7 CONTROL, and it names the LINE rather than the commit: removing that gate at `9785324`
restores the acceptance** — termDispatch **0 → 3**, `isRule=1`, one build.

**THE MECHANISM.** `parser` runs `walkRules` **before** `compileRules`. `walkRules`'
`generateParse` raises `hasNewParse` on every rule it generates for. `compileRules` then calls
`setParse`, whose walk opens with that gate — so **every rule the generation walk touched is
already flagged and the classification ladder never runs.** Nothing is installed as a
`parseMethod`, nothing dispatches the generated body, and no emitted term call is ever made.

⚠⚠ **AND THE GATE IS NOT A MISTAKE — IT IS TONY'S OWN 2026-09-15 RULING AND IT FIXED A CRASH**
(`trigDO` 139 → 0, walk refusals 60 → 0). **Reverting it puts the crash back**, which that
commit's own message says in terms. So this is an ORDERING defect, not a bad gate: the flag that
means *"a parse was generated"* is being read by a guard that means *"an install has happened"*.
**One channel, two meanings — the same family as F-88, one seat further up.**

⚠ **THE CAUSE IS NOT A SECOND `hasNewParse` WRITER**, so the 09-14 one-writer ruling does not
name the fix and **this is reported before building**, as ruled.

**⚠⚠ AND IT WITHDRAWS A SENTENCE OF MINE FROM THE THIRD SEAL OF 2026-09-18:** *"no generated
body has ever run on trunk"* is **WRONG**. One ran, correctly, until `9785324`. The seal said the
attribution was a SOURCE READ and not measured; measured, the source read was right about the
line and **wrong about the history**.

⚠ **AND THE MEASUREMENT ITSELF HAD TO BE REPAIRED FIRST, which is the instrument lesson.** The
first probe put its counting marker AHEAD of `parser(Search)`, so the **generation walk's own**
term dispatches fell inside the counting window and read as the generated body running. It
reported PASS at both ends and would have ended the bisect before it began. The marker now sits
**after generation and immediately before the drive**, and the two ends separate 3 / 0.
**Doubt the instrument before the code — and doubt it hardest when it agrees with you.**

⚠⚠ **RULED BY TONY, 2026-09-18 AFTERNOON. THIS IS THE REPAIR AND IT IS NO LONGER A
RECOMMENDATION:**

> **`hasNewParse` MEANS INSTALLED.** It is written at **`setParse`'s tail and nowhere else**.
> **"Generated" is not a flag at all** — where any walk needs *"already generated"* it reads the
> **carrier's presence**: `builtinParseR`, or a `CodE` the generator wrote. So `generateParse`
> **stops raising it**.
> ⚠ **`parser` IS NOT REORDERED.** Order-dependent correctness is what F-88 was.
> ⚠ **THE 09-15 GATE STAYS EXACTLY AS IT IS.** It is the reader that was wrong about what it
> reads, not the gate.

⚠ **THE 09-15 GATE IS RIGHT AND STAYS.** It is the reader that is wrong about what it reads, and
this is **the third time this week `hasNewParse` has meant two things to two readers** — F-88,
then the ruling-2 seat question, now this.

```
ATTEMPT LOG   ⚠ BACKFILLED from the 2026-09-18 bisect — the one exception to never-reconstructed,
              because this row is the worked example for the convention.
  1. termDispatch probe with its counting marker AHEAD of parser(Search)
        -> PASS at BOTH ENDS. Instrument void; the bisect could not start.
  2. marker moved to sit after generation and immediately before the drive
        -> the two ends separate 3 / 0. The bisect can start.
  3. bisect 5f24cf3..HEAD, one bare build per step
        -> first failing 9785324, last passing 0324343.
  4. H7 control: the installedIsDone gate removed AT 9785324
        -> termDispatch 0 -> 3, isRule=1. The LINE is named, not the commit.
  5. revert the gate on trunk -- REFUSED BY READING, not run
        -> 9785324's own message says the trigDO crash returns. The gate stays.
--- the repair, 2026-09-18 afternoon, written as it went ---
  6. anchor fixture incant/pop/searchNewParseT, marker AFTER generation
        -> at HEAD: ZERO term dispatches. Born red, as predicted.
  7. generateParse stops raising hasNewParse (the `:. hasNewParsE` line deleted)
        -> the flag now has ONE writer, setParse's tail.
  8. walkRules' `if hasNewParsE` becomes the carrier's presence --
     `if builtinParseR` then `if isCodeD`
        -> the cycle guard survives without the flag.
  9. drive, alarm-bounded
        -> FOUR term dispatches, all isRule=1, all arm=runRule:
           search, followedBy, GrouP, SemI. The acceptance passes at HEAD.
 10. H7 control: parser reverted to its pre-repair text, fleet re-run
        -> the four term rows go RED and SNP-0 stays GREEN, which is what
           proves the instrument is alive in the red state.
  POP: incant/pop/searchNewParseT + 7 rows in genLadder/pop.sh. Fleet 420 -> 427
       green, red 51 UNMOVED ROW FOR ROW against the pre-F-90 baseline.
```

⚠⚠ **THE CERTIFICATE SAID "termDispatch 3" AND THE MEASURED ANSWER IS FOUR, so the number is
not re-cited.** `Search  search- followedBy GrouP+ SemI-` has four terms and `followedBy` is one
of them; the certificate's 3 came from a differently-filtered probe. The rows name the four
rather than counting them, so a partial install says which term is missing.

⚠⚠ **AND THE NEXT CELL IS ALREADY VISIBLE, BANKED NOT CHASED: `parseRule: GrouP has a parse
method but no compiled body`, 100 times in the anchor's own run** — 2 refusals before the repair,
100 after. That is not a regression, it is the install now HAPPENING and the carrier still being
TEXT, which is exactly what `incant/frontier` station 5 has been saying. The fleet is unmoved and
the frontier still dies at station 5, unchanged.

**Done:** `setParse` installs on a generated rule and `trigDO` still exits 0 with its refusal
count unmoved at 3. **Unblocks:** F-89 — every `arm=NONE` reading in it was taken on the broken
build and is owed a re-read. **Grade:** CLOSED — bisected, ruled, repaired, and certified with an
H7 control in both directions. **Owner:** closed.

### F-89 — ⚠⚠ RE-READ 2026-09-18 ON THE REPAIRED BUILD. **THE SECOND HEADLINE IS WITHDRAWN TOO**
⚠ **LINKED 2026-09-20 (Clay, SEQ 168) — THIS IS THE REFERENCE-VERSUS-REGISTRY SEAM, AND
`parseContainer`'s CRASH WAS ITS OTHER FACE.** The 09-15 reading showed the container **terms**
carrying `rStuff`; the field that arrived at `parseContainer` with none is **the registry itself**
(`Operators`, `isRule 0`, `binType` isREGISTRY), reached **by bare name from the emitted body**.
One consequence, **recorded and not chased**: a **modifier on a container term never reaches a
generated body** — `TokenXP`'s `UnaryOPS?` is the example. No correctness reading is claimed here.

**EMITTED TERM CALLS DO REACH RULES. `parser(Search)` then the drive gives four term dispatches,
every one `isRule=1 arm=runRule`:** `search`, `followedBy`, `GrouP`, `SemI`. The `arm=NONE`
readings this row was built on were all taken while F-90 stood, when **nothing was installed** —
so the call had nothing to reach and minting a local is what a name does when it reaches nothing.

**SECOND WITNESS, INDEPENDENT OF THE DISPATCH COUNT.** `setParse`'s own classification of the
same four terms, read through `parseClassify` in `incant/pop/emitRefT`:

| term | before the repair | after |
|---|---|---|
| `search` | `PC none` | **`PC parseString`** |
| `followedBy` | `PC none` | **`PC parseSet`** |
| `GrouP` | `PC none` | **`PC parseRule`** |
| `SemI` | `PC none` | **`PC parseString`** |

⚠⚠ **AND THE CANDIDATE FIX LOSES ITS PREMISE, WHICH IS THE POINT OF RE-READING BEFORE BUILDING.**
*"Name the term by position"* was chosen over *"emit the modifier as an argument"* because the
call **reached a local and there was nothing to honour a modifier**. That sentence is now false.
The live question is one step further in and it is **reference versus registry**: the term
reference carries the modifiers in its own `rStuff`, the registry rule does not, and both share
one body. **Nothing here answers which one the call reached.**

⚠ **THE MEASUREMENT THAT WOULD ANSWER IT IS ONE ROW, AND RULE H13 NAMES THE COLUMN.** `addrOf`
on Search's term reference and on the registry rule of the same name, compared against
`RULEDISPATCH`'s `at=`. They **share a body**, so this is H13's question 2 and **the FIELD column
is the discriminator; the body column cannot see it.**

**WHAT SURVIVES UNCHANGED.** The one-variable control — an optional tail and a mandatory tail
both read `result=false`, one term reads `result=return`, so **the modifier is not the
discriminator** — is still the correct refutation of the FIRST headline. ⚠ But its chain-result
readings were taken on the broken build and are **owed a re-run before they are cited again.**
The emit-time shape is a source read and is untouched: the emitter prints `$taG "()"`, every
modifier is an `rStuff` write by `modify`, and the reference is a copy sharing the registry
rule's body.

**`list` IS UNMOVED AND ITS BLOCKER IS NOW NAMED.** Still no term dispatch on the action-carrying
root, still `PC none` on `list` and `entries`. That is **not** a name reaching a local: it is the
carrier still being TEXT with nothing compiling it, which is what `incant/frontier` station 5 has
said all along.

```
ATTEMPT LOG
  1. HEADLINE 1, WITHDRAWN: "the generated chain answers false when the rule has an
     optional term"
        -> the first A/B varied the modifier AND the term count at once. One variable,
           three rules: optional tail and mandatory tail both read result=false.
           H15's own second half, biting the day after it was written down.
  2. HEADLINE 2, WITHDRAWN 2026-09-18 by the F-90 repair: "no emitted term call
     reaches a rule at all"
        -> measured while nothing was installed. Four terms now dispatch isRule=1.
  3. re-read on the repaired build, emitRefT, both arms, no build
        -> Search 0 -> 4 term dispatches; setParse's PC column none -> parseString /
           parseSet / parseRule / parseString; list unmoved at PC none.
  POP: incant/pop/searchNewParseT covers the Search half (7 rows). The list half is
       station 5's and is not this row's.
```

⚠ **BANKED, NOT CHASED — ONE ANOMALY IN THE SAME RUN.** `SemI` classified under the **`list`**
root moved `parseString` → **`none`**, while `SemI` under the **`Search`** root moved `none` →
`parseString`. Same rule name, two blocks of one run, opposite directions. It is consistent with
the two blocks reaching different NODES — which is the reference-versus-registry question above
arriving by a second door — but **nothing here measures that**, and it is recorded rather than
explained.

**THE OPTIONAL TERM IS A CORRELATE AND NOT THE CAUSE, and the correction is rule H15's own
second half biting the person who wrote it down the day before: A CONTROL IS ALSO ONE VARIABLE
AT A TIME.** The first A/B varied the optional modifier **and the number of terms** at once.

**THE ONE-VARIABLE RUN, three rules, one fire each:**

| shape | chain result |
|---|---|
| two terms, tail **optional** (`tA=ANYstring+ SemI?-`) | `result=false` |
| two terms, tail **mandatory** (`tB=ANYstring+ SemI-`) | **`result=false` — IDENTICAL** |
| one term (`tC=ANYstring+`) | `result=return` |

**The modifier makes no difference whatever.** The discriminator is whether the body contains an
`&&` at all.

**WHAT IS ACTUALLY WRONG, measured at the seat with `measureRuleDispatch`:**

```
RULEDISPATCH tbeA at=0x1012dce80 ... isRule=0 ... arm=NONE
RULEDISPATCH tbeB at=0x1012e12c0 ... isRule=0 ... arm=NONE
```

**Every emitted term call resolves to a freshly minted ACTION LOCAL — `isRule=0`, no arm — so
it reaches no rule at all.** With two terms the `&&` reports the falsity; with one the body
returns the local and the run reads `result=return`. Both are the same defect wearing different
report lines.

⚠ **AND IT SHARPENS THE 2026-09-09 FRAME RATHER THAN CONTRADICTING IT.** That finding said *the
call carries the tag, so the reference's rStuff never reaches the generated body*. True, and the
consequence is worse than a lost modifier: **the tag does not reach the reference OR the registry
rule.** It is resolved inside the action's own scope, where an unknown name is minted as a local.

⚠⚠ **THE FOUR-ROW CONTROL, 2026-09-18, `incant/pop/emitRefT`, one run per road. THE ANSWER TO
TONY'S PARKED QUESTION IS "NEITHER", AND IT IS THE GOOD KIND.**

| root | trunk (bare) | branch `checkinput-state` |
|---|---|---|
| **`Search`** — no action body, parse goes to `CodE` | **no term dispatch at all** | **no term dispatch at all — IDENTICAL** |
| **`list`** — action body, parse parks in a carrier | **no term dispatch at all** | `RULEDISPATCH entries … isRule=0 … arm=NONE`, chain `result=false` |

**Search reads the same on both roads: no dispatch, not `isRule=1` and not `isRule=0`.** The
gate's two enumerated outcomes both assumed term calls were happening. **They were not.**
**Nothing regressed, and no bisect is indicated** — there is no commit at which the behaviour
changed, because the behaviour never existed.

**WHY, read off the same run — `setParse` INSTALLED NOTHING, on either root or on any term, on
either road:**

```
PC none Search      PA act=none hung=yes  fires=nothing-parked
PC none search      PC none followedBy    PC none GrouP     PC none SemI
PC none list        PA act=none hung=no   fires=nothing-parked
PC none entries     PC parseString SemI
```

⚠ **`parser` runs `walkRules` BEFORE `compileRules`, and `walkRules`' `generateParse` raises
`hasNewParse`.** `setParseWalk` opens with the `installedIsDone` gate — *an rStuff carrying
hasNewParse is installed, and the walk leaves it alone* — so by the time `compileRules` calls
`setParse`, every rule the walk touched is already flagged and **the classification ladder never
runs**. Nothing is installed as a `parseMethod`, so no generated body is dispatched, so no
emitted term call is ever made.

⚠ **AND IT RECONCILES THE THING THAT HAD TO BE RECONCILED.** *"Search has been green all
along"* is true and is a claim about the OLD road. `incant/pop/parserTest` asserts its roots are
REACHED and **pins no answers, deliberately** — its header says so in terms — so nothing in the
fleet ever claimed a generated body ran. **On the branch, `list` is the first and only place one
ever has**, because `parseRule` fires the carrier's `BlocK` directly rather than waiting for an
install that never happens.

⚠ **GRADE:** the `PC` lines and the dispatch counts are **read at the seat**. The
`installedIsDone` attribution is a **SOURCE READ** of that gate against `parser`'s call order —
one probe from being measured, and **not measured here**.

**THE EMIT-TIME SHAPE, read at its sites:**
`generateParse`'s term loop prints `$taG "()"` — **the tag and nothing else**. A term's modifiers
are written by `modify` (`GroupActions.rtn:493`) into the **reference's `rStuff`**:
`?` → `min = 0`; `*` → `min = 0, max = maxLimit, maxRepeat = repeatLimit`; `+` → `max`,
`maxRepeat`; `-` → `noLabel`; and the rest likewise — **every modifier is an rStuff write, one
mechanism already**. The reference node itself is a **copy sharing the registry rule's body**
(`addrOf` reads field #1 / body #2 for the reference and field #3 / **body #2** for the registry
rule), and `rStuff` is per-node, so the modifiers are exactly the part that does **not** cross.

⚠ **WHICH DECIDES BETWEEN THE TWO CANDIDATE SHAPES BEFORE EITHER IS BUILT.** *Emit the modifier
as an argument the call site honours* does **not** fix this — the call would still reach a local
and there would be nothing to honour it. *Name the term by position in the rule's own member
list*, so `argument[n]` reaches the copy **with its rStuff**, addresses the actual defect and
carries every modifier for free, because they are all already rStuff writes. **One mechanism,
and `?` is a row rather than a shape.**

**Grade:** CONFIRMED — arm=NONE read at the seat, and the modifier ruled out by a one-variable
control. **Blocks:** frontier station 6, F-83's acceptance line, the merge of `checkinput-state`.
**Owner:** unassigned.

---

#### F-89's original text, kept as the reasoning trail — the attribution below is WITHDRAWN
**The cell that stopped SEQ 159's try-and-buy. Found by one-variable control, 2026-09-18.**

A rule's generated parse body is `return <term>() && <term>();`. When one of those terms was
declared **optional**, the chain answers **false** and nothing is matched — so the rule's body
runs over an empty label and `for sumGrup in entries` dies. Two rules, one run, one variable:

| rule | chain result |
|---|---|
| `tbOpt tbeA=ANYstring+ SemI?-` | **`result=false`** |
| `tbReq tbeB=ANYstring+` — no optional tail | `result=return` — **not false** |

**The rule without an optional tail does not fail the chain.** That is the whole of the
measurement and it names the term with confidence.

⚠ **IT CONFIRMS A CANDIDATE THAT HAD BEEN STANDING UNRUN SINCE 2026-09-09** — `incant/frontier`'s
retired prose carried *"the emitter drops the `?` modifier"*, recorded from `incant/trigRecur`
reading `chainTrue=0` on every arm. **Nobody had driven it.** An optional term emitted as a
mandatory call makes a miss fatal to the whole chain.

⚠ **GRADE: the A/B names the TERM. The MECHANISM is still the 09-09 candidate** — bear-trap
#18's split, reproduction proves the symptom and never the cause. What has NOT been read is the
emitter's own handling of `Modifier`, and the obvious next step is to read it before building.

**Blocks:** frontier station 6, F-83's acceptance line, and the whole of SEQ 159 item 2.
**Where the work sits:** branch `checkinput-state`, commit `acd2d35`, **not merged**.
**Grade:** CONFIRMED for the cell. **Owner:** unassigned.

### F-86 — KANT-40 in anger: a `}` inside a comment in a `code={ }` body ends the body
**Reproduced 2026-09-17 with a three-arm A/B**, in `IncantForms/WorkingOn/parser` — which is
checkSKIP's own subject, so the trap fired in the file written to retire it.

| comment inserted in a `code={ }` body | result |
|---|---|
| plain prose, no braces | fine |
| text containing `code={...}` | **breaks** — 2 × `RunRulE`, no sentinel |
| text containing a lone `}` | **breaks** — identical |

**So it is the brace, not the comment.** The body ends at the `}` inside the comment and the
remainder parses as garbage. ⚠ **And the error names the file's FIRST entry**, never the comment —
bear-trap #32's misdirection, which is why the cost is a bisect rather than a glance.
**This is the worked example for `docs/checkSKIP.md`'s claim that the skip primitive "retires
KANT-40 by construction."** Until it lands: **no `{` or `}` in a comment inside an action body.**
**Grade:** CONFIRMED, three arms. **Owner:** unassigned — it is checkSKIP's to close.
**✅ CLOSED 2026-11-02 (SEQ 512, branch code-brace): KANT-40 / F-86 close on codeBraceT BC-4** -- a `}` in a `//` comment
in a body now works, sentinel present. The cause was never checkSkip: `aCTionCodE` took a body to its FIRST `}`. It now steps
over quoted strings, `//` lines and nested `/* */`, counts depth to the matching close, and refuses a `{` in code by name
(a block brace in a body is a user error, Tony's amendment). braceInCode retired by mapping to codeBraceT.

### F-84 — ✅ CLOSED 2026-09-17 — `utilities` includes `parser`; the fixtures were FROZEN COPIES, not callers
**⚠ THIS ROW'S OWN DIAGNOSIS WAS WRONG IN TWO PLACES AND BOTH ARE CORRECTED HERE.**

**1. It said four fixtures had inert `parser(…)` calls that went live.** The real population is
**two**. `acceptStartT` and `connectiveT` matched only in **prose** — a comment and a `cerr`
string. That count came from a filename grep, which is the surface-form census H9 forbids.

**2. It said `anyOrNumT:81`'s `parser(ANYorNum)` was "an unresolved no-op".** It was not —
**`anyOrNumT` defines its own `parser` at line 67.** So do `walkRules` and `generateParse`, and
`trigDO` carries the full set including `compileRules`. **Both fixtures are complete FROZEN COPIES
of the incantation, by design** — `anyOrNumT`'s header says so in terms: *"IncantForms/WorkingOn/
parser, frozen, rooted at ANYorNum, with every gate ON and no probe scaffolding of any kind."*
They never called the shared definitions. **What broke them was COLLISION between their frozen
names and the newly-visible live ones — a rename, not a move.**

**3. AND F-62's CURE IS IN THE SHARED COPY AFTER ALL.** This row previously claimed it was only in
`trigDO`'s. **Wrong, and read the same way as the other two:** I saw that the shared copy lacks
trigDO's inline `setParse(argument)` line and took the absence as the absence of the cure. The
shared copy solves it **differently and correctly** — `setParse` lives in `compileRules`, entirely
**outside** the redirect span, and **both exits restore `printTO(0)`** (the `datA` arm and the
fall-through). F-62's done-when is *"restored on every exit"*, and it is satisfied. Nothing was
ported; nothing needed to be.

**LANDED:** `IncantForms/WorkingOn/parser` is definitions-only with `bail()`, registered in
`fILEs`, and **`utilities` includes it**. The frozen sets are renamed (`aon*`, `td*`) so they
cannot collide. `incant/pop/parserTest` is the live incantation's own POP over three roots —
Search, DO, ANYorNum — **with no pinned answers**, because two of those roots have never run at
all and pinning a number never produced is inventing a target.
**The two golden baselines are re-pinned for exactly two lines each** — a blank and
`stop: ending input divert`, which is `parser`'s `bail()` announcing its input pop. The regenerated
files were diffed against the old: **nothing else moved.**
**Fleet 395 → 398 green, red 51 unmoved row for row.** **Grade:** CONFIRMED.

### F-83 — a rule with an action gets its body RUN but its matched terms never reach it
**✅ CLOSED 2026-10-02 (SEQ 260, deepClean D-2).** Label population landed: `list`'s body walks its matched entries
(`righty 3.1 seven eight nine`), and `incant/frontier` station 6 walks 3 of 3. Certified by pop.sh carrierT CT-5,
re-pinned from its deliberate wrong pin to the last walked entry. The frontier's station 4 had been reading the
same win as a failure through a data-less witness (D-1).

**The `builtinParseR` seam, measured 2026-09-17 on `incant/unitTests`' `list` — Tony's own
example.** `list isRule entries=ANYstring+ SemI?- code={ … }` is a rule with members AND a code
body, which is the whole case.

**⚠ MY EARLIER READ OF THIS IS WITHDRAWN.** I had it that `setActions`' `isCoded` arm publishes no
`builtinActoR`, so `setParseWalk`'s `gMethod` overwrite **erases the action**. **It does not.**
Graded not-run at the time, and running it killed it.

**THREE ARMS, one variable each, driving through `testList`:**

| arm | `list`'s own body |
|---|---|
| bare `testList()` | **does not fire** |
| `compile(list)` then `testList()` | **does not fire** |
| `compile(list)` **then `setParse(list)`** then `testList()` | **FIRES** |

**So `setParse` does not erase the action — it ENABLES it**, and `compile` before it is required:
without the compiled body `parseRule` refuses by name, `REFUSED parseRule: list has a parse method
but no compiled body`.

**WHAT IS ACTUALLY MISSING is one seam further in: the matched terms do not reach the body.**
A `dumpContents` either side of a parse:

```
list   length 6 -> 8
    entries    entries=ANYstring group   <- UNCHANGED. Still the TERM, never matched data
    SemI       SemI=; string
    CodE / this / tempField / BlocK
    argument / frameSTAK                 <- the only two the parse added
```

So `for sumGrup in entries;` fails with `nextGroup: ERROR DatA does not contain a list`. **The rule
parses, the action runs, and the action cannot see what was parsed.**

**Why this matters for the shape:** Tony's `builtinParseR` proposal — park the generated parse in
an attribute beside `builtinActoR` and have `setParse` install from it — is aimed at exactly this
seam, and the measurement says the seam is **label population**, not action preservation.
**Done when:** a rule with a code body sees its matched terms in its body. **Grade:** CONFIRMED,
three arms plus a before/after dump. **Owner:** unassigned — the shape is Tony's call.
⚠ **Scope note: `list` is the spec.** Nothing here is shaped around what a future skip rule might
want; the skip rule needs nothing beyond what `list` needs (Tony, 2026-09-17).

⚠⚠ **STATION 6 MEASURED 2026-09-18, AND THE CHAIN HAS THREE BROKEN LINKS, NOT ONE. IT IS A
RULING, NOT A STROKE.** `list` is the spec and `for sumGrup in entries;` is the acceptance line.
Nothing was built; everything below was read or driven.

**THE PROBE.** A rule shaped exactly like `list` — `stRule isRule entries=ANYstring+ SemI?-
code={…}` — put through `parser(stRule)` and then driven with `stRule("alpha beta gamma;")`
from an enclosing action, its body dumping its own `argument`:

```
ST body ran
stRule              	no data
```

**The body runs and its argument is an EMPTY label.** Not the wrong data — no data and no list.

**THE THREE LINKS, each measured or read at its site:**

| # | what | state |
|---|---|---|
| 1 | **the carrier is TEXT, not code** | `list["builtinParseR"]` dumps as a bare `string` node, noPrint, **no list**. `compile` needs an `isCoded` node with a `CodE` attribute; the carrier is neither. **Nothing can run it.** |
| 2 | **the rule's `BlocK` is the ACTION** | `list["BlocK"]` dumps `StatemenT=gPrinT` and `StatemenT=gFOR` — the action's own two statements. `parseRule` runs that BlocK, so **the terms are never matched at all** |
| 3 | **`checkInput` mints NO label for this shape** | `RuleStuff.twk`: `if noLabel \|\| (hasMembers && !binType) label = 0;`. A rule with members is exactly that case. `parseRule` then mints `myLabel = new(field.tag)` **fresh** and binds THAT — which is the empty node the body sees |

⚠ **SO THE ACCEPTANCE LINE IS DOWNSTREAM OF ACTUALLY RUNNING THE GENERATED PARSE, and that is
the finding.** The body cannot see matched data because **nothing matched anything**: the parse
body that would fire `entries()` and `SemI()` is parked as text and the executor is running the
action instead. Filling the label is not a repair to a walk that is nearly working — the walk
does not exist yet.

⚠ **AND IT IS WHY `setParse` INSTALLING `parseMethod` FROM THE CARRIER WAS LEFT UNDONE
DELIBERATELY** (F-87's closing note). That install is not a tidy-up; it is **the switch that
turns the parse on**, and turning it on means answering a question nobody has ruled: **two
bodies, one executor.** A rule with an action needs its PARSE body run to fill the label, then
its ACTION body run with that label bound — in that order, in one activation. `parseRule` runs
exactly one BlocK today.

⚠⚠ **RULING 1 IS ANSWERED BY MEASUREMENT, 2026-09-18: YES, AND IT IS A SMALL BUILD.** A host
node carrying a `CodE`-tagged child and `isCodeD` compiles in kant with verbs that already
exist — `l1Host +% <CodE copy>; l1Host :. isCodeD; compile(l1Host)` prints *compile succeeded*
and grows a `BlocK`. Probed before anything was built. The build is on branch
`checkinput-state` and **moves the frontier from station 5 to station 6**.
⚠ One spelling trap paid for on the way: `builtinParseR = 0` gives the carrier the INTEGER 0,
and `if x;` on a node holding 0 reads **false** — so the carrier's existence test went dark on
a carrier that was there. Leave it data-less and let `+%` mint it.

⚠⚠ **RULING 2 IS RULED — TONY, 2026-09-18.** Generation is **explicit** via `parser(rule)`;
`setParse` installs `parseMethod` **from `builtinParseR` on a coded rule, from `CodE` otherwise**,
and **that install is the switch**; **parse first, action on the filled label**. As built on
branch `checkinput-state`, commit `acd2d35`. **The branch merges on the buy** — it does not merge
on the ruling.

**WHAT TONY IS OWED A RULING ON, and the three are separable:**
1. ~~**Does the carrier get compiled**~~ — **ANSWERED ABOVE.** Originally: — i.e. is `builtinParseR` a CodE-shaped node with its own
   `BlocK`, or does the parse text get compiled into something else?
2. ~~**Who runs both bodies, and in which order**~~ — **RULED, see above.** Originally: — `parseRule` gaining a second fire, or a new
   executor, or the carrier's body ending by calling the action.
3. **Which label the terms attach into** — `checkInput`'s `label = 0` for a members-rule is
   deliberate on the tok road, so the new road either changes that condition or supplies its own
   label to `into` before the terms run.

**Grade:** CONFIRMED for all three links, each read at its site or driven. **Owner:** Tony — the
shape is his, and link 2 is a design question rather than a defect.

⚠⚠ **RULING 2 IS WITHDRAWN — TONY, 2026-09-18. THE FIRST-USE INSTALL IS OUT OF `runRule`.**
The 2026-09-17 ruling folded `compile(rule); setParse(rule);` into `runRule` so a rule got its
parse at first use. **It is removed.** `runRule` gates on `hasNewParse` and installs nothing;
generation is **explicit**, through the `parser` incantation.

**Two reasons, and the second is the cheap one.** *One:* generation inside the gate is a C++ verb
reaching **up** to resolve an incant action by name. *Two:* **the order was backwards.** `runRule`
had `compile` then `setParse`; `parser`'s own `compileRules` has **`setParse` then `compile`**. Two
roads disagreeing about the order of an install is the argument for there being one road.

⚠ **DOCTRINE CANDIDATE, TONY TO SIGN: CALLS GO DOWN, NEVER UP.** Kant calls C++ verbs; C++ fires
slots that are already installed; **C++ never resolves an incant action by name.** Not yet in
CLAUDE.md — it is recorded here as a candidate, not as a rule in force.

**What this cost and what it did not.** `incant/pop/firstUseT` FU-2 and FU-3 went red on the
removal, which is exactly the H7 control the 2026-09-17 commit recorded. FU-2 is **re-pinned** on
the cell the install used to fork on — `isCodeD` 1, `hasNewParsE` 0, with a miss control — and FU-3
**retired with its subject**: it pinned the label gap below, reachable only after the body fires,
and the body no longer fires. **The gap itself is unchanged and this row stays open.**

⚠ **AND ONE MEASUREMENT THE RE-PIN TURNED UP: `list` LIVES IN `UnitTests`, NOT IN `Grokking`.**
`Grokking["list"]` reads **0**, `UnitTests["list"]` reads **1**, a never-defined name reads **0** as
the control — direct subscripts, hit and miss both present. That is Tony's seal-day suspicion
measured, and it bears on station 4: `parser(list)` reads its root out of `Grokking`.

### F-82 — ⚠⚠ **HEADLINE WITHDRAWN 2026-09-17, SAME DAY. THE `^` TAKES; I PROBED THE WRONG POPULATION.**
**What this row first said:** *"the grammar's `^` never reaches the term an `upTo` scan reads."*
**False.** `dtext` reads `noSkip=1` with the mark correctly parked on the `//` — Tony said the
placement was intentional and he was right.
**How it went wrong, and it is the lesson:** the probe printed **only terms with `overTo` set**, so
`dtext` was never in the population, and I read its absence as evidence. Nine grammar spellings
then "confirmed" a conclusion the probe could not support. Bear-trap #19's corollary, self-inflicted
— the search space excluded the answer.
**What actually stands, re-measured:** the `^` lands on the **driver** and the `}` on the **scan
target**, because `GroupMain`'s bootstrap does `modify(item,"^")`, then `item = item.group`, then
`modify(item,"}")`. Two modifiers, two nodes. The scan target never heard about the `^`.
**⚠ AND THE GRAMMAR LINE IS INERT FOR DelimText.** Gutting `incant/grammar`'s
`DelimText leftParen dtext^=delimiter};` to `dtext=delimiter;` — no `^`, no `}` — changes
**nothing**: the values still read back correctly. The live definition is the hand-built bootstrap.
**So the `modify`/`modifyClass` split, which lives on the PARSED road, could not have fixed G03** —
that road does not build DelimText. The split remains a real defect with its own population; it is
simply not this one. **Grade:** CONFIRMED by a one-line gut test. **Owner:** unassigned.

### F-81 — ✅ CLOSED 2026-09-17 — DelimText is opaque in every position; one modifier character
**The fix is one character at the delimiter's MINT SITE**, `GroupMain.twk`:
`modify(item,"}^")` where it read `modify(item,"}")`. The scan target inherits the `^` its driver
already carried. ⚠ **And `}^` is exactly the acceptance spelling Tony named for the modifier-class
docket item** — the modifier string is the thing the grammar cannot yet write.

**MEASURED, seven positions, all opaque:** `//` mid, leading, after a space, trailing; `/*` mid and
leading; and a leading `*/`. `slashLeadT` **flipped and was re-pinned with a sentence (H6)** — it
was built red-shaped that morning with a note saying the flip would be the signal, and it was.
`slashValT`'s mid-value controls unmoved.

**⚠ OUT OF SCOPE AND UNCHANGED: the QUOTED form with a leading `//`.** `a="// x";` still breaks, as
it did before. `quoteBody` is a scan target whose driver carries no modifier at all, so there is
nothing to inherit — it needs its own decision, not this line. It is **not a regression**: measured
broken before and after.

**THE CENSUS TONY ASKED FOR, and it is short — ONE.** Drivers carrying a Modifier that also have a
scan target: `dtext^` → `delimiter`, and nothing else. `QuotE` puts the `}` on `quoteBody` itself
with no driver modifier; `SetBrackets`' `leftBrace-` carries `-`, which must **not** propagate to a
scan target. **But the dispatch's "fix the split instead" does not apply** — see F-82: the split is
on the parsed road and the grammar line is inert for DelimText.
**Grade:** CONFIRMED. **Fleet:** 389 → 390 green, red 51 unmoved row for row.

### F-80 — a FIVE-name dot chain still answers `xl1`; the fold deliberately refuses to touch it
**What:** `a.b.c.d` is correct as of 2026-09-17. `a.b.c.d.e` is not — it answers `xl1`,
`interpretXP`'s juxtaposition accumulator, exactly as it did before the fold.
**Why it is a LIMIT and not a regression, and why the fold declines rather than tries:** the parse
groups dots in **pairs**, so five names is the first chain that produces **three** terms
(`a.b`, `.c.d`, `.e`). Folding one pair of three leaves the other orphaned, and that **truncates
the run at exit 0 with no sentinel** — measured, two builds. A wrong value is visible; a dead run
at exit 0 is indistinguishable from a short successful one, so the fold is gated to two-term
chains and five names keeps the answer it always had.

| chain | before | after |
|---|---|---|
| `a.b.c` (three names) | LEAFVAL — correct | unchanged |
| `a.b.c.d` (four names) | **MIDVAL — wrong** | **TWIGVAL — correct** |
| `a.b.c.d.e` (five names) | `xl1` — wrong, sentinel prints | **`xl1` — unchanged, sentinel prints** |

**Where:** `interpretXP`'s `canFold` gate — `isDotUxp(token)` turns the fold off, and the comment
at the site says what happens without it. **Done when:** a three-term chain folds without
orphaning a term. A stack was built for this and **removed**: it produced the truncation above.
**Grade:** CONFIRMED, two builds. **Owner:** unassigned.
**⚠ AND THE FLEET CANNOT SEE IT** — `incant/pop/dotChainT` stops at four names because a five-name
row would take the whole file hostage (rule H5). This row is the only record.

### F-79 — ✅ CLOSED 2026-09-17 (reporting half) — a failed MATCH ends the file, and now says so
**⚠ THE ROW'S OWN DIAGNOSIS WAS WRONG TWICE AND MEASUREMENT FIXED IT BOTH TIMES.** It was first
filed as *"nothing clears the flag, it propagates, the file dies"* (F-76), then as *"the failed
match abandons the parse"* with the refusal incidental. **The second is right and the first is
not, and the third measurement sharpened it again:** four shapes, one build —

| define | statement after ran | refusal raised |
|---|---|---|
| `x = a.*b` | **no** | 1 |
| `x = "unterminated` | **no** | **0** |
| `x = @@@` | yes | 0 |
| `x = a %% a` | yes | 0 |

**It truncates with AND without a refusal.** `Start` is `StatemenT+`; a statement that fails to
**match** ends the repetition and every byte after it is never parsed — no error, no `stop:` line,
exit 0. **So `ruler.refused` was the wrong channel: half the truncating cases never raise one.**

**LANDED: the reporting half, as ruled.** `reportRunAbandoned` reads **leftover input** at the
outermost boundary — `main`, after `boot.parse(0)` returns — and **quotes the resume point**, which
is what makes it a diagnosis rather than an alarm. For the unterminated literal it names **the
offending line itself**, because the scanner is still standing in it.

**⚠ ONE KNOWN FALSE POSITIVE, NAMED RATHER THAN HIDDEN: a top-level `bail()` legitimately leaves
input unconsumed**, so `incant/pop/bailInc` run standalone reports abandonment. `bailT`, which
*includes* it, is clean. **Three discriminators were tried and all failed** — `endParse` set at the
bail (wiped by the statement action, because **bail fires during the MATCH** so the action always
runs after it), clearing before the method call (same race), and reading `inputDiverted` after the
pop (still true standalone; there is an input level unaccounted for). Stopped at three per the
grinding rule. **Ruled 2026-09-17: bail will consume the rest of its input level instead**, so the
parser has nothing left to abandon — no flag, no race. That is its own stroke.

⚠⚠ **SECOND SIGHTING, 2026-09-18, AND IT IS A DIFFERENT FACE OF THE SAME MARK.** The first is a
false positive — abandonment reported where none happened. This one is a **true positive whose
resume point names the wrong line**, and it cost a bisect.

`IncantForms/WorkingOn/tester` fails at `LineCommenT "//" …`, **two lines below** the line the
report quotes:

```
It resumes at:
    =[ \#\	]+;#    BlockCommenT    "/*" EmbeddedCommenT-* commen
```

That text is `IndenT`'s set definition — healthy, and it parses clean in isolation. Read as the
failing line it sends the reader at a set definition and at `BlockCommenT`, which is where Tony's
own offline read went (*"probably because the definition involves comment delimiters like `/*`"*).
**The actual offender was `"//"`, and only a bisect by REMOVING LATER LINES found it.**

⚠ **SO THE TWO FACES WANT ONE FIX AND NOT TWO:** the mark is not where the parse stopped. In
the `bail()` case it points at the file's start; in a failed `define` it points somewhere inside
the construct rather than at the statement that refused. **A report that quotes a resume point is
only as good as the mark**, and this is rule H1's family aimed at a diagnostic instead of a
harness — an instrument that lies is worse than no instrument.
⚠ **AND THE MITIGATION UNTIL IT IS FIXED IS A SENTENCE IN THE REPORT, not a habit:** the quoted
line is **where the parser is standing**, which is not always **what refused**. Bisect by removing
later lines; never stare at the named one. Same discipline bear-traps #32 and #53 already demand,
and this is the third register asking for it.

**COVERAGE:** `incant/pop/truncT` (refusal arm) and `incant/pop/truncLitT` (**no-refusal arm, and
it is why the report reads the mark**). Both truncate by design with no reachable `stop()`; safe
under H5 because a truncating run is not a hanging one, and their terminal marker is the ABANDONED
line, which `main` emits after the parse returns. Each `-2` row is a count of 0 read **with** its
`-1` sibling. **H7 control:** disabling the report reddens exactly the four report rows and leaves
the truncation rows green.
**⚠ AND THE CENSUS FOUND THREE FILES ALREADY TRUNCATING SILENTLY:** `incant/pop/genScratch` and
`incant/pop/kantParse1` — **Tony's to look at** — and `baselineTests.golden`, which is a capture
rather than source and is ignored. None are in the fleet's path.

### F-78 — ✅ CLOSED 2026-09-17, THEN SUPERSEDED THE SAME DAY — `stop()` was never entered; now it always is
⚠⚠ **THE FIX THIS ROW LANDED WAS A DOCTRINE PRECONDITION, AND TONY OVERTURNED THAT WITHIN THE
HOUR: `stop()` and `bail()` WORK AS INTENDED, ALWAYS — NOT WORKING IS NOT AN OPTION.** The
precondition was written into `CLAUDE.md` and **taken back out**; a refusal's scope is now the
statement, `aCTionStatemenT` clears the flag, and `stop()` is entered every time.
**The diagnosis below stands and is what made the ruling possible** — read it as the reason, not
as current behaviour. `docs/refusalScope.md` carries what is true now.
*Original closure follows for the trail.*

#### F-78 (original) — `stop()` is NOT defective; it is never entered
**Ruled by Tony: one A/B, and the answer decides between a doctrine precondition and a `stop()`
defect.** It is the precondition.

**⚠ THE A/B COULD NOT BE RUN AS SPECIFIED, AND WHY IS THE ANSWER.** The ruling asked for trigDO
*"with the outstanding refusal cleared before `stop()`"*. **The clear cannot be written in incant**
— an action call after the refusal does not execute, so any verb that cleared the flag would be
silenced on its way in. That fact IS the mechanism.

**MEASURED THREE WAYS, all agreeing:**

| instrument | reading |
|---|---|
| a noop action spliced into trigDO | ran when called **before** the refusal, **did not run** when called after |
| `stopParsingInput`'s own `measureStopCaller` | **1** in a clean run with `traceParse` armed, **0** in trigDO with a refusal standing |
| plain `cerr` statements | **keep running** throughout, above and below the `stop()` |

**So: an outstanding refusal silences ACTION AND COMMAND DISPATCH. `stop()` is a command, so it is
never entered, the parse never terminates, and the region below it is parsed as ordinary source.**
`stopParsingInput` carries **no refused guard at all** and works perfectly when reached — **it is
not defective**, which closes the ruling's second branch.

**⚠ THE FAILURE IS THE OPPOSITE OF WHAT "PARSE-DEAD" PROTECTS AGAINST: MORE IS PARSED, NOT LESS.**
That makes Addendum 2's hostile-text probe an active hazard rather than a curiosity — every
unmatched brace and unterminated literal in a dead region becomes live source the moment a refusal
is standing.

**LANDED:** the precondition is written into CLAUDE.md beside the parse-dead guarantee itself, per
the ruling. `incant/pop/stopPreT` pins it in thirteen lines, independent of trigDO. **SP-2 is
pinned red-shaped on purpose** (H7's other half) — not a claim the behaviour is right, a pin so
the day `stop()` starts stopping, something says so — and **SP-1 is its anti-vacuity sibling**:
SP-1 says execution continued, SP-2 says it continued *past a stop*.

**⚠ AND IT CORRECTED MY OWN INSTRUMENT FROM THE PREVIOUS STROKE.** `reportRunAbandoned` read *"every
statement after the REFUSED line was SKIPPED, not parsed"* — **false for half the cases**, and
falsified by this very fixture, where SP-1 and SP-2 both ran. A refusal *inside a define* breaks
the block and later statements are skipped; a refusal at *statement level* skips nothing and
silences dispatch. The line now claims only what is true of both.
**Grade:** CONFIRMED, three instruments plus a positive control on the `measureStopCaller` zero.

### F-76 — ✅ CLOSED 2026-09-17 — the abandonment is named; the boundary is unreachable BY DESIGN, not missing
**⚠ THE ROW'S ORIGINAL "DONE WHEN" OFFERED TWO CURES AND MEASUREMENT REMOVED ONE OF THEM.** It
said *"the expression path has a boundary too, **or** it is ruled that a define-time expression
refusal should be terminal."* The first is not a line of code — it is a change to parse
semantics — because **`aCTionDefinE` never runs at all on that path.**

**MEASURED 2026-09-17 with a temporary probe at `aCTionDefinE`'s tail, printing the tag and the
flag unconditionally:**

| refusal raised from | `aCTionDefinE` tail line for the bad field |
|---|---|
| a **rule action** (`argRetiredT`'s `arBad`) | `PROBE ... tag=arBad refused=1` → reported → **cleared** → `arAfter` continues |
| an **expression** (`abBad = abRoot.*abNope`) | **no tail line at all** — the match fails before the action fires |

**So the boundary is not MISSED on that path, it is STRUCTURALLY UNREACHABLE**, and the two things
that clear the flag — `runAction`'s refusalArm and `refusalBoundary` — both sit behind it. Nothing
clears it, the break walks outward through `aCTionBlocK`'s refusalArm, and the file dies.

**WHAT LANDED: the silence, not the behaviour.** `reportRunAbandoned`, called from `groups.twk`'s
`main` immediately after `boot.parse(0)` — the outermost boundary and the only place that knows
the run is over. **Being terminal is defensible; being terminal without saying so is not.**
⚠ **Whether that path SHOULD be terminal is still unruled and is deliberately unchanged.**

**⚠ IT NEEDED THE OUT-OF-REPO MIRROR, unlike the F-72 sibling.** `groups.twk` includes
`groups.ext`, a different include chain, so the extern is declared there too — support repo,
committed in the same pass per the 2026-08-25 rule.

**COVERAGE — `incant/pop/abandonT`, new, five rows.** It **truncates by design and has no
reachable `stop()`**; safe under H5 because a truncating run is not a hanging one. ⚠ **Its
sentinel is the `ABANDONED` line itself**, which is stronger than a print: `main` emits it after
the parse returns, so it is unreachable except through the end of the run and a truncation cannot
fake it. AB-1 is pinned as a **count of exactly 1** because *"the second marker did not run"* is
an absence.
**H7 control:** removing the call reddens **AB-3 alone**. ⚠ **And the control exposed a vacuity
in the discriminator row** — argRetiredT's `ABANDONED == 0` stays **green** with the reporter
gone, because nothing prints it anywhere. **Its non-zero sibling is AB-3; the pair discriminates
and neither half does.** That is written into `pop.sh` beside the row.
**Grade:** CONFIRMED, with a positive control on both sides.

### F-75 — `opDot`'s `if !argument` carries two meanings, and one of them is a lie
**LATENT, NOT TOUCHED — banked on Tony's ruling of 2026-09-17.** One slot, one meaning.
**What:** `opDot`'s head reads `if !argument` and takes it to mean *"no right operand was
WRITTEN"* — a **parse** fact — and fires the `lastREF` fixup, `argument = target;
target = lastREF.group`. It also means *"a right operand WAS written and evaluated to null"* — a
**value** fact. One test, two eras.
**What it already cost:** the whole of F-72. `*b` on a non-group field yields null by the 09-05
star ruling, so `a.*b` reached opDot as a null right operand, the fixup fired, and the expression
silently became `.a` — which is why `DOTOPERANDS` read `left=right=a` and why F-72's first reading
concluded, wrongly, that no dot had formed. **The refusal had to be sited in `interpretXP`
precisely because by the time opDot can ask, it has destroyed the evidence.**
**The cure is a second channel, never a cleverer test** — the parser knows whether a right operand
was written and opDot does not, so that fact has to travel rather than be inferred from a value.
**Done when:** a leading dot is identifiable without consulting the right operand's value.
**Grade:** CONFIRMED — the mechanism is read and its cost is measured. **Owner:** unassigned.
**Size:** unknown; it touches every leading-dot spelling, which `dotChainT` DC-7 and DC-8 pin.

### F-74 — `parseAction`'s `ownSlot` comment describes a mechanism that was measured wrong and reverted
**What:** `Generate.rtn:42-47` still reads *"setParseWalk captures the action into actionMethod at
its HEAD, before that overwrite, so the slot is already correct here and nothing upstream moves."*
**It does not.** `9785324` (2026-09-15, *"the walk stops writing actionMethod"*) removed that
capture, and the same file says so eleven lines down at `actionMethodRemoved` — *"THE WALK WRITES
gMethod AND parseMethod, AND NOTHING ELSE."*
**Evidence:** census of every `actionMethod` writer in `*.twk`/`*.rtn`, 2026-09-17 — the writers are
`fireLabelMethod` (`GroupItem.twk:594`, lazily from `builtinActoR`), `GroupRules.mm:1368` and
`ruleActions.rtn:1070`, both clears. `setParseWalk` is not among them. `9785324`'s own body records
why the capture was removed: measured on `NamE`, visit 1 wrote NULL over the real action and visits
2 and 3 copied the ENTRY into the ACTION slot.
**Why it matters more than an ordinary stale comment:** it is the exact comment a reader lands on
while asking *"how does a rule that already has an action get a generated parse"*, and it tells them
the problem is already solved. **Grade:** CONFIRMED — two sites read, one commit body read.
**Done when:** the comment states the lazy fill through `builtinActoR` and names `fireLabelMethod`
as the writer. **Owner:** unassigned. **Size:** one comment.

### F-73 — eight forms still call `initFORMs`, and the target shape is define-only, not a substitution
**Owner:** Tony — scheduled with the forms, not before. Clay has a recon in flight on the same
population; this row is its oracle, not a competing count.

**⚠ THE COUNT IN THIS ROW'S FIRST TWO VERSIONS WAS WRONG: EIGHT CALL SITES, NOT NINE.**
`IncantForms/Windows/tabs` carries a **prose mention in its dead region**, not a call, and a
`grep -rn initFORMs` counts the two the same. Corrected by matching the call
(`^\s*initFORMs();`) rather than the name. H9 exactly — a count is a value, and a wrong one
arrives wearing the shape of a right one. The eight are `simple`, `sheet`, `fit`, `cards`,
`toggles`, `scroll`, `keyStroke`, `descriptions`, all at line 5, all in `IncantForms/Windows/`.

**⚠ AND THE TARGET IS NOT THE SUBSTITUTION THIS ROW FIRST PRESCRIBED. Tony, 2026-09-17: FORMS WILL
BE DEFINE-ONLY — NO ACTIONS — WITH `bail()` AND PROSE BELOW IT.** `bail()` was written for exactly
this and only just landed, which is why no form has the shape yet. So the two `search` lines are an
**interim spelling**, correct for a form being kept alive today and wrong as a destination: the
whole preamble leaves the form file rather than being rewritten inside it. **Do not build the
substitution across eight files and call it done.**

**THE REFERENCE SHAPE ALREADY EXISTS IN THE TREE — `IncantForms/Windows/tree`.** No `Start()`, no
`include()`, no `search`, no `initFORMs`: a comment block, then `register(dESCRIPTIONs); define …`,
then `bail()` at line 56 with prose below. `IncantForms/Windows/wraplist` is the other `bail()`
file and is part-way there — it still carries an `include()`, on an absolute path.

**CENSUS, 2026-09-17, 88 files under `IncantForms/` excluding `WorkingOn/`:**

| | count | files |
|---|---|---|
| `bail()` — the target shape | **2** | `Windows/tree` (complete), `Windows/wraplist` (partial) |
| `stop()` + `initFORMs()` | **8** | the eight above |
| `stop()` only, already scrubbed | 1 | `Windows/tabs` |
| ⚠ **two `stop()` calls** | 1 | `BackupXML/oneTest` — **rule H2's exact failure**: the second silently deletes everything between |
| neither | 76 | |

**WHAT `changeDatA` COST AND WHAT IT DID NOT — measured three arms, same binary, same file
(`Windows/simple`), one variable each:**

| `initFORMs`' three lines | state today |
|---|---|
| `changeDatA();` | **DEAD, and Tony is right.** `DelimText` moved to the FRONT of `DatA` in `incant/grammar` + `GroupMain.twk`, so the `(…#)` literal needs no runtime grammar change. `changeDatA` no longer exists anywhere in `incant/` |
| `search reset stack Grokking;` | **still load-bearing today** |
| `search UnitTests Utilities list;` | **still load-bearing today** |

| arm | result |
|---|---|
| `initFORMs();` as written | search list `Grokking Generating bcOPs`, **no output, exit 0** |
| line 5 **deleted outright** | identical — **no output, exit 0** |
| line 5 → the two `search` lines | parses to `simple across styleTest height=212 width=250 …` plus five members |

⚠ **ARM 2 IS THE ONE TO KEEP WHATEVER SHAPE WINS: A FORM SCRUBBED BY DELETION IS
INDISTINGUISHABLE FROM AN UNSCRUBBED ONE.** Both dark, both exit 0 — a failed statement drops every
statement after it, emits no `stop:` line and still returns 0. **A correctly converted form PRODUCES
OUTPUT**, and that is the per-file check, one run each. ⚠ **`formsPop` cannot do it: 14 PASSED on
every arm above**, because it drives its own `displayFill` fixture rather than these files. No
instrument on the H12 checklist reads them.

**Corroboration worth having: `tabs` reached the interim shape independently.** Its `search` lines
are inline at 5-6, it runs, it produces output. Its dead-region prose still describes the
`initFORMs()` it does not call — stale, and worth scrubbing when the file is touched.

**Done when:** the eight are converted to the define-only shape `Windows/tree` demonstrates, each
run once to see it produce output; `tabs`' stale prose goes with them; `BackupXML/oneTest`'s second
`stop()` is ruled on. `docs/forms.md` (retired 2026-11-11, git c3180398) §1 is rewritten in that stroke — it still documents
`changeDatA()` as live and cites `utilities:233` for it, now dangling.
**Grade:** CONFIRMED — three arms, and a census matched on the call rather than the name.
**Size:** eight files, plus whatever the preamble's new home costs.

### F-71 — ⚠⚠ **HEADLINE WITHDRAWN 2026-09-16. `*x.flagName` IS CORRECT; THE FIXTURE'S CONTROL COMPARES THE WRONG PAIR.**
**The withdrawal, measured by `addrOf` chain:**

| node | field | body |
|---|---|---|
| `sfSrc`, the original | #1 | **#2** |
| the bag copy `sfBag["sfSrc"]` | #3 | **#2** |
| `sfFace`, the `<-` holder | #4 | #5 |
| **`*sfFace`** | **#3** | **#2** |

`*sfFace` lands on the **bag copy** — exactly what `<-` took, so **the star is right** — and the bag
copy **shares body #2 with the original**, because `sfBag +% sfSrc` attached a copy over the same
body. The flag therefore crosses **lawfully** and **SF-2 = 1 is the correct answer.**
⚠ **SF-0, the control that exists to establish this, compares `addrOf(sfSrc)` against
`addrOf(sfFace)` — the original against the HOLDER (#1/#2 vs #4/#5) — not against the FACE
(#3/#2).** It is asking rule H13's question 1, *"is this the same thing reached through a
carrier?"*, which reads the **body** column; read correctly it says #2 both sides. **The wrong pair
is how the prediction got made.** SF-0 is owed a rewrite and the predictions a re-registration
against the corrected control; **that is what is left of this row.**

⚠ **AND WHAT REMAINS IS NOT A DEFECT EITHER — IT IS A RULING THAT WAS ALREADY MADE AND ALREADY
BUILT.** `*x` on a plain field yielding nothing (SF-4, SF-6) is **THE STAR RULING, Tony,
2026-09-05**, recorded at `Instruct.opDeref.starRuling` and implemented on both halves: `opDeref`
returns **null, deliberately and without refusing**, and the CONSUMER refuses by name —
`aCTionIterate`'s `nullAfterStar` arm says *"iterate: the source is nothing -- a star on a field
that holds no group yields null"*. The comment records the cost of getting it the other way round:
*"f31's spin was diagnosed for a day as a star problem because the star was the thing shouting."*
**So SF-4 and SF-6 are the language behaving as ruled, and the rows should be re-pinned to say so
rather than treated as broken.**

### F-71 (original entry, kept — the measurement stands, the headline did not)
**What:** the acceptance for item 6 stroke 1 was `starFlagT` SF-2 → 0, SF-4 → 0, SF-6 → 1. **None of
the three moved**, and the measurement says why: they never enter the mechanism that was changed.
Each is a SINGLE `dot-COMPOSED` term carrying its star as the term's own unary, so `handleDot`'s
`starDotRotation` — built 2026-09-07 — already applies and `interpretXP`'s juxtaposition is never
reached. **The chain fold cannot move these rows and neither could any other fold.**
**What the star actually does, measured on one run:**

| spelling | reads |
|---|---|
| `source.noPrinT` | **1** — correct |
| `*source.noPrinT` | **nothing** — a tag echo |
| `clean.noPrinT` | **0** — correct |
| `*clean.noPrinT` | **nothing** — a tag echo |
| `*face.noPrinT` | **1** — and `DOTOPERANDS` reads `left=spSrc`, the SOURCE |

So on a plain field the star yields **no value at all**, and on a `<-` holder it reaches **past the
face to the original** — even though `addrOf` shows the two carry **different bodies** (`#2` vs
`#4`), which is `starFlagT`'s own SF-0 control saying a flag must not cross between them.
⚠ **THE PREDICTION FAILED, AND IT IS NOT VOIDED: SF-1, SF-3 and SF-5 DID NOT MOVE** (0, 0, 1), so
the fixture's read machinery was untouched and this is a genuine negative result rather than an
uninterpretable one.
**Done when:** `*x` on a non-holder yields `x` rather than nothing, and `*holder` yields what the
holder holds rather than what that was copied from — then SF-2/4/6 are re-measured against the
pre-registered flip. **Grade:** OPEN, and it is the real blocker the acceptance was aimed at.
**Owner:** unassigned. **Size:** unknown; the two behaviours may be one defect or two.

### F-70 — `dumpContents(GroupFields)` exits 139 with zero output
**What:** latent, found 2026-09-16 while building a registry census for the `incant/setup`
recompose. `dumpContents` prints a header line carrying the registry's length and then its members;
it does this for `cOMMANDs`, `Operators`, `bcOPs`, `pROPERTIEs`, `UnaryOPS`, `Modifiers`,
`Keywords` and `fILEs`. On `GroupFields` it **exits 139 with zero bytes of output** — no header, no
partial dump, nothing on stderr.
**Where:** `dumpContents` / `dumpField` in `GroupItem.twk`; the subject is the `GroupFields`
registry as built in `incant/setup`, whose 47 entries are the incant-visible names for C++
GroupItem fields (`taG=1`, `parenT=2`, …), several of which carry no number at all.
**Evidence:** on a **clean, untouched tree** — the eight siblings above all printed correctly in the
same harness, in the same run order, so it is this registry and not the verb. Reproduced either
side of the setup recompose and either side of a rebuild.
⚠ **WHY IT IS WORTH A ROW RATHER THAN A SHRUG: A CENSUS INSTRUMENT THAT CANNOT SAY "I COULD NOT
COUNT THIS" IS THE PROBLEM, NOT THE MISSING COUNT.** Zero output at 139 is indistinguishable from
"the harness never ran that line", which is the missing-helper family this project has paid for
three times. The setup census worked around it by finding the header **by name** and printing
`NO HEADER FOUND`, so the gap is visible in the output — but that is the harness compensating for
an instrument that lies, which is exactly the shape rule H1 exists to forbid.
**Done when:** `dumpContents(GroupFields)` either prints its header and members, or refuses by name.
**Grade:** OPEN — not diagnosed, and **not chased**: it blocks nothing today.
**Owner:** unassigned. **Size:** unknown; one `lldb` run against the fixture would probably name it.

### F-69 — removing `deleteAt`'s `else` miss arm takes the whole run to exit 139
**What:** latent, and found as an H7 negative control rather than as a symptom, 2026-09-16.
`deleteAt` in `incant/directives` is
```
    if *fromThis IN source;
        source -= *fromThis;
    else    print "Did not find" fromThis "in source":;
```
Dropping the `else` line and leaving the rest untouched makes `incant/pop/dirT` **exit 139 with
none of its three deleteAt values printed**. The `else` is doing something structural, not merely
reporting.
**Where:** `incant/directives`, `deleteAt`. The same shape is in `replaceAt` two definitions down
and has never been tested without its `else`.
**Evidence:** one alarmed run of the single fixture, control applied and reverted, `incant/directives`
restored byte-identical (md5 `bc2adbe664cbd0c1073c009194f84ffd`). The second control in the same
stroke — removing the *removal line* and keeping the `else` — exits **0** and moves exactly the two
rows it should, so the crash is specific to the missing arm and not to editing the action at all.
**Grade:** ⚠ **CANDIDATE, NOT DIAGNOSED.** Possibly bear-trap #32's dangling-arm family, where kant
and tok disagree about which `if`/`else` shapes are legal and the failure names the wrong thing. It
is a guess with nothing measured behind it and is recorded as one.
**Done when:** the cause is named, or the shape is shown to be a language rule and written into #32.
**Owner:** unassigned. **Size:** unknown — one bisect to find out whether it is even the `else`.
⚠ **NOT ON ANYBODY'S PATH:** no live code removes that arm. This is banked because the control was
already paid for, not because anything is blocked.

### F-64 — `REFUSED ... [line N]` IS NOT A SOURCE LINE, AND IT MOVES BY AN AMOUNT NOBODY CAN PREDICT
**What:** the refusal diagnostic's bracketed line number tracks edits *above* the refusal site but
is **not** the source line of anything, and the amount it moves is not the number of lines added.
**Where:** whatever prints `REFUSED <term> -- iterate: the source has no list [line N]`; surfaced
in `IncantForms/WorkingOn/parser`, whose standing (pre-existing) refusal is `REFUSED search`.
**Evidence, four runs, one file, deterministic three times each:**

| edit | reported |
|---|---|
| none (baseline) — the driver is at source line **81** | `[line 22]` |
| 10 blank lines at the **top** | `[line 32]` — +10 |
| 10 blank lines **before `debug;`** (line 79) | `[line 32]` — +10 |
| 10 blank lines at the **bottom**, below `stop()` | `[line 22]` — unmoved |
| the 2026-09-15 bottom-selector edit, **15 lines added above the driver** | `[line 26]` — **+4** |

⚠ **THE LAST ROW IS THE DEFECT.** Blank lines give +1 each, so the counter is positional and
file-relative — but a real edit of fifteen lines moved it four. So it counts *something* above the
site and it is not lines, not statements the reader can see, and not a constant offset either:
the gap from the driver's own line went **59 → 70** across that one edit.
**Why it matters:** it is a **position report that cannot be used to find a position**, which is
worse than no number — a reader will open the file at line 26 and find an unrelated statement, as
happened here. Same family as bear-trap #36 (a backtrace names the line that died, not the line
that read null), except #36 is off by one and this is off by an unknown amount.
**Done when:** either the number is made to name the refusal's real source line, or the bracket is
dropped so nothing implies it does.
**Owner:** unassigned. Captured 2026-09-15 while editing `parser`; **not chased** — the refusal
itself is pre-existing and unchanged, and that edit's stdout was byte-identical across it.
**Seen again 2026-12-01 (SEQ 817, read-only, not chased), and one cause measured:** a leading block comment
counts as ONE line whatever its length. The same seven-line file refusing at its line 5 reads `[line 5]`;
with an eight-line `/* */` comment put above it the refusal is at file line 13 and reads `[line 6]`.
`IncantForms/Windows/IBkant` (eight-line header) reads `[line 9]` for its line 16: Tony opened it at 9
and found `registry(fILEs);`. Whether a comment lower in a file does the same was not run.

### F-62 — ✅ **CLOSED 2026-09-14** — redirect span narrowed so no refusing call sits inside it
**Closed by:** stroke 9. `setParse(argument)` now runs BEFORE `printTO(codeBuffer)` opens the
span. ⚠ **The obvious fix was measured and killed first:** making setParse's `no rStuff` case
return silently (the same shape as stroke 8's re-entry ruling) takes trigDO to **exit 139** -- that
refusal is load-bearing, it stops the walk descending into something that then crashes. So the
call moves out of the span rather than the refusal being silenced.
**Measured:** trigDO stdout 2 → 6 lines, sentinel present, exit 0, fleet 274 → 275.
*Original row follows for the trail.*

#### F-62 (original) — `generateParse` leaks its output redirect
**Gloss:** printTO restored only when nothing refuses. **Severity: WRONG.** **Owner: Tony.**
**Entered 2026-09-14 by ruling. Fix is restore-on-every-exit; its own stroke, after 7.**
**Where:** `incant/pop/trigDO` `generateParse` — `printTO(codeBuffer)` at line 17, `printTO(0)` at
line 47 (the success path) and line 22 (the early-return arm). No restore on any other exit.
**What:** a refusal is terminal for the ACTION, so anything that refuses between 17 and 47 leaves
stdout pointed at `codeBuffer` **for the rest of the run**. Measured on trigDO with the streams
split: **stdout = 2 lines, stderr = 201**. `compile(DO)`'s own `compile succeeded` line is absent
*although compile ran* — it went into the buffer. The run looks truncated and is not.
⚠ **What refuses is normal, not exceptional:** `setParse`'s re-entry guard. Hit counts on one
trigDO run — `setParse` **1**, `clearWalked` **1**, `setParseWalk` **207**, re-entry refusals
**52**. A shared node in a DAG grammar is *expected* to be reached twice; the guard is right to
stop, but `refuse()` raises `ruler.refused` and that aborts the calling incant action.
**Done when:** the redirect is restored on every exit from `generateParse`. ⚠ **And note the wider
question this exposes, which is not trigDO's:** a loud refusal on a routine condition aborts its
caller. Any incant action that brackets state across a `setParse` call has this shape.

### F-63 — ✅ **CLOSED 2026-09-14** — it was collateral, and stroke 9 removed it
**Closed by:** stroke 9 narrowing generateParse's redirect span. With the leak gone the parse
failure went with it: `RunRulE: expected a method not cerr` count **1 → 0**, trigDO's sentinel
prints, exit 0. The prediction in this row -- *"it may go with F-62"* -- held.
*Original row follows for the trail.*

#### F-63 (original) — `RunRulE: expected a method not cerr`
**Gloss:** a good line refused for a bad neighbour. **Severity: WRONG.** **Owner: Tony.**
**Entered 2026-09-14 by ruling; read-only, no repair.**
**Where:** `incant/pop/trigDO` line 87 —
`cerr "=== ARM 1: GOOD INPUT -- expect chainTrue=1 yielded=1 mintedLen=2 ===":;`
**What:** the parser takes `cerr` for a method call, refuses, and — per CLAUDE.md's documented
silent-truncation signature — **drops every statement after it**: both arms, the `TRIG SENTINEL`
line and `stop()`, at exit 0. That is the whole reason trigDO's sentinel row is red; the sentinel
is not missed, it is never executed.
⚠ **THE LINE IS INNOCENT, AND THIS IS THE MEASURED PART.** A control with the same preamble and
the **byte-identical** `cerr` statement, minus the `generateParse(DO)`/`compile(DO)` above it,
parses and prints clean at exit 0. So nothing on line 87 is a method call and nothing about it is
malformed — it is **collateral of the state left by the aborted `generateParse(DO)`** (F-62),
which returns with DO half-built: `setParse` has classified it and its terms, but no `CodE` was
attached and `hasNewParsE` was never set.
**Done when:** F-62 is fixed and this is re-measured — it may go with it. If it does not, the
question is why a half-built `WardeD` alternative stops `cerr` matching `CerR`.

### F-61 — ✅ **CLOSED 2026-09-15** — `setParseAction` is the writer, and the fallback is gone
**Gloss:** the action slot is filled late, by a guess. **Severity: LATENT / design.**
**Owner: Tony.** **Entered 2026-09-14 by ruling; not now.**
**What:** under the three-slot ruling (gMethod = ENTRY, `rStuff->parseMethod` = LEAF,
`rStuff->actionMethod` = ACTION), the parseACTION road publishes **no `builtinActoR`**, so nothing
writes `actionMethod` when the rule is installed. It is filled later and opportunistically by
`testAction`'s fallback (`RuleStuff.twk`), which copies `gMethod`.
**Why that is fragile, measured:** `gMethod` is the ENTRY and `setParseWalk` overwrites it. Run on
`incant/pop/trigDO`, the fallback fires on `PRINTing` **three times** — twice capturing
`processFlags`, the real action, and the **third time capturing `parseAction`**, after the
overwrite. `parseAction` then called itself until the stack was gone.
⚠ **And it cannot simply be deleted: it is also the PRIMARY writer.** Removing it outright took
the fleet **273 → 13 green**. It is one line doing two jobs, and which job it does depends only on
whether `setParseWalk` has run yet.
**Interim containment (stroke 6b, measured, not landed):** gate the fallback on `&& !hasNewParse`
— that flag is raised exactly when `setParseWalk` installs, so it reads as *"the entry slot is now
claimed"*. With it, trigDO stops crashing (139 → exit 0) and the fleet goes 273 → 274 with nothing
newly red. Banked as `stroke6b.patch`.
**Done when:** a writer exists at install time for the parseACTION road — the same job
`builtinActoR` does for the dlsym and `ruleMethod=` roads — after which the fallback is dead and
can be removed with the fleet unmoved.

⚠⚠ **CLOSED 2026-09-15 BY `setParseAction`, THE ONE WRITER ON BOTH ROADS.** It raises
`parseACTION`, installs the method as the LEAF in `rStuff->parseMethod` undisguised, and raises
`hasNewParse`. `setRuleAction`'s `parseAction` arm calls it (the `incant/grammar` road);
GroupMain's three bare `parseACTION = true` assignments became three calls (the bootstrap road).
`testAction`'s fallback is **removed**, replaced by *installed ⇒ call the leaf*.
**Certified:** fleet **299 unmoved row for row**, canary **329**, trigDO exit 0, `GroupItem.h`
carries `setActions` and `setParseAction`, alphaLint `104 methods, in order`.
⚠ **AND THE ARM IS NOT DEAD, WHICH IS THE ROW THAT MATTERS:** the replacement fires **63 times
across exactly the four** — `DEFINing` 22, `CodeBody` 17, `MEMBERs` 13, `PRINTing` 11. It is doing
all the work the fallback did, so "nothing broke" is not luck.
⚠ `ensureRStuff()` is used rather than a guarded read, because `MEMBERs` has no `rStuff` at its
definition site and a writer that silently skips one of its three callers is half a writer.

**THE TWO FAILED ATTEMPTS ARE KEPT BELOW**, because between them they name where the writer does
NOT go.

⚠⚠ **THE DEFINITION-TIME WRITER WAS BUILT 2026-09-15 UNDER RULING AND IS NOT LANDED — IT TOOK THE
FLEET 299 → 27.** Built exactly as ruled: the rule's own method installed **undisguised** into
`rStuff->parseMethod` at definition on both roads (`setActionMethod` for the GroupMain rules,
`setRuleAction`'s `parseAction` arm for the `incant/grammar` ones), `hasNewParse` raised there, and
`testAction`'s fallback **removed** in favour of *"installed ⇒ call the leaf"*.

**The collapse is total and immediate:** `oneTest` dies on its FIRST statement —
`RunRulE: expected a method not include` — and trigDO returns to 139.

⚠ **THE CAUSE IS AN INTERACTION WITH THE SAME DAY'S OTHER RULING, AND IT IS THE INTERESTING PART.**
`setParseWalk` now returns immediately on any rStuff carrying `hasNewParse` (the propagation guard,
landed in `9785324`). Raising that flag at **definition** therefore means the walk **never enters a
parseACTION rule at all — and so never descends into its children.** Whole subtrees lose their
parseMethods. The two rulings are individually sound and compose into a walk that skips most of the
grammar: *installed* now means two different things — *"this node is done"* and *"this node and
everything under it is done"* — and only the first is true.

**What that does NOT settle:** whether the writer belongs at definition at all. It may simply need
the flag raised somewhere the walk still descends, or a second mark that distinguishes *node
installed* from *subtree installed*. Unmeasured; nobody has tried it.

**Also measured before the attempt, and it stands:** with the fallback still in place the fires are
**7 across 4 rules — `PRINTing` 3, `DEFINing` 2, `CodeBody` 1, `MEMBERs` 1.** That is F-61's live
scope. Reverted; tree at fleet 299, canary 329, trigDO exit 0.

### F-60 (`parseRule carries NO parked actions` under the 4b patch) — a VARIANT regression, not a standing defect
**Gloss:** the parked-action census empties under the slot split. **Severity: BLOCKS the stroke.**
**Owner: Tony.** **Entered 2026-09-14 by ruling.**
⚠ **Read the classification first, because the row is easy to mis-file.** This check is **GREEN on
the sealed tree** — `parseClass` reports `parseRule carries 1 parked actions`. It goes red **only**
when `stroke4b.patch` is applied, and it did so under every variant tried (4b as dispatched, 4b
with the loop-dispatch correction, 4b with `currentMETHOD` as the re-resolve source, 4b with
`exitFromParse`'s repair restored). So there is nothing to fix on the sealed tree; this is a
property the eventual landing must not reproduce.
**Where:** `genLadder/pop.sh` anti-vacuity row, reading `PA act=parked` under `PC parseRule` from
`incant/pop/parseClass`.
**History, because it is the tell:** the same row went red under stroke 2's per-PROCESS
`parseWalked` mark and was recovered by stroke 2b's per-WALK mark. It is sensitive to how many
times `setParseWalk` classifies a node, which is the same axis the slot split moves.
**Done when:** whatever lands for the lastRule/slot split leaves this row green, or the row is
re-pinned with a sentence saying why zero parked actions is now correct.

### F-59 (baked `rule[n]` shifts under a noPrint attribute) — LATENT, on the live road
**Gloss:** a decoration moves every index below it. **Severity: LATENT CORRECTNESS.**
**Owner: Tony.** **Entered 2026-09-14 by ruling; NO repair.**
**Where:** `ruleActions.rtn:159-160` (`aCTionCodE`: `lefty = rule[1], righty = rule[2]`) and
`RuleStuff.twk:944-1092` (seven hand-pasted `parseJSON*` methods baking `rule[1..5]`).
**What:** `GroupItem::get(int)` walks `firstInList` by raw position and **does not skip noPrint**.
So any new noPrint attribute that lands in a slot shifts every baked index below it — silently, at
run time, with nothing to catch it. The compiler cannot see it; these are literal integers.
**Measured 2026-09-14:** `genParse.rtn:589` is the only place an `at` value is *emitted* as a baked
`rule[index]`, so the generator side is one site. The sites above are **hand-written and not
regenerated**, which is what makes them the exposure. `planRule`'s own walk
(`while term = rule[i]`) skips noPrint terms from the PLAN but not from the INDEX, which is the
same fact seen from the generator side and is what moved `census.target` (`at=1` → `at=2` on
NewGroup's `CALL TraiT`, after `builtinActoR` took slot [1]).
**Not yet bitten, and this is the discriminator:** neither `CodE` nor any `JSON*` rule appears in
the `builtinActoR` audit in `genLadder/oneTest.base`, so none of them gained an attribute. That is
also why `jsonTest` stayed byte-identical through the builtinActoR relocation.
**Done when:** either the hand-baked sites stop using positional access, or `get(int)` grows a
noPrint-skipping sibling that baked indices use — **or** a rule is adopted that no noPrint
decoration may occupy a slot below a baked index, with a check that can fail.
**Watch:** the day `CodE` or a `JSON*` rule gains any noPrint attribute, this becomes live.

### F-58 — ✅ **CLOSED 2026-09-14** (`hasTraitS` back to 1) — the connective remedy had regressed
**Closed by:** stroke 5. Both `setActionMethod` arms now mint with `new()`, set `noPrint`, and
**then** call `addAttribute` — because `addAttribute` reads `grup.noPrint` **at the instant of
adding** to decide `hasTraits`, so marking after is always too late. ⚠ **Only ONE of the two
halves was restored, by ruling:** `updateContentFlags` stays **out** of `setParseWalk` (Tony,
2026-09-14 — it exists to propagate listener-driven flag changes, and `setParseWalk`'s own writes
are not that). The reorder alone carries it.
**Verified:** `StatemenT hasAttributeS 1 hasTraitS 0`, with the `BlocK` control still at `1 1` so
`hasTraits` is not simply dead. Fleet 272 → 273, nothing newly red. designDocs
`connectiveDiscriminant` `solution` corrected to record the regression and this third landing.
*Original row follows for the trail.*

**Gloss:** decoration marked after it lands. **Severity: CORRECTNESS (not a crash).**
**Owner: Tony.** **Entered 2026-09-14 by ruling; NO repair attempted.**
**Where:** `GroupItem.twk` `setActionMethod`; `Generate.rtn` `setParseWalk`.
**What:** fleet row `connectiveT: the remedied row MOVED` reads
`rule StatemenT hasAttributeS 1 hasTraitS 1`, where `1 0` is the remedy and `1 1` is the
2026-08-26 defect. `connectiveT`'s own companion control is still green
(`BlocK hit control still reads 1 1`), so `hasTraits` is not simply dead.
**Cause, read from source rather than inferred — BOTH halves of the remedy are gone:**
1. The designDocs `connectiveDiscriminant` record's second mechanism was *"setParse adds each
   decoration attribute BEFORE marking it noPrint, so `addAttribute` — the flag writer — cannot
   see that decoration is decoration at the one instant it looks."* `setActionMethod` now does
   exactly that: `addString("builtinActoR")` first, `builtinActoR.noPrint = true` second.
2. The 2026-08-27 half was *"setParse calls `field.updateContentFlags()` once after both
   decoration attributes are fully formed — a rebuild at exit rather than a reorder."* The
   current `setParseWalk` contains **no `updateContentFlags` call**, and no longer mints
   `builtinParsE` at all (its writer was `Generate.rtn:414` at `1947e59`; it is absent now).
⚠ **Clod's stroke-1 arm in `setActionMethod` copies the same add-then-mark order** and so is part
of the present population, not merely a bystander.
**Consequence beyond this row:** the connective is emitted as a conjunction where an alternation
is meant — a WRONG parse, not an unbounded one, so it survives every instrument the parse work is
using. That is the reason the original record argued it deserved its own row.
**Done when:** `connectiveT` reads `hasTraitS 0` again with its `BlocK` control still at `1 1`,
and the fix names which half (order, rebuild-at-exit, or both) it restores.
**Related:** designDocs `connectiveDiscriminant` (status `remedy` — ⚠ that status is now false),
`artifactSkip artifact builtinParsE is NOT` (same missing writer), bear-traps #26, #28.

### F-56 (`fireNewParse` wired to nothing) — built, complete, and reached by no caller anywhere
**Gloss:** the artifact arm nobody calls. **Severity: LATENT.** **Owner: Tony (Option B).**
**Where:** `Commands.rtn`, `extern GroupItem fireNewParse(GroupItem rule)`.
**What:** Option B's artifact-firing arm. It has **zero call sites, zero function-pointer bindings
and no `incant/setup` registration**, measured 2026-09-04 over the whole `InProcess` tree plus
`~/data/support` — 2500 files. It is the only method in the cleanup census with a genuine zero on
every channel: `writeTempFile` at least has a command registration, `resolveList` at least has a
commented-out call site.
**Best guess:** pending wiring, not dead code. The body is complete — it forks ARTIFACT arm versus
CODE arm on `hasNewParsE` and refuses loudly on wreckage — which is not the shape of something
abandoned. **NOT a retirement candidate on that reading**, which is why it is a row here and not a
stroke in the cleanup arc.
**Done when:** either the caller lands, or Tony rules it dead and it retires with a run that would
have reached it.

### F-57 — ✅ **CLOSED 2026-09-04** — `TOK.xcodeproj` is now a repository of its own
**Gloss:** the project file nobody tracks. **Closed by:** cleanup arc stroke 12,
`github.com/TAnthonyAllen/TOK` at `644fe89`, **PRIVATE** — the two sibling repos are public
and one command flips it, but publishing is the irreversible direction and that call is Tony's.

**What it was.** `git rev-parse --show-toplevel` from `InProcess/` reported *not a repository,
and no parent is one*, so the Xcode project that builds `~/bin/incant` was tracked by nothing.
Bear-trap #11's family and one degree worse: `groups.ext` at least lives in the `support` repo.
Surfaced when cleanup stroke 3 added four `measure.mm` entries to the Groups target and they
rode in no commit in either repo.

**What is tracked:** the project file, the workspace grouping, the schemes. Not the sources,
not build output, not the old arcs in that directory.

⚠ **AND THE ONE THING THE BRIEF GOT WRONG, worth keeping because it is the same shape as the
defect: "ignore xcuserdata" would have DROPPED `Groups.xcscheme`.** The scheme the documented
build command names is a **per-user** scheme — `xcshareddata` holds no files at all — so
ignoring `xcuserdata` wholesale produces a clone that cannot be built by the recipe, which is
exactly the failure the repo exists to end. The `.gitignore` tracks `*.xcscheme` and ignores
the churn it was actually aimed at: window state, bookmarks, breakpoints, the scheme-ordering
plist. Verified by rebuilding from the committed state.

**Still open, and it is the reason this row is worth re-reading rather than deleting:** the
repo does not make itself get committed. `groups.ext` needed a standing rule (bear-trap #11's
2026-08-25 mitigation) before it stopped drifting, and this file wants the same one — the
clean-kitchen pass now has a **third** repo to check, and nothing enforces that yet.

### F-51 (the Token print part) — a `Token`-shaped print part emits neither node nor scalar
**Gloss:** Token part emits nothing. **Severity: LATENT.** **Interpreted road: CORRECT.**
**Workaround: the interpreted road.** **Owner: Tony (jitter campaign).**
**Where:** `jitEmitters.rtn`, the `isMethod(pb->flags.instructType)` arm of the print-part walk.
**What:** eight degrades per `pointerT` run, `print operand part: method emitted no value` on
`Token`. After SEQ 142 the node channel is consulted first and the `uxp` parts clear; **the `Token`
parts emit neither a node nor a scalar**, so they degrade and print nothing. **Eight of `pointerT`'s
thirteen divergent jitted rows are this.**

### F-52 (`cerr` has no jit emitter) — the sink fires at emit time
**Gloss:** cerr unemitted. **Severity: LATENT.** **Interpreted road: CORRECT.**
**Workaround: the interpreted road.** **Owner: Tony (jitter campaign).**
**Where:** the `cerr` path under `jitting`. **What:** `cerr under jit -- no emitter, sink fires at
emit time`, **fourteen per `pointerT` run** — the largest single degrade population in the fixture
and **entirely unrelated to the star, to `opDot`, or to print-of-a-field.**
⚠ **IT IS WHY A BLANKET `degrade 0` WAS UNREACHABLE THERE**, and it will make any future
degrade-zero certificate on a `cerr`-carrying fixture unmeetable until it lands.

### ⚠ pointerT's JITTED ARM — PINNED EXPECTED-DIVERGENT, THIRTEEN ROWS, TWO NAMED MECHANISMS
Not a defect in `pointerT` and not chased. **The interpreted road is correct on all fourteen rows**;
the jitted arm diverges on thirteen, and every one is accounted for by **F-51 (8)** and **F-52 (14
degrades)**. The arm is **not carried in the committed fixture** — adding it would put a known-red
jitted road into a bare fleet row — so this is the record of the expectation.

### ⚠⚠ DOCTRINE (SEQ 143, Tony): **DEGRADE 0 IS NOT A CERTIFICATE ROW. A CERTIFICATE NAMES THE DEGRADES IT ALLOWS.**
SEQ 142's certificate asked for zero on a fixture where **fourteen of twenty-five degrades belonged
to an unemitted `cerr`** — unreachable by anything that stroke could do. **A blanket zero makes a
certificate unmeetable for reasons outside its own subject**, which is the same failure as pinning a
certificate to a *road* instead of to the *law*. Both were paid for in the same week.


### ⚠ SEQ 142 — opDot YIELDS THE NODE. THREE OF THE 25 CLEAR; pointerT IS **NOT** CERTIFIED
**Built, all three correct by the ruling and none of them enough:**
1. **`opDot` raises `gJitLastIsNode`** — a subscript yields a field, and the scalar it also unboxes
   is right for `noPrinT` and wrong for a field.
2. **`jitPrintArm` clears the NODE channel too.** The arm exists so *"THIS item emitted nothing"* is
   answerable rather than *"nobody ever did"*; once print consults `gJitResultNode`, a stale node
   from an earlier item would be taken and the arm's whole purpose defeated. **Both channels, one
   clearing.**
3. **The node check moved ABOVE the scalar degrade.** It already existed at
   `jitEmitters.rtn:2460` — *below* `if (!gJitResult) { degrade; continue; }` — so a method that
   emitted a node and no scalar **degraded before it could be reached.** That is the ruling's
   *"the scalar is not consulted by print"*, and it was one `continue` out of order.

| certificate row | result |
|---|---|
| `starT` six of six unmoved | ✅ both roads still `LEAF stB stC LEAF stE stF` |
| bare fleet byte-identical | ✅ 176 green, frontier 10 PASS, canary 332 |
| `pointerT` fourteen of fourteen | **13 still diverge** ❌ |
| degrade 0 under the flip | **25 → 22** ❌ |

**WHAT THE 25 WERE, as asked — and the answer changes what "degrade 0" can mean:**
```
14  cerr under jit -- no emitter, sink fires at emit time      on StatemenT
 8  print operand part: method emitted no value                on Token
 3  print operand part: method emitted no value                on uxp     <- CLEARED
```
⚠⚠ **FOURTEEN OF THE TWENTY-FIVE ARE `cerr`, WHICH HAS NO JIT EMITTER AT ALL.** They are unrelated
to F-50, to `opDot` and to print-of-a-field. **`degrade 0` on `pointerT` is unreachable while `cerr`
is unemitted**, by any change to the print seam — that is a separate, larger stroke.
The 3 `uxp` degrades cleared. The **8 on `Token`** did not, and that is where the remaining 13 rows
live.

⚠ **STOPPED RATHER THAN GROUND ON.** Three fixes, each right and each revealing another layer, is
the project's own grinding signal. **What is established and what is not:** the ruling is
implemented and `starT` holds; `pointerT`'s residue is a **`Token`-shaped print part** taking the
method arm and emitting neither node nor scalar, which is a fourth sub-case and not the one ruled.
**Reported rather than attempted a fourth time.**


### ✅ SEQ 140 STROKE 3 — THE FIVE FOLLOWERS STOP FOLLOWING. ZERO MOVED ROWS
`getCount`, `getDataType`, `getItem`, `getNumber`, `getObject` no longer recurse on `gGroup`. On a
holder each refuses by name — `ERROR <accessor> on <tag> -- holds a group; say *` — and returns the
empty value. **Transitive followers in the tree: 6 → 0.**
**Certificate: bare fleet BYTE-IDENTICAL, 176 green, frontier 10 PASS, canary 331. No row moved, so
nothing was owed a re-pin** — no fixture reaches those five through a holder today.

### ✅ F-50 — starT IS SIX OF SIX ON BOTH ROADS. THE KEY WAS THE **BODY**, NOT THE NODE
```
JITTED        LEAF  stB  stC  LEAF  stE  stF
INTERPRETED   LEAF  stB  stC  LEAF  stE  stF
RULED         LEAF  stB  stC  LEAF  stE  stF        degrade 0
```
**Built:** `jitPrintNodeRT` — a refusal by name on nothing, then a delegation to **`appendGroup`,
the interpreted walk's own call**. It re-implements nothing, because since SEQ 136 *"value if data,
tag if holder"* **is** `getText`, and `appendGroup` already goes through it.
**And the routing:** `jitEmitAssign`'s node branch records where the value went. It stores through
`assignFieldCore` into the **field**; the ordinary branch stores into a **jitSlot**, a register. At
emit time nothing on the node distinguishes them — both read `data=0, seeded=1` — so **the emitter
that decides records it**, and the print consults it. Scalar prints are untouched: a target whose
value went to its slot is not in the set.

⚠⚠ **THE KEY IS THE `groupBody`, NOT THE NODE, AND THAT COST TWO FAILED ATTEMPTS THAT WERE WORTH
IT.** Marking the assign's `target` and checking the print's `token` **did not fire** — and the
negative result is the finding: **the print's operand and the assign's target are DIFFERENT NODES
FOR THE SAME NAME.** Keyed on the shared `groupBody` it fires on all six. That is C18's *"two fields
over one body"* arriving in a third place, and any future emit-time marking has to be told.

⚠ **`pointerT` IS NOT CERTIFIED AND ITS ROWS ARE A DIFFERENT SUB-CASE.** 13 of 14 still diverge and
the degrade count under the flip reads **25**. Its rows print **subscript reads** — `ptBagL["ptSrc"]`
— not assignment targets, so nothing marks them field-resident and this fix does not reach them.
**The sub-case is `opDot` in print position**, and it is its own stroke: `opDot` publishes both a
node and a scalar, so which one a print should take is a ruling, not an inference.
**Bare fleet byte-identical**, 176 green, frontier 10 PASS, canary 332.

### F-50 (the jitted print reads slots) — the original entry, for the trail
**Gloss:** jitted print misses the field.
**This one finding covers both outstanding divergences.** A/D and `pointerT` are the same defect.

**THE A/D MEASUREMENT, as ordered — and it FALSIFIES the hypothesis it was sent to test.**
`gJitLastIsNode` is raised on **all six rows**, refusing star and succeeding star alike:
```
derefEmit operand=st1 isGroup=1   assign target=stA lastIsNode=1 hasNode=1
derefEmit operand=stLeaf isGroup=0  assign target=stF lastIsNode=1 hasNode=1
```
**So "fix it so a star's result is a node result whether it refused or reached a leaf" is already the
state** — there is nothing to fix there, and the A/D divergence has another cause.

**THE CAUSE, measured directly:**
```
ADPROBE stored into stA -> text now 'LEAF'      <- the core stored the RIGHT value
ADPROBE stored into stD -> text now 'LEAF'
jitted arm printed:  stA = 4     stD = 4        <- and the print did not read it
```
⚠ **`assignFieldCore` STORES CORRECTLY ON BOTH ROADS. THE JITTED PRINT IS NOT READING THE FIELD** —
it emits a scalar slot, and `4` is whatever that slot holds. **The assignment was never the defect.**

**AND `pointerT`'s SENTINEL CONFIRMS THE SAME SHAPE.** Case (ii), not (i): the sentinel fires
**twice**, so the arm **runs on both roads** — this is not #25 routing. Its jitted rows print **empty
for every field read** while `P0 both added = 1 1` — a **scalar** row — prints correctly.
⚠ **SCALARS PRINT, FIELDS DO NOT.** `starT`'s `4` and `pointerT`'s blanks are one defect seen twice:
the jitted print path handles a scalar and has nothing for a field.
**Not chased past the sentinel, as ordered.** ⚠ **And it means the six-of-six certificate cannot be
met by any change to the assign or the star** — both are already correct. It is the print.


### ⚠ SEQ 145 item 5 — THE `=` LIST-BEARING RHS, PRICED. **NOT BUILT. TONY'S RULING.**

⚠ **CONFIRMED UNCHANGED 2026-09-04 (C-159 item 6). No edit.** Half B still reads as parked and
still resolves *revisited after the flip closes* — the census (179 sites / 21 files), the four
options, and option 4 as the status quo the fleet is pinned to all stand as written. **Checked,
not assumed:** the row was read in full, and this line records the check so a later reader can
tell a confirmed disposition from a forgotten one.

**Measured 2026-09-03, bare build, canary 332, instrument reverted and the bare binary verified
live (`nm` and `strings` both 0).** Item 5 asked for `=` on a holder **or** a list-bearing RHS to
refuse by name, F-48's shape. **Those are two different populations and only one is unbuilt.**

**HALF A — a HOLDER on the right: ALREADY BUILT, nothing owed.** `assignFieldCore` refuses an
`isGROUP` source by name — `ERROR = on <target> -- holds a group; say *` — and both roads call it.
That is SEQ 139, above.

**HALF B — a LIST-BEARING but NOT `isGROUP` right-hand side: unbuilt, and this is the one Tony
raised from his own bench** (`arg = *argument` giving `arg` a copy of eight fields). It falls
through to `setContent`, whose `if item.groupList copyListFrom(item)` makes the copy.

**THE PRICE, censused across the whole `incant/` corpus by instrumenting `opAssign` directly —
NOT `setContent`, which has six callers of which only one is `=`:**

| | firings | files |
|---|---|---|
| **`ISGROUP`** — already refused by F-48 | **4** | 1 (`generating`, all four `tmp` ← `ExpressioN`) |
| **`LISTONLY`** — half B's real population | **179** | **21** |
| total | 183 | 21 |

`spellScratch` 80 · `generating` 34 · **`jsonTest` 18** · `jiquery` 8 · `stringT` 5 · `decodeT` 5 ·
`printFamily` 4 · then a tail of 3s, 2s and 1s across `nameRecurse`, `decode`, `branchProbe`,
`lookup`, `hashProbe`, `aliasTwinT`, `setGroupInit`, `popScratch`, `kant8T`, `json1`, `faceT`,
`countScratch`, `baselineTests`, `printFamilyNew`.

⚠⚠ **SO A BLANKET REFUSAL IS NOT VIABLE, AND THAT IS THE WHOLE POINT OF PRICING IT.** 179 live
sites in 21 files, including **`jsonTest`, which is a fleet baseline**, and `stringT` and `kant8T`,
which are fleet fixtures. A refusal on "the RHS carries a list" turns those red on the day it
lands. The menu, then, is not refuse-or-not:

1. **Refuse by name** — F-48's shape, one line in `assignFieldCore`, **zero `setContent` sites
   touched**, and **179 sites to respell first**. Cheapest code, most expensive corpus.
2. **Alias it** — `setContent` does `setGroup` instead of `copyListFrom`, which is Tony's own
   suggestion. Collapses `=` and `:=` for a list source, and touches `setContent`'s **six**
   callers, so `runNotified` and `aCTionTraiT` change meaning too. Item 5 says those six are not
   to be touched, so **this option is outside the dispatch as written** and is named only so the
   menu is complete.
3. **Narrow the refusal** to the case that actually motivated it — a source reached through a
   star — rather than to any list. Not measured; named because the 179 are overwhelmingly
   ordinary `=` between fields and not the shape Tony's bench hit.
4. **Leave the copy.** Status quo, and it is what the fleet is pinned to.

⚠ **CONTROL DISCLOSURE, because the pre-named one did not fire.** `tester`'s row 2
(`arg = *argument`) was named as the positive control and produced **no** `ASSIGNLIST` line — on a
bare build the star refuses first (`ERROR unary * on sample -- it holds no group`) and the
assignment takes `clearData()`, so it never reaches the arm. **The control is void on a bare
build for a measured reason, not passed.** The instrument is nonetheless demonstrably live — 183
firings across 21 files — so the census stands on that rather than on the control that was
planned for it. Recorded rather than quietly swapped, per the standing refusal to grade a voided
control.

---

### ⚠ SEQ 139 — F-48 IS NOW ON BOTH ROADS, THROUGH ONE SPELLING. FOUR OF SIX CONVERGE
**Built:** the ruling moved into **`assignFieldCore`**, and **both roads call it** — the interpreted
`=` from `opAssign` under `gNoUnwrap`, the emitted `=` through `jitAssignNodeRT`. **One spelling, so
the two cannot drift**, which is the defect the road column found when only the jit road had it.
Bare behaviour is untouched: the interpreted call is gated on `gNoUnwrap`, because at 0 the
auto-unwrap is still in place and a holder legitimately resolves to its value.

**`starT` under the flip, both roads:**

| row | jitted | interpreted | verdict |
|---|---|---|---|
| S2a `stB` | `0` | **`stB`** | **converged** — both store nothing ✅ |
| S2b `stC` | `0` | **`stC`** | **converged** ✅ |
| S3b `stE` | `0` | **`stE`** | **converged** ✅ |
| S4 `stF` | `0` | `stF` | **converged** ✅ |
| S1 `stA` | **`4`** | **`LEAF`** | diverges ❌ |
| S3a `stD` | **`4`** | **`LEAF`** | diverges ❌ |

**Degrade 0. Bare fleet byte-identical, 176 green, frontier 10 PASS, canary 331.**

⚠⚠ **AND ON THE TWO THAT REMAIN, THE CERTIFICATE'S REFERENCE IS THE WRONG ONE.** The certificate
pins both roads to *the jit road's current six rows*. For A and D the jit road reads **`4`** — and
`4` is **not a value the ruling can produce.** `stA = *st1` puts `stLeaf` on the right, `stLeaf`
holds **text**, and the ruling says a field with a value **copies it**. `LEAF` is the correct answer
and **the interpreted road is the one giving it.** The jit road is storing a stale scalar through the
ordinary store path — its node branch does not fire for those two rows.
**So convergence on A and D is a JIT repair, not an interpreter one**, and pinning to `4` would pin a
defect. Reported rather than built: the reference needs correcting first.

⚠ **`pointerT` DID NOT CONVERGE AND ITS DEFECT IS A DIFFERENT ONE.** All fourteen rows diverge, and
the jitted arm prints **empty throughout** — not a wrong value, an absent one. That is unrelated to
F-48's holder case and is not addressed by this ruling. **Separate finding, not chased.**


### ⚠⚠ SEQ 138 STROKE 2 — BUILT, AND IT FOUND THE DIVERGENCE'S REAL SEAT: **THE INTERPRETER, NOT THE JIT**
**Built:** (i) `jitDerefRT`'s refusals carry a road tag — `ERROR unary * [jit road] on X` — so a run
can finally say which road refused. (ii) A node result on the right of `=` goes through
**`jitAssignNodeRT`**, which carries F-48's ruling in one place: copy the value, refuse by name on a
holder (`holds a group; say *`), refuse by name on nothing. `jitEmitAssign` no longer stores the
node's address. New channel `gJitLastIsNode` — a second channel rather than a cleverer test of
`gJitResultNode`, whose non-nullness means *a node is in flight*, not *this assignment takes one*.

| certificate row | result |
|---|---|
| pointer-shaped values gone | **`5560000`, `5558848` → gone** ✅ |
| degrade count | **0**, as expected ✅ |
| bare fleet byte-identical | ✅ 176 green, frontier 10 PASS, canary **330** |
| both roads byte-identical to the interpreted road | **NOT MET** ❌ |

**THE HELPER FIRES AND IS RIGHT.** Four refusals, each correct by the ruling:
```
ERROR = on stB -- holds a group; say *
ERROR = on stC -- holds a group; say *
ERROR = on stE -- holds a group; say *
ERROR = on stF -- nothing on the right; stores nothing
```

⚠⚠ **AND THAT IS THE FINDING: THE JIT ROAD IMPLEMENTS F-48'S RULING AND THE INTERPRETER DOES NOT.**
`stB = *st2` — the star yields a field that **itself holds a group**. The jit road refuses it, by the
ruling. The interpreted road **follows through the holder and stores `LEAF`**. Same statement, same
operand, two different laws.
**F-48 was ruled "both roads". Only one road has it.** The interpreter half was never built — SEQ
135 closed F-48 as *"no present defect"* on a measurement where the star **refused**, so the
holder-on-the-right case was never exercised. **This stroke exercised it.**
⚠ **SO THE CORRECTED CERTIFICATE CANNOT BE MET BY CHANGING THE JIT ROAD**: it pins both roads to the
interpreted road's *current* output, and that output **is the pre-ruling behaviour.** The jit road is
the one obeying the law. Per the dispatch's own rule — *a divergent interpreted row is a finding on
the interpreter* — this is that finding, and it is a ruling, not a repair: **either the interpreter's
`setContent` takes the same refusal, and starT's interpreted rows re-pin, or F-48 applies to the jit
road only and the certificate's target changes.** Tony's word.


### ⚠ SEQ 137 STROKE 1 — THE ROAD COLUMN RUNS AT LAST, AND IT IS RED AS PRE-REGISTERED
`starT` and `pointerT` both gained a jitted arm (jitted half first, #25) and both now **exit 0**.
The certificate — *every row byte-identical jitted vs interpreted under the flip* — is **NOT met**,
and the pre-registration said it would not be.

**THE IDENTITY COLUMN, which is the report that was asked for — and it is CLEAN:**
```
JITTED arm        stA #1/#2  stB #3/#4  stC #5/#6  stD #7/#8  stE #9/#10  stF #11/#12
INTERPRETED arm   stA #1/#2  stB #3/#4  stC #5/#6  stD #7/#8  stE #9/#10  stF #11/#12
```
⚠ **BOTH ROADS WRITE THE SAME SIX FIELDS AND THE SAME SIX BODIES. THE DIVERGENCE IS ENTIRELY IN THE
CONTENTS**, not in which node is reached — which is exactly the discrimination print could not have
made, and the reason identity was the instrument asked for.

**THE CONTENTS, under the flip:**
```
JITTED        4   5560000   5560000   4   5558848   0
INTERPRETED   LEAF  LEAF    LEAF    LEAF  stLeaf   stF
```
⚠ **`5560000` AND `5558848` ARE POINTER-SHAPED INTEGERS.** The jitted road is storing a raw address
where the interpreted road stores text. That is the ledger's own named signature — *a stale read
wearing the shape of data* — and it is the third time it has appeared in this campaign.

⚠⚠ **AND THE DEGRADE COUNT FELL FROM 6 TO 1, WHICH IS THE PART THAT MATTERS.** Before C15's emitter
and C18's gate, all six assignments **degraded honestly**. Now five of them **emit and store a
pointer.** *The fix that improves the system is what arms the latent bug* — the ledger says so in
those words, and this is a fresh instance: **the crash became a silent wrong value.**

**`pointerT` diverges too**, in the other direction — the jitted arm prints **empty** where the
interpreted arm prints values (`P1 pointer = ` vs `= CHANGED`). Thirteen rows.

### ⚠ SEQ 137 STROKE 2 — PART OF IT IS ALREADY BUILT, AND THE REMAINDER IS A DIFFERENT CHANGE
**Ordered:** *"jitDerefRT refuses by name on a non-group operand, F-41 form, stores nothing."*
**The first half exists already** — `jitDerefRT` (C15, `GroupActions.rtn:434`) ends:
```
if ( isGROUP(operand->groupBody->flags.data) )   return operand->getGroup();
::fprintf(stderr,"ERROR unary * on %s -- it holds no group\n",operand->groupBody->tag);
return 0;
```
That is F-41's form, by name, already. ⚠ **Its message is BYTE-IDENTICAL to `opDeref`'s**, so a run
cannot presently tell which road refused — the first thing stroke 2 should fix, and cheap.
**What is NOT built is "stores nothing".** The refusal returns null and **the emitted assignment
stores that null anyway**, which is how `stF` reads `0` on the jitted road. Making it store nothing
means the star's emit must not seed the assignment — which puts the degrade back for that row.
⚠ **SO "REFUSES" AND "STORES NOTHING" ARE TWO CHANGES, NOT ONE**, and the second re-opens the
trade C15 measured: degrade honestly, or emit and risk a wrong value. **Reported before building,
because the certificate's wording — "both roads print own tags on all six rows" — implies the
INTERPRETED road changes too, and today four of its six rows hold real values from stars that
SUCCEED.** Tony's confirmation wanted on which of the six are meant to end as own-tags.


### ✅ F-49 CLOSED (SEQ 136) — PRINT DOES NOT FOLLOW. LAW 1 RETIRED, NO GUARD BUILT
`getText`'s `case isGROUP` now yields `group.tag` instead of `group.getText()`. **The cycle is
unreachable rather than guarded**, which is the whole shape of the ruling. `starT`'s jitted arm:
**exit 139 → exit 0.**

**ITEM 1's MOVED-ROW LIST — EXACTLY ONE ROW, AND IT IS NOT THE PRE-REGISTERED ONE:**

| row | before | after | verdict |
|---|---|---|---|
| `pointerT R rebind` | `OTHER` | **`ptOther`** | moved, re-pinned |
| `pointerT L1` | `CHANGED OTHER` | **unchanged** | **the pre-registration expected this to move; it did not** |

⚠ **L1's ELEMENTS HOLD DATA, NOT A GROUP** — law 1 never applied to them and nothing followed, so
only its **label** was wrong (*"LAW 1, print follows"* on a row printing by value). The label is
corrected; the pin is untouched. **A green row citing a retired law is exactly the failure the
moved-row list exists to surface.**
⚠ **ROW R's FORCE IS UNCHANGED BY THE RE-PIN.** It asks whether the rebind **repointed the body**; a
wrong answer would name the pre-rebind target, so the **tag discriminates exactly as the value did.**
It is a bucket (a) citizen — the `*` respelling rides the branch, and until then it asserts identity
where it asserted value.
**The seal's "bare argument also prints ORIG" is false from this stroke on.**

### ⚠ ITEM 2's EXPECTATION IS FALSIFIED — **FIVE** OTHER WALKS FOLLOW `gGroup` TRANSITIVELY
Expected none. Found five, all in `GroupItem.twk`, all the same shape as the one just fixed:

| line | function | the line |
|---|---|---|
| `:466` | `getCount()` | `if isGROUP return group.getCount();` |
| `:475` | `getDataType()` | `else return group.getDataType();` |
| `:586` | `getItem()` | `if isGROUP return group.getItem();` |
| `:596` | `getNumber()` | `if isGROUP return group.getNumber();` |
| `:604` | `getObject()` | `if isGROUP return group.getObject();` |

**Each is a live stack overflow on a cyclic chain, on the same terms `getText` was.** ⚠ `:1843`
`remove(String)` calling `group.remove()` is **excluded** — a different overload, not transitive
recursion on itself.
⚠ **AND "one level, no follow" IS NOT A ONE-LINE ANSWER FOR ALL FIVE.** `getText`'s answer was the
**tag**, because a tag is text. **There is no analogous one-level answer for a count, a number, an
item or an object** — a holder has no count of its own. So the rule transfers but the *return value*
does not, and that is why it is its own stroke. **Reported, not fixed.**

### ⚠ ITEM 3 — THE OVERFLOW IS GONE, AND THE TWO ROADS DIVERGE
`starT` with a jitted arm now exits **0**. Fact 2's diagnosis, which is what the run was for:
```
== ROAD: JITTED ==        all six rows read  0
== ROAD: INTERPRETED ==   all six rows read  stLeaf
solo interpreted (no jitted arm)             stA stB stC stD stE stF  -- own tags, nothing stored
```
**The jitted arm leaves state behind.** Bare, a solo interpreted run stores nothing and each target
echoes its own tag; with the jitted arm ahead of it, the interpreted arm reads `stLeaf` — a group
one level down. **That difference is the trigger's signature.**
⚠ **THE CYCLE ITSELF IS NO LONGER OBSERVABLE BY PRINT, BY DESIGN.** Print stops at one level now, so
the chain that used to overflow cannot be seen this way. Diagnosing the trigger needs identity
(`addrOf`), not print. **Not chased — the dispatch says report it, don't fix the trigger here.**
⚠ **AND STROKE 1's ROAD COLUMN CAN NOW RUN — and on this first bare look the roads DIVERGE (0 vs
`stLeaf`).** That is not yet its certificate, which is under the flip.

### ✅ ITEM 4 — `setGroup`'s SELF-ADD GUARD RETIRED
A one-element cycle is legal data like any other and nothing follows it. `setGroup` is the
assignment again. **Bare fleet byte-identical**, 176 green, frontier 10 PASS, canary 329.
**Branch-queue note, as ordered:** `inlineSelfT`'s bare-argument spelling **no longer refuses at the
bind** — its red moves from a refusal line to **a tag where a value was expected**.


### ✅ F-47 CLOSED (SEQ 134) — `jitEmitAssign` HAS `jitEmitUnary`'s SEED GATE
**Certificate, both rows:**
- **the crash site degrades by name** — six of them, `=== JIT DEGRADE #N: assign operand reached
  jitEmitAssign unseeded ... : stA/stB/stC/stD/stE/stF ===`, F-41's exact form, countable, and
  degrade-zero is asserted by every rung so it cannot pass silently ✅
- **bare fleet byte-identical**, 176 green; frontier 10 PASS; canary 329 ✅

### ⚠⚠ F-49 DIAGNOSED (SEQ 135) — `getText()` FOLLOWS THE GROUP CHAIN WITH NO CYCLE GUARD
**NEITHER pre-registered reading. It is the third one, flagged at pickup: the cycle is not in
`runAction` at all.**

**The trace: `runAction` is entered ONCE in the whole run.** Instrumented at entry, capped at 20:
```
F49 0 action=stRun arg=InvokeArg coded=0 jitting=0
distinct action tags: stRun        distinct count: 1
```
So it is not a degrade retry loop **(i)** and not the arm recursing on itself **(ii)** — one entry
cannot be either. **The backtrace's `runAction` frame was at depth 130,706, i.e. the BOTTOM of the
stack, not the cycle.** ⚠ Reading a deep-frame number as the cycle is bear-trap #36's family: the
trace names where the stack *rests*, not where it *turns*.

**THE CYCLE, from frames 0-6:**
```
0  GroupItem::getText() + 4
1  GroupItem::getText() + 672   at GroupItem.mm:1571
2..130704  the same frame, ~130,700 deep
```
**`GroupItem.twk`, `getText()`: `case isGROUP: if group junkText = group.getText();`** — it follows
`gGroup` **recursively, with no cycle guard and no depth limit.** A field whose group chain contains
a cycle overflows the stack.

**TWO SEPARABLE FACTS, and only the first is a defect in the machine:**
1. **`getText()` is unguarded against a cyclic group chain.** That is a latent stack overflow for
   **any** cycle, entirely independent of the JIT, and it has been there as long as the function has.
   ⚠ `setGroup`'s self-add guard catches a **direct** self-reference (`groupBody == g->groupBody`)
   and **nothing catches an indirect one** — a→b→a passes it cleanly.
2. **Something in `testing(stRun)` builds such a chain.** Not diagnosed; that is the trigger, not
   the crash.
**Fix is its own stroke, as dispatched. Not built.** The obvious shape — a depth cap or a visited
check in `getText()` — turns an overflow into a named refusal, and it is worth noting that it would
be **F-41's form applied to a walk rather than to an operator**.

### ⚠ F-49 (the guard revealed a loop) — the original entry, for the trail
**Gloss:** degrade exposes a recursion.
**What:** with F-47's gate in place `starT`'s jitted arm no longer null-derefs — it degrades six
times and then dies at **frame ~130,707** with `Bad pointer dereference at 0x16ed3bff8`, a **stack
address**. The cycle is `aCTionXpress → runOP → runAction → processAction → …`.
⚠ **THIS IS NOT F-47 REGRESSING — IT IS F-47 WORKING.** The old crash was a null deref that stopped
execution at the first unseeded operand; the guard lets execution continue, and what it continues
into recurses. **A guard that converts a crash into a degrade can expose a downstream loop**, which
is the third link in one chain today: F-47 revealed F-48, F-48's fix path revealed this.
**Not diagnosed. Scope: `starT`'s jitted arm only — the bare fleet is byte-identical and every other
fixture is unaffected.** It blocks stroke 1's resumption and nothing else.

### ✅ F-48 CLOSED (SEQ 135) — NO PRESENT DEFECT. The interpreter refuses at the star, F-41 form, and nothing stores
**Tony's close, on the measurement below.** The behaviour wanted is the behaviour there: a star in
assignment position refuses **by name at the star**, and the assignment stores nothing. No build.
⚠ **DOCKETED, NOT CLOSED WITH IT: `=` RECEIVING A GROUP UNDER THE FLIP.** The ruled refusal would
also have fired on a star that SUCCEEDS, and the census found **no such site in the corpus** — so
that half was never a repair, it is a forward-looking constraint on the language. **It joins the
try-and-buy buckets and is ruled when a real site appears.**
**Original measurement follows, for the trail.**

### F-48 — MEASURED FIRST, AS ORDERED, AND THE MEASUREMENT CHANGES THE PICTURE
**Ordered: "measure what it does today first, one row."** Done, and it is worth the order.

**THE INTERPRETER ALREADY REFUSES.** All six `starT` rows are `stX = *stY` — star in assignment
position — and bare, interpreted:
```
starT S1 = stA    S2a = stB    S2b = stC    S3a = stD    S3b = stE    S4 = stF
stderr:  ERROR unary * on stLeaf -- it holds no group      x6
```
**Every row echoes its own target's tag** (bear-trap #26), which means **the assignment stored
nothing**, and stderr carries six named refusals. So today's behaviour is *already* refuse-and-store-
nothing — **at the STAR, naming the operand**, not at the `=`, naming the target.

**CENSUS OF THE SHAPE — four real sites, three fixtures, and every one already refuses:**

| site | star succeeds today? |
|---|---|
| `starT:47,48,52` | **no** — 6 refusals, targets echo their tags |
| `spacingT:55` | **no** — 14 refusals; the row's own text says *"holds nothing, named error above"* |
| `derefT:15` | **no** — 1 refusal |

⚠ **SO THE RULED CHANGE MOVES THE MESSAGE, NOT THE VALUES** — `ERROR = on <target> -- *<x> is a
field; use <- or +*` would replace `ERROR unary * on <operand> -- it holds no group` at three
fixtures' stderr, and **no stored value moves, because none of them stores anything now.**
⚠ **AND THE ONE THING THE CENSUS CANNOT TELL YOU:** the ruled refusal fires on a star that
**succeeds** too — `x = *y` would be refused even where `*y` legitimately yields a group. **No such
site exists in the corpus today**, so the census cannot price that half. It is a forward-looking
constraint on the language, not a repair of a present defect.
**NOT BUILT — the dispatch says "Tony to confirm", and this measurement is what the confirmation
should be made on.**


### ⚠⚠ F-47 (the assign with no seat belt) — `jitEmitAssign` DEREFERENCES AN UNSEEDED OPERAND. LATENT 139
**Gloss:** assign has no seed gate.
**Where:** `GroupRules.mm:5276`, generated from `jitEmitters.rtn`:
```
extern "C" GroupItem *jitEmitAssign(GroupItem *argument, GroupItem *target)
{
    llvm::IRBuilder<> *b = gJitBuilder;
    b->CreateStore(argument->jitData->jitValue, target->jitData->jitSlot);   <- BOTH unguarded
```
**Its sibling guards and it does not.** `jitEmitUnary` opens with
`if (!target || !target->jitData) { jitDegrade("unary operand reached jitEmitUnary unseeded", target);
return target; }` and its own comment argues the point — *"a quiet null-check returning target would
be worse than the crash it replaces: exit 0 with wrong IR"*. `jitEmitAssign` has **no such gate at
all**, so an unseeded operand is a **bad pointer dereference at 0x28**, not a named degrade.
**Measured 2026-09-02**, backtrace: `jitEmitAssign +44` ← `opAssign` ← `runOP`. **Flip-independent —
exit 139 bare and flipped alike.**
**Candidate fix, F-41's exact form and not built:** `jitEmitUnary`'s guard, copied. That converts a
crash into a counted degrade, and degrade-zero is asserted by every rung so it cannot pass silently.
**Owner:** Tony — it is a one-guard stroke with its own certificate, not a ride-along.

### ⚠ F-48 (the star with no value) — `jitEmitDeref` seeds no `jitData`, so an enclosing assignment has nothing to store
**Gloss:** star publishes a node, not a value.
**Where:** `jitEmitters.rtn` `jitEmitDeref` (landed C15), against `jitEmitAssign`.
**What:** the star publishes on `gJitResultNode` — the GroupItem channel — and **deliberately does
not touch `gJitResult`**, because a star's result is a node and not a scalar. That is right on its
own terms and it leaves the result node **unseeded**, so `stA = *st1` under jit hands
`jitEmitAssign` an operand with null `jitData`.
⚠ **C15's certificate could not have caught this, and the reason is the useful part.** The star was
exercised there **only as a call argument** (`rb(*argument)`), where `jitEmitSelfCall` bakes the node
and never reads a value. **The assignment position was never on the road.** Stroke 1's road column
found it on its first run, which is exactly what the road column is for.
**Candidate shapes, neither built and neither recommended:** seed the result node's `jitData` with
the call result (making a node-valued star storable), or refuse the star in assignment position by
name. **The choice interacts with F-47** — with F-47's guard in place this degrades instead of
crashing, which may be the whole of the wanted behaviour. **Tony rules; F-47 first.**

### ⚠ SEQ 133 STROKE 1 — BLOCKED, AND ITS PURPOSE WAS SERVED ANYWAY
**The jitted arm was written to `starT` and `pointerT`, jitted half FIRST per bear-trap #25, and
BOTH crash at exit 139 — bare and flipped.** Reverted; fleet byte-identical at 176 green.
⚠ **THE ROUTING TELL WAS SATISFIED and I nearly mis-reported it:** `=== jitRunAction: entering on
stRun ===` prints on **stdout**, and the first grep looked at **stderr** and read 0, which would have
been filed as *"routed to the wrong engine"*. The stream, not the engine. **Doubt the instrument.**
**The certificate cannot be met until F-47 and F-48 are ruled**, and the road column's first act was
to surface both — one of them a latent crash older than this campaign.

### ✅ SEQ 133 STROKE 2 — THE GATE ANSWERS **2**. RELOCATED, AND BETTER THAN RELOCATED
Measured on the **daily row**, which counts all four bind sites, precisely because C15's camera
counted one road and could not tell a relocated bind from a lost one:
```
rb(*argument)   === ARGCHANNEL binds = 2 same = 2 ===   degrade 0   self-add 0
rb(argument)    === ARGCHANNEL binds = 3 same = 2 ===   degrade 0   self-add 1
```
⚠ **THE "LOST" BIND WAS A BIND THAT STORED NOTHING.** Without the star there are **three** binds and
only **two stores** — the third is the self-add refusal. With the star there are two binds and two
stores. **The star does not lose a bind; it removes a futile one and its refusal with it.** C15's
`1 of 2` was a one-road view of the same event. **Road open.**


### ⚠ SEQ 132 ITEM 1 — nestT AND A→B→A, BARE AND FLIPPED. THE ARGUMENT ROWS GO **VOID** UNDER THE FLIP
**Bare, everything at its pinned value.** `nestT` ROW 0 `ntBig` · ROW 1 `ntSmall` · ROW 2 `ntSmall`
— the nesting answer is correct, so **f(g(x)) does not clobber the inner bind.** `kant8T`'s A→B→A:
K6a 3 · K6b 3 · K6c `k6big` · K6d 3 · K6e 1/1 · K6f 4.

**Flipped, the cursor rows are unmoved and the ARGUMENT rows are void:**

| row | bare | flipped | reading |
|---|---|---|---|
| K6a · K6b · K6d · K6e · K6f | 3 · 3 · 3 · 1,1 · 4 | **same** | **A→B→A carries its own locals on both** ✅ |
| K6c (the argument row) | `k6big` | **`argument`** | **void** |
| `nestT` ROW 0 / 1 / 2 | ntBig / ntSmall / ntSmall | **`argument` × 3** | **void** |

⚠ **`nestT` IS VOID BY ITS OWN ANTI-VACUITY DESIGN, WHICH IS THE HONEST WAY TO FAIL.** Its ROW 0
exists so a reader can tell "f reads its argument at all" from "f reads the right thing". Flipped,
**ROW 0, ROW 1 and ROW 2 all read the same value**, so the fixture says in its own terms that it
cannot discriminate. **Reported void, not graded.**
**Mechanism, pointed at:** `ntF` is `return argument.taG;` — a **tag read through the argument
holder**. Bare, auto-unwrap makes `argument` resolve to the subject; flipped there is no auto-unwrap,
so `argument` IS the holder and `.taG` returns `argument`. Same defect `holderT` row 3 records, and
**the star is the cure** — which is exactly why `parser`'s `*argument` respellings are in the branch
queue. **Not applied here: neither fixture was in this dispatch's scope.**
⚠ **THE RESULT THAT MATTERS IS STILL POSITIVE:** the pre-registered question was whether the inner
bind clobbers the outer. **Bare it does not**, and flipped the cursor half of A→B→A is unmoved. What
the flip voids is the READING, not the mechanism.

### ⚠ SEQ 132 ITEM 3 — `jitEmitDeref` LANDS. DEGRADE ZERO, F-46 CURED ON THE JIT ROAD, BIND ROW SHORT
**Built:** `jitEmitDeref` bakes the operand **node** and defers the follow to `jitDerefRT` at run
time — **never a fold**, because what a field points at is a run-time fact, the identical hazard
`jitEmitSelfCall`'s own comment names. Publishes on `gJitResultNode`, the GroupItem channel `opDot`
already uses; a star has no scalar and deliberately does not touch `gJitResult`. The degrade survives
as the **emitter's own refusal path**, so a star it cannot take still reports by name and countably.

| certificate row | result |
|---|---|
| `jitDegrade` under the flip | **0** ✅ — was 2 |
| self-add refusals | **1 → 0** ✅ — F-46 cured on the jit road |
| bare fleet | **byte-identical**, 171 green ✅ |
| frontier · canary | 10 PASS · **328**, the pre-registered +2 ✅ |
| jitted binds 2 of 2 | **1 of 2** ❌ |

**The matrix, one build, flip on:**
```
rb(argument)    binds 2   self-add 1   degrade 0
rb(*argument)   binds 1   self-add 0   degrade 0
```
⚠ **THE RESPELL BUYS THE STAR AND COSTS A JITTED BIND**, and neither spelling gives all three.
**`inlineSelfT` reverted** — the emitter is the deliverable and it is certified; the respell was only
the certificate's vehicle, and it is a branch-queue item in its own right.
**Graded guess, not a finding:** `jitEmitSelfCall` bakes the node `runAction` was handed, and with a
star in the way that node differs, so the self-call may no longer be recognised as a self-call and
inlines instead — no bind through `jitBindArgRT`. **What would settle it:** count
`jitEmitSelfCall`'s return under both spellings. **Not run; it is one build and it belongs with the
respell, on the branch.**

### ✅ SEQ 132 ITEM 4 — the self-add guard STAYS IN `setGroup`; only its wording moved
Message now reads `ARGCHANNEL REFUSED on <tag> -- the source body IS the target body; setGroup
declines the self-add`, so one grep finds every refusal in the family. **No behaviour change**, and
the bare fleet is byte-identical. ⚠ **Recorded because it slightly over-claims:** `setGroup` has
callers well outside the argument channel, so the `ARGCHANNEL` prefix names the **family of
refusals** rather than the caller. One word if Tony wants a neutral one.


### ⚠⚠ F-46 — DIAGNOSED AND ITS CURE MEASURED, BUT THE CURE IS **FLIP-ONLY**. NOT LANDED
**The cure is the star.** `minionWork/f46Star` spells the recursive self-call `f46Rec(*argument)` —
handing over what the holder POINTS AT rather than the holder itself. **Pre-registered before the
run: SAMEFIELD=1 on 3 of 3, zero guard lines. Both held, exactly:**
```
CHANCAM-INT src field=0x102e437c0 tag=f46Src   got 0x102e437c0  SAMEFIELD=1   (x3)
guard lines: 0        depth reached: 3, and every depth sees the SAME source field
```
The anti-vacuity row holds too — the recursion actually recursed, so 3 of 3 is about recursion and
not about one bind.

**Respelled into `kant8T` (8 self-calls) and `inlineSelfT` (1). Both cured under the flip:**

| fixture | guard lines | `SAMEFIELD=0` | refusals | verdict |
|---|---|---|---|---|
| `kant8T` | **4 → 0** | **4 → 0** | 0 | stdout **BYTE-IDENTICAL**, every K row unmoved ✅ |
| `inlineSelfT` | **1 → 0** | **1 → 0** | 0 | **`jitDegrade` 0 → 2** ❌ |

⚠ **`inlineSelfT` REVERTED: THE JIT CANNOT EMIT THE STAR.** `=== JIT DEGRADE: unary * under jit --
no emitter yet -- running INTERPRETED: argument ===`, twice, and the jitted binds fell 2 → 1 because
the self-call stopped being jitted. **The respell trades F-46 for a degrade on the JIT road**, and
degrade-zero is asserted by every rung. A jitted self-call cannot take this cure until the star has
an emitter.

⚠⚠ **AND `kant8T` REVERTED TOO, FOR A HARDER REASON: THE RESPELL HANGS WITH THE FLIP OFF.** Under
`gNoUnwrap = 1` it is byte-identical; under `gNoUnwrap = 0` — which is what `pop.sh` runs —
**`kant8T` TIMED OUT after 90s** and took nine rows with it (162 green). The auto-unwrap is still in
place at 0, so `*argument` is a second unwrap and the recursion's depth guard never terminates.
**So the cure RIDES WITH THE FLIP and cannot land before it.** The respelled file is kept as
`minionWork/kant8Tstar.candidate`.
⚠ **RULE H5 EARNED ITS KEEP HERE.** The hang was caught as a named `TIMED OUT` row rather than as a
silent suite deletion — a fixture that never returns would otherwise have eaten every check below it.

**Done-when:** the flip lands, then the respell rides with it; or the star gets a JIT emitter, which
is what `inlineSelfT` additionally needs. **Nothing is landed.**

### F-46 (the recursion that passes itself) — `setGroup`'s self-add guard silently no-ops the recursive bind
**Gloss:** self-passing recursion, no-op bind.
**Where:** `GroupItem::setGroup`'s `if ( groupBody == g->groupBody )` refusal, met by `jitBindArgRT`
on a self-call that passes `argument` along.
**Measured 2026-09-02 under the flip, three binds in `inlineSelfT`, camera on both roads:**
```
CHANCAM-INT src field=0x1054cee80 tag=rbArg      got 0x1054cee80  SAMEFIELD=1
CHANCAM-JIT src field=0x1054cee80 tag=rbArg      got 0x1054cee80  SAMEFIELD=1
CHANCAM-JIT src field=0x1054d0840 tag=argument   <- the RECURSIVE call
setGroup: cannot add a group argument to itself  <- the self-add guard refuses
CHANCAM-JIT got field=0x1054cee80  SAMEFIELD=0   <- the OUTER bind is left standing
```
⚠ **`SAMEFIELD=0` HERE IS NOT A COPY — IT IS A WRITE THAT DID NOT HAPPEN**, and the distinction is
the whole entry. The recursion passes the callee's own `argument` holder, so target and source share
a `groupBody`, and `setGroup`'s self-add guard (bear-trap #8's "benign but noisy" line) refuses. The
outer activation's binding stays in place.
⚠ **SEQ 130 DID NOT CAUSE THIS, IT EXPOSED IT.** Before the tripwire learned the tag, that same
recursive bind was refused one guard earlier, by the tripwire itself. Now the tripwire passes it and
`setGroup` catches it. **The bind has never written on a self-passing recursion; only the name of
the guard that stops it has changed** — and it is louder now, one `cerr` per such call on a flipped
build.
⚠ **The outcome may be accidentally correct** — the callee's `argument` already points where the
recursion wants it — but it arrives via a guard printing a refusal, not by design, and nothing
asserts it. **Not diagnosed further, not fixed. It is the same shape as F-45: a single slot on a
shared body meeting recursion.**

### ⚠ DOCKET (SEQ 130 item 5) — CAPTURE SEMANTICS UNDER THE FLIP
**One entry, not chased.** Two measurements point at the same unexamined area and neither is
actionable yet:
- **`incant/frontier` station 2** stops under the flip with `frLiveLen`/`frTwinLen` printing as
  their own tags — both `=` captures carry no data. Recorded baseline for the flipped ladder:
  `exit 0 · 1 PASS · 1 FAIL · ran-census 2 of 9`. Not the channel: **0 refusals, 0 channel binds**
  in the whole run.
- **`incant/atypeT`** under the flip reads `65/65/0/65/0/65` against a bare `65/65/1/64/0/65` — the
  **bare** arm unmoved, the **`:=` captured** arm moved. That is the fixture's own pre-registered
  **VOID**, reported as such and not graded.
**Together:** under the flip, at least one capture spelling stops carrying, and it is not confined
to `=`. **The try-and-buy bucket owns this; it is not F-44, F-45 or F-46.**


### RECON (SEQ 128) — `rStuff->parseMethod` / `rStuff->actionMethod`. ⚠ THE EXPECTATION IS FALSIFIED
**Read only, nothing edited.** Census from the generated `.mm`, globs quoted — **87 raw hits, three
files** (`GroupRules.mm` 73, `GroupItem.mm` 8, `RuleStuff.mm` 6). Most are prose in comment blocks;
**13 are real slot accesses.** H11 controls both present: `setParse`'s own writes appear, and the
`parseMethod` dispatch family appears.

⚠ **"ZERO READERS OUTSIDE setParse" DOES NOT HOLD. THERE ARE SIX READ SITES AND TWO WRITE SITES
OUTSIDE IT, AND ONE OF THE READS IS THE PARSE DISPATCH ITSELF.**

| site | fn | slot | R/W | what it does | reachable elsewhere at that site? | face or definer |
|---|---|---|---|---|---|---|
| `GroupItem.mm:1955` | `GroupItem::parse` | `parseMethod` | **R + CALL** | **THE DISPATCH** — `ruleStuff->label = defStuff->parseMethod(this)` | **YES** — `builtinParsE`'s `gMethod` holds the same pointer | **definer** |
| `GroupItem.mm:1952` | `GroupItem::parse` | `parseMethod` | R | the gate on that dispatch | same | **definer** |
| `GroupItem.mm:1950` | `GroupItem::parse` | `parseMethod` | R | `SEAM fork` trace, `parseTrace`-gated | — | definer |
| `GroupRules.mm:10870` | `parkOnMaster` | `actionMethod` | **W** | `defStuff->actionMethod = field->groupBody->gMethod` | **it IS the body value** | **definer** |
| `GroupRules.mm:13998` | `setParseMethod` | `parseMethod` | **W** | the `parseMethod=` dlsym door | no — a name resolved at run time | face (`stuff` passed in) |
| `GroupRules.mm:3697` | `evictAction` | `actionMethod` | R | compares it **against `field->groupBody->gMethod`** to decide eviction | **the site literally holds both** | face |
| `GroupRules.mm:9512` | `opDot` case 36 | `actionMethod` | R | boolean gate, "is an action parked" | not identically — means *setParse has run*, not *gMethod is set* | face |
| `GroupRules.mm:11141/11160/11161` | `parseClassify` | both | R | names the pointer for the `PC`/`PA` census rows | — | face |
| `GroupRules.mm:11364/11365` | `parseRuleMethod` | `parseMethod` | R | bind trace | — | face |
| `GroupRules.mm:2613` | `canonOf` | `parseMethod` | R | identity trace | — | definer |
| `RuleStuff.mm:1058/1060/1102/1104` | both constructors | both | W | zero-init | — | — |

⚠ **THE ANSWER TO THE COPY QUESTION, AND IT CUTS BOTH WAYS.** The two **load-bearing** sites both go
through `definingRule()` **on purpose** — `GroupItem::parse` dispatches off `defStuff`, and
`parkOnMaster` writes to `defStuff`. So the machinery that matters already refuses to read a face.
**But `evictAction` and `opDot` case 36 read the FACE's `rStuff`**, and those are live gates, not
traces. `RuleStuff.mm:608` says it outright in its own comment: *"parseMethod lives on rStuff, and
rStuff is PER NODE: the term has its own, separate from the registry rule's."*

⚠ **AND THE BODY-SIDE TWIN ALREADY EXISTS, WHICH IS THE USEFUL HALF FOR THE RULING.** `setParse`
mirrors **both** slots into attribute `gMethod`s in the same breath that it writes them —
`builtinParsE->setMethod(ruleStuff->parseMethod)` and `builtinActoR->setMethod(ruleStuff->action
Method)` (`GroupRules.mm:13955-13968`). Those attributes park on the **shared child list**, so they
are face-proof by the minted-data ruling, and `runRuleAction` **already reads through them**
(`if (pMethod) ruleStuff = pMethod->getRStuff();`). So the value is reachable from a body at the one
site that matters, and the relocation Tony is weighing is **less than it looks** — the mirror is
built, it is just not what `GroupItem::parse` reads.

**SO THE SLOTS CANNOT SIMPLY BECOME LOCALS IN `setParse`.** Three sites would have to move with
them: the dispatch in `GroupItem::parse`, `parkOnMaster`'s write, and `setParseMethod`'s dlsym door;
and two face-reading gates (`evictAction`, `opDot` 36) would have to be re-aimed or ruled harmless.
**Not edited, not proposed as a shape. Tony rules.**


### F-45 (the jit road binds and never gives back) — `jitBindArgRT` leaves `gGroup` set, and the tripwire says so
**Gloss:** jit binds, never restores.
**Where:** `GroupActions.rtn`, `jitBindArgRT`'s `gNoUnwrap` arm, against `runAction`'s
`chanPrevGroup`/`chanBody` save-and-restore pair around `processAction`.
**What:** stroke 3 lifted `runAction`'s channel lines into `jitBindArgRT` so the two roads stop
diverging. They now bind identically — **certified, both roads `SAMEFIELD=1` on the same raw field
`0x10370ae80`, tag `rbArg`, one run.** But `runAction` **restores** `gGroup` after its
`processAction`; the emitted path has no such bracket and this arm carried no restore before either.
So the jit road now leaves `gGroup` set, and the **next** bind sees a non-empty union.
**Evidence, attributed with a control rather than reasoned:**
```
                 stroke 2 only        stroke 2 + stroke 3
  inlineSelfT    0 refusals           1 refusal      <- stroke 3's, exactly one
  kant8T         9 refusals           9 refusals     <- NOT stroke 3's
```
⚠ **THE TRIPWIRE FIRED FOR THE FIRST TIME IN ITS LIFE, AND THAT IS THE GOOD NEWS.** The 09-01f seal
recorded it as *"certified … zero refusals fired"* and said in terms: *"The refusal has NO NEGATIVE
CONTROL — it has never been made to fire, so 'it stays silent' is not yet evidence that it CAN
speak."* **It speaks.** It named the action (`rb`), it named the reason, and it fell back to
bind-by-body. The alarm Tony built for the day the assumption broke went off on the day the
assumption broke.
⚠ **AND THE FALLBACK IS NOT THEREBY SOUND** — a degrade line asserts that a fallback *occurred*,
never that it was *right*. Whether one call per jitted recursion silently taking the old
bind-by-body road is acceptable, or whether the emitted path needs a restore counterpart beside
`jitRestoreFrameRT`, is **not measured and is Tony's to rule.**
**Done-when:** either the emitted path gains a restore and `inlineSelfT` goes back to 0 refusals, or
the refusal is ruled acceptable and pinned by a fleet row so it cannot drift silently.

#### ✅ F-45 CLOSED (SEQ 130) — RULED, BUILT AND CERTIFIED: THE STACK IS THE BRACKET, AND THE TRIPWIRE LEARNED THE TAG
**The ruling had two halves and needed both.** The bracket alone did not cure it (SEQ 129, below);
the tripwire alone would not have been safe. Together:
- **the bracket** — pending slot, push at `jitSaveFrameRT`, pop at `jitRestoreFrameRT`, so both roads
  save and give back alike;
- **the tripwire learns the tag** — refuse iff the union is non-zero **and NOT `isGROUP`**. A prior
  channel bind is a real group and is an *occupant the bracket saves*, not a foreign clobber.

| certificate row | result |
|---|---|
| `inlineSelfT` refusals under the flip | **1 → 0** ✅ |
| `kant8T` refusals under the flip | **9 → 0** ✅ |
| `kant8T` K5/K6 rows unmoved | **byte-identical**, whole stdout ✅ |
| bare fleet | **byte-identical**, 171 green ✅ |
| frontier bare · canary | **10 PASS** · **326** ✅ |
| negative control | **fires, once, by name** ✅ |
| `SAMEFIELD=1` both roads | **2 of 3 binds; the third is a no-op, not a copy** — see **F-46** |

⚠ **THE NINE REFUSALS WERE CHANGING NOTHING OBSERVABLE, WHICH IS WHY NOBODY CAUGHT THEM.** `kant8T`'s
entire stdout is **byte-identical** between the 9-refusal build and the 0-refusal build. The
fallback road happened to produce the same answers, so the alarm was firing into a fixture that
could not feel it. **An alarm nobody can hear is the failure mode this whole ledger is about.**

⚠ **THE NEGATIVE CONTROL THE SEAL HAS OWED SINCE SEQ 120 NOW EXISTS: `minionWork/tripwireNeg`.**
The 09-01f seal said in terms *"it has never been made to fire, so 'it stays silent' is not yet
evidence that it CAN speak."* It speaks, and its sibling stays silent under the identical call:
```
tnPlain  (argument body empty)     0 refusals   <- the silent sibling, H7's other half
tnLoaded (argument=42, non-group)  1 refusal, named
```
⚠ **AND THE LOADED ROW CARRIES A SECOND FACT, WHICH IS EVIDENCE FOR ITEM 4:** `tnLoaded` printed
`argument = 42`, **not** the `ORIG` that was passed. **On a refusal the callee does not receive the
argument it was called with.** That is measured, and it is the strongest argument for
**abort-over-proceed**.
⚠ **Only meaningful flipped** — with `gNoUnwrap` at 0 the channel arm is never reached and both rows
go silent, asserting nothing. The fixture says so in its own prose, which is why it is **not a fleet
row**: `pop.sh` runs bare.

#### ✅ ITEM 4 RULED AND BUILT (SEQ 131) — AN ARGUMENT ATTRIBUTE NEVER CARRIES AN INITIAL VALUE
**Tony's ruling, in three parts, all built.** The field passed in carries the value; `aCTionDefinE`
refuses a declared one **by name**; a refused bind **aborts the action** in F-41's form — named, the
action does not run, the fixture continues — and **the bind-by-body fallback road is removed.**

| certificate row | result |
|---|---|
| `DEFINE REFUSED` fires, `tnLoaded` only | **1, by name** ✅ |
| `tnPlain` silent **and still runs** | 0 refusals, prints `argument = ORIG` ✅ |
| `argument = 42` never printed | **0** — the action did not run ✅ |
| fixture continues | sentinel reached ✅ |
| bare fleet | **byte-identical**, 171 green ✅ |

**The fallback road was removed on evidence, not on taste:** measured on `tnLoaded`, it handed the
callee **the occupant** rather than the argument it was called with. A wrong answer delivered
quietly is worse than no answer delivered loudly.
⚠ **ONE JUDGMENT CALL, STATED SO IT CAN BE CHEAPLY OVERTURNED.** *"Refuses by name"* is ambiguous
between name-and-**strip** and name-and-**leave**. Taken as **leave**: F-41's own form is
name-and-decline, never name-and-repair, and the dispatch says the runtime tripwire *stays as a
defect detector* — which reads oddly if the define-time check is meant to guarantee it can never
fire. **Strip would also kill `minionWork/tripwireNeg`**, the negative control the seal owed since
SEQ 120, on the day it was built. If Tony wants strip it is one line, and the control needs a new
subject in the same stroke.

#### ITEM 3 — THE SELF-ADD GUARD'S HOME: **NOT BUILT, AWAITING TONY.** Recommended: move to the tripwire, one refusal site.
The evidence gathered for it, all measured: a refused bind **runs the action anyway**; the callee
reads through the pre-channel bind-by-body road; and on `tnLoaded` the value it reads is **the
occupant, not the argument passed**. Nothing is built.

#### ⚠⚠ F-45 RE-DIAGNOSED (SEQ 129) — the reasoning trail, kept
**The bracket was built** — a pending slot plus a push/pop stack, because the emitter's order is
`bindArg → saveFrame → selfcall → restoreFrame` and `bindArg` is emitted only `if (argument)` while
the frame pair is unconditional, so a stack pushed at the bind and popped at the restore desyncs on
the first argument-less jitted call. It is in `minionWork/f45Bracket.patch`. **It is balanced and it
runs — and `inlineSelfT` still refuses.** Held, not landed: the certificate said 0 refusals.

**The trace says why, in seven lines:**
```
GCHAN bind on rb                            <- outer bind succeeds, pending recorded
GCHAN push depth=1 entry=BOUND
ARGCHANNEL REFUSED on rb                    <- the RECURSIVE self-call refuses
OCCUPANT on rb: tag=rbArg  stackDepth=1     <- occupied by the OUTER activation
GCHAN push depth=2 entry=empty
GCHAN pop  depth=1 entry=empty
GCHAN pop  depth=0 entry=BOUND              <- restored correctly
```
⚠ **THE OCCUPANT IS THE CALL'S OWN OUTER ACTIVATION, AT STACK DEPTH 1.** Nothing leaked. The
argument attribute's `gGroup` is **ONE SLOT ON ONE SHARED BODY**, and a recursive call needs a
**stack** there for exactly the reason the frame bracket needs one for locals. **No amount of
restoring fixes that, because the outer bind is legitimately still live when the inner one arrives.**
⚠ **AND IT IS THE ONE-CHANNEL-ONE-MEANING FAMILY AGAIN:** the tripwire's *"union is not empty"*
carries two meanings — *someone else's data* and *my own outer frame* — and it cannot tell them
apart. The alarm is correct and its message is ambiguous.

**THE AFTERMATH, MEASURED ONCE AS ORDERED.** On a refused bind **the action RUNS** — no abort — and
the callee is bound by the old **bind-by-body** road:
```
AFTERMATH-JIT on rb: occupant gGroup=0x1051bee80 tag=rbArg ; falling back to bind-by-body
AFTERMATH-JIT on rb: after fallback the callee reads gGroup=0x1051bee80 ; ACTION PROCEEDS
kant8T: 18 aftermath lines, 9 of them ACTION PROCEEDS
```
So a refusal silently returns that one call to the pre-channel road. ⚠ **Whether the value delivered
is CORRECT is not established by this measurement** — the occupant and the fallback target resolve
to the same address here, and one is a holder while the other is what it points at. **Tony rules
whether refusal should abort.**

#### ITEM 2 — kant8T's NINE ARE THE FLIP'S. Attributed with a control build
| fixture | stroke 2 reverted (direct write), stroke 3 present | stroke 3 reverted, stroke 2 present | both present |
|---|---|---|---|
| `kant8T` | **9** | **9** | **9** |
| `inlineSelfT` | **1** | **0** | **1** |
| `jitJR` | 0 | 0 | 0 |

**`kant8T`: nine in every configuration — neither stroke 2 nor stroke 3. It is the FLIP.** The C10
inference stands and is now measured: the 09-01f *"zero refusals"* was taken on the `minionWork/`
probes and **`kant8T` had never been run under the flip at all.**
**`inlineSelfT`: the one refusal tracks stroke 3 and not stroke 2** — 0 only when stroke 3 is absent
— which is what C10 reported, and the re-diagnosis above says why: stroke 3 is what makes the jitted
self-call bind through the channel, so it is what first meets the recursion.

#### ITEM 3 — FRONTIER STATION 2 UNDER THE FLIP: **NOT F-45, NOT THE CHANNEL.** First recorded baseline
**RECORDED BASELINE, flipped frontier, 2026-09-02, and it is the first one that exists:**
`exit 0 · 1 PASS · 1 FAIL · stops at station 2 · ran-census 2 of 9`. The bare `10 PASS` remains the
certificate; this is the flipped ladder's own row from here forward.
**CLASSIFICATION — measured, not reasoned: `0` refusals and `0` channel binds in the whole frontier
run.** The argument channel is never touched, so F-45 is excluded outright. It reproduces with
stroke 2 reverted, so stroke 2 is excluded. **It is the flip proper.**
**MECHANISM — BEST GUESS, graded, not a remedy.** `incant/frontier:77-78` captures with `=` —
`frLiveLen = frLive.listLengtH;` — and the failing line prints `frLiveLen` and `frTwinLen` as **their
own tags**, so both locals carry no data. That is bear-trap #41's family exactly. ⚠ **What would
kill it:** `atypeT` under the flip shows the **`:=`** capture moving too (below), so "the flip breaks
`=` captures" is not sufficient on its own. ⚠ **What would promote it:** respelling those two lines
`:=` and re-running under the flip — **not done, because `incant/frontier` is ONE file, never forked,
and the dispatch said report, don't fix.**

#### THE PRE-REGISTERED TRY-AND-BUY BUCKET FIRED, AND ITS OWN THIRD OUTCOME IS THE ONE THAT CAME UP
`incant/atypeT`, bare baseline `65 / 65 / 1 / 64 / 0 / 65`, under the flip **`65 / 65 / 0 / 65 / 0 / 65`**.
The **bare** arm did not move; the **captured** arm did (`1 → 0`, `64 → 65`).
⚠ **THAT IS THE FIXTURE'S OWN PRE-REGISTERED `VOID`, WORD FOR WORD:** *"If the captured column moves
for reasons that have nothing to do with actionTypE, the two arms are no longer measuring one subject
and the row is UNINTERPRETABLE, not wrong. Report it as void and do not grade it."* **Reported void.
Not graded.** The useful residue is one fact, not a verdict: **under the flip, `:=` captures move
too**, which is what stops the station-2 guess from being promoted on its own.
⚠ **NOT IN SCOPE AND SEPARATELY OWED: `kant8T`'s NINE.** They are present with and without stroke 3,
so they belong to stroke 2 or to the flip itself, and they are **not yet separated** — one more
control build would do it. The likely reading, graded as inference and not measurement: the seal's
"zero refusals" was taken on the `minionWork/` probes and **`kant8T` had never been run under the
flip at all**, so this is the first look rather than a regression.

⚠ **AND A SECOND FLIP-ONLY FINDING FROM THE SAME PASS: THE FRONTIER STOPS AT STATION 2 UNDER THE
FLIP.** *"twin list length does not match the live rule, or is empty"*, with `frLiveLen` and
`frTwinLen` printing as their own tags — bear-trap #26's echo, so **both reads carry no data**.
Reverting stroke 2 with the flip still on reproduces it **byte-identically**, so it is the flip
alone on the landed state. ⚠ **No seal has ever recorded the frontier under the flip** — every
recorded `10 PASS` is BARE — so this is the **first measurement**, not a regression against a
previous one. It belongs to the flip campaign.


### F-44 (the bootstrapper borrows a copy) — `GroupMain.twk` uses `setGroup`'s copy as its only copy primitive
**Gloss:** bootstrap borrows setGroup's copy.
**Where:** `GroupMain.twk` lines **159-161, 165-167, 218-220, 290-292, 353/358-359, 400-402,
435-437** — seven sites, all the same shape:
```
    item.group = properties/delimiter;   <- setGroup COPIED here
    item       = item.group;
    modify(item,"}");                    <- the modify lands on the copy
```
**What:** the bootstrapper hand-builds the seed grammar in C++ and **never passes through
`aCTionDefinE`**, so it owns no copy of its own. It relies on `setGroup` copying a parented source.
Take that copy away and each `modify` mutates the **shared registry node** instead of a private
copy — bear-trap #22's family, arriving through a different door.
**Evidence, measured 2026-09-02 with a control, not reasoned:** Tony's SEQ 121 setGroup ruling was
built twice (as dispatched and as amended) and its certificate failed identically both times —
fleet **171 green → 4**, every fixture at exit 139. Bisect: with clause (a) alone reverted and
clauses (b)(c)(d) standing, the fleet read **171 green, the baseline exactly**. The crash is
`properties["stringBUFFER"]` reading **null** at `GroupMain.twk:466` — `properties` had been
clobbered by line 292's `modify` — so the bootstrap dies before `incant/setup` finishes parsing,
printing only `RunRulE: expected a method not include`.
⚠ **Two pairs alias into each other, which is the sharpest form of it.** Lines **159 and 165** both
do `item.group = grok/counter` and then modify one `"+"` and the other `"*"`; lines **353 and 357**
both take `grok/TraiT`. With the copy, two nodes and two modifiers. Without it, **one node, and the
second modifier overwrites the first** — two terms that must differ collapse into one.
⚠ **THE GAP WAS ALREADY WRITTEN DOWN and nobody connected it:** `materialiseTerms`' own comment in
`GroupActions.rtn` says *"The gap is the BOOTSTRAPPER, which hand-builds rules in C++."* It was
written about `rStuff`; it is equally true of the copy.
**Done-when:** the seven sites take an explicit copy of their own, so they say what they mean
instead of borrowing a side effect — **and then** `setGroup`'s copy branch can go. Until then the
SEQ 121 ruling is blocked on this and nothing of it is in the tree.
⚠ **NOT BUILT AND NOT PROPOSED AS A SHAPE.** The fix touches `GroupMain.twk`, which is outside SEQ
121's scope, and the shape is Tony's and Clay's to rule.
**Owner:** Tony / Clay — a ruling, not an errand.

#### THE CALLER CENSUS (SEQ 123 item 0) — measured 2026-09-02, no edits made
**Population:** every `setGroup` caller in the tree, taken from the **generated `.mm`** because
both spellings — dotted `X.group = Y` and bare `group = Y` under a `use`-scope — compile to the
same call, so the `.mm` is the only complete list. **64 sites: 44 core, 20 GUI.**

| class | count | where |
|---|---|---|
| **BORROWER** — reads the group back and mutates it | **6** | `GroupMain.twk` only |
| **aliased victim** — plain reference, poisoned by a borrower sharing its source | **1** | `GroupMain.twk:353` |
| **reference** — never reads the stored node back | **57** | everywhere else, GUI included |

**The six borrowers, with what each would silently become:**

| site | holder → source | modifier | without the copy |
|---|---|---|---|
| `GroupMain.twk:159` | `Limit.min` → `grok/counter` | `+` | **aliases 165** |
| `GroupMain.twk:165` | `Limit.max` → `grok/counter` | `*` | **overwrites 159's `+`** |
| `GroupMain.twk:290` | `DelimText.dtext` → `properties/delimiter` | `}` | **clobbers `properties`** |
| `GroupMain.twk:357` | `Attributes` → `grok/TraiT` | `+` | **poisons 353** |
| `GroupMain.twk:400` | `define.definitions` → `grok/DefinE` | `+` | stamps the **`DefinE` rule** |
| `GroupMain.twk:435` | `InitiatE` → `grok/RunRulE` | `+` | stamps the **`RunRulE` rule** |

⚠ **The `TraiT` pair is the cleanest exhibit and is sharper than the `counter` pair.**
`NewGroup` takes `grok/TraiT` at **353 with no modifier** — it wants exactly one trait. `Attributes`
takes the same `TraiT` at **357 and stamps it `+`**. With the copy, two nodes and one modifier each.
Without it, **one node, and `NewGroup` silently becomes `TraiT+`** — a grammar rule changing arity
because a different rule was defined after it.
⚠ **`GroupMain.twk:218` looks like a borrower and is NOT**, which is why the census was read by eye
and not counted by grep: its source is a freshly-minted `new("tik")` with **no parent**, so the old
`setGroup` already took its no-parent branch and stored the node directly. It needs no copy and
never had one. **6 borrowers, not 7** — the earlier report said seven and this corrects it.
⚠ **Every read-back outside `GroupMain` is an UNWRAP-TO-READ** (`if x.isGROUP x = x.group;`), never
a read-back-then-write. That is the idiom-family check rule H9 asks for, run across all `.twk`/`.rtn`.
**GUI: zero borrowers** — all 20 sites are references, so Tony's own pile is clean on this axis.

#### THE MEASUREMENT (SEQ 123 item 0, second half) — one line, with controls
**Do the seed grammar's rules re-enter `aCTionDefinE` after bootstrap? FIVE OF THE SIX BORROWER
HOLDERS NEVER DO — so clause (b) cannot reach them, and the fix must live in `GroupMain`.**

Measured on a **one-entry directives build** (a `cerr` of `NewGroup.tag` at `aCTionDefinE`'s
`if Attributes` anchor), installation verified in the generated `.mm` before the build per
bear-trap #30, then `groupDirectives` restored **byte-identical by md5**, retok'd bare, rebuilt,
and the bare binary verified live against the fleet.

```
465 aCTionDefinE firings in one oneTest run
Limit 0 · Attributes 0 · InitiatE 0 · DelimText 0 · NewGroup 0 · define 1
positive control  JSONfield 1 · Xpress 2 · StatemenT 2      negative control  zzzNotARule 0
vacuity control   other grammar-file rules DO fire: counter 1 · GrouP 1 · NumbeR 4 · debug 1
```
⚠ **The vacuity control is what makes the zeros mean anything.** All six holders are re-listed in
`incant/grammar` with the *same* modifiers the bootstrapper applies (`Attributes=TraiT+;`,
`InitiatE=RunRulE+;`, `define … definitions=DefinE+ …`), so a reader would expect them to fire. Some
grammar-file rules do fire and these do not — **it is a split, not a clean no**, and the split is
`incant/designDocs`' `parentPopulationSplit` seen from another angle.
⚠ **AND THE ANSWER IS ROBUST EVEN IF THE SPLIT LATER MOVES, because ORDER decides it independently:**
`bootstrapper()` builds the seed rules and runs every `modify` at `GroupMain.mm:152-437`, and only
*then* parses a file, at `:443`. **A definition-time copy cannot undo a mutation that already
happened at bootstrap.** So clause (b) is not the fix here whether or not a rule re-enters.
⚠ **RE-MEASURED RATHER THAN CITED, and it was worth it:** the tree's existing claim pairs `NamE` and
`NumbeR` as equally inert. This run reads **`NamE` 0 and `NumbeR` 4**. Not chased — recorded, because
the pairing is cited elsewhere and one of the two halves is wrong.

**Shape is Tony's to rule** — explicit copies at the six sites with or without `rStuff`, or a shared
helper. Nothing is built and no shape is recommended.

#### ⚠ RULED AND BUILT (SEQ 124) — THE `embed` PRIMITIVE WORKS. TWO ROWS MOVED, ONE IS A FIX
**Ruled:** `GroupItem::embed(g)` — copy when `g` is a rule (body shared, `parent = this`,
`affiliation = isEmbedded`, fresh `rStuff`), store `g` itself otherwise. `setGroup` is the bare
assignment. Built as one stroke with 1(a); patch preserved at `minionWork/embedStroke.patch` so it
replays exactly. **Reverted whole under the stop clause because the fleet is not byte-identical** —
not because it is broken.

| certificate row | result |
|---|---|
| frontier | **exit 0, 10 PASS** ✅ |
| canary | **326** ✅ |
| `kant8T` and `pointerT` (named) | **31 green, zero failures** ✅ |
| bare fleet byte-identical | **169 / 171 — two rows moved** ❌ |

**The bootstrap survives**, which is the whole of what F-44 was blocking: 171 → 4 became 171 → 169.

**BISECT WITH A CONTROL — CLAUSE (b) IS LOAD-BEARING, AND BY A LARGE MARGIN.** With (b) neutered
and (a) plus the `GroupMain` conversions standing, the fleet reads **47 green**. So the
definition-side copy is not a tidy-up beside `embed`; it is what restores at definition what
`setGroup` stopped doing at runtime. **(a) and (b) are one change and cannot ship apart.**

**GroupMain sites converted — 7 of 8, enumerated by reading:**
`:159` `Limit.min`→`grok/counter` · `:165` `Limit.max`→`grok/counter` · `:290`
`DelimText.dtext`→`properties/delimiter` · `:353` `NewGroup`→`grok/TraiT` (the non-borrower) ·
`:357` `Attributes`→`grok/TraiT` · `:400` `define.definitions`→`grok/DefinE` · `:435`
`InitiatE`→`grok/RunRulE`. All seven sources carry `setRuleStuff()`, so all are rules — **checked,
not assumed**, including `properties/delimiter`, which lives in a non-rule registry and would have
slipped through `embed`'s else-branch had it not been one.
**`:218` NOT converted:** its source is a freshly-minted `new("tik")` with no parent and no
`setRuleStuff`, so it is not a rule; `embed` would take the store-it-itself branch anyway and the
plain assignment says so more directly.

**ROW 1 — `holderT` row 3: THIS IS THE FIX ARRIVING, AND THE FIXTURE SAYS SO IN ADVANCE.**
It moved from its pinned `argument` to **`htWindow`, the value it declares it wants.** The fixture's
own prose: *"ROW 3 IS PINNED AT THE WRONG ANSWER ON PURPOSE … WHEN THE FLIP LANDS THIS ROW GOES RED
— that is the fix arriving, not a regression. Re-pin to htWindow, with the sentence, and say so."*
⚠ **THE SENTENCE IS THAT IT ARRIVED WITHOUT THE FLIP.** `gNoUnwrap` is **0** in this build.
Mechanism, pointed at: `runAction` binds `ruleArg.group = argument`; the old `setGroup` copied a
parented source and reparented the copy onto the holder, so `argument.parenT` read **the holder**.
The bare assignment stores the subject itself, so `.parenT` reaches its real parent. **The
`setGroup` copy was part of the carrier defect this campaign exists to cure, and 1(a) cures this
much of it on its own.** The re-pin is Tony's — its stated trigger was the flip, and the trigger
turned out to be wrong.

**ROW 2 — `anyOrNum.target`: ONE LINE, `ANSWER 1` → `ANSWER ANYorNum`, AND IT IS NOT CLASSIFIED.**
The census row (`4 attempted, 0 refused`) stays green and the generated bodies match byte for byte;
only the final answer line moved. Two readings and **no instrument here separates them**:
- **REGRESSION** — the generated body no longer runs, so no answer is produced.
- **ASSERTABILITY** — the body still runs, the answer now arrives as a NODE rather than a value, and
  `print` follows it (law 1), yielding the tag echo. `parseAnswer = argument(ruleText)` uses **`=`**,
  which bear-trap #41 has just measured as capturing nothing from a data-less field.
⚠ **REPORTED UNGRADED RATHER THAN GUESSED**, per the refusal to grade a voided control. The row's
own charter says the answer exists to *"catch a body that compiles and then does not run"* — so
which reading is right decides whether that assertion still holds, and that is a ruling.

#### ⚠⚠ GATE 2 MEASURED (SEQ 125) — THE SPELLING IS NOT THE CHANNEL. THE STROKE IS HELD
Ordered: respell `parseAnswer := argument(ruleText)`, run once, read ANSWER. **Two control arms
were added and pre-registered first**, because a two-arm reading cannot tell *"`:=` fixed it"* from
*"`:=` always read 1 and `=` was never the channel"*.

| arm | binary | spelling | ANSWER |
|---|---|---|---|
| A | baseline | `=` | **1** — the pinned target |
| B | baseline | `:=` | **1** — and **byte-identical** to the whole target |
| C | `embedRule` | `=` | **ANYorNum** |
| D | `embedRule` | `:=` | **ANYorNum** |

**Arm B is what makes this a finding.** `:=` reads `1` under the baseline machine and `ANYorNum`
under the `embedRule` machine, so **the operator is irrelevant and the MACHINE changed the answer.**
Bear-trap #41 is **excluded** as the explanation — named because it was the pre-registered reading
and it lost. **VOID is excluded too:** arm B matches the target byte for byte and arm D differs in
one hunk, line 19, ANSWER only, so the respell moved no other line under either machine.

**THE BODY'S WITNESS — generation is intact and EXECUTION is not:**
```
compile census: 4 attempted, 0 refused     unchanged
WITNESS compiled 1                         compile DID run on the rule
generated bodies                           byte-identical, every line
CodE = { if  exponent() AND sign() AND power(); return runRuleAction(this); }
ANSWER                                     1 -> ANYorNum
```
The body is generated, compiled and attached identically, and what comes back from invoking it is
**the rule** rather than an answer. That is exactly what `pop.sh`'s own comment says the row was
minted to catch: *"the answer catches a body that compiles and then does not run."*

⚠ **NOT DIAGNOSED, AND NOT GUESSED AT.** Reproduction proves the symptom, never the cause.
**Measured:** the answer is the rule node, under both spellings, on a build whose only difference is
that `setGroup` stores instead of copying and definition copies embedded rules. **Not measured:**
which of the two clauses does it, and whether the body executes and returns the wrong thing or does
not execute at all. ⚠ **An (a)-only bisect cannot answer it** — (a) without (b) is the 47-green
build — **so the discriminator has to be built rather than selected.**

**THE RENAME LANDED CLEANLY.** `embed` → `embedRule` throughout (method, `groups.ext` mirror, the
seven `GroupMain` sites, clause (b)); the renamed build reproduced C4's result **exactly** — same
two rows, no others — so the rename is not in the blast radius and the bisect stays clean.
`minionWork/embedStroke.patch` now carries the renamed form and replays as-is.

⚠ **THE `holderT` RE-PIN IS RULED BUT NOT LANDED, for a mechanical reason.** At baseline row 3
genuinely reads `argument`, so re-pinning to `htWindow` now would turn the **clean baseline red** on
a row the shipped machine cannot satisfy. **The re-pin lands in the same stroke as the patch, never
before it.** Recorded so the ruling is not misread as unexecuted.

#### ⚠⚠⚠ THE DISCRIMINATOR (SEQ 126) — `anyOrNum` IS NOT A REGRESSION. IT IS THE SAME FIX AS `holderT`
**Four lines settle it.** `minionWork/anyOrNumCam`, a minimal delta from the fixture, run on both
builds:

| build | (i) field `generateParse` installs on | (ii) field `argument(ruleText)` invokes | body ran? | returned | ANSWER |
|---|---|---|---|---|---|
| **baseline** | field **#1**, body #2 | field **#23**, body #2 | **YES** | node tagged **`true`** | `1` |
| **`embedRule`** | field **#1**, body #2 | field **#1**, body #2 | **YES** | node tagged **`ANYorNum`**, #25/#26 | `ANYorNum` |

**"Different fields, one body" is exactly right — and it describes the BASELINE.** The stroke
**converges them.** At baseline the invocation reaches a **copy** of the field that was parsed
against; under `embedRule` it reaches **the field itself**, same raw pointer.

**`runRuleAction` has exactly two returns** (`GroupRules.mm:13537`), so the ANSWER *is* a read of
which branch was taken — no probe needed for it:
```
if ( ruleStuff->label ) { if ( aMethod ) ...; return ruleStuff->label; }
return trueResult;
```
Baseline reaches a copy whose `rStuff` carries no label → **`trueResult`**, a node literally tagged
`true`, printing `1`. `embedRule` reaches the real field, whose `rStuff` carries the label the parse
just wrote → **the label**, a distinct node tagged `ANYorNum`.
⚠ **AND `runRuleAction` CONSULTS `builtinParsE`'s rStuff, NOT THE FIELD'S** — `if (pMethod)
ruleStuff = pMethod->getRStuff();`. `builtinParsE` parks on the **shared** child list by the
minted-data ruling, so it survives a face change; measured **PRESENT** on the invoked field in both
builds. That is a second, independent reason the per-field-rStuff-under-a-*definition*-copy story
does not hold: the copy that mattered is the **runtime carrier copy**, and 1(a) removes it.

**⚠ THE BODY RUNS UNDER BOTH BUILDS, so the failure the row was minted to catch is NOT occurring.**
The marker was emitted into all four generated bodies and printed by name per rule before any
conclusion was drawn from an absence. `1` was never a parse answer — it was the `trueResult`
fallback, taken because the invocation reached a copy. **The row's pinned value was recording the
carrier defect, exactly as `holderT` row 3 was, and neither fixture knew it.**

**PREDICTIONS GRADED:** (1) `rStuff` — **RIGHT**, read at `Generate.rtn:432-445` /
`GroupRules.mm:13878+`, `ruleStuff->parseMethod = …` beside `ruleStuff->actionMethod =
field->groupBody->gMethod`. (2) different fields, one body — **RIGHT, of the baseline.**
(3) body absent — **WRONG**, it runs under both. (4) rStuff empty — **WRONG**, it is populated and
its label is what comes back.
**So the offered ruling — parse method to the body, or (b) carries it — is not needed. Nothing is
broken.** What is owed is a **re-pin**, and it is Tony's: `ANSWER` moves from the ambiguous
`trueResult` sentinel to the captured parse label. ⚠ **The label is the stronger H4 witness**, since
`trueResult` is also returned when there is no `rStuff` at all — but that is an argument, not a
ruling, and the pin is not Clod's to move.

⚠ **A PRE-REGISTERED PREDICTION OF CLOD'S FAILED, AND THE FAILURE IS USEFUL.** Registered in
`ipc/` before the build: that (b) without the `isLocal`/`isLabel` exclusion would move `kant8T` or a
coded-action row, because `aCTionDefinE` gives the `this` local its group with `grup.group = NewGroup`
and `NewGroup` is a rule, so `this` would become a copy. **`kant8T` is green and 31 named rows are
unmoved.** The concern was a causal claim inferred from a mechanism, it was wrong, and **the
exclusion is dropped rather than carried on a hunch.** (b) ships as dispatched.

### ✅ F-43 (the guard that crashes) — CLOSED 2026-09-01, fixed and certified
**Fix:** `Instruct.rtn` `opAddPointer` — the refusal now names `target.tag` explicitly instead of
a bare `tag`, which is what every other F-41 guard resolves to (`opMultiply` generates
`target->groupBody->tag`). One identifier.
**Certified by driving the arm, not by reading it:** `minionWork/probeAddPtrNull` went
**exit 139 → exit 0**, and the refusal now prints
`ERROR Operator +* failed on apBag and a refused operand`, with the sentinel reached.
**Fleet:** `pointerT` row **F2** plus a text witness in `pop.sh` — the row F1 was never able to
be, since `+*` on an undeclared name mints a local (bear-trap #39) and never yields a null.
**Original entry follows, for the trail.**

### F-43 (the guard that crashes) — `opAddPointer`'s null refusal dereferences null
**Where:** `Instruct.rtn:159` `opAddPointer`, the `if !argument` arm; generated as
`GroupRules.mm:9123`.
**What:** the arm F-41 added so a null operand would be refused BY NAME instead of crashing
**contains the crash**. `GroupItem *ptr = 0;` at the top, and the refusal prints
`ptr->groupBody->tag` — `ptr` is not assigned until two lines BELOW the guard. In the tok
source the argument is spelled as a bare `tag`, which resolves to the last-mentioned field
(`ptr`, declared first) rather than to the operand the message is about. Bear-trap
"tok bare-field resolution: last-mentioned wins", landing in the one arm nobody drove.
**Evidence:** MEASURED, not read — `minionWork/probeAddPtrNull` does `apBag +* *apLeaf`, where
the star on a bare leaf refuses and yields null (the refusal `starT` S4 pins). Result:
**exit 139**, the `ERROR unary *` line prints, **no `ERROR Operator +*` line, no sentinel**.
⚠ **REACHABLE BY DESIGN, NOT BY CONTRIVANCE.** The operator's own comment says the guard exists
*"because `a +* *b` is now an ordinary thing to type"* — which is exactly the expression that
crashes it.
**Done when:** the refusal names the OPERAND, not `ptr` — and a fixture drives the arm, since
what hid this is that nothing ever did. `pointerT`'s F1 uses an undeclared name, which
bear-trap #39 mints as a local, so it never produces a null.
**Owner:** unassigned. **Size:** one identifier in one `cerr`, plus a row. **Good minion
candidate.**

### F-42 (the second "off") — the next seal's housekeeping owes it, and only one of the two was measured
**Where:** `docs/wakeup.md`, the next seal's housekeeping block. The 2026-09-01e seal's
housekeeping already records one "off" — *"the iCloud `Documents` twin was scrubbed after a
verified 458 MB copy to `~/iCloudDocs-retired-2026-09-01`"* — and that one **was** measured.
**What:** there is a SECOND, different "off", and it is not in any seal. **System Settings →
name → iCloud → iCloud Drive → "Desktop & Documents Folders" was STILL ON at ~15:xx on
2026-09-01**, after the twin was scrubbed; **Tony switched it off himself on 2026-09-01**, on
Clay's instruction, and Finder then found `Documents`. So the scrub did not turn the sync off —
it emptied what the sync was serving, and the sync stayed on for another day.
⚠ **THE POINT OF THE ROW IS THE ASYMMETRY, not the setting.** Written carelessly, the record says
"off" twice and a reader takes them for one event with one measurement behind it. The scrub was
measured; **the setting's prior ON state is Tony's report and was never measured** — by the time
anyone looked it was already off. What Clod measured is only the AFTERMATH, on 2026-09-01:
`~/Documents` a real local directory, 15 items / 1.6 GB, `Wiki` and `PDFs` and `Codex` present;
`~/Desktop` empty but for `.localized`; iCloud Drive's leftover `Desktop/` holding 8 KB of
`.DS_Store` and `.localized` and no `Documents/` at all; `~/iCloudDocs-retired-2026-09-01` intact.
**Done when:** the next seal's housekeeping carries both events as two lines with their grades
attached — the scrub MEASURED, the setting's ON state REPORTED, the aftermath MEASURED — rather
than one line reading "off".
**Owner:** whoever writes the next seal. **Size:** two lines of housekeeping. **Off-repo subject,
in-repo record — none of it is repo material and that is exactly why it needs saying once, well.**

### F-4 — `docs/gui.md` (retired 2026-11-11, git c3180398) cites files a fresh clone no longer receives
**Where:** `docs/gui.md (retired 2026-11-11, git c3180398):729` and `:818`, citing `Aside/WithJIT/ParseXML.rtn` as the verified
track-builder to "bring in before porting". Also `docs/plg-*-recon-2026-05-29.md` citing
`Aside/BeforeSimple/ParseXML.*`.
**What:** `Aside/` and `BackupIncant/` were ignored and untracked 2026-08-16 (`b1482ff`, `2364b05`).
Files remain on disk here and in history everywhere, but not in a bare clone's working tree.
**Done when:** those citations say how to recover the file
(`git show <ref>:Aside/WithJIT/ParseXML.rtn`) instead of naming a path.
**Owner:** unassigned. **Size:** doc edit, three references. **Good minion candidate.**

### F-6 — the correction owed to commit `6212a71` (folds into the next landing)
**Where:** the message of `6212a71`.
**What:** it flags `Generate.rtn`'s removal of `parseRule`'s jitting gate as a running-code change.
**That is wrong.** `jitting` is raised only inside `jitRunAction`, so during parse it is false, and
`if jitting && jitRunAction(field); else result = processAction(field);` is behaviourally identical
to `result = processAction(field);`. The removal is inert in every reachable configuration.
**Done when:** recorded in a later commit message (history is pushed; the fix is a record, not a
rewrite).
**Owner:** Clod. **Size:** one paragraph.

### F-9 — census the conditional clears: which are true-conditional, which are safe only by vacancy
**Where:** tree-wide, `.rtn` and `.twk`. The pattern is `if <something> { ... clear() ... }`.
**Why:** F-1's defect was exactly this shape. `aCTionParens` cleared its node **only when an
ExpressioN was present**. That was correct for years — not because the condition was right, but
because the unclear path happened to leave an EMPTY node. The labelled-literals change put
attributes on that node, the vacancy ended, and the conditional clear became a live bug three
files away in `audit()`.
**The classification wanted, one row per site:**
  - **true-conditional** — the clear genuinely should not happen on the other path. Safe.
  - **safe-by-vacancy** — the other path is only harmless because the node happens to carry
    nothing. ⚠ **These are the live ones.** Any change that gives the node content arms them, and
    the failure surfaces somewhere else entirely.
**Model for the fix when one is found:** `aCTionBraced`, which has always cleared unconditionally
and was never exposed. The repair for `aCTionParens` was to match it — two lines.
**Done when:** every site is classified and the safe-by-vacancy ones are either made
unconditional or annotated with what keeps them vacant.
**Owner:** unassigned. **Size:** census first, then per-site. **Good minion candidate** — the
classification is mechanical once the pattern is stated.

### F-26 — what the 2026-08-19 `Generate.rtn` template audit did NOT touch, and why each one is Tony's
**Context:** Tony's finding — `parseSet` was derived from `RuleStuff`'s `testSet` and kept half of
it — generalised into a walk of every method in the file against its template. The transcription
omissions were repaired in the same pass (see the block above `parseAny`). **These five are the
residue: divergences that are real but that I cannot tell from deliberate adaptation, so nothing was
changed.** ⚠ **All READ-grade.** Nothing in this file is reachable until a walk calls `setParse`, so
none of it has been run; the template diff is the control.

**1. The rule action fires TWICE on the generated path.** `setParse` parks `actionMethod = method`;
`parseSetLabel` and `runRuleAction` each fire it. But `parse()`'s generated fork
(`GroupItem.twk:1334-1337`) then calls `fireLabelMethod(ruleStuff)`, which fires the **same**
`method` on the **same** label. Two calls, one label — and `fireLabelMethod`'s own header claims to
be *"THE RULE ACTION, and the ONLY site that fires one"*, which is false while `actionMethod`
exists. Same shape for the attach: `parseSetLabel` does `parentLabel +% label` and the fork then
calls `attachLabel`. **Either the `actionMethod` channel or the fork's two calls is the one that
should go, and that is a design call.**

**2. `setParse`'s dispatch order is not `setTestMatch`'s.** Three differences: (a) the `data` switch
is the **`else`** arm, not `or data`, so a rule with `data == 0` that reaches it is bound
`parseString`; the template's last arm is `or !contents() if !isMethod testMatch = testString;` and
**both** guards are absent. (b) `isCondition` / `parseACTION` / `groupList` are tested **before**
data, where the template tests data third — so a rule carrying data **and** one of those flags gets
a different executor from the one the interpretive path would pick. (c) no `isMacro →
setMacroValue` arm; that one is documented in the header (*"For now does not handle macros"*) and is
listed only so the set is complete.

**3. Four parse methods never call `checkInput()`** — `parseAction`, `parseCondition`, `parseRule`
(`parseUpTo` was the fourth and was repaired, because it reads the input stream directly). On the
interpretive path `parse()` called it before `testMatch`; on the generated path **nothing does**,
and `checkInput` is what mints `rStuff.label`, sets `hereAt`, runs the skip pass and evaluates the
guard. **`parseRule` is the one that matters** — every walked grammar rule binds it, and its tail
reads a `label` and a `hereAt` that nothing on that path has written. Not repaired here because
minting a label inside `parseRule` changes the generated-path contract: what `runRuleAction(this)`
hands back, and what the fork's `sukcess = label != 0` then reads.

**4. `parseRule`'s local-clear guard differs from `processAction`'s in three places.** Template
(`GroupActions.rtn:667-669`): `isLocal && !isLabel && !noPrint && groupBody != action.groupBody`,
with `action = code` set immediately above it. `parseRule`: `isLocal && !isRule && groupBody !=
field.groupBody`. So `!isLabel` became `!isRule`, `!noPrint` is gone, and the self-comparison is
against the **rule** where the template compares against the **CodE**. The template's fill-down loop
(label → locals, which is what sets `isLabel`) has no counterpart at all — and that part is almost
certainly deliberate, since `parseRule` runs at parse time when there is no label to fill down from.
**Which is exactly why the other three are listed rather than guessed at.**

**5. A `*` term matching zero occurrences FAILS on the generated path.** `testMacro`'s
`if counter && counter >= min` cannot succeed at counter 0; interpretively `parse()`'s `matchFailed`
block rescues it (`if !sukcess && kount >= min sukcess = true`). The generated fork `goto
generatedExit`s **past** that block. Restoring `testMacro`'s loop this pass inherits the gap rather
than creating it. Same family as the rung-6 repetition tripwire already noted at `GroupItem.twk:1256`.

### ⚠ THE SITES, ADDED 2026-08-20 so Tony reads rather than hunts — one line each, all re-grepped today

| # | the divergence | read here | against this template |
|---|---|---|---|
| 1 | rule action fires twice | `Generate.rtn:351` parks `actionMethod`; `:249` (`parseSetLabel`) and `:294` (`runRuleAction`) each fire it | `GroupItem.twk:1335-1337` — the fork then calls `fireLabelMethod` (defined `:1000`) **and** `attachLabel` (`:1087`) on the same label. The false claim is the header at `:969` |
| 2 | dispatch order | `Generate.rtn:345` `setParse`'s arms | `RuleStuff.twk:238` `setTestMatch` |
| 3 | no `checkInput()` | `Generate.rtn:5` `parseAction`, `:128` `parseCondition`, `:168` `parseRule` — **`parseRule` is the one that matters** | `GroupItem.twk:1342`, where the interpretive path calls it before `testMatch` |
| 4 | local-clear guard | `Generate.rtn:205` — `isLocal && !isRule && groupBody != field.groupBody` | `GroupActions.rtn:672` — `isLocal && !isLabel && !noPrint && groupBody != action.groupBody` |
| 5 | `*` at zero fails | `RuleStuff.twk:312` — `if counter && counter >= min`, unsatisfiable at 0 | `GroupItem.twk:1395` — the rescue `if !sukcess && kount >= min sukcess = true`, which `GroupItem.twk:1338`'s `goto generatedExit` jumps **past** |

### ⚠ AND 1 AND 5 ARE NOT MINTABLE AS FIXIT INCANTATIONS YET — measured 2026-08-20, and this is the finding, not an excuse

Both are **generated-path run-time** claims, so demonstrating either needs a parse that actually
executes through a bound `parseRule`. **There is no command that drives one.** `incant/setup`'s
registry exposes `setParse`, `parseMethod` (`parseRuleMethod`) and `parseTerms` (`parseTermCount`);
the only thing that drives a real parse is a **file include**, so a fixture would have to carry its
own corpus file — which must be registered in `incant/setup`'s `fILEs` registry (bear-trap #28's
fourth row), in Tony's live-read file. **That is a build, not a mint**, and it plausibly belongs
behind F-31's ruling since the whole generated path is gated there.

**⚠ AND `walkPhase`'S HEADER IS STALE ON THE PREMISE THAT WOULD HAVE STOPPED THIS.** It states that
it *"does not call `setParse`"* because *"`setParse` binds `parseRule`, and `parseRule`'s
not-an-action arm dereferences a null, so the first rule that is reached through it takes the process
down."* **Re-measured: it does not.** `incant/parseClass` binds all 239 fields and is a green fleet
row, and a fresh probe bound the same 239 and then ran an `include` **at exit 0**. Binding is safe;
what is untested is a parse *through* the bound methods. Dated-fact rot, same shape as the
`ipc/`-gitignored row — the header should be corrected by whoever next touches that file.

**⚠ THREE VOID CONTROLS WERE BUILT AND DISCARDED GETTING TO THAT SENTENCE**, reported rather than
graded: an `if "$arm" eq "bind";` guard inside the driver **did not discriminate** and both arms
bound 239; `showBody(Utilities["flatten"])` printed `BODY showBody`, the lookup echoing its own tag
(bear-trap #26's family); and `include(utilities)` after binding **returns without anything
observably arriving**, so "survived" is not "parsed". None of the three is evidence about F-26.

**Done when:** each of the five has a ruling — repair, or a line in `Generate.rtn` saying the
divergence is intended and why. **Owner: Tony** (his file, his intent). **Size:** rulings, then small
edits. **For 1 and 5 the ruling can be read off the sites above; the runnable demonstration is owed
an instrument first.**

### F-35 — ✅ CLOSED 2026-09-01 by discriminator 2 — it was CODEGEN DRIFT FROM ONE OUT-OF-REPO LINE
**Verdict:** SEQ 100 C1. Discriminator 1 (same binary?) answered SAME — `pop.sh` resolves
`${INCANT:-$HOME/bin/incant}` and the md5 matched the scratch board's byte for byte, so not a
tooling row. **Discriminator 2 (same codegen?) answered DIFFERENT, and closed it:**

| build | `auditMissingRules`, GroupRules.mm:2217 |
|---|---|
| incumbent `b0fca3d` | `if ( entry->groupBody->flags.isRule && !entry->rStuff )` — **RAW field, IMMUNE** |
| current | `if ( ... && !entry->getRStuff() )` — accessor |

⚠⚠ **AND IT CORRECTS THE R3 COMMIT, WHICH GOT THE STORY BACKWARDS.** R3 claimed *"the audit was
constructing an rStuff for every node it reported as missing one"*. **False for the incumbent** —
the audit read the raw field and never constructed. That became true only *after* `getRStuff` was
added to `groups.ext`'s external `GroupItem` mirror, in the same commit. **The claim was measured on
one build and cited as a timeless fact about another**, which is precisely the re-measure-before-you-
cite failure this project already keeps a ledger for.

**What actually produced the 0/801 reading:** on the incumbent, `auditMissingRules` was immune but
the **~137 accessor sites around it were not**. A heavy preamble parses a great deal before `audit()`
runs, and every `if !x.rStuff` existence test along the way silently constructed — so the audit read
a tree that everything else had been mutating. **The corruption was upstream of the audit, never
inside it.** Confirmed by preamble-dependence: on the pure binary, light and heavy preambles both
report **10 missing / 4 loose**; on the incumbent, heavy reported **0 / 801**.

⚠ **THE MIRROR LINE'S REACH, MEASURED: 8 `getRStuff()` call sites before, 137 after.** One line in a
file outside this repo moved ~129 reads from the raw field onto the accessor. Harmless while the
getter is pure; a tree-wide mutation the day anyone puts work back into it. **A standing fleet row
now pins the raw-read count at 30 so this drift goes RED at the next retok** instead of being
rediscovered as an audit mystery. H7 control: under the incumbent mirror the row reads 136.

**Status:** closed. Stays one cycle for the trail.

---

### F-35 (superseded) — the original open row, kept for the reasoning trail
**Where:** `Commands.rtn` `auditRStuff` (the `audit` command) and `GroupActions.rtn`
`auditMissingRules`. Surfaced 2026-08-31 while measuring the `getRStuff` purity ruling.

**What:** the same command, on the same binary, reports two different boards depending on the
preamble it is run under — and the *incumbent* constructing getter made the difference enormous.

| binary | scratch (`include unitTests/utilities`, `search reset stack Grokking UnitTests Utilities`) | `pop.sh`'s audit row |
|---|---|---|
| incumbent (getter constructs) | **0 missing, 801 loose** | **10 missing, 4 loose** |
| pure getter (shipped) | **10 missing, 4 loose** | **10 missing, 4 loose** |

**Read the incumbent's scratch row.** `0 missing / 801 loose` is exactly the signature of an
audit that repairs as it counts: `auditMissingRules`' test is `if entry.isRule && !entry.rStuff`,
which tok renders `!entry->getRStuff()` — so on the old getter **asking created one**, no rule
could ever read as missing, and every non-rule it had touched then read as *loose*. Mechanism and
numbers agree in both columns.

⚠ **BUT `pop.sh`'S ROW DID NOT MOVE, ON EITHER BINARY, AND THAT IS THE UNEXPLAINED PART.** If the
corruption were simply "asking creates", it should have zeroed the missing count on *any* board.
It did not zero `pop.sh`'s. So the two runs are walking different boards, or the two audit
functions differ in how they read (one may use a raw passthrough and be immune) — **both are
guesses and neither has been checked.** Recorded as an open discrepancy rather than explained.

**Why it matters even though the shipped number is unmoved:** the campaign's certification gate is
an audit number. A number produced by an instrument whose reading depends on which preamble ran
first is not a gate. The purity ruling closes the repairs-while-counting half; **it does not
establish that the remaining number means what the gate assumes.**

**Evidence:** exhibit is four runs — two binaries × two boards — reproducible from the table above;
`genParse.rtn`'s `unresolvedTerms` header independently records the old getter being *caught in the
act* corrupting a term census.

⚠⚠ **A STRONG CANDIDATE MECHANISM, FOUND AFTER THE ROW WAS WRITTEN AND GRADED AS A CANDIDATE, NOT A
CONCLUSION: WHETHER A `.rStuff` READ WENT THROUGH THE CONSTRUCTING GETTER WAS FILE-DEPENDENT.**

Adding `getRStuff` to `groups.ext`'s external `GroupItem` mirror on 2026-08-31 **changed codegen in
`RuleStuff.mm` at 26 lines** — `term->rStuff` became `term->getRStuff()`. So before that commit,
those sites read the **raw field** and were **immune** to the construction, while `GroupRules.mm`'s
sites went through the accessor and were not. Bear-trap #11 exactly: `groups.ext` affects codegen,
is out of repo, and can never appear in a Groups `git status`.

**A residual immune population still exists — 21 hand-written passthrough sites that bypass the
accessor entirely** (`GroupRules.mm` 19, `GroupItem.mm` 1, `RuleStuff.mm` 1, counted 2026-08-31
after a full sweep). **So "does this read construct?" had at least three different answers depending
on which file the line lived in and what the out-of-repo mirror said that week.**

⚠ **This is a candidate for the discrepancy and is NOT established as its cause.** It would explain
two audit paths disagreeing, and it is one grep from being checked — find which rendering
`auditRStuff` and `auditMissingRules` each compiled to on the incumbent binary. **Check it before
building on it**: the ledger for reasoning on top of an unmeasured premise in this codebase is
four rulings dead in one day.

**Done when:** one process runs both audits on both boards with the population printed per registry,
and the discrepancy is either explained or one of the two audits is retired. ⚠ **Pair it with a
control that must NOT move** — a board with no non-rules, where "loose" is 0 either way — so a fix
that merely changes both numbers together cannot pass.
**Owner:** unassigned. **Size:** one fixture, no build. **Minion-ready.**

### F-37 — ✅ CLOSED 2026-09-01 — RETIRED IN FULL on the zero branch. `tokened`/`captureSpan` is the live road.
**Where:** `GroupActions.rtn:1772` `extern GroupItem tokenize(GroupItem label)` — the glom that
flattens a parent label's components into a token. Bound at `GroupMain.twk:172-173`
(`strap = new("tokenize"); method = tokenize;`), mirrored inertly at `incant/grammar:34`.

**THE MEASUREMENT (2026-09-01, ephemeral counter, reverted and rebuilt bare before certification):**

| run | probe installed | `tokenize` firings |
|---|---|---|
| the whole fleet | ✅ | **0** |
| a names+numbers-heavy fixture | ✅ | **0** |
| `incant/oneTest` | ✅ | **0** |
| `incant/parseClass` (237-row census) | ✅ | **0** |
| a fixture DEFINING a rule with a literal `tokenize` term | ✅ | **0** |

The `PROBE INSTALLED` marker printed unconditionally from `stopParsingInput` on every run, so a zero
reading is distinguishable from a missing instrument (rule H4).

**⚠ THE MECHANISM, AND IT IS STRONGER THAN THE COUNTER.** `NamE` and `NumbeR` are built in
`GroupMain.twk:228-258` with **`tokened = true`** — a *flag* — and **no `tokenize` term**. Their
grammar lines are inert mirrors and say so. The flag's live consumer is `GroupItem.twk:1142`,
`if tokened captureSpan(stuff);`, whose own comment reads *"the tokened bit, which TOKENize sets
once at definition. It writes the span…"*. **`captureSpan` is the replacement road and `tokenize` is
its predecessor.** `HeX`, the one rule whose definition still spelled a `tokenize` term, is parked
inside a comment block, and the parking note says it *"removes one of tokenize's reads-through"*.

**And the grammar mirror line is provably inert:** deleting `incant/grammar:34` left Grokking at 84
members, `tokenize`'s presence unchanged, and the fleet byte-identical. `GroupMain` governs.

⚠ **WHAT IS MISSING, STATED RATHER THAN GLOSSED: THERE IS NO KNOWN-POSITIVE CONTROL.** Rule H11 says
a census without one is not a measurement. I could not make `tokenize` fire on purpose — defining a
rule carrying the term did not do it, and driving a parse through that rule needs `parser`, which is
an incant driver rather than a registered command. **So the counter alone cannot exclude "the
instrument sits on a function nothing calls by that name"** — though it is installed on the exact
extern `GroupMain:173` binds. **The conclusion rests on the MECHANISM above, with the counter as
corroboration; it does not rest on the counter alone.**

**Done when:** Tony rules how far the retirement goes. Clay's two branches, with this measurement the
counter-reads-zero branch is live: *method, extern, binding, entry, and the `tokenize` attribute
stripped from `NumbeR` and any sibling still spelling it.* Tony's alternative on the table is to
**keep it as a command so kant can find it** rather than delete it. ⚠ **Either branch ends with
F-31's fourth customer struck and nothing ever installing over `tokenize` — that part is settled
regardless and does not wait on this row.**
**Owner:** Tony (ruling), then Clod (sweep). **Size:** the sweep touches GroupMain's bootstrap, so it
is not minion-sized.

### F-36 — ✅ CLOSED 2026-09-01, AND THE TICKET NAMED THE WRONG SUBJECT

**Fixed and certified by `incant/spacingT`, 8 rows in `pop.sh`.** Two guards, neither in the star:
`appendGroup` (`GroupActions.rtn`) returns on a null input instead of dereferencing it, and
`opMultiply` (`Instruct.rtn`) refuses a null operand by name.

⚠ **THE STAR WAS A RED HERRING AND THE TITLE BELOW IS WRONG.** `* *x` is not "two
space-separated unary stars" — **what it is depends on position**, and both readings are correct
behaviour under the tight-vs-spaced spelling law:

| position | what `* *x` is | why |
|---|---|---|
| assignment, `spC = * *x;` | **unary of unary**, composes | nothing to the left to bind to |
| print item, `print "v =" * *x:;` | **binary multiply** | the literal IS its left operand |

So the *parse* was right all along. **The defect was that a REFUSAL CRASHED.** A refusing unary
returns null; that null became the next operator's operand, and nothing guarded it. `*` was
merely the character somebody typed.

⚠ **AND THE GENERAL FORM IS BIGGER THAN THE TICKET — SEE F-41.** Seven sibling operators have
the identical unguarded deref.

**Anti-vacuity preserved:** row A, a single `*` on a field holding no group, still errors cleanly
and yields nothing. It was checked at every step precisely so B–E could not go green on a
degenerate reading.

---

### F-41 — ✅ CLOSED 2026-09-01, all seven guarded, eight rows in `pop.sh`

Each of `opPlus` `opMinus` `opGT` `opLT` `opEQ` `opGE` `opLE` now refuses a null operand by name,
the same shape `opMultiply` got in F-36. Certified in `incant/spacingT` by driving each one into a
refused operand with `a OP *b` — the spelling the `+*` fixture is about to make ordinary — and
asserting **the text of each refusal**, never the absence of a crash.

⚠ **The eight rows are only meaningful while `spacingT` row A is green.** Row A is the unary still
refusing cleanly; if it ever starts succeeding there is no null, and all eight go green while
asserting nothing. That dependency is written into `pop.sh` beside them.

⚠ **Grade at the time of fixing, kept because it is the honest record:** the crash was **measured**
on `opMultiply` only. The other six were **censused structurally** — zero `if !argument` guards
against 3–6 dereferences each — and guarded on that basis, not on six separate crashes. All seven
now produce their named refusal on demand, which is the measurement the census stood in for.

**Original entry follows.**

### F-41 (original) — SEVEN BINARY OPERATORS DEREFERENCE A NULL OPERAND, SAME LATENT 139 AS F-36

**Where:** `Instruct.rtn`. Censused 2026-09-01 immediately after F-36's fix, by counting
`if !argument` guards against `argument.` dereferences per function:

```
  opPlus   null-guard=0  argument-derefs=5
  opMinus  null-guard=0  argument-derefs=6
  opGT     null-guard=0  argument-derefs=3
  opLT     null-guard=0  argument-derefs=3
  opEQ     null-guard=0  argument-derefs=3
  opGE     null-guard=0  argument-derefs=3
  opLE     null-guard=0  argument-derefs=3
```
`opMultiply` is guarded as of F-36 and is the model: one `if !argument` that refuses by name.

**What:** a refusing unary returns null, and any of these will dereference it. Reachable from
ordinary source — `a + *b` where `b` holds no group is enough.

**Evidence:** F-36's exact crash, reproduced through `opMultiply` before its guard landed
(`opMultiply + 76 … GroupRules.mm:9903`, from `runOP` ← `appendPrintXP` ← `aCTionPrinT`). The
other seven were not individually crashed — **the census is structural, the crash is measured on
the one sibling.** Stated at that grade deliberately.

**Why it is not already biting:** unary `*` is quarantined from the corpus until the flip, so
refusing operands are rare today. ⚠ **The flip makes them ordinary**, which is this project's
"the fix that improves the system is what arms the latent bug" pattern.

**Done when:** each of the seven carries `opMultiply`'s guard, and a fixture drives at least one
non-`*` operator into a refused operand — `a + *b` is the obvious row, and it belongs in
`incant/spacingT` beside the others.

**Owner:** unassigned. **Size:** seven one-line guards plus one fixture row. Minion-ready.
⚠ **Not done in F-36's stroke on purpose** — the charter scoped that stroke to `* *x`, and
seven operators is a separate ruling.

---

### F-36 (original text, kept for the trail) — ⚠ `* *x` (two space-separated unary stars) CRASHES THE PROCESS AT 139
**Where:** unary `*` composition. `ruleActions.rtn`'s `handleUnary` re-points prefix `*` to the
named `deref` op (`opDeref`, `Instruct.rtn`); the failure is in composing two of them, not in
`opDeref` itself.

**What:**
```
    daWrap := daLeaf;
    cerr "x =" * *daWrap:;
        ERROR Operator * failed on Token and xl1
        <exit 139, no sentinel>
```
A single `*` on the same field is fine — it errors cleanly (`unary * on daLeaf -- it holds no
group`), returns `0`, and the run continues. **It is the second star that kills it.**

**Why it matters beyond the crash:** Clay's ruling for the new `**` fixpoint operator states the
spelling law as *"one token, one meaning — a space means two single unwraps"*. **Measured, a space
means a crash**, so that half of the ruling has no behaviour to name. `**x` versus `* *x` cannot be
a spelling distinction until this is fixed.

**Evidence:** found 2026-09-01 while building `incant/derefAllT`. ⚠ **And the first probe that
established the fixpoint died the same way and was read as a clean run** — the error line printed,
the sentinel did not, and nobody checked. That is the project's own truncation doctrine walked into
by the seat applying it; the fixture now uses a single `*` for its differ-row precisely so it cannot
take the suite down (rule H5).

**Done when:** `* *x` either composes (two unwraps, an error on the second if the first yields a
non-group) or refuses by name. ⚠ **Pair the fix with `***x`**, which today errors from the inner
star and yields empty rather than refusing — Clay ruled it should refuse, and that clause is
currently unimplemented. **Anti-vacuity: keep a row for single `*`, which must stay a clean error
and NOT become a crash or a silent pass.**
**Owner:** unassigned. **Size:** one tokeniser/handleUnary question plus a fixture row. **Not
minion-sized — the refusal semantics are a ruling.**

### F-34 — the kant shim and the C++ emitter bake DIFFERENT literal text for a data-carrying term
**Where:** `genParse.rtn`, `litK` (and now its twin `litToK`) versus `emitLeaf`'s `LIT`/`LITTO` arms.

**What:** the two generators derive a literal term's match text from different places.

| generator | spelling | source of the text |
|---|---|---|
| C++ `emitLeaf` | `lit(tN,"x")` | bakes `node.text`, which `planTerm` sets to **`term.text`** when `term.data && term.isSTRING`, and to `term.tag` otherwise |
| kant `litK` | `litK(N)` | resolves the term from the frame and matches **`term.tag`**, always |

So for a term that carries string data the two paths match different strings. For every other term
they agree, which is why the ladder has never seen it: `litK`'s own header states the rule it relies
on — *for a noLabel literal term the TERM'S OWN TAG IS the literal* — and that rule holds for the
`!term.contents()` shape but **not** for the `term.data && term.isSTRING` shape one arm above it in
`planTerm`.

**Evidence:** `planTerm` has two LIT/LITTO mints. The data-carrying one sets `node.text = term.text`;
the contents-less one sets `node.text = term.tag`. `litK` reads neither — it reads `term.tag` off the
live term. Found 2026-08-31 while building `litToK`, which **deliberately copies `litK` rather than
`emitLeaf`** so the twin agrees with its sibling instead of introducing a third spelling.

**Why it is a capture and not a fix:** it predates `litToK`, the two engines are compared by
`kantRatchet.sh` on rules where they agree, and picking a winner is a decision about which generator
is authoritative — not a repair. **Naming the wrong winner would make two engines disagree silently
on a shape neither has been driven on yet.**

**Done when:** a specimen with a data-carrying literal term is driven through BOTH generators and
the divergence is either measured to be unreachable (in which case say so, with the census) or one
spelling is ruled authoritative and the other repaired to match. ⚠ **Pair it with a control on a
tag-only literal term, which must stay byte-identical either way** — an anti-vacuity row, because a
change that moved both shapes would pass a test that only looked at the divergent one.
**Owner:** unassigned. **Size:** one census plus one ruling. **Not minion-sized — the ruling is not.**

### F-30 — `Operators` reaches `setParse` as a term and has no `rStuff`
**Where:** found by `incant/parseClass`, 2026-08-19 — the one surviving `NO-rSTUFF` row out of 239
once the census was aligned with `walkPhase`'s skips.
**What:** the `Operators` registry is reachable as a member of `Grokking`, so a walk that binds parse
methods calls `setParse` on it and gets `setParse: ERROR field passed in Operators has no rStuff`.
Same symptom Tony hit on the pick-one terms (`e`), different node.
**Why it is only one row now:** the first draft of the census descended INTO `Operators` and produced
**54** such rows for `+`, `==`, `AND` and their siblings. Those were the fixture's own artifact — the
real walk does not descend into a container — and were removed by copying `walkPhase`'s skips. **The
container itself is still reached, and that row is real.**
**✅ RULED AND CLOSED (Tony, 2026-08-19): registries are infrastructure, not grammar.** `setParse`
skips `isREGISTRY` at its own **entry**, so a registry never reaches arming and never reaches the
rStuff complaint — the difference between a clean skip and a swallowed error. `parseClassify` reports
it as `skipped-registry`, and `parseClass.target` was re-pinned on exactly one moved row
(`PC NO-rSTUFF Operators` → `PC skipped-registry Operators`, 239 rows both sides).
**⚠ THE SKIP IS `isREGISTRY` ONLY, NEVER `isBIN`.** A bin is a grammar TERM whose entries are the
alternatives — `BrancheS` and `UnaryOPS` are bins and both legitimately bind `parseContainer`,
measured. Widening the test to `binType` would silently delete four `parseContainer` rows.

### F-32 — the generator emits `else()` for a keyword term, so `BasicElse`'s body cannot parse
**Where:** `walkPhase`/`fixBisect`'s generated body for `BasicElse`, surfaced 2026-08-19 as the
constant-failure background of F-31's bisect.
**What:** the emitted body is `if else() AND followedBy() AND StatemenT(...)`. `else` is a keyword, so
the statement cannot parse, and `BasicElse` fails to compile at **every** install count — the error
reads `failed at "else() AND followedBy()"`, i.e. the text is read and rejected.
**Why it is worth its own row:** it is a *different* defect from F-31 and it nearly hid it. Counting
`ERROR processCode` to detect F-31's poisoning reports a failure at N=1 and conceals the transition
entirely; only the `reached end of input` signature moves. **A constant failure is camouflage for a
variable one.**
**Done when:** the term emitter either quotes or renames a keyword-named term, and `BasicElse`
compiles. **Owner:** unassigned. **Good minion candidate** — the failing text is in hand.

### F-33 — the generator emits a MALFORMED body for a zero-term rule, silently
**Where:** the body generator's term loop — `incant/fixBisect`/`incant/f31`'s `fbGen` reproduces it
verbatim from `walkPhase`'s. Emits `if `, loops the rule's terms, then emits
`return runRuleAction(this);`.
**What:** for a rule with **zero terms** the loop emits nothing, so the body comes out as

```
{
    if  return runRuleAction(this);
}
```

**an `if` with no condition** — malformed, and emitted **silently**: no warning, no refusal, clean
install.
**How it was found:** F-31's **Arm A trace**, 2026-08-20, dumped from the install buffer. **Capture,
not chase** — **it gates nothing in F-31's arc**, whose mechanism (installing over live machinery) is
measured and whose fix is ruled and released independently of this.
**Why it matters beyond `tokenize`:** `tokenize` is the zero-term rule that happens to also be a
hook, so its malformed body was *catastrophic*. **Any other termless rule gets the same malformed
body with no hook to make the damage loud** — which is the silent-failure shape this register exists
to catch.
**NEXT: BEST GUESS — candidate remedy, Tony ratifies before build.** Emit the **minimal well-formed
body** for a termless rule: **no `if` at all, straight to `return runRuleAction(this);`**.
⚠ **NOT "refuse to generate."** Refusal was the shape that fell out of the trace first and it is
**rejected on trajectory, the same way `defer-the-hook` was**: it would leave termless rules
**permanently outside self-hosting**, which cuts against the north star **for no gain** — the minimal
body costs the same to emit and keeps them inside.
**Done when:** a termless rule generates a well-formed body, and something in the fleet covers it.
**Owner:** Tony ratifies the shape; then whoever builds.

### F-31 — ✅ **CONFIRMED, RATIFIED BY TONY, 2026-08-20 — THE CAMPAIGN GATE IS OPEN**

**Everything queued behind "parse generation closes" is unblocked.** The verdict was chartered as
**prior to and independent of the mechanism**, and it held that way through four amendments, a
refuted prediction, a rechartered census and a selected fix — which is the chartering working, not a
delay.

**⚠⚠ ARM A RAN 2026-08-20 AND CAME BACK POSITIVE — THE MECHANISM IS PROMOTED AND THE BUILD IS
RELEASED.** Method: a temporary `cerr` on the C++ `tokenize` (`GroupActions.rtn:1545`, the function
that gloms parent label components into the label string), counting calls; then a **bare revert and
rebuild**, verified — canary 308, zero `TOKZ` in the `.mm`, fleet back to 53 green. Both arms install
**42** bodies and differ only in whether `tokenize` is among them:

| arm | `tokenize` in | calls, whole run | **calls DURING the compile** | compile |
|---|---|---|---|---|
| 0 | no | 1163 | **2** | CONTENT read |
| 1 | **yes** | 1170 | **0** | end-of-input |

**⚠ THE TWO COLUMNS MUST BE READ TOGETHER.** The whole-run totals are effectively equal (1163 vs
1170), so the C++ tokenizer is **alive and called throughout both runs** and the install does **not**
kill it globally — that is the anti-vacuity control, and it is what makes the second column mean
anything. **During the compile the count goes 2 → 0.** Two calls then a content failure is a reader
that got tokens and choked on them; **zero calls then end-of-input is a reader that never got a
token.**

**⚠ AND THE TRACE BOUGHT A REFINEMENT — THE BODY INSTALLED OVER `tokenize` IS DEGENERATE:**

```
{
    if  return runRuleAction(this);
}
```

**An `if` with no condition.** `tokenize` is declared `tokenize^@;` (`grammar:34`) — a bare hook with
**zero terms** — so the generator emits `if `, loops the terms and emits nothing, then emits the
return. **The dual-role collision bites here and not on the other 42 precisely because the hook is
TERMLESS.**
**⚠ WHAT REMAINS INFERENCE**, stated so it is not read as measured: that the read *executes this
body* rather than merely being diverted by `isCodeD` into some other empty path. **The distinction no
longer changes the fix** — both readings are *"the install displaced the hook"*, which is what the
selected shape addresses.
**⚠ THE DEGENERATE BODY IS ITS OWN DEFECT AND HAS LEFT THIS TABLE — see F-33.** It was briefly
listed here as a third fix shape; **it is not one.** It gates nothing in this arc, and the fix ruled
here stands on trajectory regardless of what the body looks like. Charted separately per
capture-not-chase.

**The sequence from here:**
1. ~~**Arm A**~~ — ✅ done, positive.
2. ✅ **Mechanism promoted, build released** — the invariant fix (off-rule storage plus explicit
   activation).
3. **BUILD STEP ONE, chartered 2026-08-20 and NOT conditional on when the build starts: write
   `incant/f31`'s expected taken-signature down BEFORE touching code.** Otherwise the harness gets
   regenerated green around whatever the change happened to do — *a target that is regenerated green
   is not a target.*
   ⚠ **AND THE HARNESS'S SCOPE IS NARROWER THAN THE BUILD'S:** f31 **oracles the `tokenize` symptom,
   not the mechanism.** A green f31 certifies that `tokenize` survives installation; it says **nothing**
   about off-rule-storage-plus-explicit-activation being right for the ruling's **other three
   customers** (the napalm, the `BlocK` re-poison, mid-walk `setParse` binding), none of which is
   exercised here. **The verification surface for the build is wider than the fixit that gated it.**
4. **`incant/f31` re-enters the queue when the build lands**, wearing a `REMEDY` block, for one last
   run: bless the taken signature. **One citizen, two tours.** It was **discharged by ruling** on
   ratification and now lives at `incant/f31` — off the queue, still runnable.

⚠ **ONE DISCREPANCY, FLAGGED RATHER THAN SILENTLY RECONCILED.** The relay describes `tokenize` as the
**fifth** customer of off-rule-storage-plus-explicit-activation; everything recorded here and in
`docs/hookRules.md` says **fourth**, enumerating three predecessors — the napalm, the `BlocK`
re-poison, and mid-walk `setParse` binding. **Either a fifth customer was added somewhere outside
this record, or the number slipped in relay.** Left as *fourth* here because that is the count whose
members are named; **the ordinal is worth one check by whoever knows the fifth.**

### F-31 — the investigation, as it stood before ratification
**Where:** `incant/walkPhase`, measured 2026-08-19 on the current tree.
**The partition:** entered **139** · generated **56** · leaf **60** · refused **23** (9 distinct rules:
`ExpressioN` ×8, `StatemenT` ×7, `PRINTing` ×2, and one each of `while`, `tokenize`, `QuotE`,
`NumbeR`, `ElsE`, `DEFINing`). Then phase 2: **compiled 0, rejected 56.**
**⚠ THE REJECTED COUNT IS CORROBORATED, not taken from the counter.** `walkPhase` captures
`compile`'s return with `:=`, which F-22 records as unreliable, so the count alone would be suspect.
The independent signal is **56 `ERROR processCode: <rule> parse failed` lines**, one per body, each
reading `failed at :reached end of input / on line 1`.
**⚠ AND IT IS A PHASE INTERACTION, NOT A PER-BODY DEFECT — this is the discriminating measurement.**
`incant/compileProbe` compiles a single body on the same binary and passes every row (A, B, D green,
subject marker printed). Tony's `runNamE` likewise compiled `NamE` successfully in Xcode — and `NamE`
is among the 56 that fail here. So a body that compiles alone fails after phase 1 has installed the
others.
**Consistent with `walkPhase`'s own header** (*"once enough generated methods install, the parser can
no longer read the source that FOLLOWS"*), and note it does **not** call `setParse` — so whatever
poisons phase 2 is not parse-method binding.
**⚠ BISECTED 2026-08-19. ONE INSTALL FLIPS IT, AND IT IS NOT A COUNT.** `incant/fixBisect` installs
the first N bodies and then compiles the FIRST one, the one known good alone:

| N | last installed | compiling `BasicElse` |
|---|---|---|
| 1 … 42 | … `break` | fails on **CONTENT** — `failed at "else() AND followedBy()"`, so the body text **is read** |
| **43** | **`tokenize`** | fails at **`reached end of input`**, line 1 |

Same first body, same compile, **one extra install between them**. So it is not accumulation: a
single install turns a readable body into an empty read, which is the signature all 56 of
`walkPhase`'s failures carry. **Individually perfect, collectively unreadable** — the shape the
aliasing family predicts.
**⚠ AND THE DETECTOR HAD TO BE THE SIGNATURE, NOT THE ERROR.** `BasicElse` fails to compile at EVERY
N, because its generated body calls `else()` and `else` is a keyword — a real defect but a different
one. Counting `ERROR processCode` reports failure at N=1 and **hides the transition completely**.
Only *"reached end of input"* moves.
**⚠ THE NAME-SKIP CONTROL IS VOID, NOT NEGATIVE.** Two spellings meant to skip the suspect by name —
`taG eq "tokenize"` and `fbCur.taG eq "tokenize"` — **both matched every member and installed
nothing at all**, so they cannot say whether skipping it mattered. Reported as void per the
do-not-grade-a-voided-control rule. What stands is the A/B, which isolates the same single install
without naming it. *(The string comparison behaviour is itself a candidate trap: an `eq` against a
tag in an `iterate` body matching universally.)*
**CANDIDATE MECHANISM, NOT ESTABLISHED:** `tokenize` is the tokenizer hook (`incant/grammar:34`,
method set to `tokenize()`), used by `NamE`, `NumbeR`, `HeX` and `FormaT`. Installing a generated
body over it — `clear(CodE)`, then `isCodeD` — plausibly displaces the method every later read
depends on, so the reader tokenizes nothing and every subsequent body compiles as empty. **Structural
support only; the control that would confirm it is the void one above.**
**⚠⚠ CONFIRMED 2026-08-20 BY A SAME-COUNT SWAP — IT IS `tokenize`'S IDENTITY, NOT THE NUMBER OF
INSTALLS.** `incant/fixits/f31`. The void name-skip is replaced by an **ordinal** skip, and the
confound is broken by holding the count fixed and exchanging one member for another:

| arm | installs | `tokenize` among them | last install | compiling `BasicElse` |
|---|---|---|---|---|
| 0 — control | **42** | no | `break` | **CONTENT** — `failed at "else() AND followedBy() AND StatemenT("` |
| 1 — measurement | **42** | **yes** (`BlocK` dropped instead) | `tokenize` | **EMPTY** — `reached end of input`, line 1 |

**Same count. One member swapped. Opposite answers.** The A/B alone could not say this, because 42
vs 43 moves the count and the membership together.

**⚠ AND THE SWAP HAD TO BE A SWAP, WHICH IS WORTH RECORDING BECAUSE THE OBVIOUS CONTROL IS
UNBUILDABLE.** The first attempt was *"install 43 with the suspect left out"*. **The eligible
population is exactly 43 bodies and `tokenize` is the LAST of them**, so 43-without-`tokenize` does
not exist — a skip at that limit silently yields 42 installs, which is just the existing N=42 arm
wearing a different name. It reproduced the CONTENT read and would have read as a clean refutation.
**A control that collapses into an arm you already have is void in the same way the name-skip was,
and it does not announce itself.** Hence both arms at 42, and hence both counts printed on every
run.
**⚠ A SECOND VOID WAS CAUGHT THE SAME WAY:** an ordinal skip placed after `fbGen`'s `datA` gate
still skipped the wrong node — `continue` reaches `fbGen` and is dropped there silently, so it
consumed the skip without ever being an install. **The skip must sit at the LAST point before the
install work**, and the fixture prints the name it skipped for exactly this reason. Both misfires
were caught by the printed name, not by reasoning.

**⚠ THE `WHY tokenize` STORY IS A DUAL-ROLE COLLISION, CANDIDATE-GRADE — and it is NOT
double-compilation**, a reading the evidence permits and which would aim the fix at nothing.
`tokenize` wears two hats: **citizen #43** of the population, so the campaign generates and installs
a parse body for it like any other rule; and the **tokenizer HOOK** (`incant/grammar:34`), the live
machinery the reading side calls. The install does not break `tokenize`-the-rule — it breaks
`tokenize`-the-**hook**: after #43, a read routes through a body whose `CodE` says *how to parse the
`tokenize` rule* instead of *how to tokenize*, yields no tokens, and reports end of input at line 1.
**That is the signature double-compilation cannot produce** — not `tokenize` failing, but everything
after the install becoming unreadable while each body stays perfect. *Individually perfect,
collectively unreadable — because the collective's reading channel was one of the individuals.*
**⚠ GRADE: the A/B isolates the install and the pointers show the in-place overwrite, but NOBODY HAS
WATCHED A READ ENTER THE OVERWRITTEN BODY.** The whole causal chain rests on that step.
**The one measurement that promotes it:** trace a single read after install #43 and watch it enter
`tokenize`'s overwritten body. **Fourth customer of off-rule-storage-plus-explicit-activation** (with
the napalm, the `BlocK` re-poison, and mid-walk `setParse` binding) — two fix *shapes* follow
(store off-rule and activate late; or exempt the hook from installation, which is a ruling on whether
`tokenize` should self-host its own parse) and **neither is recommended, because the mechanism is not
established.** Both live in `incant/fixits/f31`'s terminal **`NEXT: BEST GUESS`** block (Addendum 4) with their
grade and their kill conditions attached — **no `REMEDY:` block, because nothing is established
enough to recommend.** That block also charters the order: **ratifying CONFIRMED is decision one and
commits nothing about mechanism**; **step zero has TWO ARMS of equal rank**; both fix shapes ride
behind them.

**⚠ ARM B IS RUN, AND DISPATCH IS LIVE — NOT FROZEN AT BIND** (2026-08-20). Two compiles of the
**same body** in **one process** with one install between:

| | installs | compiling `BasicElse` |
|---|---|---|
| COMPILE-1 | 42, `tokenize` left out | **CONTENT** — `failed at "else() AND followedBy() AND StatemenT("` |
| COMPILE-2 | 43, `tokenize` just installed | **EMPTY** — `reached end of input` |

The frozen-at-bind prediction was that a reader which had already resolved the tokenizer would go on
reading cleanly. **It does not.** Reading re-consults something the install changed.
**⚠ WHAT IT DOES NOT SETTLE:** the failure is **temporally** tied to the install; it is **not** shown
to route through `tokenize`'s body specifically — any state the install touches yields this. **Arm A
(the trace) is still owed and is still the promoter.** ⚠ **And the count moves between the two
compiles (42→43), which is the original confound deliberately reintroduced** — so this does *not*
replace the same-count swap: **the swap holds count fixed and settles IDENTITY, this holds population
fixed and settles TIME.** Neither substitutes for the other.
**⚠ THE HOOK CENSUS (step zero item 3) IS RUN, AND THE COUNT IS ONE — BUT NOT FOR THE REASON THAT
WOULD MAKE THE SPECIAL CASE SAFE.** Measured 2026-08-20 off the walk's own ENTER/INSTALL trace: **59
entered `fbGen`, 43 installed, 16 dropped at the `datA` gate** (`ANYtoken Any Attributes InitiatE
Looper Modifier NewGroup ShortcuT Start continue followedBy loopOnAttributes loopOnMembers nameSet
numberSet return`).

**`tokenize` is the only bootstrap-constructed machinery rule that REACHES installation.** The
siblings exist — `nameSet`, `numberSet`, `counter`, `delimiter`, `Modifier`, `Limit`, `MEMBERs`,
`Any`, `ruleSkipSet` are all built in `GroupMain.twk` the same way — but **every one carries data**,
because they are character sets, so the `datA` gate drops them. `tokenize` carries none: it is a
**method hook**, which is exactly why it is the one that gets a body written over it.

**⚠ SO THE SIBLINGS' IMMUNITY IS INCIDENTAL, NOT DESIGNED**: the count is one *by accident of what
those rules happen to hold*, and the first machinery rule that is a hook rather than a character set
becomes a second customer with nothing in the tree to stop it.

**⚠⚠ AND THE CENSUS WAS RECHARTERED THE SAME DAY IT WAS RUN — IT DOES NOT DECIDE THE FIX. Tony ruled
the HOOK CLASS OPEN**, and *now* is the operative word: `tokenize` may be the only member today, but
**self-hosting structurally mints dual-role rules over time**, because moving machinery into rules is
what self-hosting *is*. So **`defer-the-hook` is REFUTED as a class fix regardless of the count** —
correct for today's grammar, **silently wrong for tomorrow's**, which is the worst shape available: a
right answer with an expiry date and no alarm on it. **The count never got to vote.**
**SELECTED: off-rule storage plus explicit activation**, the invariant fix, **on trajectory
grounds** — fourth customer of that ruling (with the napalm, the `BlocK` re-poison, and mid-walk
`setParse` binding), self-hosting preserved. **⚠ GATED: Arm A's mechanism promotion comes BEFORE the
build.** A negative Arm A would *not* restore the refuted shape — that was refuted on trajectory, not
on evidence, and a trace cannot un-refute it; it would reopen *what the install actually breaks*,
leaving the selected shape aimed at an unestablished target.
**The census survives as a STANDING REGISTRY — `docs/hookRules.md`**, row one `tokenize`/`grammar:34`,
appended whenever machinery migrates into a rule.
⚠ **Second time this campaign a fix was chosen by asking what the PROJECT IS rather than what the BUG
DOES** — the pick-one constraint went the same way. A bug-shaped question here returns *"one member,
take the cheap special case"*: the correct answer to the wrong question.
**⚠ SEARCH SPACE NAMED:** this censused **one surface** — rules the bootstrap constructs by name in
`GroupMain.twk`, cross-read against the walk's ENTER/INSTALL trace. **A rule declared in the grammar
that the reader nonetheless invokes would not appear in it, and whether that class is empty is not
measured.**

**Consequence:** a live dispatch means sequencing does not rescue a read that comes *after* the
install, so *"compile everyone else first, install `tokenize` last"* is a **real candidate fix** and
not a re-ordering of the same failure — the fourth-customer shape with self-hosting preserved, now
the better-supported of the two.

**⚠ THE POINTER HALF, and the answer is NOT what "displaces the method" predicted.** `showBody` on
`Grokking["tokenize"]` before and after the installs prints **identical** lines — same `node`, same
`groupBody`. **The install does not re-point the field.** It overwrites `CodE` and sets `isCodeD`
**inside the one body every reader already shares** (the walked member and `Grokking["tokenize"]`
were measured sharing one `groupBody` while holding different node pointers). So the field the
install clobbers is `Grokking["tokenize"]` itself, **in place** — which is why every later read
tokenizes nothing.

**Done when:** ✅ confirmed by a working control, ✅ the clobbered field named. **Remaining: the
architect's word on the ruling**, since everything gated on "parse generation closes" sits behind
it. **Owner:** Tony — run `incant/fixits/f31`. **⚠ This is the last blocker's address.**

### F-28 — ✅ CLOSED 2026-08-19 — the split landed: `maxLimit` is the token limit, `repeatLimit` the repetition limit
**Where:** `RuleStuff.twk`'s `testMacro` loop and `GroupItem.twk:1339`'s `while !isOK && kount < max`.
**What:** one field, two populations — **how many characters one match may span**, and **how many
times a rule may repeat**. Measured 2026-08-19 over 181 fixtures they are three orders of magnitude
apart in kind, not just in value:

| population | fleet ceiling | is it a real bound? |
|---|---|---|
| characters in one match | **79** (`NotA`, `grammarOnTheFly`) | **yes** — no name or number gets much longer |
| repetitions of one rule | **171** (`StatemenT`, `phaseA`) | **no** — that is the length of one file, and the next may have a thousand statements |

⚠ **AND THE ASYMMETRY THAT MAKES IT URGENT: the character loop REFUSES LOUDLY through
`reportMaxLimit`; the repetition loop has no report at all.** A rule cut short at `:1339` just
stops, and every statement after the cut is simply not parsed — silently, at exit 0. That is the
`parse-succeeded-with-wrong-content` genre with no instrument pointing at it, which is exactly what
F-27's ruling refused to allow at the write site.
**The consequence today:** the default has to be chosen for the population that cannot be bounded,
so it is **100000** and the character limit is along for the ride. Tony's 100 — a good number for a
token — is unusable while the two share a field.
**RULED AND LANDED (Tony, 2026-08-19).** Two `GroupRules` fields, two stamped `RuleStuff` ints, and
the repetition loop joins refuse-loud:

| knob | bounds | fleet ceiling | default | on a hit |
|---|---|---|---|---|
| `maxLimit` | characters in one match | **79** | **100** | `reportMaxLimit`, **match fails** |
| `repeatLimit` | times a rule repeats | **171** | **100000** | `reportRepeatLimit`, **reports only** |

**⚠ THE TWO HITS DO DIFFERENT THINGS AND THAT IS THE RULING, not an oversight.** A truncated TOKEN is
wrong content, so it refuses. A rule that repeated to its ceiling matched everything it matched
correctly — what is wrong is that there may be more — so failing it would discard correct work and
change parse outcomes wholesale. It names the fact and leaves `kount >= min` alone.
`modify()` stamps both; `setLimits` stamps both from an explicit `[min max]` so a declared limit still
bounds repetition; F-27's write guard covers both fields with the same union hazard.
**Anti-vacuity, measured:** across 182 fixtures **exactly one** reaches either ceiling
(`sinkProbe`, repetition) and **nothing reaches the token ceiling of 100** — so the new default has
headroom over the whole corpus, and the sweep is what says so rather than the 79 alone.
**Control: `incant/limitT`, ten rows** — both boot defaults, a silent legitimate re-pin on each knob
(the H7 negative control), zero and string writes refused on each with the prior value surviving, and
a final row asserting the two knobs are **independent**.

### F-29 — `incant/sinkProbe` drives `StatemenT` to the repetition ceiling: a rule succeeding without advancing
**Where:** `incant/sinkProbe`, found by the F-27 high-water sweep rather than looked for.
**What:** its `StatemenT` `kount` reaches **268435457 — the ceiling EXACTLY**, so the rule was
matching without consuming input and only the bound stopped it. It cost **17.02s of CPU on every
run**; at the pinned 100000 the identical run takes **0.037s** and its output is **byte-identical**,
which is what proves the iterations were doing no work.
**Why it matters beyond the fixture:** this is the succeed-without-advancing family — the same shape
as the `parseSet` defect repaired in `654a180` — live in the corpus today, on the interpretive path,
and invisible because the ceiling silently absorbed it. **A runaway sets no floor for the limit**, so
it is excluded from F-28's table rather than allowed to pin the default at 268 million forever.
**⚠ HUNTED 2026-08-19. THE RULE IS NAMED; THE MECHANISM IS CANDIDATE-GRADE AND SAYS SO.**
The rule is **`StatemenT`**, named by `reportRepeatLimit` the first time it fired, which also printed
the input position — an instrument built that morning answering the question the same afternoon.

**Measured, five facts:**
1. The runaway rule is `StatemenT`, repeating to the ceiling.
2. The spin sits at **the first statement of the run that fails to resolve to a method**. Inserting a
   failing statement (`debug ALL;`) 40 lines earlier **moved the spin to it**; without the insertion it
   sits at `dumpContents(WardeD);` (`sinkProbe:60`). Two positions, two runs, deterministic.
3. **The retries are silent** — two `nextGroup: ERROR stuff does not contain a list` lines and then
   100000 quiet repetitions, so the repeats are not re-running the statement's actions.
4. `sinkProbe` **truncates**: stdout stops at `S5`, PARTs 2 and 3 never run, **exit 0**.
5. **It is the only citizen.** 182 fixtures swept; exactly one reaches either ceiling.

**CANDIDATE MECHANISM, NOT ESTABLISHED:** `StatemenT` re-attempts at an unmoved mark once a statement
fails to resolve, and the ceiling is the only thing that ends it.
**⚠ AND THE CONTROL THAT FAILED IS THE INTERESTING PART.** Three minimal reproductions — a bad
statement in a clean context, with an unresolvable name, and with `sinkProbe`'s own search list — **all
parsed fine and none spun.** So a failing statement is NOT sufficient; the trigger needs `sinkProbe`'s
accumulated state, which is its own GRAM-1 graft (a bare reference to a method-bearing field invoking
the method). **Do not write "a failed statement spins the parser" into doctrine — it is falsified by
its own control as stated.**
**Done when:** the spin is reproduced in a fixture that does not depend on sinkProbe's history, and
the option of `StatemenT` that keeps succeeding is named. **Owner:** unassigned.

### F-27 — ✅ CLOSED 2026-08-19 — `maxLimit` landed, refuse-loud at the write, default MEASURED at 100000
**Where:** `GroupControl.twk`, `setBaseRegistries` — `maxLimit.count = 268435457;`.
**What:** the maxLimit brief (2026-08-19) replaces `modify()`'s inline `-0xefffffff` with a
user-settable `maxLimit` property and specifies a default of **100**. Everything landed **except the
default**, which is sitting at the exact value `-0xefffffff` evaluated to (proved by compiler, not
assumed) so the change is **behaviour-neutral by construction**. The brief's own item 4 forbids
pinning 100 before a measurement, and the measurement needs a build.
**The re-pin, when the number is known:** one line, the one named above.

⚠ **AND THE MEASUREMENT IS WIDER THAN THE BRIEF ASSUMED — THIS IS THE FINDING THAT MAKES IT
LOAD-BEARING RATHER THAN PRUDENT.** The brief scopes the high-water count to "per modifier site
(`*`, `+`, and the upTo scans if they share the bound)". Measured against the code:

| site | bounded by `max`? | what a ceiling of 100 would cap |
|---|---|---|
| `testMacro`'s character loop (`testAny`/`testCharacter`/`testSet`) | **yes** | how many CHARACTERS one token may span |
| `Generate.rtn`'s `parseAny`/`parseCharacter`/`parseSet` | **yes** | same, on the generated path |
| **`parse()`'s repetition loop, `GroupItem.twk:1339`** | **YES — and the brief does not mention it** | how many TIMES a rule may repeat |
| `testUpTo` | **no** — it counts with `count`/`matchLength`, never reads `max` | nothing |

**The third row is the risk.** `while !isOK && kount < max` is the same `max`, so a ceiling of 100
caps **list length**, not only token length — any `X*` or `X+` construct with more than 100 elements
would silently stop at 100. A source file with 101 statements at one level is not exotic. **The
high-water run must record `kount` as well as `counter`**, and the headroom has to clear the larger
of the two.
**And the fourth row is a small win:** `testUpTo` does **not** share the bound, so whitespace runs,
comment bodies and string scans — the brief's named suspects — are not in the population at all.

**Done when:** an instrumented fleet run reports high-water `counter` (per tester) and high-water
`kount` (per rule), the default is set above the larger with headroom, and a before/after fleet
capture is byte-identical. **⚠ Any movement means the measurement missed a site — stop and report,
do not re-pin** (the brief's item 5, and H6's re-pin-needs-a-sentence rule).
**Owner:** measurement + re-pin unassigned; the two rulings below are **Tony's**.

**⚠ TWO THINGS THAT WANT A NOD, both outside the brief's stated boundary and both landed because
item 3 is not implementable without them:**
1. **`setLimits` now writes `limitsSet`** (`GroupActions.rtn`). The flag was already declared in
   `RuleStuff.twk`, already mirrored in `groups.ext`, and **never written by anything** — so this
   costs no layout change, no `groups.ext` field edit and no `tokall`. It is read as
   `max > 1 && !limitsSet`, which is true only for the ceiling `modify()` stamps.
2. **The report is gated, and ungated it would be catastrophic.** `max` is **1 by default**, so
   `counter >= max` is reached on the ordinary correct match of every single-character rule whose
   next character also matches — `NamE`'s `first-=[a-zA-Z]` would refuse every name longer than one
   letter. The gate is what confines the report to the unbounded ceiling. **A `max > 1` test alone
   would be safe only by vacancy** (no numeric `[min max]` Limit exists anywhere in the grammar or
   corpus — checked), which is exactly the shape F-9 exists to stop; hence the flag.

**⚠ THE HAZARD IS RULED AND CLOSED.** Tony, 2026-08-19: a write to `maxLimit` yielding a zero or
non-numeric count **reports at the write and does not take** — `maxLimit` keeps its prior value.
Rationale on the record: catching a bad limit at its one write site is cheaper than diagnosing a
million silent zero-matches at parse time, and a stamped `max = 0` is the succeed-without-advancing
family wearing a configuration costume. Implemented as `limitWriteGuard`/`limitWriteCheck` around
`opAssign`'s body — **the site is the ruling**, since by the time `modify()` reads a poisoned count
the write has already got away.
**⚠ AND THE TEST IS ON THE DATA TYPE, NOT ONLY THE COUNT.** `maxLimit = "big"` leaves an `isSTRING`,
and `getCount` reads `count` straight out of the union for one — which overlaps the text pointer, so
it comes back **large and non-zero**, not 0. A count-only test would have waved it through.
**Control: `incant/limitT`, five rows, all measured.** Boot default `100000` · legitimate re-pin to
250 **silent** (the H7 negative control — if every write reported, the refusal rows would go green on
an instrument that always fires) · `= 0` refused, 250 survives · `= "big"` refused, 250 survives ·
a further legitimate re-pin to 300 still takes.

**THE MEASURED DEFAULT: 100000, and 100 was NOT safe.** 181-fixture sweep, both populations
instrumented. Characters ceiling **79**; repetitions ceiling **171** — so `incant/phaseA`, a
171-statement file, **would have been truncated by Tony's proposed 100**. See F-28 for why the
headroom is asymmetric and F-29 for the runaway the sweep turned up.
**Fleet at the pinned default: 48 green / 1 parked, reds `iterT1m` ×2 + `jsonTest baseline` — the
recorded pre-existing set, byte-identical to the pre-pin capture** on every assertion row (the only
diff is `pop.sh`'s own H1 binary-echo header).

---

## PARKED

### F-2 — generator autopsy: the walk visits the new literal attributes
**Reclassified 2026-08-16** from *"ruling owed before the seal"* to **entry task of the resumed
generator campaign**. It is no longer a blocker on anything.
**Where:** the generator walk; visible in `incant/generating` (quarantined).
**What:** `BlocK` reads `length 3` where it read `length 1`, and the walk emits
`runGenerated:  { ;` and `runGenerated:  } ;` — the punctuation reaches the generator as material.
**⚠ THE ANSWERS ARE NOT AFFECTED, and this is the finding that sizes the job:** the five fixtures
still produce `maximus` 11, 26, 26, 26, 26 — byte-identical to the sequence the retired
`oneTest.base` recorded. **Right answers, noisier walk.** So this is a tidiness-and-design question
about what the generator should skip, not a correctness bug.
**Evidence:** `docs/emitted/generating-exhibit-2026-08-16.txt` — the specimen photographed at
admission. An EXHIBIT, not a pin; nothing compares against it.
**Why it stopped being urgent:** Tony's ruling quarantined the generator out of the POP roster
entirely, so no baseline pins it and no grammar change re-attributes rows on it.
**Done when:** the autopsy rules whether the generator skips label-only literal attributes.
**Owner:** the resumed campaign. **Status:** `parked` — deliberately, with a specimen.

### F-3 — `JSONarray`'s guard is an existence test, not a has-a-list test
**Where:** `incant/utilities:74-76`.
**What:** `JSONlist?` is OPTIONAL; the guard is `if JSONlist;`. After a populated array parses, the
node stays truthy while its list does not survive, so a later empty array walks a leaf.
**Evidence:** minimal reproducer is TWO parses and order matters —
`[x,y]` then `[]` **fires**; `[]`, `[] []`, `[x,y]`, `[]` then `[x,y]`, `[x,y] [x,y]` all clean.
Symptom `nextGroup: ERROR JSONlist does not contain a list`. One `pop.sh` red (`jsonTest baseline`).
**Narrowed:** `ruleActions.rtn` is **NOT** the owner — reverted, rebuilt, error persisted. Remaining
space: `Instruct.rtn`, `GroupActions.rtn`, `RuleStuff.twk`, `GroupItem.twk`, `incant/grammar`, HEAD.
⚠ **May be latent-and-newly-exposed rather than new** — the guard has always been existence-only.
Settle that before "fixing" `utilities`.
**Owner:** unassigned. **Status:** `parked Tony` 2026-08-16 — *"not something I want to worry about
now."* **Size:** small if the guard is the fix; unknown if the exposure is.

### F-7 — `opPlusPlus` carries the poisoned-iterator guard twice
**Where:** `Instruct.rtn:887` and `:923`.
**What:** the 2026-08-05 run-time-flag census intended to MOVE `if result.fLAG return 0;` below the
jitting gate. It was **copied**, not moved. `:887` dominates, so `:923` is unreachable, and the
emit-time condition the note calls the danger is still constructable.
**Evidence:** structural, checkable by pointer — nothing between the two lines mutates `fLAG`.
⚠ Whether a poisoned node actually reaches `opPlusPlus` during an emit walk is **causal and unrun**.
**Status:** `parked Tony` — carried in Clay's step-2 brief as a logged candidate, explicitly not to
be chased. **Owner:** Tony.

### F-8 — `aCTionDebuG`'s three stacked directives — ✅ **DISCHARGED 2026-09-04, ruled by Tony**
**Verdict by C-155's report.** ⚠ **The subject does not exist: `aCTionDebuG` has ZERO mentions in
any source** — `*.twk`, `*.rtn`, `*.mm`, `*.h`, repo-wide. The three entries were graded
FUNCTION GONE, cut, and archived verbatim in `docs/c155Cull.md` (retired 2026-11-11, git 2144dde6) §4b. The row's premise — that
arming two would silently fire only the first — is **also** superseded: bear-trap #30 is amended,
one directive per matching statement *point*, and two anchors on one function both fire.
**Nothing is owed. Kept as a dated tombstone rather than deleted**, because the row is cited from
the trap it came from.

### F-8 — `aCTionDebuG`'s three stacked directives
**Where:** `groupDirectives`, the three `aCTionDebuG` entries.
**What:** all three are disarmed, so harmless today. Arming **two** would silently fire only the
first — bear-trap #30. Nobody has ever found this out because nobody has armed two.
**Done when:** annotated at the site, or collapsed to one. **Owner:** unassigned. **Size:** comment.

### F-11 — ⚠ TESTING A `BlocK` NODE IN A CONDITION **EXECUTES IT**
**Where:** language-level. Found in `incant/compileProbe`, 2026-08-17.
**What:** `if x;` on an ordinary field is an existence test, which is the documented idiom
(bear-trap #26 exists to push people toward it). **On a `BlocK` node it is not a test — it runs the
block.** So the natural way to ask *"did compile leave a BlocK behind"* answers the question by
performing the action, silently, and a fixture written the obvious way reports success while doing
the one thing the command under test is supposed not to do.
**Evidence, isolated by bracketing every statement with a print (2026-08-17):**
```
  r := compile(codedFour);   print "1 compiled"          -> no marker
  if r;                      print "2 after if r;"       -> no marker   (field: SAFE)
  b := codedFour["BlocK"];   print "3 after subscript"   -> no marker
  if b;                      print "4 after if b;"       -> MARKER FIRES between 3 and 4
```
⚠ **Three earlier controls came back clean and were each MISLEADING for a different reason** —
an uncompiled subject has no BlocK to run, and a sequence with no `if` never reaches the trigger.
The cause was found only by bracketing *every* step. Do not re-derive from the negative runs.
**Why it matters beyond the probe:** this is the one-channel-one-meaning family — `if x;` carries
*does this exist* and *run this and use the result*, chosen by the operand's type, with no marker at
the call site. Anything walking cached bodies (the generator, the jit driver, a DesignDocs walker)
can trip it.
**The workaround, and it is the better assertion anyway:** read a property instead —
`if b.listLengtH;` — which does not execute and yields a **value** rather than a bare truth
(H4). `compileProbe` row B does this and reports `statement count = 3`.
## ✅ RULED 2026-08-17 (Tony): **`if` on a BlocK answers PRESENCE and never executes**, consistent
with every other field. The fix rides any convenient landing; the ruling is what monty-era code
writes against.

### THE CENSUS, run 2026-08-17 — **expected zero customers, found ONE**
**What it matched, stated because a census is an instrument (H9):** every site in **incant source**
(`incant/`, `IncantForms/`) that *obtains* a BlocK node — `["BlocK"]`, `[.BlocK.]`, `.BlocK` — then
each hit read by eye for condition position. **Scope limit, named honestly:** `.rtn`/`.twk` are out
of scope, because `if x` on a `GroupItem*` there is a plain C++ pointer test with no dispatch; and a
BlocK reaching a condition *without* being named (via `argument[1]`, an iterate) would not be caught
by this grep.

| hit | verdict |
|---|---|
| **`incant/jitDrive:32`** `if blok;` | ⚠ **THE CUSTOMER.** Wants existence, gets execution |
| `incant/compileProbe:70` | safe — already uses the `listLengtH` workaround |
| `incant/retProbe:14` | prose quoting `GroupActions.rtn:447`; that site is C++, out of scope |
| `IncantForms/BackupXML/oneTest:57` | assignment not condition, and in a gitignored backup |

**MEASURED, not read:** `jdTarget` is called **once** at the foot of `jitDrive` and prints
**twice** — the second firing is the existence test. Annotated at its post so the next reader does
not hunt a phantom `jitDrive` bug. ⚠ **Deliberately NOT rewritten to the workaround** — it becomes
correct as written when the fix lands, and churn reverted a week later is worse than a comment.

### THE MECHANISM, and the fork it opens
`ruleActions.rtn:717`, in `aCTionIF`: **`if isMethod  result = result.gMethod(result);`** — a
condition value that `isMethod` is *invoked*. A BlocK carries a method, so it fires.

⚠ **BRANCH B IS DEAD, MEASURED RATHER THAN ARGUED.** Removing the invoke entirely (the reading that
matches the ruling's *"consistent with every other field"* rationale) was built and run:
**fleet 40 → 33 green**, `rung5.target` emitted **nothing at all**, `spellScratch` **SIGSEGV 139**.
The invoke is load-bearing for the kant emission path. `ruleActions.rtn` restored byte-exact
(md5 verified), rebuilt, fleet back to baseline.
**So the fix must be BlocK-specific.** How to spell "is a BlocK" at that line is the open question —
registered in `docs/knownErrors.md`'s carry-over payload.
**Owner:** fix is Clod's on any convenient landing, behind the payload row's ruling.

### F-13 — ⚠⚠ THE GENERATED PARSE BODIES ALL ALIAS ONE groupBody
**Where:** `IncantForms/WorkingOn/parser`, `generateParse` — `CodE = codeBuffer;` then
`argument +% CodE;`. **Owner: Tony** (his file, and the fix is his edit).
**What:** the 54-rule `walkRules(Start)` run **certified GENERATION, not INSTALLATION.** Every body
was correct at the moment it printed; every install after the first **overwrote its predecessor's
content through a shared `groupBody`**. The generated text is real. The installed population is
**54 aliases of the last rule written.**
**Evidence (`incant/bodyT`, the exhibit):** two hosts, two distinct nodes, **one** groupBody —
```
BODY  CodE  node=0x102d3b5c0  groupBody=0x102d2a690
BODY  CodE  node=0x102d3b580  groupBody=0x102d2a690
hostA CodE reads: BBBB      hostB CodE reads: BBBB      <- A's content gone
```
**THE MECHANISM, and it is a family not a one-off:** a bare name in an action body reaches **the
search list before any local scope**, so `CodE` is not a local — it resolves to the language's own
persistent `CodE` node. Measured: **identical node address across three separate calls**, no
assignment between them. `CodE = codeBuffer` was never writing a local; it writes through a resolved
name into a shared persistent node, once per call, forever.
⚠ **`+%` IS INNOCENT, also measured** — it *shares* the body, which is correct, and sharing does
exactly what sharing does. The defect is that what gets attached was never a fresh body per rule.
**THE FIX, SPELLING CERTIFIED 2026-08-17 (Tony) — USE `copyOf`, THE HOUSE IDIOM:**
```
        codeCopy <- copyOf(CodE);
        argument +% codeCopy;
```
Copied verbatim from `fillDownAcross` (`incant/utilities:174`), which does this exact job for this
exact reason — one source, many destinations — and from `setFrame`. Then the alias class is
**unconstructable**, not avoided.
**Measured against four spellings** (`incant/mintT`, pointer evidence per row): write-through-the-name
**aliases**; `= new(...)` **aliases AND returns a node tagged with a command name reading 0**;
`<- new(...)` works but hand-rebuilds `copyOf`; **`<- copyOf(...)` is one call, distinct bodies,
correct content.**
⚠ **AND THE UNCOMFORTABLE PART, kept because it is the point:** `copyOf` was already the house idiom
in two places **and was already written in Clod's own project notes as "copyOf stamps (else `+%`
aliases)"**. Documented, in use twice, and the drill still re-derived it from pointers over a full
session. **That is R-3's thesis: when the semantics are unruled, documented knowledge does not reach
the fingers at write time, because the natural spelling does not look wrong.**
**Done when:** `incant/bodyT` **inverts** — differing groupBody addresses and `AAAA`/`BBBB` — and a
re-run of the monty reports **54 DISTINCT bodies installed**, not 54 generated. ⚠ Do not "repair"
`bodyT` when its verdict flips; update the expectation and say which state was measured (H6).
⚠ **GATE EVERY EARLIER "INSTALLED AND RAN" READING THROUGH THIS.** The eleven-rule run's parses
worked because each rule was exercised **near its generation**. Population-scale parsing through the
installed set is **not yet true**.

### F-18 — ✅ CLOSED 2026-08-18 — `parseRule`'s bail arm refuses loudly. ⚠ AND ITS NAPALM CLAIM IS RETRACTED
**Where:** `Generate.rtn:107` — the whole line is `else result = parse(ruleStuff);`, and `result` is
declared `GroupItem code = field[CodE], grup, result;` and **never assigned on that path**. tok's
bare-field resolution bound the call to the last-mentioned field, which is `result`, so the generated
code is:
```
	else	result = result->parse(ruleStuff);       // GroupRules.mm, parseRule
```
`result` is `0` there. **Project memory calls this exact hazard by name** — *"tok bare-field
resolution: last-mentioned wins"* — and `result` became last-mentioned two lines up, at
`if result = field["BlocK"] result = result.gMethod(result);`. The intent is plainly
`field.parse(ruleStuff)`.

**Why it has never fired:** the arm is reached only when a rule has `parseRule` in its `parseMethod`
slot and is **not** yet `isAction`. Nothing in an ordinary run installs a `parseMethod` at all
(F-17b), so the line is unreachable — until a parse walk calls `setParse`.

⚠⚠ **THE NAPALM CLAIM MADE HERE ON 2026-08-18 IS RETRACTED, SAME DAY, BY THE REPAIR ITSELF.** This
row originally read *"this is what the napalm is"*. **It is not, or at least it is not only.** With
the null dereference repaired and `setParse` restored to the walk, the run **still died** — and the
backtrace named a different function, `parseString` (F-19). `parseRule` was **never entered at all**:
zero refusal lines, and no `parseRule` frame in a sample of the hung process.

**The defect on this line is real and is fixed. The mechanism story built on top of it was not
tested before it was written.** Bear-trap #19's corollary in its expensive direction — the
hypothesis survived narrowing and was still wrong, because the search space never contained
`parseString`. What was actually measured, and all that was measured:

| phase 1 calls `setParse`? | before the repairs | after F-18 + F-19 |
|---|---|---|
| yes | **exit 139** in `parseString` | **no crash — a non-terminating parse** |
| no  | walk completes, sweep runs, **sentinel, exit 0** | unchanged |

One thing the original row got right and it stands: an action's body is parsed on its **first
invocation** (`processAction` → `if isCoded && !processCode(action)`), which is why the first action
called after a walk is the first thing to re-enter the parser. `incant/walkPhase`'s phase 0 exists
for that reason and it works.

**⚠ AND THE OBVIOUS FIX IS NOT A FIX.** Writing `field.parse(ruleStuff)` re-enters `GroupItem::parse`,
which forks on `defStuff.parseMethod` and calls `parseRule` again — a crash traded for infinite
recursion. **There is no path back to the interpretive walk once `parseRule` is bound**, which means
the bail arm this line was written to provide **cannot exist**. That is R-2's *"no fallback arm at
all — refuse loudly"* arriving as a mechanical fact rather than a preference.
**RULED AND LANDED 2026-08-18 (Tony): refuse loudly.** The arm is now `reportNoBody(field);` — no
parse call, no fallback — and the rule falls through to the ordinary failure return already at the
foot of the function. `reportNoBody` is a **sibling of `reportCodeFail`, not a reuse of it**: the two
state different facts (*a body failed to parse* versus *there is no body*), and calling the wrong one
would print `ERROR processCode:` for a rule `processCode` never touched, which is an instrument
naming the wrong mechanism. Extern set 302 → 303, one line.
**The comment was rewritten in the same edit, deliberately.** The old one said *"bail to the existing
field parse if no parse code provided"* — the opposite of the doctrine — and a comment that
contradicts its code is how a repair gets undone years later. Intent and mechanics now agree on the
line.
⚠ **The scheduling consequence stands regardless of the retraction above:** binding a parse method
anywhere near a generation walk is gated until the activation phase exists. Off-rule storage
inherits it — **activation is complete, and it is last.**

### F-19 — ✅ CLOSED 2026-08-18 — three of the four `parse*` helpers wrote through a null `label`
**Where:** `Generate.rtn` — `parseAny`, `parseCharacter`, `parseString`. **`parseSet`, four functions
away in the same file, already had the guard** (`if label label.setToken(...)`), so the correct
spelling was sitting beside the wrong one the whole time.
**What:** each wrote the match result into `label` on the SUCCESS path with no null test —
`label.setToken(hereAt,counter)` in two, `label.text = matchedString` in `parseString`. A rule matched
with no label in its frame stores into a null.
**Evidence — a backtrace, not an inference:**
```
stop reason = EXC_BAD_ACCESS (code=1, address=0x0)
frame #0: GroupItem::setText(this=0x0000000000000000, s="if") at GroupItem.mm:2232
```
`s="if"` — the keyword being matched when it died.
**Why it never fired:** same reason as F-18. Nothing in an ordinary run binds a `parseMethod`
(F-17b), so these are reached only after a generation walk calls `setParse`.
**How it was found, and it is the lesson:** by re-running the F-18 negative control **after** the
F-18 repair and finding the crash still there. A repair that does not move the symptom is evidence,
and it was the only thing that took `parseString` out of the blind spot.
**Fixed:** three `if label` guards, copied from the working sibling rather than spelled a fifth way.
Fleet body unmoved (48 green / 1 parked; jitLadder 205 ok / stderr 0 / one owned red).

### F-20 — ⚠ `setParse` WRITES THE RAW `rStuff` ON THE NODE IT WAS PASSED; `parse()` READS `definingRule().rStuff`
**Where:** write side `Generate.rtn`, `setParse` — `RuleStuff ruleStuff = rStuff;`, generated as
`field->rStuff`. Read side `GroupItem.twk:1290-1291` — `definer = definingRule(); defStuff = definer.rStuff;`.
**What:** the two ends of the `parseMethod` slot do not name the same object, on **two** axes — raw
field versus materialised stuff, and the passed node versus the defining rule. So a `setParse` bind
can land somewhere the fork never looks.
⚠ **THIS EXACT DEFECT HAS BEEN PAID FOR ONCE ALREADY, and the receipt is in the tree.**
`genParse.rtn:858` carries it verbatim: *"getRStuff(), NEVER THE RAW rStuff FIELD. The first cut used
`if !rStuff rStuff = new(rule)` and the bind SILENTLY DID NOT TAKE: parse() forks on
definingRule().rStuff.parseMethod, and the raw field is not necessarily the materialised stuff that
fork reads."* `setParse` does both of the things that comment forbids.
**Evidence it is not taking today (indirect but consistent):** with `setParse` in the walk and F-18
repaired, a sample of the hung process shows the **interpretive** walk only —
`parse → testOptions/testAttributes → parse` — with **no `parseRule` frame anywhere**, and
`reportNoBody` never prints. If the bind had taken, one or the other would show.
⚠ **Structural claim, not yet a direct measurement.** The two spellings are read off the source and
the generated code; that the bind fails *for this reason* is inferred. On this project that grading
matters — one probe printing the two pointers settles it, and `genParse.rtn`'s SEAM probe is already
the shape to copy.
**Done when:** the bind is measured, and if it is failing, `setParse` uses `getRStuff()` on the
defining rule like `parseRuleMethod` already does. **Blocks:** any claim about what a walk-bound
parse method does, including the remaining half of F-18's own story.

### F-17 — CAPTURE REGISTER FROM THE F-15 LANDING, 2026-08-18
Eight items, none chased. Four are Clay's from the ruling brief, four were found doing the work.
Each is a row in its own right; grouped only because they were captured in one pass.

**F-17a — `setParse` binding mid-walk changes live routing.** The moment `generateParse` calls
`setParse`, `parse()` starts dispatching that rule through `defStuff.parseMethod` instead of the arm
chain. That is **activation happening during generation**, and it is the napalm's sibling. **Third
customer for off-rule storage + an explicit activation phase.** *Done when:* generation cannot
change routing. **Owner:** with the activation work.

**F-17b — `parseMethod` is dead infrastructure in ordinary runs.** `setParse` has exactly one caller
in the tree (`generateParse`); `setParseMethod` is reachable only through the kant door
(`genParse.rtn:868`) and the `parseMethod=` binding (`:1456`). So `defStuff.parseMethod` is null in
every ordinary run and every rule takes the arm chain — which is what made the F-15 gate a routing
decision rather than a container-parser decision. Goes live with activation work. **Not a defect;
recorded so nobody re-derives it.**

**F-17c — `BrancheS` conformance: is `testOptions` over `break`/`continue`/`return` equivalent to
today's `testMatch`?** One measurement, owed when its turn comes in the pick-one pass. Until then
the F-15 gate keeps `BrancheS` on arm one, so nothing is broken and nothing is proved.

⚠ **F-17c ADDENDUM, MEASURED 2026-08-19 — THE `bin`-IS-AN-ATTRIBUTE PREMISE IS FALSIFIED.**
Instrument: `incant/branchProbe`, which prints the four census columns for a rule and then walks its
attribute list and its member list, printing one line each. The fork as posed was: *`bin` is a
noPrint ATTRIBUTE the census should be ignoring, so the repair is a classifier filter.* **There is no
attribute to ignore.**

| rule | columns | attributes | members |
|---|---|---|---|
| `BrancheS` | `-MD-`, `datA = 3` | **zero** | 3 — `break` `continue` `return`, all `isRulE` |
| `Operators` | `-MD-`, `datA = 3` | **zero** | 57, none `isRulE` |
| `NumbeR` (control) | `A---`, `datA = 0` | 3 — `numberSet` `FloaT` `tokenize` | zero |

**The control is what makes the two zeros mean something** (H4/vacuity): the same loop that printed
nothing for `BrancheS` printed three rows for `NumbeR` in the same run. So the attribute walk is
live and the answer is genuinely empty — `bin` is consumed by `processFlags` at define time and
leaves no attribute behind. **No child trips the classifier. The `D` is on the rule node itself.**

**AND THE STRUCTURAL READING THAT REPLACES IT, measured across all 13 members-shaped rules: the
`-MD-` pair is exactly the two CONTAINERS.** `BrancheS` is a `bin` (`incant/grammar:96`), `Operators`
is a `registry` (`incant/setup:100`); the other **eleven** members-shaped rules carry no data at all.
So the datum is a container property, not a rule-shape choice — which is the same thing the
pre-flight census said from the other side when it warned that routing `Operators` onto `testOptions`
would discard `parseContainer`'s longest-match discipline.
⚠ **NOT MEASURED, and deliberately not inferred:** *what* that `isSET` datum is, and whether
`processFlags` derives it from the members. One probe printing the set settles it; until then the
causal story is unwritten. **The fork's remaining live question is therefore not "filter the census"
but "does pick-one apply to a container at all" — Tony's.**

**F-17d — the false-by-vacancy family.** F-15's shape was: a loop that skips every candidate returns
its initialised `false`, and the caller cannot tell "tested and failed" from "nothing to test".
`testAttributes` (`RuleStuff.twk:336`) was the instance. **Census owed:** other `hasAttributes`-gated
or skip-looping sites with the same shape. **Good minion candidate.**

**F-17e — ✅ CLOSED 2026-08-19, Tony's ruling. `compile` reports and refuses; it no longer exits.**
`Commands.rtn` — `if !processCode(field) exit(1);` became `if !processCode(field) return null;`.
`processCode` had already reported through `reportCodeFail` by the time control reached that line, so
the exit added nothing but the end of the process, and a refusal is now a **value a caller can
tally**. *Verified:* a `runParse(Start)` used to die at the first `ERROR processCode`; it now reports
**six** refusals and keeps going. And the measurement the exit was suppressing is finally
takeable — see the full-population count below. Fleet UNMOVED across the change, canary 303 → 303.

**F-17f — ⚠ A BRACED `else { }` BLOCK IN AN ACTION BODY ENDS THE `define` BLOCK EARLY.** Candidate
bear trap, reproduced and bisected 2026-08-18, **not diagnosed**. Symptom: `RunRulE: expected a
method not <firstActionName>` for every token after the offending action, i.e. the rest of the
define is read as top-level statements. Bisected to the braces alone — the same body with the arm
hoisted into its own action parses clean. Same family as `incant/bothCensus`'s header note
*"no braced block in a body (KANT-40)"*, which records the fact without a cause. **The workaround
that works:** hoist the arm into its own action, or use `if <negated>;` plus an indented block and a
`return`. `incant/walkPhase` is built that way and says why.

**F-17g — the census fixtures print a stray field name in front of every `cerr` row.** `incant/
bothCensus` prints `row  A - quoteBody BlocK`; `incant/walkPhase` prints `quoteBody COMPILING
quoteBody TokenXP`. The columns and counts are unaffected, and both fixtures tally over their own
printed lines, so no measurement is wrong. Cosmetic, but it makes a census log hard to read and it
is almost certainly the sticky-print-default family (project memory: *"tok `print` default is sticky
across externs and files"*). *Done when:* a census row prints its tag and nothing else.

**F-17h — `~/data/support/Include/groups.ext` has been dirty since 2026-08-18 09:57 and is
SUBSTRATE.** 16 added lines: `compile`, `showBody`, `gJitEmitter`/`setJitEmitter`, and ten
`jitEmit*` prototypes — the extern declarations for commands landed over the past week. It is a real
build dependency living **outside this repo** (bear-trap #11), so `git status` here never shows it,
and `pop.sh`'s two-repo tree line is the only thing that does. Every build today, including the F-15
certification, depended on it. Per the kitchen law it stopped being live-task WIP the moment a
baseline was captured over it. **Owner: Tony** (his working copy, support repo).

### F-16 — ⚠ `walkRules(NumbeR)` NEVER WALKS `NumbeR` — a bare name at top level DEREFERENCES through `isGROUP`
**Where:** `IncantForms/WorkingOn/parser:89-95`, the driver calls. Applies to any rule whose data is
a group — `NumbeR` and `ANYtoken` are the two measured.
**What:** a **bare rule name written at top level** resolves through the group indirection and hands
the action the rule's TARGET, not the rule. Measured 2026-08-18, both halves in one run:
```
who(NumbeR)                      arrived as numberSet   hasData          <- a LEAF, no list
ANYorNum["NumbeR"] then who(n)   arrived as NumbeR      hasData len 2    <- the real rule
```
`ANYtoken` behaves the same way and arrives as `NamE`.
**Why it matters, and it is the direct explanation of the 08-18 offline report:** `walkRules(NumbeR)`
printed `numberSet=... CENSUS leaf-install : numberSet` and NumbeR "never got compiled" — because
**NumbeR was never the argument.** The leaf-install was `numberSet` doing exactly the right thing.
The read *"generateParse early-outs because NumbeR has data"* is true of the node that arrived and
says nothing about NumbeR.
⚠ **Scope, so this is not over-claimed:** the deref is at **name resolution**, so descent is
UNAFFECTED — `iterate` and `[]` both hand back the real node (measured above). Only rules named
directly in a driver line are hit. The `walkRules(Start)` census is therefore sound for everything
it reached by descent.
**Consequence for the "pick one" ruling:** the real `NumbeR` carries **data AND a 2-long list**, so
`generateParse`'s own both-present warning is correct and has simply never been reachable from a
bare-name driver call. Whatever way the hybrid bootstrap rules are ruled, the partition assertion
has to run over the walked population, not over hand-typed names.
**Done when:** the driver reaches the real node — e.g. a `walkRules` entry point that takes the
rule by subscript from its registry — and `walkRules(NumbeR)` reports on `NumbeR`.
**Owner:** Tony (his file). **Size:** one call-shape change plus a decision on the hybrid rules.

### F-15 — ⚠⚠ `hasAttributes` SHADOWS `hasMembers` IN `parse()`, SO AN ALTERNATION RULE DIES THE MOMENT IT IS HANDED A BODY
**Where:** `GroupItem.twk:1347-1352` (`GroupItem::parse`) —
```
        if testMatch || onGroup || hasAttributes {
            ...
            if sukcess && hasAttributes                 sukcess = testAttributes(ruleStuff); }
        or isRule && hasMembers                         sukcess = testOptions(ruleStuff);
```
`or` chains the two arms, so **a rule that owns any attribute never reaches `testOptions`.** And
`testAttributes` (`RuleStuff.twk:336`) **skips every `noPrint` attribute** and returns its
`result` local, which stays false when every attribute was skipped. So an alternation rule holding
nothing but noPrint attributes **matches nothing at all**.

**Why the parse walk trips it:** `generateParse` attaches its generated `CodE` with `+%`
(add-attribute) and marks it `noPrinT`; `processCode` attaches the resulting `BlocK` the same way
(`GroupActions.rtn` — `field +% result; result.noPrint = true`). Either one is enough. The rule
stops matching, the parse that was reading the body runs off the end of its input, and the report
is `ERROR processCode: <rule> parse failed / failed at :reached end of input`.

**Evidence, measured 2026-08-18 on Tony's 10:14 binary.** Eleven rules, **an EMPTY body**
(`{ return runRuleAction(this); }`) so the body text cannot be the variable, one process each:

| shape | rules | outcome |
|---|---|---|
| attributes | `QuotE` `StringXP` `TokenXP` `Braced` `BlocK` `Iterate` `Xpress` | **ok 7/7** |
| members | `ANYorNum` `StatemenT` `WardeD` `InvokeArg` | **FAIL 4/4** |

⚠ **Two attractive causes were tested and FALSIFIED first**, and neither is the mechanism:
`OR`-vs-`AND` (forcing the conjunct to `AND` on `ANYorNum` fails identically), and `compile`'s
`code +% grup` stealing or re-affiliating the shared member nodes (dumped before and after — the
members are untouched).

**Negative control (H7), and it is the row that makes this a finding rather than a correlation:**
`IncantForms/WorkingOn/altShadowT`. It hangs **one noPrint attribute** on `ANYorNum` — no body, no
`compile`, no `isCodeD` — and the very next *invocation* in the file cannot be parsed:
```
A  poisoned ANYorNum with one noPrint attribute -- row B must now fail to parse
RunRulE: expected a method not rowB
```
⚠ Its row B must be an **action call with an argument**, not a `cerr`. A first draft used `cerr`
and **parsed clean under the poison**, which would have read as the defect being absent —
`ANYorNum` sits under `TokenXP` and is reached only when a name is followed by an invocation
argument. Match the probe to the path.

**Why this is bigger than one defect:** it means **no generated body can be attached to any
member-shaped grammar rule** by the current spelling, and a successful `processCode` re-poisons the
rule with its `BlocK` even if the `CodE` problem is dodged. **Phase 1 of a generate-then-compile
split would therefore poison every alternation rule in the grammar before phase 2 ran.**

**Done when:** Tony rules on where a generated body lives for an alternation rule, and
`altShadowT` **inverts** — row B parses and the sentinel prints. Candidates, his call:
(a) make the alternation arm reachable — test `isRule && hasMembers` first, or teach the guard to
mean *has a non-noPrint attribute*; (b) hold `CodE`/`BlocK` off the live rule until an explicit
activation phase (this is the loader-separation item, and it now has a second paying customer);
(c) rule that a rule is sequence-or-alternation and never both, and store the body somewhere the
parse never walks.
⚠ **(a) has grammar-wide blast radius** — it changes the match order for every rule that owns both
attributes and members — so it wants a fleet-unmoved capture before and after, not a spot check.
**Owner:** Tony (ruling), then whoever implements. **Evidence is complete; no re-derivation owed.**

#### ⚠ PRE-FLIGHT CENSUS FOR THE GUARD REORDER — RUN 2026-08-18, AND IT IS **NONZERO**
Instrument: `incant/shadowCensus` (extends `incant/bothCensus` with a data and a group column,
because the reorder bypasses **testMatch and onGroup**, not only `testAttributes` — a census of
attributes alone would have cleared the edit on incomplete grounds). 79 rules, Grokking:

| A M D G | count | reorder impact |
|---|---|---|
| `A---` attributes only | 40 | none |
| `--D-` data only | 17 | none |
| `-M--` members only | 11 | **this is what the reorder repairs** |
| `----` | 6 | none |
| `A-D-` attributes + data | 3 | none — no members |
| **`-MD-` members + data** | **2** | ⚠ **AT RISK** |

**Zero rules own both attributes and members** (confirms `bothCensus`). The two at-risk rules are
**`BrancheS`** (`grammar:96`, `bin`, members `break`/`continue`/`return`) and **`Operators`**
(`grammar:119`, the operator registry used as an alternative of `Token`).

**Why they are genuinely at risk rather than nominally.** Both carry data and NO attributes and are
not groups, so `testMatch` is the only thing in arm 1 that can make either succeed — and both
demonstrably do succeed today (`pop.sh`'s `loopBranchT` parses `break`/`continue`; every expression
in the fleet parses an operator). After the reorder, a members-shaped rule takes `testOptions` and
**never reaches `testMatch`**, so both would be re-routed onto an alternation walk over their
members. For `Operators` that also discards the registry's documented **longest-match** discipline,
which `parseContainer` implements and `testOptions` does not.

⚠ **AND THE ROUTE THAT WOULD HAVE SAVED THEM IS NOT INSTALLED.** `setParse` — which is what would
give a bin or registry `parseContainer` — has **exactly one caller in the whole tree**, and it is
`generateParse` in `IncantForms/WorkingOn/parser`. The other door, `setParseMethod`, is reached only
through the explicit kant/`parseMethod=` binding (`genParse.rtn:868`, `:1456`). So in an ordinary
run `defStuff.parseMethod` is null and **every rule takes the arm chain**, exactly as `parse()`'s
own comment says. Containers are not protected by having a container parser; they are protected
today **by the very ordering the reorder inverts**.

**What this hands back to Tony (order-of-operations step 4 says list, do not edit):**
1. The reorder as spelled needs an exclusion for containers — `isRule && hasMembers && !binTypE`
   and something for `isREGISTRY` — or
2. the narrower repair of the same defect: leave the arm order alone and make the guard mean **has
   a non-noPrint attribute**. That is the false-by-vacancy repair in its own terms, and it moves
   **nothing** in this census — both at-risk rules have no attributes at all, so their guard value
   is unchanged — while still letting a poisoned alternation rule reach `testOptions`. Or
3. rule 2 (pick-one) FIRST: `BrancheS` and `Operators` are themselves data-plus-structure hybrids,
   so splitting them removes the ambiguity rather than working around it. On this reading the
   pick-one conformance pass is a **prerequisite** for the reorder, not a follow-on.

**Baselines banked on the bare binary before any edit** (`tok GroupRules.twk` with no directives
file, canary `302 -> 302`, rebuilt 11:31): fleet **40 green / 1 parked**, reds `iterT1m` x2 +
`jsonTest baseline`; jitLadder **205 ok, stderr 0, one owned red (JV/F-12)**. Both match the
2026-08-17 seal exactly.

#### ⚠⚠ PHASE-ONE SHADOW CENSUS — RUN 2026-08-19, AND IT PRICES THE (b) PULL-FORWARD AT **ALL OF IT**
Instrument: `incant/phaseProbe` (Tony's ruled next measurement, banked 2026-08-18). Same four
columns as the pick-one census, read **twice in one process** — once on the clean tree, once after
the two-phase walk — so a rule whose shape changed is a printed difference rather than an argument.
Run on the 2026-08-19 09:09 bare binary. Exit 0, sentinel present, **56 bodies generated**.

**INSTRUMENT CHECK FIRST, and it is the reason the numbers below are readable.** The probe emits a
warm-up S2 block while the tree is still clean; it must agree with S1 row for row, or the two shape
readers do not read the same thing and every conclusion is about the readers. **79 rows, AGREE.**

**THE FLIPPED SET — 11 of 79 rules are reclassified by phase one:**

| flip | count | rules |
|---|---|---|
| `-M--` → `AM--` | **8** | `ANYorNum` `ElsE` `GrouP` `InvokeArg` `LoopRestrict` `StatemenT` `Token` `WardeD` |
| `----` → `A---` | 3 | `DEFINing` `PRINTing` `tokenize` |

⚠ **The eight are F-15's poisoned shape exactly** — a members-only alternation rule acquiring an
attribute, which is the thing that stops it matching. Zero rules owned both before the walk, so
**every one of the eight is a hybrid CREATED by generation**, not one that was already there. The
three `----` rules are harmless: no members to shadow.

**AND THE HALF THAT PRICES IT. The intersection with the rules the parser needs in order to read a
code body is TOTAL: 11 of 11 flipped rules are reachable from `BlocK`; ZERO fall outside.** The term
graph is emitted from the clean tree (275 edges over 79 rules) and the reachability is computed in
the shell where it can be checked by eye.

**What that settles:** there is no subset of the grammar that phase one damages harmlessly. Deferring
off-rule storage behind phase two is not available, because phase one reclassifies rules phase two
needs — all of them. **This is the measurement F-15 option (b) was waiting on, and it comes back
in favour of (b) being done FIRST, not last.** *Done when:* Tony rules. **Owner:** Tony.

### F-23 — `NamE` HANGS UNDER A ONE-PHASE COMPILE AND REFUSES CLEANLY UNDER A TWO-PHASE ONE
**Where:** reproducer installed as `runNamE` in `IncantForms/WorkingOn/parser` — swap the driver line
at the foot to `runNamE(NamE);`. It hangs at a labelled `cerr`, so the last line printed names the
statement.
**Measured 2026-08-19**, five configurations, bare `compile` throughout (no `:=`, per F-22):

| configuration | NamE |
|---|---|
| standalone, no prefix, driver frame | **137 hang** |
| standalone, no prefix, walk's own call path | **137 hang** |
| after an 18-rule TokenXP prefix, either frame | **137 hang** |
| after the FULL 30-rule TokenXP prefix | **137 hang** |
| inside `incant/walkPhase`'s **two-phase** run | **refuses cleanly** — `ERROR processCode: NamE parse failed`, run completes exit 0 |

⚠⚠ **THE PHASE READING ABOVE IS RETRACTED, SAME DAY, 2026-08-19. THE DISCRIMINATOR IS `setParse`.**
The table's last row differs from the other four by **one call**, and it is not the phase split: the
parser's `genParseTest` calls `setParse`; `walkPhase`'s `wpGen` **does not**. Two controls, run as a
pair:

| run | result |
|---|---|
| `runNamE(NamE)` — genParseTest **with** setParse | **137 hang** |
| `runNamEnoParse(NamE)` — identical, setParse **suppressed** | **exit 0, completes** |
| `walkPhase` as committed (no setParse) | 56 clean refusals, sweep finishes |
| `walkPhase` with setParse **added** to `wpGen` | ⚠ **HANGS ON ITS FIRST SWEPT ITEM** (`StatemenT`), zero refusals reported |

**So it is not NamE, and it is not the population.** I attributed the difference to Ruling 4's
two-phase split; the two-phase arm simply never armed the rules. **Structural claims on this project
hold and causal ones fail — this was a causal one, and it is the sixth.**

⚠⚠ **THE HANG NO LONGER REPRODUCES — MEASURED 2026-08-26, AND THE SENTENCE IS THE LABEL SEAM.**
A full walk over `Start` with activation ON now **completes at exit 0 with its sentinel reached**:
42 refusals, 68 leaf-installs, 22 already-coded. The crib this row was written against predicted six
refusals and then a hang. The change it follows is the label seam closing on 2026-08-25 (`d28cd7d`);
nothing in the parser form was touched between the two measurements except the rename.

**The tables above are NOT rewritten** — they record what was run, under the names it was run under.
`genParseTest` is now **`generateParse`**, and the two reproducers named in the second table
(`runNamE`, `runNamEnoParse`) **retired 2026-08-26**; their provenance is in DesignDocs under
`KantParser` → `KantParserHangHistory`.

⚠ **`setParse` SURVIVES AS A GATE, FOR A DIFFERENT REASON THAN THE ONE THAT MINTED IT.** The toggle
is now `activating` and it is **not** a hang control any more. Re-measured 2026-08-26, both arms
completing:

| activation | refusals | leaf-installs | refusal positions |
|---|---|---|---|
| **OFF** | 37 | 60 | every refusal names where it stopped |
| **ON** | 42 | 68 | **36 of 42 collapse to `reached end of input`** |

So it changes the population reached **and** the legibility of every refusal. It is kept as a
measurement-quality gate of the `compiling` family. *Status:* **the hang is discharged; the gate is
retained on new grounds.* **Owner:** Tony, on review.

⚠ **AND THE MECHANISM WAS IN WRITING BEFORE IT WAS MEASURED**, which is the only reason a reading is
offered at all. `setParse` binds `parseMethod = parseRule` (`GroupRules.mm:12200`, one-shot behind
`if (!parseMethod)`), and `parseRule` reads the rule's own `CodE` (`:9949`). So compiling an armed
rule's body re-enters that rule through its own generated parse. **F-17a** already called setParse
during generation *"activation happening during generation"*, and **F-18**'s ruling already recorded
that `field.parse(...)` *"trades crash for infinite recursion through the parseMethod fork"*. A hang
is what that predicts. ⚠ **NOT MEASURED and not claimed: the recursion itself.** Breakpoints B9/B10
in the parser crib are aimed at exactly that — the same tag repeating in `parseRule` is the loop.
**Done when:** ruled. **Owner: Tony**, in Xcode — and the texture differs from F-22's: a hang gives no
crash frame, so the question is what is *cycling* when the process is interrupted.

### F-25 — the provenance exhibit came back NEGATIVE: hand-defined and walk-installed BOTH compile
**Where:** `IncantForms/WorkingOn/parser` — `runTokenHand(tokenHandSubject)` and
`runTokenWalked(Token)`, built 2026-08-19 to the brief.
**Expected:** hand compiles, walked refuses — provenance as the discriminator behind the 56/56.
**Measured: both compile, exit 0, both sentinels.** So **provenance is not the discriminator**, and
the confound the pair carried (hand side a plain field, walked side the live grammar rule) never had
to be resolved. ⚠ Note what it does NOT say: `Token` **does** refuse inside `walkPhase`'s sweep. Same
rule, same install path, opposite verdict — and the difference between those two runs is `setParse`
again (see F-23), not how the body was authored.
**Kept in the file** as a negative exhibit and as the control for the setParse pair.
**Owner:** none — this row is a result, not a task.

### F-24 — `compile` returns the FIELD for an UNCODED subject, so a sweep cannot tell compiled from never-coded
**Where:** `Commands.rtn` — `if !field.isCoded goto endCompile;` and `endCompile: return field;`.
**Evidence:** `incant/compileProbe`'s own negative control, row **C**, prints
`C ???? compile returned a field on an UNCODED subject -- rows A and B discriminate nothing`. It has
been saying so on every run; it is not in `pop.sh`, so nothing was watching.
**Why it matters more after F-17e than before:** the return value now carries a verdict — `null`
means *refused* — so a third meaning (*there was nothing to compile*) is riding on the same channel
as *compiled fine*. One channel, two meanings.
⚠ **Scope, so the count below is not over-doubted:** it does **not** touch the 56/56 figure. Every one
of those 56 was marked `isCoded` by phase one, so none took the uncoded path.
**Done when:** an uncoded subject returns null, and compileProbe row C goes green.
**Owner:** unassigned. **Size:** one line plus a comment. **Good minion candidate.**

### F-22 — ⚠⚠ CAPTURING `compile`'s RETURN WITH `:=` CRASHES THE PROCESS, AND IT FAKED AN ENTIRE INVESTIGATION
**Where:** any fixture writing `x := compile(field);`. Was in `incant/row8T` and in `incant/bisectQ`'s
driver-frame arm; both now use the bare `compile(field);` that `walkRules` has always used.
**The measurement, one variable, 2026-08-19:**

| statement | QuotE, no prefix |
|---|---|
| `bqTarget := compile(argument);` | **exit 139** |
| `compile(argument);` | **exit 0, sentinel** |

Same rule, same generated body, same stack frame, same binary, nothing else changed.

⚠ **WHAT IT COST, AND THIS IS WHY IT IS A ROW RATHER THAN A NOTE.** It produced a complete, coherent,
entirely false finding. `row8T` reported `QuotE` 139 (2/2), `NamE` 137, `tokenize` 139, `GrouP` clean
— read as *"members-shaped rules compile, attribute-shaped rules crash"*, which is plausible, matches
the project's known fault line, and is **wrong**. Re-run with the bare call: **`QuotE` exit 0,
`tokenize` exit 0, `GrouP` exit 0.** Two of the three crashes were the capture.
**The `GrouP` row is what made it convincing** — one green row in the matrix reads as proof the
instrument discriminates, when it only proved this defect is not universal.

**RETRACTED BY THIS ROW:** row8T's crash matrix, and with it the "QuotE compiles inside the walk but
crashes alone" order-dependence lead. **There is no order dependence.** Measured: `QuotE` compiled
through the walk's own call path with a **zero-rule prefix** passes, and with the full 18-compile
prefix from the driver frame crashes — the prefix was never the variable. The walk passed because
`walkRules` calls `compile(argument);` bare; every crashing probe captured the result.

**STANDING:** `NamE` still **hangs (137)** with the bare call, killed at 45s and at 150s. That one is
real and survives the correction. **Not investigated further** — it is the offline walk's territory.
**Candidate bear trap, symptoms only, NOT diagnosed** — same family as #3 (`:=` stamps `byRef`
permanently on its argument), but that a `:=` capture of a **command return value** segfaults is a
symptom and no mechanism is claimed here.
**THE TREE-WIDE SWEEP, 2026-08-19 — four other sites, LISTED AND UNTOUCHED per the brief:**
`incant/enumT:53` · `incant/walkPhase:129` · `incant/compileProbe:65` · `incant/compileProbe:75`,
all of the form `x := compile(...)`. ⚠ **None of them currently crashes** — all three files run to
exit 0 today — so this is a latent list, not a breakage list. `walkPhase` was cross-checked directly:
re-run with `=` instead of `:=` it returns the **identical** verdict (56/56), so its census figure is
not an artifact of the capture.
⚠ **Deliberately NOT on this list: `:= new(...)` and `:= copyOf(...)`.** Those are the sanctioned mint
idiom — `:=` exists so the argument's tag survives (bear-trap #1) — and there are ten of them in
`incant/generate` alone. The suspect shape is a **command return**, not `:=` itself.
**Done when:** either the mechanism is ruled, or a trap entry says do not capture a command's return
with `:=`. **Owner:** unassigned.

### ⚠ PRE-FLIGHT FOR THE CONTAINER RESHAPE — RUN 2026-08-19, AND THE READER COUNT IS WRONG
**Direction (Tony's, pre-work only, no edit authorized):** the bins' `D` is the character set read
through `inSet`; make it a labelled attribute on the NumbeR-reshape pattern, `-MD-` goes 2 → 0, and
pick-one holds without amendment.

**THE GREP WAS ASKED FOR TWO READERS AND FOUND FIVE, AND THE FIFTH IS A WRITER.**

| # | site | what it does with the set |
|---|---|---|
| 1 | `parseContainer` — `Generate.rtn:85` | reads (named in the direction) |
| 2 | `testContainer` — `RuleStuff.twk:386` | reads (named in the direction) |
| 3 | **`containerTo`** — `RuleStuff.twk:577` | reads — the LABELLED-container road added for genParse (IA-0/CT). **Not named.** |
| 4 | **`setGuard`** — `GroupItem.twk:500` | `if isSET { guardSet = characterSet; guarded = true; }` — **a bin's GUARD IS its set** |
| 5 | ⚠⚠ **`addGroup`** — `GroupItem.twk:80-86` | **WRITES it.** `if binType { PLGset binGuard = guardSet; set((int)*group.tag); binGuard = characterSet; setSimple(group.tag); }` |

⚠ **ROW 5 CHANGES THE SHAPE OF THE JOB, and it also answers a question left open on 2026-08-19
morning** (*what IS that isSET datum, and does `processFlags` derive it from the members?*).
**The set is not authored anywhere. It is DERIVED, incrementally, at add-member time** — every
`addGroup` onto a bin folds that member's first character into the set. So "move the set to a
labelled attribute" is not a data-placement edit:
- either **`addGroup` must be taught to write into the attribute** — and `addGroup` is core
  bootstrap machinery on every add in the system, so that is blast-radius work, not a reshape; or
- the set stops being maintained and becomes **hand-authored**, in which case it goes stale the
  first time a member is added to a bin and nothing says so.
**Neither is what the direction assumed.** Row 4 compounds it: the same set is the rule's guard, so
moving it moves guarding too.

**THE POSITIVE CONTROL — and the premise "the fleet won't certify this either" is HALF WRONG,
measured over the 19 fixtures `pop.sh` runs.** Unlike the float reshape, where fleet coverage was
genuinely **zero**, container membership is covered by value:

| what | fleet coverage |
|---|---|
| `BrancheS` membership | **covered** — `loopBranchT`, presence-with-value: break → **3**, continue → **12** |
| `Operators` symbol longest-match | **covered** — `==` ×13, `++` ×20, `:=` ×6, `&&` ×5, `+=` ×3, `!=` ×2, `>=` ×1. Each is a multi-char operator whose first character is itself a registered operator, so a longest-match regression goes red in 13 places at once |
| `Operators` word forms | partial — `AND` ×12, `IN` ×4, `OR` ×1, `GO` **0** |
| **the documented failure mode** | ⚠ **NOT COVERED** |

**What a new control must add, and it is the `--g` disease `testContainer`'s own header describes:**
*"any container holding both a symbol and a word can produce it"* — the scan builds a set-based span,
finds no entry, and the whole match fails rather than backing off.
1. **zero-coverage prefix pairs:** `||`, `<=`, `>>`, `<<`, `:+` — all **0** occurrences in the fleet.
2. **word-beside-symbol:** `AND`/`OR`/`IN`/`GO` adjacent to `&`/`|`, which is the exact stated flaw.
3. **a `BrancheS` member as the prefix of a real identifier** — a *code* identifier named e.g.
   `returnValue` or `breaker`. The fleet has none; the six hits for that pattern are all prose in
   fixture headers.
**Done when:** those three rows exist, green, BEFORE any edit — and row 5's decision is made, because
it decides whether this is a reshape or a change to `addGroup`. **Owner:** Tony (ruling), then whoever
implements. **No edit made.**

### F-53 — ✅ **CLOSED 2026-09-04** — `minusMinusGate`: `--` on an iterator emits NOTHING under the JIT
**Fixed.** `jitEmitIterStepBack` (`jitEmitters.rtn`) bakes `&opMinusMinus` — `jitEmitIterStep`'s
twin, one token different — and `opMinusMinus`'s jitting gate moved **inside** the `isIterator` arm,
above its `return`, mirroring `opPlusPlus`. Canary **332 → 333**, the +1 being the new emitter.
Certified by ladder rung **JD**, whose H7 negative control was driven: with the gate move reverted
and rebuilt, `iterPrev` and `iterCondB` both vanish from the IR **and the run hangs** — the
emit-time walk running away, which is extra evidence the gate is load-bearing.
⚠ **Two clauses of the ruling could not be built as written, and both are recorded rather than
worked around.** *(a)* **Not the `jitEmitter` slot:** a unary op carrying a slot is refused loudly
and runs INTERPRETED (`GroupActions.rtn:1656`) — installing it there would have inverted the fix.
`++`/`--` are `unary ruleMethod=` and carry no slot. *(b)* **`gJitSlotCount` therefore does not
move**, and the JM rows cannot assert a +1 for a unary; `gJitSlotUnaryRefused` is the counter that
would have moved. *(c)* **No `groups.ext` mirror line was needed** — `jitEmitIterStep` has none and
is called the same way from the same include chain; the build confirms it.

⚠ **CANARY CORRECTION, 2026-09-04.** The four **C-162** commits (`7fd6fdc`, `8c14bad`,
`545597e`, `b432458`) state **canary 332** in their certificates. **The measured value on that tree
is 333** — F-53's `jitEmitIterStepBack` landed before C-162 began, and nothing was lost: the extern
is present in `GroupRules.h` and four times in `GroupRules.mm`, and rung **JD** is green on all five
rows, which is the witness that would have gone red had the extern vanished in a retok. **The
commit messages are a transcription error and the tree is correct.** Cause named rather than
excused: the certificate line was carried forward from the class-(a) template instead of being read
off the tree — a number reused rather than measured, which is the failure this file has a ledger
for. Recorded here because F-53 is where 333 was established and is where an auditor comparing the
two numbers will land; the commits are not rewritten.

### F-68 — `incant/designDocs` has NO staleness discipline for its TokFiles half
**What:** Tony's observation, 2026-09-15: the register is getting long and its entries are liable
to go out of date and stay that way. The structural version of that worry is an **asymmetry
between the two populations living in one file**. `ProblemRecords` HAS a staleness discipline —
the trim gate, `status` terminal plus `reviewed` past the `-- unreviewed --` placeholder, asserted
by `genLadder/ddPop.sh` with an H7 negative control. **`TokFiles` has none.** A comment entry is a
claim about a method, and nothing ties the claim to the code: refactor the method and the entry is
silently wrong, with no instrument anywhere that can notice.
**Where:** `incant/designDocs` — 6233 lines and 447 named entries at HEAD, 2026-09-15.
**Evidence:** ⚠ **A FIRST CENSUS WAS RUN AND IS VOID — recorded so nobody repeats it.** Matching
dotted keys by grep and intersecting last segments against defined entry names reported *"304 of
447 never cited"*. That number is **not usable**: the register is a TREE, so `aCTionBlocK`,
`aCTionIF` and their siblings are intermediate parent nodes rather than leaf entries and are never
cited as a last segment, and ordinary C++ member access (`adjustedFrame.origin.y`) pollutes the
cited set from the other side. H9 exactly — the census matched a surface form, not the idiom
family. **The real instrument is a walk, not a grep**, and `incant/lookup` and `incant/pop/ddGate`
already walk this tree; the check wants to be an incant fixture that asks each entry whether its
key is live and each key whether its entry exists.
⚠ **AND THE RULED INLINE FORM MAKES THIS HARDER, WHICH IS A COST NOBODY HAS PRICED.** The
2026-09-15 ruling is `// slug sentence?` with the **dotted path never inline**, and CLAUDE.md
already names what that loses: *"you can no longer spot a drifted block by reading its path."* A
bare slug is not greppable as a key, so the source side of any dangling-pointer census is now
weaker than it was the week before. The comment trial deferred this row pending *"evidence it is
needed"*; this is that evidence arriving from the register's own growth rather than from a miss.
**Done when:** every TokFiles entry's key resolves to a live site and every key in source resolves
to an entry, asserted by a fixture with an H7 control, **and** a rule exists saying what makes an
entry stale and who retires it — the `ProblemRecords` trim gate is the model to copy.
⚠ **Gated:** `incant/designDocs` does not currently parse on the working tree (`include(designDocs)`
dies at `DisplayDesignHTML`, bear-trap #32's misdirection), so no walk-based census can run until
that is resolved. **Owner:** Tony for the staleness RULE, unassigned for the fixture.
**Size:** the fixture is small; the rule is a ruling.

### F-67 — `where=before` on a directive inserts AFTER the matched line
⚠⚠ **CLOSED 2026-09-16, IN TWO REPAIRS, AND THEY ARE TWO DIFFERENT DEFECTS THAT LOOKED LIKE ONE.**
The entry's graded candidate was **right about its own scope and wrong as an explanation of the
headline** — which is exactly what grading it bought, and why it survived to be confirmed rather
than being discarded with the theory it was attached to.

**THE MEASUREMENT CAME FIRST AND IT WAS BIGGER THAN THE ENTRY.** Six probes — a three-line buffer,
a match on line 1, 2 and 3, each in both directions — and `where` **did nothing at all**: before and
after produced **byte-identical placement at every position**, the payload always landing after the
matched line. That is not an off-by-one in anybody's arithmetic; it is an arm that never runs.

**Then one more run said which half was dead, with a control.** `where` prints `before`, and
`where == "before"` reads **0**:

| spelling | `where=before` | `where=after` (control) | verdict |
|---|---|---|---|
| `where == "before"` | 0 | 0 | **void — never true** |
| `wCap := where;` then `wCap == "before"` | 0 | 0 | void |
| `where.text == "before"` | 0 | 0 | void |
| **`*where == "before"`** | **1** | **0** | ✅ discriminates |
| `where eq "before"` | 1 | **1** | void — always true (bear-trap #28: kant has no `eq`) |

**THE FIX IS ONE CHARACTER AND THE FILE'S OWN CONVENTION IS THE PROOF.** A hoisted local is a
HOLDER, and `incant/directives` already stars every other one — `*fromThis` twice, `*toThis` three
times. `where == "before"` was **the only unstarred read in the file**. Starred, `dirT` moves
exactly one line and nothing else; middle and tail now place correctly in both directions.
**H7 control:** star removed, `where=before` lands after its line again.

⚠⚠ **THE SECOND REPAIR — THE ENTRY'S OWN GRADED CANDIDATE, CONFIRMED THEN FIXED.** `where=before`
on the FIRST line of a buffer inserted one character INTO it: `hHEAD-PAYLOAD` then `eadLine alpha`.
⚠ **It was UNREACHABLE until the star landed**: while `before` never fired, the first-line path
could not be taken, so nothing could have confirmed or killed the candidate. It became reachable and
wrong within the hour, was **pinned RED ON PURPOSE to the RIGHT answer** (H7's other half), and
**graduated the same day** (H6) when the repair went in.

**THE ONE-LINE CAUSE:** `getMarkLineAt`'s walk ended `if lineStart >= start lineStart++;` — and
`lineStart` can never be BELOW `start`, so **the `++` always fired**. Right when the walk stopped at
a `\n`, because it steps over the newline; one character too far when it stopped at the buffer head.
**THE FIX ASKS WHAT THE WALK ACTUALLY STOPPED ON:** `if lineStart == '\n' lineStart++;`, which is
correct in both positions and makes the `else lineStart = start;` beneath it unnecessary — that
branch was **dead**, being reachable only when `lineStart` was already `start`.

**Certificate:** `Instruct.rtn` one line, bare retok (zero armed directives, zero directive markers
in the `.mm`), generated diff **two lines out, one in, `GroupRules.h` byte-identical**, canary
**329** both sides, rebuilt. **Fleet 317 → 318 green, red 52 → 51, and the ONLY row that moved
across a full C++ rebuild is `dirHeadT`'s own, red → green.** ddPop 5/1 · decodePop 14 · countPop
0-of-45 · formsPop 14 · frontier station 5 · alphaLint 10 · inArmsT sentinel — all identical either
side of the rebuild.

**One case is measured but NOT covered by a fleet row, and it is named rather than left silent:**
`where=after` at the HEAD is correct (probe: payload below an intact `lineOne alpha`). It has no row
because `getFile` is once per FIELD and the mark only ever advances, so a head case cannot share a
buffer with anything — one head case per run, and the red one earned the run.

**The original entry, kept because its graded candidate is the half that turned out to be true:**
**What:** `insertAt` with `where=before` lands its text after the matched line, not ahead of it.
Measured twice 2026-09-15, independently: `incant/directives`' own `dIRECTive2` (`fromThis="x ="`)
puts its line below `x = "hi";` while the fixture header says *"a `Stuck this in before` line ahead
of the `x =` line"*; and a single-directive probe on a two-line sample put its text below
`plainAnchor:`. So the fixture's documented intent and its behaviour have disagreed since it was
written, and the rows in `pop.sh` now pin the BEHAVIOUR.
**Where:** `insertAt` in `incant/directives` (the `where == "before"` arm is a bare
`source += *toThis` at the mark getLine left), and `getMarkLineAt` in `Instruct.rtn`.
**Evidence:** ⚠ **CANDIDATE CAUSE, GRADED, NOT CONFIRMED** — `getMarkLineAt` ends the match with
`if lineStart >= start lineStart++;` and `lineStart` can never be below `start`, so that test is
always true and the `++` always fires. For a line reached by walking back to a `\n` that is
correct; for the FIRST line of a buffer the walk stops at `start` and the `++` steps one character
INTO the line. That predicts a first-line off-by-one, and a first-line probe did corrupt mid-word
(`plai` + payload) before the no-match arm landed. It does NOT by itself explain a mid-buffer
`where=before` landing a whole line late, so something else is in play and this is one command away
from being measured: print the mark offset either side of the insert.
**Done when:** `where=before` puts its text ahead of the matched line for both a first-line and a
mid-buffer match, with the `pop.sh` rows re-pinned and a sentence (H6) saying the behaviour moved.
**Owner:** unassigned. **Size:** small, once the mark arithmetic is measured rather than read.

### F-66 — a directive cannot express DELETE, because absent-vs-present `toThis` is undiscriminable
⚠⚠ **CLOSED 2026-09-16 BY RULING AND BUILD — `deleteAt` IS A SEPARATE VERB.** Ruled by Clay, Tony
assenting: not a flag, not a sentinel. A `deleting` flag would have moved the conflation one field
over — `toThis` would still be read for two facts, the replacement text AND whether this is a
replace at all — and the measurement below says the second fact is not readable in-language at all.
**One verb, one fact.**
**The build:** `deleteAt(directive)` takes `source` + `fromThis`, removes the matched span with
`IN`/`-=`, and on a miss writes nothing and names itself through the same arm `replaceAt` uses.
It sits in `incant/directives` in its alpha slot beside `insertAt`/`replaceAt`, above `bail()`.
`replaceAt` and both usage guides lose the *"with no `toThis` it is a delete"* line, in the header
block, in the guide, and in `dirT`'s own comment.
**Three fleet rows in `dirT`, and the third is the one that certifies the RULING rather than the
code:** HIT pinned by the buffer line it produces (`y = "Thats all ": };`), MISS pinned by value on
the refusal text, and **SECOND FIRE** — `dIRECTive5` fired twice, where the second must take the
miss arm and leave the buffer byte-identical. A verb that decided by reading an absent field could
not have told the second fire from the first.
**H7 negative control, measured, two of them.** Removing `deleteAt`'s removal line while leaving
the miss arm intact: HIT **1 → 0**, SECOND FIRE **1 → 0**, MISS **1 → 1** — exactly the rows that
should move and the one that should not. (Removing the miss arm instead took the whole run to
**exit 139**, which is a louder red than wanted and whose cause was not chased.) `incant/directives`
restored byte-identical after both, md5 `bc2adbe664cbd0c1073c009194f84ffd`.
**Fleet:** 308 → **311 green**, red unmoved at 51; the only rows that moved are the three new ones.
⚠ **AND ONE ROW WAS RED FIRST, FOR AN INSTRUMENT REASON WORTH KEEPING:** the second-fire row's
anti-vacuity half originally counted `Thats all`, which the fixture prints **twice by design**
because it dumps the buffer BEFORE and AFTER. A perfectly good run read 2. Count the post-delete
line, never the shorter substring that straddles both captures; `pop.sh` carries the note.

**The original entry, kept because it is the measurement the ruling rests on:**
**What:** `replaceAt` documents *"with no `toThis` it is a delete"*. It cannot be, today. The
`:argument` hoist points a local at the found field and `clear()`s it when the field is absent, and
**no in-language test separates the two**: measured 2026-09-15 over a present and an absent
`toThis`, `toThis.data` read 0 for both, `toThis.isGROUP` 0 for both, `*toThis` then `.data` 0 for
both, and a direct `argument["toThis"]` subscript read truthy for both. Only the PRINTED value
differs — `HASVALUE` versus a tag echo — which is exactly the present-but-dataless case bear-trap
#26 records as caught by neither test.
**Where:** `replaceAt` in `incant/directives`; the guard is `if toThis;`, which is truthy always.
**Evidence:** the guard was briefly changed to `if toThis.data;` and the replace payload vanished —
the line was removed and nothing inserted — which is the same reading from the other side.
**Done when:** a directive with no `toThis` deletes its match and one with a `toThis` replaces it,
both asserted by value in `pop.sh`. ⚠ **The shape is a RULING, not a repair:** kant has no empty
string (bear-trap #28), so the options are an explicit `deleting` flag on the directive, a sentinel
value, or a separate `deleteAt` verb. **Owner:** Tony, for the shape. **Size:** small after that.

### F-65 — a MUTATING command called as `cmd()` now mutates its own registry entry
**What:** latent, introduced deliberately 2026-09-15 with `bail`. An empty `()` no longer hands on
the `InvokeArg` wrapper (`ruleActions.handleCall.emptyParens`), so `runOP`'s foot substitutes the
callee — a no-argument command now receives **itself**. That is the whole point for `bail`/`stop`,
which only READ the node. It is a hazard for a command that WRITES it: `clear()` would reach
`cLEAR`'s `input.clearData(); input.clearList();` **aimed at the `clear` entry in the Commands
registry**, and `new()` would set `isInitialized` on the `new` entry. Before the change these
landed on a throwaway Parens node.
**Where:** `Commands.rtn` `cLEAR`, `makeNew`; the class is "any `immediateAction` handler that
writes through its argument". The census of commands reachable as `cmd()` is 16 (2026-09-15).
**Evidence:** **no live site exists today** — `clear()`, `new()` and `quoted()` appear in `incant/`
and `IncantForms/` only inside prose and dead regions, which is why the fleet is unmoved at 298.
The one LIVE casualty was `audit()`, found by `oneTest baseline` and `bare-master population` going
red, and fixed in the same stroke: `auditRStuff` had been compensating with
`if target.tag eq "InvokeArg" target = 0;` and now asks `target.registry == ruler.commands`.
⚠ **The old sentinel was the ONLY one in the tree** — `grep '"InvokeArg"'` over `*.rtn`/`*.twk`
returns that one site — so there is no second compensator still to convert.
**Done when:** either a guard refuses a self-aimed mutation at the foot of `runOP`, or the two
handlers test `registry == commands` the way `auditRStuff` now does. **Owner:** unassigned.
**Size:** small, but the RULING on which of the two shapes is wanted is Tony's.

### F-55 — a field assignment inside a jitted WALK BODY does not land
**What:** a counter incremented inside `iterate … while ++cur;` reads back as **its own tag**
(bear-trap #26) after a jitted fire — the assignment never landed. The interpreted oracle is
correct, so the walk itself runs; it is the field write inside the body that is lost.
**Where:** measured with `incant/jitJD` and a `++` twin, 2026-09-04.
**Evidence:** ⚠ **`++` fails IDENTICALLY, so this PREDATES F-53 and is not a `--` defect** — which
is the whole reason rung JD asserts the emitted IR instead of a count. `jitJR` does field
assignment under jit correctly, so the discriminator is the **walk body**, not assignment.
**Done when:** a counter incremented inside a jitted walk agrees with the interpreter by value.
**Owner:** unassigned. **Size:** unknown — likely the same family as F-52.
**Located 2026-09-23 (jitter station 1 rider, measured, not fixed):** NO writer skips the slot —
the jitted IR stores `add` into the field's count cell every iteration. The field is DATA-LESS
(`jdCount;` in the define block), and a baked-address scalar store writes the number without
marking the field as holding a count, so it goes on echoing its tag (bear-trap #26). A one-line
patched copy that sets `jdCount = 7;` interpreted first reads jitted **3 / 4** against the oracle's
4 (the 7 overwritten at run time). The writer to fix is the jitted scalar store to a data-less
global: it owes the field its data type, as setContent gives it on the interpreted road.

### F-53 — SUPERSEDED HEADING, kept so the row above keeps its number

**What:** silent wrong code. `opMinusMinus`'s `isIterator` arm **returns** before the jitting gate,
so an iterator under `--` never reaches it: the walk runs once at **emit** time, `lastREF` is
written at emit time, and the compiled function contains **no loop**. Nothing announces it — no
refusal, no degrade line. This is the *exact* defect `opPlusPlus`'s own comment says
*"PLACEMENT IS THE FIX"* removed for `++` on 2026-08-04; **the fix was never applied to `--`.**
**Where:** `Instruct.rtn:715` (the arm's `return`) and `:717` (the gate, one line too late).
**Evidence:** C-158a's nine-row JIT census, `incant/designDocs` → `LastRef` → `JitMinusMinus`.
`opPlusPlus` is HELPER at `:1015`; `opMinusMinus` is UNREACHED for the same shape.
**Done when:** a `--` walk agrees by value on both engines at degrade 0, with a ladder rung driven
red by reverting the fix once.
⚠ **NOT a one-move mirror, and C-160 stroke 3 stopped on exactly this.** `jitEmitIterStep` bakes
**`&opPlusPlus`** as its callee (`jitEmitters.rtn:1223`), takes one argument, and has exactly one
live caller. Mirroring it for `--` needs either a **new extern** or a **widened signature** — a
`groups.ext` mirror change. Both are stop clauses, and *"any second site that turns out to need the
JIT's own write"* names this case. **The shape is ruled; the build is gated on Tony choosing
between a second emitter and a parameterised one.** **Owner:** Tony. **Size:** small emitter + rung.

### F-55 — `answersByPresence`: one family, five faces, and each one answered TRUE by existing
**What:** A test that means *"is there a value here"* is written as a test that only asks *"is
there a NODE here"*, so it answers true for a node carrying nothing. It is one mechanism, not five
coincidences, and it keeps arriving as **a plausible answer rather than a crash** — which is why
each face cost a separate investigation before anyone read them as a class.
**The faces, on the see line:**
| face | what it answered by presence | state |
|---|---|---|
| `aCTionIF`'s `result && isInitialized` | a FALSE flag tested TRUE | **FIXED** 2026-09-08, `bareIfTruth` + `opDot`'s `count = 0`, a matched pair |
| `!` on a data-less field | `if !isRulE;` skipped NOTHING while `== 0` skipped correctly | **PARKED** — `odoPopulation` and `pcWalk` both carry the spelling and filter nothing |
| a tag test inside an `iterate` body | `if taG eq "return"` matched EVERY member, 3 of 3, in four spellings | **OPEN**, `branchTagTruth`, and ⚠ bear-trap #28/#35's own prescribed cure (capture, then test) **does not work on it** |
| `eq` on a captured tag | the capture is REAL and the comparison is still void | same citizen; the amendment is Tony's |
| **`parseRule`'s `if result`** | *"the body yielded a value"* answered by *"the body returned a pointer"* | ⚠ **RETIRED BY RULING (c)/B, 2026-09-09** — the test is deleted, not repaired; parseRule now derives label-or-0 from what it minted and never reads the return |
**Evidence:** the fifth face is measured — all four closes a kant body can spell (`false`,
`labelNO`, `null`, no-return) returned a NON-NULL node and took parseRule's success path, so no
sentinel could ever express refusal through that channel. `incant/trigDO` carries the table.
**Why it is one row and not five:** the cure is the same every time and it is **never a cleverer
test** — it is to ask the question you actually mean, of a channel that can answer it. `truthOf`
for a value, `groupList` length for a list, a second channel for a signal.
**Done when:** the two OPEN faces have a ruling (they are `branchTagTruth`'s), and the PARKED
spelling is swept — `if !x;` on a data-less field is not a filter and two live walks rely on it.
**Owner:** Tony holds the ruling; the sweep is Clod-sized. **Size:** one grep, then a ruling.

### F-54 — `jitDotBareAccessor`: on the JIT road `opDot` never consults `lastREF`
**What:** `opDot`'s jitting gate fires **before** the bare-accessor fixup, so the emitted code
never takes the `lastREF` path at all. `jitEmitDot` bakes `argument` as a **constant address at
emit time** and carries **no `jitDegrade`**, so a null left operand — which *is* the bare-accessor
case — is baked as a null rather than resolved or refused.
**Where:** `Instruct.rtn:327` (the gate) vs `:331-335` (the fixup); `jitEmitDot` in
`jitEmitters.rtn`.
**Evidence:** C-158a, read not measured. Recorded 2026-09-04, **not run in that dispatch.**
**Done when:** one pre-registered row — a jitted body, a bare `taG` after a walk, both engines —
**predicted to DISAGREE.** If they agree, this row is wrong and says so.
**Owner:** unassigned. **Size:** one fixture, then a ruling.

### F-21 — `walkRules` prints a null through `appendString` on the five new `FloaT`/`PoweR` terms
**Where:** `IncantForms/WorkingOn/parser`, `walkRules`' `print ~$taG "=" argument;` line. The message
comes from the SUPPORT repo, `Frame/Buffer.C:202` (`Buffer: ERROR no text passed into
appendString`), so it is out of this repo (bear-trap #11) and will not appear in any grep here.
**What:** four copies on every `TokenXP`/`Braced` walk, one immediately after each of
`CENSUS leaf-install : point | decimals | e | sign`. The five terms of `FloaT` and `PoweR` are the
only leaves that do it — `numberSet`, `tik`, `quoteBody`, `leftBrace`, `pound`, `stuff`,
`rightBrace`, `leftParen`, `rightParen` and `ANYtoken` all leaf-install silently.
**Evidence it is NEW, with the control:** zero occurrences on the pre-pick-one binary
(`git checkout 1f39bac -- GroupMain.{twk,mm}`, rebuilt, same driver file — `grep -c` returns 0 for
both the `Braced` and `TokenXP` walks). It appears because pick-one made `FloaT` and `PoweR`
WALKABLE: they used to carry rule-level data, so `generateParse` leaf-installed them and never
descended, and their terms were never reached at all.
⚠ **Cosmetic as measured, and that is a claim about today only.** The walk completes, the sentinel
fires, and `FloaTCodE`/`PoweRCodE` come out correct. It is stderr noise, not a failed generation.
**Done when:** a leaf whose data is an inline character or character-set prints its data or prints
nothing, rather than handing a null to `appendString`.
**Owner:** unassigned. **Size:** one print site. **Good minion candidate.**

### F-14 — the walk has four SILENT exits; there is no skipped-rules list
**Where:** `parser` — three `continue` gates in `walkRules`, plus `generateParse`'s `datA != 0`
early return.
**What:** the `Start` run shows **147 ENTERs, 54 generated, 21 refused-by-name — and 72 unaccounted.**
Nothing failed to compile (zero `ERROR processCode`), and the refusals ARE named, but the 72 that
entered and produced nothing say nothing about why.
**Why it matters:** this is the constraint already ratified for Ruling 3 — *a walk that prunes must
say what it skipped* — and it is what stands between a subtraction and an actual coverage census.
**Done when:** each of the four exits emits one `cerr` naming the rule and the reason.
**Size:** four lines. **Good minion candidate**, and it yields a trustworthy empty-condition list as
a side effect (the current one cannot be extracted — interleaved `printToBuffer` output defeats
line-tracking).

### F-12 — the jit ladder is RED at rung JV, and has been
**Where:** `jitLadder/ladder.sh`, rung **JV**.
**What:** `FAIL JV VACUITY GUARD: a value was not captured at all (jitted='0' oracle='')`. The
oracle capture comes back **empty**, so the guard fires — correctly. The guard is doing its job;
what it is reporting has not been diagnosed.
**Evidence:** measured 2026-08-17 against **`HEAD`'s own copy** of the ladder (`git show
HEAD:jitLadder/ladder.sh`), so it is **not** introduced by the step-2 rungs — those add ok rows
and no failures (181 → 191 ok on wiring, failure set identical).
**VINTAGE, bounded 2026-08-17 by one look rather than a dig** — and it is older than it looked:
  - the vacuity guard itself was introduced **`1698377`, 2026-08-04** (*"Rung JC wired, the ladder's
    four evaporated checks restored, JV closes a candidate"*)
  - checked out and run at **`3483167`, 2026-08-11** — the previous commit to touch this file before
    today — **JV was ALREADY RED with the byte-identical message.**
  ⚠ So the red has been standing **at least since 2026-08-11**, across every seal since, unnoticed
  because the ladder was not on the seal roster. That is the argument for putting it there, which
  happened the same day.
⚠ **Note what JV is for**, because it makes the red more interesting rather than less: JV's rows A
and B expect `0`, which a result slot that merely defaults to zero also yields, and row C wants **4**
so the rung cannot pass vacuously. The vacuity guard exists so the rung cannot compare nothing to
nothing. **It is currently the thing firing.**
**Done when:** the empty oracle capture is explained — either the fixture stopped printing the line
the regex reads, or the interpreted leg genuinely produced nothing — and JV is green or pinned with
a sentence.
**Owner:** unassigned. **Size:** one fixture read plus one run. **Good minion candidate.**

### F-10 — in `Parse`, a bare retok SILENTLY DELETES committed debug support (found closing F-5)
**Where:** `InProcess/Parse` — `plgDirectives`, and the committed `PLGrule.C`, `Alternative.C`,
`Element.C`.
**What:** `plgDirectives` is **not** purely ephemeral instrumentation the way `groupDirectives` is.
Some of its entries generate **flag-gated** debug support — `if ( state->debugRulePLG || debug )` —
and **that generated code is what is committed**. A bare `tok PLGrule.twk` therefore deletes it.
**Evidence, measured 2026-08-17:**
  - `plgDirectives`' `#PLGrule match return before active` entry emits
    `cout "PLGrule: " name " GUARD-REJECTED at offset " ...`, and that is `PLGrule.C:143-145`.
  - `grep -c GUARD-REJECTED` → **PLGrule.twk: 0 · PLGrule.C: 1.** Same shape in `Alternative`
    (`elem[` → twk 0 / .C 2, at `:98` and `:113`) and `Element.C:26,40,438`.
  - All three files are **clean against HEAD**, so the instrumented form IS the committed baseline.
⚠ **THE TRAP IS THAT THE CORRECT INVOCATION IS PER-FILE AND THE FILE DOES NOT SAY WHICH.** Closing
F-5 needed the *opposite* answer for `PLG.C`: its injections were ~13 **unconditional** `::printf`
floods, so bare was right and regenerating stripped them. For `PLGrule.C` bare would be a silent
loss. **One repo, one directives file, opposite correct commands, no marker at either target.**
**Why this is not just Groups bear-trap #23 again:** #23's cross-annotation discriminates *normal
build* from *hunting*. Here both files are normal builds and the discriminator is **which file**.
**Done when:** either (a) Parse's `CLAUDE.md` states which `.twk` are tok'd WITH `plgDirectives` and
which bare — the `#PLGrule` / `#Alternative` / `#Element` sections vs the rest — or (b) the gated
trace is promoted into the `.twk` sources so every retok is lossless and `plgDirectives` goes back
to being purely ephemeral. **(b) is the structural fix**; (a) is a discipline, and disciplines get
audited.
**Owner:** unassigned. **Size:** (a) doc paragraph. (b) move ~11 gated blocks into 3 `.twk`, then
verify by a bare retok producing a byte-identical `.C`. **Good minion candidate** — (b) has a
built-in verification: if the retok diff is empty, the move was complete.

---

## CLOSED — kept one cycle for the trail

### F-72 — ✅ CLOSED 2026-09-17 — `a.*b` diagnosed and refused, in interpretXP not opDot
**⚠ THIS ROW'S OWN HEADLINE WAS WRONG AND THE CORRECTION IS THE FINDING.** It read *"`a.*b`
never forms a dot at all"*. **It does — opDot fires.** `.` is an `Operators` entry, so at
expression level it is an ordinary binary op and `interpretXP` builds its `xl2`. What opDot
never sees is **the star**.

**THE PARSE, measured 2026-09-17 with `measureTokenArm`, against `a.b` in the same run:**

| spelling | arms |
|---|---|
| `a.b` | ONE `dot-COMPOSED`, carrying its `InvokeArg` |
| `a.*b` | `primary` (bare `a`, **no InvokeArg**) **and** `unary-only` (`*b`) — **no dot arm at all** |

So the `.` is on neither term, and the two operands reach opDot separately.

**WHY opDot CANNOT REFUSE IT — ONE CHANNEL, TWO MEANINGS, this project's named family.**
`*b` on a field holding no group yields **NULL** by Tony's star ruling of 2026-09-05. opDot's
head reads `if !argument` and takes it to mean *"no right operand was WRITTEN"* — a **parse**
fact — and fires the `lastREF` fixup, `argument = target; target = lastREF.group`. It also
means *"a right operand WAS written and evaluated to null"* — a **value** fact. One test, two
eras. The fixup rewrites **both** operands, which is exactly why `DOTOPERANDS` read
`left=right=a` and why the 09-16 reading concluded no dot had formed. **By the time opDot can
ask the question it has destroyed the evidence** — so the ruling's siting was unbuildable, not
merely awkward.

**THE LANDING.** `refuseDotUnaryRight` (`ruleActions.rtn`), called from `interpretXP` where the
right operand is still the uxp `handleUnary` minted and still carries its operator. It asks the
question the way `isDotUxp` does — **`opFields` membership plus a tag compare, never a bare tag
compare** — so nothing that merely mints a node tagged `.` can answer yes. A dot-uxp is
explicitly not this case: that is the chain, and the fold above has already taken it.

**⚠ THE SEAT IS INSIDE `if target` AND THAT IS LOAD-BEARING.** The walk is BACKWARD, so the arg
block is reached once with `op` set and again with `target` set — a seat above the target guard
fires **twice on one expression**. That was the first cut and it was measured.

**⚠ IT IS A DIAGNOSTIC AND CHANGES NO VALUE, DELIBERATELY, AND THIS IS THE ONE THING LEFT FOR
TONY.** `refuse()` proper raises `ruler.refused`, which `aCTionDefinE`'s `refusalBoundary` reads
to **remove the definition from the registry** — so escalating means one `a.*b` anywhere in a
define block silently deletes the whole field, which trades one quiet wrong answer for another.
**Whether `a.*b` should kill its enclosing define is unruled.** The escalation is one line.

**COVERAGE — three rows in `pop.sh`, and the count is one of them:** the refusal by message
(H4, presence-with-value), the count pinned at exactly 1, and the value pinned as an unchanged
echo. **H7 negative controls, both run, both rebuilt:**

| control | result |
|---|---|
| the call removed | refusal row RED, count row RED, **value row still green** — so the value row measures something independent |
| the seat moved back above the target guard | **message row GREEN**, only the COUNT row red — so the count row is not redundant with presence |

**CERTIFICATE:** fleet **352 → 355**, red **51 unmoved row for row**; canary **330 → 331** (one
new extern); decodePop 14 · ddPop 5/1 · countPop 0-of-45 · formsPop 14 PASSED · frontier station
5 · alphaLint 10, the pre-existing pair, new function in alpha order. Argument in
`incant/designDocs` at `TokFiles.ruleActions.interpretXP.dotUnaryRight`; `incant/pop/dotChainT`'s
DC-9 header carries the corrected reading.

### F-5 — ✅ CLOSED 2026-08-17 — all three hunks disposed, both repos clean
**Verdicts ratified by Tony**: the May-31 dirt was old work needing closure, not fresh intent.
| hunk | verdict | outcome |
|---|---|---|
| `Parse/PLG.twk` — `.act` bodies → `state.attachActions(content)` | **commit** | `1e4c738`, pushed |
| `Parse/PLG.C` | **regenerate bare, don't commit as found** | it carried ~13 unconditional `::printf` traces, all directive-injected |
| `Tokf/Name.h` | **delete** | 0 bytes, `file` reports *empty*, zero references anywhere |
**The `PLG.C` half is the part worth keeping.** The working copy was an **instrumented artifact
left behind a measurement** — every trace line mapped to an `active` entry in `plgDirectives`
(`BlockplgAct`, `ElementTypeplgAct`, `ForwardDeclplgNow`, `IncludeplgNow`, `RuleplgNow`,
`RuleOptionplgAct`, `AlternativeplgAct`, `ElementplgAct`, plus the `#PLG process` block dumping the
rules table after every parse). Committing it would have put an unconditional debug flood into the
normal build.
**Three predictions registered before the regen ran, all held exactly:** regen vs the instrumented
copy = pure deletion of the 13, **no `+` side at all**; regen vs HEAD = exactly the `attachActions`
hunk (branch swap · `char *tail` pruned · two trailing tok-warning lines); `PLG.h` byte-identical
(bear-trap #5 watch — no `#include`s lost). `tok` is dated **Nov 10 2024**, the same binary that
produced the working copy, so no tok drift was in the test.
**The change resolves:** `attachActions` declared `PLGparse.h:63`, defined `PLGparse.C:188`, and
tok's own warning block is the witness — `parseActDeclarations(char*)` dropped off *"referenced but
not declared"*. Not built, not run; nothing downstream waits on PLG.
⚠ **It also turned up F-10 above**, which is the general form of the same hazard.

### F-1 — ✅ CLOSED 2026-08-16 — and the fix was NOT where the row said
**The row blamed `auditRStuff`'s guard. The guard was innocent.** `aCTionParens` only cleared its
node when an ExpressioN was present, so an empty `()` returned the Parens node untouched — which
after the labelled-literals change carries `leftParen`/`rightParen` as attributes where it
previously carried nothing. What reached `audit()` was therefore the `rightParen` literal
(`data=13`, isSTRING) instead of the `InvokeArg` node the guard tests for.
**Fix:** `ruleActions.rtn`, `aCTionParens` clears unconditionally, mirroring `aCTionBraced` which
always did. Two lines. `auditRStuff` unchanged.
**Verified:** `AUDITPROBE arg= InvokeArg argdata= 0` — the shape the guard expects — and the
all-registries line returns. Fleet 38 → 39 green.
**And it answered the question that opened it:** the rStuff populations were unmeasured, not
moved — and once measurable, **missing terms went 12 → 0**. Tony's `aCTionDefinE` change closed
that population by construction. Re-pinned with the twelve named in `pop.sh`.
⚠ **Blast radius accepted knowingly:** every `()` in the language goes through `aCTionParens`, so
this touches every no-argument command call. Fleet unmoved apart from the intended row.
⚠ **The class survives the instance and is worth keeping:** a **tag comparison used as a sentinel**
is fragile against grammar edits. This one happened to be repairable upstream, so the guard stays.
The next one may not be.

- **`jitMethod` name collision** — the op-node slot would have collided with `rStuff.jitMethod`
  (compiled body of a field's method). **Closed by Clay's ruling: the slot is `jitEmitter`.**
- **Unary ops unreachable from an `operateMethod`-adjacent slot** — every unary op installs via
  `ruleMethod=` into `method`/`isMethod`. **Closed by Clay's ruling: the slot sits beside the
  BINDING, both families carry it.**
- **`Aside/` and `BackupIncant/` generating permanent untracked noise** — CLAUDE.md claimed they
  were gitignored and they were not. **Closed `b1482ff`, `2364b05`; the claim is now true.**

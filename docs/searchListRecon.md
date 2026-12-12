# The search list, a read-only count (SEQ 874, assigned by Clod; GO 3 of 2026-12-12 11:28)

Read-only. Nothing built, no branch, no fleet row moved. It serves the ruling THE LOCAL SEARCH LIST (Tony,
2026-12-12 10:59 and 11:03; `IncantForms/WorkingOn/parked`): step 1, an included file gets a search list of its own,
a copy of its includer's, and no spelling reaches the includer's list; a pushed text shares its pusher's list.
Roads: **tok** for the C++ read in sections 1, 2 and 4; **kant** for the count in section 3, which is a run on
today's bare binary, not a grep.

## ONE PLAIN LINE

**Step 1 would break one incantation: the fleet fixture `incant/pop/stylesT`**, which reads a colour after
`include(styles);` through that file's own `search cOLOr fONTs;` and names neither itself. Seventeen more would print
a shorter `Search list:` line and change in nothing else. 574 of the 592 measured do not move at all.

## 1. Where the list lives today

- **One field.** `GroupRules.searchList`, the registry named `SearchList`, made in the bootstrap
  (`GroupMain.twk:14`) and seeded with `Grokking`. Its members are the registries, in search order.
- **Three writers, all C++:**
  - `aCTionSearch` (`ruleActions.rtn:1050`), the `search` line. A registry named there is **added** if it is not
    already on the list, and keeps its place if it is. `reset` empties the list, `list` prints it, `stack` marks
    the registries after it. So a search line only ever adds; the order changes only by `reset`.
  - `searchRestore` (`Commands.rtn:301`): empties the list and puts a saved copy back, in order.
  - the bootstrap.
  No operator writes it. `:+` is `opReplaceMember`, a general operator, and nothing in the tree aims it at the list.
- **Kant cannot read the list** (the comment on `searchSave` says so): `searchSave` hands back a copy and `search
  list` prints it. That is all a file can see of it.
- **Readers:** `locate` and its two neighbours (`GroupControl.twk:77`, `:84`, `:102`), `dumpSearchList` (`:42`),
  genParse's lookup (`genParse.rtn:55`) and `searchSave`.
- **Who already saves and restores:** `show` and the load of a form (`incant/setup` 535-601) around the form file it
  includes; a window around every call into kant (`guiHost.mm:178-181`), with the list saved when the window
  opened (`:660`). Both since seal 538.

## 2. The ways into and out of a file

Everything goes through one `pushInput` and one `popInput` (`GroupRules.twk:320`, `:255`).

| way in | door |
|---|---|
| `include(x)` | `loadInputFromFile` → `getFile` + `pushInput` (`Commands.rtn:461`) |
| `show`, `load`, the stash | kant actions in `incant/setup` that call `include(*entry)`: the same door |
| the command line | `groups.twk`: `loadInputFromFile(source)` then `parseOnFloor`. The same door, with nothing under it |
| setup | `GroupMain.twk:451`: `pushInput(getFile(setupFILE))`, parse, `popInput()` |
| a pushed text | `pushInputField` (`Commands.rtn:636`), and a rule driven on a field (`GroupActions.rtn:257`) |

| way out | what pops |
|---|---|
| its foot | the parse loop, when the mark is at the end and input is diverted (`GroupItem.twk:1386`) |
| `bail()` | `stopParsingInput`: one `popInput()`, the file is left, the includer goes on |
| `stop()` | one `popInput()`, then `exit(0)`. The process ends; whatever is still stacked is never popped, and nothing reads it |
| a pushed text ending | `popInputField` (`Commands.rtn:519`), or the drive's own loop back to its base (`GroupActions.rtn:300`) |
| abandoned | **not traced.** For the command-line file the run ends (exit 3). For an included file I did not follow which pop runs; fixtures that would show it exist (`defineNotEndedIncl`, `refusalsBadFile`). To confirm before a build |

- **Does every way pass one push and one pop?** Every way in passes the one `pushInput`. Every way out that goes on
  running passes the one `popInput`. `stop()` does not unwind, and does not need to. The abandoned included file is
  the one not confirmed.
- **Is there a record a list could hang on?** Yes: the file's own field. `pushInput` pushes the **suspended** file's
  field on `inputSTAK` and hangs `atLINE` (and `atMARK`) on it as attributes; `popInput` reads them back. The running
  file is `ruler.sourceFILE`. A list could hang on that field the same way and be swapped in the same two functions.
- **How is a pushed text told from a file?** A file's field has a **buffer** (`source.buffer`); a pushed text has
  none and keeps its place in `atMARK`. `pushInput` already branches on exactly that.
- **One thing to settle:** setup is popped before the command-line file is pushed, and the command-line file has no
  includer. Read literally, step 1 would give it an empty list. It has to start from the list setup left, as today.

## 3. The count

**The population.** Every tracked file with no extension under `incant`, `IncantForms`, `Topics`, `genLadder` and
`jitLadder`, less `incant/attic` and `incant/generate`: **725 files** today (the define census counted 684 on
2026-12-09 and left out the forms that do not draw; this count keeps them). Each is read to its first `bail();` or
`stop();`.

| | files |
|---|---|
| have a top-level `search` line | **623** |
| have a top-level `include` | **603** |
| distinct include targets, over the whole population and setup | **34** |
| **include targets that carry a search line of their own** | **2** |

**The two:** `IncantForms/Controls/styles` (`search cOLOr fONTs;`, 66 includers) and `IncantForms/Windows/descriptions`
(`search dESCRIPTIONs list;`, included by firstLight, which 20 files include, and by 3 directly). The other 32
targets, `utilities`, `unitTests`, `generate`, `kantGrammar` and `kantJitter` among them, set no list: their includers
name `Utilities` and `UnitTests` on their own search lines. The form files that `show` and `load` include do carry
search lines (9 of the 23 in `IncantForms/Windows`), and `show` already puts the list back after them.

**Which includers count on it: measured by a run.** `docs/searchListRuns/simulate.py`. For each of the 603
includers: run it as it is, twice; run a copy that prints the list before each top-level include; then run a copy
that puts exactly that list back after each include (`search reset ...` on the include's own line), which is what
step 1 does to the includer. Compare stdout, stderr and exit status with the original.

| outcome | files |
|---|---|
| nothing moves | **574** |
| only a printed `Search list:` line is shorter (dESCRIPTIONs gone) | **17** |
| **behaviour changes** | **1** |
| could not be measured | 11 |

- **The one: `incant/pop/stylesT`.** Its row "ST loaded" draws straight after `include(styles);` and reads the colour
  `wall`; its own comment says "the styles file searches cOLOr and fONTs itself". With the list put back it reads
  `getColor: ERROR could not find wall`, `displayFill: REFUSING stPre2Canvas`, and the pixel is r0 g0 b0 a0 where the
  row pins r247 g232 b170 a255. The cure is the one the ruling names: the search line moves up into the includer.
  Since the row exists to pin that the styles file searches for itself, it would be re-aimed, not just edited.
- **The seventeen** (they include firstLight, print their list, and would re-pin that one line if their row captures
  it): `firstLightRead` (WorkingOn) and in `incant/pop`: clickT, descT, drawWalkT, fillPageT, firstPdfT, formNestT,
  frameStoreT, lookCopyT, looksByNameT, resizeLightT, swapT, textT, typesetT, windowDrawT, windowGcT,
  windowResizeT.
- **The eleven not measured** (the list could not be printed before their includes: they crash, are abandoned, or
  are not run by themselves): `incant/setup`, `incant/utilities`, `IncantForms/Windows/IBkant`,
  `IncantForms/Windows/firstLight`, `IncantForms/WorkingOn/ergoSpecimen`, `IncantForms/WorkingOn/stash`, and five
  crash fixits (closeFileLastCrash, newRoadTextAssignCrash, plusSlashNothingCrash, refusedLoopSpins,
  starlessHeldWriteCrash).

**What the run does and does not cover.**
- It covers a body built late. An action defined in an included file binds its names when it is first built, under
  the list of that moment (SEQ 688). The copy puts the list back straight after the include, so every later first
  call builds under the includer's list, as it would under step 1.
- It isolates each **top-level include of the file that was run**. An include inside an included file is not isolated
  from its own includer. There is one such pair that matters, firstLight including descriptions; it was run
  separately (a copy of firstLight with the list put back after its include, under firstPdfT, windowDrawT and
  clickT): no output moved. `utilities` includes `parser`, `forms`, `kantGrammar` and `kantJitter`, and none of those
  has a search line.
- It does not cover what only a real window shows (a description looked up on a click), and it runs with
  `INCANT_NOVIEW=1`.
- `reset` drops no `stack` mark (the mark lives on the registry), so the put-back is faithful there.
- **The probe lied twice before it was believed.** The first pass reported 120 files moved and the second 78. Both
  were the put-back line itself: on its own line it shifted every `[line N]`, and on the include's line it shifted
  them by one the other way. With line numbers taken out of the comparison the count is 1 and 17. stylesT is the
  end that shows the probe can see a real break; no break was planted to test it further.

## 4. What else reads the list later

| reader | when | today |
|---|---|---|
| a window's calls into kant (a click, a key, a redraw) | after the file that showed it has gone on or ended | **already local**: the list saved at open is put on for each call and taken off after (seal 538) |
| `show` and form load | while including the form file | **already bracketed** by `searchSave` / `searchRestore` |
| an action body's names | once, when the body is first built, which is its first call | under whatever list stands then. Under step 1 that is the caller's list, as the ruling says. This is the reader stylesT trips over, and the simulation covers it |
| a listener's action | when it fires | the same body rule: bound at first build |
| a compiled action | never: its names were bound when it was built. A `search` inside one is handed back to the interpreter (`jitHandOver`) |
| a text run by a form (`runDefinition`, the lesson's runner) | when run | the window's list, by the first row; a `search` typed there changes the list for that call only, because the window's put-back takes it off again. The ruling's (3) wants it to last: that is a change to the window's bracket, not to files |

The last row is the one place this count found the ruling and today's code pulling opposite ways.

## What was not done

No build, so step 1 itself was not run: the count is a simulation of its effect on includers. The abandoned way out
of an included file was not traced. Files outside the population (untracked scratch, text built at run time) were not
searched. The 11 files above were not measured.

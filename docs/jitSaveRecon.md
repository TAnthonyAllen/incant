# Saving what the jitter makes (a read-only recon)

SEQ 846 (assigned by Clod), 2026-12-05, kant topic. Clay's GO 1 of 2026-12-05 09:15 on Tony's order of 09:11. Nothing
was built and nothing in the tree changed but this file. The kant jitter only (the door, krResolve, kwCompile,
compileIR). Every line says whether it was **measured** today (throwaway files outside the tree, trunk at seal 583,
bare build) or **read**.

**One plain line:** yes, incant can save the text and start a jitted action from it. Measured: all 32 bodies restored
from saved text, with the jitter not even loaded, drew the same picture and ran the same 3,054 statements compiled;
the launch cost fell from 786 ms to 233. But a saved text that no longer fits its body answers wrong without a word,
or crashes, so the key that says "this text is still good" is the real work, and kant cannot make that key today.

**Tony's question, answered:** it does not have to go through the whole process. Two of the door's four steps can be
skipped from a saved text (the kind pass and the writing of the text, about 550 ms of the 786). Building the body's
chain cannot be skipped, and LLVM still has to compile the text (about 200 ms) unless the machine code is saved too.

## 1. What is made today, and where it lives

- **The text (measured).** For each marked body kwCompile writes one IR text into the buffer `kjBuf`, puts it on the
  request `kjReq` (name, text), and hands that to compileIR. The buffer is reused, so after the door only the last
  body's text is still anywhere. The 32 texts of show(firstLight) done twice are **1,096,235 bytes** in all; the
  largest are show 180 K, frameMembers 134 K, setFrame 127 K, showForm 123 K; the smallest (tsBoxWarn) under 1 K.
- **What compileIR keeps (read).** A table in C++, `gIRDoor`: name to (function address, shape). Under three names a
  body: `kw_<tag>` (the body), `kw_<tag>_ran` (how many statements it has run) and, when it has native statements,
  `kw_<tag>_tops`. The compiled code and the two counters live in the LLVM engine for the life of the run. The text is
  not kept.
- **What a call needs (read).** The action carries an attribute `KanT` whose value is the name. When the action fires
  and `gIRDoor` is not empty, the C++ at the action's door looks the name up and calls the function in place of the
  chain walk. callIR needs only the name.
- **The same bytes from one run to the next: yes (measured).** Two door-on runs, all 32 texts, byte for byte the same.
  Also the same when the 32 were compiled by hand after two shows, in a different order from the door's: 32 of 32.
  So a text does not depend on when in the run it is made or on what ran before it.
- One thing read, not measured: the name is `kw_` plus the action's tag, so two actions with the same tag in different
  registries would share a name, and the second would be handed the first's function.

## 2. What the text leans on

- **The body's chain as built.** The text reaches every statement and every operand by position (`irAt`, 1,017 calls
  in the 32 texts). Nothing in it names a field.
- **The operators as they were when it was written.** A native statement has the operator's meaning written in
  (an `add`, a compare). A statement left on `testOP` asks the chain at run time and follows a change.
- **incant/kantJitter itself.** A changed jitter writes a different text for the same body.
- **Not the other bodies (read).** The kind pass does not look into a callee: a local handed to any call is simply
  taken as no longer sure (the jitter's own notes, "no call is taken as a reader"). So a body's text depends on that
  body's source alone.
- **The helpers by name (measured, the list is whole):** testOP, irAt, irGoOn, irSeqEnd, irCountOf, irNumberOf,
  irSetCount, irSetNumber, irKindOf. And the kind numbers irKindOf hands back (5 a count, 9 a number), which the text
  compares against as plain numbers.
- **The binary**, for those helpers and those numbers.
- **Nothing decided in that run is written in (measured).** No address: no `0x`, no `inttoptr`, no large constant in
  any of the 32. The rule holds. The only state in a text is its own two counters, which start at 0.

## 3. What a compiled body needs beside its text when it runs

Measured by a restore with **no jitter loaded and kantJit 0**: utilities included, the 32 texts read from files and
handed to compileIR, a `KanT` mark put on each action from kant, then show(firstLight) twice.

| | door on | restored from text |
|---|---|---|
| compiled | 32 | 32 |
| the PDF (dates and ID blanked, as formsPop does) | ce135c30 | **the same** |
| statements run compiled, body by body | 3,054 | **the same, all 32** |

So, of the door's steps:

| step | a restore |
|---|---|
| building the body's chain at its first call | **cannot skip.** Every testOP statement and every operand is reached in it by position |
| loading incant/kantJitter (20 ms) | can skip |
| krResolve, the kind pass | **can skip.** Its marks (SurE, KinD, KnaT, WideN) are read by the jitter and by montyStep4's table only; no C++ reads them (grep, 0) and the compiled body ran right without them |
| kwCompile writing the text | can skip |
| compileIR | cannot skip from text; could from saved machine code (4) |
| the `KanT` mark on the action | must be put; four lines of kant |

## 4. The payoff, measured

Whole process, ms, best of 7, today's binary and today's 32 bodies (SEQ 835 measured 26):

| run | ms | over its base |
|---|---|---|
| utilities alone | 114 | |
| + the 32 files read (kant's getFile) | 118 | 4 |
| + one small text compiled | 119 | 5 (starting the engine costs almost nothing) |
| + all 32 compiled from saved text | 313 | **199** |
| one show, door off | 384 | |
| one show, door on | 1,170 | **786** (673 at SEQ 835, with 26 bodies) |
| one show, restored from text | 617 | **233** |

**The launch cost with the text saved is about 233 ms, against 786.** Nearly all of it is LLVM reading and compiling
1.1 MB of text; reading the files is 4 ms.

**Saving the machine code (read, not built).** Two ways through the C++ door:
- *LLVM's object cache.* A small class the engine asks before it compiles ("have you this module?") and tells after.
  About 40 lines of C++ where the engine is made. The text is still read and parsed into a module first, so part of
  the 199 stays; how much was not measured.
- *An object file a body, loaded directly* (`addObjectFile`). About 45 lines: one command to load, and a hook to catch
  the object when it is first made. No text is read at all. What is left is reading and linking 32 objects; not
  measured, expected small.
Either way the engine and the build are Tony's. Neither removes the chain build or the mark.

## 5. Stale: what makes a saved text wrong, and what happens today

**Measured, on a small marked body** (`a = 2; b = a + 3; cerr "jwA says" b;`), its text saved, then restored onto a
body whose source had changed, with nothing checking:

| the body now | what the restored text did |
|---|---|
| the same | says 5: right |
| `b = a + 30;` | says 32: right (an operand is read by position at run time) |
| `b = a * 3;` | **says 5: wrong, no word** (the old `+` is written into the text) |
| a statement added before | **says nothing at all, no word**, exit 0 |
| one statement only | **crash**, exit 139 |

So a saved text must never be used unless something has said it still fits. What makes one wrong: the body's own
source; incant/kantJitter; the operator lines of incant/setup; incant/kantGrammar (the chain's shape); the binary. Not
another body's source (2), and not the order bodies are built in (measured, 1).

**The cheapest key that catches every one, in two parts:**
- *for everything shared:* one key for the whole folder of saved texts, made of a stamp (size and time changed) of the
  binary, incant/setup, both grammars and the jitter. If it differs, every saved text is ignored and written again.
  **Kant cannot make this part today** (7): it has no read of a file's size or time.
- *for the body:* its source text saved beside its IR text and compared, text against text, before the restore. Kant
  can do this today; it needs no hash.
A coarser key (stamps of every loaded file, no saved source) also catches everything and costs a full recompile
whenever any file is touched.

**The errant cases:**

| case | today (measured unless marked) | what should happen |
|---|---|---|
| a stale text | used; wrong or a crash, table above | the key differs, so it is never read; the door compiles afresh and writes it again. Quiet: it is a miss, not a fault |
| a text for a body that no longer builds | read: the build refuses by name first; the text is never reached | as today |
| a text cut short | compileIR refuses with LLVM's own line and file position; the patient it names is the request field (`rq`), not the body | refuse loud naming the body and the file; then, for a ruling: compile afresh through the door, or leave the body on the chain walk |
| a saved text with kantJit off | the restore above ran with kantJit 0: the mark alone sends the body to its function | for a ruling. Clod's lean: off means off, saved texts are not read |
| a key that matches and a text that is still wrong | not catchable by a key | a belt, if wanted: the file's first line holds the chain's statement count and kant checks it before marking. It would have caught rows 4 and 5 above, not row 3 |

## 6. Where and how

- **Writing (measured).** A buffer field, `printTO(buf)`, print the text, `printTO(0)`, `buf modedOP "<path>"`,
  `closeFile(buf)`. The file was written whole (4,674 bytes for the small body).
- **Reading (measured).** A field with `File='<path>'`, `getFile(field)`; the field becomes a buffer and
  `string $field$` is the text. 32 files, 1.1 MB, 4 ms.
- **Where.** Not in the repo and not beside the incantation (IncantForms is in the repo). One folder for all, outside
  it; the Mac's place for this is `~/Library/Caches/incant/`. A file a body, named for the body, in a folder named for
  the key: then a stale text is simply not found, and no saved file has to be opened to learn it is stale.
- **How it fits the door.** Bodies are compiled one at a time, at their first call, so a body is saved and restored
  one at a time the same way. The door is C++ and calls krResolve then kwCompile; a restore can sit at the front of
  krResolve in kant (text there: compile it, mark, and tell kwCompile it is done), so the door itself need not change.

## 7. What kant lacked while I looked

- **Asking whether a file is there.** `getFile` on a missing file ends the whole run (exit 2, measured). A restore
  must be able to find no saved text and carry on.
- **A file's size or time changed**, or any hash, for the key. And the path of the running binary.
- **Making a folder**, other than through `system()`.
- **`closeFile` hands back an int** (bear-trap 33's family): as the last statement of an action it crashed the run
  (exit 139, measured); with any statement after it, it ran.
- **A name with an underscore at top level:** `jrLoad(kw_show);` was read as `jrLoad(kw` and abandoned the file. The
  jitter's own names (`kw_show`) are only ever strings, which is why this has not bitten.
- **The text of a body already compiled:** it is gone after the next compile (one shared buffer).
- **No time stamps in kant** (already noted at SEQ 835): every time above is a whole process, timed from outside.

## What Tony must rule before a first build

1. Whether to build it at all while the door ships off (below).
2. The key: the folder's stamp key plus each body's saved source (5), or the coarser stamps-of-everything key.
3. Where the folder lives (`~/Library/Caches/incant/` is the lean).
4. With kantJit off, are saved texts read (lean: no).
5. A text that will not compile: after the loud refusal, compile afresh or leave the body on the chain walk.
6. Whether the statement-count belt is wanted as well as the key.
7. Whether the three small reads kant lacks (a file is there, a file's stamp, the binary's path) are C++ commands or
   go through `system()`.
8. Text only, or machine code too, and then which of the two ways.

## The smallest first stroke

A restore at the front of krResolve and a save at the end of kwCompile, text only, a file a body in a keyed folder.
The row: a fixture run twice; the second run reports 32 restored, 0 written by the jitter, the PDF the same bytes as
the door-on twin and the same statement counts body by body. Errant rows: a text cut short refuses by the body's name;
a changed key restores none. H7: the key check out, and the changed-body row answers wrong.

- **C++ lines expected: about 20** (a file-is-there read, a file stamp, the binary's path, and closeFile's return put
  right). With `system()` instead: about 3 (closeFile), at the cost of a shell started at launch (7 ms each, SEQ 835).
- **Kant lines expected: about 70** (key 20, save 15, restore 27, the mark 4, the folder 4), plus the fixture.
- Machine code after that: about 40 to 45 more lines of C++.

## Would I build it now?

**No.** The door ships off, so today nobody pays the 786 ms; and with it on, nothing on firstLight is faster yet (a
repeat show reads the same on and off, SEQ 835). This would cut a cost that is only paid in tests. It earns its place
the day the door stays on, and by then the jitter may have changed what the texts are. Two things found here are
worth having sooner whatever is ruled, and are small: `closeFile`'s return, and a read that says whether a file is
there.

## How it was measured

Throwaway incantations and a patched copy of incant/kantJitter outside the tree (three `cerr` lines after the text
is made, loaded by path with kantJit set afterwards), deleted with the session. `IncantForms/PDF/output.pdf` was
written by the probes and put back.

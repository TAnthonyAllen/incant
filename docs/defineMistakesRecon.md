# A define that is wrong: the census of the eight mistakes, and a ninth

Read-only, 2026-12-09 afternoon (forms; the define rule is kant ground; SEQ 859, assigned by Clod; Clay's GO 1 of 15:55; Tony's ruling of 2026-12-01 15:59, "yes on leans": all eight refuse by name, this census first).
No cure, no branch, no retok. Measured on trunk at seal 591 (binary 2329040 bytes, built 2026-12-09 15:45), from scratch files that are not in the tree.

**One plain line:** of the nine, one is refused by name today and only where the lesson runs it; four can be refused with nothing in the tree leaning on today's reading; two cannot be refused in the define rule at all without breaking legitimate spellings; one is a wider question than define; and no define, good or bad, works inside an action body.

## The one rule

There is one define rule and both grammars use it. `incant/kantGrammar` names it (`DEf def-="define" followedBy define^`) and does not redefine it. It is in the bootstrap part of `incant/grammar`, built in C++ (`GroupMain.twk`); the lines in the file are mirrors:

```
define      DEFINing-^ definitions=DefinE+ endDef-=DEFINing ';'-;
DefinE      NewGroup Attributes? MemberS endDefine-=[;>];
NewGroup    TraiT@;                 Attributes=TraiT+;
TraiT       NamE Modifier* TraiTdata?;          TraiTdata   '='- DatA Modifier*;
DatA        DelimText | GrouP (a name or a quoted text) | NumbeR | CodeBody | SetBrackets | NotA=[^ \t\r\n;]+
```

Three facts in those lines carry most of what follows. An entry's attributes run on, over line ends, to the `;`. The `=` and its value are optional. The last kind of value, NotA, takes any run of characters up to a space or a `;`.
A fourth, measured: a quoted text may run over lines (`x = "line one` / `line two";` reads both lines).

## 1. What kant reads today

The nine were each run six ways. **push** is how the lesson runs her box (`pushInputField(text); StatemenT(); popInputField();` from an action; `runDefinition` in `incant/utilities` does this). **drive** is `StatemenT(text)`. **kant** is `FILe(text)` with kantGrammar loaded. **file** is the text written straight into a file's top level, with lines after it. **included** is the same in a file that another includes, which is how a form is read. **body** is the define written inside an action's `code={ }`.
After each, a good define (`second = "ok";`) was run the same way and the registry was listed.

**The body column is one line: a define inside an action body does not parse today, good or bad.** The good one reads `REFUSED CodE -- a define in it did not end` and `ERROR processCode: ... parse failed`; nothing is defined; the file goes on. That is the indented define, which this order leaves out. It is not repeated in the table.

push, drive and kant read alike but for the extra lines noted. file and included read alike.

| | the mistake | push / drive / kant (the text is the whole input) | file / included (lines follow it) |
|---|---|---|---|
| 1 | the closing quote deleted | nothing printed. `greeting` reads `"Hello,` and holds one part, `Paige` | `RunRulE: expected a method not greeting`, then ABANDONED: the rest of the file is not read, exit 0. The quote closed at the next quote in the file, lines later |
| 2 | a quote inside the text | nothing printed. `greeting` reads `Hello, ` and holds two parts: `dear`, and a quoted part ` Paige` | the same; the file goes on |
| 3 | the text emptied (`""`) | nothing printed. `greeting` reads `quoteBody` | the same |
| 4 | the `;` after the value left off | nothing printed; defined as if it were there. On kant one stray line: `REFUSED = -- a list of adjacent operands is not built on the new road yet` | ABANDONED at the line after the define |
| 5 | the `=` left off | nothing printed. `greeting` has no value and holds one quoted part, `Hello, Paige` | the same |
| 6 | the closing `;` line left off | nothing printed; defined. On kant the same stray line as 4 | ABANDONED at the line after |
| 7 | `define` misspelled | nothing printed; nothing defined. On kant two stray lines (the `=` one, and a star on nothing) | nothing printed; nothing defined; the file goes on |
| 8 | the name left off | **REFUSED by name**: "a define in it did not end -- one of its entries is not a definition (is its name left off?)". Nothing defined; the caller goes on | ABANDONED at the line after |
| 9 | members with no `;` between (`zA="first" height=40` / `zB="second" height=41` / `zC=... ;`, one a line, same indent, under `box`) | nothing printed. `box` holds ONE member, `zA`, which holds five parts: its height, `zB`, a height, `zC`, a height | the same |
| | the same nine lines, a `;` ending each member | `box` holds three members, each with its height | the same |

In every row that came back, the good define run afterwards worked.

**Against C3 of 2026-12-01** (`docs/ibFieldsLessonRecon.md`): rows 1 to 7 read as they did. Row 8 changed: it abandoned the calling program then; since editing stroke 3 (seal 576) it is refused by name on push and drive. takes-refusal, the engine split and assign-text moved none of the rows. New here: the file and kant columns, the body line, the parts each wrong field holds, and row 9.

**ABANDONED is loud but not by name.** It says a statement failed to match and shows the place; it does not say a define was open. In an included file it ends the whole run, includer and all, at exit 0.

### Where each slips through

| | the rule |
|---|---|
| 1 | no closing quote anywhere in the input, so the quoted text fails and DatA's last kind, NotA, takes `"Hello,` as the value. `Paige` is then the next attribute |
| 2 | the quoted text ends at the second quote. `dear` is an attribute; `" Paige"` is a quoted attribute, which TraiT allows |
| 3 | the quoted text matches with nothing in it. Kant has no empty string: a field with no data reads its own tag |
| 4, 6 | the entry's end takes the one `;` there is; the define's own closing `;` is then missing. At the end of a pushed or driven text nothing complains; in a file the next line is read as a define entry and fails |
| 5 | TraiTdata is optional, so the name stands alone and the quoted text is its first attribute |
| 7 | `defne` is not the define word, so the statement rule reads it as a bare name and says nothing; in a file the next line is an ordinary assignment |
| 8 | NewGroup needs a name; DefinE fails inside the define. The pop and the drive notice the define was left open and refuse (`Commands.rtn` popInputField, `GroupActions.rtn` the drive's foot) |
| 9 | Attributes runs on to the `;`, over line ends. A deeper line is a member; a line at the same indent is more attributes |

**Row 9, as asked: it is the rule as written, not a fault in it.** Attributes run on to the `;`. Whether it is also a mistake a refusal should name is Tony's to rule; what refusing would move is below.

## 2. What refusing each would move

**What was searched.** Every tracked file with no extension under `incant`, `IncantForms`, `Topics`, `genLadder` and `jitLadder`, less `incant/attic`, `incant/generate` (reference only) and the forms in `IncantForms/Windows` that do not draw today (old spellings; they do not parse): 684 files, 1017 defines, 8624 entry lines. A script reads each file to its first `bail();` or `stop();`, follows `define` to its closing `;`, and steps over action bodies, `(...#)` texts, block comments, `//` lines and quoted texts that run over lines. Then it matches each sign.
**Would it have found one?** It finds 124 lines for sign 5 and 82 quoted texts that run over lines, so it reads defines. For sign 9 it flagged 16 lines, and all 16 are its own misreadings (a `//` after a `;`, eight texts in `incant/decoder` that run over lines); read by eye, none is a run-on. Not searched: the untracked scratch (incant++), and text that is built at run time and then run.

| | the sign a refusal would test | lines in the tree that show it | so |
|---|---|---|---|
| 1 | a value that begins with a quote and was read by NotA (the quote never closed) | none can stand in a file that is read whole: an unclosed quote swallows to the next quote. None found | **free** |
| 3 | a quoted value with nothing in it | 0 (`=""` or `=''` on a define line) | **free** |
| 4, 6 | a pushed or driven text ends inside a define that is still waiting for its `;` | held define texts in the tree: `refusalsT` (two), tester's `teBox`; all three are closed properly | **free** |
| 8 | (refused today on push and drive) in a file: ABANDONED while a define is open | no running file can hold one | **free**; it is a better message, with 4 and 6 |
| 9 | an attribute that begins a new line at the same indent as its entry's first line | 0 by eye, of 16 flagged | **free as far as searched** |
| 2 | a name hard against a closing quote, no space | 0 | free; but the sign is a test of spacing, which the rule does not see today |
| 5 | a quoted text with no `=` before it | **124**: `incant/setup` 83 (operators are entries NAMED by a quoted text, `'+=' operateMethod=...`; lists such as forShow's), `incant/utilities` 6 (`"true"; "false";` and lists), fixtures 35 in 13 files (rules that spell a literal, `ScafA isRule "a"-`; lists of quoted members, `envTwice "styles" "utilities" "styles";`) | **not free: these are legitimate spellings.** `greeting "Hello, Paige";` is a correct one-member list. The define rule cannot tell her slip from a list |
| 7 | a bare name, alone as a statement, that names nothing | not counted: a search of text cannot tell which names resolve | **a wider question than define**: C2 already noted that a name defined nowhere is not refused at the top level |

**Fleet rows by name.** No row pins today's reading of 1, 2, 3, 4, 6 or 9: none of the 684 files writes any of them in a define. Rows that hold today's reading of 8: formsPop `refusalsT` A-1 to A-4 and its control; they keep reading as they do. Rows that a refusal of 5 would turn red: everything that loads `incant/setup`, which is the whole fleet, and by name `envT`, `envSetT`, `montyShowRefuseT`, `montyShowRefuseOldT`, `montyShow7cT`, `montyShow7cOldT`, `debugToggleT`, `cmdCallT`, `fireSeatT`, `driveDoorT`, `failNotT`, `modSeamT`, `compileInT`, `skipT`, `treeScratch`. Rows a refusal of 7 would move: not known; that count needs a witness in the engine, run over the fleet.
The run-on of row 9 was met once, in a fixture draft this afternoon (assignTextT), and never committed.

## 3. The size of each cure, and an order

| order | the cure | size | touches |
|---|---|---|---|
| 1 | **3, the text emptied.** Refused by name where the entry is defined: "greeting -- its text is empty; kant has no empty text" | small | C++: `aCTionDefinE` (`ruleActions.rtn`), a few lines. No grammar. The bootstrap is not touched |
| 2 | **1, the closing quote deleted.** A value that begins with a quote and holds no closing one is refused by name: "greeting -- its text has no closing quote" | small | C++: `aCTionDefinE`, on the value NotA handed it. No grammar |
| 3 | **4, 6 and 8 together: a define that did not end.** A pushed or driven text that ends inside a define waiting for its `;` is refused by name (today only the nameless entry is); in a file, ABANDONED says a define was open and names the entry it stopped at | small to medium | C++: the two places that refuse today (`Commands.rtn` popInputField, `GroupActions.rtn` the drive's foot) and the ABANDONED message. The define rule's `endDef` may need to tell "ended" from "ran out": the bootstrap (`GroupMain.twk`) is read, perhaps touched |
| 4 | **9, the run-on.** If ruled a mistake: an attribute that begins a line at its entry's own indent is refused by name, "zB -- it begins a line under zA, which has no ; yet" | medium | C++: where an attribute is taken, asking checkSkip whether a line was crossed and at what indent. checkSkip runs on every parse: the whole fleet is the test |
| 5 | **2, the quote inside the text.** A name hard against a closing quote is refused | medium | the same ground as 9 (spacing), so built with or after it |
| 6 | **5, the `=` left off.** Not in the define rule. In the lesson only: `runDefinition`, after the run, says so when the field it defined has no value and holds a quoted part | small | kant, `incant/utilities`. Needs a ruling: a refusal by the lesson, not by kant |
| 7 | **7, define misspelled.** In the lesson only: `runDefinition` refuses a box whose text does not begin with define. In kant at large it is the unknown-name question | small in the lesson; not sized at large | kant for the lesson; the wide one waits on a count |

Orders 1 and 2 are the smallest and are the two slips a first typist makes most: a quote dropped, a text cleared. Each is one stroke, a try and buy, since `aCTionDefinE` is the engine. Order 3 is the one that stops a file ending without a word.

## What Tony must rule first

1. Row 9: is a same-indent line with no `;` before it a mistake to refuse, or define as designed?
2. Row 5: the `=` left off cannot be refused by the define rule (124 legitimate lines); is a check in the lesson's own runner enough?
3. Row 7: is `define` misspelled cured in the lesson's runner only, or is the unknown bare name to be refused everywhere (a count comes first)?
4. Rows 4 and 6 in a pushed text: refuse, although the entry was in fact defined?
5. A define inside an action body does not work at all today: leave it behind the indented define, as this order does?

**RULED (Tony, 2026-12-09, 16:15 to 16:23; his words are in `IncantForms/WorkingOn/parked`, THE DEFINE MISTAKES):**
1. Define as designed ("zA ends up with five parts"). No refusal; `docs/kantPatterns.md` 17. His idea, docketed, not ruled: a warning when attributes are spread across lines.
2. Yes: a check in the lesson's runner (`runDefinition`, kant); the define rule is left alone.
3. Stronger than asked: "A unknown name on the command line should fail loud; and say what the the name is". An unknown bare name used as a statement at the top level refuses by name; not in an action body. A read-only count first.
4. Refuse by name and define nothing, as a file does.
5. Not behind the indented define: a define in an action body is refused by name. An action that pushes a text and runs `StatemenT()` stays lawful. His idea, docketed, not ruled: a pattern to turn a returned field into a defined field.

None of the five is built. Filed after the first stroke (2026-12-10): fixit `defineRefusalRemovesOld`.

**The first stroke I would build:** orders 1 and 2 together on one branch (the emptied text and the unclosed quote, both in `aCTionDefinE`, both free), with a fixture that runs each on push, on drive and in a file, and reads the refusal's line and that nothing was defined.

## A define in an action body is refused by name (SEQ 885, 2026-12-14; ruling 5; bought and merged, seal 609)

**One plain line:** `define` written in an action body now refuses by name on both roads, the field first, then the action; the redefine clause is dropped by ruling.

**What it read before (measured, kant, both roads).** The census above said no define works in a body. That was the indented spelling only. A define on ONE LINE in a body (`define zA = "x"; ;`) worked on both roads: it made a global field when the body was first built, at the action's first call. A define over indented lines did not parse: the define began, no entry was finished, the body's text ran out with the define open, and the drive's foot said `REFUSED CodE -- a define in it did not end`. Likely cause, not proven: in a body checkSkip turns an indent into `{` and a dedent into `}`, where a define wants `:` and `>`. The action afterwards was not callable; each call tried the build again and printed the same lines. With the define let through, a later new-road body in the same run also failed to build (the H7 run shows it).

**The cure.** `bodyDefineRefuse` (ruleActions.rtn), asked in processFlags where a define begins (the DEFINing command's arm). The nearest drive floor carries a name owner only while a body is built, so a define at the top level, in a pushed text or in a driven one is not met. The command fails, and processCode and compileIn fail the build whatever the parse made of the rest (`bodyDefineNote`). checkSkip, the grammars, the bootstrap and aCTionDefinE are not touched. Canary 504 -> 506.

**The words.** `REFUSED <field> -- a define in the body of action <action>; an action makes locals, not global fields`. The field is the first name after the word define, read from the text. On the new road the line about kantGrammar is not printed after it. `ERROR processCode: <action> parse failed` follows on both roads, as for any body that does not build.

**Found on the way.** jitProbeDrive's floor never set its name owner, so it read whatever was on the stack; driveLeakT then met the new refusal by accident. One line sets it to nothing (jitEmitters.rtn). A bare `StatemenT();` in a new-road body is refused by name (a rule called with no argument), and when it follows a push the push is left standing and the rest of the file is not read; a new-road body drives the text instead, `StatemenT(argument)`. Not chased.

**THE REDEFINE CLAUSE, DROPPED (Tony, 2026-12-14, at the buy):** "a redefine whose new body won't build refuses at its call, like any other". A body is read at its first call, so a redefine whose new code holds a define is accepted at the define and the old code is replaced; the new body then refuses at each call and nothing is defined. No look inside the code's text at the define line. DB-10 pins it. The bare `StatemenT();` case is filed: fixit `newRoadBareStatementAfterPush`, Clod's lane.

**Rows.** pop.sh defineBodyT, 15: DB-1 to DB-4 (each road, each spelling), DB-5 a second call, DB-6 the control, DB-7 and DB-8 the lawful text on each road, DB-9 the top level, DB-10 the redefine as it reads, the whole run, and two H7 rows by BODY_DEFINE_OFF.

## An attribute's emptied text refuses the field by name (SEQ 886, 2026-12-14; bought and merged, seal 610)

**One plain line:** `box label="";` now refuses box by name and defines nothing of that line, where it defined box with a label reading `quoteBody`.

**What it read before (measured, kant).** Pushed, driven and in a file, with `""` and with `''`: nothing printed, the field defined, the attribute reading `quoteBody`. The same with kantGrammar loaded and searched first: one define rule serves both.

**The count (read-only).** Every tracked file under `incant`, `IncantForms` and `Tests` was searched for an equals sign followed by an emptied quote, with a positive control (defineKeepT's `dkVal = "";` is found). No incantation writes an attribute's emptied text on purpose. The hits: seven are an entry's own value in fixtures (refused since seal 592); three are assignments in action bodies (`rnsT = "";`, not a define); one is defineRefuseT's `box label="";`, the line that pinned this as read. One prose note is worth knowing: `IncantForms/Windows/list` line 53, a direction that is not ruled, imagines `missing=""` as a cell's blank look; with this refusal that spelling would have to be another. Not searched: untracked files (incant++).

**The cure, where seal 592's lives.** `emptiedAttrMark` (ruleActions.rtn) marks the attribute in aCTionTraiT, where the value and the quotes are read; `emptiedAttrRefuse` refuses the FIELD in aCTionDefinE, the only place the field is known, right after the `:=` marks are read. The refusal boundary there does the rest: a new name REMOVED, an entry already defined KEPT with its old value and attributes, a member NOT ADDED and its parent standing. No grammar change; checkSkip and the bootstrap are not touched. Canary 506 -> 508.

**The words.** `REFUSED box -- its attribute label has an empty text: the two quotes hold nothing, and kant has no empty text -- put the text between the quotes; it was not defined`.

**Found on the way, cured.** Seal 592's own-value refusal did not see `greeting = "" label="x";`: with an attribute after the value the parse mark stands past the space, and the test looked one character back. Both tests now step back over the space. attrEmptiedT AE-6.

**Rows.** pop.sh attrEmptiedT and attrEmptiedKT, 12: AE-1 pushed, AE-2 driven, AE-3 in the file, AE-4 a redefine KEPT, AE-5 a member, AE-6 the own value with an attribute after it, AE-7 the controls, the whole run, the kantGrammar twin, H7 by ATTR_EMPTIED_OFF. Re-pinned by sentence: defineRefuseT DR-8, DR-9 and its REFUSED count (eight to nine), which had pinned the attribute as read.

## An unknown bare name at the top level: the count (SEQ 890, 2026-12-15; read-only, nothing built)

**One plain line:** an unknown name alone on a line at the top level vanishes in silence on every road today; refusing it would move nine fleet rows, all for one test word (`jitterOff;`), and no incantation has one by slip. But `defne` is not that mistake: it is an unknown first word with more after it, so the ruling needs one more word from Tony.

**How it was counted.** A throwaway clone outside Dropbox, its generated GroupRules.mm given log lines that print nothing on either stream: one where a name resolves to nothing at the top level, one where a statement's value is such a name, one where a body mints a local. Every instrument ran in it and read as trunk does (pop.sh 4565 green and the same 62 red by name; formsPop 825 and F-149; the ladder, printPop, decodePop, ddPop and frontier as banked). Trunk has no line of it and there is no branch.

### a. What it does today (road: kant, the live binary)

| the line, `zz...` unknown | file | pushed | driven | kantGrammar (pushed, driven, `FILe(text)`) |
|---|---|---|---|---|
| `zzNever;` | silent, defines nothing, the next line runs | the same | the same | the same |
| the control, a known name alone | silent too, and the witness does not list it | the same | the same | the same |

More shapes, in a file on the old road:

| the line | today |
|---|---|
| `zzNever();` `zzNever(x);` | REFUSED by name already: a call to a name with nothing to call |
| `zzInc++` | refused |
| `zzNever.taG;` `*zzNever;` `$$zzNever;` `zzSub["a"];` `zzWord zzWord2;` | silent |
| `zzEq = 4;` (also `:=`, `+=`) | silent; the value goes into a loose field nothing can find again |
| `if zzCond;` | reads TRUE and runs its arm, silent |
| an unknown name as a call's argument | silent |
| `zzNoSemi` with no `;`, then `wA = "new a";` | **the next line is swallowed**: wA keeps its old value, nothing said, exit 0. With the `;` it writes |
| `defne`, then `wC = "new c";` | the same: wC keeps its old value, silent |
| no `;`, then a line opening with `cerr` | the file is ABANDONED, exit 3 (a known name does the same) |
| an unknown name before `Start()` | named on stderr (`expected a method not zzBeforeStart`), but exit 0 |

kantGrammar driven with `defne ...` prints two stray refusals, neither naming `defne`. A pushed or driven text runs its first statement only on the old road; `FILe` runs them all.

### b. Who writes one

**Searched:** every tracked file under incant and IncantForms but incant/attic (44 files, retired) was run, each at least as far as it gets alone, plus every text the instruments write for themselves, plus the 18 probe and list files of genLadder and jitLadder. 745 files without an extension were also scanned as text. **Not searched:** untracked files, incant/attic, and lines a run never reaches (below an abandon or a 4-second cap), which only the text scan saw.

| who | places | on purpose? | if it refused |
|---|---|---|---|
| `jitterOff;` | 9 runs | yes: pop.sh makes the interpreted twin with `sed 's/^jitter;$/jitterOff;/'` | **9 rows move, exit 0 to 4**: the "interpreted twin runs" rows of inlineConstArgT, inlineFieldArgT, inlineArgWriteT, argSlotWriteT, ifSeedT, jitContinueRT, jitBreakRT, jitInlineBreakRT, jitInlineContRT |
| `DFDRIVE;` `NNDRIVE;` `QNDRIVE;` `UNDRIVE;` | 4 templates (deferNatT, nestNatT, quoteNatT, unaryNatT) | yes: a placeholder pop.sh replaces | none: only flagNearT's corpus row runs them as they stand, and it reads one warning's text |
| the text `cerr ;` | sweepT, and the old-road column's three runs | yes, as a test input | those runs exit 4 already; they would print more lines, and whether a verdict moves was not tested |
| anything by slip | 0 | | |

The cure for the nine is in pop.sh: delete the `jitter;` line instead of renaming it.
No form under IncantForms/Windows has one. A name used before its define lower in the file: none found.
An unknown name WRITTEN at the top level is a different and common thing: 80 places, most of them the fixits' anchor line (`fix...Here = 0;`). Refusing a write would break them; the ruling does not ask for it.

### c. The misspelled-name warning

5303 different locals are minted by 1626 action names over 1829 runs (677,179 mints). "Near" is nameLint's own rule: one letter doubled, dropped, added, changed, or two swapped, in names of four letters or more.

| the warning compares a new local with | near names | in actions | runs that would print |
|---|---|---|---|
| the action's own names | 21 | 17 | 1810 of 1829 |
| the fields a search finds | 56 | 41 | 1810 of 1829 |

**All 76 were read and none is a slip.** They are prefix pairs (`tyPiece` beside `tsPiece`) and deliberate siblings (`placeX`, `placeY`). Almost every run prints because kantGrammar's own bodies hold three and utilities warms them up: `mpArgs` beside `miArgs`, `lizted` beside `listed`, `INVOKEd` beside `INVOKEr`.

**Rows that would move, by reading pop.sh and formsPop, not by a run:** those that compare stderr whole or count its lines. Merged captures: oneTest's and displayFormT's baselines, baselineTests, parserCoverage. Line counts: postfixT, warmupT WU-4, kindTableT R1, colorListT CL-0, ibStashT IS-2, jitWarmT. Rows that compare a run with its twin mostly would not, since both print. This list is a floor.

**The cost is not the objection.** A compare took 4.2 ns in a small C program of its own, not in the engine. The median run would make 20,347 of them, 0.09 ms; the worst, montyNewT, 3.7 million, 16 ms.

### What Tony must rule

1. **Which sign refuses?** (i) Only an unknown name alone on its line: nine rows, the cure above. (ii) Any top-level statement whose FIRST word is an unknown name that isn't being written: this is the one that should catch `defne`, and the swallowed next line with it. Clod's lean is (ii). It was not counted where statements run, only where names resolve, so the try and buy must run the fleet first.
2. **An unknown name written at the top level** (`zzEq = 4;`): leave it silent? Clod's lean: yes.
3. **Before `Start()`**: it is named already but exits 0. Should it exit 4 like other refusals?

**For Clay, the warning:** Clod's lean is no automatic warning. It would cry wolf 76 times and catch nothing in today's tree; nameLint by hand stays the tool. It can't show what the warning would catch while someone is typing, which is where `currrentField` happened.

## The unknown name refuses: built on a branch (SEQ 891, 2026-12-15; `unknown-name`, not bought)

Tony ruled all three as Clod leaned (2026-12-15 15:59), and Clay closed the warning: none. The seat is `topUnknown` (ruleActions.rtn), asked by `parse()` and `parseRule` where a StatemenT or a TOPSTATEMENt starts, before anything is matched or run. The words: `REFUSED zzNever -- an unknown name at the top level: nothing of that name is defined, and this statement does not write it; the statement is not run [line N]`.

- **Alone on its line**, the statement ends at the line's end, so the next line is read as its own: that is what stops the swallowing. **With more on its line**, it is refused whole, through its `;`.
- **A write** is an operator `incant/setup` marks `assignTier`, or `++` / `--`, right after the name. **A name with `( )`** keeps the call's own words.
- **Not asked** of a statement a block or a top-level `if` holds: `if kn; zzArm;` is silent, as before.
- **A misspelled define over an ACTION still ends ABANDONED, exit 3**, as before: `defne` is now refused by name first, then `foo code={` cannot be read as a statement.
- **The fleet, run before any row was touched:** exactly the nine jitterOff rows moved. 720 tracked files run on both binaries: four placeholder templates go from exit 0 to 4 or print the refusal, and four files with no `Start()` go from 0 to 4 (showFinish, showStage, dirHeadSample, WorkingOn/docs).
- **Seen, as on trunk, not touched:** a PUSHED `zzNever();` says nothing (typed or driven it refuses); a KNOWN name that is no method, before `Start()`, is still named at exit 0.

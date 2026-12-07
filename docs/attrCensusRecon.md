# The attribute census: F-169 and F-168

SEQ 852 (assigned by Clod), 2026-12-07 evening; Clay's GO 2 of 17:20, Tony's yes of 17:15. Topic: forms.
**Read-only:** no cure, no branch, no retok. Everything here is **kant**, measured on the show-speed branch's binary
(2329040 bytes; the branch changes no assignment and no test), from scratch files that are not in the tree.

**One plain line:** neither one is losing anything today. F-169: 16 writes can reach a field that carries
attributes, and at none of them is an attribute lost, but all 16 leave three stray parts behind; a new measurement
widens it (a local that took a string expression carries the damage onward). F-168: of 170 presence tests, 5 are
on names where 0 could be a real value, and no form writes a 0 there today.

## The population, and what the search could see

Searched: `incant/utilities`, `incant/stashWalk`, `incant/query`, `incant/stashList`, `Topics/forms` (its part
above `bail()`), every file in `IncantForms/Windows` (23), `IncantForms/Controls` (5) and `IncantForms/IBkant`.
Each file is read down to its first `bail();` or `stop();`; `//` lines are skipped. `incant/forms` does not exist:
the forms incantation is `Topics/forms`.

How: a script that reads each live line, names the action it sits in, and matches a pattern.
F-169: `= string` (any target spelling in front). F-168: `if`, an optional `!`, an optional star or two, a name,
then one or more `["..."]`, `[name]` or `.accessoR` parts, then `;`.

Would it have found a site if one were there? The same script finds 172 string assignments and 168 tests in
`incant/utilities`, so the patterns work; in the forms, the controls and IBkant it finds none of either, and a
plain `grep 'string \$'` over those files also finds none. **Every site is in an action body in
`incant/utilities`** (or stashWalk and query); none is at a file's top level and none is in a form.

Left out: the fixtures (`incant/pop`, about 40 files with string assignments), `incant/kantJitter`, `incant/setup`,
`incant/unitTests`, `incant/generate`, `IncantForms/WorkingOn`. A `while` on a truth is not in the F-168 count:
there are two, both on `.datA` (lines 347 and 1448), which is the presence read itself.

## 1. F-169, a string expression assigned to a field

### What it does today (measured)

A member written `zA="first" height=40`:

| the write | text | parts after | height |
|---|---|---|---|
| (before) | first | 1 | 40 |
| `*zf = string $zV$;` | red | 3: `PrintXP=$`, a `PrintXP` holding one part, `PrintXP=$` | gone |
| `*zg = zV.texT;` | red | 1 | 40 |
| `zs = string $zV$; *zh = zs;` | red | 3, the same three | gone |
| `*zi = zs.texT;` | red | 1 | 40 |
| `*zn = string $zV$;` on a `new()` field | red | 3 | (had none) |
| `zReq.field = string $zV$;` (a slot) | red | the slot holds the 3; zReq's other attribute stays | (zReq keeps its height) |
| `zReq.field = zs.texT;` | red | the slot holds none | |

**New here, and it corrects the fixit's row:** the third line. F-169 records that assigning from a plain field
keeps the attributes. That holds for a field that never took a string expression. A local that did take one holds
the three parts itself, and a plain `=` from it carries them on and wipes the target the same way. So the census
is two populations: the direct writes, and plain copies out of a string-assigned name.

Aside, not F-169: when the slot was declared holding a count (`field=0`), the same write left the slot reading 3,
a count. That is fixit stringIntoCountStaysCount's ground.

### The count

178 assignments from a string expression: 172 in utilities, 4 in stashWalk, 2 in query. All are `=`; none is `:=`.

| target | sites | can it carry attributes |
|---|---|---|
| a bare name | 163 | no: the 163 sites write 126 names; 33 of the names are fields declared in the file with a value and nothing else, the rest are locals of their action |
| a starred holder | 6 | yes |
| an attribute slot (`a.b`) | 9 | the slot can hold parts; the field it sits on is not touched |
| a plain copy out of a string-assigned name, into a star or a slot | 1 | yes |

**16 sites where the target can carry attributes.** The 163 counted apart are the "never has attributes" class;
selectKeep's `skF` and the popupTargets `pe` fields are among them.

| line | action | the write | the target | lost today | does `.texT` cure it |
|---|---|---|---|---|---|
| 692 | pourRowBuild | `*pdCell = prbName;` (prbName took a string expression) | the name cell, made by `new()` the line before | nothing yet: the cell has none; its attributes are added after | yes |
| 700 | pourRowBuild | `*prbS = string $*pdTo$;` | the show cell, just made | nothing yet; font and style are attached after the write | yes |
| 714 | pourRowBuild | `*prbS = string $*pdM$;` | the same cell | nothing yet | yes |
| 756 | pourRowBuild | `*pdCell = string $*prbWe$;` | the words cell, just made | nothing yet | yes |
| 1225 | setFrame | `*sfLf = string $slTop$;` | `laidForm`, made by `new()` the line before | nothing: it never has any | yes |
| 2336 | describePick | `*dpNew = string $spName$;` | a describedNames entry, just made | nothing | yes |
| 2518 | selectKeep | `*skEnt = string $skField$;` | a selections entry, just made | nothing | yes |
| 2884-2886 | popupOk | `pourReq.source`, `.entry`, `.value` | three slots of the write request | nothing; each slot gains three parts | yes (measured on a slot) |
| 3057-3059, 3061 | pourWriteAt | `pourReq.source`, `.entry`, `.value`, `.form` | four slots | nothing; the same | yes |
| 3186 | showPathRoot | `showPath.path = string $spRoot "/" spRel$;` | showPath's path slot | nothing; the parts ride into every `copyOf(showPath["path"])` | yes |
| 3559 | editOpen | `edAsk.field = string $eoName$;` | a slot of the edit request | nothing | yes |

So: **attributes lost today, 0 of 16. Stray parts left on a field or a slot, 16 of 16.** Each of the seven starred
or copied targets is safe only because the write comes before the attributes are attached: one reordered line in
pourRowBuild and a cell loses its font or its style, silently.

### The editing build's writes

`docs/formEditRecon.md` has the text written into the definition by name. Every write that reaches a definition is
already from `.texT`: editDone (3582), popupOk (2909), pourWrite (2998 and 3024), runDefinition's show line (3503),
and the popupTargets and pour address writes (281 to 293, 2580). **F-169 touches none of the editing build's writes
today.** editOpen's 3559 writes a request's slot, not a definition.

### The cures, smallest first

1. Do nothing: nothing is lost today.
2. Write the 16 from `.texT` (a local takes the string expression, the target takes the local's `.texT`), as
   popupOk does. Kant only, in utilities; the stray parts go too. One stroke.
3. A row that fails when a string expression is assigned to a star or a slot in utilities (the census script as a
   check), so a new site is seen. Small; it could ride with 2.
4. The root: `=` from a string expression writes the text and leaves the target's attributes alone, and the local
   that takes one holds no parts. That is the engine (the assignment's copy), C++ and a retok, and it changes what
   178 sites in utilities and about 40 fixtures do; it wants its own recon of who reads those three parts.

**Tony must rule:** cure at the sites (2, with 3), or at the root (4), or leave it. **One stroke or several:** 2 and
3 are one stroke; 4 is a recon and then at least one more.

## 2. F-168, an attribute holding 0 tests false

### What it does today (measured)

A field written `height=0 gap=7 italic=0 space=0`: `if argument["height"];` false; `["gap"]` true; an absent
`["width"]` false; `["italic"]` false. `.datA` on the height attribute reads 5, not 0: the presence read still
tells the 0 from the absent one.

### The count

170 presence-by-truth tests: 168 in utilities, 1 in stashWalk, 1 in query; none in a form. They test 79 different
names. Beside them, 5 truth tests of a bare name (lines 41, 89, 492, 1433, 3246): none is fed from an attribute.

| class | tests | names |
|---|---|---|
| 0 could be a real value, and the test goes wrong at 0 | 5 | height (2), italic (2), space (1) |
| a number, but 0 and absent rightly mean the same | 40 | gap (4) and margin (2): the fallback is 0; editable (3); border and the four sides (5); `.listLengtH` (11); the flags `.hasMemberS` `.isPercenT` `.isGrouP` (13); down (1: its values are `*` and a count of members); size (1: a font size) |
| holds a field, a name or text, never a number | 125 | form, look, pour, fill, color, font, image, describe, CodE, frame, on, source, entry, path, tabs, card and the rest; the 30 tests by a computed name (`selections[skF]`, `sfChain[*sfName]`) read an entry that holds a name or nothing |

The five:

| line | action | the test | what goes wrong at 0 |
|---|---|---|---|
| 591 | pourRowHeight | `if *grup["height"];` | a row member written `height=0` reads as having no height: the row keeps the default row height |
| 816 | fitAdd | `if *grup["height"];` | under `height=fit`, a member written `height=0` is counted as open (no height given) instead of adding 0 |
| 1970 | typeset | `if **tyEs["italic"];` | a run's style with `italic=0` does not set the span's italic: it stays as it was |
| 2169 | drawText | `if *dtCur["italic"];` | the climb for the nearest field naming italic walks past a field written `italic=0` and takes its parent's: text meant upright is drawn italic |
| 1971 | typeset | `if **tyEs["space"];` | a run's style with `space=0` is read as naming no space |

**No form writes any of them today:** `height=0`, `italic=0`, `space=0`, `gap=0` and `margin=0` appear nowhere in
`IncantForms/Windows`, `IncantForms/Controls` or the stash list. Italic is turned off as `italic=off` (the interim
ruling), which is text and tests true.

Of the dispatch's candidates: **frames** are cured (framePart, SEQ 766); **sizes** are the two height tests;
**counts** are down and `.listLengtH`, where 0 and absent are the same; **colour parts** are not tested in kant at
all (a colour is a held field or `#` text; opacity, rounded and shadow are read by the C++ floor by presence).
tabSelected holding 0 means nothing selected, by its own ruling.

### What this leaves for the truth-rule census (its item 6)

The rule itself: whether `if field;` on an attribute that is there and holds 0 should be true, and what `if !field;`
then means; and the files left out here (the fixtures, kantJitter, setup, unitTests), which this census did not read.

### The cures, smallest first

1. Do nothing: no form writes those zeros.
2. Rule the spellings: is `italic=0` a way to write italic off, and are `height=0` and `space=0` things a form may
   say? If not, nothing is owed at these five.
3. If they are: read presence at the five as framePart does (`.datA`), through one small shared action. Kant only,
   one stroke, a row each.
4. The truth rule, for the language: the parked census.

**Tony must rule:** 2. **One stroke or several:** 3 is one stroke; 4 is the parked census and whatever it leads to.

# A pour takes a record's data fields directly: the sizing (read-only, 2026-12-20)

Clay's GO 1 of 2026-12-20 15:08 (Tony 15:07: "yes, good plan"); SEQ 922, assigned by Clod. Nothing is built and there is no branch.
Every reading below is **kant**, run on trunk's binary at seal 628. The probes were scratch files outside the tree; the pour change
was tried in a scratch COPY of `incant/utilities`, and the fleet was counted in a scratch clone. Trunk's files are unchanged.

> **BUILT. Stroke 1 (cells are members; a pour follows one holder) sealed 629 on 2026-12-20. Stroke 2 (the list form onto the pour) built
> 2026-12-24, Clay's GO 3: `listStuff`, `listNames`, `listCell` and `listRecords` are gone from `IncantForms/Windows/list`; the driver points
> `listSource` and `listFormats`; the zero text is `tsZeroText` in `incant/utilities`, called where typeset's `{each}` finds its value, told by the
> row's `formats:=`. Rows: `listPourT` and clickKeysT's playlist row in `genLadder/formsPop.sh`. What follows is the sizing as written, dated.**

## The one fact everything turns on

A pour walks MEMBERS (`pourRepeat`, `incant/utilities`: `for grup in argument; members`). A record from `runDelimit` holds its cells as
ATTRIBUTES (`one Name="Delta" Artist="Abba" Plays=3;`). So the list form's inner pour, `rows across="*" pour:=each`, finds nothing to walk
on a real record. `listRecords` (`IncantForms/Windows/list`) exists to bridge that: it builds a new display row for every record and
copies every cell into it as a member.

Measured, a form pouring four-cell records directly, today:

| the record's cells are | rows | cells | said |
|---|---|---|---|
| attributes (as runDelimit makes them) | 3 | **0** | nothing, exit 0 |
| members (the control) | 2 | 4 | |

So today a record poured directly draws empty rows and says nothing. That one belongs on the silent ones' list until (b) is built.

## (1) What a pour needs

**In the pour: about six lines.** Tried in the scratch copy: when the poured field has no members and has attributes, `pourRows` walks
its attributes (a second small loop beside `pourRepeat`, the same three statements). With that and nothing else:

| | rows | cells |
|---|---|---|
| attribute records, the scratch pour | 3 | **9** |
| member records, the scratch pour (control, unchanged) | 2 | 4 |

Nothing else in the pour had to change: `height=fit` sized the window right (33 + 4 rows of 32 + the margins = 187), the return address
was written with no refusal, and each cell's `each` is the record's own data field, not a copy.

**The rule needs Tony's word, and it is the only real design question here:** when does a pour walk attributes?
- (i) Members when it has any, attributes when it has none. This is what I tried. Nothing to write in the form.
- (ii) A word on the field says so (the old GUI had `useAttributes`). Explicit, and one more thing to forget.
My lean is (i): a field with data fields and no members can only mean one thing to a pour, and today that case draws nothing.

**A pour does not follow a holder (measured).** `body pour:=shown` with `shown := sortRecords(...)` drew no rows and said nothing.
So the driver cannot simply point the form at a sorted result; it fills a field the form pours:

    listShow code={
        clear(shown);
        for rec in argument; members
            shown +/ *rec;
        };

Measured: after `listShow(sortRecords(x))` the source still holds its four records and `shown` holds the same four (they are shared, not
moved and not copied). If a pour followed one holder that action would go too; that is about three lines in `pourOpen` (not tried) and a second
question for Tony. (b) can be built without it; the headings in (2) are where it starts to matter.

**In Windows/list:** `listStuff`, `listNames`, `displayCell`, `listCell` and `listRecords` go (about 30 lines); the form keeps its shape and
pours the records. What replaces them is in (2).

**In sortRecords' callers:** `listRecords(sortRecords(x))` becomes `listShow(sortRecords(x))` (or whatever the fill action is called), five
places: `runClickList` (3), `runSortedList` (1), `testClickList` (3), and the fleet's `clickKeysT` (4). `sortRecords` itself does not
change: its result already shares the source's records (measured at SEQ 916: its first record `is` the source's).
`runList` calls `listRecords(danceSource)` with no sort; it would pour `danceSource` or call the fill action.

## (2) What listRecords does today that a pour does not, and a home for each

Both ways were drawn to a PDF from the same four records (one with `Plays=0`, one with `Plays` empty) and the text of every cell compared.

| listRecords' job | today | the direct pour (scratch) | a home when listRecords goes |
|---|---|---|---|
| a member for every cell | copies each cell into a new row | not needed | gone: the pour walks the data fields |
| the headings | `listNames`, from the first record's field names | none | see below |
| the dash for a zero | `listFormats` (`Plays zero="-"`), `listCell` swaps the display copy | prints `0` | see below |
| an empty cell stays empty | draws nothing | draws nothing, the same | nothing to do |
| a second call replaces the table | clears and rebuilds | the form reads its source at every layout | the fill action above, or nothing |
| the source is left alone | by copying | the pour marks its own row, never the record (measured: 4 and 4) | nothing to do |

That is the whole list. The "cell formats" are, today, the zero text and nothing more; `format=` and `missing=` are in the form's
design notes of 2026-11-22 and are not built anywhere.

**The headings, two homes:**
- (a) The header pours the driver's column list. `columns` (the list `runDelimit` is given, with `zero="-"` on it) has its entries as
  members, so a header written `across="*" pour:=columns` with `"{each.taG}"` works on TODAY's pour (measured: 3 cells from a list of 3).
  But the list form does not know the driver's list by name: the driver points it there, `listFormats := columns`, and a pour follows no
  holder (measured again here: the same header through a holder, 0 cells, no word). So (a) needs the pour to follow one holder, or the
  driver to copy the names into a field the form pours. A source with no column list (the fleet's `clickKeysT`) writes one, five lines.
- (b) The header pours the first record, whose data fields carry the names. It needs the attribute pour (above) and a way for the form
  to name "the first record", which is the same holder question.
My lean is (a), and with it that a pour follows one holder (about three lines in `pourOpen`): the column list is already the one place
that says which columns and how each looks, and "the driver points the form at its data" is what `:=` is for. The same three lines make
the fill action above unnecessary.

**The zero text, two homes:**
- (a) Where the value becomes text: typeset's `{each}` insert (`incant/utilities`, eachInsert). The row says where its formats are
  (`rows across="*" pour:=each formats:=listFormats`), and the insert, when the value is a zero and the formats hold an entry of the
  cell's name with `zero=`, prints that. About 12 to 15 lines of kant. The record is never written, and a count never holds a string.
- (b) `zero="-"` on the template cell. Simpler, but the list has ONE template cell for every column, so it cannot say Plays and not Name.
My lean is (a). It is also the first step of the `format=` design in the list's notes, so it should be spelled to grow into it.

## (3) The playlist test as first written

**It passes on the scratch pour (measured).** The fleet's playlist steps, on a copy of the list form that pours the records (sorted by
Name: Alpha, Bravo, Charlie, Delta):

| step | cells | outlined | which cell |
|---|---|---|---|
| fresh | 20 | 0 | |
| click a cell of row 3 (Charlie) | 20 | 1 | 11, row 3's first |
| lay out again | 20 | 1 | 11 |
| sort by Artist (Abba, Beck, Cher, Devo), lay out | 20 | **1** | **6, row 2's first: Charlie, by Beck** |

The outline went with the record. Today's row reads `sorted 20 0`, with its reason in its sentence.

**What else in 3a's rows moves: one row.** `clickKeysT`'s playlist row is re-pinned to the table above (and can name the cell, which is
stronger than the count). `rowRecordT`'s seven rows pour registries and are not touched.

**What does NOT come with it: the playlist write.** A cell of the list is a pour inside a poured row, and that is read-only by ruling
(Tony, 2026-11-24: "until measured"). After (b) the cell's `each` is the record's own data field, so a write has somewhere to go, and the
second refusal named in the row-by-record report of 2026-12-19 (the source is a plain field, not a registry, which pourWrite refuses) is the other half. Lifting those is its own order.

## (4) Rows expected to move

Counted in a scratch clone of trunk: `genLadder/formsPop.sh` run stock, then with the scratch pour in `incant/utilities` and no other change.

| run | green | red | rows that moved |
|---|---|---|---|
| stock (the clone's check on itself) | 863 | F-149, as banked | |
| the attribute walk in, nothing else | 863 | F-149 | **none**: every row line the same |

So the engine half moves nothing in formsPop: no form in the fleet pours a field that has data fields and no members and relies on it
drawing nothing (`pourEmptyT` and `pourT` PT-7 among them).

Guessed, marked as guesses:
- formsPop, re-pinned: 1 (the playlist row). The other six `clickKeysT` rows read `TRACK` lines printed from `listStuff[1]`; the fixture's
  spelling changes, their values should not.
- formsPop, new: about 8 to 10 (a record's data fields pour, with the members control beside it; an empty cell; the zero text and its
  non-zero sibling; the headings; the outline after a sort, by cell; the source unchanged after a pour; H7 with the attribute walk out).
- pop.sh: none expected. No pop.sh row loads the list form (searched: `listRecords`, `Windows/list`, `listExample`, `sortRecords` appear in
  `formsPop.sh` and `clickKeysT` only), and pop.sh's rows that count utilities' bodies move only if an action is added (one, if the walk is
  its own action). Not run: pop.sh's forms rows are few and the clone run would take longer than the count is worth; say if you want it.

## (5) My lean on the strokes: two

1. **The pour takes a record's data fields** (utilities, about six lines, plus a fixture of its own with its own small list form). It
   needs ruling (i) or (ii). Nothing of Tony's or Chati's is touched, and nothing that works today changes, since today that case draws
   nothing.
2. **The list form goes onto it** (`IncantForms/Windows/list`: `listRecords` and its four fields go; the headings and the zero text get
   their homes; `clickKeysT` and the playlist row re-pinned). This is the stroke that reaches Tony's and Chati's working files: the list
   form, and the drivers `runList`, `runClickList`, `runSortedList`, `testClickList`. Who respells those is Tony's call; the scratch form
   in this recon is a pattern either way.

The zero text (typeset, 12 to 15 lines) could be a third, or ride with 2. One stroke for everything is possible and I would not: stroke 1
is engine and safe alone, stroke 2 is other people's files.

## Print and pour: what they share today, and where they part (for the design book)

Tony's bar turn (SQUINT AT A FORM): "I can give print a list of expressions. I can give pour a list of records and a specification of what
to do with each. I would like to know how much those two have in common."

From the code. **Print** (`aCTionPrinT`, `appendPrintXP`, `printField`; tok) takes the statement's items, each an expression with an
optional format, walks them left to right, works each one out, turns its value into text by its kind (a count, a number, a string) and
appends it to one buffer, a space between; where the buffer goes (the screen, a file, a string field for `string $...$`) is decided
outside the walk. **Pour** (`pourRows`, `pourRepeat`; kant, in utilities) takes a field holding records and one template row, walks the
records, makes an instance of the template for each and marks it with its record; nothing is turned into text there. The text is made
later, when the form is drawn, by typeset reading each cell's `"{each}"`, and that insert is a small print: one value, by its kind, into
the text. So they share exactly two things: a walk over a list in order, and, at the leaf, a value becoming text by its kind. They part
on everything between. Print's list is written in the statement and its items differ from each other; pour's list is data and its one
specification is repeated. Print's output is a line, each item after the last; pour's output is a tree of fields that layout then places.
Print's format sits beside the item (`x #5d`); pour has no format yet, and the zero text sized above is its first. And they do not share
the code that makes the text: print's is `printField` in C++, the insert's is typeset in kant. **What it would cost to bring them nearer:**
the cheap, real step is one maker of text for both, so that a poured cell takes print's formats (`"{each #5d}"`, or `format=` on the
cell) and the zero and missing texts become formats print understands too: that is the zero-text work above, spelled once, perhaps two
strokes; making print itself a pour (a row of items is a template poured from one record) is a redesign of print's grammar and its
jitted road, and I would not size that without an order.

## Dress and data: stroke 1 stopped here (2026-12-20 15:40, SEQ 923, assigned by Clod; nothing built, no branch)

Clay's condition on ruling (i): a record's dress (a height, a style) is not poured as a cell; "if kant cannot tell dress from data today,
stop and say so before building around it". **It cannot, except by name.** Measured and read, **kant** and **tok**:

- A form attribute is a virtual entry of FORMs (`Topics/forms`, above its bail: `x virtual; y virtual; width virtual; ...`, 31 names).
  A field that writes one in a define gets its own copy (`copyOf`, `Commands.rtn`), and **the copy's virtual mark is cleared there**.
- So on a record written `one Name="Delta" height=20 color="red" Plays=3 fill:=wall;` the attributes `height`, `color` and `fill` are
  plain attributes. Walked in kant, each reads as its name, its value and its data kind, the same as `Name` and `Plays`. Nothing says
  "this one came from a form attribute".
- Kant cannot read the virtual mark at all: `x.isVirtuaL` answers the text `access to isVirtuaL not supported yet` (no refusal).
- A field made at run time with `new("height")` (as a reader of a file would make a column called height) is the same again.

**What a pour could go by, four ways:**
- (a) **By name:** an attribute whose name is one of FORMs' form attributes is dress. The list already lives in one place. The cost: a
  data column called `color`, `text`, `style`, `image`, `font`, `width`, `height`, `x` or `y` vanishes from the table with no word.
  (The playlist's own columns are capitalised, `Name`, `Size`, `Time`, so it would not be bitten; a car list or a font list would.)
- (b) **By a mark left at define:** the copy made from a virtual keeps a flag, and kant reads it. Then a column a reader makes at run
  time is always data, whatever its name, and only what a define wrote as a form attribute is dress. It is an engine change (a
  GroupBody flag, so groups.ext and a full retok), its own stroke before this one.
- (c) **A record has no dress:** every attribute of a record is a cell, and a row's dress is written on the template row. This is the
  list form's own note today ("Do not pass fields carrying layout attributes as records"). Nothing to build; the row Clay asks for
  would pin that the dress IS poured, and say so.
- (d) **The column list decides:** when the row names its columns, only those pour, so dress never shows; with no column list, (c).
  It is stroke 2's shape (the headings and the zero text already want the column list on the row).

My lean: (c) now with its row pinned by name, and (d) in stroke 2. (a) loses data silently, and (b) is a week's care for a case nobody has yet.

# kant patterns

How to write the things in kant that are not obvious. Each entry is the pattern in one line, a short example, and the
test row that shows it working. The rows live in `incant/pop/` and run in the test suite (`genLadder/pop.sh`); **if a
row goes red, the pattern is wrong**, so trust the row over this page.

A word you will meet: a **holder** is a field that points at another field. You make one with `:=` (`h := qa;` makes
`h` hold `qa`), and you read through it with a star (`*h`). A plain `=` copies a value instead.

Every pattern here works inside an action (`name code={ ... };`) on both of kant's grammars.

---

**1. Did a rule match?** Pick one of two spellings and keep to it: with `=` and no stars, or with `:=` and stars throughout.

    if t = cell(text);      print "matched":;       // = : t is the result; read pieces as t.val
    t := cell(text);        if *t;  print "matched":;   // := : t holds the result; read pieces as *t.val

Rows: `ruleResultT RR-2`, `RR-10` (the `=` way), `RR-11`, `RR-6` (the `:=` way). **Don't mix them:** `if t := cell(text);`
refuses by name and tells you the cure, because `t` holds a field and would always read true (`RR-3`; `while` and `do`
the same, `RR-12`, `RR-13`); and after `t = ...`, `*t.val` refuses (`RR-5`). A rule that matches with an empty piece
counts as matched (`RR-1`).

**2. A modifier belongs to the term: write it before the `=`.** `*` (zero or more) and `?` (maybe) go on the term's name.

    cell isRule val*^=[^,] comma^=",";      // an empty cell: "ab," and "," both match
    // not val^=[^,]* -- a * or ? written after a set refuses by name and tells you the cure

Rows: `ruleResultT RR-9`, `RR-17` (term first, empty matches), `RR-14`, `RR-15` (written after the set: refused). A `+`
after a set is different: it is the set's own run, one or more (`[a-z]+`), and is fine (`RR-16`). A repeated rule of
empty cells ends: `cells isRule cell+;` over `,,` gives two pieces (`RR-18`).

**3. A piece of a parse result, by its label, not by position.** Name the pieces in the rule; read them by name.

    t := pq(text);          // pq isRule reg^=[a-z]+ dot^="." name^=[a-z]+;
    n := *t.name;           x := *n.texT;

Row: `ifElseShapeT IE-24`. To walk all the pieces in order: `for e in t;` (same row).
By a name held in quotes: `n := *t["name"];` reads the same on both grammars (`starSubT`, `ifElseShapeT IE-25`). A name
the held field lacks hands back nothing and does not refuse (ruled, Tony, 2026-11-27): test it, `if *t["name"];`.

**4. Several arguments: hand over one request field carrying them as attributes.** `f(a, b)` is not kant.

    areaReq.w = 3;          areaReq.h = 4;          print area(areaReq):;
    area code={ w = argument.w; h = argument.h; return w * h; };

Row: `ifElseShapeT IE-36`.

**5. Several results: hand back a record.** Make your own copy, fill it in through the star, return it starred.

    o := copyDeep(pair);    *o.w = argument;        return *o;
    r := mk(5);             x := *r.w;

Row: `ifElseShapeT IE-26`.

**6. Writing through a held record: put the star on the holder.** Without the star the program stops.

    o := copyDeep(pair);
    *o.w = 5;               // o.w = 5 crashes today

Rows: `ifElseShapeT IE-26`, `IE-28`.

**7. Your own copy is `copyDeep`.** `copyOf` shares its attributes with the original, so writing one writes both.

    b := copyDeep(src);     *b.depth = 7;           // src is untouched
    a := copyOf(src);       *a.depth = 5;           // src.depth is now 5 too

Row: `ifElseShapeT IE-28`.

**8. Comparing what a holder holds: star it.** A bare holder against a value refuses by name and tells you the cure.

    h := qa;
    if *h == 2;     print "two":;       // h == 2 refuses: "h holds qa; compare *h"

Rows: `ifElseShapeT IE-29` (the star), `IE-27`, `IE-32` to `IE-34` (the refusal). Two holders compared ask whether they
hold the same field: `IE-30`, `IE-31`.

**9. Else-if is `or`.** Each arm on its own line, the `or` and `else` lined up under the `if`.

    if n < 0;       print "negative":;
    or n == 0;      print "zero":;
    else            print "positive":;

Rows: `ifElseShapeT IE-5`, `IE-6`, `IE-7`.

**10. Several statements in an arm: indent them.** Braces are refused inside an action; the indentation is the block.

    if n > 0;
        print "one":;   print "two":;       // each statement on its own line, indented under the if

Rows: `ifElseShapeT IE-3`, `IE-4`, `IE-11` (indented arms), `IE-12` (a brace refuses).

**11. Two conditions at once: `&&` and `||`.** The words `and` and `or` do not work inside a condition.

    if n > 0 && n < 10;     print "small":;
    if n == 0 || m == 0;    print "a zero":;

Rows: `ifElseShapeT IE-20`, `IE-21`.

**12. Leaving a loop early: `break`, and skipping to the next turn: `continue`.**

    while n < 9;
        n = n + 1;      if n == 3;  break;

Rows: `ifElseShapeT IE-17`, `IE-18`, `IE-19`.

**13. Walking the fields a holder holds: `for e in h`, with no star.**

    h := list;
    for e in h;     print *e:;          // for e in *h walks the wrong thing on the older grammar

Rows: `ifElseShapeT IE-22`, `IE-23`.

**14. A cursor you can stop and pick up again: `iterate`.** After a `break`, a second `while ++` goes on from there.

    iterate c on list;
    while ++c;      if *c == 2;     break;          // later: while ++c; ... carries on after 2

Row: `ifElseShapeT IE-37`.

**15. Calling an action and calling a rule look the same, `f(x)`, and mean two things.**

An **action** works ON its argument: `argument` can be anything -- a count, a string, a field. It hands back what its
`return` gives. **If you want an action to return something, use `return`. If there is no `return`, do not expect to read
one. There is no default return; the action just ends; it might have side effects.** An action that hands back nothing
reads false in an `if`, as a failed rule does (`RR-24`), and a returned 0 reads false (`RR-23`).

    area code={ w = argument.w; h = argument.h; return w * h; };
    print area(areaReq):;               // 12

A **rule** READS its argument's text. On a match it hands back its label, whose pieces you read by name; on a failure,
nothing. In an `if` it is true when it matched, an empty match included. The rule's own code runs on the label, which
it reads as `*actionLabel` and hands back with `return *actionLabel;`.

    t := cell("ab,");
    if *t;      p := *t.val;            // the piece named val

Rows: `ruleResultT RR-22` (an action takes anything and returns a value), `RR-23`, `RR-24` (an action's truth), `RR-1`,
`RR-11` (a rule's truth), `RR-19` (a rule's code and its label). A rule called with NO argument reads whatever the input is now, a pushed text or the file (Tony, 2026-12-31; `RR-20`,
`incant/pop/bareRuleT`): `StatemenT();` after a push reads the pushed text, and `while StatemenT();` reads until the
text has run out. One thing to watch, pinned as it reads today: a rule called with an argument that has no text, or
with an argument written that came to nothing, refuses by name on the newer grammar and reads false in silence on the
older one (`RR-21`, bareRuleT BLOCK 6).

**16. Try a change to a kant library in a cheat first: a registry of your own, first on the search list, before the first call.**

A **cheat** shadows a library without touching it. The cheat file includes the library, defines a registry (`CheaT`) holding
its own copies of the actions being changed, and the driver searches that registry ahead of the library **before the first
call** of anything that reaches them: a body binds its names at its first call (F-164), so a library body already called
keeps the copy it found then. Each copy says so on every call (a witness line on stderr and a count), and the run prints
the count and **fails by name at 0** -- a run that never reached the cheat has measured the library, not the cheat.

    Start();
    include(utilities);
    registry(fILEs);
    define
        cheatFile File='IncantForms/WorkingOn/cheat';     // ends with bail(), not stop(): stop() ends the includer too
        ;
    include(cheatFile);
    search CheaT Utilities list;                          // before the first show: show draws under the caller's list
    show(firstLight);
    cheatCount();                                         // CHEAT hits 9 -- or CHEAT FAILED, by name, at 0

Inside each copy, first: `cheatHits = cheatHits + 1;  cerr "CHEAT setFrame" argument.taG:;`. Define in the cheat only what
is new; state the library already holds stays defined there, once. Fixtures that measure the change include the cheat and
assert its count.

**The buy:** copy into the library with the witness lines stripped; the code-only diff (`genLadder/codeOnly.py`) between the
cheat, witness lines aside, and the library is empty; drop the include; the same rows read the same. **Keep the cheat as a
template** for the next one.

Example: `IncantForms/WorkingOn/cheat` (the template, copies of `setFrame` and `frameMembers`) and `cheatShow` (its driver).
Rows: G3 (Topics/forms, 2026-11-21) was built this way -- `frameStoreT FS-1` to `FS-11`, `resizeT`, `resizeLightT`, first
against the cheat and, after the buy, unchanged against `incant/utilities`. The control: with the cheat not searched,
`cheatShow` reads `CHEAT hits 0` and `CHEAT FAILED` (measured SEQ 728).

**17. In a define, an entry runs on to its `;`.** Leave the `;` off and the next lines are this entry's parts, not new entries.

    define
        box
            zA="first" height=40
            zB="second" height=41
            zC="third" height=42;
        ;

`box` holds one member, `zA`, and `zA` holds five parts: its height, `zB`, a height, `zC`, a height. Nothing is printed. This
is define as designed (Tony, 2026-12-09), and it is how an entry wraps its attributes over lines on purpose. If a field you
defined cannot be found, look for a missing `;` on the line above it. Measured: `docs/defineMistakesRecon.md`, row 9.

**18. A switch that a file reads once, as it loads, must be set before that file loads. Set later it does nothing and
nothing says so.** A silent one (Tony, 2026-12-14).

    Start();
    kgPassTwo = 0;          the switch first
    include(utilities);     utilities includes kantGrammar, whose foot reads the switch

`kgPassTwo` (pass two of kantGrammar on its own grammar) is read once, by one line at `incant/kantGrammar`'s foot. It ships
as 1 since the flip (Tony, 2026-12-15), so pass two runs unless you say otherwise, and `kgPassTwo = 0;` is the way back.
Written after `include(utilities);` the 0 is too late: the field reads 0 and pass two has already run: no refusal, no
word, exit 0. `kantJit` loads its jitter the
same way, from one line in `incant/utilities`, but a marked body read later with the jitter not loaded refuses by name;
`kgPassTwo` has no such later door. To see which you got: `loadedFiles["kantPassTwo"]` holds the file's mark when it ran.
With the switch on and the file missing, the include ends the run at exit 2 by the engine's could-not-open line (ruled as
built, Tony, 2026-12-14). Measured: `docs/kantGrammarOwnRecon.md`, step 4.

**19. What `if x;` asks: is there a value. On the newer grammar only** (an action marked `newRoad`, and kant's own library).

    dfChild = dpFind(*grup);
    if dfChild;     return dfChild;         // false when dpFind came back with nothing

The rule (Tony, 2026-12-23), the same in `if`, `while`, `do`, `!`, `&&` and `||`, before and after `jitter;`:

- a field standing on its own (declared, a local, an action's answer) is **false when it holds no value and no list**;
- a count or a number is false at zero; the text "0" is true;
- a field with members or attributes is true, value or not;
- a part found in a field (`x["k"]`, an attribute written in a define) is true by being there, value or not (a marker); a part holding 0 is false, and a part that is not there is false;
- a holder is true while it holds something, whatever that is; `*h` asks the thing it holds. A holder that holds nothing is false.

Rows: `truthT`. Three things to watch, pinned as they read: a declared field that was attached to another with `+%`
and holds nothing reads false when found there (it is still the registry's own entry); `x = f();` where f hands back an
EMPTY FIELD leaves x holding that field's name as text, so x reads true (`return;` with nothing is the way to say "not
found"); and on the older grammar none of this holds: there a field is true by being there (frozen until that grammar retires).

**20. A loop puts lastREF back. On the newer grammar only.** After a `for`, a `while` or a `do`, a bare `taG` (or any bare accessor) reads what it read before the loop, however the loop ended (it ran out, a `break`, a `return`, a refusal), and an `@` written inside the loop goes with it; an `@` meant to last is written after the loop. For `do`, "before" is where the `do` starts, so a `++d` written before it has already moved it. (Tony, 2026-12-25. Rows: `loopBackT`. To watch: under `jitter;` a counted `while` or `do` with an `@` inside still leaves the `@` behind, `loopBackJitterT`, pinned as read until the old jit retires; on the older grammar `while` and `do` leave the last member, frozen.)

**21. The current field. On the newer grammar only.** When an action starts, its argument is the current field. `@x;` makes x
current until the next `@` or the next step of a cursor. A loop or a call gives it back (pattern 20). `.part` is the current
field's part: after `@booking;`, `.paid = 1;` writes booking's paid, and a named write between two of them
(`customer.balance = 0;`) does not move it. With no `@` at all, `.paid = 1;` writes the argument's paid. A `.part` the
current field lacks refuses by name, the part and the field, as `booking.part = 1;` does. No command is needed for this;
it is what Tok's `use` was for. Rows: `incant/pop/currentFieldT`.

**22. The left side runs first.** When both sides of an operator are computed, the left runs first, as the line reads: with `next` a counter, `next() - next()` is -1. An assignment (`=`, `:=`, `+=` and that family) works out its right side first, then finds its target and stores: `bag[++i] = i * 100;` stores 0 when i starts at 0. The same on both grammars, before and after `jitter;` (Tony, 2027-01-01). Rows: `incant/pop/twoSidesT` TS-41 to 50.

**23. A print format covers the one item after it.** `print #5d count total;` pads count and leaves total as it would print anyway; `print "n" #5d count;` puts the format beside the item it is for. A format whose letter does not fit the item after it is spent on that item all the same. A shortcut between a format and its item is spacing, not an item. No closing `#s` is needed to stop a padding. (Tony, 2027-01-02.) Rows: `incant/pop/printFormatT` PF-9 to PF-12.

**24. A rule is a name when it is handed to a call.** `parser(myRule);`, `copyOf(myRule);` and `myAction(myRule);` hand the rule itself, whether or not it carries an action. Rows: `incant/pop/ruleArgT`.

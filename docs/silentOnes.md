# The silent ones

DRAFT, 2026-12-17. Things kant does that a newcomer will not guess. All but one let your program run on, and most print nothing:
you get an answer that looks like data. Each one was run; what you see here is what it printed. The measurements behind
the page are in `docs/silentOnesCount.md`.

**The worked case: an argument is the caller's own field.**

    righty = 13;
    testARG(righty += 22);      prints   Argument is: 35
    testARG(righty += 22);      prints   Argument is: 57

You may expect 35 twice. The expression in the parentheses runs first, and `+=` changes `righty` itself, so the second call
starts from 35. Nothing is copied for the call. If you want the same start every time, set it every time (`righty = 13;`
before each call), or work on a copy: `mine = righty; testARG(mine += 22);`.

**1. A sign with nothing after it is dropped.** You meant to type one more thing.

    x = 5 *;        x is 5, and nothing is said
    x = 5 &&;       x is 0
    x = ;           x loses its value

In an action marked `newRoad` you are told: `REFUSED * -- * takes two, it was given one`. Elsewhere, look at the end of the line.

**2. Some properties can only be read.**

    x.taG = "zz";   x keeps its name

You get a line, `.taG has no write case -- the field is unchanged`, and the program goes on as if all were well. A name, a
length and a kind are facts about a field, not places to put something. `x.nexT = 9;` does not say even that much.
Worse: writing to a part that is not there, `x.noSuch = 9;`, ends the program at once with no message.

**3. The same dropped sign, in a print.**

    print y.listLengtH +;       prints 2

It prints the part before the sign. The rule is number 1's.

**4. A switch that is read once must be set before it is read.**

    include(utilities);
    kgPassTwo = 0;              too late: utilities has already read it

The switch really is 0 now, and printing it says so. Nobody looks at it again. Put the switch above the `include`.

**5. Giving a list an empty list does not empty it.**

    matching = runQuery(countryRequest);        79 records
    matching = runQuery(emptyRequest);          the query finds none, and matching still has 79

`=` copies what is there to copy, and an empty answer has nothing. The old members stay, and `matching` now reads as the
word `result`, the empty answer's name. Two ways that work: `clear(matching);` before the `=`, or hold the answer instead of
copying it, `hits := runQuery(emptyRequest);`, and read `*hits.listLengtH`.

**6. A decimal takes the E of the next word.** SEEN 2026-12-22, not ruled, not cured.

    arrow X=10.5 EndPatH;       the attribute arrives named ndPatH
    arrow X=10 EndPatH;         fine
    arrow X=10.5 HomE;          fine

The number reads the E as an exponent's, across the blank, and says nothing. Until it is cured, do not write a decimal
straight before a word that starts with E: put another attribute between them.

**7. An action's empty field, copied, arrives as its name.** SEEN 2026-12-24, not ruled, not cured.

    x = f();            f ends in `return someEmptyField;`
    if x;               true: x holds the text someEmptyField

`=` from an empty field copies the only thing there is, the field's name (item 5's rule, and emptyStaysT's). So `x` has
a value and reads true, on the new road's truth too (truthT row 7b pins it as read). `return;` with nothing is the
spelling that hands back nothing.

**8. A second `++` in one print item takes the value before it.** SEEN 2026-12-30, not ruled, not cured. New road.

    print ++x ++y:;         prints y only (6); x is bumped too (4), and its value is not printed
    print x ++ y:;          the same: y is bumped and printed, x is not printed
    print ++x, ++y:;        fine: 4 6

After a name, a `++` or `--` that has another name after it is built as an operator BETWEEN the two, and the left value is
lost with no word. The old road is no better here (`++x ++y` prints 5 and leaves 5 5). Put a comma and a space between the
two items. `incant/pop/printBumpT` pins it as read (twoBumps).

**9. A form named like a form attribute is lost at its define.** SEEN 2026-12-30, not ruled, not cured.

    register(FORMs);
    define
        fit x=0 y=0 width=200 height=100 down      a form named fit, as gap, width, fill and the rest of the list would be
            aRow height=20;
        ;
    show(fit);          REFUSED show fit -- not in the stash ...

The define says nothing, and FORMs' fit is still the bare attribute, with no members. The first word is show's, and it
points at the stash, not at the name. A plainly named form with the same body shows. It is true of every name on the
list of form attributes (`Topics/forms`, above its `bail();`). Until it is ruled, give a form a name that is not on that
list: `Windows/fit` names its form fitExample, `Windows/cards` names its carded.

**When an answer looks odd, ask these three.** Did the line end with a sign? Is this number a real value, or a field's own
name or the length of a word? Was the thing I set read before I set it?

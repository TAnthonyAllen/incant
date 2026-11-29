# What Is a Range?

**Tony, 2026-11-29, from the first bar visit (2026-11-28). Direction: not ruled, not built.**
Tony's text is verbatim between the two rules. The notes below it are Clay's and Clod's.

---

What Is a Range?
A range in kant is a one-dimensional selection of two or more elements from an existing source. It has three required parts: the source, the first element, and the last element. Both endpoints are included and must identify distinct positions in source order. A single element can be addressed directly as a field. If a buffer has no text left over, there is no range to pass on.

A range can have one of three sources:
- A list of members. The range selects a consecutive stretch of members in list order.
- A field containing a buffer. The range selects a stretch of the buffer, such as the text left over after filling a form field.
- A field containing an array. The range selects a stretch of array elements. This is prospective. Kant does not yet have arrays as a general data type, though a list can have a sorted array for binary search.
The first cut treats a range as a vector. Multidimensional ranges are deferred for reconsideration when we tackle APL arithmetic.
How is a range used?
A range lets you name a selection and use it again. You can iterate over a stretch of list members, pass leftover text to another field, or add one to each number in a selection. A field holding a range should make that fact and its source apparent. The selected data stays in the source.

For arithmetic, the range supplies the elements and the arithmetic works on them as usual. Spelling for reading/writing through a range can wait.
How is a range validated?
When a range is created, kant checks that the source exists and is a supported kind, and that first and last are valid, distinct positions in the right order. When the range is used, kant checks that those positions still describe the intended selection. Changing the value at a selected position leaves the range usable. An edit that shifts the positions, such as inserting text before a saved overflow point, can make it stale. If kant refuses a range, it should identify it and say why.

The way kant records positions and detects stale ranges can wait until implementation.

---

## Subset as an alternative to range (Tony with Chati, 2026-11-29; direction, not ruled, not built)

Tony's text is verbatim between the two rules.

---

Subset as an alternative to range
A subset action would take selected fields from a source list and return an ordinary linked list. Each selected field gets a new GroupItem with its own parent links and shares the original GroupBody, including the field's own groupList. The subset has its own membership and order. Changes to a shared body are visible through both lists. To make it more interesting subset could be a rule that applies a match to select source fields to add to the subset.

The source can be a linked list or an array of GroupItem*. An array lets the action jump directly to a starting position in a large data set. The result is a linked list either way, so today's iterate can walk it as usual. The subset can select consecutive or scattered members and has no ongoing need to refer to the source list.

Chati: leans toward calling it a subset. A range could simply be the consecutive case. The first step would be the subset action, assuming kant's existing body sharing supports it. Defining fields directly into arrays can wait until we have to deal with a big data set.

---

## Notes (Clay and Clod, 2026-11-29; not ruled)

a. **One element in a buffer.** A single list member is a field, so "two or more" holds for lists. One leftover
   character in a buffer is not a field, so the overflow form would meet a third case between a range and nothing
   left. Lean (Clay): a buffer range may be one element long.

b. **Stale differs by source.** A member range can hold its two members themselves, so an insert before it does no
   harm; a buffer range holds positions, so an insert before it does. For implementation, as the text says.

c. **The arithmetic is the lift.** "The range supplies the elements and the arithmetic works as usual" is the same
   mechanism as the matrix recon's lift (`docs/borrowedIdeasRecon.md`, when that part is written). One lift should
   serve both.

d. **The customer.** The overflow form is the one case where a range plainly saves effort: the leftover text needs a
   name to be passed on (Clod). If it stays the only customer, a smaller thing than a general range may do (Clod).
   For lists, `for members` and `iterate` already cover most of it (Clay). Build nothing until the overflow form asks
   for it.

e. **Tony:** a flugelhorn for the orchestra, a field in a range dress; do we need one: leaning yes.

## Notes on subset (Clay, 2026-11-29; not ruled)

f. THE MACHINERY MAY EXIST. A new GroupItem sharing the original's body is what copyOf gives (ruled by design,
   2026-11-25). So a first subset action may be a kant loop of copyOf into a fresh list. NOT MEASURED.
g. A SUBSET CANNOT GO STALE. It owns its membership, so the range's stale check has nothing to do. The price: it does
   not follow the source (a member added to the source later is not in it), and it costs one GroupItem per member.
h. IT DOES NOT COVER THE BUFFER. Characters are not fields, so the overflow form's leftover text still wants its own
   small thing. Subset for lists plus a named leftover for buffers may be all a general range was for.
i. WHAT SHARING THE BODY MEANS, to be defined before a build: a member or attribute added to a subset entry lands in
   the shared body and so shows in the source too; an entry's parent is the subset, not the source (no kant accessor
   says what it is a copy of, SEQ 797 B); copies carry no listeners (seal, copy-no-listeners); a field removed from
   the source lives on in the subset.
j. SUBSET AS A RULE is the same guard as rules on fields (docs/borrowedIdeasRecon.md part C, pour two's guard): one
   mechanism should serve both.
k. Naming (Chati, Clay agrees): subset; a range is its consecutive case.

l. **Clod, 2026-11-29 (not ruled, not measured today).** Three things. (1) A list entry is already made this way:
   addGroup makes an entry as a new GroupItem over the same body (CLAUDE.md, bear-trap 60), so the subset is that
   step repeated; the same entry warns what it costs: a write to the shared body, a flag included (noPrint,
   isHidden), is a write for every list that holds it. (2) With a subset for lists, a range of members needs no
   positions and no stale check, which is most of what the range text leaves "until implementation". (3) The rule
   form is a filtered loop whose selection is kept and named; `for members x in y` with a test already visits the
   same fields, so the gain is using the selection again without walking the source again.

The bar's own record of the range talk is kept in `~/Dropbox/data/theBar` under SAVE THIS (outside every repo).

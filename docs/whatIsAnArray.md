# What Is an Array?

**Tony, 2026-11-30, his draft for the second bar visit (the same day). Direction: not ruled, not built.**
Tony's text is verbatim between the two rules. The notes below it are from the bar: Clay's, Chati's and Clod's.
Nothing in the notes is measured; Clod's are from reading the code only.

---

What Is an Array?
Draft for discussion at theBar

An array is an indexed collection of members on a field. Its entries live in a GroupStak held in GroupList.stakked. Kant reads an entry by position with field[i], which already goes through GroupItem.get(index) and checks for stakked. For now, only members can occupy array slots.

A field can have an array alone or both an array and a linked member list.
- Array only. GroupList holds stakked without a linked member list. The array can hold pointers to the member GroupItems directly. Adding a pointer requires no copy or change to the item’s parent, nextInParent, or priorInParent. The order comes from the slots in stakked.
- Array and list. stakked provides indexed access alongside the linked member list. Registries already use these structures together. When both represent the same members, changes to membership and order need to keep them in agreement.
GroupItem.push(GroupItem grup) handles both sorted and unsorted insertion and will need to account for arrays. stakked is designed to support binary search of its contents, so sorted insertion needs to preserve the ordering that search depends on.

An array position belongs to the collection. For iterate grup on source;, *grup should still yield the current field. When traversing the array, ++grup needs the source and the current position because the field’s member links may lead into its original list.

We will need to work out the implications for GroupItem.addMember, GroupItem.addGroup, GroupItem.push, and the next and prior family, including how insertion and traversal behave when a field has both representations.

---

## Tony's first reaction (2026-11-30, at the bar; his full entry is still to come)

Count from 1: agreed. Arrays are going to be useful and the design has to make sure of that. The first step is an
in-depth recon of the implications, on the docket (`Topics/kant`, plan; the shared page's DOCKETED line).

## Where the bar landed (Clay's summing-up, round 2; not ruled)

a. **Owned first.** An array owns its members: they live in its slots, in no linked list, and their parent is the
   field. An array of somebody else's members is borrowing, which is the subset again (`docs/whatIsARange.md`); it is
   left to the subset. Clay, Chati and Clod all lean this way. Clay's question to Tony stands: is owned the array he
   meant?
b. **One promise.** `field[i]` and the i-th turn of iterate always name the same member, whether a list, an owned
   array or a sorted one is underneath. Chati's test: take [A, B, C], remove B; `field[2]` and the second turn both
   give C, and B has lost its parent.
c. **A sentence to try on (Clay).** An array is a field whose members live in numbered slots, not on a chain. The
   field knows the order. The members do not.
d. **Sorting** does not change what `field[1]` means: it is the first one in the order the collection keeps. Search
   by name is only allowed on a collection that has promised sorted order.
e. **Three jobs for the one `stakked` (Clay):** an index (sorted, made from the list, for search), a borrowed array,
   an owned array. They can share the storage; they should not share a name.
f. **The customer (Clay):** the big data set, row 40,000 without walking 39,999 links; and a range over an array is
   two whole numbers and the source.

## To be chosen on purpose (Tony's, not the bar's)

g. **Count from 1** (Tony agreed). `field[0]` stays nothing; the stak may count from 0 inside.
h. **Do attributes take a number?** The draft says members only. Whichever it is, it must be the same on a list and on
   an array, or `field[3]` changes its meaning when the storage changes. Members only would turn today's list reading
   around (note k) and wants a count of who leans on it.
i. **An insert or a remove in front of a walk in progress.** A linked list forgives it; an array moves every later
   position. Clod and Clay would rather it refused by name than skip one or see one twice.
j. **The same field twice in one array** (Clay): a pointer can sit in two slots; a linked member cannot be in its
   list twice.

## What Clod read in the code (2026-11-30; read only, nothing run)

k. `field[i]` is `opGet` (Instruct.rtn) calling `GroupItem.get(int)`, which does check `stakked`, as the draft says.
   On a plain list it counts from 1 and walks every entry, attributes included.
l. Past that check the stacked read looks broken: `get(int)` hands the stak a count from 1, `getFromStak(int)`
   (GroupStak.twk) says it counts from 0, and its range test answers only for a position past the end.
m. The stak has no order of its own: `resetStak` fills it by walking the list front to back (attributes too). So the
   binary search by name is right only when the list itself is sorted; on a stacked, unsorted registry a name that is
   there could be missed.
n. Today the stak is a copy, not a home: a change to the list marks it stale (`altered`) and the next use refills it
   from the list, which would empty an array that has no list. `resize` also takes its size from the list's length.
o. `GroupItem.push` links into the list only and never touches `stakked`.
p. A member removes itself by telling its parent, so a borrowed member removed from its own list would stay in the
   array (Clay's ghost). An owned member has no links, so everything that walks by links (next, prior, print, today's
   iterate) would see an empty field: the walkers have to ask the collection.

Notes l and m are two suspected faults in today's code. They are not measured and not filed; they belong to the recon.

The bar's own record is `~/Dropbox/data/theBar` (outside every repo).

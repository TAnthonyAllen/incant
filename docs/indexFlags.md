# Has BitMAP found another job?

*Haps and Chati · Draft for Clay and Clod · 2 January 2027*

Haps kept BitMAP around after the old GUI’s sheet put it to good use. Here’s a customer for it in kant.

    sisters isQuery Taylor Paige Haleigh;

Grandpa has already asked for the twins. Now he wants all three girls. Why go looking through the same picture’s list for Taylor and Paige again?

## What we pay for today

In `incant/query`, `queryBuild` already compiles a chain of `queryLeaf` calls and stops at the first failure. Each leaf starts another walk through the candidate’s children. A picture with all three names can cost three walks. A picture missing Taylor costs just one, but that walk goes to the end. The next query starts over.

Suppose the People registry gives Taylor, Paige and Haleigh positions 1, 2 and 3. A picture of the twins has bits 1 and 2 set. The query wants 1, 2 and 3. One call to `contains` settles it. We still visit each picture. We save the repeated walks inside it. The author writes exactly the query above.

## Let any indexed registry supply the vocabulary

`GroupFields` can use a field’s value as an index. A People entry may already hold a portrait and a queryWords entry a definition. Neither should have to surrender its value to get a number.

We have a start. The `index` command sets `isIndexed`, and the indexed bin path in `GroupItem.addGroup` assigns `group.count = listLength`. Haps suggests restoring a separate index on GroupItem. That puts the number on the entry in its parent, where two entries can share a GroupBody and still have different numbers. Measure the cost across all GroupItems before buying it. For the trial a fixed table of names and numbers will do.

Start at 1. Give each new entry a fresh number. Sorting the registry mustn’t renumber it. Never compare maps from different vocabularies. Bit 3 in People says nothing about bit 3 in queryWords.

## Give indexFlags a little lefty

Ask for a field’s map in a particular vocabulary. The first request walks the field, sets the bits it recognizes and keeps the resulting BitMAP as field data. Ask again and here’s your sign. An empty map is a completed answer. No map means there’s work to do.

Keep the map with the list it describes, or otherwise make sure every sharer sees an invalidation. Keep it out of the list being indexed. Adding, removing or renaming a child makes the old answer suspect. So does adding a name to the vocabulary that the picture already carries. Discard a stale map and rebuild on demand. Changing a value alone needn’t disturb a presence bit. A present zero is still present.

Can kant do the walk and leave only map creation, setting a bit and testing bits to Tok? That’s the first question for the trial. Leave C++ flags alone.

## Try it without touching the working query

Use the search list cheat in `IncantForms/WorkingOn/cheatQueryShow`. Run the ordinary query, put the experimental runQuery first, then put Utilities back. Make the mask once per request from the current terms, skipping the isQuery mark. The existing compiled body is reusable by term count. A mask depends on the actual names.

- For plain presence terms covered by the index, the map can answer the question.
- For a term such as `captureYear=2014`, a missing bit can rule a picture out. A set bit still leaves the year to check. Let the existing query do that work. Never infer absence for an unindexed name.
- One catch in today’s code: `queryLeaf` looks through children, including members. An attribute-only map could wrongly reject a record with a matching member. Start with flat attribute records. For other shapes, use the ordinary query until the two agree.

## Two repairs before trusting the answers

The scratch probe in `outputs/mapTrial/probe.cpp` passed all 4,096 single-bit pairs in positions 1–64. Both the installed library and a fresh build from Groups/Maps gave these wrong answers.

| Field bits | Question | Got | Want |
|---|---|---|---|
| 65 | Contains all of {1}? | Yes | No |
| 65 | Overlaps {1, 129}? | Yes | No |

Check segment offsets in `contains` and `ands`. One call can visit several segments. Until those cases pass, confine the timing trial to one segment. Skip the bitmap test entirely when no query terms are indexed.

## What would buy it?

Compare the actual matching records and their order, including a query on the previous result. Change one shared record and ask again. Check a repeated name, a present zero, an empty map, a new vocabulary entry and a different query with the same number of terms.

Then measure one query cold and repeated queries warm, on short and long records. Count child visits, maps built and reused, elapsed time and extra storage. Include the cost of building the index. Tell us how many queries it takes to come out ahead, if ever. A single search on a short list may be cheaper today.

If it earns its keep, `findFormat` is waiting in line. A map already in hand can say immediately that there’s no format. Building a map for every field just to ask that once could make the common case slower.

The decision for now is small. Is it worth giving the existing query a rival for one morning?

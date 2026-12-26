# kant for C++ writers

*Chati’s draft · A walk through `runQuery`*

When Haps asked me to clean up `runQuery`, I gave the variables better names and kept building fields one at a time. I knew how to do that in C++. I’d missed the fact that kant had already made some of those fields for me.

Here’s the request from `cheatQueryShow`. We want the songs Ella sings.

```kant
byElla isQuery Artist="Ella";
request query:=byElla source:=songs;
```

Follow one field, `query`, from the request into the record that the compiled query uses. At each step ask **which field do I need, and what does it hold?**

## 1. Bring the request fields into scope

| Looking up each field | Bringing both into scope |
|---|---|
| `rqR := argument;`<br>`rqQh := *rqR["query"];`<br>`rqSh := *rqR["source"];` | `:argument query source;` |

**What I forgot** was that a scope expression can give me local names for fields of the argument. I know their names when I write the action. I can say them once.

Now `query` gets me to the request’s field named `query`. That field in turn holds `byElla`. The distinction matters. I still check `query.isGrouP` and `source.isGrouP` before using them, just as the original does.

Why the plain colon? Try `=:argument query source;` in a scratch copy. The interpreter warns that these fields hold groups and tells you to use `:`.

## 2. Remember that a group is a value

| My first pass | Using value assignment |
|---|---|
| `terms := **query;`<br>`records := **source;` | `terms = *query;`<br>`records = *source;` |

**What I forgot** was what `=` already does. Given `A := B;`, the value held by `A` is the group `B`. Write `C = A;` and `C` now holds `B` too.

Read `terms = *query;` from the right. The star gets us to the request’s `query` field. Its value is `byElla`. Ordinary assignment gives that value to `terms`. The next line of interest is `querySigns(*terms);` because the checker wants the query itself.

Try applying the same idea to `*callRecord.q := *terms;` before reading on.

## 3. Use the local field you already have

| Making a field by hand | Naming the field in the action |
|---|---|
| `rqCq := new("q");`<br>`*rqCall +% *rqCq;`<br>`*rqCall.q := *rqQ;` | `*callRecord +% q = terms;` |

**What I forgot** was that naming a fresh field in an action already gives me a local field. Here `q` is that field. The assignment gives it the value held by `terms`. The `+%` adds it as an attribute of the call record.

Here is the whole record. Notice the one field we can’t fill in yet.

```kant
bodyName = string $"queryBody" sizeOfQuery$;
callRecord := new("queryCall");
*callRecord +% q = terms;
*callRecord +% at;
*callRecord +% i = 0;
*callRecord +% n = sizeOfQuery;
*callRecord +% key = bodyName;
```

We don’t know which song we’re testing until we get into the loop. When we do, the local `at` **is the field we added to the record**. The same goes for `i`, the term counter. Watch what that buys us on every candidate.

| Going back through the record | Using the same fields by name |
|---|---|
| `*callRecord.at = grup;`<br>`*callRecord.i = 0;` | `at = grup;`<br>`i = 0;` |

The compiled body sees the new song and the reset counter when we call `*matches(*callRecord)`. There’s no second copy to keep up to date.

## 4. Give the operator a list

**What I forgot** was to ask whether the operator can already take several operands. On the new road, look for `eachOperand` in `incant/setup`. Both `+%` and `+/` have it. Here’s how `cheatQuery` now builds the same record.

```kant
callRecord := new("queryCall");
*callRecord +% q = terms,
               at,
               i = 0,
               n = sizeOfQuery,
               key = bodyName;
```

The commas are optional. I keep them here so you can see where each assignment ends. The grammar builds a chain of ordinary operations. The fields arrive in the order written, but **the assignments run from right to left** in the version tested on December 19, 2026. That’s fine here. None of the five values depends on another assignment in the list.

Try predicting the result of this one.

```kant
aa = 90;
bb = 80;
*rec +% aa = 1, bb = aa + 1, cc = bb + 1;
```

With `rec` holding a fresh group, I got `1 91 81`. The assignment to `cc` read the old `bb`, and the assignment to `bb` read the old `aa`. Removing the commas made no difference. When a later calculation needs an earlier result, keep separate statements.

```kant
*rec +% aa = 1;
*rec +% bb = aa + 1;
*rec +% cc = bb + 1;
```

That gave me `1 2 3`.

## A star worth keeping

I tried changing `return *answer;` to `return answer;`. All eight calls in `queryLadder` still gave the expected output. Even the right song names printed. Had I proved the two returns equivalent?

In a scratch copy of `cheatQueryShow`, put this line at the beginning of `showHits`, before the loop.

```kant
print argument.taG argument.listLengtH argument.isGrouP:;
```

Pass the result straight to the action with `showHits(runQuery(request));`. That lets the receiving action tell us exactly what arrived, before any assignment in the driver.

| Return in the experimental action | Tag | Members | Holds a group |
|---|---|---:|---:|
| `return *answer;` | result | 2 | 0 |
| `return answer;` | answer | 0 | 1 |

The caller asked for the result. Keep the star.

## Try the comparison

From Groups, run

```sh
incant IncantForms/WorkingOn/cheatQueryShow
```

The driver changes the search order to run the original, the rewrite, then the original again. Look for `first` and `third` in all three runs and `CHEAT hits 1` for the whole exercise. The witness matters. Without it we might simply have run the original three times.

For the next action you write, try the review Haps gave mine. Where did you look up a field whose name you already knew? Where did you unpack a group only to put it into another holder? Where did you manufacture a field you could have named? Then check what the caller actually receives.

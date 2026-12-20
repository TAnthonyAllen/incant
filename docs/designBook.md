# THE DESIGN BOOK

First cut, 2026-12-20, drafted by Clay for Tony's mark-up. Nothing here is ruled.

## How this book works

This book says what kant is and why. It is rewritten as we go, not added to; git keeps what it used to say.

- **It is not a record.** Recons, rulings and seals stay where they are (`docs/`, the topic files, the commits). The
  book cites them and does not copy them.
- **It is not a how-to.** How to write kant belongs to `docs/kantPatterns.md` and the Skill. The book stays on why.
- **A chapter is about a page**, in this shape: what the thing is; why; how, from altitude; which chapters it leans
  on; what is unsettled; a few lines of kant we would want to write.
- **Each chapter shows its state:** sketch, argued, ruled, built. Work goes to the docket only from a ruled chapter.
- **One editor.** Clay rewrites. Tony rules. Clod reads the code and says what is there today. Chati reads as a fresh
  writer and says where he trips. Their turns come in through theBar.
- **One chapter is rewritten per design turn.** Others may be open at the same time.
- **Design fits around the docket** (Tony, 2026-12-20: "yes"):
  1. The design turn has an end. Clay calls it, and the docket starts.
  2. Once Clod has a go, a design thought goes to this book or to the docket, never into his order.
  3. While Clod works, design talk is welcome. The waits on Clod are the design slot.

## Contents

| # | chapter | state |
|---|---|---|
| 1 | What kant is for | sketch (below) |
| 2 | Content, surface, style: print, typesetting, drawing, forms and styles as one thing | sketch (opening given in chat, 2026-12-20; not yet written here) |
| 3 | A word and a list of expressions, with forms, drawing, typesetting and print as vocabularies over it and not grammars of their own: the Forth template | proposed (Tony, 2026-12-20: "I really like" it) |
| 4 | Truth is in the running: the fleet, refusals by name | proposed |
| 5 | The AI as a writer of kant: the Skill, the fresh reader | proposed |
| 6 | One road: every kant line is read by kantGrammar, and `incant/grammar` retires | a goal (Tony, 2026-12-20: "I heartily agree"); its read-only census is docketed |

Chapters 3 to 5 began as the editor's guesses at what comes next. Tony may strike or replace them.

## 1. What kant is for

**State: sketch.**

**What it is.** Kant is a little language. Tony's description: C++, Python, Scheme and Lisp went into a blender, to
get the best of each for a human writer. With an AI in the kitchen, Forth and PostScript go in as well.

**Why.** The way the work is done has changed. Tony says what he wants and an AI does it. Kant is meant to be the
enabler for the "you do it" part. That asks two things of the language:

- an AI can pick it up quickly, from a short Skill and a few examples;
- what the AI writes runs at once, so the language is built for fast jitting.

It still has to read well to a person, because a person judges whether the result is what was wanted.

**How, from altitude.**

- Forth and PostScript pull the grammar toward expressions, and let operators reach into what are now rules (`if`,
  `for`). Chapter 3.
- The little languages (drawing, forms, typesetting, and print, which takes a list of expressions and prints them)
  are aspects of one thing kant has not designed yet. Chapter 2.
- Kant does not prove a program before it runs. Its truth is what a line does when run, pinned by rows, and a
  refusal by name in place of silence. Chapter 4.

**Leans on.** Every other chapter leans on this one.

**Unsettled.**

- Which of kant's ingredients are the flavor the soup should bring out. The editor's candidates, for Tony to
  correct: a group is a value; a field named in an action is already a local; scope taken straight from the
  argument; grammar and rules as part of the language; attributes; refusal by name.
- Who the reader is when the writer is an AI: the person who asked, another AI, or both.
- How little a language can be and still carry forms, typesetting and its own grammar.

**Kant we would want to write.** Both are from Chati's runQuery rewrite (theBar, 2026-12-19 morning):

        :argument query source;

        *callRecord +% q = terms, at, i = 0,
                       n = sizeOfQuery, key = bodyName;

The first replaced three lines of C++-minded kant. The second reads close to a definition.

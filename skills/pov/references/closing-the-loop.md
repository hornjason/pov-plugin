---
doc-type: reference
status: active
owner: jason
updated: 2026-12-02
---

# Closing the loop: the long-form POV

The method behind the long-form POV in SKILL.md ("Long-form POV: closing-the-loop decks").
It was developed on two real partner engagements, written up here without the
names. Where the one-page POV argues one convergence thesis on one page for an
email, the long-form POV argues a loop across ten or so slides, in two decks: an internal one
for the account team and an external one for the account.

Use it when the argument has more than one party in it (a partner, a
co-seller, an ISV embedding Red Hat), or more moving parts than a page holds.
For a single customer with two or three initiatives, the one-pager is still
the better tool.

## The thesis is a gap in their own published position

Find the place where what the account **says** (its launches, its public
promises, its own service pages, its partner roster) and what it **has** no
longer meet. Then state that gap in one line.

> The promise got bigger and the foundation got thinner.

That is the shape. A vendor promises customers something that depends on a
layer nobody owns; a coalition finds problems at machine speed and has no one
to fix half of them; a certified path and a shipping path quietly diverged.

Say the through-line once, early. Repeat it when the conversation drifts.

**Quote them, do not characterise them.** The strongest slide in the format
puts the account's own published words next to the gap. "Their service page
lists remediation as '…code-level fixes'" does more work than any adjective.

## The spine: one loop, about ten slides

Every deck in this format follows one spine. The template has a layout for
each step (`templates/deck.html.tmpl`).

| # | Slide | Its one job | Template layout |
|---|---|---|---|
| 1 | Title | The thesis title and two lines that state the gap | TITLE |
| 2 | The problem in one slide | Two halves of the problem: one has an owner, one does not. Their own words in the callout | THE PROBLEM IN ONE SLIDE |
| 3 | Where everything sits | The layers, who owns each, and that Red Hat collides with none of them | WHERE EVERYTHING SITS |
| 4 | What we bring | Four cards, then proof with numbers | WHAT WE BRING |
| 5 | How it works | The mechanism as a flow, with the honest caveat | HOW IT WORKS |
| 6 | The connection already exists | Published evidence the two sides already touch | THE CONNECTION THAT ALREADY EXISTS |
| 7 | A connection, not a new build | What runs today, then what we propose; nothing has to be invented | A CONNECTION, NOT A NEW BUILD |
| 8 | The ask | One new step inside a process they already run | THE ASK |
| 9 | Commercially | Who transacts what, on whose paper. Nobody gives up revenue | COMMERCIALLY |
| 10 | Start with a test | A cheap experiment that produces one number in weeks | START WITH A TEST |

Internal decks add, where they help: **questions we need answered in the room**
and **what we do not know** (QUESTIONS layout), a **who owns what** or
vocabulary table (WHO OWNS WHAT layout), and the commercial reality from the
account team's own systems.

### The ask is one step, not a motion

The ask slide names a process the account already runs and inserts one step
into it. "That is the whole ask" is the callout. A proposal that needs a new
motion, a new contract shape and a new team is a proposal that waits a year.

### Start with a grade, not a pitch

Do not open with a go-to-market proposal. Open with an experiment that is
cheap, rides something they already have, fails cheap, and produces **one
number**. Name what it measures, what each side has to supply, and what each
outcome means:

> If coverage is high, the next conversation has earned its credibility. If it
> is low, we have learned exactly why, in weeks rather than after a year.

### Sell-to or sell-with, when a partner is involved

Say which one the deck argues. Sell-with means Red Hat supports the partner's
engagements and is paid nothing on the motion itself. Sell-to means the
partner buys from Red Hat (embeds, resells, OEMs) and the revenue scales with
the partner's install base. Compare a compressed margin against the right
alternative, which is usually no transaction at all on Red Hat paper.

## The claims ledger comes first

Write `CLAIMS-LEDGER.md` **before** any slide. Every factual assertion the
decks will make goes in it, with a status and its source.

| Status | Meaning | Internal deck | External deck |
|---|---|---|---|
| ✅ CONFIRMED | verbatim quote plus URL, or a raw API or document response | statement | statement |
| ⚠️ UNVERIFIED | cannot source it; may still be true | a question, or "typically" | **cut** |
| ❌ WRONG | contradicted by a source | fix or cut | fix or cut |
| 🚧 OPEN | still being chased | a question | cut |

**The verification standard is a primary source.** A research summary does
not count: a claim taken from a summary line once went onto a slide and was
wrong in two directions.

Group claims by risk:

- **Tier 1, claims about the account.** These fail loudly in the room. Highest bar.
- **Tier 2, claims about third parties.**
- **Tier 3, claims about Red Hat's own products.** The account team confirms these.

The standing rule: **if it is not ✅ in the ledger, it is a question on the
slide, not a statement.** Assertions become questions, "is" becomes
"typically", and anything nobody measured says so.

Mark every claim that comes from the account team's own systems (opportunity
values, support cases, maturity scores, contacts) as **internal-only**. They
can make the internal deck; they never reach the external one.

## Find the sentence that would lose the room

Before building, write down the obvious headline that is **wrong**, the one
the account would correct on slide one, and the accurate version that
replaces it. The accurate version is usually stronger. Put both in the
narrative so nobody says the wrong one in the meeting.

## Two decks, one spine

| | Internal | External |
|---|---|---|
| Audience | the account team only | the account |
| Direction | retrospective, forensic: here is the gap and the evidence | forward-looking: the same loop, with the evidence of the gap removed |
| Claims | ✅ as statements; the rest as questions | ✅ only |
| Carries | commercial data, support history, what we do not know, open questions | public sources only |
| Marked | classification line on the title, `RED HAT INTERNAL` on every slide | nothing |

**Both decks carry the same loop.** The external deck is not a different
argument. It is the same spine with the evidence of the gap taken out.

**The external deck is not a redacted internal deck.** Everything
load-bearing internally is either commercial or reads as an audit of the
account's own artifacts, and all of it is cut. The external deck argues the
same mechanism from the other direction: the questions the account's own
buyers are about to ask, which one is structurally hard, and how Red Hat
answers it.

Write down what was cut from the external version and why, in the narrative.
A cut nobody recorded is a cut somebody restores.

**Anti-pattern recorded from a real draft:** replacing the loop with a
consultative "four questions" pitch in the external deck. That was wrong; the
questions became supporting slides and the loop stayed the spine.

## The narrative companion

`NARRATIVE.md` is what the account team reads before the meeting:

1. The through-line, in one bold sentence.
2. What changed at the account this year, and why the account plan missed it.
3. The commercial reality (internal).
4. The gap, measured.
5. The sentence that would lose the room, and what to say instead.
6. Does Red Hat compete with any of this?
7. The loop.
8. Where our offering does not quite fit yet. Say it before they do.
9. The ask.
10. Where to start: the test, what it measures, what each side supplies.
11. Open questions to resolve before pitching.
12. What was cut from the external deck, and why.

## Words to avoid

Unverified superlatives lose rooms: "almost nobody can answer", "no competitor
has one", "twenty years of", "hundreds of transitive dependencies". If the
ledger does not hold the number, the slide does not say it.

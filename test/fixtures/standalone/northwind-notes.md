---
doc-type: reference
status: active
updated: 2026-12-02
---

# Account notes: Northwind Logistics

**Fictional.** Northwind Logistics does not exist. Every name, number, date and
initiative below is invented so `scripts/sandbox.sh` has material to run on.
If web research finds a real company with a similar name, it is a different
company: use nothing about it, and record that research added nothing.

## Who they are

Mid-market freight brokerage, about 2,400 employees, headquartered in
Columbus, Ohio. Grew by acquiring a West Coast carrier network in early 2026,
which left them with two data centers that share no tooling.

## What we want to argue

Their three initiatives are one platform decision, not three projects. The
acquisition created two incompatible environments, the driver-app rewrite is
blocked by that incompatibility, and the routing model needs the capacity that
consolidating frees up.

## Initiatives, by their own names

- **Project Lantern**: consolidate the two regional data centers into one by
  the end of Q2 2027. Owned by infrastructure. Started March 2026.
- **Driver app rewrite** (no code name): the mobile app drivers use for load
  acceptance. Stalled since August 2026 because test and production do not
  match across the two environments.
- **Routing model**: the board asked for a machine-learning model in dispatch
  routing by Q3 2027. Owned by data science, who have no GPU capacity today.

## Signals, with dates

- 2026-03-12: press release announcing the carrier acquisition closed.
- 2026-08-05: Q2 earnings call. The CFO said Lantern is "the year's biggest IT
  cost line" and that the routing model is a board priority.
- 2026-10-20: job posting for a "Platform Engineer, hybrid infrastructure"
  that lists containers and infrastructure automation as requirements.
- 2026-11-14: VP Infrastructure spoke at a regional logistics tech meetup about
  "running two of everything" since the acquisition.

## People to write to

- **Dana Reyes**, VP Infrastructure. Owns Lantern. Cares about cost and the
  Q2 2027 date.
- **Priya Raghunathan**, Director of Platform Engineering. Owns the
  environments the driver app is stuck on.

## Sender

Dana Okonkwo, Account Solution Architect. Writes short, plain emails and
signs off with a first name only.

## What we already know from talking to them

- They run RHEL in the original data center. The acquired one is a mix of
  another Linux distribution and Windows servers.
- Two infrastructure teams, one per site, with separate change processes.
- The data science team prototypes on laptops and a single shared server.
- They have not evaluated a container platform. They have looked at
  configuration management, informally.

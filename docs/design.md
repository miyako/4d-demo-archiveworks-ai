# Meridian Museum · design record

The registrar needs a unique accession and a single answer to “where now?”; the
collections manager must reconstruct who moved it. A conservator needs to
distinguish work performed from fitness to travel. The loans coordinator needs
evidence at dispatch and return, and the technician needs yesterday's exposed
objects even if the shelf is empty today.

## Domain before screens

One Place (room / cabinet / shelf / mount or named off-site custodian) houses
many Works. One required place key, never a parallel off-site flag. Each Work
has many Moves (from/to Place, operator, instant); custody changes and history
commit together. Reading describes a point or a completed interval at a Place.
Exposure joins it to every affected Work and freezes the offending limits.
For an interval, combine current occupants with all works that left after
its start. Rewind each candidate's movement history from the current Place,
descending by movement second then ID. Intersect stays with the half-open
reading interval, stopping at the first positive overlap. A stay ending at
the start or beginning at the end contributes nothing. Repeated visits produce
one exposure. Registration bounds the earliest valid stay.

A Work has many immutable Assessments, treatment events and loan events.
Order by append sequence, not ambiguous same-second timestamps. Proposal,
approval, intervention and amendment are distinct facts. A serious assessment
places a hold; work alone cannot release it. Require a subsequent clear
assessment and named Officer authorisation before display or lending. One active
loan per object: request, evidence, approval, dispatch, receipt and checked
return. Recheck safety at dispatch. Amounts are positive museum-currency
values, not ledger postings. Each Issue belongs to one Work; freeze its
printable lines at issuance so future edits cannot rewrite a condition
report, history or packing list. A correction copies the original frozen
lines, adds the signed amendment and links the new Issue to its predecessor.

## Two directions

```
A / floor atlas                 B / accession desk
┌──────────────┬─────────┐      ┌────────────────────────────────────┐
│ vault  lab   │ sensors │      │ collection · holds · loans · risks │
│   room grid  │ alerts  │      ├──────────────┬─────────────────────┤
│  display     │ custody │      │ search       │ selected accession  │
├──────────────┴─────────┤      │ result rows  │ evidence + timeline │
│ time slider            │      │              │ next actions        │
└────────────────────────┘      └──────────────┴─────────────────────┘
```

Choose B. It retains object identity through the most dangerous handoff,
from treatment to loan, and works equally well off site. Use an ink and
mineral palette, editorial headings and compact accession labels. Counts
are entry points into the working set, not ornamental analytics.

## Architecture

Native 4D 21.3 project, single desktop writer. ORDA owns relational identity;
a command service validates and commits facts in a transaction. Forms pass
values, not mutable record buffers. Independent adapters own HTTP enrichment,
preference files and native print forms. Seed only an empty database. Run
destructive-path acceptance in an isolated disposable database, then start a
second process against the same file to check durability. Astro is a separate
publication, never needed to operate the desk.

# ArchiveWorks · Meridian Museum

**Can this vessel travel?** A native 4D collections desk connects condition, treatment, custody, climate and lending. A proposed loan can stay on the books while the object remains under a conservation hold.

[Illustrated brochure](site/public/ArchiveWorks.pdf) · [Exhibition preview](evidence/exhibition.png) · [Design and architecture](docs/design.md) · [Business brief](BRIEF.md)

![Actual 4D collection desk showing the blocked loan](site/public/desk.png)

## Run the museum

Open [ArchiveWorks](Project/ArchiveWorks.4DProject) with 4D Desktop 21.3 LTS on macOS. Create a **new** local data file, then run the application if 4D opens in Design mode. From Design mode you can also execute `OpenDesk`. No plugins, web server or Node installation are needed for the museum. Use a display with at least 1140 × 734 points of working space.

An empty data file receives 120 works, six places, 18 loans (including five completed journeys), inspections and an environmental incident. Identities and cases are deterministic; audit times and inspection freshness use the local clock. Reopening an existing file skips seeding. To start over, use another fresh data file rather than deleting your collection.

### Try the blocked loan

1. Choose **Guide** and enter the responsible person's name at lower right. **Approve** MM-1001. Despite facility, insurance and packing evidence, the vessel cannot travel. Try **Move** to place 4: display is blocked too.
2. **Propose** the $460 repair, **Authorise**, then **Treat**. Accept the example values for this exercise. **Release** must still fail.
3. **Assess** at severity 1 with a clear recommendation. **Release** as **A. Mori** (the seeded officer for both **Authorise** and **Release**), then **Approve**. Repeat approval to see duplicate prevention.
4. **Condition**, **History** and **Packing** issue PDFs in Documents. **Amend** adds a treatment correction. **Correct issue** takes a report number and correction, links a new edition to the original, and prints it. **Reprint** retrieves the frozen original by numeric ID.
5. **Dispatch** to place 5, **Receive**, then attempt **Return**. A new **Assess** after receipt is required. Return the vessel, close and reopen the same data file, and search for MM-1001.

Sample native output: [Condition](site/public/Condition-1.pdf) · [History](site/public/History-2.pdf) · [Packing checklist](site/public/Packing-3.pdf) · [Amended condition](site/public/Condition-4.pdf).

### Other operations

- **Register** an accession with title, creator, medium, dimensions, provenance, rights, handling, location and environmental bands. Check **Places** for numeric destination IDs. **Move** records both endpoints, timestamp and responsible person.
- **Request** starts a loan; **Evidence** records an approved facility reference, positive USD insurance, courier and packing instructions. Approval and dispatch require a clear inspection no more than 90 days old. For an incoming test, register a new work at place 5 (East Bay Museum), **Request** incoming, record **Evidence**, **Assess**, **Approve**, **Dispatch** to Studio (2), **Receive**, **Assess** and **Return**. Outgoing loans reverse the route. The off-site endpoint must match the partner.
- **Reading** records a point by default. For an excursion, select a work at the affected place and set `durationSeconds` and `endedSecondsAgo` (e.g. 900 and 60 for a 15-minute incident ending a minute ago). **Exposure** includes objects present during any part of that interval, even if moved away before entry. Arrival at the end and departure at the start do not count. Repeated visits count once. **Weather** retrieves outside conditions, never substitutes them for indoor measurements.
- Combine Collection, Holds, Loans or Exposure with a search term (title, accession, creator, material, room or cabinet). Clear the term to broaden results. **Save view** sets the next landing filter; **Recall view** restores it. **Theme** toggles ivory/slate and **Accent** switches teal/copper. Preferences live in the OS user's preferences folder, not the collection.

![Actual 4D exposure results, dark appearance](site/public/dark.png)

## Data and integrity

[Catalog](Project/Sources/catalog.4DCatalog) · [Field definitions and generator](scripts/schema.py) · [ORDA classes](Project/Sources/Classes)

All twelve tables have auto-sequenced integer primary keys. Foreign keys are indexed and reject deletion of referenced parents. Work has a unique accession and one required Place. Relocation links Work to two Places. Assessment belongs to Work. Treatment points to a baseline Assessment; Intervention references Treatment and the relevant Assessment. Officer lists permitted conservation signatories. Reading belongs to Place and Exposure joins Reading to Work with historical limits. Loan links Work and home Place; LoanEvent records stage changes. Issue stores numbered, versioned print lines per Work and an optional reference to the corrected Issue. The line snapshot intentionally preserves the exact issued content rather than rebuilding it from current data.

`Care` wraps commands in data-store transactions. `WorkEntity` supplies threshold and freshness rules; `Work` queries persisted selections. `Registry` renders frozen data with the Sheet print form. The native desk uses a list box and contextual dialogs; the Astro page is independent. Regenerate forms with `python3 scripts/forms.py`. Treat catalog identifiers as persistent: do not reorder schema entries on existing databases.

**External data:** [Open-Meteo](https://open-meteo.com/) current temperature and relative humidity at 35.71, 139.77 (Tokyo), via `4D.HTTPRequest` with a five-second timeout. The adapter checks numeric ranges, caches the source, retrieval time and label for 15 minutes in user preferences and labels offline reuse. Only public coordinates are sent. [Recorded response label](evidence/weather.txt). Weather data: [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/).

## Verification

Run `bash scripts/verify.sh` on macOS with 4D Desktop and tool4d in `/Applications/4D 21.3 LTS (100719)` (override `FOURD_HOME`), `jq`, `sips`, Poppler and an interactive desktop. This generates disposable `.probe` data, refreshes evidence and launches 4D for captures. Do not run the acceptance entry point against working data.

| Check | Recorded result |
|---|---|
| Native `Compile project()` | [Success, zero diagnostics](build.json) |
| Fresh tool4d run | [53 assertions](evidence/acceptance.json), including interval boundaries, both loan directions, officer checks, rollback and immutable editions |
| Second tool4d process | [120 works, Studio, returned loan, four issues](evidence/restart.json) |
| Full desktop runtime | Two `FORM SCREENSHOT` captures above; not a mock or a mouse-click automation test |
| Astro / Chrome | Built locally; tested 390, 768 and 1440 px, both screenshots and all five PDF links |

### Exhibition

With Node 24+ and Chrome: `cd site && npm ci && npm run build && npm run preview`. For responsive checks and brochure regeneration run `CHECK_BROCHURE=1 npm run proof && npm run build` after the first build. The [Pages workflow](.github/workflows/pages.yml) builds on PRs and deploys only on pushes to `main`. **Publication pending merge**; [configured target](https://miyako.github.io/4d-demo-archiveworks-ai/) is not a verified deployment of this revision.

### Limits

Single desktop writer. The officer roster restricts signatories but does not authenticate the person typing the name. Approved facility references are attestations. Append-only history is enforced by the application, not against direct developer writes. One object per loan; no batch manifests or sensor imports. Retrospective windows use local seconds, constant readings and the object's configured limits; use a fresh file because older prototype data lacks numeric movement times. Attachments are references, not embedded images. Locations are seeded; no location editor. Search saves one view. The example uses fixed USD estimates and a 90-day policy. Long free-text print layouts, Windows printing, live operator input and system appearance following are not certified. Back up working data separately; this demo does not configure journaling.

### Work accounting

| Task start → cutoff (JST, 2027-01-01) | Elapsed | Input | Output | Total |
|---|---:|---:|---:|---:|
| 14:57:48 → 15:30:27 | 32 min 39 s | 7,477,575 | 45,287 | 7,522,862 |

Local daily-work-report accounting: 101 usage events across coordinator and implementation sessions, including 859,554 setup tokens before the 15:17:04 task relay and 6,663,308 from the relay onward. Input includes cache reads and writes; no separate subagent or cache addition. **Estimated active work: 14 min 43 s**; estimated waiting: 17 min 56 s (combined event gaps longer than 60 seconds). Wall time counts overlapping sessions once. Excludes final accounting edit, commit and handoff after cutoff.
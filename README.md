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
3. **Assess** at severity 1 with a clear recommendation. **Release** under your name, then **Approve**. Repeat approval to see duplicate prevention.
4. **Condition**, **History** and **Packing** issue PDFs in Documents. **Amend** appends a correction; issue a new edition, or **Reprint** the old issue by its numeric ID.
5. **Dispatch** to place 5, **Receive**, then attempt **Return**. A new **Assess** after receipt is required. Return the vessel, close and reopen the same data file, and search for MM-1001.

Sample native output: [Condition](site/public/Condition-1.pdf) · [History](site/public/History-2.pdf) · [Packing checklist](site/public/Packing-3.pdf).

### Other operations

- **Register** an accession with title, creator, medium, dimensions, provenance, rights, handling, location and environmental bands. Check **Places** for numeric destination IDs. **Move** records both endpoints, timestamp and responsible person.
- **Request** starts a loan; **Evidence** records an approved facility reference, positive USD insurance, courier and packing instructions. Incoming objects should start at the off-site partner. Approval and dispatch require a clear inspection no more than 90 days old.
- **Reading** records an instantaneous observation for the selected location. **Exposure** shows affected objects even after they move. **Weather** retrieves outside conditions, never substitutes them for indoor measurements.
- Combine Collection, Holds, Loans or Exposure with a search term (title, accession, creator, material, room or cabinet). Clear the term to broaden results. **Save view** sets the next landing filter; **Recall view** restores it. **Theme** toggles ivory/slate and **Accent** switches teal/copper. Preferences live in the OS user's preferences folder, not the collection.

![Actual 4D exposure results, dark appearance](site/public/dark.png)

## Data and integrity

[Catalog](Project/Sources/catalog.4DCatalog) · [Field definitions and generator](scripts/schema.py) · [ORDA classes](Project/Sources/Classes)

All eleven tables have auto-sequenced integer primary keys. Foreign keys are indexed and reject deletion of referenced parents. Work has a unique accession and one required Place. Relocation links Work to two Places. Assessment belongs to Work. Treatment points to a baseline Assessment; Intervention references Treatment and the relevant Assessment. Reading belongs to Place and Exposure joins Reading to Work with historical limits. Loan links Work and home Place; LoanEvent records stage changes. Issue stores numbered, versioned print lines per Work. The line snapshot intentionally preserves the exact issued content rather than rebuilding it from current data.

`Care` wraps commands in data-store transactions. `WorkEntity` supplies threshold and freshness rules; `Work` queries persisted selections. `Registry` renders frozen data with the Sheet print form. The native desk uses a list box and contextual dialogs; the Astro page is independent. Regenerate forms with `python3 scripts/forms.py`. Treat catalog identifiers as persistent: do not reorder schema entries on existing databases.

**External data:** [Open-Meteo](https://open-meteo.com/) current temperature and relative humidity at 35.71, 139.77 (Tokyo), via `4D.HTTPRequest` with a five-second timeout. The adapter checks numeric ranges, caches the source, retrieval time and label for 15 minutes in user preferences and labels offline reuse. Only public coordinates are sent. [Recorded response label](evidence/weather.txt). Weather data: [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/).

## Verification

Run `bash scripts/verify.sh` on macOS with 4D Desktop and tool4d in `/Applications/4D 21.3 LTS (100719)` (override `FOURD_HOME`), `jq`, `sips`, Poppler and an interactive desktop. This generates disposable `.probe` data, refreshes evidence and launches 4D for captures. Do not run the acceptance entry point against working data.

| Check | Recorded result |
|---|---|
| Native `Compile project()` | [Success, zero diagnostics](build.json) |
| Fresh tool4d run | [37 assertions](evidence/acceptance.json), including rollback, prerequisite failures and immutable editions |
| Second tool4d process | [120 works, Studio, returned loan, four issues](evidence/restart.json) |
| Full desktop runtime | Two `FORM SCREENSHOT` captures above; not a mock or a mouse-click automation test |
| Astro / Chrome | Built locally; tested 390, 768 and 1440 px, both screenshots and all four PDF links |

### Exhibition

With Node 24+ and Chrome: `cd site && npm ci && npm run build && npm run preview`. For responsive checks and brochure regeneration run `CHECK_BROCHURE=1 npm run proof && npm run build` after the first build. The [Pages workflow](.github/workflows/pages.yml) builds on PRs and deploys only on pushes to `main`. **Publication pending merge**; [configured target](https://miyako.github.io/4d-demo-archiveworks-ai/) is not a verified deployment of this revision.

### Limits

Single desktop writer, not a multi-user or authenticated authorisation system. Actor names and approved facility references are attestations. Append-only history is enforced by the application, not against direct developer writes. One object per loan; no batch manifests, sensor imports or retrospective interval reconstruction. Readings are point samples. Attachments are references, not embedded images. Locations are seeded; no location editor. Search saves one view. The example uses fixed USD estimates and a 90-day policy. Long free-text print layouts, Windows printing, live operator input and system appearance following are not certified. Back up working data separately; this demo does not configure journaling.

### Work accounting

| Task start → cutoff (JST, 2027-01-01) | Elapsed | Input | Output | Total |
|---|---:|---:|---:|---:|
| 15:17:04 → 15:26:26 | 9 min 22 s | 4,210,138 | 30,362 | 4,240,500 |

Local daily-work-report accounting: 63 usage events across the coordinator and implementation session within the task window. Input includes cache reads and writes; no separate subagent or cache addition. Elapsed wall time counts overlapping sessions once. Excludes final documentation, commit and handoff after cutoff.
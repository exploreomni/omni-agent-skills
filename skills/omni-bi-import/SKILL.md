---
name: omni-bi-import
description: Migrate dashboards and the semantic model behind them from another BI tool into Omni Analytics with the BI import API or its MCP tools — upload a Tableau, Power BI, Looker or Sigma export, import the model onto a branch, check it, then build the dashboards on it from the mapping, or run both in one step. Use this skill whenever someone wants to import or migrate a workbook, report, LookML project or dashboard export into Omni, convert a .twb/.twbx, a Power BI report or LookML into an Omni model and dashboards, rebuild only the dashboards of an export on a model Omni already has, script a bulk migration, check on or list import runs, or fix an import that failed or is blocked on table bindings — including phrasings like "migrate our Tableau workbooks to Omni", "import this Looker dashboard", "move us off Power BI" or "what happened to my import". For building a new Omni dashboard by hand use omni-content-builder; for work inside the other BI tool itself, use no Omni skill.
---

# Omni BI Import

Turn an export from another BI tool into an Omni model change plus Omni dashboards. A run can do both in one step, or two steps an agent drives and checks one at a time:

1. Model import: Omni translates the chosen topics (Looker explores, Tableau datasources, Power BI or Sigma models) onto a branch and records a mapping of what each source name became.
2. Content import: Omni builds the dashboards on that model, using the mapping.

Each step is a run, shown in the imports page in Omni (`runUrl`).

## Known Issues & Safe Defaults

- The API is `/api/unstable/bi-imports`. It is unstable, so its shape may change, and it is not in the published OpenAPI spec. The Omni CLI has no command for it, so this skill uses `curl`. Source: [references/model-and-content-import.md](references/model-and-content-import.md).
- Parse before you start. Send `start=false` on create, read the parse, then start. A started run spends AI credits; the parse spends none.
- A run that was started cannot be started again. A refused start leaves a run `PARSED` when the 400 body carries `runId`: fix the input and call the route again on that `runId`.
- Confirm with the user before any start, before `accept`, and before `reject` (it archives the built dashboards and drops the branch or workbook model).
- Review the model branch and merge it before you rely on it. A model import writes only to a branch; nothing reaches the shared model until someone merges it.
- Fetch the mapping before you reject a run, and keep it: rejecting removes the run's files, and every run's files expire after 30 days.
- A retried create makes a second run. Before retrying, list runs and match on `sourceDashboardName` (the `title` you sent). Keep at most 3 runs in flight.
- `accept` applies only to a `workbook` run. A `branch` run completes when its branch is merged in Omni (see `omni-model-builder`); accepting one is a 400.
- READY_FOR_REVIEW means built, not checked: a dashboard can lack tiles the AI left out, and a tile that runs can show a wrong number. Call a dashboard verified only after its values were compared with the source tool's ([references/checking-values.md](references/checking-values.md)); otherwise report it as not verified.
- Security: the run's report lists any source security rules, and an admin should review access in Omni after every import.
- Export files hold the customer's data model and can hold data rows. Upload them only to the Omni instance the user named, and do not paste their contents elsewhere.

## Prerequisites

```bash
# The instance URL and an API key (org key or personal access token)
: "${OMNI_BASE_URL:?set to https://<org>.omniapp.co}" "${OMNI_API_TOKEN:?set an Omni API key}"

# The Omni CLI, for the companion skills (finding the model, checking tables)
command -v omni >/dev/null || echo "ERROR: Omni CLI is not installed. See https://github.com/exploreomni/cli#readme"
```

The caller needs Querier access to a model (a Restricted Querier gets a 403), AI enabled on the target model, and update rights on branches (or on workbook models for a `workbook` target). The REST routes need no feature flag. The four MCP tools (`import-bi-model`, `import-bi-content`, `get-bi-import`, `get-bi-import-mapping`) appear only when the `bi-import` feature flag is on for the organization; ask an Omni admin to enable it. A user sees their own runs; a connection admin sees and can decide every run.

## Discovering Commands

No `omni` command or `--schema` covers these routes. The error bodies are specific: a 400 `detail` names the field or the refused input. Routes:

| Route | Does |
|---|---|
| `POST /api/unstable/bi-imports` | Parse an export into a run and, unless `start=false`, start it |
| `POST /api/unstable/bi-imports/{runId}/start` | Start a `PARSED` run: the model, the dashboards, or both |
| `GET /api/unstable/bi-imports/{runId}/mapping` | What each source view, field and topic became |
| `POST /api/unstable/bi-imports/{runId}/content` | Start a `PARSED` run as a content import: dashboards only, optionally from a mapping |
| `GET /api/unstable/bi-imports/{runId}` | A run's status; a poll moves it forward |
| `POST /api/unstable/bi-imports/{runId}/{accept\|reject\|cancel}` | Decide a run |
| `GET /api/unstable/bi-imports` | List runs, newest first |

Request fields, MCP tool arguments and responses: [references/model-and-content-import.md](references/model-and-content-import.md).

## Which path

- Model and dashboards from one export, reviewed in pieces (default for an agent): model import, merge, then content import with the first run's mapping. Each step is checked before the next, and a bad model costs no dashboard work.
- Dashboards only, onto a shared model that already carries the source's names (an earlier import, or a model built by hand): content import with no mapping. A tile whose names the model lacks is built by AI, and the fidelity report says the names were not mapped. Prefer a mapping from an earlier import of the same project when one exists.
- Everything at once: `/start` with no `topics` and with `dashboards`. One run writes the model and builds the dashboards, then waits for review. Use it for a small export or a quick look; the two-step path is easier to correct.
- A content import takes a mapping of at most 20,000 entries. For a larger project, import fewer topics.

## Workflow

### 1. Gather the export and pick the model

Collect every file the export needs into one request; the source is detected from the files. What each tool needs: [references/source-exports.md](references/source-exports.md). Uploads are capped at 50 MiB across all files.

Find the shared model to import into with `omni-model-explorer` (`omni models list`). Its connection is where the imported views read their tables.

### 2. Parse only

```bash
curl -sS "$OMNI_BASE_URL/api/unstable/bi-imports" \
  -H "Authorization: Bearer $OMNI_API_TOKEN" \
  -F file=@sales.twbx \
  -F modelId=<model-id> \
  -F title="Sales overview" \
  -F start=false
```

Repeat `-F file=@…` once per file. Use multipart, not the JSON body: base64 adds a third to the upload.

The 201 body carries `runId`, `state: PARSED` and the parse. Read:

- `dashboards[]`: each `name` (what a start selects by), its `tiles` and the `views` it reaches. A Looker dashboard with `missingModels` reads explores the export did not include; add those files and parse again.
- `unboundViews[]`: views the export names no table for, with `candidateTable` when the name reads as one.
- `tables[]` and `candidates[]`: each view's table checked against the connection. `cause` is null when the table exists. When `tableCheck` is `skipped`, the model could not be read: empty lists mean unchecked, not clean.
- `fidelity.counts` and `fidelity.rows`: how each object translates (`clean`, `approximated`, `ai`, `dropped`) and why. A `blocker` row will not carry over as is.

Tell the user what the parse found before going on: dashboards, counts, blockers and dropped objects. For the topics, use the source names the export uses; a start that names an unknown topic is refused with the list of valid ones.

### 3. Resolve bindings

Every view with a non-null `cause`, and every unbound view a chosen dashboard reaches, needs a `tableBindings` entry keyed by the view's `name`: a warehouse table (`table`, `schema.table` or `database.schema.table`) or `{"view": "<name>"}` for a view the model already has. Prefer an existing view, so the import reuses its fields. Start checks only the tables you name, so a view bound to a table the connection lacks starts and then fails after the AI work.

Find the right table or view with `omni-model-explorer`. Ask the user when no table matches; do not guess a binding. For a `cause` of `schema_not_in_model` or `unloaded_schema`, the schema has to be added to the model or refreshed first (`omni-admin`).

### 4. Model import

```bash
curl -sS "$OMNI_BASE_URL/api/unstable/bi-imports/$RUN_ID/start" \
  -H "Authorization: Bearer $OMNI_API_TOKEN" \
  -H "Content-Type: application/json" \
  -d '{
    "modelId": "<model-id>",
    "modelTarget": "branch",
    "topics": ["order_items"],
    "dashboards": [],
    "tableBindings": { "orders_extract": "analytics.orders" }
  }'
```

`dashboards: []` with `topics` builds only the model, and only onto a `branch`. Each topic is kept whole with the views it reaches. The dashboards you build later may use only topics you chose here.

Poll (step 7) until `READY_FOR_REVIEW`. Then:

1. Review the model change on `branchName` with `omni-model-explorer`, and fix it with `omni-model-builder`.
2. Merge the branch with `omni-model-builder`, following its merge rules, or keep it unmerged and build the dashboards on the branch.
3. Fetch the mapping and keep it (below).

### 5. Mapping

```bash
curl -sS "$OMNI_BASE_URL/api/unstable/bi-imports/$RUN_ID/mapping" \
  -H "Authorization: Bearer $OMNI_API_TOKEN"
```

`views`, `fields` and `topics` each list `source`, `action` (`same`, `variant`, `new`, `conflict`; `unmappable` for a field nothing in the database backs) and `target`. Read the `unmappable` and `conflict` entries first: tiles on them are flagged, not rebuilt. `final` is true once the model step finished; a partial mapping is refused by a content import. A `branch` run's `new` and `variant` targets exist only on `branchModelId` until it is merged.

### 6. Content import

```bash
curl -sS "$OMNI_BASE_URL/api/unstable/bi-imports" \
  -H "Authorization: Bearer $OMNI_API_TOKEN" \
  -F file=@sales.twbx -F modelId=<model-id> -F start=false
# then, with the new runId and the mapping JSON from step 5:
curl -sS "$OMNI_BASE_URL/api/unstable/bi-imports/$NEW_RUN_ID/content" \
  -H "Authorization: Bearer $OMNI_API_TOKEN" \
  -H "Content-Type: application/json" \
  -d '{"modelId": "<model-id>", "dashboards": ["Sales overview"], "mapping": <mapping JSON>}'
```

Parse the same export again: a content import is its own run. Send the mapping unchanged. While the model branch is unmerged the dashboards build on that branch (`modelTarget: workbook` is refused until it is merged). After the merge, send the mapping without `branchModelId`. Bindings are not needed, and a content import translates no model.

### 7. Poll

```bash
curl -sS "$OMNI_BASE_URL/api/unstable/bi-imports/$RUN_ID" \
  -H "Authorization: Bearer $OMNI_API_TOKEN"
```

Poll every 30 seconds; a run takes minutes. Stop at `READY_FOR_REVIEW`, `COMPLETE`, `FAILED`, `CANCELLED` or `REJECTED`; the last three are stopped for good, so do not retry them. `phase` says the state in plain words. On `FAILED`, report `error.message` and each `documents[].error`, then see [references/errors.md](references/errors.md).

### 8. Review

A run in `READY_FOR_REVIEW` built something; it has not been checked. Before recommending a decision, do these steps; steps 2 and 5 follow [references/checking-values.md](references/checking-values.md):

1. Read `fidelity`: report the `dropped` and `approximated` counts and the `blocker` and `warning` rows. A content import with no mapping has a `mapping` row saying the names were not mapped.
2. For each entry in `documents[]`, report its `url`, or its `error` if it was skipped. Account for every source tile and filter by title, not by count (`dashboards[].tiles` from the parse also counts text tiles).
3. Read each dashboard's tiles. A `branch` run builds its dashboards as drafts bound to the branch: until the branch is merged, the published document is an empty placeholder, so `GET /api/v1/documents/{identifier}` and its `/queries` show one blank query. List the draft with `GET /api/v1/documents/{identifier}/drafts`, then read it by its draft `identifier` (`omni-content-builder` → *branch-bound drafts*).
4. Run each headline tile's query (`omni-query`), setting `modelId` to the draft's `workbookModelId`. A dashboard filter is a `controls` entry on the draft, not a filter on the tile's query: add each control's value to `query.filters` of the tiles it applies to. A tile that returns zero or no rows is a finding: rerun it with one filter at a time, and compare the filter's values with the values in the column. Filter values are carried over as the export wrote them, so a filter that matched nothing in the source tool (`United States` where the column holds `USA`) matches nothing in Omni; check the export before reporting it as an import fault.
5. Compare values with the source tool's, in each filter state, and report each dashboard as `verified`, `not verified` or `differs`.
6. For a `branch` run, review the model change on `branchName` with `omni-model-explorer`.

### 9. Decide

```bash
curl -sS -X POST "$OMNI_BASE_URL/api/unstable/bi-imports/$RUN_ID/accept" \
  -H "Authorization: Bearer $OMNI_API_TOKEN"
```

- `accept`: completes a `workbook` run in `READY_FOR_REVIEW`.
- A `branch` run: merge `branchName` with `omni-model-builder`, following its merge rules.
- `reject`: for a `READY_FOR_REVIEW` or `FAILED` run. Archives the dashboards and drops the branch or workbook model. A content import that built on another run's branch never drops that branch.
- `cancel`: stops a `PARSED` or in-progress run and cleans up what it wrote.

Repeating `reject` or `cancel` on a run already `REJECTED` or `CANCELLED` returns 200 and retries its cleanup. Listing runs: `GET /api/unstable/bi-imports?state=READY_FOR_REVIEW&state=FAILED&sourceType=tableau&pageSize=50`, then `pageInfo.nextCursor` as `cursor`. A list record names its run `id` and `sourceType`; the create and status bodies call them `runId` and `source`.

## MCP tools

With the `bi-import` flag on, an agent connected to Omni's MCP server can run the same flow without `curl`: `import-bi-model` (files, `topics`), `get-bi-import`, `get-bi-import-mapping`, `import-bi-content` (files, `dashboards`, and `mapping_run_id` from the model run). Arguments and notes: [references/model-and-content-import.md](references/model-and-content-import.md#mcp-tools).

## Many imports

For more than a handful of exports, follow [references/bulk-migration.md](references/bulk-migration.md): parse everything first, resolve bindings once, then start a few runs at a time from a ledger.

## Related Skills

- `omni-model-explorer`: find the target model, and the tables and views to bind
- `omni-model-builder`: review and merge a `branch` run's model change
- `omni-content-explorer` and `omni-query`: inspect the built dashboards and check their numbers
- `omni-content-builder`: fix or finish a tile the import approximated or dropped
- `omni-ai-optimizer`: add AI context to the imported topics once merged

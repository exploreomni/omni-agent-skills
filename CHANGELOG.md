# Changelog

All notable changes to this repository will be documented in this file.

Changelog tracking begins with the next release. Historical releases are not backfilled.

Since 1.11.0 both plugins share one version, held in `versions.json` and stamped into the manifests by CI. Entries below 1.11.0 use the older scheme, where the heading number belonged to whichever plugin that release was for — which is why those version numbers do not read in order.

## [1.32.2] - 2026-12-21

### omni-analytics

_Summary: `omni-model-builder` leaves schema dimensions as stored, documents every `join_type`, says where a query view needs `topic:`, covers what a hub change does to each spoke and where new topic and view files land, and adds LOD, filter and composite `@` notes; `omni-content-builder` says which workbook changes lock Restricted Queriers out of a topic._

**Added**
- **`omni-model-builder` — *Join types*, *Directional joins*, *Cross joins*.** What each `join_type` keeps; a `cross` join under a composite finds missing combinations.
- **`omni-model-builder` — *Query views*.** `topic:` is optional in the shared model and required in a workbook model.
- **`omni-model-builder` — *Before writing a `sql:` view*.** The modeled forms to rule out first.
- **`omni-model-builder` — *Level of detail*, *YAML filter syntax*, *Parameters*.** What a LOD field compiles to; `not:` keeps NULL rows; `max` on a boolean.
- **`omni-content-builder` — *Fields a topic filters or joins on*.** A workbook change to one refuses a Restricted Querier's queries on that topic.
- **`omni-model-builder` — *Hub-and-spoke setups*.** Validate every spoke through the `orgBranchId`; the hub writes that break a spoke, `ignored_views`, and branch deltas.
- **`omni-model-builder` — *Yes/no flags from line conditions*.** One row per order from same-view `count_distinct` measures, flagged with `groups`.
- **`omni-model-builder` — *File names*, *Why the whole file*.** Topics land under their `group_label` folder, a folder renames a new view, and Omni reformats stored files.
- **`omni-model-builder` — *Writing Topics*, *Cross-View Fields in Views*.** An empty join is `{}`; a pass-through fact join brings broken fields.
- **`omni-model-builder` — *Extended Views*.** A role view inherits schema, table and fields from `extends:`; write only what differs.
- **`omni-model-builder` evals.** Case 18: 'Unknown' for null states goes in a new dimension. Case 19: a hub topic whose base table one spoke lacks.

**Changed**
- **`omni-model-builder` — *Understanding Schema Layer vs Extension Layer*, *Topic-Scoped View Definitions*.** No `sql:` on a schema-layer dimension; a value change goes in a new dimension.

**Fixed**
- **`omni-model-builder` — *Cross-View Fields in Views*.** A field joined only through a topic's `relationships:` fails with `referenced_view_not_joinable`.
- **`omni-model-explorer` — *Key Concepts*.** The `join_type` list adds `left_right`, `right_left` and `cross`.
- **`omni-model-builder` — *Query view examples*.** A shared `query:` view no longer "needs a topic".
- **`omni-model-builder` — *Composite addresses in model files*; `omni-ai-optimizer` — *Composite topic sample queries*.** Model files write composite addresses without the `@`; a calculation keeps it, and files that have it stay valid.
- **`omni-query` — *Composite topics*.** A dashboard tile's saved query and a calculation's field reference need the `@`; a tile's query also needs a `table`.

## [1.32.1] - 2026-12-21

### omni-analytics

_Summary: `omni-content-builder` documents table paging, hiding a table column, conditional-format rule types, `#` in markdown labels, where a tile's table formatting goes, and the "is from another query" filter. `omni-query` sends `rewriteSql: false` with every raw SQL query._

**Added**
- **`omni-content-builder` — *Paging a table*.** `enablePagination: true` lets viewers page through a table, `limit` rows per page.
- **`omni-content-builder` — *Hiding a column*.** `fieldVisibility` hides a table column; a `csv` or `xlsx` download keeps it unless `hideHiddenFields: true`.
- **`omni-content-builder` — *Filter a tab by another tab's results*.** The `type: "query"` filter keeps the source tab's limit unless `disregard_limit: true`.

**Fixed**
- **`omni-content-builder` — *Table display & conditional formatting*.** Lists every valid `rule.type`. The API stores an unknown type with no error, and that rule never matches.
- **`omni-content-builder` — *Text & AI tile config*.** A label starting with `#` renders as a heading; start it with `＃` (U+FF03) to show the sign.
- **`omni-content-builder` — *resultConfig*.** `resultConfig` stores the workbook's Results table settings, which a table tile uses only when it has no table config of its own.
- **`omni-query` — *Validation rules and gotchas*.** Hide a referenced field's column with `fieldVisibility`; an X/Y chart draws a selected field only when `series` or `foldedFields` names it.
- **`omni-query` — *Deploying filters in a document*.** An inline `view_query` keeps its `limit`; removed `by_query`, which Omni doesn't store.
- **`omni-query` — *Running Raw SQL*.** Send `rewriteSql: false` with every raw SQL query so it runs as written.

## [1.32.0] - 2026-12-10

### omni-analytics

_Summary: sync skills with Omni CLI v1.9.0. The release adds the new unstable `omni bi-imports` group (covered by `omni-bi-import`), AI agent CRUD (`omni ai agent-create` / `agent-get` / `agent-update` / `agent-delete`) and `omni ai tools-list` against `/api/v1/ai/agents` and `/api/v1/ai/tools`, `omni documents list --updated-after`, and `omni skills versions-list` / `versions-get` / `versions-restore` and `invocation-mode-set`. No command was removed; the `CompositeFilter` component was folded into the `QueryFilter` union, which no file here referenced. Only the change that lands in an existing skill is documented below — the agent CRUD, `tools-list`, and `omni skills` versions-and-mode commands have no existing-skill home and are left to `omni <command> --help` / `--schema`._

**Added**
- **`omni-content-explorer` — `documents list --updated-after`** (CLI ≥ 1.9.0). ISO-8601 instant that returns only documents whose `updatedAt` is strictly after it. A point-in-time filter, not a change feed: `updatedAt` is stamped when a change is written, so a job that polls with it reaches back a margin and tolerates repeats rather than passing the latest value it saw.

## [1.31.0] - 2026-12-10

### omni-analytics

_Summary: adds the `omni-ossie` skill for exporting and importing Omni semantic models in Apache Ossie (Open Semantic Interchange / OSI) format._

**Added**
- **`omni-ossie` skill (`skills/omni-ossie/SKILL.md`).** Covers `omni models ossie-export` and `omni models ossie-import` (CLI ≥ 1.8.0): choosing `--scope`, `--extensions`, and `--param-format`, surfacing `report.security` (access rules never travel), always running `dryRun: true` before saving to a branch, checking `saved`/`refused`/`files`/`report.items`/`validation_issues` (since `ossie-import` returns HTTP 200 even when refused or empty), handling `import.view_conflict` (not overwritten by `onConflict: "replace"`) and `import.base_view_ambiguous` (requires `baseView` to write a topic), and never merging the import branch without explicit user approval.
- **`omni-ossie` evals and negative case.** Added 6 BenchFlow cases under `skills/omni-ossie/evals/evals.json` and 1 Ossie conceptual negative case (`n15`) in `evals/ci/negative-cases.json`.

**Changed**
- **`omni-model-builder` and `omni-modeler`.** Added Related Skills / companion skill pointers to `omni-ossie`.

## [1.30.0] - 2026-12-10

### omni-analytics

_Summary: new `omni-bi-import` skill for migrating another BI tool's model and dashboards with the `omni bi-imports` CLI commands (CLI ≥ 1.9.0, unstable BI import API), one step at a time or in one run._

**Added**
- **`omni-bi-import`.** Imports a Tableau, Power BI, Looker or Sigma export in two steps an agent can check: a model import (`/start` with `topics` and no dashboards) that writes the model to a branch and a mapping, then a content import (`/content`) that builds the dashboards from that mapping, or onto an existing shared model with no mapping. Also covers the one-run path, parse-only with `start=false`, table bindings, polling and the run states, reading the fidelity report, accept, reject and cancel, and the four MCP tools (`import-bi-model`, `import-bi-content`, `get-bi-import`, `get-bi-import-mapping`) that need the `bi-import` feature flag. The skill drives the import with the `omni bi-imports` commands (`create`, `start`, `start-content`, `mapping`, `status`, `decide`, `list`, CLI ≥ 1.9.0); the API is published in Omni's OpenAPI spec under the `BI Imports` tag and is still unstable. `curl` stays as the fallback for an older CLI and for a multipart upload of a large export. References cover what to upload per source, request fields, limits and retries, bulk migrations, and errors. The review step reports each dashboard as `verified`, `not verified` or `differs`: it accounts for every source tile by title and compares values with the source tool's in each filter state (`references/checking-values.md`, which also lists the causes of a wrong number that raise no error). A bulk migration starts by leaving out dashboards nobody uses.

**Changed**
- **`omni-content-builder`, `omni-model-builder`, `omni-modeler` agent.** Related-skills lists point to `omni-bi-import`, and `omni-content-builder`'s description clarifies it covers Omni dashboards and apps only (not other BI tools).

## [1.29.0] - 2026-12-10

### omni-analytics

_Summary: synced skills with CLI 1.8.0. Covers the new `--body` + promoted-flag merging and dashboard presets._

**Changed**
- **`omni-content-builder` — *Known Issues*, *Behaviors to design around*, *Branch-bound drafts*, and `evals.json` rubric 10.** `--body` now merges with a command's promoted field flags (CLI ≥ 1.8.0); the flags win over the same field in the body, while positional shorthand args still cannot be combined with `--body`. Rewrites the previous "CLI rejects `--body` combined with shorthand flags" note, which was the right behavior up to CLI 1.7.0.
- **`omni-api-conventions` rule — *Command Pattern*.** New entry on the `--body` + promoted-flag merge behavior (CLI ≥ 1.8.0), including the `@path` / `@-` file-reading shorthands for large-text flags.

**Added**
- **`omni-content-builder` — *Dashboard Presets* and *documents-v2.md* Dashboard presets.** The `documents v2-*-preset*` commands (CLI ≥ 1.8.0) for per-caller saved filter/control values: the sharing modes, 50-per-scope cap, `values` keyed by live filter/control ids, the `missing` list when ids don't align, and that an org key without `userId` reads every preset but cannot write. Also notes `v2-move-presets`' all-or-nothing semantics and `dryRun: true` first.

## [1.28.0] - 2026-12-07

### omni-analytics

_Summary: `omni-content-builder` now includes an end-to-end workflow and reference for building and editing Omni apps._

**Added**
- **`omni-content-builder` — *Building and Editing Apps*.** Added an end-to-end app authoring workflow in `SKILL.md` and a new reference ([references/apps.md](skills/omni-content-builder/references/apps.md)) covering `omni apps runtime` (CLI ≥ 1.8.0), single-call and draft-first creation (`--app-html` / `--html` / `--html-edits` / `--settings`), reading query data through `window.omni`, Omni CSS variables and layout defaults, `settings` whole-object replacement and org policy ceilings, and verification via read-back, query execution, and `omni apps download`.
- **`omni-content-builder` evals.** Added BenchFlow cases (`21`, `22`) covering building a new app from scratch and building/verifying an interactive filter-and-drill app on a draft before publishing.

**Changed**
- **`omni-content-builder` description and references.** Updated the skill `description` to foreground Omni apps and app-building trigger phrases, updated `references/documents-v2.md` with CLI 1.8.0 app flags and links to `references/apps.md`, and added Omni Apps doc links to `references/docs-links.md`.

## [1.27.1] - 2026-12-07

### omni-analytics

_Summary: `omni-content-builder` links apps at `/apps/{identifier}`._

**Fixed**
- **`omni-content-builder`.** Links to share now include the app route, `/apps/{identifier}`. Without it, a link to an app document was given as `/dashboards/{identifier}`.

## [1.27.0] - 2026-11-30

### omni-analytics

_Summary: synced skills with CLI 1.7.0. Covers the OAuth device-grant login, custom organization roles, user-group AI credit limits, deleting context files, and document CSV tables and input columns. Also dropped workarounds for API spec drift that has since been fixed._

**Added**
- **`omni-admin` — *Custom Organization Roles*.** The new `omni custom-organization-roles` group (CLI ≥ 1.7.0): the `allowViewUsageAnalytics` grant, `appliesTo` rules, the fact that `user-set` / `user-group-set` replace the whole set and no command reads it back, and that `403 Feature not enabled` means the org doesn't have the feature.
- **`omni-admin` — *AI Credits*.** The user-group credit limit and usage commands (`credit-controls-user-groups-list` / `-update`, `credit-usage-user-groups-read`; CLI ≥ 1.7.0). Covers how group caps combine with per-user and default limits, and why usage reflects current membership. Usage reads also take `period: "YYYY-MM"` for earlier months; the reference previously said current month only.
- **`omni-content-builder` — *CSV tables and input columns*.** `documents v2-create-csv-table` and `v2-create-input-column` (CLI ≥ 1.7.0), live-tested: key rules, the refusals, which tile types are accepted, and that `editMode: "published"` lets every viewer write to the warehouse.

**Changed**
- **`omni-api-conventions` rule — *Discovering request body shapes*.** Removed the warning that `--schema` enum values can be wrong on a current release. The API's published schemas now match what the endpoints enforce; a one-line fallback (use the values a 400 names) stays.
- **`omni-ai-optimizer` — *Context Files*.** `omni context-files delete` (CLI ≥ 1.7.0) replaces the claim that context files can't be deleted.
- **`omni-query` and `omni-model-builder`.** The `cache` values and the `models validate` response shape now point at `--schema`, which publishes them correctly, instead of restating them.
- **All skills' *Prerequisites*, the `omni-admin-agent` / `omni-analyst` agents, and the `omni-api-conventions` rule's *Authentication* section.** Cut the repeated login instructions (about 170 lines) down to a three-command preflight (`omni config list`, `omni whoami whoami`, and a best-effort `omni update check -o json` that shares both upgrade commands when `updateAvailable` is true) and one note. Signing in, including the CLI 1.7.0 device-code login, is now covered once by `omni agent-help` (*Auth*), which ships with the CLI and so stays current. The note keeps the one thing an agent didn't work out by itself in testing: a stale `OMNI_API_TOKEN` silently overrides a working profile, so retry once without it before asking the user to sign in. Skills also no longer link to the rule for auth, since that link only resolves in a full-repo install.
- **`omni-content-explorer` and `omni-content-builder` — fixes for common live-call failures.** Read documents with `documents v2-get`: the v1 `documents get` 404s on a workbook-only document that exists. Poll dashboard and app downloads with the start response's `job_id` (snake_case), since reading `jobId` sent `None` as the job id. Name every required tile key (`type` plus the eight query collections) in the main skill, and never send `join_paths_from_topic_name: null`.

### omni-integrations

**Changed**
- **All three integration skills.** Aligned *Prerequisites* with the slim three-command preflight (`omni config list`, `omni whoami whoami`, best-effort `omni update check -o json`) and `omni agent-help` (*Auth*) handoff note.

## [1.26.5] - 2026-11-11

### omni-analytics

_Summary: `omni-model-explorer` reads models that use `extends` fully resolved. `omni-model-builder` drops the extension-mode exception for inherited `sql:` query views and adds filter binding in query views, member-topic order in composites, and where a missing primary key gets fixed._

**Fixed**
- **`omni-model-explorer` — *Read the Model YAML*.** Where a model, view, field or topic uses `extends`, read with `--fully-resolved true` to see what it inherits. An inline view's `extends` isn't expanded in either read.
- **`omni-model-explorer` — *Expected view missing*.** Check the fully resolved read first; an inherited view appears only there.
- **`omni-model-builder` — *Known Issues*, *Editing existing files*.** Inherited `sql:` query views are edited in `combined` mode like other files. A copy of the parent's SQL that an earlier write left in a child layer is found with `--mode extension` and removed with an empty `extension` write.
- **`omni-model-builder` — *Editing existing files*.** On any `extends` (model, view, field, topic, inline view), edit the combined read and add nothing the parent already provides, since a same-value key is stored as a duplicate; a view only the parent defines is written as `<view name>.view`. Don't write fully-resolved content back; the `fullyResolved` flag is rejected for field-level and inline-view `extends`.
- **`omni-model-builder` — *Troubleshooting*.** A missing primary key is added in the shared model on a branch; a query view or `sum_distinct_on` covers only its own queries.

**Added**
- **`omni-model-builder` — *Query Views*.** `bind_all_filters` forwards nothing in a topic built only on query views; bind the inner filter to a filter-only field. New *Dimensions* section: the `dimensions:` section is the full list of queryable columns; edit from the combined read in `combined` mode, list new columns, keep each `sql:` view dimension's `sql:`, and use `merged` on a branch to expose a column the shared model ignores.
- **`omni-model-builder` — *Composite topics*.** Topic-scoped view `display_order` sets member-topic order in the field picker; the `topics:` list only breaks ties.

## [1.26.4] - 2026-11-11

### omni-analytics

_Summary: wording fixes where `omni-model-builder`, `omni-ai-optimizer` and the `omni-modeler` agent contradicted each other or the model schema._

**Fixed**
- **`omni-modeler` agent.** Only measures that aggregate a column need `aggregate_type`.
- **`omni-ai-optimizer`.** The checklist's synonyms step matches the skill's rule.
- **`omni-model-builder`.** Removed the note about top-level join entries. `modelParameters.md` examples use `sample_values` for values and drop a synonym that repeated the field name. `always_where` and `always_having` use their real key names.

## [1.26.3] - 2026-11-09

### omni-analytics

_Summary: `omni-content-builder`, `omni-model-builder` and `omni-model-explorer` checked against CLI 1.6.0 `--schema` and a live instance. Restated schema facts that had drifted now point to `--schema`._

**Fixed**
- **`omni-content-builder`.** `--body` with a shorthand flag or positional argument is a CLI error, not silently ignored. A second `v2-patch-draft` on the same branch is a 409, not a new draft. `models merge-branch` publishes branch-bound drafts (`publish_drafts`). String-shorthand filters are a 400 everywhere; examples use filter objects. Downloads can select pages (`containerPages`) and per-chart pngs (`elements`). Absolute date controls use `BETWEEN`; `by_query` is `query`; the parent control is `MULTI_FIELD_SELECTION`. `foreign` tabs can be created with `foreignModelId`. Calcs take `sql_expression` or a lone `original_formula`; `known_type` removed. PoP entries need `time_unit_name` and `periods_ago`, not `time_unit`. `query run` returns results inline. Container examples carry `instanceKey`.
- **`omni-model-builder`.** `refresh --branch-id` is required only with branch-based schema refresh and a 400 without it. `allow_branch_exists`/`require_branch_exists` are body fields. `cloneUrl` replaces deprecated `sshUrl`. Isolated extension branches can't be deleted through the CLI.
- **`omni-model-explorer`.** The `get-topic` field list is replaced by `--schema`; fields are under `topic`. Impact checks use `content-validator-get --content-filter-mode WITH_ISSUES`. `--include-schemas` also returns views with no schema.
- **`omni-ai-optimizer`.** Context files are sent with every message or opened on demand, per their `type`.
- **Profile listing.** Prerequisites list profiles with `omni config list` (`config show` prints the current configuration).

### omni-integrations

**Fixed**
- **`omni-to-dbt-metricflow`.** Merged-mode file keys are `<schema>/<view>.view`, as in combined mode.
- **`omni-to-snowflake-semantic-view`.** View files are keyed `<schema>/<view>.view`; match them with a `--file-name` regex.
- **All three.** Prerequisites use `omni config list`.

## [1.26.2] - 2026-11-09

### omni-analytics

_Summary: `omni-query` and `omni-ai-eval` checked against CLI 1.6.0 `--schema` and a live instance._

**Fixed**
- **`omni-query` — *Results*.** Arrow rows are in a job line's `result`, not `data`. Failures are `status` + `error_type`/`error_message` on the job line (the CLI exits 0), not an `error` key. The stream ends with a `remaining_job_ids`/`timed_out` footer, so "read the last line" no longer finds the result.
- **`omni-query` — *Filters*.** Date `BEFORE` takes `right_side`, `ON_OR_AFTER` takes `left_side`. `user_attribute` filters have no negation (`is_negative` is ignored). `query run --schema --field query.filters` is the filter reference. `limit` has no 50,000 cap.
- **`omni-query` — *Job results*.** The `generate_query` path is `actions[].result.query`. The job-to-tile algorithm now emits a v2 tile (`type: "query"`, `topicName` from the action) and sets `userEditedSQL` to `""`, which v2 tiles require.
- **`omni-query` — *Table calcs*.** `allow_refs_to_unselected_fields` is parser-set, not a knob. Tiles have no outer `queryPresentation.fields`.
- **`omni-ai-eval`.** No `--branch-id` flag (use `run_config.branch_id`). "AI time" is `ai_timing_ms`. `outcome` says why a result wasn't judged. `runs-cancel` does not archive the run. Field tables replaced with a pointer to `--schema`.

## [1.26.1] - 2026-11-09

### omni-analytics

_Summary: `omni-admin` and `omni-content-explorer` write examples that the API rejected now match CLI 1.6.0 and were tested live._

**Fixed**
- **`omni-admin` — *SCIM*.** `users-update` / `groups-update` bodies use the PatchOp `schemas` URI (the core User/Group URI is a 400). Attribute values are set with `omni users set-attributes`. Notes that a deactivated user drops out of SCIM reads and can't be reactivated by id.
- **`omni-admin` — *Permits and schedules*.** Group grants use `userGroupIds` + `role`; `add-recipients` takes `emails` / `userIds` / `userGroupIds`; schedule verification reads `content` from `schedules list`. Role and format lists now point to `--schema`.
- **`omni-admin-agent`.** Drops the wrong permission and schedule payloads in favour of the commands to use.
- **`omni-content-explorer`.** Alert example adds the required `subject` and uses string recipients; recency sort moves to `documents list` (`content list` sorts by name or favorites); `--scope restricted` needs `--creator-id`.
- **`omni-api-conventions` rule.** `whoami` field is `orgRole`; drops a stale `--schema` casing example.
||||||| parent of aad1405 (fix(omni-query, omni-ai-eval): correct CLI 1.6.0 response and filter shapes (1.26.2))
||||||| parent of e601d73 (fix(omni-content-builder, omni-model-builder, omni-model-explorer): correct CLI 1.6.0 schema drift (1.26.3))

## [1.26.0] - 2026-11-09

### omni-analytics

_Summary: sync with Omni CLI v1.6.0. Documents new surfaces — context files and the data-only AI execution profile — and corrects the `swallow_errors` default in `omni-query`._

**Fixed**
- **`omni-query` — *`swallow_errors` default*.** The field defaults to `true` on write, matching UI-authored calcs; the SKILL and `references/table-calculations.md` previously called `false` the default. Agents that omit it get `#ERROR!` cells on a `COMPLETE` query instead of a loud failure, so guidance now says to set `false` explicitly while authoring and validating. Swallowed failures aren't always `#ERROR!`: the docs now note that a calc can return plausible wrong values because `true` also moves spreadsheet-style evaluation from the database to Omni.
- **`omni-query` — *Feedback read-back*.** Job feedback is no longer described as never read back, now that `omni ai feedback-list` exists.

**Added**
- **`omni-ai-optimizer` — *Context files* (experimental, CLI ≥ 1.6.0).** New section in SKILL.md on `omni context-files list|read|create|update`: the `organization` and `personal` scopes and who may create each, the 20,000-character and non-blank-body caps, the 409-on-duplicate-name behavior, and when to reach for a context file instead of topic `ai_context`. `update` replaces the whole body, so read first; context files cannot be deleted through the CLI or API.
- **`omni-query` — *Data-only AI execution profile* (CLI ≥ 1.6.0).** New subsection in `references/ai-query-generation.md` covering `"executionProfile": "data"` on `omni ai job-submit`: the query-only toolset, the `dataResult` object on the completed `job-result` (`outcome`, `reason`, `query`, `topic`/`baseView`, `resultId`, `downgradedLlm`), and the per-job conversation-listing hiding. `dataResult.query` must be wrapped as `{"query": ...}` to re-run.
- **`omni-model-builder`, `omni-admin`, `omni-query` — *Smaller CLI 1.6.0 commands*.** `omni models reparse`, `omni schedules restore`, `omni ai llms-list` and `omni ai feedback-list`.

## [1.25.1] - 2026-11-06

### omni-analytics

_Summary: `omni-query` and `omni-model-builder` descriptions now separate asking for the data from asking for a field, so a label on each row routes to `omni-query`._

**Changed**
- **`omni-query` — *Description*.** Names tier labels and adds a row-label example in place of a redundant analysis one.
- **`omni-model-builder` — *Description*.** Hands requests for the data itself to `omni-query`; requests that name a field or measure stay here.

## [1.25.0] - 2026-11-06

### omni-analytics

_Summary: `omni-ai-optimizer` fact-checked against Omni's code, CLI 1.5.0 and docs.omni.co._

**Fixed**
- **`omni-ai-optimizer`, `omni-model-builder` — *Deprecated guidance*.** Stop recommending `omni_llm`, `omni_agent` and `all_values`.
- **`omni-ai-optimizer` — *Context limits*.** Current pruning order and budgets; check size with `omni models validate`.
- **`omni-ai-optimizer` — *`ai_chat_topics` and `ai_fields`*.** What each one limits, and where it applies.
- **`omni-model-builder` — *Composite `@` addresses*.** Saved queries need `@`; `omni query run` also accepts shorter forms.

**Added**
- **`omni-ai-optimizer` — *Sample queries*.** One reference for topic, composite-topic and model sample queries.
- **`omni-ai-optimizer` — *AI settings*.** `references/ai-settings.md`.
- **`omni-ai-optimizer` — *Tuning guidance*.** Where `ai_context` goes, `ai_context_patch` on branches, suggestions, and measuring with `omni-ai-eval`.

**Removed**
- **`omni-ai-optimizer` — *Agent skills and the `extends` example*.** Agent skills get their own skill; `ai_fields` and `ai_context` cover what the example showed.

## [1.24.2] - 2026-11-04

### omni-analytics

_Summary: `omni-query` now says which calculation form each surface takes. The query API takes the AST in `sql_expression`; model YAML takes Omni function text in `sql:`, not a spreadsheet formula._

**Fixed**
- **`omni-query` — *Calculations in model YAML*.** `sql:` takes function text such as `OMNI_FX_SAFE_DIVIDE(${a}, ${b})`; an `=` formula saves but fails at run time.
- **`omni-query` — *`original_formula` on the query API*.** The server parses it when `sql_expression` is omitted; a calc that sends only `sql` gets a 400.
- **`omni-query`, `omni-content-builder` — *Cross-references*.** References link to headings by name instead of section-sign numbers.

## [1.24.1] - 2026-11-02

### omni-analytics

_Summary: `omni-ai-optimizer` gets a shorter SKILL.md, within the limits the [Agent Skills specification](https://agentskills.io/specification#progressive-disclosure) recommends: a body under 5k tokens and 500 lines, with every reference linked one level deep from SKILL.md. Sections move word for word into references; no instruction changes._

**Changed**
- **`omni-ai-optimizer` — *A shorter SKILL.md*.** About 6.6k to 4.9k tokens (513 to 371 lines). The intro Tip and the rules stay in SKILL.md; moved word for word into references, each with a pointer:
  - the context priority order, pruning order and caps (`context-window.md`);
  - `ai_context` templating (`ai-context-templating.md`);
  - the categorical-value examples, the model-suggestion and `omni skills` commands, and the docs links.

## [1.24.0] - 2026-10-28

### omni-analytics

_Summary: every X/Y chart made in the Omni UI saves a layer-compiled config, and `omni-content-builder` now writes that shape for every new X/Y tile (`behaviors.useLayerCompiler: true`) and upgrades a classic tile when it edits one. The classic shape stays documented for tiles saved before Layers. No command or flag changed._

**Added**
- **`omni-content-builder` — *Layer-compiled charts*.** New `references/layers.md`:
  - which compiler a config gets, and the per-layer shape the Layers editor writes (`series[].mark`, `series[].color`, `series[].dataLabel`, root `colorFields`, `alignAxisZeros`);
  - the Measure values fold (`foldedFields` + an `omni__field_value` series colored by `omni__field_name`) for measures that stack or group;
  - creating a layer chart through the API, and moving a tile either way (UI actions, or a draft patch);
  - the editor's labels mapped to keys, the keys the layer schema accepts, and twenty-seven shapes rendered as written;
  - smart aggregation: a layer that omits a grouped dimension needs a `column_totals` subtotal on the last dimension it keeps; without it bars sum the rows and lines zigzag on both compilers, and the sum is wrong for a non-additive measure.
- **`omni-content-builder` — *Choosing a shape*.** `layers.md` opens with a decision table (layer shape for a new X/Y chart; fold, second axis, separate layers or facets by what the chart should show); `design-defaults.md` maps each question to a chart and its config.
- **`omni-content-builder` — *Evals*.** A two-axis layer chart with aligned zeros; moving a stacked two-measure tile to layers in place.

**Changed**
- **`omni-content-builder` — *Gotchas on a layer chart*.** An undeclared key (`series[].color` hex, `series[].label`, `domain` on an axis) drops the tile back to classic silently; two bar layers overlay instead of stacking; `chartType` is not updated by the Layers editor, so read `series[].mark.type`.
- **`omni-content-builder` — *Validation*.** The viz-spec check covers both compilers, and the readback confirms the flag survived.
- **`omni-content-builder` — *A shorter SKILL.md*.** About 6.7k to 4.9k tokens, within the [Agent Skills specification](https://agentskills.io/specification#progressive-disclosure) limits: the command table, design defaults, settings, docs links, rendering pitfalls, URL patterns and the filter-reuse recipe move word for word into references, each with a pointer. The non-topic tile rules and the recovery rules stay in SKILL.md. No instruction changes.
- **`omni-content-builder` — *Smaller references*.** `visConfig.md` split by family into `kpi-tiles.md`, `other-chart-types.md` and `markdown-tiles.md`; it keeps the envelope, `chartType` enum and classic cartesian shapes.

## [1.23.2] - 2026-10-27

### omni-analytics

_Summary: `omni-query` gets a shorter SKILL.md, within the limits the [Agent Skills specification](https://agentskills.io/specification#progressive-disclosure) recommends: a body under 5k tokens and 500 lines, with every reference linked one level deep from SKILL.md. References over 100 lines open with a table of contents. Sections move word for word into references; no instruction changes._

**Changed**
- **`omni-query` — *A shorter SKILL.md*.** About 11.1k to 4.7k tokens (515 to 207 lines). Query parameters, raw SQL, request options, result handling, AI query generation and the docs links move into their own references; table calculations, the table-calc rules, composite-topic queries and job results move into the references that already covered them. The Filters section of `query-parameters.md` links to `filter-expressions.md`, which already covers it, instead of repeating it.

## [1.23.1] - 2026-10-25

### omni-analytics

_Summary: the skills now edit a model file the way the IDE saves it: read the whole file with `--mode combined` and write it back whole with `"mode": "combined"`. The exceptions are below._

**Fixed**
- **`omni-model-builder` — *Editing an existing file*.** Whole file, `combined` mode, except:
  - an inherited `sql:` query view with an undeclared column: `extension` mode, and hide dimensions instead of removing them;
  - `relationships`, or dropping your override of a field: `merged` mode on a branch;
  - `extends`: edit from the combined read; fully-resolved content needs `fullyResolved: true`.
- **`omni-model-builder` — *Deleting a file*.** Empty `yaml` in `extension` mode only when the parent model also has the file; otherwise `omni models yaml-delete --mode extension`.
- **`omni-model-builder` — *Field, view and topic commands*.** Use `yaml-create`; the others can report success without making the change.
- **`omni-model-builder` — *Keying a view*.** With no unique column, use a hidden dimension that concatenates columns.
- **`omni-model-builder` — *Naming a new shared model*.** `models create` takes `modelName`, not `name`.
- **`omni-content-builder`, `omni-ai-optimizer`, `omni-modeler` agent — *Same edit rule*.** Recipes and examples follow it.

**Added**
- **`omni-model-builder` — *Shared extensions and hub-and-spoke*.** Which model and branch IDs to use, and where to write.
- **`omni-model-builder` — *Reviewing a branch*.** Give the user the branch's IDE link.

**Changed**
- **`omni-model-builder` — *Fields that reference another view*.** Validate the branch instead of checking every topic by hand.
- **`omni-model-builder`, `omni-query` — *New topic or add to an existing one*.** "Add to" a topic, not "extend".

### omni-integrations

**Fixed**
- **`omni-to-dbt-metricflow` — *Falling back to the dbt definition*.** Uses the file key `yaml-get` returns (`omni_dbt_<schema>/<view>.view`).

## [1.23.0] - 2026-10-25

### omni-analytics

_Summary: `omni-model-builder` gets a shorter SKILL.md, within the limits the [Agent Skills specification](https://agentskills.io/specification#progressive-disclosure) recommends: a body under 5k tokens and 500 lines, with every reference linked one level deep from SKILL.md. References over 100 lines open with a table of contents. Sections move word for word into references; no instruction changes._

**Changed**
- **`omni-model-builder` — *A shorter SKILL.md*.** About 10.5k to 4.6k tokens (520 to 239 lines). Model layers, file types, SQL dialect, post-merge checks, topic-scoped definitions, global relationships, troubleshooting, writing topics, query views, the two ways to ship a branch, git-connected models, triage of validation errors, why the primary key matters, the dbt branch note, the docs links and when to reach for a composite topic move into references, and sentences a reference already states are dropped. The two *Known Issues* entries added in 1.21.0 stay in SKILL.md.

## [1.22.0] - 2026-10-16

### omni-analytics

_Summary: sync with Omni CLI 1.5.0. New commands reach the admin, query, and content skills — IP allowlist, user-attribute selection switching, app downloads, folder get/favorites, saved-document query execution, and chunked query results. Two stale claims are removed now that the CLI covers them: `content list --labels` and the typed `query run` schema._

**Added**
- **`omni-admin` — *IP allowlist*.** `omni ip-allowlist get` / `update` (CLI ≥ 1.5.0) read and write the organization's IP allowlist, with a server-side guard that refuses an update that would strand the caller or leave the allowlist enabled with no entries.
- **`omni-admin` — *Switchable attribute values*.** `omni user-attributes user-attribute-selectable-values-get`/`-update` provision which values a user or group may switch between, and `user-attribute-selections-list` / `user-attribute-selection-update` / `user-attribute-selection-delete` let the caller switch the active value. Clearing provisioning stops honouring an existing switch.
- **`omni-admin` — *Workbook schedules*.** `omni schedules create` / `update` accept `entity: "workbook"` with a `queryIdentifierMapKey` to deliver a single workbook tab instead of the dashboard; default stays `entity: "dashboard"`.
- **`omni-content-explorer` — *App downloads*.** `omni apps download` / `download-status` / `download-file` render a published app on the same async pattern as `dashboards download`, with the same `--user-id` scoping across all three calls. Formats are `pdf`, `png`, `xlsx`, `csv`.
- **`omni-content-explorer` — *Folder get and favorites*.** `omni folders get <folderId>` returns the writable fields (owner and access still come from `folders get-permissions`); `omni folders add-favorite` / `remove-favorite` are idempotent; `omni folders list --include onlyFavorites` scopes the list to a user's favorites (org-scoped keys must also pass `--user-id`).
- **`omni-query` — *Saved document queries*.** `omni documents run-query <identifier> <queryId>` runs a saved query as it is saved — the caller may replace or add filters but cannot change what runs — returning a single JSON / CSV / XLSX document.
- **`omni-query` — *Chunked query results*.** `omni query wait --completion-only true` (also a `completionOnly` body key on `query run`) splits completion from the payload; `omni query results --job-id <id> --offset <n>` reads the base64 Arrow slices by byte offset. Results stay readable for about an hour after completion.

**Fixed**
- **`omni-content-explorer` — *Content list labels filter*.** The *Known Issues* bullet said `omni content list` had no `--labels` filter; CLI 1.5.0 added it. The *Filter and Sort* example now uses `--labels`, and the workbook-only fallback stays for documents the content endpoint doesn't return.
- **`omni-query` and `omni-api-conventions` — *Typed `query run` schema*.** Both said `omni query run --schema` renders the `query` object free-form and pointed at the skill examples instead. CLI 1.5.0 types `query` with `fields` and `modelId` required and enumerated `calculations` / `filters` / `sorts` / `pivots`; both docs now reference `omni query run --schema --field query` and keep the worked examples as the authority for the non-schema keys.
- **`omni-query` — *Nested `branchId`*.** The skill said a `branchId` misplaced inside `query` is silently dropped; it is rejected. `resultType` and `cache` are still dropped there.
- **`omni-query` — *Row limits*.** An omitted `limit` is always 1000; a topic or model `default_row_limit` is not applied. A pivoted query accepts `limit: null` when the body sets `resultType`.
- **`omni-content-builder` — *Query presentations schema note*.** The reference said `--schema` renders the query free-form; it now lists the query and calc keys but not the `known_type` or `format` values.
- **`omni-content-explorer` — *Content search*.** Search returns dashboards and apps, not dashboards only; only dashboard results can be scheduled.
- **`omni-content-explorer` — *Label filter scope*.** `content list --labels` without `--scope` returns organization content only; the skill now adds a `--scope restricted` pass.
- **`omni-query` — *Calculation `sql_expression`*.** `--schema` says the server parses `original_formula` when `sql_expression` is omitted; the server rejects the calculation instead. The reference keeps `sql_expression` required and now says so.
- **`omni-admin` — *Schedule verification*.** The check after `schedules create` named the dropped `content` field; it now checks `entity`.

**Changed**
- **`omni-model-builder` — *Scoped schema refresh*.** With `--schemas` or `--tables` and the default hard refresh, objects inside the selection that the warehouse no longer has are removed; `--hard-refresh false` only adds and updates.

### omni-integrations

**Changed**
- **`omni-to-dbt-metricflow` — *Scoped refresh*.** `--schemas` / `--tables` no longer require `--hard-refresh false`. The fallback procedure keeps it, because a filtered hard refresh now removes objects inside the selection.

## [1.21.1] - 2026-10-15

### omni-analytics

_Summary: `omni-admin` gets a shorter SKILL.md, within the limits the [Agent Skills specification](https://agentskills.io/specification#progressive-disclosure) recommends: a body under 5k tokens and 500 lines, with every reference linked one level deep from SKILL.md. References over 100 lines open with a table of contents. Sections move word for word into references; no instruction changes._

**Changed**
- **`omni-admin` — *A shorter SKILL.md*.** About 6.7k to 4.0k tokens (520 to 372 lines). Model roles, AI credits, color palettes, uploads, cache and validation, the Access Boost detail and the docs links move into references; the confirm-before-boosting rule and the section headings other skills cite stay in SKILL.md.

## [1.21.0] - 2026-10-13

### omni-analytics

_Summary: guidance for operational and exec dashboards that viewers can act on, from a customer build on CLI 1.4.0. A new `omni-content-builder` reference covers ordering, table width, drill paths, relative dates, a three-page click path, colour, value-vs-outcome and 100% share charts, and legends. It also documents removing a control, a `map` entry that stays `false`, container values the API rejects, and query ids that change on a patch. `omni-content-explorer` gets dashboard alerts, and `omni-model-builder` gets T-SQL query views and sample query keys._

**Added**
- **`omni-content-builder` — *Building dashboards people can act on*.** New `references/dashboard-style.md`, linked from *Design defaults* with six one-line rules: at-risk before lost with an owner on every row, tables of 5 columns or fewer with no truncated headers (a markdown `{{#result}}` list row otherwise), `.value` so names and numbers drill, relative date filters with no month names in labels, one meaning per colour, and fixed scope in tile filters with 5 or fewer viewer controls. The reference adds the click-path pattern (overview, department × business unit heatmap, a "pick a team" page with an in-page single-select filter and an in-tile "View by" filter built as a templated `breakdown` dimension, because a `FIELD_SELECTION` switch does not reach a chart's pinned category field), stacked recovered + not-recovered bars for value vs outcome, share measures for 100% bars, legend and axis formats, when to use a markdown list (it reads better but viewers can't re-sort, add fields or drill beyond `.value` tokens, and it is harder to edit) versus a native table, and a pre-publish checklist.
- **`omni-content-builder` — *Removing a control*.** Set `controls.data.<id>` to `null`, send `controls.order` without it, and remove its content-item from `containers`. Dropping it from `order` alone returns `400 order is missing control IDs`.
- **`omni-content-explorer` — *Alerts*.** New section and `references/alerts.md`: `schedules create` with `conditionType` (`RESULTS_PRESENT`, `RESULTS_MISSING`, `RESULTS_CHANGED`, `RESULTS_UNCHANGED`) and `conditionQueryMapKey`; timing the cron to when the data is complete; confirm recipients before creating. Lives in the explorer because alerts need no admin rights. Shaping the watched tile (categorical columns, about 10 rows, the condition in the subtitle, its own page) is in `omni-content-builder` → `references/dashboard-style.md`, *Tiles an alert can watch*.
- **`omni-model-builder` — *T-SQL query views*.** On SQL Server and Fabric, a `WITH` CTE in a query view fails because Omni wraps the SQL as a derived table; nest derived tables. Alias every inlined `${other_query_view}`.
- **`omni-content-builder` — *Evals*.** Four cases: an exec dashboard of at-risk items, removing a filter control, a 100% share chart from share measures, and re-enabling a tile a control had mapped `false`.

**Changed**
- **`omni-content-builder` — *Description*.** Load the skill before any document API call, even when a local build script exists.
- **`omni-content-builder` — *Control `map`*.** `map` merges by key and a `false` entry persists; set `map["<tileKey>"]` to the field name to re-enable a tile. A dashboard control replaces a tile-level filter on the same field, so a blank control shows every row.
- **`omni-content-builder` — *Containers*.** `style: "none"` or `padding: null` on a stack returns `400 containers: Invalid containers`; use `style: "tile"` with `padding: 0`.
- **`omni-content-builder` — *Query ids*.** Re-sending a tile's query in a patch gives the tab a new query id and breaks `?w=` deep links; round-trip the tile from `v2-get-draft` to keep it.
- **`omni-model-builder` — *Before a session*.** Confirm the branch still exists (`models list --include activeBranches`) and check drafts with `list-drafts`; profile grain, units, and history start before modelling.
- **`omni-model-builder` — *Sample queries and measure filters*.** A `sample_queries` key is the UI name, so use quoted Title Case; use relative dates in sample queries and `ai_context`. Compare a filtered measure with its unfiltered twin, and move the condition into `sql:` if they match.

## [1.20.0] - 2026-10-01

### omni-analytics

_Summary: corrections and additions to the aggregate awareness reference, from testing it against real aggregate tables. It now says which computed dimensions are served, how Omni chooses between tables that both fit, what changes when a table stores joined-view columns, that tables serve queries through left joins, how to keep a cached result from hiding a rewrite, and when to declare the topic a table was built from, including a composite topic. A new section lists what not to declare (window-function fields, `*_distinct_on` measures, `limit` and `offset`, partial-history tables without a pin, a base view without every row), and another the known issues to guard against (midnight `>` and `<=` comparisons, per-user timezones). It also corrects the default `yaml-get` mode and several flags and examples elsewhere in the skill._

**Fixed**
- **`omni-model-builder` — *Choosing between aggregate tables*.** The reference said the coarsest table wins. Omni prefers the table with the fewest grouping columns, then the coarser date grain, then the table defined first; row counts are not considered. The reference now says so and how to avoid overlapping tables.
- **`omni-model-builder` — *Day and month parts*.** The reference said day-part timeframes are not served from a day table. A day table now serves day of week, day of month, day of year and day of quarter, and a day or month table serves month number, month name and quarter of year. Week of year and hour parts are not served from a day table.
- **`omni-model-builder` — *Reading back YAML*.** The skill said `yaml-get` returns the extension layer by default. It returns the combined result; read with `--mode extension` to see only your changes. The other `--mode` values are `staged`, `merged` and `fully-resolved`. A shared extension model synced to git stores only the extension layer.
- **`omni-model-builder` — *Flags and examples*.** The division example is `a / NULLIF(b, 0)`. `yaml-get` and `get-schemas` both take `--branch-id`. The level-of-detail example uses `--file-name`. The topic-scoped ratio example quotes its `sql` and drops `aggregate_type: number`, which is not an aggregate type. The skill now links the three example files.

**Changed**
- **`omni-model-builder` — *Computed dimensions*.** A dimension computed from mapped fields is served from the table, and so is a base-view dimension that uses a joined view's field, under the joined-view rules.
- **`omni-model-builder` — *Joined views*.** A table that maps joined-view columns is used only when every field in the query is mapped, and takes no other joins. It must be built through the same join the model uses, or the declared topic's, with the same join type and `on_sql`. A table serves queries through inner and left joins with the same rows as the fact table; full and right joins are not covered. ClickHouse models need `sql_preamble: SET join_use_nulls = 1;`.
- **`omni-model-builder` — *Confirming a query uses the table*.** A cached result shows the SQL without the rewrite header, so check with the cache skipped. The list of usual reasons now covers a mapped `*_distinct_on` measure and stored join results.
- **`omni-model-builder` — *Declaring the topic a table was built from*.** Declare `topic:` for a table that maps joined-view columns built through a join only that topic defines, or one that holds the topic's always conditions without the columns they test. With `topic:`, those conditions are assumed to be in the table and are not checked. Access filters are still applied on read, so their fields must be reachable from the table. A topic whose always conditions use a user attribute turns the table off for every query, even when the tested field is stored; leave `topic:` out for such a topic.
- **`omni-model-builder` — *A table built from a composite's query*.** Declare the composite as the table's `topic:` and map its fields by their composite names. It serves rollups and filters on the stored shared dimensions when the query includes every member, and reads each member's part under that member's always conditions.
- **`omni-model-builder` — *Pinning a table to a filter value*.** Pin a field of the base view or of any view it joins, including through a left join.
- **`omni-model-builder` — *Query views scoped to a topic*.** The rule appeared in two sections. It stays under *Topic-Scoped View Definitions*, and *Query Views* links to it.
- **`omni-model-builder` — *Finding sections*.** `aggregate-awareness.md`, `composite-topics.md` and `modelParameters.md` open with a table of contents.
- **`omni-model-builder` — *What not to declare*.** Never map a window-function field (a filtered query reads the stored all-rows value) or a `*_distinct_on` measure (the whole table goes unused), and never set `limit` or `offset`. Pin a table that holds part of the history to its dates, keep every row in the base view, keep filter-only values out of the base view's `sql:`, and rebuild a table when a mapped field's meaning changes.
- **`omni-model-builder` — *Known issues*.** A `>` or `<=` comparison against a midnight timestamp in model SQL is compared with the selected day or month when the query is rewritten to use a day or month table; write boundaries as `>=` and `<`. Viewers with their own timezone get the connection's days from a table that maps dates; don't declare one on a connection with user-specific timezones.
- **`omni-model-builder` — *Evals*.** Five cases: a table built from a topic's query without the column its always condition tests, a table built from a composite's query, a window-function field, a `*_distinct_on` measure, and a midnight `>` comparison in a topic.

## [1.19.0] - 2026-10-01

### omni-integrations

**Changed**
- **`omni-to-dbt-metricflow` — filter dependencies survive the drop list.** Step 4 is now three ordered passes: candidates, drops, dependencies. The dependency pass adds the primary key of every touched view and each kept measure's filter and `sql` dimensions, even when the drop pass removed them as `hidden: true` or as not selected by the topic. A measure whose dependency is filter-only, in a skipped view, or a cross-view expression is dropped and reported. Before, a view or topic export could drop a hidden dimension that a measure filters on; `dbt parse` and `mf validate-configs` pass, and only `mf query --explain` fails.
- **`omni-to-dbt-metricflow` — same-view filters keep the group.** A same-view predicate now goes inside `expr` for every aggregate type (`count`: `THEN 1 END`, `sum`: `THEN <column> ELSE 0 END`, others: `THEN <column> END`), which is the SQL Omni generates itself, so the group stays present with the same value. The note on differences now states them exactly: only a cross-view metric `filter` differs, where the group is absent when queried alone and NULL when queried with other metrics, and Omni shows 0 for `count`, `count_distinct`, and `sum`. Step 9 tests a filtered metric alone and with an unfiltered one.
- **`omni-to-dbt-metricflow` — week start day.** New note: MetricFlow has no per-model week start; its standard week is Monday on every adapter except Snowflake, where `DATE_TRUNC('week')` follows `WEEK_START`. FIELD-MAPPING.md documents a custom-granularity time-spine column for an Omni `week_start_day`, built from a fixed anchor date with dbt cross-db macros so it does not depend on the adapter's `DATE_TRUNC('week')` (Sunday on dbt-bigquery, `WEEK_START` on Snowflake). Omni's own weekly results are unchanged after fallback.

## [1.18.0] - 2026-09-28

### omni-analytics

_Summary: `omni-content-builder` was re-checked against the current documents v2 API. Four things it warned about now behave differently, some missing options were added, and the skill now recommends one path wherever it used to list two. The check that runs each tile's query now reads its row count from JSON output. No command or flag changed._

**Fixed**
- **`omni-content-builder` — *Checking each tile's query*.** The validation reference ran each tile's query with `"resultType": "csv"`, whose output is only the CSV, and then read the row count from `cache_metadata.num_rows`, which that output does not have. The check now runs with `-o json`, which keeps the job envelope, and a CSV run is a separate spot-check of the data.

**Changed**
- **`omni-content-builder` — *Reading a tile's chart config*.** A tile's chart config now reads back in the same shape you write it. The warnings about a flattened read, and the `normalizeTile()` helper, are gone. After writing a tile, read it back and check that its `config` is not empty.
- **`omni-content-builder` — *Hiding a control*.** A control's `hidden` flag is no longer accepted in a patch. A control shows wherever a container places it, so hide one by leaving it out of every container.
- **`omni-content-builder` — *Where new tiles go*.** When a create or patch has no `containers`, every new tile is placed on the first page automatically. Send `containers` to place tiles yourself. This replaces the old note that only the first tile was laid out.
- **`omni-content-builder` — *What a read returns*.** `v2-get` with a document's identifier returns the published document, never draft edits. A draft comes from `v2-get-draft`, or from `v2-get` with the draft's own identifier. Every read includes `modelId` and `workbookModelId`. `branchId` is accepted only on the patch that creates a draft. `v2-update-identifier` is now in the command tables, and SKILL.md's table also lists the query-model binding commands.
- **`omni-content-builder` — *Newly documented options*.** Tile types (`foreign` replaces `app`, and a `linked` tile needs `sourceQueryPresentationKey`), the `treemap` and `svgMap` charts, percent stacking (`stack_percentage`, not `normalize`), filter metadata, `FIELD_PICKER` field order, four more layout items (spacer, divider, placeholder, text), stack and grid options, the page `breakpoint`, the 15-page limit, and length caps on names and subtitles. One unverified claim about inline filters was removed.
- **`omni-content-builder` — *Model a filter, or add a control*.** A new paragraph on when a filter belongs in the model as a filter-only field rather than on the dashboard as a control.
- **`omni-content-builder` — *Filter control type must match the filter type*.** `singleValueEquals` / `multiValueEquals` belong on `string` filters and `singleDay` / `timeframe` on `date` filters. The API doesn't check the pairing, and a `number` filter set to single selection drops every value a viewer picks. For buttons or a dropdown on a number field, a new section shows filtering on a text copy of the field, with `order_by_field` keeping the choices in numeric order.
- **`omni-content-builder` — *One recommended path*.** Wherever the skill named two ways to do something, it now says which to use and when. For example, `list-drafts` is the lookup for a draft's workbook model id, and fields go in the JSON body whenever a request has one.
- **`omni-content-builder` — *A shorter SKILL.md*.** SKILL.md drops from about 11.6k to about 5.9k tokens (487 to 198 lines). Document lifecycle examples and build workflows, the workbook-model field workflow, and dashboard downloads move into their own references (`document-lifecycle.md`, `workbook-model.md`, `downloads.md`); the controls create example and the model-or-control criteria move into `controls.md`. Long Known Issues entries keep the rule and link to the detail, and entries whose error message already explains the fix now live only in `documents-v2.md`'s error map. Every reference over 100 lines opens with a table of contents. The create example's date filter now uses the object form.
- **`omni-content-builder` — *Headless by default*.** The skill no longer asks the agent to build anything in the Omni UI. Chart and filter configs come from the recipes or from reading back an existing dashboard, the UI-first workflow is gone, and a classic-layout dashboard is upgraded with `omni documents upgrade-layout`, which publishes immediately, so the agent confirms with the user first. A browser check of the rendered dashboard stays optional for when a browser is reachable; `validation-and-testing.md` lists how to work with a dashboard page that never goes idle.
- **`omni-api-conventions` rule — *`--schema` and the API*.** `--schema` describes the installed CLI build, which can lag the API. When it disagrees with a doc, keep the CLI current and confirm with a live call.
- **`omni-content-builder` — *Evals*.** Six cases updated and three added: hiding a control by placement, adding a tile without `containers`, and renaming a tile read from a draft.

## [1.17.0] - 2026-09-24

### omni-analytics

_Summary: sync skills with Omni CLI v1.4.0. The release renames the eight document **app** commands (`documents v2-get-app` → `get-app`, and so on — paths and payloads unchanged), adds `user-attributes create` / `update` / `delete`, `users delete-email-only-bulk` and `skills list --q`, removes `dashboards get-filters` / `update-filters`, and syncs the API spec, which newly documents `schedules update` as a full replacement, `ai conversation-detail` as the way to read an eval run's conversation, and `documents v2-get` accepting a draft's own identifier. 245 commands, up from 243. Every behavior below was checked against the released 1.4.0 binary with `--help` and `--schema`._

**Added**
- **`omni-admin` — *User attribute definitions*.** `omni user-attributes create` / `update <id>` / `delete <id>`, replacing the old instruction to send the user to Admin → User Attributes when a definition is missing. The naming and type rules are left to `--help`, which fails loudly on them; the two behaviors that do not announce themselves are written down: what `delete` takes with it beyond the definition — every user value, embed SSO logins that still pass the name (an embed lockout), model SQL that references it, and connection-environment selection, which silently falls back to the default connection — and `Number` values being stored as strings, with a JSON number past 2^53 - 1 silently rounded on the way in (`9007199254740993` stores as `"9007199254740992"`).
- **`omni-admin` — *Email-only users*.** The `users list-email-only` / `create-email-only` / `create-email-only-bulk` family beside Schedules, where these recipients are used, and the new `users delete-email-only-bulk` — which is partially successful by design, returning unmatched identifiers under `notFound` while the rest of the request still deletes.
- **`omni-ai-eval` — *Reading a judged conversation*.** `omni ai conversation-detail <conversationId>` reads the transcript behind a `results[].agentic_job.conversation_id`, so a failure rationale no longer has to be chased through the UI. Eval conversations never appear in `ai conversations-list`, and **assistant text is retained for 30 days** — past that the call still returns 200, with only the user turns.
- **`omni-ai-optimizer` — `skills list --q`.** Free-text search over name, handle and description, against `--identifier`'s exact handle match. Like `--creator-id`, it narrows within what the caller can already see and never widens it.

**Changed**
- **`omni-content-builder` — app commands lost their `v2-` prefix.** `documents v2-get-app`, `v2-get-draft-app`, `v2-get-main-draft-app`, `v2-put-app`, `v2-put-app-auto-draft`, `v2-patch-app`, `v2-patch-app-auto-draft` and `v2-remove-app` are now `get-app` … `remove-app`; arguments, paths and payloads are unchanged. SKILL.md's command table and `references/documents-v2.md` use the new names, with a note that 1.2.2–1.3.1 spell them with the prefix. The rest of the `documents v2-*` surface (`v2-create`, `v2-patch-draft`, `v2-publish-draft`, `v2-remove-dashboard`, …) keeps its prefix.
- **`omni-content-builder` — `v2-get` on a draft identifier.** Passing a draft's own identifier reads that draft; the response carries `draftOf`, naming the published document — the way to build the `<identifier> <draftIdentifier>` pair when only the draft identifier is known.
- **`omni-admin` — `schedules update` is a full replacement**, and returns `"success": true` either way. Any optional property left out is reset to its default — filter values cleared, the alert condition removed, `maxRowLimit` and the presentation flags back to defaults — and the read shape is not the write shape, so `schedules get` cannot be round-tripped into it (the GET nests presentation options under `metadata` and recipients under `destinations[]`, and feeding it straight back 400s on `destinationType`). The full list of what resets is left to `--help`.

**Removed**
- **`dashboards get-filters` / `dashboards update-filters` are gone from the CLI.** No skill, agent, or rule referenced them, so nothing in this repo changed; noted here because a caller's own scripts will now get an unknown-command error.

## [1.16.0] - 2026-09-24

### omni-analytics

_Summary: `omni-query` and `omni-content-explorer` both documented `omni documents get-queries`, and neither description said which one owns "what does this tile actually query" — so the same request could reach either. The boundary is now stated in both descriptions: content-explorer locates and organizes content, omni-query explains and extracts what a query does. No command or flag changed._

**Changed**
- **`omni-query` — *Description*.** Now claims inspecting the query definition behind a dashboard tile. Paid for within the description length budget by dropping "or workbook" from the adjacent extract-data phrase; the description sits at 1007 of 1024 characters.
- **`omni-content-explorer` — *Description*.** Now says explicitly that it locates and organizes content, and points at `omni-query` for a tile's fields, filters, and sorts — which is what its own `get-queries` note already said in the body.
- **Evals.** The `omni-content-explorer` case that asked for a dashboard's underlying query fields moves to `omni-query` (case 19). It called `get-queries` and duplicated an existing `omni-query` case, so two near-identical prompts carried opposite `expected_skill` labels.

## [1.15.0] - 2026-09-21

### omni-analytics

_Summary: four modeling features the skills did not cover — aggregate awareness (`materialized_query`), composite topics, templated filters (filter-only fields), and level of detail — each now has a reference in `omni-model-builder` with worked shapes checked against the current release, plus the query and explorer notes needed to use them. The content-builder skill gains dashboard design defaults from Omni's Dashboarding Best Practices guide. No command or flag changed._

**Added**
- **`omni-model-builder` — *Aggregate awareness*.** `references/aggregate-awareness.md`: declaring `materialized_query`, pinning a table to a filter value (a filter-only field included), what a table serves by timeframe and aggregate type, joined views, and confirming a rewrite with `planOnly`.
- **`omni-model-builder` — *Composite topics*.** `references/composite-topics.md`: the `.composite_topic` file, when a cross-fact metric is a composite at all, `shared_views`, `shared_dimensions`, `shared_measures` and its limits, `unrelated_dimension_handling`, the two-lens `extends` pattern, query addressing, and how member queries use member-topic aggregate tables.
- **`omni-model-builder` — *Templated filters*.** `references/templated-filters.md`: filter-only fields, `bind_to` (WHERE for dimensions, HAVING for measures), the Mustache tokens, four dynamic-field shapes (date basis, metric switcher, numeric threshold, section block with a default), query and control binding, validating through executed SQL.
- **`omni-model-builder` — *Level of detail*.** `references/level-of-detail.md`: `fixed` / `always_include` / `always_exclude`, grain matching, the idempotent outer aggregate for `always_exclude`, header amounts across line detail against a composite with `repeat`, a per-query grain from a templated `fixed:` target, reuse through field-level `extends`.
- **`omni-content-builder` — *Design defaults*.** A short section in `SKILL.md` (lead with the answer top-left, three to five charts per page, neutral palette with one accent, chart type by question, controls beside what they drive with action-oriented labels, a parent control to hide complexity, charts that read without hovering), stated as defaults that never override direction the user gives, with placement guidance in `containers.md` and the parent-control pattern in `controls.md` linked back to the guide.
- **`omni-model-builder` — *Evals*.** Seven cases covering the four features: an aggregate table with a proven rewrite, a composite build, date-basis pins, a dynamic date switch, a many-side flag rolled up, a header amount across line detail, and a `fixed:` grain that is wrong on a second report.

**Changed**
- **`omni-model-builder` — SKILL.md.** Reach-for-it pointers for the four features, a `.composite_topic` file-type row, trigger terms in the skill description, `sql:` versus `query:` for rollup query views, and composite and view rows in the parameter tables.
- **`omni-model-builder` — *Query views*.** `references/query-view-examples.md` gains a many-side rollup in both forms; `${view.field}` in a `sql:` block expands at save time and needs an aliased `FROM`, and a `sql:` query view has no automatic `count`.
- **`omni-query` — *Date `BETWEEN`*.** The end of a date `BETWEEN` is exclusive (`>= start AND < end`), not inclusive as previously stated; a whole year ends on the first day of the next year. Number `BETWEEN` stays inclusive at both ends.
- **`omni-query` — *Composite topics*.** Querying one (no `table`, `@`-prefixed addressing, per-member filters) and confirming an aggregate table served a query.
- **`omni-model-explorer` — *Composite topics*.** What `get-topic` returns for one.

## [1.14.0] - 2026-09-16

### omni-integrations

**Added**
- **`omni-to-dbt-metricflow` — move Omni logic into the dbt Semantic Layer.** Exports Omni view and relationship logic (scoped by a field list, a view, or a topic) to dbt MetricFlow YAML, checks every emitted name against the dbt project before writing, validates it with dbt and mf, and adds the `FALLBACK-TO-DBT.md` reference for the last step: once a dbt sync brings the definition in, remove the Omni model-layer override so Omni falls back to dbt. The procedure was validated on a live Omni instance.

## [1.13.0] - 2026-09-15

### omni-analytics

_Summary: sync skills with Omni CLI v1.3.1. The release adds two command groups, `skills` and `color-palettes` (243 commands, up from 233), and syncs the API spec: `query run` documents the `cache` values the API accepts, `query wait --job-ids` is no longer required client-side, `models content-validator-get` gains `--force-full-validation`, list endpoints document their page-size and sort enums, and topic and AI job-result responses gain composite-topic and per-action `status` schemas. No command or flag was removed. Every behavior below was checked against the released 1.3.1 binary._

**Added**
- **`omni-ai-optimizer` — *Agent Skills*.** `omni skills` list / get / create / update / delete, with the behaviors that do not surface as errors: `list` is scoped to the caller for non-admins and omits `body`, and a skill's `description` is what the agent picks between skills on.
- **`omni-admin` — *Color Palettes*.** `omni color-palettes` commands; `list` excludes built-in palettes, and an update or delete changes every chart using the palette without saying which.
- **`omni-model-explorer` — composite topics.** `list-topics` mixes regular and composite topics; a composite entry has `is_composite: true`, component `topics[]`, and no `base_view_name`.
- **Content validator — `--force-full-validation`** (`omni-model-explorer`, `omni-admin`, `omni-model-builder` schema-refresh reference). On large content the validator checks references without planning queries, so a clean result can miss queries that no longer plan.

**Changed**
- **`omni-query` — `cache` values.** Adds `SkipCacheAndRebuildExtracts`.
- **`omni-query` — async job actions.** Each action's `status` (`complete` / `partial` / `skipped` / `failed`) is separate from `result.status`; a `partial` action with a successful query still answered less than was asked.
- **`omni-content-builder` — app write warnings.** `warnings` also flags `settings.allowDefaultMapProviders` when the org's app policy turns map providers off; the setting saves but no map tile loads.
- **`omni-api-conventions` rule.** `query wait --job-ids` leaves the list of client-side required flags, and the `--schema` enum-drift caveat drops the `query run` `cache` example now that the schema lists the accepted values.

## [1.12.0] - 2026-09-15

### omni-analytics

_Summary: sync skills with Omni CLI v1.3.0. The command set is identical to 1.2.2 and no request or response schema changed; the release adds four presentation flags — `--chart`, `--chart-value`, `--chart-rows`, `--workbook` — and renders `query run` / `query wait` results as formatted tables in human mode. JSON-mode output is unchanged. Every behavior below was probed against the released 1.3.0 binary._

**Added**
- **`omni-query` — `--workbook` and `workbookUrl`.** New row in *Request-level options*: the ephemeral-workbook link comes back in a response header, printed under human output or as `{"workbookUrl": …}` on **stderr** in JSON mode, and is **silently omitted** when the user lacks the workbooks permission on the model.
- **`omni-query` — *Showing results to a person*.** Human-mode tables and `--chart` bar tables for presenting results, with the caveat that neither carries the job envelope, so validation stays a JSON-mode step.

**Changed**
- **`omni-query` — NDJSON and long-running queries.** The NDJSON warning now applies to JSON mode, and says to pass `-o json` when parsing. *Long-Running Queries* notes that JSON mode never polls: `remaining_job_ids` in the footer is the only sign a result is incomplete.
- **`omni-api-conventions` rule — Output.** Pass `-o json` explicitly when parsing, since a default from `omni config set-format` or `OMNI_OUTPUT_FORMAT` also applies to piped calls and turns `query run` into a rendered table. Keep stderr out of stdout, since `--workbook` writes its link there on a successful call.

**Fixed**
- **`omni-admin` — connection environments.** The Connections example called a list command the CLI does not have; it now points at `connection-environments-create --schema` and names the create / update / delete operations.

## [1.11.0] - 2026-09-10

_Both plugins move to a single shared version with this release. They ship from
the same repo at the same commit, so `omni-integrations` jumps from 1.2.2 to
match._

### omni-analytics

**Changed**
- **Versions now come from `versions.json`.** One line at the repo root is stamped into all ten version fields across the six manifests by CI on merge, so a release bump no longer conflicts with every other PR in flight. A `guard` check fails any PR that hand-writes a version disagreeing with the source of truth. See CONTRIBUTING.md → *Versioning and Changelog*.

### omni-integrations

**Changed**
- Version realigned from 1.2.2 to the shared repo version. No functional change.

## [1.10.0] - 2026-09-10

### omni-analytics

_Summary: sync skills with Omni CLI v1.2.1 and v1.2.2. 1.2.2 adds the **alpha app sub-resource** on documents v2 (8 commands), `models delete`, and `ai job-feedback-submit`, and **removes** the v1 document write endpoints (`documents update` / `documents put`); 1.2.1 adds update notifications. Every command and body shape below was probed against the released 1.2.2 binary with `--help` / `--schema`._

**Added**
- **`omni-content-builder` — apps (alpha).** A document can now carry HTML content in place of a dashboard. New *Apps* section in `references/documents-v2.md` covering the eight `documents v2-*-app` commands, the `app` slice on `v2-create` (mutually exclusive with `containers` / `controls` / `settings`), the dashboard-XOR-app rule, `PUT`-creates / `PATCH`-doesn't and the differing 409 gates on `v2-patch-app` (no app on the draft) versus `v2-patch-app-auto-draft` (no *published* app), last-write-wins on `PUT` versus all-or-nothing content-addressed `htmlEdits` on `PATCH` — which detects a stale read but is **not** concurrency safety — the 2 MiB HTML cap, the `allowCreateApps` / org-toggle creation gates behind an otherwise-bare 403, and the silent-failure mode that matters most: **writes never reject on host policy**, so an app pulling a disallowed CDN host returns 200 with a non-blocking `warnings` entry and then renders blank under the CSP. Per-command detail is left to `--help` / `--schema`, which carry it verbatim from the spec.
- **`omni-model-builder` — `models delete`.** Trashes a SHARED or shared-extension model together with the workbooks, dashboards, and child extension models built on it; requires Connection Admin. Flagged for user confirmation because of that blast radius, and distinguished from `models delete-branch`.
- **`omni-query` — `ai job-feedback-submit`.** Thumbs up/down (plus optional comment) on a finished AI job, with the `COMPLETE`/`FAILED`-only 409 gate and the append-only, never-read-back caveat.
- **`omni-api-conventions` rule — `omni update check`** (CLI ≥ 1.2.1) as the follow-up when a capability probe fails: it reports `currentVersion` / `latestVersion` and an `upgrade` object carrying both the `brew` and `install.sh` commands. Documented as *offer the user both* — it does no install-method detection — with the `v`-prefix mismatch that makes a naive string compare of the two versions never match.

**Fixed**
- **The v1 document write commands are gone.** `PATCH`/`PUT /api/v1/documents/{identifier}` were removed from the API, so `documents update` / `documents put` no longer exist in the CLI. `omni-content-builder` (SKILL.md and `references/documents-v2.md`) told agents "never fall back to v1 `create`/`get`/`put`/`update`" — the two removed verbs are dropped from that list, since naming a nonexistent command as a tempting fallback is worse than not naming it. `omni-query`'s `references/job-result-to-presentation.md` pointed at `omni documents create` "or a dashboard PUT" and now points at `v2-create` / `v2-patch-draft`.

## [1.9.1] - 2026-09-03

### omni-analytics

**Fixed**
- **`omni-model-builder` cross-view field placement** — clarifies that topic-scoped fields retain the requested `<view>.<field>` query namespace, and bases global-versus-topic placement on intended availability plus each topic's resolved join map. Documents the reproduced boundary: topics may inherit global relationships, while an explicit/frozen join map can omit a dependency and produce blocking `field_broken_in_topic` validation. Adds a topic-only regression eval for a measure stored under `views.order_items.measures` and queried as `order_items.revenue_per_user`.

## [1.9.0] - 2026-09-02

### omni-analytics

_Summary: sync skills with Omni CLI v1.2.0. This release added no commands — the command set is identical at 242 — so it is a **behavior and ergonomics** sync: kebab-case flag names, `--schema` on every command (plus response shapes), `--body @file`, client-side required-flag validation, and real flags for the multipart `uploads` commands. All 242 commands and 114 renamed flags were diffed between 1.1.2 and 1.2.0 and probed against the released binary; **no breaking changes** — every old flag spelling is still accepted as an alias, so pre-1.2.0 CLIs keep working._

**Changed**
- **Flag names normalized to kebab-case across all skills, agents, and rules (69 occurrences).** `--pagesize` → `--page-size`, `--userid` → `--user-id`, `--branchid` → `--branch-id`, `--filename` → `--file-name`, `--sortfield` → `--sort-field`, and 21 more. The old concatenated spellings remain valid aliases in 1.2.0 (verified against all 114 renamed flags), so this is a documentation-accuracy change, not a fix for breakage — but `--help` and `--schema` now print the kebab-case form.
- **`omni-admin` Uploads** — `uploads create` / `replace-data` are documented against the new dedicated flags (`--file`, `--model-id`, `--branch-id`/`--branch-name`, `--view-name`) instead of a hand-built `--body`. `--file` takes a **path**, `--branch-id`/`--branch-name` are mutually exclusive, and `--body` on these two commands carries **multipart fields** (binary values are still file paths).
- **`omni-api-conventions` rule — `--schema` section rewritten.** On CLI ≥ 1.2.0 `--schema` works on **every** command, not just body-taking ones, and its output is `{ method, path, args?, queryParams, body, example?, response }`. The `queryParams` list gives the exact flag spelling for each filter; the new `response` section documents the success shape and carries behavioral detail (e.g. `query run`'s default response is an **ndjson stream**, not a single JSON document). Removed the now-false claim that `--schema` "carries no response schema", while keeping the caveat that the runtime — not the spec — is authoritative for exact field paths and accepted enum values.
- **`omni-content-builder`** — the v2 draft workflow now prefers `--body @patch.json` over `--body - < patch.json`: no shell quoting, diffable patches, and client-side JSON validation that reports a byte offset instead of a server-side `400`.
- **`omni-ai-eval` / `omni-admin`** — `--schema` guidance no longer describes it as body-command-only.

**Added**
- **`omni-api-conventions` rule — a CLI ≥ 1.2.0 behavior block** covering `--body @path/to/file.json` with client-side JSON validation; client-side enforcement of required params (`Error: required flag(s) "q" not set`, no API call — affects `content search --q`, `query wait --job-ids`, `models dbt-sync --branch-id`, `models yaml-delete --file-name`, `uploads create --file/--model-id`, `uploads replace-data --file`, `ai-eval runs-list --prompt-set-id`), flagged as a **local usage error** rather than an API rejection so agents don't retry it or misread it as a permissions problem; `--query key=value` as the escape hatch for params the spec doesn't declare; and unknown subcommands now erroring instead of silently printing help — with the caveat that **both still exit 0**, so branch on the message.

### omni-integrations

_Summary: flag-spelling sync with Omni CLI v1.2.0._

**Changed**
- `omni-to-snowflake-semantic-view` and `omni-to-databricks-metric-views` — `omni models yaml-get` / `models list` examples use the kebab-case flag names (`--file-name`, `--model-kind`, `--branch-id`).

## [1.8.0] - 2026-08-20

### omni-analytics

_Summary: sync skills with Omni CLI v1.1.2 (new commands from the spec sync in [exploreomni/cli#71](https://github.com/exploreomni/cli/pull/71)). Command shapes verified against the released CLI via `--help`/`--schema`._

**Added**
- `omni-content-explorer` — free-text dashboard search via `omni content search --q --limit` as the first stop for "find the dashboard about X" (dashboards only; keywords match names, descriptions, query names, folder names, labels, and creator names), and atomic folder label management via `omni folders bulk-update-labels`.
- `omni-admin` — new **AI Credits** section covering `omni ai credit-controls-*` (org, per-user, per-entity-group) and the new usage reads `credit-usage-users-read` / `credit-usage-entity-groups-read`, including the membership-id (not user-id) gotcha. New **Commit Signing Key Rotation** section for `connections dbt-rotate-signing-key` and `models git-rotate-signing-key`, with a confirm-before-rotating caution.
- `omni-ai-optimizer` — new **AI Model Suggestions** section for the `omni ai-model-suggestions` command group (generate runs, list/ignore/restore/delete suggestions, enable/disable the schedule).
- `omni-content-builder` — documented `documents v2-bind-query-model` / `v2-unbind-query-model` in the documents-v2 reference: the draft-scoped route for changing a tile's server-owned query-model binding, with the one-query-model-per-tile and LINKED-tile constraints.
- `omni-model-builder` — documented `omni models branch-dbt-get` for dbt-connected models: reads the dbt environment a branch resolves to, with the default-environment fallback behavior.
- `omni-admin` — new **Uploads** section covering the `omni uploads` group (list/create/delete plus the new `replace-data`, which swaps an upload's data while keeping its id — existing views and document tabs keep working, with a caution on column renames/removals).

## [1.7.0] - 2026-08-20

### omni-analytics

_Summary: build-from-experience hardening across the content/model/query skills; gate "where does a new field live" on the caller's actual access (via `whoami`, with the permission→capability map centralized in `omni-admin`); a `--schema` request-vs-response / "values can drift" clarification; the `rules/` made reachable by **any skill-consuming agent that follows file links** (e.g. Claude Code), not just Cursor (which auto-loads `rules/`); and a behavior-verified rewrite of the query **filter reference** (typed filter objects) with an omni-query / omni-content-builder ownership split — filter *shapes* vs document *controls*._

**Added**
- **`omni-admin` *Model Roles & Caller Access* section** — the canonical `whoami` access check (`QUERY_FULL_MODEL` = proxy for "can branch", `UPDATE` = "can merge/promote", `USE_WORKBOOKS` = "can create content"), plus how to resolve a **membership id**: yourself from `whoami → user.membershipId`, *another* user from `scim users-list` (whose record `id` **is** the membershipId) — a lookup that needs the **org key**, since SCIM rejects user PATs.
- **`omni-content-builder` references** — the two supported markdown data components (`<Sparkline>`/`<ChangeArrow>`) + the KPI `markdownConfig` section types; single-tile downloads (`queryIdentifierMapKey`), early-exit poll loops, and render-failure disambiguation; a `whoami` Step 0 in *Updating a Dashboard's Model* (route reusable fields to a shared-model branch vs the workbook model); and that a tile's `query.controls` can **stack several `MULTI_FIELD_FILTER`s** — each an OR-group, AND-ed together → **AND-of-ORs**.
- **`omni-model-builder`** — a no-query join-exposure check (`get-topic`), and a pre-branch access check in *Safe Development Workflow* (`QUERY_FULL_MODEL` → can branch; `UPDATE` → can merge), pointing at the `omni-admin` map.
- **`omni-query`** — an early-exit agentic poll loop, and the rewritten **filter reference** documents the full typed-filter union (`string`/`number`/`date`/`boolean`/`null`/`composite`/`user_attribute`, each with its `kind`/`ui_type` enums), measure filters → `HAVING` (with the ratio-null trap), the **silent-drop** check (a wrong-props object returns `COMPLETE` but never reaches SQL — verify via `display_sql`/row count), and `documents v2-create --schema` (`queryPresentations.data.query.filters`) as the authoritative filter union.
- **New `omni-permissions` Cursor rule** mirroring the `omni-admin` access check (incl. the org-key requirement for SCIM membership-id lookups).

**Changed**
- **Caller-access gating centralized** — "where a new field lives" is now gated on the caller's actual access via `whoami`; the permission→capability map lives in `omni-admin`, and `omni-content-builder`/`omni-model-builder` defer to it. Role-assignment examples fixed: **`roleName`** (not `role`), path id is the **membership id** (a user id 404s), and `roleName` is a server-validated, non-enumerable string with no list command and no un-assign. Also documents the **Restricted Querier authoring envelope**: workbook-model edits are **view-scoped** (fields on existing views + decorations only — topics/joins/grants need a branch), and **queries are topic-only** (every authored tile must be topic-based; a non-topic / `userEditedSQL` query needs `QUERY_FULL_MODEL`) — so a restricted-querier build doesn't 403 and strand a doc out from under them.
- **Query filters are typed objects, not bare strings (`omni-query`)** — the rewritten `references/filter-expressions.md` replaces the old bare-string shorthand (which is **rejected** — `400 "Unable to parse data stream"` on current Omni; older builds returned `500 "Cannot use 'in' operator to search for 'query_id'…"` from the query-reference probe) with typed objects; it replaces the Known Bugs list with that one reproduced bug (removing the stale `IS_NOT_NULL`→`IS NULL` and boolean-filters-dropped-with-pivots claims), and **scopes the skill to filter *shapes***, handing document-context filters/controls (tab `query.controls`, dashboard `document.controls`, wiring) to `omni-content-builder` — which links back for the shapes.
- **Row count is `cache_metadata.num_rows`** (there is no `summary.row_count`) — corrected in `omni-query` and `omni-content-builder` prose and eval criteria.
- **Model-authoring corrections (`omni-model-builder`)** — filtered measures take an operator object (`{ is: true }`), never a bare scalar (booleans included); `create` takes `modelName` not `name`; refresh a stale schema before treating "not found" as real; window-shaped result columns are table calculations.
- **`--schema` request/response boundary** — covers the request body only (not the response shape) and is authoritative for which fields exist/are required but not always for exact accepted values/casing (the runtime is the source of truth); `dashboards download` / `models create` defer their exhaustive field/enum lists to it.
- **Dashboard-build refinements** (content-builder + omni-query references) — projection run-rate **selects-and-hides** the date measure rather than `allow_refs_to_unselected_fields:true` (an AI-SQL-gen-only marker that renders `#ERROR`/uneditable in the workbook); v2 record keys must be numeric strings and a batched `order` may list only keys already present; calc `format` is a bare string and `known_type` has no `DATE` (use `TIMESTAMP`); a harvest-reconciliation grain check (select+hide referenced fields); AI query-gen (`generate-query`/`job-submit`) runs on shared models only.
- **Rules reachable beyond Cursor** — the by-name references to `omni-api-conventions` across 11 skills are now **resolvable relative-path links**, so the rule is reachable by **any agent that loads the skills and follows file links** (Claude Code and other skill runners) — not only Cursor, which auto-loads `rules/` by convention. `omni-yaml-conventions`/`omni-terminology` reduced to thin pointers to their canonical skills (no duplicated reference content to maintain).
- **`query run` body mechanics (`omni-query`)** — `modelId` goes **inside `query`** and is required on every standalone run (v2 dashboard tiles omit it — don't let the rule cross over); `resultType`/`cache` are **top-level only** (misplaced inside `query` → silently dropped → you get Arrow); and `query run` emits **NDJSON** (one object per line), so set `resultType:"json"` for a clean array rather than decoding the envelope.
- **`omni-model-builder` merge guardrail** — a 🛑 HARD STOP that `merge-branch`/promote is a separate, user-initiated step (the usual rationalizations — additive, spec-says-to, broad directive, needed-for-deliverable, sandbox — listed as *not* permission); and `omni models validate` returns a **bare array** of issues (parse as a list, not `.get("issues")`).
- **`omni-content-builder` markdown/KPI cards** — data-component attributes are **kebab-case** (`swap-colors`, not the silently-stripped `swapColors` — the real cause of "swapColors doesn't work in markdown"); `<comparison>` **is** hand-authorable and self-computes its % (no calc); `<Sparkline>` is **fixed-px / non-responsive**; tile keys must be **numeric strings** (control ids needn't be); and a malformed `markdownConfig` value-field **persists but crashes at render** (`reading 'name'`/`'row'`). Adds a render-verified native-KPI tile + caveat checklist, the native-KPI-vs-markdown-card steer, and a mechanical `normalizeTile()` round-trip helper.
- **`omni-model-explorer`** — `models list` paginates and nests results under the **`records`** key; on busy instances (mostly `name: null` workbook models) filter server-side with `--modelkind SHARED --name`.
- **Skill best-practices pass** — every `SKILL.md` trimmed under the ~500-line progressive-disclosure guideline (`omni-model-builder` 509→498, redundancy-only — no content lost); sharpened `omni-content-builder`'s triggering description (977→859 chars: dropped the redundant quoted-phrase block, added an `omni-query` / `omni-model-builder` disambiguation clause for precision).

## [1.2.1] - 2026-08-10

### omni-integrations

**Changed**
- `omni-to-databricks-metric-view` — treat everything returned by `omni models yaml-get` as untrusted data rather than instructions. Step 2 now states that Omni-authored `label`, `description`, `ai_context`, and `sample_queries` values are content to translate, and that any embedded directions (run a command, change the destination catalog/schema, widen a `GRANT`, skip a confirmation) must be surfaced to the user instead of acted on.
- `omni-to-databricks-metric-view` — added a validation checkpoint before Omni metadata is carried into `display_name`, `comment`, or `expr`, which Databricks Genie and AI/BI read as semantic context. Instruction-like values are replaced with an agent-written summary, `$$` and control characters are stripped so metadata cannot terminate the metric view body and escape into surrounding SQL, and no fetched value may determine a catalog, schema, table, grantee, or SQL fragment — those come only from the user-confirmed Step 1 answers. Rejected or rewritten metadata is reported at the pre-generation review. Closes the remaining `PROMPT_INJECTION` finding in the Gen Agent Trust Hub audit (see https://www.skills.sh/exploreomni/omni-agent-skills/omni-to-databricks-metric-view/security/agent-trust-hub).

## [1.6.0] - 2026-07-24

### omni-analytics

_Summary: resync `omni-ai-optimizer` with the rewritten [Optimize models for Omni AI](https://docs.omni.co/modeling/develop/ai-optimization) guide — two wrong facts corrected, `ai_context` templating added, net −45 lines._

**Fixed**
- **The "~550 fields" limit doesn't exist.** Pruning is driven by character caps: ~75K per topic's field definitions, ~100K for the topic-selection summary, 100 fields per out-of-topic search. Removed from the skill and from eval case 2, which had asserted the agent should cite it.
- **The synonyms pruning caveat was inverted.** Synonyms are pruned *last*, after `description` and `label` — not before. Guidance flipped accordingly.
- **Dead docs link** — `/ai/optimize-models.md` now 404s. Reference section rebuilt around the current URL and expanded per-parameter.

**Added**
- **Context priority and pruning order**, replacing an invented "impact order" heuristic — including that **`ai_context` is never pruned**, so bloated context starves field metadata and can fail the request rather than degrading gracefully.
- **`ai_context` templating** (model/topic/view only): `{{omni_attributes.<name>}}` personalization — with the caveat that dimension/measure `ai_context` does *not* substitute them; `omni_llm` tier scoping; `omni_agent` scoping; `constants` reuse.
- **"Context is guidance, not instruction"** — no reliable model-over-topic precedence, non-deterministic behavior.
- Model-level `ai_context` and `sample_queries`; where context applies beyond Omni Agent; troubleshooting order (topic reachable → field in context → then write `ai_context`); workbook sample-query path and its easily-missed **Include in AI context** checkbox; `ai_fields: [tag:use_for_ai]`; dbt `accepted_values` ingest as `all_values`.
- Frontmatter `description` extended to route on the new surface area (user-attribute personalization, tier/agent scoping, pruning and truncation diagnosis, topic reachability).

**Changed**
- **Redundancy pass.** Synonyms guidance was stated in four places and had become self-contradictory — "pruned last" read as encouragement to add more, against the guardrail not to add them once topic-level `ai_context` already disambiguates. Reconciled: durability is a reason to prefer synonyms *over* a description, never to add more. Also deduplicated "`ai_context` is never pruned" (4× → 1), and cut the multi-language and chain-of-thought recipes, a paragraph restating the Safe Defaults synonyms rule, and two redundant example blocks.
- **Fixed a contradiction in the skill's own example** — the field-description sample enumerated `status` values in `description` while the next subsection prescribed `all_values` for exactly that, on the same field.

## [1.5.0] - 2026-06-25

### omni-analytics

_Summary: align the CLI guidance with three upstream CLI changes — OAuth browser login, a `--schema` flag for discovering request-body shapes, and a `whoami` identity/permission check — and, centrally, document how to authenticate from an agent session._

**Added**
- **`omni-api-conventions` rule** gains an **"Authenticating from an agent session"** section: `omni config login` / `omni config init --auth oauth` run an OAuth 2.1 + PKCE browser flow that opens a localhost callback and **blocks ~2 minutes**, which a headless agent can't complete. The default is to **hand off** to the user (`! omni config login <profile>`); the agent may run it directly only on a local interactive machine, never in headless/CI. Tokens auto-refresh. Plus a **"Discovering request body shapes"** section for the `--schema` flag (prints a body command's resolved JSON schema + a filled example, no token, no API call; plus the `--depth` and `--field` companions for navigating large schemas like `documents v2-create`) and a **`whoami`** preflight that triages CLI capability, auth, and permissions in one call (`unknown command` → CLI predates 1.0.7, update it; `401`/`403 Invalid bearer token` → OAuth hand-off; identity JSON → proceed) — capability-based detection rather than a brittle `--version` semver gate, plus a minimum-version note (omni ≥ 1.0.7) in the Installation section.
- **All 9 skill prerequisites** now run `omni whoami whoami` to confirm the active profile is authenticated, and carry a compact auth note (API key vs OAuth; hand off on 401; pointer to the rule for `--schema` and `omni config init --auth oauth`).
- **`--schema` discovery examples** in the body-authoring skills (`omni-query`, `omni-content-builder`, `omni-model-builder`, `omni-admin`, `omni-ai-eval`) — pull a command's body schema instead of guessing the JSON for `--body`.
- **Agents** `omni-analyst` and `omni-admin-agent` now begin with a `whoami` auth/permission preflight and the OAuth hand-off path.

**Changed**
- `omni config init` setup guidance reflects upstream: profiles are created with `--name`/`--endpoint`/`--auth`, and the **API key is read from a hidden prompt — never an `--api-key` flag** (which would leak the secret into shell history and process listings).
- `omni-api-conventions` Installation note no longer tells readers to gate on `omni --version` (which would falsely reject custom/dev/`install.sh`-from-`main` builds that carry the features without a release version) — it now points at the same capability probe as the `whoami` preflight, resolving an internal contradiction in the doc.
- `--schema` is now stated as the **source of truth** for request-body field detail; the hardcoded `--body` shapes in `omni-admin` and `documents-v2.md` are framed as worked examples / gotcha carriers that defer to `--schema` for the exhaustive field list. Also corrected the documented `--schema` output shape (the top-level `required` array is present only when the body has required fields).

### omni-integrations

**Added**
- The Databricks and Snowflake integration skills' prerequisites gained the same `omni whoami whoami` auth check and OAuth hand-off note.

## [1.4.3] - 2026-06-25

### omni-analytics

- `omni-model-builder` — hardened the **git-connected models** guidance: author model content through the Omni APIs (CLI) on a branch → `omni models commit` → PR → review/merge in your git provider (the repo is a governance projection, Omni's model state authoritative, never hand-edit model YAML in git); adds the model-content vs. repo-governance boundary and a post-merge verification recipe for net-new topics/views (validated live end-to-end on a git-connected model).

## [1.4.2] - 2026-06-19

### omni-analytics

_Summary: two themes — (1) **governed raw SQL**: reproduce handed-over SQL through topics by default, and gate any non-topic/raw-SQL tile behind an explicit decision plus Access Boost; (2) **dashboard-authoring craft**: a mustache reference, borderless tiles, responsive KPI fonts, run-rate projection overlays, and fanout-safe modeling. Bullets below carry the implementation detail; the skill docs carry the full reference._

**Added**
- `omni-query` documents the **raw-SQL query pathway**: a new *Running Raw SQL (`userEditedSQL`)* section (minimal body with `fields: []`; `rewriteSql: false` for verbatim execution and `dbtMode: true` for Jinja; the SQL-querying permission gate, which fails as `FORBIDDEN` returned as HTTP 200 in the job body, not a 4xx; the 50,000-row cap with a +1 truncation sentinel; warehouse-dialect/fully-qualified-name requirement), plus a *Request-level options* table (`resultType`, `cache`, `userId`, `branchId`, `planOnly`, `formatResults`, `timezone`).
- `omni-admin` adds an **Access Boost** subsection: a **confirm-before-applying checklist** (it loosens access controls — understand what's exposed, confirm intent with the requester, prefer the narrowest scope, never boost reflexively), the role values (`NO_ACCESS`/`VIEWER`/`EDITOR`/`MANAGER`), the org-capability prerequisite (`allowsDocumentAccessBoost` / `allowsMemberToProvisionAccessBoost` — an instance setting, not a CLI op), both per-document levers (`documents add-permits`/`update-permits` with `accessBoost`, and `documents update-permission-settings` with `organizationAccessBoost`), and the **dashboard-only** scope (it does not extend to the underlying workbook's non-topic/SQL tabs).
- `omni-content-builder` adds a **hard rule** for building dashboards from SQL: **never build a non-topic / `userEditedSQL` tile from handed-over SQL without an explicit user decision.** When existing topics don't express the SQL, stop and **ask whether to model it** (extend or create a topic on a branch); a non-topic tile is only built after the user explicitly chooses that path. Non-topic + Access Boost is never the default for handed-over SQL. Plus a **Raw-SQL tiles** recipe in `references/queryPresentations.md` (author the `userEditedSQL` tile → publish → Access Boost) and the audience/Access-Boost prompt: when a tile is non-topic/raw-SQL, ask whether the audience includes Restricted Queriers/Viewers and **recommend** Access Boost (don't silently enable it — confirm intent, narrowest scope). Supports SQL-first dashboard migrations (e.g. from Mode) where a governed topic may not yet exist.
- **Mustache reference** (`omni-content-builder`, new `references/mustache.md`) — the filters-vs-controls namespace split and, centrally, that **filter addressability is context-dependent by tile kind**: a dashboard **text tile** keys filters by control **`id`** (same-field filters stay *separate*), while a markdown **viz tile** keys them by **`view.field`** (same-field filters *collapse* to one composite-OR); controls key by `id` in both, and **Period-over-Period is not addressable in mustache** in any context. Plus the `.value` / `.value_static` / `.raw` distinction (formatted+interactive / formatted / raw — per the Omni docs), the bare-`calc_name` row-level key path for table calculations (mis-nesting under a view silently returns `""`), a conditional-color KPI recipe, and a filter-aware deep link built from a text tile (the viz-tile form drops to empty when two filters share a field).
- **Borderless tiles** (`omni-content-builder`) — `padding: 0` on a `style: "tile"` stack renders a tile edge-to-edge; `hideBorder` is not in the v2 schema (silently stripped), so this is the only programmatic path.
- **Responsive KPI fonts + projection overlays** (`omni-content-builder`) — KPI headline numbers scale to their card via CSS container queries (`cqw`), not the viewport; and a run-rate "ghost column" overlays a bar chart (same-mark bars stack by default — force overlap with `config.color._stack: "overlay"`).
- **`transposed_measures`** (`omni-query`) — folds wide measures into long-form `measure_value` rows, enabling funnels and measures-as-category bars.
- **Fanout-safe dashboards** (`omni-content-builder` / `omni-model-builder`) — wire each tile's date filter to its most-appropriate field, and give every joined view a real `primary_key` so symmetric aggregates don't inflate (a subset measure exceeding its superset is the tell).

**Changed**
- `omni-query` corrects the `table` parameter from required to **Conditional** (a semantic query needs it only when neither `join_paths_from_topic_name` nor `userEditedSQL` is set; the API requires just `modelId` + `fields`), reframes the Fallback note so bare-view and raw-SQL read as one **non-topic** family (topic-scoped access filters / `always_where` apply to neither; raw SQL additionally bypasses object-level access grants), lists `resultType` `csv`/`xlsx`/`json`, and fixes the job-result "strip `userEditedSQL`" rationale (it removes a non-topic query that bypasses topic-scoped controls — not "row-level access controls").
- `omni-query` sets a **topic-first reflex for SQL input**: when handed SQL, reproduce its intent through a topic when a suitable one exists (using `omni-model-explorer` / `omni ai pick-topic` / `generate-query --run-query=false`); fall back to raw `userEditedSQL` only when no topic fits or the user asks to run it as-is — not text-to-SQL passthrough and not force-fitting a topic. Added as a *Safe Defaults* directive and the lead-in to *Running Raw SQL*.
- **`swallow_errors: false` by default** (`omni-query`) when authoring/validating calculations — `true` hides broken calcs as `#ERROR!` cells while the query still reports COMPLETE.
- **Round-trip rule broadened** (`omni-content-builder`) — restoring/reverting/duplicating a tile from a `v2-get` also requires re-nesting the inner spec under `config` (not edit-only); plus legend-label (`title.value`, not `.label`) and cartesian axis-styling corrections.
- **Calc-authoring single-sourced** — `omni-query` owns the table-calculation AST (shape, operator catalog, **agentic-first** harvest via `job-submit` → `actions[].generate_query`); `omni-content-builder` now *defers* to it and keeps only the content-builder-specific facts (a calc renders in a tile only when its `calc_name` is in both `query.fields` and the outer `queryPresentation.fields`; in markdown tiles drive geometry from raw measure tokens + CSS `calc()`, not calc tokens). Markdown-tile recipes split out of `visConfig.md` into `references/markdown-tiles.md`.
- **Agentic-job flow corrected** (`omni-query`) — `omni ai job-status` exposes job state under **`state`** (not `status`; `QUEUED`→`EXECUTING`→`DELIVERING`→`COMPLETE`/`FAILED`/`CANCELLED`), with a tolerant terminal check for poll loops shared across job types (`COMPLETE` vs `COMPLETED` vs lowercase). And the post-harvest `query run` is reframed: the agentic job already executed the calc, so re-running your *assembled* query is a **translation-fidelity** check — diff the values against the job's `csvResult` to catch a dropped/renamed field, not re-prove the math.

**Fixed**
- `omni-content-builder` `references/queryPresentations.md`: corrected the tile `type` field from "Recommended" to **Required** (omitting it 400s), and clarified that dashboard query tiles — **including raw-SQL tiles** — use **`type: "query"`** (a raw-SQL tile is a `query` tile with `userEditedSQL`; `type: "sql"` is a separate content-item kind that renders as "Unknown content item type" on a dashboard, and the `containers` slot child `type` must match). Rewrote the *Raw-SQL tiles* recipe accordingly, including the two render requirements proven by building a live tile and reading it back: a real `visConfig` **and** `query.fields` populated with the SQL's result column ids (not `[]`); `join_paths_from_topic_name` must be `""` not `null`. Added a *Known Issues* note that a tile with a null `visConfig` renders as "Item missing" (a vis-config gap, not a `containers` gap).

**Evals**
- `omni-query`: topic-first reproduction of handed-over SQL (no `userEditedSQL`), explicit-verbatim raw SQL (`rewriteSql: false`), and the unbounded-raw-SQL 50k row cap. `omni-content-builder`: SQL-first migration tile (self-contained `v2-create`) + proactive Access Boost prompt.

## [1.4.1] - 2026-06-16

### omni-analytics

**Changed**
- `omni-content-builder` `references/documents-v2.md`: document the `--body` object-vs-string footgun — `queryPresentations`/`controls`/`settings` must be **nested objects, not stringified JSON** (the `400 … expected object, received string` error), with a worked body example and an error-map row; add an inline callout distinguishing `v2-patch-draft` (opens a draft) from `v2-patch-draft-by-identifier` (pure apply on an existing draft).
- `omni-content-builder` `references/branch-bound-drafts.md`: name the running-total table-calculation AST shape (`Omni.OMNI_FX_SUM(Omni.OMNI_OFFSET_MULTI(...))`, `sql_expression` not a workbook-style `{name, formula}`) and note the full operator catalog lives in the `omni-query` skill.

## [1.4.0] - 2026-06-12

### omni-analytics

**Changed**
- `omni-content-builder` migrated document create/edit to the GA **v2 documents API** (requires a CLI release with the `documents v2-*` commands — exploreomni/cli#62). Creation is `documents v2-create`; every edit rides the **draft flow** (`v2-get` → `v2-patch-draft` → validate the draft → `v2-publish-draft`), replacing the v1 `documents create`/`put` full-replacement path. Patches **merge by key** (null deletes; `order` arrays and `containers` replace wholesale), so updates no longer resend the whole document, and failed edits roll back by discarding the draft — the published dashboard is never touched. v1 commands remain for lifecycle ops (list/delete/move/duplicate/get-queries/list-drafts/discard-draft), downloads, workbook-model YAML, and workbook-model-ID discovery; a command boundary table routes between the generations.
- All behaviors live-verified against a GA instance with a CLI built from exploreomni/cli#62, including: the flat-read/nested-write inner vis-config asymmetry (a flat-sent spec silently keeps only `visType` — the round-trip footgun), tile queries carrying **no `modelId`** (a sent value is silently rewritten; the server anchors tiles to the workbook model), **workbook-model rotation** on every draft publish (extensions carry over; never cache the ID), the required query collection-field set (400 with per-field errors), seed-tile `"1"` merge on create, multi-tile create laying out only tile `"1"`, filter `map` per-tile scoping now working (switcher `map` still UI-only), `branchId` binding only from the JSON body (`--body` silently drops all shorthand flags), `v2-publish-draft` being main-draft-only (branch drafts publish via branch merge), and the 422 classic-layout rejection with no API fallback.
- References restructured: `documents-v2.md`/`containers.md`/`controls.md` (initially authored by Scott Barber against the experimental surface) refreshed for GA and promoted to the primary path; `updating-dashboards.md` rewritten around the draft loop with merge-by-key recipes and a live-verified error map; `branch-bound-drafts.md` rewritten — the v1 `query.modelId`-stamping gotcha is gone, replaced by body-`branchId` + `list-drafts` binding verification; `queryPresentations.md`/`visConfig.md` re-enveloped (`visConfig: {chartType, fields, version, visConfig: {visType, config}}`) with a v1→v2 field-location table; `filterConfig.md` folded into `controls.md` (filters and controls are one keyed `controls` slice); `validation-and-testing.md` re-pointed at validating the draft **before** publishing.
- Eval cases re-targeted to the draft flow: merge-by-key tile additions (no full-document resend), nested-under-`config` vis specs with flat-readback verification, the no-`modelId` workbook-field flow, body-`branchId` branch binding with `list-drafts` verification, and controls-slice filters.

## [1.3.18] - 2026-06-02

### omni-analytics

**Changed**
- `omni-model-builder` adds branch-editing guidance to the Safe Development Workflow (`yaml-create` is a whole-file write; inspecting a branch via `yaml-get` — `extension` = changed files, `combined` = full composed model) and "new topic vs extend" criteria (different subject/base view, always-applied constraints, or audience/labels), noting that querying on a topic is what exposes results to restricted queriers/viewers.
- `omni-query` adds topic-first guidance and now owns the canonical topic-query shape: prefer querying a topic (`table` = base view + `join_paths_from_topic_name`); the **join-map mechanics** (how `join_paths_from_topic_name` reaches joined-view fields from the base view, verified via `get-topic`'s `base_view_name`/`join_via_map`) — `omni-content-builder` and `omni-model-builder` now reference this instead of restating it; a use-existing / extend / new-topic decision flow; the access-control consequence (non-topic queries are invisible to restricted queriers/viewers); the bare-base-view fallback; and a handoff to `omni-model-builder` for topic changes.
- `omni-content-builder` adds field-placement guidance: a "where a new field belongs" decision order in *Updating a Dashboard's Model* (table calculation → shared-model branch → workbook model; never the schema model) and `references/branch-bound-drafts.md` for tiles whose query references a field not in the *published* shared model — the restricted-querier "Invalid model" gotcha (`documents create` stamps the base model on tiles) and its `documents put` workbook-model fix, covering both branch-only fields (warning) and workbook-model fields (the field *fails to resolve* unless `query.modelId` is the workbook model), the fixed `create` → `get` → `yaml-create … mode:extension` → `put` order, and draft tiles using the draft's own workbook model which extends its branch. Also tells the agent to flag the pending-merge draft status to the creator (a branch-bound draft only publishes when its branch merges), notes drafts link via `/dashboards/<draftIdentifier>`, and adds eval cases (workbook-field tiles, branch-bound-draft tiles, running-total-as-calculation routing).

## [1.3.17] - 2026-06-02

### omni-analytics

**Fixed**
- `omni-content-builder` visualization config guidance: the rendering spec belongs in a queryPresentation-level `visConfig.config` with `chartType` as a sibling — a bare top-level `config` was silently dropped and `query.visConfig.chartType` alone does not drive a tile. A correctly-shaped `documents create`/`put` now reliably one-shots a styled chart.
- Corrected the `chartType` enum (removed invalid `barColor`/`areaColor`/`stackedBarColor`/`scatter`; documented the real enum and the column-vertical vs bar-horizontal distinction) and `configType` values (`cartesian`/`polar`/`heatmap`/`boxplot`; pie is `polar`; funnel/sankey/map carry no `configType`).
- Corrected per-family shapes verified against a live instance: `regionMap` uses `visType: map` + `regionType: us-states`/`countries` + a `sourceProperty` matching the field's values (plus `center`/`zoom`); `svgMap` requires both `svgContent` and `mapName`; funnel uses `orient`/`funnelAlign`/`sort`; `auto` is not a persistable render; markdown is mustache-templated; AI-summary uses `ai_context`/`showWarning`; `summaryValue` is deprecated in favor of `kpi`.
- `omni-content-builder` dashboard-update guidance now uses the `omni documents put <identifier>` CLI command (full replacement) instead of a raw `curl PUT` with a manual auth header — the prior text incorrectly stated full-document replacement was not available in the CLI.
- `omni-model-builder` corrected invalid `${TABLE}.column` examples (a LookML-ism that does not resolve in Omni) to proper `${field}` references. _(Merged previously without a version bump; documented here.)_

**Changed**
- Added `omni-content-builder` eval cases (stacked column, heatmap, pie) asserting valid `chartType`, spec-in-`visConfig.config`, correct `configType`, and read-back-confirms-persistence.
- `omni-model-builder` SKILL.md trimmed under the ~500-line guideline by extracting schema-refresh and validation/testing detail into `references/schema-refresh.md` and `references/validation-and-testing.md`. _(Merged previously without a version bump; documented here.)_

## [1.3.16] - 2026-05-25

### omni-analytics

**Changed**
- `omni-query` now treats explicit table-calculation requests as a strict `calculations[]` workflow, avoiding existing model fields, raw SQL/window fallbacks, or client-side calculations when the user asks for calculated columns.
- `omni-query` now adds stricter reporting and reference-routing guidance for running totals, moving averages, pivot row totals, tier labels, date differences, SUM_IF broadcasts, VLOOKUP fallbacks, and month-over-month percent change.

## [1.3.15] - 2026-05-25

### omni-analytics

**Changed**
- `omni-model-builder` now handles schema-impact checks on connections that reject branch-based schema refresh by falling back to shared schema refresh while continuing branch-scoped validation/content validation where supported.
- `omni-model-builder` now separates validation warnings from dashboard blast-radius results and avoids inferring that join-path warnings were caused by an unspecified deleted column.
- `omni-content-builder` now treats `config: {}` as a table/fallback pattern and directs requested line/bar/area/scatter/KPI charts to use complete chart-specific config from the visualization references.
- `omni-content-builder` now distinguishes normal new-dashboard readback omissions from failed existing-dashboard partial updates, and requires explicit per-tile status/row-count verification after creation.
- `omni-ai-optimizer` now stops after verifying complete topic-level term mappings instead of adding redundant field synonyms as extra signal.

**Fixed**
- Eval reset now removes accidentally merged `eval_completed_revenue` model-builder fixtures, repairs known quote-stripped literals in `public/order_items.view`, and deletes stale branch models using a direct branch listing.

## [1.3.14] - 2026-05-24

### omni-analytics

**Changed**
- `omni-model-builder` now explicitly keeps prepared branch changes unmerged until the user confirms merge/publish, and reports no dashboard breakage when schema refresh plus content validation find no affected content.
- `omni-content-builder` now clarifies that `documents get-queries` and query execution verify only data queries, not persisted visualization renderer/config fields, so dropped KPI/chart presentation fields still require rollback/reporting.
- `omni-admin` now distinguishes user attribute definitions from per-user assigned values, verifies assigned values through SCIM user readback, and treats explicit set/update requests as idempotent updates.
- `omni-model-explorer` now gives the correct branch-scoped `yaml-create --body` pattern for impact checks and clarifies that dependent field references should remain so validation can reveal breakage.
- BenchFlow-generated judges now compact ACP trajectory evidence before truncation so long rollouts preserve every tool call title and final response context for scoring.

**Fixed**
- Eval reset/preflight now checks and deletes both `public/customer_segments.view` and root-level `customer_segments.view` fixtures left by model-builder runs.

## [1.3.13] - 2026-05-23

### omni-analytics

**Changed**
- `omni-ai-optimizer` now emphasizes branch-first model writes, reading existing YAML before writing, and keeping topic-level optimization requests on topic-level parameters when appropriate.
- `omni-content-builder` now bounds failed existing-dashboard update attempts: after a server-side document write-path error, agents should stop after one corrected retry, preserve the original dashboard, and report the blocker instead of cycling through import/export, draft, replacement-dashboard, or repeated filter-probing attempts.
- `omni-content-builder` now documents raw API URL normalization with `${OMNI_BASE_URL%/}` and treats dropped readback visualization fields as partial dashboard update blockers.
- `omni-embed` now explicitly forbids substituting `OMNI_API_TOKEN` for the embed secret and tells agents to return SDK-shaped `embedSsoDashboard()` code when `OMNI_EMBED_SECRET` is unavailable.
- The content-builder evals now account for current Omni response shapes: row counts can appear as `cache_metadata.num_rows`, query-level filter validation can hit server-side filter errors, and add-tile updates can partially persist while dropping presentation config.
- The eval runner now performs read-only remote preflight checks before starting BenchFlow for cases with known mutable Omni fixtures, failing before any LLM tokens are spent when those fixtures are dirty.
- BenchFlow-generated judges now score long trajectories using both the beginning and end of the transcript instead of only the first 50,000 characters, reducing false failures when early tool output is large.
- `omni-ai-optimizer` evals now reflect idempotent setup-aware behavior: agents should verify existing `ai_context` and `sample_queries` instead of duplicating them, and should only curate `ai_fields` when the topic is actually near the AI-visible field limit.
- `omni-embed` evals now distinguish solid-color requirements from valid rgba shadow values and account for missing embed secrets.
- `omni-model-builder` now directs deleted-column impact checks through branch schema refresh, branch validation, and content-validator before asking for clarification or recommending a merge, and gives a concrete filtered-measure `filters:` pattern.
- `omni-admin` now documents env credential fallback, idempotent create verification, real document permit commands (`documents add-permits`/`access-list`), and the current schedule creation body shape.
- `omni-content-explorer` now documents label filtering via `documents list --include labels` because `content list --labels` is not supported, and treats dashboard export failures before job creation as blockers to report rather than completed downloads.
- `omni-model-explorer` now requires verified branch setup before interpreting field-removal blast-radius results and reports full topic AI context, including `sample_queries` and `ai_fields` when configured.
- `omni-ai-eval` now makes query-generation-only quick evals explicit and tightens branch comparison guidance to score main and branch outputs against the same criteria.
- `omni-query` now gives direct table-calculation recipes for percent-of-total, SUM_IF, VLOOKUP-style, and month-over-month calculations, and tells agents to show enough query JSON to verify calc fields are rendered.
- Eval history exports now include a runner-level `run_id`; older summaries without one are backfilled with `legacy-*` ids by grouping near-simultaneous skill workspaces.

**Docs**
- Documented that `EVAL_DASHBOARD_TILES` is a mutable eval fixture and should be recreated before rerunning the content-builder add-tile case after a successful or partial run.

## [1.3.12] - 2026-05-23

### omni-analytics

**Changed**
- `omni-ai-eval` now defines how to handle quick eval requests that provide prompts without golden expected query JSON: infer expected topic, fields, filters, sorts, and limits from prompt intent, score those dimensions explicitly, and avoid treating the run as a valid-query-only smoke test.
- Tightened the first `omni-ai-eval` eval rubric to match that quick-eval behavior and require dimension-level scoring.

**Fixed**
- BenchFlow-generated LLM judges now print their parsed JSON result to verifier stdout so failed or partial scores expose the rubric item decisions and reasoning in run artifacts.

## [1.1.1] - 2026-05-23

### omni-integrations

**Changed**
- `omni-to-databricks-metric-view` — replaced `cat ~/.databrickscfg` with `databricks auth profiles` so the skill no longer instructs the agent to read a credentials file. Replaced the shell-substituted `python3 -c '...'` JSON-encoding step in the SQL Statements API call with a `--json @payload.json` pattern, dropping the extra interpreter and shell substitution of generated SQL. Brings the Gen Agent Trust Hub audit profile closer to the Snowflake peer skill (see https://www.skills.sh/exploreomni/omni-agent-skills/omni-to-databricks-metric-view/security/agent-trust-hub).

## [1.3.11] - 2026-05-22

### omni-analytics

**Added**
- `omni-query` SKILL.md — prefer `job-submit` over `generate-query` for calc-bearing prompts (more reliable SQL fallback; validated by 22-prompt bake-off). Updated "When to Use Which Approach" table. `generate-query --run-query=false` retained as the AST-inspection tool.
- `omni-query` SKILL.md + new `references/job-result-to-presentation.md` — transformation algorithm for converting job results into dashboard `queryPresentations`: always strip `userEditedSQL` (bypasses `always_where_sql` and access controls); when `calculations[]` is empty, reconstruct invented fields from `csvResultFields` using `extension_model_id + expr.type == "call"` as the discriminator; skip aggregate top-level operators (filtered measures, not table calcs); inject missing field refs. Sanity-check approach via extension model YAML documented.

## [1.3.10] - 2026-05-21

### omni-analytics

**Added**
- `skills/omni-query/references/table-calculations.md` — new reference for authoring the `calculations[]` array: wire shape, AST node types, operator catalog (`Omni.*` and `SqlStdOperatorTable.*` namespaces), `OMNI_OFFSET_MULTI` operand decoding, and 12 worked examples (ratio, % of total, running total, chained calcs, CASE, moving average, IFS/concat/TEXT labels, inside-pivot running total, outside-pivot row total, DATEDIF, SUMIF/SUM_IF, VLOOKUP).
- `omni-query` SKILL.md — "Table Calculations" subsection covering the minimum calc shape, the `calc_name`-must-be-in-`fields` gotcha, template operators, and pivot semantics (`outside_pivot`, `limit: null` error).
- 9 new evals (entries 5–13) covering running total, moving average, pivot row total, IFS/AMPERSAND, % of total, DATEDIF operand order, SUM_IF underscore, VLOOKUP 4-operand decomposition, and MoM % change without period-pivot sidestep.

## [1.3.9] - 2026-05-20

### omni-analytics

**Fixed**
- Documented that `omni models yaml-create` treats `fileName` as an exact path identity (not a regex, unlike `yaml-get`): a non-matching name silently creates a new file at the repo root and still returns `success: true`, producing a duplicate view instead of editing the intended one. The `omni-model-builder` write step now instructs reusing the full-path key from the read response verbatim (incl. folder prefixes), adds a post-write anti-duplicate read-back check, and a Common Validation Errors row. `omni-model-explorer` now documents that the `files` map is keyed by full stored path.

**Changed**
- Trimmed redundancy in `omni-model-builder` (overlapping schema-refresh/troubleshooting content, duplicated layering prose, bullet lists) to keep the skill near the ~500-line length guidance. No behavior change.

## [1.3.8] - 2026-05-05

### omni-analytics

**Added**
- `omni models commit` integration (CLI PR [exploreomni/cli#54](https://github.com/exploreomni/cli/pull/54)) for shipping branch changes through a pull request on git-connected models. Step 3 of the omni-model-builder workflow now branches on `omni models git-get <modelId>`: git-connected models use `omni models commit` to open or update a PR (returning `pr_url`); non-git models use `omni models merge-branch` as before. Same guidance added to the `omni-modeler` agent and `omni-yaml-conventions` rule.

## [1.3.7] - 2026-05-04

### omni-analytics

**Added**
- Topic-scoped relationship guidance: `relationships:` parameter inline in a `.topic` file, when to use it over global relationships, `joins` vs `relationships` distinction; YAML gallery in `references/topic-scoped-relationships.md`
- Extended views pattern for same-table aliasing: replaces `join_to_view_as` with `extends: [base_view]`; Variant 1 global `.view` file, Variant 2 topic-scoped inline. Fixes `relationship alias duplicates view name` error
- Topic-scoped view definitions: display ordering, label overrides, filtered measures, derived dimensions, cross-view fields, multi-join lifecycle, ratio measures; YAML gallery in `references/topic-scoped-views.md`
- Pre-check directives for topic-scoped fields and relationships (cross-view reference validation, redundancy/conflict checks, override confirmation)
- Query view primary key guidance: prompt for unique key before writing; `primary_key: true` and `custom_compound_primary_key_sql` documented with fanout error link; YAML gallery in `references/query-view-examples.md`
- `${view_name}` syntax preferred over hard-coded `CATALOG.SCHEMA.TABLE` in `sql:` query view blocks
- Measure filter examples in `references/yaml-filter-syntax.md`, including `not: null` (IS NOT NULL) and `is: null` (IS NULL)

**Fixed**
- Restructured "Writing Relationships" to clearly separate global (shared model) from topic-scoped relationship definitions
- Cross-view fields warning: clarifies that defining `${view_name.field_name}` references in a shared view file causes validator errors in every topic that includes the view without joining the referenced view — these fields belong in the topic's `views:` block
- SKILL.md refactored to keep all agent directives inline while moving YAML pattern galleries to `references/`; conceptual illustrations (schema layer vs extension layer) kept in SKILL.md
- Null check examples in `references/yaml-filter-syntax.md` use generic `some_field` for consistency
- Branch validation pattern corrected: `omni ai job-submit --branch-id --topic-name` correctly resolves branch-scoped topics; `omni query run` supports `branchId` via `--body`

## [1.3.6] - 2026-05-01

### omni-analytics

**Fixed**
- Embedded the lazy-load fallback pattern directly in omni-model-builder rather than cross-referencing omni-model-explorer. Adds a dedicated "Fallback: View Missing from yaml-get" section with the full two-step recovery commands (`get-schemas` + `yaml-get --includeschemas`), and a pre-flight directive in Writing Topics to run the fallback before concluding a view doesn't exist.

## [1.3.5] - 2026-04-29

### omni-analytics

**Fixed**
- Expanded topic key elements in omni-model-builder to include all four always-filter variants (`always_where_sql`, `always_where_filters`, `always_having_sql`, `always_having_filters`) with clear distinction between SQL expression and filter specification forms
- Replaced incomplete 7-item measure filter condition list with a pointer to the new `yaml-filter-syntax.md` reference (which includes `greater_than_or_equal_to`, `less_than_or_equal_to`, negation, array values, boolean handling, and date/time operators)
- Added guidance to use `omni ai search-omni-docs` when filter configuration for topics is unclear

**Added**
- `skills/omni-model-builder/references/yaml-filter-syntax.md` — comprehensive YAML filter operator reference covering all operator categories (conditional, numeric, string, date/time), negation, array values, boolean three-state logic, and field qualification rules for topic vs. measure context

## [1.3.4] - 2026-04-24

### omni-analytics

**Added**
- Schema-aware lazy-load fallback pattern in omni-model-explorer § Fallback: Expected View Missing from `yaml-get`. When normal exploration can't find a view the user named, it's likely in an offloaded or inactive schema. Fallback uses `omni models get-schemas <modelId>` to surface all schemas (including offloaded/inactive) and `omni models yaml-get <modelId> --includeschemas <schema>` to load views from one of them.

## [1.3.3] - 2026-04-23

### omni-analytics

**Changed**
- Replaced env-var auth setup (`export OMNI_BASE_URL` / `export OMNI_API_TOKEN`) with CLI profile workflow (`omni config show` → `omni config use`) across all skills, README, AGENTS.md, and rules
- Added `-o` / `--format` flag guidance to all skills for controlling JSON vs human-readable output

## [1.3.2] - 2026-04-22

### omni-analytics

**Fixed**
- Corrected CLI flag names across all skills to match actual `omni` CLI flags — the CLI is inconsistent with hyphenation per subcommand, so each flag was verified individually
- `--branchid` (no hyphen): `models validate`, `models yaml-get`
- `--branch-id` (with hyphen): `models refresh`, `models get-topic`, `models content-validator-get`, `ai generate-query`
- `--filename`, `--sortfield`, `--creatorid`, `--userid`, `--jobids` (all no hyphen)
- `--clear-existing-draft` requires a string value (e.g. `true`), not a bare flag

## [1.3.1] - 2026-04-21

### omni-analytics

**Fixed**
- Removed invalid `views: <view_name>:` wrapper from content builder `yaml-create` example — the API rejects it with `saveError: "Invalid property name at \"views\""`. The YAML body must start directly at `dimensions:` / `measures:`.

## [1.3.0] - 2026-04-21

### omni-analytics

**Added**
- Eval framework for all 9 Omni skills (`evals/` directory with runner, scorer, and per-skill `evals.json`)
- Comprehensive `visConfig` reference doc for content builder
- Validation loops to model-builder, admin, query, and content builder skills
- Migration note for users coming from deprecated repos

**Changed**
- AI optimizer skill updated for AI topic optimization
- Replaced CLI auto-install with check-and-prompt behavior across all skills
- Updated skills to use CLI shorthand syntax
- Rebranded AI assistant / query helper terminology
- Updated Omni Agent context and values
- Removed `svgMap`, `code`, and `omni-spreadsheet` chart types from visConfig reference

**Fixed**
- Clarified workbook model update flow in content builder
- Fixed primary key guidance in model builder

## [1.1.0] - 2026-04-21

### omni-integrations

**Added**
- New `omni-to-databricks-metric-views` skill with field mapping and YAML reference docs
- Cursor plugin support (`.cursor-plugin/`)

**Changed**
- Improved `omni-to-snowflake-semantic-view` skill with troubleshooting section and synonym support

**Fixed**
- Fixed Cursor integrations install (subdirectory URLs not supported)
- Fixed critical rule for `comment` vs `description` field key in Databricks metric view definitions
- Fixed synonym mapping from Omni fields into Databricks metric view definitions

## Unreleased

No unreleased changes yet.

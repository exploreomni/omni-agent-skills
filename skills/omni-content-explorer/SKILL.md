---
name: omni-content-explorer
description: Find, browse, and organize content in Omni Analytics — dashboards, workbooks, folders, and labels — using the Omni CLI. Use this skill whenever someone wants to find an existing dashboard, search for content, list workbooks, browse folders, see what dashboards exist, find popular reports, download a dashboard as PDF or PNG, set an alert on a dashboard tile, favorite content, manage labels on documents, or any variant of "find the dashboard about", "what reports do we have", "show me our dashboards", "where is the sales report", "download this dashboard", or "alert me when this changes". This skill locates and organizes content; to inspect what a dashboard tile actually queries — its fields, filters, and sorts — use omni-query.
---

# Omni Content Explorer

Find, browse, and organize Omni content — dashboards, workbooks, and folders — through the Omni CLI.

## Prerequisites

```bash
omni config list     # several profiles? ask the user which, then: omni config use <name>
omni whoami whoami   # confirms auth and lists your permissions
omni update check -o json 2>/dev/null || true   # updateAvailable: true? tell the user and share both upgrade commands
```

> If `omni` isn't installed, ask the user to install it ([CLI README](https://github.com/exploreomni/cli#readme)). On an auth error: a set `OMNI_API_TOKEN` overrides the profile, so retry once without it (`env -u OMNI_API_TOKEN omni whoami whoami`); otherwise follow `omni agent-help` (*Auth*) to have the user sign in.

## Discovering Commands

```bash
omni content --help     # Content operations
omni documents --help   # Document operations
omni folders --help     # Folder operations
```

> **Tip**: Use `-o json` to force structured output for programmatic parsing, or `-o human` for readable tables. The default is `auto` (human in a TTY, JSON when piped).

## Known Issues & Safe Defaults

- `omni content list --labels <name>[,<name>]` filters **dashboards and apps** by label (CLI ≥ 1.5.0). Without `--scope` it returns organization content only, so restricted content with the label is left out without warning. `--scope restricted` also needs `--creator-id <userId>` (400 without it), so restricted content is listed one creator at a time. For workbook-only documents, which `content list` does not return, fall back to `omni documents list --include labels -o json` and filter client-side on the `labels` array.
- Some dashboard exports can fail before a job is created, for example with `Cannot use 'in' operator to search for 'query_id' in ...`. If `omni dashboards download` returns an error and no job ID, do not call `download-status` or claim the export completed. Report the dashboard identifier, the exact API error, and that no downloadable job was created.

## Searching Content

For "find the dashboard about X", reach for free-text search first (CLI ≥ 1.1.2):

```bash
omni content search --q "revenue" --limit 25
```

`--q` keywords are matched against names, descriptions, query names, folder names, labels, and creator names. `--limit` caps results at 1–25. Each result carries `identifier`, `name`, `description`, `folderPath`, `tileNames`, `verified`, and a ready-made `url` — link the user straight to it. Search covers **dashboards and apps** (CLI ≥ 1.5.0); each result's `type` is `dashboard` or `app`, and only dashboard results can be scheduled. Workbook-only documents don't surface here, so fall back to `omni content list` / `omni documents list` filtering when the target may not have a dashboard.

## Browsing Content

### List All Content

```bash
omni content list
```

### With Counts and Labels

```bash
omni content list --include '_count,labels'
```

### Filter and Sort

```bash
# By label (CLI ≥ 1.5.0) — comma-separated label names.
# Covers dashboards and apps; workbook-only documents are not returned by content list,
# so for those fall back to `omni documents list --include labels -o json` + client-side filter.
omni content list --labels "Weekly Digest,Finance"
omni content list --labels "Weekly Digest,Finance" --scope restricted --creator-id <userId>   # the default scope is organization only

# Sort by popularity
omni content list --sort-field favorites

# Sort by recency (content list sorts by name or favorites only)
omni documents list --sort-field updatedAt --sort-direction desc

# Only documents updated since a point in time (CLI ≥ 1.9.0). A point-in-time filter,
# not a change feed: a poller passes a value a margin behind the last run (and tolerates
# repeats), not the latest `updatedAt` it saw, since that stamp is written on change.
omni documents list --updated-after 2026-12-01T00:00:00Z --sort-field updatedAt --sort-direction asc
```

### Pagination

Responses include `pageInfo` with cursor-based pagination. Fetch next page:

```bash
omni content list --cursor <nextCursor>
```

## Working with Documents

### List Documents

```bash
omni documents list

# Filter by creator
omni documents list --creator-id <userId>
```

Use each record's `identifier` for API calls. `hasDashboard` / `hasApp` tell a workbook-only document from a dashboard or app. Read a document with `omni documents v2-get`, not `documents get`: the v1 `get` only works on dashboards, and on a workbook-only document it returns a 404 ("Dashboard with id … does not exist") even though the document exists. `get-queries` works on any saved document; `omni documents list --schema` has the full record shape.

### Get Document Queries

Retrieve query definitions powering a dashboard's tiles:

```bash
omni documents get-queries <identifier>
```

Useful for understanding what a dashboard computes and re-running queries via `omni-query`.

## Folders

```bash
# List
omni folders list

# List only the caller's favorited folders (CLI ≥ 1.5.0; org-scoped keys must also pass --user-id)
omni folders list --include onlyFavorites

# Get a single folder (CLI ≥ 1.5.0). Returns the fields the API can set;
# owner and access still come from `omni folders get-permissions <folderId>`.
# 404 means the folder does not exist *or* the caller cannot view it.
omni folders get <folderId>

# Create
omni folders create "Q1 Reports" --scope organization
```

## Labels

```bash
# List labels
omni labels list

# Find documents with a label
omni documents list --include labels -o json

# Add label to document
omni documents add-label <identifier> <labelName>

# Remove label
omni documents remove-label <identifier> <labelName>

# Add/remove labels on a folder in one atomic call (CLI ≥ 1.1.2).
# Labels must already exist in the organization.
omni folders bulk-update-labels <folderId> --body '{ "add": ["Q1"], "remove": ["Draft"] }'
```

## Favorites

```bash
# Favorite a document
omni documents add-favorite <identifier>

# Unfavorite a document
omni documents remove-favorite <identifier>

# Favorite a folder (CLI ≥ 1.5.0). Both calls are idempotent.
omni folders add-favorite <folderId>
omni folders remove-favorite <folderId>
```

## Dashboard and App Downloads

```bash
# Start download (async)
omni dashboards download <identifier> --body '{ "format": "pdf" }'

# Poll with the start response's `job_id` (snake_case; reading `jobId` gives None)
omni dashboards download-status <identifier> <job-id>
```

`omni dashboards download --schema --field format` lists the formats.

**Apps download separately** (CLI ≥ 1.5.0). `omni dashboards download` renders dashboards; a published app uses the parallel `omni apps` family. Same `download` → `download-status` → `download-file` async flow (also keyed on snake_case `job_id`); a job is visible only to the user it runs as, so pass the same `--user-id` through all three calls when using an org-scoped API key.

```bash
omni apps download <identifier> --body '{ "format": "pdf" }'
omni apps download-status <identifier> <job-id>
omni apps download-file <identifier> <job-id>
```

Formats are in `omni apps download --schema --field format`; full-app `csv` is a ZIP of one CSV per query. Queries on models the user cannot query are left out of the file without an error, so a file missing sheets is an access issue, not a failed job.

## Alerts

An alert is a schedule with a condition on one tile of an existing dashboard: it runs on its cron and delivers only when the condition holds. Any user who can schedule the dashboard can create one; it needs no admin rights. Add `conditionType` (`RESULTS_PRESENT`, `RESULTS_MISSING`, `RESULTS_CHANGED`, `RESULTS_UNCHANGED`) and `conditionQueryMapKey` (the watched tile's key in `queryPresentations.data`) to the `schedules create` body; each requires the other. Confirm field names with `omni schedules create --schema` first.

- **An alert sends messages to people.** Confirm the recipients with the user before creating one.
- **The tile decides whether the alert is useful.** Shaping it is builder work: `omni-content-builder` → *Tiles an alert can watch*.

The condition table, a create example, and cron timing: [references/alerts.md](references/alerts.md). For plain scheduled deliveries and recipients, see **`omni-admin`** → *Schedules*; to build or change the watched tile, see **`omni-content-builder`**.

## URL Patterns

Construct direct links to content:

```
Dashboard: {OMNI_BASE_URL}/dashboards/{identifier}
Workbook:  {OMNI_BASE_URL}/w/{identifier}
```

The `identifier` comes from the document's `identifier` field in API responses. Always provide the user a clickable link after finding content.

## Search Patterns

When scanning all documents for field references (e.g., for impact analysis), paginate with cursor and call `omni documents get-queries <identifier>` for each document. Launch multiple query-fetch calls in parallel for efficiency. For field impact analysis, prefer the content-validator approach in `omni-model-explorer`.

## Docs Reference

- [Content API](https://docs.omni.co/api/content.md) · [Documents API](https://docs.omni.co/api/documents.md) · [Folders API](https://docs.omni.co/api/folders.md) · [Labels API](https://docs.omni.co/api/labels.md) · [Dashboard Downloads](https://docs.omni.co/api/dashboard-downloads.md) · [Schedules API](https://docs.omni.co/api/schedules.md)

## Related Skills

- **omni-query** — run queries behind dashboards you've found
- **omni-content-builder** — create or update dashboards
- **omni-embed** — embed dashboards you've found in external apps
- **omni-admin** — manage permissions on documents and folders

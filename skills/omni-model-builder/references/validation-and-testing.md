# Validating and Testing Branch Changes

Full reference for Step 2 of the model-builder workflow. Every YAML write must be validated and tested before merging — silent failures are common: a field can be valid YAML yet produce wrong results or broken queries.

## Run model validation

```bash
omni models validate <modelId> --branch-id <branchId>
```

Check the response:
- The response is a bare list of issues (shape: `omni models validate --schema`); `[]` = clean.
- If any issue has `is_warning: false`, it's an error — fix before proceeding
- Common errors: broken column references, duplicate field names, invalid SQL syntax, missing join paths
- If `auto_fix` is present, review the suggestion before applying

## Triage validation errors

Triage validation errors — most aren't yours. On a fresh/inherited model, blocking `not found` errors (missing table/view/column) usually mean a stale schema: run a schema refresh (`omni models refresh <modelId>`) first — it clears them; a `not found` that persists after refresh is real (connection lacks DB access, or a genuinely broken reference). For what remains, baseline before your change (or filter issues by `yaml_path`) and treat as blocking only the new errors referencing your changed files — report the pre-existing ones, don't chase them.

## Test new/modified fields with a query

Run a query that exercises the fields you just created or modified:

```bash
omni query run --body '{
  "query": {
    "modelId": "<modelId>",
    "table": "your_view",
    "fields": ["your_view.new_dimension", "your_view.new_measure"],
    "limit": 10,
    "join_paths_from_topic_name": "your_topic"
  },
  "branchId": "<branchId>"
}'
```

> Two complementary validation tools:
> - `omni query run` — structured validation using explicit field expressions; use to precisely test specific dimensions, measures, and join paths
> - `omni ai job-submit <modelId> "<question>" --branch-id <branchId> --topic-name <topicName>` — natural language validation; use to confirm the topic answers business questions correctly against live branch data. `omni ai generate-query --run-query true` does not resolve branch-only topics at execution time and should not be used for branch validation.

What to check:
- No error in response — if the query returns an error, the field SQL is broken (bad column reference, wrong aggregate, dialect mismatch)
- `cache_metadata.num_rows` > 0 — confirms the field resolves to actual data (the row count is `cache_metadata.num_rows`; there is no `summary.row_count`)
- Values look correct — spot-check that a `sum` isn't returning a `count`, that a boolean dimension returns true/false (not 0/1 unexpectedly), etc.
- Joins work — if your field references another view (e.g., `${users.id}`), include fields from both views to confirm the join resolves

## Test the join path (if you modified a relationship or topic join)

Build the validation query on the topic — `table` = base view + `join_paths_from_topic_name` (joined-view fields resolve through the topic's join map). For the full query shape and how the join map works, see `omni-query`'s *Build queries on a topic*.

```bash
omni query run --body '{
  "query": {
    "modelId": "<modelId>",
    "table": "base_view",
    "fields": ["base_view.id", "joined_view.some_field"],
    "limit": 10,
    "join_paths_from_topic_name": "your_topic"
  }
}'
```

A working join returns rows with data from both views. A broken join returns an error or null values in the joined columns.

### Confirm a joined view's fields are EXPOSED (no-query check)
A topic-scoped relationship can be valid (and `models validate` passes) while the joined view's fields are not exposed — exposure also requires the view's `joins`/view entry. To verify exposure without running a query (the only option on query-restricted instances):

```bash
omni models get-topic <modelId> "<topicName>" --branch-id <branchId>
```

This returns the topic's full resolved field set, joined-view fields included. Search the response for the field name — present means it's queryable; absent means the view is joined but not exposed (add its `joins`/view entry). This is the authoritative exposure check: `validate` passes either way, and `generate-query` is unreliable for discovery (it proposes/hallucinates fields and lags branch edits).

## Check the content a branch would break

Run the [content validator](https://docs.omni.co/api/content-validator.md) on the branch when a change removes, renames or redefines a field, view, topic or join that dashboards may use:

```bash
omni models content-validator-get <modelId> --branch-id <branchId> --content-filter-mode WITH_ISSUES
```

- An empty `content` means no issues were found in the documents checked. Issue kinds and the response shape: `omni models content-validator-get --schema`.
- The run leaves out documents in users' personal folders, so a break there stays hidden. Tell the user, and ask whether to check those too; if so, run it again with `--include-personal-folders true`.
- A document the caller can't open comes back named `[Content not accessible]`, its queries `[Query not accessible]`. Report it by `identifier` and owner.
- Before calling a model clean, see the references-only case in [schema-refresh.md](schema-refresh.md).
- A branch run leaves out unpublished drafts. Check one by planning its queries with `branchId` (`omni-query`).
- Run it again without `--branch-id` to see the issues main already has.

## Verify the field appears in the model

```bash
# Check the topic to confirm new fields are listed
omni models get-topic <modelId> <topicName> --branch-id <branchId>

# Or read back the YAML you just wrote
omni models yaml-get <modelId> --file-name your_view.view --branch-id <branchId>

```

Confirm your new fields are listed in the response. If they're missing, the YAML write may have silently failed (e.g., wrong `fileName`, malformed YAML string) — or the view may live in an offloaded schema that `yaml-get` doesn't surface. Before concluding a view doesn't exist, run the lazy-load fallback (see [Fallback: View Missing from yaml-get](troubleshooting.md#fallback-view-missing-from-yaml-get)).

> Confirm you didn't create a duplicate. `success: true` means accepted, not that it hit the intended file (see SKILL.md → Step 1). Re-list files and check the same view name doesn't now exist at two paths (e.g. `MARTS/foo.view` and `foo.view`); if it does, delete the stray one with `omni models yaml-delete <modelId> --file-name <file> --mode extension` (add `--branch-id` on a branch; empty `yaml` leaves it in the model) and re-write with the full-path key.

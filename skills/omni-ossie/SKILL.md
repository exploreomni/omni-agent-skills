---
name: omni-ossie
description: Export and import Omni Analytics semantic models in Apache Ossie (Open Semantic Interchange / OSI) format with omni models ossie-export and omni models ossie-import. Use this skill whenever someone wants to export an Omni model or topic to Apache Ossie YAML or JSON, import an Apache Ossie or OSI semantic model file into an Omni branch, dry-run or resolve conflicts on an Ossie import, inspect an Ossie conversion or security report, or round-trip semantic models between Omni instances or Ossie-compatible tools — including phrasings like "export this topic to Ossie", "import this OSI file into Omni", "produce a vendor-neutral semantic model from Omni", or "dry-run this Ossie YAML". Only for running Omni CLI Ossie exports and imports (conceptual spec questions outside Omni are out of scope); for editing Omni YAML directly use omni-model-builder.
---

# Omni Ossie

Export Omni semantic models to Apache Ossie (Open Semantic Interchange) and import Apache Ossie files into an Omni model branch with `omni models ossie-export` and `omni models ossie-import`.

## Prerequisites

```bash
omni config list     # several profiles? ask the user which, then: omni config use <name>
omni whoami whoami   # confirms auth and lists your permissions
omni update check -o json 2>/dev/null || true   # updateAvailable: true? tell the user and share both upgrade commands
```

> If `omni` isn't installed, ask the user to install it ([CLI README](https://github.com/exploreomni/cli#readme)). On an auth error: a set `OMNI_API_TOKEN` overrides the profile, so retry once without it (`env -u OMNI_API_TOKEN omni whoami whoami`); otherwise follow `omni agent-help` (*Auth*) to have the user sign in.

Requires CLI ≥ 1.8.0 and model permissions matching the operation (read for export; Modeler / `QUERY_FULL_MODEL` to branch and import).

## Discovering Commands

```bash
omni models ossie-export --help     # Export flags (--scope, --topic, --extensions, --param-format, --branch-id)
omni models ossie-export --schema   # Query params and response shape (ossie_model, report)
omni models ossie-import --help     # Import flags
omni models ossie-import --schema   # Request body fields (ossieModel, branchId, dryRun, onConflict, baseView, topicName) and response shape
```

## Known Issues & Safe Defaults

- The routes live under `/api/unstable/models/{modelId}/ossie` (CLI ≥ 1.8.0). Because the API is unstable, inspect `--help` and `--schema` before relying on field names or defaults.
- Access rules never travel in either `--extensions full` or `--extensions none`. Always inspect and report `report.security` before the user shares an exported Ossie file externally.
- Use `--param-format yaml` or `--param-format json` to choose the format of `ossie_model` inside the JSON response. `--format` / `-o` is the global CLI output flag.
- Always run `ossie-import` with `dryRun: true` first. Review `files`, `refused`, `report.items`, and `validation_issues`, then confirm with the user before saving to a branch.
- `ossie-import` returns HTTP 200 even when `refused: true` or when nothing is written (`saved: false`, `files: []`). Always check `saved`, `refused`, `files`, `report.items`, and `validation_issues` instead of trusting exit code 0.
- `import.view_conflict` (an existing view name pointing to a different warehouse table or schema path) is *not* overwritten even with `onConflict: "replace"`. Omni skips the dataset (`imported: false`), and if every dataset conflicts the call returns `refused: false` with `files: []`. Fix the dataset `source` or view name in the Ossie file rather than retrying with `replace`.
- `import.base_view_ambiguous`: when an Ossie file has no Omni topic extension (such as an `--extensions none` export or an external Ossie file) and no single dataset is the start of every relationship, *no topic is written* even though the item carries `imported: true`. Pass `baseView` (and optionally `topicName`) when a topic should be created.
- Imports are branch-only and all-or-nothing (every file or none). Calling `ossie-import` with `dryRun: false` and no `branchId` on a shared model fails with 400.
- Never merge or promote the import branch on your own initiative. Report the branch name, branch ID, written files, report items, and validation status; merge only when the user explicitly asks, following `omni-model-builder`'s merge rules.

## Exporting a Model to Apache Ossie

1. Find the `<model-id>` (and topic name, if scoping to one topic) with `omni-model-explorer`.
2. Pick `--scope` and `--extensions` based on intent:
   - `--scope topics` (default for whole-model sharing): every view used by a non-hidden topic.
   - `--scope topic --topic <topic-name>`: one topic's views, joins, exposed fields, description, and AI context.
   - `--scope all`: every non-ignored view, including schema-only tables.
   - `--extensions full`: embeds Omni YAML under `nonportable_extensions` for lossless Omni-to-Omni round-trips.
   - `--extensions none`: strips Omni extensions for sharing outside Omni.
3. Run the export and inspect `report` before handing over `ossie_model`:

```bash
omni models ossie-export <model-id> \
  --scope topic --topic <topic-name> \
  --extensions none \
  --param-format yaml \
  -o json > ossie-export.json
```

Extract the Ossie text and review the conversion and security reports:

```bash
jq -r '.ossie_model' ossie-export.json > model.ossie.yaml
jq '{summary: .report.summary, security: .report.security, items: .report.items}' ossie-export.json
```

Report to the user:
- `report.summary` counts (`datasets`, `fields`, `metrics`, `relationships`, `portable`, `dialect_only`, `omni_only`, `not_exported`).
- Any `report.items` where `outcome` is `not_exported`, `omni_only`, or `dialect_only`, plus notable `note.*` warnings (such as `note.assumed_many_to_one` or `note.to_side_not_unique`).
- Every entry in `report.security` — explain clearly that those access grants, access filters, masking rules, or always-applied topic filters are not enforced by the Ossie file.

Add `--branch-id <branch-id>` to export an unmerged branch instead of the shared model.

## Importing an Apache Ossie File into Omni

### 1. Dry-run first

Pipe the Ossie YAML or JSON file into `--body -` with `dryRun: true` (no branch is needed for a dry run):

```bash
jq -Rs '{
  ossieModel: .,
  dryRun: true,
  onConflict: "fail"
}' model.ossie.yaml | omni models ossie-import <model-id> --body - -o json
```

### 2. Inspect the dry-run response

Check every field before creating a branch or saving:
- `files`: list each `action` (`create` or `update`) and `file_name` (and inspect `yaml` for unexpected edits).
- `refused`: if `true`, nothing would be written. Read `report.items` for `import.conflict` and `import.view_conflict`:
  - `import.conflict`: the model already defines that field, metric, relationship, or topic differently. Ask the user whether to re-run with `onConflict: "skip"` (keep existing Omni definitions, write everything else) or `onConflict: "replace"` (overwrite conflicting definitions from the Ossie file).
  - `import.view_conflict`: an existing view name maps to a different table/schema path. `onConflict: "replace"` will not overwrite it; align `source` or the dataset name in the Ossie file first.
- `report.items`: flag every item with `imported: false`, and check for `import.base_view_ambiguous` — if a topic should be written, re-run the dry run with `baseView` (and `topicName` if desired).
- `validation_issues`: report errors (`is_warning: false`) and warnings (`is_warning: true`). Note that `validation_issues` includes pre-existing issues on the target model.

### 3. Save to a branch after user confirmation

Once the user confirms the dry-run plan and conflict strategy, create a branch (or confirm an existing branch still exists with `omni models list --model-id <model-id> --include activeBranches`):

```bash
BRANCH_ID=$(omni models create-branch <model-id> --name "import-ossie-<name>" -o json | jq -r '.model.id')

jq -Rs --arg branchId "$BRANCH_ID" '{
  ossieModel: .,
  branchId: $branchId,
  dryRun: false,
  onConflict: "fail"
}' model.ossie.yaml | omni models ossie-import <model-id> --body - -o json
```

Verify `saved: true`, `refused: false`, and `validation_issues` in the response. If `saved` is `false`, inspect `refused`, `files`, and `report.items` and report why nothing was written.

### 4. Verify and hand off

- Optionally validate or run a test query against the branch (`omni models validate <model-id> --branch-id "$BRANCH_ID"` and `omni-query`) to confirm imported views and metrics resolve cleanly.
- Summarize the branch name, branch ID, files created or updated, any non-imported report items, and validation status.
- Ask before merging; if the user approves a merge (or git PR), follow `omni-model-builder` (*Ship*).

## Related Skills

- `omni-model-explorer`: find the target model ID, existing views, and topic names before exporting or importing
- `omni-model-builder`: edit imported YAML files, resolve model validation issues, and merge or open a PR for the import branch
- `omni-query`: test imported fields and metrics on the branch before merging
- `omni-ai-optimizer`: add or tune AI context on imported topics
- `omni-bi-import`: migrate full BI tool workbooks and dashboards (Tableau, Power BI, Looker, Sigma) into Omni

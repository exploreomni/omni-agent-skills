# Hub-and-spoke and shared extensions

A change can reach more than one model when models build on each other: a hub that other shared models extend, or a shared model with extensions. This page covers how to tell which setup a model is in, where a change goes, and how to stage, check and merge a change that spans models.

## Contents

- [Which setup am I in](#which-setup-am-i-in)
- [Where a change goes](#where-a-change-goes)
- [What a hub change does to a spoke](#what-a-hub-change-does-to-a-spoke)
- [Stage one org-wide branch](#stage-one-org-wide-branch)
- [Check every spoke](#check-every-spoke)
- [Merge the hub first](#merge-the-hub-first)
- [Branches of a shared extension](#branches-of-a-shared-extension)

## Which setup am I in

A hub is a shared model that other shared models name in `extends:`; those models are its spokes. A shared extension is a separate model layered on one shared model.

| The model is | How to tell |
|---|---|
| A spoke | Its `model` file has `extends:`, listing each hub by model name: `omni models yaml-get <modelId> --file-name model`. |
| A hub | Another shared model's `model` file names it in `extends:`. Nothing in the hub's own files or its `omni models list` record says so: read each shared model's `model` file and keep those that name it. |
| A shared extension | Its `modelKind` in `omni models list` is `SHARED_EXTENSION`, and its `baseModelId` is the shared model it extends. |
| A shared model with extensions | `omni models list --base-model-id <modelId> --model-kind SHARED_EXTENSION` returns them. |
| A single shared model | None of the above. |

A model can be more than one of these, such as a spoke that also has shared extensions, so run every check.

## Where a change goes

In a hub-and-spoke setup (shared extensions, models that `extends` another), write to the shared model ID you were given. Whether it's the hub, a shared extension, or a model that extends another, that model (through a branch of it) is where the change goes. Don't move a change to the hub or to another extension because it seems to belong there; say so if it does, and still write where you were pointed unless told otherwise.

## What a hub change does to a spoke

Each spoke validates the hub's views, relationships and topics against its own connection, so a hub change can break a spoke whose database lacks a table.

- A relationship in the hub's `relationships` file whose view a spoke lacks is a blocking `no_such_view_in_relationship` in that spoke, and it stops validation of every other object there. Put a join that only one topic uses in that topic's `relationships:`.
- A hub topic whose `base_view` a spoke lacks is a blocking `topic_base_view_not_found` there. A joined view the spoke lacks is a warning, and the topic leaves it out.
- A hub layer on a schema view, even `primary_key: true` alone, makes the hub define that view, so a spoke without the table gets a blocking `table_not_found`.
- For a spoke without those tables, list the views in [`ignored_views`](https://docs.omni.co/modeling/models/ignored-views.md) in that spoke's `model` file, by reference name (`*` matches the rest of a name). That hides the views and every topic based on them in that spoke.
- Removing an `ignored_views` pattern brings back the views, their generated relationships and any topic based on them; validate again.
- A table name with no database or schema in a field's SQL, such as a `WHERE id IN (SELECT user_id FROM order_items)` subquery, resolves on the connection of the model running the query, so a hub field reads each spoke's own table.

## Stage one org-wide branch

When one change spans the hub and its spokes, stage it on an org-wide branch: a branch with the same name on every model you change.

1. Pick a name no model already uses: `omni models list --include activeBranches`. A branch with the same name on another model, in any letter case, joins the same org-wide branch.
2. Create the branch on the hub and on each spoke you change: `omni models create-branch <modelId> --name <name>`. Every response carries the same `model.orgBranchId`; keep it, and keep each response's `model.id` as that model's branch id.
3. Write each model's files with `branchId` set to that model's branch id, as in [Step 1](../SKILL.md#step-1-write-yaml-to-a-branch). A write with the `orgBranchId` also works once the model has its branch, and returns 404 before.
4. Put a field the spokes share on the hub's branch only. Spokes read it through the org-wide branch; a copy in a spoke's own file merges into that spoke as a second definition.

- On a spoke's branch, `--mode extension` shows only the branch's change over the spoke's main layer: a topic as `added_joins` and `removed_joins`, an unchanged `relationships` file as `[]`.
- To change a topic layer the spoke already has, start from the main layer's read (the same read without `--branch-id`), make the change, and write the whole layer on the branch with `"mode": "extension"`. The branch then stores every join you sent, and they read back under `added_joins`.

## Check every spoke

Pass the `orgBranchId` as the branch id on a spoke, and Omni reads that spoke at its branch (or at main, if it has none) with the hub at its branch. A hub change reaches every spoke, so run these on each spoke that extends the hub, including spokes you didn't change:

- `omni models validate <spokeId> --branch-id <orgBranchId>`, against the same call without `--branch-id`: no new issues.
- `omni models yaml-get <spokeId> --mode combined --fully-resolved true --branch-id <orgBranchId>`, against the same read at main, compared as parsed YAML because key order differs between reads: only your changes.
- `omni query run` with `"branchId": "<orgBranchId>"` at the top level of the body. Add `"planOnly": true` to check a query without running it: the job's `status` is `PLANNED` or `FAILED`, and a failed plan carries the error with no error exit code.

Then check each spoke's dashboards with the content validator: `omni models content-validator-get <spokeId> --branch-id <branchId> --content-filter-mode WITH_ISSUES --include-personal-folders true`.

- Each run reports one model's changes. Pass the hub's branch id for the hub's changes and the spoke's own branch id for the spoke's.
- The validator returns 404 for the `orgBranchId`.
- When a spoke's change overrides or reads a field the hub changes on the same branch, the two runs can report a tile that works and miss one that fails. Plan each saved query on the org-wide branch instead: `omni documents get-queries <identifier>`, then `omni query run` with `"planOnly": true` and `"branchId": "<orgBranchId>"`.

A spoke reads the hub at main, with no error, when the caller's role on the hub is below Querier or the org-wide branch spans more than 64 models. Run these checks as a user with Querier or higher on the hub.

`omni branches get <orgBranchId>` lists each model with changes (`parts`), with its `drafts`, whether the user may merge it (`allowed`) and why not (`reason`). With an organization API key, add `--user-id` set to `user.membershipId` from `omni whoami whoami`.

## Merge the hub first

Merge only when the user asks ([Known Issues & Safe Defaults](../SKILL.md#known-issues--safe-defaults)). Each model's branch merges on its own, and Omni neither orders the merges nor checks that every model merged.

1. Merge the hub's branch ([shipping-a-branch.md](shipping-a-branch.md)). A git-connected hub merges through its pull request: its part's `reason` is `pull_request_required` until one is open, then `pr_not_merged`. Otherwise run `omni models merge-branch <hubId> <name> --body '{"delete_branch": true}'`.
2. Merge each spoke's branch the same way, with `"delete_branch": true`.
3. After each merge, validate each spoke at main and run its queries again.
4. When no model's branch is left, `omni branches get <orgBranchId>` returns 404.

A spoke merged before the hub reads the hub at main. A `materialized_query` mapping a hub field from the branch is then ignored, with a validation warning, so its queries read the base table; and the spoke's merge publishes its branch drafts, whose tiles fail on that field until the hub merges.

## Branches of a shared extension

An extension either shares its base shared model's branches or has isolated branches of its own, set when it was created. `usesIsolatedBranches` on the extension's `omni models list` record says which. Before you write:

- `omni models list --base-model-id <extensionId> --model-kind BRANCH` lists the extension's own branches. If any come back, it has isolated branches: use the extension's ID with one of those branch IDs. (`--include activeBranches` on the extension doesn't list them.)
- If none come back, list the base shared model's branches the same way (`--base-model-id <sharedModelId>`). With shared branches the extension has no branch of its own: use the extension's ID with the shared model's branch ID, and Omni stores the change for the extension on that branch.
- `omni models create-branch <extensionId>` also tells you: the new branch's `baseModelId` is the extension (isolated) or the shared model (shared).
- Read back with the same pair: `omni models yaml-get <extensionId> --branch-id <branchId>`. Reading the shared model with that branch ID doesn't show the extension's changes. A branch ID that doesn't belong to the extension this way fails with a 404 (`Branch does not exist`).
- `omni models delete-branch <extensionId> <branchName>` 404s on an isolated branch (`Shared model … does not exist`), and deleting the extension leaves the branch listed, so the CLI can't clean one up.

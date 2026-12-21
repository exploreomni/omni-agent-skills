# Editing existing model files

The rule is in `SKILL.md` Step 1: read the whole file with `--mode combined`, change it, write the whole file back with `"mode": "combined"`, and read it back both ways. This page has the detail and the exceptions.

## Why the whole file, in combined mode

`yaml-create` replaces the layer's copy of the file (no field-by-field merge), and Omni stores only what differs from the layers below it. In `combined` mode Omni treats the file you send as the complete result and stores what this layer needs to produce it: additions, changes, and `ignored: true` for anything you left out. In `extension` mode it treats the file as this layer's own additions and changes, so a field you leave out is not removed. Combined is how the IDE saves, and it is the only mode in which changes, additions and removals all work: on views (schema, dbt-described and hand-written, including `sql:` and `query:` views), topics, `relationships` and the `model` file, in every layer: a shared model, a branch, a shared extension, a workbook model, and a model that `extends` another. The [exceptions](#exceptions) are the cases that need a different mode or flag.

- With `extends`, the `--mode combined` read omits the parent's content. Edit that read and write it back. Any parent key you add, even with the same value, is stored in this layer and stops following the parent. Fully-resolved reads are for reading only ([details](#exceptions)).
- Send the whole file. A partial file in `combined` mode marks every field you left out `ignored: true`. In `extension` mode a partial file replaces the layer's copy, so earlier changes in that file are lost, and an inherited field you leave out is kept, not removed.
- Read it back both ways: `--mode extension` for what the layer stores (only your change), `--mode combined` for what the model resolves to.
- Primary keys in an extension read: when a layer sets `primary_key: true` on a dimension it inherits, `--mode extension` shows it as a view-level `custom_compound_primary_key_sql: [ "${view.field}" ]`. It is the same key; `--mode combined` shows `primary_key: true`, and that is the read to edit from.
- Omni reformats a file when it stores it, so make each edit on a fresh read; a find-and-replace against text you sent earlier can miss.
  - A one-line value that runs past 80 characters is folded at a space.
  - A list of plain values is written in brackets: `[ a, b ]`, or one item per line inside the brackets when it is long.
  - A list of maps keeps its `- ` entries, and a `|` block is left as written.

## File names

`fileName` is the file's exact path (not a regex, unlike on read) — reuse the full-path key verbatim, folder prefix included (e.g. `MARTS/fct_ai_events.view`); a non-matching name doesn't error, it silently creates a duplicate at that path (`success: true`). (Schema base columns live in the schema layer, so they're unaffected.) To inspect a branch's files: [model-layers.md](model-layers.md#inspecting-a-branch).

New files:
- A topic is stored under its [`group_label`](https://docs.omni.co/modeling/topics/parameters/group-label.md) folder: `Revenue.topic` with `group_label: Finance` becomes `Finance/Revenue.topic`, and later writes use that key.
- A folder in a new view's `fileName` becomes part of its name: `Roles/sellers.view` is referenced as `roles__sellers`. To keep the name `sellers` and still file it in a folder, write `sellers.view` and set [`folder`](https://docs.omni.co/modeling/views/parameters/folder.md) in the file.

## Inherited `sql:` query views

An earlier write can leave a copy of the parent's `sql:` in a child layer (how to spot it: `SKILL.md` → *Known Issues & Safe Defaults*). To remove it, with the user's OK:

1. Send empty `yaml` with `"mode": "extension"` for that file. This deletes the layer's file, its other changes to the view included, and the view follows the parent again.
2. Redo those changes from the `--mode combined` read, in `combined` mode.
3. Check that `--mode extension` shows no view-level `sql:`.

## Relationships

When the connection generates relationships from dbt (constraints, or semantic-model entities), a write to the `relationships` file in `extension`, `combined` or `staged` mode also stores those dbt-generated relationships in the model's own layer, without their `# Relationship is defined …` dbt comment. From then on they look like relationships a modeler wrote. A `merged`-mode write on a branch doesn't (tested on shared models with and without such copies):

1. Create a branch of the shared model.
2. `omni models yaml-get <modelId> --file-name relationships --mode merged --branch-id <branchId>`.
3. Change only your entries: add, edit or remove relationships.
4. Write the whole file back with `"mode": "merged"` and the `branchId`, then read it back with `--mode extension --branch-id <branchId>`: only your changes.
5. Validate and ship the branch as usual. After the merge, the shared model's layer stores only your relationships; the dbt ones still come through from dbt, with their comments.

Removing dbt copies already stored: the same steps. In step 3, also drop each entry that, in the `--mode combined` read, carries a `# Relationship is defined …` comment (match on `join_from_view`, `join_to_view` and `on_sql`). Sending empty `yaml` with `"mode": "extension"` removes them too, but it deletes the layer's own relationships as well.

dbt-generated relationships can be out of date. A dbt sync adds a relationship for a new dbt constraint, but doesn't remove it when the constraint is deleted, and when a constraint changes it updates the physical relationship and not its `omni_dbt_*` copy. If a dbt-labeled relationship doesn't match the dbt project, tell the user rather than editing around it.

## Removing an override

Removing a field from the file means one of two things, and they need different writes:

- The field should go away. Remove it from the `--mode combined` read and write the whole file back with `"mode": "combined"`. The layer stores `ignored: true`, which hides the field, including any definition from the schema, dbt or a parent model.
- Your override should go away, so the definition underneath (schema, dbt, parent model) shows through. On a branch, read the file with `--mode merged`, remove your field, and write the whole file back with `"mode": "merged"`. The branch stores `ignored: shallow`, which drops only the override. Merging the branch removes the override from the shared model.

Tested on a dbt-defined measure with a model-layer override (`sql` and `label`):

| Write on the branch | Branch stores | Field afterward | After the merge |
|---|---|---|---|
| `combined`, field removed | `ignored: true` | gone | shared model hides the field |
| `merged`, field removed | `ignored: shallow` | dbt's definition, with its dbt comment | override removed; dbt's definition shows |

## Exceptions

- `relationships`: edit it on a branch with `"mode": "merged"`; see [Relationships](#relationships).
- `extends` (in the model file, a view, a field, a topic, or a topic's inline views): edit the `--mode combined` read and write the whole file back with `"mode": "combined"`. The layer stores only your change and keeps following the parent.
  - Inherited field: add it under its name with only the keys you change (for example `order_count:` with just `label:`).
  - File key: use the one from the combined read; a fully-resolved read can list the same file under a schema folder.
  - View only the parent defines: it isn't in the combined read. Write `<view name>.view` (the name on the parent file's `# Reference this view as` line) with only your change; the parent's folder path creates a separate view.
  - Fully-resolved reads: don't write one back. Without `"fullyResolved": true` it copies the inherited definitions into the layer, including a query view's `query:` or `sql:`. The flag is rejected (400) for field-level and inline-view `extends`, including inline views a topic inherits, and sent with a combined read it damages the file.
- Don't write with `"mode": "merged"`, except on a branch for `relationships`, for [removing an override](#removing-an-override), and to expose a query view column the shared model ignores ([query-views.md](query-views.md#dimensions)). Published models refuse it; for other files on a branch it can store schema-layer properties (`table_name`, base columns, dbt descriptions) in the branch.
- New file: send it as written, in either mode. A view the schema already generates is not new: read and edit it as above.
- Delete a file: how depends on whether the file is inherited, that is, whether the parent (the model this branch, workbook model or extension builds on) also has it.
  - Inherited: send empty `yaml` with `"mode": "extension"`. The layer keeps no changes to the file (`--mode extension` shows `{}`), and it reads as the parent's again. In `combined` mode an empty file hides the inherited file instead.
  - Only in this layer (for example, a view created in a branch or workbook model): run `omni models yaml-delete <modelId> --file-name <path> --mode extension`, with `--branch-id <branchId>` on a branch. Empty `yaml` doesn't delete it: it stores an empty file (`yaml-get` shows `{}` or doesn't list it), the view stays in the model, and queries on it fail with `Table '…' not found` instead of `No such view`. `yaml-delete` also removes a file left that way.

`query:` views: changing dimensions in a child layer stores only the change; changing the `query:` block itself (its `fields`, `base_view` or `topic`) stores the whole block in that layer, which then stops following the parent's query.

## Hub-and-spoke setups

In a hub-and-spoke setup (shared extensions, models that `extends` another), write to the shared model ID you were given. Whether it's the hub, a shared extension, or a model that extends another, that model (through a branch of it) is where the change goes. Don't move a change to the hub or to another extension because it seems to belong there; say so if it does, and still write where you were pointed unless told otherwise.

Each spoke validates the hub's views, relationships and topics against its own connection, so a hub change can break a spoke whose database lacks a table. Validate every spoke that extends the hub before the hub change merges:

1. Create the branch on the hub. Branches with the same name across the org's models form one org-wide branch, and the `create-branch` response carries its `model.orgBranchId`.
2. Pass that id as each spoke's branch id: `omni models validate <spokeId> --branch-id <orgBranchId>`, or `branchId` in `omni query run`. This works for a spoke with no branch of its own.
3. Check each spoke's dashboards: `omni models content-validator-get <spokeId> --branch-id <branchId> --content-filter-mode WITH_ISSUES --include-personal-folders true`.
   - Each run reports one model's changes. Pass the hub branch's own id, the `model.id` from `create-branch`, for the hub's changes, and the spoke's own branch id for the spoke's.
   - The validator returns 404 for the `orgBranchId`.
   - When a spoke's change overrides or reads a field the hub changes on the same branch, the two runs can report a tile that works and miss one that fails. Plan each saved query on the org-wide branch instead: `omni documents get-queries <identifier>`, then `omni query run` with `"planOnly": true` and `"branchId": "<orgBranchId>"`. The job's `status` is `PLANNED` or `FAILED`, and a failed plan carries the error with no error exit code.

- A relationship in the hub's `relationships` file whose view a spoke lacks is a blocking `no_such_view_in_relationship` in that spoke, and it stops validation of every other object there. Put a join that only one topic uses in that topic's `relationships:`.
- A hub topic whose `base_view` a spoke lacks is a blocking `topic_base_view_not_found` there. A joined view the spoke lacks is a warning, and the topic leaves it out.
- A hub layer on a schema view, even `primary_key: true` alone, makes the hub define that view, so a spoke without the table gets a blocking `table_not_found`.
- For a spoke without those tables, list the views in [`ignored_views`](https://docs.omni.co/modeling/models/ignored-views.md) in that spoke's `model` file, by reference name (`*` matches the rest of a name). That hides the views and every topic based on them in that spoke.
- Removing an `ignored_views` pattern brings back the views, their generated relationships and any topic based on them; validate again.
- A table name with no database or schema in a field's SQL, such as a `WHERE id IN (SELECT user_id FROM order_items)` subquery, resolves on the connection of the model running the query, so a hub field reads each spoke's own table.
- On a spoke's branch, `--mode extension` shows only the branch's change over the spoke's main layer: a topic as `added_joins` and `removed_joins`, an unchanged `relationships` file as `[]`.
- To change a topic layer the spoke already has, start from the main layer's read (the same read without `--branch-id`), make the change, and write the whole layer on the branch with `"mode": "extension"`. The branch then stores every join you sent, and they read back under `added_joins`.

## Branches of a shared extension

An extension either shares its base shared model's branches or has isolated branches of its own (set when it was created; no read endpoint returns the setting). Find out which before you write:
- `omni models list --base-model-id <extensionId> --model-kind BRANCH` lists the extension's own branches. If any come back, it has isolated branches: use the extension's ID with one of those branch IDs. (`--include activeBranches` on the extension doesn't list them.)
- If none come back, list the base shared model's branches the same way (`--base-model-id <sharedModelId>`). With shared branches the extension has no branch of its own: use the extension's ID with the shared model's branch ID, and Omni stores the change for the extension on that branch.
- `omni models create-branch <extensionId>` also tells you: the new branch's `baseModelId` is the extension (isolated) or the shared model (shared).
- Read back with the same pair: `omni models yaml-get <extensionId> --branch-id <branchId>`. Reading the shared model with that branch ID doesn't show the extension's changes. A branch ID that doesn't belong to the extension this way fails with a 404 (`Branch does not exist`).
- `omni models delete-branch <extensionId> <branchName>` 404s on an isolated branch (`Shared model … does not exist`), and deleting the extension leaves the branch listed, so the CLI can't clean one up.

## Field, view and topic commands

Don't make model edits with `create-field`, `update-field`, `update-view`, `update-topic` or `models update`; use `yaml-create`. Each takes only some properties, and several cases return `success: true` without making the change: a key the command doesn't apply is dropped (for example `aggregateType` on `update-field`, or anything but `name` on `models update`), `update-view` drops `aiContext`, and a rename with `newFieldName` leaves the original field in place.

# Topic-Scoped Definitions

## Cross-View Fields in Views

Cross-view fields (dimensions or measures whose `sql` references `${other_view.field}`) in a global view file are evaluated in every topic that exposes the host view. A global relationship can make the dependency reachable in topics that inherit the global join graph, but it does not override a topic's explicit/frozen `joins:` map. If that map omits the dependency, validation returns a blocking `field_broken_in_topic` issue and queries using the field fail to plan.

Placement follows intended availability and resolved join context, not field namespace. Define the field in the topic's `views.<host_view>` block (see "Topic-Scoped View Definitions") when it is meaningful only in that topic or depends on a topic-specific, aliased, or frozen join. The field remains queryable as `<host_view>.<field>`; topic scoping limits where it is available, not the namespace the user requested. A view-file field whose `sql:` or `filters:` names another view fails validation with `referenced_view_not_joinable` when that view is joined only in a topic's `relationships:`; it validates once the relationship is in the shared relationships file.

Use the global view file when the field is universally meaningful and its dependency resolves the same way in every topic that exposes the host view. Validation already checks every one of those topics (the `field_broken_in_topic` issue above names the field and the topic), so validate the branch rather than inspecting each topic by hand. A field that resolves through a different join in some topic (an alias, or another path) is not an error, so validation won't show it: when the host view's topics join the dependency differently, compare those topics' `get-topic` `join_via_map`. Topics without explicit joins may inherit a global relationship; topics with explicit joins may exclude it.

Joining a view brings every field it has. A topic that joins a fact view only to reach another view through it (a date spine on the fact's date key, for example) gets a `field_broken_in_topic` for each fact field whose `sql` references a view the topic doesn't join. Join the view you need directly, with a topic-scoped relationship from a view the topic already has.

## Topic-Scoped Relationships

> Before defining, check the global relationships file for a join between the same two views in either direction. Same `on_sql` → redundant, use `joins:` only. Different `on_sql` → default to the extended views pattern below rather than a silent override. Confirm intent with the modeler.

Use topic-scoped relationships for one-off joins not in the shared model, or joining the same table multiple times under different conditions.

```yaml
# .topic file
relationships:
  - join_from_view: order_items
    join_to_view: users
    on_sql: ${order_items.user_id} = ${users.id}
    relationship_type: many_to_one
    join_type: always_left

joins:
  users: {}
```

> `joins` vs `relationships`: `joins` declares which views are in the topic and their hierarchy; `relationships` defines the join conditions. A topic using only global relationships needs only `joins`. A topic with a one-off join needs both.
>
> Both are required, and omitting `joins` passes validation. If you add the `relationships` entry but forget the view's `joins` entry, the model still validates clean (no error) — but the joined view's fields are silently not exposed in the topic (a query/markdown referencing them comes back empty). Don't trust `validate` for this; confirm the fields are actually exposed with `get-topic` (see [validation-and-testing.md](validation-and-testing.md)).

### Extended Views: Joining the Same Table Multiple Ways

When the same table needs multiple joins (e.g., `users` as buyer and seller), use the extended views pattern — not `join_to_view_as`. Two variants:

Variant 1 — Global (reusable): Create a standalone `.view` file with `extends:`, a role-descriptive name, and a `description:`. `extends:` brings the base view's schema, table and fields, so the file holds only what differs, such as `label`, `folder`, or `hidden: true` for a view that only serves joins; a folder in its path changes its name ([File names](editing-existing-files.md#file-names)). Define the relationship globally — any topic can then join it like any other view.

Variant 2 — Topic-scoped (inline): Define the alias in the topic's `views:` block with its relationship in the same file. Use when the alias is not generally applicable in other topics.

See `references/topic-scoped-relationships.md` for full YAML examples of both variants.

> If you see a `relationship alias duplicates view name` error, this pattern is the fix.

## Topic-Scoped View Definitions

Topics can define or override views inline using a `views:` block — controlling `display_order`, overriding `label`, adding topic-specific filtered measures or derived dimensions, defining cross-view fields, and joining the same view multiple ways with per-alias conditions.

> Before adding any topic-scoped field to an existing view:
> 1. Read the view YAML (`omni models yaml-get`) and confirm the field doesn't already exist. If it does with the same definition, skip it.
> 2. If a field with the same name exists but uses different SQL, this is an override. On a schema-layer dimension, add a new field instead ([Changing the values of a schema dimension](model-layers.md#changing-the-values-of-a-schema-dimension)). On any other field, confirm explicitly with the modeler — queries through this topic will use the topic-scoped definition; all other topics keep the shared one.

```yaml
# Example: display order + topic-specific filtered measure
views:
  order_items:
    display_order: 0
    measures:
      us_revenue:
        sql: ${sale_price}
        aggregate_type: sum
        format: currency_2
        filters:
          users.country:
            is: US
```

See `references/topic-scoped-views.md` for a full pattern gallery (label overrides, derived dimensions, cross-view fields, multi-join lifecycle, topic-scoped query views).

> Cross-view fields in `views:` blocks: Before writing `${view_name.field_name}` references, confirm every referenced view is declared in the topic's `joins:` block — the model validator throws errors for any reference to a view that isn't joined.

Joining the same view multiple ways (e.g., ARR at Start / Current / End): Use `extends:` inside the topic's `views:` block to create named aliases, each with its own `on_sql` in `relationships:`. Each alias inherits all base view fields and can override labels independently. For a full YAML example, see `references/topic-scoped-views.md`.

Topic-scoped query views: A query view can also be defined inside a topic's `views:` block, scoping it to that topic only. Same primary key rules apply (`primary_key: true` on one dimension, concatenated when no single field is unique). Include a `relationships:` entry and a `joins:` entry for the new view — see [query-views.md](query-views.md), and [topic-scoped-views.md](topic-scoped-views.md) for a complete example.

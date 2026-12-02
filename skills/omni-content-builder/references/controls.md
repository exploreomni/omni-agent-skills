# Controls (v2) Reference

In the [v2 documents API](documents-v2.md), `controls.data` holds dashboard filters and interactive controls. Each entry is `{ "config": {…}, "map": {…} }`. To make a control **visible**, also add a content-item for it to a container (see [containers.md](containers.md)) — otherwise it lands in the HIDDEN CONTROLS tray.

```jsonc
"controls": {
  "data": { "<controlId>": { "config": { … }, "map": { … } } },
  "order": ["order_created_filter", "granularity", "kpi_metric_1", …]
}
```

## Contents

- [`map` — per-tile scoping](#map--per-tile-scoping) — exclude/include tiles, field overrides
- [Config shapes](#config-shapes) — filter and interactive-control config by type
- [More filter config shapes](#more-filter-config-shapes)
- [Hiding a control](#hiding-a-control) — by placement
- [Removing a control](#removing-a-control)
- [Parent controls (one control drives many)](#parent-controls-one-control-drives-many)
- [Control vs. content-item — and syncing a filter across pages](#control-vs-content-item--and-syncing-a-filter-across-pages)
- [Mustache control tokens (in markdown/text tiles)](#mustache-control-tokens-in-markdowntext-tiles)
- [Filters and controls in a create body](#filters-and-controls-in-a-create-body)
- [Filter a tab by another tab's results](#filter-a-tab-by-another-tabs-results) — "is from another query"
- [Model it or control it?](#model-it-or-control-it) — a filter-only field in the model vs a dashboard control
- [Reusing a filter from another dashboard](#reusing-a-filter-from-another-dashboard)
- [See also](#see-also)

## `map` — per-tile scoping

`map` overrides which tiles a control affects, keyed by tile key:
- `"<tileKey>": false` — exclude that tile.
- `"<tileKey>": "<fieldName>"` — remap to a different field on that tile.
- **Omit or empty `map` ⇒ the control applies to every tile by its `config.fieldName`.**

> **`map` merges by key, and a `false` entry persists.** Deleting a tile's key from `map` in a patch does not clear an earlier `false`, and neither does replacing the tile under the same key. To make a control apply to that tile again, set `map["<tileKey>"]` explicitly to the field name. Symptom of a stale `false`: a replaced KPI ignores the filter and shows unfiltered numbers. Read `map` back after the patch.

> **Both filters and interactive controls scope per-tile.** `{"<tileKey>": false}` excludes a tile from either a **filter** (it stays all-time) or an interactive **`FIELD_SELECTION`** switcher (it stops rewriting that tile); `"<tileKey>": "<fieldName>"` remaps it.

### Wiring a filter across tiles that use different date fields

A date filter's `config.fieldName` (e.g. `order_items.created_at`) is the **default** applied to every tile. When tiles come from topics with **different date fields** — `order_items.created_at`, `sessions.session_start`, `users.created_at` — the default only matches some of them. Use `map` to remap each tile to *its own* date field:

```jsonc
"map": {
  "12": "ecomm__sessions.session_start",   // a sessions-based tile
  "15": "ecomm__users.created_at",          // a users/acquisition tile
  "20": false                               // a current-state snapshot — leave unfiltered
}
```

Two rules:

- **A new tile inherits the control's *default* field.** If that field isn't in the new tile's topic, the filter can still be satisfied by **forcing a join through the global `relationships`** (a field reachable via a join the *topic* never declared) — which can **fan out and inflate counts** (e.g. a sessions tile dragging in `order_items`, so "viewed > sessions"). Always wire a new tile to its real date field (or `false`) — don't rely on the default.
- **Relative-date filters shouldn't apply to current-state *snapshot* tiles** (inventory on hand, units in stock). Filtering "units in stock" by `created_at` turns a current snapshot into a creation-cohort and distorts it — exclude those tiles with `false`.

A `map` value can only be a field name or `false` — there's no per-tile *override* of the relative window itself.

> **Two filter controls on the same field of the same tile = OR, not AND.** If two (or more) filters map to the same field on a tile, they're merged into a single composite **OR** before the query runs — a *union* of the windows (e.g. `created_at` in "past 12 months" **OR** "past 6 months" → effectively past 12 months), never an intersection. You **cannot AND two filters on one field** this way, so you can't bound a range by stacking, say, a `>=` and a `<=` date control on one field — author a **single range/`between` filter** instead. Separately, **a dashboard control replaces a tile-level filter on the same field**: a tile filtered to `X` with the control set to `Y` returns `Y`, and with the control blank it returns every row. Scope the tile through a field that has no dashboard control. (This OR-merge is the *query* behavior. In mustache it's context-dependent: a **viz tile** sees only the merged composite at the `view.field` key with `.value` empty, but a **dashboard text tile** sees the two filters **separately, keyed by control id**, each with its own `.value` — see [mustache.md](mustache.md).)

## Config shapes

The full control catalog (`type` values from the `CONTROL_TYPE` enum):

| `type` | Kind | Filter / control | Purpose |
|---|---|---|---|
| `date` / `string` / `number` / `boolean` | — | filter | standard dashboard filters |
| `FIELD_SELECTION` | `FIELD` | control | swap which field/metric a tile shows |
| `FIELD_SELECTION` | `TIMEFRAME` | control | swap the timeframe grain (day/week/month) |
| `MULTI_FIELD_SELECTION` | — | control (parent) | one picker sets several child `FIELD_SELECTION` controls |
| `FIELD_PICKER` | — | control | viewer picks one or more fields to **add** to a tile |
| `MULTI_FIELD_FILTER` | — | filter | OR a filter across several different fields |
| `DYNAMIC_FILTER` | — | filter | let viewers add their own ad-hoc filters |
| `TOP_N` | — | control | override a dimension's dynamic top-N limit |
| `PERIOD_OVER_PERIOD` | — | control | add prior-period comparison columns (dashboard-only) |

Control types carry `id` (filters don't), plus optional `label`/`description` — **except `PERIOD_OVER_PERIOD`**, which carries only `id` + its own fields. Whether a control is visible depends on its placement (see [Hiding a control](#hiding-a-control)).

### Date filter

```jsonc
"config": {
  "type": "date", "kind": "TIME_FOR_INTERVAL_DURATION", "ui_type": "PAST",
  "left_side": "1 year ago", "right_side": "1 year",
  "fieldName": "ecomm__order_items.created_at",
  "topic": "orders", "base_view": "ecomm__order_items", "label": "Order Creation Time"
}
```

### Timeframe switcher (day/week/month)

```jsonc
"config": {
  "type": "FIELD_SELECTION", "kind": "TIMEFRAME", "id": "granularity",
  "label": "Timeframe", "display": "BUTTON_TOGGLE",
  "field": "ecomm__order_items.created_at[month]",
  "options": [
    { "label": "Day",   "value": "ecomm__order_items.created_at[date]" },
    { "label": "Week",  "value": "ecomm__order_items.created_at[week]" },
    { "label": "Month", "value": "ecomm__order_items.created_at[month]" }
  ]
}
```

Binds to tiles whose query uses that timeframed field.

### Field / metric switcher

```jsonc
"config": {
  "id": "kpi_metric_1", "kind": "FIELD", "type": "FIELD_SELECTION",
  "field": "ecomm__order_items.total_revenue",   // BOTH the default selection AND the swap target
  "label": "Metric", "display": "SELECT",
  "options": [
    { "label": "Total Revenue",  "value": "ecomm__order_items.total_revenue" },
    { "label": "Total Margin",   "value": "ecomm__order_items.total_margin" },
    { "label": "Order Count",    "value": "ecomm__order_items.order_count" },
    { "label": "Avg Sale Price", "value": "ecomm__order_items.average_sale_price" }
  ]
}
```

> `config.field` is **both** the default selected option **and** the field the control swaps. They cannot be decoupled — you cannot point the swap at a throwaway field while keeping a real default. To keep a switcher from rewriting other tiles that share its field, **scope it with `map`** (set those tiles to `false`); the markdown metric-switch pattern in [markdown-tiles.md](markdown-tiles.md) is the alternative when you want a card to follow `.summary` with no field-swap at all.

### Field picker (FIELD_PICKER — adds fields)

```jsonc
"config": {
  "id": "extra_fields", "type": "FIELD_PICKER", "label": "Add fields",
  "options": [
    { "label": "Department",   "value": "ecomm__products.department", "isDimension": true },
    { "label": "Total Margin", "value": "ecomm__order_items.total_margin" }
  ],
  "values": ["ecomm__products.department"]   // currently-selected fields to ADD
}
```

> Unlike `FIELD_SELECTION` (which *swaps* one field), a field picker **adds** its selected `values` to a tile's query, so the tile's query doesn't need to contain any of those fields already; the picker applies to the tiles it's mapped to. `isDimension` marks whether each option is a dimension; `values` is the current selection. Optional `fieldOrder` sets column order: `"query"` (the default) keeps the query's order, and `"control"` reorders the picked fields to match `values`, including fields the query already had.
>
> **Cosmetic only:** a field picker's chip renders with the string-filter verb, e.g. `is Category,Order Count`. The fields are added correctly.

### Top-N (TOP_N — override the limit)

```jsonc
"config": {
  "id": "top_n", "type": "TOP_N", "label": "Top N",
  "field": "ecomm__products.brand_top",   // BASE dimension name; the tile field carries [N]
  "value": 10, "defaultValue": 10, "min": 1, "max": 50
}
```

> Overrides a dimension's dynamic top-N by swapping its numeric parameterization (top 10 → top 25). `value`/`defaultValue` are integers ≥ 1 within `min`/`max` (and `min ≤ max`).
>
> **Requires a `dynamic_top_n` dimension** — `field[N]` is a **no-op** on a plain dimension (returns all rows regardless of N), so the control appears to do nothing. Define it in the model:
> ```yaml
> dimensions:
>   brand_top: { sql: ${brand}, dynamic_top_n: { n: 10, by: ecomm__order_items.total_revenue, desc: true, else: Other } }
> ```
> Then the tile queries `ecomm__products.brand_top[10]` and the control's `field` is `ecomm__products.brand_top`. Verify: `brand_top[5]` → 6 rows (5 + "Other"), `brand_top[25]` → 26.

### Period over period (PERIOD_OVER_PERIOD)

```jsonc
"config": {
  "id": "pop", "type": "PERIOD_OVER_PERIOD",
  "filterFieldName": "ecomm__order_items.created_at", "filterId": "order_created_filter",
  "computations": [ { "timeUnitName": "year", "periodsAgo": 1, "isDynamicPreviousPeriod": false } ]
}
```

> Dashboard-only; adds prior-period comparison columns. **Add it to `controls.data` (+ `order`) only — do _not_ author a PoP child in the `containers` filter bar.** Omni **auto-renders** the "Compare to" widget next to the date filter named in **`filterId`**; a manually-placed PoP filter-bar child duplicates it and the extra copy renders as **"Item missing"** (and it still can't go **in-tile** — same "Item missing"). Point `filterId` at an existing **date-filter control**. The comparison comes from the **tile query's** `period_over_period_computations` + a date filter (the control only changes the offset) — to make the table follow the dashboard date control, **map that date filter onto the tile** (`map["<tileKey>"]: "<view.field>"`) instead of hardcoding a competing window in `query.filters`. **No `label`/`hidden`.** **Casing differs by layer:** the control config is **camelCase** (`timeUnitName`/`periodsAgo`/`filterFieldName`/`filterId`); the tile query is **snake_case** (`time_unit_name`/`periods_ago`/`date_filter_field_name`). Tile-query scaffolding:
> ```jsonc
> "query": {
>   "filters": { "ecomm__order_items.created_at": { "type":"date","kind":"TIME_FOR_INTERVAL_DURATION","ui_type":"PAST","left_side":"6 months ago","right_side":"6 months" } },
>   "period_over_period_computations": [ { "date_filter_field_name":"ecomm__order_items.created_at", "periods_ago":1, "time_unit_name":"year" } ]
> }
> ```

### Multi-field filter (MULTI_FIELD_FILTER — OR across fields)

```jsonc
"config": {
  "id": "recent", "type": "MULTI_FIELD_FILTER", "label": "Recent activity", "conjunction": "OR",
  "filters": [
    { "id": "f1", "fieldName": "ecomm__users.created_at",       "filter": { /* a filter object */ } },
    { "id": "f2", "fieldName": "ecomm__order_items.created_at", "filter": { /* a filter object */ } }
  ]
}
```

> ORs each entry's filter across *different* fields. `conjunction` is `"OR"` only (AND is the implicit behavior of separate filters). Each entry's `filter` is a standard filter object (same shapes as "More filter config shapes" below), stored as JSON.
>
> **Also lives in a tile's own `query.controls`** (tab-level, alongside `query.filters`), and a tile can carry **several** MFFs there. Each compiles to its own parenthesized OR-group, and the groups **AND** together — two MFFs → `(A OR B) AND (C OR D)`. That's the way to author **AND-of-ORs**, which the all-AND `query.filters` map can't express. (Verified in compiled SQL: `… AND ("users"."age" > 50 OR "users"."country" = 'USA') AND ("users"."state" = 'California' OR "users"."gender" = 'Female')`.)

### Dynamic filter (DYNAMIC_FILTER — viewer-added)

```jsonc
"config": {
  "id": "adhoc", "type": "DYNAMIC_FILTER", "label": "Add a filter", "includeViewNameInLabels": true,
  "fieldSelection": { "mode": "specific", "fields": [ { "fieldName": "ecomm__users.state" }, { "fieldName": "ecomm__products.brand" } ] }
}
```

> Lets viewers add their own ad-hoc filters at view time. `fieldSelection.mode`: `"full-model"` (any field), `"auto"` (fields from `topics: ["…"]`), or `"specific"` (only the listed `fields: [{ fieldName, topicName? }]`). `includeViewNameInLabels` prefixes labels with the view name.

## More filter config shapes

Each shape below is a `controls.data.<id>.config` body. Common optional metadata across filter types: `label`; `description` (info-icon tooltip); `required: true` (a value must be set before the dashboard runs) with `requiredScope` (`"dashboard"` blocks every tile, `"tiles"` only the tiles the filter is connected to; a filter saved without it behaves as `"dashboard"`); `filterControlType` (string: `multiValueEquals` / `singleValueEquals`; date: `timeframe` / `singleDay`); `topic`; and `watchedContainerIds` (`[]` = don't auto-apply to new queries). Rules:

- **Every filter MUST include `fieldName`** — fully qualified (e.g. `"users.state"`) — or it won't bind to any column. Date filters take **no timeframe bracket** (`order_items.created_at`, not `created_at[month]`).
- Configs read back from UI-built dashboards also carry `topic` and `base_view` (see the date-filter example above). Keep `topic`; `base_view` is accepted and ignored.
- Filter `config.type` values: `omni documents v2-create --schema --field controls.data`. Common shapes are below; for the **filter-value shapes** of any type (incl. `composite` / `user_attribute` and the per-`kind` enums), see omni-query's [filter-expressions.md](../../omni-query/references/filter-expressions.md); for `query`, see [Filter a tab by another tab's results](#filter-a-tab-by-another-tabs-results). When still unsure, build the filter in the Omni UI and read it back — `omni documents v2-get <identifier>` returns a `controls` slice you can copy directly into a patch.
- **`filterControlType` must match `config.type`.** `singleValueEquals` and `multiValueEquals` are for `string` filters only; `singleDay` and `timeframe` are for `date` filters only. The API doesn't check the pairing. On a `number` filter, `singleValueEquals` drops every value a viewer picks in the filter bar, so only the saved default ever applies and a required filter never clears. For buttons or a dropdown on a number field, see [Single select on a number field](#single-select-on-a-number-field).

### String dropdown

```jsonc
"config": {
  "type": "string", "kind": "EQUALS",
  "fieldName": "order_items.status", "label": "Order Status",
  "values": []        // default selection: [] = none (show all); ["complete"] pre-selects
}
```

### Single select on a number field

Single and multiple selection (buttons, dropdown) exist only for string fields. For a number field with a handful of values (a version, a reply number), add a text copy in the model and filter on that:

```yaml
dimensions:
  version_select:
    sql: TO_CHAR(${version})       # Snowflake; use your warehouse's cast to text
    label: Version (Select)
    filter_single_select_only: true
    order_by_field: version        # without this, choices sort as text: 10, 11, 2
```

```jsonc
"config": {
  "type": "string", "kind": "EQUALS", "values": ["1"],
  "fieldName": "orders.version_select", "label": "Version",
  "filterControlType": "singleValueEquals"
},
"map": { "1": "orders.version_select" }   // every map entry points at the text copy
```

Place it with `"appearance": { "control": "buttonToggle" }` or `"dropdown"`. With `settings.facetFilters: true`, the choices narrow when other filters change. A pick that is no longer among them stays applied and returns no rows until the viewer picks again.

### Boolean toggle

```jsonc
"config": {
  "type": "boolean",
  "fieldName": "users.is_active", "label": "Active Only",
  "is_negative": false   // false = keep true rows; true = keep false rows
}
```

### Relative date range ("last 6 months")

```jsonc
"config": {
  "type": "date", "kind": "TIME_FOR_INTERVAL_DURATION", "ui_type": "PAST",
  "left_side": "6 months ago", "right_side": "6 months",
  "fieldName": "order_items.created_at", "label": "Date Range"
}
```

`ui_type` is `"PAST"` for lookback. `left_side` is the human-readable start (`"30 days ago"`, `"1 year ago"`); `right_side` is the duration (`"30 days"`, `"1 year"`). Note `"1 year ago"`/`"1 year"` means the calendar year, not a rolling window — use `"12 months"` for rolling.

### Absolute date range

```jsonc
"config": {
  "type": "date", "kind": "BETWEEN",
  "left_side": "2024-01-01", "right_side": "2024-12-31",
  "fieldName": "order_items.created_at", "label": "Date Range"
}
```

### Filter that applies but isn't shown

A filter with a value that is **placed in no container** keeps applying to its tiles but has no UI. Use it for a fixed filter that viewers shouldn't change. (To restrict data, Omni recommends model **access filters** over hidden dashboard filters.)

```jsonc
"config": {
  "type": "string", "kind": "EQUALS",
  "fieldName": "order_items.status", "label": "Status",
  "values": ["complete"]
}
// …and no `{ "type": "filter", "id": … }` content-item for it anywhere in `containers`
```

Filters do **not** auto-apply to SQL-mode tiles — use templated (dynamic) filters in the SQL instead.

## Hiding a control

A control is shown only where a container places it: the filter bar, a page, or a tile. A control in `controls.data` that no container references is hidden, but it keeps its state, still applies its value, and still feeds `{{controls.<id>.summary}}`.

- **To hide a control**, remove its content-item from every container and leave it in `controls.data` / `order`. Unplaced controls are not auto-placed on create or on patch.
- **To show it again**, add a `{ "type": "filter" | "control", "id": … }` content-item for it.

**In the editor (UI).** Hidden controls collect in a collapsible **HIDDEN CONTROLS** tray at the top of the canvas (collapsed, it shows a count such as `▸ HIDDEN CONTROLS (5)`), where an author can still edit them and set values. The UI setting **Edit Control → Settings → "Hide this control when viewing the dashboard"** produces the same state. Viewers don't see a hidden control, but its **value still applies**, and it can be set through scheduled deliveries, embeds, and the URL parameter **`?c--<controlId>=<value>`** (`&editControl=<controlId>` opens its edit panel).

## Removing a control

Hiding keeps a control; removing deletes it. In one patch:

1. Set `controls.data.<id>` to `null`.
2. Send the full `controls.order` without it.
3. Send `containers` without its `{ "type": "filter" | "control", "id": "<id>" }` content-item (the filter bar or wherever it was placed).

```json
{
  "summary": "remove the Region filter",
  "controls": { "data": { "region": null }, "order": ["date_filter", "status"] },
  "containers": [ /* full tree without the region content-item */ ]
}
```

Dropping a control from `controls.order` without the `null` returns `400 order is missing control IDs: …`, because `data` merges by key and still holds it. Read back `controls` and `containers` to confirm it is gone.

## Parent controls (one control drives many)

This is the mechanical form of the **"hide complexity"** best practice ([Dashboarding Best Practices](https://docs.omni.co/guides/dashboards/dashboarding-best-practices)): coordinate many controls from one, keeping the dashboard clean. A **`MULTI_FIELD_SELECTION`** control sets several child `FIELD_SELECTION` controls at once — one button group swaps an entire row of KPIs to a named preset:

```jsonc
"metric_set": { "config": {
  "id": "metric_set", "type": "MULTI_FIELD_SELECTION", "display": "BUTTON_TOGGLE",
  "label": "Metric Set", "value": "fin",
  "options": [ { "label": "Financials", "value": "fin" }, { "label": "Volume", "value": "vol" } ],
  "selectionMap": {
    "kpi_metric_1": { "fin": "ecomm__order_items.total_revenue", "vol": "ecomm__order_items.order_count" },
    "kpi_metric_2": { "fin": "ecomm__order_items.total_margin",  "vol": "ecomm__order_items.returned_item_count" }
  }
}, "map": {} }
```

- `selectionMap` is `{ "<childControlId>": { "<parentValue>": "<childFieldValue>" } }` — picking a parent option pushes the mapped value into each child.
- Place **only the parent** in a container; leave the children unplaced so they stay hidden.
- The unplaced children feed markdown tiles through `{{controls.<childId>.summary}}` (see [markdown-tiles.md](markdown-tiles.md)), so one click on the parent relabels a whole row of KPI cards. The cards read `.summary`, so no field swap is needed. If a child's `config.field` is a measure that other tiles also use, give the child a `map` with every tile set to `false` so it doesn't change them.

### A parent's Mapping tab is moot

A parent control has **no field of its own** — it acts only through its children's `selectionMap`, so it never injects anything into a tile. Whether a parent affects a tile is structural: it applies only to a tile whose query embeds **all** of its child controls. So its per-tile Mapping checkboxes can at most *exclude*, never *add* — and when the children are read via `.summary` (not embedded in tile queries), the parent touches **zero** tiles regardless of the Mapping tab. The tab still renders and **defaults to all-checked**, which misleadingly reads as "drives every tile"; treat it as exclusion-only.

## Control vs. content-item — and syncing a filter across pages

A **control** lives once in `controls.data[id]` — it owns the config **and the live value/state**. A **content-item** (`{ type: "filter" | "control", id, instanceKey }`) is just a *placement* that renders that control somewhere: the `id` is the reference into `controls.data`; the `instanceKey` is the placement's own unique key.

**To show the same filter on multiple pages and keep their values in sync:** put a content-item on each page that reuses the **same `controls.data` id**, varying only the `instanceKey`. There's still exactly one control, so its value is shared — change it on any page and every placement reflects it. (Mint a *new* id and you get a separate, **unsynced** filter.)

```jsonc
// page-1 sidebar
{ "type": "filter", "id": "order_created_filter", "instanceKey": "fbar-order-created" }
// page-2 sidebar — SAME id, different instanceKey → one control, two placements, synced
{ "type": "filter", "id": "order_created_filter", "instanceKey": "fbar-order-created-p2" }
```

- **In the UI**, **Duplicate page** produces the same result: it deep-clones the page's containers + content-items, regenerating `instanceKey`s but **preserving each content-item's `id`**, so the copy's filters reference the same controls (synced).
- **Not** via independent drag/add: dragging a filter **moves** its single placement (no copy), and there's no UI affordance to place an already-placed control a second time. The filter-bar's duplicate-rejection is **bar-scoped only**, so you *can* drag a filter out of the bar into a page sidebar — but just that one placement.
- **Filter-bar contrast:** in the (global, every-page) filter bar, **one** placement covers all pages. Per-page sidebars need **one placement per page**, all reusing the same control id.

## Mustache control tokens (in markdown/text tiles)

A markdown tile can react to a **control's** current selection. These tokens are for the **interactive controls** in this file (`FIELD_SELECTION` field/timeframe switchers, `FIELD_PICKER`, `TOP_N`, `MULTI_FIELD_SELECTION`, `MULTI_FIELD_FILTER`, `DYNAMIC_FILTER`) — **not** for plain filters:

| Token | Resolves to |
|---|---|
| `{{controls.<id>.summary}}` | the selected option's **friendly label** (e.g. `"Total Revenue"`) |
| `{{controls.<id>.value}}` | `FIELD_SELECTION` → field name · `TOP_N` → number · `FIELD_PICKER` → array · `MULTI_FIELD_SELECTION` → value |
| `{{controls.<id>.label}}` | the control's **title** |

> **⚠️ Filters and controls share one slice but split across two mustache namespaces.** A `date`/`string`/`number`/`boolean` **filter** lives in `controls.data` like every control, but it is **not** exposed in the `controls` template namespace — `{{controls.<filterId>.…}}` renders **empty**. Reference a filter under **`filters`**, keyed by **`view.field`** (not by control id): `{{filters.ecomm__order_items.created_at.summary}}` for the friendly window text, `.value` for the raw value. In a markdown-viz tile, `filters` resolves against that tile's **own** `query.filters`, so the same token reflects each tile's own (per-tile) filter/control. The full filter-vs-control decision, the keying rule, every namespace (`filters`/`controls`/`result`/`metadata`/`queries`/`inspect`), and worked scenarios are in **[mustache.md](mustache.md)**.

> **Namespace gotcha.** `{{controls.<id>}}` resolves only against **dashboard controls** (`controls.data`). A control embedded in a tile's `query.controls[]` is invisible to the template (every token returns empty) **and** renders in the HIDDEN CONTROLS tray. Drive markdown from a dashboard control, not a tile-embedded one.

This is the basis of the dynamic-caption and metric-switch patterns documented in [markdown-tiles.md](markdown-tiles.md) and [mustache.md](mustache.md).

## Filters and controls in a create body

Include `controls` in a `v2-create` body (or patch it in later; controls merge by key like tiles):

```bash
omni documents v2-create --body '{
  "modelId": "your-shared-model-id",
  "name": "Filtered Dashboard",
  "controls": {
    "data": {
      "date_filter": {
        "config": {
          "type": "date", "kind": "TIME_FOR_INTERVAL_DURATION", "ui_type": "PAST",
          "left_side": "6 months ago", "right_side": "6 months",
          "fieldName": "order_items.created_at",
          "topic": "order_items", "base_view": "order_items",
          "label": "Date Range"
        },
        "map": {}
      },
      "state_filter": {
        "config": {
          "type": "string", "kind": "EQUALS",
          "fieldName": "users.state",
          "topic": "order_items", "base_view": "order_items",
          "label": "State", "values": []
        },
        "map": {}
      }
    },
    "order": ["date_filter", "state_filter"]
  },
  "queryPresentations": { … }
}'
```

## Filter a tab by another tab's results

The UI filter "is from another query" keeps the rows whose value appears in a column of a sibling tab. It is stored in the filtered tab's `query.filters`, keyed by that tab's field:

```jsonc
"filters": {
  "order_items.user_id": {
    "type": "query",
    "query_id": "1",                   // the source tab's key in queryPresentations.data
    "field_name": "sessions.user_id",  // the source tab's column
    "is_negative": false,              // true = "is not from another query"
    "disregard_limit": true            // the UI's "Remove query limit" checkbox
  }
}
```

- The UI leaves Remove query limit unticked (`disregard_limit: false`). The subquery then keeps the source tab's sorts and `limit` (1,000 on a new tab), as in `ORDER BY … LIMIT 1000`, so the filter matches only the source tab's first 1,000 rows by its sort: a top-N filter.
- For membership ("customers who had an abandoned-cart session"), send `disregard_limit: true`. The subquery then has no limit and returns the full list.
- `is_negative: true` compiles to `NOT IN` over the source values with nulls removed, so a null in the source column does not empty the result.

## Model it or control it?

A dashboard filter or control belongs to one document and is scoped to tiles through `map`. Model the filter instead, as a filter-only field (`omni-model-builder` → `references/templated-filters.md`), when every workbook and dashboard on the topic should get the same filter, when one control must drive several columns or a measure threshold (`bind_to`), or when a control must switch which column or measure a field uses (a templated `CASE`). The dashboard then binds an ordinary filter control to that field (`fieldName: <view>.<field>`) with no `map`, because the model defines what the filter applies to. Keep a dashboard control when the behavior is specific to one document, when viewers should pick the field themselves (`FIELD_SELECTION`, `FIELD_PICKER`), or when you cannot change the shared model. A **Restricted Querier** cannot branch or edit the shared model, but a filter-only field is a `.view` extension, so it can go in this document's **workbook model** (see [workbook-model.md](workbook-model.md)) when one dashboard needs the modeled form; otherwise use a dashboard control.

## Reusing a filter from another dashboard

Read the dashboard back with `omni documents v2-get`; its `controls` slice can go into a create body or a patch as is (keys merge like tiles, so pick ids that don't collide).

## See also

- [documents-v2.md](documents-v2.md) — the v2 envelope
- [containers.md](containers.md) — making controls visible (filter bar / in-tile)
- [markdown-tiles.md](markdown-tiles.md) — markdown tiles that follow a control

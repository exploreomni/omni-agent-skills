# Model Parameters Reference

Complete parameter reference for views, topics, dimensions, and measures. Use these when building or modifying Omni semantic model YAML.

## Contents

- [Dimension Parameters](#dimension-parameters)
  - [Common dimension examples](#common-dimension-examples)
- [Measure Parameters](#measure-parameters)
  - [Aggregate Types](#aggregate-types)
  - [Common measure examples](#common-measure-examples)
  - [Measure Filter Conditions](#measure-filter-conditions)
- [Format Values](#format-values)
  - [Numeric](#numeric)
  - [Currency](#currency)
  - [Accounting](#accounting)
  - [Date/Time](#datetime)
- [Topic Parameters](#topic-parameters)
- [Composite Topic Parameters](#composite-topic-parameters)
- [View Parameters (selected)](#view-parameters-selected)
- [Timeframes](#timeframes)
- [Groups](#groups)

## Dimension Parameters

| Parameter | Description |
|-----------|-------------|
| `sql` | SQL expression using `${field_name}` references |
| `label` | Display name in UI |
| `description` | Help text (also used by Blobby) |
| `primary_key` | `true` — unique key, critical for aggregations |
| `hidden` | `true` — hides from picker, still usable in SQL |
| `ignored` | `true` — removes from UI and prevents all references |
| `format` | Named format (see Format Values below) |
| `group_label` | Groups fields in the picker |
| `tags` | Metadata for field search and curation (e.g., `[internal, pii]`) |
| `synonyms` | Alternative names for AI matching (e.g., `[client, account, buyer]`) |
| `ai_context` | Free text providing context to the Omni Agent |
| `all_values` | Deprecated: use `sample_values`. An existing list still reaches the Omni Agent as the complete set of values |
| `sample_values` | Representative values for AI content understanding |
| `display_order` | Overrides sort order in field picker |
| `view_label` | Nests field under a different view in the picker |
| `skip_parent_label` | Controls parent label prepending in grouped dimensions |
| `colors` | Maps colors to specific dimension values |
| `filter_single_select_only` | Restricts to single-value filters |
| `suggest_from_field` | Alternative field for filter suggestions |
| `suggest_from_topic` | Explicit topic source for filter suggestions |
| `suggestion_list` | Explicit list of filter options |
| `drill_fields` | Array of fields for hierarchical drilling |
| `links` | External links with templated URLs in drill menu |
| `groups` | Buckets values with CASE-like logic (see Groups below) |
| `bin_boundaries` | Numeric bins/tiers (e.g., `[0, 10, 50, 100]`) |
| `duration` | Time difference between two timestamp fields |
| `level_of_detail` | Aggregate at a grain independent of the query (`fixed` / `always_include` / `always_exclude`). See [level-of-detail.md](level-of-detail.md) |
| `dynamic_top_n` | Auto-filtering for top/bottom N values by measure |
| `order_by_field` | Sort this field by another field's values |
| `aliases` | Maps old field names to preserve content |
| `timeframes` | Available time segments for date/time fields (see Timeframes below) |
| `convert_tz` | `false` — disables timezone conversion for this field |
| `required_access_grants` | Access control via grant specifications |
| `ignore_from_extended` | Controls field omission during view extensions |
| `custom_primary_key_sql_for_quick_aggs` | Custom primary key for aggregate measures |

> `sql` references fields, not `${TABLE}`. Use `${field}` / `${view.field}`
> to reference another defined dimension or measure. There is no `${TABLE}`
> construct in Omni — `${TABLE}.column` is a LookML-ism that does not resolve;
> it errors with `Column "__omni_scoped" not found` at both `omni models
> validate` (blocking) and query time. To use a raw database column, just let
> the dimension auto-map by its column name (no `sql:` needed); only add `sql:`
> for derived/computed expressions, referencing other fields via `${field}`.

### Common dimension examples

```yaml
dimensions:
  order_id:
    primary_key: true

  status:
    label: Order Status
    description: Current fulfillment status of the order.
    sample_values: [complete, pending, cancelled, returned]
    synonyms: [order state, fulfillment status]
    group_label: Order Details

  created_at:
    label: Created Date
    timeframes: [raw, date, week, month, quarter, year]

  sale_price:
    # A plain column dimension auto-maps by name — no `sql:` needed.
    format: currency_2
    hidden: true

  customer_tier:
    sql: ${tier}
    groups:
      - filter:
          is: [enterprise, strategic]
        name: High Value
      - filter:
          is: [mid_market, growth]
        name: Mid Market
    else: SMB

  internal_id:
    ignored: true
    tags: [internal]
```

## Measure Parameters

| Parameter | Description |
|-----------|-------------|
| `sql` | SQL expression (e.g., `${sale_price}`) |
| `aggregate_type` | Aggregation method (see Aggregate Types below) |
| `label` | Display name in UI |
| `description` | Help text (also used by Blobby) |
| `hidden` | `true` — hides from UI, still referenceable |
| `ignored` | `true` — removes from UI and prevents references |
| `format` | Named format (see Format Values below) |
| `group_label` | Groups fields in the picker |
| `tags` | Metadata for field search and curation |
| `synonyms` | Alternative names for AI matching |
| `ai_context` | Free text providing context to the Omni Agent |
| `all_values` | Deprecated: use `sample_values`. An existing list still reaches the Omni Agent as the complete set of values |
| `sample_values` | Sample values for AI to understand magnitude |
| `filters` | Filtered aggregations (see Measure Filters below) |
| `window` | Makes the measure a window function over other measures; no `aggregate_type`. See [window-measures.md](window-measures.md) |
| `semi_additive` | Reads only the rows on the last (or first) date of one date dimension in each query group; needs `aggregate_type`. See [semi-additive-measures.md](semi-additive-measures.md) |
| `custom_primary_key_sql` | Custom dedup key for `*_distinct_on` aggregate types |
| `display_order` | Overrides sort order in field picker |
| `view_label` | Nests field under a different view |
| `colors` | Maps a color to the measure as a series |
| `drill_fields` | Array of fields for drilling into measure results |
| `drill_queries` | Multiple drill query options with full query control |
| `links` | External links with templated URLs |
| `aliases` | Maps old field names to preserve content |
| `required_access_grants` | Access control via grant specifications |
| `suggest_from_field` | Alternative field for filter suggestions |
| `suggestion_list` | Explicit list of filter options |

### Aggregate Types

| Type | Description |
|------|-------------|
| `sum` | Sum of values |
| `count` | Count of rows |
| `count_distinct` | Count of distinct values |
| `average` | Average of values |
| `min` | Minimum value |
| `max` | Maximum value |
| `median` | Median value |
| `list` | Concatenated list of values |
| `percentile` | Percentile (requires `percentile` parameter, e.g., `percentile: 75`) |
| `sum_distinct_on` | Sum with dedup via `custom_primary_key_sql` |
| `average_distinct_on` | Average with dedup via `custom_primary_key_sql` |
| `median_distinct_on` | Median with dedup via `custom_primary_key_sql` |
| `percentile_distinct_on` | Percentile with dedup via `custom_primary_key_sql` |

### Common measure examples

```yaml
measures:
  count:
    aggregate_type: count

  total_revenue:
    sql: ${sale_price}
    aggregate_type: sum
    format: currency_2
    synonyms: [sales, income]
    description: "Total revenue from completed orders"

  average_order_value:
    sql: ${sale_price}
    aggregate_type: average
    format: currency_2

  unique_users:
    sql: ${user_id}
    aggregate_type: count_distinct

  p95_delivery_time:
    sql: ${delivery_hours}
    aggregate_type: percentile
    percentile: 95

  completed_orders:
    aggregate_type: count
    filters:
      status:
        is: complete

  california_revenue:
    sql: ${sale_price}
    aggregate_type: sum
    format: currency_2
    filters:
      state:
        is: California

  returned_orders:        # filtered count on a BOOLEAN flag (the most common filtered measure)
    aggregate_type: count
    filters:
      is_returned:
        is: true          # booleans take the operator form too — NOT a bare `is_returned: true`
```

> A filtered measure's `filters:` value is always an operator object (`{ is: … }`, `{ greater_than: … }`, …), never a bare scalar. The #1 mistake is writing `is_returned: true` or `status: "complete"` directly — both are rejected as an invalid filter spec.

### Measure Filter Conditions

| Condition | Example |
|-----------|---------|
| `is` | `status: { is: complete }` · boolean: `is_returned: { is: true }` (`false`/`null`/`falsey` per the boolean three-state — see [yaml-filter-syntax.md](yaml-filter-syntax.md)) |
| `is_not` | `status: { is_not: cancelled }` |
| `greater_than` / `greater_than_or_equal_to` | `amount: { greater_than: 100 }` |
| `less_than` / `less_than_or_equal_to` | `amount: { less_than: 1000 }` |
| `between` | `sale_price: { between: [50, 200] }` |
| `contains` | `name: { contains: smith }` |
| `starts_with` | `code: { starts_with: US }` |
| `ends_with` | `email: { ends_with: .com }` |
| `not` (IS NOT NULL) | `id: { not: null }` |

> Check a filtered measure against its unfiltered twin. On a topic-level measure, a `not: null` or multi-value `is:` condition on another view's field can be ignored with no error, while a single `is:` value applies. If the two measures return the same number, move the condition into `sql:` (`CASE WHEN ${other_view.key} IS NOT NULL THEN … END`).

> This table is a quick reference. For the complete condition catalog — `and`/`or` on one field, list matches, joined-view qualification (`users.country: { is: US }`), and the three filter contexts (measure filters, topic `always_where_filters`/`always_having_filters`, `default_filters`) — see [yaml-filter-syntax.md](yaml-filter-syntax.md).

## Format Values

### Numeric

| Format | Example | Notes |
|--------|---------|-------|
| `number_N` | `1,234.50` | N = decimal places (0-4) |
| `percent_N` | `24.4%` | |
| `id` | `123450` | No commas |
| `billions_N` | `1.20B` | |
| `millions_N` | `5.6M` | |
| `thousands_N` | `8.90K` | |
| `big` | auto | Uses millions if >1M, thousands if >1000, otherwise number |

### Currency

| Format | Example | Notes |
|--------|---------|-------|
| `currency_N` | `$1,234.50` | Default USD |
| `usdcurrency_N` | `$1,234.50` | Explicit USD |
| `eurcurrency_N` | `€1,234.50` | EUR |
| `gbpcurrency_N` | `£1,234.50` | GBP |
| `audcurrency_N` | `A$1,234.50` | AUD |
| `bigcurrency` | `$5.60M` | Scaled with symbol |
| `bigusdcurrency` | `$5.60M` | |
| `bigeurcurrency` | `€5.60M` | |
| `biggbpcurrency` | `£5.60M` | |
| `bigaudcurrency` | `A$5.60M` | |

### Accounting

| Format | Example | Notes |
|--------|---------|-------|
| `accounting` | `$(1,234.50)` | Parentheses for negatives |
| `usdaccounting` | `$(1,234.50)` | |
| `euraccounting` | `€(1,234.50)` | |
| `gbpaccounting` | `£(1,234.50)` | |
| `audaccounting` | `A$(1,234.50)` | |
| `financial` | `(1,234.50)` | No currency symbol |

### Date/Time

Use D3 time format strings: `"%Y-%m"`, `"%Y-%m-%d"`, `"%Y-%m-%d %H:%M:%S"`

## Topic Parameters

| Parameter | Description |
|-----------|-------------|
| `base_view` | Required. Primary view for the topic |
| `label` | Display name |
| `description` | Free text description |
| `joins` | Nested structure for join chains (e.g., `users: {}`) |
| `relationships` | Topic-level join definitions |
| `fields` | Field curation: `[order_items.*, users.name, -users.internal_id]` |
| `ai_context` | Guides Blobby's field mapping and behavior |
| `ai_fields` | Curates fields visible to AI (supports `*`, `-`, `tag:`) |
| `sample_queries` | Example questions with correct queries for AI. Each key is the name shown in the UI, so use a quoted Title Case key such as `"Revenue by Region, Last Month":`. Use relative dates (`time_for_duration: [1 complete months ago, 1 months]`) here and in `ai_context`: fixed dates go stale and teach the AI the wrong default period. Full reference for topic, composite-topic and model sample queries: `references/sample-queries.md` in the `omni-ai-optimizer` skill |
| `default_filters` | User-visible, removable filters applied to all queries |
| `always_where_sql` | Non-removable SQL filter on all rows |
| `always_where_filters` | Non-removable filter using filter syntax |
| `always_having_sql` | Non-removable SQL filter on aggregated results |
| `always_having_filters` | Non-removable filter on aggregated results using filter syntax |
| `access_filters` | Row-level access control via user attributes |
| `extends` | Inherit and override another topic |
| `template` | `true` — marks as template only (accessed via `extends`) |
| `hidden` | `true` — removes from workbook |
| `group_label` | Group the topic belongs to |
| `display_order` | Order in the field picker |
| `owners` | List of email addresses for topic owners |
| `views` | Customize views only in the context of this topic |
| `cache_policy` | Cache policy for the topic |
| `auto_run` | `false` — requires run click to return results |
| `default_row_limit` | Default row limit for queries (overrides model-level) |
| `base_view_label` | Display name for the base view table |
| `warehouse_override` | Different warehouse for queries using this topic |
| `required_access_grants` | Access grants for topic-level control |

## Composite Topic Parameters

A `.composite_topic` file. See [composite-topics.md](composite-topics.md).

| Parameter | Description |
|-----------|-------------|
| `topics` | Required. Member topics, a list |
| `shared_views` | Views present in every member topic; selectable once for the composite |
| `shared_dimensions` | Named dimensions with a `mappings:` entry per topic (`<topic>: { field: view.field }`); the join keys between member topics |
| `shared_measures` | Measures over the joined result: `sql:` over `${<topic>.<view>.<measure>}` references, no `aggregate_type`; a `filters:` block is not applied |
| `unrelated_dimension_handling` | `filter_only` (default), `null_fill`, or `repeat`: what a member topic's own dimensions can do in a query |
| `always_join_all_topics` | `true` — include every member even when it has no selected fields |
| `label`, `description`, `hidden`, `fields`, `ai_context`, `sample_queries`, `required_access_grants` | As on a regular topic |

## View Parameters (selected)

| Parameter | Description |
|-----------|-------------|
| `filters` | View-level block declaring filter-only fields (parameters with no column) read by other fields via Mustache. See [templated-filters.md](templated-filters.md) |
| `materialized_query` | Declares the view as a pre-aggregated table: `fields:` map (field → column), `base_view`, optional `topic` (only for a table built from a topic's query), optional `filters:` pin. Don't set `limit` or `offset`, or map a window-function field or a `*_distinct_on` measure. See [aggregate-awareness.md](aggregate-awareness.md) |

## Timeframes

Valid values for the `timeframes` parameter on date/time dimensions:

| Timeframe | Description |
|-----------|-------------|
| `raw` | Original timestamp |
| `date` | Date only |
| `week` | Week start |
| `month` | Month |
| `quarter` | Quarter |
| `year` | Year |
| `hour` | Hour |
| `minute` | Minute |
| `second` | Second |
| `millisecond` | Millisecond |
| `day_of_week_name` | e.g., Monday |
| `day_of_week_num` | 0-6 |
| `day_of_month` | 1-31 |
| `day_of_quarter` | 1-92 |
| `day_of_year` | 1-366 |
| `hour_of_day` | 0-23 |
| `month_name` | e.g., January |
| `month_num` | 1-12 |
| `quarter_of_year` | 1-4 |
| `fiscal_quarter` | Requires `fiscal_month_offset` |
| `fiscal_year` | Requires `fiscal_month_offset` |

Default if omitted: `raw`, `date`, `week`, `month`, `quarter`, `year`

## Groups

Bucket string field values using CASE-like logic:

```yaml
dimensions:
  customer_segment:
    sql: ${tier}
    groups:
      - filter:
          is: [enterprise, strategic]
        name: High Value
      - filter:
          is: [mid_market, growth]
        name: Mid Market
    else: SMB
    label: Customer Segment
```

- Only compatible with string fields
- `filter.is` accepts an array of values to match
- `else` assigns a fallback group for unmatched values

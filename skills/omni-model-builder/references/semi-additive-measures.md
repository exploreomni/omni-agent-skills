# Semi-Additive Measures

A measure with a `semi_additive:` block aggregates across every dimension except one date dimension. Along that dimension it reads only the rows on the last date of each group in the query. It needs `aggregate_type`.

When to use one: *Semi-additive measures* in [SKILL.md](../SKILL.md#semi-additive-measures).

## Shape

```yaml
measures:
  closing_balance:                 # the balance on each group's last date
    sql: ${balance}
    aggregate_type: sum
    semi_additive:
      order_by:
        - field: snapshot_date
      always_include: [ account_id ]

  opening_balance:                 # desc: true reads the first date instead
    sql: ${balance}
    aggregate_type: sum
    semi_additive:
      order_by:
        - field: snapshot_date
          desc: true
      always_include: [ account_id ]
```

| Key | Meaning |
|---|---|
| `order_by` | One entry: `field`, a dimension or a timeframe such as `created_at[date]`, and optional `desc: true`. Unlike a window measure's `order_by`, `null_sort` is refused when the file is written. |
| `always_include` | Optional list of dimensions. Each value contributes its own last row. |

`level_of_detail` and `window` can't be on the same measure. A query that selects one never reads an aggregate table: [What not to declare](aggregate-awareness.md#what-not-to-declare).

## How it reads rows

- The last date is found within each group of the query's dimensions, after the query's filters, the topic's `always_where_filters` and the measure's own `filters:`.
- With no date dimension in the query, a date range returns the value on the range's last date, not the sum over the range.
- Without `always_include`, an entity with no row on the group's last date contributes nothing. With `always_include: [ account_id ]`, each account contributes its own last row.
- Rows with a null `order_by` value are never read. A `sum` over a group with no rows to read shows 0.
- Neither `order_by` nor `always_include` is added to the query's grouping.

To test one, query it with a date range and no date dimension. Without `always_include`, it equals the plain measure filtered to the range's last date.

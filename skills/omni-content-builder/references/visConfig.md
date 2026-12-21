# visConfig Reference

Reference for a tile's visualization config — the v2 `visConfig` envelope, accepted `chartType` values, the classic cartesian `config` shapes (line, column, bar, area, scatter, combo) with worked examples, `resultConfig`, `aiConfig`, rendering pitfalls and common mistakes. Layer-compiled charts are in [layers.md](layers.md); KPI tiles in [kpi-tiles.md](kpi-tiles.md); pie, heatmap, boxplot, funnel, sankey and maps in [other-chart-types.md](other-chart-types.md); markdown and AI tiles in [markdown-tiles.md](markdown-tiles.md).

## Table of Contents

- [Where the visualization config lives](#where-the-visualization-config-lives)
- [chartType Values](#charttype-values)
- [chartType → visType → configType mapping](#charttype--vistype--configtype-mapping)
- [Config Object: Cartesian Charts](#config-object-cartesian-charts)
- [Layer-compiled cartesian charts (the Layers editor)](#layer-compiled-cartesian-charts-the-layers-editor)
- [Classic rules that change on a layer chart](#classic-rules-that-change-on-a-layer-chart)
- [KPI, pie, heatmap, boxplot, funnel, sankey, map, text and AI tiles](#kpi-pie-heatmap-boxplot-funnel-sankey-map-text-and-ai-tiles)
- [Complete Examples](#complete-examples)
- [Discovering Config for Advanced Chart Types](#discovering-config-for-advanced-chart-types)
- [resultConfig](#resultconfig)
- [aiConfig](#aiconfig)
- [Known rendering issues](#known-rendering-issues)
- [Common Mistakes](#common-mistakes)
- [Safe Defaults](#safe-defaults)

## Where the visualization config lives

A chart tile is driven by **one queryPresentation-level field**: the `visConfig` envelope. `chartType` and `fields` sit at its outer level; the renderer (`visType`) and the rendering spec are nested inside, with the spec **under `config`**:

```json
{
  "name": "My Tile",
  "type": "query",
  "prefersChart": true,
  "automaticVis": false,
  "visConfig": {
    "chartType": "columnStacked",
    "fields": ["..."],
    "version": 0,
    "visConfig": {
      "visType": "basic",
      "config": { "configType": "cartesian", "_dependentAxis": "y", "...": "spec" }
    }
  },
  "query": { "...": "full required-field set — see queryPresentations.md" }
}
```

Set `prefersChart: true` to default the tile to chart (vs. table) view, and `automaticVis: false` so the renderer uses your explicit spec instead of deriving one. (On create, the server seed tile can flip tile `"1"`'s `automaticVis` back to `true` — read back and re-patch if it matters.)

> **Reads return the shape you write.** `v2-get` / `v2-get-draft` return the inner config as `{ visType, config }`, so a tile read back can be written back unchanged, including for restores, duplicates, and moves. A spec sent flat beside `visType` is also accepted and moved under `config`. Misplaced *presentation*-level keys (`chartType` / `config` / `fields` at the tile top level) return a 400.

**Failure modes:**

| What you send | What happens |
|--------------|--------------|
| Inner spec **flat** beside `visType` | Accepted and moved under `config` on write. |
| `chartType` / `config` / `fields` at the presentation top level (v1 shape) | **400** "Unrecognized key". |
| `modelId` / `model_extension_id` inside `query` (or the v1 `query.visConfig` hint) | **Silently dropped** — tile queries are server-anchored to the workbook model. Omit them. |
| `query` missing required collection fields (`sorts`, `filters`, `calculations`, …) | **400** listing each missing field. |
| `barColor` / `areaColor` / `stackedBarColor` | Rejected — not in the `chartType` enum. |

**Verify after writing:** read the document back (`omni documents v2-get <identifier>` or `v2-get-draft`) and confirm the tile's `visConfig.chartType` is set and `visConfig.visConfig.config` is non-empty.

## chartType Values

These are the supported `chartType` values for building tiles with a structured inner `config`. Three enum values are not authored through this skill: `code` (the raw Vega editor, `visType: "vegalite"`), `omni-spreadsheet`, and the deprecated `summaryValue`. A stacked **column** is vertical; a stacked **bar** is horizontal.

| chartType | Family | Description |
|-----------|--------|-------------|
| `"auto"` | Auto | Let Omni choose the chart type |
| `"table"` | Table | Data table |
| `"kpi"` | KPI | Single value / big number |
| `"line"` | Cartesian | Line chart |
| `"lineColor"` | Cartesian | Line chart with color (series) encoding |
| `"column"` | Cartesian | Vertical bars |
| `"columnGrouped"` | Cartesian | Grouped vertical bars |
| `"columnStacked"` | Cartesian | Stacked vertical bars |
| `"columnStackedPercentage"` | Cartesian | 100% stacked vertical bars |
| `"bar"` | Cartesian | Horizontal bars |
| `"barGrouped"` | Cartesian | Grouped horizontal bars |
| `"barStacked"` | Cartesian | Stacked horizontal bars |
| `"barStackedPercentage"` | Cartesian | 100% stacked horizontal bars |
| `"barLine"` | Cartesian | Combo bar + line |
| `"area"` | Cartesian | Area chart |
| `"areaStacked"` | Cartesian | Stacked area chart |
| `"areaStackedPercentage"` | Cartesian | 100% stacked area chart |
| `"point"` | Cartesian | Scatter plot |
| `"pointColor"` | Cartesian | Scatter with color encoding |
| `"pointSize"` | Cartesian | Scatter with size encoding |
| `"pointSizeColor"` | Cartesian | Bubble (size + color) |
| `"boxplot"` | Cartesian/boxplot | Box-and-whisker plot |
| `"heatmap"` | Heatmap | Heatmap grid |
| `"pie"` | Polar | Pie / donut |
| `"funnel"` | Funnel | Funnel chart |
| `"sankey"` | Sankey | Sankey flow diagram |
| `"map"` | Map | Point map (lat/lng) |
| `"regionMap"` | Map | Choropleth / region map |
| `"svgMap"` | Map | SVG region map (`visType: "svg-map"`) |
| `"treemap"` | Treemap | Treemap (`visType: "treemap"`) |
| `"markdown"` | Text | Markdown content tile |
| `"omni-ai-summary-markdown"` | Text | AI-generated summary tile |
| `"singleRecord"` | Detail | Single record viewer |

> **Not valid** (common mistakes): `barColor`, `areaColor`, `stackedBarColor`, `scatter`, `rect`. Use `column`/`bar`, `area`, `columnStacked`/`barStacked`, `point`, and `heatmap` respectively.

## chartType → visType → configType mapping

`visType` is the renderer. `configType` is the discriminator **inside the inner `config`** (`visConfig.visConfig.config` on write) — and it only exists for the `"basic"` renderer (cartesian, polar, heatmap, boxplot). Funnel/sankey/map/etc. have their own `visType` and **no `configType`**.

| chartType | visType | configType | mark.type | _dependentAxis |
|-----------|---------|------------|-----------|----------------|
| `table` | `omni-table` | — | — | — |
| `kpi` | `omni-kpi` | — | — | — |
| `line`, `lineColor` | `basic` | `cartesian` | `line` | `y` |
| `column`, `columnGrouped`, `columnStacked`, `columnStackedPercentage` | `basic` | `cartesian` | `bar` | `y` |
| `bar`, `barGrouped`, `barStacked`, `barStackedPercentage` | `basic` | `cartesian` | `bar` | `x` |
| `area`, `areaStacked`, `areaStackedPercentage` | `basic` | `cartesian` | `area` | `y` |
| `point`, `pointColor`, `pointSize`, `pointSizeColor` | `basic` | `cartesian` | `point` | `y` |
| `barLine` | `basic` | `cartesian` | per-series | `y` |
| `pie` | `basic` | `polar` | — | — |
| `heatmap` | `basic` | `heatmap` | — | — |
| `boxplot` | `basic` | `boxplot` | — | — |
| `funnel` | `funnel` | — | — | — |
| `sankey` | `sankey` | — | — | — |
| `map` | `map` | — | — | — |
| `regionMap` | `map` | — | — | — |
| `svgMap` | `svg-map` | — | — | — |
| `treemap` | `treemap` | — | — | — |
| `markdown` | `omni-markdown` | — | — | — |
| `singleRecord` | `single-record` | — | — | — |

## Config Object: Cartesian Charts

Line, column, bar, area, scatter, and combo charts use the cartesian config (`configType: "cartesian"`). This is the most common config type.

The shapes in this section are the **classic** compiler's, kept for tiles saved before Layers. A new X/Y tile is layer-compiled: start from [layers.md](layers.md), or add `behaviors.useLayerCompiler: true` to a recipe here and fold same-axis same-mark measures as layers.md describes. A config without the flag renders through the classic compiler.

| Field | Required | Type | Description |
|-------|----------|------|-------------|
| `configType` | Yes | string | Always `"cartesian"` |
| `_dependentAxis` | Yes | string | `"y"` for vertical charts (line, area, **column**, scatter); `"x"` for horizontal **bar** charts |
| `x` | Conditional | object | Independent (category) axis field; used when `_dependentAxis: "y"` |
| `y` | Conditional | object | Independent (category) axis field; used when `_dependentAxis: "x"` (horizontal bars) |
| `mark` | Yes | object | `{ "type": "line" \| "bar" \| "area" \| "point" }` (both column and bar use `"bar"`) |
| `color` | Yes | object | Color/stacking config (see below) |
| `series` | Yes | array | Measure fields, each with `"yAxis": "y"` (vertical) or `"xAxis": "x"` (horizontal) |
| `tooltip` | Yes | array | Fields shown on hover |
| `behaviors.stackMultiMark` | No | boolean | `true` for stacked, `false` for grouped/overlay |
| `behaviors.useLayerCompiler` | No | boolean | Send `true` on every new X/Y tile (the layer compiler and the Layers editor); absent or `false` is the classic compiler, for existing tiles only. See [layers.md](layers.md) |
| `size` | No | object | Field for bubble sizing (`pointSize` / `pointSizeColor`) |

### Axis fields (`x` / `y`)

There are **two distinct uses** of `x`/`y` in a cartesian config, and the axis-styling object lives at different depths in each:

- The **independent (dimension) axis** carries the field mapping *and* its styling: `{ "field": {...}, "axis": { …styling… } }`. For a vertical chart that's `x`; for a horizontal bar it's `y`.
- The **dependent (value) axis** carries **only styling** (no field — measures live in `series`): `{ "axis": { …styling… }, … }`. For a vertical chart that's `y`; for a horizontal bar it's `x`.

```json
"x": { "field": { "name": "order_items.created_at[month]" } },
"y": { "axis": { "domain": { "zero": false }, "title": { "value": "Revenue ($)" } } }
```

> **The styling object is always nested one level down, under `axis`.** Putting `domain`/`title`/`scale` directly on `x`/`y` (e.g. `y.domain`, `y.min`) is **silently ignored** — the #1 axis-config mistake. The correct path is `<axisName>.axis.<prop>`.

#### `axis` styling properties (all optional)

| Property | Shape | Notes |
|----------|-------|-------|
| `domain` | `{ "min": num, "max": num, "zero": bool }` | **Object, not an array.** Zoom/range the value axis. `min`/`max` are **raw data values** — for a percentage field use decimals (`0.6` = 60%); for currency use raw numbers (`1000000` = $1M). |
| `title` | `{ "value": "string", "format": {…} }` | Axis title text. **Set `"value": ""` to remove** a title (e.g. drop a redundant dimension-axis title so long category labels get room to wrap instead of truncating). |
| `scale` | `{ "type": "linear" \| "log" \| "pow" \| "sqrt" \| "symlog" }` | `log` takes optional `base`; `pow` takes `exponent`; `symlog` takes `constant`. **`scale` is distinct from `domain`** — don't put min/max here. |
| `label` | `{ "format": { "angle": num, "format": "string", "fontSize": num, … } }` | Tick-label rotation and number/date format. (Not `tickFormat`.) |
| `grid` | `{ "enabled": bool, "line": { "color", "dash": [n], "opacity", "width" } }` | Gridline visibility/style. |
| `showLabels` / `showTicks` / `showAxisLine` | `bool` | Toggle tick labels, tick marks, the axis line. (Not `showLabel`/`showGridLines`.) |
| `tickCount` | `num` \| `{ "interval": "month", "step": 1 }` | Tick density. |
| `sort` | `{ "field": "string", "order": "ascending" \| "descending" }` | Category-axis sort. |
| `referenceLine` | `{ "enabled": true, "value": num, "label": "string", "line": { "color", "dash": [4,4] } }` | **Native target/threshold/goal line** — see [Reference lines](#reference-lines-trend-lines-moving-averages). |

**"Unpin from Zero"** (the UI checkbox) = `<valueAxis>.axis.domain.zero: false`. Omni pins value axes to zero by default, so a near-constant series (e.g. gross margin ~52–54%) looks dead flat until you set this. For a **horizontal bar** the value axis is `x`, so zoom it with `x.axis.domain` (e.g. `{ "min": 0.50, "max": 0.65, "zero": false }`).

> **For BAR charts, `zero: false` alone does nothing — a bar is anchored at 0 by nature.** To zoom a clustered bar chart (all bars nearly the same length, e.g. sell-through 88–95%), set an **explicit `domain.{min,max}`**; `zero:false` only matters for line/area/point. **Caveat:** a hard-coded `domain` can make bars *vanish* if the underlying values later move outside `[min,max]` — when the data changes (or a filter changes the values), re-fit the domain, or the bars render off-canvas.

### color object — controls stacking and series color

| Pattern | Usage |
|---------|-------|
| `{}` | Single series, auto color |
| `{ "_stack": "group", "field": { "name": "..." } }` | Grouped (side-by-side) — `chartType` `*Grouped` |
| `{ "_stack": "stack", "field": { "name": "..." } }` | Stacked — `chartType` `*Stacked` |
| `{ "_stack": "stack_percentage", "field": { "name": "..." } }` | 100% stacked — `chartType` `*StackedPercentage` |
| `{ "field": { "name": "..." } }` | Color by dimension (no stacking) — e.g. multi-series line/scatter |

> **`_stack` enum is `group` / `stack` / `stack_percentage` / `overlay`.** 100% stacking is **`stack_percentage`**, *not* `"normalize"`.

The `color.field` is the dimension that splits the series; it must also be in `query.pivots` for stacked/grouped charts.

**Custom colors on the `color` object** (all optional; omit to use Omni's curated defaults):

| Property | Shape | Notes |
|----------|-------|-------|
| `values` | `{ "<dimValue>": "#hex", … }` | **Pin specific dimension values to specific colors** (e.g. `{ "Complete": "#1FAE7E", "Cancelled": "#E5484D" }`). |
| `else` | `"#hex"` | Fallback color for values not in `values`. |
| `range` | `["#hex", …]` | Custom palette array. **Only applies when `_scheme: "custom"`.** |
| `_scheme` | `"string"` | Named palette, or `"custom"` to use `range`. |
| `reverse` | `bool` | Reverse the palette direction. |
| `stackSort` | `{ "by": "label" \| "size" \| "sum", "order": "ascending" \| "descending" }` | Order of stacked segments. |
| `ignoreModeledColors` | `bool` | Ignore colors defined on the model field. |

### series array

```json
"series": [
  { "field": { "name": "order_items.total_revenue" }, "yAxis": "y" }
]
```

Per-entry properties:

| Property | Shape | Notes |
|----------|-------|-------|
| `field` | `{ "name": "view.field" }` | The measure to plot. |
| `yAxis` / `xAxis` | `"y"` \| `"y2"` / `"x"` \| `"x2"` | Primary vs secondary axis. Use `y2`/`x2` for a series on a different scale/unit (combo charts). |
| `mark` | `{ "type": "...", "_mark_color": "#hex", "line": {…} }` | Per-series mark (combo charts) **and per-series solid color** — see below. |
| `dataLabel` | `{ "enabled": true, "position": "...", "minValue": num, "useSparseLabelAlgorithm": bool }` | Value labels on points. |
| `title` | `{ "value": "string" }` | **Series legend/tooltip label.** This is the legend label, **not `series[].label`** — there is no `label` property on a series; the renderer reads `series[].title.value`, falling back to the measure's field label when unset. So a series with only `label` silently shows the field label in the legend. |
| `regression` | `{ "enabled": true, "method": "..." }` | Native trend line — see below. |
| `movingAverage` | `{ "enabled": true, "window": {…} }` | Native moving average — see below. |
| `totals` | `{ "enabled": true, … }` | Stacked-total labels (`simpleTotals`). |

> **Per-series solid color is `series[].mark._mark_color` (a hex string), not `series[].color`.** `series[].color` exists but is a per-*layer* dimension-encoding slot that is **ignored on the standard render path** — setting a hex there does nothing. To force one solid color on a series, set `mark._mark_color` and add `manual: true` (the `manual` flag marks the color as user-set so the auto-styler won't overwrite it on the next render).
>
> ```json
> "series": [{ "field": { "name": "order_items.total_revenue" }, "yAxis": "y",
>              "mark": { "type": "bar", "_mark_color": "#1FAE7E" }, "manual": true }]
> ```
>
> For coloring by a **dimension value** instead (e.g. status → color), use `config.color.values` (above), not a per-series color.

### Reference lines, trend lines, moving averages

These are **native cartesian features** — reach for them before modeling extra fields or building separate tiles.

- **Reference line** (target / threshold / goal) — on the **value axis's** `axis` object:
  ```json
  "y": { "axis": { "referenceLine": { "enabled": true, "value": 100000,
                    "label": "Target", "line": { "color": "#888", "dash": [4, 4] } } } }
  ```
- **Regression / trend line** — per series. `method`: `"linear"`, `"log"`, `"exp"`, `"pow"`, `"quad"`, `"poly"`:
  ```json
  "series": [{ "field": { "name": "order_items.total_revenue" }, "yAxis": "y",
               "regression": { "enabled": true, "method": "linear" } }]
  ```
- **Moving average** — per series. `window.type`: `"lagging"` or `"center"`:
  ```json
  "series": [{ "field": { "name": "order_items.total_revenue" }, "yAxis": "y",
               "movingAverage": { "enabled": true, "window": { "period": 7, "type": "lagging" } } }]
  ```

### Dashed / styled lines (e.g. a dotted projection or forecast overlay)

A line/area series mark takes a `line` style object — `dash` makes it dotted. This is the clean way to render a **projection/forecast overlay** as a second, visually-distinct series on the same chart (rather than a separate tile): plot the actual measure as a solid line and the projected measure as a dashed one.

```json
"series": [
  { "field": { "name": "order_items.total_revenue" },     "yAxis": "y",
    "mark": { "type": "line", "line": { "width": 2 } } },
  { "field": { "name": "order_items.projected_revenue" }, "yAxis": "y",
    "mark": { "type": "line", "_mark_color": "#888",
              "line": { "dash": [5, 4], "point": false } } }
]
```

`line` properties: `dash` (`[on, off]` px), `color`, `width`, `opacity`, `interpolate` (e.g. `"monotone"`, `"step"`), `point` (show/hide markers).

**Projection as a ghost *column* (not a line).** The same run-rate calc works on a `barLine`/`column` chart: add the projected measure as a **second bar series** that **overlays** the actual at the same x (both from baseline 0; the ghost peeks above the shorter actual). Draw order = series-array order, so list the projected bar **first** (behind) and the solid actual **second** (front); give the ghost a translucent fill (e.g. 8-digit hex `"#94A3B8A6"` slate to match the gray "projected" convention) so only its run-rate *cap* shows above the actual partial bar.
- **Two same-mark bar series default to STACK — you must force overlay** (classic compiler; on a layer chart they overlay and cannot be stacked without a Measure values fold, see [layers.md](layers.md)). `behaviors.stackMultiMark:false` is *not* enough: when an axis has ≥2 series of the same stackable mark (bar/area) and no explicit stack, the compiler defaults to `STACK`, so the ghost stacks *on top of* the actual (gray top = actual + projected) instead of overlapping. Set **`config.color._stack: "overlay"`** (enum: `group`/`stack`/`stack_percentage`/`overlay`) — the compiler returns that explicit value before falling through to the same-mark STACK default, and `OVERLAY` skips the stacking-field encodings so both bars draw from zero. Tell-tale of the bug: the dependent axis auto-scales to ~`actual+projected` instead of ~`projected`.
- **Watch the anchor branch.** A run-rate projection table-calc (the `OMNI_OFFSET_MULTI`/`OMNI_FX_ROW`/`COUNT_A` "is-this-the-last-row" pattern) is typically non-null on the **last *two*** rows: the current month gets the projected value, and the **second-to-last** gets its *actual* value as an anchor — necessary so a projection **line** visibly connects from the last complete point. For a **column** overlay that anchor paints an unwanted ghost cap on the prior month. Strip it: the calc's outer `CASE` has the shape `CASE(isLastRow, projection, CASE(isSecondToLast, actual, null))` — replace `operand[2]` (the inner anchor `CASE`) with a `null` literal so only the current month projects.
- A run-rate projection needs a date-extent measure (`max(timestamp)` cast through the session timezone, like `last_order_date`/`last_session_date`) **on the topic's own base view** — it can't reach a `max-date` measure on a view the topic doesn't join.
  **Select that measure into the query** and give it no `series` entry, so the chart doesn't plot it — then the calc references a *selected* field.
  Don't set `allow_refs_to_unselected_fields:true` by hand to reference it while unselected; only the parser sets it, on AI SQL-gen calcs. With it set by hand, the SQL runs, but the calc shows `#ERROR — No such field … in query` and won't open in the workbook formula editor.
  Selecting the date **measure** does *not* change grain (it's an aggregate, not a `GROUP BY` key — confirm row count is unchanged); selecting a **dimension** changes grain, and a field from a newly joined view can duplicate rows.

### Small multiples (faceting)

Split one chart into per-category panels with `config.facet`:

```json
"facet": { "column": { "field": { "name": "products.category" } }, "wrap": true, "wrapColumns": 3 }
```

Use `column` and/or `row`; `wrap: true` + `wrapColumns` controls trellis wrapping. Scales/axes default to shared.

## Layer-compiled cartesian charts (the Layers editor)

Omni renders a cartesian config through one of two compilers, and the config decides which:

| | Classic compiler | Layer compiler (the Layers editor) |
|---|---|---|
| Selected by | `behaviors.useLayerCompiler` absent or `false` | `behaviors.useLayerCompiler: true` |
| Who writes it | Any config saved before Layers; an API-created tile sent without the flag | Every X/Y chart created in the UI since Layers went on, the UI's upgrade actions, and every X/Y tile you create |

Send the flag on every tile you create; without it the tile opens in the classic editor. The per-layer shape, the Measure values fold, the recipes for creating a layer chart or moving a tile either way, the editor's labels mapped to keys, the keys the layer schema accepts (an undeclared key drops the tile back to classic with no error), a catalog of rendered shapes, and which classic gotchas still hold: **[layers.md](layers.md)**.

## Classic rules that change on a layer chart

| Classic rule (this file) | On a layer-compiled chart |
|---|---|
| `series[].color: "#hex"` is ignored; `series[].label` is ignored; `domain` directly on `y` is ignored | **Worse than ignored: any key the layer schema does not declare drops the tile back to the classic editor and compiler**, flag and all, with no error; the chart still draws through the classic path. All three were tested. When a layer chart opens in the X-Axis / Left-Axis / Right-Axis editor, remove the undeclared key (see [What a layer can carry](layers.md#what-a-layer-can-carry)) and read back. A solid layer color is `mark._mark_color` + `manual: true`; per-value colors go in `colorFields`; the legend label is `title.value`; axis styling goes under `axis` |
| Two same-mark bar series default to STACK; set `color._stack: "overlay"` to overlay | Layers never stack across layers: two bar layers on one axis **overlay** whatever `_stack` says at the root or on the layers. To stack them, fold them into one Measure values layer |
| Stack dimension goes in root `color.field` + `query.pivots` | The pivot is still required; the color field lives on the layer (`series[].color.field`). A root `color.field` still works when you move a classic config over |
| `series[].mark._mark_color` + `manual: true` | Still the per-layer solid color (and what the editor writes) |
| A grouped dimension the chart does not encode: bars stack the rows into a sum, lines zigzag; no fix | Same rendering with the flag alone; `query.column_totals` on the last dimension the layer keeps draws the subtotal rows instead, the only correct result for a non-additive measure ([fewer dimensions than the query](layers.md#a-layer-that-uses-fewer-dimensions-than-the-query-smart-aggregation)) |
| `series[].title.value` for the legend label | Still works |
| Axis styling under `<axis>.axis` | Still works |
| `_dependentAxis`, `yAxis` / `xAxis`, `y2` for the right axis | Unchanged |
| A table calculation on a tile | Unchanged, with two things a layer chart makes visible: a calculation must have every field it references in `query.fields`, or it is `#ERROR!` and a fold that includes it draws nothing; and a per-month total line beside a layer colored by a pivoted dimension is not reachable from that one query (the colorless layer draws every pivot row; `row_totals` on the measure blanks the chart; `column_totals` does not roll the pivot up) |
| A query dimension the chart does not encode is simply ignored | A layer that omits a grouped dimension draws every row (a line zigzags) unless the query carries a `column_totals` subtotal on the last dimension the layer keeps |

## KPI, pie, heatmap, boxplot, funnel, sankey, map, text and AI tiles

These families have their own references: [kpi-tiles.md](kpi-tiles.md) for the native KPI tile and its `markdownConfig` entry types; [other-chart-types.md](other-chart-types.md) for pie and donut, heatmap, boxplot, funnel, sankey, point map and region map; [markdown-tiles.md](markdown-tiles.md) for markdown and AI-summary tiles, including their config shape.

## Complete Examples

**Convention:** the first example shows a complete tile in the v2 envelope. Every example after it shows **only the `visConfig` envelope** — drop it into a tile alongside `name`, `type: "query"`, `topicName`, `prefersChart: true`, `automaticVis: false`, and a `query` with the full required-field set (see [queryPresentations.md](queryPresentations.md)).

### Line Chart (complete tile)

```json
{
  "name": "Monthly Revenue Trend",
  "type": "query",
  "topicName": "order_items",
  "prefersChart": true,
  "automaticVis": false,
  "visConfig": {
    "chartType": "lineColor",
    "fields": ["order_items.created_at[month]", "order_items.total_revenue"],
    "version": 0,
    "visConfig": {
      "visType": "basic",
      "config": {
        "x": { "field": { "name": "order_items.created_at[month]" } },
        "mark": { "type": "line" },
        "color": {},
        "series": [{ "field": { "name": "order_items.total_revenue" }, "yAxis": "y" }],
        "tooltip": [
          { "field": { "name": "order_items.created_at[month]" } },
          { "field": { "name": "order_items.total_revenue" } }
        ],
        "behaviors": { "stackMultiMark": false },
        "configType": "cartesian",
        "_dependentAxis": "y"
      }
    }
  },
  "query": {
    "table": "order_items",
    "fields": ["order_items.created_at[month]", "order_items.total_revenue"],
    "sorts": [{ "column_name": "order_items.created_at[month]", "sort_descending": false }],
    "filters": { "order_items.created_at": { "type": "date", "kind": "TIME_FOR_INTERVAL_DURATION", "ui_type": "PAST", "left_side": "6 months ago", "right_side": "6 months" } },
    "limit": 100,
    "join_paths_from_topic_name": "order_items",
    "calculations": [], "column_totals": {}, "row_totals": {},
    "fill_fields": [], "pivots": [], "userEditedSQL": ""
  }
}
```

### Column Chart (Vertical Bars)

```json
"visConfig": {
  "chartType": "column",
  "fields": ["products.category", "order_items.total_revenue"],
  "version": 0,
  "visConfig": {
    "visType": "basic",
    "config": {
      "x": { "field": { "name": "products.category" } },
      "mark": { "type": "bar" },
      "color": {},
      "series": [{ "field": { "name": "order_items.total_revenue" }, "yAxis": "y" }],
      "tooltip": [
        { "field": { "name": "products.category" } },
        { "field": { "name": "order_items.total_revenue" } }
      ],
      "behaviors": { "stackMultiMark": false },
      "configType": "cartesian",
      "_dependentAxis": "y"
    }
  }
}
```

### Bar Chart (Horizontal Bars)

Dimension on y-axis, measure on x-axis. Note `_dependentAxis: "x"` and `series[].xAxis`.

```json
"visConfig": {
  "chartType": "bar",
  "fields": ["products.name", "order_items.total_revenue"],
  "version": 0,
  "visConfig": {
    "visType": "basic",
    "config": {
      "y": { "field": { "name": "products.name" } },
      "mark": { "type": "bar" },
      "color": {},
      "series": [{ "field": { "name": "order_items.total_revenue" }, "xAxis": "x" }],
      "tooltip": [
        { "field": { "name": "products.name" } },
        { "field": { "name": "order_items.total_revenue" } }
      ],
      "behaviors": { "stackMultiMark": false },
      "configType": "cartesian",
      "_dependentAxis": "x"
    }
  }
}
```

### Stacked Column Chart (Vertical)

`_stack: "stack"` with a **pivoted** color dimension — the query must include `"pivots": ["order_items.status"]`. For horizontal, use `chartType: "barStacked"` with `_dependentAxis: "x"` and `series[].xAxis: "x"`. For 100% stacking, use `columnStackedPercentage` with `color._stack: "stack_percentage"`.

```json
"visConfig": {
  "chartType": "columnStacked",
  "fields": ["order_items.created_at[quarter]", "order_items.status", "order_items.distinct_order_count"],
  "version": 0,
  "visConfig": {
    "visType": "basic",
    "config": {
      "x": { "field": { "name": "order_items.created_at[quarter]" } },
      "mark": { "type": "bar" },
      "color": { "_stack": "stack", "field": { "name": "order_items.status" } },
      "series": [{ "field": { "name": "order_items.distinct_order_count" }, "yAxis": "y" }],
      "tooltip": [
        { "field": { "name": "order_items.created_at[quarter]" } },
        { "field": { "name": "order_items.status" } },
        { "field": { "name": "order_items.distinct_order_count" } }
      ],
      "behaviors": { "stackMultiMark": true },
      "configType": "cartesian",
      "_dependentAxis": "y"
    }
  }
}
```

### Stacked Area Chart

Same as the stacked column but `chartType: "areaStacked"` and `mark.type: "area"`.

### Combo Chart (Bar + Line)

`chartType: "barLine"`; each series carries its own `mark`, and the line series uses the secondary axis `yAxis: "y2"`.

```json
"visConfig": {
  "chartType": "barLine",
  "fields": ["order_items.created_at[month]", "order_items.total_revenue", "order_items.count"],
  "version": 0,
  "visConfig": {
    "visType": "basic",
    "config": {
      "x": { "field": { "name": "order_items.created_at[month]" } },
      "mark": { "type": "bar" },
      "color": {},
      "series": [
        { "field": { "name": "order_items.total_revenue" }, "yAxis": "y", "mark": { "type": "bar" } },
        { "field": { "name": "order_items.count" }, "yAxis": "y2", "mark": { "type": "line" } }
      ],
      "tooltip": [
        { "field": { "name": "order_items.created_at[month]" } },
        { "field": { "name": "order_items.total_revenue" } },
        { "field": { "name": "order_items.count" } }
      ],
      "behaviors": { "stackMultiMark": false },
      "configType": "cartesian",
      "_dependentAxis": "y"
    }
  }
}
```

### Scatter / Bubble

`chartType: "pointColor"` (color by dimension) or `"pointSizeColor"` (add `size`). `mark.type: "point"`.

```json
"visConfig": {
  "chartType": "pointSizeColor",
  "fields": ["order_items.average_sale_price", "order_items.count", "order_items.total_revenue", "products.category"],
  "version": 0,
  "visConfig": {
    "visType": "basic",
    "config": {
      "x": { "field": { "name": "order_items.average_sale_price" } },
      "mark": { "type": "point" },
      "color": { "field": { "name": "products.category" } },
      "size": { "field": { "name": "order_items.total_revenue" } },
      "series": [{ "field": { "name": "order_items.count" }, "yAxis": "y" }],
      "tooltip": [
        { "field": { "name": "order_items.average_sale_price" } },
        { "field": { "name": "order_items.count" } },
        { "field": { "name": "order_items.total_revenue" } },
        { "field": { "name": "products.category" } }
      ],
      "behaviors": { "stackMultiMark": false },
      "configType": "cartesian",
      "_dependentAxis": "y"
    }
  }
}
```

### Table (No Chart)

Set `prefersChart: false` on the tile; the inner `config` is an empty object.

```json
"visConfig": {
  "chartType": "table",
  "fields": ["order_items.status", "order_items.count", "order_items.total_revenue"],
  "version": 0,
  "visConfig": { "visType": "omni-table", "config": {} }
}
```

---

## Discovering Config for Advanced Chart Types

For families not fully covered here (funnel, sankey, boxplot, map, regionMap, singleRecord), read back an existing dashboard that uses the chart:

```bash
omni documents v2-get <identifier>
```

Each tile's `visConfig` shows the persisted `chartType`, `fields`, and inner `visConfig` with the rendering spec under `config`, the same shape you write, so it can be reused as a template as is.

> **Tip**: When the organization already has dashboards with the chart types you need, read them back once and reuse those `config` objects as templates.

## resultConfig

Optional field on `queryPresentation` for the workbook's Results table settings, with the same keys as the omni-table inner config below.
A dashboard table tile uses it in place of its own inner config when that config is empty or missing, `prefersChart` is `true`, and `resultConfig` has a `tableType`.
When adding an inner config to such a tile, start from a copy of its `resultConfig`.

### Table display & conditional formatting

**Table display and conditional formatting go in the omni-table's inner config** (`visConfig.visConfig.config`).
To confirm a setup, write the table on a draft and read it back with `omni documents v2-get-draft`: the formatters come back under the inner `config`.
The inner config takes: `tableType` (`"stretch"` fills the tile; default `"spreadsheet"` hugs left), `rowBanding` (`{enabled, bandSize}`), `hideIndexColumn`, `columnFormats` (`{ "<view.field>": { align: "left"|"right" } }`), `fieldVisibility` ([Hiding a column](#hiding-a-column)), `enablePagination` ([Paging a table](#paging-a-table)), and **`conditionalFormatters`**:

```jsonc
// visConfig.visConfig = { visType: "omni-table", config: {
//   tableType: "stretch", rowBanding: { enabled: true, bandSize: 1 }, hideIndexColumn: true,
//   columnFormats: { "view.field": { "align": "right" } },
"conditionalFormatters": [
  { "id": "rate_scale", "type": "scale",
    "selection": { "type": "field", "field": "view.rate", "target": "view.rate" },
    "format": { "domain": { "min": 0.94, "mid": 0.96, "max": 0.98 }, "range": ["#d73027","#ffffbf","#1a9850"] } },
  // reversed scale = reverse the `range`. Scale formatters take NO backgroundColor (source strips it).
  { "id": "days_high", "type": "single",
    "selection": { "type": "field", "field": "view.avg_days", "target": "view.avg_days" },
    "rule":   { "type": "greater-than", "value": 5, "valueType": "number" },   // rule types: table below
    "format": { "backgroundColor": "#ffeeee", "color": "#990000", "fontWeight": "bold", "fontStyle": "italic" } }
] }
```

`rule.type` must come from this table. The API stores any other name without an error, and that rule never matches, so no cell is formatted; check the colors in a rendered dashboard ([downloads.md](downloads.md)).

| `valueType` | `rule.type` | Value keys |
|---|---|---|
| `number`, `date` | `equal-to`, `not-equal-to`, `greater-than`, `greater-than-or-equal-to`, `less-than`, `less-than-or-equal-to` | `value` |
| `number`, `date` | `between`, `not-between` | `min`, `max` |
| `number`, `date` | `null`, `not-null` | none |
| `text` | `text-equal-to`, `text-not-equal-to`, `contains`, `does-not-contain`, `starts-with`, `ends-with` | `value` |
| `text` | `empty`, `not-empty` | none |

Text rules compare the cell's raw value, case-sensitive. To color a text column by value (buckets such as `0-30` and `31-60`), add one `text-equal-to` rule per value:

```jsonc
{ "id": "bucket_0_30", "type": "single",
  "selection": { "type": "field", "field": "view.days_bucket", "target": "view.days_bucket" },
  "rule":   { "type": "text-equal-to", "value": "0-30", "valueType": "text" },
  "format": { "backgroundColor": "#e6f4ea" } },
{ "id": "bucket_31_60", "type": "single",
  "selection": { "type": "field", "field": "view.days_bucket", "target": "view.days_bucket" },
  "rule":   { "type": "text-equal-to", "value": "31-60", "valueType": "text" },
  "format": { "backgroundColor": "#fff4e5" } }
```

`selection.type` may be `field`, `row`, or `cellRange`; **`selection` carries both `field` and `target`** (same value for a field selection). With **`automaticVis: true`**, conditional formatting still renders as long as the formatters are in this inner `config`. The whole spec sits under `config`, on write and on read.

### Hiding a column

To keep a field in the query and off the table, set it to `false` under `fieldVisibility` in the inner config (`visConfig.visConfig.config`):

```jsonc
"visConfig": {
  "chartType": "table",
  "fields": ["order_items.created_at[month]", "order_items.total_revenue", "order_items.order_count", "revenue_per_order"],
  "version": 0,
  "visConfig": { "visType": "omni-table", "config": {
    "fieldVisibility": { "order_items.order_count": false }
  } }
}
```

- A key is a field name as `query.fields` writes it, timeframe bracket included, or a calculation's `calc_name`.
- A hidden dimension still groups and sorts the rows. On a pivoted table, a hidden measure is hidden under every pivot value.
- The API stores any key without an error, and one that matches no field hides nothing. Check the columns in a PNG render ([downloads.md](downloads.md)).
- A `csv` or `xlsx` download still includes the column: [downloads.md](downloads.md#hidden-columns).

### Paging a table

A table tile shows at most `limit` rows, and never more than 50,000. To let viewers page through the rest, set `enablePagination: true` in the inner config (`visConfig.visConfig.config`); it is off by default. `limit` is then the page size (50,000 on a raw SQL tile, where `limit` does not apply), and each page re-runs the query with `query.offset`.

- Set `limit` so a page and the paging controls below it fit the tile; count the rows a PNG render shows ([downloads.md](downloads.md)). The paging controls are in the table footer, after the page's last row.
- Sort on every dimension in `query.fields`, so pages don't overlap or skip rows.
- A PNG or PDF download shows the rows that fit the tile and never the paging controls.

```jsonc
"prefersChart": false,
"visConfig": {
  "chartType": "table",
  "fields": ["order_items.id", "order_items.status", "order_items.total_revenue"],
  "version": 0,
  "visConfig": { "visType": "omni-table", "config": { "enablePagination": true } }
},
"query": {
  "fields": ["order_items.id", "order_items.status", "order_items.total_revenue"],
  "limit": 25,
  "sorts": [
    { "column_name": "order_items.id", "sort_descending": false },
    { "column_name": "order_items.status", "sort_descending": false }
  ]
  // plus the other required query fields
}
```

## aiConfig

Enables AI-generated descriptions/subtitles on tiles:

```json
"aiConfig": {
  "description": { "enabled": true, "aiContext": "Summarize this data focusing on trends" },
  "subTitle": { "enabled": true, "aiContext": "One-line summary of the key takeaway" }
}
```

## Known rendering issues

- **Markdown tiles need `automaticVis: false`** — otherwise the renderer auto-derives a chart and the tile is blank. See [this reference](#table-of-contents); markdown KPI and card recipes are in [markdown-tiles.md](markdown-tiles.md).
- **A tile with no real `visConfig` renders as "Item missing".** New tiles start with `visConfig.visType: null` and `automaticVis: false`, which draws nothing. Give each tile an explicit `visConfig` when the user asked for a specific chart or formatting (e.g. the table recipe in [this reference](#table-of-contents)), otherwise `automaticVis: true`. A create places every tile in `order`, so the fix is always in the tile's `visConfig`.
- **A grouped dimension the chart does not encode is not re-aggregated.** With `status` in `query.fields` and only the month on the chart, same-colored bars stack the status rows into one bar (the sum of the rows, wrong for an average or a ratio) and a line zigzags through every row. Remove the dimension from the query, or pivot it, or encode it as the color; a `column_totals` subtotal does not help a classic tile (its line draws the subtotal rows as extra points). A layer-compiled chart can draw the subtotal: [layers.md](layers.md#a-layer-that-uses-fewer-dimensions-than-the-query-smart-aggregation).
- **"No chart available"** means the inner config, `visType`, or `prefersChart` is wrong. For a requested chart, send the complete config from [this reference](#table-of-contents) under `visConfig.visConfig.config`; use `chartType: "table"` only as a deliberate fallback.

## Common Mistakes

| Mistake | Symptom | Fix |
|---------|---------|-----|
| `chartType` / `config` / `fields` at the presentation top level (v1 shape) | **400** "Unrecognized key" | Move them into the `visConfig` envelope |
| `modelId` / `model_extension_id` (or v1 `visConfig` hint) in the tile query | Silently dropped | Remove — tile queries are server-anchored to the workbook model |
| Query missing required collection fields | **400** listing each missing field | Include `sorts`, `filters`, `calculations`, `column_totals`, `row_totals`, `fill_fields`, `pivots`, `userEditedSQL` (empty fine) plus `table`, `fields`, and always send `limit`, `join_paths_from_topic_name` |
| `barColor` / `areaColor` / `stackedBarColor` | Request rejected (invalid enum) | Use `column`/`bar`, `area`, `columnStacked`/`barStacked` |
| `configType: "pie"` / `"funnel"` / `"map"` | Wrong/missing config | Pie → `configType: "polar"`; funnel/sankey/map have **no** `configType` (use the right `visType`) |
| `prefersChart` is `false` or missing | Always shows table | Set `prefersChart: true` |
| `_dependentAxis` mismatched | Axes inverted / column vs bar wrong | `"y"` for vertical (column/line/area), `"x"` for horizontal bars |
| `series[].yAxis` vs `xAxis` wrong | Measures don't render | `yAxis: "y"` for vertical, `xAxis: "x"` for horizontal |
| `domain`/`title`/`scale` set directly on `x`/`y` (e.g. `y.domain`, `y.min`) | **Silently ignored** — axis won't zoom, title won't change | Nest under `axis`: `y.axis.domain.{min,max,zero}`, `y.axis.title.value`. `domain` is an **object** `{min,max,zero}`, not `[min,max]`; min/max are **raw** values (`0.6` = 60%) |
| `_stack: "normalize"` for 100% stacked | Invalid enum | Use `_stack: "stack_percentage"` (enum: `group`/`stack`/`stack_percentage`/`overlay`) |
| `series[].color: "#hex"` for a solid series color | No effect (ignored per-layer slot) | Use `series[].mark._mark_color` + `manual: true`; for color-by-value use `config.color.values` |
| `series[].color: "#hex"` on a layer-compiled chart (`behaviors.useLayerCompiler: true`) | The tile silently falls back to the classic editor and compiler | Remove it; a solid layer color is `series[].mark._mark_color` + `manual: true`, per-value colors go in root `colorFields` |
| Two measures of the same mark on one axis of a layer-compiled chart | They overlay instead of stacking; root or per-layer `_stack` does not help | Fold them into one Measure values layer (`foldedFields` + an `omni__field_value` series colored by `omni__field_name` with `_stack`) |
| Reading a layer chart's kind from `chartType` | Stale — the Layers editor does not update it | Read `series[].mark.type`; set `chartType` yourself when authoring |
| Expecting an API-created cartesian tile to open in the Layers editor | It opens in the classic editor | Add `behaviors.useLayerCompiler: true` (and fold same-axis same-mark measures) |
| `series[].label` to rename a legend entry | No effect — legend keeps the field label | Set `series[].title.value` (the legend reads `title.value`, falling back to the field label) |
| Stack dimension not pivoted | Single un-split series | Add the `color.field` dimension to `query.pivots` |
| Missing measure in query | Empty tile, no error | Every query must include at least one measure |
| `regionMap` not shading | "No chart available" / blank map | Use `visType: "map"`, `regionType: "us-states"`/`"countries"`, a `sourceProperty` matching your field's values (`"NAME"`/`"CODE"`/iso codes), and `center`/`zoom` |
| `chartType: "auto"` with empty config | "No chart available" | `auto` can't persist a render; populate a concrete spec from the recipes in this file. When no recipe covers the chart, copy the config from an existing dashboard that uses it (`v2-get`) |
| `aiContext`/`markdown` on AI-summary tile | Renders blank/wrong | Use `ai_context` + `showWarning` (snake_case) |

## Safe Defaults

**Table fallback (always works):**
```json
{
  "prefersChart": false,
  "automaticVis": false,
  "visConfig": { "chartType": "table", "fields": ["..."], "version": 0, "visConfig": { "visType": "omni-table", "config": {} } },
  "query": { "...": "full required-field set" }
}
```

An empty inner `config: {}` is fine for tables.

> **`chartType: "auto"` is not a persistable render** — a tile saved with `auto` + an empty `config` shows "No chart available", because `auto` only resolves to a concrete chart at render time from live results. To create an auto-styled tile, populate a concrete `chartType` + inner `config` (build it in the UI and read it back if unsure).

> **Recommendation**: For an unfamiliar chart type, find an existing dashboard that uses it, read it back with `omni documents v2-get`, and reuse the inner vis config as your template.

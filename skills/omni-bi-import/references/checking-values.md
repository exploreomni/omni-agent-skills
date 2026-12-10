# Checking an import's numbers

A tile that runs and returns rows can still show the wrong number. A dashboard is verified only when its values match the source tool's values. This reference is the review step's value check.

## Account for every source tile

List the source dashboard's tiles by title, from the export file. Give each one an outcome: built, built by AI (`ai` or `approximated` in `fidelity.rows`), not built (`NOT_BUILT`), or left out on purpose with the user's reason. A matching tile count is not enough: a tile can be replaced by a different one. Do the same for the dashboard's filters (`UNSUPPORTED_FILTER` names one that was not built).

## Get the source values

Ask the user for the source tool's values: a screenshot, a data export of the tile, or the numbers. Ask for one value per KPI tile and, for a chart or table, its total and one named row. Never fill in a source value yourself, and never take one from data rows inside the export file, which are as old as the export.

Read both sides at the same moment. Run every Omni query for the comparison with `"cache": "SkipCache"`, and take the source values within minutes of it: a cached result or a warehouse that loaded rows in between gives a difference that is not an import fault. When a value differs, read both sides again before reporting it.

SQL the user supplies in place of the source tool's numbers counts as source values for the tiles it covers. Say in the report that the comparison was against that SQL.

Compare as the same kind of user. The source values and the Omni values must come from users who see the same rows; a row-level rule on either side makes a right tile look wrong. In Omni the values are those of the API key's user. Ask which user took the source values when a total is lower on one side.

## The filter states to compare

A number that matches with no filter can still be wrong under one. For each dashboard filter, compare three states:

1. The dashboard as it opens, with its default filter values.
2. That filter changed to one value the user names, every other filter at its default.
3. The filter reset.

In state 2, also record the tiles the source shows unchanged, because they do not listen to that filter. A tile that moves in Omni and holds still in the source is a finding, and so is the reverse. When the user can supply only state 1, compare it and report states 2 and 3 as not verified.

## Report an outcome per dashboard

- `verified`: every compared value matches, in every state above. Say which tiles and states were compared.
- `not verified`: no source values, or only some. Name what was not compared. A dashboard built from an upload with no access to the source tool is always this.
- `differs`: list each disagreeing tile with both values and the filter state.

Report `verified` only from values you compared. Values match when they are equal after rounding to the precision the source shows.

## Where a number goes wrong

When a value differs, check these in order before reporting an import fault. Each has produced a wrong number with no error.

| Symptom | Check |
|---|---|
| Weekly totals differ, monthly totals match | The model's `week_start_day` against the source's week start |
| Fiscal quarter or year totals differ | The model's `fiscal_month_offset` against the source's fiscal year start |
| Daily or monthly totals shift at the period edges | Time zone: the source's query time zone against Omni's, and `convert_tz` on the field |
| A sum or count is too high on a tile that joins views | A joined view with no `primary_key` (`omni-model-builder`) |
| A top-N or row-limited tile shows different rows | The tile's sort: a limit keeps different rows under a different sort |
| A filtered tile returns nothing | The filter's values against the column's values (review step 4) |
| A Tableau `FIXED` calculation differs under a filter | A context filter in the workbook applies before `FIXED`; an ordinary Omni filter applies after |
| A Tableau table calculation, or any tile marked `ai` | The tile was rebuilt by AI: read its query against the source definition |
| Every tile is lower or higher by the same share | The two users see different rows (above) |

Fix a model cause on the branch with `omni-model-builder` and a tile cause with `omni-content-builder`, then compare again.

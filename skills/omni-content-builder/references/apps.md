# Building and Editing Omni Apps

An Omni app is HTML and JavaScript backed by live workbook queries (`queryPresentations`) instead of a dashboard. Command reference, PUT vs PATCH rules, host-policy warnings, and the 2 MiB cap live in [documents-v2.md](documents-v2.md#apps-alpha-cli--140). For the `window.omni` API types and org app policy, read the live instance directly — do not rely on memorized SDK shapes.

## Flow

1. Fetch the runtime reference and org policy before writing HTML (CLI ≥ 1.8.0):

```bash
omni apps runtime --sections "" -o json           # organizationPolicy + enabled section ids
omni apps runtime --sections core -o json         # add only needed sections: core,drill,controls,summary,csv,input-columns,custom-vis,api,connectors
```

2. Discover fields (`omni-model-explorer`), validate the model (`omni models validate <modelId>`), and test every query with `omni query run -o json` (`cache_metadata.num_rows > 0`, no `error`, built on a topic).
3. Put each query in `queryPresentations` with a distinct `name` — the app HTML addresses queries by that exact `name` via `omni.query(name)`. Because the HTML renders the UI, each entry only needs a table placeholder (`prefersChart: false`, `automaticVis: false`, `visConfig: { chartType: "table", fields: [...], version: 0, visConfig: { visType: "omni-table", config: {} } }`).
4. Write the HTML to a file and create or update the app:
   - Single-call create and publish (CLI ≥ 1.8.0): put `modelId`, `name`, and `queryPresentations` in `body.json` (omit `containers`, `controls`, and dashboard `settings` — mutually exclusive with `app`) and pass `--app-html @app.html` with no positional args (`v2-create` rejects positional args alongside `--body`):

```bash
omni documents v2-create --body @body.json --app-html @app.html
# add --app-settings @settings.json only when enabling non-default capabilities
```

   - Draft-first (when iterating before first publish or adding workbook-model fields, CSV tables, or input columns): create a workbook-only document (`"containers": null` in `body.json`), write the app with `omni documents put-app-auto-draft <id> --html @app.html`, iterate with `omni documents patch-app <id> <draftId> --html-edits @edits.json` (not `patch-app-auto-draft` before first publish), verify, then `omni documents v2-publish-draft <id>`.
   - Edit an existing app: check `list-drafts`, read `get-app` (or `get-main-draft-app`), apply `patch-app-auto-draft <id> --html-edits @edits.json` or `put-app-auto-draft <id> --html @app.html`, verify, then `v2-publish-draft <id>`.
5. Verify before sharing:
   - Check `warnings` on every write response (org host/capability policy blocks silently at render time, not on write).
   - Read back the document (`v2-get` / `v2-get-draft`) and app (`get-app` / `get-main-draft-app`), confirm every `omni.query(name)` call matches an exact `queryPresentations.data.<key>.name`, and run the queries (`omni documents get-queries` + `omni query run`, or draft `workbookModelId`).
   - Optionally render a screenshot of a published app via `omni apps download <id> --body '{"format":"png"}'` → poll `apps download-status` (`job_id`) → `apps download-file` (see `omni apps download --schema` for `pdf`/`html`/data options).
   - Share `{OMNI_BASE_URL}/apps/{identifier}`.

## Wiring queries in HTML

Minimal pattern matching the `window.omni` contract (details and edge cases live in `omni apps runtime --sections core`):

```html
<!doctype html>
<html lang="en">
<head>
<meta charset="utf-8" />
<meta name="viewport" content="width=device-width, initial-scale=1" />
<style>
  body { margin: 0; padding: var(--size4, 16px); background: var(--color-background, #fff); color: var(--color-text3, #333); font-family: var(--font-body, system-ui, sans-serif); }
  .card { background: var(--color-surface, #f8f8f8); border: 1px solid var(--color-border1, #ddd); border-radius: var(--radius-md, 8px); padding: 12px 16px; }
</style>
</head>
<body>
  <div id="kpi" class="card">Loading…</div>
<script>
omni.ready.then(() => {
  omni.runQueries(omni.queries);
  omni.query('Summary KPIs').onData((res) => {
    const el = document.getElementById('kpi');
    if (res.status === 'error') { el.textContent = res.error || 'Query error'; return; }
    if (res.status !== 'complete') return;
    el.textContent = res.formattedRows[0]?.['order_items.total_revenue'] || 'No data';
  });
});
</script>
</body>
</html>
```

Key wiring checks:
- Match `omni.query('<name>')` verbatim to `queryPresentations.data.<key>.name` (`onData` never fires for a misspelled name).
- Read display strings from `res.formattedRows` and numeric values for math/charts from `res.rows`, keyed by fully qualified `view.field` names.
- Never trigger `run`, `runQueries`, `setFilter`, or control setters inside `onData` (re-entry loop; `await omni.query(name).run()` once inside `omni.ready` instead).

## Styling and layout defaults

User direction or an existing app's style always wins; otherwise:

- Apply [design-defaults.md](design-defaults.md): headline KPI or answering chart top-left, 3–5 views per screen (tabs for more), neutral surfaces with one functional accent, controls next to what they drive, charts readable without hovering.
- Use Omni's injected CSS variables with `var()` so the app picks up the org's custom theme and switches light/dark mode automatically:
  - Surfaces: `--color-background`, `--color-background-alt`, `--color-surface`, `--color-elevated-surface`
  - Text (low to high contrast): `--color-text1`–`--color-text4`, `--color-text`, `--color-text-on-primary`
  - Borders: `--color-border1`–`--color-border4`
  - Primary button: `--color-primary` with `--color-text-on-primary` (primary actions only)
  - Charts: `--color-chart-1`…`--color-chart-30` (discrete), `--color-chart-continuous-1`…`--color-chart-continuous-30` (continuous); from JS, `omni.theme.chartPalettes`
  - Fonts and scale: `--font-body`, `--font-heading`, `--font-code`, `--size0`–`--size24`, `--radius-xs`–`--radius-round`, `--elevation0`–`--elevation4`, intent tones `--color-info`/`--color-success`/`--color-warn`/`--color-critical` (`1`–`4`)
- Render loading, empty, and error states explicitly, and use `textContent` instead of interpolating query values into `innerHTML`.
- Check `organizationPolicy.externalHosts` before adding `<script src>` or `<link>` tags; prefer inline SVG/CSS when an external library isn't needed or is blocked.

## App settings

Run `omni documents put-app-auto-draft --schema --field settings` (or `v2-create --schema --field app`) for all keys and defaults.

- Enable only the capabilities the app actually calls; leave unused ones at their locked-down defaults.
- Omitting `--settings` on `put-app*` / `patch-app*` keeps current settings; passing `--settings` replaces the entire object (omitted keys reset to defaults), so read `get-app` or `get-draft-app` first when changing a single setting.
- Always check response `warnings`: settings outside `organizationPolicy` still save with 200 and are blocked by the render-time CSP.

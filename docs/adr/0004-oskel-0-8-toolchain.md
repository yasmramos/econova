# 0004 — Oskel 0.8.0 toolchain

- Status: Accepted
- Date: 2027-01-01
- Deciders: Econova maintainers
- Amends: [0003](0003-ui-only-product.md)

## Context

Econova was pinned to Oskel v0.7.0. Oskel 0.8.0 is the first release whose
binaries are built by the AOT IR emitter, it makes the typed-signature rule
unconditional and it changes three tool behaviors Econova depended on:

- `oskel-fmt` now writes the formatted source to standard output unless `-w`
  is given, so the old `oskel-fmt <files>` invocation no longer rewrites files;
- `oskelp` gained `oskelp fmt` and resolves the whole package instead of a
  shell glob;
- the hosted native binary links `liboskel_webview.so` in addition to
  `libSDL3.so.0` and `libskia_shim.so`, and the Linux toolchain itself links
  `libpq` for `std.database`.

The project source needed no language port: it already spells out every
function signature, uses no `trait`, no `extern "C"` and none of the renamed
byte/float/parse builtins, and has no `;` after a `}` block. `oskelp check`,
`oskelp fmt --check`, `oskelint` and `oskelp test` are clean on 0.8.0.

One standard-library change did break the dashboard silently. A `Table` paints
the rows held in `items`, the array it receives in its constructor, while the
dashboard repainted its detail tables by assigning `table.rows = rows`. On
0.8.0 that assignment left the visible table untouched, so the journal,
history and asset detail panels showed only a header and the invoice filters
appeared to do nothing. `dashboard_view.setRows` now moves both fields
together, and `dashboard_actions_test` asserts that selecting an entry paints
its lines.

## Decision

Target Oskel 0.8.0 for the toolchain and for the published UI binaries:

- pin `OSKEL_VERSION` to `v0.8.0` in both workflows and download from the
  canonical `oskel-lang/Oskel` release URL;
- install `libpq5` on the Linux runners before the first `oskel` call;
- format through `oskelp fmt` / `oskelp fmt --check` in the Makefile and CI,
  which covers the package from `oskel.toml`;
- bundle `liboskel_webview.so` in the Linux package and `oskel_webview.dll` in
  the Windows package;
- show the toolchain version in the dashboard footer as 0.8.0;
- derive the dashboard history-label assertion from the current year instead
  of a hardcoded window, so the suite does not depend on the wall clock.

The accounting core, the widget tree, the `--dump` contract and the VM/native
parity check are unchanged.

## Consequences

Positive:

- The build and the releases run on the current Oskel toolchain, which is
  faster (AOT IR emitter) and is the one that receives fixes.
- Formatting, compilation, lint and tests are green on 0.8.0 with no source
  changes to the accounting modules.
- The packages keep working after the new WebView runtime dependency.

Negative:

- The Linux build environment needs `libpq5` even though Econova does not use
  `std.database`; the dependency comes from the toolchain binary.
- The UI runtime now has three shared objects instead of two, so the packaging
  list and the `$ORIGIN/lib` rpath have one more file to keep in sync.
- Contributors with a v0.7.0 install have to upgrade; `oskel-fmt` without `-w`
  silently becomes a no-op write.
- A widget that keeps its rows in a second field needs that field updated too;
  the 0.8.0 table does not observe `rows` after construction.

## Alternatives considered

1. **Stay on v0.7.0.** Rejected: it accumulates drift against the current
   standard library and tooling, and the release binaries would keep an older
   AOT backend.
2. **Keep `oskel-fmt` invocations with `-w`.** Works, but `oskelp fmt` is the
   package-aware entry point and removes the glob that has to match
   `oskel.toml`.
3. **Vendor the stdlib into the repository.** Rejected: it duplicates the
   toolchain release and breaks the `--dump` parity contract.

## Follow-up

- Refresh the committed screenshots in `docs/screenshots/` whenever the widget
  tree changes; they are rendered from the display list of the current tree.
- Bump `OSKEL_VERSION`, the README/AGENTS version notes and this ADR together
  when a new Oskel release is adopted.
- Keep the packaging lists in `ci.yml` and `release.yml` in step with the
  libraries Oskel links into the hosted binary.

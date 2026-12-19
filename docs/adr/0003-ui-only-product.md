# 0003 — UI-only product

- Status: Accepted
- Date: 2026-12-19
- Deciders: Econova maintainers
- Amends: [0001](0001-english-code-spanish-ui.md), [0002](0002-english-documentation-and-prs.md)

## Context

Econova shipped two entry points: a Spanish command-line interface
(`src/main.oskl` plus `src/econova/cli.oskl`) and a native SDL3/Skia dashboard
(`src/econova/ui_main.oskl` plus `src/econova/dashboard_view.oskl`). The two
interfaces shared the accounting core but duplicated the presentation layer:
the CLI rendered text reports and handled JSON/CSV files, while the dashboard
built a widget tree and saved JSON books through `persistence`.

The product direction is a desktop accounting dashboard. Maintaining the CLI
keeps a second public contract, a second test suite and a second set of
documentation examples that the product no longer needs. The release workflow
also has to choose which binary to publish, and publishing both would double
the packaging and parity matrix.

## Decision

Make the native dashboard the only entry point:

- remove `src/main.oskl`, `src/econova/cli.oskl` and `tests/cli_test.oskl`;
- point `oskel.toml` at `src/econova/ui_main.oskl`;
- keep the accounting core, `demo.oskl`, `history.oskl`, `reports.oskl` and
  `persistence.oskl` unchanged;
- load a saved book with `--datos <path>` and save form changes back to that
  JSON file;
- keep the `--dump` display list as the headless contract for tests, rendering
  and VM/native parity;
- build and publish the UI binary on Linux and Windows, bundling the SDL3/Skia
  runtime.

The `persistence` module keeps its CSV helpers (`exportCsv`, `saveCsv`,
`importCsv`, `loadCsv`) for tools and tests, but they are not exposed as a
product command.

## Consequences

Positive:

- One public interface, one entry point and one set of documentation examples.
- The release publishes the product users actually run.
- The dashboard's `--dump` gives automation a deterministic, headless output.

Negative:

- There is no terminal workflow for scripting or remote/headless data entry.
  Automation must use the core modules or the dashboard's `--datos`/`--dump`.
- The native UI needs the host C linker and the SDL3/Skia runtime; the release
  packages must bundle `SDL3.dll`/`skia_shim.dll` on Windows and
  `libSDL3.so.0`/`libskia_shim.so` plus an `$ORIGIN/lib` rpath on Linux.
- The test suites still use POSIX `/tmp` paths, so the CI test gate stays on
  Linux; the Windows job verifies the built UI against the VM with `--dump`.

## Alternatives considered

1. **Keep the CLI as a headless mode.** Rejected: it preserves the second
   public contract and documentation surface the product is dropping.
2. **Publish both the CLI and the UI.** Rejected: it doubles the release
   matrix and keeps two interfaces to test and document.
3. **Replace the desktop UI with a web UI.** Out of scope: the widget tree,
   screenshots and SDL3/Skia renderer already exist and are the product.

## Follow-up

- Keep `README.md`, `AGENTS.md` and this ADR in sync with the UI-only scope.
- If a scripting interface is needed later, add it as an explicit module or a
  separate tool instead of restoring the old CLI.

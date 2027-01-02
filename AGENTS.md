# AGENTS.md — Econova

Econova is a double-entry accounting system written in Oskel. It keeps an
exact-decimal ledger, chart of accounts, third parties, VAT invoices and
payments, fixed assets and depreciation, period closing, reports and JSON/CSV
persistence, exposed through a native SDL3/Skia dashboard.

## Language policy

The project separates the implementation and collaboration language from the
user interface language:

- Source code, module names, file names, identifiers, comments and tests are
  written in **English**.
- Repository documentation is in **English**: `README.md`, `AGENTS.md` and
  ADRs.
- Commit messages, pull request titles, pull request descriptions and review
  comments are in **English**.
- The user-facing interface stays in **Spanish**: dashboard labels and option
  names, report titles, status labels, error messages and the money format
  `1.234,56`.
- Do not translate Spanish UI strings unless the product language changes.
- README code blocks may quote Spanish dashboard output because they show the
  actual interface.
- Internal values are English (`asset`, `debit`, `sale`, `paid`, `opening`).
  Render them in Spanish through the existing mapping functions:
  `accounts.typeName`, `accounts.sideName`, `invoices.typeName`,
  `invoices.statusName` and `journal.typeName`.
- Spanish input aliases (`activo`, `deudora`, `venta`, `pendiente`, `apertura`,
  etc.) are accepted for compatibility and convenience; keep them working.
- Demo data, test fixtures and accounting descriptions may stay in Spanish
  because they are domain content, not code.

The rationale and consequences are recorded in
`docs/adr/0001-english-code-spanish-ui.md`,
`docs/adr/0002-english-documentation-and-prs.md` and
`docs/adr/0003-ui-only-product.md`.

## Layout

```text
src/econova/money.oskl        exact BigDecimal money and Spanish formatting
src/econova/accounts.oskl     account types, sides, chart of accounts
src/econova/parties.oskl      customers, suppliers and control accounts
src/econova/journal.oskl      journal entry construction, validation and IDs
src/econova/ledger.oskl       balances, reports data, closing, book container
src/econova/invoices.oskl     sales/purchase invoices, VAT, payments, reversals
src/econova/assets.oskl       fixed assets, straight-line depreciation and schedules
src/econova/reports.oskl      Spanish text reports
src/econova/history.oskl      three-year historical file
src/econova/persistence.oskl  JSON document and CSV interchange
src/econova/store.oskl        SQLite schema, load/save and the JSON bridge
src/econova/demo.oskl         reproducible demo ledger
src/econova/dashboard_view.oskl  native dashboard widget tree and actions
src/econova/ui_main.oskl      native SDL3/Skia dashboard entry point
tests/*_test.oskl             standalone test suites
docs/adr/                     architecture decision records
```

## Build and test

The canonical test command is `oskelp test`:

```sh
export OSKEL_MODULE_ROOT="$PWD/src"
oskelp test
```

`oskelp` and `oskelc` must be on `PATH`. If you use an unpacked Oskel release,
add its `bin` directory to `PATH`; if you use a local build, also set
`OSKEL_STDLIB` or point `PATH` at the build directory, and set
`OSKEL_UI_LIBDIR` to the directory that contains the SDL3/Skia/WebView runtime.
CI uses Oskel v0.8.0 from the official release. The 0.8.0 Linux toolchain links
`libpq`, so `libpq5` must be installed before running `oskel`.

Other useful commands:

```sh
export OSKEL=/path/to/Oskel/build/oskel
export OSKEL_STDLIB=/path/to/Oskel/std
"$OSKEL" -c src/econova/ui_main.oskl
"$OSKEL" src/econova/ui_main.oskl          # native dashboard window
"$OSKEL" src/econova/ui_main.oskl --dump   # headless display list
"$OSKEL" build src/econova/ui_main.oskl --mode hosted -o econova
./econova
SDL_VIDEODRIVER=dummy "$OSKEL" src/econova/ui_main.oskl --frames 1
```

Formatting and linting use the Oskel tools when available:

```sh
oskelp fmt             # rewrite every package file in place
oskelp fmt --check     # report the files that would change
oskelint --enable truthy-condition src/econova/*.oskl tests/*.oskl
```

`oskel-fmt` needs `-w` to rewrite a file: without it, it prints the formatted
source to standard output.

The VM and the hosted native binary must produce byte-identical `--dump`
display lists.

## CI/CD

- `.github/workflows/ci.yml` runs on pushes to `main` and pull requests:
  format check, compile, lint, `oskelp test`, Linux native UI build and
  VM/native `--dump` parity, plus a Windows native UI build with the same
  parity check.
- `.github/workflows/release.yml` runs on tags matching `v*`: it repeats the
  Linux tests, builds the Linux x86-64 and Windows x86-64 UI binaries, bundles
  the SDL3/Skia runtime, packages each with a checksum and publishes a GitHub
  release.

Do not add a separate test runner script; `oskelp test` is the supported entry
point.

## Engineering conventions

- Money is `BigDecimal` with two decimals and `HALF_UP` rounding. Never use a
  `double` for monetary amounts. Invoice quantities use three decimals.
- Every journal entry must balance, use postable accounts and respect closed
  periods. Do not bypass `journal.validate` or `ledger.register`.
- The book lives in SQLite (`store.oskl`); the JSON document from
  `persistence.toJson` is canonical and `store` is its relational encoding, so
  entity parsing stays in one place. Persisted keys and enum-like values are
  English and amounts are decimal text in both formats. The schema is
  documented in `README.md` and ADR 0005.
- New internal status or type values need a Spanish mapping function and tests.
- Add comments only for non-obvious invariants, workarounds or accounting
  rules. Do not narrate the code or the change history.
- Avoid parameter names that shadow Oskel builtins (`type`, `round`, `args`);
  use names such as `accountType`, `invoiceType` or `roundTo`.
- Keep module boundaries: `money` and `journal` know nothing about invoices,
  assets or the dashboard; `ledger` only knows accounts, parties and entries;
  `invoices` and `assets` compose entries; `reports` only reads the book;
  `dashboard_view` builds the widget tree; `store` only encodes the document
  `persistence` produces; `ui_main` is the only entry point and the only layer
  that opens a window.

## Change workflow

1. Read the relevant module and its test suite before editing.
2. Preserve the Spanish UI contract; update tests for internal changes.
3. Run `oskelp test`, lint and the native `--dump` parity check.
4. Update `README.md` and the relevant ADR when behavior or architecture
   changes.
5. Commit with a conventional message in English and update the open pull
   request. PR titles and descriptions are also in English. Do not push
   directly to `main`.

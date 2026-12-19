# AGENTS.md — Econova

Econova is a double-entry accounting system written in Oskel. It keeps an
exact-decimal ledger, chart of accounts, third parties, VAT invoices and
payments, fixed assets and depreciation, period closing, text reports and
JSON/CSV persistence.

## Language policy

The project separates the implementation and collaboration language from the
user interface language:

- Source code, module names, file names, identifiers, comments and tests are
  written in **English**.
- Repository documentation is in **English**: `README.md`, `AGENTS.md` and
  ADRs.
- Commit messages, pull request titles, pull request descriptions and review
  comments are in **English**.
- The user-facing interface stays in **Spanish**: CLI command and option names,
  help text, report titles, status labels, error messages and the money format
  `1.234,56`.
- Do not translate Spanish UI strings unless the product language changes.
- README code blocks may quote Spanish CLI commands and Spanish output because
  they show the actual interface.
- Internal values are English (`asset`, `debit`, `sale`, `paid`, `opening`).
  Render them in Spanish through the existing mapping functions:
  `accounts.typeName`, `accounts.sideName`, `invoices.typeName`,
  `invoices.statusName` and `journal.typeName`.
- Spanish input aliases (`activo`, `deudora`, `venta`, `pendiente`, `apertura`,
  etc.) are accepted for compatibility and convenience; keep them working.
- Demo data, test fixtures and accounting descriptions may stay in Spanish
  because they are domain content, not code.

The rationale and consequences are recorded in
`docs/adr/0001-english-code-spanish-ui.md` and
`docs/adr/0002-english-documentation-and-prs.md`.

## Layout

```text
src/main.oskl                 entry point
src/econova/money.oskl        exact BigDecimal money and Spanish formatting
src/econova/accounts.oskl     account types, sides, chart of accounts
src/econova/parties.oskl      customers, suppliers and control accounts
src/econova/journal.oskl      journal entry construction, validation and IDs
src/econova/ledger.oskl       balances, reports data, closing, book container
src/econova/invoices.oskl     sales/purchase invoices, VAT, payments, reversals
src/econova/assets.oskl       fixed assets, straight-line depreciation and schedules
src/econova/reports.oskl      Spanish text reports
src/econova/persistence.oskl  JSON and CSV persistence
src/econova/demo.oskl         reproducible demo ledger
src/econova/cli.oskl          Spanish command-line interface
src/econova/dashboard_view.oskl  native dashboard widget tree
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
`OSKEL_STDLIB` or point `PATH` at the build directory. CI uses Oskel v0.7.0
from the official release.

Other useful commands:

```sh
export OSKEL=/path/to/Oskel/build/oskel
export OSKEL_STDLIB=/path/to/Oskel/std
"$OSKEL" -c src/main.oskl
"$OSKEL" src/main.oskl demo
"$OSKEL" build src/main.oskl --mode hosted -o econova
./econova demo
"$OSKEL" src/econova/ui_main.oskl          # native dashboard window
SDL_VIDEODRIVER=dummy "$OSKEL" src/econova/ui_main.oskl --frames 1
```

Formatting and linting use the Oskel tools when available:

```sh
oskel-fmt src/main.oskl src/econova/*.oskl tests/*.oskl
oskelint --enable truthy-condition src/main.oskl src/econova/*.oskl tests/*.oskl
```

The VM and the hosted native binary must produce byte-identical `demo` output.

## CI/CD

- `.github/workflows/ci.yml` runs on pushes to `main` and pull requests:
  format check, compile, lint, `oskelp test`, Linux native build and VM/native
  demo parity, plus a Windows native build with the same parity check.
- `.github/workflows/release.yml` runs on tags matching `v*`: it repeats the
  Linux tests, builds the Linux x86-64 and Windows x86-64 binaries, packages
  each with a checksum and publishes a GitHub release.

Do not add a separate test runner script; `oskelp test` is the supported entry
point.

## Engineering conventions

- Money is `BigDecimal` with two decimals and `HALF_UP` rounding. Never use a
  `double` for monetary amounts. Invoice quantities use three decimals.
- Every journal entry must balance, use postable accounts and respect closed
  periods. Do not bypass `journal.validate` or `ledger.register`.
- Persisted JSON keys and enum-like values are English. Amounts are stored as
  decimal text. The schema is documented in `README.md`.
- New internal status or type values need a Spanish mapping function and tests.
- Add comments only for non-obvious invariants, workarounds or accounting
  rules. Do not narrate the code or the change history.
- Avoid parameter names that shadow Oskel builtins (`type`, `round`, `args`);
  use names such as `accountType`, `invoiceType` or `roundTo`.
- Keep module boundaries: `money` and `journal` know nothing about invoices,
  assets or the CLI; `ledger` only knows accounts, parties and entries;
  `invoices` and `assets` compose entries; `reports` only reads the book; `cli`
  is the only layer that touches files and standard output.

## Change workflow

1. Read the relevant module and its test suite before editing.
2. Preserve the Spanish UI and CLI contract; update tests for internal changes.
3. Run `oskelp test`, lint and the native demo parity check.
4. Update `README.md` and the relevant ADR when behavior or architecture
   changes.
5. Commit with a conventional message in English and update the open pull
   request. PR titles and descriptions are also in English. Do not push
   directly to `main`.

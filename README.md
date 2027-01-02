# Econova

[![CI](https://github.com/yasmramos/econova/actions/workflows/ci.yml/badge.svg)](https://github.com/yasmramos/econova/actions/workflows/ci.yml)
[![Release](https://github.com/yasmramos/econova/actions/workflows/release.yml/badge.svg)](https://github.com/yasmramos/econova/actions/workflows/release.yml)

**Double-entry accounting system written in
[Oskel](https://github.com/oskel-lang/Oskel), targeting Oskel 0.8.0.**

Econova keeps the chart of accounts, journal, general ledger, third parties,
sales and purchase invoices with VAT, receipts and payments, year-end closing
and the classic reports. Amounts are exact decimals with two places: a `double`
is never used for money.

The built-in demo book contains:

```text
ECONOVA · SISTEMA CONTABLE

Estudio Nova S.A.  ·  30-71234567-8
Resumen ejecutivo
Período: completo

Cuentas: 29    Terceros: 3    Asientos: 13    Facturas: 4

Tesorería y capital de trabajo
Caja: 56.050,00    Banco: 122.648,00    Disponible: 178.698,00
Cuentas por cobrar: 12.100,00    Cuentas por pagar: 0,00
IVA crédito fiscal: 3.402,00    IVA débito fiscal: 8.400,00    IVA a pagar: 4.998,00

Resultado
Ingresos: 40.000,00    Gastos: 12.700,00    Resultado: 27.300,00

Posición patrimonial
Activo: 235.700,00    Pasivo: 8.400,00    Cuadra: sí
```

## Features

- **Real double entry**: every entry is validated against the chart of
  accounts, must balance, uses postable accounts and cannot fall in a closed
  fiscal year.
- **Hierarchical chart of accounts by code**, with grouping (non-postable)
  accounts, movement accounts and contra-nature accounts (for example,
  accumulated depreciation, an asset with a credit nature).
- **Third parties**: customers and suppliers with a control account and
  subsidiary ledger. Each journal line can carry `tercero` and `documento`.
- **VAT invoicing**: sales and purchase invoices with multiple lines, decimal
  quantity, price, per-line rate, subtotal, VAT and total. The invoice
  generates its journal entry automatically.
- **Receipts and payments**: full or partial, with `pendiente`/`pagada` status,
  a treasury entry and a recalculated outstanding balance.
- **Draft and posting workflow**: new manual entries start as `Borrador` and
  do not affect balances or reports. `Postear` validates the entry, assigns a
  consecutive number and moves it to the ledger. Drafts can be edited or
  deleted; posted entries can only be voided with a reversing entry.
- **Voiding with a reversing entry**: nothing is deleted; the reversal is
  recorded and the original stays marked as voided.
- **Monthly and year-end closing**: months close in order and then reject new
  entries; annual closing zeroes income and expenses and transfers the result
  to retained earnings (`3100`). After closing, the fiscal year accepts no more
  entries.
- **Fixed assets and straight-line depreciation**: asset register with cost,
  residual value, useful life and the asset, accumulated-depreciation and
  expense accounts. The monthly quota, accumulated depreciation, net book
  value and full schedule are calculated exactly; each depreciation posts a
  balanced entry and respects closed periods.
- **Reports**: trial balance (totals and balances), income statement, statement
  of financial position, journal, general ledger, VAT summary with invoice
  detail, third-party subsidiary ledger, account current, entry voucher,
  invoice list/detail, fixed-asset register and depreciation schedule. Every
  page carries the entity, report title, period, print date and page number.
- **Three-year historical file**: lists posted vouchers from the current and
  the two previous fiscal years, with their lines, status and totals.
- **SQLite persistence** through `std.database.sqlite`, with amounts stored as
  decimal text and JSON/CSV kept as import, export and test formats.
- **Spanish dashboard** with the money format `1.234,56`, a collapsible sidebar
  and forms for accounts, vouchers and parties.
- **Tests** for money, accounts, journal, ledger, periods, invoices, reports,
  history, fixed assets, persistence, demo and the dashboard data/UI tree.

## Requirements

Econova runs on the Oskel interpreter, version 0.8.0. The easiest install is
the official release, which ships `oskel`, `oskelc`, `oskelp`, `oskelint` and
`oskel-fmt` with the standard library and the native UI runtime:

```sh
curl -fsSLO https://github.com/oskel-lang/Oskel/releases/download/v0.8.0/oskel-linux-x64.tar.gz
mkdir -p "$HOME/.oskel" && tar -xzf oskel-linux-x64.tar.gz -C "$HOME/.oskel"
export PATH="$HOME/.oskel/bin:$PATH"
```

On Linux the toolchain links `libpq` (used by `std.database`), so `libpq5` has
to be installed (`sudo apt-get install libpq5`). To build Oskel from source
instead:

```sh
git clone https://github.com/oskel-lang/Oskel.git
cd Oskel
./build.sh
```

That leaves the executable at `Oskel/build/oskel`. You can also use an Oskel
installation that already has `oskel` on `PATH`. The desktop dashboard needs
the SDL3, Skia and WebView runtime that ships with Oskel under `lib/oskel/ui`.

## Quick start

Econova is a **native desktop dashboard**. The widget tree is pure `std.ui`;
`std.ui.window` owns the SDL3 window, the Skia renderer and the event loop.
There is no browser or WebAssembly step.

From this repository:

```sh
export OSKEL=/path/to/Oskel/build/oskel
export OSKEL_STDLIB=/path/to/Oskel/std
export OSKEL_MODULE_ROOT="$PWD/src"

# Opens the window with the complete demo book.
"$OSKEL" src/econova/ui_main.oskl
```

If `oskel` is installed with its standard library and the SDL3/Skia runtime:

```sh
OSKEL_MODULE_ROOT=src oskel src/econova/ui_main.oskl
```

With `oskelp` (the Oskel project manager):

```sh
oskelp run
oskelp test
```

The `oskel.toml` file declares the package and the entry point
`src/econova/ui_main.oskl`.

### Native build

Econova can be compiled to a native binary in *hosted* mode. The UI needs the
host C linker and the SDL3/Skia runtime:

```sh
make ui-native OSKEL=/path/to/Oskel/build/oskel
./econova
```

On Windows the build writes `econova.exe` and copies `SDL3.dll`,
`skia_shim.dll` and `oskel_webview.dll` beside it. On Linux the binary records
the Oskel UI library directory; the release tarball bundles those libraries and
sets an `$ORIGIN/lib` rpath.

The VM and the native binary must print the same display list for `--dump`;
CI checks that parity.

### Desktop dashboard

Econova includes a **native** desktop dashboard. The widget tree is pure
`std.ui`; `std.ui.window` owns the SDL3 window, the Skia renderer and the
event loop. There is no browser or WebAssembly step.

```sh
make ui               # opens the window with the demo book
make dashboard-check  # headless widget-tree check
make dashboard-smoke  # native window, one frame, SDL dummy driver
make ui-native        # builds the econova binary
```

The window has a collapsible sidebar with this navigation:

- **Dashboard**: treasury, receivables, payables, VAT, result and balance-sheet
  position, plus a treasury trend chart and the last five journal entries.
  Each KPI card pairs the amount with its source (`Caja + banco`, `Clientes`,
  `Proveedores`, `Débito - crédito`) and the VAT card splits the period's debit
  and credit into a share bar that ends in **Saldo a pagar**. Its KPI cards and
  the **Resultado del ejercicio** strip belong only to this view and are not
  repeated in the other sections.
- **Contabilidad** with two submenus:
  - **Comprobantes de Operaciones**: every journal entry with date,
    voucher number, description, type, amount and status (`Borrador`,
    `Posteada` or `Anulada`), plus the selected entry's debit and credit
    lines. **+ Nuevo comprobante** opens a form that saves a balanced
    two-line draft. A draft exposes **Editar**, **Postear** and **Eliminar**;
    posting assigns the consecutive number and moves it to the ledger.
    A posted entry exposes **Editar** (a correcting entry that voids the
    original) and **Anular** (the accounting-safe deletion, which posts a
    reversal instead of removing history).
  - **Clasificador de Cuentas**: the chart of accounts with code, name, type,
    normal side and current balance, grouped by account type.
    **+ Nueva cuenta** opens a form to add a postable or grouping account.
    Selecting an account enables **Editar** and **Eliminar**; an account with
    movements or associated parties cannot be deleted.

  Click **Contabilidad** to expand or collapse its submenus.
- **Facturas**: sales and purchase invoices, with `Todas`/`Ventas`/`Compras`
  filters and a detail card for the selected invoice. Selecting an invoice
  replaces the empty state with its lines and totals.
- **Terceros**: customers and suppliers with their closing balance.
- **Activos**: fixed-asset register with cost, accumulated depreciation, net
  book value, useful life and next depreciation period. Selecting an asset
  shows its full monthly depreciation schedule.

Use the `«` button to collapse the sidebar to an icon rail and `»` to expand it
again. The active item is highlighted in blue.

Every mutation confirms itself with a toast in the bottom-right corner
(`Borrador guardado.`, `Comprobante posteado.`, `Cuenta creada.`) and repaints
the affected tables in place. A view with nothing to show states the next step
instead of leaving an empty table, and long descriptions are truncated inside
their column so the amounts and statuses stay aligned.

| Dashboard | Contabilidad · Comprobantes |
| --- | --- |
| ![Dashboard](docs/screenshots/dashboard-dashboard.png) | ![Comprobantes de Operaciones](docs/screenshots/dashboard-comprobantes.png) |
| **Clasificador de Cuentas** | **Facturas** |
| ![Clasificador de Cuentas](docs/screenshots/dashboard-clasificador-cuentas.png) | ![Facturas](docs/screenshots/dashboard-facturas.png) |
| **Terceros** | **Detalle de factura** |
| ![Terceros](docs/screenshots/dashboard-terceros.png) | ![Detalle de factura](docs/screenshots/dashboard-factura-detalle.png) |
| **Nueva cuenta** | **Nuevo comprobante** |
| ![Nueva cuenta](docs/screenshots/dashboard-nueva-cuenta.png) | ![Nuevo comprobante](docs/screenshots/dashboard-nuevo-comprobante.png) |
| **Detalle de cuenta** | **Borrador seleccionado** |
| ![Detalle de cuenta](docs/screenshots/dashboard-cuenta-detalle.png) | ![Borrador seleccionado](docs/screenshots/dashboard-comprobante-borrador.png) |
| **Comprobante posteado** | |
| ![Comprobante posteado](docs/screenshots/dashboard-comprobante-detalle.png) | |

**Sidebar colapsado**

![Sidebar colapsado](docs/screenshots/dashboard-sidebar-colapsado.png)

The screenshots are rendered from the widget tree's display list, which is the
same command stream the SDL3/Skia window paints. They are not browser or
WebAssembly captures.

The dashboard entry point is `src/econova/ui_main.oskl`, the only entry
point. It accepts
`--tab dashboard|comprobantes|clasificador|facturas|terceros|historico|activos`,
`--db <path>` to open a SQLite book (created from the demo when the file is
new), `--datos <path>` to open a JSON book, `--frames <n>` to bound the loop
and `--dump` to print the display list as JSON (useful for headless rendering
and tests). Accounts and entries created from the forms are saved back to the
open database; without `--db` or `--datos`, the demo stays in memory.

An installed Oskel SDK ships the SDL3, Skia and WebView runtime. A source
checkout can point at the same files with
`OSKEL_UI_LIBDIR=/path/to/lib/oskel/ui`.

The SQLite driver is a host library, so a native build needs
`--link-lib sqlite3` and the packaged binary ships `libsqlite3.so.0`
(Windows: `sqlite3.dll`) beside it. The Windows *interpreter* does not bundle
SQLite: the suites and the reference display list run on Linux, and the Windows
CI compares its native binary against that reference.

### Data and persistence

The dashboard starts with a complete in-memory demo book. Use
`--db <path>` to open a SQLite book; every mutation the forms perform is
written back to that file in one transaction. `--datos <path>` opens a JSON
book instead. Without either flag, the demo stays in memory and the disk is not
touched.

The `store` module owns the SQLite schema and the JSON bridge:

```sh
./econova --db ~/econova.db      # open or create the database

cat > /tmp/migrate.oskl <<'OSKL'
import econova.store as store;

fn main(): void {
  print(str(store.importJson("data/libro.json", "data/econova.db")) + " asientos");
}
OSKL
OSKEL_MODULE_ROOT=$PWD/src oskel /tmp/migrate.oskl
```

`store.importJson(jsonPath, dbPath)` copies an existing JSON book into a fresh
database and `store.exportJson(dbPath, jsonPath)` writes the database back to
JSON, so a book can move between the two formats without loss. The `persistence`
module keeps the JSON document, the CSV helpers (`exportCsv`, `saveCsv`,
`importCsv`, `loadCsv`) and the entity parsers both backends share.

### Shortcuts

```sh
make ui              # opens the window with the demo book
make ui-dump         # prints the display list as JSON
make ui-native       # builds the econova binary
make test            # the twenty suites through oskelp
make check           # compile check for the UI
make fmt             # oskel-fmt over src/ and tests/, in place
make lint            # oskelint with the truthy-condition rule
make dashboard-check # headless dashboard widget-tree check
make dashboard-smoke # native window, one frame, SDL dummy driver
make ci              # format check, compile, lint and tests
```

## Accounting rules

- **Scale**: amounts are stored with two decimals; invoice quantities with
  three. Rounding is *half up* (`HALF_UP`) and is applied per invoice line.
- **Nature**: assets and expenses are debit-normal; liabilities, equity and
  income are credit-normal. An account can declare the opposite nature (a
  contra account), such as `1590 Depreciación acumulada` (accumulated
  depreciation).
- **VAT**: a sale debits receivables for the total and credits income for the
  net and `2100 IVA débito fiscal` (VAT payable) for the tax. A purchase debits
  the expense or inventory for the net and `1200 IVA crédito fiscal` (VAT
  receivable) for the tax, and credits payables for the total.
- **Depreciation**: straight-line over the asset's useful life, starting in
  the acquisition month. The monthly quota is rounded half up; the final month
  absorbs the rounding difference so the accumulated amount is exact. Each
  depreciation debits the expense account and credits accumulated
  depreciation; a closed period rejects it. Registering an asset does not
  create its acquisition entry.
- **Closing**: the closing entry debits each income account with a credit
  balance, credits each expense account with a debit balance and transfers the
  difference to `3100 Resultados acumulados` (retained earnings). The closing
  date is 12-31 unless another date is given; there can be no entries after
  that date. The fiscal year is closed and accepts no more entries. Closed
  years show their income statement accounts at zero and the result inside
  equity.
- **Posting**: a new manual entry is a draft. Drafts are excluded from account
  balances, trial balance, reports and party balances. Posting validates the
  entry and the open fiscal year, assigns the next consecutive number and
  includes it in the ledger. A posted entry cannot be deleted; use a reversing
  entry instead.
- **Voiding**: a posted journal entry or invoice is voided with a reversing
  entry; the original and the reversal stay in the journal and offset each
  other in the balances.
- **Period closing**: `cerrar-mes <year> <month>` locks a month. Months close in
  order, drafts block the close, and a closed month rejects new entries and
  invoices. The annual close remains available for the fiscal year.

## Regulatory alignment

`docs/regulations/Resolucion-340-2004.pdf` is the Cuban Ministry of Finance and
Prices Resolution 340/2004, which regulates the adaptation of accounting and
financial systems to the Cuban Accounting Standards.

Econova implements the accounting core covered by the resolution:

- automatic balancing when a voucher is captured;
- draft capture, posting and a historical journal;
- consecutive numbering assigned at posting;
- no deletion of accounts with movements;
- no deletion of posted vouchers (they are voided with a reversal);
- closed fiscal years and months reject new entries;
- monthly closing in order, with drafts blocking the close;
- annual closing blocked while drafts remain;
- report pages with entity, title, period, print date and page numbering;
- a dedicated three-year historical file for posted vouchers.

Econova does **not** implement the complete resolution. Cash/bank,
inventories, payroll, consolidation, multi-user operation, audit trails,
backup/restore traces, an installer and full user/operations manuals are
outside the current scope. The annual close now requires December to be
closed, and invoices assign the next consecutive number when the number is
omitted; explicit numbers remain accepted for imported or pre-numbered
documents.

The detailed requirement-by-requirement assessment, findings and remediation
roadmap are in
[`docs/audits/resolucion-340-2004-audit.md`](docs/audits/resolucion-340-2004-audit.md).
The audit is a technical assessment, not an official certification; Resolution
340/2004 requires a dictamen from an authorized entity.

## Project structure

```text
econova/
├── AGENTS.md                   instructions for agents and contributors
├── oskel.toml                  package manifest
├── data/                       default SQLite book (not versioned)
├── .github/workflows/          CI and release publishing
├── docs/adr/                   architecture decision records
├── src/
│   └── econova/
│       ├── money.oskl          exact decimals and money formatting
│       ├── accounts.oskl       types, sides and chart of accounts
│       ├── parties.oskl        customers and suppliers
│       ├── journal.oskl        construction, validation and ids
│       ├── ledger.oskl         balances, trial balance, results, position, closing
│       ├── invoices.oskl       sales, purchases, VAT, receipts and payments
│       ├── assets.oskl         fixed assets and straight-line depreciation
│       ├── reports.oskl        text reports
│       ├── history.oskl        three-year historical file
│       ├── persistence.oskl    JSON document and CSV
│       ├── store.oskl          SQLite schema, load/save and JSON bridge
│       ├── demo.oskl           demo book
│       ├── dashboard_view.oskl native widget tree and dashboard actions
│       └── ui_main.oskl        native dashboard entry point
└── tests/                      test suites
```

## Development

Code, internal names, comments and tests are in English; the user interface
stays in Spanish. Repository documentation, commit messages and pull requests
are also in English. The full policy and development commands are in
[`AGENTS.md`](AGENTS.md), and the decisions are documented in
[`docs/adr/0001-english-code-spanish-ui.md`](docs/adr/0001-english-code-spanish-ui.md),
[`docs/adr/0002-english-documentation-and-prs.md`](docs/adr/0002-english-documentation-and-prs.md)
and [`docs/adr/0003-ui-only-product.md`](docs/adr/0003-ui-only-product.md).

## Tests

The canonical entry point is `oskelp test`:

```sh
OSKEL_MODULE_ROOT="$PWD/src" oskelp test
```

`oskelp` must be on `PATH` together with `oskelc`. If you use a local
toolchain, export `OSKEL_STDLIB` or add the Oskel prefix to `PATH`. CI uses
Oskel v0.8.0 from its official release.

Each `tests/*_test.oskl` is a complete program: if it exits with code 0, the
suite passed. You can also run one suite on its own:

```sh
OSKEL_MODULE_ROOT=src OSKEL_STDLIB=/path/to/Oskel/std \
  /path/to/Oskel/build/oskel tests/ledger_test.oskl
```

## CI/CD

- **CI** (`.github/workflows/ci.yml`): on every push to `main` and every pull
  request it runs `oskelp fmt --check`, compilation, lint, `oskelp test`, the
  Linux native UI build and a byte-for-byte comparison of the `--dump` display
  list between the VM and the binary. A second job builds the Windows x86-64 UI
  and runs the same parity check.
- **Release** (`.github/workflows/release.yml`): when a `v*` tag is published it
  repeats the tests, builds the Linux x86-64 and Windows x86-64 UI binaries,
  bundles the SDL3/Skia runtime, creates a tar.gz/zip with a checksum for each
  and creates the GitHub release. The assets are
  `econova-<tag>-linux-x86_64.tar.gz` and `econova-<tag>-windows-x86_64.zip`,
  each with a `.sha256` file.

To publish a version:

```sh
git tag v1.0.0
git push origin v1.0.0
```

## Persistence and backup

The book is one SQLite file. Amounts are stored as decimal text, so SQLite
never sees a `REAL` and loading cannot change a cent:

```text
company(id, name, tax_id, currency)
accounts(code, seq, name, type, side, postable)
parties(id, seq, name, type, tax_id, account, email, phone)
entries(id, seq, date, description, reference, type, voided, voided_by, posted, number)
entry_lines(entry_id, line_no, account, debit, credit, party, document)
invoices(id, seq, type, number, date, due_date, party, subtotal, tax, total, status, entry, voided, voided_by, voided_date, notes)
invoice_lines(invoice_id, line_no, description, account, count, price, rate, amount, tax)
invoice_payments(invoice_id, payment_no, date, amount, account, entry)
assets(code, seq, name, date, cost, residual, life_months, asset_account, accumulated_account, expense_account, status)
asset_depreciations(asset_code, period, date, amount, entry)
periods(month, status)
closings(year, seq, date, entry, result)
meta(key, value)                  -- book version, opening entry, opening closed
```

`seq` keeps the document order of each list, so a book saved and reloaded is
byte-identical to the JSON it came from. The schema version lives in
`PRAGMA user_version` and `store.open` applies the `CREATE TABLE IF NOT EXISTS`
statements on every connection.

To back up, copy the `.db` file (with its `-wal` and `-shm` siblings while the
dashboard is open, or after closing it). `store.exportJson` writes a portable
JSON copy. The JSON document is still the interchange format and the fixture
format for tests:

```json
{
  "version": 1,
  "company": {"name": "Mi PyME SRL", "taxId": "30-12345678-9", "currency": "$"},
  "accounts": [{"code": "1000", "name": "Caja", "type": "asset", "side": "debit", "postable": true}],
  "entries": [{"id": "A-...", "number": 1, "posted": true, "date": "2026-01-05", "type": "sale", "lines": [{"account": "1100", "debit": "30250.00", "credit": "0.00"}]}],
  "assets": [{"code": "AF-001", "name": "Equipo de cómputo", "date": "2026-01-01", "cost": "1200.00", "residual": "0.00", "lifeMonths": 12, "assetAccount": "1510", "accumulatedAccount": "1590", "expenseAccount": "5500", "status": "active", "depreciations": []}]
}
```

The internal keys and values are in English (`asset`, `debit`, `sale`, `paid`)
in both formats. The interface still shows Spanish labels (`Activo`, `deudora`,
`venta`, `pagada`).

Amounts are stored as text (`"30250.00"`) so loading cannot change a cent. The
`persistence` module exposes CSV helpers (`exportCsv`, `saveCsv`, `importCsv`,
`loadCsv`) for tools and tests.

## Scope and next steps

Econova is a general, didactic accounting system, not an ERP. It does not
include multi-currency, automatic bank reconciliation, payroll, budgets,
perpetual inventory, user permissions, a database or a web/multi-user GUI. The
architecture is split into modules so they can be added without touching the
core:

- `money.oskl` and `journal.oskl` know nothing about invoices or the dashboard.
- `ledger.oskl` only knows accounts, third parties and journal entries.
- `invoices.oskl` and `assets.oskl` compose entries and print nothing.
- `reports.oskl` only reads the book.
- `dashboard_view.oskl` builds the widget tree and handles form actions;
  `ui_main.oskl` is the only entry point and the only layer that opens a window.

## License

Apache License 2.0. See [LICENSE](LICENSE).

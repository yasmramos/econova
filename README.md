# Econova

[![CI](https://github.com/yasmramos/econova/actions/workflows/ci.yml/badge.svg)](https://github.com/yasmramos/econova/actions/workflows/ci.yml)
[![Release](https://github.com/yasmramos/econova/actions/workflows/release.yml/badge.svg)](https://github.com/yasmramos/econova/actions/workflows/release.yml)

**Double-entry accounting system written in [Oskel](https://github.com/yasmramos/Oskel).**

Econova keeps the chart of accounts, journal, general ledger, third parties,
sales and purchase invoices with VAT, receipts and payments, year-end closing
and the classic reports. Amounts are exact decimals with two places: a `double`
is never used for money.

The demo prints the Spanish user interface:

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
- **JSON persistence** with amounts as decimal text and **CSV** for the journal
  (export and import).
- **Spanish CLI**, stable exit codes and the money format `1.234,56`.
- **Tests** for money, accounts, journal, ledger, periods, invoices, reports,
  history, fixed assets, persistence, demo, CLI and the dashboard data/UI tree.

## Requirements

Econova runs on the Oskel interpreter. To build Oskel from source:

```sh
git clone https://github.com/yasmramos/Oskel.git
cd Oskel
./build.sh
```

That leaves the executable at `Oskel/build/oskel`. You can also use an Oskel
installation that already has `oskel` on `PATH`.

## Quick start

From this repository:

```sh
export OSKEL=/path/to/Oskel/build/oskel
export OSKEL_STDLIB=/path/to/Oskel/std
export OSKEL_MODULE_ROOT="$PWD/src"

# A complete demo book, without touching the disk:
"$OSKEL" src/main.oskl demo
```

If `oskel` is installed with its standard library, this is enough:

```sh
OSKEL_MODULE_ROOT=src oskel src/main.oskl demo
```

With `oskelp` (the Oskel project manager):

```sh
oskelp run -- demo
oskelp test
```

The `oskel.toml` file declares the package and the entry point
`src/main.oskl`.

### Native build

Econova can also be compiled to a native binary in *hosted* mode (it uses the
system standard library for files and arguments):

```sh
make native OSKEL=/path/to/Oskel/build/oskel
./econova demo
./econova iniciar --empresa "Mi PyME SRL"
```

The resulting binary is called `econova` and is ignored by git. VM output and
native binary output can be compared with `diff`; for `demo` they are
identical.

### Desktop dashboard

Econova includes a **native** desktop dashboard. The widget tree is pure
`std.ui`; `std.ui.window` owns the SDL3 window, the Skia renderer and the
event loop. There is no browser or WebAssembly step.

```sh
make dashboard        # opens the window with the demo book
make dashboard-check  # headless widget-tree check
make dashboard-smoke  # native window, one frame, SDL dummy driver
make dashboard-native # builds the econova-ui binary
```

The window has a collapsible sidebar with this navigation:

- **Dashboard**: treasury, receivables, payables, VAT, result and balance-sheet
  position, plus a treasury trend chart. Its KPI cards and the
  **Resultado del ejercicio** strip belong only to this view and are not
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
  filters and a detail card for the selected invoice.
- **Terceros**: customers and suppliers with their closing balance.
- **Activos**: fixed-asset register with cost, accumulated depreciation, net
  book value, useful life and next depreciation period. Selecting an asset
  shows its full monthly depreciation schedule.

Use the `«` button to collapse the sidebar to an icon rail and `»` to expand it
again. The active item is highlighted in blue.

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

The screenshots are rendered from the native widget tree by Oskel's headless
renderer; the SDL3/Skia window paints the same tree. They are not browser or
WebAssembly captures.

The dashboard entry point is `src/econova/ui_main.oskl`. It accepts
`--tab dashboard|comprobantes|clasificador|facturas|terceros|activos`,
`--datos <path>` to load a saved book, `--frames <n>` to bound the loop and
`--dump` to print the display list as JSON (useful for headless rendering and
tests). With `--datos`, accounts and entries created from the forms are saved
back to that JSON file; the built-in demo book stays in memory.

An installed Oskel SDK ships the SDL3 and Skia runtime. A source checkout can
point at the same files with `OSKEL_UI_LIBDIR=/path/to/lib/oskel/ui`.

### Shortcuts

```sh
make demo            # demo book
make test            # the thirteen suites through oskelp
make check           # compile check for the CLI and the native dashboard
make fmt             # oskel-fmt over src/ and tests/
make lint            # oskelint with the truthy-condition rule
make dashboard       # native dashboard window
make dashboard-check # headless dashboard widget-tree check
make dashboard-smoke # native window one-frame smoke test
make ci              # format check, compile, lint and tests
```

## First steps

```sh
# Creates data/econova.json with the default chart of accounts.
"$OSKEL" src/main.oskl iniciar \
  --empresa "Mi PyME SRL" --id-fiscal "30-12345678-9"

# A customer and a supplier.
"$OSKEL" src/main.oskl tercero agregar CLI001 "Andes SRL" cliente "30-70111222-3"
"$OSKEL" src/main.oskl tercero agregar PROV001 "Insumos del Sur" proveedor "30-70999888-1"

# Opening trial balance: capture it first and close it before operations.
"$OSKEL" src/main.oskl apertura 2026-01-01 \
  1000:50000: 1010:120000: 1300:30000: 3000::200000
"$OSKEL" src/main.oskl apertura cerrar

# A sales invoice: number is optional; when omitted, the next
# consecutive number is assigned. Lines are description|account|quantity|price|vat.
"$OSKEL" src/main.oskl factura venta CLI001 2026-01-05 \
  "Consultoría|4100|1|25000|21"

# Full collection to the bank.
"$OSKEL" src/main.oskl factura cobrar V-0001-2026 1010 2026-01-10

# A manual entry: account:debit:credit[:party[:document]].
"$OSKEL" src/main.oskl asiento 2026-01-31 "Sueldos de enero" \
  5100:8000: 2200::8000

# Capture a draft, then post it to the ledger.
"$OSKEL" src/main.oskl asiento borrador 2026-01-31 "Provisión" \
  5100:1000: 2200::1000
"$OSKEL" src/main.oskl asiento postear <id>

# Fiscal-year reports.
"$OSKEL" src/main.oskl balance --ejercicio 2026
"$OSKEL" src/main.oskl resultados --ejercicio 2026
"$OSKEL" src/main.oskl situacion --ejercicio 2026
"$OSKEL" src/main.oskl iva --ejercicio 2026
```

The book is stored in `data/econova.json` by default. Use `--datos <path>` to
work with another file.

## Commands

| Command | What it does |
| --- | --- |
| `demo` | Prints a complete demo book (does not use the disk). |
| `iniciar` | Creates the book with the default chart of accounts. |
| `resumen` | Main indicators. This is the default command. |
| `plan` | Lists the chart of accounts. |
| `cuenta listar` | Lists the accounts. |
| `cuenta agregar <code> <name> <type>` | Adds an account (`activo`, `pasivo`, `patrimonio`, `ingreso`, `gasto`). |
| `cuenta ver <code>` | General ledger for one account. |
| `tercero listar` | Lists customers and suppliers with their balance. |
| `tercero agregar <id> <name> <type> [tax-id] [account]` | Adds a third party. |
| `tercero ver <id>` | Account current for one third party. |
| `asiento <date> 'description' <line> ...` | Records a manual entry directly in the ledger. |
| `asiento borrador <date> 'description' <line> ...` | Captures a draft without posting it. |
| `asiento postear <id>` | Posts a draft and assigns its consecutive number. |
| `asiento eliminar <id>` | Deletes a draft that has not been posted. |
| `asiento ver <id>` | Voucher for one journal entry. |
| `asiento anular <id> [date]` | Voids a posted entry with a reversing entry. |
| `apertura` | Shows the opening-balance status. |
| `apertura <date> <line> ...` | Captures the opening trial balance before operations. |
| `apertura cerrar` | Closes a balanced opening so operations can start. |
| `apertura ver` | Shows the opening voucher. |
| `factura venta [number] <party> <date> <line> ...` | Sales invoice; omitting the number assigns the next consecutive one. |
| `factura compra [number] <party> <date> <line> ...` | Purchase invoice; omitting the number assigns the next consecutive one. |
| `factura listar [venta\|compra]` | Lists invoices. |
| `factura ver <id>` | Invoice detail. |
| `factura cobrar <id> <account> [date] [amount]` | Collects a sales invoice. |
| `factura pagar <id> <account> [date] [amount]` | Pays a purchase invoice. |
| `factura anular <id> [date]` | Voids an invoice without payments. |
| `activo agregar <code> <name> <date> <cost> <months> <asset> <accumulated> <expense>` | Registers a fixed asset. |
| `activo listar` | Lists fixed assets and their net book value. |
| `activo ver <code>` | Shows the depreciation schedule for one asset. |
| `activo depreciar <code> <year> <month>` | Posts one monthly depreciation. |
| `activo depreciar-periodo <year> <month>` | Posts the depreciation of every eligible asset. |
| `activos` | Fixed-asset and depreciation report. |
| `diario` | Journal. |
| `mayor <account>` | General ledger for one account. |
| `balance` | Trial balance (totals and balances). |
| `resultados` | Income statement. |
| `situacion` | Statement of financial position. |
| `iva` | VAT summary and detail. |
| `terceros` | Third-party subsidiary ledger. |
| `cuenta-corriente <id>` | Movements for one third party. |
| `comprobante <id>` | Journal entry detail. |
| `cerrar-mes <year> <month>` | Closes a month and locks it for new entries. |
| `periodos` | Lists open and closed accounting periods. |
| `historico [year]` | Historical file for the last three fiscal years. |
| `cerrar <year> [date]` | Closes the fiscal year. |
| `exportar <file.csv>` | Exports the journal to CSV. |
| `importar <file.csv>` | Imports journal entries from CSV. |
| `version` | Shows the version. |
| `ayuda` | Shows the help. |

### Global options

| Option | Description |
| --- | --- |
| `-d, --datos <path>` | JSON book (default `data/econova.json`). |
| `--desde <YYYY-MM-DD>` | Report start date. |
| `--hasta <YYYY-MM-DD>` | Report end date. |
| `--ejercicio <year>` | Shortcut: `01-01` to `12-31` of the year. |
| `--color` | Colors report headings. |
| `-v, --verbose` | Shows the loaded book. |
| `--empresa <name>` | Company name for `iniciar`. |
| `--id-fiscal <text>` | Tax identification for `iniciar`. |
| `--moneda <symbol>` | Currency symbol (default `$`). |
| `--forzar` | Overwrites the existing book in `iniciar`. |
| `--ref <text>` | Reference for a manual journal entry. |
| `--vencimiento <date>` | Invoice due date (default, 30 days). |
| `--agrupadora` | Creates a grouping (non-postable) account. |
| `--notas <text>` | Invoice notes. |
| `--residual <amount>` | Residual value for a fixed asset. |

### Input formats

**Journal line**: `account:debit:credit[:party[:document]]`. One side is
positive; the other is left empty:

```text
1010:25000:           # 25,000 debit to Bank
3000::25000           # 25,000 credit to Share capital
1100:1210::CLI001:V-1 # with party and document
```

**Invoice line**: `description|account|quantity|price[|vat]`. The default rate
is `21`. The `|` separator avoids problems with spaces and commas in the
description:

```text
Consultoría|4100|1|25000|21
Mercaderías|1300|12|350.50|21
Servicio exento|4100|1|1000|0
```

**Amounts**: comma or dot decimal separators and thousands separators are
accepted: `1.234,56`, `1234.56`, `1234,56`, `$ 1.234,56`.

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
├── data/                       default JSON book (not versioned)
├── .github/workflows/          CI and release publishing
├── docs/adr/                   architecture decision records
├── src/
│   ├── main.oskl               entry point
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
│       ├── persistence.oskl    JSON and CSV
│       ├── demo.oskl           demo book
│       └── cli.oskl            command-line interface
└── tests/                      test suites
```

## Development

Code, internal names, comments and tests are in English; the user interface
stays in Spanish. Repository documentation, commit messages and pull requests
are also in English. The full policy and development commands are in
[`AGENTS.md`](AGENTS.md), and the decisions are documented in
[`docs/adr/0001-english-code-spanish-ui.md`](docs/adr/0001-english-code-spanish-ui.md)
and [`docs/adr/0002-english-documentation-and-prs.md`](docs/adr/0002-english-documentation-and-prs.md).

## Tests

The canonical entry point is `oskelp test`:

```sh
OSKEL_MODULE_ROOT="$PWD/src" oskelp test
```

`oskelp` must be on `PATH` together with `oskelc`. If you use a local
toolchain, export `OSKEL_STDLIB` or add the Oskel prefix to `PATH`. CI uses
Oskel v0.7.0 from its official release.

Each `tests/*_test.oskl` is a complete program: if it exits with code 0, the
suite passed. You can also run one suite on its own:

```sh
OSKEL_MODULE_ROOT=src OSKEL_STDLIB=/path/to/Oskel/std \
  /path/to/Oskel/build/oskel tests/ledger_test.oskl
```

## CI/CD

- **CI** (`.github/workflows/ci.yml`): on every push to `main` and every pull
  request it runs formatting, compilation, lint, `oskelp test`, the Linux native
  build and a byte-for-byte comparison of `demo` between the VM and the binary.
  A second job builds the Windows x86-64 binary and runs the same parity check.
- **Release** (`.github/workflows/release.yml`): when a `v*` tag is published it
  repeats the tests, builds the Linux x86-64 and Windows x86-64 binaries,
  creates a tar.gz/zip with a checksum for each and creates the GitHub release.
  The assets are `econova-<tag>-linux-x86_64.tar.gz` and
  `econova-<tag>-windows-x86_64.zip`, each with a `.sha256` file.

To publish a version:

```sh
git tag v1.0.0
git push origin v1.0.0
```

## Persistence and backup

The whole book lives in one readable JSON file:

```json
{
  "version": 1,
  "company": {"name": "Mi PyME SRL", "taxId": "30-12345678-9", "currency": "$"},
  "accounts": [{"code": "1000", "name": "Caja", "type": "asset", "side": "debit", "postable": true}],
  "entries": [{"id": "A-...", "number": 1, "posted": true, "date": "2026-01-05", "type": "sale", "lines": [{"account": "1100", "debit": "30250.00", "credit": "0.00"}]}],
  "assets": [{"code": "AF-001", "name": "Equipo de cómputo", "date": "2026-01-01", "cost": "1200.00", "residual": "0.00", "lifeMonths": 12, "assetAccount": "1510", "accumulatedAccount": "1590", "expenseAccount": "5500", "status": "active", "depreciations": []}]
}
```

The internal JSON keys and values are in English (`asset`, `debit`, `sale`,
`paid`). The interface still shows Spanish labels (`Activo`, `deudora`,
`venta`, `pagada`).

Amounts are stored as text (`"30250.00"`) so loading cannot change a cent. To
back up, copy the JSON file. To exchange the journal with another tool, use
`exportar`/`importar` CSV.

## Scope and next steps

Econova is a general, didactic accounting system, not an ERP. It does not
include multi-currency, automatic bank reconciliation, payroll, budgets,
perpetual inventory, user permissions, a database or a web/multi-user GUI. The
architecture is split into modules so they can be added without touching the
core:

- `money.oskl` and `journal.oskl` know nothing about invoices or the CLI.
- `ledger.oskl` only knows accounts, third parties and journal entries.
- `invoices.oskl` and `assets.oskl` compose entries and print nothing.
- `reports.oskl` only reads the book.
- `cli.oskl` is the only layer that touches files and standard output.

## License

Apache License 2.0. See [LICENSE](LICENSE).

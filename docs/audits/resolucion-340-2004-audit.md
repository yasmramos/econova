# Resolution 340/2004 compliance audit

- **System:** Econova 1.0.0
- **Baseline:** `main` at `ce17a0c`
- **Reference:** Cuban Ministry of Finance and Prices Resolution 340/2004, Annex No. 1, `docs/regulations/Resolucion-340-2004.pdf`
- **Audit date:** 2026-12-11
- **Type:** technical compliance and accounting-integrity audit
- **Status legend:** **C** compliant, **P** partial, **NC** non-compliant, **N/A** not applicable to the declared scope

> This is a technical assessment, not a legal opinion or an official certification.
> Resolution 340/2004 requires a dictamen issued by an authorized entity after
> reviewing an executable version, the user/operations manuals and a test data
> set. Econova cannot self-certify.
>
> **Update 2026-12-19:** the CLI was removed and the native dashboard is now the
> only entry point (see `docs/adr/0003-ui-only-product.md`). References to the
> CLI in this audit describe the audited baseline `ce17a0c`.

## 1. Executive summary

Econova has a solid double-entry accounting core. The ledger, journal,
trial balance, income statement, statement of financial position, VAT
reconciliation, period closing, invoice/payment posting and fixed-asset
depreciation are internally consistent and covered by tests.

Econova is **not** a complete implementation of Resolution 340/2004. The
resolution covers general controls and several modules that Econova does not
implement: cash/bank, inventories, payroll, consolidation, multi-user
operation, audit trails, backup/restore traces, installer and full
user/operations manuals. The current README statement that nothing is pending
from the resolution is inaccurate and has been corrected.

The system is suitable as a didactic or small-entity accounting system for the
implemented scope. It should not be presented as certified under Resolution
340/2004 without closing the findings in section 10 and obtaining an official
dictamen.

## 2. Method and limitations

Reviewed:

- the resolution annex and its module requirements;
- source code in `src/econova/`;
- CLI and dashboard entry points;
- persistence format;
- automated tests and demo data;
- README and ADRs.

Executed:

- `oskelp test`: 17 passed, 0 failed;
- `oskel-fmt --check`, `oskelp check`, `oskelint`, `make dashboard-check`;
- native/VM `demo` parity;
- accounting-integrity probes for balanced entries, unique IDs/numbers,
  trial balance, balance sheet, invoice arithmetic, VAT reconciliation, annual
  closing and fixed-asset depreciation.

Limitations:

- Resolution 340/2004 refers to the Cuban Accounting Standards. This audit
  checks the procedure's verifiable system requirements, not every individual
  accounting standard.
- No official certification review, legal opinion, security penetration test or
  production-volume test was performed.
- The audit covers the repository at the baseline commit; later changes need a
  new review.

## 3. Module applicability

| Resolution module | Econova implementation | Assessment |
| --- | --- | --- |
| General requirements | CLI, dashboard, JSON/CSV persistence, reports | Partial; several general controls missing |
| Accounting module | Journal, ledger, trial balance, reports, monthly/annual closing | Partial; strong core, missing opening process and some report/close controls |
| Cash, cashier and bank | Only ledger accounts and manual entries | Not implemented |
| Inventories | Not implemented | Not implemented |
| Collections and payments | Invoices, partial collections/payments, party balances | Partial; no opening, aging, effects receivable or full subledgers |
| Invoicing | Sales/purchase invoices, VAT, due date, void | Partial; manual numbering, no discounts/orders/full reports |
| Tangible fixed assets | Asset register, straight-line depreciation, schedule | Partial; no initial reconciliation, movements, disposals, area reports or asset close |
| Payroll | Not implemented | Not implemented |

## 4. General requirements

| ID | Requirement | Status | Evidence / gap |
| --- | --- | --- | --- |
| G1a | Automatic or optional exchange between modules | P | `invoices.register` creates a journal entry; `assets.depreciate` posts depreciation. There are no separate cash, inventory or payroll modules to exchange with. |
| G1b | Processes conditioned on other modules | NC | `ledger.closeMonth` checks drafts and the previous month, but has no module-close flags. `ledger.closeYear` does not require other modules to be closed. |
| G1c | Single-user and multi-user operation | NC | One JSON book is loaded into memory and saved as a whole. There are no users, locks, sessions or concurrency control. |
| G2 | Validate every field by range and type | P | Journal, invoice and asset validators check types and ranges. Dashboard text fields are mostly strings and are validated only on submit; not every capture field has an explicit range. |
| G3 | Trace processes for the retention period | NC | No audit log, user/process trace, timestamped event history or retention policy. The journal records accounting entries and reversals only. |
| G4 | Import/export data from/to other systems | P | Full-book JSON and journal CSV export/import exist. There is no external-company interchange format, reconciliation or import trace. |
| G5 | Trace backups and restores | NC | Backup is a manual file copy; there is no built-in backup/restore, verification or trace. |
| G6 | Installer, module installation, multiple companies in one information base | NC | `oskel.toml` declares a package, but there is no installer, module installer, dependency-conditioned installation or multi-company database. |
| G7 | User manual and operations manual | P | README and AGENTS document usage and architecture. There is no complete user manual, operations manual, process/data-structure manual or update-distribution process. |
| G8 | Supported operating system | P | Oskel and the CLI are portable; the native dashboard needs SDL3/Skia. There is no formal supported-OS matrix or installation validation. |
| G9 | Reports to screen, printer or deferred output | P | CLI reports are text on stdout and can be redirected; the dashboard renders reports. There is no printer integration or deferred print queue. |
| G10 | Every capture screen records the primary document number | P | Invoices have a number field; the journal capture form has a free-text reference. There is no universal primary-document field on every capture screen. |
| G11 | Report reprint and page-range selection | NC | Reports can be regenerated, but there is no page-range selection or reprint control. |
| G12 | Automatic and optional reindexing in every module | NC | No reindexing process exists. |
| G13 | Clear error and warning messages | C | Spanish messages are specific, for example `asiento: no cuadra (...)`, `factura: el pago supera el saldo pendiente`, `activo: ...`. |
| G14 | Online help for every process | P | `econova ayuda` prints global help. There is no per-command online help or process-specific help in the dashboard. |
| G15 | Basic reports nominalized and programmed; other reports parameterized | P | CLI commands expose fixed reports and date/account filters. There is no general report parameter screen or model definition. |
| G16 | Multi-currency per Cuban standards | N/A | Multi-currency is not supported; only one currency symbol is stored. If support is added, this requirement becomes applicable. |
| G17 | Reports show period, print date, page numbering, title and entity | C | `reports._header` and `reports.Output` add entity, title, period, print date and `Página X de Y`; covered by `tests/report_metadata_test.oskl`. |
| G18 | Consolidation of financial statements | NC | No consolidation option or elimination entries. |

## 5. Accounting module

| ID | Requirement | Status | Evidence / gap |
| --- | --- | --- | --- |
| A1 | Fundamental processes: opening balances, operations, reports, monthly/annual close | P | Operations, reports and closes exist. There is no dedicated opening-balance process or opening close. |
| A2 | Opening balances come from a trial balance and are conditioned on the opening not being closed | NC | The `opening` entry type is a generic journal entry. There is no trial-balance source, opening lock or separate opening process. |
| A3 | Opening close conditioned on a balanced trial balance | NC | Journal entries are validated as balanced, but there is no opening-close process or opening trial-balance gate. |
| A4a | Voucher capture screen with lines and corrections | P | Dashboard entry form captures two lines and supports draft editing; CLI supports multi-line entries. Posted-entry correction is a reversal plus a new entry, not in-place editing. |
| A4b | Automatic balancing during capture | C | `journal.validate` rejects unbalanced entries and lines with both/neither side. The dashboard form always creates a balanced two-line draft. |
| A4c | Leave capture screen independently of finishing all lines | P | The dashboard modal can be closed; the CLI is line-oriented and does not have a persistent capture screen. |
| A4d | Delete a voucher before transfer to the ledger | C | `ledger.deleteDraft` deletes only drafts; posted entries cannot be deleted. |
| A4e | Do not delete accounts with movements or balances during the fiscal year | C | `dashboard_view.accountInUse` blocks accounts used by entries, parties or invoices; the CLI exposes no account deletion. |
| A4f | Transfer a voucher to the ledger through an option | C | `asiento postear` and the dashboard **Postear** action call `ledger.postEntry`. |
| A4g | Show captured vouchers by status: transferred, not transferred, unbalanced | P | Dashboard shows `Borrador`, `Posteada` and `Anulada`. Unbalanced entries cannot be saved, so there is no separate unbalanced list; there is no dedicated transferred/not-transferred report. |
| A4h | View a voucher from at least the previous three fiscal years | C | `history.oskl` builds a three-year window and the dashboard **Histórico** tab displays posted vouchers. |
| A4i | Posting: automatic consecutive number, balanced, current period, pre-posting register, historical file | P | Automatic number and balance checks exist. The date is checked only against closed periods, not against the current period. The dashboard shows the selected draft before posting; the CLI posts directly without a preview. Posted entries enter the history. |
| A5a | Voucher edition with operation detail for any period | P | `reports.journalReport` and `reports.voucher` show detail by date range; the dedicated history is limited to three years. |
| A5b | Ledger query: opening balance, monthly balances from January to current month, balance to date | NC | `reports.ledgerReport` shows opening balance, movements and a running balance. It does not show one balance column per month. |
| A5c | Historical file by account/month range with code, name, opening balance, voucher number/date/module/detail/amount/running balance and debit/credit totals | P | `ledgerReport` filters by account and date and shows movements/running balance. It does not select by month range, show module of origin, or print debit/credit totals. |
| A5d | Trial balance at account/subaccount level | C | `reports.trialBalance` lists every account with debit/credit totals and balances. |
| A5e | Historical voucher file for any period | P | `journalReport` accepts any date range, but the dedicated `history` file is limited to three fiscal years. |
| A6a | Monthly close: next immediate period, other modules closed, no pending drafts, backup warning | P | Next-month order and draft blocking are implemented. There are no module-close flags and no backup warning. |
| A6b | Annual close: last month closed, nominal accounts closed, other statements issued, backup warning | P | Nominal accounts are closed into `3100`. **The annual close can run without closing December** (confirmed by probe). There is no check that other statements were issued and no backup warning. |
| A7 | Cannot reopen a closed period | C | `closeMonth` and `closeYear` reject already-closed periods; there is no reopen function. |
| A8 | Financial statements: parameterized models, row/column concepts, structures, balance transfer, manual data, totals, automatic generation, screen/print/history | P | Fixed reports exist for trial balance, income statement, position, VAT, journal, ledger and parties. There is no model parameterization, manual statement data, consolidation or print/history workflow for every model. |

## 6. Collections and payments module

| ID | Requirement | Status | Evidence / gap |
| --- | --- | --- | --- |
| CP1 | Processes: opening, operations, accounting processes, reports | P | Operations, accounting entries and some reports exist; opening is missing. |
| CP2 | Opening of supplier/customer documents, closed independently and reconciled with the ledger | NC | No opening process and no opening reconciliation. |
| CP3 | Sales/purchases with party, consecutive number, dates, total, pending amount and accounting; collections/payments with partial balances and document details | P | `invoices.create/register` and `invoices.collect/pay` cover party, date, due date, total, pending amount and accounting. The invoice number is user-supplied, not automatically consecutive. There are no advances, payment settlements or effects receivable. |
| CP4 | Numbered operations register, aging analysis, subledgers and collections/payments report | P | Journal and party balances exist. There is no aging analysis, effects receivable transfer, collections/payments period report or full subledger by concept. |

## 7. Invoicing module

| ID | Requirement | Status | Evidence / gap |
| --- | --- | --- | --- |
| I1 | Automatic consecutive invoice numbering | NC | `invoices.create` requires a caller-supplied number; `register` only rejects a duplicate invoice ID. |
| I2 | Payment conditions and discounts | P | A due date is captured (default 30 days). There are no payment-term catalogs, installment conditions or discount types. |
| I3 | Control: payment terms, due dates, customer/inventory accounts, no modification after issue, orders | P | Due dates and customer/control accounts exist; issued invoices are not updated in place and can be voided only without payments. There is no inventory module, order module or cancel-and-reissue workflow. |
| I4 | Reports: payment terms, due dates, pending orders, period invoices, cancelled invoices, operations | P | Invoice list/detail and VAT reports exist. There are no payment-term, due-date, pending-order, cancelled-invoice or aging reports. |

## 8. Tangible fixed-assets module

| ID | Requirement | Status | Evidence / gap |
| --- | --- | --- | --- |
| FA1 | Processes: initial load, operations, movements, posting, accounting operations, reports | P | Register, depreciation, accounting entries, schedule and reports exist. Initial load, updates, movements and a separate posting process do not. |
| FA2 | Capture all reference, control, quantitative and technical data | NC | CLI captures code, name, date, cost, residual value, life and three accounts. The dashboard is read-only. There are no technical characteristics, location, responsibility area, inventory number or movement data. |
| FA3 | Initial-load close only when asset and depreciation values match the ledger | NC | No initial-load close or reconciliation process. |
| FA4 | Operations to update asset data | NC | No update command or dashboard action. |
| FA5 | Record asset movements | NC | No additions/disposals, transfers, repairs, revaluation or rented/repaired states. |
| FA6 | Basic units and control modules | NC | Not implemented. |
| FA7 | Posting to the master file | P | `assets.add` writes directly to `book.assets`; there is no separate capture/posting master-file workflow. |
| FA8 | Accounting: depreciation, vouchers, transfer to accounting, collections/payments for asset sales/purchases | P | `assets.depreciate` creates a balanced `depreciation` entry and respects closed periods. Asset sale/purchase collection/payment flows are not implemented. |
| FA9 | Reports: fully depreciated, by responsibility area, asset subledger, additions/disposals, transfers, revaluation, repairs, inventory number, account balances | P | `reports.fixedAssets` and `reports.assetSchedule` show the register, net book value, next period and schedule. The other reports are missing. |
| FA10 | Monthly close conditioned on depreciation and next month; annual close conditioned on last month and movement cleanup | NC | The accounting close does not require depreciation to be run. There is no asset-module close or annual movement cleanup. |

## 9. Cash/bank, inventories and payroll

These modules are not implemented:

- **Cash/bank:** no association of ledger accounts with bank accounts, no bank
  reconciliation, no cash-flow statement, no cash/bank voucher module. Manual
  ledger entries can record cash movements, but the module requirements are not
  met.
- **Inventories:** no warehouses, products, valuation methods, movements,
  posting, subledgers, counts or inventory closing.
- **Payroll:** no worker master file, payroll calculations, withholdings,
  vacation subledger or payroll entries.

They are marked **NC / not implemented** for a complete Resolution 340/2004
assessment.

## 10. Findings register

| ID | Severity | Finding | Evidence | Recommendation |
| --- | --- | --- | --- | --- |
| F-01 | Critical | Econova is not a complete Resolution 340/2004 system: cash/bank, inventories, payroll, consolidation, multi-user, audit trail, backup/restore, installer and full manuals are absent. | Module matrix and general requirements. | Do not claim certification. Either narrow the declared scope explicitly or implement the missing modules/controls before an official dictamen. |
| F-02 | High | Annual close can run while December is still open. | Probe: after `closeYear(2026)`, `isPeriodOpen` is false and `isMonthOpen(2026, 12)` is true. | Require `closeMonth(year, 12)` before `closeYear`; add a regression test. |
| F-03 | High | No opening-balance process from a trial balance and no opening close. | No opening module; only a generic `opening` entry type. | Add opening capture, balance check, opening lock and reconciliation to the ledger. |
| F-04 | High | Invoice numbering is manual, not automatic consecutive. | `invoices.create` takes `number`; `register` only checks duplicate IDs. | Add per-type sequences, preview/assignment at issue and duplicate/gap controls. |
| F-05 | High | Collections/payments lacks opening, aging, effects receivable and full reports. | `invoices` has collect/pay only; no aging/effects functions. | Add aging by due date, customer/supplier subledgers, advances and effects receivable. |
| F-06 | High | No cash/bank module. | No bank-account or reconciliation code. | Add bank accounts, reconciliation and cash-flow reporting, or declare the system out of scope for cash/bank. |
| F-07 | High | No inventory module. | No inventory code. | Add inventory or declare the system out of scope for inventory-holding entities. |
| F-08 | High | No payroll module. | No payroll code. | Add payroll or declare the system out of scope for payroll. |
| F-09 | High | No process/backup/restore traces or retention policy. | No audit log or backup commands. | Add append-only audit log, backup verification and restore trace with retention. |
| F-10 | High | No installer, module installation, multi-company information base or multi-user controls. | `oskel.toml` only; one JSON file; no users/locks. | Add packaging/installer, module gating, company tenancy and concurrency controls. |
| F-11 | Medium | No report page-range/reprint or printer/deferred output. | Reports return strings; CLI redirects stdout. | Add page selection, reprint metadata and printer/deferred adapters. |
| F-12 | Medium | Ledger report lacks monthly balance columns; history is limited to three years and lacks account/month range/module origin/totals. | `reports.ledgerReport`, `history.window`. | Add monthly ledger columns, arbitrary-period history, module origin and debit/credit totals. |
| F-13 | Medium | No per-process online help. | `cli.helpText` is global. | Add command-specific help and dashboard help. |
| F-14 | Medium | No reindexing, consolidation or parameterized financial-statement models. | No such functions. | Add reindex, consolidation and model/parameter definitions. |
| F-15 | Medium | Fixed assets lack updates, movements, initial reconciliation, area reports, disposals, revaluation, repairs, inventory numbers and asset close. | `assets.oskl` and `reports.fixedAssets`. | Extend the asset lifecycle and reports; gate monthly close on depreciation. |
| F-16 | Medium | Invoicing lacks payment terms, discounts, orders, cancel-and-reissue and due-date/aging reports. | `invoices.oskl`. | Add those controls and reports. |
| F-17 | Medium | Field validation and primary-document capture are incomplete across screens. | Validators exist in domain modules; UI fields are mostly free text. | Add field-level type/range validation and a mandatory primary-document field where applicable. |
| F-18 | Low | Multi-currency is not supported. | One currency symbol per company. | Keep N/A while unsupported; if added, implement NCC multi-currency rules. |

## 11. Accounting-integrity evidence

The following checks passed on the demo and on a dedicated fixed-asset book:

- every posted entry is balanced;
- entry IDs and posted numbers are unique;
- trial balance debit and credit totals are equal;
- statement of financial position balances
  (`assets = liabilities + equity with result`);
- invoice subtotal + VAT = total, pending amount is non-negative, payment total
  does not exceed the invoice total and status matches the outstanding balance;
- VAT report reconciles to ledger accounts `2100` and `1200`;
- annual close zeroes nominal accounts and keeps the position balanced;
- fixed-asset accumulated depreciation reconciles to the credit balance of
  `1590`, net book value reaches zero at the end of the schedule and the
  resulting trial balance is balanced.

Automated verification:

- `oskelp test`: **17 passed, 0 failed**;
- `oskel-fmt --check`: clean;
- `oskelp check`: clean;
- `oskelint --enable truthy-condition`: clean;
- `make dashboard-check`: clean;
- native/VM `demo` parity: byte-identical.

These results support the accounting core but do not remove the compliance
findings above.

## 12. Remediation roadmap

### Before any certification attempt

1. Correct the public compliance claim and publish this audit.
2. Require December close before annual close; add a regression test.
3. Add opening-balance capture, opening trial-balance check and opening lock.
4. Add automatic consecutive invoice numbering and a cancel-and-reissue flow.
5. Add audit trail, backup verification and restore traces with retention.
6. Add per-process online help and a complete user/operations manual.
7. Define the supported operating systems and installation procedure.

### To cover the accounting/financial scope

1. Add monthly ledger balances and arbitrary-period historical reports.
2. Add aging, customer/supplier subledgers, advances and effects receivable.
3. Add cash/bank accounts, reconciliation and cash-flow reports.
4. Extend fixed assets with updates, movements, disposals, area reports and
   asset close.
5. Add report page-range/reprint and printer/deferred output.
6. Add parameterized financial-statement models and consolidation.

### To cover the full resolution

1. Add inventories (warehouses, products, valuation, movements, posting,
   subledgers, counts, closes).
2. Add payroll (workers, payroll runs, withholdings, vacation, entries).
3. Add multi-company/multi-user operation, module installation gating and an
   installer.
4. Submit the executable, manuals and test data to an authorized entity for the
   official dictamen.

## 13. Remediation update

The high-priority findings F-02, F-03 and F-04 were addressed on the
`fix/audit-high-findings` branch:

- **F-02 fixed:** `ledger.closeYear` now rejects the annual close while
  December is open; the test suite covers the rejection and the normal
  December-to-annual sequence.
- **F-03 fixed at the core and CLI:** `ledger.openBalances` captures the
  opening trial balance before operations, `ledger.closeOpening` requires a
  balanced opening, normal entries and period closes are blocked while the
  opening is pending, and the state survives JSON/CSV round trips.
- **F-04 mitigated:** `invoices.nextNumber` computes the next consecutive
  number per type and year, and the CLI uses it when the invoice number is
  omitted. Explicit numbers remain accepted for imported or pre-numbered
  documents, so the sequence can still be overridden deliberately.

Verification after remediation: **19 tests passed**, format/compile/lint clean,
dashboard check clean, native build clean and VM/native demo parity
byte-identical. The remaining findings in section 10 are still open.

## 14. Conclusion

**Accounting core:** internally consistent and well tested.

**Resolution 340/2004 compliance:** **partial, not certifiable as complete.**
Econova meets the report-metadata requirement and most core double-entry
controls, but it does not meet the resolution's full general controls or its
cash/bank, inventory, payroll, consolidation, multi-user, traceability,
installer and manual requirements. The annual-close gate and invoice-numbering
gaps should be fixed before any compliance claim is repeated.

# 0001 — English implementation, Spanish user interface

- Status: Accepted (amended by [0002](0002-english-documentation-and-prs.md) and [0003](0003-ui-only-product.md))
- Date: 2026-12-11
- Deciders: Econova maintainers

## Context

Econova was first implemented with Spanish module names, identifiers, comments
and persisted JSON keys. The product is for Spanish-speaking accountants, so
the CLI commands, report titles, labels, error messages and money format must
stay in Spanish.

The Spanish implementation made the code harder to review alongside the rest
of the Oskel ecosystem, whose source and tooling are English. It also mixed
three concerns in the same names: the accounting domain, the internal data
model and the presentation language.

## Decision

Use English for everything that is implementation:

- module and file names;
- functions, parameters, local variables and constants;
- comments and developer documentation;
- test suite names and test helper names;
- persisted JSON keys and enum-like internal values.

Keep Spanish for everything that is presentation or domain content:

- CLI command and option names (`iniciar`, `cuenta`, `factura`, `--datos`,
  `--ejercicio`, etc.);
- help text, report titles, table headers and status labels;
- user-facing error messages;
- money formatting (`1.234,56`);
- demo data, accounting descriptions and test fixtures.

Internal values are translated at the presentation boundary:

| Internal value | Spanish label |
| --- | --- |
| `asset` / `liability` / `equity` / `income` / `expense` | `Activo` / `Pasivo` / `Patrimonio` / `Ingreso` / `Gasto` |
| `debit` / `credit` | `deudora` / `acreedora` |
| `sale` / `purchase` | `venta` / `compra` |
| `pending` / `paid` / `voided` | `pendiente` / `pagada` / `anulada` |
| `opening` / `sale` / `purchase` / `receipt` / `payment` / `closing` / `reversal` / `depreciation` | `apertura` / `venta` / `compra` / `cobro` / `pago` / `cierre` / `anulación` / `depreciación` |

The mapping lives in `accounts.typeName`, `accounts.sideName`,
`invoices.typeName`, `invoices.statusName` and `journal.typeName`. Spanish
input aliases are still accepted when parsing user data.

## Consequences

Positive:

- The codebase matches the English conventions of Oskel and is easier to
  review, search and extend.
- Presentation strings are centralized and can be changed without touching
  accounting logic.
- The Spanish UI remains unchanged for users.

Negative:

- Persisted JSON keys changed from Spanish to English. A book written by the
  previous version needs a migration; the current loader does not translate old
  top-level keys automatically.
- New journal entry IDs differ because the stable ID hash includes the entry
  type, which is now English. Existing books keep their stored IDs.
- Contributors must remember the boundary: do not translate Spanish UI
  strings, and do not leak English internal values into reports.

## Alternatives considered

1. **Translate everything, including the UI.** Rejected: the product is for
   Spanish-speaking users and the UI language is a product requirement.
2. **Keep Spanish internals.** Rejected: it conflicts with the Oskel ecosystem
   and keeps presentation and domain names entangled.
3. **Bilingual UI.** Out of scope for this refactor; it would require a
   translation layer and a language selector.

## Follow-up

- Document the JSON schema in `README.md`.
- Keep `AGENTS.md` and this ADR in sync with the language policy.
- See ADR 0002 for the English README and pull request policy.
- If backward compatibility becomes a requirement, add a loader that accepts
  the old Spanish JSON keys and normalizes them to the English schema.

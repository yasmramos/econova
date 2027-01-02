# 0005 — SQLite as the book store

- Status: Accepted
- Date: 2027-01-01
- Deciders: Econova maintainers
- Amends: [0003](0003-ui-only-product.md)

## Context

Until now the whole book lived in one JSON file that `persistence.toJson`
wrote and `persistence.load` parsed. That was enough for a didactic ledger and
kept the file diff-friendly, but it has three costs that show up as soon as the
book is used for real work:

- every save rewrites the entire document, so a book with years of entries pays
  for all of them on each mutation the dashboard persists;
- the file has no integrity story: a half-written file is a book that no longer
  parses, and there is no place to enforce that an entry line points at an
  existing account or that an invoice number is unique;
- any tool that wants a slice of the book (a report over one year, a CSV
  export, a query) has to load and understand the whole document.

Oskel 0.8.0 ships `std.database` with a `sqlite` driver, so a real relational
store is available inside the language. ADR 0003 scoped the product to a native
desktop dashboard without a server; a single-file, embedded database fits that
scope, whereas a server database would not.

## Decision

The book is stored in SQLite. `src/econova/store.oskl` owns the schema, the
migrations and the conversion, and the dashboard persists through it.

- **The JSON document stays canonical.** `store.save` serializes with
  `persistence.toJson` and writes the resulting document row by row;
  `store.load` reads the rows back into the same document and hands it to
  `persistence.bookFromJson`. Both backends therefore share the entity parsers
  in `journal`, `parties`, `invoices` and `assets`, and cannot drift apart.
- **Amounts are decimal text.** SQLite never sees a `REAL`, so a value cannot
  change on the way to disk, matching the `BigDecimal` rule.
- **Document order is data.** Each list carries a `seq` column, so a book saved
  and reloaded is identical to the JSON it came from. Without it, reloading
  reordered entries by number and broke byte-for-byte round trips.
- **Saving is one transaction.** The dashboard mutates the in-memory book and
  persists after each action, so `save` rewrites the affected tables inside a
  transaction (`conn.transaction`) instead of merging partial state. A crash
  leaves the previous book intact.
- **The schema version lives in `PRAGMA user_version`**, and `store.open`
  applies the `CREATE TABLE IF NOT EXISTS` statements on every connection, so a
  fresh file is usable without a separate setup step.
- **JSON and CSV remain import, export and test formats.** `store.importJson`
  and `store.exportJson` move a book between the two representations without
  loss, `--datos <path>` still opens a JSON book, and the suites keep using the
  JSON fixtures.
- **The SQLite driver is a host library.** The Linux binary is built with
  `oskel build --mode hosted --link-lib sqlite3` and ships `libsqlite3.so.0`
  next to the executable, the same way the UI runtime is bundled. On Windows the
  toolchain ships no import library, so CI builds `sqlite3.lib` from the
  official `sqlite3.def` and ships that DLL. The Windows *interpreter* has no
  SQLite driver at all, so the VM cannot run the dashboard there and the Windows
  job compares its native binary against the display list the Linux job
  publishes.

## Consequences

- `--db <path>` is the normal way to open a book; `--datos` remains for JSON.
- Backups are file copies of the `.db` (plus `-wal`/`-shm` while the dashboard
  is open); `store.exportJson` produces a portable copy.
- The schema is now a public contract: adding an entity or a field means a
  migration step in `store.oskl`, a column in the README table and a
  round-trip assertion in `tests/store_test.oskl`.
- `dashboard_view` imports `store`, so every suite that builds the widget tree
  links the SQLite driver. The driver is hosted, so a freestanding or
  WebAssembly build of the dashboard is no longer possible without a shim.
- Queries are now possible without loading the book, which is the door to the
  reports view the dashboard still lacks.
- The dashboard can no longer be executed by a Windows interpreter. Anyone
  running `oskelp test` or `oskel ui_main.oskl` on Windows needs a build of the
  toolchain that links SQLite; the suites and the reference dump therefore run
  on Linux.

## Alternatives considered

- **Keep JSON only.** Cheapest, but keeps whole-document rewrites and gives no
  place for constraints or partial queries.
- **PostgreSQL through the same `std.database`.** The toolchain already links
  `libpq`, and the driver exists. Rejected: it needs a server, contradicts the
  single-user desktop scope of ADR 0003 and turns a file copy into an
  operational task.
- **Shell out to the `sqlite3` CLI.** Rejected: an external process per save, a
  text protocol to escape and no transactions shared with the in-memory book.
- **Store the JSON document in a single SQLite row.** Trivial to implement and
  keeps the file atomic, but throws away every relational benefit, so it would
  not be worth the dependency.

# 0002 — English documentation and pull requests

- Status: Accepted (amended by [0003](0003-ui-only-product.md))
- Date: 2026-12-11
- Deciders: Econova maintainers
- Amends: [0001](0001-english-code-spanish-ui.md)

## Context

ADR 0001 made the implementation English and kept the product interface in
Spanish. The README and the pull request descriptions were still written in
Spanish, which made the public repository inconsistent: a contributor could
read the code and AGENTS.md in English but had to switch languages to
understand the project overview or review a change.

The project is published in the Oskel ecosystem, whose documentation and
tooling are English. Pull requests are also read by reviewers and automation
that work in English.

## Decision

Use English for repository collaboration and documentation:

- `README.md` and all repository documentation;
- commit messages;
- pull request titles, descriptions and review comments;
- issues and architecture decision records.

Keep Spanish only where it is the product or domain content:

- the CLI interface: command names, options, help text, reports and errors;
- the money format (`1.234,56`);
- demo data, accounting descriptions and test fixtures;
- Spanish account names and labels shown in the UI.

README code blocks may quote Spanish commands and Spanish output because they
document the real interface. Prose around those blocks stays in English.

## Consequences

Positive:

- The public repository has one documentation language.
- Contributors and reviewers can read the README and PRs without switching
  languages.
- The product remains Spanish for its users.

Negative:

- Maintainers must remember the boundary between documentation (English) and
  UI examples (Spanish).
- Existing Spanish PRs and the previous README remain in history; no rewrite is
  required.

## Alternatives considered

1. **Keep the README and PRs in Spanish.** Rejected: it conflicts with the
   English codebase, `AGENTS.md` and the Oskel ecosystem.
2. **Translate the CLI and reports to English.** Rejected: the Spanish UI is a
   product requirement and is covered by ADR 0001.
3. **Maintain two READMEs.** Rejected: it doubles maintenance and invites drift
   for a small project.

## Follow-up

- Keep `README.md`, `AGENTS.md`, ADRs and PR descriptions in English.
- Quote Spanish CLI commands and output only inside code blocks or inline
  examples.
- Update ADR 0001 if the language boundary changes again.

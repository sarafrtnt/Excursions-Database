# Recovery notes / Note di recupero

## Original source

Source: *Relazione Project Work Basi di Dati GRUPPO 40-AH*,
academic year 2023/2024, University of Salerno.

Assignment A36 - Excursions.

References below use the printed page numbers.

| Artifact | Printed pages |
|---|---|
| Conceptual ER / WP1 | 10-15 |
| Logical restructuring / ER | 26-41 |
| Normalization / WP3 | 42-44 |
| Schema and population / WP2 | 45-55 |
| Five queries / WP3 | 56-58 |
| View and query / WP4 | 60 |
| Initialization trigger / WP1 | 61 |
| Business triggers / WP4 | 62-63 |

## Changes during recovery

- SQL statements extracted from the original report.
- PDF headers and footers removed.
- Wrapped SQL statements reconstructed.
- Personal sample data replaced with synthetic data.
- Company identifiers and contact details anonymized.
- Vehicle plates replaced with synthetic identifiers.
- Referential consistency preserved during anonymization.
- Original SQL identifiers retained in Italian.
- Original conceptual and restructured ER diagrams recovered.
- Historical triggers preserved separately.

The complete original report is not distributed because
it contains student identifiers and contact information.

## Historical trigger issues

### almenoUnSentiero

- Reference to a nonexistent column: identificativoPercorso.
- Inverted validation condition.
- Immediate validation incompatible with inserting a route
  and its trail associations in the same transaction.

### check_valutazione

- Validation based on the excursion start date rather
  than the completion date.

### check_totalePagamento

- Missing explicit zero-participant protection.
- Monetary rounding not handled explicitly.

## December 2026 revision

The revised implementation is available in
sql/06-triggers-improved.sql.

Changes include:

- Correct route identifier and validation logic.
- Deferred constraint triggers for route composition.
- Validation after trail association removal or update.
- Rating validation based on the excursion end date.
- Explicit division-by-zero protection.
- Explicit monetary rounding to two decimal places.

The historical implementation remains available in
sql/05-triggers-original.sql.

## Verified execution

Testing environment:

- PostgreSQL 15 (postgres:15-alpine).
- Docker Desktop on Windows.
- Dedicated isolated database container.

Results:

| Verification | Result |
|---|---|
| Relational tables | 19/19 created |
| Database population | Passed |
| Original SQL queries | 5/5 executed |
| View creation and execution | Passed |
| Historical trigger creation | 3/3 |
| Revised trigger installation | 4/4 |
| Functional tests | 6/6 passed |
| Existing participation payments | 17/17 consistent |
| Existing routes without trails | 0 |

## Functional tests

| Test | Expected behavior | Result |
|---|---|---|
| Route without trails | Rejected | Passed |
| Route with a trail | Accepted | Passed |
| Premature rating | Rejected | Passed |
| Rating after completion | Accepted | Passed |
| Incorrect payment | Rejected | Passed |
| Correct payment | Accepted | Passed |

The test transactions are available in sql/07-tests.sql.
Negative tests intentionally raise exceptions.
Test changes are not persisted.

## Remaining limitations

- The additional SQL file referenced in the original
  report was not recovered.
- Several historical queries join excursion editions
  using CodiceEscursione alone despite a composite key.
- The cheapest-transport query computes the global
  minimum over all vehicles.
- The expired-card query checks renewal date rather
  than expiration date.
- servizio.Ditta lacks a foreign key in the original DDL.
- Some business constraints require additional validation.
- Direct updates to payments or excursion details may
  bypass participation-trigger validation.
- Concurrent transactions and all possible deletion
  scenarios have not been comprehensively tested.
- The conceptual model is richer than the recovered
  relational implementation.
- Date-dependent results may differ from the 2024 results.

These limitations are retained and documented rather
than silently changing the historical implementation.

Successful execution does not constitute comprehensive
semantic verification of every original query or
business constraint.

## Note sul recupero

Il progetto originale del 2023/2024 e la revisione del
dicembre 2026 sono mantenuti distinti.

Gli script recuperati sono stati eseguiti con successo
su PostgreSQL 15. I sei test funzionali dei trigger
revisionati hanno restituito i risultati attesi.

La revisione non costituisce una riprogettazione
completa del database.

I dati identificativi sono stati sostituiti con dati
sintetici e il PDF originale non viene distribuito.

Il progetto ha finalita didattiche. Prima della
pubblicazione occorre il consenso del gruppo.

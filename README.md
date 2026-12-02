# Excursions — Relational Database System

![PostgreSQL](https://img.shields.io/badge/PostgreSQL-15-4169E1) ![SQL](https://img.shields.io/badge/SQL-PL%2FpgSQL-336791) ![Docker](https://img.shields.io/badge/Docker-Tested-2496ED) ![Tests](https://img.shields.io/badge/Functional%20tests-13%2F13-brightgreen)

[English](#english) | [Italiano](#italiano)

## English

University of Salerno · BSc Computer Engineering · Database Systems · 2023/2024 · Assignment A36, Group 40 (A–H).

### Overview

A relational database for managing a hiking association: memberships, recurring excursions, routes and trails, participation, ratings, payments, transport companies and vehicles. The project covers requirements analysis, conceptual E-R modeling, logical design, workload and redundancy analysis, normalization, and SQL implementation.

### Features

- 19 relational tables with primary keys, foreign keys and integrity constraints.
- Five analytical SQL queries using joins, aggregation, subqueries and set operations.
- A view for average excursion ratings, including tied highest-rated excursions.
- PL/pgSQL triggers for route composition, ratings, payments, participant counts, classifications and transport availability.
- Synthetic demonstration data and a reproducible functional test suite.

### Team and contributions

- **Sara Fortunato** — team coordinator; conceptual design, E-R design patterns, normalization, SQL queries and initialization trigger (WP1 and WP3).
- **Francesco Pio Gargiulo** — database creation and population, business rules, views and associated triggers (WP2 and WP4).
- Requirements analysis (WP0) was shared.

### Database design

[Conceptual E-R model](img/conceptual-er.png) · [Restructured E-R model](img/restructured-er.png) · [Academic project report (Italian)](docs/project-report.pdf)

![Restructured E-R model](img/restructured-er.png)

### Repository structure

| File | Purpose |
|---|---|
| `sql/01-schema.sql` | Relational schema and constraints |
| `sql/02-seed.sql` | Synthetic sample data |
| `sql/03-queries.sql` | Five analytical queries |
| `sql/04-view.sql` | Ratings view and associated query |
| `sql/05-triggers.sql` | Business-rule triggers |
| `sql/06-tests.sql` | Automated functional tests |
| `img/` | E-R diagrams |
| `docs/project-report.pdf` | Original academic report with identifying data removed |

### Run with Docker

Run from the repository root with Docker running. Use a fresh, dedicated container and database: the schema script includes DROP TABLE statements. The password below is for local demonstration only; no host port is published.

```sh
docker run --name excursions-demo -e POSTGRES_PASSWORD=local_demo_only -e POSTGRES_DB=excursions -d postgres:15-alpine
docker exec excursions-demo pg_isready -U postgres -d excursions
```

Once PostgreSQL reports `accepting connections`, run:

```sh
docker cp ./sql excursions-demo:/sql
docker exec excursions-demo psql -U postgres -d excursions -v ON_ERROR_STOP=1 -f /sql/01-schema.sql
docker exec excursions-demo psql -U postgres -d excursions -v ON_ERROR_STOP=1 -f /sql/02-seed.sql
docker exec excursions-demo psql -U postgres -d excursions -v ON_ERROR_STOP=1 -f /sql/03-queries.sql
docker exec excursions-demo psql -U postgres -d excursions -v ON_ERROR_STOP=1 -f /sql/04-view.sql
docker exec excursions-demo psql -U postgres -d excursions -v ON_ERROR_STOP=1 -f /sql/05-triggers.sql
docker exec excursions-demo psql -U postgres -d excursions -v ON_ERROR_STOP=1 -f /sql/06-tests.sql
```

Expected final test message: `ALL 13 TESTS PASSED`. Test changes are rolled back. Date-dependent results can vary over time.

### Validation

Verified on PostgreSQL 15 using Docker in December 2026: 19 tables created, sample data loaded, five queries executed, one view created and queried, 16 triggers installed, and all 13 functional tests passed. The tests cover valid and invalid routes, ratings and payments, participant counts, category consistency, transport availability, negative payments, capacity and excursion date changes.

The project was developed in 2023/2024 and revised in December 2026. The PDF documents the original academic design; the SQL scripts are the updated executable implementation. The conceptual model is broader than the implemented schema. This is an academic demonstration; concurrency and all possible database operations have not been comprehensively tested.

---

## Italiano

Università degli Studi di Salerno · Ingegneria Informatica · Basi di Dati · a.a. 2023/2024 · Traccia A36, gruppo 40 (A–H).

### Panoramica

Base di dati relazionale per la gestione di un’associazione escursionistica: soci, tessere, edizioni delle escursioni, percorsi, sentieri, partecipazioni, valutazioni, pagamenti, ditte e mezzi di trasporto. Il progetto comprende analisi dei requisiti, progettazione concettuale E-R e logica, analisi del carico operativo e delle ridondanze, normalizzazione e implementazione SQL.

### Funzionalità

- 19 tabelle relazionali con chiavi primarie, esterne e vincoli di integrità.
- Cinque query analitiche con join, aggregazioni, sottoquery e operazioni insiemistiche.
- Vista per le valutazioni medie e individuazione delle escursioni più apprezzate, anche a pari merito.
- Trigger PL/pgSQL per percorsi, valutazioni, pagamenti, conteggio dei partecipanti, classificazioni e disponibilità dei mezzi.
- Dati sintetici e suite di test funzionali riproducibili.

### Autori e contributi

- **Sara Fortunato** — responsabile del gruppo; progettazione concettuale, design pattern E-R, normalizzazione, query SQL e trigger di inizializzazione (WP1 e WP3).
- **Francesco Pio Gargiulo** — creazione e popolamento del database, regole aziendali, viste e relativi trigger (WP2 e WP4).
- Analisi delle specifiche (WP0) condivisa.

### Documentazione

[Schema E-R concettuale](img/conceptual-er.png) · [Schema E-R ristrutturato](img/restructured-er.png) · [Relazione accademica](docs/project-report.pdf)

### Esecuzione e test

Per avviare il progetto con PostgreSQL 15 e Docker, seguire i comandi della sezione inglese. Utilizzare esclusivamente un database dedicato, poiché lo script dello schema contiene istruzioni DROP TABLE.

La verifica effettuata nel dicembre 2026 ha confermato la creazione delle 19 tabelle, il popolamento dei dati, l'esecuzione delle cinque query, la creazione e interrogazione della vista, l'installazione di 16 trigger e il superamento di tutti i 13 test funzionali. Le modifiche introdotte durante i test vengono annullate.

Il progetto è stato sviluppato nel 2023/2024 e revisionato nel dicembre 2026. La relazione PDF documenta il lavoro accademico originale, mentre gli script SQL costituiscono l'implementazione aggiornata. Il modello concettuale è più ampio dello schema implementato. Il progetto ha finalità didattiche: non è stata effettuata una validazione esaustiva delle operazioni concorrenti o di tutti i possibili scenari d'uso.

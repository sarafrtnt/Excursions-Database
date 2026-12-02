# Excursions — Relational Database System

![SQL](https://img.shields.io/badge/SQL-Relational%20Database-336791)
![PostgreSQL](https://img.shields.io/badge/PostgreSQL-15-4169E1)
![PL/pgSQL](https://img.shields.io/badge/PL%2FpgSQL-Triggers-blue)
![Docker](https://img.shields.io/badge/Docker-Tested-2496ED)
![Tests](https://img.shields.io/badge/Functional%20Tests-6%2F6-brightgreen)
![Academic Project](https://img.shields.io/badge/Academic%20Project-2023%2F2024-lightgrey)

[English](#english) | [Italiano](#italiano)

## English

### Academic context

- **University:** University of Salerno
- **Degree:** Computer Engineering
- **Course:** Database Systems
- **Academic year:** 2023/2024
- **Assignment:** A36 - Excursions
- **Team:** Group 40 (A-H)

### Overview

Excursions is a relational database designed to support
the management of a hiking association.

The original assignment required a database capable of
managing members, membership categories, recurring
excursions, routes, trails, experts, occasional
participants, payments and transport services.

The project follows the complete relational database
design lifecycle, from requirements analysis to SQL
implementation and business-rule validation.

The recovered SQL implementation covers a subset of
the original conceptual model.

### Main implemented features

- Member and membership card management.
- Membership renewals and payments.
- Recurring excursion editions.
- Routes and trail composition.
- Member participation and ratings.
- Registration of occasional participants.
- Transport companies and vehicles.
- Transport service management.
- Cost and participation analysis.
- Business-rule validation through database triggers.

### Technologies and methodologies

- SQL
- PostgreSQL
- PL/pgSQL
- Docker
- Entity-Relationship modeling
- Conceptual and logical database design
- Database normalization
- Workload and redundancy analysis
- Referential integrity
- Views and constraint triggers
- Functional database testing

### Authors and responsibilities

**Sara Fortunato**

- Team coordinator.
- WP1: conceptual database design.
- Conceptual design patterns and E-R modeling.
- Initialization trigger.
- WP3: normalization and SQL queries.

**Francesco Pio Gargiulo**

- WP2: database creation and population.
- WP4: business rules, views and related triggers.

Requirements analysis (WP0) was shared.

### Database design

The conceptual model applies several design patterns:

- Historical relationships.
- Attribute reification.
- Instance-of.
- Part-of.

The original design also includes data dictionaries,
business constraints, workload estimation, redundancy
analysis and logical restructuring.

#### Conceptual E-R model

![Conceptual E-R model](img/conceptual-er.png)

#### Restructured E-R model

![Restructured E-R model](img/restructured-er.png)

### Repository structure

| File | Description |
|---|---|
| `sql/01-schema.sql` | 19 relational tables and integrity constraints |
| `sql/02-seed.sql` | Anonymized sample data |
| `sql/03-queries.sql` | Five original SQL queries |
| `sql/04-view.sql` | Average-rating view and related query |
| `sql/05-triggers-original.sql` | Historical 2024 triggers |
| `sql/06-triggers-improved.sql` | Revised 2026 triggers |
| `sql/07-tests.sql` | Six functional test cases |
| `img/` | Original E-R diagrams |
| `docs/recovery-notes.md` | Historical recovery notes |

### Run locally with Docker

Docker must be installed and running.

Use a dedicated database, as the schema script contains
destructive DROP TABLE statements.

From the repository root:

```sh
docker run --name excursions-db -e POSTGRES_USER=postgres -e POSTGRES_PASSWORD=excursions_demo -e POSTGRES_DB=excursions -d postgres:15-alpine

docker exec excursions-db pg_isready -U postgres -d excursions

docker cp ./sql excursions-db:/sql
```

Once PostgreSQL is ready:

```sh
docker exec excursions-db psql -U postgres -d excursions -v ON_ERROR_STOP=1 -f /sql/01-schema.sql

docker exec excursions-db psql -U postgres -d excursions -v ON_ERROR_STOP=1 -f /sql/02-seed.sql

docker exec excursions-db psql -U postgres -d excursions -v ON_ERROR_STOP=1 -f /sql/03-queries.sql

docker exec excursions-db psql -U postgres -d excursions -v ON_ERROR_STOP=1 -f /sql/04-view.sql

docker exec excursions-db psql -U postgres -d excursions -v ON_ERROR_STOP=1 -f /sql/06-triggers-improved.sql
```

The historical trigger script is preserved for reference
and is not part of the standard execution procedure.

The password above is intended exclusively for local
demonstration. No host port is published.

### Validation and testing

The recovered project was tested in December 2026
using PostgreSQL 15 in an isolated Docker container.

| Validation | Result |
|---|---|
| Relational tables created | 19/19 |
| Database population | Passed |
| SQL queries executed | 5/5 |
| View creation and execution | Passed |
| Historical trigger creation | 3/3 |
| Revised trigger installation | 4/4 |
| Functional tests | 6/6 |
| Existing participation payments | 17/17 consistent |
| Existing routes without trails | 0 |

#### Functional tests

| Test case | Expected behavior | Result |
|---|---|---|
| Route without trails | Rejected | Passed |
| Route with a trail | Accepted | Passed |
| Premature rating | Rejected | Passed |
| Rating after excursion completion | Accepted | Passed |
| Incorrect participation payment | Rejected | Passed |
| Correct participation payment | Accepted | Passed |

The tests are preserved in `sql/07-tests.sql`.

Execute each transaction separately. Negative tests
intentionally raise exceptions, while positive tests
complete successfully. Test changes are rolled back.

### Historical recovery and revision

The original SQL implementation was recovered from
the 2023/2024 project report rather than a database dump.

The original SQL identifiers remain in Italian.
Potentially identifying sample data was replaced
with synthetic placeholders.

The December 2026 revision addresses several issues
identified in the historical triggers:

- Incorrect route-validation logic and column reference.
- Immediate validation replaced with deferred checks.
- Trail association removal checks.
- Rating validation based on excursion completion.
- Division-by-zero prevention in payment validation.
- Explicit monetary rounding.

The original implementation remains available
for historical reference.

### Known limitations

This is an academic project, not a production-ready
database system.

The recovered relational schema does not implement
every feature described in the original conceptual model.

The revised triggers do not enforce every business
constraint across all possible database operations.
Direct updates to payments or excursion details may
require additional cross-table validation.

Ratings are permitted from the day after an excursion
ends because the schema uses DATE rather than timestamp
attributes.

Date-dependent query results may differ from the
original 2024 results.

See [recovery notes](docs/recovery-notes.md) for
additional historical context.

---

## Italiano

### Contesto accademico

- **Universita:** Universita degli Studi di Salerno
- **Corso di laurea:** Ingegneria Informatica
- **Insegnamento:** Basi di Dati
- **Anno accademico:** 2023/2024
- **Traccia:** A36 - Excursions
- **Gruppo:** 40 (A-H)

### Panoramica

Excursions e una base di dati relazionale progettata
per supportare la gestione di un'associazione
dedicata alle escursioni.

La traccia originale prevedeva la gestione dei soci,
delle categorie di appartenenza, delle escursioni,
dei percorsi, dei sentieri, degli esperti, dei
partecipanti occasionali, dei pagamenti e dei servizi
di trasporto.

Il progetto segue l'intero ciclo di progettazione
di una base di dati relazionale, dall'analisi dei
requisiti all'implementazione SQL e alla verifica
dei vincoli aziendali.

L'implementazione SQL recuperata copre un sottoinsieme
del modello concettuale originale.

### Funzionalita implementate

- Gestione dei soci e delle tessere.
- Gestione dei rinnovi e dei pagamenti.
- Gestione delle edizioni delle escursioni.
- Gestione dei percorsi e dei sentieri.
- Partecipazioni e valutazioni dei soci.
- Registrazione dei partecipanti occasionali.
- Gestione delle ditte e dei mezzi di trasporto.
- Gestione dei servizi di trasporto.
- Analisi dei costi e delle partecipazioni.
- Controllo dei vincoli aziendali mediante trigger.

### Autori e responsabilita

**Sara Fortunato**

- Responsabile del gruppo.
- WP1: progettazione concettuale.
- Design pattern e modellazione E-R.
- Trigger di inizializzazione.
- WP3: normalizzazione e query SQL.

**Francesco Pio Gargiulo**

- WP2: creazione e popolamento del database.
- WP4: regole aziendali, viste e relativi trigger.

L'analisi delle specifiche (WP0) e stata condivisa.

### Progettazione

Il modello concettuale applica i pattern di
storicizzazione, reificazione, instance-of e part-of.

La progettazione comprende inoltre dizionari dei dati,
vincoli aziendali, analisi del carico operativo,
analisi delle ridondanze e ristrutturazione logica.

- [Schema E-R concettuale](img/conceptual-er.png)
- [Schema E-R ristrutturato](img/restructured-er.png)

### Installazione ed esecuzione

Il progetto utilizza PostgreSQL 15 e PL/pgSQL.

Per riprodurre l'ambiente di test con Docker,
seguire le istruzioni della sezione inglese.

Utilizzare sempre una base di dati dedicata:
lo script di creazione contiene istruzioni DROP TABLE.

### Validazione e test

Il progetto recuperato e stato verificato nel
dicembre 2026 utilizzando PostgreSQL 15 in un
container Docker isolato.

| Verifica | Risultato |
|---|---|
| Tabelle create | 19/19 |
| Popolamento del database | Superato |
| Query SQL eseguite | 5/5 |
| Creazione e interrogazione della vista | Superato |
| Creazione dei trigger originali | 3/3 |
| Installazione dei trigger revisionati | 4/4 |
| Test funzionali | 6/6 |
| Pagamenti esistenti coerenti | 17/17 |
| Percorsi esistenti senza sentieri | 0 |

I sei test funzionali verificano l'accettazione
e il rifiuto di percorsi, valutazioni e pagamenti
in base ai relativi vincoli.

I test sono conservati nel file `sql/07-tests.sql`.

Ogni transazione deve essere eseguita separatamente.
I test negativi generano intenzionalmente eccezioni
e le modifiche di test non vengono conservate.

### Recupero e revisione

Il codice SQL e stato recuperato dalla relazione
originale dell'anno accademico 2023/2024.

I dati potenzialmente identificativi sono stati
sostituiti con dati sintetici.

La revisione del dicembre 2026 corregge alcuni
problemi individuati nei trigger originali:

- Correzione del controllo sui percorsi.
- Introduzione dei constraint trigger differiti.
- Controllo della rimozione dei sentieri.
- Verifica delle valutazioni rispetto alla data di fine.
- Prevenzione della divisione per zero.
- Arrotondamento esplicito degli importi monetari.

Il codice originale e conservato separatamente.

### Limitazioni

Il progetto ha finalita didattiche e non costituisce
un sistema destinato alla produzione.

Lo schema relazionale recuperato non implementa tutte
le funzionalita previste dal modello concettuale.

I trigger revisionati non verificano ogni vincolo
aziendale per tutte le possibili operazioni.
Le modifiche dirette ai pagamenti o alle edizioni
delle escursioni possono richiedere ulteriori controlli.

Le valutazioni sono consentite dal giorno successivo
alla conclusione dell'escursione, poiche lo schema
utilizza attributi DATE.

Ulteriori informazioni sono disponibili nelle
[note di recupero](docs/recovery-notes.md).

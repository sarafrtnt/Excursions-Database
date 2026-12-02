-- Functional tests - December 2026.
-- Run after 06-triggers-improved.sql.
-- Negative tests intentionally raise exceptions.
-- Execute each transaction separately.

-- TEST 1: Invalid route - expected error.
BEGIN;
INSERT INTO percorso VALUES
(99999, 'Test route', 10, 'Start', 'End', 2, 100, 4);
SET CONSTRAINTS ALL IMMEDIATE;
ROLLBACK;

-- TEST 2: Valid route - expected success.
BEGIN;
INSERT INTO percorso VALUES
(99999, 'Test route', 10, 'Start', 'End', 2, 100, 4);
INSERT INTO composizione (sentiero, percorso)
SELECT MIN(codicesentiero), 99999 FROM sentiero;
SET CONSTRAINTS ALL IMMEDIATE;
ROLLBACK;

-- TEST 3: Premature rating - expected error.
BEGIN;
UPDATE edizioneescursione
SET datafine = CURRENT_DATE + 1
WHERE edizione = 50;
UPDATE partecipazione
SET valutazione = 8
WHERE edizioneescursione = 50 AND socio = 1;
ROLLBACK;

-- TEST 4: Valid rating - expected success.
BEGIN;
UPDATE edizioneescursione
SET datafine = CURRENT_DATE - 1
WHERE edizione = 50;
UPDATE partecipazione
SET valutazione = 8
WHERE edizioneescursione = 50 AND socio = 1;
ROLLBACK;

-- TEST 5: Incorrect payment - expected error.
BEGIN;
UPDATE pagamento
SET importo = 10
WHERE codicepagamento = (
    SELECT pagamento FROM partecipazione
    WHERE edizioneescursione = 50 AND socio = 1
);
UPDATE partecipazione
SET pagamento = pagamento
WHERE edizioneescursione = 50 AND socio = 1;
ROLLBACK;

-- TEST 6: Correct payment - expected success.
BEGIN;
UPDATE partecipazione
SET pagamento = pagamento
WHERE edizioneescursione = 50 AND socio = 1;
ROLLBACK;

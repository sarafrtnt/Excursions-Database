-- Revised triggers - December 2026.
-- Original implementation preserved in 05-triggers-original.sql.

BEGIN;

DROP TRIGGER IF EXISTS check_almenoUnSentiero ON percorso;
DROP TRIGGER IF EXISTS trg_check_percorso ON percorso;
DROP TRIGGER IF EXISTS trg_check_composizione ON composizione;
DROP TRIGGER IF EXISTS trg_check_valutazione ON partecipazione;
DROP TRIGGER IF EXISTS trg_check_totalePagamento ON partecipazione;

-- 1. Every route must contain at least one trail.

CREATE OR REPLACE FUNCTION almenoUnSentiero()
RETURNS TRIGGER AS $$
BEGIN
    IF EXISTS (
        SELECT 1
        FROM percorso p
        WHERE NOT EXISTS (
            SELECT 1
            FROM composizione c
            WHERE c.percorso = p.CodicePercorso
        )
    ) THEN
        RAISE EXCEPTION
            'Every route must contain at least one trail';
    END IF;

    RETURN NULL;
END;
$$ LANGUAGE plpgsql;

CREATE CONSTRAINT TRIGGER trg_check_percorso
AFTER INSERT OR UPDATE ON percorso
DEFERRABLE INITIALLY DEFERRED
FOR EACH ROW
EXECUTE FUNCTION almenoUnSentiero();

CREATE CONSTRAINT TRIGGER trg_check_composizione
AFTER DELETE OR UPDATE ON composizione
DEFERRABLE INITIALLY DEFERRED
FOR EACH ROW
EXECUTE FUNCTION almenoUnSentiero();

-- 2. Ratings are allowed only after the excursion ends.

CREATE OR REPLACE FUNCTION check_valutazione()
RETURNS TRIGGER AS $$
BEGIN
    IF NEW.valutazione IS NOT NULL AND EXISTS (
        SELECT 1
        FROM edizioneEscursione
        WHERE edizione = NEW.edizioneEscursione
          AND dataFine >= CURRENT_DATE
    ) THEN
        RAISE EXCEPTION
            'Ratings are allowed only after the excursion ends';
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_check_valutazione
BEFORE INSERT OR UPDATE ON partecipazione
FOR EACH ROW
EXECUTE FUNCTION check_valutazione();

-- 3. Members pay 50 percent of the individual cost.

CREATE OR REPLACE FUNCTION check_totalePagamento()
RETURNS TRIGGER AS $$
DECLARE
    totale NUMERIC;
    partecipanti INTEGER;
    importo NUMERIC;
    importo_atteso NUMERIC;
BEGIN
    SELECT costoTotale, numSocio + numNonSocio
    INTO STRICT totale, partecipanti
    FROM edizioneEscursione
    WHERE edizione = NEW.edizioneEscursione;

    IF partecipanti <= 0 THEN
        RAISE EXCEPTION
            'The number of participants must be positive';
    END IF;

    SELECT p.importo
    INTO STRICT importo
    FROM pagamento p
    WHERE codicePagamento = NEW.pagamento;

    importo_atteso :=
        ROUND(totale / partecipanti * 0.5, 2);

    IF importo <> importo_atteso THEN
        RAISE EXCEPTION
            'Incorrect payment: expected %, received %',
            importo_atteso, importo;
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_check_totalePagamento
BEFORE INSERT OR UPDATE ON partecipazione
FOR EACH ROW
EXECUTE FUNCTION check_totalePagamento();

COMMIT;

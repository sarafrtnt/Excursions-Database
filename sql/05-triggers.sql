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

-- Cross-table business rules

CREATE OR REPLACE FUNCTION check_database_integrity()
RETURNS TRIGGER AS $$
BEGIN

    -- Participant counts must match actual records.
    IF EXISTS (
        SELECT 1
        FROM edizioneEscursione e
        WHERE e.numSocio <> (
            SELECT COUNT(*)
            FROM partecipazione p
            WHERE p.edizioneEscursione = e.edizione
        )
        OR e.numNonSocio <> (
            SELECT COUNT(*)
            FROM registrazione r
            WHERE r.edizioneEscursione = e.edizione
        )
    ) THEN
        RAISE EXCEPTION 'Inconsistent participant counts';
    END IF;

    -- Each hiker must belong to exactly one category.
    IF EXISTS (
        SELECT 1
        FROM escursionista e
        WHERE (
            EXISTS (
                SELECT 1 FROM socio s
                WHERE s.escursionista = e.codiceID
            )
        ) = (
            EXISTS (
                SELECT 1 FROM nonSocio n
                WHERE n.escursionista = e.codiceID
            )
        )
    ) THEN
        RAISE EXCEPTION 'Invalid hiker classification';
    END IF;

    -- Each edition must be open or exclusive.
    IF EXISTS (
        SELECT 1
        FROM edizioneEscursione e
        WHERE (
            EXISTS (
                SELECT 1 FROM escursioneAperta a
                WHERE a.edizioneEscursione = e.edizione
            )
        ) = (
            EXISTS (
                SELECT 1 FROM escursioneEsclusiva x
                WHERE x.edizioneEscursione = e.edizione
            )
        )
    ) THEN
        RAISE EXCEPTION 'Invalid excursion classification';
    END IF;

    -- Vehicles must be available from the assigned company.
    IF EXISTS (
        SELECT 1
        FROM utilizzo u
        LEFT JOIN servizio s
            ON s.edizione = u.edizioneEscursione
        LEFT JOIN disponibilita d
            ON d.ditta = s.ditta
            AND d.mezzoTrasporto = u.mezzoTrasporto
        WHERE d.ditta IS NULL
    ) THEN
        RAISE EXCEPTION 'Vehicle unavailable from assigned company';
    END IF;

    -- Participation payments must remain consistent.
    IF EXISTS (
        SELECT 1
        FROM partecipazione p
        JOIN pagamento pg
            ON pg.codicePagamento = p.pagamento
        JOIN edizioneEscursione e
            ON e.edizione = p.edizioneEscursione
        WHERE e.numSocio + e.numNonSocio <= 0
        OR pg.importo IS DISTINCT FROM ROUND(
            e.costoTotale /
            NULLIF(e.numSocio + e.numNonSocio, 0)
            * 0.5, 2
        )
    ) THEN
        RAISE EXCEPTION 'Inconsistent participation payment';
    END IF;

    -- Ratings are allowed only after completion.
    IF EXISTS (
        SELECT 1
        FROM partecipazione p
        JOIN edizioneEscursione e
            ON e.edizione = p.edizioneEscursione
        WHERE p.valutazione IS NOT NULL
            AND e.dataFine >= CURRENT_DATE
    ) THEN
        RAISE EXCEPTION 'Rating before excursion completion';
    END IF;

    RETURN NULL;

END;
$$ LANGUAGE plpgsql;


-- Install deferred constraint triggers on relevant tables.

DO $$
DECLARE
    table_name TEXT;
BEGIN
    FOREACH table_name IN ARRAY ARRAY[
        'escursionista',
        'socio',
        'nonsocio',
        'edizioneescursione',
        'escursioneaperta',
        'escursioneesclusiva',
        'partecipazione',
        'registrazione',
        'utilizzo',
        'servizio',
        'disponibilita',
        'pagamento'
    ]
    LOOP
        EXECUTE format(
            'DROP TRIGGER IF EXISTS trg_integrity ON %I',
            table_name
        );

        EXECUTE format(
            'CREATE CONSTRAINT TRIGGER trg_integrity
             AFTER INSERT OR UPDATE OR DELETE ON %I
             DEFERRABLE INITIALLY DEFERRED
             FOR EACH ROW
             EXECUTE FUNCTION check_database_integrity()',
            table_name
        );
    END LOOP;
END;
$$;


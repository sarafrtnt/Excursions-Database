-- Automated database integrity tests.
-- Run after schema, seed data and triggers.
-- All test changes are rolled back.

BEGIN;

DO $$
BEGIN

    -- TEST 1: Route without trails.
    BEGIN
        INSERT INTO percorso VALUES
        (99999, 'Test route', 10, 'Start', 'End', 2, 100, 4);

        SET CONSTRAINTS ALL IMMEDIATE;

        RAISE EXCEPTION 'TEST FAILED: invalid route accepted';
    EXCEPTION
        WHEN raise_exception THEN
            IF SQLERRM <> 'Every route must contain at least one trail' THEN
                RAISE;
            END IF;
    END;

    RAISE NOTICE 'PASS 01 - Invalid route rejected';


    -- TEST 2: Valid route.
    SET CONSTRAINTS ALL DEFERRED;

    INSERT INTO percorso VALUES
    (99999, 'Test route', 10, 'Start', 'End', 2, 100, 4);

    INSERT INTO composizione (sentiero, percorso)
    SELECT MIN(codicesentiero), 99999 FROM sentiero;

    SET CONSTRAINTS ALL IMMEDIATE;

    RAISE NOTICE 'PASS 02 - Valid route accepted';


    -- TEST 3: Premature rating.
    BEGIN
        SET CONSTRAINTS ALL DEFERRED;

        UPDATE edizioneescursione
        SET datafine = CURRENT_DATE + 1
        WHERE edizione = 50;

        UPDATE partecipazione
        SET valutazione = 8
        WHERE edizioneescursione = 50 AND socio = 1;

        RAISE EXCEPTION 'TEST FAILED: premature rating accepted';
    EXCEPTION
        WHEN raise_exception THEN
            IF SQLERRM <> 'Ratings are allowed only after the excursion ends' THEN
                RAISE;
            END IF;
    END;

    RAISE NOTICE 'PASS 03 - Premature rating rejected';


    -- TEST 4: Valid rating.
    SET CONSTRAINTS ALL DEFERRED;

    UPDATE partecipazione
    SET valutazione = 8
    WHERE edizioneescursione = 50 AND socio = 1;

    SET CONSTRAINTS ALL IMMEDIATE;

    RAISE NOTICE 'PASS 04 - Valid rating accepted';


    -- TEST 5: Incorrect payment.
    BEGIN
        SET CONSTRAINTS ALL DEFERRED;

        UPDATE pagamento
        SET importo = 10
        WHERE codicepagamento = (
            SELECT pagamento
            FROM partecipazione
            WHERE edizioneescursione = 50 AND socio = 1
        );

        SET CONSTRAINTS ALL IMMEDIATE;

        RAISE EXCEPTION 'TEST FAILED: incorrect payment accepted';
    EXCEPTION
        WHEN raise_exception THEN
            IF SQLERRM <> 'Inconsistent participation payment' THEN
                RAISE;
            END IF;
    END;

    RAISE NOTICE 'PASS 05 - Incorrect payment rejected';


    -- TEST 6: Correct payment.
    SET CONSTRAINTS ALL DEFERRED;

    UPDATE pagamento
    SET importo = 25
    WHERE codicepagamento = (
        SELECT pagamento
        FROM partecipazione
        WHERE edizioneescursione = 50 AND socio = 1
    );

    SET CONSTRAINTS ALL IMMEDIATE;

    RAISE NOTICE 'PASS 06 - Correct payment accepted';


    -- TEST 7: Inconsistent participant counts.
    BEGIN
        SET CONSTRAINTS ALL DEFERRED;

        UPDATE edizioneescursione
        SET numsocio = numsocio + 1
        WHERE edizione = 50;

        SET CONSTRAINTS ALL IMMEDIATE;

        RAISE EXCEPTION 'TEST FAILED: invalid participant count accepted';
    EXCEPTION
        WHEN raise_exception THEN
            IF SQLERRM <> 'Inconsistent participant counts' THEN
                RAISE;
            END IF;
    END;

    RAISE NOTICE 'PASS 07 - Invalid participant count rejected';


    -- TEST 8: Invalid hiker classification.
    BEGIN
        SET CONSTRAINTS ALL DEFERRED;

        INSERT INTO nonsocio (escursionista) VALUES (1);

        SET CONSTRAINTS ALL IMMEDIATE;

        RAISE EXCEPTION 'TEST FAILED: invalid hiker classification accepted';
    EXCEPTION
        WHEN raise_exception THEN
            IF SQLERRM <> 'Invalid hiker classification' THEN
                RAISE;
            END IF;
    END;

    RAISE NOTICE 'PASS 08 - Invalid hiker classification rejected';


    -- TEST 9: Invalid excursion classification.
    BEGIN
        SET CONSTRAINTS ALL DEFERRED;

        INSERT INTO escursioneesclusiva VALUES (50);

        SET CONSTRAINTS ALL IMMEDIATE;

        RAISE EXCEPTION 'TEST FAILED: invalid excursion classification accepted';
    EXCEPTION
        WHEN raise_exception THEN
            IF SQLERRM <> 'Invalid excursion classification' THEN
                RAISE;
            END IF;
    END;

    RAISE NOTICE 'PASS 09 - Invalid excursion classification rejected';


    -- TEST 10: Vehicle unavailable from assigned company.
    BEGIN
        SET CONSTRAINTS ALL DEFERRED;

        DELETE FROM disponibilita
        WHERE (ditta, mezzotrasporto) IN (
            SELECT s.ditta, u.mezzotrasporto
            FROM servizio s
            JOIN utilizzo u
                ON u.edizioneescursione = s.edizione
            LIMIT 1
        );

        SET CONSTRAINTS ALL IMMEDIATE;

        RAISE EXCEPTION 'TEST FAILED: unavailable vehicle accepted';
    EXCEPTION
        WHEN raise_exception THEN
            IF SQLERRM <> 'Vehicle unavailable from assigned company' THEN
                RAISE;
            END IF;
    END;

    RAISE NOTICE 'PASS 10 - Unavailable vehicle rejected';


    -- TEST 11: Negative payment.
    BEGIN
        UPDATE pagamento
        SET importo = -10
        WHERE codicepagamento = (
            SELECT MIN(codicepagamento) FROM pagamento
        );

        RAISE EXCEPTION 'TEST FAILED: negative payment accepted';
    EXCEPTION
        WHEN check_violation THEN
            NULL;
    END;

    RAISE NOTICE 'PASS 11 - Negative payment rejected';


    -- TEST 12: Maximum capacity exceeded.
    BEGIN
        UPDATE edizioneescursione
        SET numpartecipantimax = 1
        WHERE edizione = 50;

        RAISE EXCEPTION 'TEST FAILED: invalid capacity accepted';
    EXCEPTION
        WHEN check_violation THEN
            NULL;
    END;

    RAISE NOTICE 'PASS 12 - Invalid capacity rejected';


    -- TEST 13: Direct modification of excursion dates.
    BEGIN
        SET CONSTRAINTS ALL DEFERRED;

        UPDATE edizioneescursione
        SET datafine = CURRENT_DATE + 1
        WHERE edizione = 50;

        SET CONSTRAINTS ALL IMMEDIATE;

        RAISE EXCEPTION 'TEST FAILED: inconsistent excursion date accepted';
    EXCEPTION
        WHEN raise_exception THEN
            IF SQLERRM <> 'Rating before excursion completion' THEN
                RAISE;
            END IF;
    END;

    RAISE NOTICE 'PASS 13 - Inconsistent excursion date rejected';

    RAISE NOTICE 'ALL 13 TESTS PASSED';

END;
$$;

ROLLBACK;

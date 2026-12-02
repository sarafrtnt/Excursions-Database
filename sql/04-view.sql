-- Average rating of completed excursions

DROP VIEW IF EXISTS MediaValutazioniEscursione;

CREATE VIEW MediaValutazioniEscursione AS
SELECT
    EE.codEscursione,
    EE.percorso,
    AVG(P.valutazione) AS media_valutazioni
FROM partecipazione P
JOIN edizioneEscursione EE
    ON EE.edizione = P.edizioneEscursione
WHERE EE.dataFine < CURRENT_DATE
    AND P.valutazione IS NOT NULL
GROUP BY EE.codEscursione, EE.percorso;


-- Excursions with the highest average rating

SELECT
    codEscursione,
    percorso,
    ROUND(media_valutazioni, 2) AS media_valutazioni
FROM MediaValutazioniEscursione
WHERE media_valutazioni = (
    SELECT MAX(media_valutazioni)
    FROM MediaValutazioniEscursione
)
ORDER BY codEscursione, percorso;

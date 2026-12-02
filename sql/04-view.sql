DROP VIEW IF EXISTS MediaValutazioniEscursione;
CREATE VIEW MediaValutazioniEscursione AS
SELECT
  EE.codEscursione,
  AVG(valutazione) AS media_valutazioni
FROM partecipazione P
JOIN edizioneEscursione EE ON EE.edizione = P.edizioneEscursione
GROUP BY EE.codEscursione;

SELECT
      codEscursione
   FROM MediaValutazioniEscursione
   WHERE media_valutazioni = (
      SELECT MAX(media_valutazioni)
      FROM MediaValutazioniEscursione
   );

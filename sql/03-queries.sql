-- Average member cost
SELECT EE.codEscursione, E.DescrizioneEscursione AS descrizione_escursione,
PS.DescrizionePercorso AS descrizione_Percorso, AVG(PG.importo) AS
Media_Prezzo_Partecipazione_Escursione_Soci
FROM partecipazione P
JOIN EdizioneEscursione EE ON EE.edizione = P.edizioneEscursione
       JOIN escursione E ON E.CodiceEscursione = EE.codEscursione
  JOIN pagamento PG ON PG.codicePagamento = P.pagamento
       JOIN percorso PS ON PS.CodicePercorso = EE.percorso
  GROUP BY EE.codEscursione, E.DescrizioneEscursione, PS.DescrizionePercorso
       ORDER BY Media_Prezzo_Partecipazione_Escursione_Soci, EE.codEscursione;

-- Cheapest transport
SELECT EE.codEscursione, E.DescrizioneEscursione, S.edizione, S.ditta, MT.targa,
MT.CostoMezzoTrasporto, D.recapitoTelefonico, D.Mail
FROM servizio S
JOIN edizioneEscursione EE ON S.edizione = EE.edizione
JOIN escursione E ON E.CodiceEscursione = EE.codEscursione
JOIN ditta D ON D.partitaIva = S.ditta
JOIN utilizzo U ON U.edizioneEscursione = EE.edizione

JOIN mezzoTrasporto MT ON MT.targa = U.mezzoTrasporto
WHERE MT.CostoMezzoTrasporto = (
   SELECT MIN(CostoMezzoTrasporto)
   FROM mezzoTrasporto
);

-- Past participation (UNION)
SELECT
  E.CodiceEscursione AS Escursione,
       E.titolo AS Titolo,
       EE.edizione As Edizione,
  S.tessera AS Tessera,
  Esc.Nome AS Nome,
  Esc.Cognome AS Cognome,
       P.socio AS Escursionista

FROM
  partecipazione P
JOIN socio S ON P.socio = S.escursionista
JOIN escursionista Esc ON P.socio = Esc.CodiceID
JOIN edizioneEscursione EE ON EE.edizione = P.edizioneEscursione
JOIN escursione E ON E.CodiceEscursione = EE.codEscursione
WHERE EE.dataInizio < CURRENT_DATE

UNION

SELECT
  E.CodiceEscursione AS Escursione,
       E.titolo AS Titolo,
       EE.edizione As Edizione,
  NULL AS Tessera,
  Esc.Nome AS Nome,
  Esc.Cognome AS Cognome,
       R.nonSocio AS Escursionista

FROM registrazione R
JOIN escursionista Esc ON R.nonSocio = Esc.CodiceID
JOIN edizioneEscursione EE ON EE.edizione = R.edizioneEscursione
JOIN escursione E ON E.CodiceEscursione = EE.codEscursione
WHERE EE.dataInizio < CURRENT_DATE

ORDER BY escursione, edizione;

-- Expired memberships
SELECT Esc.CF, S.tessera, T.dataRinnovo
   from socio S
   join escursionista Esc ON Esc.CodiceID = S.escursionista
   join tessera T ON S.tessera = T.numeroTessera
   WHERE T.dataRinnovo <= CURRENT_DATE;

-- Above-average ratings
SELECT Esc.cognome,Esc.nome, P.*
FROM partecipazione P
JOIN Socio S ON S.escursionista = P.socio
JOIN Escursionista Esc ON Esc.codiceID = S.escursionista
WHERE P.edizioneEscursione IN (
   SELECT EE.edizione
   FROM edizioneEscursione EE
   WHERE EE.dataInizio < CURRENT_DATE
)
AND P.valutazione > (
   SELECT AVG(P2.valutazione)
   FROM partecipazione P2
   WHERE P2.edizioneEscursione = P.edizioneEscursione
);

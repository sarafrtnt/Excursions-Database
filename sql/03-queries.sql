-- Q1: Average participation cost for members

SELECT
    EE.codEscursione,
    EE.percorso,
    E.DescrizioneEscursione AS descrizione_escursione,
    PS.DescrizionePercorso AS descrizione_percorso,
    ROUND(AVG(PG.importo), 2) AS media_prezzo
FROM partecipazione P
JOIN edizioneEscursione EE
    ON EE.edizione = P.edizioneEscursione
JOIN escursione E
    ON E.CodiceEscursione = EE.codEscursione
    AND E.percorso = EE.percorso
JOIN pagamento PG
    ON PG.codicePagamento = P.pagamento
JOIN percorso PS
    ON PS.CodicePercorso = EE.percorso
GROUP BY
    EE.codEscursione,
    EE.percorso,
    E.DescrizioneEscursione,
    PS.DescrizionePercorso
ORDER BY media_prezzo, EE.codEscursione, EE.percorso;


-- Q2: Cheapest transport among vehicles actually used

SELECT
    EE.codEscursione,
    E.DescrizioneEscursione,
    S.edizione,
    S.ditta,
    MT.targa,
    MT.CostoMezzoTrasporto,
    D.recapitoTelefonico,
    D.mail
FROM servizio S
JOIN edizioneEscursione EE
    ON S.edizione = EE.edizione
JOIN escursione E
    ON E.CodiceEscursione = EE.codEscursione
    AND E.percorso = EE.percorso
JOIN ditta D
    ON D.partitaIva = S.ditta
JOIN utilizzo U
    ON U.edizioneEscursione = EE.edizione
JOIN mezzoTrasporto MT
    ON MT.targa = U.mezzoTrasporto
JOIN disponibilita A
    ON A.ditta = S.ditta
    AND A.mezzoTrasporto = MT.targa
WHERE MT.CostoMezzoTrasporto = (
    SELECT MIN(M2.CostoMezzoTrasporto)
    FROM mezzoTrasporto M2
    JOIN utilizzo U2
        ON U2.mezzoTrasporto = M2.targa
    JOIN servizio S2
        ON S2.edizione = U2.edizioneEscursione
    JOIN disponibilita A2
        ON A2.ditta = S2.ditta
        AND A2.mezzoTrasporto = M2.targa
);


-- Q3: Past participation of members and non-members

SELECT
    E.CodiceEscursione AS escursione,
    E.titolo,
    EE.edizione,
    S.tessera,
    Esc.nome,
    Esc.cognome,
    P.socio AS escursionista
FROM partecipazione P
JOIN socio S
    ON P.socio = S.escursionista
JOIN escursionista Esc
    ON P.socio = Esc.CodiceID
JOIN edizioneEscursione EE
    ON EE.edizione = P.edizioneEscursione
JOIN escursione E
    ON E.CodiceEscursione = EE.codEscursione
    AND E.percorso = EE.percorso
WHERE EE.dataFine < CURRENT_DATE

UNION

SELECT
    E.CodiceEscursione AS escursione,
    E.titolo,
    EE.edizione,
    NULL AS tessera,
    Esc.nome,
    Esc.cognome,
    R.nonSocio AS escursionista
FROM registrazione R
JOIN escursionista Esc
    ON R.nonSocio = Esc.CodiceID
JOIN edizioneEscursione EE
    ON EE.edizione = R.edizioneEscursione
JOIN escursione E
    ON E.CodiceEscursione = EE.codEscursione
    AND E.percorso = EE.percorso
WHERE EE.dataFine < CURRENT_DATE

ORDER BY escursione, edizione, escursionista;


-- Q4: Members with expired membership cards

SELECT
    Esc.CF,
    S.tessera,
    T.dataScadenza,
    T.dataRinnovo
FROM socio S
JOIN escursionista Esc
    ON Esc.CodiceID = S.escursionista
JOIN tessera T
    ON S.tessera = T.numeroTessera
WHERE T.dataScadenza < CURRENT_DATE
ORDER BY T.dataScadenza;


-- Q5: Members with above-average ratings

SELECT
    Esc.cognome,
    Esc.nome,
    P.*
FROM partecipazione P
JOIN socio S
    ON S.escursionista = P.socio
JOIN escursionista Esc
    ON Esc.CodiceID = S.escursionista
JOIN edizioneEscursione EE
    ON EE.edizione = P.edizioneEscursione
WHERE EE.dataFine < CURRENT_DATE
    AND P.valutazione > (
        SELECT AVG(P2.valutazione)
        FROM partecipazione P2
        WHERE P2.edizioneEscursione = P.edizioneEscursione
    )
ORDER BY P.edizioneEscursione, P.socio;

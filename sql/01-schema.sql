-- Extracted from 2023/2024 project report; see docs/recovery-notes.md.
DROP TABLE IF EXISTS registrazione CASCADE;
DROP TABLE IF EXISTS utilizzo CASCADE;
DROP TABLE IF EXISTS edizioneEscursione CASCADE;
DROP TABLE IF EXISTS escursione CASCADE;
DROP TABLE IF EXISTS composizione CASCADE;
DROP TABLE IF EXISTS percorso CASCADE;
DROP TABLE IF EXISTS partecipazione CASCADE;
DROP TABLE IF EXISTS pagamento CASCADE;
DROP TABLE IF EXISTS socio CASCADE;
DROP TABLE IF EXISTS tessera CASCADE;
DROP TABLE IF EXISTS nonSocio CASCADE;
DROP TABLE IF EXISTS escursionista CASCADE;
DROP TABLE IF EXISTS escursioneAperta CASCADE;
DROP TABLE IF EXISTS escursioneEsclusiva CASCADE;
DROP TABLE IF EXISTS disponibilita CASCADE;
DROP TABLE IF EXISTS ditta CASCADE;
DROP TABLE IF EXISTS servizio CASCADE;
DROP TABLE IF EXISTS mezzoTrasporto CASCADE;
DROP TABLE IF EXISTS sentiero CASCADE;

CREATE TABLE escursionista (
  CF CHAR(16) NOT NULL,
  CodiceID INTEGER NOT NULL,
  Nome VARCHAR(50) NOT NULL,
  Cognome VARCHAR(50) NOT NULL,
  DataNascita DATE NOT NULL,
  CertificatoMedico VARCHAR(2) NOT NULL,
       Via VARCHAR(50) NULL,
       Civico INTEGER NULL,
       Cap VARCHAR(5) NULL,
       Comune VARCHAR(30),
       CONSTRAINT pk_escursionista PRIMARY KEY (CodiceID),
       CONSTRAINT check_cf CHECK (CHAR_LENGTH(CF) = 16),
       CONSTRAINT check_cap CHECK (CHAR_LENGTH(CAP) = 5),
       CONSTRAINT check_certificato CHECK (CertificatoMedico = 'Si' OR CertificatoMedico =
'No'),
       CONSTRAINT unique_cf UNIQUE (CF),
       CONSTRAINT check_cap_esc CHECK (CHAR_LENGTH(CAP) = 5),

        CONSTRAINT check_indirizzo CHECK (
     (Via IS NOT NULL AND Civico IS NOT NULL AND CAP IS NOT NULL AND Comune IS NOT NULL)
OR
     (Via IS NULL AND Civico IS NULL AND CAP IS NULL AND Comune IS NULL)));

CREATE TABLE tessera (
  NumeroTessera INTEGER NOT NULL,
  DataEmissione DATE NOT NULL,
  DataRinnovo DATE NOT NULL,
  QuotaRinnovo DECIMAL(4, 2) NOT NULL,
      DataScadenza DATE NOT NULL,
      CONSTRAINT check_date CHECK (DataRinnovo > DataScadenza),
      CONSTRAINT check_quota CHECK (QuotaRinnovo > 0),
      CONSTRAINT pk_tessera PRIMARY KEY (NumeroTessera));

CREATE TABLE socio (
  Escursionista INTEGER NOT NULL,
  Tessera INTEGER NOT NULL,
  TipoSocio VARCHAR(20) NOT NULL,
  FirmaGenitore VARCHAR(2) NOT NULL,
       CONSTRAINT check_socio CHECK (TipoSocio = 'Juniores' OR TipoSocio ='Ordinario'),
       CONSTRAINT check_firma CHECK (FirmaGenitore = 'Si' OR FirmaGenitore = 'No'),
       CONSTRAINT unique_tessera UNIQUE (Tessera),
       CONSTRAINT pk_socio PRIMARY KEY (Escursionista));

ALTER TABLE socio
  ADD CONSTRAINT fk_tessera FOREIGN KEY (Tessera)
    REFERENCES Tessera
    ON UPDATE CASCADE
    ON DELETE RESTRICT,
  ADD CONSTRAINT fk_escursionista FOREIGN KEY (Escursionista)
    REFERENCES Escursionista
    ON UPDATE CASCADE
    ON DELETE RESTRICT;

CREATE TABLE nonSocio (
      Escursionista INTEGER NOT NULL,
      CONSTRAINT pk_nonSocio PRIMARY KEY (Escursionista));

ALTER TABLE nonSocio
  ADD CONSTRAINT fk_escursionista FOREIGN KEY (Escursionista)
    REFERENCES escursionista
    ON UPDATE CASCADE
    ON DELETE RESTRICT;

CREATE TABLE percorso (
  CodicePercorso INTEGER NOT NULL,
  DescrizionePercorso VARCHAR(150) NOT NULL,

  LunghezzaTotale INTEGER NOT NULL,
  PuntoPartenza VARCHAR(30) NOT NULL,
  PuntoArrivo VARCHAR(30) NOT NULL,
  DifficoltaMedia INTEGER NOT NULL,
  DislivelloMedio INTEGER NOT NULL,
  VelocitaMedia INTEGER NOT NULL,
  CONSTRAINT check_lunghezza CHECK (LunghezzaTotale > 0),
        CONSTRAINT check_difficolta CHECK (DifficoltaMedia >= 0 AND DifficoltaMedia <= 5),
  CONSTRAINT pk_percorso PRIMARY KEY (CodicePercorso));

CREATE TABLE escursione (
  CodiceEscursione INTEGER NOT NULL,
       Percorso INTEGER NOT NULL,
  Titolo VARCHAR(100) NOT NULL,
  DescrizioneEscursione VARCHAR(100) NOT NULL,
       NecessitaAttrezzatura VARCHAR(2) NOT NULL,
       NecessitaEsperto VARCHAR(2) NOT NULL,
       CONSTRAINT check_attrezzatura CHECK (NecessitaAttrezzatura = 'Si' OR
NecessitaAttrezzatura = 'No'),
       CONSTRAINT check_esperto CHECK (NecessitaEsperto = 'Si' OR NecessitaEsperto = 'No'),
  CONSTRAINT pk_escursione PRIMARY KEY (CodiceEscursione, Percorso));

ALTER TABLE escursione
  ADD CONSTRAINT fk_percorso FOREIGN KEY (Percorso)
        REFERENCES percorso(CodicePercorso)
        ON UPDATE CASCADE
    ON DELETE RESTRICT;

CREATE TABLE edizioneEscursione (
  Edizione INTEGER NOT NULL,
  DataInizio DATE NOT NULL,
  NumPartecipantiMax INTEGER NOT NULL,
  DataFine DATE NOT NULL,
  CostoTotale DECIMAL(5,2) NOT NULL,
       NumSocio INTEGER NOT NULL,
       NumNonSocio INTEGER NOT NULL,
  CodEscursione INTEGER NOT NULL,
       Percorso INTEGER NOT NULL,
  CONSTRAINT pk_edizioneEscursione PRIMARY KEY (Edizione),
       CONSTRAINT check_partecipanti CHECK (NumPartecipantiMax > (NumSocio +
NumNonSocio)),
       CONSTRAINT check_date CHECK (DataFine >= DataInizio),
       CONSTRAINT unique_dataInizio UNIQUE (DataInizio));

ALTER TABLE edizioneEscursione
  ADD CONSTRAINT fk_escursione FOREIGN KEY (CodEscursione, Percorso)
    REFERENCES escursione(CodiceEscursione, Percorso)
    ON UPDATE CASCADE

    ON DELETE RESTRICT;

CREATE TABLE escursioneAperta (
  EdizioneEscursione INTEGER NOT NULL,
  CONSTRAINT pk_escursioneAperta PRIMARY KEY (EdizioneEscursione));

ALTER TABLE escursioneAperta
  ADD CONSTRAINT fk_edizioneEscursione FOREIGN KEY (EdizioneEscursione)
        REFERENCES EdizioneEscursione
             ON UPDATE CASCADE
    ON DELETE RESTRICT;

CREATE TABLE registrazione (
  EdizioneEscursione INTEGER NOT NULL,
  NonSocio INTEGER NOT NULL,
       CostoRegistrazione DECIMAL (4,2) NOT NULL,
  CONSTRAINT pk_registrazione PRIMARY KEY (EdizioneEscursione, NonSocio));

ALTER TABLE registrazione
  ADD CONSTRAINT fk_escursioneAperta FOREIGN KEY (EdizioneEscursione)
        REFERENCES escursioneAperta (EdizioneEscursione)
    ON UPDATE CASCADE
    ON DELETE RESTRICT,
  ADD CONSTRAINT fk_nonSocio FOREIGN KEY (NonSocio)
        REFERENCES NonSocio
             ON UPDATE CASCADE
    ON DELETE RESTRICT;

CREATE TABLE escursioneEsclusiva (
  EdizioneEscursione INTEGER NOT NULL,
  CONSTRAINT pk_escursioneEsclusiva PRIMARY KEY (EdizioneEscursione));

ALTER TABLE escursioneEsclusiva
  ADD CONSTRAINT fk_edizioneEscursione FOREIGN KEY (EdizioneEscursione)
        REFERENCES edizioneEscursione
        ON UPDATE CASCADE
             ON DELETE RESTRICT;

CREATE TABLE pagamento(
  CodicePagamento INTEGER NOT NULL,
  Data DATE NOT NULL,
  Importo DECIMAL(5,2) NOT NULL,
  Modalita VARCHAR(20) NOT NULL,
  CONSTRAINT pk_pagamento PRIMARY KEY (CodicePagamento));

CREATE TABLE partecipazione (
  EdizioneEscursione INTEGER NOT NULL,
       Pagamento INTEGER NOT NULL,

  Valutazione INTEGER NULL,
       CONSTRAINT check_voto CHECK (Valutazione >= 0 AND Valutazione <= 10),
       Socio INTEGER NOT NULL,
       CONSTRAINT unique_pagamento UNIQUE (Pagamento),
  CONSTRAINT pk_partecipazione PRIMARY KEY (EdizioneEscursione, Socio));

ALTER TABLE partecipazione
  ADD CONSTRAINT fk_socio FOREIGN KEY (Socio)
        REFERENCES Socio
    ON UPDATE CASCADE
             ON DELETE RESTRICT,
      ADD CONSTRAINT fk_edizioneEscursione FOREIGN KEY (EdizioneEscursione)
        REFERENCES EdizioneEscursione
             ON UPDATE CASCADE
             ON DELETE RESTRICT,
      ADD CONSTRAINT fk_pagamento FOREIGN KEY (Pagamento)
        REFERENCES Pagamento
             ON UPDATE CASCADE
             ON DELETE RESTRICT;

CREATE TABLE ditta(
  PartitaIva VARCHAR(20) NOT NULL,
  Nome VARCHAR(20) NOT NULL,
       RecapitoTelefonico VARCHAR(15) NOT NULL,
       Mail VARCHAR(30) NOT NULL,
  Via VARCHAR(50) NULL,
       Civico INTEGER NULL,
       Cap VARCHAR(5) NULL,
       Comune VARCHAR(30),
       CONSTRAINT unique_recapito UNIQUE (RecapitoTelefonico),
       CONSTRAINT unique_mail UNIQUE (Mail),
       CONSTRAINT check_cap CHECK (CHAR_LENGTH(CAP) = 5),
       CONSTRAINT check_indirizzo CHECK (
    (Via IS NOT NULL AND Civico IS NOT NULL AND CAP IS NOT NULL AND Comune IS NOT NULL)
OR
    (Via IS NULL AND Civico IS NULL AND CAP IS NULL AND Comune IS NULL)),
  CONSTRAINT pk_ditta PRIMARY KEY (PartitaIva));

CREATE TABLE servizio(
  Edizione INTEGER NOT NULL,
  Ditta VARCHAR(20) NOT NULL,
  CONSTRAINT pk_servizio PRIMARY KEY (Edizione));

ALTER TABLE servizio
  ADD CONSTRAINT fk_edizioneEscursione FOREIGN KEY (Edizione)
        REFERENCES EdizioneEscursione
    ON UPDATE CASCADE
             ON DELETE RESTRICT;

CREATE TABLE mezzoTrasporto (
  Targa VARCHAR(7) NOT NULL,
  CostoMezzoTrasporto DECIMAL(4,2) NOT NULL,
  NumPosti INTEGER NOT NULL,
       TipoMezzoTrasporto VARCHAR(20) NOT NULL,
       CONSTRAINT check_targa CHECK (CHAR_LENGTH(Targa) = 7),
       CONSTRAINT check_tipoMezzo CHECK (TipoMezzoTrasporto = 'Pullman' OR
TipoMezzoTrasporto = 'MiniVan'),
       CONSTRAINT check_costo CHECK (CostoMezzoTrasporto > 0),
  CONSTRAINT pk_mezzoTrasporto PRIMARY KEY (Targa));

CREATE TABLE utilizzo(
 MezzoTrasporto VARCHAR(7) NOT NULL,
 EdizioneEscursione INTEGER NOT NULL,
 CONSTRAINT pk_utilizzo PRIMARY KEY (MezzoTrasporto, EdizioneEscursione));

ALTER TABLE utilizzo
  ADD CONSTRAINT fk_edizioneEscursione FOREIGN KEY (EdizioneEscursione)
        REFERENCES EdizioneEscursione
             ON UPDATE CASCADE
    ON DELETE RESTRICT,
      ADD CONSTRAINT fk_mezzoTrasporto FOREIGN KEY (MezzoTrasporto)
        REFERENCES MezzoTrasporto
             ON UPDATE CASCADE
    ON DELETE RESTRICT;

CREATE TABLE disponibilita (
  Ditta VARCHAR(20) NOT NULL,
  MezzoTrasporto VARCHAR(7) NOT NULL,
  CONSTRAINT pk_disponibilita PRIMARY KEY (Ditta, MezzoTrasporto));

ALTER TABLE disponibilita
  ADD CONSTRAINT fk_ditta FOREIGN KEY (Ditta)
        REFERENCES Ditta
             ON UPDATE CASCADE
    ON DELETE RESTRICT,
      ADD CONSTRAINT fk_mezzoTrasporto FOREIGN KEY (MezzoTrasporto)
        REFERENCES MezzoTrasporto
             ON UPDATE CASCADE
    ON DELETE RESTRICT;

CREATE TABLE sentiero(
  CodiceSentiero INTEGER NOT NULL,
  DescrizioneSentiero VARCHAR(40) NOT NULL,
  PartenzaDa VARCHAR(30) NOT NULL,
  ArrivoA VARCHAR(30) NOT NULL,
  Lunghezza INTEGER NOT NULL,

  Durata VARCHAR(20) NOT NULL,
      CONSTRAINT check_km CHECK (Lunghezza > 0),
  CONSTRAINT pk_sentiero PRIMARY KEY (CodiceSentiero));

CREATE TABLE composizione (
  Sentiero INTEGER NOT NULL,
  Percorso INTEGER NOT NULL,
  CONSTRAINT pk_composizione PRIMARY KEY (Sentiero, Percorso));

ALTER TABLE composizione
  ADD CONSTRAINT fk_sentiero FOREIGN KEY (Sentiero)
        REFERENCES Sentiero
             ON UPDATE CASCADE
    ON DELETE RESTRICT,
      ADD CONSTRAINT fk_percorso FOREIGN KEY (Percorso)
        REFERENCES Percorso
             ON UPDATE CASCADE
    ON DELETE RESTRICT
             DEFERRABLE INITIALLY DEFERRED;

-- Database integrity constraints - revised December 2026

ALTER TABLE servizio
ADD CONSTRAINT fk_ditta
FOREIGN KEY (Ditta)
REFERENCES ditta(PartitaIva)
ON UPDATE CASCADE
ON DELETE RESTRICT;


ALTER TABLE edizioneEscursione
DROP CONSTRAINT check_partecipanti;

ALTER TABLE edizioneEscursione
ADD CONSTRAINT check_partecipanti
CHECK (
    NumPartecipantiMax > 0
    AND NumSocio >= 0
    AND NumNonSocio >= 0
    AND NumPartecipantiMax >= NumSocio + NumNonSocio
);

ALTER TABLE edizioneEscursione
ADD CONSTRAINT check_costo_totale
CHECK (CostoTotale >= 0);


ALTER TABLE edizioneEscursione
DROP CONSTRAINT unique_dataInizio;

ALTER TABLE edizioneEscursione
ADD CONSTRAINT unique_edizione_data
UNIQUE (CodEscursione, Percorso, DataInizio);


ALTER TABLE tessera
ADD CONSTRAINT check_emissione_scadenza
CHECK (DataEmissione <= DataScadenza);


ALTER TABLE pagamento
ADD CONSTRAINT check_importo
CHECK (Importo >= 0);


ALTER TABLE registrazione
ADD CONSTRAINT check_costo_registrazione
CHECK (CostoRegistrazione >= 0);


ALTER TABLE mezzoTrasporto
ADD CONSTRAINT check_num_posti
CHECK (NumPosti > 0);


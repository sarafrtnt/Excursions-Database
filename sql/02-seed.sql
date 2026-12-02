-- Extracted from 2023/2024 project report; see docs/recovery-notes.md.
INSERT INTO escursionista (CodiceID, CF, Nome, Cognome, DataNascita, CertificatoMedico) VALUES
  (1, 'DEMO000000000001', 'Demo', 'Hiker 1', '2000-01-01', 'Si'),
  (2, 'DEMO000000000002', 'Demo', 'Hiker 2', '2010-01-01', 'Si'),
  (3, 'DEMO000000000003', 'Demo', 'Hiker 3', '2000-01-01', 'Si'),
  (4, 'DEMO000000000004', 'Demo', 'Hiker 4', '2000-01-01', 'Si'),
  (5, 'DEMO000000000005', 'Demo', 'Hiker 5', '2010-01-01', 'Si'),
  (6, 'DEMO000000000006', 'Demo', 'Hiker 6', '2010-01-01', 'Si'),
  (7, 'DEMO000000000007', 'Demo', 'Hiker 7', '2000-01-01', 'Si'),
  (8, 'DEMO000000000008', 'Demo', 'Hiker 8', '2010-01-01', 'Si'),
  (9, 'DEMO000000000009', 'Demo', 'Hiker 9', '2000-01-01', 'Si'),
  (10, 'DEMO000000000010', 'Demo', 'Hiker 10', '2000-01-01', 'Si'),
  (11, 'DEMO000000000011', 'Demo', 'Hiker 11', '2000-01-01', 'Si'),
  (12, 'DEMO000000000012', 'Demo', 'Hiker 12', '2000-01-01', 'Si'),
  (13, 'DEMO000000000013', 'Demo', 'Hiker 13', '2000-01-01', 'Si'),
  (14, 'DEMO000000000014', 'Demo', 'Hiker 14', '2000-01-01', 'Si'),
  (15, 'DEMO000000000015', 'Demo', 'Hiker 15', '2000-01-01', 'Si');

INSERT INTO tessera (numeroTessera, DataEmissione, dataRinnovo, quotaRinnovo, dataScadenza)
VALUES

  (100, '2022-02-15', '2024-01-01', 45.00, '2023-12-31'),
  (203, '2022-04-20', '2024-01-20', 50.00, '2024-01-19'),
  (98, '2023-07-05', '2025-01-05', 35.00, '2025-01-04'),
  (101, '2023-03-10', '2025-03-10', 60.00, '2025-03-09'),
  (204, '2022-05-25', '2025-05-25', 40.00, '2025-05-24'),
  (99, '2023-08-15', '2025-08-15', 30.00, '2025-08-14'),
  (102, '2023-04-05', '2025-04-05', 55.00, '2025-04-04'),
  (205, '2022-06-30', '2025-06-30', 30.00, '2025-06-29'),
  (110, '2023-09-20', '2025-09-20', 40.00, '2025-09-19'),
  (103, '2023-05-15', '2025-05-15', 50.00, '2025-05-14');

INSERT INTO socio (escursionista, tessera, TipoSocio, FirmaGenitore) VALUES
  (1, 100,'Ordinario', 'No'),
  (2, 203,'Juniores', 'Si'),
  (3, 98,'Ordinario', 'No'),
  (4, 101,'Ordinario', 'No'),
  (5, 204,'Juniores', 'Si'),
  (6, 99,'Juniores', 'Si'),
  (7, 102,'Ordinario', 'No'),
  (8, 205,'Juniores', 'Si'),
  (9, 110,'Ordinario', 'No'),
  (10, 103,'Ordinario', 'No');

INSERT INTO nonSocio (escursionista) VALUES
  (11),
  (12),
  (13),
        (14),
        (15);

INSERT INTO percorso (CodicePercorso, DescrizionePercorso, LunghezzaTotale, puntoPartenza,
puntoArrivo, difficoltaMedia, dislivelloMedio, velocitaMedia)
VALUES
  (1, 'Sentiero delle Cascate: 10 km tra natura, dal parcheggio alla Cascata del Rio. Difficoltà media, 300 m di dislivello.', 10, 'Parcheggio principale', 'Cascata del Rio', 3, 300, 5),
  (2, 'Escursione sul Monte Catria: 15 km dal Rifugio Base alla vetta. Difficile, 800 m di dislivello, panorami mozzafiato.', 15, 'Rifugio Base', 'Vetta del Monte Catria', 4, 800, 4),
  (3, 'Giro del Lago di Garda: 100 km panoramici da Sirmione a Riva del Garda. Facile, 500 m di dislivello.', 100, 'Sirmione', 'Riva del Garda', 1, 500, 6),
  (4, 'Traversata delle Dolomiti: 50 km da Val di Fassa a Val di Fiemme. Difficile, 1200 m di dislivello, paesaggi spettacolari.', 50, 'Val di Fassa', 'Val di Fiemme', 5, 1200, 3),
  (5, 'Sentiero degli Dei: 8 km da Bomerano a Nocelle. Media difficoltà, 400 m di dislivello, viste spettacolari.', 8, 'Bomerano', 'Nocelle', 3, 400, 4);

INSERT INTO escursione (CodiceEscursione, percorso, titolo, DescrizioneEscursione,
NecessitaAttrezzatura, NecessitaEsperto) VALUES
  (1, 1, 'Escursione delle Cascate', 'Escursione lungo il Sentiero delle Cascate con vista sulle cascate del Rio.', 'No', 'Si'),

  (2, 2, 'Escursione sul Monte Catria', 'Trekking fino alla vetta del Monte Catria partendo dal Rifugio Base.', 'Si', 'Si'),
  (3, 3, 'Giro del Lago di Garda', 'Percorso panoramico lungo il Lago di Garda da Sirmione a Riva del Garda.', 'No', 'No'),
  (4, 4, 'Traversata delle Dolomiti', 'Traversata impegnativa attraverso le Dolomiti da Val di Fassa a Val di Fiemme.', 'No', 'Si'),
  (5, 5, 'Sentiero degli Dei', 'Escursione sul suggestivo Sentiero degli Dei da Bomerano a Nocelle.',
'No', 'Si');

INSERT INTO edizioneEscursione (edizione, percorso, dataInizio, numPartecipantiMax, NumSocio,
NumNonSocio, dataFine, costoTotale, codEscursione) VALUES
  (50, 1, '2023-07-01', 20, 2, 2, '2023-07-03', 200.00, 1),
  (101, 2, '2022-08-10', 15, 3, 2, '2022-08-15', 200.00, 2),
  (27, 3, '2023-09-20', 25, 4, 0, '2023-09-25', 180.00, 3),
        (23, 4, '2023-10-05', 18, 2, 0, '2023-10-10', 120.00, 4),
  (77, 5, '2022-11-15', 22, 1, 0, '2022-11-20', 70.00, 5),
  (33, 1, '2022-06-01', 20, 2, 1,'2022-07-03', 90.00, 1),
  (12, 2, '2025-01-10', 25, 1, 1, '2025-01-15', 80.00, 2),
  (78, 3, '2025-02-15', 15, 2, 0, '2025-02-20', 80.00, 3);

INSERT INTO pagamento (codicePagamento, data, importo, modalita) VALUES
  (1, '2022-04-12', 25, 'bonifico'),
  (2, '2022-04-12', 20, 'bonifico'),
  (3, '2022-04-12', 22.50, 'bonifico'),
  (4, '2022-04-12', 30, 'bonifico'),
  (5, '2022-04-12', 35, 'contanti'),
  (6, '2022-04-12', 15, 'bonifico'),
  (7, '2022-04-12', 20, 'bonifico'),
  (8, '2022-04-12', 20, 'contanti'),
  (9, '2022-04-12', 25, 'bonifico'),
  (10, '2022-04-12', 20, 'bonifico'),
  (11, '2022-04-12', 30, 'contanti'),
        (12, '2022-04-12', 20, 'bonifico'),
        (13, '2022-04-12', 22.50, 'bonifico'),
        (14, '2022-04-12', 22.50, 'contanti'),
        (15, '2022-04-12', 22.50, 'contanti'),
        (16, '2022-04-12', 15, 'contanti'),
        (17, '2022-04-12', 20, 'contanti');

INSERT INTO partecipazione (edizioneEscursione, socio, valutazione, pagamento) VALUES
  (50, 1, 8, 1),
  (101, 2, 8, 2),
  (27, 3, 5, 3),
        (27, 6, 5, 13),
        (27, 2, 9, 14),
        (27, 10, 9, 15),
        (23, 4, 4, 4),
        (77, 5, 2, 5),

       (33, 1, 4, 6),
       (33, 5, 4, 16),
       (12, 7, NULL, 7),
       (78, 8, NULL, 8),
       (78, 9, NULL, 17),
       (50, 9, 9, 9),
       (101, 1, 6, 10),
       (101, 6, 7, 12),
       (23, 10, 10, 11);

INSERT INTO escursioneAperta (edizioneEscursione) VALUES
      (50),
      (33),
      (12),
      (101);

INSERT INTO escursioneEsclusiva (edizioneEscursione) VALUES
      (27),
      (77),
      (78),
      (23);

INSERT INTO registrazione (edizioneEscursione, nonSocio, costoRegistrazione) VALUES
      (50, 11, 25),
      (50, 12, 35),
      (33, 12, 40),
      (12, 13, 20),
      (101, 14, 20),
      (101, 15, 15);

INSERT INTO ditta (PartitaIva, Nome, Mail, RecapitoTelefonico) VALUES
  ('DEMO1', 'Demo Company 1', 'company1@example.invalid', '0000000001'),
  ('DEMO2', 'Demo Company 2', 'company2@example.invalid', '0000000002'),
  ('DEMO3', 'Demo Company 3', 'company3@example.invalid', '0000000003'),
  ('DEMO4', 'Demo Company 4', 'company4@example.invalid', '0000000004'),
  ('DEMO5', 'Demo Company 5', 'company5@example.invalid', '0000000005');

INSERT INTO mezzoTrasporto (targa, CostoMezzoTrasporto, numPosti, tipoMezzoTrasporto)
VALUES
  ('DEM0001', 50.00, 4, 'Pullman'),
       ('DEM0002', 42.00, 10, 'Pullman'),
       ('DEM0003', 35.00, 12, 'Pullman'),
  ('DEM0004', 70.00, 6, 'Pullman'),
  ('DEM0005', 40.00, 2, 'MiniVan'),

  ('DEM0006', 60.00, 5, 'Pullman'),
  ('DEM0007', 80.00, 8, 'Pullman');

INSERT INTO sentiero (codiceSentiero, descrizioneSentiero, partenzaDa, arrivoA, Lunghezza,
durata) VALUES
  (1, 'Sentiero delle Cascate', 'Parcheggio principale', 'Cascata del Rio', 10, '2 ore'),
  (2, 'Sentiero panoramico sul Lago', 'Rifugio Vista Lago', 'Punto panoramico', 15, '1 ora'),
  (3, 'Sentiero dell Avventura', 'Basecamp Avventura', 'Cima della Montagna', 15, '3 ore'),
  (4, 'Sentiero della Natura', 'Ingresso Riserva Naturale', 'Fine Sentiero', 8, '1.5 ore'),
  (5, 'Sentiero della Storia', 'Villaggio Antico', 'Rovine del Castello', 12, '2.5 ore');

INSERT INTO composizione (sentiero, percorso) VALUES
  (1, 1),
  (2, 2),
  (3, 3),
  (4, 4),
        (5, 5),
        (5, 3);

INSERT INTO servizio (edizione, ditta) VALUES
  (50, 'DEMO1'),
  (101, 'DEMO3'),
  (27, 'DEMO2'),
        (23, 'DEMO4'),
  (77, 'DEMO2'),
  (33, 'DEMO5'),
  (12, 'DEMO4'),
  (78, 'DEMO1');

INSERT INTO disponibilita (ditta, mezzoTrasporto) VALUES
  ('DEMO1', 'DEM0001'),
       ('DEMO1', 'DEM0002'),
  ('DEMO3', 'DEM0004'),
  ('DEMO2', 'DEM0005'),
  ('DEMO4', 'DEM0006'),
       ('DEMO4', 'DEM0003'),
  ('DEMO5', 'DEM0007');

INSERT INTO utilizzo (edizioneEscursione, mezzoTrasporto) VALUES
  (50,'DEM0001'),
  (50, 'DEM0002'),
  (101, 'DEM0004'),
  (12, 'DEM0003'),
  (33, 'DEM0007');

-- HISTORICAL REFERENCE ONLY: not part of default execution. See recovery notes.

CREATE OR REPLACE FUNCTION almenoUnSentiero () RETURNS TRIGGER AS $$
BEGIN
  IF(NOT EXISTS(SELECT identificativoPercorso FROM percorso
              WHERE identificativoPercorso NOT IN (SELECT percorso FROM composizione)))
THEN

     RAISE EXCEPTION 'ERRORE NESSUN SENTIERO ASSOCIATO AL PERCORSO';
   END IF;
   RETURN NEW;
END
$$ LANGUAGE plpgsql;

CREATE TRIGGER check_almenoUnSentiero
AFTER INSERT OR UPDATE ON percorso
FOR EACH ROW
EXECUTE FUNCTION almenoUnSentiero ();

CREATE OR REPLACE FUNCTION check_valutazione()
RETURNS TRIGGER AS $$
BEGIN
  -- Verifica se la data di inizio dell'escursione è maggiore o uguale alla data corrente
  IF (SELECT dataInizio FROM edizioneEscursione WHERE edizione = NEW.edizioneEscursione) >=
CURRENT_DATE THEN
     IF NEW.valutazione IS NOT NULL THEN
        RAISE EXCEPTION 'La valutazione deve essere NULL se la data di inizio dell''escursione è
maggiore o uguale alla data corrente.';
     END IF;
  END IF;
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_check_valutazione
BEFORE INSERT OR UPDATE ON partecipazione
FOR EACH ROW
EXECUTE FUNCTION check_valutazione();

CREATE OR REPLACE FUNCTION check_totalePagamento()
RETURNS TRIGGER AS $$
DECLARE
  costo_singolo DECIMAL(5,2);
  importo_pagamento DECIMAL(5,2);
  num_soci INTEGER;
  num_non_soci INTEGER;
  costo_totale DECIMAL(5,2);
BEGIN
  -- Recupera il costo totale, il numero di soci e il numero di non soci dell'escursione
  SELECT costoTotale, numSocio, numNonSocio INTO costo_totale, num_soci, num_non_soci

  FROM edizioneEscursione
  WHERE edizione = NEW.edizioneEscursione;

  -- Calcola il costo singolo dell'escursione
  costo_singolo := costo_totale / (num_soci + num_non_soci);

  -- Recupera l'importo del pagamento
  SELECT importo INTO importo_pagamento
  FROM pagamento
  WHERE codicePagamento = NEW.pagamento;

  -- Verifica che l'importo del pagamento sia inferiore al 50% del costo singolo
  IF importo_pagamento != (costo_singolo * 0.5) THEN
      RAISE EXCEPTION 'L''importo del pagamento deve essere uguale al 50%% del costo singolo
dell''escursione.';
  END IF;

  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_check_totalePagamento
BEFORE INSERT OR UPDATE ON partecipazione
FOR EACH ROW
EXECUTE FUNCTION check_totalePagamento();

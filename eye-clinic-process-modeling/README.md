# Modellazione e analisi delle prestazioni di un processo chirurgico

Modellazione del processo di un intervento chirurgico in una clinica oculistica,
dall'accettazione del paziente alle dimissioni, con analisi delle prestazioni basata
sulla teoria delle code e implementazione in un sistema di gestione dei workflow.
*Progetto di gruppo del corso di Processi di Business – Laurea Magistrale in
Data Science per le Strategie Aziendali, Università della Calabria (a.a. 2024/25).*

## Autori
Arianna Cuccia, Carlo Pio Maradei

## Obiettivo
Rappresentare la logica del processo, valutarne le prestazioni, individuare il collo
di bottiglia e proporre un intervento migliorativo sull'allocazione delle risorse.

## Fasi del progetto
**Modellazione con reti di Petri (Yasper)**
- Processo di 15 attività con scelte (XOR), parallelismi (AND) e cicli
- Tempi di servizio modellati con distribuzioni di probabilità; tasso di arrivo
  di un paziente ogni 100 minuti in media
- Vincolo di un'unica sala operatoria modellato con una place non sensitive

**Analisi delle prestazioni (Excel e simulazione)**
- Calcolo analitico per ogni attività di utilizzazione ρ, numero medio di pazienti
  in sistema e in coda (L, Lq) e tempi di attesa (W, Wq), al variare del tasso di arrivo
- Validazione del modello confrontando i cycle time analitici con quelli simulati in Yasper
- Individuazione del collo di bottiglia e confronto tra code M/M/1 e M/M/2

**Implementazione del workflow (YAWL)**
- Traduzione del modello in YAWL con variabili di rete per il flusso dei dati
  e per le decisioni nei punti di scelta
- Definizione dei ruoli (receptionist, infermiere, anestetista, chirurgo) e strategia
  di allocazione Shortest Queue
- Timer per i tempi di attesa clinici e simulazione completa di un'istanza di processo

## Risultati principali
- I cycle time analitici e quelli simulati sono coerenti, a conferma della
  correttezza del modello
- Il collo di bottiglia è l'attività "Analisi preliminari", che regge al massimo
  un arrivo ogni 70 minuti
- Con una seconda risorsa su questa attività (da M/M/1 a M/M/2), a un arrivo ogni
  100 minuti il tempo medio nell'attività scende da 150 a 64 minuti e il sistema
  regge fino a un arrivo ogni 60 minuti; il nuovo collo di bottiglia diventa
  il blocco della sala operatoria
- Il cycle time complessivo del processo si riduce per tutti i tassi di arrivo analizzati

## Strumenti
Yasper (reti di Petri), YAWL (Editor ed Engine), Excel

## Struttura della cartella
- `models/modello_yasper.pnml` – modello del processo in Yasper
- `models/modello_yawl.yawl` – specifica del workflow in YAWL
- `analysis/analisi_prestazioni.xlsx` – calcoli dell'analisi delle prestazioni
- `report/relazione.pdf` – relazione completa
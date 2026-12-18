# Sport e integrazione sociale dei giovani stranieri in Italia

Analisi statistica del ruolo della pratica sportiva nella composizione delle reti
di amicizia degli studenti stranieri in Italia, su microdati ISTAT.
*Progetto del corso di Demografia Computazionale – Laurea Magistrale in Data Science
per le Strategie Aziendali, Università della Calabria (a.a. 2024/25).*

## Obiettivo
Valutare se la frequentazione di centri sportivi sia associata a reti di amicizia
più eterogenee dal punto di vista etnico, controllando per competenze linguistiche,
identità culturale, contesto scolastico, background familiare ed episodi di bullismo.

## Dati
Indagine ISTAT *"Integrazione delle seconde generazioni"* (anno di riferimento 2015),
condotta su studenti delle scuole secondarie di primo e secondo grado; è stato
selezionato il sottocampione degli studenti senza cittadinanza italiana.
I dati non sono inclusi nella repository: possono essere richiesti tramite il
servizio di diffusione dei microdati ISTAT. Le etichette delle variabili sono
adattate dal tracciato record fornito da ISTAT.

## Metodologia
- Preparazione dei dati: conversione dei tipi, assegnazione delle etichette,
  ricodifica delle domande del questionario in variabili binarie e categoriali
  (lingua, scuola, luoghi di aggregazione, famiglia, bullismo)
- Analisi esplorativa: tabelle di contingenza, test del Chi-quadro, grafici
- Modello logit multinomiale (categoria di riferimento: amici italiani e stranieri),
  costruito con approccio stepwise su 6 modelli annidati
- Selezione delle variabili tramite p-value e test del rapporto di verosimiglianza;
  verifica dell'assenza di multicollinearità
- Pesi campionari ed errori standard robusti per cluster (paese di nascita)
- Confronto tra sottocampioni (genere, grado scolastico, luogo di nascita)
  con test `suest`

## Risultati principali
- Frequentare centri sportivi è associato a un rischio relativo inferiore del 21,9%
  di avere solo amici stranieri e del 35,9% di non avere amici al di fuori della scuola
- Identità culturale, padronanza dell'italiano e grado scolastico di ingresso in Italia
  sono i fattori più rilevanti nella composizione delle reti sociali
- La lingua pesa di più per gli studenti delle medie; la frequentazione di luoghi
  di culto incide di più sugli studenti delle superiori

## Strumenti
Stata (`mlogit`, `lrtest`, `suest`, `esttab` dal pacchetto *estout*)

## Struttura della cartella
- `code/01_data_preparation.do` – conversione e etichettatura delle variabili
- `code/02_analysis_mlogit.do` – costruzione delle variabili, analisi descrittiva, modelli e test
- `report/relazione.pdf` – relazione completa

## Come eseguire il codice
1. Installare *estout*: `ssc install estout`
2. Inserire il dataset ISTAT in una cartella `data/` all'interno di questa directory
3. Eseguire i do-file in ordine numerico
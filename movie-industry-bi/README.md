# Sistema di Business Intelligence per l'analisi dell'industria cinematografica

Progettazione e sviluppo completo di un sistema di Business Intelligence: integrazione
di due sorgenti dati, data warehouse, processi ETL, analisi OLAP, report e KPI sulle
performance economiche e sul gradimento dei film usciti tra il 1990 e il 2020.
*Progetto di gruppo del corso di Business Intelligence e Big Data Analysis
(Modulo A: Business Intelligence) – Laurea Magistrale in Data Science per le
Strategie Aziendali, Università della Calabria (a.a. 2025/26).*

## Autori
Arianna Cuccia, Maria Rosaria Lirangi

## Obiettivo
Supportare produttori, distributori e investitori nell'analisi della redditività dei
film per genere, cast, casa di produzione, periodo di uscita e paese di produzione,
confrontando indicatori finanziari (budget, incassi, ROI) e di gradimento
(voti, popolarità).

## Dati
- **TMDB** (Kaggle): oltre 1 milione di film, ridotti a 171.848 dopo pulizia e filtraggio
- **Box Office Mojo** (dataset ottenuto tramite web scraping): 3.244 film con dati di
  budget e incassi
Le due sorgenti sono state integrate tramite l'identificativo IMDb comune.


## Pipeline del progetto
1. **Analisi e preprocessing delle sorgenti**: pulizia, filtraggio e normalizzazione
   in schemi relazionali con query SQL
2. **Integrazione e riconciliazione**: risoluzione dei conflitti semantici e strutturali,
   vocabolario unificato dei generi, standardizzazione dei nomi delle case di produzione
   in Python con similarità di Jaro-Winkler (soglia 0,90)
3. **Analisi dei requisiti**: fatto di interesse, misure, dimensioni e carico di lavoro
4. **Progettazione concettuale e logica**: Dimensional Fact Model e schema a stella
   (ROLAP) con bridge table pesate per le relazioni molti-a-molti e junk dimension
5. **ETL con Talend**: alimentazione del livello riconciliato e del data mart, con
   logiche di integrazione personalizzate in Java (tJavaRow)
6. **Analisi OLAP**: cubo su Mondrian con tabella dei fatti ponderata per evitare il
   double counting; viste pivot su KnowAge (slice, dice, pivot)
7. **Reportistica e KPI**: 5 report sulle interrogazioni ricorrenti e 3 dashboard KPI
   (indice di internazionalizzazione, tasso di successo per genere, voto medio per
   casa di produzione)

## Strumenti
MySQL (MySQL Workbench), SQL, Python, Talend Open Studio, Mondrian Schema Workbench,
KnowAge, BIRT

## Struttura della cartella
- `report/relazione.pdf` – relazione completa
- `01_sorgenti/` – preparazione delle sorgenti
- `02_riconciliazione_production_company/` – script Python di standardizzazione dei nomi
- `03_db_riconciliato/`, `05_db_derivato/` – schemi del database riconciliato e del data mart
- `04_etl_riconciliato/`, `06_etl_derivato/` – job ETL Talend
- `07_olap/` – schema del cubo Mondrian
- `08_birt/`, `09_query_birt/` – report e relative query
- `10_query_kpi/` – query dei KPI
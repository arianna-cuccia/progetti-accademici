# Analisi multivariata delle classi di vino e delle preferenze dei sommelier

Analisi grafica delle somiglianze tra vini in base alla composizione chimica e
dell'associazione tra classi di vino e preferenze di diversi profili di sommelier,
con tecniche di riduzione della dimensionalità e di analisi delle corrispondenze.
*Progetto di gruppo per il corso di Statistica per le Decisioni Aziendali (Modulo B: Metodi Statistici per le Strategie Aziendali) –
Laurea Magistrale in Data Science per le Strategie Aziendali, Università della
Calabria (a.a. 2025/26).*

## Autori
Arianna Cuccia, Samuele Girovasi, Maria Rosaria Lirangi, Francesca Paola,
Maria Grazia Tassone

## Dati
Dataset didattico fornito durante il corso: 178 vini suddivisi in 5 classi, descritti
da 13 variabili di composizione chimica (alcol, acido malico, fenoli, flavonoidi,
prolina, ecc.) e dalle preferenze espresse da sommelier per genere e fascia d'età.

## Metodologia
**Analisi esplorativa**
- Statistiche descrittive, curve di densità per classe, matrice di correlazione
  e distribuzione delle preferenze

**Somiglianza chimica tra i vini**
- MDS metrico a 2 e 3 dimensioni su distanze euclidee tra dati standardizzati
- Valutazione della qualità della rappresentazione con scree plot e indice G
- Costruzione di profili di classe (media o mediana scelta in base all'asimmetria
  delle distribuzioni) e MDS metrico sulle 5 classi
- Analisi in componenti principali per interpretare le dimensioni e verifica
  numerica dell'equivalenza con l'MDS metrico
- MDS non metrico e diagramma di Shepard come confronto

**Classi di vino e preferenze dei sommelier**
- Analisi delle corrispondenze sulla tabella classi × profili di sommelier
  (genere e fascia d'età) e mappa simultanea dei profili

## Risultati principali
- Sui singoli vini, la mappa a 2 dimensioni spiega il 55,4% della variabilità
  (66,5% con 3 dimensioni) e alcune coppie di classi restano sovrapposte
- Sui profili di classe, 2 dimensioni spiegano circa il 98% della variabilità: la prima
  separa le classi 1-2 dalle classi 4-5 per il contenuto fenolico (fenoli totali,
  flavonoidi, proantocianidine), la seconda isola la classe 3 per alcol, ceneri,
  magnesio e intensità del colore
- MDS metrico, ACP e MDS non metrico producono la stessa configurazione
- Nell'analisi delle corrispondenze 2 dimensioni spiegano il 99,6% dell'inerzia;
  la classe 3 è la più apprezzata e la prima dimensione contrappone i sommelier
  sotto e sopra i 40 anni

## Strumenti
R (`MASS`, `ca`, `rgl`, `e1071`, `ggplot2`, `ggcorrplot`, `dplyr`, `tidyr`)

## Struttura della cartella
- `code/analisi_vini.R` – script completo dell'analisi
- `report/relazione.pdf` – relazione completa
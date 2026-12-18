# Analisi probabilistica del tumore polmonare con reti bayesiane

Costruzione di una rete bayesiana discreta per modellare le relazioni tra fattori
di rischio, condizioni cliniche, sintomi e livello di gravità del tumore polmonare,
con apprendimento della struttura dai dati, integrazione della conoscenza di dominio
e inferenza probabilistica su scenari clinici.
*Progetto di gruppo del corso di Statistica per le Decisioni Aziendali (Modulo A: Tecniche di Apprendimento e Reti Neurali) – Laurea
Magistrale in Data Science per le Strategie Aziendali, Università della Calabria
(a.a. 2025/26).*

## Autori
Arianna Cuccia, Maria Rosaria Lirangi, Francesca Paola

## Dati
Dataset pubblico Kaggle (https://www.kaggle.com/datasets/thedevastator/cancer-patients-and-air-pollution-a-new-link) con 1.000 pazienti e 15 variabili: caratteristiche
anagrafiche, fattori di rischio ambientali e comportamentali, sintomi e livello di
gravità della malattia (Low, Medium, High). Il dataset non è incluso nella repository.

## Metodologia
**Preparazione dei dati**
- Discretizzazione delle variabili in 2 o 3 livelli per limitare la complessità del modello

**Apprendimento della struttura**
- Blacklist costruita a partire da una gerarchia concettuale delle variabili
  (variabili biologiche → fattori di rischio → stato patologico → gravità → sintomi)
- Hill-Climbing con score AIC, BIC e BDe e scelta del BIC per la sua maggiore parsimonia
- Hill-Climbing con random restart (100 riavvii) e confronto con Tabu Search
- Test di indipendenza condizionata e whitelist per includere relazioni supportate
  dai dati e dalla letteratura; rimozione di un arco non plausibile
- Verifica della forza degli archi (Chi-quadro, Mutual Information, BIC)
  e analisi della classe di equivalenza di Markov (CPDAG)

**Stima dei parametri e inferenza**
- Stima bayesiana delle tabelle di probabilità condizionata (iss = 5) per gestire
  le combinazioni poco rappresentate
- Verifica della d-separazione su connessioni seriali, divergenti e convergenti
- Inferenza esatta (Junction Tree) su scenari diagnostici e prognostici
- Inferenza approssimata (Logic Sampling) e confronto con i risultati esatti

## Risultati principali
- Il random restart migliora lo score BIC da -8.543,5 a -8.334,1 e supera la
  Tabu Search (-8.477,5); il modello finale ha 15 nodi e 31 archi
- In presenza di emottisi e dispnea elevate, la probabilità di un tumore di livello
  High sale dal 28,4% all'88,8%
- Un fumatore attivo ha il 69,2% di probabilità di un livello High, contro il 3,6%
  di un non fumatore esposto a inquinamento e fumo passivo
- Il modello riproduce il fenomeno dell'"explaining away": data una malattia polmonare
  cronica, sapere che il paziente è un forte fumatore passivo riduce la probabilità
  di un alto rischio genetico dal 71,2% al 45,5%
- L'inferenza approssimata (10⁷ campioni) differisce da quella esatta di circa 10⁻⁴

## Strumenti
R (`bnlearn`, `gRain`, `Rgraphviz`, `ggplot2`, `dplyr`)

## Struttura della cartella
- `code/rete_bayesiana.R` – script completo dell'analisi
- `report/relazione.pdf` – relazione completa
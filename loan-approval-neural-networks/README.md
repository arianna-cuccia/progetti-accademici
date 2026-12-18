# Reti neurali per la valutazione delle richieste di prestito

Sviluppo e confronto di modelli di reti neurali per prevedere l'esito di una richiesta
di prestito (approvazione o rifiuto) a partire da informazioni socio-demografiche,
reddituali e creditizie del richiedente e dalle caratteristiche del finanziamento.
*Progetto di gruppo del corso di Statistica per le Decisioni Aziendali (Modulo A: Tecniche di Apprendimento e Reti Neurali) – Laurea
Magistrale in Data Science per le Strategie Aziendali, Università della Calabria
(a.a. 2025/26).*

## Autori
Arianna Cuccia, Maria Rosaria Lirangi, Francesca Paola

## Dati
Dataset pubblico Kaggle (https://www.kaggle.com/datasets/taweilo/loan-approval-classification-data) con 45.000 richieste di prestito e 14 variabili;
variabile target `loan_status` (1 = approvato, 0 = rifiutato).

## Metodologia
**Preparazione dei dati**
- Rimozione dei valori non plausibili (età, anni di esperienza, reddito)
- Bilanciamento delle classi (78% rifiutati, 22% approvati) tramite undersampling:
  campione di 3.000 osservazioni, 1.500 per classe
- Analisi descrittive univariate e bivariate, matrice di correlazione
- Normalizzazione min-max e one-hot encoding delle variabili categoriali;
  suddivisione in training set (70%) e test set (30%)

**Reti neurali a uno strato nascosto (`nnet`)**
- Confronto tra architetture da 1 a 12 neuroni
- Interpretazione del modello con il grafico della rete e il metodo di Garson

**Reti neurali a due strati nascosti (`neuralnet`)**
- Grid search su 12 architetture "a imbuto", con algoritmo di ottimizzazione Resilient
  Backpropagation (rprop+) e gestione della mancata convergenza
- Confronto tra funzione di attivazione tangente iperbolica e logistica
- Validazione della stabilità con 10-fold cross-validation

**Confronto con la regressione logistica**
- Stessi predittori e stessa suddivisione dei dati, confronto su matrice di confusione e ROC

## Risultati principali
- Modello finale: rete con due strati nascosti (2 e 1 neuroni) e attivazione logistica,
  con accuratezza dell'87,3% e AUC = 0,948 sul test set
- Sensibilità del 90,0% (richieste approvate riconosciute) e specificità dell'84,6%
  (richieste rifiutate riconosciute)
- La 10-fold cross-validation conferma la stabilità del modello: accuratezza media
  86,9% con deviazione standard 1,3%, convergenza in tutti i fold
- La presenza di precedenti insoluti è di gran lunga il predittore più importante
  (circa il 90% dell'importanza relativa secondo il metodo di Garson)
- La regressione logistica raggiunge un'accuratezza dell'86,7% e risente della
  separazione quasi completa causata dalla variabile sui precedenti insoluti

## Strumenti
R (`nnet`, `neuralnet`, `NeuralNetTools`, `caret`, `pROC`, `dplyr`, `tidyr`,
`ggplot2`, `ggcorrplot`)

## Struttura della cartella
- `code/rete_neurale.R` – script completo dell'analisi
- `report/relazione.pdf` – relazione completa
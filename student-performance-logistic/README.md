# Fattori del successo scolastico: regressione logistica binaria

Analisi dei fattori socio-demografici, familiari, educativi e comportamentali
che influenzano la probabilità di promozione degli studenti nel corso di Portoghese.
*Progetto di gruppo del corso di Modelli Statistici per Dati Categoriali – Laurea
Magistrale in Data Science per le Strategie Aziendali, Università della Calabria
(a.a. 2024/25).*

## Autori
Arianna Cuccia, Maria Rosaria Lirangi

## Dati
Dataset *Student Performance* (corso di Portoghese) dell'UCI Machine Learning
Repository: 649 studenti di due scuole secondarie portoghesi, 33 variabili
(30 caratteristiche dello studente e i voti dei tre periodi).
Il dataset non è incluso nella repository.

## Obiettivo
Stimare la probabilità di promozione, definita dalla variabile binaria *passed*
(voto finale G3 ≥ 10 su 20), in funzione delle caratteristiche dello studente.

## Metodologia
- Trasformazione delle variabili categoriali in fattori e analisi descrittiva
- Diagnosi della multicollinearità tramite VIF e ricategorizzazione delle variabili
  con livelli poco numerosi
- Selezione backward basata sull'AIC come riferimento preliminare
- Selezione dei regressori con test marginali (variabili binarie e quantitative)
  e test sulla devianza tra modelli annidati (variabili categoriali)
- Verifica di componenti quadratiche e di 20 interazioni tra coppie di variabili
- Valutazione del modello: test di Hosmer-Lemeshow, analisi dei residui,
  matrice di confusione, curva ROC
- Interpretazione tramite odds ratio con intervalli di confidenza al 95%
  e stima delle probabilità per profili di studente

## Risultati principali
- Modello finale con 11 regressori; nessuna interazione mantenuta
- Buon adattamento ai dati (Hosmer-Lemeshow, p = 0,68)
- Accuratezza 88,0%, sensibilità 96,5%, specificità 41,0%, AUC = 0,881
- Frequentare la scuola MS riduce dell'87% gli odds di promozione rispetto alla GP;
  le studentesse hanno odds circa doppi rispetto agli studenti maschi
- L'intenzione di proseguire gli studi moltiplica gli odds di promozione per circa 3,5;
  ogni assenza in più li riduce di circa il 7%
- Il modello individua bene gli studenti promossi, meno quelli non promossi,
  anche a causa dello sbilanciamento delle classi

## Strumenti
R (`MASS`, `car`, `caret`, `pROC`, `glmtoolbox`, `ggplot2`)

## Struttura della cartella
- `code/analisi_promozione_studenti.R` – script completo dell'analisi
- `report/relazione.pdf` – relazione finale
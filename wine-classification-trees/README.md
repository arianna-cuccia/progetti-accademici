# Classificazione dei vini con alberi decisionali e metodi ensemble

Previsione della classe di un vino a partire dalla sua composizione chimica,
confrontando alberi di classificazione (CHAID e CART) e metodi ensemble
(Bagging, Random Forest e AdaBoost).
*Progetto di gruppo per il corso di Statistica per le Decisioni Aziendali (Modulo B: Metodi Statistici per le Strategie Aziendali) –
Laurea Magistrale in Data Science per le Strategie Aziendali, Università della
Calabria (a.a. 2025/26).*

Prosegue il progetto [Analisi multivariata dei vini](../wine-multivariate-analysis/)
sullo stesso dataset.

## Autori
Arianna Cuccia, Samuele Girovasi, Maria Rosaria Lirangi, Francesca Paola,
Maria Grazia Tassone

## Dati
Dataset didattico fornito durante il corso: 178 vini descritti da 13 variabili di
composizione chimica. Le 5 classi originali sono state raggruppate in 3 macro-classi
(1-2, 3, 4-5).

## Metodologia
**CHAID**
- Discretizzazione non supervisionata delle variabili (terzili, preferiti ai quartili)
- Discretizzazione supervisionata con il metodo MDLP (entropia e Minimum Description
  Length), calcolando i punti di taglio solo sul training set per evitare data leakage,
  anche all'interno della cross-validation
- Replica dell'albero in IBM SPSS e test del Chi-quadro di associazione tra predittori e classe

**CART**
- Albero massimo con indice di Gini, scelta del parametro di complessità tramite
  cross-validation e potatura

**Metodi ensemble**
- Bagging e Random Forest, con confronto tra errore Out-Of-Bag ed errore sul test set
  e analisi dell'importanza delle variabili
- AdaBoost con alberi di profondità 2

**Valutazione**
- Errore di classificazione per risostituzione, su test set (suddivisione 70/30)
  e con 10-fold cross-validation

## Risultati principali
| Modello | Errore sul test set |
|---|---|
| Random Forest | 0,0% |
| Bagging | 3,8% |
| CHAID (terzili) | 3,8% |
| AdaBoost | 5,7% |
| CART | 11,3% |

- Con la 10-fold cross-validation, Bagging e Random Forest hanno un errore mediano
  pari a 0 e risultano i modelli più robusti; AdaBoost ha un errore mediano del 2,8%
- CHAID ottiene un errore medio in cross-validation del 7,3% con discretizzazione
  in terzili e del 5,7% con discretizzazione MDLP
- Flavonoidi e prolina sono i predittori più discriminanti in tutti i modelli

## Strumenti
R (`CHAID`, `partykit`, `discretization`, `rpart`, `rpart.plot`, `randomForest`,
`adabag`, `ggplot2`), IBM SPSS Statistics

## Struttura della cartella
- `code/classificazione_vini.R` – script completo dell'analisi
- `report/relazione.pdf` – relazione completa
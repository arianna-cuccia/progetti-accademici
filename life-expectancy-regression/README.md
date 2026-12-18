# Aspettativa di vita: analisi predittiva e inferenziale con regressione multipla

Analisi dei determinanti sanitari, economici e sociali dell'aspettativa di vita
in 179 Paesi, con un approccio predittivo (modelli regolarizzati) e uno inferenziale
(regressione lineare con errori standard robusti).
*Progetto di gruppo del corso di Modelli Statistici e Statistical Learning – Laurea Magistrale in
Data Science per le Strategie Aziendali, Università della Calabria (a.a. 2024/25).*

## Autori
Andrea Arcuri, Giorgia Brancati, Francesca Buccafuri, Arianna Cuccia, Samuele Girovasi, Carlo Pio Maradei.

## Dati
Dataset *Life Expectancy (WHO) Fixed*, disponibile su Kaggle (https://www.kaggle.com/datasets/lashagoch/life-expectancy-who-updated): 20 variabili
sanitarie, economiche e demografiche per 179 Paesi dal 2000 al 2015.
L'analisi si concentra sull'anno 2014.

## Metodologia
**Analisi della multicollinearità**
- Matrice di correlazione, determinante di XᵗX, condition number e VIF
- Eliminazione delle variabili ridondanti (VIF > 10 e correlazione > 0,80)

**Approccio predittivo**
- Ridge Regression, LASSO ed Elastic Net (α = 0,1 – 0,9) su regressori standardizzati
- Scelta di λ su una griglia personalizzata con 10-fold cross-validation e LOOCV
- Applicazione del modello migliore agli anni 2000–2013 per valutarne la stabilità nel tempo

**Approccio inferenziale**
- Regressione lineare multipla dopo la rimozione della multicollinearità residua
- Diagnostica dei residui e test di eteroschedasticità (Breusch-Pagan, White)
- Errori standard robusti di Huber-White
- Selezione dei regressori, trasformazioni non lineari e interazioni
- Confronto con la Forward Selection tramite AIC

## Risultati principali
- Modello predittivo migliore: Elastic Net (α = 0,5) con 10-fold CV, MSE di
  cross-validation pari a 1,99 (RMSE ≈ 1,4 anni)
- L'errore di previsione cresce man mano che ci si allontana dall'anno di stima (2014),
  segno che le relazioni tra i fattori cambiano nel tempo
- Modello inferenziale finale: R² corretto = 0,957; AIC inferiore a quello della
  Forward Selection (705,6 contro 710,7)
- Mortalità adulta, incidenza dell'HIV, istruzione, copertura vaccinale contro la polio
  e consumo di alcol sono i fattori più significativi; ogni anno medio di istruzione
  in più è associato a +0,32 anni di aspettativa di vita
- L'effetto del consumo di alcol cambia segno tra Paesi sviluppati e in via di sviluppo

## Strumenti
R (`glmnet`, `lmtest`, `sandwich`, `car`, `olsrr`)

## Struttura della cartella
- `code/analisi_aspettativa_vita.R` – script completo dell'analisi
- `report/relazione.pdf` – relazione finale
# Music Analytics: sentiment analysis, clustering e sistema di raccomandazione

Analisi di un ampio dataset di brani musicali che integra le caratteristiche acustiche
con l'analisi del sentiment dei testi, per segmentare i brani in gruppi omogenei e
costruire un sistema di raccomandazione basato sui contenuti.
*Progetto di gruppo per il corso di Business Intelligence e Big Data Analysis (Modulo B: Big Data Analysis) Modulo di Big Data Analytics – Laurea Magistrale in
Data Science per le Strategie Aziendali, Università della Calabria (a.a. 2025/26).*

## Autori
Arianna Cuccia, Maria Rosaria Lirangi

## Dati
Dataset pubblico Kaggle di brani Spotify (https://www.kaggle.com/datasets/devdope/900k-spotify) con caratteristiche acustiche,
metadati e testi delle canzoni: oltre 550.000 brani.

## Pipeline del progetto
1. **Pulizia e campionamento**: rimozione di variabili non utili, valori mancanti
   e duplicati; riduzione dei generi da oltre 3.000 etichette a 87; campione
   stratificato per genere di 20.000 brani
2. **Preprocessing ed EDA**: trasformazione delle variabili, analisi delle correlazioni,
   delle distribuzioni e degli outlier, evoluzione delle feature nel tempo
3. **Sentiment analysis dei testi**: confronto tra modelli lessicali (VADER, TextBlob)
   e Transformer (DistilBERT, RoBERTa); scelta di RoBERTa per la distribuzione
   più equilibrata dei punteggi
4. **Clustering**: confronto tra K-Means, K-Prototypes, clustering gerarchico
   agglomerativo (approccio ibrido con 100 micro-cluster K-Means e linkage di Ward)
   e DBSCAN su riduzione UMAP; valutazione con Silhouette, Davies-Bouldin e
   Calinski-Harabasz e profilazione dei cluster
5. **Sistema di raccomandazione**: similarità del coseno sulle feature acustiche e
   sui testi (TF-IDF su unigrammi e bigrammi), combinate con un peso regolabile,
   con ricerca limitata al cluster del brano e riordinamento per popolarità

## Risultati principali
- Il clustering gerarchico ottiene le metriche migliori (Silhouette 0,139,
  Davies-Bouldin 1,740) ed è scelto come partizione definitiva
- I valori bassi della Silhouette per tutti gli algoritmi indicano che lo spazio
  acustico non ha confini netti tra generi
- I cluster individuano profili interpretabili: hip hop ad alta componente parlata,
  brani strumentali, registrazioni dal vivo, brani storici e brani di lunga durata
- Il sistema di raccomandazione restituisce, dato un brano, i 10 più affini per
  suono e contenuto del testo

## Strumenti
Python (pandas, NumPy, scikit-learn, SciPy, NLTK, TextBlob, Hugging Face Transformers,
kmodes, UMAP, matplotlib, seaborn, Plotly).
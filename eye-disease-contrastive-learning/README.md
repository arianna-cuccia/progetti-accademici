# Diagnosi di patologie oculari con apprendimento contrastivo supervisionato

Classificazione di immagini del fondo oculare in quattro classi (cataratta, retinopatia
diabetica, glaucoma, normale) confrontando una baseline supervisionata con un framework
a due stadi di Hard Negative Supervised Contrastive Learning (HSCL), con analisi
dell'incertezza predittiva ed explainability.
*Progetto di gruppo del corso di Machine e Deep Learning – Laurea Magistrale in
Data Science per le Strategie Aziendali, Università della Calabria (a.a. 2025/26).*

## Autori
Arianna Cuccia, Maria Rosaria Lirangi

## Dati
Dataset pubblico Kaggle [Eye Diseases Classification](https://www.kaggle.com/datasets/gunavenkatdoddi/eye-diseases-classification):
4.217 immagini del fondo oculare in 4 classi, suddivise in training (70%),
validazione (10%) e test (20%).

## Metodologia
**Pre-processing**
- Ritaglio automatico della retina con padding quadrato, equalizzazione CLAHE,
  ridimensionamento a 224×224 e data augmentation

**Baseline**
- EfficientNet-B0 pre-addestrata su ImageNet (transfer learning con backbone congelato)
  e Cross-Entropy Loss; iperparametri ottimizzati con Optuna (ottimizzazione bayesiana)

**Framework HSCL a due stadi**
- Stage 1: addestramento dell'encoder EfficientNet-B0 con una Supervised Contrastive
  Loss pesata sugli hard negatives, projection head con normalizzazione L2 e
  monitoraggio della qualità delle rappresentazioni con K-NN
- Stage 2: linear probing sulle rappresentazioni apprese, con grid search e
  5-fold cross-validation stratificata

**Affidabilità e interpretabilità**
- Quantificazione dell'incertezza: Temperature Scaling, Test-Time Augmentation,
  Conformal Prediction
- Analisi geometrica dello spazio latente (distanze del coseno e di Mahalanobis
  dai centroidi di classe) per individuare i casi atipici
- Explainability: Grad-CAM, Integrated Gradients, LIME; visualizzazione t-SNE degli embedding

## Risultati principali
| Metrica | Baseline | HSCL |
|---|---|---|
| Accuratezza sul test set | 82,1% | **93,7%** |
| ECE dopo Temperature Scaling | 4,16% | **3,85%** |
| Brier Score (TTA) | 0,268 | **0,158** |
| Disaccordo tra predizioni (TTA) | 14,3% | **6,7%** |
| Dimensione media dei prediction set (copertura target 95%) | 2,04 | **1,09** |

- Le pazienti e i pazienti malati classificati erroneamente come sani scendono
  da 39 a 22 (−43%)
- La t-SNE mostra cluster di classe più compatti e separati con HSCL
- Le predizioni errate hanno una distanza di Mahalanobis dal centroide di classe
  circa doppia rispetto a quelle corrette

## Strumenti
Python, PyTorch, torchvision, Optuna, scikit-learn, MAPIE, torch-uncertainty,
pytorch-grad-cam, Captum, LIME, OpenCV.
## Struttura della cartella
- `code/eye_disease_hscl.ipynb` – notebook completo con codice e risultati
- `report/paper.pdf` – relazione in formato articolo scientifico
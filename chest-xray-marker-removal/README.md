# Deep learning per radiografie toraciche: classificazione, localizzazione e rimozione dei marker

Pipeline end-to-end per individuare e rimuovere i marker radiopachi (lettere L/R,
frecce, annotazioni) dalle radiografie toraciche: artefatti che le reti neurali
tendono a usare come scorciatoie decisionali (shortcut learning).
Il progetto include una dashboard Power BI sulla mortalità per BPCO nel mondo.
*Progetto di gruppo del corso di Data Analytics for Business – Laurea Magistrale in Data Science
per le Strategie Aziendali, Università della Calabria (a.a. 2025/26).*

## Autori
Arianna Cuccia, Samuele Girovasi, Francesca Paola

## Dati
- **Radiografie:** dataset "Lung Markers", 5.601 radiografie toraciche (derivate dal
  dataset pubblico NIH ChestX-ray14) in due classi, con e senza marker, fortemente
  sbilanciate.
- **Dashboard:** dati di mortalità per BPCO della WHO Mortality Database (OMS).

## Pipeline del progetto
1. **Revisione delle etichette:** analisi dello spazio latente (feature ResNet50, PCA,
   t-SNE), confronto tra K-NN e K-Means per individuare le etichette sospette e
   revisione manuale mirata di 1.355 immagini; dataset finale di 5.588 radiografie
   (1.181 con marker)
2. **Classificazione:** ResNet50 ed EfficientNet-B0 con fine-tuning in due fasi
   (iperparametri ottimizzati con Optuna, loss pesata per lo sbilanciamento, mixed
   precision); SVM, Random Forest e XGBoost su feature ResNet50 ridotte con PCA;
   ensemble con weighted soft voting
3. **Localizzazione dei marker:** confronto tra Grad-CAM, Grad-CAM + Segment Anything
   Model (SAM), SHAP e object detection con YOLOv8 (addestrato su 200 immagini
   annotate manualmente su Roboflow)
4. **Rimozione dei marker:** inpainting con l'algoritmo di Telea guidato da YOLOv8,
   ripetuto in modo iterativo per intercettare i marker residui
5. **Validazione:** verifica di quante immagini "ripulite" non vengono più
   riconosciute come contenenti marker dal classificatore

## Risultati principali
| Modello | F1 (marker) | ROC-AUC |
|---|---|---|
| ResNet50 | 0,91 | 0,993 |
| EfficientNet-B0 | 0,64 | 0,907 |
| SVM | 0,75 | 0,947 |
| XGBoost | 0,69 | 0,922 |
| Random Forest | 0,68 | 0,910 |
| **Ensemble (soft voting pesato)** | **0,92** | **0,995** |

- YOLOv8 localizza i marker con mAP50 = 0,988, precision 0,962 e recall 0,941
- Dopo l'inpainting, il 69,6% delle radiografie con marker non viene più riconosciuto
  come tale dal classificatore

## Dashboard Power BI
Tre pagine di analisi della mortalità per broncopneumopatia cronica ostruttiva (BPCO):
- **Geografica:** mappa mondiale del tasso di mortalità e classifica dei paesi
- **Demografica:** decessi e tassi per sesso e fascia d'età
- **Temporale:** andamento storico dei decessi e confronto tra tasso grezzo e
  tasso standardizzato per età

## Strumenti
Python, PyTorch, torchvision, scikit-learn, XGBoost, Optuna, Ultralytics YOLOv8,
Segment Anything (SAM), SHAP, OpenCV, Roboflow, Power BI

## Struttura della cartella
- `code/chest_xray_markers.ipynb` – notebook completo della pipeline
- `powerbi/dashboard_mortalita_bpco.pbix` – dashboard Power BI
- `report/relazione.pdf` – relazione completa
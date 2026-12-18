require(SensoMineR)

library(rgl)
library(ggplot2)
library(ggcorrplot)
library(e1071)
library(MASS)
library(SensoMineR)
library(dplyr)
library(readr)
library(stringr)
library(tidyr)
library(scales)
library(ca)

data <- read.delim("wines1.txt", header=T)


# ANALISI DESCRITTIVE

#1. Summary generale delle variabili
summary(data[,2:14])

# 2. Grafici delle funzioni di densità di ciascuna delle variabili differenziate per classe di vino
data_df<- data[1:14]
data_df$Classificazione <- as.factor(data_df$Classificazione)

variabili_da_plottare <- names(data_df)[-1]

for (var in variabili_da_plottare) {
  p <- ggplot(data_df, aes(x = .data[[var]])) +
    geom_density(aes(fill = Classificazione), 
                 alpha = 0.6,    
                 bw = "nrd0") +  
    scale_fill_brewer(palette = "Set1", name = "Classe") +
    labs(
      title = paste("Funzione di densità di", var, "per classe"),
      x = var,
      y = "Densità"
    ) +
    theme_minimal() +
    theme(
      plot.title = element_text(hjust = 0.5, size = 14),
      legend.position = "right"
    )

  print(p)
}
rm(data_df)
rm(p)

# 3. Matrice di correlazione

data_corr <- data[, 2:14]
cor_matrix <- cor(data_corr)

p_heatmap <- ggcorrplot(
  cor_matrix,
  hc.order = TRUE,    
  type = "lower",     
  lab = TRUE,         
  lab_size = 3.5,
  colors = c("#3366FF", "white", "#FF3333"), 
  title = "Heatmap della matrice di correlazione"
) +
  theme(plot.title = element_text(hjust = 0.5, size = 14))

print(p_heatmap)

rm(data_corr)
rm(cor_matrix)
rm(p_heatmap)

# 4. Grafici a barre per la frequenza assoluta di apprezzamento per classe di vino per ciascuna delle categorie di individui
tabella_contingenza_sex <- data %>%
  select(Classificazione, F, M) %>%
  group_by(Classificazione) %>%
  summarise(
    F = sum(F),
    M = sum(M)
  )

tabella_contingenza_age <- data %>%
  select(Classificazione, Eta18_25, Eta25.40, Eta_sup40) %>%
  group_by(Classificazione) %>%
  summarise(
    Eta18_25 = sum(Eta18_25),
    Eta25_40 = sum(Eta25.40),
    Eta_sup40 = sum(Eta_sup40)
  )

tabella_contingenza_sex$Classificazione <- as.factor(tabella_contingenza_sex$Classificazione)
tabella_contingenza_age$Classificazione <- as.factor(tabella_contingenza_age$Classificazione)

data_long_sex <- tabella_contingenza_sex %>%
  pivot_longer(
    cols = -Classificazione,
    names_to = "Gruppo",
    values_to = "Frequenza"
  )

data_long_age <- tabella_contingenza_age %>%
  pivot_longer(
    cols = -Classificazione,
    names_to = "Gruppo",
    values_to = "Frequenza"
  )

p_stacked_sex <- ggplot(data_long_sex, aes(x = Classificazione, y = Frequenza, fill = Gruppo)) +
  geom_col(position = "dodge") +
  scale_fill_manual(values = c("F" = "pink", "M" = "blue")) +

  labs(
    title = "Frequenza assoluta di apprezzamento per classe di vino",
    x = "Classe di vino",
    y = "Frequenza assoluta",
    fill = "Gruppo"
  ) +
  theme_minimal() +
  theme(plot.title = element_text(hjust = 0.5, size = 14))

print(p_stacked_sex)

p_stacked_age <- ggplot(data_long_age, aes(x = Classificazione, y = Frequenza, fill = Gruppo)) +
  geom_col(position = "dodge") +
  scale_fill_brewer(palette = "Set1") + 
  labs(
    title = "Frequenza assoluta di apprezzamento per classe di vino",
    x = "Classe di vino",
    y = "Frequenza assoluta",
    fill = "Gruppo"
  ) +
  theme_minimal() +
  theme(plot.title = element_text(hjust = 0.5, size = 14))

print(p_stacked_age)

rm(data_long_age)
rm(data_long_sex)
rm(tabella_contingenza_age)
rm(tabella_contingenza_sex)
rm(p_stacked_age)
rm(p_stacked_sex)

# Per rispondere alla prima traccia utlizziamo solo una parte di dataset
d <- data[, 2:14]

# Standardizziamo i dati
d_st <- scale(d)

# Matrice delle distanze
dist <- dist(d_st)
dist
?cmdscale


# Scaling multidimensionale metrico - 2 dimensioni (usando tutti i punti)
mds_metrico2 <- cmdscale(dist, 2, eig=T)

classi <- as.factor(data[,1])
colori_classi <- c("black", "orange", "blue", "red", "green")
par(mar = c(5, 4, 4, 7) + 0.1)

plot(mds_metrico2$points, type="p", cex=0.8, 
     col=colori_classi[classi],
     main="MDS metrico bidimensionale", xlab="dim1", ylab="dim2")

legend("topright", 
       inset = c(-0.2, 0), 
       legend = levels(classi), 
       col = colori_classi, 
       pch = 1,
       xpd = TRUE,        
       title = "Classi")
abline(v=0, h=0)

par(mar = c(5,4,4,2)+0.1)
# Verifica del fatto che i dati siano centrati
apply(mds_metrico2$points,2,mean)   # Sono valori molto prossimi allo 0

# Scree Plot
autov <- mds_metrico2$eig
plot(seq(1,10,1), autov[1:10], type="o", xlab="Numero di componenti", ylab=expression(lambda[k]))

# Percentuale di variabilità spiegata al variare del numero di componenti
G <- NULL
for (i in 1:10) {
  G[i] <- sum(autov[1:i])/sum(abs(autov))
}
G

plot(seq(1,10,1), G*100, type="o", 
     xlab="Numero di componenti", ylab="Proporzione di variabilità spiegata [%]", 
     ylim=c(min(G*100), 105))
text(seq(1,10,1), G*100, round(G*100, 2), pos=3, cex=0.5)
abline(h = 100, col = "blue", lty = 2)

# Scaling multidimensionale metrico - 3 dimensioni (usando tutti i punti)
mds_metrico3 <- cmdscale(dist, 3, eig=T)
X3 <- mds_metrico3$points
### Plot in 3 dimensioni
plot3d(X3, xlab="dim1", ylab="dim2", zlab="dim3", 
       col=colori_classi[classi])
grid3d(side="x", at=list(x=0))
grid3d(side="z", at=list(z=0))

legend3d("topright",legend = c(1:5), col = colori_classi, pch = 16, 
         cex = 0.8,bty = "n")


### Aggregazione dei vini appartenenti a ciascuna classe
nomi_variabili <- colnames(d) 

matr_sk <- matrix(
  nrow = 5, 
  ncol = length(nomi_variabili),
  dimnames = list(c(1:5), nomi_variabili)
)


for (classe in c(1:5)) {
  dati_classe_corrente <- d[data$Classificazione == classe, ]
  
  for (variabile in nomi_variabili) {
    skew <- skewness(dati_classe_corrente[[variabile]])
    matr_sk[as.character(classe), variabile] <- skew
  }
}

matr_sk


matr_med <- matrix(
  nrow = 5, 
  ncol = length(nomi_variabili),
  dimnames = list(c(1:5), nomi_variabili) 
)

for (classe in c(1:5)) {
  dati_classe_corrente <- d[data$Classificazione == classe, ]
  
  for (variabile in nomi_variabili) {
    skew <- matr_sk[as.character(classe), variabile]
    vett <- dati_classe_corrente[[variabile]]
 
    if (abs(skew) > 0.5) {
      stat <- median(vett)
      
    } else {
      stat <- mean(vett)
    }

    matr_med[as.character(classe), variabile] <- stat
  }
}

matr_med



##### Analisi con i 5 punti corrispondenti alle classi
# Scaling multidimensionale metrico - 2 dimensioni
matr_medst <- scale(matr_med)
dist_cl <- dist(matr_medst)
nomi_classi <- c("Classe 1", "Classe 2", "Classe 3", "Classe 4", "Classe 5") 
names(dist_cl)<- nomi_classi

mds_metr2 <- cmdscale(dist_cl, 2, eig=T)

plot(mds_metr2$points, type="n", main="MDS metrico bidimensionale per le 5 classi di vino",
     xlab="dim1", ylab="dim2")
text(mds_metr2$points, labels=names(dist_cl), cex=0.8)
abline(v=0, h=0)


# Scree Plot
autov <- mds_metr2$eig
plot(seq(1,5,1), autov, type="o", xlab="Numero di componenti", ylab=expression(lambda[k]))

# Il gomito dello Scree Plot è evidente in corrispondenza di un numero di
# componenti pari a 3

# Percentuale di varianza spiegata al variare del numero di componenti
G <- NULL
for (i in 1:5) {
  G[i] <- sum(autov[1:i])/sum(abs(autov))
}
G
### aggiungere al grafico i punti visibili e aggiungere etichette delle percentuali ai punti
plot(seq(1,5,1), G*100, type="o", 
     xlab="Numero di componenti", ylab="Proporzione di variabilità spiegata [%]",
     ylim=c(min(G*100), 105))
text(seq(1,5,1), G*100, round(G*100, 2), pos=3, cex=0.5)
abline(h = 100, col = "blue", lty = 2)

# Scaling multidimensionale metrico - 3 dimensioni
mds_metr3 <- cmdscale(dist_cl, 3, eig=T)
coord3 <- mds_metr3$points

plot3d(coord3, xlab="dim1", ylab="dim2", zlab="dim3", col="blue")
grid3d(side="x", at=list(x=0))
grid3d(side="z", at=list(z=0))
text3d(coord3, text=names(dist_cl), cex=0.8)



### Analisi in componenti principali

acp <- prcomp(matr_med, center=T, scale=T)

plot(acp$x[,1:2], type="n", main="ACP bidimensionale per le 5 classi di vino",
     xlab="dim1", ylab="dim2")
text(acp$x[,1:2], labels=names(dist_cl), cex=0.8)
abline(v=0, h=0)

# Verifica
round(acp$x[,1:3],3) == round(mds_metr3$points,3)

# Individuare le variabili che influenzano maggiormente ciascun 
# asse in base a quali siano i valori assoluti più alti nella 
# matrice rotation
acp$rotation[,1:2]

# Guardare pure ai valori in questa matrice
matr_med


# MDS NON METRICO
mds_nm <- isoMDS(dist_cl) 
mds_nm

# Anche se diminuiamo di molto il valore di tol (1e-7) la differenza 
# di stress non diminuisce di molto, non si riescono a ottenere 
# valori migliori

plot(mds_nm$points, type="n", xlab="dim1", ylab="dim2", 
     main="MDS Non Metrico per le classi di vini")
text(mds_nm$points, labels=names(dist_cl), cex=0.8)
abline(v=0, h=0)     

round(mds_nm$points,2) == round(mds_metr2$points,2)

# Grafico di Shepard: verificare l'accordo che c'è tra disparità e 
# distanze

sh <- Shepard(dist_cl, mds_nm$points)

# Sull'asse delle ascisse le distanze e sull'asse delle ordinate le 
# disparità
plot(sh$y, sh$yf, cex=0.7, pch=18)
# Aggiungiamo la retta di regressione derivata da un modello lineare
abline(lm(sh$yf ~ sh$y), col="red") 

# Squared Correlation
cor(sh$y, sh$yf)^2
# Prova del fatto che su questo dataset basta usare l'MDS metrico


## Seconda parte

# MDS per differenze individuali


### Analisi delle corrispondenze

# Creazione della tabella delle contingenze
dati_preferenze <- data[, c("Classificazione", "F", "M", "Eta18_25", "Eta25.40", "Eta_sup40")]

tab_cont <- dati_preferenze %>%
  group_by(Classificazione) %>%
  summarize(
    Femmine = sum(F),
    Maschi = sum(M),
    Eta_18_25 = sum(Eta18_25),
    Eta_25_40 = sum(Eta25.40),
    Eta_sup_40 = sum(Eta_sup40)
  )

tab_cont <- tab_cont[, -1] 
tab_cont <- as.data.frame(tab_cont)
rownames(tab_cont) <- c(1:5)
fit <- ca(tab_cont)
ls(fit)

fit

summary(fit)

plot(fit)

par(mfrow=c(1,2))
plot(fit, map="rowprincipal")

pos_row <- c(4, 3, 4, 1, 4)
plot(summary(fit)$rows[,5]/1000, summary(fit)$rows[,8]/1000,
     xlim = c(-2, 2), ylim = c(-2, 2), col="blue", pch=20,
     xlab=paste("Dim. 1 (", round(summary(fit)$scree[1,3],2), "%)"),
     ylab=paste("Dim. 2 (", round(summary(fit)$scree[2,3],2), "%)"), 
     main=("Rappresentazione dei punti nello spazio dei profili riga")
)
text(summary(fit)$rows[,5]/1000, summary(fit)$rows[,8]/1000, pos=pos_row, offset=0.4, rownames(tab_cont), cex=0.7, col="blue")

points(fit$colcoord, col="red", pch=17)   
text(fit$colcoord+0.2, colnames(tab_cont), cex=0.7, col="red")
abline(v=0, h=0)

par(mfrow=c(1,2))
plot(fit, map="colprincipal")
#pos=1(sotto), 2(sinistra), 3(sopra), 4(destra)
pos_col <- c(4, 1, 1, 2, 3)
plot(summary(fit)$columns[,5]/1000, summary(fit)$columns[,8]/1000,
     xlim = c(-2, 2), ylim = c(-2, 2), col="red", pch=17,
     xlab=paste("Dim. 1 (", round(summary(fit)$scree[1,3],2), "%)"),
     ylab=paste("Dim. 2 (", round(summary(fit)$scree[2,3],2), "%)"),
     main=("Rappresentazione dei punti nello spazio dei profili colonna")
)
text(summary(fit)$columns[,5]/1000, summary(fit)$columns[,8]/1000, 
     colnames(tab_cont), pos=pos_col, offset=0.4, cex=0.7, col="red")

points(fit$rowcoord, col="blue", pch=20, cex=1.5)   
text(fit$rowcoord+0.1, rownames(tab_cont), cex=0.7, col="blue")
abline(v=0, h=0)

# Mappa simultanea

# Confronto tra mappa simultanea generata dalla funzione plot(fit) e quella costruita attraverso l'osservazione dei dati di fit
par(mfrow=c(1,2))
plot(fit)
plot(summary(fit)$columns[,5]/1000, summary(fit)$columns[,8]/1000,
     xlim = c(-0.10, 0.10), ylim = c(-0.10, 0.10), col="red", pch=17,
     xlab=paste("Dim. 1 (", round(summary(fit)$scree[1,3],2), "%)"),
     ylab=paste("Dim. 2 (", round(summary(fit)$scree[2,3],2), "%)"),
     main=("Rappresentazione simultanea dei punti")
)
text(summary(fit)$columns[,5]/1000+0.010, summary(fit)$columns[,8]/1000+0.010, 
     colnames(tab_cont), cex=0.7, col="red")

points(summary(fit)$rows[,5]/1000, summary(fit)$rows[,8]/1000, col="blue", pch=20, cex=1.5)   
text(summary(fit)$rows[,5]/1000+0.005, summary(fit)$rows[,8]/1000+0.005, rownames(tab_cont), cex=0.7, col="blue")
abline(v=0, h=0)

par(mfrow=c(1,1))

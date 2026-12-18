# Librerie
library(partykit)
library(CHAID)
require(rpart)
library(rpart.plot) 
require(randomForest)
require(kernlab)
require(adabag)
library(ggplot2)
library(discretization)

# Funzioni utili:
accuracy <- function(tab) {
  valore_accuracy <- sum(diag(tab))/sum(tab)
  return(valore_accuracy)
}

# Modifica del dataset wines in base alla nuova classificazione
data <- read.delim("wines1.txt", header=T)

str(data)

data$class_new <- cut(data$Classificazione, 
                          breaks = c(0, 2, 3, 5), 
                          labels = c("1-2", "3", "4-5"))

data <- data[,c(20,2:14)]

###############################################################################
################################  CHAID #######################################
###############################################################################

### Discretizzazione delle variabili (tecnica non supervisionata: quantili)

# Ricordare che è stata effettuata la prova con i quartili, ma la soluzione
# più efficiente è quella con i terzili

data_new <- data

colonne <- 2:14

tab_tagli <- matrix(NA, nrow = length(colonne), ncol = 4)

rownames(tab_tagli) <- names(data_new)[colonne]
colnames(tab_tagli) <- c("Min", "33.3% (T1)", "66.6% (T2)", "Max")

k <- 1
for (i in colonne) {
  
  punti_taglio <- unique(quantile(data_new[, i], probs = seq(0, 1, length.out = 4)))

  tab_tagli[k, 1:length(punti_taglio)] <- punti_taglio
  
  data_new[, i] <- cut(data[, i], 
                       breaks = punti_taglio, 
                       include.lowest = TRUE, 
                       labels = c("Basso", "Medio", "Alto"))
  
  data_new[, i] <- as.factor(data_new[, i])
  
  k <- k + 1
}

tab_tagli

head(data_new)

### Applicazione CHAID
ctrl <- chaid_control(
  minsplit = 20,    
  minbucket = 7,   
  alpha2 = 0.05,    
  alpha4 = 0.05     
)

chaid_tree <- chaid(class_new ~ ., data = data_new, control = ctrl)

plot(chaid_tree,
     gp = gpar(fontsize = 7))

predizioni <- predict(chaid_tree)

### Introduzione della possibilità di disaggregare modalità di variabili 
### aggregate nelle iterazioni precedenti

ctrl2 <- chaid_control(
  alpha2 = 0.05,  
  alpha3=0.04,   # Bisogna rispettare il vincolo alpha3 < alpha2 per evitare loop
  alpha4 = 0.05     
)

chaid_tree2 <- chaid(class_new ~ ., data = data_new, control = ctrl2)

plot(chaid_tree2,
     gp = gpar(fontsize = 7))
# Il risultato non cambia rispetto al caso senza algoritmo di disaggregazione


## Matrice di confusione
mat_conf <- table(Osservato = data_new$class_new, 
                            Predetto = predizioni)
print(mat_conf)

chaid_accuracy <- accuracy(mat_conf)
chaid_err <- 1 - chaid_accuracy
chaid_err

### Divisione del dataset in training e test set (train/test : 70/30%)
set.seed(123)
n_train <- round(0.70*nrow(data_new))

index <- sample(1:nrow(data_new), n_train)
train <- data_new[index,]
test <- data_new[-index,]

# Diminuiamo i parametri perchè lavoriamo con meno dati
ctrl_train <- chaid_control(
  minsplit = 15,    
  minbucket = 5,   
  alpha2 = 0.05,    
  alpha4 = 0.05     
)

chaid_tree.tr <- chaid(class_new ~ ., data = train, control = ctrl_train)

pred.test <- predict(chaid_tree.tr, newdata = test)

mat_conf.test <- table(Osservato = test$class_new, 
                                 Predetto = pred.test)
mat_conf.test

chaid_accuracy.test <- accuracy(mat_conf.test)
chaid_err.test <- 1 - chaid_accuracy.test
chaid_err.test
names(data)


### Valutazione del tasso di errata classificazione con la Cross Validation (k-fold, con k=10)

set.seed(123) 
K <- 10       # Numero di folds

ctrl <- chaid_control(
  minsplit = 15,    
  minbucket = 5,   
  alpha2 = 0.05,    
  alpha4 = 0.05      
)

folds <- sample(rep(1:K, length.out = nrow(data_new)))

cv_errors <- numeric(K)

# Ciclo di Cross Validation
for (i in 1:K) {
  test_indices <- which(folds == i)
  
  cv_test  <- data_new[test_indices, ]
  cv_train <- data_new[-test_indices, ]
  
  modello_cv <- chaid(class_new ~ ., data = cv_train, control = ctrl)
  
  predizioni <- predict(modello_cv, newdata = cv_test)
  mat_conf <- table(Osservato = cv_test$class_new, 
                    Predetto = predizioni)
  errore_fold <- 1-accuracy(mat_conf)
  cv_errors[i] <- errore_fold
}

cv_errors

mean_cv_error.chaid <- mean(cv_errors)
mean_cv_error.chaid
sd_cv_error.chaid <- sd(cv_errors)
sd_cv_error.chaid


### Test del Chi-Quadro sulle variabili

indici <- 2:14
nomi_var <- names(data_new)[indici]

ris <- matrix(NA, nrow = length(indici), ncol = 2)

rownames(ris) <- nomi_var
colnames(ris) <- c("Chi-Sq", "p-value")

for (i in 1:length(indici)) {
  
  var_corr <- data_new[, indici[i]]
  
  test <- chisq.test(data_new$class_new, var_corr)
  
  ris[i, 1] <- test$statistic  
  ris[i, 2] <- test$p.value    
}

ris 

ris_ordinato <- ris[order(ris[, "p-value"]), ]
ris_ordinato








### Discretizzazione delle variabili (tecnica supervisionata: MDLP)

# Preparazione dataframe per MDLP (Solo var. chimiche + Target alla fine)
data_prep <- data[,c(2:14,1)] 
head(data_prep)

disc_result <- mdlp(data_prep)
data_mdlp <- disc_result$Disc.data


# Se una variabile ha 1 solo livello, MDLP l'ha giudicata inutile -> La rimuoviamo.

cols_to_keep <- c()

for(col_name in names(data_mdlp)[1:(ncol(data_mdlp)-1)]) {
  
  n_levels <- length(unique(data_mdlp[[col_name]]))
  
  if(n_levels > 1) {
    # Se ha almeno 2 livelli, è utile. La convertiamo in factor e la teniamo.
    data_mdlp[[col_name]] <- as.factor(data_mdlp[[col_name]])
    cols_to_keep <- c(cols_to_keep, col_name)
  } 
}

data_mdlp <- data_mdlp[, c(cols_to_keep, "class_new")]
# Nessuna variabile è stata scartata


## Punti di taglio scelti dall'algoritmo

for (i in 1:length(disc_result$cutp)) {
  
  nome_var <- names(data_mdlp)[i]
  tagli <- disc_result$cutp[[i]]
  
  tagli_arr <- round(as.numeric(tagli), 3)
  cat(paste("Variabile: ", nome_var, " -> Tagli a: ", 
            paste(tagli_arr, collapse = ", "), "\n"))
}

# Rendiamo fattori tutte le variabili
data_mdlp[] <- lapply(data_mdlp, as.factor)
str(data_mdlp)


### Costruzione albero CHAID - intero dataset
ctrl <- chaid_control(minsplit = 20, 
                      minbucket = 7, 
                      alpha2 = 0.05, 
                      alpha4 = 0.05)
chaid_tree.mdlp <- chaid(class_new ~ ., data = data_mdlp, control = ctrl)

plot(chaid_tree.mdlp,
     gp = gpar(fontsize = 7))

pred.mdlp <- predict(chaid_tree.mdlp, newdata = data_mdlp)
mat_conf.mdlp <- table(Osservato = data_mdlp$class_new, 
                       Predetto = pred.mdlp)
mat_conf.mdlp

chaid_accuracy.mdlp <- accuracy(mat_conf.mdlp)
chaid_err.mdlp <- 1 - chaid_accuracy.mdlp

## Suddivisione in training set e test set

train_raw <- data_prep[index, ]
test_raw  <- data_prep[-index, ]

disc_result_train <- mdlp(train_raw)

train_mdlp <- disc_result_train$Disc.data

test_mdlp <- test_raw # Creiamo una copia da trasformare
cut_points <- disc_result_train$cutp # Estraiamo i punti di taglio

# Ciclo sulle variabili (escludendo l'ultima che è la classe)
for (i in 1:(ncol(test_raw) - 1)) {
  
  col_name <- names(test_raw)[i]
  cuts <- cut_points[[i]]

  if (length(cuts) == 1 && cuts == "All") {
    test_mdlp[[col_name]] <- factor(rep("All", nrow(test_mdlp)))
  } else {
    breaks_vec <- c(-Inf, as.numeric(cuts), Inf)
    test_mdlp[[col_name]] <- cut(test_raw[[col_name]], 
                                 breaks = breaks_vec, 
                                 labels = FALSE) 
    
    test_mdlp[[col_name]] <- as.factor(test_mdlp[[col_name]])
  }
}

cols_to_keep <- c()

for(col_name in names(train_mdlp)[1:(ncol(train_mdlp)-1)]) {
  
  train_mdlp[[col_name]] <- as.factor(train_mdlp[[col_name]])
  n_levels <- length(levels(train_mdlp[[col_name]]))
  
  if(n_levels > 1) {
    cols_to_keep <- c(cols_to_keep, col_name)
  } 
}

cols_to_keep <- c(cols_to_keep, "class_new")

# Filtriamo entrambi i dataset per avere le stesse colonne
train_mdlp <- train_mdlp[, cols_to_keep]
test_mdlp  <- test_mdlp[, cols_to_keep]

str(train_mdlp)


ctrl_train <- chaid_control(
  minsplit = 15,    
  minbucket = 5,   
  alpha2 = 0.05,    
  alpha4 = 0.05     
)

chaid_tree.mdlp.tr <- chaid(class_new ~ ., data = train_mdlp, 
                            control = ctrl_train)


plot(chaid_tree.mdlp.tr,
     gp = gpar(fontsize = 7))

pred.test <- predict(chaid_tree.mdlp.tr, newdata = test_mdlp)

mat_conf.mdlp.test <- table(Osservato = test_mdlp$class_new, 
                       Predetto = pred.test)
mat_conf.mdlp.test

chaid_accuracy.mdlp.test <- accuracy(mat_conf.mdlp.test)
chaid_err.mdlp.test <- 1 - chaid_accuracy.mdlp.test
chaid_err.mdlp.test





#### MDLP: Cross-Validation

data_prep <- data[, c(2:14, 1)] 

set.seed(123)
K <- 10

folds <- sample(rep(1:K, length.out = nrow(data_prep)))

cv_errors_mdlp <- numeric(K)

ctrl <- chaid_control(minsplit = 15, minbucket = 5, alpha2 = 0.05, alpha4 = 0.05)

for (i in 1:K) {
  
  test_indices <- which(folds == i)
  
  cv_train_raw <- data_prep[-test_indices, ]
  cv_test_raw <- data_prep[test_indices, ]
  
  disc_result_cv <- mdlp(cv_train_raw)
  cv_train_disc <- disc_result_cv$Disc.data
  
  cv_test_disc <- cv_test_raw 
  cut_points <- disc_result_cv$cutp
  
  for (j in 1:(ncol(cv_test_raw) - 1)) {
    
    col_name <- names(cv_test_raw)[j]
    cuts <- cut_points[[j]]
    
    if (length(cuts) == 1 && cuts == "All") {
      cv_test_disc[[col_name]] <- factor(rep("All", nrow(cv_test_disc)))
    } else {
      # Creiamo intervalli: (-Inf, taglio1, taglio2, ..., +Inf)
      breaks_vec <- c(-Inf, as.numeric(cuts), Inf)
      
      # Applichiamo i tagli al test set
      cv_test_disc[[col_name]] <- cut(cv_test_raw[[col_name]], 
                                      breaks = breaks_vec, 
                                      labels = FALSE)
      
      cv_test_disc[[col_name]] <- as.factor(cv_test_disc[[col_name]])
    }
  }

  cols_to_keep <- c()
  
  for(col_name in names(cv_train_disc)[1:(ncol(cv_train_disc)-1)]) {

    cv_train_disc[[col_name]] <- as.factor(cv_train_disc[[col_name]])
    
    if(length(levels(cv_train_disc[[col_name]])) > 1) {
      cols_to_keep <- c(cols_to_keep, col_name)
    }
  }
  
  cols_to_keep <- c(cols_to_keep, "class_new")
  
  train_final_cv <- cv_train_disc[, cols_to_keep]
  test_final_cv  <- cv_test_disc[, cols_to_keep]
  
  train_final_cv$class_new <- as.factor(train_final_cv$class_new)
  test_final_cv$class_new  <- as.factor(test_final_cv$class_new)
  

  # Addestramento del modello
  modello_cv <- chaid(class_new ~ ., data = train_final_cv, control = ctrl)
  
  # Predizione
  predizioni <- predict(modello_cv, newdata = test_final_cv)
  
  # Calcolo Errore
  mat_conf <- table(Osservato = test_final_cv$class_new, Predetto = predizioni)
  
  accuracy_fold <- sum(diag(mat_conf)) / sum(mat_conf)
  cv_errors_mdlp[i] <- 1 - accuracy_fold
}

# Risultati finali
mean_error_mdlp <- mean(cv_errors_mdlp)
mean_error_mdlp
sd_error_mdlp <- sd(cv_errors_mdlp)
sd_error_mdlp







###############################################################################
#########  CREAZIONE ALBERO DI CLASSIFICAZIONE (Classification Tree) ##########
###############################################################################

set.seed(123)
class_tree <- rpart(class_new ~ .,
                    data=data, method="class", model=T,
                    control=rpart.control(cp=0))

summary(class_tree)

rpart.plot(class_tree, main = "Albero di Classificazione completo (Unpruned)",
           type = 5, extra = 104, under = F, cex=0.7)

class_tree$cptable

printcp(class_tree)
plotcp(class_tree) # Grafico del decrescimento dell'errore relativo


opt <- class_tree$cptable[which.min(class_tree$cptable[, "xerror"]), "CP"]
opt

class_tree_opt <- prune(class_tree, cp=opt)

rpart.plot(class_tree_opt, main = "Albero di Classificazione completo (pruned)",
           type = 5, under = F, uniform=T, cex=0.6)


ct.pred <- predict(class_tree_opt, subset(data, select=-class_new), 
                   type="class")

print(ct.conf_mat <- table(ct.pred, data$class_new))


ct.accuracy <- accuracy(ct.conf_mat)
ct.tasso_err <- 1- ct.accuracy









########################################################################################
### Addestramento dei modelli sul solo training set 
###(proporzione train/test set 70/30%)
set.seed(123)
n_train <- round(0.70*nrow(data))

index <- sample(1:nrow(data), n_train)
data.train <- data[index,]
data.test <- data[-index,]

num.var <- ncol(data)


###############################################################################
####################  ALBERO DI CLASSIFICAZIONE  ##############################
###############################################################################
set.seed(123)
class_tree2 <- rpart(class_new ~ .,
                     data=data.train, method="class", model=T,
                     control=rpart.control(cp=0))

rpart.plot(class_tree2, main = "Albero di Classificazione completo (Unpruned)",
           type = 5, extra = 104, under = F, cex=0.6)

opt2 <- class_tree2$cptable[which.min(class_tree2$cptable[, "xerror"]), "CP"]
opt2

class_tree_opt2 <- prune(class_tree2, cp=opt2)

rpart.plot(class_tree_opt2, main = "Albero di Classificazione completo (pruned)",
           type = 5, under = F, uniform=T, cex=0.6)


ct2.pred <- predict(class_tree_opt2, subset(data.test, select=-class_new), 
                    type="class")

print(ct2.conf_mat <- table(ct2.pred, data.test$class_new))

ct2.accuracy <- accuracy(ct2.conf_mat)
ct2.tasso_err <- 1-ct2.accuracy

########################################################################################
######################################### BAGGING   ####################################
########################################################################################

set.seed(12)
bg.mod <- randomForest(class_new ~ ., data=data.train,
                       mtry=num.var-1, ntree=500,
                       proximity=T, importance=T,
                       xtest=subset(data.test, select=-class_new), 
                       ytest=data.test$class_new)

### Evoluzione del Test Error e dell'errore OOB all'aumentare del numero di alberi

bg.err_oob  <- bg.mod$err.rate[,1]       
bg.err_test <- bg.mod$test$err.rate[,1]  

# Necessario per evitare che una delle due linee esca dai bordi del grafico
y_range <- range(c(bg.err_oob, bg.err_test))

plot(bg.err_oob, type="l", lwd=2, col="blue",
     ylim = y_range,                    
     main = "Evoluzione dell'errore nel Bagging: OOB vs Test", 
     xlab = "Numero di alberi", 
     ylab = "Error Rate")

lines(bg.err_test, col="orange", lwd=2) 


legend("topright",                      
       legend = c("OOB Error", "Test Error"),
       col = c("blue", "orange"),                 
       lwd = 2,
       cex = 0.7,       
       y.intersp = 0.5)  

# Importanza delle variabili
varImpPlot(bg.mod, type=2, main="Variable Importance (Bagging)")
## Matrice di confusione
bg.pred <- bg.mod$test$predicted

print(bg.conf_mat <- table(Predetto=bg.pred, Reale=data.test$class_new))

bg.accuracy <- accuracy(bg.conf_mat)
bg.tasso_err <- 1-bg.accuracy
bg.tasso_err

########################################################################################
######################################### RANDOM FOREST  ###############################
########################################################################################

set.seed(12)
rf.mod <- randomForest(class_new ~ ., data=data.train,
                       mtry=sqrt(num.var-1), ntree=700,
                       proximity=T, importance=T,
                       xtest=subset(data.test, select=-class_new), 
                       ytest=data.test$class_new)

### Evoluzione del Test Error e dell'errore OOB all'aumentare del numero di alberi

rf.err_oob  <- rf.mod$err.rate[,1]       
rf.err_test <- rf.mod$test$err.rate[,1]  

# Necessario per evitare che una delle due linee esca dai bordi del grafico
y_range <- range(c(rf.err_oob, rf.err_test))

plot(rf.err_oob, type="l", lwd=2, col="blue",
     ylim = y_range,
     main = "Evoluzione dell'errore nel Random Forest: OOB vs Test", 
     xlab = "Numero di alberi", 
     ylab = "Error Rate")

lines(rf.err_test, col="orange", lwd=2) 

legend("topright",                      
       legend = c("OOB Error", "Test Error"),
       col = c("blue", "orange"),                 
       lwd = 3,
       cex = 0.8,       
       y.intersp = 0.5)  


### Confronto grafico tra Random Forest e Bagging
y_range <- range(c(bg.err_oob, rf.err_oob))

plot(bg.err_oob, type="l", lwd=3, col="purple",
     main="OOB Error in Bagging e in Random Forest", 
     xlab="Numero di alberi", ylab="OOB error rate",
     xlim=c(0,500),
     ylim=y_range)

lines(rf.err_oob, lwd=3, col="green")

legend("topright", 
       legend=c("Bagging", "Random Forest"), 
       col=c("purple", "green"), 
       lwd = 3,
       cex = 0.8,       
       y.intersp = 0.8)

## Importanza delle variabili
varImpPlot(rf.mod, type=2, main="Variable Importance (Random Forest)")

## Confronto di importanza variabili tra Bagging e Random Forest
imp_bg <- data.frame(
  Variabile = rownames(importance(bg.mod)),
  Gini = importance(bg.mod)[, "MeanDecreaseGini"],
  Modello = "Bagging",
  row.names = c(1:13))

imp_rf <- data.frame(
  Variabile = rownames(importance(rf.mod)),
  Gini = importance(rf.mod)[, "MeanDecreaseGini"],
  Modello = "Random Forest",
  row.names = c(1:13))

dati_plot <- rbind(imp_bg, imp_rf)

ordine_variabili <- imp_bg$Variabile[order(imp_bg$Gini)]
dati_plot$Variabile <- factor(dati_plot$Variabile, levels = ordine_variabili)

ggplot(dati_plot, aes(x = Gini, y = Variabile, color = Modello)) +
  geom_point(size = 3) +                        
  scale_color_manual(values = c("purple", "green")) + 
  labs(title = "Confronto importanza delle variabili tra Bagging e Random Forest",
       x = "Mean Decrease Gini",
       y = "Variabili") +
  theme_bw() +                                
  theme(legend.position = "bottom")              


## Matrice di confusione 
rf.pred <- rf.mod$test$predicted

print(rf.mat_conf <- table(rf.pred, data.test$class_new))

rf.accuracy <- accuracy(rf.mat_conf)
rf.tasso_err <- 1-rf.accuracy
rf.tasso_err

########################################################################################
######################################### ADABOOST  ####################################
########################################################################################

set.seed(12)
ada.mod <- boosting(class_new ~ ., data=data.train,
                    boos=T, mfinal=300, 
                    control=rpart.control(maxdepth = 2))
names(ada.mod)

## Importanza delle variabili in Ada boosting

imp_ada <- data.frame(
  Variabile = names(ada.mod$importance),
  Importanza = as.numeric(ada.mod$importance)
)

ggplot(imp_ada, aes(x = Importanza, y = reorder(Variabile, Importanza))) +
  geom_col(fill = "darkred", width = 0.7) +    # geom_col per barre orizzontali
  labs(title = "Variable Importance (AdaBoost)",
       subtitle = "Misura relativa di importanza (Gain pesato)",
       x = "Importanza",
       y = "Variabile") +
  theme_bw() +
  theme(axis.text.y = element_text(size = 10)) # Aumenta leggibilità nomi



### Evoluzione dell'errore sul Test Set

evol.test <- errorevol(ada.mod, newdata = data.test)
ada.err_test  <- evol.test$error 

plot(ada.err_test, 
     type = "l",             
     lwd = 2,                
     col = "red",             
     xlab = "Numero di Iterazioni", 
     ylab = "Test Error",
     main = "Evoluzione dell'errore AdaBoost",
     xlim=c(0,200))

### Matrice di confusione

ada.pred <- predict(ada.mod, subset(data.test, select=-class_new), 
                    type="class")

print(ada.mat_conf <- table(ada.pred$class, data.test$class_new))

ada.accuracy <- accuracy(ada.mat_conf)
ada.tasso_err <- 1-ada.accuracy
ada.tasso_err

### Comparazione tra Bagging, Random Forest e Boosting in base al Test Set Error

plot(ada.err_test, type="l", col="green", lwd=2, 
     main="Confronto Test Error: Bagging vs RF vs Boosting",
     xlab="Numero di Alberi (Iterazioni)", 
     ylab="Tasso di errata classificazione nel Test Set",
     ylim=c(0,0.15)) 

lines(bg.err_test, col="orange", lwd=2)
lines(rf.err_test, col="blue", lwd=2)

# Aggiunta linee tratteggiate finali (livelli di convergenza)
abline(h=ct2.tasso_err, col="red", lwd=1.5, lty=2)

legend("topright", "topright",
       legend=c("Adaptive Boosting", "Bagging", "Random Forest", "Albero di Classificazione standard"),
       col=c("green", "orange", "blue", "red"),
       lwd = 3,
       lty= c(1,1,1,2),
       cex = 0.8,    
       x.intersp = 0.1,
       y.intersp = 0.4,
       text.width = 70)


##################
set.seed(123)
K <- 10
n <- nrow(data_new)

folds <- sample(rep(1:K, length.out = n))

res <- data.frame()

for (k in 1:K) {
  
  test.id  <- which(folds == k)
  train.id <- setdiff(1:n, test.id)
  
  train_b  <- data[train.id, ]
  test_b   <- data[test.id, ]
  
  # Bagging
  bg_b <- randomForest(class_new ~ ., data = train_b,
                       mtry = num.var - 1, ntree = 300)
  bg_pred_b <- predict(bg_b, test_b, type = "class")
  tab_bg <- table(bg_pred_b, test_b$class_new)
  err_bg <- 1 - accuracy(tab_bg)
  res <- rbind(res, data.frame(iter = k, modello = "Bagging", error = err_bg))
  
  # Random Forest
  rf_b <- randomForest(class_new ~ ., data = train_b,
                       mtry = sqrt(num.var - 1), ntree = 300)
  rf_pred_b <- predict(rf_b, test_b, type = "class")
  tab_rf <- table(rf_pred_b, test_b$class_new)
  err_rf <- 1 - accuracy(tab_rf)
  res <- rbind(res, data.frame(iter = k, modello = "Random Forest", error = err_rf))
  
  # AdaBoosting
  ada_b <- boosting(class_new ~ ., data = train_b,
                    boos = TRUE, mfinal = 300, 
                    control = rpart.control(maxdepth = 2))
  
  ada_pred_obj <- predict(ada_b, test_b)
  ada_class <- ada_pred_obj$class
  
  tab_ada <- table(ada_class, test_b$class_new)
  err_ada <- 1 - accuracy(tab_ada)
  res <- rbind(res, data.frame(iter = k, modello = "AdaBoosting", error = err_ada))
}

print(res)

boxplot(error ~ modello, data = res,
        main = "Confronto distribuzione Test Error (10-Fold CV)",
        xlab = "Modello",
        ylab = "Test Error",
        col = c("lightblue", "lightgreen", "salmon"),
        border = "black")

median(res[, "Modello"=="Adaptive Boosting"])
aggregate(error ~ modello, data = res, FUN = median)




#### Tabella riepilogativa
tab_riep <- data.frame(
  Modello = character(),
  Test_Error = numeric()
)


tab_riep <- rbind(tab_riep, data.frame(Modello = "CHAID", Test_Error = chaid_err.test))
tab_riep <- rbind(tab_riep, data.frame(Modello = "Albero di Classificazione", Test_Error = ct2.tasso_err))
tab_riep <- rbind(tab_riep, data.frame(Modello = "Bagging", Test_Error = bg.tasso_err))
tab_riep <- rbind(tab_riep, data.frame(Modello = "Random Forest", Test_Error = rf.tasso_err))
tab_riep <- rbind(tab_riep, data.frame(Modello = "Adaptive Boosting", Test_Error = ada.tasso_err))

tab_riep




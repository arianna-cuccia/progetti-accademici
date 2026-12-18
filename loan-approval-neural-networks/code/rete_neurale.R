library(readr)
library(dplyr)
library(tidyr)
library(ggplot2)
library(ggcorrplot)
library(nnet)
library(NeuralNetTools)
library(scales)
library(caret)
library(pROC)
library(neuralnet)

data <- read.csv("loan_data.csv")
head(data)
str(data)

# Si rendono fattori le variabili categoriali e numeriche le variabili quantitative
data$person_gender <- as.factor(data$person_gender)
data$person_education <- as.factor(data$person_education)
data$person_home_ownership <- as.factor(data$person_home_ownership)
data$loan_intent <- as.factor(data$loan_intent)
data$previous_loan_defaults_on_file <- as.factor(data$previous_loan_defaults_on_file)
data$loan_status <- as.factor(data$loan_status)
data$person_emp_exp <- as.numeric(data$person_emp_exp)
data$credit_score <- as.numeric(data$credit_score)
str(data)

### Identificazione valori mancanti
missing_values_count <- colSums(is.na(data))
missing_values_count 


### Identificazione outliers

# boxplot per ciascuna variabile quantitativa: identificazione outliers
data_numeric <- data[,c(1,4,5,7,9,10,11,12)]
names(data_numeric)
data_numeric_long <- pivot_longer(data_numeric, 
                          cols = everything(), 
                          names_to = "variabile", 
                          values_to = "valore")


plot <- ggplot(data_numeric_long, aes(x = "", y = valore)) + 
  geom_boxplot(fill = "steelblue", alpha = 0.8) +
  facet_wrap(~ variabile,   
             scales = "free_y",  
             ncol = 4) +         
  
  labs(
    title = "Boxplot delle Variabili Numeriche del Dataset",
    subtitle = "Ogni pannello ha una scala Y indipendente",
    y = "Valore",
    x = ""                      
  ) +
  
  theme_minimal() +              
  theme(
    axis.text.x = element_blank(), 
    axis.ticks.x = element_blank(), 
    strip.text = element_text(face = "bold") 
  )

print(plot)

### Eliminazione degli outliers
data <- data %>%
  filter(
    person_age <= 100,
    person_emp_exp <= 65,
    person_income < 5000000 
  )

### Distribuzione della variabile target (loan_status) nel dataset 

# Calcolo valori assoluti
abs_table <- table(data$loan_status)
print("Distribuzione della variabile target nel dataset (valori assoluti):")
print(abs_table)
cat("\n")

# Calcolo percentuali
perc_table <- prop.table(abs_table) * 100
print("Distribuzione della variabile target nel dataset (valori percentuali):")
print(perc_table)


### Campionamento con Undersampling 

data_class_0 <- data %>% filter(loan_status == 0)
data_class_1 <- data %>% filter(loan_status == 1)

set.seed(123)
data_class_0_sampled <- data_class_0 %>%
  sample_n(size = 1500)

set.seed(123)
data_class_1_sampled <- data_class_1 %>%
  sample_n(size = 1500)

data_sample <- bind_rows(data_class_0_sampled, data_class_1_sampled)



### Statistiche descrittive (sul campione estratto)

## Boxplot delle Variabili Numeriche del Dataset

data_numeric_long1 <- data_sample %>%
  select_if(is.numeric) %>% 
  pivot_longer(cols = everything(), 
               names_to = "variabile",  
               values_to = "valore")    

plot <- ggplot(data_numeric_long1, aes(x = "", y = valore)) + 
  geom_boxplot(fill = "steelblue", alpha = 0.8) +
  
  facet_wrap(~ variabile,   
             scales = "free_y", 
             ncol = 4) +     
  
  labs(
    title = "Boxplot delle Variabili Numeriche del Dataset",
    subtitle = "Ogni pannello ha una scala Y indipendente",
    y = "Valore",
    x = ""                       
  ) +
  
  theme_minimal() +              
  theme(
    axis.text.x = element_blank(),  
    axis.ticks.x = element_blank(), 
    strip.text = element_text(face = "bold") 
  )

print(plot)


## Analisi univariata: Variabili categoriali

str(data_sample)

data_categorical_long <- data_sample %>%
  select(person_gender, person_education, person_home_ownership, loan_intent, previous_loan_defaults_on_file) %>%
  pivot_longer(cols = everything(),
               names_to = "variabile",
               values_to = "categoria")

plot_grid <- ggplot(data_categorical_long, aes(y = categoria)) +
  
  geom_bar(aes(fill = variabile), show.legend = FALSE) + 
  facet_wrap(~ variabile,
             scales = "free",  
             ncol = 2) +       
  
  labs(
    title = "Distribuzione delle Variabili Categoriche",
    subtitle = "Conteggio assoluto per ogni categoria",
    x = "Conteggio Assoluto", 
    y = "Categoria"           
  ) +
  
  theme_minimal() +
  theme(strip.text = element_text(face = "bold")) 

print(plot_grid)


## Matrice di correlazione

data_numeric1 <- data_sample[,c(1,4,5,7,9,10,11,12)]
head(data_numeric1)
corr_matrix <- cor(data_numeric1)

corr_plot <- ggcorrplot(
  corr_matrix,
  method = "circle",
  hc.order = TRUE,
  type = "lower",
  lab = TRUE,             
  lab_size = 3.5,
  title = "Matrice di Correlazione tra Variabili Numeriche",
  ggtheme = theme_minimal() # Tema pulito
)

print(corr_plot)



## Boxplot affiancati per prestiti rifiutati (0) e approvati (1)

data_numeric_long2 <- data %>%
  select(loan_status, where(is.numeric)) %>%
  pivot_longer(cols = -loan_status,
               names_to = "variabile",
               values_to = "valore")

plot_grid_bivariata <- ggplot(data_numeric_long2, 
                              aes(x = loan_status, y = valore, fill = loan_status)) + geom_boxplot() +
  
  facet_wrap(~ variabile,
             scales = "free_y", 
             ncol = 3) +       
  
  scale_fill_manual(values = c("0" = "#E74C3C", "1" = "#2ECC71")) +
  
  labs(
    title = "Relazione tra Variabili Numeriche e Stato del Prestito",
    subtitle = "Boxplot affiancati per prestiti Rifiutati (0) e Approvati (1)",
    x = "Stato del Prestito",
    y = "Valore (Scala indipendente per pannello)"
  ) +
  
  theme_minimal() +
  theme(
    strip.text = element_text(face = "bold"), 
    legend.position = "none"
  )

print(plot_grid_bivariata)


data_categorical_long2 <- data_sample %>%
  select(person_gender, person_education, person_home_ownership, 
         loan_intent, previous_loan_defaults_on_file, loan_status) %>%
  
  pivot_longer(cols = -loan_status, 
               names_to = "variabile", 
               values_to = "categoria")

plot_grid_filled <- ggplot(data_categorical_long2,
                           aes(y = categoria, fill = loan_status)) + geom_bar(position = "fill") +
                            facet_wrap(~ variabile, scales = "free_y", ncol = 2) + scale_x_continuous(labels = percent_format()) +
                            scale_fill_manual( name = "Stato Prestito", values = c("0" = "#E74C3C", "1" = "#2ECC71"), labels = c("0" = "Rifiutato", "1" = "Approvato")) +
                            labs(title = "Tasso di Approvazione Prestito per Variabile Categorica",
                            subtitle = "Proporzione di Prestiti Rifiutati (0) vs. Approvati (1)",
                            x = "Proporzione (Percentuale)", y = "Categoria") +
                            theme_minimal() + theme(strip.text = element_text(face = "bold"),
                            legend.position = "bottom")

print(plot_grid_filled)

### Apprendimento delle rete neurali

## Normalizzazione del dataset
data_norm <- data_sample
data_norm[,c(1,4,5,7,9,10,11,12)] <- scale(data_sample[,c(1,4,5,7,9,10,11,12)], center=apply(data_sample[,c(1,4,5,7,9,10,11,12)],2,min),scale=apply(data_sample[,c(1,4,5,7,9,10,11,12)],2,max)-apply(data_sample[,c(1,4,5,7,9,10,11,12)],2,min))
head(data_norm)

## Divisione in train e test set
set.seed(123)
n_train <- round(0.70*nrow(data_norm))

index <- sample(1:nrow(data_norm), n_train)
train <- data_norm[index,]
test <- data_norm[-index,]


### Addestramento con libreria "nnet"

n <- names(data_norm)
f = as.formula(paste("loan_status ~", paste(n[!n %in% "loan_status"], collapse = " + ")))
head(data_norm)

acc <- data.frame()
for (i in 1:12) {
  set.seed(123)
  modello<-nnet(formula=f,
                data= train,
                size=i,
                rang=0.001,
                maxit=10000,
                Type=class)
  prev_test<-predict(modello, test, type="class")
  tab <- table(test$loan_status, prev_test)
  accuratezza<-sum(diag(tab))/sum(tab)
  acc <- rbind(acc, data.frame(
    Nodi=i,
    Accuracy=accuratezza
  ))
}



acc
acc_ordinato <- acc[order(-acc$Accuracy), ]
acc_ordinato

# Il modello con la migliore accuratezza è quello formato da un solo nodo 
set.seed(123)
mod_nnet1<-nnet(formula=f,
              data= train,
              size=1,
              rang=0.001,
              maxit=1000,
              Type=class)
prev_nnet1<-predict(mod_nnet1, test, type="class")

conf_nnet1 <- confusionMatrix(as.factor(prev_nnet1), test$loan_status, positive="1")
conf_nnet1



## Curva di ROC
prev_nnet1_raw<-predict(mod_nnet1, test, type="raw")
roc(test$loan_status, prev_nnet1_raw)
rocplot<-roc(test$loan_status~prev_nnet1_raw, col = "red", plot=TRUE, print.auc=T, legacy.axes = T,
             main = "Curva di ROC")

## Plot della rete neurale
new_names <- c("Age", "Gender_M", "Edu_Bach", "Edu_Doc", "Edu_HS", 
                "Edu_Mas", "Income", "Emp_Exp", "Home_Other", "Home_Own", 
                "Home_Rent", "Loan_Amt", "Int_Edu", "Int_Imp", "Int_Med", 
                "Int_Pers", "Int_Vent", "Int_Rate", "Perc_Inc", "Cred_Len", 
                "Cred_Score", "Prev_Def")
plotnet(mod_nnet1, x_names = new_names, cex_val = 0.8)


## Plot del grafico di Garson
p <- garson(mod_nnet1)
p + coord_flip() + 
  ggtitle("Importanza delle variabili (Garson)")


########################

### Addestramento con libreria "NeuralNet"

# Pre-processing e Codifica delle Variabili 
# One-Hot Encoding
str(data_norm)
dummies <- model.matrix( ~ person_gender + person_education + person_home_ownership + loan_intent + previous_loan_defaults_on_file - 1, data = data_norm)
head(dummies)
dummies <- dummies[,-1]
dummies <- as.data.frame(dummies)

data_dummies <- cbind(
  data_norm[,c(1,4,5,7,9,10,11,12)],
  dummies,
  loan_status=as.numeric(as.character(data_norm$loan_status))
)
head(data_dummies)
str(data_dummies)

names(data_dummies) <- make.names(names(data_dummies)) # Per togliere gli spazi tra le parole
n <- names(data_dummies)
f = as.formula(paste("loan_status ~", paste(n[!n %in% "loan_status"], collapse = " + ")))


# Training e test set
train <- data_dummies[index,]
test <- data_dummies[-index,]



# Definizione della griglia 
N1 <- c(2, 3, 4, 5, 6)
N2 <- c(1, 2, 3)
par <- expand.grid(N1, N2)
colnames(par) <- c("N1", "N2")
par <- par[par$N1 > par$N2, ]
par

# Preparazione dataframe per i risultati
risultati <- data.frame()

# Dataset di test deve essere privo della variabile target
test_no_target <- test[, !names(test) %in% "loan_status"]

print(paste("Inizio training di", nrow(par), "modelli:"))

# Ciclo di training
for (i in 1:nrow(par)) {
  
  n1_curr <- par$N1[i]
  n2_curr <- par$N2[i]

  cat(paste0("[Modello ", i, "/", nrow(par), "] Nodi: ", n1_curr, "-", n2_curr,  "... "))

  # Gestione errori con tryCatch (in caso di mancata convergenza)
  tryCatch({
    
    # ADDESTRAMENTO
    set.seed(123)
    nn <- neuralnet(
      f, 
      data = train, 
      hidden = c(n1_curr, n2_curr),
      act.fct = "tanh",
      linear.output = FALSE,
      threshold = 0.04,    
      stepmax = 1e+06,
      rep=1,
      algorithm = "rprop+",
      lifesign="full",
      lifesign.step=1000
    )
    
    # PREVISIONE E CALCOLO ACCURATEZZA
    pred_raw <- compute(nn, test_no_target)
    pred_class <- round(abs(pred_raw$net.result), digits=0)
    
    # Matrice di confusione
    tab <- table(test$loan_status, pred_class)
  
    accuratezza <- sum(diag(tab)) / sum(tab)
    
    risultati <- rbind(risultati, data.frame(
      Iterazione = i,
      N1 = n1_curr,
      N2 = n2_curr,
      Accuracy = accuratezza,
      Steps = nn$result.matrix["steps", 1]
    ))
    
    cat(paste("Fatto. Acc:", round(accuratezza, 4), "\n"))
    
  }, error = function(e) {
    risultati <<- rbind(risultati, data.frame(
      Iterazione = i, N1 = n1_curr, N2 = n2_curr,
      Accuracy = NA, Steps = NA))
      
    cat(paste("ERRORE:", e$message, "\n"))
  })
}


risultati <- risultati[-c(1:12),]
rownames(risultati) <- c(1:12)
risultati

risultati_ordinati <- risultati[order(-risultati$Accuracy), ]
risultati_ordinati

##############################################################################################################

# Scelta del modello migliore (2 nodi nel primo strato intermedio e con 
# 1 nodo nel secondo strato intermedio).
# Aumentiamo il numero di rep a 3
# Abbassiamo il threshold a 0.002

set.seed(123) 

bestmod_tanh <- neuralnet(
  f, 
  data = train, 
  hidden = c(2, 1),
  act.fct = "tanh", 
  linear.output = FALSE,    
  threshold = 0.01,    
  stepmax = 1000000,
  rep=3,
  lifesign="full",
  lifesign.step=1000
)

# PREVISIONE E CALCOLO ACCURATEZZA
pred_raw <- compute(bestmod_tanh, test_no_target)
pred_class<- round(abs(pred_raw$net.result), digits=0)

#Matrice di confusione
tab <- table(test$loan_status, pred_class)

accuratezza <- sum(diag(tab)) / sum(tab)
#nessun miglioramento con i nuovi parametri


#TEST CON FUNZIONE LOGISTICA

set.seed(123)
bestmod_log <- neuralnet(
  f, 
  data = train, 
  hidden = c(2, 1),
  act.fct = "logistic", 
  linear.output = FALSE,    
  threshold = 0.01,    
  stepmax = 1000000,
  rep=1,
  lifesign="full",
  lifesign.step=1000
)

# PREVISIONE E CALCOLO ACCURATEZZA
pred_raw <- compute(bestmod_log, test_no_target)
pred_class <- round(abs(pred_raw$net.result), digits=0)

# Matrice di confusione
tab <- table(test$loan_status, pred_class)

accuratezza <- sum(diag(tab)) / sum(tab)
#migliore

# Dal momento che la funzione logistica sembra dare un'accuratezza migliore 
# si effettua una prova di addestramento di una rete neurale con 3 nodi nel 
# primo strato e 2 nodi nel secondo strato

set.seed(123)
mod_prova <- neuralnet(
  f, 
  data = train,
  hidden = c(3, 2),
  act.fct = "logistic", 
  linear.output = FALSE,    
  threshold = 0.03,    
  stepmax = 1000000,
  rep=1,
  lifesign="full",
  lifesign.step=1000
)

# PREVISIONE E CALCOLO ACCURATEZZA
pred_raw <- compute(mod_prova, test_no_target)
pred_class <- round(abs(pred_raw$net.result), digits=0)

# Matrice di confusione
tab <- table(test$loan_status, pred_class)


accuratezza <- sum(diag(tab)) / sum(tab)
#non migliora



########### CROSS-VALIDATION (CV)

# K Fold su tanh 

# 0. CONFIGURAZIONE E PULIZIA DATI
set.seed(123)

# 1. PARAMETRI CROSS VALIDATION
K <- 10
n_rows <- nrow(data_dummies)
folds_index <- sample(cut(seq(1, n_rows), breaks = K, labels = FALSE))

# Vettore per salvare le accuratezze
cv_accuracies <- numeric(K)

# 2. LOOP DI VALIDAZIONE
for(i in 1:K){
  
  cat(sprintf("\n--- Inizio Fold %d/%d ---\n", i, K))
  
  # A. Separazione Train/Test
  test_indices <- which(folds_index == i)
  test_data <- data_dummies[test_indices, ]
  train_data <- data_dummies[-test_indices, ]
  
  # B. Addestramento (con gestione errore convergenza)
  nn_cv <- tryCatch({
    neuralnet(
      f, 
      data = train_data, 
      hidden = c(2, 1),
      act.fct = "tanh", 
      linear.output = FALSE,    
      threshold = 0.01,    
      stepmax = 1000000,
      rep=1,
      lifesign="full",
      lifesign.step=1000
    )
  }, error = function(e) {
    return(NULL) # Ritorna NULL se fallisce
  })
  
  # C. Validazione
  if(!is.null(nn_cv) && !is.null(nn_cv$weights)){
    pred_raw <- compute(nn_cv, test_data[, -23])
    pred_class <- round(abs(pred_raw$net.result), digits=0)
    
    # Matrice di confusione
    tab <- table(test_data$loan_status, pred_class)
    
    # Calcolo Accuratezza
    accuracy <- sum(diag(tab)) / sum(tab)
    
    cv_accuracies[i] <- accuracy
    
    cat(sprintf("Fold %d completato. Accuratezza: %.2f%%\n", i, accuracy * 100))
    
  } else {
    cat(sprintf("Fold %d FALLITO (Non convergenza).\n", i))
    cv_accuracies[i] <- NA # Segna come mancante
  }
}

# 3. RISULTATI FINALI
acc <- data.frame(Fold=c(1:10), Accuratezza=cv_accuracies)
mean_acc <- mean(cv_accuracies, na.rm = TRUE)
sd_acc <- sd(cv_accuracies, na.rm = TRUE)

cat("\n========================================\n")
acc
cat(sprintf("Accuratezza Media: %.2f%%\n", mean_acc * 100))
cat(sprintf("Deviazione Standard: %.4f\n", sd_acc))
cat("========================================\n")


# K fold su logistic
set.seed(123) 


# 1. PARAMETRI CROSS VALIDATION
K <- 10
n_rows <- nrow(data_dummies)
folds_index <- sample(cut(seq(1, n_rows), breaks = K, labels = FALSE))

# Vettore per salvare le accuratezze
cv_accuracies <- numeric(K)

# 2. LOOP DI VALIDAZIONE
for(i in 1:K){
  
  cat(sprintf("\n--- Inizio Fold %d/%d ---\n", i, K))
  
  # A. Separazione Train/Test
  test_indices <- which(folds_index == i)
  test_data <- data_dummies[test_indices, ]
  train_data <- data_dummies[-test_indices, ]
  
  # B. Addestramento
  nn_cv <- tryCatch({
    neuralnet(
      f, 
      data = train_data,
      hidden = c(2, 1),
      act.fct = "logistic", 
      linear.output = FALSE,    
      threshold = 0.01,    
      stepmax = 1000000,
      rep=1,
      lifesign="full",
      lifesign.step=1000
    )
  }, error = function(e) {
    return(NULL) # Ritorna NULL se fallisce
  })
  
  # C. Validazione
  if(!is.null(nn_cv) && !is.null(nn_cv$weights)){
    pred_raw <- compute(nn_cv, test_data[, -23])
    pred_class <- round(abs(pred_raw$net.result), digits=0)
    
    # Matrice di confusione
    tab <- table(test_data$loan_status, pred_class)
    
    # Calcolo Accuratezza
    accuracy <- sum(diag(tab)) / sum(tab)
    
    cv_accuracies[i] <- accuracy
    
    cat(sprintf("Fold %d completato. Accuratezza: %.2f%%\n", i, accuracy * 100))
    
  } else {
    cat(sprintf("Fold %d FALLITO (Non convergenza).\n", i))
    cv_accuracies[i] <- NA # Segna come mancante
  }
}

# 3. RISULTATI FINALI
acc <- data.frame(Fold=c(1:10), Accuratezza=cv_accuracies)
mean_acc <- mean(cv_accuracies, na.rm = TRUE)
sd_acc <- sd(cv_accuracies, na.rm = TRUE)

cat("\n========================================\n")
acc
cat(sprintf("Accuratezza Media: %.2f%%\n", mean_acc * 100))
cat(sprintf("Deviazione Standard: %.4f\n", sd_acc))
cat("========================================\n")

# accuratezza media 0.8686667

####### Scelta del modello definitivo: bestmod_log 
# Rete neurale con 2 nodi nel primo strato intermedio e con 
# 1 nodo nel secondo strato intermedio. 
#La funzione di attivazione è la logistica.

pred_raw <- compute(bestmod_log, test_no_target)
pred_class <- round(abs(pred_raw$net.result), digits=0)

conf_bestmod <- confusionMatrix(as.factor(pred_class), as.factor(test$loan_status), positive="1")
conf_bestmod

# curva di ROC

roc(test$loan_status, abs(pred_raw$net.result))
rocplot<-roc(test$loan_status ~ abs(pred_raw$net.result), col = "red", plot=TRUE, print.auc=T, legacy.axes = T,
             main = "Curva di ROC")


new_names <- c("Age", "Income", "Emp_Exp", "Loan_Amt", "Int_Rate", 
               "Perc_Inc", "Cred_Len", "Cred_Score", "Gender_M", 
               "Edu_Bach", "Edu_Doc", "Edu_HS", "Edu_Mas", "Home_Other", 
               "Home_Own", "Home_Rent", "Int_Edu", "Int_Imp", "Int_Med", 
               "Int_Pers", "Int_Vent", "Prev_Def")

plotnet(bestmod_log, x_names = new_names, cex_val = 0.8)






### Modello di regressione logistica
colnames(data_dummies) <- c("Age", "Gender_M", "Edu_Bach", "Edu_Doc", "Edu_HS", 
                            "Edu_Mas", "Income", "Emp_Exp", "Home_Other", "Home_Own", 
                            "Home_Rent", "Loan_Amt", "Int_Edu", "Int_Imp", "Int_Med", 
                            "Int_Pers", "Int_Vent", "Int_Rate", "Perc_Inc", "Cred_Len", 
                            "Cred_Score", "Prev_Def", "loan_status")

train_logit <- data_dummies[index, ]
test_logit  <- data_dummies[-index, ]

table(train_logit$loan_status)

mod_logit <- glm(loan_status ~ Age + Gender_M + Edu_Bach + Edu_Doc + Edu_HS + 
                   Edu_Mas + Income + Emp_Exp + Home_Other + Home_Own + 
                   Home_Rent + Loan_Amt + Int_Edu + Int_Imp + Int_Med + 
                   Int_Pers + Int_Vent + Int_Rate + Perc_Inc + Cred_Len + 
                   Cred_Score + Prev_Def,
                 family = binomial,
                 data   = data_dummies)
summary(mod_logit)  

# Odds ratio con intervalli di confidenza
exp(cbind(coef(mod_logit), confint.default(mod_logit)))

# Predizioni sul TEST SET e matrice di confusione

pred <- predict(mod_logit, newdata = test_logit, type = "response")
pred0.5 <- ifelse(pred <= 0.5, 0, 1)

pred_factor <- factor(pred0.5, levels = c(0, 1))
true_factor <- factor(test$loan_status, levels = c(0, 1))
cm <- caret::confusionMatrix(
  data = pred_factor,
  reference = true_factor,
  positive = "1"
)

cm


# Curva ROC
roc(test_logit$loan_status, pred)
rocplot <- roc(test_logit$loan_status ~ pred,
               col         = "red",
               plot        = TRUE,
               print.auc   = TRUE,
               legacy.axes = TRUE,
               main        = "Curva di ROC - Regressione logistica")


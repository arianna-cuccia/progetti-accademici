# Librerie
library(glmnet)
library(lmtest)
library(sandwich)
library(car)
library(olsrr)

data <- read.csv("Life-Expectancy-Data-Updated.csv", header=TRUE)
str(data)

names(data)[names(data)=="Economy_status_Developed"] <- "Developed"
data <- data[,-20]


# Creiamo il dataset relativo ai soli valori del 2014(selezione del sub-sample)
dati2014_comp <- data[data$Year==2014,]
dati2014 <- dati2014_comp[, -(1:3)]

# Analisi dei valori mancanti-imputiamo con la mediana se è asimmetrica,
#con la media altrimenti

## Life.expectancy
any(is.na(dati2014$Life.expectancy))

any(is.na(dati2014))
attach(dati2014)


## Statistica descrittiva


##
hist(Life_expectancy)
summary(Life_expectancy)

# Country: Minimo e max life.exp
dati2014_comp$Country[dati2014$Life_expectancy==min(dati2014$Life_expectancy)]
dati2014_comp$Country[dati2014$Life_expectancy==max(dati2014$Life_expectancy)]




#test multicollinearità
cor(dati2014[,-c(16,17)])

# regressori scarsamente correlati esempio
plot(dati2014$Population_mln, dati2014$Adult_mortality)
plot(dati2014$Incidents_HIV, dati2014$Alcohol_consumption)
## ## ## 

# Matrice di correlazione: individuiamo i valori maggiori di 0,80:

# Infant_deaths Under_five_deaths 0,99
# Adult_mortality e Infant_deaths 0,85
# Schooling e Infant_deaths -0,81
# Adult_mortality e Under_five_deaths 0,84
# Schooling e Under_five_deaths -0.79990353
# Polio e Hepatitis_B 0,88
# Diphtheria e Hepatitis_B 0,93
# Diphtheria e Polio 0,91
# Thinness_five_nine_years e Thinness_ten_nineteen_years 0,95


#modello pieno
mod_full <- lm(Life_expectancy ~ . , data=dati2014)
summary(mod_full)


## Determinante
X <- as.matrix(cbind(rep(1,179), dati2014[,-17]))

determ <- det(t(X)%*%X)
determ
# Il determinante è un numero molto elevato. Tuttavia la presenza di multicollinearità
# non può essere esclusa.

## Condition number

aut1 <- eigen(t(X)%*%X)
aut1

k <- sqrt(max(aut1$values)/min(aut1$values))
k

# Il valore di condition number è di gran lunga superiore a 30.

## VIF
vif(mod_full)

# Nella valutazione del VIF per ciascuna variabile del modello, si riscontrano
# valori superiori a 10 in corrispondenza di quelle variabili a cui, nell'analisi
# della matrice di correlazione, era associato un indice maggiore di 0.80.


# Eliminiamo dal modello le variabili Infant_deaths e Thinness_ten_nineteen_years perchè contengono 
# delle informazioni ridondanti già espresse nelle variabili under.five.deaths e thinness.5.9.years 
# rispettivamente. 
# Siccome le tre variabili Polio, epatite e dissenteria sono relative alla tendenza di immunizzazione
# di un paese si può pensare di lasciarne solo una, togliamo Hepatitis_B e Diphtheria
detach(dati2014)
dati2014 <- dati2014[, -c(1,5,9,13)]
attach(dati2014)

# Non sono state eliminate le altre variabili causa di multicollinearità perchè
# non veicolano la stessa tipologia di informazione.

#indicatori di multicollinearità dopo aver eliminato le variabili
mod_full1 <- lm(Life_expectancy ~ . , data=dati2014)
vif(mod_full1)

X1 <- as.matrix(cbind(rep(1,179), dati2014[,-13]))

determ1 <- det(t(X1)%*%X1)
determ1
## Condition number

aut2 <- eigen(t(X1)%*%X1)
aut2

k1 <- sqrt(max(aut2$values)/min(aut2$values))
k1

# Il determinante è un numero molto elevato. Tuttavia la presenza di multicollinearità
# non può essere esclusa.



# Applichiamo le tecniche di regolarizzazione
detach(dati2014)

# Standardizziamo il dataset, ad esclusione della variabile Developed perchè binaria
dati2014_sd <- data.frame(scale(dati2014[,-c(12,13)]), Life_expectancy = dati2014$Life_expectancy, Developed=dati2014$Developed)
attach(dati2014_sd)

# TECNICHE DI REGOLARIZZAZIONE
y <- dati2014$Life_expectancy
xx <- dati2014_sd[, -12]
x <- as.matrix(xx)


set.seed(100)
qq <- seq(10, -2, length=100)
griglia <- 10^qq


# Ridge, k fold = 10

cv.RRK10 = cv.glmnet(x, y, lambda = griglia, alpha = 0, standardize=FALSE)
plot(cv.RRK10)

lmin_RRK10 <- cv.RRK10$lambda.min
cvm_RRK10 <- cv.RRK10$cvm[cv.RRK10$lambda == cv.RRK10$lambda.min]; cvm_RRK10

RR.mod.K10 <- glmnet(x, y, lambda = lmin_RRK10, alpha = 0, standardize=FALSE)
coef(RR.mod.K10)[,1]

RR.modALL.K10 <- glmnet(x, y, lambda = griglia, alpha = 0, standardize=FALSE)
plot(RR.modALL.K10, main="Ridge Regression, k-fold=10", xvar="lambda", label=TRUE)


# LASSO,  k fold=10

cv.LASSO.K10 = cv.glmnet(x, y, lambda = griglia, alpha = 1, standardize=FALSE)
plot(cv.LASSO.K10)

lmin_LASSO_K10 <- cv.LASSO.K10$lambda.min
cvm_LASSO_K10 <- cv.LASSO.K10$cvm[cv.LASSO.K10$lambda == cv.LASSO.K10$lambda.min]; cvm_LASSO_K10

LASSO.mod.K10 <- glmnet(x, y, lambda = lmin_LASSO_K10, alpha = 1, standardize=FALSE)
coef(LASSO.mod.K10)[,1]

LASSO.modALL.K10 <- glmnet(x, y, lambda = griglia, alpha = 1, standardize=FALSE)
plot(LASSO.modALL.K10, main="LASSO, k-fold=10", xvar="lambda", label=TRUE)


# Elastic Net (0.1), k-fold=10

cv.EN01.K10 = cv.glmnet(x, y, lambda = griglia, alpha = 0.1, standardize=FALSE)
plot(cv.EN01.K10)

lmin_EN01_K10 <- cv.EN01.K10$lambda.min
cvm_EN01_K10 <- cv.EN01.K10$cvm[cv.EN01.K10$lambda == cv.EN01.K10$lambda.min]; cvm_EN01_K10

EN01.mod.K10 <- glmnet(x, y, lambda = lmin_EN01_K10, alpha = 0.1, standardize=FALSE)
coef(EN01.mod.K10)[,1]

EN01.modALL.K10 <- glmnet(x, y, lambda = griglia, alpha = 0.1, standardize=FALSE)
plot(EN01.modALL.K10, main="EN 0.1, k-fold=10", xvar="lambda", label=TRUE)

# Elastic Net (0.3), k-fold=10

cv.EN03.K10 = cv.glmnet(x, y, lambda = griglia, alpha = 0.3, standardize=FALSE)
plot(cv.EN03.K10)

lmin_EN03_K10 <- cv.EN03.K10$lambda.min
cvm_EN03_K10 <- cv.EN03.K10$cvm[cv.EN03.K10$lambda == cv.EN03.K10$lambda.min]; cvm_EN03_K10

EN03.mod.K10 <- glmnet(x, y, lambda = lmin_EN03_K10, alpha = 0.3, standardize=FALSE)
coef(EN03.mod.K10)[,1]

EN03.modALL.K10 <- glmnet(x, y, lambda = griglia, alpha = 0.3, standardize=FALSE)
plot(EN03.modALL.K10, main="EN 0.3, k-fold=10", xvar="lambda", label=TRUE)

# Elastic Net (0.5), k-fold=10

cv.EN05.K10 = cv.glmnet(x, y, lambda = griglia, alpha = 0.5, standardize=FALSE)
plot(cv.EN05.K10)

lmin_EN05_K10 <- cv.EN05.K10$lambda.min
cvm_EN05_K10 <- cv.EN05.K10$cvm[cv.EN05.K10$lambda == cv.EN05.K10$lambda.min]; cvm_EN05_K10

EN05.mod.K10 <- glmnet(x, y, lambda = lmin_EN05_K10, alpha = 0.5, standardize=FALSE)
coef(EN05.mod.K10)[,1]

EN05.modALL.K10 <- glmnet(x, y, lambda = griglia, alpha = 0.5, standardize=FALSE)
plot(EN05.modALL.K10, main="EN 0.5, k-fold=10", xvar="lambda", label=TRUE)

# Elastic Net (0.7), k-fold=10

cv.EN07.K10 = cv.glmnet(x, y, lambda = griglia, alpha = 0.7, standardize=FALSE)
plot(cv.EN07.K10)

lmin_EN07_K10 <- cv.EN07.K10$lambda.min
cvm_EN07_K10 <- cv.EN07.K10$cvm[cv.EN07.K10$lambda == cv.EN07.K10$lambda.min]; cvm_EN07_K10

EN07.mod.K10 <- glmnet(x, y, lambda = lmin_EN07_K10, alpha = 0.7, standardize=FALSE)
coef(EN07.mod.K10)[,1]

EN07.modALL.K10 <- glmnet(x, y, lambda = griglia, alpha = 0.7, standardize=FALSE)
plot(EN07.modALL.K10, main="EN 0.7, k-fold=10", xvar="lambda", label=TRUE)

# Elastic Net (0.9), k-fold=10

cv.EN09.K10 = cv.glmnet(x, y, lambda = griglia, alpha = 0.9, standardize=FALSE)
plot(cv.EN09.K10)

lmin_EN09_K10 <- cv.EN09.K10$lambda.min
cvm_EN09_K10 <- cv.EN09.K10$cvm[cv.EN09.K10$lambda == cv.EN09.K10$lambda.min]; cvm_EN09_K10

EN09.mod.K10 <- glmnet(x, y, lambda = lmin_EN09_K10, alpha = 0.9, standardize=FALSE)
coef(EN09.mod.K10)[,1]

EN09.modALL.K10 <- glmnet(x, y, lambda = griglia, alpha = 0.9, standardize=FALSE)
plot(EN09.modALL.K10, main="EN 0.9, k-fold=10", xvar="lambda", label=TRUE)

# Confronto MSE

cbind(cvm_RRK10, cvm_EN01_K10, cvm_EN03_K10, cvm_EN05_K10, cvm_EN07_K10, cvm_EN09_K10, cvm_LASSO_K10)
min(cvm_RRK10, cvm_EN01_K10, cvm_EN03_K10, cvm_EN05_K10, cvm_EN07_K10, cvm_EN09_K10, cvm_LASSO_K10)

# Tra i modelli di apprendimento si sceglie Elastic Net (alpha= 0.5)

# LOOCV

# Ridge, LOOCV
length(y)
cv.RR_LOOCV = cv.glmnet(x, y, lambda = griglia, alpha = 0, nfold=183, standardize=FALSE)
plot(cv.RR_LOOCV)

lmin_RR_LOOCV <- cv.RR_LOOCV$lambda.min
cvm_RR_LOOCV <- cv.RR_LOOCV$cvm[cv.RR_LOOCV$lambda == cv.RR_LOOCV$lambda.min]

RR.mod.LOOCV <- glmnet(x, y, lambda = lmin_RR_LOOCV, alpha = 0, standardize=FALSE)
coef(RR.mod.LOOCV)[,1]

RR.modALL.LOOCV <- glmnet(x, y, lambda = griglia, alpha = 0, standardize=FALSE)
plot(RR.modALL.LOOCV, main="Ridge Regression, LOOCV", xvar="lambda", label=TRUE)

# LASSO,  LOOCV

cv.LASSO.LOOCV = cv.glmnet(x, y, lambda = griglia, alpha = 1, nfolds = 183, standardize=FALSE)
plot(cv.LASSO.LOOCV)

lmin_LASSO_LOOCV <- cv.LASSO.LOOCV$lambda.min
cvm_LASSO_LOOCV <- cv.LASSO.LOOCV$cvm[cv.LASSO.LOOCV$lambda == cv.LASSO.LOOCV$lambda.min]

LASSO.mod.LOOCV <- glmnet(x, y, lambda = lmin_LASSO_LOOCV, alpha = 1, standardize=FALSE)
coef(LASSO.mod.LOOCV)[,1]

LASSO.modALL.LOOCV <- glmnet(x, y, lambda = griglia, alpha = 1, standardize=FALSE)
plot(LASSO.modALL.LOOCV, main="LASSO, LOOCV", xvar="lambda", label=TRUE)


# Elastic Net (0.1), LOOCV

cv.EN01.LOOCV = cv.glmnet(x, y, lambda = griglia, alpha = 0.1,nfolds = 183, standardize=FALSE)
plot(cv.EN01.LOOCV)

lmin_EN01_LOOCV <- cv.EN01.LOOCV$lambda.min
cvm_EN01_LOOCV <- cv.EN01.LOOCV$cvm[cv.EN01.LOOCV$lambda == cv.EN01.LOOCV$lambda.min]

EN01.mod.LOOCV <- glmnet(x, y, lambda = lmin_EN01_LOOCV, alpha = 0.1, standardize=FALSE)
coef(EN01.mod.LOOCV)[,1]

EN01.modALL.LOOCV <- glmnet(x, y, lambda = griglia, alpha = 0.1, standardize=FALSE)
plot(EN01.modALL.LOOCV, main="EN 0.1, LOOCV", xvar="lambda", label=TRUE)

# Elastic Net (0.3), LOOCV

cv.EN03.LOOCV = cv.glmnet(x, y, lambda = griglia, alpha = 0.3,nfolds=183, standardize=FALSE)
plot(cv.EN03.LOOCV)

lmin_EN03_LOOCV <- cv.EN03.LOOCV$lambda.min
cvm_EN03_LOOCV <- cv.EN03.LOOCV$cvm[cv.EN03.LOOCV$lambda == cv.EN03.LOOCV$lambda.min]

EN03.mod.LOOCV <- glmnet(x, y, lambda = lmin_EN03_LOOCV, alpha = 0.3, standardize=FALSE)
coef(EN03.mod.LOOCV)[,1]

EN03.modALL.LOOCV <- glmnet(x, y, lambda = griglia, alpha = 0.3, standardize=FALSE)
plot(EN03.modALL.LOOCV, main="EN 0.3, LOOCV", xvar="lambda", label=TRUE)

# Elastic Net (0.5), LOOCV

cv.EN05.LOOCV = cv.glmnet(x, y, lambda = griglia, alpha = 0.5,nfolds=183, standardize=FALSE)
plot(cv.EN05.LOOCV)

lmin_EN05_LOOCV <- cv.EN05.LOOCV$lambda.min
cvm_EN05_LOOCV <- cv.EN05.LOOCV$cvm[cv.EN05.LOOCV$lambda == cv.EN05.LOOCV$lambda.min]

EN05.mod.LOOCV <- glmnet(x, y, lambda = lmin_EN05_K10, alpha = 0.5, standardize=FALSE)
coef(EN05.mod.LOOCV)[,1]

EN05.modALL.LOOCV <- glmnet(x, y, lambda = griglia, alpha = 0.5, standardize=FALSE)
plot(EN05.modALL.LOOCV, main="EN 0.5, LOOCV", xvar="lambda", label=TRUE)

# Elastic Net (0.7), LOOCV

cv.EN07.LOOCV = cv.glmnet(x, y, lambda = griglia, alpha = 0.7,nfolds=183, standardize=FALSE)
plot(cv.EN07.K10)

lmin_EN07_LOOCV <- cv.EN07.LOOCV$lambda.min
cvm_EN07_LOOCV <- cv.EN07.LOOCV$cvm[cv.EN07.LOOCV$lambda == cv.EN07.LOOCV$lambda.min]

EN07.mod.LOOCV <- glmnet(x, y, lambda = lmin_EN07_LOOCV, alpha = 0.7, standardize=FALSE)
coef(EN07.mod.LOOCV)[,1]

EN07.modALL.LOOCV <- glmnet(x, y, lambda = griglia, alpha = 0.7, standardize=FALSE)
plot(EN07.modALL.LOOCV, main="EN 0.7, LOOCV", xvar="lambda", label=TRUE)

# Elastic Net (0.9), LOOCV

cv.EN09.LOOCV = cv.glmnet(x, y, lambda = griglia, alpha = 0.9,nfolds=183, standardize=FALSE)
plot(cv.EN09.LOOCV)

lmin_EN09_LOOCV <- cv.EN09.LOOCV$lambda.min
cvm_EN09_LOOCV <- cv.EN09.LOOCV$cvm[cv.EN09.LOOCV$lambda == cv.EN09.LOOCV$lambda.min]

EN09.mod.LOOCV <- glmnet(x, y, lambda = lmin_EN09_LOOCV, alpha = 0.9, standardize=FALSE)
coef(EN09.mod.LOOCV)[,1]

EN09.modALL.LOOCV <- glmnet(x, y, lambda = griglia, alpha = 0.9, standardize=FALSE)
plot(EN09.modALL.LOOCV, main="EN 0.9, LOOCV", xvar="lambda", label=TRUE)


# Confronto MSE

cbind(cvm_RR_LOOCV, cvm_EN01_LOOCV, cvm_EN03_LOOCV, cvm_EN05_LOOCV, cvm_EN07_LOOCV, cvm_EN09_LOOCV, cvm_LASSO_LOOCV)
min(cvm_RR_LOOCV, cvm_EN01_LOOCV, cvm_EN03_LOOCV, cvm_EN05_LOOCV, cvm_EN07_LOOCV, cvm_EN09_LOOCV, cvm_LASSO_LOOCV)

# Tra i modelli di apprendimento stimati con la cross-validation LOOCV, si dovrebbe ritenere come modello migliore
# quello stimato con l'Elastic Net 0.3. Tuttavia il miglior MSE individuato con la tecnica
# k-fold è minore (1.99482 contro 2.015038)

cbind(coef(EN05.mod.K10)[,1], coef(EN03.mod.LOOCV)[,1])


# Si sceglie il modello stimato con Elastic Net con alpha=0.5 E k-fold=10

detach(dati2014_sd)

# Si sceglie il modello stimato con Elastic Net con alpha=0.5 E k-fold=10

detach(dati2014_sd)

#calcoliamo l'Mse,utilizzando il modello d'apprendimento stimato sul 2014, sui dataset relativi agli altri anni disponibili 
# Funzione
mse=function(actual,predicted){mean((actual-predicted)^2)}


# Creiamo il dataset relativo ai soli valori del 2000
dati2000_comp <- data[data$Year==2000,]

dati2000 <- dati2000_comp[,-(1:3)]

dati2000 <- dati2000[,-c(1,5,9,13)]

# Standardizziamo il dataset, ad esclusione della variabile Developed perchè binaria e della variabile dipendente 
dati2000_sd <- data.frame(scale(dati2000[,-c(12,13)]), Life_expectancy = dati2000$Life_expectancy, Developed=dati2000$Developed)

mse2000 <- mse(actual = dati2000$Life_expectancy, predicted = predict(EN05.mod.K10, newx=as.matrix(dati2000_sd[,-12])))

# Creiamo il dataset relativo ai soli valori del 2014
dati2014_comp <- data[data$Year==2014,]

dati2014 <- dati2014_comp[,-(1:3)]

dati2014 <- dati2014[, -c(1,5,9,13)]

# Standardizziamo il dataset, 
dati2014_sd <- data.frame(scale(dati2014[,-c(12,13)]), Life_expectancy = dati2014$Life_expectancy, Developed=dati2014$Developed)

mse2014 <- mse(actual = dati2014$Life_expectancy, predicted = predict(EN05.mod.K10, newx=as.matrix(dati2014_sd[,-12])))

# Creiamo il dataset relativo ai soli valori del 2013
dati2013_comp <- data[data$Year==2013,]

dati2013 <- dati2013_comp[,-(1:3)]

dati2013 <- dati2013[, -c(1,5,9,13)]

# Standardizziamo il dataset, ad esclusione della variabile Developed perchè binaria e della variabile dipendente 
dati2013_sd <- data.frame(scale(dati2013[,-c(12,13)]), Life_expectancy = dati2013$Life_expectancy, Developed=dati2013$Developed)


mse2013 <- mse(actual = dati2013$Life_expectancy, predicted = predict(EN05.mod.K10, newx=as.matrix(dati2013_sd[,-12])))

#2012
dati2012_comp <- data[data$Year==2012,]

dati2012 <- dati2012_comp[,-(1:3)]

dati2012 <- dati2012[, -c(1,5,9,13)]

# Standardizziamo il dataset, ad esclusione della variabile Developed perchè binaria e della variabile dipendente 
dati2012_sd <- data.frame(scale(dati2012[,-c(12,13)]), Life_expectancy = dati2012$Life_expectancy, Developed=dati2012$Developed)


mse2012 <- mse(actual = dati2012$Life_expectancy, predicted = predict(EN05.mod.K10, newx=as.matrix(dati2012_sd[,-12])))

#2011
dati2011_comp <- data[data$Year==2011,]

dati2011 <- dati2011_comp[,-(1:3)]

dati2011 <- dati2011[, -c(1,5,9,13)]

# Standardizziamo il dataset, ad esclusione della variabile Developed perchè binaria e della variabile dipendente 
dati2011_sd <- data.frame(scale(dati2011[,-c(12,13)]), Life_expectancy = dati2011$Life_expectancy, Developed=dati2011$Developed)


mse2011 <- mse(actual = dati2011$Life_expectancy, predicted = predict(EN05.mod.K10, newx=as.matrix(dati2011_sd[,-12])))

#2010
dati2010_comp <- data[data$Year==2010,]

dati2010 <- dati2010_comp[,-(1:3)]

dati2010 <- dati2010[, -c(1,5,9,13)]

# Standardizziamo il dataset, ad esclusione della variabile Developed perchè binaria e della variabile dipendente 
dati2010_sd <- data.frame(scale(dati2010[,-c(12,13)]), Life_expectancy = dati2010$Life_expectancy, Developed=dati2010$Developed)


mse2010 <- mse(actual = dati2010$Life_expectancy, predicted = predict(EN05.mod.K10, newx=as.matrix(dati2010_sd[,-12])))

#2009
dati2009_comp <- data[data$Year==2009,]

dati2009 <- dati2009_comp[,-(1:3)]

dati2009 <- dati2009[, -c(1,5,9,13)]

# Standardizziamo il dataset, ad esclusione della variabile Developed perchè binaria e della variabile dipendente 
dati2009_sd <- data.frame(scale(dati2009[,-c(12,13)]), Life_expectancy = dati2009$Life_expectancy, Developed=dati2009$Developed)


mse2009 <- mse(actual = dati2009$Life_expectancy, predicted = predict(EN05.mod.K10, newx=as.matrix(dati2009_sd[,-12])))

#2008
dati2008_comp <- data[data$Year==2008,]

dati2008 <- dati2008_comp[,-(1:3)]

dati2008 <- dati2008[, -c(1,5,9,13)]

# Standardizziamo il dataset, ad esclusione della variabile Developed perchè binaria e della variabile dipendente 
dati2008_sd <- data.frame(scale(dati2008[,-c(12,13)]), Life_expectancy = dati2008$Life_expectancy, Developed=dati2008$Developed)


mse2008 <- mse(actual = dati2008$Life_expectancy, predicted = predict(EN05.mod.K10, newx=as.matrix(dati2008_sd[,-12])))

#2007
dati2007_comp <- data[data$Year == 2007, ]
dati2007 <- dati2007_comp[, -(1:3)]
dati2007 <- dati2007[, -c(1, 5, 9, 13)]
dati2007_sd <- data.frame(scale(dati2007[, -c(12, 13)]), 
                          Life_expectancy = dati2007$Life_expectancy, 
                          Developed = dati2007$Developed)
mse2007 <- mse(actual = dati2007$Life_expectancy, 
               predicted = predict(EN05.mod.K10, newx = as.matrix(dati2007_sd[, -12])))

#2006
dati2006_comp <- data[data$Year == 2006, ]
dati2006 <- dati2006_comp[, -(1:3)]
dati2006 <- dati2006[, -c(1, 5, 9, 13)]
dati2006_sd <- data.frame(scale(dati2006[, -c(12, 13)]), 
                          Life_expectancy = dati2006$Life_expectancy, 
                          Developed = dati2006$Developed)
mse2006 <- mse(actual = dati2006$Life_expectancy, 
               predicted = predict(EN05.mod.K10, newx = as.matrix(dati2006_sd[, -12])))

#2005
dati2005_comp <- data[data$Year == 2005, ]
dati2005 <- dati2005_comp[, -(1:3)]
dati2005 <- dati2005[, -c(1, 5, 9, 13)]
dati2005_sd <- data.frame(scale(dati2005[, -c(12, 13)]), 
                          Life_expectancy = dati2005$Life_expectancy, 
                          Developed = dati2005$Developed)
mse2005 <- mse(actual = dati2005$Life_expectancy, 
               predicted = predict(EN05.mod.K10, newx = as.matrix(dati2005_sd[, -12])))

#2004
dati2004_comp <- data[data$Year == 2004, ]
dati2004 <- dati2004_comp[, -(1:3)]
dati2004 <- dati2004[, -c(1, 5, 9, 13)]
dati2004_sd <- data.frame(scale(dati2004[, -c(12, 13)]), 
                          Life_expectancy = dati2004$Life_expectancy, 
                          Developed = dati2004$Developed)
mse2004 <- mse(actual = dati2004$Life_expectancy, 
               predicted = predict(EN05.mod.K10, newx = as.matrix(dati2004_sd[, -12])))

#2003
dati2003_comp <- data[data$Year == 2003, ]
dati2003 <- dati2003_comp[, -(1:3)]
dati2003 <- dati2003[, -c(1, 5, 9, 13)]
dati2003_sd <- data.frame(scale(dati2003[, -c(12, 13)]), 
                          Life_expectancy = dati2003$Life_expectancy, 
                          Developed = dati2003$Developed)
mse2003 <- mse(actual = dati2003$Life_expectancy, 
               predicted = predict(EN05.mod.K10, newx = as.matrix(dati2003_sd[, -12])))

#2002
dati2002_comp <- data[data$Year == 2002, ]
dati2002 <- dati2002_comp[, -(1:3)]
dati2002 <- dati2002[, -c(1, 5, 9, 13)]
dati2002_sd <- data.frame(scale(dati2002[, -c(12, 13)]), 
                          Life_expectancy = dati2002$Life_expectancy, 
                          Developed = dati2002$Developed)
mse2002 <- mse(actual = dati2002$Life_expectancy, 
               predicted = predict(EN05.mod.K10, newx = as.matrix(dati2002_sd[, -12])))

#2001
dati2001_comp <- data[data$Year == 2001, ]
dati2001 <- dati2001_comp[, -(1:3)]
dati2001 <- dati2001[, -c(1, 5, 9, 13)]
dati2001_sd <- data.frame(scale(dati2001[, -c(12, 13)]), 
                          Life_expectancy = dati2001$Life_expectancy, 
                          Developed = dati2001$Developed)
mse2001 <- mse(actual = dati2001$Life_expectancy, 
               predicted = predict(EN05.mod.K10, newx = as.matrix(dati2001_sd[, -12])))

asse_x <- c(2014, 2013, 2012, 2011, 2010, 2009, 2008, 2007, 2006, 2005, 2004, 2003, 2002, 2001, 2000)
mse_totale <- cbind(mse2014, mse2013, mse2012, mse2011, mse2010, mse2009, mse2008, mse2007, mse2006, mse2005, mse2004, mse2003, mse2002, mse2001, mse2000)
plot(asse_x, mse_totale, xlab="Anni", ylab="MSE")





##### Parte inferenziale

# Per risolvere i problemi di multicollinearità si decide di eliminare alcune variabili

# percentage expenditure,  Diphtheria, Schooling
#escluse di prima
cor(dati2014[,-c(12,13)])
#nuova esclusa-under five
dati2014_rid <- dati2014[,-1]
attach(dati2014_rid)

mod_full2 <- lm(Life_expectancy ~ . , data=dati2014_rid)
summary(mod_full2)
vif(mod_full2)

cor(dati2014_rid[,-c(11,12)])
# Tutte sotto 0.65
Xrid <- as.matrix(cbind(rep(1,179), dati2014_rid[,-12]))

determ_rid <- det(t(Xrid)%*%Xrid)
determ_rid
aut_rid <- eigen(t(Xrid)%*%Xrid)
aut_rid$values
min(aut_rid$values)
k_rid <- sqrt(max(aut_rid$values)/min(aut_rid$values))
k_rid

# Test di eteroschedasticità

resid <- resid(mod_full2)
fit<-fitted(mod_full2)
plot(fit,resid)

# Analisi grafica dei residui
plot(dati2014_rid$Adult_mortality,resid)
plot(dati2014_rid$Alcohol_consumption,resid)
plot(dati2014_rid$Measles,resid)
plot(dati2014_rid$BMI,resid)
plot(dati2014_rid$Polio,resid)
plot(dati2014_rid$Incidents_HIV,resid)
plot(dati2014_rid$GDP_per_capita,resid)
plot(dati2014_rid$Population_mln,resid)
plot(dati2014_rid$Thinness_five_nine_years,resid)
plot(dati2014_rid$Developed,resid)
plot(dati2014_rid$Schooling,resid)

#Test di Breush-Pagan
resid2<-resid^2
modresBP<-lm(resid2~. - Life_expectancy, data=dati2014_rid) 
summary(modresBP)

#Test di White
fit2<-fit^2
modresW<-lm(resid2~ fit + fit2) 
summary(modresW)

#trasformazione con ordinate stimate
Interc<-1/fit
Adult_mortality1<-Adult_mortality/fit
Alcohol_consumption1<-Alcohol_consumption/fit
Measles1<-Measles/fit
BMI1<-BMI/fit
Polio1<-Polio/fit
Incidents_HIV1<-Incidents_HIV/fit
GDP_per_capita1<- GDP_per_capita/fit
Population_mln1<- Population_mln/fit
Thinness_five_nine_years1<-Thinness_five_nine_years/fit
Schooling1<- Schooling/fit
Developed1<- Developed/fit
Life_expectancy1<- Life_expectancy/fit

mod_tr<-lm(Life_expectancy1 ~ Interc+Adult_mortality1+Alcohol_consumption1+Measles1+
             BMI1+Polio1+Incidents_HIV1+GDP_per_capita1+Population_mln1+Thinness_five_nine_years1+
           Schooling1+Developed1-1)

summary(mod_tr)

#test di White dopo trasformazione fitted
resid_tr<-mod_tr$residuals
resid_tr2<-resid_tr^2
modW_tr<-lm(resid_tr2  ~ Adult_mortality1+Alcohol_consumption1+Measles1+
     BMI1+Polio1+Incidents_HIV1+GDP_per_capita1+Population_mln1+Thinness_five_nine_years1+
     Schooling1+Developed1)
summary(modW_tr)

#trasformazione log lin e test di White

log_Life<-log(Life_expectancy)
mod_logLin<-lm(log_Life ~. -Life_expectancy, data=dati2014_rid )
resid_log<- mod_logLin$residuals
resid_log2<-resid_log^2
fitlog<-fitted(mod_logLin)
fitlog2<-fitlog^2
mod_logW<-lm(resid_log2  ~ fitlog+fitlog2 )
summary(mod_logW)

#Costruzione dello stimatore di Huber White
vcov_white<-vcovHC(mod_full2, type="HC")
coeftest(mod_full2, vcov.=vcov_white)

#valutazione grafica legame tra dipendente ed esplicative con successiva eventuale esclusione dei regressori non significativi
#Populatio_Mln
plot(Population_mln,Life_expectancy,ylim=c(0,100))
mod1 <- update(mod_full2, . ~ . -Population_mln)
vcov_white1<-vcovHC(mod1, type="HC")
coeftest(mod1, vcov.=vcov_white1)
#Measles
plot(Measles,Life_expectancy)
mod2 <- update(mod1, . ~ . - Measles)
vcov_white2<-vcovHC(mod2, type="HC")
coeftest(mod2, vcov.=vcov_white2)
#BMI 
plot(BMI,Life_expectancy)
mod_logBMI<- update(mod2, . ~ . +log(BMI) -BMI)
vcov_white3_BMI<-vcovHC(mod_logBMI, type="HC")
coeftest(mod_logBMI, vcov.=vcov_white3_BMI)

mod3 <- update(mod2, . ~ . - BMI)
vcov_white3<-vcovHC(mod3, type="HC")
coeftest(mod3, vcov.=vcov_white3)
#Developed
mod4 <- update(mod3, . ~ . - Developed)
vcov_white4<-vcovHC(mod4, type="HC")
coeftest(mod4, vcov.=vcov_white4)
#Thinness_five_nine_years
plot(Thinness_five_nine_years,Life_expectancy)
mod5 <- update(mod4, . ~ . - Thinness_five_nine_years)
vcov_white5<-vcovHC(mod5, type="HC")
coeftest(mod5, vcov.=vcov_white5)

# Trasformazione HIV quadratica
HIV2 <- Incidents_HIV^2
mod_HIV2 <- update(mod5, . ~ . + HIV2)
vcov_white_HIV2<-vcovHC(mod_HIV2, type="HC")
coeftest(mod_HIV2, vcov.=vcov_white_HIV2)

#Testiamo alcune interazioni

# Interazioni non significative
#GDP_per_capita*Schooling 
#Thinness_five_nine_years*Schooling 
#GDP_per_capita*Developed 

mod_int1 <- update(mod5, . ~ . + Alcohol_consumption*Developed)
vcov_white_int1<-vcovHC(mod_int1, type="HC")
coeftest(mod_int1, vcov.=vcov_white_int1)


mod_int2 <- update(mod_int1, . ~ . + Polio*Thinness_five_nine_years)
vcov_white_int2<-vcovHC(mod_int2, type="HC")
coeftest(mod_int2, vcov.=vcov_white_int2)

mod_int3 <- update(mod_int2, . ~ . + Incidents_HIV*Adult_mortality)
vcov_white_int3<-vcovHC(mod_int3, type="HC")
coeftest(mod_int3, vcov.=vcov_white_int3)

mod_fin <- mod_int3
summary(mod_fin)

# Tecniche di selezione automatica 
# (Forward)

mfor <- ols_step_forward_p(mod_full2)
mfor
# (aggiunta di variabili step by step --> diminuizione di AIC, bic, e aumento di R2)
mfor$model
summary(mfor)

mod_sel_for <- lm(Life_expectancy ~ Adult_mortality + Schooling + Alcohol_consumption +
                    Incidents_HIV + Polio + GDP_per_capita + Thinness_five_nine_years,
                    data=dati2014_rid)

# Il modello finale creato con la selezione automatica non include Developed, che noi abbiamo incluso
# per via dell'interazione
# Best Subset Selection
#mod_BSS <- ols_step_all_possible(mod_full2)
# Non funziona perchè ci sono troppe variabili

# Confronto tra il modello selezionato in modo automatico e il modello stimato 
AIC(mod_fin)
AIC(mod_sel_for)
#analisi residui 
residui <- mod_fin$residuals
plot(residui)

plot(Adult_mortality,residui)
plot(Alcohol_consumption,residui)
plot(Polio,residui)
plot(Incidents_HIV,residui)
plot(GDP_per_capita,residui)
plot(Schooling,residui)
plot(Thinness_five_nine_years,residui)
plot(Developed,residui)

data2$Country[data2$Population==max(dati2014_rid$Population)]
data2$Population[data2$Country=="China"]


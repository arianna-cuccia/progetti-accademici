#setwd("C:\\Users\\maria\\Desktop\\università\\DATA SCIENCE PER LE STRATEGIE AZIENDALI\\DATI CATEGORIALI\\PROGETTO DATI CATEGORIALI\\DATASET STUDENTI")
library(MASS)
library(car)

dati1=read.table("student-por.csv",sep=";",header=TRUE)
str(dati1)
attach(dati1)

dati <- with(dati1, {
  school <- factor(school, levels = c("GP", "MS"))
  gender <- factor(sex, levels=c("M", "F"))
  address <- factor(address, levels=c("R", "U"))
  famsize <- factor(famsize, levels = c("LE3", "GT3"), labels=c("<=3", ">3"))
  Pstatus <- factor(Pstatus, levels = c("T", "A"),, labels=c("Living together", "Apart"))
  Medu <- factor(Medu, labels=c("None", "Primary education", "5th to 9th grade", "Secondary education", "Higher education"))
  Fedu <- factor(Fedu, labels=c("None", "Primary education", "5th to 9th grade", "Secondary education", "Higher education"))
  Mjob <- factor(Mjob, levels=c("other", "teacher", "health", "services", "at_home"))
  Fjob <- factor(Fjob, levels=c("other", "teacher", "health", "services", "at_home"))
  reason <- factor(reason, levels=c("other", "home", "reputation", "course"))
  guardian <- factor(guardian, levels=c("other", "mother", "father"))
  traveltime <- factor(traveltime, labels=c("<15 min", "15 to 30 min", "30 min to 1 hour", ">1hour"))
  studytime <- factor(studytime, labels=c("<2 hours", "2 to 5 hours", "5 to 10 hours", ">10 hours"))
  failures <- factor(failures)
  levels(failures)[-(1:4)] <- ">=3"
  schoolsup <- factor(schoolsup, levels=c("no", "yes"))
  famsup <- factor(famsup, levels=c("no", "yes"))
  paid <- factor(paid, levels=c("no", "yes"))
  activities <- factor(activities, levels=c("no", "yes"))
  nursery <- factor(nursery, levels=c("no", "yes"))
  higheredu <- factor(higher, levels=c("no", "yes"))
  internet <- factor(internet, levels=c("no", "yes"))
  romantic <- factor(romantic, levels=c("no", "yes"))
  famrel <- factor(famrel, labels=c("very bad", "quite bad", "neutral", "good", "excellent"))
  freetime <- factor(freetime, labels=c("very low", "low", "moderate", "high", "very high"))
  goout <- factor(goout, labels=c("very low", "low", "moderate", "high", "very high"))
  Dalc <- factor(Dalc, labels=c("very low", "low", "moderate", "high", "very high"))
  Walc <- factor(Walc, labels=c("very low", "low", "moderate", "high", "very high")) 
  health <- factor(health, labels=c("very bad", "quite bad", "neutral", "good", "very good"))
  data.frame(G3, school, gender, age, address, famsize, Pstatus, Medu, Fedu, Mjob, Fjob, reason, guardian, 
             traveltime, studytime, failures, schoolsup, famsup, paid, activities, nursery, higheredu, internet, 
             romantic, famrel, freetime, goout, Dalc, Walc, health, absences)
})
attach(dati)


### 3) STATISTICHE DESCRITTIVE

#-- Statistiche descrittive per le variabili numeriche
summary(dati$age)
summary(dati$absences)

# Istogrammi per age e absences
library(ggplot2)

ggplot(dati, aes(x = age)) +
  geom_histogram(binwidth = 1, fill = "blue", color = "black") +
  labs(title = "Distribuzione dell'età", x = "Età", y = "Frequenza")

ggplot(dati, aes(x = absences)) +
  geom_histogram(binwidth = 5, fill = "red", color = "black") +
  labs(title = "Distribuzione delle assenze", x = "Assenze", y = "Frequenza")

#-- variabili binarie
table(dati$school)
table(dati$gender)
table(dati$higheredu)

#-- variabili categoriali
# Analisi descrittiva di `failures`
summary(dati$failures)
table(dati$failures) # Tabella di frequenza
# Analisi descrittiva di `studytime`
summary(dati$studytime)
table(dati$studytime) # Tabella di frequenza

# Grafico per `failures`
barplot(table(dati$failures), 
        main = "Distribuzione dei fallimenti scolastici", 
        col = "lightblue",
        xlab = "Numero di fallimenti", 
        ylab = "Frequenza")

# Grafico per `studytime`
barplot(table(dati$studytime), 
        main = "Tempo dedicato allo studio settimanale", 
        col = "lightgreen",
        xlab = "Ore di studio", 
        ylab = "Frequenza",
        names.arg = c("<2h", "2-5h", "5-10h", ">10h"))

### 4) OBIETTIVO DI RICERCA E TEST DI MULTICOLLINEARITÀ

# Definizione della variabile dipendente binaria "passed"
dati <- within(dati, {
  passed <- ifelse(G3<10, 0, 1)
})
attach(dati)

options(contrasts = c("contr.treatment", "contr.poly"))

# Modello completo
modfull1 <- glm(passed ~ . - G3, binomial, dati)
summary(modfull1)


# Verifica della multicollinearità
library(car)
vif(modfull1)


modfull2 <- update(modfull1, . ~ . - Dalc - Mjob - Fjob, binomial, dati)
summary(modfull2)
vif(modfull2)

# Si ricategorizzano Medu e Fedu
dati <- within(dati, {
  Medu2 <- NA
  Medu2[Medu=="None" | Medu=="Primary education"] <- "Low"
  Medu2[Medu=="5th to 9th grade" | Medu=="Secondary education"] <- "Medium"
  Medu2[Medu=="Higher education"] <- "High"
  Medu2 <- factor(Medu2, levels=c("Low", "Medium", "High"))
  Fedu2 <- NA
  Fedu2[Fedu=="None" | Fedu=="Primary education"] <- "Low"
  Fedu2[Fedu=="5th to 9th grade" | Fedu=="Secondary education"] <- "Medium"
  Fedu2[Fedu=="Higher education"] <- "High"
  Fedu2 <- factor(Fedu2, levels=c("Low", "Medium", "High"))
})
attach(dati)

# Nuovo modello completo
modfull3 <- update(modfull2, . ~ . - Medu + Medu2 - Fedu + Fedu2, binomial, dati)
summary(modfull3)

# Selezione Automatica
stepAIC(modfull3, direction="backward", data=dati)

mod_selected <- glm(formula = passed ~ school + gender + age + famsize + guardian + 
                      traveltime + failures + activities + higheredu + famrel + 
                      absences + Fedu2, family = binomial, data = dati)
summary(mod_selected)

### 5) ANALISI SULLA SIGNIFICATIVITÀ DELLE VARIABILI

# VARIABILI BINARIE E QUANTITATIVE

# Si verifica se il fattore età abbia una componente quadratica nel modello
modfull4 <- update(modfull3, . ~ . - age + I(scale(age)) + I(scale(age)^2), binomial, dati)
summary(modfull4)
# Si scarta questa ipotesi dal momento che il termine age^2 non risulta significativa
modfull5 <- update(modfull3, . ~ . - absences + I(scale(absences)) + I(scale(absences)^2), binomial, dati)
summary(modfull5)
# Neanche l'altra variabile quantitativa absences riporta una componente quadratica

# Dopo aver eliminato ciascuna variabile singolarmente, questo è il risultato finale:
modfull6 <- update(modfull3, . ~ . - address - famsize - Pstatus - schoolsup - famsup - paid - activities - nursery - internet - romantic, binomial, dati)
summary(modfull6)

# VARIABILI CATEGORIALI

#1 reason 
test1 <- update(modfull6, . ~ . - reason, binomial, dati)
summary(test1)

anova(test1, modfull6, test="Chisq")
# Si elimina dal modello


#2 guardian 
test2 <- update(test1, . ~ . - guardian, binomial, dati)
summary(test2)

anova(test2, test1, test="Chisq")
# Si elimina dal modello


#3 traveltime 
test3 <- update(test2, . ~ . - traveltime, binomial, dati)
summary(test3)

anova(test3, test2, test="Chisq")

#Ricategorizzare traveltime
dati <- within(dati, {
  traveltime2 <- as.character(traveltime)
  traveltime2[traveltime=="30 min to 1 hour"| traveltime==">1hour"] <- ">30min"
  traveltime2 <- factor(traveltime2, levels=c("<15 min", "15 to 30 min", ">30min"))
})
attach(dati)

mod_traveltime2 <- update(test2, . ~ . - traveltime + traveltime2, binomial, dati)
summary(mod_traveltime2)

anova(test3, mod_traveltime2, test="Chisq")
#Si mantiene la variabile nel modello


#4 studytime 
test4 <- update(mod_traveltime2, . ~ . - studytime, binomial, dati)
summary(test4)

anova(test4, mod_traveltime2, test="Chisq")
# La variabile così costruita non risulta statisticamente significativa

# Ricategorizzazione di studytime come variabile binaria

dati <- within(dati, {
  studytimehigh <- ifelse(studytime==">10 hours", 1, 0)
  studytimehigh <- factor(studytimehigh)
})
attach(dati)
table(studytime, studytimehigh)


mod_studytimehigh <- update(mod_traveltime2, . ~ . - studytime + studytimehigh, binomial, dati)
summary(mod_studytimehigh)

anova(test4, mod_studytimehigh, test="Chisq")
# Si mantiene nel modello

#5 famrel 
test5 <- update(mod_studytimehigh, . ~ . - famrel, binomial, dati)
summary(test5)

anova(test5, mod_studytimehigh, test="Chisq")
# Si mantiene nel modello


#6 freetime 
test6 <- update(mod_studytimehigh, . ~ . - freetime, binomial, dati)
summary(test6)

anova(test6, mod_studytimehigh, test="Chisq")
# Non statisticamente significativa

# Ricategorizzazione di freetime

dati <- within(dati, {
  freetime2 <- NA
  freetime2[freetime=="very low" | freetime=="low"] <- "Low"
  freetime2[freetime=="moderate"] <- "Medium"
  freetime2[freetime=="high" | freetime=="very high"] <- "High"
  freetime2 <- factor(freetime2, levels=c("Low", "Medium", "High"))
})
attach(dati)

mod_freetime2 <- update(mod_studytimehigh, . ~ . - freetime + freetime2, binomial, dati)
summary(mod_freetime2)

anova(test6, mod_freetime2, test="Chisq")
# Si decide di eliminarla dal modello


#7 goout 
test7 <- update(test6, . ~ . - goout, binomial, dati)
summary(test7)

anova(test7, test6, test="Chisq")
# Si dovrebbe eliminare dal modello

# Ricategorizzazione di goout 

dati <- within(dati, {
  goout2 <- NA
  goout2[goout=="very low" | goout=="low"] <- "Low"
  goout2[goout=="moderate"] <- "Medium"
  goout2[goout=="high" | goout=="very high"] <- "High"
  goout2 <- factor(goout2, levels=c("Low", "Medium", "High"))
})
attach(dati)

mod_goout2 <- update(test6, . ~ . - goout + goout2, binomial, dati)
summary(mod_goout2)

anova(test7, mod_goout2, test="Chisq")
# Si dovrebbe eliminare dal modello

# Nuova ricategorizzazione di goout
dati <- within(dati, {
  goout3 <- NA
  goout3[goout=="low" | goout=="moderate" | goout=="high"] <- "Medium"
  goout3[goout=="very low"] <- "Very low"
  goout3[goout=="very high"] <- "Very high"
  goout3 <- factor(goout3, levels=c("Very low", "Medium", "Very high"))
})
attach(dati)

mod_goout3 <- update(test6, . ~ . - goout + goout3, binomial, dati)
summary(mod_goout3)

anova(test7, mod_goout3, test="Chisq")
# Risulta statisticamente significativa


#8 Walc 
test8 <- update(mod_goout3, . ~ . - Walc, binomial, dati)
summary(test8)

anova(test8, mod_goout3, test="Chisq")
# Risulta non statisticamente significativa

# Si testa la variabile Dalc (dopo aver tolto Walc dal modello per evitare problemi di
# multicollinearità)
mod_Dalc <- update(mod_goout3, . ~ . - Walc + Dalc, binomial, dati)
summary(mod_Dalc)

anova(test8, mod_Dalc, test="Chisq")


#9 health 
test9 <- update(test8, . ~ . - health, binomial, dati)
summary(test9)

anova(test9, test8, test="Chisq")

# Ricategorizzazione di health
dati <- within(dati, {
  health2 <- NA
  health2[health=="very bad" | health=="quite bad"] <- "Bad"
  health2[health=="neutral"] <- "Neutral"
  health2[health=="good" | health=="very good"] <- "Good"
  health2 <- factor(health2, levels=c("Bad", "Neutral", "Good"))
})
attach(dati)

mod_health2 <- update(test8, . ~ . - health + health2, binomial, dati)
summary(mod_health2)

anova(test9, mod_health2, test="Chisq")
# Si elimina dal modello


#10 Medu 
test10 <- update(test9, . ~ . - Medu2, binomial, dati)
summary(test10)

anova(test10, test9, test="Chisq")
# Non risulta statisticamente significativa

# Medu Binaria
dati <- within(dati, {
  Meduhigh <- ifelse(Medu2=="Medium" | Medu2=="High", 1, 0)
})
attach(dati)

mod_Meduhigh <- update(test9, . ~ . - Medu2 + Meduhigh, binomial, dati)
summary(mod_Meduhigh)

anova(test10, mod_Meduhigh, test="Chisq")
# Non risulta comunque statisticamente significativa


#11 Fedu 
test11 <- update(test10, . ~ . - Fedu2, binomial, dati)
summary(test11)

anova(test11, test10, test="Chisq")
# Non risulta statisticamente significativa
table(Fedu2)

# Fedu binaria
dati <- within(dati, {
  Feduhigh <- ifelse(Fedu2=="Medium" | Fedu2=="High", 1, 0)
  Feduhigh <- factor(Feduhigh)
})
attach(dati)

mod_Feduhigh <- update(test10, . ~ . - Fedu2 + Feduhigh, binomial, dati)
summary(mod_Feduhigh)

anova(test11, mod_Feduhigh, test="Chisq")
# Si mantiene nel modello Feduhigh


#12 failures
test12 <- update(mod_Feduhigh, . ~ . - failures, binomial, dati)
summary(test12)

anova(test12, mod_Feduhigh, test="Chisq")

# Distinzione tra studenti che hanno subito 0,1,2 o 3 o più bocciature
min(age)
max(age)

age_axis = seq(from=15, to=22, by=1)


studente_tipo = data.frame(school="GP", gender="F", age=17, failures="0", higheredu="yes", famrel="good", absences=4,
                           traveltime="<15 min", studytimehigh="0", goout3="moderate", Feduhigh="1", schoolsup="no")

stud_0_failures <- data.frame(school="GP", gender="F", age=age_axis, higheredu="yes", famrel="good", absences=4,
                          traveltime2="<15 min", studytimehigh="0", goout3="Medium", Feduhigh="1", failures="0")

stud_1_failures <- data.frame(school="GP", gender="F", age=age_axis, higheredu="yes", famrel="good", absences=4,
                          traveltime2="<15 min", studytimehigh="0", goout3="Medium", Feduhigh="1", failures="1")

stud_2_failures <- data.frame(school="GP", gender="F", age=age_axis, higheredu="yes", famrel="good", absences=4,
                          traveltime2="<15 min", studytimehigh="0", goout3="Medium", Feduhigh="1", failures="2")

stud_3_failures <- data.frame(school="GP", gender="F", age=age_axis, higheredu="yes", famrel="good", absences=4,
                          traveltime2="<15 min", studytimehigh="0", goout3="Medium", Feduhigh="1", failures="3")

p.stud_0_failures <- predict(mod_Feduhigh, type="response", stud_0_failures)
p.stud_1_failures <- predict(mod_Feduhigh, type="response", stud_1_failures)
p.stud_2_failures <- predict(mod_Feduhigh, type="response", stud_2_failures)
p.stud_3_failures <- predict(mod_Feduhigh, type="response", stud_3_failures)


par(mfrow=c(1,1))
plot(x=age_axis, y=p.stud_0_failures, type="l", col="green", lwd=1,
     ylab="Pr(Y=1)", xlab="Età",main="Confronto tra la probabilità di essere promossi in funzione del numero di bocciature", ylim=c(0.70,1))
lines(x=age_axis, y=p.stud_1_failures, type="l", col="yellow", lwd=1)
lines(x=age_axis, y=p.stud_2_failures, type="l", col="orange", lwd=1)
lines(x=age_axis, y=p.stud_3_failures, type="l", col="red", lwd=1)
legend("bottomright", legend = c("0 bocciature", "1 bocciatura", "2 bocciature", "3 o più bocciature"), col = c("green", "yellow", "orange", "red"), 
       lty = 1, lwd = 2, cex=0.8)

#RAGGRUPPARE 3 E 4 CATEGORIA INSIEME
str(failures)
dati <- within(dati, {
  failures2 <- NA
  failures2[failures==0] <- 0
  failures2[failures==1] <- 1
  failures2[failures==2 | failures==3] <- ">=2"
  failures2 <- factor(failures2, levels=c(0, 1, ">=2"))
})
attach(dati)

mod_failures2 <- update(mod_Feduhigh, . ~ . - failures + failures2, binomial, dati)
summary(mod_failures2)

anova(test12, mod_failures2, test="Chisq")
# Infatti il p-value della statistica Chi-Quadro è ancora più basso

AIC(mod_failures2)
AIC(mod_Feduhigh)

# MODELLO FINALE CON LE SOLE VARIABILI STATISTICAMENTE SIGNIFICATIVE
mod1 <- mod_failures2
summary(mod1)


### 6) INTERAZIONE TRA VARIABILI

#1 age e gender
mod_int1 <- update(mod1, . ~ . + age*gender, binomial, dati)
summary(mod_int1)

anova(mod1, mod_int1, test="Chisq")
#Non risulta statisticamente significativa


#2 famsize e Pstatus
mod_int2 <- update(mod1, . ~ . + famsize*Pstatus, binomial, dati)
summary(mod_int2)

anova(mod1, mod_int2, test="Chisq")
#Non risulta statisticamente significativa


#3 age e famsup
mod_int3 <- update(mod1, . ~ . + age*famsup, binomial, dati)
summary(mod_int3)

anova(mod1, mod_int3, test="Chisq")
#Non risulta statisticamente significativa


#4 school e schoolsup
mod_int4 <- update(mod1, . ~ . + school*schoolsup, binomial, dati)
summary(mod_int4)

anova(mod1, mod_int4, test="Chisq")
#Non risulta statisticamente significativa


#5 school e traveltime
mod_int5 <- update(mod1, . ~ . + school*traveltime2, binomial, dati)
summary(mod_int5)

anova(mod1, mod_int5, test="Chisq")
#Non risulta statisticamente significativa


#6 school e failures
mod_int6 <- update(mod1, . ~ . + school*failures2, binomial, dati)
summary(mod_int6)

anova(mod1, mod_int6, test="Chisq")
#Non risulta statisticamente significativa


#7 gender e Pstatus
mod_int7 <- update(mod1, . ~ . + gender*Pstatus, binomial, dati)
summary(mod_int7)

anova(mod1, mod_int7, test="Chisq")
#Non risulta statisticamente significativa


#8 age e Pstatus
mod_int8 <- update(mod1, . ~ . + age*Pstatus, binomial, dati)
summary(mod_int8)

anova(mod1, mod_int8, test="Chisq")
#Non risulta statisticamente significativa


#9 famsup e Pstatus
mod_int9 <- update(mod1, . ~ . + famsup*Pstatus, binomial, dati)
summary(mod_int9)

anova(mod1, mod_int9, test="Chisq")
#Non risulta statisticamente significativa


#10 gender e studytime
mod_int10 <- update(mod1, . ~ . + gender*studytimehigh, binomial, dati)
summary(mod_int10)

anova(mod1, mod_int10, test="Chisq")
#Non risulta statisticamente significativa

#11 traveltime e studytime
mod_int11 <- update(mod1, . ~ . + traveltime2*studytimehigh, binomial, dati)
summary(mod_int11)

anova(mod1, mod_int11, test="Chisq")
#Non risulta statisticamente significativa


#12 Medu e Fedu
mod_int12 <- update(mod1, . ~ . + Meduhigh*Feduhigh, binomial, dati)
summary(mod_int12)

anova(mod1, mod_int12, test="Chisq")
#Non risulta statisticamente significativa

#13 goout3 e age
mod_int13 <- update(mod1, . ~ . + goout3*age, binomial, dati)
summary(mod_int13)

anova(mod1, mod_int13, test="Chisq")
#Non risulta statisticamente significativa


#14 goout e gender
mod_int14 <- update(mod1, . ~ . + goout3*gender, binomial, dati)
summary(mod_int14)

anova(mod1, mod_int14, test="Chisq")
#Non risulta statisticamente significativa


#15 absences e failures
mod_int15 <- update(mod1, . ~ . + absences*failures2, binomial, dati)
summary(mod_int15)

anova(mod1, mod_int15, test="Chisq")
#Non risulta statisticamente significativa


#16 age e higheredu
mod_int16 <- update(mod1, . ~ . + age*higheredu, binomial, dati)
summary(mod_int16)

anova(mod1, mod_int16, test="Chisq")
#RISULTA STATISTICAMENTE SIGNIFICATIVA ma problema di multicollinearità


#17 age e schoolsup
mod_int17 <- update(mod1, . ~ . + age*schoolsup, binomial, dati)
summary(mod_int17)

anova(mod1, mod_int17, test="Chisq")
# Stesso problema

#18 gender e higheredu
mod_int18 <- update(mod1, . ~ . + gender*higheredu, binomial, dati)
summary(mod_int18)

anova(mod1, mod_int18, test="Chisq")
# Non risulta statisticamente significativa


#19 gender e schoolsup
mod_int19 <- update(mod_int18, . ~ . + gender*schoolsup, binomial, dati)
summary(mod_int19)

anova(mod_int18, mod_int19, test="Chisq")
# Non risulta statisticamente significativa


#20 gender e failures
mod_int20 <- update(mod_int19, . ~ . + gender*failures2, binomial, dati)
summary(mod_int2)

anova(mod_int19, mod_int20, test="Chisq")
# Non risulta statisticamente significativa

# Controllo multicollinearità interazioni
vif(mod1)
# (16) age e higheredu
vif(mod_int16)
table(higheredu, passed)
# (17) age e schoolsup
vif(mod_int17)
table(schoolsup, passed)

# MODELLO FINALE
summary(mod1)
mod_fin <- mod1
summary(mod_fin)
Anova(mod_fin)
vif(mod_fin)

### 7) BONTÀ DI ADATTAMENTO DEL MODELLO DEFINITIVO AI DATI

# Test di Hosmer-Lemeshow
library(glmtoolbox)
hltest(mod_fin)

# Analisi grafica dei residui
library(car)
residualPlots(mod_fin)

# Tabella di corretta classificazione
library(caret)
pred <- predict(mod_fin,type="response")
pred0.5 <- ifelse(pred<=0.5,0,1)
xtab <- table(pred0.5, passed)
#-- pred0.5 = valori previsti
#-- passed = valori osservati
cm <- caret::confusionMatrix(xtab)
cm

# curva di ROC
library(pROC)

roc(passed, pred)
rocplot<-roc(passed~pred, col = "red", plot=TRUE, print.auc=T, legacy.axes = T,
             main = "Curva di ROC")


### 8) INTERPRETAZIONE DEL MODELLO

exp(cbind(coef(mod_fin), confint.default(mod_fin)))

# Analisi grafica della variabile famrel 
stud_famrel_verybad <- data.frame(school="GP", gender="F", age=age_axis, higheredu="yes", famrel="very bad", absences=4,
                                  traveltime2="<15 min", studytimehigh="0", goout3="Medium", Feduhigh="1", failures2="0")
stud_famrel_quitebad <- data.frame(school="GP", gender="F", age=age_axis, higheredu="yes", famrel="quite bad", absences=4,
                                   traveltime2="<15 min", studytimehigh="0", goout3="Medium", Feduhigh="1", failures2="0")
stud_famrel_neutral <- data.frame(school="GP", gender="F", age=age_axis, higheredu="yes", famrel="neutral", absences=4,
                                  traveltime2="<15 min", studytimehigh="0", goout3="Medium", Feduhigh="1", failures2="0")
stud_famrel_good <- data.frame(school="GP", gender="F", age=age_axis, higheredu="yes", famrel="good", absences=4,
                               traveltime2="<15 min", studytimehigh="0", goout3="Medium", Feduhigh="1", failures2="0")
stud_famrel_excellent <- data.frame(school="GP", gender="F", age=age_axis, higheredu="yes", famrel="excellent", absences=4,
                                    traveltime2="<15 min", studytimehigh="0", goout3="Medium", Feduhigh="1", failures2="0")

p.stud_famrel_verybad <- predict(mod_fin, type="response", stud_famrel_verybad)
p.stud_famrel_quitebad <- predict(mod_fin, type="response", stud_famrel_quitebad)
p.stud_famrel_neutral <- predict(mod_fin, type="response", stud_famrel_neutral)
p.stud_famrel_good <- predict(mod_fin, type="response", stud_famrel_good)
p.stud_famrel_excellent <- predict(mod_fin, type="response", stud_famrel_excellent)

par(mfrow=c(1,1))
plot(x=age_axis, y=p.stud_famrel_verybad, type="l", col="red", lwd=1,
     ylab="Pr(Y=1)", xlab="Età", main="Confronto tra la probabilità di essere promossi in funzione della relazione con i genitori", ylim=c(0.92,1))
lines(x=age_axis, y=p.stud_famrel_quitebad, type="l", col="orange", lwd=1)
lines(x=age_axis, y=p.stud_famrel_neutral, type="l", col="yellow", lwd=1)
lines(x=age_axis, y=p.stud_famrel_good, type="l", col="pink", lwd=1)
lines(x=age_axis, y=p.stud_famrel_excellent, type="l", col="green", lwd=1)
legend("bottomleft", legend = c("Very bad", "Quite bad", "Neutral", "Good", "Excellent"), col = c("red", "orange","yellow", "pink", "green"), 
       lty = 1, lwd = 2, cex = 0.5)


### 9) STIMA DELLE PROBABILITÀ

# Identikit studente medio
# (Logica utilizzata: variabili continue -> media/ variabili categoriali -> moda)
median(as.numeric(school)) #GP
median(as.numeric(gender)) #F
mean(age) #17
median(as.numeric(failures)) #0
median(as.numeric(higheredu)) #Yes
table(famrel) #Good (4)
mean(absences) #4
table(traveltime2) # <15 min
table(studytimehigh) #0 
table(goout3) # Medium 
table(Feduhigh) #High
table(schoolsup) #No


# Probabilità stimata per uno studente tipo (medio)
studente_tipo = data.frame(school="GP", gender="F", age=17, failures2="0", higheredu="yes", famrel="good", absences=4,
                           traveltime2="<15 min", studytimehigh="0", goout3="Medium", Feduhigh="1", schoolsup="no")
prob_studente_tipo <- predict(mod_fin, type="response", studente_tipo)
prob_studente_tipo

# Probabilità stimata per uno studente meno bravo
stud_meno_bravo <- data.frame(school="MS", gender="M", age=15, higheredu="no", famrel="very bad", absences=32, 
                              traveltime2="<15 min", studytimehigh="0", goout3="Very high", Feduhigh="0", failures2=">=2",
                              schoolsup="yes")
p.stud_meno_bravo <- predict(mod_fin, type="response", stud_meno_bravo)
p.stud_meno_bravo

# Probabilità stimata per uno studente più bravo
stud_piu_bravo <- data.frame(school="GP", gender="F", age=22, higheredu="yes", famrel="quite bad", absences=0, 
                             traveltime2="15 to 30 min", studytimehigh="1", goout3="Medium", Feduhigh="1", failures2="0",
                             schoolsup="no")
p.stud_piu_bravo <- predict(mod_fin, type="response", stud_piu_bravo)
p.stud_piu_bravo

# GRAFICI SULL'ANDAMENTO DELLA PROBABILITÀ

# Studente tipo: Probabilità di essere promossi in funzione dell'età
stud_age <- data.frame(school="GP", gender="F", age=age_axis, failures2="0", higheredu="yes", famrel="good", absences=4,
                                    traveltime2="<15 min", studytimehigh="0", goout3="Medium", Feduhigh="1", schoolsup="no")

p.stud_age <- predict(mod_fin, type="response", stud_age)

par(mfrow=c(1,1))
plot(x=age_axis, y=p.stud_age, type="l", col="blue", lwd=2,
     ylab="Pr(Y=1)", xlab="Età", main="Probabilità di essere promossi in funzione dell'età")


# Studente tipo: Probabilità di essere promossi in funzione del numero di assenze
hist(absences)
max(absences)
absences_axis = seq(from=0, to=32, by=1)

stud_absences <- data.frame(school="GP", gender="F", age=17, failures2="0", higheredu="yes", famrel="good", absences=absences_axis,
                       traveltime2="<15 min", studytimehigh="0", goout3="Medium", Feduhigh="1", schoolsup="no")

p.stud_absences <- predict(mod_fin, type="response", stud_absences)

par(mfrow=c(1,1))
plot(x=absences_axis, y=p.stud_absences, type="l", col="red", lwd=2,
     ylab="Pr(Y=1)", xlab="Assenze", main="Probabilità di essere promossi in funzione del numero di assenze")


# Studente tipo: Distinzione tra femmina e maschio, in funzione dell'età
stud_femmina <- data.frame(school="GP", gender="F", age=age_axis, failures2="0", higheredu="yes", famrel="good", absences=4,
                            traveltime2="<15 min", studytimehigh="0", goout3="Medium", Feduhigh="1", schoolsup="no")

stud_maschio <- data.frame(school="GP", gender="M", age=age_axis, failures2="0", higheredu="yes", famrel="good", absences=4,
                            traveltime2="<15 min", studytimehigh="0", goout3="Medium", Feduhigh="1", schoolsup="no")

p.stud_femmina <- predict(mod_fin, type="response", stud_femmina)
p.stud_maschio <- predict(mod_fin, type="response", stud_maschio)

par(mfrow=c(1,1))
plot(x=age_axis, y=p.stud_femmina, type="l", col="pink", lwd=2,
     ylab="Pr(Y=1)", xlab="Età", main="Confronto tra la probabilità di essere promossi tra maschi e femmine, in funzione dell'età", ylim=c(0.92,1))
lines(x=age_axis, y=p.stud_maschio, type="l", col="blue", lwd=2)
legend("bottomright", legend = c("Maschi", "Femmine"), col = c("blue", "pink"), 
       lty = 1, lwd = 2)


# Studente tipo: Distinzione tra le scuole GP e MS, in funzione del numero di bocciature
stud_GP <- data.frame(school="GP", gender="F", age=17, failures2="0", higheredu="yes", famrel="good", absences=absences_axis,
                           traveltime2="<15 min", studytimehigh="0", goout3="Medium", Feduhigh="1", schoolsup="no")

stud_MS <- data.frame(school="MS", gender="F", age=17, failures2="0", higheredu="yes", famrel="good", absences=absences_axis,
                           traveltime2="<15 min", studytimehigh="0", goout3="Medium", Feduhigh="1", schoolsup="no")

p.stud_GP <- predict(mod_fin, type="response", stud_GP)
p.stud_MS <- predict(mod_fin, type="response", stud_MS)

par(mfrow=c(1,1))
plot(x=absences_axis, y=p.stud_GP, type="l", col="purple", lwd=2,
     ylab="Pr(Y=1)", xlab="Assenze", main="Confronto tra la probabilità di essere promossi tra gli studenti delle due scuole, GP e MS, in funzione del numero di assenze", ylim=c(0.50,1))
lines(x=absences_axis, y=p.stud_MS, type="l", col="orange", lwd=2)
legend("bottomleft", legend = c("Scuola GP", "Scuola MS"), col = c("purple", "orange"), 
       lty = 1, lwd = 2)


# Studente tipo: Distinzione tra studenti che hanno subito 0,1, 2 o più bocciature
stud_0_fail <- data.frame(school="GP", gender="F", age=age_axis, failures2="0", higheredu="yes", famrel="good", absences=4,
                       traveltime2="<15 min", studytimehigh="0", goout3="Medium", Feduhigh="1", schoolsup="no")

stud_1_fail <- data.frame(school="GP", gender="F", age=age_axis, failures2="1", higheredu="yes", famrel="good", absences=4,
                       traveltime2="<15 min", studytimehigh="0", goout3="Medium", Feduhigh="1", schoolsup="no")

stud_2_fail <- data.frame(school="GP", gender="F", age=age_axis, failures2=">=2", higheredu="yes", famrel="good", absences=4,
                       traveltime2="<15 min", studytimehigh="0", goout3="Medium", Feduhigh="1", schoolsup="no")

p.stud_0_fail <- predict(mod_fin, type="response", stud_0_fail)
p.stud_1_fail <- predict(mod_fin, type="response", stud_1_fail)
p.stud_2_fail <- predict(mod_fin, type="response", stud_2_fail)

par(mfrow=c(1,1))
plot(x=age_axis, y=p.stud_0_fail, type="l", col="green", lwd=1,
     ylab="Pr(Y=1)", xlab="Età", main="Confronto tra le probabilità di essere promossi in funzione del numero di bocciature", ylim=c(0.75,1))
lines(x=age_axis, y=p.stud_1_fail, type="l", col="orange", lwd=1)
lines(x=age_axis, y=p.stud_2_fail, type="l", col="red", lwd=1)
legend("bottomright", legend = c("0 bocciature", "1 bocciatura", "2 o più bocciature"), col = c("green", "orange", "red"), 
       lty = 1, lwd = 2,cex = 0.8)


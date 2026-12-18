library(lattice)
library(BiocManager)
library(gridExtra)
library(gRain)
library(Rgraphviz)
library(graph)
library(dplyr)
library(bnlearn)
library(dplyr)
library(ggplot2)

data<-read.csv("data lung cancer.csv", header=TRUE)
head(data)
str(data)

as.factor(data$Level)
summary(data)



#### Discretizzazione e cambio nomi variabili
data_disc <- data %>%
  mutate(
    # GENDER (Mapping esplicito 1->M, 2->F)
    Gender = factor(Gender, levels = c(1, 2), labels = c("M", "F")),
    
    # AGE
    Age = cut(Age, 
              breaks = c(-Inf, 30, 45, Inf), 
              labels = c("0-30", "31-45", "46+"), 
              right = TRUE),
    
    # VARIABILI BINARIE
    Air.Poll = factor(ifelse(`Air.Pollution` <= 5, "Low", "High"), levels = c("Low", "High")),
    Bal.Diet = factor(ifelse(`Balanced.Diet` <= 4, "Low", "High"), levels = c("Low", "High")),
    Cough.Bl = factor(ifelse(`Coughing.of.Blood` <= 5, "Low", "High"), levels = c("Low", "High")),
    Short.Br = factor(ifelse(`Shortness.of.Breath` <= 4, "Low", "High"), levels = c("Low", "High")),
    Wheezing = factor(ifelse(Wheezing <= 4, "Low", "High"), levels = c("Low", "High")),
    Fr.Cold = factor(ifelse(`Frequent.Cold` <= 3, "Low", "High"), levels = c("Low", "High")),
    
    # VARIABILI A 3 LIVELLI
    
    Gen.Risk = factor(case_when(
      `Genetic.Risk` <= 3 ~ "Low",
      `Genetic.Risk` <= 6 ~ "Medium",
      TRUE ~ "High"
    ), levels = c("Low", "Medium", "High"), ordered = TRUE),
    
    Chr.Disease = factor(case_when(
      `chronic.Lung.Disease` <= 3 ~ "Low",
      `chronic.Lung.Disease` <= 5 ~ "Medium",
      TRUE ~ "High"
    ), levels = c("Low", "Medium", "High"), ordered = TRUE),
    
    Smoking = factor(case_when(
      Smoking <= 3 ~ "Low",
      Smoking <= 6 ~ "Medium",
      TRUE ~ "High"
    ), levels = c("Low", "Medium", "High"), ordered = TRUE),
    
    P.Smoker = factor(case_when(
      `Passive.Smoker` <= 3 ~ "Low",
      `Passive.Smoker` <= 6 ~ "Medium",
      TRUE ~ "High"
    ), levels = c("Low", "Medium", "High"), ordered = TRUE),
    
    Fatigue = factor(case_when(
      Fatigue <= 3 ~ "Low",
      Fatigue <= 7 ~ "Medium",
      TRUE ~ "High"
    ), levels = c("Low", "Medium", "High"), ordered = TRUE),
    
    Dry.Cough = factor(case_when(
      `Dry.Cough` <= 2 ~ "Low",
      `Dry.Cough` <= 5 ~ "Medium",
      TRUE ~ "High"
    ), levels = c("Low", "Medium", "High"), ordered = TRUE),
    
    # TARGET
    Level = factor(Level, levels = c("Low", "Medium", "High"), ordered = TRUE)
  ) %>%
  select(Gender, Age, Air.Poll, Bal.Diet, Cough.Bl, Short.Br, 
         Wheezing , Fr.Cold, Gen.Risk, Chr.Disease, Smoking,
         P.Smoker, Fatigue, Dry.Cough, Level)

str(data_disc)
names(data_disc)


#### Addestramento automatico con HC

# Settiamo la blacklist

# 1. Definiamo i gruppi di variabili
  # TIER 1: Biologiche
bio <- c("Gender", "Age", "Gen.Risk")

  # TIER 2: Rischi Ambientali / Stile di Vita
risk <- c("Air.Poll", "Smoking", "P.Smoker", "Bal.Diet")

  # TIER 3: Stato patologico
state <- c("Chr.Disease") 

  # TARGET
disease <- "Level"

  # TIER 4: Sintomi Acuti
symptoms <- c("Cough.Bl", "Short.Br", "Wheezing", "Fatigue", "Dry.Cough", "Fr.Cold")

all_vars <- c(bio, risk, state, symptoms, disease)

# 2. Costruzione della Blacklist Programmatica
bl_df <- data.frame(from = character(), to = character(), stringsAsFactors = FALSE)

  # REGOLA A: I Sintomi NON causano i Rischi 
for (symptom in symptoms) {
  forbidden_destinations <- c(bio, risk, state, disease)
  bl_df <- rbind(bl_df, expand.grid(from = symptom, to = forbidden_destinations, stringsAsFactors = FALSE))
}

  # REGOLA B: Gli Stati Patologici NON causano i Rischi Ambientali 
for (stato in state) {
  forbidden_destinations <- c(bio, risk)
  bl_df <- rbind(bl_df, expand.grid(from = stato, to = forbidden_destinations, stringsAsFactors = FALSE))
}

  # REGOLA C: I Fattori di Rischio NON causano le Variabili Biologiche
for (rischio in risk) {
  bl_df <- rbind(bl_df, expand.grid(from = rischio, to = bio, stringsAsFactors = FALSE))
}

  # REGOLA D: Vietare gli archi che vanno da Level verso bio, risk e state

forbidden_destinations_from_disease <- c(bio, risk, state)
bl_df <- rbind(bl_df, expand.grid(from = disease, to = forbidden_destinations_from_disease, stringsAsFactors = FALSE))


  # REGOLA E : Gender, Age, Air.Poll, Gen.Risk (sono esogene)
roots <- c("Gender", "Age", "Air.Poll", "Gen.Risk")
for (r in roots) {
  sources <- setdiff(all_vars, r)
  bl_df <- rbind(bl_df, expand.grid(from = sources, to = r, stringsAsFactors = FALSE))
}


#Altri vincoli
bl_df <- rbind(bl_df, data.frame(from = "Gender", to = "Air.Poll"))
bl_df <- rbind(bl_df, data.frame(from = "Gen.Risk", to = "Air.Poll"))
bl_df <- rbind(bl_df, data.frame(from = "Gen.Risk", to = "Bal.Diet"))
bl_df <- rbind(bl_df, data.frame(from = "Gen.Risk", to = "Smoking"))
bl_df <- rbind(bl_df, data.frame(from = "Gen.Risk", to = "P.Smoker"))
bl_df <- rbind(bl_df, data.frame(from = "Age", to = "Air.Poll"))
bl_df <- rbind(bl_df, data.frame(from = "Air.Poll", to = "Bal.Diet"))
bl_df <- rbind(bl_df, data.frame(from = "Air.Poll", to = "Smoking"))
bl_df <- rbind(bl_df, data.frame(from = "Air.Poll", to = "P.Smoker"))
bl_df <- rbind(bl_df, data.frame(from = "Bal.Diet", to = "P.Smoker"))
bl_df <- rbind(bl_df, data.frame(from = "Bal.Diet", to = "Air.Poll"))
bl_df <- rbind(bl_df, data.frame(from = "Smoking", to = "Air.Poll"))
bl_df <- rbind(bl_df, data.frame(from = "P.Smoker", to = "Bal.Diet"))
bl_df <- rbind(bl_df, data.frame(from = "P.Smoker", to = "Air.Poll"))

# 3. Pulizia e Output Finale
bl_df <- unique(bl_df) 
blacklist <- as.matrix(bl_df)



# Costruzione modelli
rb_hc_aic <- hc(data_disc, blacklist=blacklist, score="aic")
score(rb_hc_aic, data=data_disc, type="aic")
# Score = -7493.341
p <- graphviz.plot(rb_hc_aic)
nodeRenderInfo(p) <- list(
  fill = c("Gender" = "lightblue", "Age" = "lightblue", "Gen.Risk" = "lightblue",
           "Air.Poll" = "mediumorchid1", "Smoking" = "mediumorchid1", "P.Smoker" = "mediumorchid1", "Bal.Diet" = "mediumorchid1",
           "Chr.Disease" = "gold",
           "Cough.Bl" = "brown1", "Short.Br" = "brown1", "Wheezing" = "brown1", "Fatigue" = "brown1", "Dry.Cough" = "brown1", "Fr.Cold"= "brown1",
           "Level" = "lawngreen"),
  fontsize = 16)
renderGraph(p)
dev.off()
#  average markov blanket size:           7.07 
#average neighbourhood size:            5.07 
#average branching factor:              2.53 

rb_hc_bic <- hc(data_disc, blacklist=blacklist,  score="bic")
score(rb_hc_bic, data=data_disc, type="bic")
# Score = -8543.502
p <- graphviz.plot(rb_hc_bic)
nodeRenderInfo(p) <- list(
  fill = c("Gender" = "lightblue", "Age" = "lightblue", "Gen.Risk" = "lightblue",
           "Air.Poll" = "mediumorchid1", "Smoking" = "mediumorchid1", "P.Smoker" = "mediumorchid1", "Bal.Diet" = "mediumorchid1",
           "Chr.Disease" = "gold",
           "Cough.Bl" = "brown1", "Short.Br" = "brown1", "Wheezing" = "brown1", "Fatigue" = "brown1", "Dry.Cough" = "brown1", "Fr.Cold"= "brown1",
           "Level" = "lawngreen"),
  fontsize = 16)
renderGraph(p)
dev.off()
#  average markov blanket size:           6.93 
#average neighbourhood size:            4.27 
#average branching factor:              2.13 

rb_hc_bde <- hc(data_disc, blacklist=blacklist, score="bde")
score(rb_hc_bde, data=data_disc, type="bde")
# Score = -6790.634
p <- graphviz.plot(rb_hc_bde)
nodeRenderInfo(p) <- list(
  fill = c("Gender" = "lightblue", "Age" = "lightblue", "Gen.Risk" = "lightblue",
           "Air.Poll" = "mediumorchid1", "Smoking" = "mediumorchid1", "P.Smoker" = "mediumorchid1", "Bal.Diet" = "mediumorchid1",
           "Chr.Disease" = "gold",
           "Cough.Bl" = "brown1", "Short.Br" = "brown1", "Wheezing" = "brown1", "Fatigue" = "brown1", "Dry.Cough" = "brown1", "Fr.Cold"= "brown1",
           "Level" = "lawngreen"),
  fontsize = 16)
renderGraph(p)
dev.off()

#  average markov blanket size:           9.20 
#average neighbourhood size:            6.93 
#average branching factor:              3.47


# Argomenti restart e perturb
set.seed(123)
rb_hc_bic2 <- hc(data_disc, blacklist=blacklist,  score="bic", restart=100, perturb=15)
score(rb_hc_bic2, data=data_disc, type="bic")
# Score = -8334.106
p <- graphviz.plot(rb_hc_bic2, render = TRUE)
nodeRenderInfo(p) <- list(
  fill = c("Gender" = "lightblue", "Age" = "lightblue", "Gen.Risk" = "lightblue",
           "Air.Poll" = "mediumorchid1", "Smoking" = "mediumorchid1", "P.Smoker" = "mediumorchid1", "Bal.Diet" = "mediumorchid1",
           "Chr.Disease" = "gold",
           "Cough.Bl" = "brown1", "Short.Br" = "brown1", "Wheezing" = "brown1", "Fatigue" = "brown1", "Dry.Cough" = "brown1", "Fr.Cold"= "brown1",
           "Level" = "lawngreen"),
  fontsize = 16)
renderGraph(p)
dev.off()

# Algoritmo Tabu (Il risultato non cambia nonostante i tentativi di parametri diversi)
rb_tabu <- tabu(data_disc, blacklist=blacklist,  score="bic", tabu=20, max.tabu=20)
score(rb_tabu, data=data_disc, type="bic")
# Score = -8477.461


#### Scelta modello rb_hc_bic2

# Verifica significatività archi

AS.bic2.x2<- arrange(arc.strength(rb_hc_bic2, data = data_disc, criterion = "x2", debug=TRUE), desc(strength))
AS.bic2.mi<- arrange(arc.strength(rb_hc_bic2, data = data_disc, criterion = "mi", debug=TRUE), desc(strength))




#### Settiamo la whitelist
ci.test("Smoking","Level", c("P.Smoker", "Bal.Diet", "Gen.Risk"), test="x2", data=data_disc)
ci.test("Chr.Disease","Level", c("P.Smoker", "Bal.Diet", "Gen.Risk"), test="x2", data=data_disc)

whitelist <- data.frame(from= c("Smoking", "Chr.Disease"), to= c("Level", "Level"))

# Addestriamo di nuovo la rete
set.seed(123)
rb_hc_bic3 <- hc(data_disc, blacklist=blacklist, whitelist=whitelist,  score="bic", restart=100, perturb=15)
score(rb_hc_bic3, data=data_disc, type="bic")
# Score = -8370.529
p <- graphviz.plot(rb_hc_bic3, render = TRUE)
nodeRenderInfo(p) <- list(
  fill = c("Gender" = "lightblue", "Age" = "lightblue", "Gen.Risk" = "lightblue",
           "Air.Poll" = "mediumorchid1", "Smoking" = "mediumorchid1", "P.Smoker" = "mediumorchid1", "Bal.Diet" = "mediumorchid1",
           "Chr.Disease" = "gold",
           "Cough.Bl" = "brown1", "Short.Br" = "brown1", "Wheezing" = "brown1", "Fatigue" = "brown1", "Dry.Cough" = "brown1", "Fr.Cold"= "brown1",
           "Level" = "lawngreen"),
  fontsize = 16)
renderGraph(p)
dev.off()


AS.bic3.x2<- arrange(arc.strength(rb_hc_bic3, data = data_disc, criterion = "x2", debug=TRUE), desc(strength))
AS.bic3.mi<- arrange(arc.strength(rb_hc_bic3, data = data_disc, criterion = "mi", debug=TRUE), desc(strength))

#Si analizzano visivamente tutti gli archi 
arcs(rb_hc_bic3)

# Rimozione arco tra Bal.Diet e Cough.Bl
rb_fin <- drop.arc(rb_hc_bic3, from="Bal.Diet", to="Cough.Bl")

# Valutazione rb_fin
score(rb_fin, data=data_disc, type="bic")

AS.fin.x2<- arrange(arc.strength(rb_fin, data = data_disc, criterion = "x2", debug=TRUE), desc(strength))
AS.fin.mi<- arrange(arc.strength(rb_fin, data = data_disc, criterion = "mi", debug=TRUE), desc(strength))
AS.fin.bic<- arrange(arc.strength(rb_fin, data = data_disc, criterion = "bic", debug=TRUE), desc(strength))

p <- graphviz.plot(rb_fin, render = TRUE)
nodeRenderInfo(p) <- list(
  fill = c("Gender" = "lightblue", "Age" = "lightblue", "Gen.Risk" = "lightblue",
           "Air.Poll" = "mediumorchid1", "Smoking" = "mediumorchid1", "P.Smoker" = "mediumorchid1", "Bal.Diet" = "mediumorchid1",
           "Chr.Disease" = "gold",
           "Cough.Bl" = "brown1", "Short.Br" = "brown1", "Wheezing" = "brown1", "Fatigue" = "brown1", "Dry.Cough" = "brown1", "Fr.Cold"= "brown1",
           "Level" = "lawngreen"),
  fontsize = 16)
renderGraph(p)
dev.off()

# Grafico con gli archi spessi
p<-strength.plot(rb_fin, strength=AS.fin.bic,
              main="significatività locale delle dipendenze",
              layout="dot",
              shape="rectangle",
              fontsize=16)
nodeRenderInfo(p) <- list(
  fill = c("Gender" = "lightblue", "Age" = "lightblue", "Gen.Risk" = "lightblue",
           "Air.Poll" = "mediumorchid1", "Smoking" = "mediumorchid1", "P.Smoker" = "mediumorchid1", "Bal.Diet" = "mediumorchid1",
           "Chr.Disease" = "gold",
           "Cough.Bl" = "brown1", "Short.Br" = "brown1", "Wheezing" = "brown1", "Fatigue" = "brown1", "Dry.Cough" = "brown1", "Fr.Cold"= "brown1",
           "Level" = "lawngreen"),
  fontsize = 16)
edgeRenderInfo(p) <- list(col = "grey75")
renderGraph(p)
dev.off()


# Complete Partial DAG
cpdag <- cpdag(rb_fin)
modelstring(rb_fin)

p <- graphviz.plot(cpdag, render = TRUE)
nodeRenderInfo(p) <- list(
  fill = c("Gender" = "lightblue", "Age" = "lightblue", "Gen.Risk" = "lightblue",
           "Air.Poll" = "mediumorchid1", "Smoking" = "mediumorchid1", "P.Smoker" = "mediumorchid1", "Bal.Diet" = "mediumorchid1",
           "Chr.Disease" = "gold",
           "Cough.Bl" = "brown1", "Short.Br" = "brown1", "Wheezing" = "brown1", "Fatigue" = "brown1", "Dry.Cough" = "brown1", "Fr.Cold"= "brown1",
           "Level" = "lawngreen"),
  fontsize = 16)
renderGraph(p)
dev.off()

#################################################

# INFERENZA

# Determiniamo la stima di massiverosimiglianza dei parametri
bn.mle <- bn.fit(rb_fin, data = data_disc, method = "mle")


# Stime con Bayes
bn.bayes <- bn.fit(rb_fin, data = data_disc, method = "bayes",iss = 5)

nparams(bn.bayes)


### RAPPRESENTARE LE TABELLE DI PROBABILITA' CONDIZIONATE

# 1. Sistre la CPT del nodo Level come un data frame

cpt_table <- coef(bn.bayes$Level) 
df_cpt <- as.data.frame.table(cpt_table)

# Rinominiamo le colonne
colnames(df_cpt)[ncol(df_cpt)] <- "Probabilità"
colnames(df_cpt)[1] <- "Level"

# 2. Creiamo il grafico con ggplot2

ggplot(df_cpt, aes(x = Level, y = Probabilità, fill = Level)) +
  geom_bar(stat = "identity", position = "dodge") +
  facet_grid(Smoking ~ Bal.Diet + Chr.Disease, labeller = label_both) + 
  scale_fill_brewer(palette = "Set1") +
  theme_minimal() +
  labs(
    title = "Distribuzione di Probabilità Condizionata (CPT) di Level",
    subtitle = "Condizionata a: Smoking (Righe) vs Dieta e Malattia Cronica (Colonne)",
    y = "Probabilità",
    x = "Livello Tumore"
  ) +
  theme(
    strip.text = element_text(size = 10, face = "bold"),
    legend.position = "bottom"
  )


### D-SEPARAZIONE

#Connessione seriale
dsep(rb_fin, x = "Gender", y = "Level", z = "Smoking")

# Connessione divergente
dsep(rb_fin, x = "P.Smoker", y = "Bal.Diet", z = c("Age", "Smoking"))


# Connessione Convergente 

#Parte 1: Indipendenza a priori

dsep(rb_fin, x = "Gen.Risk", y = "Bal.Diet")

# Test Convergente Parte 2: Dipendenza data l'evidenza (Collider)

dsep(rb_fin, x = "Gen.Risk", y = "Bal.Diet", z = "Chr.Disease")

# Verifica esistenza percorso
path.exists(rb_fin, from = "Smoking", to = "Short.Br")


### Inferenza esatta
junction <- compile(as.grain(bn.bayes))

##1) Dato un paziente che presenta sintomi specifici (Emottisi e Respiro Corto), qual è la probabilità esatta che il tumore sia di livello 'High'?

evidenza_sintomi <- setEvidence(junction, 
                                nodes = c("Cough.Bl", "Short.Br"), 
                                states = c("High", "High")) 

query1 <- querygrain(junction, nodes = "Level")$Level
query1_ev <- querygrain(evidenza_sintomi, nodes = "Level")$Level

query1
query1_ev


## 2) Si considerino due profili di paziente: A) Fumatore attivo B) Non fumatore, esposto a Inquinamento e Fumo passivo. Chi ha la probabilità più alta di sviluppare un tumore grave? 

# --- Profilo A ---
evidenza_A <- setEvidence(junction, 
                          nodes = c("Smoking"), 
                          states = c("High"))
prob_A <- querygrain(evidenza_A, nodes = "Level")$Level

# --- Profilo B ---
evidenza_B <- setEvidence(junction, 
                          nodes = c("Smoking", "Air.Poll", "P.Smoker"), 
                          states = c("Low", "High", "High")) 
prob_B <- querygrain(evidenza_B, nodes = "Level")$Level

prob_A
prob_B

## 3) Qual è la probabilità di possedere un rischio genetico se si ha un'evidenza sulla presenza di patologie polmonari croniche? Come cambia la stessa probabilità se si aggiunge un'evidenza sullo stato di Fumatore passivo?

# Connessione convergente

# Caso 1: Solo Chr.Disease osservato
ev_chronic <- setEvidence(junction, nodes = "Chr.Disease", states = "High")
prob_1 <- querygrain(ev_chronic, nodes = "Gen.Risk")$Gen.Risk

# Caso 2: Chr.Disease + Sappiamo che P.Smoker = High
# "Explaining Away": 
ev_diff <- setEvidence(junction, nodes = c("P.Smoker", "Chr.Disease"), states = c("High", "High"))
prob_2 <- querygrain(ev_diff, nodes = "Gen.Risk")$Gen.Risk

prob_1
prob_2

## 4) Quali sono le differenze tra le distribuzioni di probabilità del livello di gravità del tumore in relazione al genere? Tali differenze si modificano se si assume che la variabile "Smoking" sia fissata al valore "High"? 

# Non condizionando su Smoking
ev_male1 <- setEvidence(junction, 
                       nodes = c("Gender"), 
                       states = c("M")) 
risk_male <- querygrain(ev_male1, nodes = "Level")$Level


ev_female1 <- setEvidence(junction, 
                         nodes = c("Gender"), 
                         states = c("F")) 
risk_female <- querygrain(ev_female1, nodes = "Level")$Level

risk_male
risk_female

# Condizionando su Smoking (diventano indipendenti perchè il percorso è bloccato)
ev_male2 <- setEvidence(junction, 
                      nodes = c("Gender", "Smoking"), 
                      states = c("M", "High")) 
risk_male_smoke <- querygrain(ev_male2, nodes = "Level")$Level

ev_female2 <- setEvidence(junction, 
                         nodes = c("Gender", "Smoking"), 
                         states = c("F", "High")) 
risk_female_smoke <- querygrain(ev_female2, nodes = "Level")$Level

risk_male_smoke
risk_female_smoke


## 5) Qual è la probabilità che un paziente presenti Emottisi se ha già la Tosse Secca? Come cambia la distribuzione di probabilità se si ha un'evidenza sul fatto che il paziente sia anche fumatore (Smoking = High)?
query_cond <- querygrain(junction, 
                         nodes = c("Cough.Bl", "Dry.Cough"), 
                         type = "conditional")


ev_smoker <- setEvidence(junction, nodes = "Smoking", states = "High")

query_cond_sm <- querygrain(ev_smoker, 
                         nodes = c("Cough.Bl", "Dry.Cough"), 
                         type = "conditional")

query_cond
query_cond_sm


## 6) Qual è la probabilità che un paziente presenti contemporaneamente Fatica e Respiro corto, al variare della gravità del tumore?
ev_lev_low <- setEvidence(junction, nodes = "Level", states = "Low")
ev_lev_med <- setEvidence(junction, nodes = "Level", states = "Medium")
ev_lev_high <- setEvidence(junction, nodes = "Level", states = "High")

query_joint_low <- querygrain(ev_lev_low, 
                          nodes = c("Fatigue", "Short.Br"), 
                          type = "joint")

query_joint_med <- querygrain(ev_lev_med, 
                              nodes = c("Fatigue", "Short.Br"), 
                              type = "joint")

query_joint_high <- querygrain(ev_lev_high, 
                              nodes = c("Fatigue", "Short.Br"), 
                              type = "joint")

query_joint_low
query_joint_med
query_joint_high



### INFERENZA APPROSSIMATA
## Query: Qual è la distribuzione di probabilità del livello di gravità di tumore in un paziente che presenta un Rischio genetico alto (livello High) e che conduce uno stile di vita salutare caratterizzato da una dieta bilanciata e lontano dal vizio del fumo?

set.seed(123)
prob_low <- cpquery(
  fitted = bn.bayes, 
  event = (Level == "Low"), 
  evidence = (Gen.Risk == "High" & Bal.Diet == "High" & Smoking == "Low"), # Assumendo "High" = Dieta Buona/Rischio Alto
  method = "ls", 
  n = 10^7 
)

prob_medium <- cpquery(
  fitted = bn.bayes, 
  event = (Level == "Medium"), 
  evidence = (Gen.Risk == "High" & Bal.Diet == "High" & Smoking == "Low"), # Assumendo "High" = Dieta Buona/Rischio Alto
  method = "ls", 
  n = 10^7 
)

prob_high <- cpquery(
  fitted = bn.bayes, 
  event = (Level == "High"), 
  evidence = (Gen.Risk == "High" & Bal.Diet == "High" & Smoking == "Low"), # Assumendo "High" = Dieta Buona/Rischio Alto
  method = "ls", 
  n = 10^7 
)

prob_low
prob_medium
prob_high

# Simulazione con inferenza esatta
ev_healthy <- setEvidence(junction, 
                         nodes = c("Gen.Risk", "Bal.Diet", "Smoking"), 
                         states = c("High", "High", "Low")) 
risk <- querygrain(ev_healthy, nodes = "Level")$Level

risk









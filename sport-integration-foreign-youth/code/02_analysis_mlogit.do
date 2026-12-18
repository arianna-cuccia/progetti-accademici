cd "C:\Users\39339\Desktop\UNIVERSITÀ\Data Science\I ANNO\I SEMESTRE\Demografia Computazionale\Progetto Demografia Computazionale - Arianna Cuccia\Datasets"

use "INTEG2GEN_A2015_modif.dta"


/* 
Selezione subsample: Ragazzi senza cittadinanza italiana
*/

keep if cittad==2

**# Creazione delle variabili e loro suddivisione per macro-tipologie

*** Variabile dipendente ***

*Variabile categoriale sulla nazionalità degli amici frequentati al di fuori dei compagni di classe; la categoria 3 raccoglie i rispondenti che hanno dichiarato di non frequentare alcun amico.

gen nazamici=3
replace nazamici=1 if d2_1==1
replace nazamici=2 if (d2_1==2 | d2_1==3)

label define lab_nazamici 1 "Italiani e stranieri"  2 "Solo stranieri"  3 "Non frequento alcun amico esclusi i compagni di classe"
label values nazamici lab_nazamici

*** Principale esplicativa ***

* Variabile binaria che assume valore 1 se negli ultimi 12 mesi il rispondente ha frequentato un centro sportivo almeno  "Qualche volta a settimana"

gen centrisport=0
replace centrisport=1 if (d7_9>=1 & d7_9<=2)


**# MACRO DEMOGRAFICA

* Variabile binaria (1 = se femmina; 0 = se maschio)
rename a1 genere
gen femmina=0
replace femmina=1 if genere==2

* Variabile binaria (1 = se nato in Italia; 0 = altrimenti)
recode a3 (1=1) (2=0), gen(natoinIT)

/* Variabile sul paese di provenienza (A.4 "In quale Stato estero sei nato?")
Ai fini dello studio considero singolarmente (attraverso delle dummy) solo le prime 6 nazioni per numerosità da cui provengono i ragazzi intervistati, tutte le altre nazioni sono raggruppate nella dummy "altra_naz"
*/
rename a4 naznasc
tab naznasc, sort m
tab naznasc, sort nol m

gen romania=0
replace romania=1 if naznasc==235

gen albania=0
replace albania=1 if naznasc==201

gen marocco=0
replace marocco=1 if naznasc==436

gen moldova=0
replace moldova=1 if naznasc==254

gen ucraina=0
replace ucraina=1 if naznasc==243

gen cina=0
replace cina=1 if naznasc==314

gen altra_naz=0
replace altra_naz=1 if (romania==0 & albania==0 & marocco==0 & moldova==0 & ucraina==0 & cina==0 & naznasc!=.)

gen naznascita=8
replace naznascita=1 if natoinIT==1
replace naznascita=2 if romania==1
replace naznascita=3 if albania==1
replace naznascita=4 if marocco==1
replace naznascita=5 if moldova==1
replace naznascita=6 if ucraina==1
replace naznascita=7 if cina==1


label define lab_naznascita 1 "Italia"  2 "Romania"  3 "Albania" 4 "Marocco"  5 "Moldova"  6 "Ucraina"  7 "Cina"  8 "Altra nazione"
label values naznascita lab_naznascita

* Variabile sull'identità culturale (Domanda A.11 "Ti senti più italiano o straniero?")
rename a11 ident_cult
tab ident_cult, m


**# MACRO LINGUA

* Variabile binaria (1 = se parla bene italiano; 0 = altrimenti) 
rename b1_2 parla_it

gen parlaIT=0
replace parlaIT=1 if parla_it==4 | parla_it==5

* Variabile binaria (1 = se pensa in italiano; 0 = altrimenti) 
recode b3_1b (1=1) (2=0), gen(pensaIT)


* Variabile categoriale che riguarda da quanto tempo si parla italiano in famiglia
rename b4_a daquantoITfam
tab daquantoITfam, m nol

/*
La domanda B.4_a "Sai dirmi da quanto tempo hai iniziato a parlare italiano in famiglia?" è rivolta solo ai ragazzi che hanno risposto "Quasi sempre in italiano" alla domanda riguardante la lingua parlata normalmente in famiglia. 
Dunque posso creare una binaria (1 = se parla quasi sempre in italiano in famiglia; 0 = altrimenti) identificando gli zeri nei missing values della domanda B.4_a 
*/
gen parlaITfam=1
replace parlaITfam=0 if daquantoITfam==.

* Variabile categoriale sulla lingua in cui vengono guardati i programmi televisivi

rename b5 linguatv

gen linguaTV=4
replace linguaTV=1 if linguatv==1
replace linguaTV=2 if linguatv==3
replace linguaTV=3 if linguatv==2

label define lab_linguaTV 1 "Soprattutto in Italiano"  2 "Soprattutto in un'altra lingua"  3 "Un po' in italiano un po' in un'altra lingua"  4 "Non guardo la TV"
label values linguaTV lab_linguaTV


* Variabile categoriale sulla lingua in cui vengono letti fumetti, libri, riviste e giornali.
rename b6 lingualibri

gen linguaLibri=4
replace linguaLibri=1 if lingualibri==1
replace linguaLibri=2 if lingualibri==3
replace linguaLibri=3 if lingualibri==2

label define lab_linguaLibri 1 "Soprattutto in Italiano"  2 "Soprattutto in un'altra lingua"  3 "Un po' in italiano un po' in un'altra lingua"  4 "Non leggo fumetti, libri, giornali, ecc"
label values linguaLibri lab_linguaLibri



**# MACRO SCUOLA E SOCIALITA'

* Variabile binaria (1 = se frequenta le scuole superiori; 0 = se frequenta le scuole medie)

gen superiori=0
replace superiori=1 if tiposcuola==2


/*
Variabile categoriale sulla classe in cui si è iniziato il percorso scolastico in Italia.
La domanda nel questionario di riferimento è la C.6 ("In che classe hai iniziato ad andare a scuola in Italia?") ed è rivolta a tutti coloro che sono nati all'estero. Dunque i missing di tale variabile sono attribuibili ai nati in Italia (il numero dei missing coincide infatti con la numerosità dei nati in Italia) e si presuppone che essi abbiano intrapreso il loro percorso scolastico in Italia sin dalla scuola materna.
*/

rename c6 inizscuola

gen inizioscuola=.
replace inizioscuola=1 if (inizscuola==1 | inizscuola==.)
replace inizioscuola=2 if (inizscuola>=2 & inizscuola<=6)
replace inizioscuola=3 if (inizscuola>=7 & inizscuola<=9)
replace inizioscuola=4 if (inizscuola>=10 & inizscuola<=14)

label define lab_inizioscuola 1 "Materna"  2 "Elementari"  3 "Medie"  4 "Superiori"
label values inizioscuola lab_inizioscuola


* Variabile binaria (1 = se frequenta i compagni di scuola anche al di fuori dell'orario scolastico; 0 = altrimenti)
recode c13 (1=0) (2=1), gen(freqcomp)



* Variabile categoriale sulla nazionalità dei compagni di classe frequentati al di fuori dell'orario scolastico; la categoria 3 raccoglie i rispondenti che hanno dichiarato di non frequentare alcun compagno di classe.

gen nazcompagni=3
replace nazcompagni=1 if c13_a_1==1
replace nazcompagni=2 if (c13_a_1==2 | c13_a_1==3)

label define lab_nazcompagni 1 "Italiani e stranieri"  2 "Solo stranieri"  3 "Non frequento i compagni di classe"
label values nazcompagni lab_nazcompagni


* Variabile binaria (1 = se frequenta amici al di fuori dei compagni di scuola; 0 = altrimenti)
gen freqamici=1
replace freqamici=0 if d1==6


* Variabile binaria (1 = se i genitori influenzano le amicizie "Sì, sempre" e " Sì, qualche volta"; 0 = altrimenti)

gen genitinfluenza=0
replace genitinfluenza=1 if (d4==2 | d4==3)


/*
Creazione di dummy sui luoghi di aggregazione.
Le variabili binarie assumono valore 1 se negli ultimi 12 mesi i luoghi a cui fanno riferimento sono stati frequentati dal rispondente almeno "Qualche volta a settimana"
*/

* Strada, piazza, campi, prati, giardini, spazi pubblici
gen spazipubbl=0
replace spazipubbl=1 if (d7_3>=1 & d7_3<=2) | (d7_4>=1 & d7_4<=2)

* Oratorio, parrocchia, moschea, altro centro religioso
gen centrirel=0
replace centrirel=1 if (d7_5>=1 & d7_5<=2)

* La scuola per attività sportive, teatrali, musicali
gen scuola=0
replace scuola=1 if (d7_8>=1 & d7_8<=2)


* Utilizzo assiduo ("Tutti i giorni") di Internet per navigare sui social network

gen social=0
replace social=1 if d8_3==1

* Bullismo: creo una variabile binaria (1 = se ha subito almeno una delle forme di bullismo elencate nelle categorie della domanda D.9 da "Qualche volta al mese" a "Tutti i giorni"; 0 = altrimenti)

gen bullismo=0
replace bullismo=1 if ((d9_1>=1 & d9_1<=3) | (d9_2>=1 & d9_2<=3) | (d9_3>=1 & d9_3<=3) | (d9_4>=1 & d9_4<=3) | (d9_5>=1 & d9_5<=3) | (d9_6>=1 & d9_6<=3) | (d9_7>=1 & d9_7<=3) | (d9_8>=1 & d9_8<=3) | (d9_9>=1 & d9_9<=3) | (d9_10>=1 & d9_10<=3) | (d9_11>=1 & d9_11<=3) | (d9_12>=1 & d9_12<=3) | (d9_13>=1 & d9_13<=3) | (d9_14>=1 & d9_14<=3)) 



**# MACRO ECONOMICA

* Reddito
rename f5 redd
gen reddito=.
replace reddito=1 if (redd==4 | redd==5)
replace reddito=2 if redd==3
replace reddito=3 if (redd==1 | redd==2)

label define lab_reddito 1 "Reddito basso"  2 "Reddito medio"  3 "Reddito alto"
label values reddito lab_reddito

recode redd (1=5) (2=4) (3=3) (4=2) (5=1), gen(redd_rec)

label define lab_redd_rec 1 "Molto povera"  2 "Abbastanza povera"  3 "Nè ricca nè povera"  4 "Abbastanza ricca"  5 "Molto ricca"
label values redd_rec lab_redd_rec


* I genitori vivono con il ragazzo? Creazione di due variabili binarie (1 = se vive con papà/mamma; 0 = altrimenti)

recode e1_a (1=0) (2=1), gen(viveconpapa)

recode e1_b (1=0) (2=1), gen(viveconmamma)

* Livello scolastico dei genitori
gen istrmamma2=4
replace istrmamma2=1 if (e2_i>=1 & e2_i<=3)
replace istrmamma2=2 if e2_i==4
replace istrmamma2=3 if e2_i==5

label define lab_istrmamma2 1 "Istruzione bassa" 2 "Istruzione media" 3 "Istruzione alta" 4 "Non sa/Non vive con la madre"
label values istrmamma2 lab_istrmamma2

* Inizialmente ho raggruppato in tre categorie --> differenza non significativa --> binaria
gen istrmammaalta=0
replace istrmammaalta=1 if istrmamma2==2 | istrmamma2==3


gen istrpapa2=4
replace istrpapa2=1 if (e3_i>=1 & e3_i<=3)
replace istrpapa2=2 if e3_i==4
replace istrpapa2=3 if e3_i==5

label define lab_istrpapa2 1 "Istruzione bassa" 2 "Istruzione media" 3 "Istruzione alta" 4 "Non sa/Non vive con il padre"
label values istrpapa2 lab_istrpapa2

gen istrpapaalta=0
replace istrpapaalta=1 if istrpapa2==2 | istrpapa2==3


/*
                   *****TABULAZIONI*****
	  
Dalle tabulazioni riportate di seguito sono stati tratti i dati in termini percentuali riportati nella relazione finale

*/

*1 Tabulazione per genere
tab femmina

*2 Tabulazione per nati in Italia o all'estero
tab natoinIT

*3 Tabulazione per Paese di nascita [Tabella 1] e grafico a torta [Figura 1]
tab naznascita if naznascita!=1
graph pie if naznascita!=1, over(naznascita)

*4 Tabulazione per studenti delle scuole medie e delle scuole superiori
tab superiori

*5 Tabulazione e grafico a barre percentuali sulla composizione delle reti sociali per paese di provenienza [Figura 2]
tab naznascita nazamici, r

graph bar, over(nazamici, gap(#)) over(naznascita, label(angle(45)) gap(#)) ytitle("Percentuale [%]")   title("Composizione delle reti sociali per nazione di nascita") percentages stack asyvars 

*6 Tabulazione a doppia entrata con marginali di riga per visualizzare il legame tra il parlare bene l'italiano e parlare italiano in famiglia [Tabella 2]
tab parlaIT parlaITfam, r

*7 Tabulazione della varibile linguaTV
tab linguaTV

*8 Tabulazione della varibile linguaLibri
tab linguaLibri

*9 Studio della variabile relativa all'appartenenza culturale, anche in relazione al paese di provenienza
tab ident_cult

tab naznascita ident_cult, r

*10 Studio del legame tra il grado con cui si è iniziato il percorso scolastico in Italia e l'appartenenza culturale [Tabella 3]
tab inizioscuola ident_cult, r

*11 Tabulazione della variabile nazcompagni
tab nazcompagni

*12 Legame tra bullismo e il frequentare o meno i propri compagni di classe
sort bullismo
by bullismo: tab nazcompagni

*13 Tabulazione variabile bullismo, confrontando poi la differenza per genere e per grado scolastico
tab bullismo

sort femmina
by femmina: tab bullismo

sort superiori
by superiori: tab bullismo

*14 Tabulazione variabile social
tab social

*15 Istogramma sulle frequenze percentuali di risposta alla domanda sulla percezione della ricchezza della propria famiglia 
histogram redd_rec, discrete percent addlabel ytitle("[%]") xtitle("La tua famiglia oggi economicamente è: ") xlabel(, labsize(small) valuelabel) title("Percentuali sui livelli di ricchezza familiare percepiti")

*16 Tabulazione a doppia entrata delle variabili reddito e centrisport con marginali di riga e test di indipendenza [Tabella 4]
tab reddito centrisport, r chi2



*** COSTRUZIONE DEL MODELLO ***

* Test sull'indipendenza tra le variabili nazamici e centrisport [Tabella 5]
tab nazamici centrisport, chi2


*** Approccio Stepwise e creazione delle variabili Global

global demo "femmina natoinIT romania albania marocco moldova ucraina cina i.ident_cult"
global lingua "parlaIT pensaIT parlaITfam i.linguaTV i.linguaLibri"
global scuola "superiori i.inizioscuola i.nazcompagni"
global luoghi "scuola spazipubbl centrirel"
global famiglia "i.reddito viveconmamma viveconpapa istrmammaalta istrpapaalta genitinfluenza"
global altro "bullismo social"



mlogit nazamici centrisport $demo
estimate store tot1

mlogit nazamici centrisport $demo $lingua
estimate store tot2

mlogit nazamici centrisport $demo $lingua $scuola
estimate store tot3

mlogit nazamici centrisport $demo $lingua $scuola $luoghi
estimate store tot4

mlogit nazamici centrisport $demo $lingua $scuola $luoghi $famiglia
estimate store tot5

mlogit nazamici centrisport $demo $lingua $scuola $luoghi $famiglia $altro
estimate store tot6

esttab tot1 tot2 tot3 tot4 tot5 tot6, eform

esttab tot1 tot2 tot3 tot4 tot5 tot6, eform b(%9.3f) se(%9.3f) r2 label nogaps star(+ 0.10 * 0.05 ** 0.01 *** 0.001) title("Costruzione del modello mediante approccio stepwise (No pesi e No robustezza)")


*** Test di multicollinearità ***
correlate femmina natoinIT romania albania marocco moldova ucraina cina ident_cult parlaIT pensaIT parlaITfam linguaTV linguaLibri superiori inizioscuola nazcompagni scuola spazipubbl centrirel reddito viveconmamma viveconpapa istrmammaalta istrpapaalta genitinfluenza bullismo social


*** Eliminazione della variabile social ***

mlogit nazamici centrisport $demo $lingua $scuola $luoghi $famiglia bullismo
estimate store nosocial


*** Test di adattamento complessivo per la variabile inizioscuola ***

mlogit nazamici centrisport $demo $lingua superiori i.nazcompagni $luoghi $famiglia bullismo
estimate store test1

lrtest test1 nosocial

*** Test di adattamento complessivo per la variabile reddito ***
 
mlogit nazamici centrisport $demo $lingua $scuola $luoghi viveconmamma viveconpapa istrmammaalta istrpapaalta genitinfluenza bullismo
estimate store test2

lrtest test2 nosocial



*** Aggiunta dei pesi campionari ***

mlogit nazamici centrisport $demo $lingua $scuola $luoghi $famiglia bullismo [iweight=coeffin]
estimate store mod_pesi

esttab nosocial mod_pesi, b(%9.3f) se(%9.3f) r2 label nogaps star(+ 0.10 * 0.05 ** 0.01 *** 0.001) title("Confronto tra i modelli con e senza pesi.  1 = modello senza pesi; 2 = modello con pesi")



*** Correzione di problemi di eteroschedasticità ***
sort naznasc 
by naznasc: egen naznasc_count = count(naznasc)

gen naznasc_clust = .

* Se nato in Italia (missing della variabile naznasc), assume valore 1
replace naznasc_clust=1 if natoinIT==1
* Se nato in un paese la cui numerosità nella variabile naznasc è inferiore a 50, viene inserito nella categoria "Altra" codificata come 2
replace naznasc_clust=2 if (naznasc_count <= 50 & natoinIT==0)

* Tutte le altre nazioni vengono codificate senza essere raggruppate
replace naznasc_clust=naznasc if naznasc_count > 50


*** Modello robusto ***
mlogit nazamici centrisport $demo $lingua $scuola $luoghi $famiglia bullismo [iweight=coeffin], r cl(naznasc_clust)
estimate store mod_rob

esttab mod_rob, eform




*** MODELLI SU SUBSAMPLE ***

*** Distinzione per genere

* Maschi
mlogit nazamici centrisport $demo $lingua $scuola $luoghi $famiglia bullismo [iweight=coeffin] if femmina==0, r cl(naznasc_clust)
estimate store maschi

* Femmine
mlogit nazamici centrisport $demo $lingua $scuola $luoghi $famiglia bullismo [iweight=coeffin] if femmina==1, r cl(naznasc_clust)
estimate store femmine

esttab maschi femmine, eform

esttab maschi femmine, eform b(%9.3f) se(%9.3f) r2 label nogaps star(+ 0.10 * 0.05 ** 0.01 *** 0.001) title("Confronto tra i modelli distinti per genere.  1 = subsample uomini; 2 = subsample femmine")

* Per eseguire i test tra subsamples devo costruire i rispettivi modelli senza correzioni per eteroschedasticità

* Maschi - no robustezza
mlogit nazamici centrisport $demo $lingua $scuola $luoghi $famiglia bullismo [iweight=coeffin] if femmina==0
estimate store maschi1

* Femmine - no robustezza
mlogit nazamici centrisport $demo $lingua $scuola $luoghi $famiglia bullismo [iweight=coeffin] if femmina==1
estimate store femmine1

esttab maschi1 femmine1, eform

* Test su subsamples per genere, variabile centrisport

suest maschi1 femmine1, r cl(naznasc_clust)
test [maschi1_Solo_stranieri]centrisport = [femmine1_Solo_stranieri]centrisport

* No differenza

suest maschi1 femmine1, r cl(naznasc_clust)
test [maschi1_Solo_stranieri]bullismo = [femmine1_Solo_stranieri]bullismo

*  No differenza

suest maschi1 femmine1, r cl(naznasc_clust)
test [maschi1_Solo_stranieri]2.reddito = [femmine1_Solo_stranieri]2.reddito

* No differenza

suest maschi1 femmine1, r cl(naznasc_clust)
test [maschi1_Solo_stranieri]3.reddito = [femmine1_Solo_stranieri]3.reddito

* No differenza

suest maschi1 femmine1, r cl(naznasc_clust)
test [maschi1_Solo_stranieri]2.inizioscuola = [femmine1_Solo_stranieri]2.inizioscuola

* No differenza

suest maschi1 femmine1, r cl(naznasc_clust)
test [maschi1_Solo_stranieri]3.inizioscuola = [femmine1_Solo_stranieri]3.inizioscuola

* No differenza

suest maschi1 femmine1, r cl(naznasc_clust)
test [maschi1_Solo_stranieri]4.inizioscuola = [femmine1_Solo_stranieri]4.inizioscuola

* No differenza

suest maschi1 femmine1, r cl(naznasc_clust)
test [maschi1_Solo_stranieri]2.ident_cult = [femmine1_Solo_stranieri]2.ident_cult

* No differenza

suest maschi1 femmine1, r cl(naznasc_clust)
test [maschi1_Solo_stranieri]2.linguaLibri = [femmine1_Solo_stranieri]2.linguaLibri

* No differenza

suest maschi1 femmine1, r cl(naznasc_clust)
test [maschi1_Solo_stranieri]4.linguaLibri = [femmine1_Solo_stranieri]4.linguaLibri

* No differenza

suest maschi1 femmine1, r cl(naznasc_clust)
test [maschi1_Solo_stranieri]superiori = [femmine1_Solo_stranieri]superiori

* Si


* Test sulle diverse nazionalità
suest maschi1 femmine1, r cl(naznasc_clust)
test [maschi1_Solo_stranieri]natoinIT = [femmine1_Solo_stranieri]natoinIT

* No

suest maschi1 femmine1, r cl(naznasc_clust)
test [maschi1_Solo_stranieri]romania = [femmine1_Solo_stranieri]romania

* No

suest maschi1 femmine1, r cl(naznasc_clust)
test [maschi1_Solo_stranieri]albania = [femmine1_Solo_stranieri]albania

* Si

suest maschi1 femmine1, r cl(naznasc_clust)
test [maschi1_Solo_stranieri]marocco = [femmine1_Solo_stranieri]marocco

* No

suest maschi1 femmine1, r cl(naznasc_clust)
test [maschi1_Solo_stranieri]moldova = [femmine1_Solo_stranieri]moldova

* No

suest maschi1 femmine1, r cl(naznasc_clust)
test [maschi1_Solo_stranieri]cina = [femmine1_Solo_stranieri]cina

* No


*** Distinzione per studenti delle scuole medie e delle scuole superiori

* Medie
mlogit nazamici centrisport $demo $lingua $scuola $luoghi $famiglia bullismo [iweight=coeffin] if superiori==0, r cl(naznasc_clust)
estimate store medie

* Superiori
mlogit nazamici centrisport $demo $lingua $scuola $luoghi $famiglia bullismo [iweight=coeffin] if superiori==1, r cl(naznasc_clust)
estimate store superiori

esttab medie superiori, eform

esttab medie superiori, eform b(%9.3f) se(%9.3f) r2 label nogaps star(+ 0.10 * 0.05 ** 0.01 *** 0.001) title("Confronto tra i modelli distinti per studenti delle scuole medie e delle scuole superiori.  1 = subsample studenti scuole medie; 2 = subsample studenti scuole superiori")

* Per eseguire i test tra subsamples devo costruire i rispettivi modelli senza correzioni per eteroschedasticità

* Medie - no robustezza
mlogit nazamici centrisport $demo $lingua $scuola $luoghi $famiglia bullismo [iweight=coeffin] if superiori==0
estimate store medie1

* Superiori - no robustezza
mlogit nazamici centrisport $demo $lingua $scuola $luoghi $famiglia bullismo [iweight=coeffin] if superiori==1
estimate store superiori1

esttab medie1 superiori1, eform

* Test su subsamples per studenti medie/superiori

suest medie1 superiori1, r cl(naznasc_clust)
test [medie1_Solo_stranieri]parlaIT = [superiori1_Solo_stranieri]parlaIT

* SI

suest medie1 superiori1, r cl(naznasc_clust)
test [medie1_Solo_stranieri]centrirel = [superiori1_Solo_stranieri]centrirel

* SI

suest medie1 superiori1, r cl(naznasc_clust)
test [medie1_Solo_stranieri]femmina = [superiori1_Solo_stranieri]femmina

* SI

suest medie1 superiori1, r cl(naznasc_clust)
test [medie1_Solo_stranieri]centrisport = [superiori1_Solo_stranieri]centrisport

* No

suest medie1 superiori1, r cl(naznasc_clust)
test [medie1_Solo_stranieri]bullismo = [superiori1_Solo_stranieri]bullismo

* NO

suest medie1 superiori1, r cl(naznasc_clust)
test [medie1_Solo_stranieri]genitinfluenza = [superiori1_Solo_stranieri]genitinfluenza

* NO



*** Distinzione tra i nati in Italia e all'estero 

* Nati in Italia 

mlogit nazamici centrisport femmina i.ident_cult $lingua superiori i.nazcompagni $luoghi $famiglia bullismo [iweight=coeffin] if natoinIT==1
estimate store natoitalia

* Nati all'estero
mlogit nazamici centrisport femmina romania albania marocco moldova ucraina cina i.ident_cult $lingua superiori i.nazcompagni $luoghi $famiglia bullismo [iweight=coeffin] if natoinIT==0, r cl(naznasc_clust)
estimate store natoestero

esttab natoitalia natoestero, eform

esttab natoitalia natoestero, eform b(%9.3f) se(%9.3f) r2 label nogaps star(+ 0.10 * 0.05 ** 0.01 *** 0.001) title("Confronto tra i modelli distinti tra i nati in Italia e all'estero.  1 = subsample nati in Italia; 2 = subsample nati all'estero")

* Modelli senza correzioni per eteroschedasticità

* Nati in Italia - no robustezza: già creato con natoitalia

* Nati all'estero - no robustezza
mlogit nazamici centrisport femmina romania albania marocco moldova ucraina cina i.ident_cult $lingua superiori i.nazcompagni $luoghi $famiglia bullismo [iweight=coeffin] if natoinIT==0
estimate store natoestero1

esttab natoitalia natoestero1, eform

* Test su subsamples tra nati in Italia/estero

suest natoitalia natoestero1
test [natoitalia_Solo_stranieri]centrisport = [natoestero1_Solo_stranieri]centrisport

* no

suest natoitalia natoestero1
test [natoitalia_Solo_stranieri]femmina = [natoestero1_Solo_stranieri]femmina

* no

suest natoitalia natoestero1
test [natoitalia_Solo_stranieri]2.ident_cult = [natoestero1_Solo_stranieri]2.ident_cult

* no

suest natoitalia natoestero1
test [natoitalia_Solo_stranieri]superiori = [natoestero1_Solo_stranieri]superiori

* no

suest natoitalia natoestero1
test [natoitalia_Solo_stranieri]bullismo = [natoestero1_Solo_stranieri]bullismo

* no






















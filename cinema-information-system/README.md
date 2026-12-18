# Sistema informativo per la gestione delle vendite di un cinema

Analisi dei requisiti, progettazione e implementazione della base di dati di un
sistema informativo per un cinema multisala (caso di studio "Cinema Pantheon"):
vendita di biglietti, abbonamenti e merchandising, gestione dei clienti registrati
e archivio storico delle vendite.
*Progetto di gruppo del corso di Sistemi Informativi, Modulo B: Sistemi Informativi
Aziendali – Laurea Magistrale in Data Science per le Strategie Aziendali,
Università della Calabria (a.a. 2024/25).*

## Autori
Arianna Cuccia, Maria Rosaria Lirangi, Carlo Pio Maradei

## Obiettivo
Progettare un unico sistema per gestire il processo di vendita, dalla ricerca o
registrazione del cliente fino al pagamento e alla consegna del merchandising,
e per raccogliere dati utili a promozioni mirate e al monitoraggio delle vendite.

## Fasi del progetto
**Analisi dei requisiti**
- Analisi dello scenario e modellazione del processo con diagramma delle attività UML
- Diagramma UML dei casi d'uso e specifica di 5 casi d'uso (ricerca cliente,
  registrazione cliente, verifica disponibilità biglietto, vendita biglietto,
  consegna merchandising) con scenari principali, alternativi, pre e post-condizioni

**Progettazione**
- Modello concettuale con diagramma delle classi UML
- Modello relazionale di 13 tabelle con vincoli di integrità referenziale (chiavi esterne)
  e risoluzione delle associazioni molti-a-molti

**Implementazione**
- Database relazionale su MySQL Workbench, con dati di esempio e query SQL
- Versione document-oriented su MongoDB, organizzata in due collezioni
  (Clienti e Proiezioni) con documenti annidati

## Strumenti
UML, MySQL (MySQL Workbench), MongoDB

## Struttura della cartella
- `report/relazione.pdf` – relazione completa
- `casi-uso/` – diagrammi dei casi d'uso
- `diagrammi-attivita/` – diagrammi delle attività
- `progettazione-database/` – diagramma delle classi e schema relazionale
- `mongodb/` – collezioni del database documentale
-- MySQL dump 10.13  Distrib 8.0.42, for Win64 (x86_64)
--
-- Host: localhost    Database: cinema
-- ------------------------------------------------------
-- Server version	8.0.42

/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!50503 SET NAMES utf8 */;
/*!40103 SET @OLD_TIME_ZONE=@@TIME_ZONE */;
/*!40103 SET TIME_ZONE='+00:00' */;
/*!40014 SET @OLD_UNIQUE_CHECKS=@@UNIQUE_CHECKS, UNIQUE_CHECKS=0 */;
/*!40014 SET @OLD_FOREIGN_KEY_CHECKS=@@FOREIGN_KEY_CHECKS, FOREIGN_KEY_CHECKS=0 */;
/*!40101 SET @OLD_SQL_MODE=@@SQL_MODE, SQL_MODE='NO_AUTO_VALUE_ON_ZERO' */;
/*!40111 SET @OLD_SQL_NOTES=@@SQL_NOTES, SQL_NOTES=0 */;

--
-- Table structure for table `abbonamento`
--

DROP TABLE IF EXISTS `abbonamento`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `abbonamento` (
  `codice` int NOT NULL,
  `durata` enum('Mensile','Semestrale','Annuale') NOT NULL,
  `prezzo` int NOT NULL,
  PRIMARY KEY (`codice`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `abbonamento`
--

LOCK TABLES `abbonamento` WRITE;
/*!40000 ALTER TABLE `abbonamento` DISABLE KEYS */;
INSERT INTO `abbonamento` VALUES (1,'Mensile',30),(2,'Semestrale',120),(3,'Annuale',200);
/*!40000 ALTER TABLE `abbonamento` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `acquisto`
--

DROP TABLE IF EXISTS `acquisto`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `acquisto` (
  `biglietto` int NOT NULL,
  `merchandising` int NOT NULL,
  `nome` varchar(45) NOT NULL,
  `cognome` varchar(45) NOT NULL,
  `indirizzo` varchar(100) NOT NULL,
  PRIMARY KEY (`biglietto`,`merchandising`),
  KEY `fk_Acquisto_Biglietto1_idx` (`biglietto`),
  KEY `fk_Acquisto_Merchandising1_idx` (`merchandising`),
  CONSTRAINT `fk_Acquisto_Biglietto1` FOREIGN KEY (`biglietto`) REFERENCES `biglietto` (`codice`),
  CONSTRAINT `fk_Acquisto_Merchandising1` FOREIGN KEY (`merchandising`) REFERENCES `merchandising` (`codice`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `acquisto`
--

LOCK TABLES `acquisto` WRITE;
/*!40000 ALTER TABLE `acquisto` DISABLE KEYS */;
INSERT INTO `acquisto` VALUES (1,1,'Armando','Pera','Via Marconi 33');
/*!40000 ALTER TABLE `acquisto` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `biglietto`
--

DROP TABLE IF EXISTS `biglietto`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `biglietto` (
  `codice` int NOT NULL,
  `dataOra` datetime NOT NULL,
  `proiezione` int NOT NULL,
  `posto` int NOT NULL,
  `listinoBiglietti` int NOT NULL,
  `cliente` varchar(100) DEFAULT NULL,
  PRIMARY KEY (`codice`),
  KEY `fk_Biglietto_Proiezione1_idx` (`proiezione`),
  KEY `fk_Biglietto_Posto1_idx` (`posto`),
  KEY `fk_Biglietto_ListinoBiglietti1_idx` (`listinoBiglietti`),
  KEY `fk_Biglietto_Cliente1_idx` (`cliente`),
  CONSTRAINT `fk_Biglietto_Cliente1` FOREIGN KEY (`cliente`) REFERENCES `cliente` (`e-mail`),
  CONSTRAINT `fk_Biglietto_ListinoBiglietti1` FOREIGN KEY (`listinoBiglietti`) REFERENCES `listinobiglietti` (`codice`),
  CONSTRAINT `fk_Biglietto_Posto1` FOREIGN KEY (`posto`) REFERENCES `posto` (`codice`),
  CONSTRAINT `fk_Biglietto_Proiezione1` FOREIGN KEY (`proiezione`) REFERENCES `proiezione` (`codice`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `biglietto`
--

LOCK TABLES `biglietto` WRITE;
/*!40000 ALTER TABLE `biglietto` DISABLE KEYS */;
INSERT INTO `biglietto` VALUES (1,'2025-05-20 21:00:00',1,1,13,'armando.pera@gmail.com'),(2,'2025-05-20 19:00:00',2,2,2,'marco.zucca@gmail.com');
/*!40000 ALTER TABLE `biglietto` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `cliente`
--

DROP TABLE IF EXISTS `cliente`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `cliente` (
  `e-mail` varchar(100) NOT NULL,
  `nome` varchar(45) NOT NULL,
  `cognome` varchar(45) NOT NULL,
  `genere` enum('M','F','Other') NOT NULL,
  `età` int NOT NULL,
  `indirizzo` varchar(100) NOT NULL,
  `studente` tinyint(1) NOT NULL,
  PRIMARY KEY (`e-mail`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `cliente`
--

LOCK TABLES `cliente` WRITE;
/*!40000 ALTER TABLE `cliente` DISABLE KEYS */;
INSERT INTO `cliente` VALUES ('armando.pera@gmail.com','Armando','Pera','Other',35,'Via Marconi 33',0),('marco.zucca@gmail.com','Marco','Zucca','M',22,'Via Valleverde 14',1);
/*!40000 ALTER TABLE `cliente` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `film`
--

DROP TABLE IF EXISTS `film`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `film` (
  `codice` int NOT NULL,
  `titolo` varchar(100) NOT NULL,
  `regista` varchar(45) NOT NULL,
  `durata` int NOT NULL,
  PRIMARY KEY (`codice`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `film`
--

LOCK TABLES `film` WRITE;
/*!40000 ALTER TABLE `film` DISABLE KEYS */;
INSERT INTO `film` VALUES (1,'Il diavolo veste Prada','David Frankel',109),(2,'Past Lives','Celine Song',106),(3,'Shrek I','Andrew Jenson',89);
/*!40000 ALTER TABLE `film` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `filmgenere`
--

DROP TABLE IF EXISTS `filmgenere`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `filmgenere` (
  `genere` int NOT NULL,
  `film` int NOT NULL,
  PRIMARY KEY (`genere`,`film`),
  KEY `fk_FilmGenere_Film1_idx` (`film`),
  CONSTRAINT `fk_FilmGenere_Film1` FOREIGN KEY (`film`) REFERENCES `film` (`codice`),
  CONSTRAINT `fk_FilmGenere_Genere1` FOREIGN KEY (`genere`) REFERENCES `genere` (`codice`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `filmgenere`
--

LOCK TABLES `filmgenere` WRITE;
/*!40000 ALTER TABLE `filmgenere` DISABLE KEYS */;
INSERT INTO `filmgenere` VALUES (2,1),(3,2),(4,2),(1,3);
/*!40000 ALTER TABLE `filmgenere` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `genere`
--

DROP TABLE IF EXISTS `genere`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `genere` (
  `codice` int NOT NULL,
  `denominazione` varchar(45) NOT NULL,
  PRIMARY KEY (`codice`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `genere`
--

LOCK TABLES `genere` WRITE;
/*!40000 ALTER TABLE `genere` DISABLE KEYS */;
INSERT INTO `genere` VALUES (1,'Animazione'),(2,'Commedia'),(3,'Romantico'),(4,'Drammatico');
/*!40000 ALTER TABLE `genere` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `listinobiglietti`
--

DROP TABLE IF EXISTS `listinobiglietti`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `listinobiglietti` (
  `codice` int NOT NULL,
  `studente` tinyint NOT NULL,
  `postoVIP` tinyint NOT NULL,
  `tecnologia` enum('STANDARD','3D/IMAX') NOT NULL,
  `merchandising` tinyint NOT NULL,
  `importo` int NOT NULL,
  PRIMARY KEY (`codice`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `listinobiglietti`
--

LOCK TABLES `listinobiglietti` WRITE;
/*!40000 ALTER TABLE `listinobiglietti` DISABLE KEYS */;
INSERT INTO `listinobiglietti` VALUES (1,0,0,'STANDARD',0,7),(2,1,0,'STANDARD',0,5),(3,0,1,'STANDARD',0,9),(4,1,1,'STANDARD',0,7),(5,0,0,'3D/IMAX',0,10),(6,1,0,'3D/IMAX',0,8),(7,0,1,'3D/IMAX',0,12),(8,1,1,'3D/IMAX',0,10),(9,0,0,'STANDARD',1,27),(10,1,0,'STANDARD',1,25),(11,0,1,'STANDARD',1,29),(12,1,1,'STANDARD',1,27),(13,0,0,'3D/IMAX',1,30),(14,1,0,'3D/IMAX',1,28),(15,0,1,'3D/IMAX',1,32),(16,1,1,'3D/IMAX',1,30);
/*!40000 ALTER TABLE `listinobiglietti` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `merchandising`
--

DROP TABLE IF EXISTS `merchandising`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `merchandising` (
  `codice` int NOT NULL,
  `descrizione` varchar(300) NOT NULL,
  `taglia` enum('S','M','L','XL') NOT NULL,
  `quantità` int NOT NULL,
  `film` int NOT NULL,
  PRIMARY KEY (`codice`),
  KEY `fk_Merchandising_Film1_idx` (`film`),
  CONSTRAINT `fk_Merchandising_Film1` FOREIGN KEY (`film`) REFERENCES `film` (`codice`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `merchandising`
--

LOCK TABLES `merchandising` WRITE;
/*!40000 ALTER TABLE `merchandising` DISABLE KEYS */;
INSERT INTO `merchandising` VALUES (1,'t-shirt shrek e ciuchino amici al mare','S',20,3),(2,'t-shirt color ceruleo con scritta \"Il Diavolo Veste Prada\"','M',39,1),(3,'longsleeve simbolo in-yeon past lives','S',15,2),(4,'t-shirt shrek e cuchino amici al mare','L',8,3),(5,'t-shirt color ceruleo con scritta \"Il Diavolo Veste Prada\"','M',25,1),(6,'longsleeve simbolo in-yeon past lives','S',7,2);
/*!40000 ALTER TABLE `merchandising` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `posto`
--

DROP TABLE IF EXISTS `posto`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `posto` (
  `codice` int NOT NULL,
  `numero` int NOT NULL,
  `sala` enum('A','B') NOT NULL,
  `tipologia` enum('VIP','PLATEA','GALLERIA') NOT NULL,
  PRIMARY KEY (`codice`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `posto`
--

LOCK TABLES `posto` WRITE;
/*!40000 ALTER TABLE `posto` DISABLE KEYS */;
INSERT INTO `posto` VALUES (1,1,'A','PLATEA'),(2,30,'B','VIP');
/*!40000 ALTER TABLE `posto` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `preferenze`
--

DROP TABLE IF EXISTS `preferenze`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `preferenze` (
  `cliente` varchar(100) NOT NULL,
  `genere` int NOT NULL,
  PRIMARY KEY (`cliente`,`genere`),
  KEY `fk_Preferenze_Genere1_idx` (`genere`),
  CONSTRAINT `fk_Preferenze_Cliente1` FOREIGN KEY (`cliente`) REFERENCES `cliente` (`e-mail`),
  CONSTRAINT `fk_Preferenze_Genere1` FOREIGN KEY (`genere`) REFERENCES `genere` (`codice`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `preferenze`
--

LOCK TABLES `preferenze` WRITE;
/*!40000 ALTER TABLE `preferenze` DISABLE KEYS */;
INSERT INTO `preferenze` VALUES ('armando.pera@gmail.com',1),('marco.zucca@gmail.com',2),('marco.zucca@gmail.com',4);
/*!40000 ALTER TABLE `preferenze` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `proiezione`
--

DROP TABLE IF EXISTS `proiezione`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `proiezione` (
  `codice` int NOT NULL,
  `dataOra` datetime NOT NULL,
  `tecnologia` enum('STANDARD','3D','IMAX') NOT NULL,
  `sala` enum('A','B') NOT NULL,
  `film` int NOT NULL,
  PRIMARY KEY (`codice`),
  KEY `fk_Proiezione_Film1_idx` (`film`),
  CONSTRAINT `fk_Proiezione_Film1` FOREIGN KEY (`film`) REFERENCES `film` (`codice`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `proiezione`
--

LOCK TABLES `proiezione` WRITE;
/*!40000 ALTER TABLE `proiezione` DISABLE KEYS */;
INSERT INTO `proiezione` VALUES (1,'2025-05-20 21:00:00','3D','A',3),(2,'2025-05-20 19:00:00','STANDARD','B',2);
/*!40000 ALTER TABLE `proiezione` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `sottoscrizione`
--

DROP TABLE IF EXISTS `sottoscrizione`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `sottoscrizione` (
  `cliente` varchar(100) NOT NULL,
  `abbonamento` int NOT NULL,
  `data inizio` date NOT NULL,
  `data fine` date DEFAULT NULL,
  PRIMARY KEY (`cliente`,`abbonamento`,`data inizio`),
  KEY `fk_Sottoscrizione_Cliente_idx` (`cliente`),
  KEY `fk_Sottoscrizione_Abbonamento1_idx` (`abbonamento`),
  CONSTRAINT `fk_Sottoscrizione_Abbonamento1` FOREIGN KEY (`abbonamento`) REFERENCES `abbonamento` (`codice`),
  CONSTRAINT `fk_Sottoscrizione_Cliente` FOREIGN KEY (`cliente`) REFERENCES `cliente` (`e-mail`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `sottoscrizione`
--

LOCK TABLES `sottoscrizione` WRITE;
/*!40000 ALTER TABLE `sottoscrizione` DISABLE KEYS */;
INSERT INTO `sottoscrizione` VALUES ('armando.pera@gmail.com',1,'2025-05-15','2025-06-15');
/*!40000 ALTER TABLE `sottoscrizione` ENABLE KEYS */;
UNLOCK TABLES;
/*!40103 SET TIME_ZONE=@OLD_TIME_ZONE */;

/*!40101 SET SQL_MODE=@OLD_SQL_MODE */;
/*!40014 SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS */;
/*!40014 SET UNIQUE_CHECKS=@OLD_UNIQUE_CHECKS */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
/*!40111 SET SQL_NOTES=@OLD_SQL_NOTES */;

-- Dump completed on 2025-06-17 17:40:24

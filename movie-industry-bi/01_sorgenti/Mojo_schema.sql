-- MySQL dump 10.13  Distrib 8.0.27, for Win64 (x86_64)
--
-- Host: localhost    Database: mojo
-- ------------------------------------------------------
-- Server version	8.0.27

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
-- Table structure for table `actor`
--

DROP TABLE IF EXISTS `actor`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `actor` (
  `id` int NOT NULL AUTO_INCREMENT,
  `name` varchar(255) DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `name` (`name`)
) ENGINE=InnoDB AUTO_INCREMENT=4769 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `distributor_pre`
--

DROP TABLE IF EXISTS `distributor_pre`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `distributor_pre` (
  `id` int NOT NULL AUTO_INCREMENT,
  `name` varchar(200) DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=188 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `genre`
--

DROP TABLE IF EXISTS `genre`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `genre` (
  `id` int NOT NULL AUTO_INCREMENT,
  `name` varchar(255) DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `name` (`name`)
) ENGINE=InnoDB AUTO_INCREMENT=23 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `mojo_orig`
--

DROP TABLE IF EXISTS `mojo_orig`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `mojo_orig` (
  `movie_id` text,
  `title` text,
  `year` int DEFAULT NULL,
  `trivia` text,
  `mpaa` text,
  `release_date` text,
  `run_time` text,
  `distributor` text,
  `director` text,
  `main_actor_1` text,
  `main_actor_2` text,
  `main_actor_3` text,
  `main_actor_4` text,
  `budget` int DEFAULT NULL,
  `domestic` int DEFAULT NULL,
  `international` text,
  `worldwide` int DEFAULT NULL,
  `roi` text,
  `genre_1` text,
  `genre_2` text,
  `genre_3` text,
  `genre_4` text
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `movie`
--

DROP TABLE IF EXISTS `movie`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `movie` (
  `imdb_id` varchar(50) NOT NULL,
  `title` varchar(255) DEFAULT NULL,
  `year` int DEFAULT NULL,
  `month_day` varchar(50) DEFAULT NULL,
  `trivia` varchar(2000) DEFAULT NULL,
  `mpaa` varchar(50) DEFAULT NULL,
  `run_time` varchar(50) DEFAULT NULL,
  `distributor` varchar(50) DEFAULT NULL,
  `director` varchar(50) DEFAULT NULL,
  `budget` decimal(15,2) DEFAULT NULL,
  `domestic` decimal(15,2) DEFAULT NULL,
  `international` decimal(15,2) DEFAULT NULL,
  `worldwide` decimal(15,2) DEFAULT NULL,
  `roi` decimal(15,2) DEFAULT NULL,
  PRIMARY KEY (`imdb_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `movie_actor`
--

DROP TABLE IF EXISTS `movie_actor`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `movie_actor` (
  `imdb_id` varchar(50) NOT NULL,
  `id_actor` int NOT NULL,
  PRIMARY KEY (`imdb_id`,`id_actor`),
  KEY `id_actor` (`id_actor`),
  CONSTRAINT `movie_actor_ibfk_1` FOREIGN KEY (`imdb_id`) REFERENCES `movie` (`imdb_id`),
  CONSTRAINT `movie_actor_ibfk_2` FOREIGN KEY (`id_actor`) REFERENCES `actor` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `movie_genre`
--

DROP TABLE IF EXISTS `movie_genre`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `movie_genre` (
  `imdb_id` varchar(50) NOT NULL,
  `id_genre` int NOT NULL,
  PRIMARY KEY (`imdb_id`,`id_genre`),
  KEY `id_genre` (`id_genre`),
  CONSTRAINT `movie_genre_ibfk_1` FOREIGN KEY (`imdb_id`) REFERENCES `movie` (`imdb_id`),
  CONSTRAINT `movie_genre_ibfk_2` FOREIGN KEY (`id_genre`) REFERENCES `genre` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `movie_pre`
--

DROP TABLE IF EXISTS `movie_pre`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `movie_pre` (
  `imdb_id` varchar(50) NOT NULL,
  `title` varchar(255) DEFAULT NULL,
  `year` int DEFAULT NULL,
  `month_day` varchar(50) DEFAULT NULL,
  `trivia` varchar(2000) DEFAULT NULL,
  `mpaa` varchar(50) DEFAULT NULL,
  `run_time` varchar(50) DEFAULT NULL,
  `distributor` int DEFAULT NULL,
  `director` varchar(50) DEFAULT NULL,
  `budget` decimal(15,2) DEFAULT NULL,
  `domestic` decimal(15,2) DEFAULT NULL,
  `international` decimal(15,2) DEFAULT NULL,
  `worldwide` decimal(15,2) DEFAULT NULL,
  `roi` decimal(15,2) DEFAULT NULL,
  PRIMARY KEY (`imdb_id`),
  KEY `distributor` (`distributor`),
  CONSTRAINT `movie_pre_ibfk_1` FOREIGN KEY (`distributor`) REFERENCES `distributor_pre` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40103 SET TIME_ZONE=@OLD_TIME_ZONE */;

/*!40101 SET SQL_MODE=@OLD_SQL_MODE */;
/*!40014 SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS */;
/*!40014 SET UNIQUE_CHECKS=@OLD_UNIQUE_CHECKS */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
/*!40111 SET SQL_NOTES=@OLD_SQL_NOTES */;

-- Dump completed on 2026-01-24 17:29:56

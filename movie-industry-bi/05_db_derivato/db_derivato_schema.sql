-- MySQL dump 10.13  Distrib 8.0.27, for Win64 (x86_64)
--
-- Host: localhost    Database: db_derivato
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
  `id_actor` int NOT NULL,
  `name` varchar(255) DEFAULT NULL,
  PRIMARY KEY (`id_actor`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `actor_group`
--

DROP TABLE IF EXISTS `actor_group`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `actor_group` (
  `id_actor_group` int NOT NULL AUTO_INCREMENT,
  `list_actor` varchar(100) DEFAULT NULL,
  PRIMARY KEY (`id_actor_group`)
) ENGINE=InnoDB AUTO_INCREMENT=3097 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `bridge_actor`
--

DROP TABLE IF EXISTS `bridge_actor`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `bridge_actor` (
  `id_actor_group` int NOT NULL,
  `id_actor` int NOT NULL,
  `weight` decimal(5,2) DEFAULT NULL,
  PRIMARY KEY (`id_actor_group`,`id_actor`),
  KEY `fk_ba_dim` (`id_actor`),
  CONSTRAINT `fk_ba_dim` FOREIGN KEY (`id_actor`) REFERENCES `actor` (`id_actor`),
  CONSTRAINT `fk_ba_group` FOREIGN KEY (`id_actor_group`) REFERENCES `actor_group` (`id_actor_group`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `bridge_company_production`
--

DROP TABLE IF EXISTS `bridge_company_production`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `bridge_company_production` (
  `id_comp_prod_group` int NOT NULL,
  `id_comp_prod` int NOT NULL,
  `weight` decimal(5,2) DEFAULT NULL,
  PRIMARY KEY (`id_comp_prod_group`,`id_comp_prod`),
  KEY `fk_bc_dim` (`id_comp_prod`),
  CONSTRAINT `fk_bc_dim` FOREIGN KEY (`id_comp_prod`) REFERENCES `company_production` (`id_company`),
  CONSTRAINT `fk_bc_group` FOREIGN KEY (`id_comp_prod_group`) REFERENCES `company_production_group` (`id_comp_prod_group`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `bridge_genre`
--

DROP TABLE IF EXISTS `bridge_genre`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `bridge_genre` (
  `id_genre_group` int NOT NULL,
  `id_genre` int NOT NULL,
  `weight` decimal(5,2) DEFAULT NULL,
  PRIMARY KEY (`id_genre_group`,`id_genre`),
  KEY `fk_bg_dim` (`id_genre`),
  CONSTRAINT `fk_bg_dim` FOREIGN KEY (`id_genre`) REFERENCES `genre` (`id_genre`),
  CONSTRAINT `fk_bg_group` FOREIGN KEY (`id_genre_group`) REFERENCES `genre_group` (`id_genre_group`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `company_production`
--

DROP TABLE IF EXISTS `company_production`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `company_production` (
  `id_company` int NOT NULL,
  `name` varchar(255) DEFAULT NULL,
  PRIMARY KEY (`id_company`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `company_production_group`
--

DROP TABLE IF EXISTS `company_production_group`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `company_production_group` (
  `id_comp_prod_group` int NOT NULL AUTO_INCREMENT,
  `list_comp_prod` varchar(100) DEFAULT NULL,
  PRIMARY KEY (`id_comp_prod_group`)
) ENGINE=InnoDB AUTO_INCREMENT=2710 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `dim_junk_dimension`
--

DROP TABLE IF EXISTS `dim_junk_dimension`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `dim_junk_dimension` (
  `id_junk` int NOT NULL AUTO_INCREMENT,
  `title` varchar(500) DEFAULT NULL,
  `production_country` varchar(100) DEFAULT NULL,
  `co_production` varchar(10) DEFAULT NULL,
  `mpaa` varchar(10) DEFAULT NULL,
  `director` varchar(255) DEFAULT NULL,
  `original_language` varchar(50) DEFAULT NULL,
  `trivia` text,
  PRIMARY KEY (`id_junk`)
) ENGINE=InnoDB AUTO_INCREMENT=3135 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `dim_release_date`
--

DROP TABLE IF EXISTS `dim_release_date`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `dim_release_date` (
  `id_date` int NOT NULL AUTO_INCREMENT,
  `month` int NOT NULL,
  `quarter` int NOT NULL,
  `year` int NOT NULL,
  PRIMARY KEY (`id_date`)
) ENGINE=InnoDB AUTO_INCREMENT=2292 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `fact_movie`
--

DROP TABLE IF EXISTS `fact_movie`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `fact_movie` (
  `id_junk_dimension` int NOT NULL,
  `id_date` int NOT NULL,
  `id_genre_group` int NOT NULL,
  `id_actor_group` int NOT NULL,
  `id_comp_prod_group` int NOT NULL,
  `budget` decimal(15,2) DEFAULT NULL,
  `domestic` decimal(15,2) DEFAULT NULL,
  `international` decimal(15,2) DEFAULT NULL,
  `worldwide` decimal(15,2) DEFAULT NULL,
  `roi` decimal(10,2) DEFAULT NULL,
  `vote_count` int DEFAULT NULL,
  `vote_average` decimal(4,2) DEFAULT NULL,
  `popularity` decimal(10,2) DEFAULT NULL,
  `runtime` int DEFAULT NULL,
  PRIMARY KEY (`id_junk_dimension`,`id_date`,`id_genre_group`,`id_actor_group`,`id_comp_prod_group`),
  KEY `fk_fact_date` (`id_date`),
  KEY `fk_fact_genre` (`id_genre_group`),
  KEY `fk_fact_actor` (`id_actor_group`),
  KEY `fk_fact_comp` (`id_comp_prod_group`),
  CONSTRAINT `fk_fact_actor` FOREIGN KEY (`id_actor_group`) REFERENCES `actor_group` (`id_actor_group`),
  CONSTRAINT `fk_fact_comp` FOREIGN KEY (`id_comp_prod_group`) REFERENCES `company_production_group` (`id_comp_prod_group`),
  CONSTRAINT `fk_fact_date` FOREIGN KEY (`id_date`) REFERENCES `dim_release_date` (`id_date`),
  CONSTRAINT `fk_fact_genre` FOREIGN KEY (`id_genre_group`) REFERENCES `genre_group` (`id_genre_group`),
  CONSTRAINT `fk_fact_junk` FOREIGN KEY (`id_junk_dimension`) REFERENCES `dim_junk_dimension` (`id_junk`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `fact_movie_weighted`
--

DROP TABLE IF EXISTS `fact_movie_weighted`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `fact_movie_weighted` (
  `id_junk_dimension` int NOT NULL,
  `id_date` int NOT NULL,
  `id_genre` int NOT NULL,
  `id_actor` int NOT NULL,
  `id_comp_prod` int NOT NULL,
  `weight_factor` decimal(5,3) DEFAULT NULL,
  `w_budget` decimal(15,2) DEFAULT NULL,
  `w_domestic` decimal(15,2) DEFAULT NULL,
  `w_international` decimal(15,2) DEFAULT NULL,
  `w_worldwide` decimal(15,2) DEFAULT NULL,
  `w_roi` decimal(10,3) DEFAULT NULL,
  `w_vote_count` decimal(15,3) DEFAULT NULL,
  `w_vote_average` decimal(10,3) DEFAULT NULL,
  `w_popularity` decimal(10,3) DEFAULT NULL,
  `w_runtime` decimal(10,3) DEFAULT NULL,
  PRIMARY KEY (`id_junk_dimension`,`id_date`,`id_genre`,`id_actor`,`id_comp_prod`),
  KEY `fk_mw_date` (`id_date`),
  KEY `fk_mw_genre` (`id_genre`),
  KEY `fk_mw_actor` (`id_actor`),
  KEY `fk_mw_company` (`id_comp_prod`),
  CONSTRAINT `fk_mw_actor` FOREIGN KEY (`id_actor`) REFERENCES `actor` (`id_actor`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `fk_mw_company` FOREIGN KEY (`id_comp_prod`) REFERENCES `company_production` (`id_company`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `fk_mw_date` FOREIGN KEY (`id_date`) REFERENCES `dim_release_date` (`id_date`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `fk_mw_genre` FOREIGN KEY (`id_genre`) REFERENCES `genre` (`id_genre`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `fk_mw_junk` FOREIGN KEY (`id_junk_dimension`) REFERENCES `dim_junk_dimension` (`id_junk`) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `genre`
--

DROP TABLE IF EXISTS `genre`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `genre` (
  `id_genre` int NOT NULL,
  `name` varchar(100) DEFAULT NULL,
  PRIMARY KEY (`id_genre`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `genre_group`
--

DROP TABLE IF EXISTS `genre_group`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `genre_group` (
  `id_genre_group` int NOT NULL AUTO_INCREMENT,
  `list_genre` varchar(100) DEFAULT NULL,
  PRIMARY KEY (`id_genre_group`)
) ENGINE=InnoDB AUTO_INCREMENT=565 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Temporary view structure for view `view_fact_movie_weighted`
--

DROP TABLE IF EXISTS `view_fact_movie_weighted`;
/*!50001 DROP VIEW IF EXISTS `view_fact_movie_weighted`*/;
SET @saved_cs_client     = @@character_set_client;
/*!50503 SET character_set_client = utf8mb4 */;
/*!50001 CREATE VIEW `view_fact_movie_weighted` AS SELECT 
 1 AS `id_junk_dimension`,
 1 AS `id_date`,
 1 AS `id_genre`,
 1 AS `id_actor`,
 1 AS `id_comp_prod`,
 1 AS `w_budget`,
 1 AS `w_domestic`,
 1 AS `w_international`,
 1 AS `w_worldwide`*/;
SET character_set_client = @saved_cs_client;

--
-- Final view structure for view `view_fact_movie_weighted`
--

/*!50001 DROP VIEW IF EXISTS `view_fact_movie_weighted`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8mb4 */;
/*!50001 SET character_set_results     = utf8mb4 */;
/*!50001 SET collation_connection      = utf8mb4_0900_ai_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`localhost` SQL SECURITY DEFINER */
/*!50001 VIEW `view_fact_movie_weighted` AS select `f`.`id_junk_dimension` AS `id_junk_dimension`,`f`.`id_date` AS `id_date`,`bg`.`id_genre` AS `id_genre`,`ba`.`id_actor` AS `id_actor`,`bcp`.`id_comp_prod` AS `id_comp_prod`,(((`f`.`budget` * coalesce(`bg`.`weight`,1)) * coalesce(`ba`.`weight`,1)) * coalesce(`bcp`.`weight`,1)) AS `w_budget`,(((`f`.`domestic` * coalesce(`bg`.`weight`,1)) * coalesce(`ba`.`weight`,1)) * coalesce(`bcp`.`weight`,1)) AS `w_domestic`,(((`f`.`international` * coalesce(`bg`.`weight`,1)) * coalesce(`ba`.`weight`,1)) * coalesce(`bcp`.`weight`,1)) AS `w_international`,(((`f`.`worldwide` * coalesce(`bg`.`weight`,1)) * coalesce(`ba`.`weight`,1)) * coalesce(`bcp`.`weight`,1)) AS `w_worldwide` from (((`fact_movie` `f` left join `bridge_genre` `bg` on((`f`.`id_genre_group` = `bg`.`id_genre_group`))) left join `bridge_actor` `ba` on((`f`.`id_actor_group` = `ba`.`id_actor_group`))) left join `bridge_company_production` `bcp` on((`f`.`id_comp_prod_group` = `bcp`.`id_comp_prod_group`))) */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;
/*!40103 SET TIME_ZONE=@OLD_TIME_ZONE */;

/*!40101 SET SQL_MODE=@OLD_SQL_MODE */;
/*!40014 SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS */;
/*!40014 SET UNIQUE_CHECKS=@OLD_UNIQUE_CHECKS */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
/*!40111 SET SQL_NOTES=@OLD_SQL_NOTES */;

-- Dump completed on 2026-02-10 10:58:07

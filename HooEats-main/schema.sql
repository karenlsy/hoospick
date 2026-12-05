-- MySQL dump 10.13  Distrib 5.7.24, for osx11.1 (x86_64)
--
-- Host: 127.0.0.1    Database: hooeats
-- ------------------------------------------------------
-- Server version	8.4.13-google

/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8 */;
/*!40103 SET @OLD_TIME_ZONE=@@TIME_ZONE */;
/*!40103 SET TIME_ZONE='+00:00' */;
/*!40014 SET @OLD_UNIQUE_CHECKS=@@UNIQUE_CHECKS, UNIQUE_CHECKS=0 */;
/*!40014 SET @OLD_FOREIGN_KEY_CHECKS=@@FOREIGN_KEY_CHECKS, FOREIGN_KEY_CHECKS=0 */;
/*!40101 SET @OLD_SQL_MODE=@@SQL_MODE, SQL_MODE='NO_AUTO_VALUE_ON_ZERO' */;
/*!40111 SET @OLD_SQL_NOTES=@@SQL_NOTES, SQL_NOTES=0 */;

--
-- Table structure for table `Account`
--

DROP TABLE IF EXISTS `Account`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `Account` (
  `username` varchar(50) COLLATE utf8mb4_general_ci NOT NULL,
  `password` varchar(255) COLLATE utf8mb4_general_ci NOT NULL,
  `displayname` varchar(100) COLLATE utf8mb4_general_ci NOT NULL,
  `first_name` varchar(50) COLLATE utf8mb4_general_ci NOT NULL,
  `middle_name` varchar(50) COLLATE utf8mb4_general_ci DEFAULT NULL,
  `last_name` varchar(50) COLLATE utf8mb4_general_ci NOT NULL,
  `computing_ID` varchar(20) COLLATE utf8mb4_general_ci DEFAULT NULL,
  `business_email` varchar(100) COLLATE utf8mb4_general_ci DEFAULT NULL,
  PRIMARY KEY (`username`),
  UNIQUE KEY `computing_ID` (`computing_ID`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `AccountPhone`
--

DROP TABLE IF EXISTS `AccountPhone`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `AccountPhone` (
  `username` varchar(50) COLLATE utf8mb4_general_ci NOT NULL,
  `phone_number` varchar(20) COLLATE utf8mb4_general_ci NOT NULL,
  PRIMARY KEY (`username`,`phone_number`),
  CONSTRAINT `AccountPhone_ibfk_1` FOREIGN KEY (`username`) REFERENCES `Account` (`username`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `Eatery`
--

DROP TABLE IF EXISTS `Eatery`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `Eatery` (
  `eatery_ID` int NOT NULL,
  `name` varchar(100) COLLATE utf8mb4_general_ci NOT NULL,
  `phone_number` varchar(20) COLLATE utf8mb4_general_ci DEFAULT NULL,
  `hours_of_operation` varchar(255) COLLATE utf8mb4_general_ci NOT NULL,
  `price_level` int NOT NULL,
  `type_of_cuisine` varchar(100) COLLATE utf8mb4_general_ci NOT NULL,
  `distance_from_rotunda` decimal(6,2) NOT NULL,
  `street_address` varchar(255) COLLATE utf8mb4_general_ci NOT NULL,
  `city_address` varchar(100) COLLATE utf8mb4_general_ci NOT NULL,
  `zip_address` varchar(10) COLLATE utf8mb4_general_ci NOT NULL,
  PRIMARY KEY (`eatery_ID`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `EateryBestSellers`
--

DROP TABLE IF EXISTS `EateryBestSellers`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `EateryBestSellers` (
  `eatery_ID` int NOT NULL,
  `menu_item_ID` int NOT NULL,
  PRIMARY KEY (`eatery_ID`,`menu_item_ID`),
  CONSTRAINT `EateryBestSellers_ibfk_1` FOREIGN KEY (`eatery_ID`, `menu_item_ID`) REFERENCES `MenuItem` (`eatery_ID`, `menu_item_ID`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `EateryWaysToOrder`
--

DROP TABLE IF EXISTS `EateryWaysToOrder`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `EateryWaysToOrder` (
  `eatery_ID` int NOT NULL,
  `way_to_order` varchar(50) COLLATE utf8mb4_general_ci NOT NULL,
  PRIMARY KEY (`eatery_ID`,`way_to_order`),
  CONSTRAINT `EateryWaysToOrder_ibfk_1` FOREIGN KEY (`eatery_ID`) REFERENCES `Eatery` (`eatery_ID`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `Manages`
--

DROP TABLE IF EXISTS `Manages`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `Manages` (
  `username` varchar(50) COLLATE utf8mb4_general_ci NOT NULL,
  `eatery_ID` int NOT NULL,
  PRIMARY KEY (`username`,`eatery_ID`),
  KEY `eatery_ID` (`eatery_ID`),
  CONSTRAINT `Manages_ibfk_1` FOREIGN KEY (`username`) REFERENCES `Account` (`username`),
  CONSTRAINT `Manages_ibfk_2` FOREIGN KEY (`eatery_ID`) REFERENCES `Eatery` (`eatery_ID`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `MenuItem`
--

DROP TABLE IF EXISTS `MenuItem`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `MenuItem` (
  `eatery_ID` int NOT NULL,
  `menu_item_ID` int NOT NULL,
  `item_name` varchar(100) COLLATE utf8mb4_general_ci NOT NULL,
  `price` decimal(10,2) NOT NULL,
  `description` text COLLATE utf8mb4_general_ci NOT NULL,
  PRIMARY KEY (`eatery_ID`,`menu_item_ID`),
  CONSTRAINT `MenuItem_ibfk_1` FOREIGN KEY (`eatery_ID`) REFERENCES `Eatery` (`eatery_ID`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `RecommendedItem`
--

DROP TABLE IF EXISTS `RecommendedItem`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `RecommendedItem` (
  `eatery_ID` int NOT NULL,
  `reviewer` varchar(50) COLLATE utf8mb4_general_ci NOT NULL,
  `menu_item_ID` int NOT NULL,
  PRIMARY KEY (`eatery_ID`,`reviewer`,`menu_item_ID`),
  KEY `eatery_ID` (`eatery_ID`,`menu_item_ID`),
  CONSTRAINT `RecommendedItem_ibfk_1` FOREIGN KEY (`eatery_ID`, `reviewer`) REFERENCES `Review` (`eatery_ID`, `reviewer`),
  CONSTRAINT `RecommendedItem_ibfk_2` FOREIGN KEY (`eatery_ID`, `menu_item_ID`) REFERENCES `MenuItem` (`eatery_ID`, `menu_item_ID`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `Review`
--

DROP TABLE IF EXISTS `Review`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `Review` (
  `eatery_ID` int NOT NULL,
  `reviewer` varchar(50) COLLATE utf8mb4_general_ci NOT NULL,
  `rating` int NOT NULL,
  `comments` text COLLATE utf8mb4_general_ci,
  `anonymity` tinyint(1) NOT NULL,
  `date` date NOT NULL,
  PRIMARY KEY (`eatery_ID`,`reviewer`),
  KEY `reviewer` (`reviewer`),
  CONSTRAINT `Review_ibfk_1` FOREIGN KEY (`eatery_ID`) REFERENCES `Eatery` (`eatery_ID`),
  CONSTRAINT `Review_ibfk_2` FOREIGN KEY (`reviewer`) REFERENCES `Account` (`username`),
  CONSTRAINT `chk_review_rating` CHECK ((`rating` between 1 and 5))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `UVAEmails`
--

DROP TABLE IF EXISTS `UVAEmails`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `UVAEmails` (
  `computing_ID` varchar(20) COLLATE utf8mb4_general_ci NOT NULL,
  `UVA_email` varchar(100) COLLATE utf8mb4_general_ci NOT NULL,
  PRIMARY KEY (`computing_ID`),
  UNIQUE KEY `UVA_email` (`UVA_email`),
  CONSTRAINT `UVAEmails_ibfk_1` FOREIGN KEY (`computing_ID`) REFERENCES `Account` (`computing_ID`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `Writes`
--

DROP TABLE IF EXISTS `Writes`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `Writes` (
  `username` varchar(50) COLLATE utf8mb4_general_ci NOT NULL,
  `eatery_ID` int NOT NULL,
  `reviewer` varchar(50) COLLATE utf8mb4_general_ci NOT NULL,
  PRIMARY KEY (`username`,`eatery_ID`,`reviewer`),
  KEY `eatery_ID` (`eatery_ID`,`reviewer`),
  CONSTRAINT `Writes_ibfk_1` FOREIGN KEY (`username`) REFERENCES `Account` (`username`),
  CONSTRAINT `Writes_ibfk_2` FOREIGN KEY (`eatery_ID`, `reviewer`) REFERENCES `Review` (`eatery_ID`, `reviewer`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40103 SET TIME_ZONE=@OLD_TIME_ZONE */;

/*!40101 SET SQL_MODE=@OLD_SQL_MODE */;
/*!40014 SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS */;
/*!40014 SET UNIQUE_CHECKS=@OLD_UNIQUE_CHECKS */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
/*!40111 SET SQL_NOTES=@OLD_SQL_NOTES */;

-- Dump completed on 2026-12-03 15:25:20

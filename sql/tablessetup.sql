-- phpMyAdmin SQL Dump
-- version 5.2.0
-- https://www.phpmyadmin.net/
--
-- Host: localhost
-- Generation Time: Dec 01, 2026 at 04:04 PM
-- Server version: 10.6.23-MariaDB-0ubuntu0.22.04.1
-- PHP Version: 8.1.2-1ubuntu2.29

SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
START TRANSACTION;
SET time_zone = "+00:00";


/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;

--
-- Database: `dkt4kr`
--

-- --------------------------------------------------------

--
-- Table structure for table `Account`
--

USE hoospick;

CREATE TABLE `Account` (
  `username` varchar(50) NOT NULL,
  `password` varchar(255) NOT NULL,
  `displayname` varchar(100) NOT NULL,
  `first_name` varchar(50) NOT NULL,
  `middle_name` varchar(50) DEFAULT NULL,
  `last_name` varchar(50) NOT NULL,
  `computing_ID` varchar(20) DEFAULT NULL,
  `business_email` varchar(100) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `Account`
--

INSERT INTO `Account` (`username`, `password`, `displayname`, `first_name`, `middle_name`, `last_name`, `computing_ID`, `business_email`) VALUES
('owner001', '$2y$10$iIJc5ea86SY.8fFttDKF3.5wUToDy1HCnpBuWZ0b3V83Gsk0dWlvC', 'Corner Owner', 'Linda', NULL, 'Harper', NULL, 'linda.harper@example.com'),
('owner002', '$2y$10$iIJc5ea86SY.8fFttDKF3.5wUToDy1HCnpBuWZ0b3V83Gsk0dWlvC', 'Pizza Owner', 'Raj', NULL, 'Mehta', NULL, 'raj.mehta@example.com'),
('student001', '$2y$10$iIJc5ea86SY.8fFttDKF3.5wUToDy1HCnpBuWZ0b3V83Gsk0dWlvC', 'Sam W.', 'Sam', NULL, 'Wilson', 'tst1a', NULL),
('student002', '$2y$10$iIJc5ea86SY.8fFttDKF3.5wUToDy1HCnpBuWZ0b3V83Gsk0dWlvC', 'Priya', 'Priya', 'R', 'Patel', 'tst2b', NULL),
('student003', '$2y$10$iIJc5ea86SY.8fFttDKF3.5wUToDy1HCnpBuWZ0b3V83Gsk0dWlvC', 'Marcus T.', 'Marcus', NULL, 'Thompson', 'tst3c', NULL),
('student004', '$2y$10$iIJc5ea86SY.8fFttDKF3.5wUToDy1HCnpBuWZ0b3V83Gsk0dWlvC', 'Emily', 'Emily', 'Grace', 'Nguyen', 'tst4d', NULL),
('student005', '$2y$10$iIJc5ea86SY.8fFttDKF3.5wUToDy1HCnpBuWZ0b3V83Gsk0dWlvC', 'Jordan K.', 'Jordan', NULL, 'Kim', 'tst5e', NULL),
('student006', '$2y$10$iIJc5ea86SY.8fFttDKF3.5wUToDy1HCnpBuWZ0b3V83Gsk0dWlvC', 'Aisha', 'Aisha', NULL, 'Rahman', 'tst6f', NULL),
('student007', '$2y$10$iIJc5ea86SY.8fFttDKF3.5wUToDy1HCnpBuWZ0b3V83Gsk0dWlvC', 'Diego', 'Diego', 'A', 'Morales', 'tst7g', NULL),
('student008', '$2y$10$iIJc5ea86SY.8fFttDKF3.5wUToDy1HCnpBuWZ0b3V83Gsk0dWlvC', 'Hannah B.', 'Hannah', NULL, 'Brooks', 'tst8h', NULL),
('student009', '$2y$10$iIJc5ea86SY.8fFttDKF3.5wUToDy1HCnpBuWZ0b3V83Gsk0dWlvC', 'Wei', 'Wei', NULL, 'Zhang', 'tst9i', NULL),
('student010', '$2y$10$iIJc5ea86SY.8fFttDKF3.5wUToDy1HCnpBuWZ0b3V83Gsk0dWlvC', 'Olivia', 'Olivia', 'Mae', 'Carter', 'tst10j', NULL);

-- --------------------------------------------------------

--
-- Table structure for table `AccountPhone`
--

CREATE TABLE `AccountPhone` (
  `username` varchar(50) NOT NULL,
  `phone_number` varchar(20) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `AccountPhone`
--

INSERT INTO `AccountPhone` (`username`, `phone_number`) VALUES
('owner001', '434-555-0201'),
('owner002', '434-555-0202'),
('student001', '434-555-0101'),
('student001', '703-555-0111'),
('student002', '434-555-0102'),
('student003', '434-555-0103'),
('student004', '434-555-0104'),
('student004', '571-555-0114'),
('student005', '434-555-0105'),
('student006', '434-555-0106'),
('student007', '434-555-0107'),
('student008', '434-555-0108'),
('student009', '434-555-0109'),
('student010', '434-555-0110');

-- --------------------------------------------------------

--
-- Table structure for table `Eatery`
--

CREATE TABLE `Eatery` (
  `eatery_ID` int(11) NOT NULL,
  `name` varchar(100) NOT NULL,
  `phone_number` varchar(20) DEFAULT NULL,
  `hours_of_operation` varchar(255) NOT NULL,
  `price_level` int(11) NOT NULL,
  `type_of_cuisine` varchar(100) NOT NULL,
  `distance_from_rotunda` decimal(6,2) NOT NULL,
  `street_address` varchar(255) NOT NULL,
  `city_address` varchar(100) NOT NULL,
  `zip_address` varchar(10) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `Eatery`
--

INSERT INTO `Eatery` (`eatery_ID`, `name`, `phone_number`, `hours_of_operation`, `price_level`, `type_of_cuisine`, `distance_from_rotunda`, `street_address`, `city_address`, `zip_address`) VALUES
(2, 'Black Cow Chophouse', '+1-434-270-0333', 'We-Su 16:30-21:15', 3, 'steak_house', '0.93', '420 West Main Street', 'Charlottesville', '22903'),
(3, 'Tavern & Grocery', '+1-434-293-7403', 'We-Th 17:00-21:00; Fr-Sa 17:00-22:00; Sa-Su 10:00-14:00', 2, 'american', '0.99', '333 West Main Street', 'Charlottesville', '22903'),
(5, 'C&O Restaurant', '+1 434 971 7044', '17:00-22:00,22:30-01:00', 3, 'american', '1.45', '515 Water Street East', 'Charlottesville', '22902'),
(7, 'Jak \'n\' Jil', '+1-434-293-7213', 'Mo-Sa 11:00-19:00; Su off', 1, 'burger', '2.21', '1404 East High Street', 'Charlottesville', '22902'),
(8, 'Guadalajara', '+1-434-977-2676', 'Mo-Fr 11:00-22:00; Sa 11:30-22:00; Su 11:30-21:00', 2, 'mexican', '1.57', '805 East Market Street', 'Charlottesville', '22902'),
(9, 'Tubby\'s', '+1-434-293-3825', 'Mo-Fr 10:30-19:00; Sa-Su off', 1, 'deli;sandwich', '2.15', '1412 East High Street', 'Charlottesville', '22902'),
(10, 'Aberdeen Barn', '+1-434-296-4630', 'Mo-Su 05:00-22:00', 3, 'steak_house', '1.69', '2018 Holiday Drive', 'Charlottesville', '22901'),
(11, 'Korner Restaurant', '+1-434-977-9535', 'Mo-Th 05:30-16:00; Fr 05:30-20:00; Sa 05:30-15:00; Su off', 1, 'american', '0.63', '415 Roosevelt Brown Boulevard', 'Charlottesville', '22903'),
(13, 'Jack Brown’s Beer & Burger Joint', '+1-434-244-0073', 'Mo-Su 00:00-02:00,11:00-24:00', 2, 'burger', '1.27', '109 2nd Street Southeast', 'Charlottesville', '22902'),
(14, 'Afghan Kabob House', '+1-434-202-2545', 'Mo-Th 11:00-21:00; Fr-Sa 11:30-21:30; Su 11:30-20:00', 2, 'kebab', '1.19', '200 West Market Street', 'Charlottesville', '22902'),
(17, 'Wayside Takeout And Catering', '+1-434-977-5000', 'Mo-Sa 09:00-21:00', 1, 'chicken;fried_chicken', '0.96', '2203 Jefferson Park Avenue', 'Charlottesville', '22903'),
(18, 'Beer Run', NULL, 'We-Sa 08:00-23:00; Mo,Tu 08:00-22:00; Su 11:00-22:00', 2, 'american', '2.05', '156 Carlton Road', 'Charlottesville', '22902'),
(20, 'Outback Steakhouse', '+1 434-975-4329', 'Mo-Th 11:00-22:00; Fr-Sa 11:00-23:00; Su 11:00-21:00', 2, 'american;steak', '2.26', '1101 Seminole Trail', 'Charlottesville', '22901'),
(21, 'Fabio\'s NY Pizza', '+1-434-872-0070', 'Mo-Th 11:00-21:00; Fr-Sa 11:00-22:00; Su off', 2, 'pizza', '2.32', '1551 East High Street', 'Charlottesville', '22902'),
(24, 'Brazos', NULL, 'Mo-We 08:00-20:00; Th-Sa 08:00-21:00; Su 08:00-20:00', 2, 'mexican', '1.13', '1133 Emmet Street North', 'Charlottesville', '22903'),
(25, 'Marco and Luca', '+1-434-284-7963', 'Mo-Sa 10:30-15:00', 1, 'asian', '0.14', '107 Elliewood Avenue', 'Charlottesville', '22903-2605'),
(26, 'Cactus Mexican Restuarant', '+1-434-295-4748', 'Mo 10:00-22:00; Tu-Th 10:00-21:00; Fr-Su 10:00-22:00', 2, 'mexican', '2.01', '221 Carlton Road', 'Charlottesville', '22902'),
(28, 'Mellow Mushroom', '+1-434-972-9366', 'Su-Th 11:00-21:30; Fr-Sa 11:00-22:00', 2, 'pizza', '0.29', '1321 West Main Street', 'Charlottesville', '22903-2825'),
(29, 'Box\'d Kitchen', '+1-434-202-2749', 'Mo-Su 11:00-21:30', 2, 'chinese', '0.54', '909 West Main Street', 'Charlottesville', '22903'),
(30, 'Asado Wing & Taco Company', '+1-434-234-3486', 'Su 12:00-22:00; Mo-Fr 11:00-24:00; Sa 12:00-24:00', 2, 'mexican;tex-mex', '0.26', '1327 West Main Street', 'Charlottesville', '22903'),
(31, 'Got Dumplings', '+1-434-244-3040', 'Su-Th 11:00-22:00; Fr-Sa 11:00-23:00', 1, 'asian', '0.25', '1395 West Main Street', 'Charlottesville', '22903'),
(32, 'Boylan Heights', '+1-434-984-5707', 'Mo 17:00-02:00; Tu-Su 11:30-02:00', 2, 'burger', '0.24', '102 14th Street Northwest', 'Charlottesville', '22903'),
(33, 'The Spot', '+1-434-295-9899', 'Mo 08:00-16:00; Tu-Sa 08:00-02:00; Su off', 1, 'burger', '0.22', '1407 University Avenue', 'Charlottesville', '22903'),
(34, 'Christian\'s Pizza', '+1-434-872-0436', 'Su-We 11:00-02:00, Th-Sa 11:00-03:00', 1, 'pizza', '0.24', '100 14th Street Northwest', 'Charlottesville', '22903-2715'),
(35, 'FIG Bistro & Bar', '+1-434-995-5047', 'Th-Fr 11:00-14:00; Th-Sa 17:00-21:00; Sa-Su 09:00-14:00', 2, 'regional', '0.25', '1331 West Main Street', 'Charlottesville', '22903'),
(36, 'Smyrna', '+1-434-956-4250', 'Su-Mo 17:00-21:00; We-Sa 17:00-21:30; Tu off', 3, 'mediterranean', '0.78', '707 West Main Street', 'Charlottesville', '22903'),
(37, 'Orzo Kitchen and Wine Bar', '+1-434-975-6796', 'Mo-Su 16:00-21:00', 3, 'mediterranean', '0.95', '416 West Main Street', 'Charlottesville', '22903'),
(38, 'Continental Divide', '+1-434-984-0143', 'Su-Fr 17:00-22:00;Sa off', 2, 'tex-mex', '0.72', '811 West Main Street', 'Charlottesville', '22903'),
(39, 'Vision BBQ', '+1-434-443-4352', 'Mo-Su 11:00-23:00', 2, 'barbecue', '1.02', '249 Ridge McIntire Road', 'Charlottesville', '22903'),
(40, 'Jade Garden', '+1-434-979-3512', 'Mo-Th 11:00-21:00; Fr,Sa 11:00-21:30; Su off', 2, 'asian', '1.57', '1139 5th Street Southwest', 'Charlottesville', '22903'),
(41, 'Yuan Ho Gao', '+1-434-977-7878', 'Mo-Fr 11:00-22:00', 2, 'chinese', '0.92', '117 Maury Avenue', 'Charlottesville', '22903'),
(42, 'Miller\'s Downtown', '+1-434-971-8511', 'Mo-Su 17:00-02:00', 2, 'burger;american;grill;fries;fish_and_chips;dessert', '1.22', '109 West Main Street', 'Charlottesville', '22902'),
(43, 'Thai Fresh', '+1-434-249-5291', 'Mo-Sa 11:00-20:00', 2, 'thai', '1.42', '106 5th Street Southeast', 'Charlottesville', '22902'),
(44, 'The Virginian', '+1-434-984-4667', 'Mo-Sa 11:00-02:00; Su 10:00-02:00', 2, 'american', '0.15', '1521 University Avenue', 'Charlottesville', '22903'),
(45, 'Bodo\'s Bagels', '+1-434-293-6021', 'Mo-Fr 07:00-15:00; Sa-Su 08:00-15:00', 1, 'bagel', '0.13', '1609 University Avenue', 'Charlottesville', '22903'),
(46, 'Botanical Plant Based Fare', '+1-434-217-4496', 'Tu 09:00-15:00; We-Th 09:00-20:00; Fr 09:00-21:00; Sa 09:00-15:00', 2, 'american', '1.40', '421 East Main Street', 'Charlottesville', '22902'),
(47, 'Rapture', '+1-434-293-9526', 'Tu-Sa 11:00-26:00; Su 11:00-15:00; Mo off', 2, 'regional', '1.33', '303 East Main Street', 'Charlottesville', '22902'),
(48, 'Café Frank', '+1-434-825-9496', 'Tu-Su 16:00-22:00; Mo off', 3, 'french;italian', '1.35', '317 East Main Street', 'Charlottesville', '22902'),
(49, 'The Nook', '+1-434-295-6665', 'Mo-Su 08:00-15:00', 2, 'american', '1.39', '415 East Main Street', 'Charlottesville', '22902'),
(50, 'Poke Sushi Bowl', '+1-434-284-5466', 'Mo-Su 11:00-21:00', 2, 'sushi', '1.13', '1104 Emmet Street North', 'Charlottesville', '22903'),
(51, 'Peter Chang\'s China Grill', '+1-434-244-9818', 'Mo-Su 11:30-20:45', 2, 'chinese', '1.36', '2162 Barracks Road', 'Charlottesville', '22903'),
(52, 'El Puerto Mexican Restaurant', NULL, 'Mo-Th 11:00-22:00; Fr 11:00-23:00; Sa 11:00-22:00; Su 11:30-21:00', 2, 'mexican', '1.12', '2045 Barracks Road', 'Charlottesville', '22903'),
(53, 'Chang Thai Cville', '+1-434-984-9998', 'Mo-Fr 11:00-15:00,17:00-21:00; Sa-Su 12:00-15:00,17:00-21:00', 2, 'thai', '1.28', '1232 Emmet Street North', 'Charlottesville', '22903-4838'),
(54, 'Roots Natural Kitchen', '+1-434-529-6229', 'Mo-Fr 10:30-21:00; Sa-Su 11:00-21:00', 1, 'salad', '0.26', '1329 West Main Street', 'Charlottesville', '22903'),
(55, 'Royalty Eats', '+1-434-923-3287', 'Tu-Fr 12:00-20:00; Mo,Sa off', 2, 'american', '0.70', '820 Cherry Avenue', 'Charlottesville', '22903'),
(57, 'Red Lantern', '+1-434-979-9968', 'Tu-Th 11:00-22:30; Fr-Sa 11:00-23:30; Su 12:00-22:30', 2, 'chinese', '1.99', '221 Carlton Road', 'Charlottesville', '22902'),
(59, 'Christian\'s Pizza', '+1-434-977-9688', 'Mo-Th 11:00-21:00; Fr-Sa 11:00-22:00; Su 11:00-21:00', 1, 'pizza', '1.20', '118 West Main Street', 'Charlottesville', '22902'),
(60, 'The Alley Light', '+1 434-296-5003', 'Mo-Tu off; We-Su 17:00-22:00', 3, 'french', '1.20', '108 2nd Street Southwest', 'Charlottesville', '22902'),
(62, 'Baggby\'s Gourmet Sandwiches', '+1 434-984-1862', 'Mo-Fr 11:00-15:00', 1, 'sandwich', '1.44', '512 East Main Street', 'Charlottesville', '22902'),
(63, 'Himalayan Fusion', '+1-434-293-3120', 'Mo-Fr 11:30-14:00,16:00-20:00; Sa 14:00-20:00; Su off', 2, 'indian', '1.45', '520 East Main Street', 'Charlottesville', '22902'),
(64, 'Lazeez', NULL, 'Tu-Th 11:30-14:30,16:00-21:00; Fr-Sa 11:30-14:30,16:00-21:30; Su 11:30-14:30,16:00-21:00', 2, 'indian', '1.37', '401 East Main Street', 'Charlottesville', '22902'),
(65, 'Petit Pois', '+1-434-979-7647', 'Tu-Th 11:30-16:00,17:00-20:00; Fr-Sa 11:30-16:00,17:00-21:00', 3, 'french', '1.29', '201 East Main Street', 'Charlottesville', '22902'),
(66, 'Zocalo', '+1-434-977-4944', 'Mo-We 17:00-21:30; Th-Fr 17:00-26:00; Sa 10:30-14:30,17:00-26:00; Su 10:30-14:30,17:00-21:30', 3, 'american', '1.30', '201 East Main Street', 'Charlottesville', '22902'),
(67, 'Bizou', '+1-434-977-1818', 'Mo-Th 11:30-14:00,17:00-21:00; Fr 11:30-14:00,17:00-22:00; Sa 11:00-14:00,17:00-22:00; Su 11:00-14:00,17:00-21:00', 3, 'american', '1.20', '119 West Main Street', 'Charlottesville', '22902'),
(68, 'The Bebedero', NULL, 'Mo-Sa 12:00-02:00', 2, 'mexican', '1.19', '225 West Main Street', 'Charlottesville', '22902'),
(69, 'The Whiskey Jar', NULL, 'Mo-We 11:00-23:00; Th 11:00-24:00; Fr-Sa 11:00-02:00', 3, 'american;southern', '1.16', '225 West Main Street', 'Charlottesville', '22902'),
(70, 'Maya Restaurant', '+1-434-979-6292', 'Mo-Sa 16:30-21:00', 3, 'southern', '0.81', '633 West Main Street', 'Charlottesville', '22903'),
(73, 'Moge Tee', '+1-434-284-7941', 'Mo-Su 11:00-21:00', 1, 'bubble_tea', '0.23', '109 14th Street Northwest', 'Charlottesville', '22903'),
(74, 'Lemongrass', '+1-434-244-8424', 'Tu-Fr 11:00-20:00; Sa 12:00-20:00', 2, 'asian', '0.24', '104 14th Street Northwest', 'Charlottesville', '22903-2765'),
(75, 'Seoul Korean BBQ and Hotpot', '+1 434-956-4113', 'Mo-Th,Su 12:00-22:00; Fr-Sa 12:00-23:00', 2, 'asian', '2.07', '100 Zan Road', 'Charlottesville', '22901-2857'),
(76, 'The Melting Pot', '+1-434-244-3463', 'Mo-Th 17:00-22:00; Fr 17:00-23:00; Sa 12:00-23:00; Su 12:00-21:00', 3, 'fondue', '1.42', '501 East Water Street', 'Charlottesville', '22902'),
(77, 'The Ridley', '+1-434-984-8010', 'Fr-Sa 07:00-24:00; Su-Th 07:00-22:00', 3, 'southern', '0.44', '1106 West Main Street', 'Charlottesville', '22903'),
(78, 'Brazos Tacos', '+1-434-984-1163', 'Su-We 08:00-20:00; Th-Sa 08:00-21:00', 2, 'mexican', '1.33', '925 2nd Street Southeast', 'Charlottesville', '22902'),
(80, 'DOMA', '+1-434-202-1956', 'Tu-Sa 11:00-15:00,17:00-22:00; Su 17:00-22:00', 2, 'korean', '0.79', '701 West Main Street', 'Charlottesville', '22903'),
(81, '7 Days Jr. Deli & Bar', '+1-434-465-2460', 'Th-Sa 15:00-03:00', 2, 'american', '0.24', '104 14th Street Northwest', 'Charlottesville', '22903'),
(82, 'CAVA', '+1-434-227-4800', 'Mo-Su 10:45-22:00', 1, 'mediterranean', '1.21', '1200 Emmet Street North', 'Charlottesville', '22903-5090'),
(84, 'Take It Away', '+1-434-295-1899', 'Mo-Su 10:00-15:00', 1, 'sandwich', '0.14', '115 Elliewood Avenue', 'Charlottesville', '22903'),
(85, 'Poke Sushi Bowl', '+1-434-328-8833', 'Mo-Fr 11:00-20:30; Sa-Su 12:00-21:00', 2, 'sushi', '0.23', '101 14th Street Northwest', 'Charlottesville', '22903'),
(86, 'Insomnia Cookies', '+1-434-205-3513', 'Su 12:00-01:00; Mo-We 11:00-01:00; Th-Fr 11:00-03:00; Sa 12:00-03:00', 1, 'dessert', '0.21', '1409 University Avenue', 'Charlottesville', '22903'),
(87, 'Q Noodles', '+1-434-235-5055', 'Su-Th 11:00-21:00; Fr-Sa 11:00-21:30', 1, 'chinese;noodle', '0.49', '1001 West Main Street', 'Charlottesville', '22903'),
(88, 'Brightside Beach Pub', '+1-434-202-8122', 'Mo-Su 16:00-01:00', 2, 'seafood;american', '1.16', '225 West Main Street', 'Charlottesville', '22902-5047'),
(89, 'Farm Bell Kitchen', '+1-434-205-1538', 'Mo-Su 08:00-14:00', 3, 'southern', '0.38', '1209 West Main Street', 'Charlottesville', '22903'),
(90, 'Bad Luck Ramen', '+1-434-767-8105', 'Mo-Th 11:30-21:00; Fr-Sa 11:30-22:00; Su 11:30-21:00', 2, 'ramen;japanese', '1.34', '522 2nd Street Southeast', 'Charlottesville', '22902'),
(91, 'M Sushi', '+1 434-978-1199', 'Mo-Th 11:00-15:00,17:00-21:30; Fr 11:00-15:00,17:00-22:30; Sa 11:00-22:30; Su 12:00-21:30', 2, 'sushi', '2.27', '171 Seminole Court', 'Charlottesville', '22901'),
(92, 'Maharaja Indian Cuisine', NULL, 'Tu-Su 11:30-14:00,17:00-21:00', 2, 'indian', '2.14', '378 Hillsdale Drive', 'Charlottesville', '22901'),
(97, 'Domoishi', NULL, 'Mo-Th 11:00-21:00; Fr-Sa 11:00-22:00; Su 12:00-21:00', 1, 'asian', '0.61', '853 West Main Street', 'Charlottesville', '22903'),
(98, 'Dillishus Fish & Chik\'n', '+1-434-244-3599', 'Mo-Th 11:00-20:00; Fr-Sa 11:00-21:00', 1, 'fish;chicken', '0.75', '719 West Main Street', 'Charlottesville', '22903'),
(99, 'Inka Grill', '+1-434-284-5494', 'Su-Tu 11:00-21:00; We 10:00-21:00; Th-Sa 11:00-22:00', 2, 'peruvian', '0.23', '105 14th Street Northwest', 'Charlottesville', '22903'),
(100, 'Thyme and Co', '+1-434-282-2436', 'Mo-Sa 11:00-20:00; Su off', 1, 'lebanese', '0.25', '104 14th Street Northwest', 'Charlottesville', '22903-2765'),
(101, 'Crozet Pizza at Buddhist Biker Bar', '+1-434-202-0592', 'Tu-We,Su 15:00-21:00; Th 15:00-22:00; Fr-Sa 15:00-02:00', 2, 'pizza', '0.18', '20 Elliewood Avenue', 'Charlottesville', '22903-2604'),
(102, 'Silk Thai', '+1-434-977-8424', 'Su-Th 11:00-21:30; Fr,Sa 11:00-22:30', 2, 'thai', '0.99', '2210 Fontaine Avenue', 'Charlottesville', '22903'),
(103, 'Sedona Taphouse', '+1-434-296-2337', 'Mo-Th 11:30-21:00; Fr,Sa 11:30-22:00; Su 11:00-21:00', 2, 'american', '1.07', '1035 Millmont Street', 'Charlottesville', '22903-4866'),
(104, 'First Watch', '+1-434-202-5383', 'Mo-Su 07:00-14:30', 2, 'american;breakfast', '1.09', '1114 Emmet Street North', 'Charlottesville', '22903-4841'),
(106, 'Monsoon Siam', '+1-434-971-1515', 'Mo-Fr 11:30-14:30,17:00-21:00; Sa-Su 12:00-14:30,16:30-21:00', 2, 'thai', '1.21', '113 West Market Street', 'Charlottesville', '22902-5024'),
(107, 'Pineapples Thai Kitchen', '+1-434-202-1682', 'Mo-Su 11:00-15:00,17:00-21:00', 2, 'thai', '0.84', '722 Preston Avenue', 'Charlottesville', '22903'),
(109, 'I Am Thai', '+1-434-207-8488', 'Su-Th 11:00-21:00; Fr-Sa 11:00-22:00', 2, 'thai', '0.69', '946 Grady Avenue', 'Charlottesville', '22903-4424'),
(110, 'Dino\'s Wood-Fired Pizza and Grill', '+1-434-422-8543', 'Mo-Su 11:00-21:00', 2, 'pizza', '0.69', '946 Grady Avenue', 'Charlottesville', '22903-4424'),
(112, 'Maizal', '+1-434-227-4984', 'Mo-Th,Su 10:30-21:00; Fr-Sa 10:30-22:00', 2, 'mexican', '0.69', '946 Grady Avenue Street', 'Charlottesville', '22903'),
(113, 'Mashu Festival', '+1-434-400-9778', 'Mo-Th,Su 11:00-21:00; Fr-Sa 11:00-22:00', 2, 'japanese', '0.67', '946 Grady Avenue', 'Charlottesville', '22903-4424'),
(114, 'Mashumen', '+1-434-400-9007', 'Mo-Th,Su 11:00-21:30; Fr-Sa 11:00-22:30', 2, 'japanese', '0.97', '2208 Fontaine Avenue', 'Charlottesville', '22903'),
(115, 'Luce', '+1-434-293-9537', 'Mo-Su 16:00-21:00', 1, 'italian', '1.20', '110 2nd Street Northwest', 'Charlottesville', '22902-5014'),
(116, 'Barbie\'s Burrito Barn', '+1-434-328-8020', 'Tu-Th 11:00-17:00; Fr 11:00-19:00', 1, 'mexican', '1.51', '201 Avon Street', 'Charlottesville', '22903'),
(117, 'Holly\'s Diner', '+1-434-234-4436', 'We-Sa 17:00-02:00; Mo-Tu,Su off', 2, 'american', '2.04', '1221 East Market Street', 'Charlottesville', '22902'),
(118, 'Mas Tapas', NULL, 'Mo-Sa 04:45-22:00', 3, 'spanish', '1.77', '904 Monticello Road', 'Charlottesville', '22903'),
(119, 'Conmole', '+1-434-328-2519', 'Mo-Sa 17:00-21:00; Su off', 3, 'mexican;oaxacan', '1.68', '816 Hinton Avenue', 'Charlottesville', '22903'),
(120, 'The Local Restaurant and Catering', '+1 434-984-9749', 'Su-Th 17:00-21:00; Fr-Sa 17:00-22:00', 3, 'american', '1.70', '824 Hinton Avenue', 'Charlottesville', '22903'),
(121, 'Tavola Restaurant', '+1 434-972-9463', 'Mo-Sa 17:00-21:00; Su off', 3, 'italian', '1.71', '826 Hinton Avenue', 'Charlottesville', '22903'),
(122, 'Sal\'s Caffe Italia', '+1-434-295-8484', 'Mo-Th 17:00-21:00; Fr 17:00-21:30; Sa 12:00-14:30,17:00-21:30; Su 16:00-20:00', 2, 'italian', '1.31', '221 East Main Street', 'Charlottesville', '22902'),
(123, 'Ten', '+1-434-295-6691', 'Tu-Th 17:00-20:15; Fr-Sa 17:00-21:15', 3, 'sushi', '1.27', '120 East Main Street', 'Charlottesville', '22902'),
(124, 'Revolutionary Soup', '+1-434-296-7687', 'Mo-Fr 10:00-20:00', 1, 'soup', '1.20', '108 2nd Street Southwest', 'Charlottesville', '22902'),
(125, 'Sultan Kebab', '+1-434-981-0090', 'Mo-Su 11:00-21:00', 2, 'kebab', '1.30', '333 2nd Street Southeast', 'Charlottesville', '22902'),
(126, 'Guajiros Miami Eatery', '+1-434-465-2108', 'Su-Tu 08:00-15:00; We-Sa 08:00-20:00', 2, 'latin_american', '0.53', '114 10th Street Northwest', 'Charlottesville', '22903'),
(127, 'Firefly', '+1-434-202-1050', 'Tu-Sa 11:00-21:00; Mo,Su off', 2, 'american', '2.09', '1304 East Market Street', 'Charlottesville', '22902'),
(128, 'Hamiltons\' at First & Main', '+1-434-295-6649', 'Tu 16:00-20:00; We-Sa 11:30-14:30,16:00-20:00; Su 11:00-14:00', 3, 'american', '1.23', '101 West Main Street', 'Charlottesville', '22902'),
(129, 'Oakhart Social Restaurant', '+1-434-995-5449', 'Tu-Sa 16:30-20:30', 3, 'american', '0.89', '511 West Main Street', 'Charlottesville', '22903'),
(130, 'Public Fish and Oyster', '+1-434-995-5542', 'Mo-Th,Su 16:00-21:00; Fr-Sa 16:00-21:30', 3, 'seafood', '0.88', '513 West Main Street', 'Charlottesville', '22903'),
(131, 'El Tio', NULL, 'Mo-Sa 08:00-21:00', 2, 'salvadoran', '0.78', '2171 Ivy Road', 'Charlottesville', '22903'),
(132, 'Bang!', '+1-434-984-2264', 'Su-Th 17:00-21:30; Fr-Sa 17:00-22:00', 3, 'asian', '1.18', '213 2nd Street Southwest', 'Charlottesville', '22902'),
(133, 'Pi-Napo Pizzeria', '+1-434-235-5125', 'Mo-Su 11:00-21:00', 1, 'pizza', '0.91', '2115 Jefferson Park Avenue', 'Charlottesville', '22903'),
(134, 'Beijing Station', '+1-434-234-3877', 'Mo-Su 11:00-20:30', 2, 'chinese', '0.24', '104 14th Street Northwest', 'Charlottesville', '22903'),
(135, 'Now and Zen', '+1-434-971-1177', 'Tu-Th 17:00-21:00; Fr-Sa 17:00-22:00; Su 17:00-21:00', 2, 'sushi', '1.21', '202 2nd Street Northwest', 'Charlottesville', '22902'),
(136, 'Sticks Kebob Shop', '+1-434-295-5262', 'Mo-Sa 11:00-20:00; Su 12:00-20:00', 1, 'kebab', '0.77', '917 Preston Avenue', 'Charlottesville', '22903'),
(137, 'Vu Noodles', '+1-434-465-1267', 'Tu-Sa 11:00-15:00', 1, 'vietnamese', '1.25', '111 Water Street East', 'Charlottesville', '22902'),
(138, 'Mockingbird', '+1-434-465-6131', 'We-Su 17:00-21:00; Mo-Tu off', 3, 'american;southern', '1.73', '421 Monticello Road', 'Charlottesville', '22902'),
(140, 'Southern Crescent', '+1-434-284-5101', 'Su,We-Th 16:30-21:00; Fr-Sa 16:30-22:00; Mo-Tu off', 3, 'cajun', '1.68', '814 Hinton Avenue', 'Charlottesville', '22902-5728'),
(141, 'Mariscos El Barco', '+1-434-202-2953', 'Mo-Su 11:00-22:00', 2, 'mexican', '0.82', '625 West Main Street', 'Charlottesville', '22903'),
(142, 'Asian Express', '+1-434-979-1888', 'Mo,We-Su 10:30-22:00', 2, 'asian', '0.53', '909 West Main Street', 'Charlottesville', '22903'),
(143, 'Mejicali', '+1-434-244-2679', 'Mo 17:00-22:00; Tu-We 12:00-22:00; Th-Fr 12:00-01:00; Sa 10:00-01:00; Su 10:00-22:00', 2, 'mexican', '0.63', '852 West Main Street', 'Charlottesville', '22903'),
(144, 'Taqueria El Comalito', '+1-434-227-1936', 'Tu-Fr 11:00-20:00; Sa 09:00-20:00; Su 09:00-18:00', 1, 'mexican', '1.61', '905 East Market Street', 'Charlottesville', '22902'),
(146, 'El Ranchero Restaurant Charlottesville', '+1 434-202-2788', 'Su 11:30-21:00, Mo-Sa 11:00-22:00', 2, 'mexican', '1.55', '1145 5th Street Southwest', 'Charlottesville', '22902');

-- --------------------------------------------------------

--
-- Table structure for table `EateryBestSellers`
--

CREATE TABLE `EateryBestSellers` (
  `eatery_ID` int(11) NOT NULL,
  `menu_item_ID` int(11) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `EateryBestSellers`
--

INSERT INTO `EateryBestSellers` (`eatery_ID`, `menu_item_ID`) VALUES
(25, 1),
(25, 2),
(44, 1),
(45, 1),
(45, 2),
(84, 1),
(86, 1),
(86, 2),
(101, 2);

-- --------------------------------------------------------

--
-- Table structure for table `EateryWaysToOrder`
--

CREATE TABLE `EateryWaysToOrder` (
  `eatery_ID` int(11) NOT NULL,
  `way_to_order` varchar(50) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `EateryWaysToOrder`
--

INSERT INTO `EateryWaysToOrder` (`eatery_ID`, `way_to_order`) VALUES
(25, 'Dine-in'),
(25, 'DoorDash'),
(25, 'Takeout'),
(44, 'Dine-in'),
(44, 'Takeout'),
(45, 'Dine-in'),
(45, 'Takeout'),
(84, 'Online order'),
(84, 'Takeout'),
(86, 'Delivery'),
(86, 'Online order'),
(86, 'Takeout'),
(101, 'Dine-in'),
(101, 'Takeout');

-- --------------------------------------------------------

--
-- Table structure for table `Manages`
--

CREATE TABLE `Manages` (
  `username` varchar(50) NOT NULL,
  `eatery_ID` int(11) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `Manages`
--

INSERT INTO `Manages` (`username`, `eatery_ID`) VALUES
('owner001', 45),
('owner001', 84),
('owner002', 101);

-- --------------------------------------------------------

--
-- Table structure for table `MenuItem`
--

CREATE TABLE `MenuItem` (
  `eatery_ID` int(11) NOT NULL,
  `menu_item_ID` int(11) NOT NULL,
  `item_name` varchar(100) NOT NULL,
  `price` decimal(10,2) NOT NULL,
  `description` text NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `MenuItem`
--

INSERT INTO `MenuItem` (`eatery_ID`, `menu_item_ID`, `item_name`, `price`, `description`) VALUES
(25, 1, 'Sesame Noodles', '6.50', 'Cold noodles tossed in sesame sauce.'),
(25, 2, 'Pork Dumplings (8 pc)', '7.50', 'Pan-fried pork dumplings with dipping sauce.'),
(25, 3, 'Veggie Dumplings (8 pc)', '7.50', 'Pan-fried vegetable dumplings with dipping sauce.'),
(25, 4, 'Hot and Sour Soup', '4.50', 'Spicy, tangy soup with tofu and mushrooms.'),
(44, 1, 'Classic Cheeseburger', '13.95', 'Beef patty, cheddar, lettuce and tomato with fries.'),
(44, 2, 'Shrimp and Grits', '17.50', 'Sauteed shrimp over creamy stone-ground grits.'),
(44, 3, 'Chicken Tenders', '12.25', 'Hand-breaded tenders with honey mustard.'),
(44, 4, 'Weekend Brunch Omelet', '11.95', 'Three-egg omelet with toast and home fries.'),
(45, 1, 'Egg and Cheese Bagel', '4.75', 'Fried egg and melted cheese on your choice of bagel.'),
(45, 2, 'Chicken Salad Bagel', '6.25', 'House chicken salad with lettuce and tomato.'),
(45, 3, 'Bagel with Cream Cheese', '3.25', 'Choice of bagel with plain or flavored cream cheese.'),
(45, 4, 'Hot Coffee', '2.00', 'Regular or decaf drip coffee.'),
(84, 1, 'Turkey Avocado Sandwich', '10.50', 'Roast turkey, avocado, lettuce and tomato on sourdough.'),
(84, 2, 'Italian Sub', '11.25', 'Salami, ham, provolone and Italian dressing.'),
(84, 3, 'Caprese Sandwich', '9.75', 'Fresh mozzarella, tomato, basil and balsamic.'),
(84, 4, 'Bag of Chips', '1.75', 'Kettle-cooked potato chips.'),
(86, 1, 'Chocolate Chunk Cookie', '2.25', 'Warm, gooey chocolate chunk cookie.'),
(86, 2, 'Cookie Ice Cream Sandwich', '5.50', 'Ice cream between two warm cookies.'),
(86, 3, '6-Pack Cookies', '11.00', 'Six classic cookies of your choice.'),
(86, 4, 'Cold Milk', '2.50', 'Pint of cold milk.'),
(101, 1, 'Cheese Pizza (12 in)', '14.00', 'House red sauce and mozzarella.'),
(101, 2, 'Pepperoni Pizza (12 in)', '16.00', 'Classic pepperoni with mozzarella.'),
(101, 3, 'Veggie Pizza (12 in)', '16.50', 'Peppers, onions, mushrooms and olives.'),
(101, 4, 'Garden Salad', '7.00', 'Mixed greens with seasonal vegetables.');

-- --------------------------------------------------------

--
-- Table structure for table `RecommendedItem`
--

CREATE TABLE `RecommendedItem` (
  `eatery_ID` int(11) NOT NULL,
  `reviewer` varchar(50) NOT NULL,
  `menu_item_ID` int(11) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `RecommendedItem`
--

INSERT INTO `RecommendedItem` (`eatery_ID`, `reviewer`, `menu_item_ID`) VALUES
(25, 'student001', 1),
(25, 'student007', 2),
(25, 'student008', 3),
(44, 'student004', 4),
(44, 'student009', 1),
(45, 'student001', 1),
(45, 'student001', 4),
(45, 'student002', 2),
(84, 'student002', 2),
(84, 'student006', 1),
(86, 'student007', 2),
(86, 'student009', 3),
(101, 'student005', 1),
(101, 'student010', 2);

-- --------------------------------------------------------

--
-- Table structure for table `Review`
--

CREATE TABLE `Review` (
  `eatery_ID` int(11) NOT NULL,
  `reviewer` varchar(50) NOT NULL,
  `rating` int(11) NOT NULL,
  `comments` text DEFAULT NULL,
  `anonymity` tinyint(1) NOT NULL,
  `date` date NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `Review`
--

INSERT INTO `Review` (`eatery_ID`, `reviewer`, `rating`, `comments`, `anonymity`, `date`) VALUES
(25, 'student001', 5, 'Sesame noodles are cheap and addictive.', 0, '2026-09-25'),
(25, 'student007', 5, 'Best dumplings near Grounds, no contest.', 0, '2026-10-08'),
(25, 'student008', 4, 'Great food, small space so expect to take it to go.', 1, '2026-11-03'),
(44, 'student004', 5, 'Perfect spot for weekend brunch with friends.', 0, '2026-09-14'),
(44, 'student009', 4, 'Burger was really good. Fun atmosphere.', 0, '2026-10-19'),
(44, 'student010', 2, 'Waited 40 minutes for a table on a Sunday.', 1, '2026-11-09'),
(45, 'student001', 5, 'Egg and cheese bagel before an 8am is unbeatable.', 0, '2026-09-12'),
(45, 'student002', 4, 'Chicken salad bagel is great. Line is long at 9am.', 0, '2026-09-20'),
(45, 'student003', 5, 'Cheap, fast and always fresh.', 1, '2026-10-02'),
(45, 'student004', 4, 'Solid every time, cash line moves quicker.', 0, '2026-10-15'),
(84, 'student002', 4, 'Huge sandwiches, easily two meals.', 0, '2026-09-18'),
(84, 'student005', 3, 'Good sandwich but a bit pricey for lunch.', 1, '2026-10-05'),
(84, 'student006', 5, 'Turkey avocado is my favorite on the Corner.', 0, '2026-10-22'),
(86, 'student003', 4, 'Late-night cookie delivery saved my finals week.', 0, '2026-09-30'),
(86, 'student006', 3, 'Tasty but very sweet.', 1, '2026-10-11'),
(86, 'student007', 5, 'Cookie ice cream sandwich is elite.', 0, '2026-10-29'),
(86, 'student008', 1, 'Delivery took over an hour and cookies were cold.', 0, '2026-11-17'),
(86, 'student009', 4, 'Good value with the 6-pack.', 0, '2026-11-21'),
(101, 'student005', 5, 'Took my parents here for Family Weekend, they loved it.', 0, '2026-10-26'),
(101, 'student010', 4, 'Pepperoni pizza was great, a little far from Grounds.', 0, '2026-11-14');

-- --------------------------------------------------------

--
-- Table structure for table `UVAEmails`
--

CREATE TABLE `UVAEmails` (
  `computing_ID` varchar(20) NOT NULL,
  `UVA_email` varchar(100) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `UVAEmails`
--

INSERT INTO `UVAEmails` (`computing_ID`, `UVA_email`) VALUES
('tst10j', 'tst10j@virginia.edu'),
('tst1a', 'tst1a@virginia.edu'),
('tst2b', 'tst2b@virginia.edu'),
('tst3c', 'tst3c@virginia.edu'),
('tst4d', 'tst4d@virginia.edu'),
('tst5e', 'tst5e@virginia.edu'),
('tst6f', 'tst6f@virginia.edu'),
('tst7g', 'tst7g@virginia.edu'),
('tst8h', 'tst8h@virginia.edu'),
('tst9i', 'tst9i@virginia.edu');

-- --------------------------------------------------------

--
-- Table structure for table `Writes`
--

CREATE TABLE `Writes` (
  `username` varchar(50) NOT NULL,
  `eatery_ID` int(11) NOT NULL,
  `reviewer` varchar(50) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `Writes`
--

INSERT INTO `Writes` (`username`, `eatery_ID`, `reviewer`) VALUES
('student001', 25, 'student001'),
('student001', 45, 'student001'),
('student002', 45, 'student002'),
('student002', 84, 'student002'),
('student003', 45, 'student003'),
('student003', 86, 'student003'),
('student004', 44, 'student004'),
('student004', 45, 'student004'),
('student005', 84, 'student005'),
('student005', 101, 'student005'),
('student006', 84, 'student006'),
('student006', 86, 'student006'),
('student007', 25, 'student007'),
('student007', 86, 'student007'),
('student008', 25, 'student008'),
('student008', 86, 'student008'),
('student009', 44, 'student009'),
('student009', 86, 'student009'),
('student010', 44, 'student010'),
('student010', 101, 'student010');

--
-- Indexes for dumped tables
--

--
-- Indexes for table `Account`
--
ALTER TABLE `Account`
  ADD PRIMARY KEY (`username`),
  ADD UNIQUE KEY `computing_ID` (`computing_ID`);

--
-- Indexes for table `AccountPhone`
--
ALTER TABLE `AccountPhone`
  ADD PRIMARY KEY (`username`,`phone_number`);

--
-- Indexes for table `Eatery`
--
ALTER TABLE `Eatery`
  ADD PRIMARY KEY (`eatery_ID`);

--
-- Indexes for table `EateryBestSellers`
--
ALTER TABLE `EateryBestSellers`
  ADD PRIMARY KEY (`eatery_ID`,`menu_item_ID`);

--
-- Indexes for table `EateryWaysToOrder`
--
ALTER TABLE `EateryWaysToOrder`
  ADD PRIMARY KEY (`eatery_ID`,`way_to_order`);

--
-- Indexes for table `Manages`
--
ALTER TABLE `Manages`
  ADD PRIMARY KEY (`username`,`eatery_ID`),
  ADD KEY `eatery_ID` (`eatery_ID`);

--
-- Indexes for table `MenuItem`
--
ALTER TABLE `MenuItem`
  ADD PRIMARY KEY (`eatery_ID`,`menu_item_ID`);

--
-- Indexes for table `RecommendedItem`
--
ALTER TABLE `RecommendedItem`
  ADD PRIMARY KEY (`eatery_ID`,`reviewer`,`menu_item_ID`),
  ADD KEY `eatery_ID` (`eatery_ID`,`menu_item_ID`);

--
-- Indexes for table `Review`
--
ALTER TABLE `Review`
  ADD PRIMARY KEY (`eatery_ID`,`reviewer`),
  ADD KEY `reviewer` (`reviewer`);

--
-- Indexes for table `UVAEmails`
--
ALTER TABLE `UVAEmails`
  ADD PRIMARY KEY (`computing_ID`),
  ADD UNIQUE KEY `UVA_email` (`UVA_email`);

--
-- Indexes for table `Writes`
--
ALTER TABLE `Writes`
  ADD PRIMARY KEY (`username`,`eatery_ID`,`reviewer`),
  ADD KEY `eatery_ID` (`eatery_ID`,`reviewer`);

--
-- Constraints for dumped tables
--

--
-- Constraints for table `AccountPhone`
--
ALTER TABLE `AccountPhone`
  ADD CONSTRAINT `AccountPhone_ibfk_1` FOREIGN KEY (`username`) REFERENCES `Account` (`username`);

--
-- Constraints for table `EateryBestSellers`
--
ALTER TABLE `EateryBestSellers`
  ADD CONSTRAINT `EateryBestSellers_ibfk_1` FOREIGN KEY (`eatery_ID`,`menu_item_ID`) REFERENCES `MenuItem` (`eatery_ID`, `menu_item_ID`);

--
-- Constraints for table `EateryWaysToOrder`
--
ALTER TABLE `EateryWaysToOrder`
  ADD CONSTRAINT `EateryWaysToOrder_ibfk_1` FOREIGN KEY (`eatery_ID`) REFERENCES `Eatery` (`eatery_ID`);

--
-- Constraints for table `Manages`
--
ALTER TABLE `Manages`
  ADD CONSTRAINT `Manages_ibfk_1` FOREIGN KEY (`username`) REFERENCES `Account` (`username`),
  ADD CONSTRAINT `Manages_ibfk_2` FOREIGN KEY (`eatery_ID`) REFERENCES `Eatery` (`eatery_ID`);

--
-- Constraints for table `MenuItem`
--
ALTER TABLE `MenuItem`
  ADD CONSTRAINT `MenuItem_ibfk_1` FOREIGN KEY (`eatery_ID`) REFERENCES `Eatery` (`eatery_ID`);

--
-- Constraints for table `RecommendedItem`
--
ALTER TABLE `RecommendedItem`
  ADD CONSTRAINT `RecommendedItem_ibfk_1` FOREIGN KEY (`eatery_ID`,`reviewer`) REFERENCES `Review` (`eatery_ID`, `reviewer`),
  ADD CONSTRAINT `RecommendedItem_ibfk_2` FOREIGN KEY (`eatery_ID`,`menu_item_ID`) REFERENCES `MenuItem` (`eatery_ID`, `menu_item_ID`);

--
-- Constraints for table `Review`
--
ALTER TABLE `Review`
  ADD CONSTRAINT `Review_ibfk_1` FOREIGN KEY (`eatery_ID`) REFERENCES `Eatery` (`eatery_ID`),
  ADD CONSTRAINT `Review_ibfk_2` FOREIGN KEY (`reviewer`) REFERENCES `Account` (`username`);

--
-- Constraints for table `UVAEmails`
--
ALTER TABLE `UVAEmails`
  ADD CONSTRAINT `UVAEmails_ibfk_1` FOREIGN KEY (`computing_ID`) REFERENCES `Account` (`computing_ID`);

--
-- Constraints for table `Writes`
--
ALTER TABLE `Writes`
  ADD CONSTRAINT `Writes_ibfk_1` FOREIGN KEY (`username`) REFERENCES `Account` (`username`),
  ADD CONSTRAINT `Writes_ibfk_2` FOREIGN KEY (`eatery_ID`,`reviewer`) REFERENCES `Review` (`eatery_ID`, `reviewer`);
ALTER TABLE Review
ADD CONSTRAINT chk_review_rating
CHECK (rating BETWEEN 1 AND 5);

CREATE PROCEDURE GetEateryReviews(
    IN p_eatery_ID INT
)
SELECT
    CASE
        WHEN anonymity = TRUE THEN 'Anonymous'
        ELSE reviewer
    END AS reviewer,
    rating,
    comments,
    date
FROM Review
WHERE eatery_ID = p_eatery_ID
ORDER BY date DESC;
COMMIT;

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;

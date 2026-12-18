-- MySQL dump 10.13  Distrib 8.4.13, for Win64 (x86_64)
--
-- Host: localhost    Database: queuebite
-- ------------------------------------------------------
-- Server version	8.4.13

/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!50503 SET NAMES utf8mb4 */;
/*!40103 SET @OLD_TIME_ZONE=@@TIME_ZONE */;
/*!40103 SET TIME_ZONE='+00:00' */;
/*!40014 SET @OLD_UNIQUE_CHECKS=@@UNIQUE_CHECKS, UNIQUE_CHECKS=0 */;
/*!40014 SET @OLD_FOREIGN_KEY_CHECKS=@@FOREIGN_KEY_CHECKS, FOREIGN_KEY_CHECKS=0 */;
/*!40101 SET @OLD_SQL_MODE=@@SQL_MODE, SQL_MODE='NO_AUTO_VALUE_ON_ZERO' */;
/*!40111 SET @OLD_SQL_NOTES=@@SQL_NOTES, SQL_NOTES=0 */;

--
-- Temporary view structure for view `admin_dashboard`
--

DROP TABLE IF EXISTS `admin_dashboard`;
/*!50001 DROP VIEW IF EXISTS `admin_dashboard`*/;
SET @saved_cs_client     = @@character_set_client;
/*!50503 SET character_set_client = utf8mb4 */;
/*!50001 CREATE VIEW `admin_dashboard` AS SELECT 
 1 AS `total_orders`,
 1 AS `completed_orders`,
 1 AS `queued_orders`,
 1 AS `processing_orders`,
 1 AS `ready_orders`,
 1 AS `expired_orders`,
 1 AS `cancelled_orders`,
 1 AS `total_completed_sales`*/;
SET character_set_client = @saved_cs_client;

--
-- Temporary view structure for view `average_waiting_time`
--

DROP TABLE IF EXISTS `average_waiting_time`;
/*!50001 DROP VIEW IF EXISTS `average_waiting_time`*/;
SET @saved_cs_client     = @@character_set_client;
/*!50503 SET character_set_client = utf8mb4 */;
/*!50001 CREATE VIEW `average_waiting_time` AS SELECT 
 1 AS `order_date`,
 1 AS `total_orders`,
 1 AS `average_waiting_minutes`*/;
SET character_set_client = @saved_cs_client;

--
-- Table structure for table `cart`
--

DROP TABLE IF EXISTS `cart`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `cart` (
  `cart_id` bigint NOT NULL AUTO_INCREMENT,
  `user_id` bigint NOT NULL,
  `created_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`cart_id`),
  UNIQUE KEY `user_id` (`user_id`),
  CONSTRAINT `fk_cart_user` FOREIGN KEY (`user_id`) REFERENCES `users` (`user_id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=2 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `cart_items`
--

DROP TABLE IF EXISTS `cart_items`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `cart_items` (
  `cart_item_id` bigint NOT NULL AUTO_INCREMENT,
  `cart_id` bigint NOT NULL,
  `food_id` bigint NOT NULL,
  `quantity` int NOT NULL DEFAULT '1',
  `added_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`cart_item_id`),
  UNIQUE KEY `uq_cart_food` (`cart_id`,`food_id`),
  KEY `fk_cartitem_food` (`food_id`),
  CONSTRAINT `fk_cartitem_cart` FOREIGN KEY (`cart_id`) REFERENCES `cart` (`cart_id`) ON DELETE CASCADE,
  CONSTRAINT `fk_cartitem_food` FOREIGN KEY (`food_id`) REFERENCES `food_items` (`food_id`) ON DELETE RESTRICT,
  CONSTRAINT `chk_cart_quantity` CHECK ((`quantity` > 0))
) ENGINE=InnoDB AUTO_INCREMENT=5 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `categories`
--

DROP TABLE IF EXISTS `categories`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `categories` (
  `category_id` int NOT NULL AUTO_INCREMENT,
  `category_name` varchar(50) NOT NULL,
  `description` varchar(255) DEFAULT NULL,
  PRIMARY KEY (`category_id`),
  UNIQUE KEY `category_name` (`category_name`)
) ENGINE=InnoDB AUTO_INCREMENT=4 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `cooking_stations`
--

DROP TABLE IF EXISTS `cooking_stations`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `cooking_stations` (
  `station_id` int NOT NULL AUTO_INCREMENT,
  `station_name` varchar(100) NOT NULL,
  `category_id` int NOT NULL,
  `capacity` int NOT NULL DEFAULT '1',
  `station_status` enum('AVAILABLE','BUSY','OFFLINE') NOT NULL DEFAULT 'AVAILABLE',
  `available_from` datetime(3) DEFAULT NULL,
  PRIMARY KEY (`station_id`),
  UNIQUE KEY `station_name` (`station_name`),
  KEY `fk_station_category` (`category_id`),
  CONSTRAINT `fk_station_category` FOREIGN KEY (`category_id`) REFERENCES `categories` (`category_id`) ON DELETE RESTRICT,
  CONSTRAINT `chk_station_capacity` CHECK ((`capacity` > 0))
) ENGINE=InnoDB AUTO_INCREMENT=4 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Temporary view structure for view `daily_sales_dashboard`
--

DROP TABLE IF EXISTS `daily_sales_dashboard`;
/*!50001 DROP VIEW IF EXISTS `daily_sales_dashboard`*/;
SET @saved_cs_client     = @@character_set_client;
/*!50503 SET character_set_client = utf8mb4 */;
/*!50001 CREATE VIEW `daily_sales_dashboard` AS SELECT 
 1 AS `sales_date`,
 1 AS `completed_orders`,
 1 AS `total_sales`,
 1 AS `average_order_value`,
 1 AS `highest_order_value`,
 1 AS `lowest_order_value`*/;
SET character_set_client = @saved_cs_client;

--
-- Table structure for table `food_items`
--

DROP TABLE IF EXISTS `food_items`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `food_items` (
  `food_id` bigint NOT NULL AUTO_INCREMENT,
  `category_id` int NOT NULL,
  `food_name` varchar(100) NOT NULL,
  `description` varchar(255) DEFAULT NULL,
  `price` decimal(10,2) NOT NULL,
  `preparation_time_seconds` int NOT NULL DEFAULT '0',
  `image_url` varchar(500) DEFAULT NULL,
  `is_available` tinyint(1) NOT NULL DEFAULT '1',
  `created_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`food_id`),
  UNIQUE KEY `category_id` (`category_id`,`food_name`),
  CONSTRAINT `fk_food_category` FOREIGN KEY (`category_id`) REFERENCES `categories` (`category_id`) ON DELETE RESTRICT,
  CONSTRAINT `chk_preparation_time` CHECK ((`preparation_time_seconds` >= 0)),
  CONSTRAINT `chk_price` CHECK ((`price` > 0))
) ENGINE=InnoDB AUTO_INCREMENT=19 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `inventory`
--

DROP TABLE IF EXISTS `inventory`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `inventory` (
  `food_id` bigint NOT NULL,
  `stock_quantity` int NOT NULL DEFAULT '0',
  `reserved_quantity` int NOT NULL DEFAULT '0',
  `available_quantity` int GENERATED ALWAYS AS ((`stock_quantity` - `reserved_quantity`)) STORED,
  `low_stock_threshold` int NOT NULL DEFAULT '5',
  `version` bigint NOT NULL DEFAULT '0',
  `last_updated` timestamp NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`food_id`),
  CONSTRAINT `fk_inventory_food` FOREIGN KEY (`food_id`) REFERENCES `food_items` (`food_id`) ON DELETE RESTRICT,
  CONSTRAINT `chk_available` CHECK ((`reserved_quantity` <= `stock_quantity`)),
  CONSTRAINT `chk_reserved` CHECK ((`reserved_quantity` >= 0)),
  CONSTRAINT `chk_stock` CHECK ((`stock_quantity` >= 0)),
  CONSTRAINT `chk_threshold` CHECK ((`low_stock_threshold` >= 0))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Temporary view structure for view `live_order_queue`
--

DROP TABLE IF EXISTS `live_order_queue`;
/*!50001 DROP VIEW IF EXISTS `live_order_queue`*/;
SET @saved_cs_client     = @@character_set_client;
/*!50503 SET character_set_client = utf8mb4 */;
/*!50001 CREATE VIEW `live_order_queue` AS SELECT 
 1 AS `queue_position`,
 1 AS `order_id`,
 1 AS `full_name`,
 1 AS `token`,
 1 AS `total_amount`,
 1 AS `order_status`,
 1 AS `confirmed_at`,
 1 AS `estimated_ready_at`*/;
SET character_set_client = @saved_cs_client;

--
-- Temporary view structure for view `low_stock_alert`
--

DROP TABLE IF EXISTS `low_stock_alert`;
/*!50001 DROP VIEW IF EXISTS `low_stock_alert`*/;
SET @saved_cs_client     = @@character_set_client;
/*!50503 SET character_set_client = utf8mb4 */;
/*!50001 CREATE VIEW `low_stock_alert` AS SELECT 
 1 AS `food_id`,
 1 AS `food_name`,
 1 AS `available_quantity`,
 1 AS `low_stock_threshold`*/;
SET character_set_client = @saved_cs_client;

--
-- Table structure for table `notifications`
--

DROP TABLE IF EXISTS `notifications`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `notifications` (
  `notification_id` bigint NOT NULL AUTO_INCREMENT,
  `user_id` bigint NOT NULL,
  `order_id` bigint NOT NULL,
  `notification_type` enum('PAYMENT_PENDING','PAYMENT_SUCCESS','PROCESSING','PICKUP_REMINDER','ORDER_READY','ORDER_CANCELLED','ORDER_EXPIRED','ORDER_COMPLETED') NOT NULL,
  `message` varchar(500) NOT NULL,
  `is_read` tinyint(1) NOT NULL DEFAULT '0',
  `created_at` datetime(3) DEFAULT CURRENT_TIMESTAMP(3),
  PRIMARY KEY (`notification_id`),
  UNIQUE KEY `order_id` (`order_id`,`notification_type`),
  KEY `idx_user_notification` (`user_id`,`is_read`,`created_at`),
  CONSTRAINT `fk_notification_order` FOREIGN KEY (`order_id`) REFERENCES `orders` (`order_id`) ON DELETE RESTRICT,
  CONSTRAINT `fk_notification_user` FOREIGN KEY (`user_id`) REFERENCES `users` (`user_id`) ON DELETE RESTRICT
) ENGINE=InnoDB AUTO_INCREMENT=2 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `order_items`
--

DROP TABLE IF EXISTS `order_items`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `order_items` (
  `order_item_id` bigint NOT NULL AUTO_INCREMENT,
  `order_id` bigint NOT NULL,
  `food_id` bigint NOT NULL,
  `quantity` int NOT NULL,
  `unit_price` decimal(10,2) NOT NULL,
  `preparation_time_seconds` int NOT NULL,
  `subtotal` decimal(12,2) GENERATED ALWAYS AS ((`quantity` * `unit_price`)) STORED,
  PRIMARY KEY (`order_item_id`),
  UNIQUE KEY `order_id` (`order_id`,`food_id`),
  KEY `fk_orderitem_food` (`food_id`),
  CONSTRAINT `fk_orderitem_food` FOREIGN KEY (`food_id`) REFERENCES `food_items` (`food_id`) ON DELETE RESTRICT,
  CONSTRAINT `fk_orderitem_order` FOREIGN KEY (`order_id`) REFERENCES `orders` (`order_id`) ON DELETE RESTRICT,
  CONSTRAINT `chk_item_prep_time` CHECK ((`preparation_time_seconds` >= 0)),
  CONSTRAINT `chk_order_quantity` CHECK ((`quantity` > 0)),
  CONSTRAINT `chk_unit_price` CHECK ((`unit_price` > 0))
) ENGINE=InnoDB AUTO_INCREMENT=10 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `order_status_history`
--

DROP TABLE IF EXISTS `order_status_history`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `order_status_history` (
  `history_id` bigint NOT NULL AUTO_INCREMENT,
  `order_id` bigint NOT NULL,
  `previous_status` varchar(30) DEFAULT NULL,
  `new_status` varchar(30) NOT NULL,
  `changed_by` bigint DEFAULT NULL,
  `changed_at` datetime(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  PRIMARY KEY (`history_id`),
  KEY `fk_history_user` (`changed_by`),
  KEY `idx_order_history` (`order_id`,`changed_at`),
  CONSTRAINT `fk_history_order` FOREIGN KEY (`order_id`) REFERENCES `orders` (`order_id`) ON DELETE RESTRICT,
  CONSTRAINT `fk_history_user` FOREIGN KEY (`changed_by`) REFERENCES `users` (`user_id`) ON DELETE RESTRICT
) ENGINE=InnoDB AUTO_INCREMENT=4 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `orders`
--

DROP TABLE IF EXISTS `orders`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `orders` (
  `order_id` bigint NOT NULL AUTO_INCREMENT,
  `user_id` bigint NOT NULL,
  `total_amount` decimal(12,2) NOT NULL,
  `order_status` enum('PENDING_CONFIRMATION','PAYMENT_PENDING','CASH_APPROVAL_PENDING','PLACED','PROCESSING','READY','COMPLETED','CANCELLED','EXPIRED') NOT NULL DEFAULT 'PENDING_CONFIRMATION',
  `created_at` datetime(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  `expires_at` datetime(3) NOT NULL DEFAULT ((now(3) + interval 25 second)),
  `confirmed_at` datetime(3) DEFAULT NULL,
  `processing_at` datetime(3) DEFAULT NULL,
  `estimated_ready_at` datetime(3) DEFAULT NULL,
  `ready_at` datetime(3) DEFAULT NULL,
  `completed_at` datetime(3) DEFAULT NULL,
  `cancelled_at` datetime(3) DEFAULT NULL,
  `cancellation_reason` varchar(255) DEFAULT NULL,
  PRIMARY KEY (`order_id`),
  KEY `idx_user_orders` (`user_id`,`created_at`),
  KEY `idx_order_expiry` (`order_status`,`expires_at`),
  KEY `idx_order_queue` (`order_status`,`confirmed_at`,`order_id`),
  CONSTRAINT `fk_order_user` FOREIGN KEY (`user_id`) REFERENCES `users` (`user_id`) ON DELETE RESTRICT,
  CONSTRAINT `chk_order_amount` CHECK ((`total_amount` > 0))
) ENGINE=InnoDB AUTO_INCREMENT=4 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = cp850 */ ;
/*!50003 SET character_set_results = cp850 */ ;
/*!50003 SET collation_connection  = cp850_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=CURRENT_USER*/ /*!50003 TRIGGER `track_order_status` AFTER UPDATE ON `orders` FOR EACH ROW BEGIN

    IF OLD.order_status <> NEW.order_status THEN

        INSERT INTO order_status_history
        (
            order_id,
            previous_status,
            new_status
        )
        VALUES
        (
            NEW.order_id,
            OLD.order_status,
            NEW.order_status
        );

    END IF;

END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = cp850 */ ;
/*!50003 SET character_set_results = cp850 */ ;
/*!50003 SET collation_connection  = cp850_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=CURRENT_USER*/ /*!50003 TRIGGER `generate_order_notification` AFTER UPDATE ON `orders` FOR EACH ROW BEGIN
    DECLARE v_type VARCHAR(40);
    DECLARE v_message VARCHAR(500);

    IF OLD.order_status <> NEW.order_status THEN

        CASE NEW.order_status

            WHEN 'CASH_APPROVAL_PENDING' THEN
                SET v_type = 'PAYMENT_PENDING';
                SET v_message =
                    'Please pay cash within 60 seconds';

            WHEN 'PLACED' THEN
                SET v_type = 'PAYMENT_SUCCESS';
                SET v_message =
                    'Payment successful. Order placed';

            WHEN 'PROCESSING' THEN
                SET v_type = 'PROCESSING';
                SET v_message =
                    'Your food is being prepared';

            WHEN 'READY' THEN
                SET v_type = 'ORDER_READY';
                SET v_message =
                    'Your food is ready. Please collect it';

            WHEN 'EXPIRED' THEN
                SET v_type = 'ORDER_EXPIRED';
                SET v_message =
                    'Your order has expired';

            WHEN 'CANCELLED' THEN
                SET v_type = 'ORDER_CANCELLED';
                SET v_message =
                    'Your order has been cancelled';

            WHEN 'COMPLETED' THEN
                SET v_type = 'ORDER_COMPLETED';
                SET v_message =
                    'Order completed successfully';

            ELSE
                SET v_type = NULL;

        END CASE;

        IF v_type IS NOT NULL THEN

            INSERT INTO notifications
            (user_id, order_id, notification_type, message)
            VALUES
            (NEW.user_id, NEW.order_id, v_type, v_message)
            ON DUPLICATE KEY UPDATE
                message = v_message;

        END IF;

    END IF;

END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;

--
-- Temporary view structure for view `payment_analytics`
--

DROP TABLE IF EXISTS `payment_analytics`;
/*!50001 DROP VIEW IF EXISTS `payment_analytics`*/;
SET @saved_cs_client     = @@character_set_client;
/*!50503 SET character_set_client = utf8mb4 */;
/*!50001 CREATE VIEW `payment_analytics` AS SELECT 
 1 AS `payment_date`,
 1 AS `payment_method`,
 1 AS `successful_payments`,
 1 AS `total_amount`*/;
SET character_set_client = @saved_cs_client;

--
-- Table structure for table `payments`
--

DROP TABLE IF EXISTS `payments`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `payments` (
  `payment_id` bigint NOT NULL AUTO_INCREMENT,
  `order_id` bigint NOT NULL,
  `payment_method` enum('CASH','UPI') NOT NULL,
  `payment_status` enum('PENDING','SUCCESS','FAILED','REFUND_PENDING','REFUNDED') NOT NULL DEFAULT 'PENDING',
  `amount` decimal(12,2) NOT NULL,
  `transaction_reference` varchar(150) DEFAULT NULL,
  `verified_by` bigint DEFAULT NULL,
  `created_at` datetime(3) DEFAULT CURRENT_TIMESTAMP(3),
  `paid_at` datetime(3) DEFAULT NULL,
  `verified_at` datetime(3) DEFAULT NULL,
  PRIMARY KEY (`payment_id`),
  UNIQUE KEY `transaction_reference` (`transaction_reference`),
  KEY `fk_payment_admin` (`verified_by`),
  KEY `idx_payment_order` (`order_id`),
  KEY `idx_payment_status` (`payment_status`,`created_at`),
  CONSTRAINT `fk_payment_admin` FOREIGN KEY (`verified_by`) REFERENCES `users` (`user_id`) ON DELETE RESTRICT,
  CONSTRAINT `fk_payment_order` FOREIGN KEY (`order_id`) REFERENCES `orders` (`order_id`) ON DELETE RESTRICT,
  CONSTRAINT `chk_payment_amount` CHECK ((`amount` > 0))
) ENGINE=InnoDB AUTO_INCREMENT=2 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Temporary view structure for view `peak_order_hours`
--

DROP TABLE IF EXISTS `peak_order_hours`;
/*!50001 DROP VIEW IF EXISTS `peak_order_hours`*/;
SET @saved_cs_client     = @@character_set_client;
/*!50503 SET character_set_client = utf8mb4 */;
/*!50001 CREATE VIEW `peak_order_hours` AS SELECT 
 1 AS `order_hour`,
 1 AS `total_orders`*/;
SET character_set_client = @saved_cs_client;

--
-- Table structure for table `preparation_tasks`
--

DROP TABLE IF EXISTS `preparation_tasks`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `preparation_tasks` (
  `task_id` bigint NOT NULL AUTO_INCREMENT,
  `order_item_id` bigint NOT NULL,
  `station_id` int NOT NULL,
  `quantity` int NOT NULL,
  `preparation_time_seconds` int NOT NULL,
  `task_status` enum('QUEUED','COOKING','READY','CANCELLED') NOT NULL DEFAULT 'QUEUED',
  `queued_at` datetime(3) DEFAULT CURRENT_TIMESTAMP(3),
  `started_at` datetime(3) DEFAULT NULL,
  `estimated_finish_at` datetime(3) DEFAULT NULL,
  `completed_at` datetime(3) DEFAULT NULL,
  PRIMARY KEY (`task_id`),
  UNIQUE KEY `uq_task_order_item` (`order_item_id`),
  KEY `idx_station_tasks` (`station_id`,`task_status`,`queued_at`,`task_id`),
  CONSTRAINT `fk_task_order_item` FOREIGN KEY (`order_item_id`) REFERENCES `order_items` (`order_item_id`) ON DELETE RESTRICT,
  CONSTRAINT `fk_task_station` FOREIGN KEY (`station_id`) REFERENCES `cooking_stations` (`station_id`) ON DELETE RESTRICT,
  CONSTRAINT `chk_task_quantity` CHECK ((`quantity` > 0)),
  CONSTRAINT `chk_task_time` CHECK ((`preparation_time_seconds` >= 0))
) ENGINE=InnoDB AUTO_INCREMENT=4 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Temporary view structure for view `station_waiting_time`
--

DROP TABLE IF EXISTS `station_waiting_time`;
/*!50001 DROP VIEW IF EXISTS `station_waiting_time`*/;
SET @saved_cs_client     = @@character_set_client;
/*!50503 SET character_set_client = utf8mb4 */;
/*!50001 CREATE VIEW `station_waiting_time` AS SELECT 
 1 AS `task_id`,
 1 AS `order_id`,
 1 AS `station_id`,
 1 AS `station_name`,
 1 AS `task_status`,
 1 AS `waiting_seconds`*/;
SET character_set_client = @saved_cs_client;

--
-- Table structure for table `stock_reservations`
--

DROP TABLE IF EXISTS `stock_reservations`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `stock_reservations` (
  `reservation_id` bigint NOT NULL AUTO_INCREMENT,
  `order_id` bigint NOT NULL,
  `food_id` bigint NOT NULL,
  `quantity` int NOT NULL,
  `reservation_status` enum('RESERVED','CONFIRMED','RELEASED','EXPIRED') NOT NULL DEFAULT 'RESERVED',
  `reserved_at` datetime(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  `expires_at` datetime(3) NOT NULL,
  `released_at` datetime(3) DEFAULT NULL,
  PRIMARY KEY (`reservation_id`),
  UNIQUE KEY `order_id` (`order_id`,`food_id`),
  KEY `idx_reservation_expiry` (`reservation_status`,`expires_at`),
  CONSTRAINT `fk_reservation_item` FOREIGN KEY (`order_id`, `food_id`) REFERENCES `order_items` (`order_id`, `food_id`) ON DELETE RESTRICT,
  CONSTRAINT `chk_reservation_quantity` CHECK ((`quantity` > 0))
) ENGINE=InnoDB AUTO_INCREMENT=10 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `token_counters`
--

DROP TABLE IF EXISTS `token_counters`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `token_counters` (
  `token_date` date NOT NULL,
  `last_token_number` int NOT NULL DEFAULT '0',
  PRIMARY KEY (`token_date`),
  CONSTRAINT `chk_token_counter` CHECK ((`last_token_number` >= 0))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `tokens`
--

DROP TABLE IF EXISTS `tokens`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `tokens` (
  `token_id` bigint NOT NULL AUTO_INCREMENT,
  `order_id` bigint NOT NULL,
  `token_number` int NOT NULL,
  `token_date` date NOT NULL,
  `generated_at` datetime(3) DEFAULT CURRENT_TIMESTAMP(3),
  `collected_at` datetime(3) DEFAULT NULL,
  PRIMARY KEY (`token_id`),
  UNIQUE KEY `order_id` (`order_id`),
  UNIQUE KEY `uq_daily_token` (`token_date`,`token_number`),
  CONSTRAINT `fk_token_order` FOREIGN KEY (`order_id`) REFERENCES `orders` (`order_id`) ON DELETE RESTRICT,
  CONSTRAINT `chk_token_number` CHECK ((`token_number` > 0))
) ENGINE=InnoDB AUTO_INCREMENT=2 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Temporary view structure for view `top_selling_food`
--

DROP TABLE IF EXISTS `top_selling_food`;
/*!50001 DROP VIEW IF EXISTS `top_selling_food`*/;
SET @saved_cs_client     = @@character_set_client;
/*!50503 SET character_set_client = utf8mb4 */;
/*!50001 CREATE VIEW `top_selling_food` AS SELECT 
 1 AS `food_id`,
 1 AS `food_name`,
 1 AS `total_quantity_sold`,
 1 AS `total_sales`*/;
SET character_set_client = @saved_cs_client;

--
-- Table structure for table `users`
--

DROP TABLE IF EXISTS `users`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `users` (
  `user_id` bigint NOT NULL AUTO_INCREMENT,
  `register_number` varchar(20) DEFAULT NULL,
  `full_name` varchar(100) NOT NULL,
  `email` varchar(100) NOT NULL,
  `phone` varchar(15) DEFAULT NULL,
  `password_hash` varchar(255) NOT NULL,
  `department` varchar(50) DEFAULT NULL,
  `role` enum('STUDENT','ADMIN') NOT NULL DEFAULT 'STUDENT',
  `is_active` tinyint(1) NOT NULL DEFAULT '1',
  `created_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`user_id`),
  UNIQUE KEY `email` (`email`),
  UNIQUE KEY `register_number` (`register_number`),
  UNIQUE KEY `phone` (`phone`)
) ENGINE=InnoDB AUTO_INCREMENT=3 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping events for database 'queuebite'
--
/*!50106 SET @save_time_zone= @@TIME_ZONE */ ;
/*!50106 DROP EVENT IF EXISTS `auto_expire_cash_payments` */;
DELIMITER ;;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;;
/*!50003 SET character_set_client  = cp850 */ ;;
/*!50003 SET character_set_results = cp850 */ ;;
/*!50003 SET collation_connection  = cp850_general_ci */ ;;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;;
/*!50003 SET @saved_time_zone      = @@time_zone */ ;;
/*!50003 SET time_zone             = 'SYSTEM' */ ;;
/*!50106 CREATE*/ /*!50117 DEFINER=CURRENT_USER*/ /*!50106 EVENT `auto_expire_cash_payments` ON SCHEDULE EVERY 1 SECOND STARTS '2026-12-18 13:33:22' ON COMPLETION NOT PRESERVE ENABLE DO BEGIN
    DECLARE v_order_id BIGINT;
    DECLARE v_count INT DEFAULT 0;

    cash_loop: LOOP

        SET v_order_id = (
            SELECT order_id
            FROM orders
            WHERE order_status = 'CASH_APPROVAL_PENDING'
            AND expires_at <= CURRENT_TIMESTAMP(3)
            ORDER BY expires_at, order_id
            LIMIT 1
        );

        IF v_order_id IS NULL OR v_count >= 100 THEN
            LEAVE cash_loop;
        END IF;

        CALL expire_cash_payment(v_order_id);

        SET v_count = v_count + 1;

    END LOOP;

END */ ;;
/*!50003 SET time_zone             = @saved_time_zone */ ;;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;;
/*!50003 SET character_set_client  = @saved_cs_client */ ;;
/*!50003 SET character_set_results = @saved_cs_results */ ;;
/*!50003 SET collation_connection  = @saved_col_connection */ ;;
/*!50106 DROP EVENT IF EXISTS `auto_expire_orders` */;;
DELIMITER ;;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;;
/*!50003 SET character_set_client  = cp850 */ ;;
/*!50003 SET character_set_results = cp850 */ ;;
/*!50003 SET collation_connection  = cp850_general_ci */ ;;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;;
/*!50003 SET @saved_time_zone      = @@time_zone */ ;;
/*!50003 SET time_zone             = 'SYSTEM' */ ;;
/*!50106 CREATE*/ /*!50117 DEFINER=CURRENT_USER*/ /*!50106 EVENT `auto_expire_orders` ON SCHEDULE EVERY 1 SECOND STARTS '2026-12-18 13:12:32' ON COMPLETION NOT PRESERVE ENABLE DO BEGIN
    DECLARE v_order_id BIGINT;
    DECLARE v_count INT DEFAULT 0;

    expire_loop: LOOP

        SET v_order_id = (
            SELECT order_id
            FROM orders
            WHERE order_status = 'PENDING_CONFIRMATION'
            AND expires_at <= CURRENT_TIMESTAMP(3)
            ORDER BY expires_at, order_id
            LIMIT 1
        );

        IF v_order_id IS NULL OR v_count >= 100 THEN
            LEAVE expire_loop;
        END IF;

        CALL expire_order(v_order_id);

        SET v_count = v_count + 1;

    END LOOP;
END */ ;;
/*!50003 SET time_zone             = @saved_time_zone */ ;;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;;
/*!50003 SET character_set_client  = @saved_cs_client */ ;;
/*!50003 SET character_set_results = @saved_cs_results */ ;;
/*!50003 SET collation_connection  = @saved_col_connection */ ;;
/*!50106 DROP EVENT IF EXISTS `pickup_reminder_event` */;;
DELIMITER ;;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;;
/*!50003 SET character_set_client  = cp850 */ ;;
/*!50003 SET character_set_results = cp850 */ ;;
/*!50003 SET collation_connection  = cp850_general_ci */ ;;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;;
/*!50003 SET @saved_time_zone      = @@time_zone */ ;;
/*!50003 SET time_zone             = 'SYSTEM' */ ;;
/*!50106 CREATE*/ /*!50117 DEFINER=CURRENT_USER*/ /*!50106 EVENT `pickup_reminder_event` ON SCHEDULE EVERY 5 SECOND STARTS '2026-12-18 13:59:23' ON COMPLETION NOT PRESERVE ENABLE DO INSERT INTO notifications
(user_id, order_id, notification_type, message)

SELECT
    o.user_id,
    o.order_id,
    'PICKUP_REMINDER',
    'Your order is expected within 2 minutes 30 seconds'

FROM orders o

WHERE o.order_status = 'PROCESSING'

AND o.estimated_ready_at > CURRENT_TIMESTAMP(3)

AND o.estimated_ready_at <=
    CURRENT_TIMESTAMP(3) + INTERVAL 150 SECOND

AND NOT EXISTS (
    SELECT 1
    FROM notifications n
    WHERE n.order_id = o.order_id
    AND n.notification_type = 'PICKUP_REMINDER'
) */ ;;
/*!50003 SET time_zone             = @saved_time_zone */ ;;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;;
/*!50003 SET character_set_client  = @saved_cs_client */ ;;
/*!50003 SET character_set_results = @saved_cs_results */ ;;
/*!50003 SET collation_connection  = @saved_col_connection */ ;;
DELIMITER ;
/*!50106 SET TIME_ZONE= @save_time_zone */ ;

--
-- Dumping routines for database 'queuebite'
--
/*!50003 DROP PROCEDURE IF EXISTS `approve_cash_payment` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = cp850 */ ;
/*!50003 SET character_set_results = cp850 */ ;
/*!50003 SET collation_connection  = cp850_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=CURRENT_USER PROCEDURE `approve_cash_payment`(
    IN p_order_id BIGINT,
    IN p_admin_id BIGINT
)
BEGIN
    DECLARE v_count INT;
    DECLARE v_total DECIMAL(12,2);

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;

    IF NOT EXISTS (
        SELECT 1 FROM users
        WHERE user_id = p_admin_id
        AND role = 'ADMIN'
        AND is_active = TRUE
    ) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Invalid admin';
    END IF;

    UPDATE orders
    SET order_status = 'PLACED',
        confirmed_at = CURRENT_TIMESTAMP(3)
    WHERE order_id = p_order_id
    AND order_status = 'CASH_APPROVAL_PENDING'
    AND expires_at > CURRENT_TIMESTAMP(3);

    IF ROW_COUNT() = 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Invalid or expired order';
    END IF;

    SELECT total_amount INTO v_total
    FROM orders
    WHERE order_id = p_order_id;

    UPDATE payments
    SET payment_status = 'SUCCESS',
        verified_by = p_admin_id,
        paid_at = CURRENT_TIMESTAMP(3),
        verified_at = CURRENT_TIMESTAMP(3)
    WHERE order_id = p_order_id
    AND payment_method = 'CASH'
    AND payment_status = 'PENDING'
    AND amount = v_total;

    IF ROW_COUNT() <> 1 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Invalid payment request';
    END IF;

    SELECT COUNT(*) INTO v_count
    FROM order_items
    WHERE order_id = p_order_id;

    IF v_count = 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'No order items found';
    END IF;

    UPDATE inventory i
    JOIN stock_reservations s
        ON i.food_id = s.food_id
    JOIN order_items oi
        ON oi.order_id = s.order_id
        AND oi.food_id = s.food_id
    SET i.stock_quantity =
            i.stock_quantity - s.quantity,
        i.reserved_quantity =
            i.reserved_quantity - s.quantity,
        i.version = i.version + 1
    WHERE s.order_id = p_order_id
    AND s.reservation_status = 'RESERVED'
    AND s.quantity = oi.quantity
    AND i.reserved_quantity >= s.quantity;

    IF ROW_COUNT() <> v_count THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Inventory confirmation failed';
    END IF;

    UPDATE stock_reservations
    SET reservation_status = 'CONFIRMED'
    WHERE order_id = p_order_id
    AND reservation_status = 'RESERVED';

    CALL generate_token(p_order_id);

    COMMIT;

    SELECT order_id, token_number, token_date
    FROM tokens
    WHERE order_id = p_order_id;

END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `complete_order` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = cp850 */ ;
/*!50003 SET character_set_results = cp850 */ ;
/*!50003 SET collation_connection  = cp850_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=CURRENT_USER PROCEDURE `complete_order`(
    IN p_token_number INT,
    IN p_token_date DATE,
    IN p_admin_id BIGINT
)
BEGIN
    DECLARE v_order_id BIGINT;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;

    IF NOT EXISTS (
        SELECT 1 FROM users
        WHERE user_id = p_admin_id
        AND role = 'ADMIN'
        AND is_active = TRUE
    ) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Invalid admin';
    END IF;

    SELECT t.order_id
    INTO v_order_id
    FROM tokens t
    JOIN orders o
        ON t.order_id = o.order_id
    WHERE t.token_number = p_token_number
    AND t.token_date = p_token_date
    AND t.collected_at IS NULL
    AND o.order_status = 'READY'
    FOR UPDATE;

    IF v_order_id IS NULL THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT =
        'Invalid token, already collected or food not ready';
    END IF;

    UPDATE orders
    SET order_status = 'COMPLETED',
        completed_at = CURRENT_TIMESTAMP(3)
    WHERE order_id = v_order_id;

    UPDATE tokens
    SET collected_at = CURRENT_TIMESTAMP(3)
    WHERE order_id = v_order_id;

    COMMIT;

    SELECT v_order_id AS order_id,
           'Food collected successfully' AS message;

END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `expire_cash_payment` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = cp850 */ ;
/*!50003 SET character_set_results = cp850 */ ;
/*!50003 SET collation_connection  = cp850_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=CURRENT_USER PROCEDURE `expire_cash_payment`(
    IN p_order_id BIGINT
)
BEGIN
    DECLARE v_count INT;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;

    UPDATE orders
    SET order_status = 'EXPIRED',
        cancelled_at = CURRENT_TIMESTAMP(3),
        cancellation_reason = 'Cash payment timeout'
    WHERE order_id = p_order_id
    AND order_status = 'CASH_APPROVAL_PENDING'
    AND expires_at <= CURRENT_TIMESTAMP(3);

    IF ROW_COUNT() = 1 THEN

        UPDATE payments
        SET payment_status = 'FAILED'
        WHERE order_id = p_order_id
        AND payment_method = 'CASH'
        AND payment_status = 'PENDING';

        SELECT COUNT(*) INTO v_count
        FROM stock_reservations
        WHERE order_id = p_order_id
        AND reservation_status = 'RESERVED';

        UPDATE inventory i
        JOIN stock_reservations s
        ON i.food_id = s.food_id
        SET i.reserved_quantity =
            i.reserved_quantity - s.quantity,
            i.version = i.version + 1
        WHERE s.order_id = p_order_id
        AND s.reservation_status = 'RESERVED';

        IF ROW_COUNT() <> v_count THEN
            SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Stock release failed';
        END IF;

        UPDATE stock_reservations
        SET reservation_status = 'EXPIRED',
            released_at = CURRENT_TIMESTAMP(3)
        WHERE order_id = p_order_id
        AND reservation_status = 'RESERVED';

    END IF;

    COMMIT;

END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `expire_order` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = cp850 */ ;
/*!50003 SET character_set_results = cp850 */ ;
/*!50003 SET collation_connection  = cp850_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=CURRENT_USER PROCEDURE `expire_order`(IN p_order_id BIGINT)
BEGIN
    DECLARE v_count INT;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;

    UPDATE orders
    SET order_status = 'EXPIRED',
        cancelled_at = CURRENT_TIMESTAMP(3),
        cancellation_reason = 'Checkout timeout'
    WHERE order_id = p_order_id
    AND order_status = 'PENDING_CONFIRMATION'
    AND expires_at <= CURRENT_TIMESTAMP(3);

    IF ROW_COUNT() = 1 THEN

        SELECT COUNT(*) INTO v_count
        FROM stock_reservations
        WHERE order_id = p_order_id
        AND reservation_status = 'RESERVED';

        UPDATE inventory i
        JOIN stock_reservations s
        ON i.food_id = s.food_id
        SET i.reserved_quantity =
            i.reserved_quantity - s.quantity,
            i.version = i.version + 1
        WHERE s.order_id = p_order_id
        AND s.reservation_status = 'RESERVED';

        IF ROW_COUNT() <> v_count THEN
            SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Stock release failed';
        END IF;

        UPDATE stock_reservations
        SET reservation_status = 'EXPIRED',
            released_at = CURRENT_TIMESTAMP(3)
        WHERE order_id = p_order_id
        AND reservation_status = 'RESERVED';

    END IF;

    COMMIT;

END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `generate_token` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = cp850 */ ;
/*!50003 SET character_set_results = cp850 */ ;
/*!50003 SET collation_connection  = cp850_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=CURRENT_USER PROCEDURE `generate_token`(
    IN p_order_id BIGINT
)
BEGIN
    DECLARE v_token INT;
    DECLARE v_date DATE;

    SET v_date = DATE(UTC_TIMESTAMP()
                      + INTERVAL 330 MINUTE);

    INSERT INTO token_counters
    (token_date, last_token_number)
    VALUES (v_date, 1)
    ON DUPLICATE KEY UPDATE
    last_token_number = last_token_number + 1;

    SELECT last_token_number
    INTO v_token
    FROM token_counters
    WHERE token_date = v_date
    FOR UPDATE;

    INSERT INTO tokens
    (order_id, token_number, token_date)
    VALUES
    (p_order_id, v_token, v_date);

END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `mark_task_ready` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = cp850 */ ;
/*!50003 SET character_set_results = cp850 */ ;
/*!50003 SET collation_connection  = cp850_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=CURRENT_USER PROCEDURE `mark_task_ready`(
    IN p_task_id BIGINT
)
BEGIN
    DECLARE v_order_id BIGINT;
    DECLARE v_station_id INT;
    DECLARE v_pending INT;
    DECLARE v_status VARCHAR(30);

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;

    SELECT oi.order_id, pt.station_id
    INTO v_order_id, v_station_id
    FROM preparation_tasks pt
    JOIN order_items oi
        ON pt.order_item_id = oi.order_item_id
    JOIN orders o
        ON oi.order_id = o.order_id
    WHERE pt.task_id = p_task_id
    AND pt.task_status = 'COOKING'
    AND o.order_status = 'PROCESSING'
    FOR UPDATE;

    IF v_order_id IS NULL THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Invalid task or cooking not started';
    END IF;

    UPDATE preparation_tasks
    SET task_status = 'READY',
        completed_at = CURRENT_TIMESTAMP(3)
    WHERE task_id = p_task_id;

    UPDATE cooking_stations
    SET station_status = 'AVAILABLE',
        available_from = CURRENT_TIMESTAMP(3)
    WHERE station_id = v_station_id
    AND station_status = 'BUSY';

    SELECT COUNT(*) INTO v_pending
    FROM order_items oi
    LEFT JOIN preparation_tasks pt
        ON oi.order_item_id = pt.order_item_id
    WHERE oi.order_id = v_order_id
    AND (
        pt.task_id IS NULL
        OR pt.task_status <> 'READY'
    );

    IF v_pending = 0 THEN

        UPDATE orders
        SET order_status = 'READY',
            ready_at = CURRENT_TIMESTAMP(3)
        WHERE order_id = v_order_id;

    END IF;

    COMMIT;

    SELECT v_order_id AS order_id,
           v_pending AS remaining_tasks;

END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `request_cash_payment` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = cp850 */ ;
/*!50003 SET character_set_results = cp850 */ ;
/*!50003 SET collation_connection  = cp850_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=CURRENT_USER PROCEDURE `request_cash_payment`(
    IN p_order_id BIGINT
)
BEGIN
    DECLARE v_amount DECIMAL(12,2);
    DECLARE v_expiry DATETIME(3);

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;

    SET v_expiry = CURRENT_TIMESTAMP(3)
                   + INTERVAL 60 SECOND;

    UPDATE orders
    SET order_status = 'CASH_APPROVAL_PENDING',
        expires_at = v_expiry
    WHERE order_id = p_order_id
    AND order_status = 'PENDING_CONFIRMATION'
    AND expires_at > CURRENT_TIMESTAMP(3);

    IF ROW_COUNT() = 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Invalid or expired order';
    END IF;

    SELECT total_amount INTO v_amount
    FROM orders
    WHERE order_id = p_order_id;

    UPDATE stock_reservations
    SET expires_at = v_expiry
    WHERE order_id = p_order_id
    AND reservation_status = 'RESERVED';

    IF ROW_COUNT() = 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'No active reservation';
    END IF;

    INSERT INTO payments
    (order_id, payment_method, payment_status, amount)
    VALUES
    (p_order_id, 'CASH', 'PENDING', v_amount);

    COMMIT;

END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `start_cooking` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = cp850 */ ;
/*!50003 SET character_set_results = cp850 */ ;
/*!50003 SET collation_connection  = cp850_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=CURRENT_USER PROCEDURE `start_cooking`(
    IN p_station_id INT
)
BEGIN
    DECLARE v_task_id BIGINT;
    DECLARE v_order_id BIGINT;
    DECLARE v_seconds INT;
    DECLARE v_finish DATETIME(3);
    DECLARE v_station_status VARCHAR(20);

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;

    SELECT station_status
    INTO v_station_status
    FROM cooking_stations
    WHERE station_id = p_station_id
    FOR UPDATE;

    IF v_station_status IS NULL
       OR v_station_status <> 'AVAILABLE' THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Station unavailable';
    END IF;

    SELECT
        pt.task_id,
        oi.order_id,
        pt.preparation_time_seconds * pt.quantity
    INTO
        v_task_id,
        v_order_id,
        v_seconds
    FROM preparation_tasks pt
    JOIN order_items oi
        ON pt.order_item_id = oi.order_item_id
    JOIN orders o
        ON oi.order_id = o.order_id
    WHERE pt.station_id = p_station_id
    AND pt.task_status = 'QUEUED'
    AND o.order_status IN ('PLACED','PROCESSING')
    ORDER BY o.confirmed_at, o.order_id, pt.task_id
    LIMIT 1
    FOR UPDATE;

    IF v_task_id IS NULL THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'No pending tasks';
    END IF;

    SET v_finish = TIMESTAMPADD(
        SECOND,
        v_seconds,
        CURRENT_TIMESTAMP(3)
    );

    UPDATE preparation_tasks
    SET task_status = 'COOKING',
        started_at = CURRENT_TIMESTAMP(3),
        estimated_finish_at = v_finish
    WHERE task_id = v_task_id;

    UPDATE cooking_stations
    SET station_status = 'BUSY',
        available_from = v_finish
    WHERE station_id = p_station_id;

    UPDATE orders
    SET order_status = 'PROCESSING',
        processing_at = COALESCE(
            processing_at,
            CURRENT_TIMESTAMP(3)
        )
    WHERE order_id = v_order_id;

    COMMIT;

    SELECT v_order_id AS order_id,
           v_task_id AS task_id,
           v_finish AS estimated_finish_time;

END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `test_checkout` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = cp850 */ ;
/*!50003 SET character_set_results = cp850 */ ;
/*!50003 SET collation_connection  = cp850_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=CURRENT_USER PROCEDURE `test_checkout`(IN p_cart_id BIGINT)
BEGIN
    DECLARE v_order_id BIGINT;
    DECLARE v_user_id BIGINT;
    DECLARE v_total DECIMAL(12,2);
    DECLARE v_count INT;
    DECLARE v_expiry DATETIME(3);

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;

    SELECT user_id INTO v_user_id
    FROM cart
    WHERE cart_id = p_cart_id
    FOR UPDATE;

    SELECT COUNT(*), SUM(c.quantity * f.price)
    INTO v_count, v_total
    FROM cart_items c
    JOIN food_items f
    ON c.food_id = f.food_id
    WHERE c.cart_id = p_cart_id;

    IF v_count = 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Cart is empty';
    END IF;

    SET v_expiry = CURRENT_TIMESTAMP(3)
                   + INTERVAL 25 SECOND;

    INSERT INTO orders
    (user_id, total_amount, expires_at)
    VALUES
    (v_user_id, v_total, v_expiry);

    SET v_order_id = LAST_INSERT_ID();

    INSERT INTO order_items
    (order_id, food_id, quantity,
     unit_price, preparation_time_seconds)
    SELECT
        v_order_id,
        c.food_id,
        c.quantity,
        f.price,
        f.preparation_time_seconds
    FROM cart_items c
    JOIN food_items f
    ON c.food_id = f.food_id
    WHERE c.cart_id = p_cart_id;

    UPDATE inventory i
    JOIN order_items oi
    ON i.food_id = oi.food_id
    JOIN food_items f
    ON i.food_id = f.food_id
    SET i.reserved_quantity =
        i.reserved_quantity + oi.quantity,
        i.version = i.version + 1
    WHERE oi.order_id = v_order_id
    AND i.available_quantity >= oi.quantity
    AND f.is_available = TRUE;

    IF ROW_COUNT() <> v_count THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Insufficient stock or unavailable food';
    END IF;

    INSERT INTO stock_reservations
    (order_id, food_id, quantity, expires_at)
    SELECT order_id, food_id, quantity, v_expiry
    FROM order_items
    WHERE order_id = v_order_id;

    COMMIT;

    SELECT v_order_id AS order_id,
           v_total AS total_amount,
           v_expiry AS expires_at;

END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;

--
-- Final view structure for view `admin_dashboard`
--

/*!50001 DROP VIEW IF EXISTS `admin_dashboard`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = cp850 */;
/*!50001 SET character_set_results     = cp850 */;
/*!50001 SET collation_connection      = cp850_general_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=CURRENT_USER SQL SECURITY DEFINER */
/*!50001 VIEW `admin_dashboard` AS select count(0) AS `total_orders`,count((case when (`orders`.`order_status` = 'COMPLETED') then 1 end)) AS `completed_orders`,count((case when (`orders`.`order_status` = 'PLACED') then 1 end)) AS `queued_orders`,count((case when (`orders`.`order_status` = 'PROCESSING') then 1 end)) AS `processing_orders`,count((case when (`orders`.`order_status` = 'READY') then 1 end)) AS `ready_orders`,count((case when (`orders`.`order_status` = 'EXPIRED') then 1 end)) AS `expired_orders`,count((case when (`orders`.`order_status` = 'CANCELLED') then 1 end)) AS `cancelled_orders`,coalesce(sum((case when (`orders`.`order_status` = 'COMPLETED') then `orders`.`total_amount` else 0 end)),0) AS `total_completed_sales` from `orders` */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;

--
-- Final view structure for view `average_waiting_time`
--

/*!50001 DROP VIEW IF EXISTS `average_waiting_time`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = cp850 */;
/*!50001 SET character_set_results     = cp850 */;
/*!50001 SET collation_connection      = cp850_general_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=CURRENT_USER SQL SECURITY DEFINER */
/*!50001 VIEW `average_waiting_time` AS select cast(`orders`.`confirmed_at` as date) AS `order_date`,count(0) AS `total_orders`,round((avg(timestampdiff(SECOND,`orders`.`confirmed_at`,`orders`.`ready_at`)) / 60),2) AS `average_waiting_minutes` from `orders` where ((`orders`.`confirmed_at` is not null) and (`orders`.`ready_at` is not null)) group by cast(`orders`.`confirmed_at` as date) */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;

--
-- Final view structure for view `daily_sales_dashboard`
--

/*!50001 DROP VIEW IF EXISTS `daily_sales_dashboard`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = cp850 */;
/*!50001 SET character_set_results     = cp850 */;
/*!50001 SET collation_connection      = cp850_general_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=CURRENT_USER SQL SECURITY DEFINER */
/*!50001 VIEW `daily_sales_dashboard` AS select cast(`orders`.`completed_at` as date) AS `sales_date`,count(0) AS `completed_orders`,sum(`orders`.`total_amount`) AS `total_sales`,round(avg(`orders`.`total_amount`),2) AS `average_order_value`,max(`orders`.`total_amount`) AS `highest_order_value`,min(`orders`.`total_amount`) AS `lowest_order_value` from `orders` where (`orders`.`order_status` = 'COMPLETED') group by cast(`orders`.`completed_at` as date) */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;

--
-- Final view structure for view `live_order_queue`
--

/*!50001 DROP VIEW IF EXISTS `live_order_queue`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = cp850 */;
/*!50001 SET character_set_results     = cp850 */;
/*!50001 SET collation_connection      = cp850_general_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=CURRENT_USER SQL SECURITY DEFINER */
/*!50001 VIEW `live_order_queue` AS select row_number() OVER (ORDER BY `o`.`confirmed_at`,`o`.`order_id` )  AS `queue_position`,`o`.`order_id` AS `order_id`,`u`.`full_name` AS `full_name`,concat('T',lpad(`t`.`token_number`,greatest(3,char_length(`t`.`token_number`)),'0')) AS `token`,`o`.`total_amount` AS `total_amount`,`o`.`order_status` AS `order_status`,`o`.`confirmed_at` AS `confirmed_at`,`o`.`estimated_ready_at` AS `estimated_ready_at` from ((`orders` `o` join `users` `u` on((`o`.`user_id` = `u`.`user_id`))) join `tokens` `t` on((`o`.`order_id` = `t`.`order_id`))) where (`o`.`order_status` in ('PLACED','PROCESSING')) */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;

--
-- Final view structure for view `low_stock_alert`
--

/*!50001 DROP VIEW IF EXISTS `low_stock_alert`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = cp850 */;
/*!50001 SET character_set_results     = cp850 */;
/*!50001 SET collation_connection      = cp850_general_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=CURRENT_USER SQL SECURITY DEFINER */
/*!50001 VIEW `low_stock_alert` AS select `f`.`food_id` AS `food_id`,`f`.`food_name` AS `food_name`,`i`.`available_quantity` AS `available_quantity`,`i`.`low_stock_threshold` AS `low_stock_threshold` from (`inventory` `i` join `food_items` `f` on((`i`.`food_id` = `f`.`food_id`))) where (`i`.`available_quantity` <= `i`.`low_stock_threshold`) */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;

--
-- Final view structure for view `payment_analytics`
--

/*!50001 DROP VIEW IF EXISTS `payment_analytics`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = cp850 */;
/*!50001 SET character_set_results     = cp850 */;
/*!50001 SET collation_connection      = cp850_general_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=CURRENT_USER SQL SECURITY DEFINER */
/*!50001 VIEW `payment_analytics` AS select cast(`payments`.`paid_at` as date) AS `payment_date`,`payments`.`payment_method` AS `payment_method`,count(0) AS `successful_payments`,sum(`payments`.`amount`) AS `total_amount` from `payments` where (`payments`.`payment_status` = 'SUCCESS') group by cast(`payments`.`paid_at` as date),`payments`.`payment_method` */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;

--
-- Final view structure for view `peak_order_hours`
--

/*!50001 DROP VIEW IF EXISTS `peak_order_hours`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = cp850 */;
/*!50001 SET character_set_results     = cp850 */;
/*!50001 SET collation_connection      = cp850_general_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=CURRENT_USER SQL SECURITY DEFINER */
/*!50001 VIEW `peak_order_hours` AS select hour(`orders`.`confirmed_at`) AS `order_hour`,count(0) AS `total_orders` from `orders` where (`orders`.`confirmed_at` is not null) group by hour(`orders`.`confirmed_at`) */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;

--
-- Final view structure for view `station_waiting_time`
--

/*!50001 DROP VIEW IF EXISTS `station_waiting_time`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = cp850 */;
/*!50001 SET character_set_results     = cp850 */;
/*!50001 SET collation_connection      = cp850_general_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=CURRENT_USER SQL SECURITY DEFINER */
/*!50001 VIEW `station_waiting_time` AS select `pt`.`task_id` AS `task_id`,`oi`.`order_id` AS `order_id`,`pt`.`station_id` AS `station_id`,`cs`.`station_name` AS `station_name`,`pt`.`task_status` AS `task_status`,sum((case when (`pt`.`task_status` = 'COOKING') then greatest(timestampdiff(SECOND,now(),`pt`.`estimated_finish_at`),0) else (`pt`.`preparation_time_seconds` * `pt`.`quantity`) end)) OVER (PARTITION BY `pt`.`station_id` ORDER BY (case when (`pt`.`task_status` = 'COOKING') then 0 else 1 end),`o`.`confirmed_at`,`o`.`order_id`,`pt`.`task_id` ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW)  AS `waiting_seconds` from (((`preparation_tasks` `pt` join `order_items` `oi` on((`pt`.`order_item_id` = `oi`.`order_item_id`))) join `orders` `o` on((`oi`.`order_id` = `o`.`order_id`))) join `cooking_stations` `cs` on((`pt`.`station_id` = `cs`.`station_id`))) where (`pt`.`task_status` in ('QUEUED','COOKING')) */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;

--
-- Final view structure for view `top_selling_food`
--

/*!50001 DROP VIEW IF EXISTS `top_selling_food`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = cp850 */;
/*!50001 SET character_set_results     = cp850 */;
/*!50001 SET collation_connection      = cp850_general_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=CURRENT_USER SQL SECURITY DEFINER */
/*!50001 VIEW `top_selling_food` AS select `f`.`food_id` AS `food_id`,`f`.`food_name` AS `food_name`,sum(`oi`.`quantity`) AS `total_quantity_sold`,sum(`oi`.`subtotal`) AS `total_sales` from ((`order_items` `oi` join `food_items` `f` on((`oi`.`food_id` = `f`.`food_id`))) join `orders` `o` on((`oi`.`order_id` = `o`.`order_id`))) where (`o`.`order_status` = 'COMPLETED') group by `f`.`food_id`,`f`.`food_name` */;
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

-- Dump completed on 2026-12-18 14:11:29

mysqldump: Deprecated program name. It will be removed in a future release, use '/usr/bin/mariadb-dump' instead
/*M!999999\- enable the sandbox mode */ 
-- MariaDB dump 10.19-12.3.2-MariaDB, for Linux (x86_64)
--
-- Host: localhost    Database: bodega_valenur
-- ------------------------------------------------------
-- Server version	10.4.34-MariaDB-1:10.4.34+maria~ubu2004

/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;
/*!40103 SET @OLD_TIME_ZONE=@@TIME_ZONE */;
/*!40103 SET TIME_ZONE='+00:00' */;
/*!40014 SET @OLD_UNIQUE_CHECKS=@@UNIQUE_CHECKS, UNIQUE_CHECKS=0 */;
/*!40014 SET @OLD_FOREIGN_KEY_CHECKS=@@FOREIGN_KEY_CHECKS, FOREIGN_KEY_CHECKS=0 */;
/*!40101 SET @OLD_SQL_MODE=@@SQL_MODE, SQL_MODE='NO_AUTO_VALUE_ON_ZERO' */;
/*M!100616 SET @OLD_NOTE_VERBOSITY=@@NOTE_VERBOSITY, NOTE_VERBOSITY=0 */;

--
-- Table structure for table `tb_categories`
--

DROP TABLE IF EXISTS `tb_categories`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `tb_categories` (
  `id_category` int(11) NOT NULL AUTO_INCREMENT,
  `category_name` varchar(100) NOT NULL,
  `is_active` tinyint(1) NOT NULL DEFAULT 1,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  PRIMARY KEY (`id_category`),
  UNIQUE KEY `category_name` (`category_name`)
) ENGINE=InnoDB AUTO_INCREMENT=7 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_spanish_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `tb_categories`
--

SET @OLD_AUTOCOMMIT=@@AUTOCOMMIT, @@AUTOCOMMIT=0;
LOCK TABLES `tb_categories` WRITE;
/*!40000 ALTER TABLE `tb_categories` DISABLE KEYS */;
INSERT INTO `tb_categories` VALUES
(1,'Depilación Estética',1,'2024-12-30 19:15:08','2024-12-30 19:15:08'),
(2,'Cuidado de Manos',1,'2024-12-30 19:15:08','2026-08-02 18:37:53'),
(3,'Cuidado Facial',1,'2024-12-30 19:15:08','2024-12-30 19:15:08'),
(4,'Terapias de Relajación',1,'2024-12-30 19:15:08','2024-12-30 19:15:08'),
(5,'Postre',1,'2026-08-02 02:42:05','2026-08-02 02:44:20'),
(6,'Cuidado Capilar',1,'2026-08-26 03:37:57','2026-08-26 03:37:57');
/*!40000 ALTER TABLE `tb_categories` ENABLE KEYS */;
UNLOCK TABLES;
COMMIT;
SET AUTOCOMMIT=@OLD_AUTOCOMMIT;

--
-- Table structure for table `tb_departments`
--

DROP TABLE IF EXISTS `tb_departments`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `tb_departments` (
  `id_dept` int(11) NOT NULL AUTO_INCREMENT,
  `department_name` varchar(100) NOT NULL,
  `is_active` tinyint(1) NOT NULL DEFAULT 1,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  PRIMARY KEY (`id_dept`),
  UNIQUE KEY `department_name` (`department_name`)
) ENGINE=InnoDB AUTO_INCREMENT=49 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_spanish_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `tb_departments`
--

SET @OLD_AUTOCOMMIT=@@AUTOCOMMIT, @@AUTOCOMMIT=0;
LOCK TABLES `tb_departments` WRITE;
/*!40000 ALTER TABLE `tb_departments` DISABLE KEYS */;
INSERT INTO `tb_departments` VALUES
(1,'Administración',1,'2024-12-30 19:15:09','2024-12-30 19:15:09'),
(2,'Recepción',1,'2024-12-30 19:15:09','2024-12-30 19:15:09'),
(3,'Spa y Terapias',1,'2024-12-30 19:15:09','2024-12-30 19:15:09'),
(48,'Clientes Externos',1,'2026-08-29 01:16:23','2026-08-29 01:16:23');
/*!40000 ALTER TABLE `tb_departments` ENABLE KEYS */;
UNLOCK TABLES;
COMMIT;
SET AUTOCOMMIT=@OLD_AUTOCOMMIT;

--
-- Table structure for table `tb_order_products`
--

DROP TABLE IF EXISTS `tb_order_products`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `tb_order_products` (
  `id_order_products` int(11) NOT NULL AUTO_INCREMENT,
  `order_id` int(11) NOT NULL,
  `product_id` int(11) NOT NULL,
  `requested_quantity` int(11) NOT NULL,
  `approved_quantity` int(11) NOT NULL,
  `delivered_quantity` int(11) NOT NULL DEFAULT 0,
  `line_status` varchar(30) NOT NULL DEFAULT 'Confirmado',
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  PRIMARY KEY (`id_order_products`),
  KEY `order_id` (`order_id`),
  KEY `product_id` (`product_id`),
  CONSTRAINT `tb_order_products_ibfk_1` FOREIGN KEY (`order_id`) REFERENCES `tb_orders` (`id_order`) ON DELETE CASCADE,
  CONSTRAINT `tb_order_products_ibfk_2` FOREIGN KEY (`product_id`) REFERENCES `tb_products` (`id_prod`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=26 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_spanish_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `tb_order_products`
--

SET @OLD_AUTOCOMMIT=@@AUTOCOMMIT, @@AUTOCOMMIT=0;
LOCK TABLES `tb_order_products` WRITE;
/*!40000 ALTER TABLE `tb_order_products` DISABLE KEYS */;
INSERT INTO `tb_order_products` VALUES
(2,1,1,1,0,0,'Confirmado','2026-08-29 03:14:06','2026-08-29 03:14:06'),
(3,1,3,4,0,0,'Confirmado','2026-08-29 03:14:06','2026-08-29 03:14:06'),
(4,2,2,3,2,0,'Confirmado','2026-08-29 03:41:22','2026-08-29 04:40:46'),
(5,2,1,3,2,0,'Confirmado','2026-08-29 03:41:22','2026-08-29 04:40:46'),
(6,3,1,2,2,0,'Confirmado','2026-08-29 23:20:50','2026-08-29 23:55:47'),
(7,3,3,2,0,0,'Confirmado','2026-08-29 23:20:50','2026-08-29 23:20:50');
/*!40000 ALTER TABLE `tb_order_products` ENABLE KEYS */;
UNLOCK TABLES;
COMMIT;
SET AUTOCOMMIT=@OLD_AUTOCOMMIT;

--
-- Table structure for table `tb_order_status`
--

DROP TABLE IF EXISTS `tb_order_status`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `tb_order_status` (
  `id_status` int(11) NOT NULL AUTO_INCREMENT,
  `status_name` varchar(50) NOT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  PRIMARY KEY (`id_status`),
  UNIQUE KEY `status_name` (`status_name`)
) ENGINE=InnoDB AUTO_INCREMENT=7 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_spanish_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `tb_order_status`
--

SET @OLD_AUTOCOMMIT=@@AUTOCOMMIT, @@AUTOCOMMIT=0;
LOCK TABLES `tb_order_status` WRITE;
/*!40000 ALTER TABLE `tb_order_status` DISABLE KEYS */;
INSERT INTO `tb_order_status` VALUES
(1,'Solicitada','2024-12-30 19:15:09','2024-12-30 19:15:09'),
(2,'Aprobada','2024-12-30 19:15:09','2024-12-30 19:15:09'),
(3,'Rechazada','2024-12-30 19:15:09','2024-12-30 19:15:09'),
(4,'Entregada','2024-12-30 19:15:09','2024-12-30 19:15:09'),
(5,'Cancelada','2024-12-30 19:15:09','2024-12-30 19:15:09'),
(6,'En confirmación','2026-08-30 00:46:31','2026-08-30 00:46:31');
/*!40000 ALTER TABLE `tb_order_status` ENABLE KEYS */;
UNLOCK TABLES;
COMMIT;
SET AUTOCOMMIT=@OLD_AUTOCOMMIT;

--
-- Table structure for table `tb_order_status_history`
--

DROP TABLE IF EXISTS `tb_order_status_history`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `tb_order_status_history` (
  `id_status_history` int(11) NOT NULL AUTO_INCREMENT,
  `order_id` int(11) NOT NULL,
  `status_id` varchar(50) NOT NULL,
  `changed_by` int(11) NOT NULL,
  `description` text DEFAULT NULL,
  `changed_at` timestamp NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id_status_history`),
  KEY `order_id` (`order_id`),
  KEY `changed_by` (`changed_by`),
  CONSTRAINT `tb_order_status_history_ibfk_1` FOREIGN KEY (`order_id`) REFERENCES `tb_orders` (`id_order`),
  CONSTRAINT `tb_order_status_history_ibfk_2` FOREIGN KEY (`changed_by`) REFERENCES `tb_users` (`id_user`)
) ENGINE=InnoDB AUTO_INCREMENT=23 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_spanish_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `tb_order_status_history`
--

SET @OLD_AUTOCOMMIT=@@AUTOCOMMIT, @@AUTOCOMMIT=0;
LOCK TABLES `tb_order_status_history` WRITE;
/*!40000 ALTER TABLE `tb_order_status_history` DISABLE KEYS */;
INSERT INTO `tb_order_status_history` VALUES
(1,2,'Aprobada',2,NULL,'2026-08-29 04:40:46'),
(2,1,'Rechazada',2,'No hay stock','2026-08-29 04:44:46'),
(3,3,'Aprobada',2,NULL,'2026-08-29 23:55:47');
/*!40000 ALTER TABLE `tb_order_status_history` ENABLE KEYS */;
UNLOCK TABLES;
COMMIT;
SET AUTOCOMMIT=@OLD_AUTOCOMMIT;

--
-- Table structure for table `tb_orders`
--

DROP TABLE IF EXISTS `tb_orders`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `tb_orders` (
  `id_order` int(11) NOT NULL AUTO_INCREMENT,
  `created_by` int(11) NOT NULL,
  `department_id` int(11) NOT NULL,
  `order_status_id` int(11) NOT NULL,
  `approved_by` int(11) DEFAULT NULL,
  `delivered_by` int(11) DEFAULT NULL,
  `cancelled_by` int(11) DEFAULT NULL,
  `description` varchar(255) DEFAULT NULL,
  `is_active` tinyint(1) DEFAULT 1,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  PRIMARY KEY (`id_order`),
  KEY `created_by` (`created_by`),
  KEY `department_id` (`department_id`),
  KEY `order_status_id` (`order_status_id`),
  KEY `approved_by` (`approved_by`),
  KEY `delivered_by` (`delivered_by`),
  KEY `cancelled_by` (`cancelled_by`),
  CONSTRAINT `tb_orders_ibfk_1` FOREIGN KEY (`created_by`) REFERENCES `tb_users` (`id_user`) ON DELETE CASCADE,
  CONSTRAINT `tb_orders_ibfk_2` FOREIGN KEY (`department_id`) REFERENCES `tb_departments` (`id_dept`) ON DELETE CASCADE,
  CONSTRAINT `tb_orders_ibfk_3` FOREIGN KEY (`order_status_id`) REFERENCES `tb_order_status` (`id_status`) ON DELETE CASCADE,
  CONSTRAINT `tb_orders_ibfk_4` FOREIGN KEY (`approved_by`) REFERENCES `tb_users` (`id_user`) ON DELETE SET NULL,
  CONSTRAINT `tb_orders_ibfk_5` FOREIGN KEY (`delivered_by`) REFERENCES `tb_users` (`id_user`) ON DELETE SET NULL,
  CONSTRAINT `tb_orders_ibfk_6` FOREIGN KEY (`cancelled_by`) REFERENCES `tb_users` (`id_user`) ON DELETE SET NULL
) ENGINE=InnoDB AUTO_INCREMENT=22 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_spanish_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `tb_orders`
--

SET @OLD_AUTOCOMMIT=@@AUTOCOMMIT, @@AUTOCOMMIT=0;
LOCK TABLES `tb_orders` WRITE;
/*!40000 ALTER TABLE `tb_orders` DISABLE KEYS */;
INSERT INTO `tb_orders` VALUES
(1,8,48,3,NULL,NULL,2,'No hay stock',1,'2026-08-29 03:14:06','2026-08-29 04:44:46'),
(2,8,48,2,2,NULL,NULL,NULL,1,'2026-08-29 03:41:22','2026-08-29 04:40:46'),
(3,8,48,2,2,NULL,NULL,'puedo una hora mas tarde y no quedan cuchuflis',1,'2026-08-29 23:20:50','2026-08-29 23:55:47');
/*!40000 ALTER TABLE `tb_orders` ENABLE KEYS */;
UNLOCK TABLES;
COMMIT;
SET AUTOCOMMIT=@OLD_AUTOCOMMIT;

--
-- Table structure for table `tb_permissions`
--

DROP TABLE IF EXISTS `tb_permissions`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `tb_permissions` (
  `id_permission` int(11) NOT NULL AUTO_INCREMENT,
  `permission_name` varchar(100) NOT NULL,
  `description` varchar(255) DEFAULT NULL,
  `is_active` tinyint(1) DEFAULT 1,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  PRIMARY KEY (`id_permission`),
  UNIQUE KEY `permission_name` (`permission_name`)
) ENGINE=InnoDB AUTO_INCREMENT=28 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_spanish_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `tb_permissions`
--

SET @OLD_AUTOCOMMIT=@@AUTOCOMMIT, @@AUTOCOMMIT=0;
LOCK TABLES `tb_permissions` WRITE;
/*!40000 ALTER TABLE `tb_permissions` DISABLE KEYS */;
INSERT INTO `tb_permissions` VALUES
(1,'product:view','Ver productos',1,'2024-12-30 19:15:09','2024-12-30 19:15:09'),
(2,'product:create','Crear un producto',1,'2024-12-30 19:15:09','2024-12-30 19:15:09'),
(3,'product:delete','Eliminar un producto',1,'2024-12-30 19:15:09','2024-12-30 19:15:09'),
(4,'product:update','Actualizar un producto',1,'2024-12-30 19:15:09','2024-12-30 19:15:09'),
(5,'category:view','Ver categorías',1,'2024-12-30 19:15:09','2024-12-30 19:15:09'),
(6,'category:create','Crear una categoría',1,'2024-12-30 19:15:09','2024-12-30 19:15:09'),
(7,'category:delete','Eliminar una categoría',1,'2024-12-30 19:15:09','2024-12-30 19:15:09'),
(8,'category:update','Actualizar una categoría',1,'2024-12-30 19:15:09','2024-12-30 19:15:09'),
(9,'unit:view','Ver unidades',1,'2024-12-30 19:15:09','2024-12-30 19:15:09'),
(10,'unit:create','Crear una unidad',1,'2024-12-30 19:15:09','2024-12-30 19:15:09'),
(11,'unit:delete','Eliminar una unidad',1,'2024-12-30 19:15:09','2024-12-30 19:15:09'),
(12,'unit:update','Actualizar una unidad',1,'2024-12-30 19:15:09','2024-12-30 19:15:09'),
(13,'order:view','Ver órdenes',1,'2024-12-30 19:15:09','2024-12-30 19:15:09'),
(14,'order:create','Crear una orden',1,'2024-12-30 19:15:09','2024-12-30 19:15:09'),
(15,'order:update','Actualizar una orden',1,'2024-12-30 19:15:09','2024-12-30 19:15:09'),
(16,'order:delete','Eliminar una orden',1,'2024-12-30 19:15:09','2024-12-30 19:15:09'),
(17,'order:approve','Aprobar una orden',1,'2024-12-30 19:15:09','2024-12-30 19:15:09'),
(18,'order:confirm','Confirmar una orden',1,'2024-12-30 19:15:09','2024-12-30 19:15:09'),
(19,'department:view','Ver departamentos',1,'2024-12-30 19:15:09','2024-12-30 19:15:09'),
(20,'department:create','Crear un departamento',1,'2024-12-30 19:15:09','2024-12-30 19:15:09'),
(21,'department:update','Actualizar un departamento',1,'2024-12-30 19:15:09','2024-12-30 19:15:09'),
(22,'department:delete','Eliminar un departamento',1,'2024-12-30 19:15:09','2024-12-30 19:15:09'),
(23,'user:view','Ver Usuario',1,'2024-12-30 19:15:09','2024-12-30 19:15:09'),
(24,'user:create','Crear un Usuario',1,'2024-12-30 19:15:09','2024-12-30 19:15:09'),
(25,'user:update','Actualizar un Usuario',1,'2024-12-30 19:15:09','2024-12-30 19:15:09'),
(26,'user:delete','Eliminar un Usuario',1,'2024-12-30 19:15:09','2024-12-30 19:15:09'),
(27,'schedule:manage','Gestionar agenda y disponibilidad de servicios',1,'2026-08-29 22:50:19','2026-08-29 22:50:19');
/*!40000 ALTER TABLE `tb_permissions` ENABLE KEYS */;
UNLOCK TABLES;
COMMIT;
SET AUTOCOMMIT=@OLD_AUTOCOMMIT;

--
-- Table structure for table `tb_products`
--

DROP TABLE IF EXISTS `tb_products`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `tb_products` (
  `id_prod` int(11) NOT NULL AUTO_INCREMENT,
  `prod_name` varchar(150) NOT NULL,
  `category_id` int(11) NOT NULL,
  `unit_id` int(11) NOT NULL,
  `stock` int(11) NOT NULL DEFAULT 0,
  `description` varchar(255) DEFAULT NULL,
  `image_url` varchar(255) DEFAULT NULL,
  `is_active` tinyint(1) NOT NULL DEFAULT 1,
  `allows_booking` tinyint(1) NOT NULL DEFAULT 0,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  PRIMARY KEY (`id_prod`),
  KEY `category_id` (`category_id`),
  KEY `unit_id` (`unit_id`),
  CONSTRAINT `tb_products_ibfk_1` FOREIGN KEY (`category_id`) REFERENCES `tb_categories` (`id_category`) ON DELETE CASCADE,
  CONSTRAINT `tb_products_ibfk_2` FOREIGN KEY (`unit_id`) REFERENCES `tb_units` (`id_unit`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=4 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_spanish_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `tb_products`
--

SET @OLD_AUTOCOMMIT=@@AUTOCOMMIT, @@AUTOCOMMIT=0;
LOCK TABLES `tb_products` WRITE;
/*!40000 ALTER TABLE `tb_products` DISABLE KEYS */;
INSERT INTO `tb_products` VALUES
(1,'Limpieza Carbón Activado',3,2,4,'Limpieza profesional Carbón Activado Premium','https://res.cloudinary.com/de4tn2fde/image/upload/v1787529557/replit/lvaguvqg4obluhi8ibzs.jpg',1,1,'2026-08-23 23:59:01','2026-09-04 18:09:25'),
(2,'Aplicado de Acondicionador de Bambú',6,2,1,'Disfruta de los beneficios del bambú en tu cabello','https://res.cloudinary.com/de4tn2fde/image/upload/v1787715645/replit/kx40abihrsgf7hnttsd6.jpg',1,0,'2026-08-26 03:40:27','2026-08-29 23:53:53'),
(3,'Cuchuflis Manjar',5,6,0,'Rico rico','https://res.cloudinary.com/de4tn2fde/image/upload/v1787715848/replit/fsxbk6tlw3fdcq9qovj7.jpg',1,0,'2026-08-26 03:43:50','2026-08-26 03:43:50');
/*!40000 ALTER TABLE `tb_products` ENABLE KEYS */;
UNLOCK TABLES;
COMMIT;
SET AUTOCOMMIT=@OLD_AUTOCOMMIT;

--
-- Table structure for table `tb_role_permissions`
--

DROP TABLE IF EXISTS `tb_role_permissions`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `tb_role_permissions` (
  `id_role_permission` int(11) NOT NULL AUTO_INCREMENT,
  `role_id` int(11) NOT NULL,
  `permission_id` int(11) NOT NULL,
  `is_active` tinyint(1) DEFAULT 1,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  PRIMARY KEY (`id_role_permission`),
  UNIQUE KEY `role_id` (`role_id`,`permission_id`),
  KEY `role_id_2` (`role_id`),
  KEY `permission_id` (`permission_id`),
  CONSTRAINT `tb_role_permissions_ibfk_1` FOREIGN KEY (`role_id`) REFERENCES `tb_roles` (`id_role`) ON DELETE CASCADE,
  CONSTRAINT `tb_role_permissions_ibfk_2` FOREIGN KEY (`permission_id`) REFERENCES `tb_permissions` (`id_permission`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=113 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_spanish_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `tb_role_permissions`
--

SET @OLD_AUTOCOMMIT=@@AUTOCOMMIT, @@AUTOCOMMIT=0;
LOCK TABLES `tb_role_permissions` WRITE;
/*!40000 ALTER TABLE `tb_role_permissions` DISABLE KEYS */;
INSERT INTO `tb_role_permissions` VALUES
(1,1,24,1,'2024-12-30 19:15:09','2024-12-30 19:15:09'),
(2,1,26,1,'2024-12-30 19:15:09','2024-12-30 19:15:09'),
(3,1,25,1,'2024-12-30 19:15:09','2024-12-30 19:15:09'),
(4,1,23,1,'2024-12-30 19:15:09','2024-12-30 19:15:09'),
(8,1,2,1,'2024-12-30 19:15:09','2024-12-30 19:15:09'),
(9,1,3,1,'2024-12-30 19:15:09','2024-12-30 19:15:09'),
(10,1,4,1,'2024-12-30 19:15:09','2024-12-30 19:15:09'),
(11,1,1,1,'2024-12-30 19:15:09','2026-08-29 04:01:53'),
(15,1,6,1,'2024-12-30 19:15:09','2024-12-30 19:15:09'),
(16,1,7,1,'2024-12-30 19:15:09','2024-12-30 19:15:09'),
(17,1,8,1,'2024-12-30 19:15:09','2024-12-30 19:15:09'),
(18,1,5,1,'2024-12-30 19:15:09','2024-12-30 19:15:09'),
(22,1,10,1,'2024-12-30 19:15:09','2024-12-30 19:15:09'),
(23,1,11,1,'2024-12-30 19:15:09','2024-12-30 19:15:09'),
(24,1,12,1,'2024-12-30 19:15:09','2024-12-30 19:15:09'),
(25,1,9,1,'2024-12-30 19:15:09','2024-12-30 19:15:09'),
(29,1,14,1,'2024-12-30 19:15:09','2024-12-30 19:15:09'),
(30,1,16,1,'2024-12-30 19:15:09','2024-12-30 19:15:09'),
(31,1,15,1,'2024-12-30 19:15:09','2024-12-30 19:15:09'),
(32,1,13,1,'2024-12-30 19:15:09','2024-12-30 19:15:09'),
(36,1,20,1,'2024-12-30 19:15:09','2024-12-30 19:15:09'),
(37,1,22,1,'2024-12-30 19:15:09','2024-12-30 19:15:09'),
(38,1,21,1,'2024-12-30 19:15:09','2024-12-30 19:15:09'),
(39,1,19,1,'2024-12-30 19:15:09','2024-12-30 19:15:09'),
(43,2,25,1,'2024-12-30 19:15:09','2024-12-30 19:15:09'),
(44,2,23,1,'2024-12-30 19:15:09','2024-12-30 19:15:09'),
(46,2,2,1,'2024-12-30 19:15:09','2024-12-30 19:15:09'),
(47,2,3,1,'2024-12-30 19:15:09','2024-12-30 19:15:09'),
(48,2,4,1,'2024-12-30 19:15:09','2024-12-30 19:15:09'),
(49,2,1,1,'2024-12-30 19:15:09','2024-12-30 19:15:09'),
(53,2,6,1,'2024-12-30 19:15:09','2024-12-30 19:15:09'),
(54,2,7,1,'2024-12-30 19:15:09','2024-12-30 19:15:09'),
(55,2,8,1,'2024-12-30 19:15:09','2024-12-30 19:15:09'),
(56,2,5,1,'2024-12-30 19:15:09','2024-12-30 19:15:09'),
(60,2,10,1,'2024-12-30 19:15:09','2024-12-30 19:15:09'),
(61,2,11,1,'2024-12-30 19:15:09','2024-12-30 19:15:09'),
(62,2,12,1,'2024-12-30 19:15:09','2024-12-30 19:15:09'),
(63,2,9,1,'2024-12-30 19:15:09','2024-12-30 19:15:09'),
(67,2,18,1,'2024-12-30 19:15:09','2024-12-30 19:15:09'),
(68,2,14,1,'2024-12-30 19:15:09','2024-12-30 19:15:09'),
(69,2,15,1,'2024-12-30 19:15:09','2024-12-30 19:15:09'),
(70,2,13,1,'2024-12-30 19:15:09','2024-12-30 19:15:09'),
(74,2,19,1,'2024-12-30 19:15:09','2024-12-30 19:15:09'),
(75,3,25,1,'2024-12-30 19:15:09','2024-12-30 19:15:09'),
(76,3,23,1,'2024-12-30 19:15:09','2024-12-30 19:15:09'),
(78,3,1,1,'2024-12-30 19:15:09','2024-12-30 19:15:09'),
(79,3,5,1,'2024-12-30 19:15:09','2024-12-30 19:15:09'),
(80,3,9,1,'2024-12-30 19:15:09','2024-12-30 19:15:09'),
(81,3,14,1,'2024-12-30 19:15:09','2024-12-30 19:15:09'),
(82,3,15,1,'2024-12-30 19:15:09','2024-12-30 19:15:09'),
(83,3,13,1,'2024-12-30 19:15:09','2024-12-30 19:15:09'),
(84,3,19,1,'2024-12-30 19:15:09','2024-12-30 19:15:09'),
(85,4,25,1,'2024-12-30 19:15:09','2024-12-30 19:15:09'),
(86,4,23,1,'2024-12-30 19:15:09','2024-12-30 19:15:09'),
(88,4,1,1,'2024-12-30 19:15:09','2024-12-30 19:15:09'),
(89,4,5,1,'2024-12-30 19:15:09','2024-12-30 19:15:09'),
(90,4,9,1,'2024-12-30 19:15:09','2024-12-30 19:15:09'),
(91,4,17,1,'2024-12-30 19:15:09','2024-12-30 19:15:09'),
(92,4,14,1,'2024-12-30 19:15:09','2024-12-30 19:15:09'),
(93,4,15,1,'2024-12-30 19:15:09','2024-12-30 19:15:09'),
(94,4,13,1,'2024-12-30 19:15:09','2024-12-30 19:15:09'),
(98,4,19,1,'2024-12-30 19:15:09','2024-12-30 19:15:09'),
(104,5,14,1,'2026-08-29 00:55:55','2026-08-29 00:55:55'),
(105,5,1,1,'2026-08-29 00:56:28','2026-08-29 00:57:24'),
(107,5,13,1,'2026-08-29 00:57:39','2026-08-29 00:57:39'),
(108,5,15,1,'2026-08-29 00:57:40','2026-08-29 00:57:40'),
(109,5,25,1,'2026-08-29 00:57:45','2026-08-29 04:28:36'),
(112,1,27,1,'2026-08-29 22:50:19','2026-08-29 22:50:19');
/*!40000 ALTER TABLE `tb_role_permissions` ENABLE KEYS */;
UNLOCK TABLES;
COMMIT;
SET AUTOCOMMIT=@OLD_AUTOCOMMIT;

--
-- Table structure for table `tb_roles`
--

DROP TABLE IF EXISTS `tb_roles`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `tb_roles` (
  `id_role` int(11) NOT NULL AUTO_INCREMENT,
  `role_name` varchar(50) NOT NULL,
  `is_active` tinyint(1) DEFAULT 1,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  PRIMARY KEY (`id_role`),
  UNIQUE KEY `role_name` (`role_name`)
) ENGINE=InnoDB AUTO_INCREMENT=6 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_spanish_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `tb_roles`
--

SET @OLD_AUTOCOMMIT=@@AUTOCOMMIT, @@AUTOCOMMIT=0;
LOCK TABLES `tb_roles` WRITE;
/*!40000 ALTER TABLE `tb_roles` DISABLE KEYS */;
INSERT INTO `tb_roles` VALUES
(1,'Administrador',1,'2024-12-30 19:15:09','2024-12-30 19:15:09'),
(2,'Bodeguero',1,'2024-12-30 19:15:09','2024-12-30 19:15:09'),
(3,'Funcionario',1,'2024-12-30 19:15:09','2024-12-30 19:15:09'),
(4,'Revisor',1,'2024-12-30 19:15:09','2024-12-30 19:15:09'),
(5,'Cliente',1,'2026-08-29 00:34:18','2026-08-29 00:34:18');
/*!40000 ALTER TABLE `tb_roles` ENABLE KEYS */;
UNLOCK TABLES;
COMMIT;
SET AUTOCOMMIT=@OLD_AUTOCOMMIT;

--
-- Table structure for table `tb_service_bookings`
--

DROP TABLE IF EXISTS `tb_service_bookings`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `tb_service_bookings` (
  `id_booking` int(11) NOT NULL AUTO_INCREMENT,
  `product_id` int(11) NOT NULL,
  `order_id` int(11) NOT NULL,
  `client_id` int(11) NOT NULL,
  `booking_date` date NOT NULL,
  `slot_time` time NOT NULL,
  `status` varchar(20) NOT NULL DEFAULT 'Reservada',
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  PRIMARY KEY (`id_booking`),
  UNIQUE KEY `uk_booking` (`product_id`,`booking_date`,`slot_time`),
  KEY `booking_order` (`order_id`),
  KEY `booking_client` (`client_id`),
  CONSTRAINT `fk_booking_client` FOREIGN KEY (`client_id`) REFERENCES `tb_users` (`id_user`) ON DELETE CASCADE,
  CONSTRAINT `fk_booking_order` FOREIGN KEY (`order_id`) REFERENCES `tb_orders` (`id_order`) ON DELETE CASCADE,
  CONSTRAINT `fk_booking_product` FOREIGN KEY (`product_id`) REFERENCES `tb_products` (`id_prod`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=19 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_spanish_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `tb_service_bookings`
--

SET @OLD_AUTOCOMMIT=@@AUTOCOMMIT, @@AUTOCOMMIT=0;
LOCK TABLES `tb_service_bookings` WRITE;
/*!40000 ALTER TABLE `tb_service_bookings` DISABLE KEYS */;
INSERT INTO `tb_service_bookings` VALUES
(1,1,3,8,'2026-09-05','17:20:00','Reservada','2026-08-29 23:20:50','2026-08-29 23:55:47');
/*!40000 ALTER TABLE `tb_service_bookings` ENABLE KEYS */;
UNLOCK TABLES;
COMMIT;
SET AUTOCOMMIT=@OLD_AUTOCOMMIT;

--
-- Table structure for table `tb_service_schedule`
--

DROP TABLE IF EXISTS `tb_service_schedule`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `tb_service_schedule` (
  `id_schedule` int(11) NOT NULL AUTO_INCREMENT,
  `product_id` int(11) NOT NULL,
  `day_of_week` tinyint(1) NOT NULL,
  `slot_time` time NOT NULL,
  `is_active` tinyint(1) NOT NULL DEFAULT 1,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  PRIMARY KEY (`id_schedule`),
  UNIQUE KEY `uk_schedule` (`product_id`,`day_of_week`,`slot_time`),
  KEY `schedule_product` (`product_id`),
  CONSTRAINT `fk_schedule_product` FOREIGN KEY (`product_id`) REFERENCES `tb_products` (`id_prod`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=3 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_spanish_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `tb_service_schedule`
--

SET @OLD_AUTOCOMMIT=@@AUTOCOMMIT, @@AUTOCOMMIT=0;
LOCK TABLES `tb_service_schedule` WRITE;
/*!40000 ALTER TABLE `tb_service_schedule` DISABLE KEYS */;
INSERT INTO `tb_service_schedule` VALUES
(1,1,1,'17:00:00',1,'2026-08-29 23:00:34','2026-08-29 23:00:34'),
(2,1,2,'14:11:00',1,'2026-08-29 23:01:12','2026-08-29 23:01:12');
/*!40000 ALTER TABLE `tb_service_schedule` ENABLE KEYS */;
UNLOCK TABLES;
COMMIT;
SET AUTOCOMMIT=@OLD_AUTOCOMMIT;

--
-- Table structure for table `tb_units`
--

DROP TABLE IF EXISTS `tb_units`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `tb_units` (
  `id_unit` int(11) NOT NULL AUTO_INCREMENT,
  `unit_name` varchar(50) NOT NULL,
  `is_active` tinyint(1) NOT NULL DEFAULT 1,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  PRIMARY KEY (`id_unit`),
  UNIQUE KEY `unit_name` (`unit_name`)
) ENGINE=InnoDB AUTO_INCREMENT=8 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_spanish_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `tb_units`
--

SET @OLD_AUTOCOMMIT=@@AUTOCOMMIT, @@AUTOCOMMIT=0;
LOCK TABLES `tb_units` WRITE;
/*!40000 ALTER TABLE `tb_units` DISABLE KEYS */;
INSERT INTO `tb_units` VALUES
(1,'Paquete',1,'2024-12-30 19:15:08','2024-12-30 19:15:08'),
(2,'Sesión',1,'2024-12-30 19:15:08','2024-12-30 19:15:08'),
(3,'Kit',1,'2024-12-30 19:15:08','2024-12-30 19:15:08'),
(4,'Botella',1,'2024-12-30 19:15:08','2024-12-30 19:15:08'),
(5,'Caja',1,'2024-12-30 19:15:08','2026-08-02 19:17:18'),
(6,'Bolsa',1,'2024-12-30 19:15:08','2024-12-30 19:15:08'),
(7,'Unidad',1,'2024-12-30 19:15:08','2024-12-30 19:15:08');
/*!40000 ALTER TABLE `tb_units` ENABLE KEYS */;
UNLOCK TABLES;
COMMIT;
SET AUTOCOMMIT=@OLD_AUTOCOMMIT;

--
-- Table structure for table `tb_user_departments`
--

DROP TABLE IF EXISTS `tb_user_departments`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `tb_user_departments` (
  `id_user_dept` int(11) NOT NULL AUTO_INCREMENT,
  `user_id` int(11) NOT NULL,
  `department_id` int(11) NOT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  PRIMARY KEY (`id_user_dept`),
  KEY `user_id` (`user_id`),
  KEY `department_id` (`department_id`),
  CONSTRAINT `tb_user_departments_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `tb_users` (`id_user`) ON DELETE CASCADE,
  CONSTRAINT `tb_user_departments_ibfk_2` FOREIGN KEY (`department_id`) REFERENCES `tb_departments` (`id_dept`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=14 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_spanish_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `tb_user_departments`
--

SET @OLD_AUTOCOMMIT=@@AUTOCOMMIT, @@AUTOCOMMIT=0;
LOCK TABLES `tb_user_departments` WRITE;
/*!40000 ALTER TABLE `tb_user_departments` DISABLE KEYS */;
INSERT INTO `tb_user_departments` VALUES
(6,4,1,'2026-08-23 22:53:55','2026-08-23 22:53:55'),
(7,4,2,'2026-08-23 22:53:55','2026-08-23 22:53:55'),
(11,1,1,'2026-08-29 04:34:31','2026-08-29 04:34:31'),
(12,1,2,'2026-08-29 04:34:31','2026-08-29 04:34:31'),
(13,8,48,'2026-09-04 18:58:35','2026-09-04 18:58:35');
/*!40000 ALTER TABLE `tb_user_departments` ENABLE KEYS */;
UNLOCK TABLES;
COMMIT;
SET AUTOCOMMIT=@OLD_AUTOCOMMIT;

--
-- Table structure for table `tb_users`
--

DROP TABLE IF EXISTS `tb_users`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `tb_users` (
  `id_user` int(11) NOT NULL AUTO_INCREMENT,
  `user_name` varchar(100) NOT NULL,
  `rut_user` varchar(10) DEFAULT NULL,
  `role_id` int(11) NOT NULL,
  `email` varchar(150) NOT NULL,
  `hashed_password` varchar(255) NOT NULL,
  `reset_token` varchar(255) DEFAULT NULL,
  `reset_token_expiry` datetime DEFAULT NULL,
  `is_active` tinyint(1) DEFAULT 1,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  PRIMARY KEY (`id_user`),
  UNIQUE KEY `rut_user` (`rut_user`),
  UNIQUE KEY `email` (`email`),
  KEY `role_id` (`role_id`),
  CONSTRAINT `tb_users_ibfk_1` FOREIGN KEY (`role_id`) REFERENCES `tb_roles` (`id_role`) ON DELETE CASCADE,
  CONSTRAINT `chk_rut_format` CHECK (`rut_user` is null or `rut_user` regexp '^[0-9]{7,8}-[0-9kK]$')
) ENGINE=InnoDB AUTO_INCREMENT=10 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_spanish_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `tb_users`
--

SET @OLD_AUTOCOMMIT=@@AUTOCOMMIT, @@AUTOCOMMIT=0;
LOCK TABLES `tb_users` WRITE;
/*!40000 ALTER TABLE `tb_users` DISABLE KEYS */;
INSERT INTO `tb_users` VALUES
(1,'Administrador','12345678-9',1,'admin@example.com','$2a$10$fGu758uaF4JJnWk2StKMT.f2OtoFN05zF7FETWsYInzArkbbylMWi',NULL,NULL,1,'2024-12-30 19:15:09','2026-08-29 04:34:31'),
(2,'Revisor','12345678-8',4,'revisor@example.com','$2a$10$fGu758uaF4JJnWk2StKMT.f2OtoFN05zF7FETWsYInzArkbbylMWi',NULL,NULL,1,'2024-12-30 19:15:09','2026-08-30 11:52:57'),
(3,'Bodeguero','12345678-7',2,'bodegero@example.com','$2a$10$fGu758uaF4JJnWk2StKMT.f2OtoFN05zF7FETWsYInzArkbbylMWi',NULL,NULL,1,'2024-12-30 19:15:09','2026-08-19 02:44:45'),
(4,'jesus','9640237-6',3,'jesusignacio.dev@gmail.com','$2a$10$2aRNB/8nnvDppnIYpMGT3O6/X1m/RQfk14MHTcLg26mpakWGfAjYm',NULL,NULL,1,'2026-08-19 02:36:06','2026-08-23 22:53:55'),
(8,'Joaquin Perez',NULL,5,'jesuscastro20032003@gmail.com','$2a$10$yP8B29AexOOnXo9p2XCekOtHww9.brFTJCJ6p15WG0d4Wd/kiZSRi',NULL,NULL,1,'2026-08-29 00:48:33','2026-09-04 18:58:35');
/*!40000 ALTER TABLE `tb_users` ENABLE KEYS */;
UNLOCK TABLES;
COMMIT;
SET AUTOCOMMIT=@OLD_AUTOCOMMIT;

--
-- Table structure for table `tb_warehouse_movement_products`
--

DROP TABLE IF EXISTS `tb_warehouse_movement_products`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `tb_warehouse_movement_products` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `movement_id` int(11) NOT NULL,
  `product_id` int(11) NOT NULL,
  `quantity` int(11) NOT NULL,
  `stock_at_movement` int(11) NOT NULL,
  PRIMARY KEY (`id`),
  KEY `movement_id` (`movement_id`),
  KEY `product_id` (`product_id`),
  CONSTRAINT `tb_warehouse_movement_products_ibfk_1` FOREIGN KEY (`movement_id`) REFERENCES `tb_warehouse_movements` (`id_movement`) ON DELETE CASCADE,
  CONSTRAINT `tb_warehouse_movement_products_ibfk_2` FOREIGN KEY (`product_id`) REFERENCES `tb_products` (`id_prod`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=3 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_spanish_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `tb_warehouse_movement_products`
--

SET @OLD_AUTOCOMMIT=@@AUTOCOMMIT, @@AUTOCOMMIT=0;
LOCK TABLES `tb_warehouse_movement_products` WRITE;
/*!40000 ALTER TABLE `tb_warehouse_movement_products` DISABLE KEYS */;
INSERT INTO `tb_warehouse_movement_products` VALUES
(1,1,1,4,0),
(2,2,2,1,0);
/*!40000 ALTER TABLE `tb_warehouse_movement_products` ENABLE KEYS */;
UNLOCK TABLES;
COMMIT;
SET AUTOCOMMIT=@OLD_AUTOCOMMIT;

--
-- Table structure for table `tb_warehouse_movements`
--

DROP TABLE IF EXISTS `tb_warehouse_movements`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `tb_warehouse_movements` (
  `id_movement` int(11) NOT NULL AUTO_INCREMENT,
  `user_id` int(11) NOT NULL,
  `movement_type` enum('Agregar Stock','Descontar Stock','Inventario') NOT NULL,
  `reason` varchar(255) NOT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  PRIMARY KEY (`id_movement`),
  KEY `user_id` (`user_id`),
  CONSTRAINT `tb_warehouse_movements_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `tb_users` (`id_user`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=3 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_spanish_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `tb_warehouse_movements`
--

SET @OLD_AUTOCOMMIT=@@AUTOCOMMIT, @@AUTOCOMMIT=0;
LOCK TABLES `tb_warehouse_movements` WRITE;
/*!40000 ALTER TABLE `tb_warehouse_movements` DISABLE KEYS */;
INSERT INTO `tb_warehouse_movements` VALUES
(1,1,'Agregar Stock','Llego stock','2026-08-29 04:35:44','2026-08-29 04:35:44'),
(2,3,'Agregar Stock','stock a','2026-08-29 23:53:53','2026-08-29 23:53:53');
/*!40000 ALTER TABLE `tb_warehouse_movements` ENABLE KEYS */;
UNLOCK TABLES;
COMMIT;
SET AUTOCOMMIT=@OLD_AUTOCOMMIT;

--
-- Table structure for table `user_credentials`
--

DROP TABLE IF EXISTS `user_credentials`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `user_credentials` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `hashed_password` varchar(255) NOT NULL,
  `reset_token` varchar(255) DEFAULT NULL,
  `reset_token_expiry` datetime DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_spanish_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `user_credentials`
--

SET @OLD_AUTOCOMMIT=@@AUTOCOMMIT, @@AUTOCOMMIT=0;
LOCK TABLES `user_credentials` WRITE;
/*!40000 ALTER TABLE `user_credentials` DISABLE KEYS */;
/*!40000 ALTER TABLE `user_credentials` ENABLE KEYS */;
UNLOCK TABLES;
COMMIT;
SET AUTOCOMMIT=@OLD_AUTOCOMMIT;
/*!40103 SET TIME_ZONE=@OLD_TIME_ZONE */;

/*!40101 SET SQL_MODE=@OLD_SQL_MODE */;
/*!40014 SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS */;
/*!40014 SET UNIQUE_CHECKS=@OLD_UNIQUE_CHECKS */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
/*M!100616 SET NOTE_VERBOSITY=@OLD_NOTE_VERBOSITY */;

-- Dump completed on 2026-09-04 15:08:35

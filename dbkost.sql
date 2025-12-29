-- phpMyAdmin SQL Dump
-- version 5.2.1
-- https://www.phpmyadmin.net/
--
-- Host: 127.0.0.1
-- Generation Time: Nov 29, 2025 at 04:52 PM
-- Server version: 10.4.32-MariaDB
-- PHP Version: 8.0.30

SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
START TRANSACTION;
SET time_zone = "+00:00";


/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;

--
-- Database: `dbkost`
--

-- --------------------------------------------------------

--
-- Table structure for table `kosts`
--

CREATE TABLE `kosts` (
  `idKost` int(11) NOT NULL,
  `owner_id` int(11) NOT NULL,
  `nameKost` varchar(100) NOT NULL,
  `description` text DEFAULT NULL,
  `price` decimal(12,2) DEFAULT 0.00,
  `location` varchar(100) DEFAULT NULL,
  `address` varchar(255) DEFAULT NULL,
  `type` varchar(50) DEFAULT NULL,
  `facilities` text DEFAULT NULL,
  `rating` decimal(3,2) DEFAULT 0.00,
  `image_url` varchar(255) DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `status` tinyint(4) DEFAULT 1
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `kosts`
--

INSERT INTO `kosts` (`idKost`, `owner_id`, `nameKost`, `description`, `price`, `location`, `address`, `type`, `facilities`, `rating`, `image_url`, `created_at`, `status`) VALUES
(1, 1, '2', '1', 1000000.00, '1', '1', 'Putra', 'Kamar Mandi Dalam', 3.50, '', '2025-11-20 12:44:24', 1);

-- --------------------------------------------------------

--
-- Table structure for table `owners`
--

CREATE TABLE `owners` (
  `idOwner` int(11) NOT NULL,
  `user_id` int(11) NOT NULL,
  `bankAccount` varchar(100) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `owners`
--

INSERT INTO `owners` (`idOwner`, `user_id`, `bankAccount`) VALUES
(1, 1, NULL);

-- --------------------------------------------------------

--
-- Table structure for table `payments`
--

CREATE TABLE `payments` (
  `idPayment` int(11) NOT NULL,
  `tenant_id` int(11) NOT NULL,
  `owner_id` int(11) DEFAULT NULL,
  `room_id` int(11) DEFAULT NULL,
  `namaPembayar` varchar(150) DEFAULT NULL,
  `tanggal` date DEFAULT NULL,
  `amount` decimal(12,2) NOT NULL,
  `method` varchar(50) DEFAULT NULL,
  `status` enum('Pending','Completed','Failed') DEFAULT 'Pending'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `payments`
--

INSERT INTO `payments` (`idPayment`, `tenant_id`, `owner_id`, `room_id`, `namaPembayar`, `tanggal`, `amount`, `method`, `status`) VALUES
(1, 1, 1, 1, 'John Doe', '2025-11-23', 1000000.00, 'Transfer Bank', 'Completed'),
(2, 1, 1, 1, 'John Doe', '2025-11-26', 1000000.00, 'Transfer Bank', 'Completed'),
(3, 2, 1, 2, 'jane', '2025-11-26', 10000000.00, 'Transfer Bank', 'Completed'),
(4, 2, 1, 2, 'jane', '2025-11-26', 10000000.00, 'Transfer Bank', 'Completed'),
(5, 2, 1, 2, 'jane', '2025-11-26', 10000000.00, 'Transfer Bank', 'Completed');

-- --------------------------------------------------------

--
-- Table structure for table `reviews`
--

CREATE TABLE `reviews` (
  `idReview` int(11) NOT NULL,
  `tenant_id` int(11) NOT NULL,
  `room_id` int(11) NOT NULL,
  `kost_id` int(11) NOT NULL,
  `rating` decimal(2,1) NOT NULL CHECK (`rating` >= 1 and `rating` <= 5),
  `comment` text DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `reviews`
--

INSERT INTO `reviews` (`idReview`, `tenant_id`, `room_id`, `kost_id`, `rating`, `comment`, `created_at`) VALUES
(1, 1, 1, 1, 5.0, 'terimakasih', '2025-11-27 08:31:00'),
(2, 2, 2, 1, 2.0, 'shitty', '2025-11-27 08:31:28');

--
-- Triggers `reviews`
--
DELIMITER $$
CREATE TRIGGER `update_room_rating_after_delete` AFTER DELETE ON `reviews` FOR EACH ROW BEGIN
    UPDATE rooms 
    SET rating = (
        SELECT COALESCE(AVG(rating), 0.0) 
        FROM reviews 
        WHERE room_id = OLD.room_id
    )
    WHERE idRoom = OLD.room_id;
END
$$
DELIMITER ;
DELIMITER $$
CREATE TRIGGER `update_room_rating_after_insert` AFTER INSERT ON `reviews` FOR EACH ROW BEGIN
    UPDATE rooms 
    SET rating = (
        SELECT AVG(rating) 
        FROM reviews 
        WHERE room_id = NEW.room_id
    )
    WHERE idRoom = NEW.room_id;
END
$$
DELIMITER ;
DELIMITER $$
CREATE TRIGGER `update_room_rating_after_update` AFTER UPDATE ON `reviews` FOR EACH ROW BEGIN
    UPDATE rooms 
    SET rating = (
        SELECT AVG(rating) 
        FROM reviews 
        WHERE room_id = NEW.room_id
    )
    WHERE idRoom = NEW.room_id;
END
$$
DELIMITER ;

-- --------------------------------------------------------

--
-- Table structure for table `rooms`
--

CREATE TABLE `rooms` (
  `idRoom` int(11) NOT NULL,
  `kost_id` int(11) NOT NULL,
  `roomNumber` varchar(50) NOT NULL,
  `type` varchar(50) DEFAULT NULL,
  `price` decimal(12,2) DEFAULT 0.00,
  `rating` decimal(3,1) DEFAULT 0.0,
  `status` enum('Available','Occupied') NOT NULL DEFAULT 'Available'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `rooms`
--

INSERT INTO `rooms` (`idRoom`, `kost_id`, `roomNumber`, `type`, `price`, `rating`, `status`) VALUES
(1, 1, '666', 'Single', 1000000.00, 5.0, 'Occupied'),
(2, 1, '069', 'Double', 10000000.00, 2.0, 'Occupied');

--
-- Triggers `rooms`
--
DELIMITER $$
CREATE TRIGGER `update_kost_rating_after_room_update` AFTER UPDATE ON `rooms` FOR EACH ROW BEGIN
    IF NEW.rating != OLD.rating THEN
        UPDATE kosts 
        SET rating = (
            SELECT COALESCE(AVG(rating), 0.00) 
            FROM rooms 
            WHERE kost_id = NEW.kost_id AND rating > 0
        )
        WHERE idKost = NEW.kost_id;
    END IF;
END
$$
DELIMITER ;

-- --------------------------------------------------------

--
-- Table structure for table `tenants`
--

CREATE TABLE `tenants` (
  `idTenant` int(11) NOT NULL,
  `user_id` int(11) NOT NULL,
  `room_id` int(11) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `tenants`
--

INSERT INTO `tenants` (`idTenant`, `user_id`, `room_id`) VALUES
(1, 2, 1),
(2, 4, 2);

-- --------------------------------------------------------

--
-- Table structure for table `users`
--

CREATE TABLE `users` (
  `id` int(11) NOT NULL,
  `name` varchar(100) NOT NULL,
  `email` varchar(100) NOT NULL,
  `password` varchar(255) NOT NULL,
  `phone` varchar(20) DEFAULT NULL,
  `role` enum('Owner','Tenant') NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `users`
--

INSERT INTO `users` (`id`, `name`, `email`, `password`, `phone`, `role`) VALUES
(1, 'heheheha', 'kocak@example.com', '1', '081333222888', 'Owner'),
(2, 'John Doe', 'john.doe@example.com', '1', NULL, 'Tenant'),
(3, 'kocak2', 'kocak2@example.com', '1', NULL, 'Owner'),
(4, 'jane', 'jane.smith@example.com', '1', NULL, 'Tenant');

--
-- Indexes for dumped tables
--

--
-- Indexes for table `kosts`
--
ALTER TABLE `kosts`
  ADD PRIMARY KEY (`idKost`),
  ADD KEY `owner_id` (`owner_id`);

--
-- Indexes for table `owners`
--
ALTER TABLE `owners`
  ADD PRIMARY KEY (`idOwner`),
  ADD KEY `user_id` (`user_id`);

--
-- Indexes for table `payments`
--
ALTER TABLE `payments`
  ADD PRIMARY KEY (`idPayment`),
  ADD KEY `tenant_id` (`tenant_id`),
  ADD KEY `owner_id` (`owner_id`),
  ADD KEY `room_id` (`room_id`);

--
-- Indexes for table `reviews`
--
ALTER TABLE `reviews`
  ADD PRIMARY KEY (`idReview`),
  ADD KEY `tenant_id` (`tenant_id`),
  ADD KEY `room_id` (`room_id`),
  ADD KEY `kost_id` (`kost_id`),
  ADD KEY `idx_kost_reviews` (`kost_id`),
  ADD KEY `idx_room_reviews` (`room_id`);

--
-- Indexes for table `rooms`
--
ALTER TABLE `rooms`
  ADD PRIMARY KEY (`idRoom`),
  ADD KEY `kost_id` (`kost_id`);

--
-- Indexes for table `tenants`
--
ALTER TABLE `tenants`
  ADD PRIMARY KEY (`idTenant`),
  ADD KEY `user_id` (`user_id`);

--
-- Indexes for table `users`
--
ALTER TABLE `users`
  ADD PRIMARY KEY (`id`);

--
-- AUTO_INCREMENT for dumped tables
--

--
-- AUTO_INCREMENT for table `kosts`
--
ALTER TABLE `kosts`
  MODIFY `idKost` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=2;

--
-- AUTO_INCREMENT for table `owners`
--
ALTER TABLE `owners`
  MODIFY `idOwner` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=2;

--
-- AUTO_INCREMENT for table `payments`
--
ALTER TABLE `payments`
  MODIFY `idPayment` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=6;

--
-- AUTO_INCREMENT for table `reviews`
--
ALTER TABLE `reviews`
  MODIFY `idReview` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=3;

--
-- AUTO_INCREMENT for table `rooms`
--
ALTER TABLE `rooms`
  MODIFY `idRoom` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=3;

--
-- AUTO_INCREMENT for table `tenants`
--
ALTER TABLE `tenants`
  MODIFY `idTenant` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=3;

--
-- AUTO_INCREMENT for table `users`
--
ALTER TABLE `users`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=5;

--
-- Constraints for dumped tables
--

--
-- Constraints for table `kosts`
--
ALTER TABLE `kosts`
  ADD CONSTRAINT `kosts_ibfk_1` FOREIGN KEY (`owner_id`) REFERENCES `owners` (`idOwner`) ON DELETE CASCADE;

--
-- Constraints for table `owners`
--
ALTER TABLE `owners`
  ADD CONSTRAINT `owners_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `payments`
--
ALTER TABLE `payments`
  ADD CONSTRAINT `payments_ibfk_1` FOREIGN KEY (`tenant_id`) REFERENCES `tenants` (`idTenant`) ON DELETE CASCADE,
  ADD CONSTRAINT `payments_ibfk_2` FOREIGN KEY (`owner_id`) REFERENCES `owners` (`idOwner`) ON DELETE SET NULL,
  ADD CONSTRAINT `payments_ibfk_3` FOREIGN KEY (`room_id`) REFERENCES `rooms` (`idRoom`) ON DELETE SET NULL;

--
-- Constraints for table `reviews`
--
ALTER TABLE `reviews`
  ADD CONSTRAINT `reviews_ibfk_1` FOREIGN KEY (`tenant_id`) REFERENCES `tenants` (`idTenant`) ON DELETE CASCADE,
  ADD CONSTRAINT `reviews_ibfk_2` FOREIGN KEY (`room_id`) REFERENCES `rooms` (`idRoom`) ON DELETE CASCADE,
  ADD CONSTRAINT `reviews_ibfk_3` FOREIGN KEY (`kost_id`) REFERENCES `kosts` (`idKost`) ON DELETE CASCADE;

--
-- Constraints for table `rooms`
--
ALTER TABLE `rooms`
  ADD CONSTRAINT `rooms_ibfk_1` FOREIGN KEY (`kost_id`) REFERENCES `kosts` (`idKost`) ON DELETE CASCADE;

--
-- Constraints for table `tenants`
--
ALTER TABLE `tenants`
  ADD CONSTRAINT `tenants_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE;
COMMIT;

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;

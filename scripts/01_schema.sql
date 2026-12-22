-- Ticket Management System - database schema
-- Safe to run multiple times (idempotent).
-- Usage:
--   mysql -u root -p < scripts/01_schema.sql
-- or
--   Get-Content .\scripts\01_schema.sql -Raw | docker exec -i mysql-phpmyadmin-mysql mysql -uroot -proot

CREATE DATABASE IF NOT EXISTS ticket_db
    CHARACTER SET utf8mb4
    COLLATE utf8mb4_unicode_ci;

CREATE USER IF NOT EXISTS 'ticket_user'@'%' IDENTIFIED BY '0000';
GRANT ALL PRIVILEGES ON ticket_db.* TO 'ticket_user'@'%';
FLUSH PRIVILEGES;

USE ticket_db;

CREATE TABLE IF NOT EXISTS `user` (
    id BIGINT NOT NULL AUTO_INCREMENT,
    username VARCHAR(50) NOT NULL,
    password_hash VARCHAR(255) NOT NULL,
    PRIMARY KEY (id),
    UNIQUE KEY uk_user_username (username)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS tickets (
    id BIGINT NOT NULL AUTO_INCREMENT,
    title VARCHAR(255),
    description VARCHAR(255),
    ticket_status ENUM('OPEN', 'IN_PROGRESS', 'CLOSED') NOT NULL DEFAULT 'OPEN',
    priority ENUM('LOW', 'MEDIUM', 'HIGH') DEFAULT 'MEDIUM',
    status INT NOT NULL DEFAULT 1,
    PRIMARY KEY (id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

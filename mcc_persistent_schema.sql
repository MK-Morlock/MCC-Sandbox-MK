-- Run this once against your MySQL/MariaDB server (e.g. `mysql -u root -p mcc_campaign < mcc_persistent_schema.sql`)
-- fn_initExtDB3.sqf also issues a CREATE TABLE IF NOT EXISTS at mission start, so this is a convenience
-- copy for setting things up in advance / inspecting the schema.

CREATE DATABASE IF NOT EXISTS mcc_campaign CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE mcc_campaign;

CREATE TABLE IF NOT EXISTS mcc_persistent (
	db_name    VARCHAR(191) NOT NULL,
	section    VARCHAR(191) NOT NULL,
	var_name   VARCHAR(191) NOT NULL,
	value_data MEDIUMTEXT,
	PRIMARY KEY (db_name, section, var_name)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

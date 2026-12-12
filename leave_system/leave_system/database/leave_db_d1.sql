-- Cloudflare D1 (SQLite) Schema and Seed Data for Online Leave Management System (ABAD)

PRAGMA foreign_keys = ON;

-- Table: department_list
CREATE TABLE IF NOT EXISTS `department_list` (
  `id` INTEGER PRIMARY KEY AUTOINCREMENT,
  `name` TEXT NOT NULL,
  `description` TEXT NOT NULL,
  `date_created` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `date_updated` DATETIME DEFAULT NULL
);

INSERT OR IGNORE INTO `department_list` (`id`, `name`, `description`, `date_created`, `date_updated`) VALUES
(1, 'HR Department', 'Human Resource Department', '2021-08-21 10:13:45', NULL),
(2, 'IT Department', 'Information Technology Department', '2021-08-21 10:16:06', NULL),
(3, 'Accounting & Finance Dept.', 'Accounting and Finance Department', '2021-08-21 10:18:00', '2021-08-21 10:18:17');

-- Table: designation_list
CREATE TABLE IF NOT EXISTS `designation_list` (
  `id` INTEGER PRIMARY KEY AUTOINCREMENT,
  `name` TEXT NOT NULL,
  `description` TEXT NOT NULL,
  `date_created` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `date_updated` DATETIME DEFAULT NULL
);

INSERT OR IGNORE INTO `designation_list` (`id`, `name`, `description`, `date_created`, `date_updated`) VALUES
(1, 'Staff', 'Office Clerk', '2021-08-21 10:22:03', NULL),
(2, 'Programmer', 'Programmer', '2021-08-21 10:22:35', NULL),
(3, 'Web Developer', 'Web Developer', '2021-08-21 10:22:52', NULL),
(4, 'HR Staff', 'Human Resource Staff', '2021-08-21 10:23:18', NULL);

-- Table: users
CREATE TABLE IF NOT EXISTS `users` (
  `id` INTEGER PRIMARY KEY AUTOINCREMENT,
  `firstname` TEXT NOT NULL,
  `middlename` TEXT DEFAULT NULL,
  `lastname` TEXT NOT NULL,
  `username` TEXT NOT NULL,
  `password` TEXT NOT NULL,
  `avatar` TEXT DEFAULT NULL,
  `last_login` DATETIME DEFAULT NULL,
  `type` INTEGER NOT NULL DEFAULT 0,
  `date_added` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `date_updated` DATETIME DEFAULT NULL
);

INSERT OR IGNORE INTO `users` (`id`, `firstname`, `middlename`, `lastname`, `username`, `password`, `avatar`, `last_login`, `type`, `date_added`, `date_updated`) VALUES
(1, 'Adminstrator', NULL, 'Admin', 'admin', '0192023a7bbd73250516f069df18b500', 'uploads/1624240500_avatar.png', NULL, 1, '2021-01-20 14:02:37', '2021-08-21 12:48:19'),
(11, 'John', 'D', 'Smith', 'jsmith', '04e4ff14103f267c4b443362cefe9570', 'uploads/12_user.jpg', NULL, 3, '2021-08-21 12:08:07', '2021-08-21 12:22:45');

-- Table: employee_meta
CREATE TABLE IF NOT EXISTS `employee_meta` (
  `user_id` INTEGER NOT NULL,
  `meta_field` TEXT NOT NULL,
  `meta_value` TEXT NOT NULL,
  `date_created` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE ON UPDATE NO ACTION
);

CREATE INDEX IF NOT EXISTS `idx_employee_meta_user_id` ON `employee_meta` (`user_id`);

INSERT INTO `employee_meta` (`user_id`, `meta_field`, `meta_value`, `date_created`)
SELECT 11, 'type', '3', '2021-08-21 14:48:00' WHERE NOT EXISTS (SELECT 1 FROM `employee_meta` WHERE user_id = 11 AND meta_field = 'type');
INSERT INTO `employee_meta` (`user_id`, `meta_field`, `meta_value`, `date_created`)
SELECT 11, 'employee_id', '6231415', '2021-08-21 14:48:00' WHERE NOT EXISTS (SELECT 1 FROM `employee_meta` WHERE user_id = 11 AND meta_field = 'employee_id');
INSERT INTO `employee_meta` (`user_id`, `meta_field`, `meta_value`, `date_created`)
SELECT 11, 'firstname', 'John', '2021-08-21 14:48:00' WHERE NOT EXISTS (SELECT 1 FROM `employee_meta` WHERE user_id = 11 AND meta_field = 'firstname');
INSERT INTO `employee_meta` (`user_id`, `meta_field`, `meta_value`, `date_created`)
SELECT 11, 'middlename', 'D', '2021-08-21 14:48:00' WHERE NOT EXISTS (SELECT 1 FROM `employee_meta` WHERE user_id = 11 AND meta_field = 'middlename');
INSERT INTO `employee_meta` (`user_id`, `meta_field`, `meta_value`, `date_created`)
SELECT 11, 'lastname', 'Smith', '2021-08-21 14:48:00' WHERE NOT EXISTS (SELECT 1 FROM `employee_meta` WHERE user_id = 11 AND meta_field = 'lastname');
INSERT INTO `employee_meta` (`user_id`, `meta_field`, `meta_value`, `date_created`)
SELECT 11, 'dob', '1997-06-23', '2021-08-21 14:48:00' WHERE NOT EXISTS (SELECT 1 FROM `employee_meta` WHERE user_id = 11 AND meta_field = 'dob');
INSERT INTO `employee_meta` (`user_id`, `meta_field`, `meta_value`, `date_created`)
SELECT 11, 'contact', '09123456789', '2021-08-21 14:48:00' WHERE NOT EXISTS (SELECT 1 FROM `employee_meta` WHERE user_id = 11 AND meta_field = 'contact');
INSERT INTO `employee_meta` (`user_id`, `meta_field`, `meta_value`, `date_created`)
SELECT 11, 'address', 'Sample Address', '2021-08-21 14:48:00' WHERE NOT EXISTS (SELECT 1 FROM `employee_meta` WHERE user_id = 11 AND meta_field = 'address');
INSERT INTO `employee_meta` (`user_id`, `meta_field`, `meta_value`, `date_created`)
SELECT 11, 'department_id', '2', '2021-08-21 14:48:00' WHERE NOT EXISTS (SELECT 1 FROM `employee_meta` WHERE user_id = 11 AND meta_field = 'department_id');
INSERT INTO `employee_meta` (`user_id`, `meta_field`, `meta_value`, `date_created`)
SELECT 11, 'designation_id', '3', '2021-08-21 14:48:00' WHERE NOT EXISTS (SELECT 1 FROM `employee_meta` WHERE user_id = 11 AND meta_field = 'designation_id');
INSERT INTO `employee_meta` (`user_id`, `meta_field`, `meta_value`, `date_created`)
SELECT 11, 'username', 'jsmith', '2021-08-21 14:48:00' WHERE NOT EXISTS (SELECT 1 FROM `employee_meta` WHERE user_id = 11 AND meta_field = 'username');
INSERT INTO `employee_meta` (`user_id`, `meta_field`, `meta_value`, `date_created`)
SELECT 11, 'approver', 'on', '2021-08-21 14:48:00' WHERE NOT EXISTS (SELECT 1 FROM `employee_meta` WHERE user_id = 11 AND meta_field = 'approver');
INSERT INTO `employee_meta` (`user_id`, `meta_field`, `meta_value`, `date_created`)
SELECT 11, 'leave_type_ids', '3,2,1', '2021-08-21 14:48:06' WHERE NOT EXISTS (SELECT 1 FROM `employee_meta` WHERE user_id = 11 AND meta_field = 'leave_type_ids');
INSERT INTO `employee_meta` (`user_id`, `meta_field`, `meta_value`, `date_created`)
SELECT 11, 'leave_type_credits', '{"3":"365","2":"5","1":"10"}', '2021-08-21 14:48:06' WHERE NOT EXISTS (SELECT 1 FROM `employee_meta` WHERE user_id = 11 AND meta_field = 'leave_type_credits');

-- Table: leave_types
CREATE TABLE IF NOT EXISTS `leave_types` (
  `id` INTEGER PRIMARY KEY AUTOINCREMENT,
  `code` TEXT NOT NULL,
  `name` TEXT NOT NULL,
  `description` TEXT NOT NULL,
  `default_credit` REAL NOT NULL,
  `status` INTEGER NOT NULL DEFAULT 1,
  `date_created` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `date_updated` DATETIME DEFAULT NULL
);

INSERT OR IGNORE INTO `leave_types` (`id`, `code`, `name`, `description`, `default_credit`, `status`, `date_created`, `date_updated`) VALUES
(1, 'VL', 'Vacation Leave', 'Vacation Leave with Pay', 10, 1, '2021-08-21 10:39:47', NULL),
(2, 'SL', 'Sick Leave', 'Leave type for calling sick with pay', 5, 1, '2021-08-21 13:48:03', NULL),
(3, 'LWOP', 'Leave w/o Pay', 'Leave w/o Pay', 999, 1, '2021-08-21 13:49:08', NULL);

-- Table: leave_applications
CREATE TABLE IF NOT EXISTS `leave_applications` (
  `id` INTEGER PRIMARY KEY AUTOINCREMENT,
  `user_id` INTEGER NOT NULL,
  `leave_type_id` INTEGER DEFAULT NULL,
  `reason` TEXT NOT NULL,
  `date_start` DATETIME NOT NULL,
  `date_end` DATETIME NOT NULL,
  `type` INTEGER NOT NULL,
  `status` INTEGER NOT NULL DEFAULT 0,
  `approved_by` INTEGER DEFAULT NULL,
  `leave_days` REAL NOT NULL,
  `date_created` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `date_updated` DATETIME DEFAULT NULL,
  FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE ON UPDATE NO ACTION,
  FOREIGN KEY (`leave_type_id`) REFERENCES `leave_types` (`id`) ON DELETE SET NULL ON UPDATE NO ACTION
);

CREATE INDEX IF NOT EXISTS `idx_leave_applications_user_id` ON `leave_applications` (`user_id`);
CREATE INDEX IF NOT EXISTS `idx_leave_applications_leave_type_id` ON `leave_applications` (`leave_type_id`);

INSERT OR IGNORE INTO `leave_applications` (`id`, `user_id`, `leave_type_id`, `reason`, `date_start`, `date_end`, `type`, `status`, `approved_by`, `leave_days`, `date_created`, `date_updated`) VALUES
(1, 11, 2, 'Sample only', '2021-08-23 00:00:00', '2021-08-25 00:00:00', 1, 2, 1, 3, '2021-08-21 16:17:04', '2021-08-21 16:36:12'),
(2, 11, 2, 'Test', '2021-08-21 00:00:00', '2021-08-21 00:00:00', 2, 1, 1, 0.5, '2021-08-21 16:22:08', '2021-08-21 16:35:56'),
(3, 11, 2, 'Test Re apply', '2021-08-23 00:00:00', '2021-08-23 00:00:00', 1, 1, 1, 1, '2021-08-21 16:38:41', '2021-08-21 16:38:49'),
(4, 11, 1, 'Vacation', '2021-08-31 00:00:00', '2021-09-02 00:00:00', 1, 0, NULL, 3, '2021-08-21 17:20:07', NULL);

-- Table: system_info
CREATE TABLE IF NOT EXISTS `system_info` (
  `id` INTEGER PRIMARY KEY AUTOINCREMENT,
  `meta_field` TEXT NOT NULL,
  `meta_value` TEXT NOT NULL
);

INSERT OR IGNORE INTO `system_info` (`id`, `meta_field`, `meta_value`) VALUES
(1, 'name', 'Online Leave Management System - PHP'),
(6, 'short_name', 'OLMS - PHP'),
(11, 'logo', 'uploads/1629510720_company_logo.png'),
(13, 'user_avatar', 'uploads/1629682500_avatar.jpg'),
(14, 'cover', 'uploads/1629510720_company.jpg');

-- Table: uploads (referenced in Master.php)
CREATE TABLE IF NOT EXISTS `uploads` (
  `id` INTEGER PRIMARY KEY AUTOINCREMENT,
  `dir_code` TEXT NOT NULL,
  `user_id` INTEGER NOT NULL,
  `file_path` TEXT NOT NULL,
  `date_created` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- Triggers for automatic date_updated timestamps
CREATE TRIGGER IF NOT EXISTS `trg_department_list_updated` AFTER UPDATE ON `department_list`
WHEN NEW.`date_updated` IS OLD.`date_updated`
BEGIN
  UPDATE `department_list` SET `date_updated` = CURRENT_TIMESTAMP WHERE `id` = NEW.`id`;
END;

CREATE TRIGGER IF NOT EXISTS `trg_designation_list_updated` AFTER UPDATE ON `designation_list`
WHEN NEW.`date_updated` IS OLD.`date_updated`
BEGIN
  UPDATE `designation_list` SET `date_updated` = CURRENT_TIMESTAMP WHERE `id` = NEW.`id`;
END;

CREATE TRIGGER IF NOT EXISTS `trg_leave_types_updated` AFTER UPDATE ON `leave_types`
WHEN NEW.`date_updated` IS OLD.`date_updated`
BEGIN
  UPDATE `leave_types` SET `date_updated` = CURRENT_TIMESTAMP WHERE `id` = NEW.`id`;
END;

CREATE TRIGGER IF NOT EXISTS `trg_leave_applications_updated` AFTER UPDATE ON `leave_applications`
WHEN NEW.`date_updated` IS OLD.`date_updated`
BEGIN
  UPDATE `leave_applications` SET `date_updated` = CURRENT_TIMESTAMP WHERE `id` = NEW.`id`;
END;

CREATE TRIGGER IF NOT EXISTS `trg_users_updated` AFTER UPDATE ON `users`
WHEN NEW.`date_updated` IS OLD.`date_updated`
BEGIN
  UPDATE `users` SET `date_updated` = CURRENT_TIMESTAMP WHERE `id` = NEW.`id`;
END;

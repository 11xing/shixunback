-- ============================================================
-- 书舟在线图书借阅管理系统 —— MySQL 8.0 建库与初始化脚本
-- 依据《项目二-书舟-需求与设计(修订版).docx》第五章、第十五章设计
-- 编码：utf8mb4 / 引擎：InnoDB
-- 演示账号密码统一为 123456（BCrypt 摘要，可按需替换）
-- 包含：17 张业务表、主键/外键/唯一约束/检查约束/索引、角色权限、
--       借阅规则、分类标签、不同库存状态图书及示例业务数据
-- ============================================================

CREATE DATABASE IF NOT EXISTS `shuzhou`
  DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE `shuzhou`;
SET NAMES utf8mb4;
SET FOREIGN_KEY_CHECKS = 0;

-- 按外键依赖倒序清理，脚本可重复执行
DROP TABLE IF EXISTS `damage`;
DROP TABLE IF EXISTS `operation_log`;
DROP TABLE IF EXISTS `credit_log`;
DROP TABLE IF EXISTS `message`;
DROP TABLE IF EXISTS `reservation`;
DROP TABLE IF EXISTS `loan`;
DROP TABLE IF EXISTS `book_tag`;
DROP TABLE IF EXISTS `book`;
DROP TABLE IF EXISTS `tag`;
DROP TABLE IF EXISTS `book_category`;
DROP TABLE IF EXISTS `borrow_rule`;
DROP TABLE IF EXISTS `admin_scope`;
DROP TABLE IF EXISTS `role_permission`;
DROP TABLE IF EXISTS `user_role`;
DROP TABLE IF EXISTS `permission`;
DROP TABLE IF EXISTS `role`;
DROP TABLE IF EXISTS `user`;

SET FOREIGN_KEY_CHECKS = 1;

-- ------------------------------------------------------------
-- 1. 用户与 RBAC 权限
-- ------------------------------------------------------------
CREATE TABLE `user` (
  `id`            BIGINT      NOT NULL AUTO_INCREMENT COMMENT '用户主键',
  `student_no`    VARCHAR(32) NOT NULL COMMENT '学号（登录标识，唯一）',
  `email`         VARCHAR(128) NOT NULL COMMENT '邮箱（唯一）',
  `name`          VARCHAR(64) NOT NULL COMMENT '姓名',
  `password_hash` VARCHAR(100) NOT NULL COMMENT '密码摘要（BCrypt）',
  `reader_type`   ENUM('UNDERGRAD','GRAD','TEACHER','JUNIOR') NOT NULL DEFAULT 'UNDERGRAD' COMMENT '读者类型：本科生/研究生/教师/专科生，仅决定借阅规则',
  `credit_score`  INT         NOT NULL DEFAULT 100 COMMENT '信用分 0~100，低于 60 禁止新增借阅与预约',
  `avatar_url`    VARCHAR(255) DEFAULT NULL COMMENT '头像地址',
  `college`       VARCHAR(64) DEFAULT NULL COMMENT '学院',
  `grade`         VARCHAR(32) DEFAULT NULL COMMENT '年级',
  `created_at`    DATETIME    NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at`    DATETIME    NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_user_student_no` (`student_no`),
  UNIQUE KEY `uk_user_email` (`email`),
  KEY `idx_user_reader_type` (`reader_type`),
  KEY `idx_user_college_grade` (`college`, `grade`),
  CONSTRAINT `chk_user_credit` CHECK (`credit_score` BETWEEN 0 AND 100)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='用户表（读者与管理员共用，功能权限由 RBAC 关联表决定）';

CREATE TABLE `role` (
  `id`          BIGINT       NOT NULL AUTO_INCREMENT,
  `code`        VARCHAR(32)  NOT NULL COMMENT '角色编码：READER/LIBRARY_ADMIN/SUPER_ADMIN',
  `name`        VARCHAR(64)  NOT NULL COMMENT '角色名称',
  `description` VARCHAR(255) DEFAULT NULL,
  `created_at`  DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_role_code` (`code`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='系统角色表';

CREATE TABLE `permission` (
  `id`         BIGINT       NOT NULL AUTO_INCREMENT,
  `code`       VARCHAR(64)  NOT NULL COMMENT '权限码，如 API_ADMIN_BOOK_MANAGE',
  `name`       VARCHAR(64)  NOT NULL COMMENT '权限名称',
  `type`       ENUM('MENU','BUTTON','API') NOT NULL COMMENT '菜单/按钮/接口权限',
  `description` VARCHAR(255) DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_permission_code` (`code`),
  KEY `idx_permission_type` (`type`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='权限表（菜单、按钮、接口）';

CREATE TABLE `user_role` (
  `user_id` BIGINT NOT NULL,
  `role_id` BIGINT NOT NULL,
  PRIMARY KEY (`user_id`, `role_id`),
  KEY `idx_user_role_role` (`role_id`),
  CONSTRAINT `fk_ur_user` FOREIGN KEY (`user_id`) REFERENCES `user` (`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_ur_role` FOREIGN KEY (`role_id`) REFERENCES `role` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='用户角色关联表';

CREATE TABLE `role_permission` (
  `role_id`       BIGINT NOT NULL,
  `permission_id` BIGINT NOT NULL,
  PRIMARY KEY (`role_id`, `permission_id`),
  KEY `idx_rp_permission` (`permission_id`),
  CONSTRAINT `fk_rp_role` FOREIGN KEY (`role_id`) REFERENCES `role` (`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_rp_permission` FOREIGN KEY (`permission_id`) REFERENCES `permission` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='角色权限关联表';

CREATE TABLE `admin_scope` (
  `user_id`    BIGINT NOT NULL COMMENT '管理员用户 id',
  `scope_type` ENUM('ALL','LIBRARY','DEPARTMENT','FLOOR') NOT NULL DEFAULT 'ALL' COMMENT '数据范围类型',
  `scope_value` VARCHAR(64) DEFAULT NULL COMMENT '具体书库/院系/楼层，ALL 时为空',
  PRIMARY KEY (`user_id`),
  CONSTRAINT `fk_scope_user` FOREIGN KEY (`user_id`) REFERENCES `user` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='管理员数据管辖范围（超级管理员不受限制）';

-- ------------------------------------------------------------
-- 2. 借阅规则、分类与标签
-- ------------------------------------------------------------
CREATE TABLE `borrow_rule` (
  `reader_type`           ENUM('UNDERGRAD','GRAD','TEACHER','JUNIOR') NOT NULL COMMENT '读者类型：本科生/研究生/教师/专科生',
  `max_borrow`            INT NOT NULL COMMENT '最大在借册数',
  `loan_days`             INT NOT NULL COMMENT '借期（天）',
  `max_renew`             INT NOT NULL DEFAULT 1 COMMENT '最大续借次数',
  `renew_days`            INT NOT NULL DEFAULT 15 COMMENT '每次续借延长（天）',
  `reserve_hold_days`     INT NOT NULL DEFAULT 3 COMMENT '预约到馆保留（天）',
  `overdue_credit_deduct` INT NOT NULL DEFAULT 2 COMMENT '逾期每天扣信用分',
  `updated_at`            DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`reader_type`),
  CONSTRAINT `chk_rule_positive` CHECK (`max_borrow` > 0 AND `loan_days` > 0
      AND `max_renew` >= 0 AND `renew_days` >= 0
      AND `reserve_hold_days` > 0 AND `overdue_credit_deduct` >= 0)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='按读者类型配置的借阅规则表';

CREATE TABLE `book_category` (
  `id`        BIGINT      NOT NULL AUTO_INCREMENT,
  `parent_id` BIGINT      DEFAULT NULL COMMENT '父分类 id，NULL 为一级分类',
  `name`      VARCHAR(64) NOT NULL COMMENT '分类名称',
  `code`      VARCHAR(32) NOT NULL COMMENT '分类编码',
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_category_code` (`code`),
  KEY `idx_category_parent` (`parent_id`),
  CONSTRAINT `fk_category_parent` FOREIGN KEY (`parent_id`) REFERENCES `book_category` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='图书多级分类表';

CREATE TABLE `tag` (
  `id`   BIGINT      NOT NULL AUTO_INCREMENT,
  `name` VARCHAR(64) NOT NULL COMMENT '标签名称',
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_tag_name` (`name`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='图书标签表';

-- ------------------------------------------------------------
-- 3. 图书与库存（总量 = 可借量 + 预约保留量 + 在借记录数）
-- ------------------------------------------------------------
CREATE TABLE `book` (
  `id`            BIGINT       NOT NULL AUTO_INCREMENT,
  `isbn`          VARCHAR(32)  NOT NULL COMMENT 'ISBN',
  `title`         VARCHAR(200) NOT NULL COMMENT '书名',
  `author`        VARCHAR(100) NOT NULL COMMENT '作者',
  `summary`       TEXT         DEFAULT NULL COMMENT '内容简介',
  `category_id`   BIGINT       DEFAULT NULL COMMENT '主分类',
  `total_qty`     INT          NOT NULL DEFAULT 0 COMMENT '总量',
  `available_qty` INT          NOT NULL DEFAULT 0 COMMENT '可借量（在馆量）',
  `reserved_qty`  INT          NOT NULL DEFAULT 0 COMMENT '预约保留量（READY 状态占用）',
  `status`        ENUM('ACTIVE','OFF_SHELF') NOT NULL DEFAULT 'ACTIVE' COMMENT '上架/下架',
  `cover_url`     VARCHAR(255) DEFAULT NULL COMMENT '封面地址',
  `version`       INT          NOT NULL DEFAULT 0 COMMENT '乐观锁版本号',
  `department`    VARCHAR(64)  DEFAULT NULL COMMENT '所属院系/书库（数据权限）',
  `floor`         VARCHAR(32)  DEFAULT NULL COMMENT '所在楼层（数据权限）',
  `created_at`    DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at`    DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_book_isbn` (`isbn`),
  KEY `idx_book_list` (`status`, `category_id`, `available_qty`),
  KEY `idx_book_scope` (`department`, `floor`),
  FULLTEXT KEY `ft_book_keyword` (`title`, `author`, `isbn`),
  CONSTRAINT `fk_book_category` FOREIGN KEY (`category_id`) REFERENCES `book_category` (`id`),
  CONSTRAINT `chk_book_qty` CHECK (`total_qty` >= 0 AND `available_qty` >= 0
      AND `reserved_qty` >= 0 AND `available_qty` + `reserved_qty` <= `total_qty`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='图书书目与库存表';

CREATE TABLE `book_tag` (
  `book_id` BIGINT NOT NULL,
  `tag_id`  BIGINT NOT NULL,
  PRIMARY KEY (`book_id`, `tag_id`),
  KEY `idx_book_tag_tag` (`tag_id`),
  CONSTRAINT `fk_bt_book` FOREIGN KEY (`book_id`) REFERENCES `book` (`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_bt_tag` FOREIGN KEY (`tag_id`) REFERENCES `tag` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='图书标签关联表';

-- ------------------------------------------------------------
-- 4. 借阅、预约与库存一致性约束
-- ------------------------------------------------------------
CREATE TABLE `loan` (
  `id`                 BIGINT NOT NULL AUTO_INCREMENT,
  `user_id`            BIGINT NOT NULL COMMENT '读者',
  `book_id`            BIGINT NOT NULL COMMENT '图书',
  `status`             ENUM('BORROWING','RETURNED') NOT NULL DEFAULT 'BORROWING',
  `borrowed_at`        DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '借书时间',
  `due_at`             DATETIME NOT NULL COMMENT '应还时间',
  `returned_at`        DATETIME DEFAULT NULL COMMENT '归还时间（未归还为空）',
  `renew_count`        INT      NOT NULL DEFAULT 0 COMMENT '续借次数',
  `last_overdue_date`  DATE     DEFAULT NULL COMMENT '最近一次逾期扣分日期（按日幂等）',
  -- 同一读者同一书目只能有一条 BORROWING 记录：利用生成列实现部分唯一约束
  `active_loan_key`    VARCHAR(64)
      GENERATED ALWAYS AS (IF(`status` = 'BORROWING', CONCAT(`user_id`, '-', `book_id`), NULL)) STORED,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_active_loan` (`active_loan_key`),
  KEY `idx_loan_user_status` (`user_id`, `status`, `borrowed_at`),
  KEY `idx_loan_book_status` (`book_id`, `status`),
  KEY `idx_loan_overdue_scan` (`status`, `due_at`),
  CONSTRAINT `fk_loan_user` FOREIGN KEY (`user_id`) REFERENCES `user` (`id`),
  CONSTRAINT `fk_loan_book` FOREIGN KEY (`book_id`) REFERENCES `book` (`id`),
  CONSTRAINT `chk_loan_renew` CHECK (`renew_count` >= 0)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='借阅记录表（状态仅允许 BORROWING -> RETURNED）';

CREATE TABLE `reservation` (
  `id`           BIGINT NOT NULL AUTO_INCREMENT,
  `user_id`      BIGINT NOT NULL COMMENT '预约读者',
  `book_id`      BIGINT NOT NULL COMMENT '预约图书',
  `reserve_time` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '预约时间，排队依据',
  `status`       ENUM('WAITING','READY','FULFILLED','EXPIRED','CANCELLED') NOT NULL DEFAULT 'WAITING',
  `expire_time`  DATETIME DEFAULT NULL COMMENT 'READY 状态的到馆借阅截止时间',
  `notify_time`  DATETIME DEFAULT NULL COMMENT '到馆通知时间',
  `handled_at`   DATETIME DEFAULT NULL COMMENT '完成/超时/取消时间',
  -- 同一读者同一书目只能有一条 WAITING/READY 预约
  `active_res_key` VARCHAR(64)
      GENERATED ALWAYS AS (IF(`status` IN ('WAITING','READY'), CONCAT(`user_id`, '-', `book_id`), NULL)) STORED,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_active_reservation` (`active_res_key`),
  KEY `idx_res_queue` (`book_id`, `status`, `reserve_time`),
  KEY `idx_res_user_status` (`user_id`, `status`),
  KEY `idx_res_expire` (`status`, `expire_time`),
  CONSTRAINT `fk_res_user` FOREIGN KEY (`user_id`) REFERENCES `user` (`id`),
  CONSTRAINT `fk_res_book` FOREIGN KEY (`book_id`) REFERENCES `book` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='预约队列表（WAITING -> READY -> FULFILLED / EXPIRED / CANCELLED）';

-- ------------------------------------------------------------
-- 5. 消息、信用流水、审计日志、报损遗失
-- ------------------------------------------------------------
CREATE TABLE `message` (
  `id`         BIGINT NOT NULL AUTO_INCREMENT,
  `user_id`    BIGINT NOT NULL COMMENT '接收人',
  `title`      VARCHAR(128) NOT NULL,
  `content`    VARCHAR(500) NOT NULL,
  `type`       ENUM('RESERVATION_SUCCESS','RESERVATION_READY','DUE_SOON','OVERDUE','BOOK_OFF_SHELF','SYSTEM') NOT NULL,
  `is_read`    TINYINT(1) NOT NULL DEFAULT 0 COMMENT '0 未读 / 1 已读',
  `created_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_msg_user_read` (`user_id`, `is_read`, `created_at`),
  CONSTRAINT `fk_msg_user` FOREIGN KEY (`user_id`) REFERENCES `user` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='站内消息表';

CREATE TABLE `credit_log` (
  `id`            BIGINT NOT NULL AUTO_INCREMENT,
  `user_id`       BIGINT NOT NULL COMMENT '读者',
  `loan_id`       BIGINT DEFAULT NULL COMMENT '关联借阅记录（逾期扣分用）',
  `change_amount` INT    NOT NULL COMMENT '信用分变化量，负数为扣分、正数为恢复',
  `reason`        VARCHAR(64) NOT NULL COMMENT 'OVERDUE / RESERVE_NO_SHOW / DAMAGE / LOST / RESTORE / INIT / SYSTEM',
  `change_type`   VARCHAR(32) NOT NULL COMMENT '幂等业务类型，如 OVERDUE_DAILY',
  `biz_date`      DATE   DEFAULT NULL COMMENT '业务归属日期，与 loan_id、change_type 联合保证逾期按日只扣一次',
  `description`   VARCHAR(255) DEFAULT NULL COMMENT '说明',
  `created_at`    DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_credit_idempotent` (`loan_id`, `biz_date`, `change_type`),
  KEY `idx_credit_user_time` (`user_id`, `created_at`),
  CONSTRAINT `fk_credit_user` FOREIGN KEY (`user_id`) REFERENCES `user` (`id`),
  CONSTRAINT `fk_credit_loan` FOREIGN KEY (`loan_id`) REFERENCES `loan` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='信用分变更流水表';

CREATE TABLE `operation_log` (
  `id`          BIGINT NOT NULL AUTO_INCREMENT,
  `user_id`     BIGINT DEFAULT NULL COMMENT '操作人',
  `role_code`   VARCHAR(32) DEFAULT NULL COMMENT '操作时的角色编码',
  `module`      VARCHAR(64) NOT NULL COMMENT '模块：BOOK/LOAN/RESERVATION/RULE/ROLE/DAMAGE/CREDIT 等',
  `action`      VARCHAR(64) NOT NULL COMMENT '动作：ADD/EDIT/OFF_SHELF/BORROW/RETURN/CANCEL/UPDATE 等',
  `target_type` VARCHAR(64) DEFAULT NULL COMMENT '目标对象类型',
  `target_id`   BIGINT DEFAULT NULL COMMENT '目标对象 id',
  `ip`          VARCHAR(64) DEFAULT NULL,
  `detail`      TEXT DEFAULT NULL COMMENT '操作详情或异常拦截说明',
  `created_at`  DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_oplog_user_time` (`user_id`, `created_at`),
  KEY `idx_oplog_module_time` (`module`, `created_at`),
  CONSTRAINT `fk_oplog_user` FOREIGN KEY (`user_id`) REFERENCES `user` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='操作审计日志表';

CREATE TABLE `damage` (
  `id`            BIGINT NOT NULL AUTO_INCREMENT,
  `loan_id`       BIGINT DEFAULT NULL COMMENT '关联借阅记录',
  `user_id`       BIGINT NOT NULL COMMENT '报备/责任读者',
  `book_id`       BIGINT NOT NULL COMMENT '图书',
  `type`          ENUM('DAMAGE','LOST') NOT NULL COMMENT '报损 / 遗失',
  `description`   VARCHAR(500) DEFAULT NULL COMMENT '情况说明',
  `compensation`  DECIMAL(10,2) NOT NULL DEFAULT 0.00 COMMENT '赔偿金额',
  `status`        ENUM('PENDING','CONFIRMED') NOT NULL DEFAULT 'PENDING',
  `handled_by`    BIGINT DEFAULT NULL COMMENT '确认处理的管理员',
  `handled_at`    DATETIME DEFAULT NULL COMMENT '处理时间',
  `created_at`    DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_damage_status` (`status`, `created_at`),
  KEY `idx_damage_book` (`book_id`),
  CONSTRAINT `fk_damage_loan` FOREIGN KEY (`loan_id`) REFERENCES `loan` (`id`),
  CONSTRAINT `fk_damage_user` FOREIGN KEY (`user_id`) REFERENCES `user` (`id`),
  CONSTRAINT `fk_damage_book` FOREIGN KEY (`book_id`) REFERENCES `book` (`id`),
  CONSTRAINT `fk_damage_handler` FOREIGN KEY (`handled_by`) REFERENCES `user` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='图书报损与遗失登记表';

-- ============================================================
-- 初始化演示数据
-- ============================================================

-- 角色
INSERT INTO `role` (`id`, `code`, `name`, `description`) VALUES
(1, 'READER',        '读者',       '借阅、还书、预约、续借、消息与信用查询'),
(2, 'LIBRARY_ADMIN', '图书管理员', '馆藏维护与日常借阅事务，受 admin_scope 数据范围限制'),
(3, 'SUPER_ADMIN',   '超级管理员', '全部权限，含角色权限、借阅规则、数据范围与信用恢复');

-- 权限（菜单 / 按钮 / 接口）
INSERT INTO `permission` (`id`, `code`, `name`, `type`) VALUES
(1,  'MENU_BOOK',                '图书检索',       'MENU'),
(2,  'MENU_MY',                  '个人中心',       'MENU'),
(3,  'MENU_ADMIN_BOOK',          '图书管理',       'MENU'),
(4,  'MENU_ADMIN_RESERVATION',   '预约管理',       'MENU'),
(5,  'MENU_ADMIN_DAMAGE',        '报损遗失',       'MENU'),
(6,  'MENU_ADMIN_STATS',         '数据统计',       'MENU'),
(7,  'MENU_ADMIN_LOG',           '操作日志',       'MENU'),
(8,  'MENU_ADMIN_SYSTEM',        '权限与规则',     'MENU'),
(9,  'BTN_BOOK_BORROW',          '借书',           'BUTTON'),
(10, 'BTN_BOOK_RESERVE',         '预约',           'BUTTON'),
(11, 'BTN_LOAN_RETURN',          '还书',           'BUTTON'),
(12, 'BTN_LOAN_RENEW',           '续借',           'BUTTON'),
(13, 'BTN_ADMIN_BOOK_ADD',       '新增图书',       'BUTTON'),
(14, 'BTN_ADMIN_BOOK_EDIT',      '编辑图书',       'BUTTON'),
(15, 'BTN_ADMIN_BOOK_OFF_SHELF', '图书下架',       'BUTTON'),
(16, 'BTN_ADMIN_RES_CANCEL',     '取消预约',       'BUTTON'),
(17, 'BTN_ADMIN_CREDIT_RESTORE', '恢复信用分',     'BUTTON'),
(18, 'API_LOAN_CREATE',          '借书接口',       'API'),
(19, 'API_LOAN_RETURN',          '还书接口',       'API'),
(20, 'API_LOAN_RENEW',           '续借接口',       'API'),
(21, 'API_RESERVATION_CREATE',   '预约接口',       'API'),
(22, 'API_RESERVATION_CANCEL',   '取消预约接口',   'API'),
(23, 'API_ADMIN_BOOK_MANAGE',    '图书管理接口',   'API'),
(24, 'API_ADMIN_RULE_MANAGE',    '规则管理接口',   'API'),
(25, 'API_ADMIN_ROLE_MANAGE',    '角色权限接口',   'API'),
(26, 'API_ADMIN_SCOPE_MANAGE',   '数据范围接口',   'API'),
(27, 'API_ADMIN_STATS_VIEW',     '统计接口',       'API'),
(28, 'API_ADMIN_LOG_VIEW',       '日志接口',       'API');

-- 角色权限分配（SUPER_ADMIN 拥有全部）
INSERT INTO `role_permission` (`role_id`, `permission_id`)
SELECT 1, `id` FROM `permission` WHERE `code` IN
('MENU_BOOK','MENU_MY','BTN_BOOK_BORROW','BTN_BOOK_RESERVE','BTN_LOAN_RETURN','BTN_LOAN_RENEW',
 'API_LOAN_CREATE','API_LOAN_RETURN','API_LOAN_RENEW','API_RESERVATION_CREATE','API_RESERVATION_CANCEL');

INSERT INTO `role_permission` (`role_id`, `permission_id`)
SELECT 2, `id` FROM `permission` WHERE `code` IN
('MENU_BOOK','MENU_MY','BTN_BOOK_BORROW','BTN_BOOK_RESERVE','BTN_LOAN_RETURN','BTN_LOAN_RENEW',
 'API_LOAN_CREATE','API_LOAN_RETURN','API_LOAN_RENEW','API_RESERVATION_CREATE','API_RESERVATION_CANCEL',
 'MENU_ADMIN_BOOK','MENU_ADMIN_RESERVATION','MENU_ADMIN_DAMAGE','MENU_ADMIN_STATS','MENU_ADMIN_LOG',
 'BTN_ADMIN_BOOK_ADD','BTN_ADMIN_BOOK_EDIT','BTN_ADMIN_BOOK_OFF_SHELF','BTN_ADMIN_RES_CANCEL',
 'API_ADMIN_BOOK_MANAGE','API_ADMIN_STATS_VIEW','API_ADMIN_LOG_VIEW');

INSERT INTO `role_permission` (`role_id`, `permission_id`) SELECT 3, `id` FROM `permission`;

-- 用户（演示密码 123456，BCrypt 哈希）
INSERT INTO `user` (`id`, `student_no`, `email`, `name`, `password_hash`, `reader_type`, `credit_score`, `college`, `grade`) VALUES
(1, 'A00001',  'super@shuzhou.edu',    '超级管理员', '$2a$10$gAysnNzOOtlJ6C07RBTCoerxwp1.vKl38r2AWDszPCONOskC/D4VK', 'TEACHER',   100, '图书馆',     '管理员'),
(2, 'A00002',  'lib@shuzhou.edu',      '图书管理员', '$2a$10$gAysnNzOOtlJ6C07RBTCoerxwp1.vKl38r2AWDszPCONOskC/D4VK', 'TEACHER',   100, '图书馆',     '管理员'),
(3, '20230101','undergrad@shuzhou.edu','林小雨',     '$2a$10$gAysnNzOOtlJ6C07RBTCoerxwp1.vKl38r2AWDszPCONOskC/D4VK', 'UNDERGRAD',  96, '计算机学院', '2023级'),
(4, '20220102','grad@shuzhou.edu',     '周贤宜',     '$2a$10$gAysnNzOOtlJ6C07RBTCoerxwp1.vKl38r2AWDszPCONOskC/D4VK', 'GRAD',      100, '文学院',     '2022级'),
(5, '20190001','teacher@shuzhou.edu',  '余老师',     '$2a$10$gAysnNzOOtlJ6C07RBTCoerxwp1.vKl38r2AWDszPCONOskC/D4VK', 'TEACHER',   100, '计算机学院', '教师'),
(6, '20240103','junior@shuzhou.edu',   '陈知微',     '$2a$10$gAysnNzOOtlJ6C07RBTCoerxwp1.vKl38r2AWDszPCONOskC/D4VK', 'JUNIOR',    100, '计算机学院', '2024级');

INSERT INTO `user_role` (`user_id`, `role_id`) VALUES
(1, 3), (2, 2), (3, 1), (4, 1), (5, 1), (6, 1);

INSERT INTO `admin_scope` (`user_id`, `scope_type`, `scope_value`) VALUES
(1, 'ALL', NULL),
(2, 'DEPARTMENT', '计算机学院');

-- 借阅规则
INSERT INTO `borrow_rule` (`reader_type`, `max_borrow`, `loan_days`, `max_renew`, `renew_days`, `reserve_hold_days`, `overdue_credit_deduct`) VALUES
('UNDERGRAD', 5,  30, 1, 15, 3, 2),
('GRAD',      8,  60, 1, 15, 3, 2),
('TEACHER',  10,  90, 1, 15, 3, 2),
('JUNIOR',    4,  30, 1, 15, 3, 2);

-- 多级分类
INSERT INTO `book_category` (`id`, `parent_id`, `name`, `code`) VALUES
(1, NULL, '计算机科学', 'CS'),
(2, 1,    '软件工程',   'SE'),
(3, NULL, '文学',       'LIT'),
(4, 3,    '中国文学',   'CN_LIT'),
(5, NULL, '理学',       'SCI');

-- 标签
INSERT INTO `tag` (`id`, `name`) VALUES
(1, '教材'), (2, '科幻'), (3, '经典'), (4, '工具书');

-- 图书（覆盖：充足库存 / 零库存 / 预约保留 / 排队中 / 已下架 五种状态）
INSERT INTO `book` (`id`, `isbn`, `title`, `author`, `summary`, `category_id`,
                    `total_qty`, `available_qty`, `reserved_qty`, `status`, `department`, `floor`) VALUES
(1, '9787111544937', 'Java核心技术 卷I', 'Cay S. Horstmann', 'Java 语言核心特性与标准库详解', 2, 3, 3, 0, 'ACTIVE',   '计算机学院', '2F'),
(2, '9787020002207', '三体',             '刘慈欣',           '地球往事三部曲之一，科幻经典',     4, 2, 0, 0, 'ACTIVE',   '文学院',     '3F'),
(3, '9787020024759', '活着',             '余华',             '当代文学代表作',                   4, 2, 0, 1, 'ACTIVE',   '文学院',     '3F'),
(4, '9787115428028', '算法导论',         'Thomas H. Cormen','算法与数据结构权威教材',           2, 1, 0, 0, 'ACTIVE',   '计算机学院', '2F'),
(5, '9787302362558', '数据结构（C语言版）','严蔚敏',          '数据结构经典教材（待处理下架）',   2, 1, 1, 0, 'OFF_SHELF','计算机学院', '2F');

INSERT INTO `book_tag` (`book_id`, `tag_id`) VALUES
(1, 1), (1, 4), (2, 2), (3, 3), (4, 1), (5, 1);

-- 借阅记录
-- 库存核对：book2 在借 2 册；book3 在借 1 + 预约保留 1；book4 在借 1；book5 已还 1、下架且可借 1
INSERT INTO `loan` (`id`, `user_id`, `book_id`, `status`, `borrowed_at`, `due_at`, `returned_at`, `renew_count`, `last_overdue_date`) VALUES
(1, 3, 2, 'BORROWING', NOW() - INTERVAL 20 DAY, NOW() + INTERVAL 10 DAY, NULL, 0, NULL),
(2, 4, 2, 'BORROWING', NOW() - INTERVAL 5 DAY,  NOW() + INTERVAL 55 DAY, NULL, 0, NULL),
(3, 5, 3, 'BORROWING', NOW() - INTERVAL 10 DAY, NOW() + INTERVAL 80 DAY, NULL, 0, NULL),
(4, 3, 4, 'BORROWING', NOW() - INTERVAL 32 DAY, NOW() - INTERVAL 2 DAY,  NULL, 0, CURDATE()),
(5, 4, 5, 'RETURNED',  NOW() - INTERVAL 40 DAY, NOW() - INTERVAL 10 DAY, NOW() - INTERVAL 15 DAY, 1, NULL);

-- 预约队列（book3 有 READY 到馆待借，book4 有 WAITING 排队）
INSERT INTO `reservation` (`id`, `user_id`, `book_id`, `reserve_time`, `status`, `expire_time`, `notify_time`, `handled_at`) VALUES
(1, 4, 3, NOW() - INTERVAL 10 DAY, 'READY',   NOW() + INTERVAL 3 DAY, NOW() - INTERVAL 1 DAY, NULL),
(2, 5, 4, NOW() - INTERVAL 1 DAY,  'WAITING', NULL,                   NULL,                   NULL);

-- 站内消息
INSERT INTO `message` (`id`, `user_id`, `title`, `content`, `type`, `is_read`) VALUES
(1, 4, '到馆可借',     '您预约的《活着》已到馆，请在 3 天内到馆办理借阅。', 'RESERVATION_READY',   0),
(2, 5, '预约成功',     '您已成功预约《算法导论》，当前处于排队中。',        'RESERVATION_SUCCESS', 0),
(3, 3, '借阅逾期提醒', '您借阅的《算法导论》已逾期，请尽快归还。',          'OVERDUE',             0),
(4, 3, '到期提醒',     '您借阅的《三体》即将到期，请注意归还时间。',        'DUE_SOON',            1),
(5, 3, '系统消息',     '欢迎使用书舟在线图书借阅管理系统。',                'SYSTEM',              1);

-- 信用分流水（loan 4 逾期两天，每日 -2，合计 -4，与林小雨信用分 96 对应）
INSERT INTO `credit_log` (`user_id`, `loan_id`, `change_amount`, `reason`, `change_type`, `biz_date`, `description`) VALUES
(3, 4, -2, 'OVERDUE', 'OVERDUE_DAILY', CURDATE() - INTERVAL 1 DAY, '《算法导论》逾期扣分（第 1 天）'),
(3, 4, -2, 'OVERDUE', 'OVERDUE_DAILY', CURDATE(),                 '《算法导论》逾期扣分（第 2 天）');

-- 操作审计日志示例
INSERT INTO `operation_log` (`user_id`, `role_code`, `module`, `action`, `target_type`, `target_id`, `ip`, `detail`) VALUES
(1, 'SUPER_ADMIN',   'BOOK', 'ADD',       'BOOK',        1, '127.0.0.1', '新增《Java核心技术 卷I》3 册并上架'),
(2, 'LIBRARY_ADMIN', 'BOOK', 'OFF_SHELF', 'BOOK',        5, '127.0.0.1', '下架《数据结构（C语言版）》，保留历史借阅记录'),
(3, 'READER',        'LOAN', 'BORROW',    'LOAN',        1, '127.0.0.1', '借阅《三体》'),
(1, 'SUPER_ADMIN',   'RULE', 'UPDATE',    'BORROW_RULE', 3, '127.0.0.1', '配置教师借期 90 天、最多在借 10 册');

-- 报损/遗失登记示例（待管理员确认）
INSERT INTO `damage` (`loan_id`, `user_id`, `book_id`, `type`, `description`, `compensation`, `status`) VALUES
(5, 4, 5, 'DAMAGE', '封面轻微破损，待管理员核验处理', 5.00, 'PENDING');

-- ============================================================
-- 常用核对 SQL（注释保留，方便验收时直接执行）
-- ============================================================
-- 1) 库存一致性核对：每条应返回 0 行差异
-- SELECT b.id, b.title, b.total_qty, b.available_qty, b.reserved_qty,
--        (SELECT COUNT(*) FROM loan l WHERE l.book_id = b.id AND l.status = 'BORROWING') AS borrowing_cnt,
--        b.total_qty - (b.available_qty + b.reserved_qty
--          + (SELECT COUNT(*) FROM loan l WHERE l.book_id = b.id AND l.status = 'BORROWING')) AS diff
-- FROM book b HAVING diff <> 0;
--
-- 2) 预约队列（按书 + 状态 + 排队时间升序）
-- SELECT r.id, r.book_id, r.user_id, r.status, r.reserve_time, r.expire_time
-- FROM reservation r ORDER BY r.book_id, FIELD(r.status,'READY','WAITING'), r.reserve_time;
--
-- 3) 馆藏汇总（JDBC 演示查询口径）
-- SELECT COUNT(*) AS book_kinds, SUM(total_qty) AS total_copies,
--        SUM(available_qty) AS available_copies, SUM(reserved_qty) AS reserved_copies,
--        SUM(total_qty - available_qty - reserved_qty) AS borrowing_copies
-- FROM book;

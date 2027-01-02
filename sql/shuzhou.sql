CREATE DATABASE IF NOT EXISTS shuzhou DEFAULT CHARSET utf8mb4 COLLATE utf8mb4_general_ci;
USE shuzhou;

SET FOREIGN_KEY_CHECKS = 0;
DROP TABLE IF EXISTS damage, operation_log, credit_log, message, reservation,
                     loan, book_tag, book, tag, book_category, borrow_rule,
                     admin_scope, role_permission, user_role, permission, role, `user`;
SET FOREIGN_KEY_CHECKS = 1;

CREATE TABLE `user` (
  id BIGINT NOT NULL AUTO_INCREMENT,
  student_no VARCHAR(20) NOT NULL COMMENT '学号/管理员登录名',
  name VARCHAR(50) NOT NULL,
  email VARCHAR(100) NOT NULL,
  password_hash VARCHAR(128) NOT NULL COMMENT 'BCrypt 摘要，初始密码 123456',
  reader_type VARCHAR(16) NOT NULL DEFAULT 'UNDERGRAD' COMMENT 'UNDERGRAD/GRAD/TEACHER',
  credit_score INT NOT NULL DEFAULT 100,
  avatar_url VARCHAR(255) DEFAULT NULL,
  college VARCHAR(50) DEFAULT NULL,
  grade VARCHAR(20) DEFAULT NULL,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  UNIQUE KEY uk_user_student_no (student_no),
  UNIQUE KEY uk_user_email (email),
  CONSTRAINT chk_user_credit CHECK (credit_score >= 0 AND credit_score <= 100)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='用户表';

CREATE TABLE role (
  id BIGINT NOT NULL AUTO_INCREMENT,
  code VARCHAR(32) NOT NULL,
  name VARCHAR(50) NOT NULL,
  description VARCHAR(255) DEFAULT NULL,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  UNIQUE KEY uk_role_code (code)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='角色表';

CREATE TABLE permission (
  id BIGINT NOT NULL AUTO_INCREMENT,
  code VARCHAR(64) NOT NULL,
  name VARCHAR(50) NOT NULL,
  type VARCHAR(16) NOT NULL DEFAULT 'MENU',
  description VARCHAR(255) DEFAULT NULL,
  PRIMARY KEY (id),
  UNIQUE KEY uk_permission_code (code)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='权限表';

CREATE TABLE user_role (
  user_id BIGINT NOT NULL,
  role_id BIGINT NOT NULL,
  PRIMARY KEY (user_id, role_id),
  CONSTRAINT fk_ur_user FOREIGN KEY (user_id) REFERENCES `user` (id) ON DELETE CASCADE,
  CONSTRAINT fk_ur_role FOREIGN KEY (role_id) REFERENCES role (id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='用户角色关联';

CREATE TABLE role_permission (
  role_id BIGINT NOT NULL,
  permission_id BIGINT NOT NULL,
  PRIMARY KEY (role_id, permission_id),
  CONSTRAINT fk_rp_role FOREIGN KEY (role_id) REFERENCES role (id) ON DELETE CASCADE,
  CONSTRAINT fk_rp_perm FOREIGN KEY (permission_id) REFERENCES permission (id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='角色权限关联';

CREATE TABLE admin_scope (
  user_id BIGINT NOT NULL,
  scope_type VARCHAR(16) NOT NULL DEFAULT 'ALL' COMMENT 'ALL/DEPARTMENT/FLOOR/LIBRARY',
  scope_value VARCHAR(50) DEFAULT NULL,
  PRIMARY KEY (user_id),
  CONSTRAINT fk_scope_user FOREIGN KEY (user_id) REFERENCES `user` (id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='管理员数据管辖范围';

CREATE TABLE borrow_rule (
  reader_type VARCHAR(16) NOT NULL,
  max_borrow INT NOT NULL DEFAULT 5,
  loan_days INT NOT NULL DEFAULT 30,
  renew_days INT NOT NULL DEFAULT 15,
  max_renew INT NOT NULL DEFAULT 1,
  reserve_hold_days INT NOT NULL DEFAULT 3,
  overdue_credit_deduct INT NOT NULL DEFAULT 2,
  updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (reader_type)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='读者类型借阅规则';

CREATE TABLE book_category (
  id BIGINT NOT NULL AUTO_INCREMENT,
  parent_id BIGINT DEFAULT NULL,
  name VARCHAR(50) NOT NULL,
  code VARCHAR(32) NOT NULL,
  PRIMARY KEY (id),
  UNIQUE KEY uk_category_code (code),
  KEY idx_category_parent (parent_id),
  CONSTRAINT fk_category_parent FOREIGN KEY (parent_id) REFERENCES book_category (id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='多级图书分类';

CREATE TABLE tag (
  id BIGINT NOT NULL AUTO_INCREMENT,
  name VARCHAR(30) NOT NULL,
  PRIMARY KEY (id),
  UNIQUE KEY uk_tag_name (name)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='图书标签';

CREATE TABLE book (
  id BIGINT NOT NULL AUTO_INCREMENT,
  isbn VARCHAR(32) DEFAULT NULL,
  title VARCHAR(100) NOT NULL,
  author VARCHAR(100) NOT NULL,
  summary TEXT,
  category_id BIGINT NOT NULL,
  total_qty INT NOT NULL DEFAULT 1,
  available_qty INT NOT NULL DEFAULT 1,
  reserved_qty INT NOT NULL DEFAULT 0 COMMENT 'READY 预约占用量',
  status VARCHAR(16) NOT NULL DEFAULT 'ACTIVE' COMMENT 'ACTIVE/OFF_SHELF',
  cover_url VARCHAR(255) DEFAULT NULL,
  department VARCHAR(50) DEFAULT NULL COMMENT '院系（数据范围维度）',
  floor VARCHAR(20) DEFAULT NULL COMMENT '楼层（数据范围维度）',
  version INT NOT NULL DEFAULT 0 COMMENT '乐观锁版本',
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  KEY idx_book_category (category_id),
  KEY idx_book_status (status),
  KEY idx_book_department (department),
  KEY idx_book_floor (floor),
  CONSTRAINT fk_book_category FOREIGN KEY (category_id) REFERENCES book_category (id),
  CONSTRAINT chk_book_qty CHECK (total_qty >= 0 AND available_qty >= 0 AND reserved_qty >= 0
                                 AND available_qty + reserved_qty <= total_qty)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='图书表：total = available + reserved + 在借数';

CREATE TABLE book_tag (
  book_id BIGINT NOT NULL,
  tag_id BIGINT NOT NULL,
  PRIMARY KEY (book_id, tag_id),
  CONSTRAINT fk_bt_book FOREIGN KEY (book_id) REFERENCES book (id) ON DELETE CASCADE,
  CONSTRAINT fk_bt_tag FOREIGN KEY (tag_id) REFERENCES tag (id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='图书标签关联';

CREATE TABLE loan (
  id BIGINT NOT NULL AUTO_INCREMENT,
  user_id BIGINT NOT NULL,
  book_id BIGINT NOT NULL,
  status VARCHAR(16) NOT NULL DEFAULT 'BORROWING' COMMENT 'BORROWING/RETURNED',
  borrowed_at DATETIME NOT NULL,
  due_at DATETIME NOT NULL,
  returned_at DATETIME DEFAULT NULL,
  renew_count INT NOT NULL DEFAULT 0,
  last_overdue_date DATE DEFAULT NULL,
  PRIMARY KEY (id),
  KEY idx_loan_user_status (user_id, status),
  KEY idx_loan_book_status (book_id, status),
  KEY idx_loan_due_at (due_at),
  CONSTRAINT fk_loan_user FOREIGN KEY (user_id) REFERENCES `user` (id),
  CONSTRAINT fk_loan_book FOREIGN KEY (book_id) REFERENCES book (id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='借阅记录表';

CREATE TABLE reservation (
  id BIGINT NOT NULL AUTO_INCREMENT,
  user_id BIGINT NOT NULL,
  book_id BIGINT NOT NULL,
  reserve_time DATETIME NOT NULL,
  status VARCHAR(16) NOT NULL DEFAULT 'WAITING' COMMENT 'WAITING/READY/FULFILLED/EXPIRED/CANCELLED',
  expire_time DATETIME DEFAULT NULL,
  notify_time DATETIME DEFAULT NULL,
  handled_at DATETIME DEFAULT NULL,
  PRIMARY KEY (id),
  KEY idx_reserve_queue (book_id, status, reserve_time),
  KEY idx_reserve_user (user_id, status),
  CONSTRAINT fk_reserve_user FOREIGN KEY (user_id) REFERENCES `user` (id),
  CONSTRAINT fk_reserve_book FOREIGN KEY (book_id) REFERENCES book (id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='预约队列表';

CREATE TABLE message (
  id BIGINT NOT NULL AUTO_INCREMENT,
  user_id BIGINT NOT NULL,
  title VARCHAR(100) NOT NULL,
  content VARCHAR(500) NOT NULL,
  type VARCHAR(32) NOT NULL,
  is_read TINYINT NOT NULL DEFAULT 0,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  KEY idx_message_user (user_id, is_read, created_at),
  CONSTRAINT fk_message_user FOREIGN KEY (user_id) REFERENCES `user` (id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='站内消息表';

CREATE TABLE credit_log (
  id BIGINT NOT NULL AUTO_INCREMENT,
  user_id BIGINT NOT NULL,
  loan_id BIGINT DEFAULT NULL,
  change_amount INT NOT NULL,
  reason VARCHAR(32) NOT NULL,
  change_type VARCHAR(32) DEFAULT NULL,
  biz_date DATE DEFAULT NULL,
  description VARCHAR(255) DEFAULT NULL,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  UNIQUE KEY uk_credit_idem (loan_id, biz_date, change_type),
  KEY idx_credit_user (user_id, created_at),
  CONSTRAINT fk_credit_user FOREIGN KEY (user_id) REFERENCES `user` (id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='信用分流水表';

CREATE TABLE operation_log (
  id BIGINT NOT NULL AUTO_INCREMENT,
  user_id BIGINT DEFAULT NULL,
  role_code VARCHAR(64) DEFAULT NULL,
  module VARCHAR(50) NOT NULL,
  action VARCHAR(64) NOT NULL,
  target_type VARCHAR(32) DEFAULT NULL,
  target_id BIGINT DEFAULT NULL,
  ip VARCHAR(45) DEFAULT NULL,
  detail VARCHAR(500) DEFAULT NULL,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  KEY idx_log_time (created_at),
  KEY idx_log_module (module)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='操作审计日志表';

CREATE TABLE damage (
  id BIGINT NOT NULL AUTO_INCREMENT,
  loan_id BIGINT NOT NULL,
  user_id BIGINT NOT NULL,
  book_id BIGINT NOT NULL,
  type VARCHAR(16) NOT NULL COMMENT 'DAMAGE/LOST',
  description VARCHAR(500) DEFAULT NULL,
  compensation DECIMAL(10,2) NOT NULL DEFAULT 0.00,
  status VARCHAR(16) NOT NULL DEFAULT 'PENDING' COMMENT 'PENDING/CONFIRMED',
  handled_by BIGINT DEFAULT NULL,
  handled_at DATETIME DEFAULT NULL,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  KEY idx_damage_status (status),
  CONSTRAINT fk_damage_loan FOREIGN KEY (loan_id) REFERENCES loan (id),
  CONSTRAINT fk_damage_user FOREIGN KEY (user_id) REFERENCES `user` (id),
  CONSTRAINT fk_damage_book FOREIGN KEY (book_id) REFERENCES book (id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='报损/遗失登记表';


INSERT INTO role (id, code, name, description) VALUES
(1, 'READER', '读者', '借阅、还书、预约、续借、消息与信用查询'),
(2, 'LIBRARY_ADMIN', '图书管理员', '在管辖范围内维护图书、预约、逾期、报损、统计'),
(3, 'SUPER_ADMIN', '超级管理员', '全部权限与全部数据范围');

INSERT INTO permission (id, code, name, type) VALUES
(1, 'BOOK_VIEW', '查看图书', 'MENU'),
(2, 'BOOK_MANAGE', '图书维护', 'BUTTON'),
(3, 'CATEGORY_MANAGE', '分类标签维护', 'BUTTON'),
(4, 'RULE_MANAGE', '借阅规则配置', 'BUTTON'),
(5, 'RESERVATION_MANAGE', '预约队列管理', 'MENU'),
(6, 'DAMAGE_MANAGE', '报损遗失处理', 'MENU'),
(7, 'STATS_VIEW', '统计报表', 'MENU'),
(8, 'LOG_VIEW', '操作日志', 'MENU'),
(9, 'ROLE_MANAGE', '角色权限配置', 'MENU'),
(10, 'CREDIT_RESTORE', '信用分恢复', 'BUTTON');

INSERT INTO role_permission (role_id, permission_id) VALUES
(1, 1),
(2, 1),(2, 2),(2, 3),(2, 5),(2, 6),(2, 7),(2, 8),(2, 10),
(3, 1),(3, 2),(3, 3),(3, 4),(3, 5),(3, 6),(3, 7),(3, 8),(3, 9),(3, 10);

INSERT INTO `user` (id, student_no, name, email, password_hash, reader_type, credit_score, college, grade) VALUES
(1, 'admin', '超级管理员', 'admin@shuzhou.edu', '$2a$10$Stcpz.OsdJakYKtEKQGeHegq1nNTKeOb0c02TRdfdsQuVl6MaZYMC', 'TEACHER', 100, '图书馆', ''),
(2, 'libadmin', '李馆员', 'libadmin@shuzhou.edu', '$2a$10$Stcpz.OsdJakYKtEKQGeHegq1nNTKeOb0c02TRdfdsQuVl6MaZYMC', 'TEACHER', 100, '图书馆', ''),
(3, '20250101', '张明', '20250101@shuzhou.edu', '$2a$10$Stcpz.OsdJakYKtEKQGeHegq1nNTKeOb0c02TRdfdsQuVl6MaZYMC', 'UNDERGRAD', 96, '计算机学院', '2025'),
(4, '20250102', '李婷', '20250102@shuzhou.edu', '$2a$10$Stcpz.OsdJakYKtEKQGeHegq1nNTKeOb0c02TRdfdsQuVl6MaZYMC', 'UNDERGRAD', 95, '计算机学院', '2025'),
(5, '20250103', '王浩', '20250103@shuzhou.edu', '$2a$10$Stcpz.OsdJakYKtEKQGeHegq1nNTKeOb0c02TRdfdsQuVl6MaZYMC', 'GRAD', 92, '计算机学院', '2024'),
(6, '20250104', '陈欣', '20250104@shuzhou.edu', '$2a$10$Stcpz.OsdJakYKtEKQGeHegq1nNTKeOb0c02TRdfdsQuVl6MaZYMC', 'UNDERGRAD', 88, '文学院', '2025'),
(7, 'T20260001', '周老师', 'zhou@shuzhou.edu', '$2a$10$Stcpz.OsdJakYKtEKQGeHegq1nNTKeOb0c02TRdfdsQuVl6MaZYMC', 'TEACHER', 100, '计算机学院', ''),
(8, '20250105', '赵磊', '20250105@shuzhou.edu', '$2a$10$Stcpz.OsdJakYKtEKQGeHegq1nNTKeOb0c02TRdfdsQuVl6MaZYMC', 'UNDERGRAD', 55, '文学院', '2025');

INSERT INTO user_role (user_id, role_id) VALUES
(1, 3), (2, 2), (3, 1), (4, 1), (5, 1), (6, 1), (7, 1), (8, 1);

INSERT INTO admin_scope (user_id, scope_type, scope_value) VALUES
(1, 'ALL', NULL),
(2, 'DEPARTMENT', '计算机学院');

INSERT INTO borrow_rule (reader_type, max_borrow, loan_days, renew_days, max_renew, reserve_hold_days, overdue_credit_deduct) VALUES
('UNDERGRAD', 5, 30, 15, 1, 3, 2),
('GRAD', 8, 60, 15, 1, 3, 2),
('TEACHER', 10, 90, 15, 1, 3, 2);

INSERT INTO book_category (id, parent_id, name, code) VALUES
(1, NULL, '计算机科学', 'CS'),
(2, 1, '编程语言', 'CS-LANG'),
(3, 2, 'Java', 'CS-JAVA'),
(4, 2, 'Python', 'CS-PY'),
(5, 1, '软件工程', 'CS-SE'),
(6, NULL, '文学艺术', 'LIT'),
(7, 6, '中国文学', 'LIT-CN');

INSERT INTO tag (id, name) VALUES
(1, '编程'), (2, '经典'), (3, '入门'), (4, '算法'), (5, '教材');

INSERT INTO book (id, isbn, title, author, summary, category_id, total_qty, available_qty, reserved_qty, status, department, floor, version) VALUES
(1, '9787111641247', '深入理解Java虚拟机', '周志明', 'JVM 原理与实践', 3, 3, 2, 0, 'ACTIVE', '计算机学院', '3F', 0),
(2, '9787115543057', 'Java核心技术 卷I', 'Cay S. Horstmann', 'Java 基础教程', 3, 2, 0, 1, 'ACTIVE', '计算机学院', '3F', 0),
(3, '9787115428028', 'Python编程：从入门到实践', 'Eric Matthes', 'Python 入门经典', 4, 3, 3, 0, 'ACTIVE', '计算机学院', '3F', 0),
(4, '9787111213826', 'Effective Java', 'Joshua Bloch', 'Java 最佳实践', 3, 2, 1, 0, 'ACTIVE', '计算机学院', '3F', 0),
(5, '9787506365437', '活着', '余华', '中国当代文学', 7, 3, 2, 0, 'ACTIVE', '文学院', '2F', 0),
(6, '9787020002207', '红楼梦', '曹雪芹', '古典名著', 7, 2, 2, 0, 'ACTIVE', '文学院', '2F', 0),
(7, '9787302423287', '算法导论', 'Thomas H. Cormen', '算法经典教材', 5, 2, 2, 0, 'ACTIVE', '计算机学院', '4F', 0),
(8, '9787302362558', '旧版C语言教程', '张三', '已下架旧书', 2, 1, 1, 0, 'OFF_SHELF', '计算机学院', '3F', 0);

INSERT INTO book_tag (book_id, tag_id) VALUES
(1,1),(1,2),(1,4),(2,1),(2,3),(2,5),(3,1),(3,3),
(4,1),(4,2),(5,2),(6,2),(7,4),(7,5),(8,3);

INSERT INTO loan (id, user_id, book_id, status, borrowed_at, due_at, returned_at, renew_count) VALUES
(1, 3, 2, 'BORROWING', '2026-12-29 11:37:18', '2027-01-28 11:37:18', NULL, 0),
(2, 4, 4, 'BORROWING', '2026-12-26 11:37:18', '2027-01-25 11:37:18', NULL, 0),
(3, 5, 1, 'BORROWING', '2026-11-26 11:37:18', '2026-12-26 11:37:18', NULL, 0),
(4, 6, 5, 'BORROWING', '2026-12-28 11:37:18', '2027-01-27 11:37:18', NULL, 0),
(5, 7, 3, 'RETURNED', '2026-11-21 11:37:18', '2027-02-19 11:37:18', '2026-12-21 11:37:18', 1),
(6, 3, 6, 'RETURNED', '2026-12-11 11:37:18', '2027-01-10 11:37:18', '2026-12-19 11:37:18', 0);

INSERT INTO reservation (id, user_id, book_id, reserve_time, status, expire_time, notify_time, handled_at) VALUES
(1, 4, 2, '2026-12-30 11:37:18', 'READY', '2027-01-02 11:37:18', '2026-12-30 11:37:18', NULL),
(2, 5, 2, '2026-12-30 23:37:18', 'WAITING', NULL, NULL, NULL),
(3, 6, 2, '2026-12-31 12:37:18', 'WAITING', NULL, NULL, NULL),
(4, 3, 3, '2026-12-19 11:37:18', 'FULFILLED', NULL, '2026-12-21 11:37:18', '2026-12-22 11:37:18');

INSERT INTO message (user_id, title, content, type, is_read) VALUES
(4, '预约到馆通知', '《Java核心技术 卷I》已到馆，请在保留期内借阅', 'RESERVATION_READY', 0),
(5, '逾期提醒', '《深入理解Java虚拟机》已逾期，请尽快归还', 'OVERDUE', 0),
(3, '到期提醒', '《红楼梦》即将到期', 'DUE_SOON', 1);

INSERT INTO credit_log (user_id, loan_id, change_amount, reason, change_type, biz_date, description) VALUES
(3, 3, -2, 'OVERDUE', 'OVERDUE_DAILY', '2026-12-29', '逾期每日扣分'),
(3, 3, -2, 'OVERDUE', 'OVERDUE_DAILY', '2026-12-30', '逾期每日扣分'),
(4, 2, -5, 'READY_EXPIRED', 'READY_EXPIRED', '2026-12-25', '预约到馆未借'),
(5, 1, -8, 'DAMAGE', 'DAMAGE', '2026-12-23', '图书报损扣分'),
(6, NULL, -12, 'OVERDUE', 'OVERDUE_DAILY', '2026-12-28', '逾期累计扣分'),
(8, NULL, -10, 'OVERDUE', 'OVERDUE_DAILY', '2026-12-26', '逾期扣分'),
(8, NULL, -10, 'OVERDUE', 'OVERDUE_DAILY', '2026-12-27', '逾期扣分'),
(8, NULL, -10, 'OVERDUE', 'OVERDUE_DAILY', '2026-12-28', '逾期扣分'),
(8, NULL, -10, 'OVERDUE', 'OVERDUE_DAILY', '2026-12-29', '逾期扣分'),
(8, NULL, -5, 'READY_EXPIRED', 'READY_EXPIRED', '2026-12-30', '预约超时未借');

INSERT INTO operation_log (user_id, role_code, module, action, target_type, target_id, ip, detail) VALUES
(1, 'SUPER_ADMIN', 'BOOK', 'ADD', 'BOOK', 1, '127.0.0.1', '初始化馆藏'),
(2, 'LIBRARY_ADMIN', 'RESERVATION', 'UPDATE', 'RESERVATION', 1, '127.0.0.1', '预约到馆通知');

INSERT INTO damage (loan_id, user_id, book_id, type, description, compensation, status, handled_by, handled_at) VALUES
(1, 3, 2, 'DAMAGE', '封面破损', 5.00, 'CONFIRMED', 2, '2026-12-24 11:37:18');

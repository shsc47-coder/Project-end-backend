-- ============================================================
--  Rmutt Residence : โครงสร้างฐานข้อมูล (MySQL 5.7+ / MariaDB 10.4+)
--  ใช้ได้ 2 วิธี:
--    1) npm run db:init   (สร้างฐานข้อมูลให้เอง)
--    2) phpMyAdmin: สร้างฐานข้อมูลชื่อ rmutt_residence (utf8mb4_unicode_ci)
--       แล้วเลือกฐานข้อมูลนั้น > Import ไฟล์นี้
-- ============================================================

CREATE TABLE IF NOT EXISTS admins (
  id            INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  username      VARCHAR(50)  NOT NULL UNIQUE,
  password_hash VARCHAR(100) NOT NULL,
  display_name  VARCHAR(100) NOT NULL,
  created_at    TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS rooms (
  id              INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  room_number     VARCHAR(10) NOT NULL UNIQUE,
  floor           TINYINT UNSIGNED NOT NULL,
  building        VARCHAR(20) NOT NULL DEFAULT 'A',
  type            ENUM('เตียงเดี่ยว (Standard)','เตียงคู่ (Deluxe)','ห้องสตูดิโอ (VIP)') NOT NULL,
  price           DECIMAL(10,2) NOT NULL,
  status          ENUM('occupied','vacant','maintenance','cleaning') NOT NULL DEFAULT 'vacant',
  air_conditioner TINYINT(1) NOT NULL DEFAULT 0,
  created_at      TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  INDEX idx_rooms_floor (floor),
  INDEX idx_rooms_status (status)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS residents (
  id                INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  student_id        VARCHAR(20) NULL UNIQUE,
  password_hash     VARCHAR(100) NULL,
  name              VARCHAR(150) NOT NULL,
  gender            ENUM('ชาย','หญิง') NULL,
  faculty           VARCHAR(150) NOT NULL DEFAULT '',
  room_id           INT UNSIGNED NULL,
  phone             VARCHAR(30)  NOT NULL DEFAULT '',
  email             VARCHAR(150) NOT NULL DEFAULT '',
  check_in_date     DATE NULL,
  contract_end_date DATE NULL,
  emergency_contact VARCHAR(255) NOT NULL DEFAULT '',
  is_active         TINYINT(1) NOT NULL DEFAULT 1,
  created_at        TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  INDEX idx_residents_room (room_id),
  CONSTRAINT fk_residents_room FOREIGN KEY (room_id) REFERENCES rooms(id) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS settings (
  id           TINYINT UNSIGNED PRIMARY KEY,           -- มีแถวเดียว id = 1
  elec_rate    DECIMAL(8,2) NOT NULL,
  water_rate   DECIMAL(8,2) NOT NULL,
  common_fee   DECIMAL(10,2) NOT NULL,
  dorm_name    VARCHAR(200) NOT NULL,
  promptpay_id VARCHAR(30)  NOT NULL,
  contact_phone VARCHAR(30) NOT NULL DEFAULT ''
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

INSERT IGNORE INTO settings (id, elec_rate, water_rate, common_fee, dorm_name, promptpay_id, contact_phone)
VALUES (1, 8.00, 18.00, 300.00, 'หอพักนักศึกษา Rmutt Residence (อาคาร A)', '0105556098765', '02 123 4567');

CREATE TABLE IF NOT EXISTS bills (
  id              INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  room_id         INT UNSIGNED NOT NULL,
  resident_id     INT UNSIGNED NULL,
  resident_name   VARCHAR(150) NOT NULL,
  bill_month      VARCHAR(30)  NOT NULL,                -- ข้อความไทยตามหน้าเว็บ เช่น 'กุมภาพันธ์ 2569'
  rent_amount     DECIMAL(10,2) NOT NULL,
  water_prev      DECIMAL(10,2) NOT NULL DEFAULT 0,
  water_curr      DECIMAL(10,2) NOT NULL DEFAULT 0,
  water_unit_rate DECIMAL(8,2)  NOT NULL,
  water_total     DECIMAL(10,2) NOT NULL,
  elec_prev       DECIMAL(10,2) NOT NULL DEFAULT 0,
  elec_curr       DECIMAL(10,2) NOT NULL DEFAULT 0,
  elec_unit_rate  DECIMAL(8,2)  NOT NULL,
  elec_total      DECIMAL(10,2) NOT NULL,
  common_fee      DECIMAL(10,2) NOT NULL DEFAULT 0,
  grand_total     DECIMAL(10,2) NOT NULL,
  status          ENUM('paid','pending_verification','unpaid','overdue') NOT NULL DEFAULT 'unpaid',
  slip_url        VARCHAR(255) NULL,
  paid_at         DATETIME NULL,
  created_at      TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  UNIQUE KEY uq_bill_room_month (room_id, bill_month),
  INDEX idx_bills_status (status),
  INDEX idx_bills_resident (resident_id),
  CONSTRAINT fk_bills_room FOREIGN KEY (room_id) REFERENCES rooms(id),
  CONSTRAINT fk_bills_resident FOREIGN KEY (resident_id) REFERENCES residents(id) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS repair_tickets (
  id            INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  ticket_no     VARCHAR(20) NULL UNIQUE,
  room_id       INT UNSIGNED NOT NULL,
  resident_id   INT UNSIGNED NULL,
  resident_name VARCHAR(150) NOT NULL,
  category      ENUM('ระบบประปา/ห้องน้ำ','ระบบไฟฟ้า/ไฟส่องสว่าง','เครื่องปรับอากาศ','เฟอร์นิเจอร์/ประตูหน้าต่าง','อินเทอร์เน็ต') NOT NULL,
  title         VARCHAR(200) NOT NULL,
  description   TEXT NOT NULL,
  priority      ENUM('ด่วนมาก','ปกติ','รอได้') NOT NULL DEFAULT 'ปกติ',
  status        ENUM('pending','in_progress','completed','cancelled') NOT NULL DEFAULT 'pending',
  technician    VARCHAR(150) NULL,
  reported_at   DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  completed_at  DATETIME NULL,
  INDEX idx_repairs_status (status),
  INDEX idx_repairs_resident (resident_id),
  CONSTRAINT fk_repairs_room FOREIGN KEY (room_id) REFERENCES rooms(id),
  CONSTRAINT fk_repairs_resident FOREIGN KEY (resident_id) REFERENCES residents(id) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS parcels (
  id              INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  room_id         INT UNSIGNED NOT NULL,
  carrier         VARCHAR(100) NOT NULL DEFAULT 'ไม่ระบุ',
  tracking_number VARCHAR(100) NOT NULL,
  status          ENUM('ready_for_pickup','picked_up') NOT NULL DEFAULT 'ready_for_pickup',
  arrived_at      DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  picked_up_at    DATETIME NULL,
  INDEX idx_parcels_room (room_id),
  CONSTRAINT fk_parcels_room FOREIGN KEY (room_id) REFERENCES rooms(id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS notices (
  id               INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  title            VARCHAR(255) NOT NULL,
  message          TEXT NULL,
  type             ENUM('พัสดุมาถึง','แจ้งเตือนบิล','ประกาศซ่อมบำรุง','ทั่วไป') NOT NULL DEFAULT 'ทั่วไป',
  target           ENUM('ทั้งหมด','เฉพาะห้อง','ชั้น 1-4') NOT NULL DEFAULT 'ทั้งหมด',
  target_room_id   INT UNSIGNED NULL,
  total_recipients INT UNSIGNED NOT NULL DEFAULT 0,
  sent_at          DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT fk_notices_room FOREIGN KEY (target_room_id) REFERENCES rooms(id) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS notice_reads (
  notice_id   INT UNSIGNED NOT NULL,
  resident_id INT UNSIGNED NOT NULL,
  read_at     TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (notice_id, resident_id),
  CONSTRAINT fk_nr_notice FOREIGN KEY (notice_id) REFERENCES notices(id) ON DELETE CASCADE,
  CONSTRAINT fk_nr_resident FOREIGN KEY (resident_id) REFERENCES residents(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS chat_conversations (
  id                   INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  resident_id          INT UNSIGNED NOT NULL UNIQUE,    -- 1 ผู้พัก = 1 ห้องแชท
  category             ENUM('แจ้งซ่อม','พัสดุ','การเงิน','กุญแจ/การเข้าห้อง','ทั่วไป') NOT NULL DEFAULT 'ทั่วไป',
  status               ENUM('open','resolved') NOT NULL DEFAULT 'open',
  last_message         VARCHAR(255) NOT NULL DEFAULT '',
  last_time            DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  unread_count_admin   INT UNSIGNED NOT NULL DEFAULT 0,
  unread_count_resident INT UNSIGNED NOT NULL DEFAULT 0,
  CONSTRAINT fk_conv_resident FOREIGN KEY (resident_id) REFERENCES residents(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS chat_messages (
  id              INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  conversation_id INT UNSIGNED NOT NULL,
  sender          ENUM('admin','resident') NOT NULL,
  sender_name     VARCHAR(150) NOT NULL,
  text            TEXT NOT NULL,
  image_url       VARCHAR(255) NULL,
  category        ENUM('repair','parcel','billing','general','key') NULL,
  is_read         TINYINT(1) NOT NULL DEFAULT 0,
  created_at      DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  INDEX idx_msg_conv (conversation_id, id),
  CONSTRAINT fk_msg_conv FOREIGN KEY (conversation_id) REFERENCES chat_conversations(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

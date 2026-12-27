# ฐานข้อมูล

แอปนี้เก็บข้อมูลสองที่

| ที่เก็บ | อยู่ที่ไหน | ใช้ทำอะไร |
|---|---|---|
| PostgreSQL | บนเซิร์ฟเวอร์ | ข้อมูลจริงของทั้งระบบ ทุกคนเห็นตรงกัน |
| SQLite | ในโทรศัพท์แต่ละเครื่อง | สำเนาไว้เปิดดูตอนไม่มีเน็ต และของที่ใช้เฉพาะเครื่อง |

คำที่ต้องรู้: **ตาราง** คือที่เก็บข้อมูลเรื่องหนึ่ง · **PK** (primary key) คือช่องที่ใช้ระบุแถว ไม่ซ้ำกัน · **FK** (foreign key) คือช่องที่ชี้ไปหาแถวในตารางอื่น · **ER diagram** คือแผนภาพบอกว่าตารางไหนเกี่ยวกับตารางไหน

## ER diagram บนเซิร์ฟเวอร์

GitHub แสดงแผนภาพนี้ให้เองเมื่อเปิดไฟล์ ตารางที่มีดอกจัน `*` ในคำอธิบายคือของใหม่ที่ต้องเพิ่ม

```mermaid
erDiagram
    users ||--o{ caregiver_patients : "ดูแล"
    patients ||--o{ caregiver_patients : "มีผู้ดูแล"
    patients ||--o{ device_patients : "ผูกบอร์ด"
    devices ||--o{ device_patients : "ติดตั้งให้"
    patients ||--o{ detection_logs : "เกิดเหตุ"
    users |o--o{ detection_logs : "รับทราบหรือปิดเหตุ"
    patients ||--o{ care_notes : "มีบันทึก"
    users ||--o{ care_notes : "เขียน"
    users ||--o{ announcements : "ประกาศ"
    announcements ||--o{ announcement_reads : "ถูกอ่าน"
    users ||--o{ announcement_reads : "อ่าน"
    users ||--o{ fcm_tokens : "ใช้เครื่อง"
    users ||--o| user_line_mappings : "เชื่อม LINE"
    users ||--o| user_telegram_mapping : "เชื่อม Telegram"

    users {
        bigint id PK
        text name
        text email UK
        text password "เข้ารหัสแล้ว"
        text phone
        text role "caregiver หรือ admin"
        bool is_verified
    }
    patients {
        bigint id PK
        text name
        bigint age
        text gender
        text room_number
        text medical_condition
        text relative_name "* ใหม่"
        text relative_phone "* ใหม่"
    }
    caregiver_patients {
        bigint patient_id PK, FK
        bigint user_id PK, FK
    }
    devices {
        bigint id PK
        text mac_address UK
        text status "online หรือ offline"
        bool is_active
        text name "* ใหม่"
        text zone "* ใหม่"
    }
    device_patients {
        bigint id PK
        bigint device_id FK
        bigint patient_id FK
        text device_name "จุดติดตั้ง"
    }
    detection_logs {
        bigint id PK
        bigint patient_id FK
        text device_mac
        numeric confidence
        numeric decibel_level
        text mic_levels "ซ้าย ขวา"
        text audio_url
        text status
        bool is_resolved
        timestamptz resolved_at
        bigint acknowledged_by FK "* ใหม่"
        timestamptz acknowledged_at "* ใหม่"
        bigint resolved_by FK "* ใหม่"
        text result "* ใหม่"
        text finding "* ใหม่"
        text action "* ใหม่"
    }
    care_notes {
        bigint id PK "* ตารางใหม่"
        text client_id UK "กันบันทึกซ้ำ"
        bigint patient_id FK
        bigint author_id FK
        text category
        timestamptz noted_at
        text detail
    }
    announcements {
        bigint id PK "* ตารางใหม่"
        text title
        text body
        bool push_sent
        bigint created_by FK
    }
    announcement_reads {
        bigint announcement_id PK, FK "* ตารางใหม่"
        bigint user_id PK, FK
        timestamptz read_at
    }
    fcm_tokens {
        bigint id PK "* ตารางใหม่"
        bigint user_id FK
        text token UK
        text platform
    }
    user_line_mappings {
        bigint id PK
        bigint user_id FK
        text line_user_id
    }
    user_telegram_mapping {
        bigint id PK
        bigint user_id FK
        text telegram_chat_id
        bool notify_telegram
    }
```

ตารางเดิม 8 ตาราง ตารางใหม่ 4 ตาราง รวม 12 ตาราง (วิชากำหนดอย่างน้อย 5) แผนภาพตัดช่องที่ใช้ภายใน เช่น เวลาสร้างและโทเคนยืนยันอีเมล ออกเพื่อให้อ่านง่าย

### ใครเพิ่มอะไร

| คนทำ | เพิ่ม |
|---|---|
| นนท์ | 6 ช่องใหม่ใน `detection_logs` และตาราง `fcm_tokens` |
| อัง | `relative_name` `relative_phone` ใน `patients` และตาราง `care_notes` |
| กิต | `name` `zone` ใน `devices` และตาราง `announcements` `announcement_reads` |

วิธีเพิ่ม: เขียน struct (โครงข้อมูลของภาษา Go) ใน `backend/models/` แล้วใส่ชื่อในรายการ `AutoMigrate` ที่ `backend/database/database.go` เปิดเซิร์ฟเวอร์ครั้งถัดไปตารางจะถูกสร้างเอง ข้อมูลเดิมไม่หาย ห้ามลบหรือเปลี่ยนชื่อช่องเดิม

struct `Patient` เดิมไม่ได้กำหนดชื่อ JSON ช่องใหม่จึงออกมาเป็น `RelativeName` และ `RelativePhone` ให้คงแบบนี้ไว้ เพราะเว็บโปรเจกต์ 1 อ่านชื่อช่องเดิมอยู่

## SQLite ในโทรศัพท์

มี 5 ตาราง ชื่อตรงกับในรายงาน สร้างครั้งเดียวตอนเปิดแอปครั้งแรกที่ `app/lib/data/local/local_db.dart` เวลาเก็บเป็นข้อความแบบ `2026-12-27T14:32:00+07:00`

```sql
-- เหตุย้อนหลัง 30 วัน ใช้ตอนออฟไลน์ (นนท์)
CREATE TABLE alert_cache (
  id INTEGER PRIMARY KEY,
  patient_id INTEGER,
  patient_name TEXT NOT NULL,
  room TEXT,
  device_name TEXT,
  confidence REAL,
  mic_left REAL,
  mic_right REAL,
  audio_url TEXT,
  created_at TEXT NOT NULL,
  acknowledged_by_name TEXT,
  acknowledged_at TEXT,
  resolved_by_name TEXT,
  resolved_at TEXT,
  result TEXT,
  finding TEXT,
  action TEXT,
  synced_at TEXT NOT NULL
);
CREATE INDEX idx_alert_cache_created ON alert_cache (created_at);

-- ผู้ป่วยในความดูแล ใช้ตอนออฟไลน์ (อัง)
CREATE TABLE patient_cache (
  id INTEGER PRIMARY KEY,
  name TEXT NOT NULL,
  gender TEXT,
  age INTEGER,
  room TEXT,
  condition TEXT,
  relative_name TEXT,
  relative_phone TEXT,
  devices_json TEXT NOT NULL DEFAULT '[]',
  synced_at TEXT NOT NULL
);

-- กล่องการแจ้งเตือนหน้า C05 (นนท์)
CREATE TABLE notification_inbox (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  type TEXT NOT NULL,
  source TEXT NOT NULL,
  title TEXT NOT NULL,
  body TEXT NOT NULL,
  route TEXT,
  received_at TEXT NOT NULL,
  is_read INTEGER NOT NULL DEFAULT 0
);

-- รอบตรวจเยี่ยมหน้า C15 C16 (นนท์)
CREATE TABLE round_reminder (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  patient_id INTEGER NOT NULL,
  patient_name TEXT NOT NULL,
  room TEXT,
  topic TEXT NOT NULL,
  every_hours INTEGER NOT NULL,
  start_time TEXT NOT NULL,
  end_time TEXT NOT NULL,
  notification_ids TEXT NOT NULL DEFAULT '[]',
  enabled INTEGER NOT NULL DEFAULT 1
);

-- งานที่ทำตอนออฟไลน์ รอส่งขึ้นเซิร์ฟเวอร์ (อัง)
CREATE TABLE pending_action (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  client_id TEXT NOT NULL UNIQUE,
  type TEXT NOT NULL,
  title TEXT NOT NULL,
  subtitle TEXT,
  payload TEXT NOT NULL,
  created_at TEXT NOT NULL,
  attempts INTEGER NOT NULL DEFAULT 0,
  last_error TEXT
);
```

| ช่อง | ค่าที่ใช้ |
|---|---|
| `notification_inbox.type` | `emergency` `device` `round` `announcement` `resolved` |
| `notification_inbox.source` | `push` (มาจากเซิร์ฟเวอร์) `local` (ตั้งไว้ในเครื่อง) |
| `pending_action.type` | `care_note.create` `care_note.update` `care_note.delete` `alert.acknowledge` `alert.resolve` |
| `is_read` `enabled` | 0 หรือ 1 เพราะ SQLite ไม่มีชนิดข้อมูลจริง/เท็จ |

ออกจากระบบต้องล้างทุกตาราง ไม่งั้นคนถัดไปที่ล็อกอินเครื่องเดียวกันจะเห็นข้อมูลผู้ป่วยของคนก่อน

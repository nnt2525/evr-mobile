import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

/// ฐานข้อมูล SQLite ในโทรศัพท์ มี 5 ตารางตรงกับ docs/database.md
/// ไฟล์นี้สร้างตารางอย่างเดียว คำสั่งอ่านเขียนของแต่ละตารางอยู่ในไฟล์ *_dao.dart (ทำทีหลังด้วย /evr-local)
class LocalDb {
  LocalDb._();

  /// ทั้งแอปใช้ตัวเดียวกัน จะได้ไม่เปิดไฟล์ฐานข้อมูลซ้อนกัน
  static final instance = LocalDb._();

  static const fileName = 'evr.db';

  static const tables = [
    'alert_cache',
    'patient_cache',
    'notification_inbox',
    'round_reminder',
    'pending_action',
  ];

  Future<Database>? _opening;

  /// เปิดฐานข้อมูล ครั้งแรกจะสร้างไฟล์และตารางให้
  Future<Database> get database async {
    try {
      return await (_opening ??= _open());
    } catch (_) {
      _opening = null; // เปิดไม่สำเร็จ ครั้งหน้าต้องลองใหม่ ไม่จำความล้มเหลวไว้
      rethrow;
    }
  }

  Future<Database> _open() async => openDatabase(
    p.join(await getDatabasesPath(), fileName),
    version: 1,
    onCreate: (db, version) async {
      for (final sql in _createStatements) {
        await db.execute(sql);
      }
    },
    // ถ้าแก้ตารางหลังมีคนติดตั้งแอปแล้ว ต้องเพิ่มเลข version และเขียน onUpgrade
  );

  /// ล้างทุกตารางตอนออกจากระบบ กันคนถัดไปที่ใช้เครื่องนี้เห็นข้อมูลผู้ป่วยของคนก่อน
  Future<void> clearAll() async {
    final db = await database;
    await db.transaction((txn) async {
      for (final table in tables) {
        await txn.delete(table);
      }
    });
  }
}

const _createStatements = [
  // เหตุย้อนหลัง 30 วัน ใช้ตอนออฟไลน์ (นนท์)
  '''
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
)''',
  'CREATE INDEX idx_alert_cache_created ON alert_cache (created_at)',

  // ผู้ป่วยในความดูแล ใช้ตอนออฟไลน์ (อัง)
  '''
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
)''',

  // กล่องการแจ้งเตือนหน้า C05 (นนท์)
  '''
CREATE TABLE notification_inbox (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  type TEXT NOT NULL,
  source TEXT NOT NULL,
  title TEXT NOT NULL,
  body TEXT NOT NULL,
  route TEXT,
  received_at TEXT NOT NULL,
  is_read INTEGER NOT NULL DEFAULT 0
)''',

  // รอบตรวจเยี่ยมหน้า C15 C16 (นนท์)
  '''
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
)''',

  // งานที่ทำตอนออฟไลน์ รอส่งขึ้นเซิร์ฟเวอร์ (อัง)
  '''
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
)''',
];

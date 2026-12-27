import 'dart:convert';
import 'dart:math';

import 'package:flutter/services.dart';

import '../models/alert_event.dart';
import '../models/app_user.dart';
import '../models/device.dart';
import '../models/patient.dart';
import 'app_exception.dart';

/// ป้ายบอกว่า class นี้เป็นตัวจำลอง ทุกไฟล์ *_mock.dart ต้องมี
/// Repos.isMock ใช้ดูว่าหน้าไหนต้องขึ้นป้าย "ข้อมูลจำลอง"
abstract interface class MockData {}

/// ข้อมูลหนึ่งแถว ชื่อช่องตรงกับใน assets/mock/mock_data.json
typedef MockRow = Map<String, dynamic>;

/// ฐานข้อมูลจำลอง อยู่ในหน่วยความจำ ไฟล์ *_mock.dart ทุกไฟล์ใช้ตัวเดียวกัน
/// ลบผู้ป่วยในหน้าหนึ่ง หน้าอื่นจึงหายตามกัน ปิดแอปแล้วกลับเป็นค่าเริ่มต้น
class MockStore {
  MockStore._();
  static final instance = MockStore._();

  Map<String, dynamic> _tables = {};
  Future<void>? _loading;

  /// เวลารอของแต่ละคำสั่ง ตอนรัน test ตั้งเป็นศูนย์
  Duration delay = const Duration(milliseconds: 300);

  /// ขนาดของไฟล์ข้อมูลจำลอง ใช้แทนขนาดฐานข้อมูลในหน้า C19
  int fileBytes = 0;

  /// ดึงข้อมูลสำเร็จครั้งล่าสุดเมื่อไร
  DateTime? lastSyncedAt;

  // ตารางทั้งหมด
  List<MockRow> get accounts => _table('mock_accounts');
  List<MockRow> get users => _table('users');
  List<MockRow> get patients => _table('patients');
  List<MockRow> get devices => _table('devices');
  List<MockRow> get alerts => _table('alerts');
  List<MockRow> get careNotes => _table('care_notes');
  List<MockRow> get rounds => _table('visit_rounds');
  List<MockRow> get announcements => _table('announcements');
  List<MockRow> get inbox => _table('inbox');
  List<MockRow> get pendingActions => _table('pending_actions');

  List<MockRow> _table(String name) => _tables[name] as List<MockRow>;

  /// กลับไปเป็นค่าเริ่มต้นตามไฟล์ ใช้ตอนเริ่ม test แต่ละตัว
  Future<void> reset() => _load();

  Future<void> _load() async {
    final text = await rootBundle.loadString('assets/mock/mock_data.json');
    fileBytes = utf8.encode(text).length;
    lastSyncedAt = null;
    final json = jsonDecode(text) as Map<String, dynamic>;
    _tables = {
      for (final MapEntry(key: name, value: rows) in json.entries)
        if (rows is List) name: List<MockRow>.from(rows),
    };
    // ในไฟล์เก็บเป็น "กี่วันก่อน เวลาเท่าไร" แปลงเป็นวันเวลาจริงใส่ช่อง at
    final now = DateTime.now();
    for (final table in [alerts, careNotes, announcements, inbox, pendingActions]) {
      for (final row in table) {
        row['at'] = timeOf(row, now);
      }
    }
  }

  /// ทุกคำสั่งของตัวจำลองเรียกบรรทัดนี้ก่อน: อ่านไฟล์ถ้ายังไม่ได้อ่าน
  /// แล้วหน่วงเล็กน้อย จะได้เห็นหน้าตาตอนกำลังโหลดเหมือนรอเซิร์ฟเวอร์จริง
  Future<void> wait() async {
    if (_tables.isEmpty) await (_loading ??= _load());
    await Future<void>.delayed(delay);
  }

  /// แถวของวันนี้อยู่ไม่เกิน 14:44 ถ้าเพิ่มแถวที่ช้ากว่านี้ต้องแก้เลขนี้ด้วย
  static const _latestTime = Duration(hours: 14, minutes: 45);

  /// วันเวลาจริงของแถว
  /// เปิดแอปก่อน 14:45 จะย่อเวลาของวันนี้ลงตามส่วน เช่น ตอนเที่ยง เหตุ 14:32 จะเป็น 11:49
  /// ไม่งั้นจะมีเหตุที่ยังไม่เกิด ลำดับก่อนหลังยังเหมือนเดิม
  static DateTime timeOf(MockRow row, DateTime now) {
    final [hour, minute] = (row['time'] as String).split(':').map(int.parse).toList();
    final daysAgo = row['days_ago'] as int? ?? 0;
    final time = Duration(hours: hour, minutes: minute);
    final midnight = DateTime(now.year, now.month, now.day - daysAgo);
    final passed = now.difference(midnight);
    if (passed >= _latestTime) return midnight.add(time);
    return midnight.add(time * (passed.inSeconds / _latestTime.inSeconds));
  }

  // หาแถว

  /// ไม่เจอจะโยน 404 เหมือนเซิร์ฟเวอร์จริง
  MockRow byId(List<MockRow> table, int id) =>
      find(table, id) ?? (throw const AppException('ไม่พบข้อมูล', statusCode: 404));

  MockRow? find(List<MockRow> table, int? id) => table.where((row) => row['id'] == id).firstOrNull;

  /// ชื่อผู้ใช้จากเลข id (null = ยังไม่มีคนทำ เช่น เหตุที่ยังไม่มีคนรับทราบ)
  String? userName(int? id) =>
      id == null ? null : find(users, id)?['name'] ?? 'ผู้ใช้ที่ลบบัญชีแล้ว';

  /// เลข id ของแถวใหม่ = เลขมากสุดบวกหนึ่ง
  int nextId(List<MockRow> table) =>
      table.fold(0, (largest, row) => max(largest, row['id'] as int)) + 1;

  // ใครล็อกอินอยู่

  AppUser? _signedIn;

  /// AuthState เรียกทุกครั้งที่ล็อกอิน ตัวจำลองจะได้รู้ว่าต้องแสดงผู้ป่วยของใคร
  void signIn(AppUser user) => _signedIn = user;

  /// แถวของคนที่ล็อกอินอยู่
  /// บัญชีจริงจากเซิร์ฟเวอร์ไม่มีในข้อมูลจำลอง ให้ใช้คนแรกที่สิทธิ์เดียวกันแทน
  /// จะได้ทดลองหน้าที่ยังไม่ได้ต่อ API ต่อไปได้
  MockRow get currentUser {
    final user = _signedIn;
    if (user == null) throw const AppException('กรุณาเข้าสู่ระบบใหม่', statusCode: 401);
    return users.where((row) => row['email'] == user.email).firstOrNull ??
        users.firstWhere((row) => row['role'] == user.role.name);
  }

  int get currentUserId => currentUser['id'];

  bool get isAdmin => currentUser['role'] == 'admin';

  /// ผู้ดูแลเห็นเฉพาะผู้ป่วยของตัวเอง ผู้ดูแลระบบเห็นทุกคน กติกาเดียวกับเซิร์ฟเวอร์
  Iterable<MockRow> get myPatients =>
      patients.where((row) => isAdmin || (row['caregiver_ids'] as List).contains(currentUserId));

  /// แถวของผู้ป่วยที่ฉันมีสิทธิ์ดู ไม่มีสิทธิ์จะโยน 403
  MockRow myPatient(int id) {
    final row = byId(patients, id);
    if (myPatients.contains(row)) return row;
    throw const AppException('ไม่มีสิทธิ์ดูผู้ป่วยคนนี้', statusCode: 403);
  }

  /// ตารางที่ของจริงอยู่ในเครื่องของแต่ละคน (rounds inbox pendingActions) เอาเฉพาะแถวของฉัน
  List<MockRow> mine(List<MockRow> table) =>
      table.where((row) => row['user_id'] == currentUserId).toList();

  /// เหตุของผู้ป่วยที่ฉันเห็นได้ ใหม่สุดก่อน
  List<AlertEvent> get myAlerts {
    final patientIds = myPatients.map((row) => row['id']).toSet();
    return [
      for (final row in alerts)
        if (patientIds.contains(row['patient_id'])) toAlert(row),
    ]..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  // แปลงแถวเป็นข้อมูลที่หน้าจอใช้ พร้อมต่อกับตารางอื่น เช่น ผู้ป่วยกับบอร์ดที่ผูกไว้

  AppUser toUser(MockRow row) => AppUser(
    id: row['id'],
    name: row['name'],
    email: row['email'],
    role: UserRole.values.byName(row['role']),
    phone: row['phone'] ?? '',
    photoUrl: row['photo'] ?? '',
    isVerified: row['is_verified'] ?? true,
    isLineConnected: row['line'] ?? false,
    isTelegramConnected: row['telegram'] ?? false,
    notifyTelegram: row['notify_telegram'] ?? false,
    patientCount: patients
        .where((patient) => (patient['caregiver_ids'] as List).contains(row['id']))
        .length,
  );

  Device toDevice(MockRow row) => Device(
    id: row['id'],
    mac: row['mac'],
    isActive: row['is_active'],
    isConnected: row['status'] == 'online',
    name: row['name'],
    zone: row['zone'],
    patientId: row['patient_id'],
    patientName: find(patients, row['patient_id'])?['name'] ?? '',
    registeredAt: DateTime.now().subtract(Duration(days: row['registered_days_ago'])),
    lastSeen: row['status'] == 'online' ? DateTime.now() : null,
  );

  Patient toPatient(MockRow row) => Patient(
    id: row['id'],
    name: row['name'],
    age: row['age'],
    gender: row['gender'],
    room: row['room'],
    condition: row['condition'],
    relativeName: row['relative_name'],
    relativePhone: row['relative_phone'],
    devices: [
      for (final device in devices)
        if (device['patient_id'] == row['id']) toDevice(device),
    ],
    caregivers: [
      for (final user in users)
        if ((row['caregiver_ids'] as List).contains(user['id'])) toUser(user),
    ],
  );

  AlertEvent toAlert(MockRow row) {
    final patient = byId(patients, row['patient_id']);
    final device = find(devices, row['device_id']);
    final createdAt = row['at'] as DateTime;
    DateTime? after(int? seconds) =>
        seconds == null ? null : createdAt.add(Duration(seconds: seconds));

    return AlertEvent(
      id: row['id'],
      createdAt: createdAt,
      patientId: patient['id'],
      patientName: patient['name'],
      patientAge: patient['age'],
      room: patient['room'],
      condition: patient['condition'],
      relativeName: patient['relative_name'],
      relativePhone: patient['relative_phone'],
      deviceMac: device?['mac'] ?? '',
      deviceName: device?['name'] ?? '',
      confidence: row['confidence'],
      micLeft: row['mic_levels'][0],
      micRight: row['mic_levels'][1],
      audioUrl: row['audio_deleted'] == true ? '' : '/api/audio/alert-${row['id']}.wav',
      isResolved: row['resolved_after_seconds'] != null,
      acknowledgedByName: userName(row['acknowledged_by']),
      acknowledgedAt: after(row['ack_after_seconds']),
      resolvedByName: userName(row['resolved_by']),
      resolvedAt: after(row['resolved_after_seconds']),
      result: row['result'],
      finding: row['finding'],
      action: row['action'],
    );
  }
}

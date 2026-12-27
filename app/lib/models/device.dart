import 'json_utils.dart';

/// สถานะของบอร์ดที่แสดงบนจอ
enum DeviceStatus {
  online('ออนไลน์'),
  offline('ออฟไลน์'),
  inactive('ยังไม่เปิด');

  const DeviceStatus(this.label);
  final String label;
}

/// บอร์ดไมค์ข้างเตียงหนึ่งตัว
class Device {
  const Device({
    required this.id,
    required this.mac,
    required this.isActive,
    required this.isConnected,
    this.name = '',
    this.zone = '',
    this.patientId,
    this.patientName = '',
    this.registeredAt,
    this.lastSeen,
  });

  /// จาก /api/devices
  factory Device.fromJson(Map<String, dynamic> json) => Device(
    id: asInt(json['id'] ?? json['ID']),
    mac: asText(json['mac_address']),
    isActive: asBool(json['is_active']),
    isConnected: json['status'] == 'online',
    name: asText(json['device_name'] ?? json['name']),
    zone: asText(json['zone']),
    patientId: json['patient_id'] as int?,
    patientName: asText(json['patient_name']),
    registeredAt: asDate(json['created_at'] ?? json['CreatedAt']),
    lastSeen: asDate(json['last_seen']),
  );

  /// จาก DeviceAssignments ในข้อมูลผู้ป่วย ข้อมูลของบอร์ดซ้อนอยู่ในช่อง device อีกชั้น
  factory Device.fromAssignment(Map<String, dynamic> json) => Device.fromJson({
    ...json['device'] as Map<String, dynamic>,
    'device_name': json['device_name'],
    'patient_id': json['patient_id'],
  });

  final int id;

  /// เลขประจำตัวของบอร์ด ไม่ซ้ำกันทั้งโลก
  final String mac;

  /// เปิดใช้งานแล้วหรือยัง
  final bool isActive;

  /// ตอนนี้ต่อกับเซิร์ฟเวอร์อยู่ไหม
  final bool isConnected;

  /// จุดติดตั้ง เช่น หัวเตียงห้อง A-301
  final String name;
  final String zone;

  /// null = ยังไม่ผูกกับผู้ป่วย
  final int? patientId;
  final String patientName;
  final DateTime? registeredAt;
  final DateTime? lastSeen;

  String get displayName => name.isEmpty ? 'ยังไม่ได้ตั้งชื่อ' : name;

  /// บอร์ดที่ยังไม่เปิดใช้ไม่นับว่าออฟไลน์ เพราะไม่ใช่ปัญหาที่ต้องไปแก้
  DeviceStatus get status {
    if (!isActive) return DeviceStatus.inactive;
    return isConnected ? DeviceStatus.online : DeviceStatus.offline;
  }
}

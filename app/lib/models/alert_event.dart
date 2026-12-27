import 'json_utils.dart';

/// สถานะของเหตุที่แสดงบนจอ
enum AlertStatus {
  waiting('ยังไม่รับทราบ'),
  helping('กำลังไปช่วย'),
  closed('ปิดเหตุแล้ว');

  const AlertStatus(this.label);
  final String label;
}

/// ผลการตรวจสอบที่เลือกได้ตอนปิดเหตุ (หน้า C04)
const alertResults = ['เหตุจริง ต้องช่วยเหลือ', 'เหตุจริง ไม่ต้องช่วยเหลือ', 'แจ้งผิด ไม่มีเหตุ'];

/// เสียงขอความช่วยเหลือหนึ่งครั้ง
class AlertEvent {
  const AlertEvent({
    required this.id,
    required this.createdAt,
    required this.patientName,
    required this.room,
    this.patientId,
    this.patientAge = 0,
    this.condition = '',
    this.relativeName = '',
    this.relativePhone = '',
    this.deviceMac = '',
    this.deviceName = '',
    this.confidence = 0,
    this.micLeft,
    this.micRight,
    this.audioUrl = '',
    this.isResolved = false,
    this.acknowledgedByName,
    this.acknowledgedAt,
    this.resolvedByName,
    this.resolvedAt,
    this.result = '',
    this.finding = '',
    this.action = '',
  });

  /// รับได้ทั้งแบบรายการ (/api/alerts, /api/alerts/history) และแบบหนึ่งเหตุ (/api/alerts/:id)
  /// แบบหนึ่งเหตุมีข้อมูลผู้ป่วยซ้อนอยู่ในช่อง patient แบบรายการมีแค่ชื่อ ห้อง และ patient_id
  factory AlertEvent.fromJson(Map<String, dynamic> json) {
    final patient = json['patient'] as Map<String, dynamic>? ?? const {};
    final micLevels = json['mic_levels'] as List?; // [ซ้าย, ขวา] เหตุเก่าเป็น null ได้
    return AlertEvent(
      id: asInt(json['id']),
      createdAt: asDate(json['created_at'])!,
      patientId: (patient['id'] ?? json['patient_id']) as int?,
      patientName: asText(patient['name'] ?? json['patient_name']),
      patientAge: asInt(patient['age']),
      room: asText(patient['room'] ?? json['room_number']),
      condition: asText(patient['condition']),
      relativeName: asText(patient['relative_name']),
      relativePhone: asText(patient['relative_phone']),
      deviceMac: asText(json['device_mac']),
      deviceName: asText(json['device_name']),
      confidence: asDouble(json['confidence']) ?? 0,
      micLeft: asDouble(micLevels?.elementAtOrNull(0)),
      micRight: asDouble(micLevels?.elementAtOrNull(1)),
      audioUrl: asText(json['audio_url']),
      isResolved: json['is_resolved'] == true || json['status'] == 'resolved',
      acknowledgedByName: json['acknowledged_by_name'] as String?,
      acknowledgedAt: asDate(json['acknowledged_at']),
      resolvedByName: json['resolved_by_name'] as String?,
      resolvedAt: asDate(json['resolved_at']),
      result: asText(json['result']),
      finding: asText(json['finding']),
      action: asText(json['action']),
    );
  }

  final int id;
  final DateTime createdAt;

  // ผู้ป่วย
  final int? patientId;
  final String patientName;
  final int patientAge;
  final String room;
  final String condition;
  final String relativeName;
  final String relativePhone;

  // สิ่งที่บอร์ดส่งมา
  final String deviceMac;
  final String deviceName;

  /// ความมั่นใจของโมเดล 0 ถึง 1
  final double confidence;

  /// ระดับไมค์ 0 ถึง 1 แปลงเป็นเดซิเบลด้วย dbText ใน utils/format.dart
  final double? micLeft;
  final double? micRight;
  final String audioUrl;

  // การช่วยเหลือ
  final bool isResolved;
  final String? acknowledgedByName;
  final DateTime? acknowledgedAt;
  final String? resolvedByName;
  final DateTime? resolvedAt;
  final String result;
  final String finding;
  final String action;

  AlertStatus get status {
    if (isResolved) return AlertStatus.closed;
    return acknowledgedAt == null ? AlertStatus.waiting : AlertStatus.helping;
  }

  /// ใช้เวลาเท่าไรกว่าจะมีคนรับทราบ (null = ยังไม่มีคนรับทราบ)
  Duration? get responseTime => acknowledgedAt?.difference(createdAt);

  /// ชื่อไฟล์เสียง ใช้กับ Repos.audio.file (ว่าง = ไม่มีไฟล์)
  String get audioFilename => audioUrl.split('/').last;

  /// ข้างที่น่าจะเสีย คือข้างที่เบากว่าอีกข้างเกิน 15 dB เกณฑ์เดียวกับเว็บโปรเจกต์ 1
  /// ระดับไมค์ 1 เท่ากับ 60 dB ดังนั้น 15 dB คือระดับที่ต่างกัน 0.25 (null = ปกติ)
  String? get faultyMic {
    final left = micLeft;
    final right = micRight;
    if (left == null || right == null || (left - right).abs() <= 0.25) return null;
    return left < right ? 'ซ้าย' : 'ขวา';
  }
}

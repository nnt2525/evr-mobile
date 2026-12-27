import 'app_user.dart';
import 'device.dart';
import 'json_utils.dart';

/// ผู้ป่วยหนึ่งคน พร้อมบอร์ดที่ผูกไว้และผู้ดูแล
class Patient {
  const Patient({
    required this.id,
    required this.name,
    required this.age,
    required this.gender,
    required this.room,
    this.condition = '',
    // ต้องใส่เสมอแม้ฟอร์มไม่มีสองช่องนี้ (A03) ให้ส่งค่าเดิม ไม่งั้นเบอร์ญาติจะถูกเขียนทับเป็นค่าว่าง
    required this.relativeName,
    required this.relativePhone,
    this.devices = const [],
    this.caregivers = const [],
  });

  /// ชื่อช่องขึ้นต้นด้วยตัวใหญ่ตามที่เซิร์ฟเวอร์ตอบ (ดู docs/api_samples/patients.json)
  factory Patient.fromJson(Map<String, dynamic> json) => Patient(
    id: asInt(json['ID']),
    name: asText(json['Name']),
    age: asInt(json['Age']),
    gender: asText(json['Gender']),
    room: asText(json['RoomNumber']),
    condition: asText(json['MedicalCondition']),
    relativeName: asText(json['RelativeName']),
    relativePhone: asText(json['RelativePhone']),
    devices: [
      for (final item in json['DeviceAssignments'] as List? ?? []) Device.fromAssignment(item),
    ],
    caregivers: [for (final item in json['Caregivers'] as List? ?? []) AppUser.fromJson(item)],
  );

  /// 0 = ผู้ป่วยใหม่ที่ยังไม่ได้บันทึก
  final int id;
  final String name;
  final int age;

  /// ชาย หรือ หญิง
  final String gender;
  final String room;

  /// โรคประจำตัว ว่างได้
  final String condition;

  /// ญาติที่ติดต่อได้ ใช้กับปุ่มโทรหาญาติในหน้า C02 ว่างได้
  final String relativeName;
  final String relativePhone;

  final List<Device> devices;
  final List<AppUser> caregivers;

  /// มีบอร์ดที่เปิดใช้แล้วแต่ติดต่อไม่ได้ ตอนนี้ระบบจะไม่ได้ยินเสียงผู้ป่วยคนนี้
  bool get hasOfflineDevice => devices.any((device) => device.status == DeviceStatus.offline);
}

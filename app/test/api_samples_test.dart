import 'dart:convert';
import 'dart:io';

import 'package:evr/models/alert_event.dart';
import 'package:evr/models/app_user.dart';
import 'package:evr/models/audio_file.dart';
import 'package:evr/models/device.dart';
import 'package:evr/models/patient.dart';
import 'package:flutter_test/flutter_test.dart';

/// fromJson อ่านคำตอบจริงจากเซิร์ฟเวอร์ (docs/api_samples) ได้ครบทุกช่องที่แอปใช้
void main() {
  dynamic sample(String name) =>
      jsonDecode(File('../docs/api_samples/$name.json').readAsStringSync());

  test('ผู้ป่วย พร้อมบอร์ดและผู้ดูแล', () {
    for (final name in ['patients', 'admin_patients']) {
      for (final json in sample(name) as List) {
        final patient = Patient.fromJson(json);
        expect(patient.id, greaterThan(0));
        expect(patient.name, isNotEmpty);
        expect(patient.room, isNotEmpty);
        expect(patient.devices, hasLength((json['DeviceAssignments'] as List? ?? []).length));
        expect(patient.caregivers, hasLength((json['Caregivers'] as List? ?? []).length));
      }
    }
  });

  test('เหตุ เวลาเป็นเวลาไทย และระดับไมค์ที่ไม่มีเป็น null', () {
    for (final name in ['alerts_active', 'alerts_history']) {
      for (final json in sample(name) as List) {
        final alert = AlertEvent.fromJson(json);
        expect(alert.createdAt.isUtc, isFalse);
        expect(alert.patientName, json['patient_name']);
        expect(alert.micLeft == null, json['mic_levels'] == null);
        expect(alert.isResolved, json['is_resolved'] ?? false);
      }
    }
  });

  test('ผู้ใช้ ทั้งจากโปรไฟล์และจากรายชื่อของผู้ดูแลระบบ', () {
    for (final json in [sample('user_profile'), ...sample('admin_users') as List]) {
      final user = AppUser.fromJson(json);
      expect(user.id, json['id']);
      expect(user.email, json['email']);
      expect(user.isAdmin, json['role'] == 'admin');
    }
  });

  test('คำตอบของการล็อกอินไม่มี id จึงต้องขอโปรไฟล์ต่อ (ดู auth_repository.dart)', () {
    expect(() => AppUser.fromJson(sample('auth_login')['user']), throwsA(isA<TypeError>()));
  });

  test('บอร์ดและไฟล์เสียง', () {
    for (final json in sample('devices')['data'] as List) {
      final device = Device.fromJson(json);
      expect(device.mac, json['mac_address']);
      expect(device.name, json['device_name']);
    }
    for (final json in sample('audio_list') as List) {
      expect(AudioFile.fromJson(json).filename, json['filename']);
    }
  });
}

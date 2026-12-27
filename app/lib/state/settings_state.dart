import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/app_user.dart';

/// ค่าตั้งค่าที่จำไว้ในเครื่องนี้ ใช้ในหน้า C17 (ไม่ใช่ความลับ จึงเก็บแบบธรรมดาได้)
/// ChangeNotifier คือตัวที่บอกหน้าจอให้วาดใหม่เมื่อค่าเปลี่ยน
class SettingsState extends ChangeNotifier {
  SettingsState(this._prefs);

  final SharedPreferences _prefs;

  static Future<SettingsState> load() async => SettingsState(await SharedPreferences.getInstance());

  /// รับ Push จากเซิร์ฟเวอร์
  bool get pushEnabled => _prefs.getBool('push_enabled') ?? true;
  Future<void> setPushEnabled(bool on) => _save('push_enabled', on);

  /// เปิดเสียงเตือนในแอปตอนหน้า C02 ขึ้น
  bool get alarmSoundEnabled => _prefs.getBool('alarm_sound_enabled') ?? true;
  Future<void> setAlarmSoundEnabled(bool on) => _save('alarm_sound_enabled', on);

  /// เตือนซ้ำเมื่อยังไม่มีคนรับทราบเหตุ
  bool get repeatAlertEnabled => _prefs.getBool('repeat_alert_enabled') ?? true;
  Future<void> setRepeatAlertEnabled(bool on) => _save('repeat_alert_enabled', on);

  /// เลขของคนล่าสุดที่ล็อกอินเครื่องนี้ (null = ยังไม่เคยมี)
  /// เปลี่ยนคนเมื่อไรต้องล้างข้อมูลในเครื่อง (ดู auth_state.dart)
  int? get lastUserId => _prefs.getInt('last_user_id');

  /// ชื่อและสิทธิ์ของคนที่ล็อกอินค้างอยู่ ใช้เข้าแอปตอนไม่มีเน็ต (null = ออกจากระบบแล้ว)
  AppUser? get lastUser {
    final text = _prefs.getString('last_user');
    return text == null ? null : AppUser.fromJson(jsonDecode(text));
  }

  Future<void> setLastUser(AppUser user) async {
    await _prefs.setInt('last_user_id', user.id);
    await _prefs.setString('last_user', jsonEncode(user.toJson()));
  }

  /// ออกจากระบบแล้วไม่เก็บชื่อและเบอร์ไว้ในเครื่อง เหลือแค่เลขไว้เทียบว่าคนถัดไปเป็นคนเดิมไหม
  Future<void> forgetLastUser() => _prefs.remove('last_user');

  Future<void> _save(String key, bool value) async {
    await _prefs.setBool(key, value);
    notifyListeners();
  }
}

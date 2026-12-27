import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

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

  /// คนล่าสุดที่ล็อกอินเครื่องนี้ เปลี่ยนคนเมื่อไรต้องล้างข้อมูลในเครื่อง (ดู auth_state.dart)
  int? get lastUserId => _prefs.getInt('last_user_id');
  Future<void> setLastUserId(int id) => _prefs.setInt('last_user_id', id);

  Future<void> _save(String key, bool value) async {
    await _prefs.setBool(key, value);
    notifyListeners();
  }
}

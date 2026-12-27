import 'dart:async';

import 'package:flutter/foundation.dart';

import '../data/app_exception.dart';
import '../data/local/local_db.dart';
import '../data/mock_store.dart';
import '../data/repos.dart';
import '../models/app_user.dart';
import '../services/api_client.dart';
import '../services/notification_service.dart';
import '../services/push_service.dart';
import 'settings_state.dart';

/// จำว่าใครล็อกอินอยู่ ทุกหน้าอ่านจากที่นี่ เช่น `context.watch<AuthState>().user.name`
/// เปลี่ยนเมื่อไร router.dart จะพาไปหน้าที่ถูกต้องเอง หน้าจอไม่ต้องสั่งเปลี่ยนหน้า
class AuthState extends ChangeNotifier {
  AuthState(this._settings) {
    ApiClient.instance.onSessionExpired = _onSessionExpired;
  }

  final SettingsState _settings;

  AppUser? _user;
  bool _isReady = false;
  bool _isLoggedIn = false;
  bool _sessionExpired = false;

  /// ตรวจเสร็จหรือยังว่าล็อกอินค้างอยู่ไหม ระหว่างตรวจแอปแสดงหน้าโลโก้
  bool get isReady => _isReady;

  bool get isLoggedIn => _isLoggedIn;

  /// true = ถูกพาออกมาเพราะบัตรผ่านหมดอายุ หน้า G01 ใช้บอกเหตุผล
  bool get sessionExpired => _sessionExpired;

  /// คนที่ล็อกอินอยู่ ใช้ได้ทุกหน้าหลังล็อกอิน
  /// ออกจากระบบแล้วยังเก็บคนล่าสุดไว้ เพราะหน้าเดิมยังแสดงอยู่ชั่วครู่ตอนเปลี่ยนหน้า
  AppUser get user => _user!;

  /// ตอนเปิดแอป: บัตรผ่านเดิมยังใช้ได้ไหม ถ้าได้ก็ไม่ต้องล็อกอินใหม่
  Future<void> init() async {
    try {
      final user = await _restoreUser();
      if (user != null) await _signIn(user);
    } catch (error) {
      debugPrint('ใช้บัตรผ่านเดิมไม่สำเร็จ ให้ล็อกอินใหม่: $error');
    }
    _isReady = true;
    notifyListeners();
  }

  /// ใครล็อกอินค้างอยู่ (null = ต้องล็อกอินใหม่)
  Future<AppUser?> _restoreUser() async {
    try {
      return await Repos.auth.restoreSession();
    } on AppException catch (error) {
      // ไม่มีเน็ตไม่ได้แปลว่าบัตรผ่านหมดอายุ ให้เข้าด้วยคนเดิม จะได้เปิดดูข้อมูลที่เก็บในเครื่องได้
      if (error.isServerDown) return _settings.lastUser;
      _sessionExpired = true;
      await Repos.auth.logout(); // ทิ้งบัตรผ่านที่ใช้ไม่ได้แล้ว
      return null;
    }
  }

  /// ล็อกอินไม่สำเร็จจะโยน AppException ให้หน้า G01 แสดงข้อความ
  Future<void> login(String email, String password) async {
    await _signIn(await Repos.auth.login(email, password));
    notifyListeners();
  }

  /// เรียกหลังแก้ชื่อหรือรูปในหน้า C18 หน้าอื่นที่แสดงชื่อจะเปลี่ยนตาม
  Future<void> updateUser(AppUser user) async {
    _user = user;
    notifyListeners();
    await _settings.setLastUser(user);
  }

  Future<void> logout() async {
    _isLoggedIn = false;
    // ยกเลิก Push ก่อนทิ้งบัตรผ่าน เซิร์ฟเวอร์จะได้รู้ว่าเป็นใคร
    await PushService.instance.unregisterDevice();
    await _clearDevice();
    await _settings.forgetLastUser();
    await Repos.auth.logout();
    notifyListeners();
  }

  Future<void> _signIn(AppUser user) async {
    // เปลี่ยนคนใช้เครื่องนี้ ต้องล้างข้อมูลผู้ป่วยของคนก่อน
    final lastUserId = _settings.lastUserId;
    if (lastUserId != null && lastUserId != user.id) await _clearDevice();
    await _settings.setLastUser(user);
    _user = user;
    _isLoggedIn = true;
    _sessionExpired = false;
    MockStore.instance.signIn(user);
    unawaited(_startNotifications()); // ไม่ต้องรอ ให้หน้าแรกขึ้นก่อน
  }

  /// ถามสิทธิ์แสดงแจ้งเตือน แล้วลงทะเบียนรับ Push ถ้าไม่ได้ปิดไว้ในหน้า C17
  Future<void> _startNotifications() async {
    await NotificationService.instance.requestPermission();
    if (_settings.pushEnabled) await PushService.instance.registerDevice();
  }

  /// เซิร์ฟเวอร์บอกว่าบัตรผ่านหมดอายุ ให้กลับไปล็อกอินใหม่
  /// ยังไม่ล้างข้อมูลในเครื่อง เพราะอาจมีงานที่ยังไม่ได้ส่ง คนเดิมล็อกอินกลับมาแล้วส่งต่อได้
  Future<void> _onSessionExpired() async {
    if (!_isLoggedIn) return; // หลายคำขอหมดอายุพร้อมกัน ทำครั้งเดียวพอ
    _isLoggedIn = false;
    _sessionExpired = true;
    await Repos.auth.logout();
    notifyListeners();
  }

  /// ล้างข้อมูลผู้ป่วยและการเตือนที่ตั้งไว้ในเครื่องนี้
  Future<void> _clearDevice() async {
    await NotificationService.instance.cancelAll();
    try {
      await LocalDb.instance.clearAll();
    } catch (error) {
      debugPrint('ล้างฐานข้อมูลในเครื่องไม่สำเร็จ: $error');
    }
  }
}

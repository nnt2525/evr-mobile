import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';

import '../data/data_changes.dart';
import '../data/repos.dart';
import 'notification_service.dart';

/// ถูกเรียกเมื่อมี Push เข้ามาตอนแอปปิดอยู่ ต้องเป็นฟังก์ชันนอก class
/// Android แสดงแจ้งเตือนให้เองอยู่แล้ว ส่วนการเก็บลงกล่องหน้า C05 ทำตอน /evr-local C05
@pragma('vm:entry-point')
Future<void> _onBackgroundMessage(RemoteMessage message) async {}

/// รับ Push (แจ้งเตือนที่เซิร์ฟเวอร์ส่งมาทางอินเทอร์เน็ต) ผ่าน Firebase Cloud Messaging
/// เครื่องที่ยังไม่มีไฟล์ google-services.json แอปเปิดได้ตามปกติ แค่ไม่ได้รับ Push
class PushService {
  PushService._();
  static final instance = PushService._();

  bool _ready = false; // ตั้งค่า Firebase สำเร็จแล้ว
  bool _signedIn = false;
  String? _token; // รหัสของเครื่องนี้ เซิร์ฟเวอร์ใช้บอก Firebase ว่าจะส่งไปเครื่องไหน

  /// ถูกเรียกเมื่อผู้ใช้แตะ Push route คือหน้าที่จะเปิด
  void Function(String route)? onTap;

  /// แอปถูกเปิดจากการแตะ Push ตอนที่ปิดอยู่ ต้องไปหน้านี้หลังแอปพร้อม
  String? launchRoute;

  /// เรียกครั้งเดียวตอนเปิดแอป
  Future<void> init() async {
    try {
      await Firebase.initializeApp();
      final messaging = FirebaseMessaging.instance;
      FirebaseMessaging.onBackgroundMessage(_onBackgroundMessage);
      FirebaseMessaging.onMessage.listen(_showInApp);
      FirebaseMessaging.onMessageOpenedApp.listen((message) => onTap?.call(routeFor(message.data)));
      messaging.onRegistered.listen(_saveToken);
      final launchMessage = await messaging.getInitialMessage();
      if (launchMessage != null) launchRoute = routeFor(launchMessage.data);
      _ready = true;
    } catch (error) {
      final reason = '$error'.split('\n').first; // บรรทัดถัดไปเป็นรายละเอียดของ Java ยาวมาก
      debugPrint('ยังไม่ได้ตั้งค่า Firebase จึงไม่ได้รับ Push แต่แอปยังใช้งานได้: $reason');
    }
  }

  /// เลือกหน้าที่จะเปิด จากข้อมูลที่เซิร์ฟเวอร์แนบมากับ Push (ดู "การส่ง Push" ใน docs/api.md)
  static String routeFor(Map<String, dynamic> data) => switch (data) {
    {'type': 'emergency', 'alert_id': final id} => '/alert/$id/live',
    {'type': 'resolved', 'alert_id': final id} => '/alert/$id',
    {'type': 'device', 'patient_id': final id} => '/patient/$id',
    {'type': 'announcement', 'announcement_id': final id} => '/notifications?announcement=$id',
    _ => '/notifications',
  };

  /// เลือกช่องแจ้งเตือน ซึ่งกำหนดว่าดังแค่ไหน
  static NotificationChannel channelFor(Map<String, dynamic> data) => switch (data['type']) {
    'device' => NotificationChannel.device,
    'resolved' || 'announcement' => NotificationChannel.announcement,
    _ => NotificationChannel.emergency, // ไม่รู้ประเภทให้ดังไว้ก่อน ดีกว่าพลาดเหตุฉุกเฉิน
  };

  /// เรียกหลังล็อกอิน บอกเซิร์ฟเวอร์ว่าส่ง Push ของบัญชีนี้มาที่เครื่องนี้
  Future<void> registerDevice() async {
    if (!_ready) return;
    _signedIn = true;
    try {
      await FirebaseMessaging.instance.register(); // ได้รหัสแล้ว Firebase จะเรียก _saveToken
    } catch (error) {
      debugPrint('ลงทะเบียนรับ Push ไม่สำเร็จ: $error');
    }
  }

  /// เรียกก่อนออกจากระบบ ไม่งั้นคนถัดไปที่ใช้เครื่องนี้จะได้แจ้งเตือนของคนก่อน
  Future<void> unregisterDevice() async {
    _signedIn = false;
    final token = _token;
    if (token == null) return;
    try {
      // ไม่มีเน็ตก็ต้องออกจากระบบได้ จึงรอไม่เกิน 3 วินาที
      await Repos.user.deletePushToken(token).timeout(const Duration(seconds: 3));
    } catch (error) {
      debugPrint('ยกเลิกรับ Push ไม่สำเร็จ: $error');
    }
  }

  Future<void> _saveToken(String token) async {
    _token = token;
    if (!_signedIn) return;
    try {
      await Repos.user.savePushToken(token);
    } catch (error) {
      debugPrint('ส่งรหัสเครื่องให้เซิร์ฟเวอร์ไม่สำเร็จ: $error');
    }
  }

  /// ตอนแอปเปิดอยู่ Android ไม่แสดง Push ให้ จึงแสดงเป็นแจ้งเตือนในเครื่องแทน
  Future<void> _showInApp(RemoteMessage message) async {
    dataChanges.notify(); // เช่น มีเหตุใหม่ หน้าที่เปิดอยู่ต้องโหลดข้อมูลใหม่
    final notification = message.notification;
    if (notification == null) return;
    // เลข id ของ Android ต้องเป็นบวกและไม่เกิน 31 บิต
    final id = message.messageId.hashCode & 0x7fffffff;
    await NotificationService.instance.show(
      id: id,
      channel: channelFor(message.data),
      title: notification.title ?? '',
      body: notification.body ?? '',
      route: routeFor(message.data),
    );
  }
}

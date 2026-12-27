import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

/// ช่องแจ้งเตือน ผู้ใช้ปิดทีละช่องได้ในตั้งค่าของ Android
enum NotificationChannel {
  emergency('emergency', 'เหตุฉุกเฉิน', 'มีเสียงขอความช่วยเหลือจากผู้ป่วย', Importance.max),
  device('device', 'สถานะบอร์ด', 'บอร์ดออฟไลน์หรือกลับมาออนไลน์', Importance.high),
  round('round', 'รอบตรวจเยี่ยม', 'เตือนเมื่อถึงเวลาตรวจเยี่ยมที่ตั้งไว้', Importance.high),
  announcement('announcement', 'ประกาศ', 'ประกาศจากผู้ดูแลระบบ', Importance.defaultImportance);

  const NotificationChannel(this.id, this.label, this.description, this.importance);

  final String id;
  final String label;
  final String description;
  final Importance importance;
}

/// แจ้งเตือนจากในเครื่อง (Local Notification) ใช้ได้แม้ไม่มีเน็ต
class NotificationService {
  NotificationService._();
  static final instance = NotificationService._();

  final _plugin = FlutterLocalNotificationsPlugin();

  /// false = ตั้งค่าไม่สำเร็จ (หรือกำลังรัน test) คำสั่งด้านล่างจะไม่ทำอะไร แอปส่วนอื่นยังใช้ได้
  bool _ready = false;

  /// ถูกเรียกเมื่อผู้ใช้แตะแจ้งเตือน route คือหน้าที่จะเปิด
  void Function(String route)? onTap;

  AndroidFlutterLocalNotificationsPlugin? get _android =>
      _plugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();

  /// เรียกครั้งเดียวตอนเปิดแอป
  Future<void> init() async {
    try {
      tz_data.initializeTimeZones();
      tz.setLocalLocation(tz.getLocation('Asia/Bangkok'));
      await _plugin.initialize(
        settings: const InitializationSettings(
          android: AndroidInitializationSettings('@mipmap/ic_launcher'),
        ),
        onDidReceiveNotificationResponse: (response) {
          final route = response.payload;
          if (route != null && route.isNotEmpty) onTap?.call(route);
        },
      );
      for (final channel in NotificationChannel.values) {
        await _android?.createNotificationChannel(
          AndroidNotificationChannel(
            channel.id,
            channel.label,
            description: channel.description,
            importance: channel.importance,
          ),
        );
      }
      _ready = true;
    } catch (error) {
      debugPrint('ตั้งค่าแจ้งเตือนในเครื่องไม่สำเร็จ แอปยังใช้งานต่อได้: $error');
    }
  }

  /// Android 13 ขึ้นไปต้องถามผู้ใช้ก่อนว่าให้แสดงแจ้งเตือนได้ไหม
  Future<bool> requestPermission() async {
    if (!_ready) return false;
    return await _android?.requestNotificationsPermission() ?? true;
  }

  /// ถ้าแอปถูกเปิดจากการแตะแจ้งเตือน จะได้หน้าที่ต้องเปิด ไม่ใช่จะได้ null
  Future<String?> launchRoute() async {
    if (!_ready) return null;
    final details = await _plugin.getNotificationAppLaunchDetails();
    if (details == null || !details.didNotificationLaunchApp) return null;
    return details.notificationResponse?.payload;
  }

  /// แสดงแจ้งเตือนทันที
  Future<void> show({
    required int id,
    required NotificationChannel channel,
    required String title,
    required String body,
    String? route,
  }) async {
    if (!_ready) return;
    await _plugin.show(
      id: id,
      title: title,
      body: body,
      notificationDetails: _details(channel),
      payload: route,
    );
  }

  /// เตือนทุกวันเวลาเดิม ใช้กับรอบตรวจเยี่ยม
  /// แบบ inexact เวลาคลาดได้บ้าง แต่ไม่ต้องขอสิทธิ์พิเศษที่ Google Play จำกัด
  Future<void> scheduleDaily({
    required int id,
    required int hour,
    required int minute,
    required String title,
    required String body,
    String? route,
  }) async {
    if (!_ready) return;
    final now = tz.TZDateTime.now(tz.local);
    var first = tz.TZDateTime(tz.local, now.year, now.month, now.day, hour, minute);
    // เลยเวลาของวันนี้แล้ว ให้เริ่มพรุ่งนี้
    if (!first.isAfter(now)) first = first.add(const Duration(days: 1));
    await _plugin.zonedSchedule(
      id: id,
      title: title,
      body: body,
      scheduledDate: first,
      notificationDetails: _details(NotificationChannel.round),
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      matchDateTimeComponents: DateTimeComponents.time, // ซ้ำทุกวันที่เวลาเดิม
      payload: route,
    );
  }

  /// ยกเลิกแจ้งเตือนที่ตั้งไว้ ใช้เลข id ที่เก็บไว้ตอนตั้ง
  Future<void> cancel(Iterable<int> ids) async {
    if (!_ready) return;
    for (final id in ids) {
      await _plugin.cancel(id: id);
    }
  }

  /// ยกเลิกทั้งหมด ใช้ตอนออกจากระบบ
  Future<void> cancelAll() async {
    if (_ready) await _plugin.cancelAll();
  }

  NotificationDetails _details(NotificationChannel channel) => NotificationDetails(
    android: AndroidNotificationDetails(
      channel.id,
      channel.label,
      channelDescription: channel.description,
      importance: channel.importance,
      priority: channel.importance == Importance.defaultImportance
          ? Priority.defaultPriority
          : Priority.high,
    ),
  );
}

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'app.dart';
import 'services/notification_service.dart';
import 'services/push_service.dart';
import 'state/auth_state.dart';
import 'state/settings_state.dart';

/// จุดเริ่มต้นของแอป เตรียมของที่ต้องมีก่อน แล้วเปิดหน้าแรก
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized(); // ต้องเรียกก่อนใช้ความสามารถของโทรศัพท์

  final settings = await SettingsState.load();
  final auth = AuthState(settings);
  await NotificationService.instance.init();
  await PushService.instance.init();
  unawaited(auth.init()); // ตรวจการล็อกอินต่อเบื้องหลัง ระหว่างนี้แสดงหน้าโลโก้

  runApp(
    // provider ทำให้ทุกหน้าหยิบสองตัวนี้ไปใช้ได้ ด้วย context.watch และ context.read
    MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: auth),
        ChangeNotifierProvider.value(value: settings),
      ],
      child: const EvrApp(),
    ),
  );
}

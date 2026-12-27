import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import 'data/data_changes.dart';
import 'router.dart';
import 'services/notification_service.dart';
import 'services/push_service.dart';
import 'state/auth_state.dart';
import 'state/page_access.dart';
import 'theme.dart';

/// ตัวแอป: ใส่ธีม ภาษาไทย และเส้นทาง แล้วพาไปหน้าที่ถูกต้องเมื่อแตะแจ้งเตือน
class EvrApp extends StatefulWidget {
  const EvrApp({super.key});

  @override
  State<EvrApp> createState() => _EvrAppState();
}

class _EvrAppState extends State<EvrApp> {
  late final AuthState _auth = context.read<AuthState>();

  /// สร้างครั้งเดียว ถ้าสร้างใหม่ทุกครั้งที่วาดจอ แอปจะเด้งกลับหน้าแรก
  late final GoRouter _router = createRouter(_auth);

  late final AppLifecycleListener _lifecycle;

  /// หน้าที่ต้องเปิดจากการแตะแจ้งเตือน เก็บไว้ก่อนจนกว่าจะล็อกอินเสร็จ
  String? _waitingRoute;

  @override
  void initState() {
    super.initState();
    // สลับกลับมาที่แอป ข้อมูลอาจเก่าแล้ว ให้หน้าที่เปิดอยู่โหลดใหม่
    _lifecycle = AppLifecycleListener(onResume: dataChanges.notify);
    NotificationService.instance.onTap = _openRoute;
    PushService.instance.onTap = _openRoute;
    _auth.addListener(_openWaitingRoute);
    _checkLaunchRoute();
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    _auth.removeListener(_openWaitingRoute);
    _router.dispose();
    super.dispose();
  }

  /// แอปถูกเปิดขึ้นมาเพราะแตะแจ้งเตือนหรือเปล่า
  Future<void> _checkLaunchRoute() async {
    final route =
        PushService.instance.launchRoute ?? await NotificationService.instance.launchRoute();
    if (route != null) _openRoute(route);
  }

  void _openRoute(String route) {
    _waitingRoute = route;
    _openWaitingRoute();
  }

  void _openWaitingRoute() {
    final route = _waitingRoute;
    if (route == null || !_auth.isReady || !_auth.isLoggedIn) return;
    _waitingRoute = null;
    // รอให้หน้าแรกขึ้นก่อนแล้วค่อยเปิดทับ ปุ่ม Back จึงกลับหน้าแรกได้
    WidgetsBinding.instance
      ..addPostFrameCallback((_) => isTab(route) ? _router.go(route) : _router.push(route))
      ..ensureVisualUpdate();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'EVR',
      debugShowCheckedModeBanner: false, // ปิดป้าย DEBUG มุมขวาบน ไม่ให้บังปุ่มบนแถบชื่อหน้า
      theme: buildAppTheme(),
      locale: const Locale('th'), // ปฏิทินและปุ่มสำเร็จรูปของ Flutter เป็นภาษาไทย
      supportedLocales: const [Locale('th')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      routerConfig: _router,
      // ไอคอนบนแถบสถานะเป็นสีเข้ม จะได้เห็นชัดบนหน้าพื้นขาวที่ไม่มีแถบชื่อหน้า
      builder: (context, page) => AnnotatedRegion(value: SystemUiOverlayStyle.dark, child: page!),
    );
  }
}

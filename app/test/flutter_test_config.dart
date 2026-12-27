import 'dart:async';
import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

/// flutter test เรียกไฟล์นี้เองก่อนทุก test ในโฟลเดอร์
/// โหลดฟอนต์จริงของแอป เพราะฟอนต์เริ่มต้นของ test กว้างกว่าของจริง จะฟ้องว่าล้นทั้งที่ไม่ล้น
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  TestWidgetsFlutterBinding.ensureInitialized();
  final families = jsonDecode(await rootBundle.loadString('FontManifest.json')) as List;
  for (final family in families) {
    final loader = FontLoader(family['family'] as String);
    for (final font in family['fonts'] as List) {
      loader.addFont(rootBundle.load(font['asset'] as String));
    }
    await loader.load();
  }
  await testMain();
}

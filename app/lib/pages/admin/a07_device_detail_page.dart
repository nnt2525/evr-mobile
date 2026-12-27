import 'package:flutter/material.dart';

import '../../widgets/placeholder_page.dart';

/// A07 รายละเอียดอุปกรณ์ · เจ้าของ: กิต
/// ภาพ: design/mockup/A07_device_detail.png · รายละเอียด: docs/people/kit.md
class DeviceDetailPage extends StatelessWidget {
  const DeviceDetailPage({super.key, required this.deviceId});

  /// เลขอุปกรณ์ที่จะแสดง
  final int deviceId;

  @override
  Widget build(BuildContext context) => const PlaceholderPage('A07');
}

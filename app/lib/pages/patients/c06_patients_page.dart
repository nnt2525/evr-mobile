import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../data/repos.dart';
import '../../theme.dart';
import '../../widgets/async_view.dart';
import '../../widgets/state_views.dart';

/// C06 ผู้ป่วยในความดูแล · เจ้าของ: อัง
/// ภาพ: design/mockup/C06_patients.png · รายละเอียด: docs/people/ang.md
class PatientsPage extends StatelessWidget {
  const PatientsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('ผู้ป่วยในความดูแล'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: AppSizes.page),
            child: FilledButton.icon(
              onPressed: () => context.push('/patient/new'),
              icon: const Icon(Icons.add),
              label: const Text('เพิ่มผู้ป่วย'),
            ),
          ),
        ],
      ),
      body: AsyncView(
        load: Repos.patient.list,
        isEmpty: (patients) => patients.isEmpty,
        empty: const EmptyView(message: 'ยังไม่มีผู้ป่วยในความดูแล', icon: Icons.people_outline),
        builder: (context, patients) => ListView.separated(
          physics: const AlwaysScrollableScrollPhysics(), // รายการสั้นก็ดึงลงเพื่อโหลดใหม่ได้
          padding: const EdgeInsets.all(AppSizes.page),
          itemCount: patients.length,
          separatorBuilder: (context, index) => const SizedBox(height: AppSizes.gap),
          itemBuilder: (context, index) => Text(patients[index].name),
        ),
      ),
    );
  }
}

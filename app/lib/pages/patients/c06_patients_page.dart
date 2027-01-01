import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../data/repos.dart';
import '../../models/patient.dart';
import '../../theme.dart';
import '../../widgets/app_card.dart';
import '../../widgets/async_view.dart';
import '../../widgets/initial_avatar.dart';
import '../../widgets/state_views.dart';
import '../../widgets/status_pill.dart';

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
          itemBuilder: (context, index) => _PatientCard(patients[index]),
        ),
      ),
    );
  }
}

/// การ์ดผู้ป่วยหนึ่งคน กดแล้วไปหน้าข้อมูลผู้ป่วย (C07)
class _PatientCard extends StatelessWidget {
  const _PatientCard(this.patient);

  final Patient patient;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final offline = patient.hasOfflineDevice;

    return AppCard(
      onTap: () => context.push('/patient/${patient.id}'),
      child: Row(
        children: [
          InitialAvatar(patient.name, color: AppColors.patientAvatar(patient.id)),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(patient.name, style: text.titleMedium),
                const SizedBox(height: 2),
                Text(
                  // โรคประจำตัวว่างได้ ถ้าว่างให้เหลือแค่อายุ ไม่มีจุดคั่นค้าง
                  patient.condition.isEmpty
                      ? '${patient.age} ปี'
                      : '${patient.age} ปี · ${patient.condition}',
                  style: text.bodySmall,
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          ConstrainedBox(
            // ชื่อห้องยาวจะถูกตัด ไม่เบียดชื่อผู้ป่วย
            constraints: const BoxConstraints(maxWidth: 150),
            child: StatusPill(
              offline ? '${patient.room} · ออฟไลน์' : patient.room,
              tone: offline ? Tone.red : Tone.blue,
            ),
          ),
        ],
      ),
    );
  }
}

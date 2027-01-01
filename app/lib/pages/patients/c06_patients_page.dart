import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../data/repos.dart';
import '../../models/alert_event.dart';
import '../../models/patient.dart';
import '../../theme.dart';
import '../../widgets/app_card.dart';
import '../../widgets/async_view.dart';
import '../../widgets/filter_chips.dart';
import '../../widgets/initial_avatar.dart';
import '../../widgets/search_field.dart';
import '../../widgets/state_views.dart';
import '../../widgets/status_pill.dart';

/// C06 ผู้ป่วยในความดูแล · เจ้าของ: อัง
/// ภาพ: design/mockup/C06_patients.png · รายละเอียด: docs/people/ang.md
class PatientsPage extends StatefulWidget {
  const PatientsPage({super.key});

  @override
  State<PatientsPage> createState() => _PatientsPageState();
}

/// ตัวกรอง 3 แบบ เลือกได้ทีละแบบ
enum _Filter { all, alert, offline }

class _PatientsPageState extends State<PatientsPage> {
  String _query = '';
  _Filter _filter = _Filter.all;

  /// ดึงผู้ป่วยกับเหตุที่ยังไม่ปิดมาพร้อมกันเป็นชุด
  Future<(List<Patient>, List<AlertEvent>)> _load() async =>
      (await Repos.patient.list(), await Repos.alert.active());

  /// คำค้นอยู่ในชื่อ ห้อง หรือ MAC ของบอร์ดไหม ไม่สนตัวพิมพ์เล็กใหญ่
  bool _matchesQuery(Patient patient) {
    final texts = [patient.name, patient.room, for (final device in patient.devices) device.mac];
    return texts.any((text) => text.toLowerCase().contains(_query.toLowerCase()));
  }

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
        load: _load,
        isEmpty: (data) => data.$1.isEmpty, // $1 = ตัวแรกในชุด คือรายชื่อผู้ป่วย
        empty: const EmptyView(message: 'ยังไม่มีผู้ป่วยในความดูแล', icon: Icons.people_outline),
        builder: (context, data) {
          final (patients, alerts) = data;
          return _buildList(patients, alerts);
        },
      ),
    );
  }

  Widget _buildList(List<Patient> patients, List<AlertEvent> alerts) {
    // Set เก็บค่าไม่ซ้ำ ผู้ป่วยที่มีเหตุค้างหลายเหตุจึงนับเป็นคนเดียว
    final alertIds = {for (final alert in alerts) alert.patientId};

    bool matchesFilter(Patient patient, _Filter filter) => switch (filter) {
      _Filter.all => true,
      _Filter.alert => alertIds.contains(patient.id),
      _Filter.offline => patient.hasOfflineDevice,
    };
    int count(_Filter filter) => patients.where((patient) => matchesFilter(patient, filter)).length;

    final shown = patients
        .where((patient) => matchesFilter(patient, _filter) && _matchesQuery(patient))
        .toList();

    // ไม่ใช้ ListView เพราะเลื่อนลงไกล ๆ แล้วช่องค้นหาจะถูกทิ้ง คำที่พิมพ์ไว้หาย
    return SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(), // รายการสั้นก็ดึงลงเพื่อโหลดใหม่ได้
      padding: const EdgeInsets.all(AppSizes.page),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SearchField(
            hint: 'ค้นหาชื่อ ห้อง หรือ MAC',
            onChanged: (text) => setState(() => _query = text),
          ),
          const SizedBox(height: 8),
          FilterChips(
            options: {
              _Filter.all: 'ทั้งหมด (${count(_Filter.all)})',
              _Filter.alert: 'มีเหตุค้าง (${count(_Filter.alert)})',
              _Filter.offline: 'อุปกรณ์ออฟไลน์ (${count(_Filter.offline)})',
            },
            selected: _filter,
            onSelected: (value) => setState(() => _filter = value),
          ),
          const SizedBox(height: 8),
          Text(
            'ผู้ป่วยที่ได้รับมอบหมาย ${patients.length} ราย',
            style: Theme.of(context).textTheme.bodySmall,
          ),
          const SizedBox(height: AppSizes.gap),
          if (shown.isEmpty)
            const EmptyView(message: 'ไม่พบผู้ป่วยที่ตรงกับการค้นหา', icon: Icons.search_off),
          for (final patient in shown)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSizes.gap),
              child: _PatientCard(patient),
            ),
        ],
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

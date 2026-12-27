import 'package:flutter/material.dart';

import '../data/app_exception.dart';
import '../data/data_changes.dart';
import '../theme.dart';
import 'info_box.dart';
import 'state_views.dart';

/// ส่วนของหน้าที่ต้องรอข้อมูล จัดการให้ครบ 4 สภาพ: กำลังโหลด ว่าง ผิดพลาด มีข้อมูล
/// ดึงหน้าลงเพื่อโหลดใหม่ได้ และโหลดใหม่เองเมื่อหน้าอื่นแก้ข้อมูล (ดู data/data_changes.dart)
/// โหลดใหม่ไม่สำเร็จ ข้อมูลเดิมยังอยู่ และมีกล่องเตือนด้านบนว่าไม่ใช่ข้อมูลล่าสุด
///
/// AsyncView(
///   load: Repos.patient.list,
///   isEmpty: (patients) => patients.isEmpty,
///   empty: const EmptyView(message: 'ยังไม่มีผู้ป่วยในความดูแล'),
///   builder: (context, patients) => ListView(...),
/// )
///
/// หน้าที่ใช้ข้อมูลหลายเรื่อง ให้เขียนฟังก์ชันที่ดึงครบแล้วคืนพร้อมกันเป็นชุด (record) เช่น
/// `_load() async => (await Repos.patient.list(), await Repos.alert.active())`
/// แล้วแยกใน builder: `final (patients, alerts) = data;`
///
/// เงื่อนไขที่ใช้โหลดเปลี่ยนได้ เช่น เลือกวันอื่น ให้ใส่ key: ValueKey(วันที่) จะได้โหลดใหม่
/// ใน load ห้ามเรียกคำสั่งที่แก้ข้อมูล ไม่งั้นจะโหลดวนไม่จบ
///
/// หน้าแก้ไขที่มีช่องพิมพ์ ให้แยกฟอร์มเป็น StatefulWidget ของตัวเอง แล้วใส่ค่าเดิมให้ controller
/// ใน initState ของฟอร์ม เช่น `builder: (context, patient) => _PatientForm(patient: patient)`
/// ห้ามใส่ค่าใน load หรือ builder เพราะทำงานใหม่ทุกครั้งที่โหลดใหม่ ข้อความที่พิมพ์ค้างจะหาย
class AsyncView<T> extends StatefulWidget {
  const AsyncView({
    super.key,
    required this.load,
    required this.builder,
    this.isEmpty,
    this.empty = const EmptyView(message: 'ยังไม่มีข้อมูล'),
  });

  final Future<T> Function() load;
  final Widget Function(BuildContext context, T data) builder;
  final bool Function(T data)? isEmpty;
  final Widget empty;

  @override
  State<AsyncView<T>> createState() => _AsyncViewState<T>();
}

class _AsyncViewState<T> extends State<AsyncView<T>> {
  T? _data;
  bool _hasData = false;
  AppException? _error;
  int _latestRound = 0;

  @override
  void initState() {
    super.initState();
    dataChanges.addListener(_load);
    _load();
  }

  @override
  void dispose() {
    dataChanges.removeListener(_load); // หน้าปิดไปแล้วต้องเลิกฟัง
    super.dispose();
  }

  Future<void> _load() async {
    final round = ++_latestRound;
    T? data;
    AppException? error;
    try {
      data = await widget.load();
    } on AppException catch (caught) {
      error = caught;
    } catch (caught, stack) {
      // ไม่ใช่เรื่องเน็ตหรือเซิร์ฟเวอร์ แต่โค้ดของเราผิด แสดงตัวแดงใน console ว่าผิดบรรทัดไหน
      FlutterError.reportError(FlutterErrorDetails(exception: caught, stack: stack));
      error = const AppException('แอปทำงานผิดพลาด กรุณาลองใหม่');
    }
    // หน้าปิดไปแล้ว หรือมีรอบใหม่กว่าเริ่มไปแล้ว ผลรอบนี้ไม่ใช้
    if (!mounted || round != _latestRound) return;
    setState(() {
      _error = error;
      if (error == null) {
        _data = data;
        _hasData = true;
      }
    });
  }

  void _retry() {
    setState(() => _error = null); // กลับไปแสดงวงกลมหมุนระหว่างลองใหม่
    _load();
  }

  @override
  Widget build(BuildContext context) {
    if (_hasData) {
      final data = _data as T;
      final isEmpty = widget.isEmpty?.call(data) ?? false;
      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (_error != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(AppSizes.page, AppSizes.gap, AppSizes.page, 0),
              child: InfoBox(
                message: 'โหลดข้อมูลล่าสุดไม่ได้ กำลังแสดงข้อมูลเดิม: $_error',
                tone: Tone.yellow,
                icon: Icons.cloud_off_outlined,
              ),
            ),
          Flexible(
            child: RefreshIndicator(
              onRefresh: _load,
              child: isEmpty
                  ? _ScrollableCenter(child: widget.empty)
                  : widget.builder(context, data),
            ),
          ),
        ],
      );
    }
    if (_error != null) {
      return _ScrollableCenter(
        child: ErrorView(message: '$_error', onRetry: _retry),
      );
    }
    return const Center(child: CircularProgressIndicator());
  }
}

/// วางกลางจอ แต่ยังเลื่อนได้ จึงดึงลงเพื่อโหลดใหม่ได้แม้หน้าว่าง และไม่ล้นบนจอเล็ก
class _ScrollableCenter extends StatelessWidget {
  const _ScrollableCenter({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        // อยู่ใน ListView อีกที เช่น รายการบอร์ดในฟอร์ม C08 ตัวนอกเลื่อนให้อยู่แล้ว
        if (!constraints.hasBoundedHeight) return Center(child: child);
        return SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight),
            child: Center(child: child),
          ),
        );
      },
    );
  }
}

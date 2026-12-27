import 'package:flutter/material.dart';

import '../data/data_changes.dart';
import 'dialogs.dart';
import 'state_views.dart';

/// ส่วนของหน้าที่ต้องรอข้อมูล จัดการให้ครบ 4 สภาพ: กำลังโหลด ว่าง ผิดพลาด มีข้อมูล
/// ดึงหน้าลงเพื่อโหลดใหม่ได้ และโหลดใหม่เองเมื่อหน้าอื่นแก้ข้อมูล (ดู data/data_changes.dart)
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
  Object? _error;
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
    Object? error;
    try {
      data = await widget.load();
    } catch (caught) {
      error = caught;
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

  /// ดึงหน้าลง ถ้าไม่สำเร็จให้ข้อมูลเดิมอยู่ต่อ แล้วบอกสาเหตุด้านล่างจอ
  Future<void> _refresh() async {
    await _load();
    if (mounted && _hasData && _error != null) showMessage(context, '$_error', isError: true);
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
      return RefreshIndicator(
        onRefresh: _refresh,
        child: isEmpty ? _ScrollableCenter(child: widget.empty) : widget.builder(context, data),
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
      builder: (context, constraints) => SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: constraints.maxHeight),
          child: Center(child: child),
        ),
      ),
    );
  }
}

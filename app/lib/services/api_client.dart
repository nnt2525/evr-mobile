import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../config.dart';
import '../data/app_exception.dart';
import '../data/data_changes.dart';
import 'token_storage.dart';

/// ตัวเรียก API ที่ทั้งแอปใช้ร่วมกัน
/// - แนบบัตรผ่าน (token) ให้ทุกคำขอ
/// - แปลงข้อผิดพลาดทุกแบบเป็น AppException ที่มีข้อความภาษาไทย
class ApiClient {
  ApiClient({TokenStorage? tokens, Dio? dio})
    : _tokens = tokens ?? TokenStorage(),
      _dio = dio ?? Dio() {
    _dio.options
      ..baseUrl = apiBaseUrl
      ..connectTimeout = const Duration(seconds: 10)
      ..receiveTimeout = const Duration(seconds: 20);
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          final token = await _tokens.read();
          if (token != null) options.headers['Authorization'] = 'Bearer $token';
          handler.next(options);
        },
      ),
    );
  }

  /// ตัวเดียวที่ทั้งแอปใช้ร่วมกัน (test สร้างตัวใหม่เองได้)
  static final instance = ApiClient();

  final Dio _dio;
  final TokenStorage _tokens;

  /// ถูกเรียกเมื่อเซิร์ฟเวอร์ตอบ 401 ทั้งที่แนบบัตรผ่านไปแล้ว แปลว่าบัตรหมดอายุ
  /// AuthState เป็นคนใส่คำสั่งให้ คือพากลับไปหน้าเข้าสู่ระบบ
  VoidCallback? onSessionExpired;

  /// true เมื่อคำขอล่าสุดต่อเซิร์ฟเวอร์ไม่ได้ หน้าจอใช้แสดงว่าออฟไลน์
  static final offline = ValueNotifier<bool>(false);

  /// ใช้กับ API ที่ตอบก้อนเดียว เช่น {"id": 1}
  Future<Map<String, dynamic>> getMap(String path, {Map<String, dynamic>? query}) async =>
      _toMap(await _send(() => _dio.get<dynamic>(path, queryParameters: query)));

  /// ใช้กับ API ที่ตอบเป็นรายการ รับได้ทั้ง [...] และ {"data": [...]}
  Future<List<Map<String, dynamic>>> getList(String path, {Map<String, dynamic>? query}) async =>
      _toList(await _send(() => _dio.get<dynamic>(path, queryParameters: query)));

  // สามคำสั่งนี้เปลี่ยนข้อมูลบนเซิร์ฟเวอร์ สำเร็จแล้วจึงบอกทุกหน้าที่เปิดค้างอยู่ให้โหลดใหม่

  Future<Map<String, dynamic>> post(String path, [Object? data]) =>
      _change(() => _dio.post<dynamic>(path, data: data));

  Future<Map<String, dynamic>> put(String path, [Object? data]) =>
      _change(() => _dio.put<dynamic>(path, data: data));

  Future<Map<String, dynamic>> delete(String path, [Object? data]) =>
      _change(() => _dio.delete<dynamic>(path, data: data));

  /// ส่งไฟล์ เช่น รูปโปรไฟล์ field คือชื่อช่องที่เซิร์ฟเวอร์รอรับ
  Future<Map<String, dynamic>> upload(
    String path, {
    required String field,
    required File file,
  }) async {
    final form = FormData.fromMap({field: await MultipartFile.fromFile(file.path)});
    return post(path, form);
  }

  /// โหลดไฟล์ที่ต้องแนบบัตรผ่าน เช่น ไฟล์เสียง มาเก็บเป็นไฟล์ชั่วคราวในเครื่อง
  Future<File> download(String path) async {
    final folder = await getTemporaryDirectory();
    final file = File(p.join(folder.path, p.basename(Uri.parse(path).path)));
    await _send(() => _dio.download(path, file.path));
    return file;
  }

  Future<Map<String, dynamic>> _change(Future<Response<dynamic>> Function() request) async {
    final data = await _send(request);
    dataChanges.notify();
    return _toMap(data);
  }

  Future<dynamic> _send(Future<Response<dynamic>> Function() request) async {
    try {
      final response = await request();
      offline.value = false;
      return response.data;
    } on DioException catch (error) {
      throw _toAppException(error);
    }
  }

  Map<String, dynamic> _toMap(dynamic data) {
    if (data is Map) return Map<String, dynamic>.from(data);
    if (data == null || data == '') return {};
    throw const AppException('เซิร์ฟเวอร์ตอบข้อมูลผิดรูปแบบ');
  }

  List<Map<String, dynamic>> _toList(dynamic data) {
    final list = data is Map ? data['data'] : data;
    if (list == null) return []; // ภาษา Go ตอบรายการว่างเป็น null ได้
    if (list is! List) throw const AppException('เซิร์ฟเวอร์ตอบข้อมูลผิดรูปแบบ');
    return [for (final item in list) Map<String, dynamic>.from(item as Map)];
  }

  AppException _toAppException(DioException error) {
    final status = error.response?.statusCode;
    final data = error.response?.data;
    offline.value = error.response == null;

    // ล็อกอินผิดก็ได้ 401 เหมือนกัน แต่ตอนนั้นยังไม่มีบัตรผ่าน จึงต้องเช็กก่อนว่าแนบไปหรือเปล่า
    final sentToken = error.requestOptions.headers.containsKey('Authorization');
    if (status == 401 && sentToken) onSessionExpired?.call();

    // backend ของเราบอกข้อผิดพลาดในช่อง error (แอปตัวอย่างของอาจารย์ใช้ช่อง message)
    if (data is Map && data['error'] != null) {
      return AppException('${data['error']}', statusCode: status, field: data['field']?.toString());
    }
    return AppException(_defaultMessage(error.type, status), statusCode: status);
  }

  String _defaultMessage(DioExceptionType type, int? status) {
    if (status != null) {
      return switch (status) {
        401 => 'กรุณาเข้าสู่ระบบใหม่',
        403 => 'ไม่มีสิทธิ์ทำรายการนี้',
        404 => 'ไม่พบข้อมูล',
        >= 500 => 'เซิร์ฟเวอร์มีปัญหา กรุณาลองใหม่ภายหลัง',
        _ => 'ทำรายการไม่สำเร็จ (รหัส $status)',
      };
    }
    return switch (type) {
      DioExceptionType.connectionTimeout ||
      DioExceptionType.receiveTimeout ||
      DioExceptionType.sendTimeout => 'เซิร์ฟเวอร์ตอบช้าเกินไป กรุณาลองใหม่',
      _ => 'เชื่อมต่อเซิร์ฟเวอร์ไม่ได้ กรุณาตรวจอินเทอร์เน็ต',
    };
  }
}

import 'package:dio/dio.dart';

import 'api_exception.dart';

class ApiClient {
  ApiClient(String baseUrl)
    : _dio = Dio(
        BaseOptions(
          baseUrl: baseUrl,
          connectTimeout: const Duration(seconds: 10),
          receiveTimeout: const Duration(seconds: 120),
          headers: {'Accept': 'application/json'},
        ),
      );

  final Dio _dio;
  String? _token;
  void Function()? onUnauthorized;

  void setBase(String url) => _dio.options.baseUrl = url;

  void setToken(String? token) => _token = token;

  Options get _options => Options(
    headers: _token == null ? null : {'Authorization': 'Bearer $_token'},
  );

  Future<dynamic> get(String path, {Map<String, dynamic>? query}) =>
      _run(() => _dio.get(path, queryParameters: query, options: _options));

  Future<dynamic> post(String path, [Object? data]) =>
      _run(() => _dio.post(path, data: data, options: _options));

  Future<dynamic> patch(String path, Object? data) =>
      _run(() => _dio.patch(path, data: data, options: _options));

  Future<dynamic> delete(String path) =>
      _run(() => _dio.delete(path, options: _options));

  Future<dynamic> _run(Future<Response> Function() request) async {
    try {
      return (await request()).data;
    } on DioException catch (e) {
      throw _toApiException(e);
    }
  }

  ApiException _toApiException(DioException e) {
    final code = e.response?.statusCode;
    if (code == null) return ApiException('error_network');
    if (code == 401) {
      if (_token != null) onUnauthorized?.call();
      return ApiException('error_auth');
    }
    return ApiException('error_generic', _extractDetail(e.response?.data));
  }

  String? _extractDetail(dynamic data) {
    if (data is! Map) return null;
    final detail = data['detail'];
    if (detail is String) return detail;
    if (detail is List && detail.isNotEmpty) {
      final first = detail.first;
      if (first is Map && first['msg'] != null) return '${first['msg']}';
    }
    return null;
  }
}

import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

// Temporary local diagnostics. Never log URLs, body values or headers.
void watchPortal(Dio dio, {bool manual = false}) {
  if (!kDebugMode) return;
  String? label(RequestOptions request) {
    if (manual && request.path == '/signin.php') return 'Manual login';
    return switch (request.queryParameters['a']) {
      'getResAll' => 'Results list',
      'getResults' => 'Semester details',
      'viewIaMarksNew' => 'IA marks',
      _ => null,
    };
  }

  dio.interceptors.add(
    InterceptorsWrapper(
      onRequest: (request, handler) {
        final name = label(request);
        if (name != null) debugPrint('[NSync] $name requested');
        handler.next(request);
      },
      onResponse: (response, handler) {
        final name = label(response.requestOptions);
        if (name != null) {
          debugPrint(
            '[NSync] $name HTTP ${response.statusCode} ${_summary(response.data)}',
          );
        }
        handler.next(response);
      },
      onError: (error, handler) {
        final name = label(error.requestOptions);
        if (name != null) {
          debugPrint(
            '[NSync] $name ${error.type.name} HTTP ${error.response?.statusCode ?? "unavailable"}',
          );
        }
        handler.next(error);
      },
    ),
  );
}

String _summary(Object? body) {
  if (body is String) {
    if (body.trimLeft().startsWith('<')) return 'HTML';
    try {
      body = jsonDecode(body);
    } on FormatException {
      return 'non-JSON text';
    }
  }
  if (body is List) {
    if (body.isEmpty) return 'empty list';
    body = body.first;
  }
  if (body is! Map) return 'unexpected response format';
  final code = body['error_code'] ?? body['error'] ?? body['status'];
  final safe = RegExp(
    r'^(?:-?\d{1,4}|success|error|failed|failure)$',
    caseSensitive: false,
  );
  final status = code == null
      ? 'absent'
      : safe.hasMatch('$code')
      ? '$code'
      : 'redacted';
  String shape(Object? value) => switch (value) {
    List items => 'list(${items.length})',
    Map _ => 'object',
    null => 'absent',
    _ => 'scalar',
  };
  return 'status=$status data=${shape(body["data"])} body=${shape(body["body"])}';
}

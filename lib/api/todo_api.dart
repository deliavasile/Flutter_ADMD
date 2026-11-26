import 'dart:math';
import 'package:dio/dio.dart';
import '../models/todo.dart';

typedef RetryLogger = void Function(String message);

class TodoApi {
  final _dio = Dio(BaseOptions(
    baseUrl: 'https://jsonplaceholder.typicode.com',
  ));

  Future<List<Todo>> fetchTodos({
    String path = '/todos',
    RetryLogger? onLog,
  }) {
    return withRetry(() async {
      final res = await _dio.get(path);
      final raw = res.data as List<dynamic>;
      return raw
          .map((j) => Todo.fromJson(j as Map<String, dynamic>))
          .toList();
    }, onLog: onLog);
  }
}

String _reason(Object e) {
  if (e is DioException) {
    final code = e.response?.statusCode;
    return code != null ? 'HTTP $code' : e.type.name;
  }
  return e.toString();
}

Future<T> withRetry<T>(
  Future<T> Function() op, {
  int maxAttempts = 5,
  RetryLogger? onLog,
}) async {
  for (var i = 0; ; i++) {
    try {
      onLog?.call('Attempt ${i + 1}/$maxAttempts');
      return await op();
    } catch (e) {
      onLog?.call('Attempt ${i + 1} failed: ${_reason(e)}');
      if (i == maxAttempts - 1) {
        onLog?.call('Giving up');
        rethrow;
      }
      final base = 400 * (1 << i);
      final delay = base + Random().nextInt(base);
      onLog?.call('Retrying in $delay ms (base $base + jitter)');
      await Future.delayed(Duration(milliseconds: delay));
    }
  }
}
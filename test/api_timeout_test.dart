import 'package:app_mantenimiento/data/repositories/repositories.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  for (final type in [
    DioExceptionType.connectionTimeout,
    DioExceptionType.receiveTimeout,
    DioExceptionType.sendTimeout,
  ]) {
    test('traduce $type sin inventar un estado HTTP', () async {
      final client = ApiClient('http://localhost');
      addTearDown(client.dispose);
      await expectLater(
        client.ejecutar<void>(() async {
          throw DioException(
            requestOptions: RequestOptions(path: '/categorias'),
            type: type,
          );
        }),
        throwsA(
          isA<ApiException>()
              .having((error) => error.statusCode, 'estado HTTP', isNull)
              .having(
                (error) => error.message,
                'mensaje de conexión',
                contains('conectar'),
              ),
        ),
      );
    });
  }
}

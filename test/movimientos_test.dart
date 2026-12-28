import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:inventarios_app/data/models/models.dart';
import 'package:inventarios_app/data/repositories/repositories.dart';
import 'package:inventarios_app/providers/providers.dart';
import 'providers_test.dart' show FakeRepository;

class MockMovimientosRepository extends FakeRepository {
  int stock = 4;
  final historial = <Registro>[];
  @override
  Future<Registro> guardar(Map<String, dynamic> datos, {String? id}) async {
    final cantidad = datos['cantidad'] as int;
    final salida = datos['tipo'] == 'SALIDA';
    if (salida && cantidad > stock) {
      throw const ApiException('Stock insuficiente', statusCode: 409);
    }
    stock += salida ? -cantidad : cantidad;
    final item = Registro({...datos, 'id': historial.length.toString()});
    historial.add(item);
    return item;
  }

  @override
  Future<Pagina> listar(Map<String, dynamic> filtros) async {
    calls.add(filtros);
    final lista = historial
        .where(
          (r) => [
            'productoId',
            'tipo',
          ].every((k) => filtros[k] == null || r.texto(k) == filtros[k]),
        )
        .toList();
    return Pagina(lista, lista.length, 1);
  }
}

void main() {
  const salida = {'productoId': 'p', 'tipo': 'SALIDA', 'cantidad': 4};
  late ApiClient client;
  late ApiGestionRepository api;
  late MockMovimientosRepository fake;
  late MovimientosProvider provider;
  setUp(() {
    client = ApiClient('https://example.invalid');
    api = ApiGestionRepository(client, Modulo.movimientos);
    fake = MockMovimientosRepository();
    provider = MovimientosProvider(fake);
  });
  tearDown(() {
    client.dispose();
    provider.dispose();
  });
  test('envía POST sin motivo vacío ni cambios al mapa original', () async {
    final data = {...salida, 'motivo': '  '};
    client.dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (o, h) {
          expect(o.method, 'POST');
          expect(o.path, '/movimientos');
          expect(o.data, salida);
          h.resolve(Response(requestOptions: o, data: {'id': 'm'}));
        },
      ),
    );
    await api.guardar(data);
    expect(data['motivo'], '  ');
  });
  test('el repositorio conserva el 409 y su mensaje', () async {
    client.dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (o, h) => h.reject(
          DioException(
            requestOptions: o,
            response: Response(
              requestOptions: o,
              statusCode: 409,
              data: {'message': 'Sin stock'},
            ),
          ),
        ),
      ),
    );
    await expectLater(
      api.guardar(salida),
      throwsA(
        isA<ApiException>()
            .having((e) => e.statusCode, 'código', 409)
            .having((e) => e.message, 'mensaje', 'Sin stock'),
      ),
    );
  });
  test('no envía ediciones o eliminaciones del historial', () async {
    await expectLater(
      api.guardar(salida, id: '1'),
      throwsA(isA<ApiException>()),
    );
    await expectLater(api.eliminar('1'), throwsA(isA<ApiException>()));
  });
  test('registrar recarga la lista y permite agotar el saldo', () async {
    expect(await provider.guardar(salida), true);
    expect(fake.stock, 0);
    expect(provider.registros.single.entero('cantidad'), 4);
  });
  test('rechazar el exceso deja stock e historial intactos', () async {
    expect(await provider.guardar({...salida, 'cantidad': 5}), false);
    expect(fake.stock, 4);
    expect(fake.historial, isEmpty);
    expect(provider.error, 'Stock insuficiente');
  });
  test('combina filtros del servidor al recargar', () async {
    await provider.guardar({...salida, 'tipo': 'ENTRADA'});
    await provider.guardar(salida);
    await provider.cargar(filtros: {'tipo': 'SALIDA', 'productoId': 'p'});
    expect(provider.registros.single.texto('tipo'), 'SALIDA');
    expect(fake.calls.last['productoId'], 'p');
  });
  test('fecha local y motivo opcional', () {
    final m = Movimiento.fromJson({
      ...salida,
      'fecha': '2026-12-01T00:00:00Z',
      'producto': {'nombre': 'Cable'},
    });
    expect(m.fecha.isUtc, false);
    expect(m.motivo, isEmpty);
    expect(m.producto, 'Cable');
  });
}

import 'dart:async';
import 'package:inventarios_app/data/models/models.dart';
import 'package:inventarios_app/providers/providers.dart';
import 'package:flutter_test/flutter_test.dart';
import 'providers_test.dart' show FakeRepository;

class _Pendientes extends FakeRepository {
  final requests = <String, Completer<Registro>>{};
  @override
  Future<Registro> obtener(String id) =>
      (requests[id] = Completer<Registro>()).future;
}

void main() {
  test('una respuesta anterior no cambia el producto seleccionado', () async {
    final repo = _Pendientes();
    final products = ProductosProvider(repo);
    final form = FormularioProvider(products);
    addTearDown(products.dispose);
    addTearDown(form.dispose);
    final first = form.seleccionar('productoId', '1', products);
    final second = form.seleccionar('productoId', '2', products);
    repo.requests['2']!.complete(Registro({'stock': 4}));
    await second;
    repo.requests['1']!.complete(Registro({'stock': 12}));
    await first;
    expect(form.ids['productoId'], '2');
    expect(form.stock, 4);
  });
  test('al cerrar el detalle se ignoran las respuestas en curso', () async {
    final repo = _Pendientes();
    final products = ProductosProvider(repo);
    addTearDown(products.dispose);
    final detail = RegistroProvider(products);
    final pending = detail.cargar('1');
    detail.dispose();
    repo.requests['1']!.complete(Registro({'stock': 12}));
    expect(await pending, isNull);
    expect(detail.registro, isNull);
  });
  test(
    'buscar en el selector conserva la página y los filtros del listado',
    () async {
      final repo = FakeRepository();
      final products = ProductosProvider(repo);
      final selector = products.selector();
      addTearDown(products.dispose);
      addTearDown(selector.dispose);
      await products.cargar(page: 2, filtros: {'categoriaId': '1'});
      await selector.cargar(filtros: {'search': 'cable'});
      expect(products.pagina, 2);
      expect(products.filtros, {'categoriaId': '1'});
    },
  );
  test('abrir el historial desde otra página comienza en la primera', () async {
    final repo = FakeRepository();
    final provider = MovimientosProvider(repo);
    addTearDown(provider.dispose);
    await provider.cargar(page: 3);
    provider.filtros = {'productoId': 'p1'};
    await provider.cargar();
    expect(repo.calls.last, {'productoId': 'p1', 'page': 1, 'limit': 20});
  });

  test(
    'la lista publicada no comparte mutabilidad con el repositorio',
    () async {
      final repo = FakeRepository()..pending = Completer<Pagina>();
      final provider = ProductosProvider(repo);
      addTearDown(provider.dispose);
      final rows = [
        Registro({'id': 'p1'}),
      ];
      final loading = provider.cargar();
      repo.pending!.complete(Pagina(rows, 1, 1));
      await loading;
      rows.clear();
      expect(provider.registros.single.id, 'p1');
      expect(() => provider.registros.clear(), throwsUnsupportedError);
    },
  );
  test(
    'los filtros recibidos se copian y no pueden mutarse desde la vista',
    () async {
      final repo = FakeRepository();
      final provider = ProductosProvider(repo);
      addTearDown(provider.dispose);
      final filters = <String, dynamic>{'search': 'Cable'};
      await provider.cargar(filtros: filters);
      filters['search'] = 'Otro';
      expect(provider.filtros['search'], 'Cable');
      expect(() => provider.filtros['search'] = 'Otro', throwsUnsupportedError);
      await provider.cargar(page: 2);
      expect(repo.calls.last['search'], 'Cable');
    },
  );
}

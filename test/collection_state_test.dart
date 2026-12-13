import 'dart:async';
import 'package:app_mantenimiento/data/models/models.dart';
import 'package:app_mantenimiento/providers/providers.dart';
import 'package:flutter_test/flutter_test.dart';
import 'providers_test.dart' show FakeRepository;

void main() {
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

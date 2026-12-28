import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:inventarios_app/data/models/models.dart';
import 'package:inventarios_app/data/repositories/repositories.dart';
import 'package:inventarios_app/providers/providers.dart';
import 'package:inventarios_app/ui/pages/pages.dart';
import 'providers_test.dart' show FakeRepository, FakeSession;

void main() {
  testWidgets(
    'Equipos combina categoría, estado y búsqueda sin repetir la consulta',
    (tester) async {
      final client = ApiClient('http://localhost');
      final scope = GestionScope(client);
      scope.of(Modulo.equipos).dispose();
      final repo = FakeRepository();
      final provider = EquiposProvider(repo);
      scope.providers[Modulo.equipos] = provider;
      final session = SessionProvider(FakeSession())
        ..usuario = const Usuario(
          nombre: 'Ana',
          email: 'ana@example.com',
          rol: 'BODEGUERO',
        );
      addTearDown(session.dispose);
      addTearDown(scope.dispose);
      provider.filtros = {'categoriaId': 'cat'};
      await tester.pumpWidget(
        MultiProvider(
          providers: [
            Provider.value(value: scope),
            ChangeNotifierProvider.value(value: session),
          ],
          child: const MaterialApp(home: ColeccionPage(modulo: Modulo.equipos)),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(FloatingActionButton), findsNothing);
      await tester.enterText(find.byType(TextField), '  Aire  ');
      await tester.tap(find.widgetWithText(FilterChip, 'Operativos'));
      await tester.pumpAndSettle();
      await tester.pump(const Duration(seconds: 1));
      expect(repo.calls.length, 2);
      expect(repo.calls.last, {
        'categoriaId': 'cat',
        'search': 'Aire',
        'estado': 'OPERATIVO',
        'page': 1,
        'limit': 20,
      });
    },
  );
}

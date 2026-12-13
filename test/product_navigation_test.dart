import 'package:app_mantenimiento/data/models/models.dart';
import 'package:app_mantenimiento/data/repositories/repositories.dart';
import 'package:app_mantenimiento/providers/providers.dart';
import 'package:app_mantenimiento/ui/pages/pages.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'providers_test.dart' show FakeRepository, FakeSession;

class ProductRepository extends FakeRepository {
  int stock = 4;
  @override
  Future<Registro> obtener(String id) async => Registro({
    'id': id,
    'nombre': 'Cable',
    'codigo': 'ELE-1',
    'stock': stock,
    'stockMinimo': 10,
    'precio': 62,
    'categoria': {'nombre': 'Eléctricos'},
  });
}

void main() {
  for (final history in [true, false]) {
    testWidgets(
      history
          ? 'historial filtra por producto'
          : 'volver de un movimiento actualiza el stock',
      (tester) async {
        final client = ApiClient('http://localhost');
        final scope = GestionScope(client);
        final repo = ProductRepository();
        scope.of(Modulo.productos).dispose();
        scope.providers[Modulo.productos] = ProductosProvider(repo);
        final session = SessionProvider(FakeSession());
        final router = GoRouter(
          routes: [
            GoRoute(
              path: '/',
              builder: (_, _) =>
                  const RegistroDetallePage(modulo: Modulo.productos, id: 'p1'),
            ),
            GoRoute(
              path: '/movimientos',
              builder: (_, _) =>
                  const Scaffold(body: Text('Historial filtrado')),
            ),
            GoRoute(
              path: '/movimientos/nuevo',
              builder: (context, _) => Scaffold(
                body: TextButton(
                  onPressed: () {
                    repo.stock = 14;
                    context.pop();
                  },
                  child: const Text('Volver'),
                ),
              ),
            ),
          ],
        );
        addTearDown(() {
          router.dispose();
          session.dispose();
          scope.dispose();
          client.dispose();
        });
        await tester.pumpWidget(
          MultiProvider(
            providers: [
              Provider<GestionScope>.value(value: scope),
              ChangeNotifierProvider<SessionProvider>.value(value: session),
            ],
            child: MaterialApp.router(routerConfig: router),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.text('4 uds'), findsOneWidget);
        final button = find.text(
          history ? 'Ver historial' : 'Registrar movimiento',
        );
        await tester.ensureVisible(button);
        await tester.tap(button);
        await tester.pumpAndSettle();
        if (history) {
          expect(find.text('Historial filtrado'), findsOneWidget);
          expect(scope.of(Modulo.movimientos).filtros, {'productoId': 'p1'});
        } else {
          await tester.tap(find.text('Volver'));
          await tester.pumpAndSettle();
          expect(find.text('14 uds'), findsOneWidget);
          expect(find.text('4 uds'), findsNothing);
        }
      },
    );
  }
}

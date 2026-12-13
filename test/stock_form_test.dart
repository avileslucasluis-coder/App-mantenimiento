import 'package:app_mantenimiento/data/models/models.dart';
import 'package:app_mantenimiento/data/repositories/repositories.dart';
import 'package:app_mantenimiento/providers/providers.dart';
import 'package:app_mantenimiento/ui/pages/pages.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'providers_test.dart' show FakeRepository;

class StockRepo extends FakeRepository {
  @override
  Future<Registro> obtener(String id) async =>
      Registro({'id': id, 'nombre': 'Cable', 'stock': 4});
}

void main() {
  testWidgets('una salida excesiva se puede corregir antes de confirmar', (
    tester,
  ) async {
    final client = ApiClient('http://localhost');
    final scope = GestionScope(client);
    scope.of(Modulo.productos).dispose();
    scope.providers[Modulo.productos] = ProductosProvider(StockRepo());
    addTearDown(() {
      scope.dispose();
      client.dispose();
    });
    await tester.pumpWidget(
      Provider.value(
        value: scope,
        child: const MaterialApp(
          home: RegistroFormPage(modulo: Modulo.movimientos, productoId: 'p1'),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Salida'));
    await tester.pumpAndSettle();
    for (final qty in ['5', '4']) {
      await tester.enterText(find.byType(TextFormField).first, qty);
      await tester.ensureVisible(find.text('Registrar'));
      await tester.tap(find.text('Registrar'));
      await tester.pumpAndSettle();
      expect(
        find.text('Stock insuficiente. Disponible: 4.'),
        qty == '5' ? findsOneWidget : findsNothing,
      );
      expect(
        find.byType(AlertDialog),
        qty == '5' ? findsNothing : findsOneWidget,
      );
    }
  });
}

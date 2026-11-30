import 'package:app_mantenimiento/core/theme/theme.dart';
import 'package:app_mantenimiento/ui/organisms/organisms.dart';
import 'package:app_mantenimiento/ui/templates/templates.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('perfil selecciona su destino en navegación móvil', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: const AppShell(location: '/perfil', child: SizedBox()),
      ),
    );
    expect(
      tester.widget<NavigationBar>(find.byType(NavigationBar)).selectedIndex,
      3,
    );
    expect(find.text('Categorías'), findsOneWidget);
    expect(find.text('Movimientos'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
  testWidgets('cancelar eliminación devuelve false y no confirma', (
    tester,
  ) async {
    bool? result;
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () async {
                result = await confirmar(
                  context,
                  '¿Eliminar categoría?',
                  'Se eliminará la categoría.',
                  accion: 'Eliminar',
                  destructivo: true,
                );
              },
              child: const Text('Abrir'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Abrir'));
    await tester.pumpAndSettle();
    expect(find.text('Eliminar'), findsOneWidget);
    await tester.tap(find.text('Cancelar'));
    await tester.pumpAndSettle();
    expect(result, false);
  });
  testWidgets('estado vacío ejecuta crear solo cuando existe permiso', (
    tester,
  ) async {
    var created = false;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: EstadoView(
            titulo: 'Aún no hay productos',
            mensaje: 'Cuando registres el primero, aparecerá aquí.',
            createLabel: 'Crear producto',
            onCreate: () => created = true,
          ),
        ),
      ),
    );
    await tester.tap(find.text('Crear producto'));
    expect(created, true);
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: EstadoView(
            titulo: 'Aún no hay productos',
            mensaje: 'Cuando registres el primero, aparecerá aquí.',
          ),
        ),
      ),
    );
    expect(find.text('Crear producto'), findsNothing);
  });
}


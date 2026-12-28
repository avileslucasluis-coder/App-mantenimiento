import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:inventarios_app/data/models/models.dart';
import 'package:inventarios_app/data/repositories/repositories.dart';
import 'package:inventarios_app/providers/providers.dart';
import 'package:inventarios_app/ui/pages/pages.dart';
import 'package:mocktail/mocktail.dart';
import 'package:provider/provider.dart';

class _Sesion extends Mock implements SessionRepository {}

void main() {
  for (final valido in [false, true]) {
    testWidgets(
      valido
          ? 'el acceso válido llama al repositorio una sola vez'
          : 'el formulario incompleto bloquea el acceso',
      (t) async {
        final repo = _Sesion();
        final session = SessionProvider(repo);
        addTearDown(session.dispose);
        const email = 'demo@example.com';
        const clave = 'clave-de-prueba';
        when(() => repo.ingresar(email, clave)).thenAnswer(
          (_) async =>
              const Usuario(nombre: 'Ana', email: email, rol: 'BODEGUERO'),
        );
        await t.pumpWidget(
          ChangeNotifierProvider.value(
            value: session,
            child: const MaterialApp(home: LoginPage()),
          ),
        );
        await t.enterText(find.byType(TextFormField).first, email);
        if (valido) {
          await t.enterText(find.byType(TextFormField).last, clave);
        }
        await t.ensureVisible(find.text('Iniciar sesión'));
        await t.tap(find.text('Iniciar sesión'));
        await t.pumpAndSettle();
        if (valido) {
          verify(() => repo.ingresar(email, clave)).called(1);
          expect(session.usuario?.esAdmin, false);
        } else {
          verifyNever(() => repo.ingresar(any(), any()));
          expect(session.usuario, isNull);
        }
      },
    );
  }
}

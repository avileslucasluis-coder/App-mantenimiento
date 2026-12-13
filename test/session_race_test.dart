import 'dart:async';
import 'package:app_mantenimiento/data/models/models.dart';
import 'package:app_mantenimiento/providers/providers.dart';
import 'package:flutter_test/flutter_test.dart';
import 'providers_test.dart' show FakeSession;

class DelayedSession extends FakeSession {
  final pending = Completer<Usuario>();
  @override
  Future<Usuario> ingresar(String email, String password, {String? nombre}) =>
      pending.future;
}

void main() {
  for (final fail in [true, false]) {
    test('cerrar sesión descarta un login tardío con fallo=$fail', () async {
      final repo = DelayedSession();
      final provider = SessionProvider(repo);
      addTearDown(provider.dispose);
      final result = provider.ingresar('test@example.com', 'clave-prueba');
      await provider.salir();
      if (fail) {
        repo.pending.completeError(Exception());
      } else {
        repo.pending.complete(
          const Usuario(
            nombre: 'Test',
            email: 'test@example.com',
            rol: 'ADMIN',
          ),
        );
      }
      expect(await result, isFalse);
      expect(provider.usuario, isNull);
      expect(provider.error, isNull);
      expect(provider.ocupado, isFalse);
    });
  }
}

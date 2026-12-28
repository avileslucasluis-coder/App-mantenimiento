import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:inventarios_app/app.dart';
import 'package:inventarios_app/data/models/models.dart';
import 'package:inventarios_app/data/repositories/repositories.dart';
import 'package:inventarios_app/providers/providers.dart';
import 'package:inventarios_app/ui/pages/pages.dart';

class MemoriaTokenStorage implements TokenStorage {
  String? value;
  int deletes = 0;
  @override
  Future<String?> leer() async => value;
  @override
  Future<void> guardar(String valor) async {
    value = valor;
  }

  @override
  Future<void> borrar() async {
    deletes++;
    value = null;
  }
}

class MockAuthRepository implements SessionRepository {
  MockAuthRepository(this.user);
  Usuario? user;
  @override
  Future<Usuario?> restaurar() async => user;
  @override
  Future<void> salir() async {
    user = null;
  }

  @override
  Future<Usuario> ingresar(
    String email,
    String password, {
    String? nombre,
  }) async => Usuario(
    nombre: 'Ana',
    email: email,
    rol: email == 'admin@example.com' ? 'ADMIN' : 'BODEGUERO',
  );
}

void main() {
  const b = Usuario(nombre: 'Ana', email: 'ana@example.com', rol: 'BODEGUERO');
  late ApiClient api;
  late MemoriaTokenStorage store;
  late SessionProvider provider;
  int? status;
  setUp(() {
    api = ApiClient('https://example.invalid');
    store = MemoriaTokenStorage();
    provider = SessionProvider(ApiSessionRepository(api, store));
    api.onUnauthorized = provider.salir;
    status = 200;
    api.dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (o, h) {
          if (status != 200) {
            h.reject(
              DioException(
                requestOptions: o,
                response: status == null
                    ? null
                    : Response(requestOptions: o, statusCode: status),
              ),
              true,
            );
            return;
          }
          final user = {'nombre': 'Ana', 'email': b.email, 'rol': 'BODEGUERO'};
          h.resolve(
            Response(
              requestOptions: o,
              data: o.path == '/auth/me'
                  ? user
                  : {'accessToken': 'demo', 'user': user},
            ),
          );
        },
      ),
    );
  });
  tearDown(() {
    provider.dispose();
    api.dispose();
  });
  test('sin token termina la verificación sin usuario', () async {
    await provider.restaurar();
    expect(provider.iniciando, false);
    expect(provider.usuario, isNull);
  });
  test('un rol desconocido nunca obtiene privilegios', () {
    expect(Rol.leer('desconocido'), Rol.bodeguero);
  });
  test('login guarda la sesión y se restaura', () async {
    expect(await provider.ingresar(b.email, 'demo'), true);
    expect(store.value, 'demo');
    await provider.restaurar();
    expect(provider.usuario?.email, b.email);
  });
  test('credenciales inválidas no crean sesión', () async {
    status = 401;
    expect(await provider.ingresar(b.email, 'demo'), false);
    expect(provider.error, 'Correo o contraseña incorrectos.');
    expect(store.value, isNull);
  });
  test('dos respuestas 401 descartan la misma sesión una sola vez', () async {
    store.value = 'previo';
    await provider.restaurar();
    status = 401;
    await Future.wait([
      for (int i = 0; i < 2; i++)
        expectLater(api.dio.get('/productos'), throwsA(isA<DioException>())),
    ]);
    expect(store.deletes, 1);
    expect(provider.usuario, isNull);
  });
  test('una falla de red no borra la sesión guardada', () async {
    store.value = 'previo';
    status = null;
    await provider.restaurar();
    expect(store.value, 'previo');
    expect(provider.error, isNotNull);
  });
  test('registro duplicado explica el conflicto', () async {
    status = 409;
    await provider.ingresar(b.email, 'demo', nombre: 'Ana');
    expect(provider.error, 'Ese correo ya está registrado.');
  });
  testWidgets('sin sesión una ruta de edición vuelve al login', (tester) async {
    await tester.pumpWidget(
      App(
        apiUrl: 'http://localhost',
        sessionRepository: MockAuthRepository(null),
      ),
    );
    await tester.pumpAndSettle();
    final router = GoRouter.of(tester.element(find.byType(LoginPage)));
    router.go('/productos/nuevo');
    await tester.pumpAndSettle();
    expect(router.routeInformationProvider.value.uri.path, '/login');
  });
  testWidgets('bodeguero no ve crear y no puede abrir la ruta', (tester) async {
    await tester.pumpWidget(
      App(apiUrl: 'http://localhost', sessionRepository: MockAuthRepository(b)),
    );
    await tester.pumpAndSettle();
    expect(find.byType(FloatingActionButton), findsNothing);
    final router = GoRouter.of(tester.element(find.byType(ColeccionPage)));
    router.go('/productos/nuevo');
    await tester.pumpAndSettle();
    expect(router.routeInformationProvider.value.uri.path, '/productos');
  });
  testWidgets('confirmar cierre de sesión vuelve al login', (tester) async {
    await tester.pumpWidget(
      App(apiUrl: 'http://localhost', sessionRepository: MockAuthRepository(b)),
    );
    await tester.pumpAndSettle();
    GoRouter.of(tester.element(find.byType(ColeccionPage))).go('/perfil');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cerrar sesión'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cerrar sesión').last);
    await tester.pumpAndSettle();
    expect(find.byType(LoginPage), findsOneWidget);
  });
}

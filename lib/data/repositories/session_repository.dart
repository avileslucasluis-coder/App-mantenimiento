import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../models/models.dart';
import 'api_client.dart';

abstract interface class TokenStorage {
  Future<String?> leer();
  Future<void> guardar(String valor);
  Future<void> borrar();
}

class SecureTokenStorage implements TokenStorage {
  const SecureTokenStorage();
  static const _storage = FlutterSecureStorage();
  static const _key = 'gestion.access_token';
  @override
  Future<String?> leer() => _storage.read(key: _key);
  @override
  Future<void> guardar(String valor) => _storage.write(key: _key, value: valor);
  @override
  Future<void> borrar() => _storage.delete(key: _key);
}

abstract class SessionRepository {
  Future<Usuario?> restaurar();
  Future<Usuario> ingresar(String email, String password, {String? nombre});
  Future<void> salir();
}

class ApiSessionRepository implements SessionRepository {
  ApiSessionRepository(this.client, this.storage);
  int _version = 0;
  final ApiClient client;
  final TokenStorage storage;
  @override
  Future<Usuario?> restaurar() => client.ejecutar(() async {
    final version = _version;
    final saved = await storage.leer();
    if (version != _version) return null;
    client.token = saved;
    if (client.token == null) return null;
    return Usuario.fromJson(
      Map<String, dynamic>.from((await client.dio.get('/auth/me')).data),
    );
  });

  @override
  Future<Usuario> ingresar(String email, String password, {String? nombre}) =>
      client.ejecutar(() async {
        final version = ++_version;
        final response = await client.dio.post(
          nombre == null ? '/auth/login' : '/auth/register',
          data: {
            'email': email.trim(),
            'password': password,
            if (nombre != null) 'nombre': nombre.trim(),
          },
        );
        final token = response.data['accessToken'] as String;
        if (version != _version) throw const ApiException('Acceso cancelado.');
        final user = Usuario.fromJson(
          Map<String, dynamic>.from(response.data['user']),
        );
        await storage.guardar(token);
        if (version != _version) {
          await storage.borrar();
          throw const ApiException('Acceso cancelado.');
        }
        client.token = token;
        return user;
      });

  @override
  Future<void> salir() async {
    _version++;
    client.token = null;
    await storage.borrar();
  }
}

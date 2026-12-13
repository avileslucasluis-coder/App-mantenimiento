import 'package:flutter/foundation.dart';
import '../data/models/models.dart';
import '../data/repositories/repositories.dart';
import 'collection_provider.dart';

class RegistroProvider extends ChangeNotifier {
  RegistroProvider(this.collection);
  final CollectionProvider collection;
  Registro? registro;
  String? error;
  bool cargando = false;
  int _version = 0;

  Future<Registro?> cargar(String id) async {
    final version = ++_version;
    cargando = true;
    error = null;
    registro = null;
    notifyListeners();
    try {
      final result = await collection.obtener(id);
      if (version == _version) registro = result;
    } catch (e) {
      if (version == _version) error = mensajeError(e);
    } finally {
      if (version == _version) {
        cargando = false;
        notifyListeners();
      }
    }
    return version == _version ? registro : null;
  }

  @override
  void dispose() {
    ++_version;
    super.dispose();
  }
}

class FormularioProvider extends RegistroProvider {
  FormularioProvider(super.collection);
  final _ids = <String, String>{};
  final _labels = <String, String>{};
  Map<String, String> get ids => Map.unmodifiable(_ids);
  String? etiqueta(String key) => _labels[key];
  int? stock;
  final _requests = <String, int>{};
  String tipo = '';

  bool get consultando => _requests.isNotEmpty;

  void asignar(String key, String id, String nombre) {
    _ids[key] = id;
    _labels[key] = nombre;
  }

  void quitar(String key) {
    _requests.remove(key);
    _ids.remove(key);
    _labels.remove(key);
    if (key == 'productoId') stock = null;
    notifyListeners();
  }

  void cambiarTipo(String value) {
    tipo = value;
    if (value == 'ENTRADA') {
      quitar('mantenimientoId');
    } else {
      notifyListeners();
    }
  }

  int _next = 0;
  Future<void> seleccionar(
    String key,
    String id,
    CollectionProvider origen,
  ) async {
    quitar(key);
    final request = ++_next;
    _requests[key] = request;
    notifyListeners();
    try {
      final item = await origen.obtener(id);
      if (_requests[key] != request) return;
      if (key == 'mantenimientoId' && item.texto('estado') != 'ABIERTO') {
        error = 'Selecciona una orden abierta.';
      } else {
        if (key == 'productoId') stock = item.stock;
        asignar(
          key,
          id,
          item.nombre.isNotEmpty
              ? item.nombre
              : item.relacionado('equipo', 'nombre'),
        );
        error = null;
      }
    } catch (e) {
      if (_requests[key] != request) return;
      error = mensajeError(e);
    }
    _requests.remove(key);
    notifyListeners();
  }

  void mostrarError(String? mensaje) {
    error = mensaje;
    notifyListeners();
  }

  @override
  void dispose() {
    _requests.clear();
    super.dispose();
  }
}

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/theme.dart';
import '../../data/models/models.dart';
import '../../data/repositories/repositories.dart';
import '../../providers/providers.dart';
import '../atoms/atoms.dart';
import '../organisms/organisms.dart';
import 'coleccion_page.dart';

class RegistroFormPage extends StatefulWidget {
  const RegistroFormPage({
    super.key,
    required this.modulo,
    this.id,
    this.ordenId,
    this.productoId,
  });
  final Modulo modulo;
  final String? id;
  final String? ordenId;
  final String? productoId;
  @override
  State<RegistroFormPage> createState() => _RegistroFormPageState();
}

class _RegistroFormPageState extends State<RegistroFormPage> {
  final _form = GlobalKey<FormState>();
  final _fields = <String, TextEditingController>{};
  final _references = <String, String>{};
  final _labels = <String, String>{};
  late CollectionProvider _provider;
  bool _loading = false;
  String? _error;
  String _tipo = '';
  bool _confirmando = false;
  bool _salir = false;
  int? _stock;
  int _productRequest = 0;
  Future<void> _cancelar() async {
    if (_confirmando || _provider.guardando) return;
    _confirmando = true;
    final salir = await confirmar(
      context,
      '¿Descartar cambios?',
      'Los datos que escribiste no se guardarán.',
      accion: 'Descartar',
      destructivo: true,
    );
    _confirmando = false;
    if (!salir || !mounted) return;
    setState(() => _salir = true);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (context.canPop()) {
        context.pop();
      } else {
        context.go('/${widget.modulo.ruta}');
      }
    });
  }

  TextEditingController _field(String key, [String value = '']) =>
      _fields.putIfAbsent(key, () => TextEditingController(text: value));
  @override
  void initState() {
    super.initState();
    _provider = context.read<GestionScope>().of(widget.modulo);
    _tipo = widget.modulo == Modulo.mantenimientos
        ? 'PREVENTIVO'
        : widget.ordenId == null
        ? 'ENTRADA'
        : 'SALIDA';
    if (widget.ordenId != null) {
      _references['mantenimientoId'] = widget.ordenId!;
      _labels['mantenimientoId'] = 'Orden seleccionada';
    }
    if (widget.id != null) _load();
    if (widget.productoId != null) _loadProducto(widget.productoId!);
  }

  Future<void> _loadProducto(String id) async {
    final request = ++_productRequest;
    if (_references.containsKey('productoId')) {
      setState(() {
        _references.remove('productoId');
        _labels.remove('productoId');
        _stock = null;
      });
    }
    try {
      final item = await context
          .read<GestionScope>()
          .of(Modulo.productos)
          .repository
          .obtener(id);
      if (!mounted || request != _productRequest) return;
      setState(() {
        _references['productoId'] = id;
        _labels['productoId'] = item.nombre;
        _stock = item.stock;
        _error = null;
      });
    } catch (e) {
      if (mounted && request == _productRequest) {
        setState(() => _error = mensajeError(e));
      }
    }
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final item = await _provider.repository.obtener(widget.id!);
      if (!mounted) return;
      final keys = [
        'nombre',
        'descripcion',
        if (widget.modulo != Modulo.categorias) 'codigo',
        if (widget.modulo == Modulo.productos) ...[
          'precio',
          'stockMinimo',
          'unidad',
        ],
        if (widget.modulo == Modulo.equipos) 'ubicacion',
      ];
      for (final key in keys) {
        _field(key).text = item.texto(key);
      }
      if (item.texto('categoriaId').isNotEmpty) {
        _references['categoriaId'] = item.texto('categoriaId');
        _labels['categoriaId'] = item.relacionado('categoria', 'nombre');
      }
    } catch (e) {
      _error = mensajeError(e);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  void dispose() {
    for (final controller in _fields.values) {
      controller.dispose();
    }
    super.dispose();
  }

  Widget _input(
    String key,
    String label, {
    bool required = true,
    bool number = false,
    String initial = '',
    int max = 100,
    int min = 2,
  }) => Padding(
    padding: const EdgeInsets.only(bottom: Spacing.lg),
    child: AppTextField(
      label: label,
      controller: _field(key, initial),
      keyboardType: number
          ? const TextInputType.numberWithOptions(decimal: true)
          : TextInputType.text,
      validator: (value) {
        final text = value?.trim() ?? '';
        if (required && text.length < min && !number) {
          return 'Escribe al menos $min caracteres.';
        }
        if (text.length > max) return 'Máximo $max caracteres.';
        if (number) {
          final n = num.tryParse(text.replaceAll(',', '.'));
          if (n == null || n < (key == 'cantidad' ? 1 : 0) || !n.isFinite) {
            return 'Ingresa un número válido.';
          }
          if (key != 'precio' && (n != n.roundToDouble() || n > 1000000)) {
            return 'Usa un entero de hasta 1 000 000.';
          }
          if (key == 'cantidad' &&
              _tipo == 'SALIDA' &&
              _stock != null &&
              n > _stock!) {
            return 'Stock insuficiente. Disponible: $_stock.';
          }
          if (key == 'precio' &&
              (n > 9999999999 ||
                  (n * 100 - (n * 100).round()).abs() > 0.00001)) {
            return 'Usa hasta 2 decimales y un precio válido.';
          }
        }
        return null;
      },
    ),
  );
  Widget _reference(
    String key,
    String label,
    Modulo modulo, {
    bool optional = false,
  }) => Padding(
    padding: const EdgeInsets.only(bottom: Spacing.lg),
    child: FormField<String>(
      validator: (_) => !optional && !_references.containsKey(key)
          ? 'Selecciona $label.'
          : null,
      builder: (state) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          InkWell(
            child: InputDecorator(
              decoration: InputDecoration(
                labelText: label,
                suffixIcon: const Icon(Icons.arrow_drop_down),
              ),
              child: Text(
                _labels[key] ?? (optional ? 'Opcional' : 'Seleccionar'),
              ),
            ),
            onTap: () async {
              final scope = context.read<GestionScope>();
              final id = await showDialog<String>(
                context: context,
                builder: (_) => SelectorRegistros(modulo: modulo),
              );
              if (id == null || !mounted) return;
              if (key == 'productoId' && id.isNotEmpty) {
                await _loadProducto(id);
                if (state.mounted) state.didChange(_references[key]);
                return;
              }
              if (id.isEmpty) {
                setState(() {
                  _references.remove(key);
                  _labels.remove(key);
                });
                state.didChange(null);
                return;
              }
              try {
                final item = await scope.of(modulo).repository.obtener(id);
                if (!mounted) return;
                if (modulo == Modulo.mantenimientos &&
                    item.texto('estado') != 'ABIERTO') {
                  setState(() => _error = 'Selecciona una orden abierta.');
                  return;
                }
                setState(() {
                  if (key == 'productoId') _stock = item.stock;
                  _references[key] = id;
                  _labels[key] = item.nombre.isNotEmpty
                      ? item.nombre
                      : item.relacionado('equipo', 'nombre');
                  _error = null;
                });
                state.didChange(id);
              } catch (e) {
                if (mounted) setState(() => _error = mensajeError(e));
              }
            },
          ),
          if (key == 'productoId' && _stock != null)
            Text(
              'Stock actual: $_stock uds',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          if (state.hasError)
            Text(
              state.errorText!,
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
        ],
      ),
    ),
  );
  Future<void> _save() async {
    if (_confirmando || _provider.guardando) return;
    if (!_form.currentState!.validate()) return;
    final data = <String, dynamic>{};
    for (final entry in _fields.entries) {
      data[entry.key] = entry.value.text.trim();
    }
    for (final key in ['precio', 'stockMinimo', 'cantidad']) {
      if (data.containsKey(key)) {
        data[key] = num.parse((data[key] as String).replaceAll(',', '.'));
      }
    }
    if (widget.modulo == Modulo.productos) {
      data['unidad'] = _fields['unidad']?.text ?? 'unidad';
    }
    data.addAll(_references);
    if (!widget.modulo.maestro) data['tipo'] = _tipo;
    _confirmando = true;
    final movimiento = widget.modulo == Modulo.movimientos;
    final aceptado = await confirmar(
      context,
      movimiento
          ? '¿Registrar la ${_tipo == 'ENTRADA' ? 'entrada' : 'salida'}?'
          : '¿Guardar ${widget.modulo.singular.toLowerCase()}?',
      movimiento
          ? '${_tipo == 'ENTRADA' ? 'Se sumarán' : 'Se descontarán'} ${data['cantidad']} uds a «${_labels['productoId']}». Los movimientos no se pueden editar ni eliminar.'
          : widget.id != null
          ? 'Se guardarán los cambios de «${data['nombre'] ?? data['descripcion']}».'
          : widget.modulo == Modulo.productos
          ? 'Se creará «${data['nombre']}» con el código ${data['codigo']}.'
          : widget.modulo == Modulo.categorias
          ? 'Se creará la categoría «${data['nombre']}».'
          : 'Se guardarán los datos de «${data['nombre'] ?? data['descripcion']}».',
      accion: movimiento ? 'Registrar' : 'Guardar',
    );
    _confirmando = false;
    if (!aceptado || !mounted) return;
    final scope = context.read<GestionScope>();
    final ok = await _provider.guardar(data, id: widget.id);
    if (!mounted) return;
    if (!ok) {
      setState(() => _error = _provider.error);
      return;
    }
    await scope.actualizarRelacionados(widget.modulo);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          movimiento
              ? 'Movimiento registrado'
              : '${widget.modulo.singular} ${widget.modulo == Modulo.categorias ? 'guardada' : 'guardado'}',
        ),
      ),
    );
    setState(() => _salir = true);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (context.canPop()) {
        context.pop(true);
      } else {
        context.go('/${widget.modulo.ruta}');
      }
    });
  }

  @override
  Widget build(BuildContext context) => ChangeNotifierProvider.value(
    value: _provider,
    child: Consumer<CollectionProvider>(
      builder: (context, provider, _) {
        final modulo = widget.modulo;
        return PopScope(
          canPop: _salir,
          onPopInvokedWithResult: (didPop, result) {
            if (!didPop) _cancelar();
          },
          child: Scaffold(
            appBar: AppBar(
              leading: IconButton(
                icon: const Icon(Icons.arrow_back),
                onPressed: _cancelar,
              ),
              title: Text(
                modulo == Modulo.movimientos
                    ? 'Registrar movimiento'
                    : '${widget.id == null ? (modulo == Modulo.categorias ? 'Nueva' : 'Nuevo') : 'Editar'} ${modulo.singular.toLowerCase()}',
              ),
            ),
            body: _loading
                ? const SkeletonCard()
                : widget.id != null && _fields.isEmpty && _error != null
                ? EstadoView(
                    titulo: 'No se pudo cargar',
                    mensaje: _error!,
                    onRetry: _load,
                  )
                : Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 650),
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.all(Spacing.xl),
                        child: Form(
                          key: _form,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              if (modulo.maestro) ...[
                                if (modulo != Modulo.categorias)
                                  _input('codigo', 'Código', max: 50),
                                _input('nombre', 'Nombre'),
                                if (modulo == Modulo.equipos)
                                  _input('ubicacion', 'Ubicación', max: 150),
                                _input(
                                  'descripcion',
                                  'Descripción',
                                  required: false,
                                  max: 1000,
                                ),
                              ],
                              if (modulo == Modulo.productos) ...[
                                _input(
                                  'precio',
                                  'Precio',
                                  number: true,
                                  initial: '0',
                                ),
                                _input(
                                  'stockMinimo',
                                  'Stock mínimo',
                                  number: true,
                                  initial: '5',
                                ),
                                const Text(
                                  'El stock cambia solo con movimientos.',
                                ),
                                const SizedBox(height: Spacing.lg),
                                _reference(
                                  'categoriaId',
                                  'Categoría',
                                  Modulo.categorias,
                                ),
                              ],
                              if (modulo == Modulo.mantenimientos)
                                _reference(
                                  'equipoId',
                                  'Equipo',
                                  Modulo.equipos,
                                ),
                              if (modulo == Modulo.movimientos) ...[
                                SegmentedButton<String>(
                                  segments: const [
                                    ButtonSegment(
                                      value: 'ENTRADA',
                                      label: Text('Entrada'),
                                    ),
                                    ButtonSegment(
                                      value: 'SALIDA',
                                      label: Text('Salida'),
                                    ),
                                  ],
                                  selected: {_tipo},
                                  onSelectionChanged: (values) => setState(() {
                                    _tipo = values.first;
                                    if (_tipo == 'ENTRADA') {
                                      _references.remove('mantenimientoId');
                                      _labels.remove('mantenimientoId');
                                    }
                                  }),
                                ),
                                const SizedBox(height: Spacing.md),
                                _reference(
                                  'productoId',
                                  'Producto',
                                  Modulo.productos,
                                ),
                              ],
                              if (modulo == Modulo.mantenimientos) ...[
                                DropdownButtonFormField<String>(
                                  initialValue: _tipo,
                                  decoration: const InputDecoration(
                                    labelText: 'Tipo',
                                  ),
                                  items: [
                                    for (final tipo
                                        in modulo == Modulo.mantenimientos
                                            ? ['PREVENTIVO', 'CORRECTIVO']
                                            : ['ENTRADA', 'SALIDA'])
                                      DropdownMenuItem(
                                        value: tipo,
                                        child: Text(
                                          tipo == 'PREVENTIVO'
                                              ? 'Preventivo'
                                              : tipo == 'CORRECTIVO'
                                              ? 'Correctivo'
                                              : tipo == 'ENTRADA'
                                              ? 'Entrada'
                                              : 'Salida',
                                        ),
                                      ),
                                  ],
                                  onChanged: (value) => setState(() {
                                    _tipo = value!;
                                    if (_tipo == 'ENTRADA') {
                                      _references.remove('mantenimientoId');
                                      _labels.remove('mantenimientoId');
                                    }
                                  }),
                                ),
                                const SizedBox(height: Spacing.lg),
                              ],
                              if (modulo == Modulo.mantenimientos)
                                _input(
                                  'descripcion',
                                  'Trabajo a realizar',
                                  min: 3,
                                  max: 1000,
                                ),
                              if (modulo == Modulo.movimientos) ...[
                                _input(
                                  'cantidad',
                                  'Cantidad',
                                  number: true,
                                  initial: '1',
                                ),
                                _input(
                                  'motivo',
                                  'Motivo (opcional)',
                                  required: false,
                                  max: 1000,
                                ),
                                if (_tipo == 'SALIDA' && widget.ordenId != null)
                                  _reference(
                                    'mantenimientoId',
                                    'Orden de mantenimiento',
                                    Modulo.mantenimientos,
                                    optional: true,
                                  ),
                                const Text(
                                  'Los movimientos quedan en el historial y no se pueden editar ni eliminar.',
                                ),
                              ],
                              if (_error != null)
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                    vertical: Spacing.lg,
                                  ),
                                  child: Text(
                                    _error!,
                                    style: TextStyle(
                                      color: Theme.of(
                                        context,
                                      ).colorScheme.error,
                                    ),
                                  ),
                                ),
                              const SizedBox(height: Spacing.xl),
                              if (modulo == Modulo.movimientos)
                                FilledButton.icon(
                                  onPressed: provider.guardando ? null : _save,
                                  icon: const Icon(Icons.check),
                                  label: Text(
                                    provider.guardando
                                        ? 'Guardando…'
                                        : 'Registrar',
                                  ),
                                )
                              else
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.end,
                                  children: [
                                    OutlinedButton(
                                      onPressed: provider.guardando
                                          ? null
                                          : _cancelar,
                                      child: const Text('Cancelar'),
                                    ),
                                    const SizedBox(width: Spacing.sm),
                                    FilledButton(
                                      onPressed: provider.guardando
                                          ? null
                                          : _save,
                                      child: Text(
                                        provider.guardando
                                            ? 'Guardando…'
                                            : 'Guardar',
                                      ),
                                    ),
                                  ],
                                ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
          ),
        );
      },
    ),
  );
}

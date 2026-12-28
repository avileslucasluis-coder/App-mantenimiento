import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/theme.dart';
import '../../data/models/models.dart';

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
  late final FormularioProvider _datos;
  late final CollectionProvider _provider;
  String? get _error => _datos.error;
  String get _tipo => _datos.tipo;
  int? get _stock => _datos.stock;
  bool _confirmando = false;
  bool _salir = false;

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
    _datos = FormularioProvider(_provider);
    _datos.tipo = widget.modulo == Modulo.mantenimientos
        ? 'PREVENTIVO'
        : widget.ordenId == null
        ? 'ENTRADA'
        : 'SALIDA';
    if (widget.ordenId != null) {
      _datos.asignar('mantenimientoId', widget.ordenId!, 'Orden seleccionada');
    }
    if (widget.id != null) _load();
    if (widget.productoId != null) _loadProducto(widget.productoId!);
  }

  Future<void> _loadProducto(String id) => _datos.seleccionar(
    'productoId',
    id,
    context.read<GestionScope>().of(Modulo.productos),
  );

  Future<void> _load() async {
    final item = await _datos.cargar(widget.id!);
    if (!mounted || item == null) return;
    final keys = [
      'nombre',
      'descripcion',
      if (widget.modulo != Modulo.categorias) 'codigo',
      if (widget.modulo == Modulo.productos) ...[
        'precio',
        'stockMinimo',
        'unidad',
      ],
      if (widget.modulo == Modulo.equipos) ...['ubicacion', 'marca'],
    ];
    for (final key in keys) {
      _field(key).text = item.texto(key);
    }
    if (item.texto('categoriaId').isNotEmpty) {
      _datos.asignar(
        'categoriaId',
        item.texto('categoriaId'),
        item.relacionado('categoria', 'nombre'),
      );
    }
  }

  @override
  void dispose() {
    _datos.dispose();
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
      validator: (_) => !optional && !_datos.ids.containsKey(key)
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
                _datos.etiqueta(key) ?? (optional ? 'Opcional' : 'Seleccionar'),
              ),
            ),
            onTap: () async {
              final scope = context.read<GestionScope>();
              final id = await showDialog<String>(
                context: context,
                builder: (_) => SelectorRegistros(modulo: modulo),
              );
              if (id == null || !mounted) return;
              if (id.isEmpty) {
                _datos.quitar(key);
              } else {
                await _datos.seleccionar(key, id, scope.of(modulo));
              }
              if (state.mounted) state.didChange(_datos.ids[key]);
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
    if (_confirmando || _provider.guardando || _datos.consultando) return;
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
    data.addAll(_datos.ids);
    if (widget.modulo == Modulo.equipos) {
      final original = _datos.registro;
      if (data['marca'] == '') {
        if (original?.texto('marca').isNotEmpty == true) {
          data['marca'] = null;
        } else {
          data.remove('marca');
        }
      }
      if (original?.texto('categoriaId').isNotEmpty == true &&
          !data.containsKey('categoriaId')) {
        data['categoriaId'] = null;
      }
    }
    if (!widget.modulo.maestro) data['tipo'] = _tipo;
    _confirmando = true;
    final movimiento = widget.modulo == Modulo.movimientos;
    final aceptado = await confirmar(
      context,
      movimiento
          ? '¿Registrar la ${_tipo == 'ENTRADA' ? 'entrada' : 'salida'}?'
          : '¿Guardar ${widget.modulo.singular.toLowerCase()}?',
      movimiento
          ? '${_tipo == 'ENTRADA' ? 'Se sumarán' : 'Se descontarán'} ${data['cantidad']} uds a «${_datos.etiqueta('productoId')}». Los movimientos no se pueden editar ni eliminar.'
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
      _datos.mostrarError(_provider.error);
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
    child: ChangeNotifierProvider.value(
      value: _datos,
      child: Consumer2<CollectionProvider, FormularioProvider>(
        builder: (context, provider, datos, _) {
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
              body: _datos.cargando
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
                                  if (modulo == Modulo.equipos) ...[
                                    _input('ubicacion', 'Ubicación', max: 150),
                                    _input('marca', 'Marca', required: false),
                                    _reference(
                                      'categoriaId',
                                      'Categoría',
                                      Modulo.categorias,
                                      optional: true,
                                    ),
                                  ],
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
                                    onSelectionChanged: (values) =>
                                        _datos.cambiarTipo(values.first),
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
                                    onChanged: (value) =>
                                        _datos.cambiarTipo(value!),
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
                                  if (_tipo == 'SALIDA' &&
                                      widget.ordenId != null)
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
                                    onPressed:
                                        provider.guardando || datos.consultando
                                        ? null
                                        : _save,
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
                                        onPressed:
                                            provider.guardando ||
                                                datos.consultando
                                            ? null
                                            : _cancelar,
                                        child: const Text('Cancelar'),
                                      ),
                                      const SizedBox(width: Spacing.sm),
                                      FilledButton(
                                        onPressed:
                                            provider.guardando ||
                                                datos.consultando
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
    ),
  );
}

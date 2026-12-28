import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:inventarios_app/providers/providers.dart';
import 'package:inventarios_app/data/models/models.dart';
import 'package:inventarios_app/data/repositories/repositories.dart';
import 'package:inventarios_app/ui/pages/pages.dart';
import 'package:inventarios_app/ui/templates/templates.dart';
import 'package:inventarios_app/core/theme/theme.dart';
import '../test/providers_test.dart' show FakeRepository, FakeSession;

class _Demo extends FakeRepository {
  _Demo(this.rows);
  final List<Map<String, dynamic>> rows;
  @override
  Future<Pagina> listar(Map<String, dynamic> filtros) async =>
      Pagina(rows.map(Registro.new).toList(), rows.length, 1);
}

void main() {
  testWidgets('capturas del inventario con datos locales', (t) async {
    await t.runAsync(() async {
      final root = Platform.environment['FLUTTER_ROOT']!;
      for (final f in {
        'Roboto': [
          'roboto-regular.ttf',
          'roboto-medium.ttf',
          'roboto-bold.ttf',
        ],
        'MaterialIcons': ['materialicons-regular.otf'],
      }.entries) {
        final loader = FontLoader(f.key);
        for (final file in f.value) {
          loader.addFont(
            File(
              '$root/bin/cache/artifacts/material_fonts/$file',
            ).readAsBytes().then((bytes) => ByteData.sublistView(bytes)),
          );
        }
        await loader.load();
      }
    });
    final previous = debugDisableShadows;
    try {
      debugDisableShadows = false;
      final scope = GestionScope(ApiClient('http://localhost'));
      final session = SessionProvider(FakeSession())
        ..usuario = const Usuario(
          nombre: 'Administrador',
          email: 'admin@example.com',
          rol: 'ADMIN',
        );
      final categories = [
        {
          'id': '1',
          'nombre': 'Herramientas',
          'descripcion': 'Manuales y eléctricas',
        },
        {
          'id': '2',
          'nombre': 'Eléctricos',
          'descripcion': 'Cables, tomas e interruptores',
        },
        {
          'id': '3',
          'nombre': 'Seguridad',
          'descripcion': 'Equipo de protección personal',
        },
        {
          'id': '4',
          'nombre': 'Plomería',
          'descripcion': 'Tuberías y accesorios',
        },
      ];
      final products = [
        {
          'id': '1',
          'nombre': 'Taladro percutor 650W',
          'codigo': 'HER-0012',
          'precio': 48.9,
          'stock': 24,
          'categoria': categories[0],
        },
        {
          'id': '2',
          'nombre': 'Cable eléctrico 12 AWG (rollo)',
          'codigo': 'ELE-0031',
          'precio': 62,
          'stock': 4,
          'categoria': categories[1],
        },
        {
          'id': '3',
          'nombre': 'Casco de seguridad',
          'codigo': 'EPP-0007',
          'precio': 12.5,
          'stock': 0,
          'categoria': categories[2],
        },
        {
          'id': '4',
          'nombre': 'Guantes de nitrilo (caja)',
          'codigo': 'EPP-0015',
          'precio': 9.75,
          'stock': 56,
          'categoria': categories[2],
        },
      ];
      final movements = [
        {
          'id': '1',
          'producto': products[0],
          'tipo': 'ENTRADA',
          'cantidad': 20,
          'motivo': 'Compra a proveedor',
          'fecha': '2026-11-06',
        },
        {
          'id': '2',
          'producto': products[2],
          'tipo': 'SALIDA',
          'cantidad': 5,
          'motivo': 'Entrega a obra',
          'fecha': '2026-11-05',
        },
        {
          'id': '3',
          'producto': products[3],
          'tipo': 'SALIDA',
          'cantidad': 2,
          'motivo': 'Uso en bodega',
          'fecha': '2026-11-05',
        },
        {
          'id': '4',
          'producto': products[1],
          'tipo': 'ENTRADA',
          'cantidad': 10,
          'motivo': 'Reposición',
          'fecha': '2026-11-03',
        },
      ];
      for (final p in products) {
        p['stockMinimo'] = 10;
        p['unidad'] = 'uds';
      }
      final cats = CategoriasProvider(_Demo(categories));
      for (final p in scope.providers.values) {
        p.dispose();
      }
      scope.providers
        ..clear()
        ..addAll({
          Modulo.productos: ProductosProvider(_Demo(products)),
          Modulo.categorias: cats,
          Modulo.movimientos: MovimientosProvider(_Demo(movements)),
        });
      t.view.devicePixelRatio = 1;
      t.view.physicalSize = const Size(412, 892);
      for (final mod in scope.providers.keys) {
        final key = GlobalKey();
        await t.pumpWidget(
          MultiProvider(
            providers: [
              Provider.value(value: scope),
              ChangeNotifierProvider.value(value: session),
              ChangeNotifierProvider.value(value: cats),
            ],
            child: MaterialApp(
              theme: AppTheme.light,
              home: RepaintBoundary(
                key: key,
                child: AppShell(
                  location: '/${mod.ruta}',
                  child: ColeccionPage(key: ValueKey(mod), modulo: mod),
                ),
              ),
            ),
          ),
        );
        await t.pumpAndSettle();
        final box =
            key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
        await t.runAsync(() async {
          final img = await box.toImage(pixelRatio: 2);
          final png = await img.toByteData(format: ui.ImageByteFormat.png);
          await Directory('docs/capturas').create(recursive: true);
          await File(
            'docs/capturas/${mod.ruta}.png',
          ).writeAsBytes(png!.buffer.asUint8List());
          img.dispose();
        });
      }
      await t.pumpWidget(const SizedBox());
      scope.dispose();
      session.dispose();
    } finally {
      debugDisableShadows = previous;
    }
  });
}

import 'dart:io';
import 'dart:ui';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('exportar el icono de inventario', () async {
    final rec = PictureRecorder();
    final c = Canvas(rec)..scale(1024 / 108);
    c.drawColor(const Color(0xff00695c), BlendMode.src);
    c.drawPath(
      Path()
        ..moveTo(24, 38)
        ..lineTo(54, 22)
        ..lineTo(84, 38)
        ..lineTo(54, 54)
        ..close(),
      Paint()..color = const Color(0xff9ff2e1),
    );
    c.drawPath(
      Path()
        ..moveTo(24, 43)
        ..lineTo(51, 58)
        ..lineTo(51, 87)
        ..lineTo(24, 72)
        ..close(),
      Paint()..color = const Color(0xffffffff),
    );
    c.drawPath(
      Path()
        ..moveTo(57, 58)
        ..lineTo(84, 43)
        ..lineTo(84, 72)
        ..lineTo(57, 87)
        ..close(),
      Paint()..color = const Color(0xff5bd6be),
    );
    c.drawPath(
      Path()
        ..moveTo(30, 61)
        ..lineTo(36, 68)
        ..lineTo(46, 58),
      Paint()
        ..color = const Color(0xff005046)
        ..strokeWidth = 4
        ..style = PaintingStyle.stroke,
    );
    final pic = rec.endRecording();
    final image = await pic.toImage(1024, 1024);
    final bytes = await image.toByteData(format: ImageByteFormat.png);
    await File(
      'assets/icon/inventarios.png',
    ).writeAsBytes(bytes!.buffer.asUint8List());
    image.dispose();
    pic.dispose();
  });
}

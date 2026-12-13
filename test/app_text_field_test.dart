import 'package:app_mantenimiento/ui/atoms/atoms.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('la contraseña conserva teclado sin sugerencias al revelarse', (
    tester,
  ) async {
    for (final obscure in [true, false]) {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: AppTextField(
              label: 'Contraseña',
              obscure: obscure,
              autocorrect: false,
              enableSuggestions: false,
              autofillHints: const [AutofillHints.password],
            ),
          ),
        ),
      );
      final field = tester.widget<TextField>(find.byType(TextField));
      expect(field.autocorrect, isFalse);
      expect(field.enableSuggestions, isFalse);
      expect(field.autofillHints, [AutofillHints.password]);
      expect(field.obscureText, obscure);
    }
  });
  testWidgets('los campos comunes conservan la corrección de texto', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(body: AppTextField(label: 'Nombre')),
      ),
    );
    final field = tester.widget<TextField>(find.byType(TextField));
    expect(field.autocorrect, isTrue);
    expect(field.enableSuggestions, isTrue);
  });
}

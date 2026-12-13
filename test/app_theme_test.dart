import 'package:app_mantenimiento/core/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  for (final brightness in Brightness.values) {
    test('inventarios y mantenimiento comparten identidad en $brightness', () {
      final inventarios = AppTheme.build(brightness);
      final mantenimiento = AppTheme.build(brightness, mantenimiento: true);
      expect(mantenimiento.colorScheme, inventarios.colorScheme);
      expect(inventarios.useMaterial3, isTrue);
      expect(inventarios.brightness, brightness);
      expect(
        inventarios.scaffoldBackgroundColor,
        inventarios.colorScheme.surface,
      );
    });
  }

  test('modo claro conserva los colores de referencia de Figma', () {
    expect(AppTheme.light.colorScheme.primary, const Color(0xFF006B5E));
    expect(AppTheme.light.colorScheme.surface, const Color(0xFFF4FBF8));
    expect(AppTheme.dark.colorScheme.brightness, Brightness.dark);
    expect(
      AppTheme.dark.colorScheme.surface,
      isNot(AppTheme.light.colorScheme.surface),
    );
  });
}

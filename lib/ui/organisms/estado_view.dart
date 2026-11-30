import 'package:flutter/material.dart';
import '../../core/theme/theme.dart';

class EstadoView extends StatelessWidget {
  const EstadoView({
    super.key,
    required this.titulo,
    required this.mensaje,
    this.onRetry,
    this.onCreate,
    this.createLabel,
    this.icon = Icons.inventory_2,
  });
  final String titulo;
  final String mensaje;
  final VoidCallback? onRetry;
  final VoidCallback? onCreate;
  final String? createLabel;
  final IconData icon;
  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(Spacing.xxl),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: 56,
            color: onRetry != null
                ? Theme.of(context).colorScheme.error
                : Theme.of(context).colorScheme.outline,
          ),
          const SizedBox(height: Spacing.lg),
          Text(
            titulo,
            style: Theme.of(context).textTheme.titleLarge,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: Spacing.sm),
          Text(mensaje, textAlign: TextAlign.center),
          if (onCreate != null) ...[
            const SizedBox(height: Spacing.md),
            FilledButton.tonalIcon(
              onPressed: onCreate,
              icon: const Icon(Icons.add),
              label: Text(createLabel ?? 'Crear'),
            ),
          ],
          if (onRetry != null) ...[
            const SizedBox(height: Spacing.lg),
            FilledButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.close),
              label: const Text('Reintentar'),
            ),
          ],
        ],
      ),
    ),
  );
}

class SkeletonCard extends StatelessWidget {
  const SkeletonCard({super.key});
  @override
  Widget build(BuildContext context) => Semantics(
    label: 'Cargando registros',
    child: ListView.separated(
      padding: const EdgeInsets.all(Spacing.lg),
      itemCount: 4,
      separatorBuilder: (_, _) => const SizedBox(height: Spacing.md),
      itemBuilder: (context, _) {
        final colors = Theme.of(context).colorScheme;
        Widget line(double width) => Container(
          width: width,
          height: Spacing.md,
          decoration: BoxDecoration(
            color: colors.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(Radii.xs),
          ),
        );
        return Container(
          padding: const EdgeInsets.all(Spacing.lg),
          decoration: BoxDecoration(
            color: colors.surfaceContainerLow,
            borderRadius: BorderRadius.circular(Radii.md),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  CircleAvatar(
                    radius: Spacing.xl,
                    backgroundColor: colors.surfaceContainerHighest,
                  ),
                  const SizedBox(width: Spacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        FractionallySizedBox(
                          widthFactor: .7,
                          child: line(double.infinity),
                        ),
                        const SizedBox(height: Spacing.sm),
                        FractionallySizedBox(
                          widthFactor: .45,
                          child: line(double.infinity),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: Spacing.md),
              line(120),
            ],
          ),
        );
      },
    ),
  );
}

Future<bool> confirmar(
  BuildContext context,
  String titulo,
  String mensaje, {
  String accion = 'Confirmar',
  bool destructivo = false,
}) async =>
    await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(titulo),
        content: Text(mensaje),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            style: destructivo
                ? TextButton.styleFrom(
                    foregroundColor: Theme.of(context).colorScheme.error,
                  )
                : null,
            onPressed: () => Navigator.pop(context, true),
            child: Text(accion),
          ),
        ],
      ),
    ) ??
    false;

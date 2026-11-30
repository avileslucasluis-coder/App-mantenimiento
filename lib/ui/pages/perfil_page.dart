import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/theme.dart';
import '../../providers/providers.dart';
import '../organisms/organisms.dart';
import '../atoms/atoms.dart';

class PerfilPage extends StatelessWidget {
  const PerfilPage({super.key});
  @override
  Widget build(BuildContext context) {
    final user = context.watch<SessionProvider>().usuario;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Perfil'),
        actions: [
          PopupMenuButton<String>(
            tooltip: 'Más opciones',
            onSelected: (value) {
              if (value == 'tema') {
                final theme = context.read<ThemeProvider>();
                theme.cambiar(
                  Theme.of(context).brightness == Brightness.dark
                      ? ThemeMode.light
                      : ThemeMode.dark,
                );
              } else {
                context.go(value);
              }
            },
            itemBuilder: (_) => const [
              PopupMenuItem(value: '/equipos', child: Text('Equipos')),
              PopupMenuItem(
                value: '/mantenimientos',
                child: Text('Órdenes de mantenimiento'),
              ),
              PopupMenuItem(value: 'tema', child: Text('Cambiar tema')),
              PopupMenuItem(
                value: '/galeria',
                child: Text('Galería de componentes'),
              ),
            ],
          ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 650),
          child: ListView(
            padding: const EdgeInsets.all(Spacing.xl),
            children: [
              const SizedBox(height: Spacing.xxxl),
              Center(
                child: CircleAvatar(
                  radius: 36,
                  backgroundColor: Theme.of(
                    context,
                  ).colorScheme.primaryContainer,
                  foregroundColor: Theme.of(
                    context,
                  ).colorScheme.onPrimaryContainer,
                  child: const Icon(Icons.person, size: 36),
                ),
              ),
              const SizedBox(height: Spacing.xl),
              Text(
                user?.nombre ?? '',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              Text(user?.email ?? '', textAlign: TextAlign.center),
              const SizedBox(height: Spacing.lg),
              Center(
                child: StatusBadge(
                  label: user?.esAdmin == true ? 'ADMIN' : 'BODEGUERO',
                  tono: BadgeTono.terciario,
                ),
              ),
              const SizedBox(height: Spacing.xl),
              FilledButton.tonalIcon(
                onPressed: () async {
                  final session = context.read<SessionProvider>();
                  if (await confirmar(
                    context,
                    '¿Cerrar sesión?',
                    'Tendrás que iniciar sesión de nuevo para continuar.',
                    accion: 'Cerrar sesión',
                    destructivo: true,
                  )) {
                    await session.salir();
                  }
                },
                icon: const Icon(Icons.logout),
                label: const Text('Cerrar sesión'),
              ),
              const SizedBox(height: Spacing.sm),
              Text(
                user?.esAdmin == true
                    ? 'Puedes crear, editar y eliminar categorías y productos, y registrar movimientos.'
                    : 'Puedes consultar todo y registrar movimientos. No puedes crear, editar ni eliminar.',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

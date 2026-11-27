import 'package:flutter/material.dart';

import 'models/usuario.dart';
import 'services/usuario_service.dart';

class UsuariosPage extends StatefulWidget {
  const UsuariosPage({super.key, required this.service});

  final UsuarioService service;

  @override
  State<UsuariosPage> createState() => _UsuariosPageState();
}

class _UsuariosPageState extends State<UsuariosPage> {
  late Future<List<Usuario>> _usuariosFuture;
  final Set<int> _eliminando = {};

  @override
  void initState() {
    super.initState();
    _usuariosFuture = widget.service.listarUsuarios();
  }

  void _recargar() {
    setState(() {
      _usuariosFuture = widget.service.listarUsuarios();
    });
  }

  Future<void> _eliminar(Usuario usuario) async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Eliminar usuario'),
        content: Text('¿Deseas eliminar a ${usuario.nombre}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );
    if (confirmar != true || !mounted) return;

    setState(() => _eliminando.add(usuario.id));
    try {
      await widget.service.eliminarUsuario(usuario.id);
      if (!mounted) return;
      setState(() {
        _eliminando.remove(usuario.id);
        _usuariosFuture = widget.service.listarUsuarios();
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Usuario eliminado correctamente')),
      );
    } catch (error) {
      if (!mounted) return;
      setState(() => _eliminando.remove(usuario.id));
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('No se pudo eliminar: $error')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Usuarios'),
        actions: [
          IconButton(
            tooltip: 'Actualizar lista',
            onPressed: _recargar,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: FutureBuilder<List<Usuario>>(
        future: _usuariosFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return _ErrorCarga(
              mensaje: snapshot.error.toString().replaceFirst(
                'Exception: ',
                '',
              ),
              onReintentar: _recargar,
            );
          }

          final usuarios = snapshot.data ?? const <Usuario>[];
          if (usuarios.isEmpty) {
            return RefreshIndicator(
              onRefresh: () async => _recargar(),
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                children: const [
                  SizedBox(height: 180),
                  Center(child: Text('No hay usuarios registrados')),
                ],
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: () async => _recargar(),
            child: ListView.separated(
              physics: const AlwaysScrollableScrollPhysics(),
              itemCount: usuarios.length,
              separatorBuilder: (context, index) => const Divider(height: 1),
              itemBuilder: (context, index) {
                final usuario = usuarios[index];
                return ListTile(
                  leading: CircleAvatar(
                    child: Text(
                      usuario.nombre.isEmpty
                          ? '?'
                          : usuario.nombre[0].toUpperCase(),
                    ),
                  ),
                  title: Text(usuario.nombre),
                  subtitle: Text(
                    usuario.telefono == null || usuario.telefono!.isEmpty
                        ? usuario.correo
                        : '${usuario.correo}\n${usuario.telefono}',
                  ),
                  isThreeLine:
                      usuario.telefono != null && usuario.telefono!.isNotEmpty,
                  trailing: _eliminando.contains(usuario.id)
                      ? const SizedBox(
                          width: 24,
                          height: 24,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : IconButton(
                          tooltip: 'Eliminar ${usuario.nombre}',
                          onPressed: () => _eliminar(usuario),
                          icon: const Icon(Icons.delete_outline),
                        ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}

class _ErrorCarga extends StatelessWidget {
  const _ErrorCarga({required this.mensaje, required this.onReintentar});

  final String mensaje;
  final VoidCallback onReintentar;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.cloud_off, size: 48),
            const SizedBox(height: 12),
            Text(mensaje, textAlign: TextAlign.center),
            const SizedBox(height: 12),
            FilledButton.icon(
              onPressed: onReintentar,
              icon: const Icon(Icons.refresh),
              label: const Text('Reintentar'),
            ),
          ],
        ),
      ),
    );
  }
}

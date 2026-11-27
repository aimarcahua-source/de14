import 'package:flutter/material.dart';

import 'services/usuario_service.dart';
import 'usuarios_page.dart';

void main() {
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  MyApp({super.key, UsuarioService? usuarioService})
    : _usuarioService = usuarioService ?? UsuarioService();

  final UsuarioService _usuarioService;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Usuarios',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
        useMaterial3: true,
      ),
      home: UsuariosPage(service: _usuarioService),
    );
  }
}

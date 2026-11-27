import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/usuario.dart';

class UsuarioService {
  UsuarioService({http.Client? client}) : _client = client ?? http.Client();

  static final Uri _usuariosUri =
      Uri.parse('http://10.0.2.2:3000/api/usuarios');

  final http.Client _client;

  Future<List<Usuario>> listarUsuarios() async {
    final response = await _client.get(_usuariosUri);
    if (response.statusCode != 200) {
      throw Exception(_mensajeError(response));
    }

    final decoded = jsonDecode(response.body);
    final usuarios = decoded is List ? decoded : (decoded as Map)['usuarios'];
    if (usuarios is! List) {
      throw const FormatException('La respuesta no contiene una lista de usuarios');
    }

    return usuarios
        .map((usuario) => Usuario.fromJson(usuario as Map<String, dynamic>))
        .toList();
  }

  Future<void> eliminarUsuario(int id) async {
    final response = await _client.delete(_usuariosUri.replace(path: '${_usuariosUri.path}/$id'));
    if (response.statusCode != 200 && response.statusCode != 204) {
      throw Exception(_mensajeError(response));
    }
  }

  String _mensajeError(http.Response response) {
    try {
      final body = jsonDecode(response.body);
      if (body is Map) {
        final message = body['error'] ?? body['mensaje'] ?? body['message'];
        if (message is String && message.isNotEmpty) {
          return message;
        }
      }
    } on FormatException {
      // Fall back to the HTTP status when the server does not return JSON.
    }
    return 'Error HTTP ${response.statusCode}';
  }
}

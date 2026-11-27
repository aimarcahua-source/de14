import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:flutter_application_13/main.dart';
import 'package:flutter_application_13/services/usuario_service.dart';

void main() {
  testWidgets('loads and deletes a user', (WidgetTester tester) async {
    var eliminado = false;
    final client = MockClient((request) async {
      if (request.method == 'DELETE') {
        eliminado = true;
        return http.Response('{"usuario":{"id":1}}', 200);
      }
      if (request.method == 'GET') {
        return http.Response(
          eliminado ? '{"usuarios":[]}' : '{"usuarios":[{"id":1,"nombre":"Ana","correo":"ana@example.com","telefono":null,"activo":true}]}',
          200,
        );
      }
      return http.Response('{"error":"Método no permitido"}', 405);
    });

    await tester.pumpWidget(
      MyApp(usuarioService: UsuarioService(client: client)),
    );
    await tester.pumpAndSettle();

    expect(find.text('Ana'), findsOneWidget);
    await tester.tap(find.byTooltip('Eliminar Ana'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Eliminar'));
    await tester.pumpAndSettle();

    expect(find.text('Usuario eliminado correctamente'), findsOneWidget);
    expect(find.text('No hay usuarios registrados'), findsOneWidget);
  });
}

class Usuario {
  const Usuario({
    required this.id,
    required this.nombre,
    required this.correo,
    this.telefono,
    this.activo = true,
  });

  final int id;
  final String nombre;
  final String correo;
  final String? telefono;
  final bool activo;

  factory Usuario.fromJson(Map<String, dynamic> json) {
    return Usuario(
      id: (json['id'] as num).toInt(),
      nombre: json['nombre'] as String,
      correo: json['correo'] as String,
      telefono: json['telefono']?.toString(),
      activo: json['activo'] as bool? ?? true,
    );
  }
}

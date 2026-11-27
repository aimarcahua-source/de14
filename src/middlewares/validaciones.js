export function validarId(req, res, next) {
  const { id } = req.params;

  if (!/^[1-9]\d*$/.test(id) || !Number.isSafeInteger(Number(id))) {
    return res.status(400).json({ error: 'El id debe ser un entero positivo' });
  }

  next();
}

export function validarUsuario(req, res, next) {
  const PERMITIDOS = ['nombre', 'correo', 'telefono'];
  const REGEX_NOMBRE = /^[\p{L}][\p{L}\s.'-]{2,79}$/u;
  const REGEX_CORREO = /^[^\s@]+@[^\s@]+\.[^\s@]+$/;
  const REGEX_TELEFONO = /^9\d{8}$/;
  const cuerpo = req.body ?? {};
  const errores = [];

  if (typeof cuerpo !== 'object' || Array.isArray(cuerpo)) {
    return res.status(400).json({
      mensaje: 'Datos no válidos',
      errores: ['El cuerpo debe ser un objeto JSON'],
    });
  }

  const extra = Object.keys(cuerpo).filter((k) => !PERMITIDOS.includes(k));
  if (extra.length > 0) {
    errores.push(`campos no permitidos: ${extra.join(', ')}`);
  }

  if (typeof cuerpo.nombre !== 'string' || !REGEX_NOMBRE.test(cuerpo.nombre.trim())) {
    errores.push('nombre no válido');
  }

  const correo = typeof cuerpo.correo === 'string' ? cuerpo.correo.trim() : '';
  if (correo.length > 120 || !REGEX_CORREO.test(correo)) {
    errores.push('correo no válido');
  }

  if (cuerpo.telefono != null) {
    const telefono = String(cuerpo.telefono);
    if (!REGEX_TELEFONO.test(telefono)) {
      errores.push('telefono no válido');
    }
  }

  if (errores.length > 0) {
    return res.status(400).json({ mensaje: 'Datos no válidos', errores });
  }

  req.body = {
    nombre: cuerpo.nombre.trim(),
    correo: correo.toLowerCase(),
    telefono: cuerpo.telefono == null ? null : String(cuerpo.telefono),
  };
  next();
}

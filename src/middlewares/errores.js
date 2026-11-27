export function notFound(req, res) {
  res.status(404).json({ error: 'Ruta no encontrada' });
}

export function errorHandler(error, req, res, next) {
  if (res.headersSent) {
    return next(error);
  }

  if (error.type === 'entity.parse.failed') {
    return res.status(400).json({ mensaje: 'El cuerpo no es un JSON válido' });
  }

  if (error.type === 'entity.too.large') {
    return res.status(413).json({
      mensaje: 'El cuerpo de la petición excede el tamaño permitido',
    });
  }

  if (error.codigo === 'CORS') {
    return res.status(403).json({ mensaje: 'Origen no permitido' });
  }

  if (error.code === '23505') {
    return res.status(409).json({ mensaje: 'El correo ya está registrado' });
  }

  console.error(`[${req.method} ${req.originalUrl}]`, error.message);
  res.status(500).json({ mensaje: 'Error interno del servidor' });
}

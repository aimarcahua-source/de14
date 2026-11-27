import { pool } from '../config/db.js';

export async function listarUsuarios(req, res, next) {
  try {
    const { columna, dir, q, limite, pagina } = res.locals.consulta;
    const { rows } = await pool.query(
      `SELECT id, nombre, correo, telefono, activo, creado_en FROM usuarios
       WHERE nombre ILIKE $1
       ORDER BY ${columna} ${dir}
       LIMIT $2 OFFSET $3`,
      [`%${q}%`, limite, (pagina - 1) * limite],
    );
    res.json(rows);
  } catch (error) {
    next(error);
  }
}

export async function obtenerUsuario(req, res, next) {
  try {
    const { rows } = await pool.query(
      'SELECT id, nombre, correo, telefono, activo, creado_en FROM usuarios WHERE id = $1',
      [req.params.id],
    );

    if (rows.length === 0) {
      return res.status(404).json({ error: 'Usuario no encontrado' });
    }

    res.json({ usuario: rows[0] });
  } catch (error) {
    next(error);
  }
}

export async function crearUsuario(req, res, next) {
  const { nombre, correo, telefono = null, activo = true } = req.body;

  try {
    const { rows } = await pool.query(
      `INSERT INTO usuarios (nombre, correo, telefono, activo)
       VALUES ($1, $2, $3, $4)
       RETURNING id, nombre, correo, telefono, activo, creado_en`,
      [nombre, correo, telefono || null, activo],
    );
    res.status(201).json({ usuario: rows[0] });
  } catch (error) {
    next(error);
  }
}

export async function actualizarUsuario(req, res, next) {
  const { nombre, correo, telefono = null, activo = true } = req.body;

  try {
    const { rows } = await pool.query(
      `UPDATE usuarios
       SET nombre = $1, correo = $2, telefono = $3, activo = $4
       WHERE id = $5
       RETURNING id, nombre, correo, telefono, activo, creado_en`,
      [nombre, correo, telefono || null, activo, req.params.id],
    );

    if (rows.length === 0) {
      return res.status(404).json({ error: 'Usuario no encontrado' });
    }

    res.json({ usuario: rows[0] });
  } catch (error) {
    next(error);
  }
}

export async function eliminarUsuario(req, res, next) {
  try {
    const { rows } = await pool.query(
      `DELETE FROM usuarios WHERE id = $1
       RETURNING id, nombre, correo, telefono, activo, creado_en`,
      [req.params.id],
    );

    if (rows.length === 0) {
      return res.status(404).json({ error: 'Usuario no encontrado' });
    }

    res.json({ usuario: rows[0] });
  } catch (error) {
    next(error);
  }
}

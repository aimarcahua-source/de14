import express from 'express';
import helmet from 'helmet';
import cors from 'cors';
import { rateLimit } from 'express-rate-limit';
import { config } from './config/env.js';
import { pool } from './config/db.js';
import usuariosRouter from './routes/usuarios.routes.js';
import { errorHandler, notFound } from './middlewares/errores.js';

const app = express();

app.set('trust proxy', 1);
app.use(helmet());

app.use(
  cors({
    origin(origin, cb) {
      if (!origin || config.origenes.includes(origin)) return cb(null, true);
      const error = new Error('Origen no permitido');
      error.codigo = 'CORS';
      cb(error);
    },
    methods: ['GET', 'POST', 'PUT', 'DELETE'],
    maxAge: 600,
  }),
);

app.use(express.json({ limit: '10kb' }));

app.get('/api/salud', async (req, res, next) => {
  try {
    const { rows } = await pool.query('SELECT now() AS hora');
    res.json({
      estado: 'ok',
      entorno: config.entorno,
      version: '1.0.1',
      hora: rows[0].hora,
    });
  } catch (error) {
    next(error);
  }
});

app.use(
  '/api',
  rateLimit({
    windowMs: 15 * 60 * 1000,
    limit: config.limiteMax,
    standardHeaders: 'draft-8',
    legacyHeaders: false,
    message: { mensaje: 'Demasiadas peticiones, intente más tarde' },
  }),
);

app.use('/api/usuarios', usuariosRouter);

app.use(notFound);
app.use(errorHandler);

export default app;

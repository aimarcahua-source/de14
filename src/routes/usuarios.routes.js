import { Router } from 'express';
import {
  actualizarUsuario,
  crearUsuario,
  eliminarUsuario,
  listarUsuarios,
  obtenerUsuario,
} from '../controllers/usuarios.controller.js';
import { validarId, validarUsuario } from '../middlewares/validaciones.js';
import { validarConsulta } from '../middlewares/validarConsulta.js';

const router = Router();

router.get('/', validarConsulta, listarUsuarios);
router.get('/:id', validarId, obtenerUsuario);
router.post('/', validarUsuario, crearUsuario);
router.put('/:id', validarId, validarUsuario, actualizarUsuario);
router.delete('/:id', validarId, eliminarUsuario);

export default router;

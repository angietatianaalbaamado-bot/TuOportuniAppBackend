
const express = require("express");
const router = express.Router();
const pool = require("../db");
const auth = require("../middleware/authMiddleware");

/**
 * @swagger
 * /api/postulaciones:
 *   post:
 *     summary: Postularse a una vacante
 *     tags: [Postulaciones]
 *     security:
 *       - bearerAuth: []
 *     requestBody:
 *       required: true
 *       content:
 *         application/json:
 *           schema:
 *             type: object
 *             required:
 *               - id_vacante
 *             properties:
 *               id_vacante:
 *                 type: integer
 *                 minimum: 1
 *     responses:
 *       201:
 *         description: Postulación exitosa
 *       400:
 *         description: Datos inválidos o postulación duplicada
 *       404:
 *         description: Vacante no encontrada
 */
router.post("/", auth, async (req, res) => {
  const { id_vacante } = req.body;
  const id_usuario = req.usuario.id_usuario;

  // Validar el identificador de la vacante
  if (
    !Number.isInteger(id_vacante) ||
    id_vacante <= 0
  ) {
    return res.status(400).json({
      mensaje:
        "El campo id_vacante es obligatorio y debe ser un número entero positivo",
    });
  }

  try {
    // Verificar que la vacante exista
    const vacante = await pool.query(
      "SELECT id_vacante FROM vacantes WHERE id_vacante = $1",
      [id_vacante]
    );

    if (vacante.rows.length === 0) {
      return res.status(404).json({
        mensaje: "La vacante no existe",
      });
    }

    // Verificar si el usuario ya se postuló
    const existe = await pool.query(
      "SELECT * FROM postulaciones WHERE id_vacante = $1 AND id_usuario = $2",
      [id_vacante, id_usuario]
    );

    if (existe.rows.length > 0) {
      return res.status(400).json({
        mensaje: "Ya te postulaste a esta vacante",
      });
    }

    // Registrar la postulación
    const result = await pool.query(
      "INSERT INTO postulaciones (id_vacante, id_usuario) VALUES ($1, $2) RETURNING *",
      [id_vacante, id_usuario]
    );

    return res.status(201).json(result.rows[0]);
  } catch (error) {
    console.error("Error al postularse:", error);

    return res.status(500).json({
      mensaje: "Error al postularse",
    });
  }
});

/**
 * @swagger
 * /api/postulaciones/mis-postulaciones:
 *   get:
 *     summary: Ver mis postulaciones
 *     tags: [Postulaciones]
 *     security:
 *       - bearerAuth: []
 *     responses:
 *       200:
 *         description: Lista de postulaciones del usuario
 */
router.get("/mis-postulaciones", auth, async (req, res) => {
  const id_usuario = req.usuario.id_usuario;

  try {
    const result = await pool.query(
      `SELECT p.*, v.titulo, v.ubicacion, v.sueldo
       FROM postulaciones p
       JOIN vacantes v ON p.id_vacante = v.id_vacante
       WHERE p.id_usuario = $1`,
      [id_usuario]
    );

    return res.json(result.rows);
  } catch (error) {
    console.error("Error al obtener postulaciones:", error);

    return res.status(500).json({
      mensaje: "Error al obtener postulaciones",
    });
  }
});

module.exports = router;

const path = require("path");
const { Pool } = require("pg");

// override: true -> el .env gana sobre variables de entorno del sistema
// path explícito -> siempre lee el .env de la raíz del proyecto
require("dotenv").config({
  path: path.join(__dirname, "..", ".env"),
  override: true,
  quiet: true,
});

const usandoNeon = Boolean(process.env.DATABASE_URL);

const config = usandoNeon
  ? {
      connectionString: process.env.DATABASE_URL,
      ssl: { rejectUnauthorized: false },
    }
  : {
      host: (process.env.DB_HOST || "localhost").trim(),
      user: (process.env.DB_USER || "postgres").trim(),
      password: String(process.env.DB_PASSWORD ?? "").trim(),
      database: (process.env.DB_NAME || "").trim(),
      port: Number(process.env.DB_PORT) || 5432,
      ssl: false,
    };

// Diagnóstico temporal (bórralo cuando funcione). No imprime la contraseña.
if (!usandoNeon) {
  console.log("DB config ->", {
    host: config.host,
    user: config.user,
    database: config.database,
    port: config.port,
    passwordLength: config.password.length,
  });
}

const pool = new Pool(config);

pool
  .connect()
  .then((client) => {
    console.log(
      usandoNeon
        ? "✅ Conectado a PostgreSQL (Neon)"
        : "✅ Conectado a PostgreSQL (local)",
    );
    client.release();
  })
  .catch((err) =>
    console.error("❌ Error conectando a PostgreSQL:", err.message),
  );

module.exports = pool;

-- =====================================================================
-- TuOportuniApp · Esquema de base de datos (PostgreSQL)
-- Sincronizado con la estructura real de Neon: 9 tablas, 57 columnas
-- y 23 restricciones (consultadas el 2026-12-04).
-- Este archivo contiene solo la estructura, sin datos ni credenciales.
-- Todas las restricciones tienen nombre explícito, igual al de Neon.
-- =====================================================================

-- Orden de creación: primero las tablas padre y luego las hijas.

-- 1. usuarios ----------------------------------------------------------
CREATE TABLE usuarios (
    id_usuario         SERIAL,
    nombre             VARCHAR(100) NOT NULL,
    apellido           VARCHAR(100) NOT NULL,
    correo             VARCHAR(150) NOT NULL,
    contrasena         VARCHAR(255) NOT NULL,          -- hash bcrypt
    rol                VARCHAR(20)  NOT NULL,
    estado             BOOLEAN DEFAULT TRUE,
    fecha_creacion     TIMESTAMP DEFAULT NOW(),
    reset_token_hash   VARCHAR(64),                    -- recuperación de clave
    reset_token_expira TIMESTAMPTZ,
    CONSTRAINT usuarios_pkey PRIMARY KEY (id_usuario),
    CONSTRAINT usuarios_correo_key UNIQUE (correo),
    CONSTRAINT usuarios_rol_check CHECK (rol IN ('candidato', 'empresa', 'administrador'))
);

-- 2. empresas ----------------------------------------------------------
CREATE TABLE empresas (
    id_empresa           SERIAL,
    nombre_empresa       VARCHAR(150) NOT NULL,
    correo               VARCHAR(150) NOT NULL,
    descripcion          TEXT,
    ubicacion            VARCHAR(150),
    estado_verificacion  BOOLEAN DEFAULT FALSE,
    CONSTRAINT empresas_pkey PRIMARY KEY (id_empresa),
    CONSTRAINT empresas_correo_key UNIQUE (correo)
);

-- 3. vacantes ----------------------------------------------------------
CREATE TABLE vacantes (
    id_vacante         SERIAL,
    id_empresa         INTEGER,
    titulo             VARCHAR(150) NOT NULL,
    descripcion        TEXT,
    requisitos         TEXT,
    sueldo             NUMERIC(12,2),   -- verificar precisión en Neon (ver nota al final)
    tipo_contrato      VARCHAR(50),
    ubicacion          VARCHAR(150),
    modalidad          VARCHAR(50)  DEFAULT 'presencial',
    fecha_publicacion  TIMESTAMP    DEFAULT NOW(),
    estado             VARCHAR(20)  DEFAULT 'activa',
    CONSTRAINT vacantes_pkey PRIMARY KEY (id_vacante),
    CONSTRAINT vacantes_id_empresa_fkey FOREIGN KEY (id_empresa)
        REFERENCES empresas (id_empresa) ON DELETE CASCADE
);

-- 4. postulaciones -----------------------------------------------------
CREATE TABLE postulaciones (
    id_postulacion     SERIAL,
    id_vacante         INTEGER,
    id_usuario         INTEGER,
    fecha_postulacion  TIMESTAMP   DEFAULT NOW(),
    estado             VARCHAR(30) DEFAULT 'pendiente',
    CONSTRAINT postulaciones_pkey PRIMARY KEY (id_postulacion),
    CONSTRAINT postulaciones_id_vacante_fkey FOREIGN KEY (id_vacante)
        REFERENCES vacantes (id_vacante) ON DELETE CASCADE,
    CONSTRAINT postulaciones_id_usuario_fkey FOREIGN KEY (id_usuario)
        REFERENCES usuarios (id_usuario) ON DELETE CASCADE
);

-- 5. entrevistas -------------------------------------------------------
CREATE TABLE entrevistas (
    id_entrevista   SERIAL,
    id_postulacion  INTEGER,
    fecha           DATE NOT NULL,
    hora            TIME NOT NULL,
    tipo            VARCHAR(20),
    enlace          VARCHAR(255),
    CONSTRAINT entrevistas_pkey PRIMARY KEY (id_entrevista),
    CONSTRAINT entrevistas_tipo_check CHECK (tipo IN ('virtual', 'presencial')),
    CONSTRAINT entrevistas_id_postulacion_fkey FOREIGN KEY (id_postulacion)
        REFERENCES postulaciones (id_postulacion) ON DELETE CASCADE
);

-- 6. perfil_candidato --------------------------------------------------
CREATE TABLE perfil_candidato (
    id_perfil      SERIAL,
    id_usuario     INTEGER,
    profesion      VARCHAR(150),
    experiencia    TEXT,
    habilidades    TEXT,
    hoja_vida_url  VARCHAR(255),
    CONSTRAINT perfil_candidato_pkey PRIMARY KEY (id_perfil),
    CONSTRAINT perfil_candidato_id_usuario_fkey FOREIGN KEY (id_usuario)
        REFERENCES usuarios (id_usuario) ON DELETE CASCADE
);

-- 7. notificaciones ----------------------------------------------------
CREATE TABLE notificaciones (
    id_notificacion  SERIAL,
    id_usuario       INTEGER,
    mensaje          TEXT NOT NULL,
    leida            BOOLEAN   DEFAULT FALSE,
    fecha            TIMESTAMP DEFAULT NOW(),
    CONSTRAINT notificaciones_pkey PRIMARY KEY (id_notificacion),
    CONSTRAINT notificaciones_id_usuario_fkey FOREIGN KEY (id_usuario)
        REFERENCES usuarios (id_usuario) ON DELETE CASCADE
);

-- 8. chats -------------------------------------------------------------
CREATE TABLE chats (
    id_chat     SERIAL,
    id_empresa  INTEGER,
    id_usuario  INTEGER,
    CONSTRAINT chats_pkey PRIMARY KEY (id_chat),
    CONSTRAINT chats_id_empresa_fkey FOREIGN KEY (id_empresa)
        REFERENCES empresas (id_empresa) ON DELETE CASCADE,
    CONSTRAINT chats_id_usuario_fkey FOREIGN KEY (id_usuario)
        REFERENCES usuarios (id_usuario) ON DELETE CASCADE
);

-- 9. mensajes ----------------------------------------------------------
CREATE TABLE mensajes (
    id_mensaje   SERIAL,
    id_chat      INTEGER,
    contenido    TEXT NOT NULL,
    fecha_envio  TIMESTAMP DEFAULT NOW(),
    emisor       VARCHAR(20),
    CONSTRAINT mensajes_pkey PRIMARY KEY (id_mensaje),
    CONSTRAINT mensajes_emisor_check CHECK (emisor IN ('candidato', 'empresa')),
    CONSTRAINT mensajes_id_chat_fkey FOREIGN KEY (id_chat)
        REFERENCES chats (id_chat) ON DELETE CASCADE
);

-- =====================================================================
-- Verificación: ejecutar en Neon y en la base creada con este script.
-- Deben salir las mismas 23 filas con los mismos nombres.
--
-- SELECT conrelid::regclass AS tabla, conname AS restriccion, contype AS tipo,
--        pg_get_constraintdef(oid) AS definicion
-- FROM pg_constraint
-- WHERE connamespace = 'public'::regnamespace
-- ORDER BY conrelid::regclass::text, contype;
--
-- Notas:
-- * Los nombres de columnas van sin tildes (descripcion, ubicacion, titulo,
--   fecha_publicacion, estado_verificacion, id_notificacion, profesion,
--   fecha_creacion). La consulta de Neon los mostró traducidos.
-- * La precisión de vacantes.sueldo (12,2) es una suposición; confirmar con:
--   SELECT numeric_precision, numeric_scale FROM information_schema.columns
--   WHERE table_name = 'vacantes' AND column_name = 'sueldo';
-- * Reglas que hoy solo valida el código, sin restricción en la base
--   (no están en Neon; agregar solo si se decide endurecer el modelo):
--   - Una postulación por usuario y vacante:
--       ALTER TABLE postulaciones ADD CONSTRAINT postulaciones_usuario_vacante_key
--         UNIQUE (id_usuario, id_vacante);
--   - Un perfil por usuario:
--       ALTER TABLE perfil_candidato ADD CONSTRAINT perfil_candidato_id_usuario_key
--         UNIQUE (id_usuario);
--   - Las llaves foráneas admiten NULL (por eso BUG-TUO-001 pudo crear una
--     postulación sin vacante). Para impedirlo:
--       ALTER TABLE postulaciones ALTER COLUMN id_vacante SET NOT NULL;
--       ALTER TABLE postulaciones ALTER COLUMN id_usuario SET NOT NULL;
--   Antes de cualquiera de estos comandos, buscar duplicados o nulos existentes.
-- =====================================================================

-- ============================================================
-- TUOOPORTUNIAPP - CREACION DE BASE DE DATOS Y DATOS DE PRUEBA
-- Motor: PostgreSQL
-- Esquema: public
--
-- IMPORTANTE:
-- Este script recrea la estructura observada en la base de datos
-- tuoportuniapp. Ejecutarlo solamente en una base de datos VACIA.
-- No ejecutarlo sobre la base de datos actual que ya contiene datos.
-- No elimina tablas ni registros.
-- ============================================================

BEGIN;

-- 1. TABLA DE USUARIOS
CREATE TABLE usuarios (
    id_usuario SERIAL PRIMARY KEY,
    nombre VARCHAR,
    apellido VARCHAR,
    correo VARCHAR UNIQUE,
    contrasena VARCHAR,
    rol VARCHAR,
    estado BOOLEAN,
    fecha_creacion TIMESTAMP WITHOUT TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    reset_token_hash VARCHAR,
    reset_token_expira TIMESTAMP WITH TIME ZONE
);

-- 2. TABLA DE EMPRESAS
CREATE TABLE empresas (
    id_empresa SERIAL PRIMARY KEY,
    nombre_empresa VARCHAR NOT NULL,
    correo VARCHAR NOT NULL UNIQUE,
    descripcion TEXT,
    ubicacion VARCHAR,
    estado_verificacion BOOLEAN DEFAULT FALSE
);

-- 3. TABLA DE VACANTES
CREATE TABLE vacantes (
    id_vacante SERIAL PRIMARY KEY,
    id_empresa INTEGER REFERENCES empresas(id_empresa),
    titulo VARCHAR NOT NULL,
    descripcion TEXT,
    requisitos TEXT,
    sueldo NUMERIC,
    tipo_contrato VARCHAR,
    ubicacion VARCHAR,
    fecha_publicacion TIMESTAMP WITHOUT TIME ZONE DEFAULT NOW(),
    estado VARCHAR DEFAULT 'activa',
    modalidad VARCHAR DEFAULT 'presencial'
);

-- 4. TABLA DE POSTULACIONES
CREATE TABLE postulaciones (
    id_postulacion SERIAL PRIMARY KEY,
    id_vacante INTEGER REFERENCES vacantes(id_vacante),
    id_usuario INTEGER REFERENCES usuarios(id_usuario),
    fecha_postulacion TIMESTAMP WITHOUT TIME ZONE DEFAULT NOW(),
    estado VARCHAR DEFAULT 'pendiente'
);

-- 5. TABLA DE PERFIL DEL CANDIDATO
CREATE TABLE perfil_candidato (
    id_perfil SERIAL PRIMARY KEY,
    id_usuario INTEGER REFERENCES usuarios(id_usuario),
    profesion VARCHAR,
    experiencia TEXT,
    habilidades TEXT,
    hoja_vida_url VARCHAR
);

-- 6. TABLA DE ENTREVISTAS
CREATE TABLE entrevistas (
    id_entrevista SERIAL PRIMARY KEY,
    id_postulacion INTEGER REFERENCES postulaciones(id_postulacion),
    fecha DATE NOT NULL,
    hora TIME WITHOUT TIME ZONE NOT NULL,
    tipo VARCHAR CHECK (tipo IN ('virtual', 'presencial')),
    enlace VARCHAR
);

-- 7. TABLA DE CHATS
CREATE TABLE chats (
    id_chat SERIAL PRIMARY KEY,
    id_empresa INTEGER REFERENCES empresas(id_empresa),
    id_usuario INTEGER REFERENCES usuarios(id_usuario)
);

-- 8. TABLA DE MENSAJES
CREATE TABLE mensajes (
    id_mensaje SERIAL PRIMARY KEY,
    id_chat INTEGER REFERENCES chats(id_chat),
    contenido TEXT NOT NULL,
    fecha_envio TIMESTAMP WITHOUT TIME ZONE DEFAULT NOW(),
    emisor VARCHAR CHECK (emisor IN ('candidato', 'empresa'))
);

-- 9. TABLA DE NOTIFICACIONES
CREATE TABLE notificaciones (
    id_notificacion SERIAL PRIMARY KEY,
    id_usuario INTEGER REFERENCES usuarios(id_usuario),
    mensaje TEXT NOT NULL,
    leida BOOLEAN DEFAULT FALSE,
    fecha TIMESTAMP WITHOUT TIME ZONE DEFAULT NOW()
);

-- ============================================================
-- DATOS DE PRUEBA
-- Los registros siguientes son ficticios y solo para pruebas.
-- La contrasena es un texto de ejemplo, no una clave utilizable.
-- ============================================================

INSERT INTO usuarios
    (id_usuario, nombre, apellido, correo, contrasena, rol, estado)
VALUES
    (1, 'Laura', 'Gomez', 'laura.candidata@tuoportuniapp.test',
     'HASH_DE_PRUEBA_NO_USAR', 'candidato', TRUE),
    (2, 'Carlos', 'Rojas', 'carlos.empresa@tuoportuniapp.test',
     'HASH_DE_PRUEBA_NO_USAR', 'empresa', TRUE);

INSERT INTO empresas
    (id_empresa, nombre_empresa, correo, descripcion, ubicacion, estado_verificacion)
VALUES
    (1, 'Soluciones Laborales Demo', 'contacto@soluciones-demo.test',
     'Empresa ficticia para validar el funcionamiento de TuOportuniApp.',
     'Bogota, Colombia', TRUE);

INSERT INTO vacantes
    (id_vacante, id_empresa, titulo, descripcion, requisitos, sueldo,
     tipo_contrato, ubicacion, estado, modalidad)
VALUES
    (1, 1, 'Desarrollador Junior',
     'Vacante de prueba para desarrollador de software junior.',
     'Conocimientos basicos de JavaScript, HTML y CSS.',
     2500000, 'Termino fijo', 'Bogota, Colombia', 'activa', 'remoto');

INSERT INTO postulaciones
    (id_postulacion, id_vacante, id_usuario, estado)
VALUES
    (1, 1, 1, 'pendiente');

INSERT INTO perfil_candidato
    (id_perfil, id_usuario, profesion, experiencia, habilidades, hoja_vida_url)
VALUES
    (1, 1, 'Tecnologa en formacion',
     'Experiencia academica en proyectos de desarrollo de software.',
     'JavaScript, HTML, CSS y PostgreSQL',
     'https://ejemplo.test/hoja-de-vida');

INSERT INTO entrevistas
    (id_entrevista, id_postulacion, fecha, hora, tipo, enlace)
VALUES
    (1, 1, CURRENT_DATE + 7, TIME '09:00:00',
     'virtual', 'https://reunion.ejemplo.test/entrevista');

INSERT INTO chats
    (id_chat, id_empresa, id_usuario)
VALUES
    (1, 1, 1);

INSERT INTO mensajes
    (id_mensaje, id_chat, contenido, emisor)
VALUES
    (1, 1, 'Hola, recibimos tu postulacion. Gracias por tu interes.', 'empresa'),
    (2, 1, 'Muchas gracias. Quedo atenta a la informacion.', 'candidato');

INSERT INTO notificaciones
    (id_notificacion, id_usuario, mensaje, leida)
VALUES
    (1, 1, 'Tu postulacion fue registrada correctamente.', FALSE);

-- Ajustar las secuencias SERIAL para que los siguientes INSERT
-- automaticos continuen despues de los identificadores de prueba.
SELECT setval(pg_get_serial_sequence('usuarios', 'id_usuario'),
              COALESCE((SELECT MAX(id_usuario) FROM usuarios), 1));
SELECT setval(pg_get_serial_sequence('empresas', 'id_empresa'),
              COALESCE((SELECT MAX(id_empresa) FROM empresas), 1));
SELECT setval(pg_get_serial_sequence('vacantes', 'id_vacante'),
              COALESCE((SELECT MAX(id_vacante) FROM vacantes), 1));
SELECT setval(pg_get_serial_sequence('postulaciones', 'id_postulacion'),
              COALESCE((SELECT MAX(id_postulacion) FROM postulaciones), 1));
SELECT setval(pg_get_serial_sequence('perfil_candidato', 'id_perfil'),
              COALESCE((SELECT MAX(id_perfil) FROM perfil_candidato), 1));
SELECT setval(pg_get_serial_sequence('entrevistas', 'id_entrevista'),
              COALESCE((SELECT MAX(id_entrevista) FROM entrevistas), 1));
SELECT setval(pg_get_serial_sequence('chats', 'id_chat'),
              COALESCE((SELECT MAX(id_chat) FROM chats), 1));
SELECT setval(pg_get_serial_sequence('mensajes', 'id_mensaje'),
              COALESCE((SELECT MAX(id_mensaje) FROM mensajes), 1));
SELECT setval(pg_get_serial_sequence('notificaciones', 'id_notificacion'),
              COALESCE((SELECT MAX(id_notificacion) FROM notificaciones), 1));

COMMIT;

-- ============================================================
-- CONSULTAS DE VERIFICACION
-- Ejecutar despues de crear la base de datos y cargar los datos.
-- ============================================================

SELECT 'usuarios' AS tabla, COUNT(*) AS registros FROM usuarios
UNION ALL SELECT 'empresas', COUNT(*) FROM empresas
UNION ALL SELECT 'vacantes', COUNT(*) FROM vacantes
UNION ALL SELECT 'postulaciones', COUNT(*) FROM postulaciones
UNION ALL SELECT 'perfil_candidato', COUNT(*) FROM perfil_candidato
UNION ALL SELECT 'entrevistas', COUNT(*) FROM entrevistas
UNION ALL SELECT 'chats', COUNT(*) FROM chats
UNION ALL SELECT 'mensajes', COUNT(*) FROM mensajes
UNION ALL SELECT 'notificaciones', COUNT(*) FROM notificaciones
ORDER BY tabla;

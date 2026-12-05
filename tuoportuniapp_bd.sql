-- TuOportuniApp: base de datos (PostgreSQL, esquema public)
-- Autora: Angie Tatiana Alba Amado - Ficha 3186695
--
-- Crea las 9 tablas, carga datos de prueba y deja una consulta de
-- verificacion al final. La estructura coincide con la base en Neon,
-- incluidas las restricciones CHECK de rol, emisor y tipo de entrevista.
--
-- Usar solo en una base VACIA (no borra nada, y si las tablas ya
-- existen va a dar error).

BEGIN;

-- 1. usuarios
CREATE TABLE usuarios (
    id_usuario SERIAL PRIMARY KEY,
    nombre VARCHAR,
    apellido VARCHAR,
    correo VARCHAR UNIQUE,
    contrasena VARCHAR,
    rol VARCHAR CHECK (rol IN ('candidato', 'empresa', 'administrador')),
    estado BOOLEAN,
    fecha_creacion TIMESTAMP WITHOUT TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    reset_token_hash VARCHAR,
    reset_token_expira TIMESTAMP WITH TIME ZONE
);

-- 2. empresas
CREATE TABLE empresas (
    id_empresa SERIAL PRIMARY KEY,
    nombre_empresa VARCHAR NOT NULL,
    correo VARCHAR NOT NULL UNIQUE,
    descripcion TEXT,
    ubicacion VARCHAR,
    estado_verificacion BOOLEAN DEFAULT FALSE
);

-- 3. vacantes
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

-- 4. postulaciones
CREATE TABLE postulaciones (
    id_postulacion SERIAL PRIMARY KEY,
    id_vacante INTEGER REFERENCES vacantes(id_vacante),
    id_usuario INTEGER REFERENCES usuarios(id_usuario),
    fecha_postulacion TIMESTAMP WITHOUT TIME ZONE DEFAULT NOW(),
    estado VARCHAR DEFAULT 'pendiente'
);

-- 5. perfil_candidato
CREATE TABLE perfil_candidato (
    id_perfil SERIAL PRIMARY KEY,
    id_usuario INTEGER REFERENCES usuarios(id_usuario),
    profesion VARCHAR,
    experiencia TEXT,
    habilidades TEXT,
    hoja_vida_url VARCHAR
);

-- 6. entrevistas
CREATE TABLE entrevistas (
    id_entrevista SERIAL PRIMARY KEY,
    id_postulacion INTEGER REFERENCES postulaciones(id_postulacion),
    fecha DATE NOT NULL,
    hora TIME WITHOUT TIME ZONE NOT NULL,
    tipo VARCHAR CHECK (tipo IN ('virtual', 'presencial')),
    enlace VARCHAR
);

-- 7. chats
CREATE TABLE chats (
    id_chat SERIAL PRIMARY KEY,
    id_empresa INTEGER REFERENCES empresas(id_empresa),
    id_usuario INTEGER REFERENCES usuarios(id_usuario)
);

-- 8. mensajes
CREATE TABLE mensajes (
    id_mensaje SERIAL PRIMARY KEY,
    id_chat INTEGER REFERENCES chats(id_chat),
    contenido TEXT NOT NULL,
    fecha_envio TIMESTAMP WITHOUT TIME ZONE DEFAULT NOW(),
    emisor VARCHAR CHECK (emisor IN ('candidato', 'empresa'))
);

-- 9. notificaciones
CREATE TABLE notificaciones (
    id_notificacion SERIAL PRIMARY KEY,
    id_usuario INTEGER REFERENCES usuarios(id_usuario),
    mensaje TEXT NOT NULL,
    leida BOOLEAN DEFAULT FALSE,
    fecha TIMESTAMP WITHOUT TIME ZONE DEFAULT NOW()
);

-- Datos de prueba (todos ficticios; la contrasena no sirve para iniciar sesion)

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
     'Empresa ficticia para probar la aplicacion.',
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
     'Proyectos academicos de desarrollo de software.',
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

-- Como los datos de prueba llevan id fijo, hay que mover las secuencias
-- para que los proximos registros no choquen con ellos.
SELECT setval(pg_get_serial_sequence('usuarios', 'id_usuario'),
              (SELECT MAX(id_usuario) FROM usuarios));
SELECT setval(pg_get_serial_sequence('empresas', 'id_empresa'),
              (SELECT MAX(id_empresa) FROM empresas));
SELECT setval(pg_get_serial_sequence('vacantes', 'id_vacante'),
              (SELECT MAX(id_vacante) FROM vacantes));
SELECT setval(pg_get_serial_sequence('postulaciones', 'id_postulacion'),
              (SELECT MAX(id_postulacion) FROM postulaciones));
SELECT setval(pg_get_serial_sequence('perfil_candidato', 'id_perfil'),
              (SELECT MAX(id_perfil) FROM perfil_candidato));
SELECT setval(pg_get_serial_sequence('entrevistas', 'id_entrevista'),
              (SELECT MAX(id_entrevista) FROM entrevistas));
SELECT setval(pg_get_serial_sequence('chats', 'id_chat'),
              (SELECT MAX(id_chat) FROM chats));
SELECT setval(pg_get_serial_sequence('mensajes', 'id_mensaje'),
              (SELECT MAX(id_mensaje) FROM mensajes));
SELECT setval(pg_get_serial_sequence('notificaciones', 'id_notificacion'),
              (SELECT MAX(id_notificacion) FROM notificaciones));

COMMIT;

-- Verificacion: cuantos registros quedaron en cada tabla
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

-- Para comprobar las restricciones (debe fallar con "violates check constraint"):
-- INSERT INTO usuarios (nombre, correo, rol) VALUES ('X', 'x@prueba.test', 'otro');
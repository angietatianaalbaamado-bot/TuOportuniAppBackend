# Modelo entidad-relación de TuOportuniApp

Base de datos PostgreSQL con 9 tablas, 57 columnas y 23 restricciones, sincronizada con la estructura real de Neon (consulta del 2026-12-04). El script que la crea es `database/tuoportuniapp_esquema.sql`.

![Diagrama entidad-relación](modelo-er.png)

## Diagrama (Mermaid)

```mermaid
erDiagram
    USUARIOS ||--o{ POSTULACIONES : realiza
    USUARIOS ||--o{ NOTIFICACIONES : recibe
    USUARIOS ||--o{ PERFIL_CANDIDATO : tiene
    USUARIOS ||--o{ CHATS : participa
    EMPRESAS ||--o{ VACANTES : publica
    EMPRESAS ||--o{ CHATS : participa
    VACANTES ||--o{ POSTULACIONES : recibe
    POSTULACIONES ||--o{ ENTREVISTAS : genera
    CHATS ||--o{ MENSAJES : contiene

    USUARIOS {
        int id_usuario PK
        varchar nombre
        varchar apellido
        varchar correo UK
        varchar contrasena "hash bcrypt"
        varchar rol "candidato, empresa, administrador"
        boolean estado
        timestamp fecha_creacion
        varchar reset_token_hash
        timestamptz reset_token_expira
    }
    EMPRESAS {
        int id_empresa PK
        varchar nombre_empresa
        varchar correo UK
        text descripcion
        varchar ubicacion
        boolean estado_verificacion
    }
    VACANTES {
        int id_vacante PK
        int id_empresa FK
        varchar titulo
        text descripcion
        text requisitos
        numeric sueldo
        varchar tipo_contrato
        varchar ubicacion
        varchar modalidad
        timestamp fecha_publicacion
        varchar estado
    }
    POSTULACIONES {
        int id_postulacion PK
        int id_vacante FK
        int id_usuario FK
        timestamp fecha_postulacion
        varchar estado
    }
    ENTREVISTAS {
        int id_entrevista PK
        int id_postulacion FK
        date fecha
        time hora
        varchar tipo "virtual, presencial"
        varchar enlace
    }
    PERFIL_CANDIDATO {
        int id_perfil PK
        int id_usuario FK
        varchar profesion
        text experiencia
        text habilidades
        varchar hoja_vida_url
    }
    NOTIFICACIONES {
        int id_notificacion PK
        int id_usuario FK
        text mensaje
        boolean leida
        timestamp fecha
    }
    CHATS {
        int id_chat PK
        int id_empresa FK
        int id_usuario FK
    }
    MENSAJES {
        int id_mensaje PK
        int id_chat FK
        text contenido
        timestamp fecha_envio
        varchar emisor "candidato, empresa"
    }
```

## Restricciones

| Tipo | Restricciones |
|---|---|
| Llave primaria (9) | Una por tabla: `<tabla>_pkey` |
| Llave foránea (9) | Todas con `ON DELETE CASCADE`: vacantes→empresas; postulaciones→vacantes y usuarios; entrevistas→postulaciones; perfil_candidato, notificaciones→usuarios; chats→empresas y usuarios; mensajes→chats |
| Único (2) | `usuarios_correo_key`, `empresas_correo_key` |
| CHECK (3) | `usuarios_rol_check` (candidato, empresa, administrador); `entrevistas_tipo_check` (virtual, presencial); `mensajes_emisor_check` (candidato, empresa) |

Total: 9 + 9 + 2 + 3 = 23 restricciones, las mismas filas que devuelve la consulta en Neon.

## Limitaciones conocidas del modelo

- No hay relación entre `usuarios` y `empresas`: un usuario con rol `empresa` no está ligado a su registro de empresa.
- Las llaves foráneas admiten `NULL`. Por eso, antes de la corrección BUG-TUO-001, la API pudo crear una postulación sin vacante.
- La base no impide que un usuario se postule dos veces a la misma vacante ni que tenga varios perfiles; esas reglas viven en el código.

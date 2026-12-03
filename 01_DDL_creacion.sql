
IF DB_ID(N'ReAlimenta') IS NULL
  CREATE DATABASE ReAlimenta
GO

USE ReAlimenta
GO

CREATE TABLE ASIGNACION
(
  id_asignacion             INT      NOT NULL,
  id_excedente              INT      NOT NULL,
  id_organizacion_receptora INT      NOT NULL,
  id_coordinador_logistico  INT     ,
  id_estado_asignacion      INT      NOT NULL,
  es_activa                 BIT      NOT NULL,
  fecha_asignacion          DATETIME NOT NULL,
  CONSTRAINT PK_ASIGNACION PRIMARY KEY (id_asignacion)
)
GO

CREATE TABLE CANDIDATO_ASIGNACION
(
  id_candidato_asignacion   INT          NOT NULL,
  id_excedente              INT          NOT NULL,
  id_organizacion_receptora INT          NOT NULL,
  puntaje_matching          DECIMAL(5,2) NOT NULL,
  distancia_km              DECIMAL(7,2) NOT NULL,
  posicion_ranking          INT          NOT NULL,
  fecha_calculo             DATETIME     NOT NULL,
  CONSTRAINT PK_CANDIDATO_ASIGNACION PRIMARY KEY (id_candidato_asignacion)
)
GO

CREATE TABLE CATEGORIA_ALIMENTO
(
  id_categoria_alimento  INT         NOT NULL,
  nombre                 VARCHAR(60) NOT NULL,
  requiere_refrigeracion BIT         NOT NULL,
  CONSTRAINT PK_CATEGORIA_ALIMENTO PRIMARY KEY (id_categoria_alimento)
)
GO

ALTER TABLE CATEGORIA_ALIMENTO
  ADD CONSTRAINT UQ_CATEGORIA_ALIMENTO_nombre UNIQUE (nombre)
GO

CREATE TABLE COMERCIO
(
  id_comercio      INT          NOT NULL,
  id_usuario       INT          NOT NULL,
  id_tipo_comercio INT          NOT NULL,
  id_direccion     INT          NOT NULL,
  razon_social     VARCHAR(150) NOT NULL,
  nombre_comercial VARCHAR(150) NOT NULL,
  ruc              CHAR(11)     NOT NULL,
  nombre_contacto  VARCHAR(100) NOT NULL,
  CONSTRAINT PK_COMERCIO PRIMARY KEY (id_comercio)
)
GO

ALTER TABLE COMERCIO
  ADD CONSTRAINT UQ_COMERCIO_id_usuario UNIQUE (id_usuario)
GO

ALTER TABLE COMERCIO
  ADD CONSTRAINT UQ_COMERCIO_ruc UNIQUE (ruc)
GO

CREATE TABLE COORDINADOR_LOGISTICO
(
  id_coordinador_logistico INT          NOT NULL,
  id_usuario               INT          NOT NULL,
  id_distrito_base         INT          NOT NULL,
  nombres                  VARCHAR(80)  NOT NULL,
  apellidos                VARCHAR(80)  NOT NULL,
  radio_maximo_km          DECIMAL(5,2) NOT NULL,
  latitud_actual           DECIMAL(9,6),
  longitud_actual          DECIMAL(9,6),
  fecha_ubicacion          DATETIME    ,
  CONSTRAINT PK_COORDINADOR_LOGISTICO PRIMARY KEY (id_coordinador_logistico)
)
GO

ALTER TABLE COORDINADOR_LOGISTICO
  ADD CONSTRAINT UQ_COORDINADOR_LOGISTICO_id_usuario UNIQUE (id_usuario)
GO

CREATE TABLE CRITERIO_EVALUACION
(
  id_criterio_evaluacion INT         NOT NULL,
  nombre                 VARCHAR(60) NOT NULL,
  CONSTRAINT PK_CRITERIO_EVALUACION PRIMARY KEY (id_criterio_evaluacion)
)
GO

ALTER TABLE CRITERIO_EVALUACION
  ADD CONSTRAINT UQ_CRITERIO_EVALUACION_nombre UNIQUE (nombre)
GO

CREATE TABLE DEPARTAMENTO
(
  id_departamento INT         NOT NULL IDENTITY(1,1),
  nombre          VARCHAR(50) NOT NULL,
  CONSTRAINT PK_DEPARTAMENTO PRIMARY KEY (id_departamento)
)
GO

ALTER TABLE DEPARTAMENTO
  ADD CONSTRAINT UQ_DEPARTAMENTO_id_departamento UNIQUE (id_departamento)
GO

ALTER TABLE DEPARTAMENTO
  ADD CONSTRAINT UQ_DEPARTAMENTO_nombre UNIQUE (nombre)
GO

CREATE TABLE DETALLE_EVALUACION
(
  id_evaluacion_cumplimiento INT NOT NULL,
  id_criterio_evaluacion     INT NOT NULL,
  puntaje                    INT NOT NULL,
  CONSTRAINT PK_DETALLE_EVALUACION PRIMARY KEY (id_evaluacion_cumplimiento, id_criterio_evaluacion)
)
GO

CREATE TABLE DIA_SEMANA
(
  id_dia_semana INT         NOT NULL,
  nombre        VARCHAR(15) NOT NULL,
  CONSTRAINT PK_DIA_SEMANA PRIMARY KEY (id_dia_semana)
)
GO

ALTER TABLE DIA_SEMANA
  ADD CONSTRAINT UQ_DIA_SEMANA_nombre UNIQUE (nombre)
GO

CREATE TABLE DIRECCION
(
  id_direccion INT          NOT NULL,
  id_distrito  INT          NOT NULL,
  id_tipo_via  INT          NOT NULL,
  nombre_via   VARCHAR(120) NOT NULL,
  numero       VARCHAR(20) ,
  manzana      VARCHAR(10) ,
  lote         VARCHAR(10) ,
  referencia   VARCHAR(150),
  latitud      DECIMAL(9,6) NOT NULL,
  longitud     DECIMAL(9,6) NOT NULL,
  CONSTRAINT PK_DIRECCION PRIMARY KEY (id_direccion)
)
GO

CREATE TABLE DISPONIBILIDAD_COORDINADOR
(
  id_disponibilidad_coordinador INT  NOT NULL,
  id_coordinador_logistico      INT  NOT NULL,
  id_dia_semana                 INT  NOT NULL,
  hora_inicio                   TIME NOT NULL,
  hora_fin                      TIME NOT NULL,
  CONSTRAINT PK_DISPONIBILIDAD_COORDINADOR PRIMARY KEY (id_disponibilidad_coordinador)
)
GO

CREATE TABLE DISTRITO
(
  id_distrito  INT         NOT NULL,
  id_provincia INT         NOT NULL,
  nombre       VARCHAR(60) NOT NULL,
  ubigeo       CHAR(6)     NOT NULL,
  CONSTRAINT PK_DISTRITO PRIMARY KEY (id_distrito)
)
GO

ALTER TABLE DISTRITO
  ADD CONSTRAINT UQ_DISTRITO_ubigeo UNIQUE (ubigeo)
GO

CREATE TABLE ESTADO_ALIMENTO
(
  id_estado_alimento INT         NOT NULL,
  nombre             VARCHAR(40) NOT NULL,
  CONSTRAINT PK_ESTADO_ALIMENTO PRIMARY KEY (id_estado_alimento)
)
GO

ALTER TABLE ESTADO_ALIMENTO
  ADD CONSTRAINT UQ_ESTADO_ALIMENTO_nombre UNIQUE (nombre)
GO

CREATE TABLE ESTADO_ASIGNACION
(
  id_estado_asignacion INT         NOT NULL,
  nombre               VARCHAR(30) NOT NULL,
  CONSTRAINT PK_ESTADO_ASIGNACION PRIMARY KEY (id_estado_asignacion)
)
GO

ALTER TABLE ESTADO_ASIGNACION
  ADD CONSTRAINT UQ_ESTADO_ASIGNACION_nombre UNIQUE (nombre)
GO

CREATE TABLE ESTADO_EXCEDENTE
(
  id_estado_excedente INT         NOT NULL,
  nombre              VARCHAR(30) NOT NULL,
  CONSTRAINT PK_ESTADO_EXCEDENTE PRIMARY KEY (id_estado_excedente)
)
GO

ALTER TABLE ESTADO_EXCEDENTE
  ADD CONSTRAINT UQ_ESTADO_EXCEDENTE_nombre UNIQUE (nombre)
GO

CREATE TABLE EVALUACION_CUMPLIMIENTO
(
  id_evaluacion_cumplimiento INT          NOT NULL,
  id_asignacion              INT          NOT NULL,
  id_usuario_evaluador       INT          NOT NULL,
  id_usuario_evaluado        INT          NOT NULL,
  comentario                 VARCHAR(300),
  fecha_evaluacion           DATETIME     NOT NULL,
  CONSTRAINT PK_EVALUACION_CUMPLIMIENTO PRIMARY KEY (id_evaluacion_cumplimiento)
)
GO

CREATE TABLE EVIDENCIA_ENTREGA
(
  id_evidencia_entrega INT          NOT NULL,
  id_recojo            INT          NOT NULL,
  url_foto             VARCHAR(300) NOT NULL,
  nombre_receptor      VARCHAR(100),
  fecha_registro       DATETIME     NOT NULL,
  CONSTRAINT PK_EVIDENCIA_ENTREGA PRIMARY KEY (id_evidencia_entrega)
)
GO

CREATE TABLE EXCEDENTE
(
  id_excedente          INT           NOT NULL,
  id_comercio           INT           NOT NULL,
  id_categoria_alimento INT           NOT NULL,
  id_unidad_medida      INT           NOT NULL,
  id_estado_alimento    INT           NOT NULL,
  id_tipo_empaque       INT           NOT NULL,
  id_estado_excedente   INT           NOT NULL,
  nombre_producto       VARCHAR(100)  NOT NULL,
  descripcion           VARCHAR(200) ,
  cantidad              DECIMAL(10,2) NOT NULL,
  peso_estimado_kg      DECIMAL(10,2) NOT NULL,
  fecha_publicacion     DATETIME      NOT NULL,
  fecha_vencimiento     DATETIME      NOT NULL,
  CONSTRAINT PK_EXCEDENTE PRIMARY KEY (id_excedente)
)
GO

CREATE TABLE EXCEDENTE_FOTO
(
  id_excedente_foto INT          NOT NULL,
  id_excedente      INT          NOT NULL,
  url_foto          VARCHAR(300) NOT NULL,
  fecha_registro    DATETIME     NOT NULL,
  CONSTRAINT PK_EXCEDENTE_FOTO PRIMARY KEY (id_excedente_foto)
)
GO

CREATE TABLE HISTORIAL_CANCELACION
(
  id_historial_cancelacion INT      NOT NULL,
  id_asignacion            INT      NOT NULL,
  id_usuario_registra      INT      NOT NULL,
  id_motivo_cancelacion    INT      NOT NULL,
  id_asignacion_reemplazo  INT     ,
  fecha_evento             DATETIME NOT NULL,
  CONSTRAINT PK_HISTORIAL_CANCELACION PRIMARY KEY (id_historial_cancelacion)
)
GO

CREATE TABLE HISTORIAL_ESTADO_ASIGNACION
(
  id_historial_estado_asignacion INT          NOT NULL,
  id_asignacion                  INT          NOT NULL,
  id_estado_anterior             INT          NOT NULL,
  id_estado_nuevo                INT          NOT NULL,
  fecha_cambio                   DATETIME     NOT NULL,
  usuario_bd                     VARCHAR(128) NOT NULL,
  CONSTRAINT PK_HISTORIAL_ESTADO_ASIGNACION PRIMARY KEY (id_historial_estado_asignacion)
)
GO

CREATE TABLE HORARIO_RECEPCION
(
  id_horario_recepcion      INT  NOT NULL,
  id_organizacion_receptora INT  NOT NULL,
  id_dia_semana             INT  NOT NULL,
  hora_inicio               TIME NOT NULL,
  hora_fin                  TIME NOT NULL,
  CONSTRAINT PK_HORARIO_RECEPCION PRIMARY KEY (id_horario_recepcion)
)
GO

CREATE TABLE INCIDENCIA
(
  id_incidencia      INT          NOT NULL,
  id_asignacion      INT          NOT NULL,
  id_tipo_incidencia INT          NOT NULL,
  id_usuario_reporta INT          NOT NULL,
  descripcion        VARCHAR(300) NOT NULL,
  fecha_reporte      DATETIME     NOT NULL,
  CONSTRAINT PK_INCIDENCIA PRIMARY KEY (id_incidencia)
)
GO

CREATE TABLE MOTIVO_CANCELACION
(
  id_motivo_cancelacion INT         NOT NULL,
  nombre                VARCHAR(80) NOT NULL,
  CONSTRAINT PK_MOTIVO_CANCELACION PRIMARY KEY (id_motivo_cancelacion)
)
GO

ALTER TABLE MOTIVO_CANCELACION
  ADD CONSTRAINT UQ_MOTIVO_CANCELACION_nombre UNIQUE (nombre)
GO

CREATE TABLE ORGANIZACION_CATEGORIA
(
  id_organizacion_receptora INT NOT NULL,
  id_categoria_alimento     INT NOT NULL,
  CONSTRAINT PK_ORGANIZACION_CATEGORIA PRIMARY KEY (id_organizacion_receptora, id_categoria_alimento)
)
GO

CREATE TABLE ORGANIZACION_RECEPTORA
(
  id_organizacion_receptora   INT           NOT NULL,
  id_usuario                  INT           NOT NULL,
  id_tipo_organizacion        INT           NOT NULL,
  id_direccion                INT           NOT NULL,
  nombre                      VARCHAR(150)  NOT NULL,
  nombre_contacto             VARCHAR(100)  NOT NULL,
  capacidad_almacenamiento_kg DECIMAL(10,2) NOT NULL,
  tiene_refrigeracion         BIT           NOT NULL,
  personas_atendidas          INT           NOT NULL,
  CONSTRAINT PK_ORGANIZACION_RECEPTORA PRIMARY KEY (id_organizacion_receptora)
)
GO

ALTER TABLE ORGANIZACION_RECEPTORA
  ADD CONSTRAINT UQ_ORGANIZACION_RECEPTORA_id_usuario UNIQUE (id_usuario)
GO

CREATE TABLE PERMISO
(
  id_permiso  INT          NOT NULL,
  codigo      VARCHAR(50)  NOT NULL,
  descripcion VARCHAR(150),
  CONSTRAINT PK_PERMISO PRIMARY KEY (id_permiso)
)
GO

ALTER TABLE PERMISO
  ADD CONSTRAINT UQ_PERMISO_codigo UNIQUE (codigo)
GO

CREATE TABLE PREDICCION_EXCEDENTE
(
  id_prediccion_excedente INT           NOT NULL,
  id_comercio             INT           NOT NULL,
  id_categoria_alimento   INT           NOT NULL,
  fecha_prediccion        DATE          NOT NULL,
  cantidad_estimada       DECIMAL(10,2) NOT NULL,
  nivel_confianza         DECIMAL(5,2)  NOT NULL,
  CONSTRAINT PK_PREDICCION_EXCEDENTE PRIMARY KEY (id_prediccion_excedente)
)
GO

CREATE TABLE PROVINCIA
(
  id_provincia    INT         NOT NULL,
  id_departamento INT         NOT NULL,
  nombre          VARCHAR(60) NOT NULL,
  CONSTRAINT PK_PROVINCIA PRIMARY KEY (id_provincia)
)
GO

ALTER TABLE PROVINCIA
  ADD CONSTRAINT UQ_PROVINCIA_nombre UNIQUE (nombre)
GO

CREATE TABLE RECOJO
(
  id_recojo          INT      NOT NULL,
  id_asignacion      INT      NOT NULL,
  id_vehiculo        INT     ,
  fecha_hora_recojo  DATETIME,
  fecha_hora_entrega DATETIME,
  CONSTRAINT PK_RECOJO PRIMARY KEY (id_recojo)
)
GO

ALTER TABLE RECOJO
  ADD CONSTRAINT UQ_RECOJO_id_asignacion UNIQUE (id_asignacion)
GO

CREATE TABLE ROL
(
  id_rol      INT          NOT NULL,
  nombre      VARCHAR(40)  NOT NULL,
  descripcion VARCHAR(150),
  CONSTRAINT PK_ROL PRIMARY KEY (id_rol)
)
GO

ALTER TABLE ROL
  ADD CONSTRAINT UQ_ROL_nombre UNIQUE (nombre)
GO

CREATE TABLE ROL_PERMISO
(
  id_rol     INT NOT NULL,
  id_permiso INT NOT NULL,
  CONSTRAINT PK_ROL_PERMISO PRIMARY KEY (id_rol, id_permiso)
)
GO

CREATE TABLE RUTA_ASIGNADA
(
  id_ruta_asignada    INT          NOT NULL,
  id_recojo           INT          NOT NULL,
  distancia_km        DECIMAL(7,2) NOT NULL,
  tiempo_estimado_min INT          NOT NULL,
  CONSTRAINT PK_RUTA_ASIGNADA PRIMARY KEY (id_ruta_asignada)
)
GO

ALTER TABLE RUTA_ASIGNADA
  ADD CONSTRAINT UQ_RUTA_ASIGNADA_id_recojo UNIQUE (id_recojo)
GO

CREATE TABLE TELEFONO_USUARIO
(
  id_telefono_usuario INT         NOT NULL,
  id_usuario          INT         NOT NULL,
  numero              VARCHAR(15) NOT NULL,
  es_principal        BIT         NOT NULL,
  CONSTRAINT PK_TELEFONO_USUARIO PRIMARY KEY (id_telefono_usuario)
)
GO

CREATE TABLE TIPO_COMERCIO
(
  id_tipo_comercio INT         NOT NULL,
  nombre           VARCHAR(50) NOT NULL,
  CONSTRAINT PK_TIPO_COMERCIO PRIMARY KEY (id_tipo_comercio)
)
GO

ALTER TABLE TIPO_COMERCIO
  ADD CONSTRAINT UQ_TIPO_COMERCIO_nombre UNIQUE (nombre)
GO

CREATE TABLE TIPO_EMPAQUE
(
  id_tipo_empaque INT         NOT NULL,
  nombre          VARCHAR(40) NOT NULL,
  CONSTRAINT PK_TIPO_EMPAQUE PRIMARY KEY (id_tipo_empaque)
)
GO

ALTER TABLE TIPO_EMPAQUE
  ADD CONSTRAINT UQ_TIPO_EMPAQUE_nombre UNIQUE (nombre)
GO

CREATE TABLE TIPO_INCIDENCIA
(
  id_tipo_incidencia INT         NOT NULL,
  nombre             VARCHAR(60) NOT NULL,
  CONSTRAINT PK_TIPO_INCIDENCIA PRIMARY KEY (id_tipo_incidencia)
)
GO

ALTER TABLE TIPO_INCIDENCIA
  ADD CONSTRAINT UQ_TIPO_INCIDENCIA_nombre UNIQUE (nombre)
GO

CREATE TABLE TIPO_ORGANIZACION
(
  id_tipo_organizacion INT         NOT NULL,
  nombre               VARCHAR(50) NOT NULL,
  CONSTRAINT PK_TIPO_ORGANIZACION PRIMARY KEY (id_tipo_organizacion)
)
GO

ALTER TABLE TIPO_ORGANIZACION
  ADD CONSTRAINT UQ_TIPO_ORGANIZACION_nombre UNIQUE (nombre)
GO

CREATE TABLE TIPO_VEHICULO
(
  id_tipo_vehiculo INT         NOT NULL,
  nombre           VARCHAR(40) NOT NULL,
  CONSTRAINT PK_TIPO_VEHICULO PRIMARY KEY (id_tipo_vehiculo)
)
GO

ALTER TABLE TIPO_VEHICULO
  ADD CONSTRAINT UQ_TIPO_VEHICULO_nombre UNIQUE (nombre)
GO

CREATE TABLE TIPO_VIA
(
  id_tipo_via INT         NOT NULL,
  nombre      VARCHAR(30) NOT NULL,
  abreviatura VARCHAR(10) NOT NULL,
  CONSTRAINT PK_TIPO_VIA PRIMARY KEY (id_tipo_via)
)
GO

ALTER TABLE TIPO_VIA
  ADD CONSTRAINT UQ_TIPO_VIA_nombre UNIQUE (nombre)
GO

CREATE TABLE UNIDAD_MEDIDA
(
  id_unidad_medida INT           NOT NULL,
  nombre           VARCHAR(30)   NOT NULL,
  abreviatura      VARCHAR(10)   NOT NULL,
  equivalencia_kg  DECIMAL(10,4) NOT NULL,
  CONSTRAINT PK_UNIDAD_MEDIDA PRIMARY KEY (id_unidad_medida)
)
GO

ALTER TABLE UNIDAD_MEDIDA
  ADD CONSTRAINT UQ_UNIDAD_MEDIDA_nombre UNIQUE (nombre)
GO

CREATE TABLE USUARIO
(
  id_usuario                INT          NOT NULL,
  id_rol                    INT          NOT NULL,
  correo                    VARCHAR(120) NOT NULL,
  contrasena_hash           VARCHAR(255) NOT NULL,
  fecha_registro            DATETIME     NOT NULL,
  fecha_aceptacion_terminos DATETIME     NOT NULL,
  es_activo                 BIT          NOT NULL,
  CONSTRAINT PK_USUARIO PRIMARY KEY (id_usuario)
)
GO

ALTER TABLE USUARIO
  ADD CONSTRAINT UQ_USUARIO_correo UNIQUE (correo)
GO

CREATE TABLE VEHICULO
(
  id_vehiculo              INT          NOT NULL,
  id_coordinador_logistico INT          NOT NULL,
  id_tipo_vehiculo         INT          NOT NULL,
  placa                    VARCHAR(10)  NOT NULL,
  capacidad_carga_kg       DECIMAL(8,2) NOT NULL,
  tiene_refrigeracion      BIT          NOT NULL,
  CONSTRAINT PK_VEHICULO PRIMARY KEY (id_vehiculo)
)
GO

ALTER TABLE VEHICULO
  ADD CONSTRAINT UQ_VEHICULO_placa UNIQUE (placa)
GO

CREATE TABLE VENTANA_RECOJO
(
  id_ventana_recojo INT  NOT NULL,
  id_excedente      INT  NOT NULL,
  fecha             DATE NOT NULL,
  hora_inicio       TIME NOT NULL,
  hora_fin          TIME NOT NULL,
  CONSTRAINT PK_VENTANA_RECOJO PRIMARY KEY (id_ventana_recojo)
)
GO

ALTER TABLE PROVINCIA
  ADD CONSTRAINT FK_DEPARTAMENTO_TO_PROVINCIA
    FOREIGN KEY (id_departamento)
    REFERENCES DEPARTAMENTO (id_departamento)
GO

ALTER TABLE DISTRITO
  ADD CONSTRAINT FK_PROVINCIA_TO_DISTRITO
    FOREIGN KEY (id_provincia)
    REFERENCES PROVINCIA (id_provincia)
GO

ALTER TABLE DIRECCION
  ADD CONSTRAINT FK_DISTRITO_TO_DIRECCION
    FOREIGN KEY (id_distrito)
    REFERENCES DISTRITO (id_distrito)
GO

ALTER TABLE DIRECCION
  ADD CONSTRAINT FK_TIPO_VIA_TO_DIRECCION
    FOREIGN KEY (id_tipo_via)
    REFERENCES TIPO_VIA (id_tipo_via)
GO

ALTER TABLE USUARIO
  ADD CONSTRAINT FK_ROL_TO_USUARIO
    FOREIGN KEY (id_rol)
    REFERENCES ROL (id_rol)
GO

ALTER TABLE ROL_PERMISO
  ADD CONSTRAINT FK_ROL_TO_ROL_PERMISO
    FOREIGN KEY (id_rol)
    REFERENCES ROL (id_rol)
GO

ALTER TABLE ROL_PERMISO
  ADD CONSTRAINT FK_PERMISO_TO_ROL_PERMISO
    FOREIGN KEY (id_permiso)
    REFERENCES PERMISO (id_permiso)
GO

ALTER TABLE TELEFONO_USUARIO
  ADD CONSTRAINT FK_USUARIO_TO_TELEFONO_USUARIO
    FOREIGN KEY (id_usuario)
    REFERENCES USUARIO (id_usuario)
GO

ALTER TABLE COMERCIO
  ADD CONSTRAINT FK_USUARIO_TO_COMERCIO
    FOREIGN KEY (id_usuario)
    REFERENCES USUARIO (id_usuario)
GO

ALTER TABLE COMERCIO
  ADD CONSTRAINT FK_TIPO_COMERCIO_TO_COMERCIO
    FOREIGN KEY (id_tipo_comercio)
    REFERENCES TIPO_COMERCIO (id_tipo_comercio)
GO

ALTER TABLE COMERCIO
  ADD CONSTRAINT FK_DIRECCION_TO_COMERCIO
    FOREIGN KEY (id_direccion)
    REFERENCES DIRECCION (id_direccion)
GO

ALTER TABLE ORGANIZACION_RECEPTORA
  ADD CONSTRAINT FK_USUARIO_TO_ORGANIZACION_RECEPTORA
    FOREIGN KEY (id_usuario)
    REFERENCES USUARIO (id_usuario)
GO

ALTER TABLE ORGANIZACION_RECEPTORA
  ADD CONSTRAINT FK_TIPO_ORGANIZACION_TO_ORGANIZACION_RECEPTORA
    FOREIGN KEY (id_tipo_organizacion)
    REFERENCES TIPO_ORGANIZACION (id_tipo_organizacion)
GO

ALTER TABLE ORGANIZACION_RECEPTORA
  ADD CONSTRAINT FK_DIRECCION_TO_ORGANIZACION_RECEPTORA
    FOREIGN KEY (id_direccion)
    REFERENCES DIRECCION (id_direccion)
GO

ALTER TABLE ORGANIZACION_CATEGORIA
  ADD CONSTRAINT FK_ORGANIZACION_RECEPTORA_TO_ORGANIZACION_CATEGORIA
    FOREIGN KEY (id_organizacion_receptora)
    REFERENCES ORGANIZACION_RECEPTORA (id_organizacion_receptora)
GO

ALTER TABLE ORGANIZACION_CATEGORIA
  ADD CONSTRAINT FK_CATEGORIA_ALIMENTO_TO_ORGANIZACION_CATEGORIA
    FOREIGN KEY (id_categoria_alimento)
    REFERENCES CATEGORIA_ALIMENTO (id_categoria_alimento)
GO

ALTER TABLE HORARIO_RECEPCION
  ADD CONSTRAINT FK_ORGANIZACION_RECEPTORA_TO_HORARIO_RECEPCION
    FOREIGN KEY (id_organizacion_receptora)
    REFERENCES ORGANIZACION_RECEPTORA (id_organizacion_receptora)
GO

ALTER TABLE HORARIO_RECEPCION
  ADD CONSTRAINT FK_DIA_SEMANA_TO_HORARIO_RECEPCION
    FOREIGN KEY (id_dia_semana)
    REFERENCES DIA_SEMANA (id_dia_semana)
GO

ALTER TABLE COORDINADOR_LOGISTICO
  ADD CONSTRAINT FK_USUARIO_TO_COORDINADOR_LOGISTICO
    FOREIGN KEY (id_usuario)
    REFERENCES USUARIO (id_usuario)
GO

ALTER TABLE COORDINADOR_LOGISTICO
  ADD CONSTRAINT FK_DISTRITO_TO_COORDINADOR_LOGISTICO
    FOREIGN KEY (id_distrito_base)
    REFERENCES DISTRITO (id_distrito)
GO

ALTER TABLE DISPONIBILIDAD_COORDINADOR
  ADD CONSTRAINT FK_COORDINADOR_LOGISTICO_TO_DISPONIBILIDAD_COORDINADOR
    FOREIGN KEY (id_coordinador_logistico)
    REFERENCES COORDINADOR_LOGISTICO (id_coordinador_logistico)
GO

ALTER TABLE DISPONIBILIDAD_COORDINADOR
  ADD CONSTRAINT FK_DIA_SEMANA_TO_DISPONIBILIDAD_COORDINADOR
    FOREIGN KEY (id_dia_semana)
    REFERENCES DIA_SEMANA (id_dia_semana)
GO

ALTER TABLE VEHICULO
  ADD CONSTRAINT FK_COORDINADOR_LOGISTICO_TO_VEHICULO
    FOREIGN KEY (id_coordinador_logistico)
    REFERENCES COORDINADOR_LOGISTICO (id_coordinador_logistico)
GO

ALTER TABLE VEHICULO
  ADD CONSTRAINT FK_TIPO_VEHICULO_TO_VEHICULO
    FOREIGN KEY (id_tipo_vehiculo)
    REFERENCES TIPO_VEHICULO (id_tipo_vehiculo)
GO

ALTER TABLE EXCEDENTE
  ADD CONSTRAINT FK_COMERCIO_TO_EXCEDENTE
    FOREIGN KEY (id_comercio)
    REFERENCES COMERCIO (id_comercio)
GO

ALTER TABLE EXCEDENTE
  ADD CONSTRAINT FK_CATEGORIA_ALIMENTO_TO_EXCEDENTE
    FOREIGN KEY (id_categoria_alimento)
    REFERENCES CATEGORIA_ALIMENTO (id_categoria_alimento)
GO

ALTER TABLE EXCEDENTE
  ADD CONSTRAINT FK_UNIDAD_MEDIDA_TO_EXCEDENTE
    FOREIGN KEY (id_unidad_medida)
    REFERENCES UNIDAD_MEDIDA (id_unidad_medida)
GO

ALTER TABLE EXCEDENTE
  ADD CONSTRAINT FK_ESTADO_ALIMENTO_TO_EXCEDENTE
    FOREIGN KEY (id_estado_alimento)
    REFERENCES ESTADO_ALIMENTO (id_estado_alimento)
GO

ALTER TABLE EXCEDENTE
  ADD CONSTRAINT FK_TIPO_EMPAQUE_TO_EXCEDENTE
    FOREIGN KEY (id_tipo_empaque)
    REFERENCES TIPO_EMPAQUE (id_tipo_empaque)
GO

ALTER TABLE EXCEDENTE
  ADD CONSTRAINT FK_ESTADO_EXCEDENTE_TO_EXCEDENTE
    FOREIGN KEY (id_estado_excedente)
    REFERENCES ESTADO_EXCEDENTE (id_estado_excedente)
GO

ALTER TABLE VENTANA_RECOJO
  ADD CONSTRAINT FK_EXCEDENTE_TO_VENTANA_RECOJO
    FOREIGN KEY (id_excedente)
    REFERENCES EXCEDENTE (id_excedente)
GO

ALTER TABLE EXCEDENTE_FOTO
  ADD CONSTRAINT FK_EXCEDENTE_TO_EXCEDENTE_FOTO
    FOREIGN KEY (id_excedente)
    REFERENCES EXCEDENTE (id_excedente)
GO

ALTER TABLE PREDICCION_EXCEDENTE
  ADD CONSTRAINT FK_COMERCIO_TO_PREDICCION_EXCEDENTE
    FOREIGN KEY (id_comercio)
    REFERENCES COMERCIO (id_comercio)
GO

ALTER TABLE PREDICCION_EXCEDENTE
  ADD CONSTRAINT FK_CATEGORIA_ALIMENTO_TO_PREDICCION_EXCEDENTE
    FOREIGN KEY (id_categoria_alimento)
    REFERENCES CATEGORIA_ALIMENTO (id_categoria_alimento)
GO

ALTER TABLE CANDIDATO_ASIGNACION
  ADD CONSTRAINT FK_EXCEDENTE_TO_CANDIDATO_ASIGNACION
    FOREIGN KEY (id_excedente)
    REFERENCES EXCEDENTE (id_excedente)
GO

ALTER TABLE CANDIDATO_ASIGNACION
  ADD CONSTRAINT FK_ORGANIZACION_RECEPTORA_TO_CANDIDATO_ASIGNACION
    FOREIGN KEY (id_organizacion_receptora)
    REFERENCES ORGANIZACION_RECEPTORA (id_organizacion_receptora)
GO

ALTER TABLE ASIGNACION
  ADD CONSTRAINT FK_EXCEDENTE_TO_ASIGNACION
    FOREIGN KEY (id_excedente)
    REFERENCES EXCEDENTE (id_excedente)
GO

ALTER TABLE ASIGNACION
  ADD CONSTRAINT FK_ORGANIZACION_RECEPTORA_TO_ASIGNACION
    FOREIGN KEY (id_organizacion_receptora)
    REFERENCES ORGANIZACION_RECEPTORA (id_organizacion_receptora)
GO

ALTER TABLE ASIGNACION
  ADD CONSTRAINT FK_COORDINADOR_LOGISTICO_TO_ASIGNACION
    FOREIGN KEY (id_coordinador_logistico)
    REFERENCES COORDINADOR_LOGISTICO (id_coordinador_logistico)
GO

ALTER TABLE ASIGNACION
  ADD CONSTRAINT FK_ESTADO_ASIGNACION_TO_ASIGNACION
    FOREIGN KEY (id_estado_asignacion)
    REFERENCES ESTADO_ASIGNACION (id_estado_asignacion)
GO

ALTER TABLE HISTORIAL_ESTADO_ASIGNACION
  ADD CONSTRAINT FK_ASIGNACION_TO_HISTORIAL_ESTADO_ASIGNACION
    FOREIGN KEY (id_asignacion)
    REFERENCES ASIGNACION (id_asignacion)
GO

ALTER TABLE HISTORIAL_ESTADO_ASIGNACION
  ADD CONSTRAINT FK_ESTADO_ASIGNACION_TO_HISTORIAL_ESTADO_ASIGNACION
    FOREIGN KEY (id_estado_anterior)
    REFERENCES ESTADO_ASIGNACION (id_estado_asignacion)
GO

ALTER TABLE HISTORIAL_ESTADO_ASIGNACION
  ADD CONSTRAINT FK_ESTADO_ASIGNACION_TO_HISTORIAL_ESTADO_ASIGNACION1
    FOREIGN KEY (id_estado_nuevo)
    REFERENCES ESTADO_ASIGNACION (id_estado_asignacion)
GO

ALTER TABLE RECOJO
  ADD CONSTRAINT FK_ASIGNACION_TO_RECOJO
    FOREIGN KEY (id_asignacion)
    REFERENCES ASIGNACION (id_asignacion)
GO

ALTER TABLE RECOJO
  ADD CONSTRAINT FK_VEHICULO_TO_RECOJO
    FOREIGN KEY (id_vehiculo)
    REFERENCES VEHICULO (id_vehiculo)
GO

ALTER TABLE RUTA_ASIGNADA
  ADD CONSTRAINT FK_RECOJO_TO_RUTA_ASIGNADA
    FOREIGN KEY (id_recojo)
    REFERENCES RECOJO (id_recojo)
GO

ALTER TABLE EVIDENCIA_ENTREGA
  ADD CONSTRAINT FK_RECOJO_TO_EVIDENCIA_ENTREGA
    FOREIGN KEY (id_recojo)
    REFERENCES RECOJO (id_recojo)
GO

ALTER TABLE INCIDENCIA
  ADD CONSTRAINT FK_ASIGNACION_TO_INCIDENCIA
    FOREIGN KEY (id_asignacion)
    REFERENCES ASIGNACION (id_asignacion)
GO

ALTER TABLE INCIDENCIA
  ADD CONSTRAINT FK_TIPO_INCIDENCIA_TO_INCIDENCIA
    FOREIGN KEY (id_tipo_incidencia)
    REFERENCES TIPO_INCIDENCIA (id_tipo_incidencia)
GO

ALTER TABLE INCIDENCIA
  ADD CONSTRAINT FK_USUARIO_TO_INCIDENCIA
    FOREIGN KEY (id_usuario_reporta)
    REFERENCES USUARIO (id_usuario)
GO

ALTER TABLE HISTORIAL_CANCELACION
  ADD CONSTRAINT FK_ASIGNACION_TO_HISTORIAL_CANCELACION
    FOREIGN KEY (id_asignacion)
    REFERENCES ASIGNACION (id_asignacion)
GO

ALTER TABLE HISTORIAL_CANCELACION
  ADD CONSTRAINT FK_USUARIO_TO_HISTORIAL_CANCELACION
    FOREIGN KEY (id_usuario_registra)
    REFERENCES USUARIO (id_usuario)
GO

ALTER TABLE HISTORIAL_CANCELACION
  ADD CONSTRAINT FK_MOTIVO_CANCELACION_TO_HISTORIAL_CANCELACION
    FOREIGN KEY (id_motivo_cancelacion)
    REFERENCES MOTIVO_CANCELACION (id_motivo_cancelacion)
GO

ALTER TABLE HISTORIAL_CANCELACION
  ADD CONSTRAINT FK_ASIGNACION_TO_HISTORIAL_CANCELACION1
    FOREIGN KEY (id_asignacion_reemplazo)
    REFERENCES ASIGNACION (id_asignacion)
GO

ALTER TABLE EVALUACION_CUMPLIMIENTO
  ADD CONSTRAINT FK_ASIGNACION_TO_EVALUACION_CUMPLIMIENTO
    FOREIGN KEY (id_asignacion)
    REFERENCES ASIGNACION (id_asignacion)
GO

ALTER TABLE EVALUACION_CUMPLIMIENTO
  ADD CONSTRAINT FK_USUARIO_TO_EVALUACION_CUMPLIMIENTO
    FOREIGN KEY (id_usuario_evaluador)
    REFERENCES USUARIO (id_usuario)
GO

ALTER TABLE EVALUACION_CUMPLIMIENTO
  ADD CONSTRAINT FK_USUARIO_TO_EVALUACION_CUMPLIMIENTO1
    FOREIGN KEY (id_usuario_evaluado)
    REFERENCES USUARIO (id_usuario)
GO

ALTER TABLE DETALLE_EVALUACION
  ADD CONSTRAINT FK_EVALUACION_CUMPLIMIENTO_TO_DETALLE_EVALUACION
    FOREIGN KEY (id_evaluacion_cumplimiento)
    REFERENCES EVALUACION_CUMPLIMIENTO (id_evaluacion_cumplimiento)
GO

ALTER TABLE DETALLE_EVALUACION
  ADD CONSTRAINT FK_CRITERIO_EVALUACION_TO_DETALLE_EVALUACION
    FOREIGN KEY (id_criterio_evaluacion)
    REFERENCES CRITERIO_EVALUACION (id_criterio_evaluacion)
GO
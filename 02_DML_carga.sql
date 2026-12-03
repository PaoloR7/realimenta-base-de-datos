USE ReAlimenta;
GO

-- 1. DEPARTAMENTO (tiene IDENTITY(1,1))
SET IDENTITY_INSERT DEPARTAMENTO ON;
INSERT INTO DEPARTAMENTO (id_departamento, nombre) VALUES
(1, 'Lima'),
(2, 'Callao');
SET IDENTITY_INSERT DEPARTAMENTO OFF;
GO

-- 2. PROVINCIA
INSERT INTO PROVINCIA (id_provincia, id_departamento, nombre) VALUES
(1, 1, 'Lima'),
(2, 1, 'Cañete'),
(3, 2, 'Provincia Constitucional del Callao');
GO

-- 3. DISTRITO
INSERT INTO DISTRITO (id_distrito, id_provincia, nombre, ubigeo) VALUES
(1, 1, 'San Isidro', '150131'),
(2, 1, 'Miraflores', '150122'),
(3, 1, 'La Victoria', '150115'),
(4, 1, 'San Borja', '150130'),
(5, 3, 'Bellavista', '070102');
GO

-- 4. TIPO_VIA
INSERT INTO TIPO_VIA (id_tipo_via, nombre, abreviatura) VALUES
(1, 'Avenida', 'Av.'),
(2, 'Jirón', 'Jr.'),
(3, 'Calle', 'Ca.'),
(4, 'Pasaje', 'Psj.');
GO

-- 5. DIRECCION
INSERT INTO DIRECCION (id_direccion, id_distrito, id_tipo_via, nombre_via, numero, manzana, lote, referencia, latitud, longitud) VALUES
(1, 1, 1, 'Javier Prado Este', '1450', NULL, NULL, 'Frente a clínica', -12.091245, -77.024510),
(2, 2, 1, 'José Larco', '820', NULL, NULL, 'A dos cuadras del Parque Kennedy', -12.121900, -77.029850),
(3, 3, 2, 'Gamarra', '455', NULL, NULL, 'Cerca a estación del metro', -12.066320, -77.014980),
(4, 4, 1, 'Aviación', '2890', NULL, NULL, 'Costado del parque zonal', -12.098740, -76.995620),
(5, 5, 3, 'Los Rosales', NULL, 'B', '14', 'Local comunal frente a losa deportiva', -12.061450, -77.125400),
(6, 3, 1, 'México', '1120', NULL, NULL, 'Albergue municipal', -12.073890, -77.019340);
GO

-- 6. ROL
INSERT INTO ROL (id_rol, nombre, descripcion) VALUES
(1, 'Administrador', 'Gestión total del sistema y auditoría'),
(2, 'Comercio', 'Empresa o establecimiento que publica excedentes'),
(3, 'Organizacion Receptora', 'Comedor, olla común o albergue beneficiario'),
(4, 'Coordinador Logistico', 'Encargado del transporte y entrega de excedentes');
GO

-- 7. PERMISO
INSERT INTO PERMISO (id_permiso, codigo, descripcion) VALUES
(1, 'GESTION_USUARIOS', 'Crear, editar y desactivar usuarios'),
(2, 'PUBLICAR_EXCEDENTE', 'Registrar nuevos excedentes de alimentos'),
(3, 'SOLICITAR_ASIGNACION', 'Postular o aceptar excedentes disponibles'),
(4, 'GESTIONAR_RECOJO', 'Registrar horarios de recojo y entrega'),
(5, 'REPORTAR_INCIDENCIA', 'Registrar incidencias durante la operación'),
(6, 'EVALUAR_CUMPLIMIENTO', 'Calificar el servicio tras la entrega');
GO

-- 8. ROL_PERMISO
INSERT INTO ROL_PERMISO (id_rol, id_permiso) VALUES
(1, 1),
(1, 5),
(2, 2),
(2, 5),
(2, 6),
(3, 3),
(3, 5),
(3, 6),
(4, 4),
(4, 5);
GO

-- 9. USUARIO
INSERT INTO USUARIO (id_usuario, id_rol, correo, contrasena_hash, fecha_registro, fecha_aceptacion_terminos, es_activo) VALUES
(1, 1, 'admin@realimenta.pe', '$2a$12$hashAdmin0001', '2026-09-01T08:00:00', '2026-09-01T08:00:00', 1),
(2, 2, 'logistica@supermercadosol.pe', '$2a$12$hashComercio02', '2026-09-05T10:15:00', '2026-09-05T10:15:00', 1),
(3, 2, 'contacto@panaderiasanantonio.pe', '$2a$12$hashComercio03', '2026-09-06T11:30:00', '2026-09-06T11:30:00', 1),
(4, 2, 'gerencia@saborescriollos.pe', '$2a$12$hashComercio04', '2026-09-10T09:45:00', '2026-09-10T09:45:00', 1),
(5, 3, 'comedor.esperanza@gmail.com', '$2a$12$hashOrg05', '2026-09-12T14:20:00', '2026-09-12T14:20:00', 1),
(6, 3, 'ollacomun.unidos@gmail.com', '$2a$12$hashOrg06', '2026-09-14T16:00:00', '2026-09-14T16:00:00', 1),
(7, 3, 'albergue.sanmartin@org.pe', '$2a$12$hashOrg07', '2026-09-15T12:10:00', '2026-09-15T12:10:00', 1),
(8, 4, 'carlos.mendoza@realimenta.pe', '$2a$12$hashCoord08', '2026-09-18T08:30:00', '2026-09-18T08:30:00', 1),
(9, 4, 'lucia.fernandez@realimenta.pe', '$2a$12$hashCoord09', '2026-09-19T09:00:00', '2026-09-19T09:00:00', 1),
(10, 4, 'jorge.quispe@realimenta.pe', '$2a$12$hashCoord10', '2026-09-20T10:00:00', '2026-09-20T10:00:00', 1);
GO

-- 10. TELEFONO_USUARIO
INSERT INTO TELEFONO_USUARIO (id_telefono_usuario, id_usuario, numero, es_principal) VALUES
(1, 1, '999000111', 1),
(2, 2, '987654321', 1),
(3, 2, '014458920', 0),
(4, 3, '987111222', 1),
(5, 4, '987333444', 1),
(6, 5, '955123456', 1),
(7, 6, '955654321', 1),
(8, 7, '955789123', 1),
(9, 8, '944111222', 1),
(10, 9, '944333444', 1),
(11, 10, '944555666', 1);
GO

-- 11. TIPO_COMERCIO
INSERT INTO TIPO_COMERCIO (id_tipo_comercio, nombre) VALUES
(1, 'Supermercado'),
(2, 'Panadería y Pastelería'),
(3, 'Restaurante'),
(4, 'Mercado Mayorista');
GO

-- 12. COMERCIO
INSERT INTO COMERCIO (id_comercio, id_usuario, id_tipo_comercio, id_direccion, razon_social, nombre_comercial, ruc, nombre_contacto) VALUES
(1, 2, 1, 1, 'Supermercados El Sol S.A.C.', 'Supermercado El Sol - San Isidro', '20512345671', 'Valeria Torres'),
(2, 3, 2, 2, 'Panificadora San Antonio E.I.R.L.', 'Panadería San Antonio', '20523456782', 'Ricardo Paredes'),
(3, 4, 3, 3, 'Inversiones Gastronómicas Criollas S.A.C.', 'Sabores Criollos', '20534567893', 'Elena Rojas');
GO

-- 13. TIPO_ORGANIZACION
INSERT INTO TIPO_ORGANIZACION (id_tipo_organizacion, nombre) VALUES
(1, 'Comedor Popular'),
(2, 'Olla Común'),
(3, 'Albergue'),
(4, 'Banco de Alimentos');
GO

-- 14. ORGANIZACION_RECEPTORA
INSERT INTO ORGANIZACION_RECEPTORA (id_organizacion_receptora, id_usuario, id_tipo_organizacion, id_direccion, nombre, nombre_contacto, capacidad_almacenamiento_kg, tiene_refrigeracion, personas_atendidas) VALUES
(1, 5, 1, 4, 'Comedor Popular Nueva Esperanza', 'María Huamán', 250.00, 1, 120),
(2, 6, 2, 5, 'Olla Común Manos Unidas', 'Rosa Salazar', 120.00, 0, 85),
(3, 7, 3, 6, 'Albergue Juvenil San Martín', 'Pedro Castillo', 400.00, 1, 160);
GO

-- 15. CATEGORIA_ALIMENTO
INSERT INTO CATEGORIA_ALIMENTO (id_categoria_alimento, nombre, requiere_refrigeracion) VALUES
(1, 'Panadería y Repostería', 0),
(2, 'Frutas y Verduras', 0),
(3, 'Lácteos y Derivados', 1),
(4, 'Comida Preparada', 1),
(5, 'Abarrotes y Secos', 0);
GO

-- 16. ORGANIZACION_CATEGORIA
INSERT INTO ORGANIZACION_CATEGORIA (id_organizacion_receptora, id_categoria_alimento) VALUES
(1, 1),
(1, 2),
(1, 3),
(1, 4),
(2, 1),
(2, 2),
(2, 5),
(3, 3);
GO

-- 17. DIA_SEMANA
INSERT INTO DIA_SEMANA (id_dia_semana, nombre) VALUES
(1, 'Lunes'),
(2, 'Martes'),
(3, 'Miércoles'),
(4, 'Jueves'),
(5, 'Viernes'),
(6, 'Sábado'),
(7, 'Domingo');
GO

-- 18. HORARIO_RECEPCION
INSERT INTO HORARIO_RECEPCION (id_horario_recepcion, id_organizacion_receptora, id_dia_semana, hora_inicio, hora_fin) VALUES
(1, 1, 1, '08:00:00', '16:00:00'),
(2, 1, 3, '08:00:00', '16:00:00'),
(3, 2, 2, '09:00:00', '14:00:00'),
(4, 2, 5, '09:00:00', '14:00:00'),
(5, 3, 1, '07:30:00', '18:00:00'),
(6, 3, 6, '08:00:00', '13:00:00');
GO

-- 19. COORDINADOR_LOGISTICO
INSERT INTO COORDINADOR_LOGISTICO (id_coordinador_logistico, id_usuario, id_distrito_base, nombres, apellidos, radio_maximo_km, latitud_actual, longitud_actual, fecha_ubicacion) VALUES
(1, 8, 1, 'Carlos Alberto', 'Mendoza Ríos', 15.00, -12.095100, -77.022300, '2026-12-01T08:00:00'),
(2, 9, 3, 'Lucía Fernanda', 'Fernández Vega', 20.00, -12.068400, -77.016500, '2026-12-01T08:15:00'),
(3, 10, 4, 'Jorge Luis', 'Quispe Mamani', 12.50, -12.099200, -76.998100, '2026-12-01T08:30:00');
GO

-- 20. DISPONIBILIDAD_COORDINADOR
INSERT INTO DISPONIBILIDAD_COORDINADOR (id_disponibilidad_coordinador, id_coordinador_logistico, id_dia_semana, hora_inicio, hora_fin) VALUES
(1, 1, 1, '07:00:00', '17:00:00'),
(2, 1, 3, '07:00:00', '17:00:00'),
(3, 2, 2, '08:00:00', '18:00:00'),
(4, 2, 4, '08:00:00', '18:00:00'),
(5, 3, 1, '08:00:00', '15:00:00'),
(6, 3, 6, '08:00:00', '14:00:00');
GO

-- 21. TIPO_VEHICULO
INSERT INTO TIPO_VEHICULO (id_tipo_vehiculo, nombre) VALUES
(1, 'Furgoneta Refrigerada'),
(2, 'Minivan'),
(3, 'Motocarga'),
(4, 'Auto Sedán');
GO

-- 22. VEHICULO
INSERT INTO VEHICULO (id_vehiculo, id_coordinador_logistico, id_tipo_vehiculo, placa, capacidad_carga_kg, tiene_refrigeracion) VALUES
(1, 1, 1, 'B1X-452', 850.00, 1),
(2, 2, 2, 'C4M-890', 500.00, 0),
(3, 3, 3, 'M9P-312', 300.00, 0);
GO

-- 23. UNIDAD_MEDIDA
INSERT INTO UNIDAD_MEDIDA (id_unidad_medida, nombre, abreviatura, equivalencia_kg) VALUES
(1, 'Kilogramo', 'kg', 1.0000),
(2, 'Caja', 'cja', 12.5000),
(3, 'Bolsa', 'bol', 5.0000),
(4, 'Bandeja', 'bdj', 3.5000);
GO

-- 24. ESTADO_ALIMENTO
INSERT INTO ESTADO_ALIMENTO (id_estado_alimento, nombre) VALUES
(1, 'Fresco'),
(2, 'Próximo a vencer'),
(3, 'Maduro para consumo inmediato'),
(4, 'Refrigerado');
GO

-- 25. TIPO_EMPAQUE
INSERT INTO TIPO_EMPAQUE (id_tipo_empaque, nombre) VALUES
(1, 'Caja de cartón'),
(2, 'Bolsa biodegradable'),
(3, 'Contenedor hermético'),
(4, 'Jaba plástica');
GO

-- 26. ESTADO_EXCEDENTE
INSERT INTO ESTADO_EXCEDENTE (id_estado_excedente, nombre) VALUES
(1, 'Disponible'),
(2, 'Asignado'),
(3, 'Entregado'),
(4, 'Vencido');
GO

-- 27. EXCEDENTE
INSERT INTO EXCEDENTE (id_excedente, id_comercio, id_categoria_alimento, id_unidad_medida, id_estado_alimento, id_tipo_empaque, id_estado_excedente, nombre_producto, descripcion, cantidad, peso_estimado_kg, fecha_publicacion, fecha_vencimiento) VALUES
(1, 1, 3, 2, 4, 1, 3, 'Yogurt natural bebible 1L', 'Lote con fecha corta de vencimiento en perfecto estado', 4.00, 50.00, '2026-11-28T07:30:00', '2026-12-03T23:59:00'),
(2, 2, 1, 3, 1, 2, 2, 'Pan francés y ciabatta del día', 'Producción excedente del turno mañana', 6.00, 30.00, '2026-12-01T11:00:00', '2026-12-02T20:00:00'),
(3, 3, 4, 4, 4, 3, 2, 'Menú criollo sellado al vacío', 'Arroz con pollo y papa a la huancaína en bandejas', 10.00, 35.00, '2026-12-01T14:30:00', '2026-12-02T18:00:00'),
(4, 1, 2, 2, 3, 4, 1, 'Plátanos de seda y manzanas', 'Fruta madura apta para consumo inmediato', 3.00, 37.50, '2026-12-02T08:00:00', '2026-12-05T18:00:00');
GO

-- 28. VENTANA_RECOJO
INSERT INTO VENTANA_RECOJO (id_ventana_recojo, id_excedente, fecha, hora_inicio, hora_fin) VALUES
(1, 1, '2026-11-28', '09:00:00', '12:00:00'),
(2, 2, '2026-12-01', '12:00:00', '15:00:00'),
(3, 3, '2026-12-01', '15:30:00', '17:30:00'),
(4, 4, '2026-12-02', '10:00:00', '14:00:00');
GO

-- 29. EXCEDENTE_FOTO
INSERT INTO EXCEDENTE_FOTO (id_excedente_foto, id_excedente, url_foto, fecha_registro) VALUES
(1, 1, 'https://storage.realimenta.pe/excedentes/exc1_yogurt_01.jpg', '2026-11-28T07:32:00'),
(2, 1, 'https://storage.realimenta.pe/excedentes/exc1_lote_02.jpg', '2026-11-28T07:33:00'),
(3, 2, 'https://storage.realimenta.pe/excedentes/exc2_pan_01.jpg', '2026-12-01T11:02:00'),
(4, 3, 'https://storage.realimenta.pe/excedentes/exc3_menu_01.jpg', '2026-12-01T14:35:00'),
(5, 4, 'https://storage.realimenta.pe/excedentes/exc4_fruta_01.jpg', '2026-12-02T08:05:00');
GO

-- 30. PREDICCION_EXCEDENTE
INSERT INTO PREDICCION_EXCEDENTE (id_prediccion_excedente, id_comercio, id_categoria_alimento, fecha_prediccion, cantidad_estimada, nivel_confianza) VALUES
(1, 1, 3, '2026-12-05', 45.00, 88.50),
(2, 1, 2, '2026-12-05', 60.00, 91.20),
(3, 2, 1, '2026-12-04', 28.00, 84.00),
(4, 3, 4, '2026-12-04', 32.50, 79.75);
GO

-- 31. CANDIDATO_ASIGNACION
INSERT INTO CANDIDATO_ASIGNACION (id_candidato_asignacion, id_excedente, id_organizacion_receptora, puntaje_matching, distancia_km, posicion_ranking, fecha_calculo) VALUES
(1, 1, 1, 95.40, 3.20, 1, '2026-11-28T07:35:00'),
(2, 1, 3, 89.10, 4.10, 2, '2026-11-28T07:35:00'),
(3, 2, 2, 92.00, 11.50, 1, '2026-12-01T11:05:00'),
(4, 2, 1, 86.50, 5.40, 2, '2026-12-01T11:05:00'),
(5, 3, 3, 94.80, 1.80, 1, '2026-12-01T14:38:00'),
(6, 3, 1, 90.20, 4.30, 2, '2026-12-01T14:38:00');
GO

-- 32. ESTADO_ASIGNACION
INSERT INTO ESTADO_ASIGNACION (id_estado_asignacion, nombre) VALUES
(1, 'Pendiente'),
(2, 'Confirmada'),
(3, 'En Ruta'),
(4, 'Entregada'),
(5, 'Cancelada');
GO

-- 33. ASIGNACION
INSERT INTO ASIGNACION (id_asignacion, id_excedente, id_organizacion_receptora, id_coordinador_logistico, id_estado_asignacion, es_activa, fecha_asignacion) VALUES
(1, 1, 1, 1, 4, 0, '2026-11-28T07:40:00'),
(2, 2, 2, 2, 3, 1, '2026-12-01T11:10:00'),
(3, 3, 3, 3, 5, 0, '2026-12-01T14:40:00'),
(4, 3, 1, 1, 2, 1, '2026-12-01T15:05:00');
GO

-- 34. HISTORIAL_ESTADO_ASIGNACION
INSERT INTO HISTORIAL_ESTADO_ASIGNACION (id_historial_estado_asignacion, id_asignacion, id_estado_anterior, id_estado_nuevo, fecha_cambio, usuario_bd) VALUES
(1, 1, 1, 2, '2026-11-28T07:45:00', 'dbo'),
(2, 1, 2, 3, '2026-11-28T09:15:00', 'dbo'),
(3, 1, 3, 4, '2026-11-28T10:05:00', 'dbo'),
(4, 2, 1, 2, '2026-12-01T11:20:00', 'dbo'),
(5, 2, 2, 3, '2026-12-01T12:30:00', 'dbo'),
(6, 3, 1, 5, '2026-12-01T15:00:00', 'dbo');
GO

-- 35. RECOJO
INSERT INTO RECOJO (id_recojo, id_asignacion, id_vehiculo, fecha_hora_recojo, fecha_hora_entrega) VALUES
(1, 1, 1, '2026-11-28T09:15:00', '2026-11-28T10:05:00'),
(2, 2, 2, '2026-12-01T12:30:00', NULL),
(3, 4, 1, NULL, NULL);
GO

-- 36. RUTA_ASIGNADA
INSERT INTO RUTA_ASIGNADA (id_ruta_asignada, id_recojo, distancia_km, tiempo_estimado_min) VALUES
(1, 1, 3.45, 18),
(2, 2, 12.10, 42),
(3, 3, 4.50, 22);
GO

-- 37. EVIDENCIA_ENTREGA
INSERT INTO EVIDENCIA_ENTREGA (id_evidencia_entrega, id_recojo, url_foto, nombre_receptor, fecha_registro) VALUES
(1, 1, 'https://storage.realimenta.pe/entregas/rec1_carga.jpg', 'María Huamán', '2026-11-28T10:06:00'),
(2, 1, 'https://storage.realimenta.pe/entregas/rec1_acta_firmada.jpg', 'María Huamán', '2026-11-28T10:07:00');
GO

-- 38. TIPO_INCIDENCIA
INSERT INTO TIPO_INCIDENCIA (id_tipo_incidencia, nombre) VALUES
(1, 'Tráfico severo'),
(2, 'Demora en punto de recojo'),
(3, 'Diferencia en peso declarado'),
(4, 'Vehículo averiado');
GO

-- 39. INCIDENCIA
INSERT INTO INCIDENCIA (id_incidencia, id_asignacion, id_tipo_incidencia, id_usuario_reporta, descripcion, fecha_reporte) VALUES
(1, 2, 1, 9, 'Congestión vehicular en Av. Venezuela retrasa llegada por 15 minutos', '2026-12-01T13:05:00'),
(2, 3, 4, 10, 'Falla eléctrica en motocarga antes de iniciar el recojo', '2026-12-01T14:55:00');
GO

-- 40. MOTIVO_CANCELACION
INSERT INTO MOTIVO_CANCELACION (id_motivo_cancelacion, nombre) VALUES
(1, 'Falla mecánica del vehículo'),
(2, 'Comercio sin stock disponible'),
(3, 'Organización fuera de horario'),
(4, 'Condiciones climáticas adversas');
GO

-- 41. HISTORIAL_CANCELACION
INSERT INTO HISTORIAL_CANCELACION (id_historial_cancelacion, id_asignacion, id_usuario_registra, id_motivo_cancelacion, id_asignacion_reemplazo, fecha_evento) VALUES
(1, 3, 10, 1, 4, '2026-12-01T15:00:00');
GO

-- 42. CRITERIO_EVALUACION
INSERT INTO CRITERIO_EVALUACION (id_criterio_evaluacion, nombre) VALUES
(1, 'Puntualidad'),
(2, 'Estado y calidad del alimento'),
(3, 'Trato y comunicación'),
(4, 'Cumplimiento de protocolos');
GO

-- 43. EVALUACION_CUMPLIMIENTO
INSERT INTO EVALUACION_CUMPLIMIENTO (id_evaluacion_cumplimiento, id_asignacion, id_usuario_evaluador, id_usuario_evaluado, comentario, fecha_evaluacion) VALUES
(1, 1, 5, 2, 'Productos en excelente estado y bien embalados', '2026-11-28T11:00:00'),
(2, 1, 5, 8, 'Coordinador muy puntual y respetuoso en la descarga', '2026-11-28T11:05:00');
GO

-- 44. DETALLE_EVALUACION
INSERT INTO DETALLE_EVALUACION (id_evaluacion_cumplimiento, id_criterio_evaluacion, puntaje) VALUES
(1, 1, 5),
(1, 2, 5),
(1, 3, 4),
(2, 1, 5),
(2, 3, 5),
(2, 4, 5);
GO

USE ReAlimenta;
SELECT COUNT(*) AS total_tablas FROM INFORMATION_SCHEMA.TABLES WHERE TABLE_TYPE = 'BASE TABLE';
SELECT COUNT(*) AS asignaciones FROM ASIGNACION;



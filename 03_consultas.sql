USE ReAlimenta;
GO

-- Consulta 1
CREATE OR ALTER PROCEDURE dbo.sp_reporte_kg_por_comercio
    @fecha_inicio DATE,
    @fecha_fin    DATE,
    @kg_minimo    DECIMAL(10,2) = 0
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        IF @fecha_inicio > @fecha_fin
            THROW 50001, 'La fecha de inicio no puede ser mayor que la fecha de fin.', 1;
        IF @kg_minimo < 0
            THROW 50002, 'El mínimo de kilos no puede ser negativo.', 1;

        SELECT c.id_comercio,
               c.nombre_comercial,
               COUNT(x.id_excedente)                          AS excedentes_publicados,
               SUM(x.peso_estimado_kg)                        AS kg_publicados,
               SUM(x.peso_estimado_kg * x.entregado)          AS kg_entregados,
               CAST(100.0 * SUM(x.peso_estimado_kg * x.entregado)
                    / SUM(x.peso_estimado_kg) AS DECIMAL(5,2)) AS porcentaje_entregado
        FROM COMERCIO c
        INNER JOIN (
            SELECT e.id_excedente, e.id_comercio, e.peso_estimado_kg,
                   CASE WHEN EXISTS (SELECT 1
                                     FROM ASIGNACION a
                                     INNER JOIN ESTADO_ASIGNACION ea
                                         ON ea.id_estado_asignacion = a.id_estado_asignacion
                                     WHERE a.id_excedente = e.id_excedente
                                       AND ea.nombre = 'Entregada')
                        THEN 1 ELSE 0 END AS entregado
            FROM EXCEDENTE e
            WHERE e.fecha_publicacion >= @fecha_inicio
              AND e.fecha_publicacion <  DATEADD(DAY, 1, @fecha_fin)
        ) AS x ON x.id_comercio = c.id_comercio
        GROUP BY c.id_comercio, c.nombre_comercial
        HAVING SUM(x.peso_estimado_kg) >= @kg_minimo
        ORDER BY kg_publicados DESC;
    END TRY
    BEGIN CATCH
        SELECT ERROR_NUMBER() AS numero_error, ERROR_MESSAGE() AS mensaje_error;
    END CATCH
END;
GO

-- Prueba
EXEC dbo.sp_reporte_kg_por_comercio '2026-11-01', '2026-12-31', 0;

-- Prueba del manejo de errores
EXEC dbo.sp_reporte_kg_por_comercio '2026-12-31', '2026-11-01', 0;
GO
-- Fin

-- Consulta 2

CREATE OR ALTER TRIGGER dbo.TRG_ASIGNACION_HistorialEstado
ON dbo.ASIGNACION
AFTER UPDATE
AS
BEGIN
    SET NOCOUNT ON;
    IF UPDATE(id_estado_asignacion)
    BEGIN
        -- La tabla no usa IDENTITY: se calcula el siguiente id del historial
        DECLARE @ultimo_id INT;
        SELECT @ultimo_id = ISNULL(MAX(id_historial_estado_asignacion), 0)
        FROM HISTORIAL_ESTADO_ASIGNACION;

        INSERT INTO HISTORIAL_ESTADO_ASIGNACION
            (id_historial_estado_asignacion, id_asignacion, id_estado_anterior,
             id_estado_nuevo, fecha_cambio, usuario_bd)
        SELECT @ultimo_id + ROW_NUMBER() OVER (ORDER BY i.id_asignacion),
               i.id_asignacion,
               d.id_estado_asignacion,
               i.id_estado_asignacion,
               GETDATE(),
               SUSER_SNAME()
        FROM inserted i
        INNER JOIN deleted d ON d.id_asignacion = i.id_asignacion
        WHERE i.id_estado_asignacion <> d.id_estado_asignacion;
    END
END;
GO
-- Prueba (dentro de una transacción que se revierte para no alterar los datos)
BEGIN TRANSACTION;
    UPDATE ASIGNACION SET id_estado_asignacion = 4 WHERE id_asignacion = 2;  -- En Ruta -> Entregada
    SELECT h.id_historial_estado_asignacion, h.id_asignacion,
           ea.nombre AS estado_anterior, en.nombre AS estado_nuevo,
           h.fecha_cambio, h.usuario_bd
    FROM HISTORIAL_ESTADO_ASIGNACION h
    INNER JOIN ESTADO_ASIGNACION ea ON ea.id_estado_asignacion = h.id_estado_anterior
    INNER JOIN ESTADO_ASIGNACION en ON en.id_estado_asignacion = h.id_estado_nuevo
    WHERE h.id_asignacion = 2
    ORDER BY h.fecha_cambio;
ROLLBACK TRANSACTION;
GO

-- Fin

-- Consulta 3
CREATE OR ALTER PROCEDURE dbo.sp_organizaciones_aptas_para_excedente
    @id_excedente INT
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        IF NOT EXISTS (SELECT 1 FROM EXCEDENTE WHERE id_excedente = @id_excedente)
            THROW 50003, 'El excedente indicado no existe.', 1;

        SELECT o.id_organizacion_receptora,
               o.nombre,
               o.capacidad_almacenamiento_kg,
               CASE o.tiene_refrigeracion WHEN 1 THEN 'Sí' ELSE 'No' END AS tiene_refrigeracion,
               o.personas_atendidas,
               (SELECT COUNT(*)
                FROM ASIGNACION a
                WHERE a.id_organizacion_receptora = o.id_organizacion_receptora) AS asignaciones_previas
        FROM ORGANIZACION_RECEPTORA o
        WHERE o.id_organizacion_receptora IN (
                  SELECT oc.id_organizacion_receptora
                  FROM ORGANIZACION_CATEGORIA oc
                  WHERE oc.id_categoria_alimento = (SELECT e.id_categoria_alimento
                                                    FROM EXCEDENTE e
                                                    WHERE e.id_excedente = @id_excedente))
          AND o.capacidad_almacenamiento_kg >= (SELECT e.peso_estimado_kg
                                                FROM EXCEDENTE e
                                                WHERE e.id_excedente = @id_excedente)
          AND (o.tiene_refrigeracion = 1
               OR (SELECT ca.requiere_refrigeracion
                   FROM EXCEDENTE e
                   INNER JOIN CATEGORIA_ALIMENTO ca
                       ON ca.id_categoria_alimento = e.id_categoria_alimento
                   WHERE e.id_excedente = @id_excedente) = 0)
        ORDER BY o.personas_atendidas DESC;
    END TRY
    BEGIN CATCH
        SELECT ERROR_NUMBER() AS numero_error, ERROR_MESSAGE() AS mensaje_error;
    END CATCH
END;
GO
-- Prueba: excedente 1 (lácteos, requieren refrigeración)
EXEC dbo.sp_organizaciones_aptas_para_excedente 1;
-- Prueba del manejo de errores
EXEC dbo.sp_organizaciones_aptas_para_excedente 999;
GO
--Fin

-- Consulta 4
CREATE OR ALTER TRIGGER dbo.TRG_RECOJO_ValidarVehiculo
ON dbo.RECOJO
AFTER INSERT, UPDATE
AS
BEGIN
    SET NOCOUNT ON;
    IF EXISTS (
        SELECT 1
        FROM inserted i
        INNER JOIN VEHICULO v            ON v.id_vehiculo = i.id_vehiculo
        INNER JOIN ASIGNACION a          ON a.id_asignacion = i.id_asignacion
        INNER JOIN EXCEDENTE e           ON e.id_excedente = a.id_excedente
        INNER JOIN CATEGORIA_ALIMENTO ca ON ca.id_categoria_alimento = e.id_categoria_alimento
        WHERE v.capacidad_carga_kg < e.peso_estimado_kg
           OR (ca.requiere_refrigeracion = 1 AND v.tiene_refrigeracion = 0)
    )
    BEGIN
        RAISERROR ('No se puede registrar el recojo. El vehículo no tiene capacidad suficiente o no cuenta con refrigeración para este alimento.', 16, 1);
        ROLLBACK TRANSACTION;
        RETURN;
    END
END;
GO
-- Prueba: la asignación 3 es comida preparada (requiere refrigeración)
-- y el vehículo 3 (motocarga) no tiene refrigeración: el trigger lo impide.
BEGIN TRY
    INSERT INTO RECOJO (id_recojo, id_asignacion, id_vehiculo, fecha_hora_recojo, fecha_hora_entrega)
    VALUES (4, 3, 3, NULL, NULL);
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
    SELECT ERROR_NUMBER() AS numero_error, ERROR_MESSAGE() AS mensaje_error;
END CATCH;
GO

-- Fin


-- Consulta 5

CREATE OR ALTER PROCEDURE dbo.sp_reporte_desempeno_coordinadores
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @reporte TABLE (
        coordinador     VARCHAR(120),
        asignaciones    INT,
        entregadas      INT,
        canceladas      INT,
        incidencias     INT,
        tasa_entrega    DECIMAL(5,2),
        clasificacion   VARCHAR(20)
    );
    DECLARE @id INT, @nombre VARCHAR(120), @total INT, @entregadas INT,
            @canceladas INT, @incidencias INT, @tasa DECIMAL(5,2), @clasificacion VARCHAR(20);

    BEGIN TRY
        DECLARE cur_coordinadores CURSOR LOCAL FAST_FORWARD FOR
            SELECT id_coordinador_logistico, nombres + ' ' + apellidos
            FROM COORDINADOR_LOGISTICO
            ORDER BY id_coordinador_logistico;

        OPEN cur_coordinadores;
        FETCH NEXT FROM cur_coordinadores INTO @id, @nombre;

        WHILE @@FETCH_STATUS = 0
        BEGIN
            SELECT @total      = COUNT(*),
                   @entregadas = SUM(CASE WHEN ea.nombre = 'Entregada' THEN 1 ELSE 0 END),
                   @canceladas = SUM(CASE WHEN ea.nombre = 'Cancelada' THEN 1 ELSE 0 END)
            FROM ASIGNACION a
            INNER JOIN ESTADO_ASIGNACION ea ON ea.id_estado_asignacion = a.id_estado_asignacion
            WHERE a.id_coordinador_logistico = @id;

            SELECT @incidencias = COUNT(*)
            FROM INCIDENCIA i
            INNER JOIN ASIGNACION a ON a.id_asignacion = i.id_asignacion
            WHERE a.id_coordinador_logistico = @id;

            SET @entregadas = ISNULL(@entregadas, 0);
            SET @canceladas = ISNULL(@canceladas, 0);

            IF @total = 0
            BEGIN
                SET @tasa = NULL;
                SET @clasificacion = 'Sin actividad';
            END
            ELSE IF @entregadas + @canceladas = 0
            BEGIN
                SET @tasa = NULL;
                SET @clasificacion = 'En proceso';
            END
            ELSE
            BEGIN
                SET @tasa = 100.0 * @entregadas / (@entregadas + @canceladas);
                IF @tasa >= 80
                    SET @clasificacion = 'Excelente';
                ELSE IF @tasa >= 50
                    SET @clasificacion = 'Regular';
                ELSE
                    SET @clasificacion = 'Por mejorar';
            END

            INSERT INTO @reporte
            VALUES (@nombre, @total, @entregadas, @canceladas, @incidencias, @tasa, @clasificacion);

            FETCH NEXT FROM cur_coordinadores INTO @id, @nombre;
        END

        CLOSE cur_coordinadores;
        DEALLOCATE cur_coordinadores;

        SELECT * FROM @reporte ORDER BY tasa_entrega DESC;
    END TRY
    BEGIN CATCH
        IF CURSOR_STATUS('local', 'cur_coordinadores') >= 0
        BEGIN
            CLOSE cur_coordinadores;
            DEALLOCATE cur_coordinadores;
        END
        SELECT ERROR_NUMBER() AS numero_error, ERROR_MESSAGE() AS mensaje_error;
    END CATCH
END;
GO

-- Prueba
EXEC dbo.sp_reporte_desempeno_coordinadores;
GO

-- Fin

-- Consulta 6 

CREATE OR ALTER PROCEDURE dbo.sp_registrar_asignacion
    @id_excedente              INT,
    @id_organizacion_receptora INT,
    @id_coordinador_logistico  INT = NULL
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @id_asignacion INT;
    BEGIN TRY
        IF NOT EXISTS (SELECT 1
                       FROM EXCEDENTE e
                       INNER JOIN ESTADO_EXCEDENTE ee ON ee.id_estado_excedente = e.id_estado_excedente
                       WHERE e.id_excedente = @id_excedente AND ee.nombre = 'Disponible')
            THROW 50020, 'El excedente no existe o ya no está disponible.', 1;

        IF EXISTS (SELECT 1 FROM ASIGNACION WHERE id_excedente = @id_excedente AND es_activa = 1)
            THROW 50021, 'El excedente ya tiene una asignación activa.', 1;

        IF NOT EXISTS (SELECT 1
                       FROM ORGANIZACION_CATEGORIA oc
                       INNER JOIN EXCEDENTE e ON e.id_categoria_alimento = oc.id_categoria_alimento
                       WHERE e.id_excedente = @id_excedente
                         AND oc.id_organizacion_receptora = @id_organizacion_receptora)
            THROW 50022, 'La organización no acepta la categoría de este alimento.', 1;

        BEGIN TRANSACTION;
            SELECT @id_asignacion = ISNULL(MAX(id_asignacion), 0) + 1 FROM ASIGNACION;

            INSERT INTO ASIGNACION (id_asignacion, id_excedente, id_organizacion_receptora,
                                    id_coordinador_logistico, id_estado_asignacion, es_activa, fecha_asignacion)
            VALUES (@id_asignacion, @id_excedente, @id_organizacion_receptora,
                    @id_coordinador_logistico,
                    (SELECT id_estado_asignacion FROM ESTADO_ASIGNACION WHERE nombre = 'Pendiente'),
                    1, GETDATE());

            UPDATE EXCEDENTE
            SET id_estado_excedente = (SELECT id_estado_excedente FROM ESTADO_EXCEDENTE WHERE nombre = 'Asignado')
            WHERE id_excedente = @id_excedente;
        COMMIT TRANSACTION;

        SELECT 'Asignación registrada correctamente' AS resultado, @id_asignacion AS id_asignacion;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        SELECT ERROR_NUMBER() AS numero_error, ERROR_MESSAGE() AS mensaje_error;
    END CATCH
END;
GO
-- Pruebas 
EXEC dbo.sp_registrar_asignacion 4, 1, 1;   
EXEC dbo.sp_registrar_asignacion 4, 1, 1;   
EXEC dbo.sp_registrar_asignacion 1, 2, 2;   
GO
-- Restaurar los datos originales después de la prueba
DELETE FROM ASIGNACION WHERE id_asignacion = 5;
UPDATE EXCEDENTE SET id_estado_excedente = 1 WHERE id_excedente = 4;
GO

-- Consulta 7

SET STATISTICS IO ON;
GO
-- Paso 1: consulta sin índice (se espera Clustered Index Scan sobre EXCEDENTE)
SELECT e.id_excedente, e.nombre_producto, e.peso_estimado_kg, e.fecha_vencimiento
FROM EXCEDENTE e
WHERE e.id_estado_excedente = 2
  AND e.fecha_vencimiento >= '2026-12-01'
ORDER BY e.fecha_vencimiento;
GO
-- Paso 2: índice compuesto sobre las columnas del filtro y del orden
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'IX_EXCEDENTE_estado_vencimiento')
    CREATE NONCLUSTERED INDEX IX_EXCEDENTE_estado_vencimiento
    ON dbo.EXCEDENTE (id_estado_excedente, fecha_vencimiento)
    INCLUDE (nombre_producto, peso_estimado_kg);
GO
-- Paso 3: misma consulta con índice (se espera Index Seek, sin operador Sort)
SELECT e.id_excedente, e.nombre_producto, e.peso_estimado_kg, e.fecha_vencimiento
FROM EXCEDENTE e
WHERE e.id_estado_excedente = 2
  AND e.fecha_vencimiento >= '2026-12-01'
ORDER BY e.fecha_vencimiento;
GO
SET STATISTICS IO OFF;
GO

-- Fin

-- Consulta 8

CREATE OR ALTER PROCEDURE dbo.sp_incidencias_frecuentes
    @minimo INT = 1
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        IF @minimo < 1
            THROW 50030, 'El mínimo de incidencias debe ser mayor o igual a 1.', 1;

        SELECT ti.nombre                                         AS tipo_incidencia,
               COUNT(i.id_incidencia)                            AS cantidad,
               COUNT(DISTINCT i.id_asignacion)                   AS asignaciones_afectadas,
               MAX(i.fecha_reporte)                              AS ultimo_reporte
        FROM TIPO_INCIDENCIA ti
        INNER JOIN INCIDENCIA i ON i.id_tipo_incidencia = ti.id_tipo_incidencia
        GROUP BY ti.id_tipo_incidencia, ti.nombre
        HAVING COUNT(i.id_incidencia) >= @minimo
        ORDER BY cantidad DESC, ultimo_reporte DESC;
    END TRY
    BEGIN CATCH
        SELECT ERROR_NUMBER() AS numero_error, ERROR_MESSAGE() AS mensaje_error;
    END CATCH
END;
GO
-- Prueba
EXEC dbo.sp_incidencias_frecuentes 1;
-- Prueba del manejo de errores
EXEC dbo.sp_incidencias_frecuentes 0;
GO

-- Consulta 9

CREATE OR ALTER PROCEDURE dbo.sp_organizaciones_sobre_promedio
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        SELECT o.id_organizacion_receptora,
               o.nombre,
               COUNT(a.id_asignacion)  AS asignaciones,
               SUM(e.peso_estimado_kg) AS kg_asignados
        FROM ORGANIZACION_RECEPTORA o
        INNER JOIN ASIGNACION a          ON a.id_organizacion_receptora = o.id_organizacion_receptora
        INNER JOIN EXCEDENTE e           ON e.id_excedente = a.id_excedente
        INNER JOIN ESTADO_ASIGNACION ea  ON ea.id_estado_asignacion = a.id_estado_asignacion
        WHERE ea.nombre <> 'Cancelada'
        GROUP BY o.id_organizacion_receptora, o.nombre
        HAVING SUM(e.peso_estimado_kg) > (
            SELECT AVG(t.kg)
            FROM (SELECT SUM(e2.peso_estimado_kg) AS kg
                  FROM ASIGNACION a2
                  INNER JOIN EXCEDENTE e2          ON e2.id_excedente = a2.id_excedente
                  INNER JOIN ESTADO_ASIGNACION ea2 ON ea2.id_estado_asignacion = a2.id_estado_asignacion
                  WHERE ea2.nombre <> 'Cancelada'
                  GROUP BY a2.id_organizacion_receptora) AS t
        )
        ORDER BY kg_asignados DESC;
    END TRY
    BEGIN CATCH
        SELECT ERROR_NUMBER() AS numero_error, ERROR_MESSAGE() AS mensaje_error;
    END CATCH
END;
GO
-- Prueba
EXEC dbo.sp_organizaciones_sobre_promedio;
GO

-- Consulta 10

CREATE OR ALTER PROCEDURE dbo.sp_prediccion_vs_real
    @fecha_inicio DATE,
    @fecha_fin    DATE
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        IF @fecha_inicio > @fecha_fin
            THROW 50040, 'La fecha de inicio no puede ser mayor que la fecha de fin.', 1;

        SELECT c.nombre_comercial,
               ca.nombre                                        AS categoria,
               p.kg_estimados,
               ISNULL(r.kg_reales, 0)                           AS kg_reales,
               ISNULL(r.kg_reales, 0) - p.kg_estimados          AS diferencia_kg,
               CAST(100.0 * ABS(ISNULL(r.kg_reales, 0) - p.kg_estimados)
                    / NULLIF(p.kg_estimados, 0) AS DECIMAL(6,2)) AS error_porcentual
        FROM (SELECT id_comercio, id_categoria_alimento, SUM(cantidad_estimada) AS kg_estimados
              FROM PREDICCION_EXCEDENTE
              WHERE fecha_prediccion BETWEEN @fecha_inicio AND @fecha_fin
              GROUP BY id_comercio, id_categoria_alimento) AS p
        LEFT JOIN (SELECT id_comercio, id_categoria_alimento, SUM(peso_estimado_kg) AS kg_reales
                   FROM EXCEDENTE
                   WHERE fecha_publicacion >= @fecha_inicio
                     AND fecha_publicacion <  DATEADD(DAY, 1, @fecha_fin)
                   GROUP BY id_comercio, id_categoria_alimento) AS r
            ON r.id_comercio = p.id_comercio
           AND r.id_categoria_alimento = p.id_categoria_alimento
        INNER JOIN COMERCIO c            ON c.id_comercio = p.id_comercio
        INNER JOIN CATEGORIA_ALIMENTO ca ON ca.id_categoria_alimento = p.id_categoria_alimento
        ORDER BY error_porcentual;
    END TRY
    BEGIN CATCH
        SELECT ERROR_NUMBER() AS numero_error, ERROR_MESSAGE() AS mensaje_error;
    END CATCH
END;
GO
-- Prueba
EXEC dbo.sp_prediccion_vs_real '2026-11-28', '2026-12-05';
GO
-- ahora con datos mal puestos para ver el error (2)
EXEC dbo.sp_prediccion_vs_real '2026-12-05', '2026-11-28';
GO


-- Consulta 11

CREATE OR ALTER PROCEDURE dbo.sp_usuarios_contactos_por_rol
    @minimo_usuarios INT = 1
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        IF @minimo_usuarios IS NULL OR @minimo_usuarios < 0
            THROW 50101, 'El mínimo de usuarios no puede ser negativo.', 1;

        ;WITH usuarios_contacto AS (
            SELECT u.id_usuario, u.id_rol, u.es_activo,
                   CASE WHEN EXISTS (
                       SELECT 1
                       FROM dbo.TELEFONO_USUARIO t
                       WHERE t.id_usuario = u.id_usuario AND t.es_principal = 1
                   ) THEN 1 ELSE 0 END AS tiene_telefono_principal
            FROM dbo.USUARIO u
        )
        SELECT r.id_rol,
               r.nombre AS rol,
               COUNT(u.id_usuario) AS usuarios_registrados,
               SUM(CASE WHEN u.es_activo = 1 THEN 1 ELSE 0 END) AS usuarios_activos,
               SUM(CASE WHEN u.tiene_telefono_principal = 1 THEN 1 ELSE 0 END) AS usuarios_con_telefono_principal,
               SUM(CASE WHEN u.id_usuario IS NOT NULL AND u.tiene_telefono_principal = 0
                        THEN 1 ELSE 0 END) AS usuarios_sin_telefono_principal
        FROM dbo.ROL r
        LEFT JOIN usuarios_contacto u ON u.id_rol = r.id_rol
        GROUP BY r.id_rol, r.nombre
        HAVING COUNT(u.id_usuario) >= @minimo_usuarios
        ORDER BY usuarios_registrados DESC, r.nombre;
    END TRY
    BEGIN CATCH
        SELECT ERROR_NUMBER() AS numero_error, ERROR_MESSAGE() AS mensaje_error;
    END CATCH
END;
GO
-- probamos que funcione (1)
EXEC dbo.sp_usuarios_contactos_por_rol 1;
-- ahora con datos mal puestos para ver el error (2)
EXEC dbo.sp_usuarios_contactos_por_rol -1;
GO

-- Consulta 12

CREATE OR ALTER PROCEDURE dbo.sp_cancelaciones_y_reasignaciones
    @fecha_inicio DATE,
    @fecha_fin DATE
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        IF @fecha_inicio IS NULL OR @fecha_fin IS NULL OR @fecha_inicio > @fecha_fin
            THROW 50103, 'Indique un rango de fechas válido.', 1;

        SELECT h.id_historial_cancelacion,
               h.id_asignacion AS asignacion_cancelada,
               e.nombre_producto,
               o.nombre AS organizacion_original,
               m.nombre AS motivo,
               h.fecha_evento,
               h.id_asignacion_reemplazo,
               o2.nombre AS organizacion_reemplazo,
               estado_reemplazo.nombre AS estado_reemplazo,
               CASE WHEN h.id_asignacion_reemplazo IS NULL
                    THEN 'Sin reemplazo registrado' ELSE 'Con reemplazo registrado' END AS seguimiento
        FROM dbo.HISTORIAL_CANCELACION h
        INNER JOIN dbo.MOTIVO_CANCELACION m ON m.id_motivo_cancelacion = h.id_motivo_cancelacion
        INNER JOIN dbo.ASIGNACION a ON a.id_asignacion = h.id_asignacion
        INNER JOIN dbo.EXCEDENTE e ON e.id_excedente = a.id_excedente
        INNER JOIN dbo.ORGANIZACION_RECEPTORA o ON o.id_organizacion_receptora = a.id_organizacion_receptora
        LEFT JOIN dbo.ASIGNACION a2 ON a2.id_asignacion = h.id_asignacion_reemplazo
        LEFT JOIN dbo.ORGANIZACION_RECEPTORA o2 ON o2.id_organizacion_receptora = a2.id_organizacion_receptora
        LEFT JOIN dbo.ESTADO_ASIGNACION estado_reemplazo ON estado_reemplazo.id_estado_asignacion = a2.id_estado_asignacion
        WHERE h.fecha_evento >= @fecha_inicio
          AND h.fecha_evento < DATEADD(DAY, 1, @fecha_fin)
        ORDER BY h.fecha_evento, h.id_historial_cancelacion;
    END TRY
    BEGIN CATCH
        SELECT ERROR_NUMBER() AS numero_error, ERROR_MESSAGE() AS mensaje_error;
    END CATCH
END;
GO
-- probamos que funcione (1)
EXEC dbo.sp_cancelaciones_y_reasignaciones '2026-11-01', '2026-12-31';
-- ahora con datos mal puestos para ver el error (2)
EXEC dbo.sp_cancelaciones_y_reasignaciones '2026-12-31', '2026-11-01';
GO

--Consulta 13

CREATE OR ALTER PROCEDURE dbo.sp_ranking_candidatos_excedente
    @id_excedente INT,
    @maximo INT = 5
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        IF @id_excedente IS NULL OR NOT EXISTS (
            SELECT 1 FROM dbo.EXCEDENTE WHERE id_excedente = @id_excedente)
            THROW 50104, 'El excedente indicado no existe.', 1;
        IF @maximo IS NULL OR @maximo < 1
            THROW 50105, 'El número máximo de candidatos debe ser positivo.', 1;

        ;WITH ranking AS (
            SELECT e.nombre_producto,
                   o.nombre AS organizacion,
                   c.puntaje_matching,
                   c.distancia_km,
                   c.posicion_ranking AS posicion_guardada,
                   c.fecha_calculo,
                   ROW_NUMBER() OVER (ORDER BY c.posicion_ranking, c.id_candidato_asignacion) AS orden_mostrado
            FROM dbo.CANDIDATO_ASIGNACION c
            INNER JOIN dbo.EXCEDENTE e ON e.id_excedente = c.id_excedente
            INNER JOIN dbo.ORGANIZACION_RECEPTORA o ON o.id_organizacion_receptora = c.id_organizacion_receptora
            WHERE c.id_excedente = @id_excedente
        )
        SELECT orden_mostrado, nombre_producto, organizacion, puntaje_matching,
               distancia_km, posicion_guardada, fecha_calculo
        FROM ranking
        WHERE orden_mostrado <= @maximo
        ORDER BY orden_mostrado;
    END TRY
    BEGIN CATCH
        SELECT ERROR_NUMBER() AS numero_error, ERROR_MESSAGE() AS mensaje_error;
    END CATCH
END;
GO
-- probamos que funcione (1)
EXEC dbo.sp_ranking_candidatos_excedente 1, 5;
-- ahora con datos mal puestos para ver el error (2)
EXEC dbo.sp_ranking_candidatos_excedente 999, 5;
GO

-- Consulta 14

CREATE OR ALTER PROCEDURE dbo.sp_reporte_criterios_evaluacion
    @minimo_calificaciones INT = 1
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        IF @minimo_calificaciones IS NULL OR @minimo_calificaciones < 1
            THROW 50106, 'El mínimo de calificaciones debe ser al menos uno.', 1;

        SELECT c.id_criterio_evaluacion,
               c.nombre AS criterio,
               COUNT(*) AS cantidad_calificaciones,
               CAST(AVG(CAST(d.puntaje AS DECIMAL(10,2))) AS DECIMAL(10,2)) AS puntaje_promedio,
               MIN(d.puntaje) AS puntaje_minimo,
               MAX(d.puntaje) AS puntaje_maximo
        FROM dbo.DETALLE_EVALUACION d
        INNER JOIN dbo.CRITERIO_EVALUACION c ON c.id_criterio_evaluacion = d.id_criterio_evaluacion
        GROUP BY c.id_criterio_evaluacion, c.nombre
        HAVING COUNT(*) >= @minimo_calificaciones
        ORDER BY puntaje_promedio ASC, c.nombre;
    END TRY
    BEGIN CATCH
        SELECT ERROR_NUMBER() AS numero_error, ERROR_MESSAGE() AS mensaje_error;
    END CATCH
END;
GO
-- probamos que funcione (1)
EXEC dbo.sp_reporte_criterios_evaluacion 1;
-- ahora con datos mal puestos para ver el error (2)
EXEC dbo.sp_reporte_criterios_evaluacion 0;
GO

-- Consulta 15

CREATE OR ALTER PROCEDURE dbo.sp_excedentes_proximos_a_vencer
    @fecha_referencia DATETIME,
    @horas INT = 48
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        IF @fecha_referencia IS NULL OR @horas IS NULL OR @horas < 1 OR @horas > 720
            THROW 50107, 'Indique una fecha y una ventana de 1 a 720 horas.', 1;

        SELECT e.id_excedente,
               e.nombre_producto,
               c.nombre_comercial,
               cat.nombre AS categoria,
               e.peso_estimado_kg,
               e.fecha_vencimiento,
               DATEDIFF(MINUTE, @fecha_referencia, e.fecha_vencimiento) AS minutos_hasta_vencimiento
        FROM dbo.EXCEDENTE e
        INNER JOIN dbo.COMERCIO c ON c.id_comercio = e.id_comercio
        INNER JOIN dbo.CATEGORIA_ALIMENTO cat ON cat.id_categoria_alimento = e.id_categoria_alimento
        WHERE e.id_estado_excedente IN (
                  SELECT id_estado_excedente FROM dbo.ESTADO_EXCEDENTE WHERE nombre = 'Disponible')
          AND e.fecha_vencimiento >= @fecha_referencia
          AND e.fecha_vencimiento <= DATEADD(HOUR, @horas, @fecha_referencia)
        ORDER BY e.fecha_vencimiento, e.id_excedente;
    END TRY
    BEGIN CATCH
        SELECT ERROR_NUMBER() AS numero_error, ERROR_MESSAGE() AS mensaje_error;
    END CATCH
END;
GO
-- probamos que funcione (1)
EXEC dbo.sp_excedentes_proximos_a_vencer '2026-12-02T07:00:00', 96;
-- ahora con datos mal puestos para ver el error (2)
EXEC dbo.sp_excedentes_proximos_a_vencer '2026-12-02T07:00:00', 0;
GO

-- Consulta 16 

CREATE OR ALTER VIEW dbo.vw_asignaciones_seguimiento
AS
    SELECT a.id_asignacion,
           a.id_excedente,
           a.fecha_asignacion,
           a.es_activa,
           ea.nombre AS estado,
           o.nombre AS organizacion
    FROM dbo.ASIGNACION a
    INNER JOIN dbo.ESTADO_ASIGNACION ea ON ea.id_estado_asignacion = a.id_estado_asignacion
    INNER JOIN dbo.ORGANIZACION_RECEPTORA o ON o.id_organizacion_receptora = a.id_organizacion_receptora;
GO

CREATE OR ALTER FUNCTION dbo.fn_asignaciones_por_estado
(
    @fecha_inicio DATE,
    @fecha_fin DATE
)
RETURNS TABLE
AS
RETURN
(
    SELECT v.estado,
           COUNT(*) AS asignaciones,
           SUM(CASE WHEN v.es_activa = 1 THEN 1 ELSE 0 END) AS activas,
           SUM(CASE WHEN v.es_activa = 0 THEN 1 ELSE 0 END) AS inactivas
    FROM dbo.vw_asignaciones_seguimiento v
    WHERE @fecha_inicio IS NOT NULL
      AND @fecha_fin IS NOT NULL
      AND @fecha_inicio <= @fecha_fin
      AND v.fecha_asignacion >= @fecha_inicio
      AND v.fecha_asignacion < DATEADD(DAY, 1, @fecha_fin)
    GROUP BY v.estado
);
GO
-- vemos lo que muestra la vista (1)
SELECT id_asignacion, id_excedente, estado, organizacion, es_activa
FROM dbo.vw_asignaciones_seguimiento
ORDER BY id_asignacion;
GO
-- usamos la función con el periodo completo (2)
SELECT estado, asignaciones, activas, inactivas
FROM dbo.fn_asignaciones_por_estado('2026-11-01', '2026-12-31')
ORDER BY estado;
GO
-- y con el rango al revés, debería salir vacío (3)
SELECT estado, asignaciones, activas, inactivas
FROM dbo.fn_asignaciones_por_estado('2026-12-31', '2026-11-01');
GO

-- Consulta 17

CREATE OR ALTER PROCEDURE dbo.sp_cumplimiento_ventanas_recojo
    @fecha_inicio DATE,
    @fecha_fin DATE
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        IF @fecha_inicio IS NULL OR @fecha_fin IS NULL OR @fecha_inicio > @fecha_fin
            THROW 50108, 'Indique un rango de fechas válido.', 1;

        SELECT r.id_recojo, a.id_asignacion, e.nombre_producto,
               r.fecha_hora_recojo, v.hora_inicio, v.hora_fin,
               CASE
                   WHEN v.id_ventana_recojo IS NULL THEN 'Sin ventana para ese día'
                   WHEN CAST(r.fecha_hora_recojo AS TIME) BETWEEN v.hora_inicio AND v.hora_fin
                        THEN 'Dentro de ventana'
                   ELSE 'Fuera de ventana'
               END AS cumplimiento
        FROM dbo.RECOJO r
        INNER JOIN dbo.ASIGNACION a ON a.id_asignacion = r.id_asignacion
        INNER JOIN dbo.EXCEDENTE e ON e.id_excedente = a.id_excedente
        OUTER APPLY (
            SELECT TOP (1) vr.id_ventana_recojo, vr.hora_inicio, vr.hora_fin
            FROM dbo.VENTANA_RECOJO vr
            WHERE vr.id_excedente = e.id_excedente
              AND vr.fecha = CAST(r.fecha_hora_recojo AS DATE)
            ORDER BY CASE WHEN CAST(r.fecha_hora_recojo AS TIME) BETWEEN vr.hora_inicio AND vr.hora_fin
                          THEN 0 ELSE 1 END,
                     vr.hora_inicio, vr.id_ventana_recojo
        ) v
        WHERE r.fecha_hora_recojo >= @fecha_inicio
          AND r.fecha_hora_recojo < DATEADD(DAY, 1, @fecha_fin)
        ORDER BY r.fecha_hora_recojo, r.id_recojo;
    END TRY
    BEGIN CATCH
        SELECT ERROR_NUMBER() AS numero_error, ERROR_MESSAGE() AS mensaje_error;
    END CATCH
END;
GO
-- probamos que funcione (1)
EXEC dbo.sp_cumplimiento_ventanas_recojo '2026-11-01', '2026-12-31';
-- ahora con datos mal puestos para ver el error (2)
EXEC dbo.sp_cumplimiento_ventanas_recojo '2026-12-31', '2026-11-01';
GO

-- Consulta 18

CREATE OR ALTER PROCEDURE dbo.sp_coordinadores_disponibles_para_excedente
    @id_excedente INT,
    @id_dia_semana INT,
    @hora TIME
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        IF @id_excedente IS NULL OR NOT EXISTS (
            SELECT 1 FROM dbo.EXCEDENTE WHERE id_excedente = @id_excedente)
            THROW 50109, 'El excedente indicado no existe.', 1;
        IF @hora IS NULL OR @id_dia_semana IS NULL OR NOT EXISTS (
            SELECT 1 FROM dbo.DIA_SEMANA WHERE id_dia_semana = @id_dia_semana)
            THROW 50110, 'Indique un día del catálogo y una hora válidos.', 1;

        SELECT c.id_coordinador_logistico,
               c.nombres, c.apellidos,
               d.nombre AS distrito_base,
               c.radio_maximo_km
        FROM dbo.COORDINADOR_LOGISTICO c
        INNER JOIN dbo.DISTRITO d ON d.id_distrito = c.id_distrito_base
        WHERE EXISTS (
            SELECT 1 FROM dbo.DISPONIBILIDAD_COORDINADOR dc
            WHERE dc.id_coordinador_logistico = c.id_coordinador_logistico
              AND dc.id_dia_semana = @id_dia_semana
              AND @hora >= dc.hora_inicio AND @hora < dc.hora_fin)
          AND EXISTS (
            SELECT 1
            FROM dbo.VEHICULO v
            INNER JOIN dbo.EXCEDENTE e ON e.id_excedente = @id_excedente
            INNER JOIN dbo.CATEGORIA_ALIMENTO ca ON ca.id_categoria_alimento = e.id_categoria_alimento
            WHERE v.id_coordinador_logistico = c.id_coordinador_logistico
              AND v.capacidad_carga_kg >= e.peso_estimado_kg
              AND (ca.requiere_refrigeracion = 0 OR v.tiene_refrigeracion = 1))
        ORDER BY c.apellidos, c.nombres, c.id_coordinador_logistico;
    END TRY
    BEGIN CATCH
        SELECT ERROR_NUMBER() AS numero_error, ERROR_MESSAGE() AS mensaje_error;
    END CATCH
END;
GO
-- probamos que funcione (1)
EXEC dbo.sp_coordinadores_disponibles_para_excedente 3, 1, '10:00';
-- ahora con datos mal puestos para ver el error (2)
EXEC dbo.sp_coordinadores_disponibles_para_excedente 999, 1, '10:00';
GO
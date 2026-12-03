use('ReAlimenta');

// ============================================================
// Consulta 1. Excedente más próximo a vencer
// Propósito: Identificar hasta cinco excedentes sin vencer, ordenados por fecha de vencimiento, y mostrar el estado de cada uno.
// ============================================================

db.excedentes.find(
  { fecha_vencimiento: { $gte: new Date() } },
  { nombre_producto: 1, estado_excedente: 1, fecha_vencimiento: 1 }
).sort({ fecha_vencimiento: 1, _id: 1 }).limit(5).toArray()

// ============================================================
// Consulta 2. Reporte de lotes y peso estimado por comercio
// Propósito: Medir cuántos lotes publicó cada comercio y sumar su peso estimado en kilogramos.
// ============================================================

db.excedentes.aggregate([
  {
    $group: {
      _id: "$comercio.id_comercio",
      lotesPublicados: { $sum: 1 },
      pesoTotalKg: { $sum: "$peso_estimado_kg" }
    }
  },
  { $sort: { pesoTotalKg: -1, _id: 1 } }
]).toArray()

// ============================================================
// Consulta 3. Ranking de organizaciones candidatas por excedente
// Propósito: Consultar el orden de las organizaciones que fueron evaluadas para recibir cada excedente y mostrar su puntaje y distancia.
// ============================================================

db.excedentes.aggregate([
  { $unwind: "$candidatos_asignacion" },
  { $sort: { _id: 1, "candidatos_asignacion.posicion_ranking": 1 } },
  {
    $project: {
      _id: 0,
      idExcedente: "$_id",
      producto: "$nombre_producto",
      organizacion: "$candidatos_asignacion.id_organizacion_receptora",
      posicion: "$candidatos_asignacion.posicion_ranking",
      puntaje: "$candidatos_asignacion.puntaje_matching",
      distanciaKm: "$candidatos_asignacion.distancia_km"
    }
  }
]).toArray()

// ============================================================
// Consulta 4. Organizaciones candidatas a cinco kilómetros o menos
// Propósito: Identificar las organizaciones cuya distancia registrada al excedente se encuentra dentro de un radio de cinco kilómetros.
// ============================================================

db.excedentes.aggregate([
  { $unwind: "$candidatos_asignacion" },
  {
    $match: {
      "candidatos_asignacion.distancia_km": {
        $type: "number",
        $gte: 0,
        $lte: 5
      }
    }
  },
  {
    $project: {
      _id: 0,
      idExcedente: "$_id",
      organizacion: "$candidatos_asignacion.id_organizacion_receptora",
      distanciaKm: "$candidatos_asignacion.distancia_km"
    }
  },
  { $sort: { idExcedente: 1, distanciaKm: 1 } }
]).toArray()

// ============================================================
// Consulta 5. Conteo de asignaciones activas por estado
// Propósito: Identificar cuántas asignaciones están activas en cada estado para facilitar el seguimiento de las donaciones en curso.
// ============================================================

db.asignaciones.aggregate([
  { $match: { es_activa: true } },
  {
    $group: {
      _id: "$estado_actual",
      totalAsignaciones: { $sum: 1 }
    }
  },
  { $sort: { totalAsignaciones: -1, _id: 1 } }
]).toArray()

// ============================================================
// Consulta 6. Historial de cambios de estado por asignación
// Propósito: Reconstruir la secuencia de cambios de cada asignación mediante el estado anterior, el nuevo estado y la fecha de cada transición.
// ============================================================

db.asignaciones.aggregate([
  { $unwind: "$historial_estados" },
  { $sort: { _id: 1, "historial_estados.fecha_cambio": 1 } },
  {
    $project: {
      _id: 0,
      idAsignacion: "$_id",
      estadoAnterior: "$historial_estados.estado_anterior",
      estadoNuevo: "$historial_estados.estado_nuevo",
      fechaCambio: "$historial_estados.fecha_cambio"
    }
  }
]).toArray()

// ============================================================
// Consulta 7. Cancelaciones y asignaciones de reemplazo
// Propósito: Identificar las asignaciones con una cancelación registrada, conocer el motivo y consultar el identificador de la asignación de reemplazo cuando esté disponible.
// ============================================================

db.asignaciones.find(
  { "cancelacion.fecha_evento": { $type: "date" } },
  {
    id_excedente: 1,
    "cancelacion.motivo": 1,
    "cancelacion.fecha_evento": 1,
    "cancelacion.id_asignacion_reemplazo": 1
  }
).sort({ "cancelacion.fecha_evento": -1, _id: 1 }).toArray()

// ============================================================
// Consulta 8. Entregas con evidencia registrada
// Propósito: Identificar las entregas que cuentan con fecha y al menos una evidencia, e indicar qué organización recibió el excedente y cuántas evidencias se guardaron.
// ============================================================

db.asignaciones.aggregate([
  {
    $match: {
      "recojo.fecha_hora_entrega": { $type: "date" },
      "recojo.evidencias_entrega.0": { $exists: true }
    }
  },
  {
    $project: {
      _id: 0,
      idAsignacion: "$_id",
      idExcedente: "$id_excedente",
      organizacion: "$organizacion_receptora.nombre",
      fechaEntrega: "$recojo.fecha_hora_entrega",
      totalEvidencias: { $size: "$recojo.evidencias_entrega" }
    }
  },
  { $sort: { fechaEntrega: -1, idAsignacion: 1 } }
]).toArray()

// ============================================================
// Consulta 9. Organizaciones receptoras con refrigeración
// Propósito: Identificar las organizaciones que cuentan con refrigeración y ordenarlas por capacidad de almacenamiento para evaluar la recepción de alimentos que requieren frío.
// ============================================================

db.organizaciones_receptoras.find(
  { tiene_refrigeracion: true },
  {
    nombre: 1,
    capacidad_almacenamiento_kg: 1,
    "direccion.distrito": 1
  }
).sort({ capacidad_almacenamiento_kg: -1, _id: 1 }).toArray()

// ============================================================
// Consulta 10. Vehículos con refrigeración por coordinador logístico
// Propósito: Consultar qué vehículos cuentan con refrigeración, cuál es su capacidad de carga y a qué coordinador pertenecen.
// ============================================================

db.coordinadores_logisticos.aggregate([
  { $unwind: "$vehiculos" },
  { $match: { "vehiculos.tiene_refrigeracion": true } },
  {
    $project: {
      _id: 0,
      idCoordinador: "$_id",
      placa: "$vehiculos.placa",
      tipo: "$vehiculos.tipo_vehiculo",
      capacidadKg: "$vehiculos.capacidad_carga_kg"
    }
  },
  { $sort: { capacidadKg: -1, idCoordinador: 1, placa: 1 } }
]).toArray()

// ============================================================
// Consulta 11. Puntaje promedio de cumplimiento por criterio
// Propósito: Calcular el puntaje promedio de cada criterio de cumplimiento e indicar cuántos puntajes se usaron en el cálculo.
// ============================================================

db.evaluaciones_cumplimiento.aggregate([
  { $unwind: "$detalles" },
  {
    $group: {
      _id: "$detalles.criterio",
      totalPuntajes: { $sum: 1 },
      puntajePromedio: { $avg: "$detalles.puntaje" }
    }
  },
  { $sort: { puntajePromedio: -1, _id: 1 } }
]).toArray()

// ============================================================
// Consulta 12. Predicciones de excedentes con al menos 80 % de confianza
// Propósito: Identificar las predicciones que alcanzan un nivel de confianza del 80 % o más y mostrar el comercio, la categoría de alimento y la cantidad estimada.
// ============================================================

db.predicciones_excedentes.find(
  { nivel_confianza: { $gte: 80 } },
  {
    _id: 0,
    nombre_comercio: 1,
    categoria_alimento: 1,
    fecha_prediccion: 1,
    cantidad_estimada: 1,
    nivel_confianza: 1
  }
).sort({ nivel_confianza: -1, fecha_prediccion: -1 }).toArray()

// ============================================================
// Consulta 13. Excedentes disponibles para asignación
// Propósito: Identificar los lotes que figuran como disponibles y mostrar cuánto alimento se puede asignar.
// ============================================================

db.excedentes.find(
  { estado_excedente: "Disponible" },
  { _id: 0, nombre_producto: 1, peso_estimado_kg: 1, fecha_vencimiento: 1 }
).sort({ fecha_vencimiento: 1, _id: 1 }).toArray()

// ============================================================
// Consulta 14. Diferencia entre los puntajes de los candidatos
// Propósito: Medir qué tan separados quedaron el mayor y el menor puntaje de las organizaciones evaluadas para cada excedente.
// ============================================================

db.excedentes.aggregate([
  { $unwind: "$candidatos_asignacion" },
  {
    $group: {
      _id: "$_id",
      producto: { $first: "$nombre_producto" },
      mayorPuntaje: { $max: "$candidatos_asignacion.puntaje_matching" },
      menorPuntaje: { $min: "$candidatos_asignacion.puntaje_matching" },
      totalCandidatos: { $sum: 1 }
    }
  },
  { $match: { totalCandidatos: { $gte: 2 } } },
  {
    $set: {
      diferencia: { $subtract: ["$mayorPuntaje", "$menorPuntaje"] }
    }
  },
  { $sort: { _id: 1 } }
]).toArray()

// ============================================================
// Consulta 15. Excedentes sin candidatos registrados
// Propósito: Identificar los lotes que todavía necesitan una evaluación de organizaciones receptoras.
// ============================================================

db.excedentes.find(
  {
    $or: [
      { candidatos_asignacion: { $exists: false } },
      { candidatos_asignacion: { $size: 0 } }
    ]
  },
  { nombre_producto: 1, estado_excedente: 1 }
).sort({ _id: 1 }).toArray()

// ============================================================
// Consulta 16. Asignaciones con el producto y el peso del excedente
// Propósito: Vincular cada asignación con su excedente para identificar qué producto y qué peso estimado corresponden a cada operación.
// ============================================================

db.asignaciones.aggregate([
  {
    $lookup: {
      from: "excedentes",
      localField: "id_excedente",
      foreignField: "_id",
      as: "excedente"
    }
  },
  { $unwind: "$excedente" },
  {
    $project: {
      _id: 0,
      idAsignacion: "$_id",
      producto: "$excedente.nombre_producto",
      pesoKg: "$excedente.peso_estimado_kg",
      estado: "$estado_actual"
    }
  },
  { $sort: { idAsignacion: 1 } }
]).toArray()

// ============================================================
// Consulta 17. Comercios asociados a cuentas activas
// Propósito: Relacionar los comercios con sus cuentas para identificar cuáles están asociados a usuarios activos.
// ============================================================

db.comercios.aggregate([
  {
    $lookup: {
      from: "usuarios",
      localField: "id_usuario",
      foreignField: "_id",
      as: "usuario"
    }
  },
  { $unwind: "$usuario" },
  { $match: { "usuario.es_activo": true } },
  {
    $project: {
      _id: 0,
      idComercio: "$_id",
      comercio: "$nombre_comercial",
      idUsuario: "$id_usuario",
      cuentaActiva: "$usuario.es_activo"
    }
  },
  { $sort: { idComercio: 1 } }
]).toArray()

// ============================================================
// Consulta 18. Capacidad de almacenamiento según disponibilidad de refrigeración
// Propósito: Comparar cuántas organizaciones receptoras cuentan con refrigeración y cuánta capacidad total de almacenamiento tiene cada grupo.
// ============================================================

db.organizaciones_receptoras.aggregate([
  {
    $group: {
      _id: "$tiene_refrigeracion",
      totalOrganizaciones: { $sum: 1 },
      capacidadTotalKg: { $sum: "$capacidad_almacenamiento_kg" }
    }
  },
  {
    $project: {
      _id: 0,
      tieneRefrigeracion: "$_id",
      totalOrganizaciones: 1,
      capacidadTotalKg: 1
    }
  },
  { $sort: { tieneRefrigeracion: -1 } }
]).toArray()

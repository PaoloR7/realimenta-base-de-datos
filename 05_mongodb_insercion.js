use('ReAlimenta');

//Carga de base de datos no relacional

//Coleccion usuarios
db.usuarios.insertMany([
  {
    _id: 1,
    correo: "admin@realimenta.pe",
    contrasena_hash: "$2a$12$hashAdmin0001",
    rol: {
      nombre: "Administrador",
      permisos: ["GESTION_USUARIOS", "REPORTAR_INCIDENCIA"]
    },
    telefonos: [
      { numero: "999000111", es_principal: true }
    ],
    fecha_registro: new Date("2026-09-01T08:00:00Z"),
    fecha_aceptacion_terminos: new Date("2026-09-01T08:00:00Z"),
    es_activo: true
  },
  {
    _id: 2,
    correo: "logistica@supermercadosol.pe",
    contrasena_hash: "$2a$12$hashComercio02",
    rol: {
      nombre: "Comercio",
      permisos: ["PUBLICAR_EXCEDENTE", "REPORTAR_INCIDENCIA", "EVALUAR_CUMPLIMIENTO"]
    },
    telefonos: [
      { numero: "987654321", es_principal: true },
      { numero: "014458920", es_principal: false }
    ],
    fecha_registro: new Date("2026-09-05T10:15:00Z"),
    fecha_aceptacion_terminos: new Date("2026-09-05T10:15:00Z"),
    es_activo: true
  },
  {
    _id: 3,
    correo: "contacto@panaderiasanantonio.pe",
    contrasena_hash: "$2a$12$hashComercio03",
    rol: {
      nombre: "Comercio",
      permisos: ["PUBLICAR_EXCEDENTE", "REPORTAR_INCIDENCIA", "EVALUAR_CUMPLIMIENTO"]
    },
    telefonos: [
      { numero: "987111222", es_principal: true }
    ],
    fecha_registro: new Date("2026-09-06T11:30:00Z"),
    fecha_aceptacion_terminos: new Date("2026-09-06T11:30:00Z"),
    es_activo: true
  },
  {
    _id: 4,
    correo: "gerencia@saborescriollos.pe",
    contrasena_hash: "$2a$12$hashComercio04",
    rol: {
      nombre: "Comercio",
      permisos: ["PUBLICAR_EXCEDENTE", "REPORTAR_INCIDENCIA", "EVALUAR_CUMPLIMIENTO"]
    },
    telefonos: [
      { numero: "987333444", es_principal: true }
    ],
    fecha_registro: new Date("2026-09-10T09:45:00Z"),
    fecha_aceptacion_terminos: new Date("2026-09-10T09:45:00Z"),
    es_activo: true
  },
  {
    _id: 5,
    correo: "comedor.esperanza@gmail.com",
    contrasena_hash: "$2a$12$hashOrg05",
    rol: {
      nombre: "Organizacion Receptora",
      permisos: ["SOLICITAR_ASIGNACION", "REPORTAR_INCIDENCIA", "EVALUAR_CUMPLIMIENTO"]
    },
    telefonos: [
      { numero: "955123456", es_principal: true }
    ],
    fecha_registro: new Date("2026-09-12T14:20:00Z"),
    fecha_aceptacion_terminos: new Date("2026-09-12T14:20:00Z"),
    es_activo: true
  },
  {
    _id: 6,
    correo: "ollacomun.unidos@gmail.com",
    contrasena_hash: "$2a$12$hashOrg06",
    rol: {
      nombre: "Organizacion Receptora",
      permisos: ["SOLICITAR_ASIGNACION", "REPORTAR_INCIDENCIA", "EVALUAR_CUMPLIMIENTO"]
    },
    telefonos: [
      { numero: "955654321", es_principal: true }
    ],
    fecha_registro: new Date("2026-09-14T16:00:00Z"),
    fecha_aceptacion_terminos: new Date("2026-09-14T16:00:00Z"),
    es_activo: true
  },
  {
    _id: 7,
    correo: "albergue.sanmartin@org.pe",
    contrasena_hash: "$2a$12$hashOrg07",
    rol: {
      nombre: "Organizacion Receptora",
      permisos: ["SOLICITAR_ASIGNACION", "REPORTAR_INCIDENCIA", "EVALUAR_CUMPLIMIENTO"]
    },
    telefonos: [
      { numero: "955789123", es_principal: true }
    ],
    fecha_registro: new Date("2026-09-15T12:10:00Z"),
    fecha_aceptacion_terminos: new Date("2026-09-15T12:10:00Z"),
    es_activo: true
  },
  {
    _id: 8,
    correo: "carlos.mendoza@realimenta.pe",
    contrasena_hash: "$2a$12$hashCoord08",
    rol: {
      nombre: "Coordinador Logistico",
      permisos: ["GESTIONAR_RECOJO", "REPORTAR_INCIDENCIA"]
    },
    telefonos: [
      { numero: "944111222", es_principal: true }
    ],
    fecha_registro: new Date("2026-09-18T08:30:00Z"),
    fecha_aceptacion_terminos: new Date("2026-09-18T08:30:00Z"),
    es_activo: true
  },
  {
    _id: 9,
    correo: "lucia.fernandez@realimenta.pe",
    contrasena_hash: "$2a$12$hashCoord09",
    rol: {
      nombre: "Coordinador Logistico",
      permisos: ["GESTIONAR_RECOJO", "REPORTAR_INCIDENCIA"]
    },
    telefonos: [
      { numero: "944333444", es_principal: true }
    ],
    fecha_registro: new Date("2026-09-19T09:00:00Z"),
    fecha_aceptacion_terminos: new Date("2026-09-19T09:00:00Z"),
    es_activo: true
  },
  {
    _id: 10,
    correo: "jorge.quispe@realimenta.pe",
    contrasena_hash: "$2a$12$hashCoord10",
    rol: {
      nombre: "Coordinador Logistico",
      permisos: ["GESTIONAR_RECOJO", "REPORTAR_INCIDENCIA"]
    },
    telefonos: [
      { numero: "944555666", es_principal: true }
    ],
    fecha_registro: new Date("2026-09-20T10:00:00Z"),
    fecha_aceptacion_terminos: new Date("2026-09-20T10:00:00Z"),
    es_activo: true
  }
]);

//Coleccion comercios
db.comercios.insertMany([
  {
    _id: 1,
    id_usuario: 2,
    tipo_comercio: "Supermercado",
    razon_social: "Supermercados El Sol S.A.C.",
    nombre_comercial: "Supermercado El Sol - San Isidro",
    ruc: "20512345671",
    nombre_contacto: "Valeria Torres",
    direccion: {
      tipo_via: "Av.",
      nombre_via: "Javier Prado Este",
      numero: "1450",
      manzana: null,
      lote: null,
      referencia: "Frente a clínica",
      distrito: "San Isidro",
      ubigeo: "150131",
      provincia: "Lima",
      departamento: "Lima",
      ubicacion: { type: "Point", coordinates: [-77.024510, -12.091245] }
    }
  },
  {
    _id: 2,
    id_usuario: 3,
    tipo_comercio: "Panadería y Pastelería",
    razon_social: "Panificadora San Antonio E.I.R.L.",
    nombre_comercial: "Panadería San Antonio",
    ruc: "20523456782",
    nombre_contacto: "Ricardo Paredes",
    direccion: {
      tipo_via: "Av.",
      nombre_via: "José Larco",
      numero: "820",
      manzana: null,
      lote: null,
      referencia: "A dos cuadras del Parque Kennedy",
      distrito: "Miraflores",
      ubigeo: "150122",
      provincia: "Lima",
      departamento: "Lima",
      ubicacion: { type: "Point", coordinates: [-77.029850, -12.121900] }
    }
  },
  {
    _id: 3,
    id_usuario: 4,
    tipo_comercio: "Restaurante",
    razon_social: "Inversiones Gastronómicas Criollas S.A.C.",
    nombre_comercial: "Sabores Criollos",
    ruc: "20534567893",
    nombre_contacto: "Elena Rojas",
    direccion: {
      tipo_via: "Jr.",
      nombre_via: "Gamarra",
      numero: "455",
      manzana: null,
      lote: null,
      referencia: "Cerca a estación del metro",
      distrito: "La Victoria",
      ubigeo: "150115",
      provincia: "Lima",
      departamento: "Lima",
      ubicacion: { type: "Point", coordinates: [-77.014980, -12.066320] }
    }
  }
]);

//Coleccion organizaciones_receptoras
db.organizaciones_receptoras.insertMany([
  {
    _id: 1,
    id_usuario: 5,
    tipo_organizacion: "Comedor Popular",
    nombre: "Comedor Popular Nueva Esperanza",
    nombre_contacto: "María Huamán",
    capacidad_almacenamiento_kg: 250.00,
    tiene_refrigeracion: true,
    personas_atendidas: 120,
    categorias_aceptadas: [
      { id_categoria: 1, nombre: "Panadería y Repostería", requiere_refrigeracion: false },
      { id_categoria: 2, nombre: "Frutas y Verduras", requiere_refrigeracion: false },
      { id_categoria: 3, nombre: "Lácteos y Derivados", requiere_refrigeracion: true },
      { id_categoria: 4, nombre: "Comida Preparada", requiere_refrigeracion: true }
    ],
    horarios_recepcion: [
      { dia_semana: "Lunes", hora_inicio: "08:00", hora_fin: "16:00" },
      { dia_semana: "Miércoles", hora_inicio: "08:00", hora_fin: "16:00" }
    ],
    direccion: {
      tipo_via: "Av.",
      nombre_via: "Aviación",
      numero: "2890",
      manzana: null,
      lote: null,
      referencia: "Costado del parque zonal",
      distrito: "San Borja",
      ubigeo: "150130",
      provincia: "Lima",
      departamento: "Lima",
      ubicacion: { type: "Point", coordinates: [-76.995620, -12.098740] }
    }
  },
  {
    _id: 2,
    id_usuario: 6,
    tipo_organizacion: "Olla Común",
    nombre: "Olla Común Manos Unidas",
    nombre_contacto: "Rosa Salazar",
    capacidad_almacenamiento_kg: 120.00,
    tiene_refrigeracion: false,
    personas_atendidas: 85,
    categorias_aceptadas: [
      { id_categoria: 1, nombre: "Panadería y Repostería", requiere_refrigeracion: false },
      { id_categoria: 2, nombre: "Frutas y Verduras", requiere_refrigeracion: false },
      { id_categoria: 5, nombre: "Abarrotes y Secos", requiere_refrigeracion: false }
    ],
    horarios_recepcion: [
      { dia_semana: "Martes", hora_inicio: "09:00", hora_fin: "14:00" },
      { dia_semana: "Viernes", hora_inicio: "09:00", hora_fin: "14:00" }
    ],
    direccion: {
      tipo_via: "Ca.",
      nombre_via: "Los Rosales",
      numero: null,
      manzana: "B",
      lote: "14",
      referencia: "Local comunal frente a losa deportiva",
      distrito: "Bellavista",
      ubigeo: "070102",
      provincia: "Provincia Constitucional del Callao",
      departamento: "Callao",
      ubicacion: { type: "Point", coordinates: [-77.125400, -12.061450] }
    }
  },
  {
    _id: 3,
    id_usuario: 7,
    tipo_organizacion: "Albergue",
    nombre: "Albergue Juvenil San Martín",
    nombre_contacto: "Pedro Castillo",
    capacidad_almacenamiento_kg: 400.00,
    tiene_refrigeracion: true,
    personas_atendidas: 160,
    categorias_aceptadas: [
      { id_categoria: 3, nombre: "Lácteos y Derivados", requiere_refrigeracion: true }
    ],
    horarios_recepcion: [
      { dia_semana: "Lunes", hora_inicio: "07:30", hora_fin: "18:00" },
      { dia_semana: "Sábado", hora_inicio: "08:00", hora_fin: "13:00" }
    ],
    direccion: {
      tipo_via: "Av.",
      nombre_via: "México",
      numero: "1120",
      manzana: null,
      lote: null,
      referencia: "Albergue municipal",
      distrito: "La Victoria",
      ubigeo: "150115",
      provincia: "Lima",
      departamento: "Lima",
      ubicacion: { type: "Point", coordinates: [-77.019340, -12.073890] }
    }
  }
]);

//Coleccion coordinadores_logisticos
db.coordinadores_logisticos.insertMany([
  {
    _id: 1,
    id_usuario: 8,
    nombres: "Carlos Alberto",
    apellidos: "Mendoza Ríos",
    distrito_base: { nombre: "San Isidro", ubigeo: "150131" },
    radio_maximo_km: 15.00,
    ubicacion_actual: { type: "Point", coordinates: [-77.022300, -12.095100] },
    fecha_ubicacion: new Date("2026-12-01T08:00:00Z"),
    disponibilidad: [
      { dia_semana: "Lunes", hora_inicio: "07:00", hora_fin: "17:00" },
      { dia_semana: "Miércoles", hora_inicio: "07:00", hora_fin: "17:00" }
    ],
    vehiculos: [
      {
        id_vehiculo: 1,
        tipo_vehiculo: "Furgoneta Refrigerada",
        placa: "B1X-452",
        capacidad_carga_kg: 850.00,
        tiene_refrigeracion: true
      }
    ]
  },
  {
    _id: 2,
    id_usuario: 9,
    nombres: "Lucía Fernanda",
    apellidos: "Fernández Vega",
    distrito_base: { nombre: "La Victoria", ubigeo: "150115" },
    radio_maximo_km: 20.00,
    ubicacion_actual: { type: "Point", coordinates: [-77.016500, -12.068400] },
    fecha_ubicacion: new Date("2026-12-01T08:15:00Z"),
    disponibilidad: [
      { dia_semana: "Martes", hora_inicio: "08:00", hora_fin: "18:00" },
      { dia_semana: "Jueves", hora_inicio: "08:00", hora_fin: "18:00" }
    ],
    vehiculos: [
      {
        id_vehiculo: 2,
        tipo_vehiculo: "Minivan",
        placa: "C4M-890",
        capacidad_carga_kg: 500.00,
        tiene_refrigeracion: false
      }
    ]
  },
  {
    _id: 3,
    id_usuario: 10,
    nombres: "Jorge Luis",
    apellidos: "Quispe Mamani",
    distrito_base: { nombre: "San Borja", ubigeo: "150130" },
    radio_maximo_km: 12.50,
    ubicacion_actual: { type: "Point", coordinates: [-76.998100, -12.099200] },
    fecha_ubicacion: new Date("2026-12-01T08:30:00Z"),
    disponibilidad: [
      { dia_semana: "Lunes", hora_inicio: "08:00", hora_fin: "15:00" },
      { dia_semana: "Sábado", hora_inicio: "08:00", hora_fin: "14:00" }
    ],
    vehiculos: [
      {
        id_vehiculo: 3,
        tipo_vehiculo: "Motocarga",
        placa: "M9P-312",
        capacidad_carga_kg: 300.00,
        tiene_refrigeracion: false
      }
    ]
  }
]);

//Coleccion excedentes
db.excedentes.insertMany([
  {
    _id: 1,
    comercio: {
      id_comercio: 1,
      nombre_comercial: "Supermercado El Sol - San Isidro",
      distrito: "San Isidro",
      ubicacion: { type: "Point", coordinates: [-77.024510, -12.091245] }
    },
    nombre_producto: "Yogurt natural bebible 1L",
    descripcion: "Lote con fecha corta de vencimiento en perfecto estado",
    categoria: { nombre: "Lácteos y Derivados", requiere_refrigeracion: true },
    unidad_medida: { nombre: "Caja", abreviatura: "cja", equivalencia_kg: 12.5 },
    estado_alimento: "Refrigerado",
    tipo_empaque: "Caja de cartón",
    estado_excedente: "Entregado",
    cantidad: 4.00,
    peso_estimado_kg: 50.00,
    fecha_publicacion: new Date("2026-11-28T07:30:00Z"),
    fecha_vencimiento: new Date("2026-12-03T23:59:00Z"),
    ventanas_recojo: [
      { fecha: "2026-11-28", hora_inicio: "09:00", hora_fin: "12:00" }
    ],
    fotos: [
      { url_foto: "https://storage.realimenta.pe/excedentes/exc1_yogurt_01.jpg", fecha_registro: new Date("2026-11-28T07:32:00Z") },
      { url_foto: "https://storage.realimenta.pe/excedentes/exc1_lote_02.jpg", fecha_registro: new Date("2026-11-28T07:33:00Z") }
    ],
    candidatos_asignacion: [
      { id_organizacion_receptora: 1, puntaje_matching: 95.40, distancia_km: 3.20, posicion_ranking: 1, fecha_calculo: new Date("2026-11-28T07:35:00Z") },
      { id_organizacion_receptora: 3, puntaje_matching: 89.10, distancia_km: 4.10, posicion_ranking: 2, fecha_calculo: new Date("2026-11-28T07:35:00Z") }
    ]
  },
  {
    _id: 2,
    comercio: {
      id_comercio: 2,
      nombre_comercial: "Panadería San Antonio",
      distrito: "Miraflores",
      ubicacion: { type: "Point", coordinates: [-77.029850, -12.121900] }
    },
    nombre_producto: "Pan francés y ciabatta del día",
    descripcion: "Producción excedente del turno mañana",
    categoria: { nombre: "Panadería y Repostería", requiere_refrigeracion: false },
    unidad_medida: { nombre: "Bolsa", abreviatura: "bol", equivalencia_kg: 5.0 },
    estado_alimento: "Fresco",
    tipo_empaque: "Bolsa biodegradable",
    estado_excedente: "Asignado",
    cantidad: 6.00,
    peso_estimado_kg: 30.00,
    fecha_publicacion: new Date("2026-12-01T11:00:00Z"),
    fecha_vencimiento: new Date("2026-12-02T20:00:00Z"),
    ventanas_recojo: [
      { fecha: "2026-12-01", hora_inicio: "12:00", hora_fin: "15:00" }
    ],
    fotos: [
      { url_foto: "https://storage.realimenta.pe/excedentes/exc2_pan_01.jpg", fecha_registro: new Date("2026-12-01T11:02:00Z") }
    ],
    candidatos_asignacion: [
      { id_organizacion_receptora: 2, puntaje_matching: 92.00, distancia_km: 11.50, posicion_ranking: 1, fecha_calculo: new Date("2026-12-01T11:05:00Z") },
      { id_organizacion_receptora: 1, puntaje_matching: 86.50, distancia_km: 5.40, posicion_ranking: 2, fecha_calculo: new Date("2026-12-01T11:05:00Z") }
    ]
  },
  {
    _id: 3,
    comercio: {
      id_comercio: 3,
      nombre_comercial: "Sabores Criollos",
      distrito: "La Victoria",
      ubicacion: { type: "Point", coordinates: [-77.014980, -12.066320] }
    },
    nombre_producto: "Menú criollo sellado al vacío",
    descripcion: "Arroz con pollo y papa a la huancaína en bandejas",
    categoria: { nombre: "Comida Preparada", requiere_refrigeracion: true },
    unidad_medida: { nombre: "Bandeja", abreviatura: "bdj", equivalencia_kg: 3.5 },
    estado_alimento: "Refrigerado",
    tipo_empaque: "Contenedor hermético",
    estado_excedente: "Asignado",
    cantidad: 10.00,
    peso_estimado_kg: 35.00,
    fecha_publicacion: new Date("2026-12-01T14:30:00Z"),
    fecha_vencimiento: new Date("2026-12-02T18:00:00Z"),
    ventanas_recojo: [
      { fecha: "2026-12-01", hora_inicio: "15:30", hora_fin: "17:30" }
    ],
    fotos: [
      { url_foto: "https://storage.realimenta.pe/excedentes/exc3_menu_01.jpg", fecha_registro: new Date("2026-12-01T14:35:00Z") }
    ],
    candidatos_asignacion: [
      { id_organizacion_receptora: 3, puntaje_matching: 94.80, distancia_km: 1.80, posicion_ranking: 1, fecha_calculo: new Date("2026-12-01T14:38:00Z") },
      { id_organizacion_receptora: 1, puntaje_matching: 90.20, distancia_km: 4.30, posicion_ranking: 2, fecha_calculo: new Date("2026-12-01T14:38:00Z") }
    ]
  },
  {
    _id: 4,
    comercio: {
      id_comercio: 1,
      nombre_comercial: "Supermercado El Sol - San Isidro",
      distrito: "San Isidro",
      ubicacion: { type: "Point", coordinates: [-77.024510, -12.091245] }
    },
    nombre_producto: "Plátanos de seda y manzanas",
    descripcion: "Fruta madura apta para consumo inmediato",
    categoria: { nombre: "Frutas y Verduras", requiere_refrigeracion: false },
    unidad_medida: { nombre: "Caja", abreviatura: "cja", equivalencia_kg: 12.5 },
    estado_alimento: "Maduro para consumo inmediato",
    tipo_empaque: "Jaba plástica",
    estado_excedente: "Disponible",
    cantidad: 3.00,
    peso_estimado_kg: 37.50,
    fecha_publicacion: new Date("2026-12-02T08:00:00Z"),
    fecha_vencimiento: new Date("2026-12-05T18:00:00Z"),
    ventanas_recojo: [
      { fecha: "2026-12-02", hora_inicio: "10:00", hora_fin: "14:00" }
    ],
    fotos: [
      { url_foto: "https://storage.realimenta.pe/excedentes/exc4_fruta_01.jpg", fecha_registro: new Date("2026-12-02T08:05:00Z") }
    ],
    candidatos_asignacion: []
  }
]);

//Coleccion asignaciones
db.asignaciones.insertMany([
  {
    _id: 1,
    id_excedente: 1,
    organizacion_receptora: { id_organizacion_receptora: 1, nombre: "Comedor Popular Nueva Esperanza" },
    coordinador_logistico: { id_coordinador_logistico: 1, nombre_completo: "Carlos Alberto Mendoza Ríos" },
    estado_actual: "Entregada",
    es_activa: false,
    fecha_asignacion: new Date("2026-11-28T07:40:00Z"),
    historial_estados: [
      { estado_anterior: "Pendiente", estado_nuevo: "Confirmada", fecha_cambio: new Date("2026-11-28T07:45:00Z"), usuario_bd: "dbo" },
      { estado_anterior: "Confirmada", estado_nuevo: "En Ruta", fecha_cambio: new Date("2026-11-28T09:15:00Z"), usuario_bd: "dbo" },
      { estado_anterior: "En Ruta", estado_nuevo: "Entregada", fecha_cambio: new Date("2026-11-28T10:05:00Z"), usuario_bd: "dbo" }
    ],
    recojo: {
      vehiculo: { id_vehiculo: 1, placa: "B1X-452", tipo: "Furgoneta Refrigerada" },
      fecha_hora_recojo: new Date("2026-11-28T09:15:00Z"),
      fecha_hora_entrega: new Date("2026-11-28T10:05:00Z"),
      ruta: { distancia_km: 3.45, tiempo_estimado_min: 18 },
      evidencias_entrega: [
        { url_foto: "https://storage.realimenta.pe/entregas/rec1_carga.jpg", nombre_receptor: "María Huamán", fecha_registro: new Date("2026-11-28T10:06:00Z") },
        { url_foto: "https://storage.realimenta.pe/entregas/rec1_acta_firmada.jpg", nombre_receptor: "María Huamán", fecha_registro: new Date("2026-11-28T10:07:00Z") }
      ]
    },
    incidencias: [],
    cancelacion: null
  },
  {
    _id: 2,
    id_excedente: 2,
    organizacion_receptora: { id_organizacion_receptora: 2, nombre: "Olla Común Manos Unidas" },
    coordinador_logistico: { id_coordinador_logistico: 2, nombre_completo: "Lucía Fernanda Fernández Vega" },
    estado_actual: "En Ruta",
    es_activa: true,
    fecha_asignacion: new Date("2026-12-01T11:10:00Z"),
    historial_estados: [
      { estado_anterior: "Pendiente", estado_nuevo: "Confirmada", fecha_cambio: new Date("2026-12-01T11:20:00Z"), usuario_bd: "dbo" },
      { estado_anterior: "Confirmada", estado_nuevo: "En Ruta", fecha_cambio: new Date("2026-12-01T12:30:00Z"), usuario_bd: "dbo" }
    ],
    recojo: {
      vehiculo: { id_vehiculo: 2, placa: "C4M-890", tipo: "Minivan" },
      fecha_hora_recojo: new Date("2026-12-01T12:30:00Z"),
      fecha_hora_entrega: null,
      ruta: { distancia_km: 12.10, tiempo_estimado_min: 42 },
      evidencias_entrega: []
    },
    incidencias: [
      {
        id_incidencia: 1,
        tipo_incidencia: "Tráfico severo",
        id_usuario_reporta: 9,
        descripcion: "Congestión vehicular en Av. Venezuela retrasa llegada por 15 minutos",
        fecha_reporte: new Date("2026-12-01T13:05:00Z")
      }
    ],
    cancelacion: null
  },
  {
    _id: 3,
    id_excedente: 3,
    organizacion_receptora: { id_organizacion_receptora: 3, nombre: "Albergue Juvenil San Martín" },
    coordinador_logistico: { id_coordinador_logistico: 3, nombre_completo: "Jorge Luis Quispe Mamani" },
    estado_actual: "Cancelada",
    es_activa: false,
    fecha_asignacion: new Date("2026-12-01T14:40:00Z"),
    historial_estados: [
      { estado_anterior: "Pendiente", estado_nuevo: "Cancelada", fecha_cambio: new Date("2026-12-01T15:00:00Z"), usuario_bd: "dbo" }
    ],
    recojo: null,
    incidencias: [
      {
        id_incidencia: 2,
        tipo_incidencia: "Vehículo averiado",
        id_usuario_reporta: 10,
        descripcion: "Falla eléctrica en motocarga antes de iniciar el recojo",
        fecha_reporte: new Date("2026-12-01T14:55:00Z")
      }
    ],
    cancelacion: {
      id_usuario_registra: 10,
      motivo: "Falla mecánica del vehículo",
      id_asignacion_reemplazo: 4,
      fecha_evento: new Date("2026-12-01T15:00:00Z")
    }
  },
  {
    _id: 4,
    id_excedente: 3,
    organizacion_receptora: { id_organizacion_receptora: 1, nombre: "Comedor Popular Nueva Esperanza" },
    coordinador_logistico: { id_coordinador_logistico: 1, nombre_completo: "Carlos Alberto Mendoza Ríos" },
    estado_actual: "Confirmada",
    es_activa: true,
    fecha_asignacion: new Date("2026-12-01T15:05:00Z"),
    historial_estados: [],
    recojo: {
      vehiculo: { id_vehiculo: 1, placa: "B1X-452", tipo: "Furgoneta Refrigerada" },
      fecha_hora_recojo: null,
      fecha_hora_entrega: null,
      ruta: { distancia_km: 4.50, tiempo_estimado_min: 22 },
      evidencias_entrega: []
    },
    incidencias: [],
    cancelacion: null
  }
]);

//Coleccion evaluaciones_cumplimiento
db.evaluaciones_cumplimiento.insertMany([
  {
    _id: 1,
    id_asignacion: 1,
    id_usuario_evaluador: 5,
    id_usuario_evaluado: 2,
    comentario: "Productos en excelente estado y bien embalados",
    fecha_evaluacion: new Date("2026-11-28T11:00:00Z"),
    detalles: [
      { criterio: "Puntualidad", puntaje: 5 },
      { criterio: "Estado y calidad del alimento", puntaje: 5 },
      { criterio: "Trato y comunicación", puntaje: 4 }
    ]
  },
  {
    _id: 2,
    id_asignacion: 1,
    id_usuario_evaluador: 5,
    id_usuario_evaluado: 8,
    comentario: "Coordinador muy puntual y respetuoso en la descarga",
    fecha_evaluacion: new Date("2026-11-28T11:05:00Z"),
    detalles: [
      { criterio: "Puntualidad", puntaje: 5 },
      { criterio: "Trato y comunicación", puntaje: 5 },
      { criterio: "Cumplimiento de protocolos", puntaje: 5 }
    ]
  }
]);

//Coleccion predicciones_excedentes
db.predicciones_excedentes.insertMany([
  {
    _id: 1,
    id_comercio: 1,
    nombre_comercio: "Supermercado El Sol - San Isidro",
    categoria_alimento: "Lácteos y Derivados",
    fecha_prediccion: new Date("2026-12-05T00:00:00Z"),
    cantidad_estimada: 45.00,
    nivel_confianza: 88.50
  },
  {
    _id: 2,
    id_comercio: 1,
    nombre_comercio: "Supermercado El Sol - San Isidro",
    categoria_alimento: "Frutas y Verduras",
    fecha_prediccion: new Date("2026-12-05T00:00:00Z"),
    cantidad_estimada: 60.00,
    nivel_confianza: 91.20
  },
  {
    _id: 3,
    id_comercio: 2,
    nombre_comercio: "Panadería San Antonio",
    categoria_alimento: "Panadería y Repostería",
    fecha_prediccion: new Date("2026-12-04T00:00:00Z"),
    cantidad_estimada: 28.00,
    nivel_confianza: 84.00
  },
  {
    _id: 4,
    id_comercio: 3,
    nombre_comercio: "Sabores Criollos",
    categoria_alimento: "Comida Preparada",
    fecha_prediccion: new Date("2026-12-04T00:00:00Z"),
    cantidad_estimada: 32.50,
    nivel_confianza: 79.75
  }
]);

//Creacion de colecciones con validacion de esquema

use('ReAlimenta');

db.createCollection("usuarios", {
  validator: {
    $jsonSchema: {
      bsonType: "object",
      title: "usuarios",
      required: [
        "_id",
        "correo",
        "contrasena_hash",
        "rol",
        "telefonos",
        "fecha_registro",
        "fecha_aceptacion_terminos",
        "es_activo"
      ],
      properties: {
        _id: { bsonType: "int" },
        correo: {
          bsonType: "string",
          pattern: "^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\\.[a-zA-Z]{2,}$"
        },
        contrasena_hash: { bsonType: "string", minLength: 8 },
        rol: {
          bsonType: "object",
          required: ["nombre", "permisos"],
          properties: {
            nombre: {
              bsonType: "string",
              enum: [
                "Administrador",
                "Comercio",
                "Organizacion Receptora",
                "Coordinador Logistico"
              ]
            },
            permisos: {
              bsonType: "array",
              minItems: 1,
              items: {
                bsonType: "string",
                enum: [
                  "GESTION_USUARIOS",
                  "PUBLICAR_EXCEDENTE",
                  "SOLICITAR_ASIGNACION",
                  "GESTIONAR_RECOJO",
                  "REPORTAR_INCIDENCIA",
                  "EVALUAR_CUMPLIMIENTO"
                ]
              }
            }
          },
          additionalProperties: false
        },
        telefonos: {
          bsonType: "array",
          minItems: 1,
          items: {
            bsonType: "object",
            required: ["numero", "es_principal"],
            properties: {
              numero: {
                bsonType: "string",
                pattern: "^[0-9]{9}$"
              },
              es_principal: { bsonType: "bool" }
            },
            additionalProperties: false
          }
        },
        fecha_registro: { bsonType: "date" },
        fecha_aceptacion_terminos: { bsonType: "date" },
        es_activo: { bsonType: "bool" }
      },
      additionalProperties: false
    }
  },
  validationLevel: "strict",
  validationAction: "error"
});

db.usuarios.createIndex({ correo: 1 }, { unique: true });

db.createCollection("comercios", {
  validator: {
    $jsonSchema: {
      bsonType: "object",
      title: "comercios",
      required: [
        "_id",
        "id_usuario",
        "tipo_comercio",
        "razon_social",
        "nombre_comercial",
        "ruc",
        "nombre_contacto",
        "direccion"
      ],
      properties: {
        _id: { bsonType: "int" },
        id_usuario: { bsonType: "int" },
        tipo_comercio: {
          bsonType: "string",
          enum: [
            "Supermercado",
            "Panadería y Pastelería",
            "Restaurante",
            "Mercado",
            "Minimarket",
            "Otro"
          ]
        },
        razon_social: { bsonType: "string" },
        nombre_comercial: { bsonType: "string" },
        ruc: {
          bsonType: "string",
          pattern: "^[0-9]{11}$"
        },
        nombre_contacto: { bsonType: "string" },
        direccion: {
          bsonType: "object",
          required: [
            "tipo_via",
            "nombre_via",
            "distrito",
            "ubigeo",
            "provincia",
            "departamento",
            "ubicacion"
          ],
          properties: {
            tipo_via: {
              bsonType: "string",
              enum: ["Av.", "Jr.", "Ca.", "Psje.", "Mz.", "Carretera", "Otro"]
            },
            nombre_via: { bsonType: "string" },
            numero: { bsonType: ["string", "null"] },
            manzana: { bsonType: ["string", "null"] },
            lote: { bsonType: ["string", "null"] },
            referencia: { bsonType: ["string", "null"] },
            distrito: { bsonType: "string" },
            ubigeo: {
              bsonType: "string",
              pattern: "^[0-9]{6}$"
            },
            provincia: { bsonType: "string" },
            departamento: { bsonType: "string" },
            ubicacion: {
              bsonType: "object",
              required: ["type", "coordinates"],
              properties: {
                type: {
                  bsonType: "string",
                  enum: ["Point"]
                },
                coordinates: {
                  bsonType: "array",
                  items: { bsonType: ["double", "int"] },
                  minItems: 2,
                  maxItems: 2
                }
              },
              additionalProperties: false
            }
          },
          additionalProperties: false
        }
      },
      additionalProperties: false
    }
  },
  validationLevel: "strict",
  validationAction: "error"
});

db.comercios.createIndex({ id_usuario: 1 }, { unique: true });
db.comercios.createIndex({ ruc: 1 }, { unique: true });
db.comercios.createIndex({ "direccion.ubicacion": "2dsphere" });

db.createCollection("organizaciones_receptoras", {
  validator: {
    $jsonSchema: {
      bsonType: "object",
      title: "organizaciones_receptoras",
      required: [
        "_id",
        "id_usuario",
        "tipo_organizacion",
        "nombre",
        "nombre_contacto",
        "capacidad_almacenamiento_kg",
        "tiene_refrigeracion",
        "personas_atendidas",
        "categorias_aceptadas",
        "horarios_recepcion",
        "direccion"
      ],
      properties: {
        _id: { bsonType: "int" },
        id_usuario: { bsonType: "int" },
        tipo_organizacion: {
          bsonType: "string",
          enum: [
            "Comedor Popular",
            "Olla Común",
            "Albergue",
            "Banco de Alimentos",
            "Asilo",
            "Otro"
          ]
        },
        nombre: { bsonType: "string" },
        nombre_contacto: { bsonType: "string" },
        capacidad_almacenamiento_kg: { bsonType: ["double", "int"], minimum: 1 },
        tiene_refrigeracion: { bsonType: "bool" },
        personas_atendidas: { bsonType: "int", minimum: 1 },
        categorias_aceptadas: {
          bsonType: "array",
          minItems: 1,
          items: {
            bsonType: "object",
            required: ["id_categoria", "nombre", "requiere_refrigeracion"],
            properties: {
              id_categoria: { bsonType: "int" },
              nombre: {
                bsonType: "string",
                enum: [
                  "Panadería y Repostería",
                  "Frutas y Verduras",
                  "Lácteos y Derivados",
                  "Comida Preparada",
                  "Abarrotes y Secos",
                  "Carnes y Embutidos"
                ]
              },
              requiere_refrigeracion: { bsonType: "bool" }
            },
            additionalProperties: false
          }
        },
        horarios_recepcion: {
          bsonType: "array",
          minItems: 1,
          items: {
            bsonType: "object",
            required: ["dia_semana", "hora_inicio", "hora_fin"],
            properties: {
              dia_semana: {
                bsonType: "string",
                enum: [
                  "Lunes",
                  "Martes",
                  "Miércoles",
                  "Jueves",
                  "Viernes",
                  "Sábado",
                  "Domingo"
                ]
              },
              hora_inicio: {
                bsonType: "string",
                pattern: "^([01][0-9]|2[0-3]):[0-5][0-9]$"
              },
              hora_fin: {
                bsonType: "string",
                pattern: "^([01][0-9]|2[0-3]):[0-5][0-9]$"
              }
            },
            additionalProperties: false
          }
        },
        direccion: {
          bsonType: "object",
          required: [
            "tipo_via",
            "nombre_via",
            "distrito",
            "ubigeo",
            "provincia",
            "departamento",
            "ubicacion"
          ],
          properties: {
            tipo_via: {
              bsonType: "string",
              enum: ["Av.", "Jr.", "Ca.", "Psje.", "Mz.", "Carretera", "Otro"]
            },
            nombre_via: { bsonType: "string" },
            numero: { bsonType: ["string", "null"] },
            manzana: { bsonType: ["string", "null"] },
            lote: { bsonType: ["string", "null"] },
            referencia: { bsonType: ["string", "null"] },
            distrito: { bsonType: "string" },
            ubigeo: {
              bsonType: "string",
              pattern: "^[0-9]{6}$"
            },
            provincia: { bsonType: "string" },
            departamento: { bsonType: "string" },
            ubicacion: {
              bsonType: "object",
              required: ["type", "coordinates"],
              properties: {
                type: {
                  bsonType: "string",
                  enum: ["Point"]
                },
                coordinates: {
                  bsonType: "array",
                  items: { bsonType: ["double", "int"] },
                  minItems: 2,
                  maxItems: 2
                }
              },
              additionalProperties: false
            }
          },
          additionalProperties: false
        }
      },
      additionalProperties: false
    }
  },
  validationLevel: "strict",
  validationAction: "error"
});

db.organizaciones_receptoras.createIndex({ id_usuario: 1 }, { unique: true });
db.organizaciones_receptoras.createIndex({ "direccion.ubicacion": "2dsphere" });

db.createCollection("coordinadores_logisticos", {
  validator: {
    $jsonSchema: {
      bsonType: "object",
      title: "coordinadores_logisticos",
      required: [
        "_id",
        "id_usuario",
        "nombres",
        "apellidos",
        "distrito_base",
        "radio_maximo_km",
        "disponibilidad",
        "vehiculos"
      ],
      properties: {
        _id: { bsonType: "int" },
        id_usuario: { bsonType: "int" },
        nombres: { bsonType: "string" },
        apellidos: { bsonType: "string" },
        distrito_base: {
          bsonType: "object",
          required: ["nombre", "ubigeo"],
          properties: {
            nombre: { bsonType: "string" },
            ubigeo: {
              bsonType: "string",
              pattern: "^[0-9]{6}$"
            }
          },
          additionalProperties: false
        },
        radio_maximo_km: { bsonType: ["double", "int"], minimum: 1, maximum: 100 },
        ubicacion_actual: {
          bsonType: ["object", "null"],
          required: ["type", "coordinates"],
          properties: {
            type: {
              bsonType: "string",
              enum: ["Point"]
            },
            coordinates: {
              bsonType: "array",
              items: { bsonType: ["double", "int"] },
              minItems: 2,
              maxItems: 2
            }
          },
          additionalProperties: false
        },
        fecha_ubicacion: { bsonType: ["date", "null"] },
        disponibilidad: {
          bsonType: "array",
          minItems: 1,
          items: {
            bsonType: "object",
            required: ["dia_semana", "hora_inicio", "hora_fin"],
            properties: {
              dia_semana: {
                bsonType: "string",
                enum: [
                  "Lunes",
                  "Martes",
                  "Miércoles",
                  "Jueves",
                  "Viernes",
                  "Sábado",
                  "Domingo"
                ]
              },
              hora_inicio: {
                bsonType: "string",
                pattern: "^([01][0-9]|2[0-3]):[0-5][0-9]$"
              },
              hora_fin: {
                bsonType: "string",
                pattern: "^([01][0-9]|2[0-3]):[0-5][0-9]$"
              }
            },
            additionalProperties: false
          }
        },
        vehiculos: {
          bsonType: "array",
          minItems: 1,
          items: {
            bsonType: "object",
            required: [
              "id_vehiculo",
              "tipo_vehiculo",
              "placa",
              "capacidad_carga_kg",
              "tiene_refrigeracion"
            ],
            properties: {
              id_vehiculo: { bsonType: "int" },
              tipo_vehiculo: {
                bsonType: "string",
                enum: [
                  "Furgoneta Refrigerada",
                  "Minivan",
                  "Motocarga",
                  "Camioneta",
                  "Bicicleta de carga",
                  "Auto"
                ]
              },
              placa: {
                bsonType: "string",
                pattern: "^[A-Z0-9]{3}-[0-9]{3}$"
              },
              capacidad_carga_kg: { bsonType: ["double", "int"], minimum: 1 },
              tiene_refrigeracion: { bsonType: "bool" }
            },
            additionalProperties: false
          }
        }
      },
      additionalProperties: false
    }
  },
  validationLevel: "strict",
  validationAction: "error"
});

db.coordinadores_logisticos.createIndex({ id_usuario: 1 }, { unique: true });
db.coordinadores_logisticos.createIndex({ "vehiculos.placa": 1 }, { unique: true, sparse: true });
db.coordinadores_logisticos.createIndex({ ubicacion_actual: "2dsphere" });

db.createCollection("excedentes", {
  validator: {
    $jsonSchema: {
      bsonType: "object",
      title: "excedentes",
      required: [
        "_id",
        "comercio",
        "nombre_producto",
        "categoria",
        "unidad_medida",
        "estado_alimento",
        "tipo_empaque",
        "estado_excedente",
        "cantidad",
        "peso_estimado_kg",
        "fecha_publicacion",
        "fecha_vencimiento",
        "ventanas_recojo",
        "fotos",
        "candidatos_asignacion"
      ],
      properties: {
        _id: { bsonType: "int" },
        comercio: {
          bsonType: "object",
          required: ["id_comercio", "nombre_comercial", "distrito", "ubicacion"],
          properties: {
            id_comercio: { bsonType: "int" },
            nombre_comercial: { bsonType: "string" },
            distrito: { bsonType: "string" },
            ubicacion: {
              bsonType: "object",
              required: ["type", "coordinates"],
              properties: {
                type: {
                  bsonType: "string",
                  enum: ["Point"]
                },
                coordinates: {
                  bsonType: "array",
                  items: { bsonType: ["double", "int"] },
                  minItems: 2,
                  maxItems: 2
                }
              },
              additionalProperties: false
            }
          },
          additionalProperties: false
        },
        nombre_producto: { bsonType: "string" },
        descripcion: { bsonType: ["string", "null"] },
        categoria: {
          bsonType: "object",
          required: ["nombre", "requiere_refrigeracion"],
          properties: {
            nombre: {
              bsonType: "string",
              enum: [
                "Panadería y Repostería",
                "Frutas y Verduras",
                "Lácteos y Derivados",
                "Comida Preparada",
                "Abarrotes y Secos",
                "Carnes y Embutidos"
              ]
            },
            requiere_refrigeracion: { bsonType: "bool" }
          },
          additionalProperties: false
        },
        unidad_medida: {
          bsonType: "object",
          required: ["nombre", "abreviatura", "equivalencia_kg"],
          properties: {
            nombre: {
              bsonType: "string",
              enum: ["Caja", "Bolsa", "Bandeja", "Kilogramo", "Unidad", "Saco"]
            },
            abreviatura: {
              bsonType: "string",
              enum: ["cja", "bol", "bdj", "kg", "und", "sac"]
            },
            equivalencia_kg: { bsonType: ["double", "int"], minimum: 0.01 }
          },
          additionalProperties: false
        },
        estado_alimento: {
          bsonType: "string",
          enum: [
            "Refrigerado",
            "Fresco",
            "Maduro para consumo inmediato",
            "Congelado",
            "Seco"
          ]
        },
        tipo_empaque: {
          bsonType: "string",
          enum: [
            "Caja de cartón",
            "Bolsa biodegradable",
            "Contenedor hermético",
            "Jaba plástica",
            "Envase sellado",
            "Granel"
          ]
        },
        estado_excedente: {
          bsonType: "string",
          enum: ["Disponible", "Asignado", "Entregado", "Vencido", "Cancelado"]
        },
        cantidad: { bsonType: ["double", "int"], minimum: 0.01 },
        peso_estimado_kg: { bsonType: ["double", "int"], minimum: 0.01 },
        fecha_publicacion: { bsonType: "date" },
        fecha_vencimiento: { bsonType: "date" },
        ventanas_recojo: {
          bsonType: "array",
          minItems: 1,
          items: {
            bsonType: "object",
            required: ["fecha", "hora_inicio", "hora_fin"],
            properties: {
              fecha: {
                bsonType: "string",
                pattern: "^[0-9]{4}-[0-9]{2}-[0-9]{2}$"
              },
              hora_inicio: {
                bsonType: "string",
                pattern: "^([01][0-9]|2[0-3]):[0-5][0-9]$"
              },
              hora_fin: {
                bsonType: "string",
                pattern: "^([01][0-9]|2[0-3]):[0-5][0-9]$"
              }
            },
            additionalProperties: false
          }
        },
        fotos: {
          bsonType: "array",
          items: {
            bsonType: "object",
            required: ["url_foto", "fecha_registro"],
            properties: {
              url_foto: {
                bsonType: "string",
                pattern: "^https?://.+"
              },
              fecha_registro: { bsonType: "date" }
            },
            additionalProperties: false
          }
        },
        candidatos_asignacion: {
          bsonType: "array",
          items: {
            bsonType: "object",
            required: [
              "id_organizacion_receptora",
              "puntaje_matching",
              "distancia_km",
              "posicion_ranking",
              "fecha_calculo"
            ],
            properties: {
              id_organizacion_receptora: { bsonType: "int" },
              puntaje_matching: { bsonType: ["double", "int"], minimum: 0, maximum: 100 },
              distancia_km: { bsonType: ["double", "int"], minimum: 0 },
              posicion_ranking: { bsonType: "int", minimum: 1 },
              fecha_calculo: { bsonType: "date" }
            },
            additionalProperties: false
          }
        }
      },
      additionalProperties: false
    }
  },
  validationLevel: "strict",
  validationAction: "error"
});

db.excedentes.createIndex({ "comercio.ubicacion": "2dsphere" });
db.excedentes.createIndex({ estado_excedente: 1, fecha_vencimiento: 1 });

db.createCollection("asignaciones", {
  validator: {
    $jsonSchema: {
      bsonType: "object",
      title: "asignaciones",
      required: [
        "_id",
        "id_excedente",
        "organizacion_receptora",
        "estado_actual",
        "es_activa",
        "fecha_asignacion",
        "historial_estados",
        "incidencias"
      ],
      properties: {
        _id: { bsonType: "int" },
        id_excedente: { bsonType: "int" },
        organizacion_receptora: {
          bsonType: "object",
          required: ["id_organizacion_receptora", "nombre"],
          properties: {
            id_organizacion_receptora: { bsonType: "int" },
            nombre: { bsonType: "string" }
          },
          additionalProperties: false
        },
        coordinador_logistico: {
          bsonType: ["object", "null"],
          required: ["id_coordinador_logistico", "nombre_completo"],
          properties: {
            id_coordinador_logistico: { bsonType: "int" },
            nombre_completo: { bsonType: "string" }
          },
          additionalProperties: false
        },
        estado_actual: {
          bsonType: "string",
          enum: ["Pendiente", "Confirmada", "En Ruta", "Entregada", "Cancelada"]
        },
        es_activa: { bsonType: "bool" },
        fecha_asignacion: { bsonType: "date" },
        historial_estados: {
          bsonType: "array",
          items: {
            bsonType: "object",
            required: ["estado_anterior", "estado_nuevo", "fecha_cambio", "usuario_bd"],
            properties: {
              estado_anterior: {
                bsonType: "string",
                enum: ["Pendiente", "Confirmada", "En Ruta", "Entregada", "Cancelada"]
              },
              estado_nuevo: {
                bsonType: "string",
                enum: ["Pendiente", "Confirmada", "En Ruta", "Entregada", "Cancelada"]
              },
              fecha_cambio: { bsonType: "date" },
              usuario_bd: { bsonType: "string" }
            },
            additionalProperties: false
          }
        },
        recojo: {
          bsonType: ["object", "null"],
          required: [
            "vehiculo",
            "fecha_hora_recojo",
            "fecha_hora_entrega",
            "ruta",
            "evidencias_entrega"
          ],
          properties: {
            vehiculo: {
              bsonType: ["object", "null"],
              required: ["id_vehiculo", "placa", "tipo"],
              properties: {
                id_vehiculo: { bsonType: "int" },
                placa: {
                  bsonType: "string",
                  pattern: "^[A-Z0-9]{3}-[0-9]{3}$"
                },
                tipo: { bsonType: "string" }
              },
              additionalProperties: false
            },
            fecha_hora_recojo: { bsonType: ["date", "null"] },
            fecha_hora_entrega: { bsonType: ["date", "null"] },
            ruta: {
              bsonType: ["object", "null"],
              required: ["distancia_km", "tiempo_estimado_min"],
              properties: {
                distancia_km: { bsonType: ["double", "int"], minimum: 0 },
                tiempo_estimado_min: { bsonType: "int", minimum: 1 }
              },
              additionalProperties: false
            },
            evidencias_entrega: {
              bsonType: "array",
              items: {
                bsonType: "object",
                required: ["url_foto", "fecha_registro"],
                properties: {
                  url_foto: {
                    bsonType: "string",
                    pattern: "^https?://.+"
                  },
                  nombre_receptor: { bsonType: ["string", "null"] },
                  fecha_registro: { bsonType: "date" }
                },
                additionalProperties: false
              }
            }
          },
          additionalProperties: false
        },
        incidencias: {
          bsonType: "array",
          items: {
            bsonType: "object",
            required: [
              "id_incidencia",
              "tipo_incidencia",
              "id_usuario_reporta",
              "descripcion",
              "fecha_reporte"
            ],
            properties: {
              id_incidencia: { bsonType: "int" },
              tipo_incidencia: {
                bsonType: "string",
                enum: [
                  "Tráfico severo",
                  "Vehículo averiado",
                  "Comercio cerrado",
                  "Producto no disponible",
                  "Demora en recepción",
                  "Otro"
                ]
              },
              id_usuario_reporta: { bsonType: "int" },
              descripcion: { bsonType: "string" },
              fecha_reporte: { bsonType: "date" }
            },
            additionalProperties: false
          }
        },
        cancelacion: {
          bsonType: ["object", "null"],
          required: ["id_usuario_registra", "motivo", "fecha_evento"],
          properties: {
            id_usuario_registra: { bsonType: "int" },
            motivo: { bsonType: "string" },
            id_asignacion_reemplazo: { bsonType: ["int", "null"] },
            fecha_evento: { bsonType: "date" }
          },
          additionalProperties: false
        }
      },
      additionalProperties: false
    }
  },
  validationLevel: "strict",
  validationAction: "error"
});

db.asignaciones.createIndex({ id_excedente: 1 });
db.asignaciones.createIndex({ "coordinador_logistico.id_coordinador_logistico": 1, es_activa: 1 });

db.createCollection("evaluaciones_cumplimiento", {
  validator: {
    $jsonSchema: {
      bsonType: "object",
      title: "evaluaciones_cumplimiento",
      required: [
        "_id",
        "id_asignacion",
        "id_usuario_evaluador",
        "id_usuario_evaluado",
        "fecha_evaluacion",
        "detalles"
      ],
      properties: {
        _id: { bsonType: "int" },
        id_asignacion: { bsonType: "int" },
        id_usuario_evaluador: { bsonType: "int" },
        id_usuario_evaluado: { bsonType: "int" },
        comentario: { bsonType: ["string", "null"] },
        fecha_evaluacion: { bsonType: "date" },
        detalles: {
          bsonType: "array",
          minItems: 1,
          items: {
            bsonType: "object",
            required: ["criterio", "puntaje"],
            properties: {
              criterio: {
                bsonType: "string",
                enum: [
                  "Puntualidad",
                  "Estado y calidad del alimento",
                  "Trato y comunicación",
                  "Cumplimiento de protocolos",
                  "Higiene y embalaje"
                ]
              },
              puntaje: { bsonType: "int", minimum: 1, maximum: 5 }
            },
            additionalProperties: false
          }
        }
      },
      additionalProperties: false
    }
  },
  validationLevel: "strict",
  validationAction: "error"
});

db.evaluaciones_cumplimiento.createIndex({ id_usuario_evaluado: 1 });
db.evaluaciones_cumplimiento.createIndex({ id_asignacion: 1 });

db.createCollection("predicciones_excedentes", {
  validator: {
    $jsonSchema: {
      bsonType: "object",
      title: "predicciones_excedentes",
      required: [
        "_id",
        "id_comercio",
        "nombre_comercio",
        "categoria_alimento",
        "fecha_prediccion",
        "cantidad_estimada",
        "nivel_confianza"
      ],
      properties: {
        _id: { bsonType: "int" },
        id_comercio: { bsonType: "int" },
        nombre_comercio: { bsonType: "string" },
        categoria_alimento: {
          bsonType: "string",
          enum: [
            "Panadería y Repostería",
            "Frutas y Verduras",
            "Lácteos y Derivados",
            "Comida Preparada",
            "Abarrotes y Secos",
            "Carnes y Embutidos"
          ]
        },
        fecha_prediccion: { bsonType: "date" },
        cantidad_estimada: { bsonType: ["double", "int"], minimum: 0 },
        nivel_confianza: { bsonType: ["double", "int"], minimum: 0, maximum: 100 }
      },
      additionalProperties: false
    }
  },
  validationLevel: "strict",
  validationAction: "error"
});

db.predicciones_excedentes.createIndex({ id_comercio: 1, fecha_prediccion: -1 });

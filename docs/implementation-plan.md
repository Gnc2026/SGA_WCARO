# Plan de Implementacion

## Fase 0 - Fundacion tecnica
1. Definir stack final (Laravel recomendado por velocidad de entrega y ecosistema).
2. Configurar repositorio, CI, linters, convenciones de ramas.
3. Configurar PostgreSQL, Redis y almacenamiento de evidencias.

## Fase 1 - Seguridad y maestros
1. Autenticacion (JWT/Sanctum segun stack).
2. RBAC y politicas por rol + alcance por contrato.
3. CRUD: usuarios, contratos, almacenes, categorias y productos.

## Fase 2 - Solicitudes y aprobaciones
1. Crear solicitud por asistente con detalle de items.
2. Bandeja residente: aprobar/rechazar.
3. Bandeja administrador: aprobar total/parcial/rechazar.
4. Historial de eventos y auditoria por cambio de estado.

## Fase 3 - Compras y recepcion central
1. Comprador convierte items aprobados en ordenes de compra.
2. Recepcion en almacen central con control de conformidad.
3. Registro de incidencias con evidencia fotografica.

## Fase 4 - Despacho y recepcion obra
1. Preparacion de despacho central a obra.
2. Confirmacion de salida y transito.
3. Recepcion en obra (aceptacion/rechazo parcial con evidencias).

## Fase 5 - Inventario, kardex y reportes
1. Motor de movimientos de inventario inmutable.
2. Kardex por producto/almacen/periodo.
3. Dashboard ejecutivo y reportes exportables (Excel/PDF).

## Fase 6 - Alertas y optimizacion
1. Alertas de stock minimo y retrasos de flujo.
2. Alertas de incidencias recurrentes.
3. Optimizar consultas y particion de tablas historicas si aplica.

## Criterios de aceptacion MVP
- Trazabilidad completa desde solicitud hasta recepcion final.
- Aprobaciones parciales funcionales.
- Incidencias con evidencia obligatoria en rechazos.
- Control de stock consistente sin saldos negativos.
- Dashboard operativo basico por rol.

## Riesgos y mitigacion
- Riesgo: complejidad de estados.
Mitigacion: maquina de estados centralizada con pruebas.

- Riesgo: inconsistencias de inventario.
Mitigacion: transacciones ACID + kardex inmutable.

- Riesgo: baja adopcion en obra.
Mitigacion: UI simple, mobile-first en recepciones y fotos.

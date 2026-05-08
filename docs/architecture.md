# Arquitectura Objetivo

## 1) Contexto
Plataforma web para gestionar abastecimiento de materiales entre un almacen central y multiples almacenes de obra, con trazabilidad total y aprobaciones jerarquicas.

## 2) Dominios modulares
1. Identidad y Acceso
2. Contratos y Almacenes
3. Catalogo de Productos
4. Solicitudes
5. Aprobaciones
6. Compras
7. Recepcion
8. Despacho
9. Transferencias
10. Inventario y Kardex
11. Evidencias
12. Notificaciones
13. Reportes
14. Auditoria

## 3) Arquitectura logica
- Frontend SPA: UI por rol, paneles, formularios, tabla de trazabilidad.
- API Backend modular (monolito modular inicialmente).
- Base de datos relacional (PostgreSQL).
- Object storage para evidencias (fotos, PDFs).
- Cola de trabajos para notificaciones, auditoria y procesos pesados.

## 4) Modelo de permisos
RBAC con alcance:
- Rol global: gerente/admin.
- Rol por contrato/almacen: asistente, residente, almacen_obra.
- Rol funcional: comprador, almacen_central.

Regla: toda accion valida `rol + alcance + estado actual del flujo`.

## 5) Flujos de estado

### Solicitud
`DRAFT -> PENDIENTE_RESIDENTE -> RECHAZADA_RESIDENTE | PENDIENTE_ADMIN -> RECHAZADA_ADMIN | APROBADA_TOTAL | APROBADA_PARCIAL`

### Compra
`PENDIENTE_COMPRA -> EN_GESTION -> ORDENADA -> RECIBIDA_CENTRAL | OBSERVADA`

### Recepcion Central
`PENDIENTE_RECEPCION -> RECEPCION_PARCIAL | RECEPCION_COMPLETA | RECHAZADA`

### Despacho a Obra
`PENDIENTE_DESPACHO -> DESPACHO_PARCIAL | DESPACHO_COMPLETO -> EN_TRANSITO -> RECEPCION_OBRA_PARCIAL | RECEPCION_OBRA_COMPLETA | RECEPCION_OBRA_RECHAZADA`

### Transferencia entre almacenes
`SOLICITADA -> APROBADA -> EN_TRANSITO -> RECIBIDA | RECHAZADA`

## 6) Eventos de trazabilidad (obligatorios)
Cada cambio relevante registra evento:
- `SOLICITUD_CREADA`
- `SOLICITUD_APROBADA_RESIDENTE`
- `SOLICITUD_APROBADA_ADMIN_PARCIAL`
- `COMPRA_GENERADA`
- `RECEPCION_CENTRAL_CONFIRMADA`
- `DESPACHO_ENVIADO`
- `RECEPCION_OBRA_RECHAZADA_CON_EVIDENCIA`

Estructura minima del evento:
- quien (usuario, rol)
- cuando (timestamp UTC)
- donde (contrato, almacen)
- que (entidad, id, accion)
- antes/despues (estado y cantidades)
- evidencia vinculada (opcional/obligatoria segun caso)

## 7) Integridad de inventario
- Tabla de movimientos inmutable (kardex).
- Saldo calculado por suma de movimientos (no editar saldos manualmente).
- Soporte para reserva de stock y comprometido.
- Bloqueo de despacho si stock disponible < solicitado/aprobado.

## 8) Evidencias fotograficas
Casos obligatorios:
- Rechazo de recepcion en almacen central.
- Rechazo de recepcion en almacen obra.
- Productos danados, incompletos o incorrectos.

Metadatos:
- tipo de incidencia
- comentario
- fotos (1..n)
- geolocalizacion opcional futura

## 9) Indicadores del dashboard
- Solicitudes por estado y contrato.
- Tiempo promedio de aprobacion.
- Tiempo promedio de abastecimiento (solicitud a recepcion obra).
- Nivel de servicio (% despacho completo).
- Incidencias por proveedor/almacen.
- Rotacion de inventario central y por obra.
- Top materiales con mayor consumo.

## 10) Escalabilidad futura
- Multiempresa (tenant_id en entidades maestras y transaccionales).
- App movil para recepcion y evidencia en campo.
- Integracion con ERP/contabilidad.
- OCR y vision para validacion de guias/facturas.

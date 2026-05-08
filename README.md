# SGA WCARO - Sistema de Gestion de Almacenes para Construccion

Aplicacion web para centralizar y controlar el flujo logistico de materiales entre almacen central y almacenes de obra, con trazabilidad completa, aprobaciones jerarquicas, control de stock y evidencias fotograficas.

## Stack confirmado
- Backend/Web: Laravel 12 (PHP)
- Frontend: Blade + HTML/CSS/JS (puede evolucionar a Vue/React despues)
- Base de datos objetivo: PostgreSQL (o MySQL/MariaDB en hosting compartido)

## Estructura del repo
- `app/`: proyecto Laravel principal
- `db/schema.sql`: modelo de datos de negocio inicial
- `docs/architecture.md`: arquitectura y flujos
- `docs/implementation-plan.md`: plan por fases
- `docs/hosting-laravel.md`: guia de despliegue en hosting compartido

## Objetivo funcional
Controlar solicitudes, compras, recepcion, despacho, transferencias e inventario en tiempo real para multiples contratos de obra.

## Estado actual
- Laravel inicializado y operativo en `app/`.
- Modelo de datos de negocio definido en SQL.
- Arquitectura y roadmap definidos para ejecutar por fases.

## Ejecutar en local
1. Ir a `app/`
2. Configurar `.env`
3. Ejecutar:
   - `composer install`
   - `php artisan key:generate`
   - `php artisan migrate`
   - `php artisan serve`

## Proximo hito
Implementar Fase 1: autenticacion, roles/permisos y maestros (usuarios, contratos, almacenes, productos).

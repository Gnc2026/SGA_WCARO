# Despliegue Laravel en Hosting Compartido

Este proyecto usa Laravel en la carpeta `app/`.

## Requisitos minimos de hosting
- PHP 8.2 o superior
- Extensiones comunes de Laravel habilitadas (`mbstring`, `openssl`, `pdo`, `tokenizer`, `xml`, `ctype`, `json`, `fileinfo`, `bcmath` recomendable)
- MySQL 8+ o MariaDB 10.5+
- Acceso a `composer` (ideal por SSH; alternativa: build local y subir `vendor/`)

## Estructura recomendada en hosting
Opcion segura:
- `public_html/` apuntando al contenido de `app/public`
- codigo Laravel fuera de `public_html` (por ejemplo `~/sga_wcaro_app`)

Si tu hosting no permite cambiar document root:
1. Copia contenido de `app/public` dentro de `public_html`.
2. Edita `index.php` para corregir rutas a `../sga_wcaro_app/vendor/autoload.php` y `../sga_wcaro_app/bootstrap/app.php`.
3. Mantiene todo el resto del proyecto fuera de carpeta publica.

## Pasos de despliegue
1. Subir codigo a servidor.
2. En `app/.env` configurar DB, APP_URL y APP_ENV.
3. Ejecutar:
   - `composer install --no-dev --optimize-autoloader`
   - `php artisan key:generate --force` (solo primera vez)
   - `php artisan migrate --force`
   - `php artisan config:cache`
   - `php artisan route:cache`
   - `php artisan view:cache`
4. Dar permisos de escritura a:
   - `storage/`
   - `bootstrap/cache/`

## Notas operativas
- Para colas y notificaciones, en hosting basico usar `database` queue + cron:
  - `* * * * * php /ruta/app/artisan schedule:run`
- Para evidencias fotograficas:
  - inicio rapido: disco `public` local.
  - produccion recomendada: S3/compatible.

## Seguridad minima
- `APP_DEBUG=false` en produccion.
- Usar HTTPS.
- Rotar credenciales y no versionar `.env`.

# Configurar la sincronización

La sincronización (v0.2, [ADR 0007](../adr/0007-shared-countdown-with-supabase.md)) mantiene un solo contador, los ajustes y el historial en todos los dispositivos que entran con el mismo correo. Necesita un proyecto de Supabase. Sin él, la app funciona como antes, cada dispositivo por su cuenta.

## 1. Crear el proyecto

1. Crea un proyecto gratuito en [supabase.com](https://supabase.com).
2. En **SQL Editor**, pega el contenido de [`supabase/migrations/20261211000000_sync.sql`](../../supabase/migrations/20261211000000_sync.sql) y ejecútalo. Crea las tablas, las políticas de seguridad por fila (cada cuenta ve solo sus datos), las funciones de subida y la publicación en tiempo real.

## 2. Entrar con un código por correo

La app pide un correo y después el código que Supabase envía a ese correo; no hay contraseña.

1. **Authentication → Sign In / Providers → Email**: déjalo activado.
2. **Authentication → Emails → Templates**: en **Confirm signup** (primera vez) y en **Magic link** (las siguientes), muestra el código, por ejemplo:

   ```html
   <h2>Off Screen</h2>
   <p>Tu código para entrar: <strong>{{ .Token }}</strong></p>
   ```

   Sin `{{ .Token }}` el correo solo trae un enlace, que la app no usa.

El plan gratuito envía pocos correos por hora con el servidor de correo de Supabase: suficiente para una persona. Para más, configura un SMTP propio.

## 3. Conectar la app

1. En **Project Settings → API Keys**, copia la URL del proyecto y la clave **publishable**. Esa clave puede ser pública: la seguridad la dan las políticas del paso 1. Nunca uses la clave secreta en la app.
2. Copia `app/supabase.example.json` a `app/supabase.json` (git lo ignora) y complétalo.
3. Compila o ejecuta con el archivo:

   ```
   cd app
   flutter run -d windows --dart-define-from-file=supabase.json
   flutter build windows --release --dart-define-from-file=supabase.json
   flutter build apk --release --dart-define-from-file=supabase.json
   ```

4. En la app: **Ajustes → Sincronizar dispositivos**, escribe el correo y el código. Haz lo mismo en cada dispositivo con el mismo correo.

## Cómo se comporta

- Gana el cambio más reciente: los ajustes y el contador cambiados en un dispositivo reemplazan los del servidor, salvo que el servidor tenga un cambio más nuevo. El historial solo se suma; un descanso que dos dispositivos mostraron a la vez cuenta una sola vez.
- Las apps abiertas se enteran de los cambios al instante (tiempo real) y además revisan cada 5 minutos y al volver al primer plano. Sin conexión la app sigue funcionando y sube los cambios después.
- Un descanso que otro dispositivo completa, pospone o salta cierra aquí la pantalla de descanso.
- En Android con la app cerrada no hay mensajes push (decidido por ahora): el celular se pone al día al abrir la app. Un descanso mostrado sobre otras apps (capa) todavía no se cierra cuando otro dispositivo lo termina.
- Los proyectos gratuitos de Supabase se pausan tras una semana sin uso; se reactivan desde el panel.

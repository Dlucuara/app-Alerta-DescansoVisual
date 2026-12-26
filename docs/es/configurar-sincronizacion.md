# Configurar la sincronización

La sincronización (v0.2, [ADR 0007](../adr/0007-shared-countdown-with-supabase.md)) mantiene un solo contador, los ajustes y el historial en todos los dispositivos que entran con el mismo correo. Necesita un proyecto de Supabase. Sin él, la app funciona como antes, cada dispositivo por su cuenta.

## 1. Crear el proyecto

1. Crea un proyecto gratuito en [supabase.com](https://supabase.com).
2. En **SQL Editor**, pega el contenido de [`supabase/migrations/20261211000000_sync.sql`](../../supabase/migrations/20261211000000_sync.sql) y ejecútalo. Crea las tablas, las políticas de seguridad por fila (cada cuenta ve solo sus datos), las funciones de subida y la publicación en tiempo real.
3. Después ejecuta, en orden, los demás archivos de [`supabase/migrations/`](../../supabase/migrations/): `20261212000000_push_tokens.sql` (push, paso 4), `20261213000000_away_outcome.sql` (permite que el historial registre el tiempo lejos del computador; sin él, el historial deja de sincronizarse en cuanto haya una entrada así), `20261221000000_limits.sql` (límites por cuenta: tamaño de los datos, como máximo 10 dispositivos con push y 30 llamadas por minuto a `notify-devices`) y `20261222000000_limits_fixes.sql` (como máximo 100.000 entradas de historial por cuenta, y se rechazan los cambios fechados más de un día en el futuro). `20261223000000_delete_account.sql` permite borrar la cuenta desde la app (RF-20). Por último, `20261224000000_realtime_no_deletes.sql` hace que Realtime deje de anunciar las filas borradas, que la seguridad por filas no cubre.

## 2. Entrar con un código por correo

La app pide un correo y después el código que Supabase envía a ese correo; no hay contraseña.

1. **Authentication → Sign In / Providers → Email**: déjalo activado y pon **Email OTP Length** en **6** (la app muestra seis recuadros).
2. **Authentication → Emails → Templates**: en **Confirm signup** (primera vez) y en **Magic link** (las siguientes), muestra el código, por ejemplo:

   ```html
   <h2>Off Screen</h2>
   <p>Tu código para entrar: <strong>{{ .Token }}</strong></p>
   ```

   Sin `{{ .Token }}` el correo solo trae un enlace, que la app no usa.

Si tus usuarios hablan idiomas distintos, usa un texto corto con ambos: la plantilla es la misma para todos.

Para editar las plantillas, y para enviar a personas fuera de tu equipo de Supabase, hace falta un servicio de correo propio en **Authentication → Emails → SMTP Settings**. Opciones gratuitas:

| | A quién le llega el código | Remitente |
| --- | --- | --- |
| [Resend](https://resend.com), sin dominio | Solo a tu correo de Resend | `onboarding@resend.dev` |
| [Brevo](https://www.brevo.com), sin dominio | A cualquiera; unos 300 correos al día | Brevo cambia tu dirección por una suya, así que más correos pueden caer en spam |
| Cualquiera de los dos, con dominio propio | A cualquiera | `no-reply@` tu dominio: lo más fiable |

**Brevo sin dominio:** crea una cuenta y, en **Senders, Domains & Dedicated IPs**, agrega un remitente con un correo tuyo y confírmalo con el código que te envían. En **Settings → SMTP & API → SMTP**, genera una clave SMTP. En Supabase pon host `smtp-relay.brevo.com`, puerto `587`, usuario el login que muestra esa página de Brevo, contraseña la clave SMTP y como remitente el correo que confirmaste. Es posible que Brevo tenga que aprobar la cuenta nueva antes de enviar.

**Resend:** crea una API key y pon host `smtp.resend.com`, puerto `465`, usuario `resend` y contraseña la API key.

Después revisa **Authentication → Rate Limits**: con un servicio propio, Supabase empieza en 30 correos por hora para todo el proyecto. Prueba con un correo que no sea el tuyo y mira también en spam.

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

## 4. Push al celular (opcional)

Sin push, un celular con la app cerrada o dormido solo se pone al día al abrir la app. Con push, un cambio hecho en otro dispositivo le llega al instante.

1. En la [consola de Firebase](https://console.firebase.google.com), crea un proyecto y añade una app Android con el paquete `com.dlucuara.descansovisual`. Descarga `google-services.json` en `app/android/app/` (git lo ignora). Sin él la app se compila sin push.
2. **Firebase → Configuración del proyecto → Cuentas de servicio → Generar nueva clave privada**: guarda el JSON descargado en privado (fuera de git).
3. En Supabase, **SQL Editor**: ejecuta [`supabase/migrations/20261212000000_push_tokens.sql`](../../supabase/migrations/20261212000000_push_tokens.sql).
4. **Edge Functions → Secrets**: añade `FCM_SERVICE_ACCOUNT` con todo el contenido del JSON del paso 2.
5. **Edge Functions → Deploy a new function → Via Editor**: llámala `notify-devices`, pega [`supabase/functions/notify-devices/index.ts`](../../supabase/functions/notify-devices/index.ts) y despliégala. (O con la CLI: `npx supabase functions deploy notify-devices --project-ref <project-ref>`.)
6. Vuelve a instalar la app en el celular y ábrela una vez con la sesión iniciada, para que suba su token de push.

Cuando cambie `index.ts`, vuelve a desplegar la función, a la vez que instalas la app nueva: un celular solo sigue los push que traen la cuenta que los envía, y es la función la que la añade. Ejecuta `20261221000000_limits.sql` antes de desplegar la función actual: llama a `allow_notify`, que se define ahí, y falla sin ella.

## 5. CAPTCHA (antes de publicar la app)

Sin él, un programa puede agotar los correos por hora y dejar a todos sin poder entrar ([ADR 0012](../adr/0012-captcha-in-the-browser.md)). Sigue el orden: una vez activado en Supabase, una versión de la app sin él no puede pedir códigos. Las sesiones abiertas siguen funcionando.

1. En GitHub, **Settings → Pages → Source: GitHub Actions**. El workflow `Pages` publica [`site/`](../../site/) con cada push a `main` que la cambie. La página queda en `https://<usuario>.github.io/<repositorio>/captcha/`.
2. En [Cloudflare](https://dash.cloudflare.com), **Turnstile → Add widget**: hostname `<usuario>.github.io`, modo **Managed**. Copia la **site key** y la **secret key**.
3. Pon la site key en `data-sitekey`, en [`site/captcha/index.html`](../../site/captcha/index.html) (es pública), y haz push. La que trae el repositorio es la de este proyecto y solo funciona en su propia página.
4. Pon en `CAPTCHA_URL`, en `app/supabase.json`, la dirección de la página; compila la app e instálala en todos los dispositivos.
5. En Supabase, [**Authentication → Bot and Abuse Protection**](https://supabase.com/dashboard/project/_/auth/protection) → **Enable CAPTCHA protection**: elige Turnstile y pega la **secret key**. Va solo ahí, nunca en el repositorio ni en la app.
6. Cierra sesión en un dispositivo y vuelve a entrar.

El mismo sitio tiene la [política de privacidad](../../site/privacy/index.html) y la [página para borrar la cuenta](../../site/delete-account/index.html). Indican el contacto y los servicios de este proyecto: cámbialos, y también la dirección en `app/lib/platform/links.dart`, si publicas tu propia copia. Para borrar una cuenta pedida por correo, comprueba primero que la petición llega desde su dirección y luego, en Supabase, **Authentication → Users**, borra el usuario; sus datos se borran con él.

## Cómo se comporta

- Gana el cambio más reciente: los ajustes y el contador cambiados en un dispositivo reemplazan los del servidor, salvo que el servidor tenga un cambio más nuevo. El historial solo se suma; un descanso que dos dispositivos mostraron a la vez cuenta una sola vez.
- Las apps abiertas se enteran de los cambios al instante (tiempo real) y además revisan cada 5 minutos y al volver al primer plano. Sin conexión la app sigue funcionando y sube los cambios después.
- Un descanso que empieza en un dispositivo (al tocar o con "Empezar descanso ahora") aparece en los demás por el tiempo que le queda. Si se completa, pospone o salta en uno, se cierra en los demás, también la capa de Android.
- Las apps siguen escuchando en segundo plano (bandeja de Windows, Android mientras la app sigue viva). Con el push configurado (paso 4), un celular con la app cerrada o dormido también sigue cada cambio al instante: muestra o termina el descanso y programa el siguiente. Sin él, el celular se pone al día al abrir la app.
- Un celular solo sigue los push que envía la cuenta con la que tiene la sesión iniciada. Al cerrar sesión borra su token de push e ignora los push de la cuenta, también si cierra sesión sin conexión.
- Se ignora un cambio fechado más de un día en el futuro, porque ganaría a todos los posteriores. Si un dispositivo no sincroniza, revisa su fecha y hora.
- Los proyectos gratuitos de Supabase se pausan tras una semana sin uso; se reactivan desde el panel.

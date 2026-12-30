# Fichas de las tiendas

> 🇬🇧 [Read in English](../en/store-listing.md)

Qué piden Google Play y Microsoft Store, y qué responder. Comprobado con sus páginas de ayuda el 2026-12-26; los formularios cambian, así que lee cada pregunta antes de responder.

## Textos

Un archivo por idioma en [`store/listing/`](../../store/listing): título, descripción corta, descripción completa, características y palabras clave. Google Play usa los tres primeros; Microsoft Store usa los cuatro últimos, y su título es el nombre reservado allí. `test/store_listing_test.dart` comprueba los límites.

El último párrafo dice que la app no es un dispositivo médico. Google lo exige en las apps de salud: no lo quites. Los textos en portugués, francés, alemán e italiano no los ha revisado un nativo.

## Imágenes

Git las ignora; genéralas de nuevo cuando cambie la interfaz. Desde `app/`, en Windows:

```
flutter test tool/store_images_test.dart
py tool/store_images.py
```

Quedan en `store/images/`: son las pantallas de la app con datos de ejemplo.

| Archivo | Tamaño | Uso |
| --- | --- | --- |
| `<idioma>/phone-1` a `phone-5` | 1080 × 1920 | Google Play, celular |
| `<idioma>/pc-1` a `pc-4` | 1920 × 1080 | Microsoft Store |
| `<idioma>/feature-graphic.png` | 1024 × 500 | Banner de Google Play |
| `google-play-icon.png` | 512 × 512 | Icono de Google Play |
| `microsoft-store-icon.png` | 300 × 300 | Icono de Microsoft Store |

## Las dos tiendas

| Campo | Respuesta |
| --- | --- |
| Categoría | Salud y bienestar (Health & Fitness) |
| Política de privacidad | `https://dlucuara.github.io/app-Alerta-DescansoVisual/privacy/` |
| Contacto | El correo de la política de privacidad |
| Anuncios, compras | No tiene |
| Clasificación por edad | Sin violencia, sexo, apuestas, drogas ni contacto entre usuarios. Tiene inicio de sesión opcional y no comparte la ubicación |

## Google Play

Las respuestas que lee el equipo de revisión están en inglés para copiarlas.

### Seguridad de los datos

| Pregunta | Respuesta |
| --- | --- |
| Recopila o comparte datos | Recopila, solo si el usuario inicia sesión. No comparte: los servicios de la política de privacidad los tratan por cuenta de la app |
| Cifrados en tránsito | Sí |
| El usuario puede pedir que se borren | Sí: `https://dlucuara.github.io/app-Alerta-DescansoVisual/delete-account/` |
| Dirección de correo | Se recopila, opcional. Funciones de la app, gestión de la cuenta |
| Identificadores de usuario (id de la cuenta) | Se recopila, opcional. Funciones de la app, gestión de la cuenta |
| Identificadores de dispositivo u otros (id del dispositivo, instalación de Firebase y token de push) | Se recopila, opcional. Funciones de la app |
| Otras acciones (historial, contador y ajustes de descanso) | Se recopila, opcional. Funciones de la app |

Ninguno se trata de forma efímera: se guardan.

### Apps de salud

Declara **Stress Management, Relaxation, Mental Acuity** si el formulario no tiene nada más cercano a los avisos de descanso. "Vision care" está dentro de la gestión de enfermedades, que la app no hace. No es un dispositivo médico regulado.

### Permisos

**Servicio en primer plano, uso especial.** Google pregunta qué hace, qué pasa si se retrasa o se interrumpe, y pide un video.

> Off Screen reminds people to rest their eyes. When a break starts, this service keeps a timed break screen over other apps until it ends (5 minutes by default). The user turns this on in Settings and grants "Display over other apps". A notification shows while it runs, holding a button for 3 seconds ends it, and incoming calls are never covered. No other service type covers a timed rest screen. If the service is delayed, the break starts late; if it is interrupted, the screen closes and the break is lost.

**Mostrar sobre otras apps**, si preguntan:

> Used only during a break, to cover other apps so the user really rests. It cannot read what they show. Without the permission the app sends notifications instead.

**Alarmas y recordatorios** (`SCHEDULE_EXACT_ALARM`), si preguntan:

> Breaks are due at an exact time that the user chooses. Without the permission they may arrive late.

**Video** (unos 30 s, en un celular): abre Ajustes > Este dispositivo, activa el bloqueo y da el permiso; toca "Empezar descanso ahora"; ve a otra app, que sigue tapada; mantén pulsado el botón para salir. Súbelo a YouTube como no listado.

### Inicio de sesión para la revisión

Google pide datos de acceso que se puedan usar varias veces y no dependan de un código de un solo uso, así que hay una cuenta de prueba con contraseña ([ADR 0013](../adr/0013-test-account-with-password.md)). Para prepararla:

1. Elige un correo tuyo que no tenga cuenta en Off Screen, como un alias (`nombre+review@gmail.com`), y una contraseña larga y aleatoria.
2. En Supabase, **Authentication → Users → Add user → Create new user**: escribe los dos y deja activado **Auto Confirm User**.
3. Pon el correo en `REVIEW_EMAIL`, en `app/supabase.json`. La contraseña, nunca.
4. Compila la app, entra con esa cuenta y comprueba que pide la contraseña.
5. En Play Console, **Contenido de la aplicación → Datos de acceso**, escribe el correo, la contraseña y estas instrucciones:

> Everything works without an account except syncing between devices. To test it: Settings (gear icon) > "Sync devices", type the email below and tap "Send code". The app asks for the password: no code is needed for this account. Then a check that you are a person may open in the browser; it returns to the app by itself. Please do not use "Delete my account" with this account.

El correo se puede leer en la app publicada: usa esa cuenta solo para esto. Si alguien la borra, repite el paso 2.

### Público objetivo

13 años o más, como en la política de privacidad. Las edades menores de 13 obligan a cumplir la política de Familias.

### Antes de producción

Una cuenta personal nueva necesita una prueba cerrada con 12 probadores o más, apuntados durante 14 días seguidos.

## Microsoft Store

- El registro para particulares es gratis y comprueba tu identidad.
- Paquete: un MSIX, que firma la tienda. Ver [Publicar en Microsoft Store](publicar-windows.md).
- `runFullTrust`, si preguntan: "Desktop app built with Flutter. It needs the system tray, startup with Windows, and to know when the user is away or busy, so that breaks do not interrupt."

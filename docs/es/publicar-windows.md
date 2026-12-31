# Publicar en Microsoft Store

> 🇬🇧 [Read in English](../en/microsoft-store.md)

La app se sube como paquete MSIX. La firma la tienda, así que no hace falta un certificado. El porqué: [ADR 0014](../adr/0014-microsoft-store-package.md).

## 1. Reservar el nombre (una vez)

1. Crea una cuenta de desarrollador individual desde [storedeveloper.microsoft.com](https://storedeveloper.microsoft.com): **Get started for free** y luego **Individual developer**, con una cuenta personal de Microsoft. Es gratis. La portada de Partner Center ofrece otros programas, no este.
2. Crea una app de tipo MSIX y reserva el nombre. "Off Screen" a secas estaba ocupado, así que es "Off Screen: eye breaks".
3. Abre **Identidad del producto** y copia sus valores en `msix_config`, en `app/pubspec.yaml`:

| Partner Center | `msix_config` |
| --- | --- |
| Package/Identity/Name | `identity_name` |
| Package/Identity/Publisher | `publisher` |
| Package/Properties/PublisherDisplayName | `publisher_display_name` |

Ya está hecho: el repositorio tiene los valores reales, que son públicos. `display_name` debe ser un nombre reservado para la app.

## 2. Compilar

Si Off Screen se está ejecutando desde la carpeta `build`, ciérrala antes (icono de la bandeja > Salir). Desde `app/`:

```
Remove-Item build\flutter_assets\kernel_blob.bin -ErrorAction SilentlyContinue
dart run msix:create
```

Crea `build/msix/off-screen.msix`, con sincronización gracias a `supabase.json`. Sin ese archivo la compilación falla. La primera línea quita un resto de `flutter run` que contiene el código fuente y haría el paquete más del doble de grande (lo correcto son unos 22 MB).

Antes de cada subida, aumenta uno de los tres primeros números de `version` en `pubspec.yaml`. La tienda se reserva el cuarto, así que el número tras el `+` aquí no cuenta.

## 3. Probarlo antes de subirlo

El paquete no está firmado, así que no se instala con doble clic. Con el modo de desarrollador de Windows activado, descomprímelo y regístralo, desde `app/` en PowerShell:

```
Copy-Item build\msix\off-screen.msix build\msix\off-screen.zip
Expand-Archive build\msix\off-screen.zip build\msix\test -Force
Add-AppxPackage -Register build\msix\test\AppxManifest.xml
```

Abre Off Screen desde el menú Inicio y comprueba:

- Una pausa muestra su notificación y su pantalla.
- Arranca en la bandeja al volver a iniciar sesión en Windows, y el interruptor de Ajustes lo apaga.
- Se puede iniciar sesión en la sincronización, con el CAPTCHA en el navegador.

Usa los datos de `%APPDATA%\DescansoVisual` si esa carpeta existe. Para quitarla, desinstálala desde el menú Inicio.

## 4. Subir

En Partner Center, abre la app y pulsa **Iniciar envío**. Comprobado con [la guía de Microsoft](https://learn.microsoft.com/en-us/windows/apps/publish/publish-your-app/msix/create-app-submission) el 2026-12-30.

| Página | Qué poner |
| --- | --- |
| Precios y disponibilidad | Precio: **Gratis**. El resto, como está: todos los mercados, público, lo antes posible |
| Propiedades | Categoría: **Salud y forma física**. Información personal: **Sí**, con la política de privacidad `https://dlucuara.github.io/app-Alerta-DescansoVisual/privacy/`. Contacto de soporte: el correo público de esa política |
| Clasificación por edades | Una utilidad, sin violencia, sexo, drogas, apuestas, compras, contacto entre usuarios ni ubicación compartida. Lee cada pregunta y responde la verdad |
| Paquetes | `app/build/msix/off-screen.msix`, solo para escritorio de Windows |
| Descripciones de la Store | Los textos de [`store/listing/`](../../store/listing), y `pc-1` a `pc-4` y el icono de `store/images/`. Ver [Fichas de las tiendas](fichas-tiendas.md) |
| Opciones de envío | Los dos textos de abajo |

**Capacidades restringidas**, `runFullTrust`:

> Off Screen is a Win32 desktop app built with Flutter, packaged as MSIX, so it runs with full trust. It needs it to show an icon in the system tray, to bring the break screen to the front when a break is due, and to know the time since the last input and whether the user is in a call or a presentation, so that breaks do not interrupt. It does not need administrator rights.

**Notas para la certificación**. El correo y la contraseña de la [cuenta de prueba](fichas-tiendas.md) no van en el texto: añádelos en **Credenciales**, con los nombres `Email` y `Password`.

> The app works without an account. Closing the window keeps it in the system tray, next to the clock; use "Quit" in the tray menu to close it. To see a break, press "Start" and then "Start break now". An account is only for syncing between devices. To test it: Settings (gear icon) > "Sync devices", type the email from the credentials and tap "Send code". The app asks for the password: no code is needed for this account. Then a check that you are a person may open in the browser; it returns to the app by itself. Please do not use "Delete my account" with this account.

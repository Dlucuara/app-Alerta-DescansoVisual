# Publicar en Microsoft Store

> 🇬🇧 [Read in English](../en/microsoft-store.md)

La app se sube como paquete MSIX. La firma la tienda, así que no hace falta un certificado. El porqué: [ADR 0014](../adr/0014-microsoft-store-package.md).

## 1. Reservar el nombre (una vez)

1. Crea una cuenta de desarrollador individual desde [storedeveloper.microsoft.com](https://storedeveloper.microsoft.com): **Get started for free** y luego **Individual developer**, con una cuenta personal de Microsoft. Es gratis. La portada de Partner Center ofrece otros programas, no este.
2. Crea una app de tipo MSIX y reserva el nombre "Off Screen".
3. Abre **Identidad del producto** y copia sus valores en `msix_config`, en `app/pubspec.yaml`:

| Partner Center | `msix_config` |
| --- | --- |
| Package/Identity/Name | `identity_name` |
| Package/Identity/Publisher | `publisher` |
| Package/Properties/PublisherDisplayName | `publisher_display_name` |

Los valores del repositorio son provisionales hasta entonces, y la tienda rechaza un paquete hecho con ellos. Los reales son públicos, así que se pueden subir al repositorio. Si el nombre está ocupado, `display_name` debe ser el nombre que reserves.

## 2. Compilar

Si Off Screen se está ejecutando desde la carpeta `build`, ciérrala antes (icono de la bandeja > Salir). Desde `app/`:

```
dart run msix:create
```

Crea `build/msix/off-screen.msix`, con sincronización gracias a `supabase.json`. Sin ese archivo la compilación falla.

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

Sube el `.msix` en **Paquetes** y rellena el resto con [la ficha de la tienda](fichas-tiendas.md#microsoft-store).

# Publicar en Android

> 🇬🇧 [Read in English](../en/android-release.md)

La versión release se firma con una **clave de subida** que solo tiene el dueño de la app. Con Play App Signing, Google guarda la clave que firma la app que instala la gente; la de subida solo demuestra quién envía cada versión, y Google puede cambiarla si se pierde.

## 1. Crear la clave (una vez)

Desde la raíz del repositorio, en una terminal:

```
powershell -ExecutionPolicy Bypass -File app\android\create-upload-key.ps1
```

Pide dos veces una contraseña nueva, de 12 caracteres o más, y no la muestra. Crea:

| Archivo | Qué es |
| --- | --- |
| `%USERPROFILE%\keys\offscreen-upload.jks` | La clave, fuera del repositorio |
| `app/android/key.properties` | Dónde está la clave, y su contraseña. Git lo ignora |

Guarda una copia del archivo `.jks` y de su contraseña en un lugar seguro fuera del PC, como un gestor de contraseñas. No los pongas nunca en el repositorio ni en un chat.

Si alguno de los dos archivos ya existe, el script no cambia nada.

## 2. Compilar

Desde `app/`:

```
flutter build apk --release --dart-define-from-file=supabase.json
flutter build appbundle --release --dart-define-from-file=supabase.json
```

El APK (`build/app/outputs/flutter-apk/app-release.apk`) es para instalar a mano. El bundle (`build/app/outputs/bundle/release/app-release.aab`) es para Google Play. Antes de cada subida, aumenta el número que va después de `+` en `version` de `pubspec.yaml`.

Sin `key.properties`, el APK se firma con la clave de depuración y el bundle no se compila.

## 3. Cambio de clave en un celular

Android no actualiza una app firmada con otra clave. La primera vez, desinstala la app anterior e instala la nueva. Eso borra los ajustes y el historial de ese celular; lo que estaba sincronizado vuelve al iniciar sesión.

La app de Google Play lleva la firma de Google, así que cambiar entre ella y un APK compilado aquí también obliga a desinstalar.

## 4. Si se pierde la clave de subida

Con Play App Signing activado, pide una nueva en Play Console, en los ajustes de firma de la app. Aparta los archivos anteriores, crea otra clave con el paso 1 y envía su certificado:

```
keytool -export -rfc -keystore "$env:USERPROFILE\keys\offscreen-upload.jks" -alias upload -file upload_certificate.pem
```

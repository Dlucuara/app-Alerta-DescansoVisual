# Android release

> 🇪🇸 [Leer en español](../es/publicar-android.md)

The release is signed with an **upload key** that only the owner has. With Play App Signing, Google keeps the key that signs the app people install; the upload key only proves who sends each version, and Google can replace it if it is lost.

## 1. Create the key (once)

From the root of the repository, in a terminal:

```
powershell -ExecutionPolicy Bypass -File app\android\create-upload-key.ps1
```

It asks twice for a new password, of 12 or more characters, and does not show it. It creates:

| File | What it is |
| --- | --- |
| `%USERPROFILE%\keys\offscreen-upload.jks` | The key, outside the repository |
| `app/android/key.properties` | Where the key is, and its password. Git ignores it |

Keep a copy of the `.jks` file and its password somewhere safe outside the PC, such as a password manager. Never put them in the repository or in a chat.

If either file already exists, the script changes nothing.

## 2. Build

From `app/`:

```
flutter build apk --release --dart-define-from-file=supabase.json
flutter build appbundle --release --dart-define-from-file=supabase.json
```

The APK (`build/app/outputs/flutter-apk/app-release.apk`) is to install by hand. The bundle (`build/app/outputs/bundle/release/app-release.aab`) is for Google Play. Raise the number after `+` in `version` of `pubspec.yaml` before each upload.

Without `key.properties` the APK is signed with the debug key and the bundle is not built.

## 3. Change of key on a phone

Android does not update an app signed with another key. The first time, uninstall the old app and install the new one. This deletes the settings and history on that phone; what was synced comes back after signing in.

The app from Google Play has Google's signature, so changing between it and an APK built here also needs an uninstall.

## 4. If the upload key is lost

With Play App Signing on, ask for a new one in the Play Console, in the app signing settings. Move the old files away, create another key with step 1 and send its certificate:

```
keytool -export -rfc -keystore "$env:USERPROFILE\keys\offscreen-upload.jks" -alias upload -file upload_certificate.pem
```

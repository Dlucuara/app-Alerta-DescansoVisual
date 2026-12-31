# Microsoft Store release

> 🇪🇸 [Leer en español](../es/publicar-windows.md)

The app is uploaded as an MSIX package. The store signs it, so no certificate is needed. Why: [ADR 0014](../adr/0014-microsoft-store-package.md).

## 1. Reserve the name (once)

1. Create an individual developer account from [storedeveloper.microsoft.com](https://storedeveloper.microsoft.com): **Get started for free**, then **Individual developer**, with a personal Microsoft account. It is free. The Partner Center home page offers other programs, not this one.
2. Create an app of type MSIX and reserve the name. "Off Screen" alone was taken, so it is "Off Screen: eye breaks".
3. Open **Product identity** and copy its values into `msix_config`, in `app/pubspec.yaml`:

| Partner Center | `msix_config` |
| --- | --- |
| Package/Identity/Name | `identity_name` |
| Package/Identity/Publisher | `publisher` |
| Package/Properties/PublisherDisplayName | `publisher_display_name` |

This is done: the repository has the real values, which are public. `display_name` must be a name reserved for the app.

## 2. Build

Quit Off Screen first (tray icon > Quit) if it runs from the `build` folder. From `app/`:

```
Remove-Item build\flutter_assets\kernel_blob.bin -ErrorAction SilentlyContinue
dart run msix:create
```

It creates `build/msix/off-screen.msix`, with sync thanks to `supabase.json`. Without that file the build fails. The first line removes a leftover of `flutter run` with the source code in it, which would make the package more than twice as large (about 22 MB is right).

Raise one of the first three numbers of `version` in `pubspec.yaml` before each upload. The store keeps the fourth for itself, so the number after `+` does not count here.

## 3. Try it before uploading

The package is not signed, so double-clicking it does not install it. With Windows' developer mode on, unpack it and register it, from `app/` in PowerShell:

```
Copy-Item build\msix\off-screen.msix build\msix\off-screen.zip
Expand-Archive build\msix\off-screen.zip build\msix\test -Force
Add-AppxPackage -Register build\msix\test\AppxManifest.xml
```

Open Off Screen from the Start menu and check:

- A break shows its notification and its screen.
- It starts in the tray after signing in to Windows again, and the switch in Settings turns that off.
- Signing in to sync works, with the captcha in the browser.

It uses the data in `%APPDATA%\DescansoVisual` if that folder exists. To remove it, uninstall it from the Start menu.

## 4. Upload

In Partner Center, open the app and select **Start submission**. Checked against [Microsoft's guide](https://learn.microsoft.com/en-us/windows/apps/publish/publish-your-app/msix/create-app-submission) on 2026-12-30.

| Page | What to enter |
| --- | --- |
| Pricing and availability | Price: **Free**. The rest as it is: all markets, public, as soon as possible |
| Properties | Category: **Health & fitness**. Personal information: **Yes**, with the privacy policy `https://dlucuara.github.io/app-Alerta-DescansoVisual/privacy/`. Support contact: the public email in that policy |
| Age ratings | A utility, without violence, sex, drugs, gambling, purchases, contact between users or shared location. Read each question and answer what is true |
| Packages | `app/build/msix/off-screen.msix`, for Windows desktop only |
| Store listings | The texts in [`store/listing/`](../../store/listing), and `pc-1` to `pc-4` and the icon from `store/images/`. See [Store listing](store-listing.md) |
| Submission options | The two texts below |

**Restricted capabilities**, `runFullTrust`:

> Off Screen is a Win32 desktop app built with Flutter, packaged as MSIX, so it runs with full trust. It needs it to show an icon in the system tray, to bring the break screen to the front when a break is due, and to know the time since the last input and whether the user is in a call or a presentation, so that breaks do not interrupt. It does not need administrator rights.

**Notes for certification**. The email and password of the [test account](store-listing.md) do not go in the text: add them in **Credentials**, with the names `Email` and `Password`.

> The app works without an account. Closing the window keeps it in the system tray, next to the clock; use "Quit" in the tray menu to close it. To see a break, press "Start" and then "Start break now". An account is only for syncing between devices. To test it: Settings (gear icon) > "Sync devices", type the email from the credentials and tap "Send code". The app asks for the password: no code is needed for this account. Then a check that you are a person may open in the browser; it returns to the app by itself. Please do not use "Delete my account" with this account.

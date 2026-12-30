# Microsoft Store release

> 🇪🇸 [Leer en español](../es/publicar-windows.md)

The app is uploaded as an MSIX package. The store signs it, so no certificate is needed. Why: [ADR 0014](../adr/0014-microsoft-store-package.md).

## 1. Reserve the name (once)

1. Create an individual developer account from [storedeveloper.microsoft.com](https://storedeveloper.microsoft.com): **Get started for free**, then **Individual developer**, with a personal Microsoft account. It is free. The Partner Center home page offers other programs, not this one.
2. Create an app of type MSIX and reserve the name "Off Screen".
3. Open **Product identity** and copy its values into `msix_config`, in `app/pubspec.yaml`:

| Partner Center | `msix_config` |
| --- | --- |
| Package/Identity/Name | `identity_name` |
| Package/Identity/Publisher | `publisher` |
| Package/Properties/PublisherDisplayName | `publisher_display_name` |

The values in the repository are placeholders until then, and the store rejects a package built with them. The real ones are public, so they can be committed. If the name is taken, `display_name` must be the name you reserve.

## 2. Build

Quit Off Screen first (tray icon > Quit) if it runs from the `build` folder. From `app/`:

```
dart run msix:create
```

It creates `build/msix/off-screen.msix`, with sync thanks to `supabase.json`. Without that file the build fails.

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

Upload the `.msix` in **Packages** and fill in the rest with [the store listing](store-listing.md#microsoft-store).

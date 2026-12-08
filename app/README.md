# app/

Flutter app (Windows + Android). Android package id: `com.dlucuara.descansovisual`.

| Folder | Content |
| --- | --- |
| `lib/core/` | Pure Dart models and break scheduler (no Flutter imports) |
| `lib/data/` | Repository and local database |
| `lib/platform/` | Android alarms/overlay, Windows tray/autostart |
| `lib/ui/` | Screens and Riverpod providers |

```
flutter pub get
flutter analyze
flutter test
flutter run -d windows   # or an Android device id
```

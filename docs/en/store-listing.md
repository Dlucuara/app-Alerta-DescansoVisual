# Store listing

> 🇪🇸 [Leer en español](../es/fichas-tiendas.md)

What Google Play and the Microsoft Store ask for, and what to answer. Checked against their help pages on 2026-12-26; the forms change, so read each question before answering.

## Texts

One file per language in [`store/listing/`](../../store/listing): title, short description, full description, features and keywords. Google Play uses the first three; the Microsoft Store uses the last four, and its title is the name reserved there. `test/store_listing_test.dart` checks the limits.

The last paragraph says that the app is not a medical device. Google requires it in health apps: do not remove it. Portuguese, French, German and Italian have not been reviewed by native speakers.

## Images

Git ignores them; draw them again after a change in the UI. From `app/`, on Windows:

```
flutter test tool/store_images_test.dart
py tool/store_images.py
```

They go to `store/images/`: the app's own screens with sample data.

| File | Size | Use |
| --- | --- | --- |
| `<language>/phone-1` to `phone-5` | 1080 × 1920 | Google Play, phone |
| `<language>/pc-1` to `pc-4` | 1920 × 1080 | Microsoft Store |
| `<language>/feature-graphic.png` | 1024 × 500 | Google Play banner |
| `google-play-icon.png` | 512 × 512 | Google Play icon |
| `microsoft-store-icon.png` | 300 × 300 | Microsoft Store icon |

## Both stores

| Field | Answer |
| --- | --- |
| Category | Health & Fitness |
| Privacy policy | `https://dlucuara.github.io/app-Alerta-DescansoVisual/privacy/` |
| Contact | The email in the privacy policy |
| Ads, purchases | None |
| Age rating | No violence, sex, gambling, drugs or contact between users. It has optional sign-in and does not share location |

## Google Play

### Data safety

| Question | Answer |
| --- | --- |
| Collects or shares user data | Collects, only when the user signs in. Shares: no; the services in the privacy policy process it for the app |
| Encrypted in transit | Yes |
| Can users ask for deletion | Yes: `https://dlucuara.github.io/app-Alerta-DescansoVisual/delete-account/` |
| Email address | Collected, optional. App functionality, account management |
| User IDs (account id) | Collected, optional. App functionality, account management |
| Device or other IDs (device id, Firebase installation and push token) | Collected, optional. App functionality |
| Other actions (break history, timer, break settings) | Collected, optional. App functionality |

None is processed ephemerally: it is stored.

### Health apps

Declare **Stress Management, Relaxation, Mental Acuity** if the form has nothing closer for break reminders. "Vision care" is under managing diseases, which the app does not do. It is not a regulated medical device.

### Permissions

**Foreground service, special use.** Google asks what it does, what happens if it is delayed or interrupted, and for a video.

> Off Screen reminds people to rest their eyes. When a break starts, this service keeps a timed break screen over other apps until it ends (5 minutes by default). The user turns this on in Settings and grants "Display over other apps". A notification shows while it runs, holding a button for 3 seconds ends it, and incoming calls are never covered. No other service type covers a timed rest screen. If the service is delayed, the break starts late; if it is interrupted, the screen closes and the break is lost.

**Display over other apps**, if asked:

> Used only during a break, to cover other apps so the user really rests. It cannot read what they show. Without the permission the app sends notifications instead.

**Alarms and reminders** (`SCHEDULE_EXACT_ALARM`), if asked:

> Breaks are due at an exact time that the user chooses. Without the permission they may arrive late.

**Video** (about 30 s, on a phone): open Settings > This device, turn on the blocking and grant the permission; tap "Start break now"; go to another app, which stays covered; hold the button to leave. Upload it to YouTube as unlisted.

### Sign-in for the review

Google asks for sign-in details that can be used again and do not depend on a one-time code, so there is a test account with a password ([ADR 0013](../adr/0013-test-account-with-password.md)). To set it up:

1. Choose an email of yours that has no Off Screen account, such as an alias (`name+review@gmail.com`), and a long random password.
2. In Supabase, **Authentication → Users → Add user → Create new user**: write both and leave **Auto Confirm User** on.
3. Put the email in `REVIEW_EMAIL` in `app/supabase.json`. Never the password.
4. Build the app, sign in with that account and check that it asks for the password.
5. In the Play Console, **App content → Sign-in details**, write the email, the password and these instructions:

> Everything works without an account except syncing between devices. To test it: Settings (gear icon) > "Sync devices", type the email below and tap "Send code". The app asks for the password: no code is needed for this account. Then a check that you are a person may open in the browser; it returns to the app by itself. Please do not use "Delete my account" with this account.

The email can be read in the published app: use the account only for this. If someone deletes it, repeat step 2.

### Target audience

13 and over, as in the privacy policy. Ages under 13 bring the Families policy.

### Before production

A new personal account needs a closed test with 12 testers or more, opted in for 14 days in a row.

## Microsoft Store

- Registration for individuals is free and checks your identity.
- Package: an MSIX, which the store signs. See [Microsoft Store release](microsoft-store.md).
- `runFullTrust`, if asked: "Desktop app built with Flutter. It needs the system tray, startup with Windows, and to know when the user is away or busy, so that breaks do not interrupt."

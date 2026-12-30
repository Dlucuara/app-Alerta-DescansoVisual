# MVP requirements (v0.1)

Platforms: Windows 10/11 and Android (phone and tablet). No account or internet connection required.

## Functional

| ID | Requirement | Acceptance criteria |
| --- | --- | --- |
| FR-01 | Configurable active break | Default every 60 min for 5 min; interval 30–120 min, duration 1–15 min |
| FR-02 | Optional 20-20-20 micro break | Off by default; when on, every 20 min for 20 s |
| FR-03 | System notification | Fires with the app closed (Android) or from the tray (Windows); "Start break" action. On Android, while the app is in the background, an ongoing notification counts down to the next break. When a break runs to its end, a "Break over" notification with sound (and vibration on Android) |
| FR-04 | Break screen | Countdown plus one tip (look far away, blink, stretch) |
| FR-05 | Snooze and skip | Snooze 5 min, at most twice in a row; skips are logged |
| FR-06 | Start, pause and stop | The timer starts stopped: "Start" begins counting to the next break, and it keeps running (also across app restarts) until "Stop". "Pause" for 30 min or 1 h freezes the countdown; "Resume" continues where it was. "Stop" ends the count; "Start" begins again from zero. A bar at the top of Home fills as the break nears: turquoise to yellow with a passing light while running, still and amber when paused, empty and gray when stopped |
| FR-07 | Active hours | Optional "Limit to a schedule" switch, off by default (reminders at any time). When on, only remind within the schedule (default 08:00–22:00) |
| FR-08 | Windows tray | Icon with time left, menu, start with the system |
| FR-09 | Local history | Breaks taken, snoozed and skipped per day |
| FR-10 | Block apps during the break (Android) | On phone and tablet, a full-screen layer covers any app for the whole break and cannot be closed with Back |
| FR-11 | Emergency exit | Holding a button for 3 s ends the block and logs the break as "interrupted"; incoming calls are not blocked |
| FR-12 | Appearance | Theme: follow the device, light or dark. Color: the device's own (Android 12+ wallpaper, Windows accent color, where available) or a fixed accent (teal, blue, indigo, purple, pink, red, orange, yellow, green); text keeps WCAG AA contrast in every combination. Break timer style: classic ring, retro (7-segment digits), analog dial or minimal, with a preview in Settings |
| FR-13 | Away from the computer (Windows) | Time without keyboard or mouse input counts as a break: at least the active break's duration (default 5 min) as the active break, otherwise at least the micro break's (20 s, if on) as the micro break. A break that comes due while away is not shown; on return the break is logged as "away" and the count starts over (on every synced device). With a phone or tablet linked (sync with push), time away may have been spent on it, so it only counts if a break came due while away and could run whole: the phone blocked itself then |
| FR-14 | Don't interrupt when busy | Setting per device, on by default. A break that comes due while the user is busy waits and shows once they have been free for about 30 s. Busy means, on Windows, a full-screen app or presentation, or an app using the microphone or the camera; on Android, Do Not Disturb or a call. Each device decides on its own: another device may still show the break. "Start break now" always works. On Windows, time busy is not time away (FR-13). On Android, a waiting break the user spends with the screen off for at least its duration (a night with Do Not Disturb) is logged as "away" and the count starts over, so it does not show when the phone is picked up |
| FR-15 | Full-screen break (Windows) | Setting per device, on by default. The break fills the monitor the app window is on; other monitors stay as they are. When it ends, the window goes back to its size and place. Turned off, the break shows in the app window, on top of the others |
| FR-16 | Weekly statistics | History has a Week view: the share of active breaks rested (done or away) out of those that ended, compared with the week before (the current week, with the same days), and a band of sky per day with a mark at each break. Skipped and interrupted breaks count as lost; snoozes and 20-20-20 breaks are shown apart. It says at what hours most breaks are lost, when there is such a pattern |
| FR-17 | Language | Settings > Language: the device's (default) or always Spanish, English, Portuguese, French, German or Italian. Per device, not synced. It also changes the Windows tray menu, the notifications and the Android break layer. A device in any other language gets English |
| FR-18 | Forgotten timer | Windows: after 2 h without using the computer the timer stops on every device. On return a notification says so, with a Start button; Home says it on every device. A video or a meeting (as in FR-14) is use, and time outside active hours does not count |
| FR-19 | Guided blinking | An active break of 3 min or more starts with 15 slow blinks (close, squeeze, open; about 1.5 min), up to 3 times a day and at least 3 h apart. The screen darkens and lightens like eyelids; the PC sounds and the phone vibrates, to follow it with the eyes closed. It can be skipped without ending the break. Settings > Breaks turns it, or its sound and vibration, off |
| FR-20 | Delete account | Signed in, Settings > Delete my account asks first, then deletes the account and its data on the server (settings, timer, history, push tokens) and signs out. Each device keeps its own history |
| FR-21 | Captcha | Before each sign-in code, the app opens a page in the browser that checks that a person asks for it, and comes back with the result. It can be cancelled and tried again. Only in builds with `CAPTCHA_URL` |
| FR-22 | Privacy pages | Public web pages with the privacy policy and how to delete the account, in the six languages of FR-17: the browser's language, or the one in the link (`#es`). They can be read without JavaScript. Settings links to the policy; if no browser opens, it shows the address. A change in what the app stores or sends updates the policy and its date |
| FR-23 | Test account | In builds with `REVIEW_EMAIL`, that email signs in with a password instead of a code, for the stores' review. The captcha still applies. Everyone else signs in with a code |

## Non-functional

- The scheduler is pure Dart with unit tests (≥ 80% coverage in `core/`).
- On Android, the app requests notification and exact-alarm permissions and explains why.
- UI strings in the six languages of FR-17; a new string needs all of them.
- Blocking asks for the "Display over other apps" permission on a screen that explains why; if denied, the app still works with notifications only.

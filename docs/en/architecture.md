# Architecture

A shared pure-Dart core decides when to remind; each platform only shows the reminder.

```mermaid
flowchart TB
  subgraph UI[Flutter UI]
    A[Break settings]
    B[Break screen]
    C[Daily history]
  end
  subgraph CORE[Pure Dart core]
    P[Scheduler: computes the next reminder]
    R[Repository: settings and history]
  end
  subgraph PLAT[Platform adapters]
    N[Local alarms Android]
    L[Android app blocking: overlay in a foreground service]
    T[Tray with timer Windows]
    D[(Local database)]
  end
  S[[Sync: Supabase, shared countdown]]
  UI --> CORE --> PLAT
  PLAT -.-> S
```

## Layers

| Layer | Folder | Responsibility |
| --- | --- | --- |
| UI | `app/lib/ui/` | Screens and view state (Riverpod providers, see ADR 0004) |
| Core | `app/lib/core/` | Models (`BreakRule`, `BreakEvent`) and scheduler; no Flutter dependencies |
| Data | `app/lib/data/` | `BreakRepository` and local SQLite database with Drift: settings, scheduler state, appearance and full history (ADR 0005) |
| Platform | `app/lib/platform/` | Android notifications/alarms, Windows tray and autostart |
| Sync | `app/lib/sync/` | `SyncService` and the Supabase backend: shares settings, countdown and history between devices (ADR 0007) |

## Scheduler rules

`BreakScheduler` (`app/lib/core/scheduler/`) is pure: it gets the current time and a `SchedulerState` and returns the next break.

- Active hours are optional and off by default; the rules below that mention them apply only when the limit is on.
- Intervals count from the end of the last break (completed, skipped or interrupted), or from the start of active hours, whichever is later.
- If the last break is missing or from before today's active hours, counting starts when the app is running (opened, device woken up) instead of at the start of active hours, so no break fires right away. Turning a break on also starts its count.
- A break that became overdue during today's active hours (for example the app was closed for a while) fires right away; a break that would fall after active hours moves to the next day.
- An active break also restarts the 20-20-20 count. A micro break is not shown if an active break is due within 5 minutes.
- Snooze: 5 min, at most 2 times in a row. A snooze that lands after active hours waits for the next day.
- Start and stop: a stopped timer has no next break. "Start" counts a full interval from that moment; "Stop" clears any pause or snooze. The state is saved, so the timer keeps running across app restarts until "Stop".
- Pause: the countdown freezes. When a timed pause ends or the user resumes, it continues where it stopped (next breaks move later by the time spent paused).

## How reminders fire

- **Android:** Dart sends the next break to Kotlin, which schedules a native `AlarmManager` alarm, so it fires with the app closed and survives a reboot. Exact alarms when the user allows "Alarms & reminders"; otherwise an inexact alarm that may arrive late, and Settings says so. While the app is open its own timer shows the break and the alarm is cancelled. Details in [ADR 0008](../adr/0008-android-native-break-alarms.md).
- **Windows:** the app runs the timer in-process, since Windows does not support repeating system notifications. A tray icon shows the time left and a menu (open, start a break, pause/resume, quit). When a break is due the app shows a Windows notification and brings the break screen to the front, filling the monitor the window is on (FR-15; `desktop_settings.full_screen_break`, schema 12, not synced). The close button hides the window to the tray; "Quit" in the tray menu ends the app. It starts with Windows hidden in the tray (configurable) and only one instance runs. Details in [ADR 0006](../adr/0006-windows-desktop-integration.md). Every second the app also reads the time since the last keyboard or mouse input (`GetLastInputInfo` through `dart:ffi`, `WindowsIdle`): a break due while the user has been away at least its duration is not shown, and on return `AwayDetector` and `BreakScheduler.restFrom` record the time away as a break (outcome `away`), which restarts the count (FR-13). With a phone linked, only a break that came due while away counts ([ADR 0010](../adr/0010-away-with-a-phone.md)).
- **Busy (FR-14):** a due break waits while the user is busy and for 30 s after (`BusyGate`). On Windows `WindowsBusy` asks `SHQueryUserNotificationState` (full screen, presentation) and reads from the registry (`CapabilityAccessManager\ConsentStore`) whether an app is using the microphone or the camera. Windows has no documented call for the latter, so a Windows update could break it; uses left open from before Windows started are ignored. Windows' own Do Not Disturb cannot be read by a documented call. On Android `Busy` (Kotlin) checks the interruption filter and the audio mode, without permissions. With the app closed, the break alarm keeps the plan and looks again every 15 s with an alarm that does not wake a sleeping phone; a break in progress on another device is joined for what is left. A waiting break spent with the screen off for at least its duration (seen by checks while awake, or by a gap in the checks while the phone slept) is queued as an `away` result and the follow-up is scheduled from then. The setting is stored per device (`desktop_settings.wait_while_busy`, schema 10) and is not synced.
- **Forgotten timer (FR-18):** `InactivityDetector` (core) follows the last use of the PC, also across sleep, and after 2 h `AppShell` saves a stopped state with `stoppedByInactivity` (schema 14, synced), so every device stops and can say why. See [ADR 0011](../adr/0011-stop-when-inactive.md).
- **Guided blinking (FR-19):** `BlinkGuide` (core) holds the rhythm and the rule for showing it; `GuidedBlink` draws it on both break screens. Each device remembers when it showed it: `desktop_settings.blinks_shown` (schema 15) for the app's own break screen, and shared preferences (`BlinkCues.kt`) for the Android overlay, which runs without the database and gets those times as an argument. Sounds are made in memory and played with `PlaySoundW` through `dart:ffi` (`WindowsTones`); Android vibrates with the `VIBRATE` permission, which needs no prompt. The two settings are synced.

## Blocking apps during the break (Android)

Decisions in [ADR 0003](../adr/0003-android-break-lock.md) and [ADR 0009](../adr/0009-android-break-overlay.md).

1. At break time (the alarm with the app closed, or the app's own timer), Kotlin (`BreakSession`) shows a full-screen `TYPE_APPLICATION_OVERLAY` window (`SYSTEM_ALERT_WINDOW` permission, "Display over other apps") and then starts a **foreground service** with an ongoing notification. It stays above any app, even if the user presses Home or Recents.
2. The overlay is drawn by a second Flutter engine (`overlayMain`) with the chosen timer style and a tip. While the phone rings or a call is on, it steps aside.
3. When the break ends (exact alarm), or via the emergency exit (hold 3 s, "interrupted"), Kotlin removes the overlay, says "Break over" (also on the lock screen), schedules the next break from the plan Dart sent and queues the result. The app records it when it runs.
4. Without the permission, the alarm posts a notification and the app shows its own break screen. Settings shows the state and opens the permission screen.

**Limits:** the user can revoke the permission in Settings, pull down the notification shade or turn off the screen; some vendors kill background services. It is a personal commitment, not an unbreakable lock. An `AccessibilityService` that re-opens the layer was considered and ruled out ([ADR 0003](../adr/0003-android-break-lock.md)).

## Sync

Decision in [ADR 0007](../adr/0007-shared-countdown-with-supabase.md); setup in [sync-setup.md](sync-setup.md). The PC and the phone share one countdown through Supabase. Since the next break is computed from the scheduler state and the settings, sharing those is enough for every device to compute the same time, so a break fires on every device at once.

- **Server** (`supabase/migrations/`): `sync_settings` and `sync_scheduler_state` (one JSON row per account, with the time of the change on the device) and `break_events`. Row level security limits each account to its rows. `push_settings` / `push_scheduler_state` store an upload only if it is not older than the stored one.
- **Device:** each row in Drift carries `changed_at_ms` and `pending_sync`; events carry a shared `sync_id` (schema 8). `BreakRepository.onLocalChange` tells `SyncService` about local changes; it uploads pending values (or downloads the server's if newer), uploads new events and downloads the others' since a cursor. It runs after each change (100 ms debounce), every 5 minutes and on resume. Settings and countdown, and history, sync in separate lanes so a slow history download never holds back a change. A settings or countdown row heard by realtime is stored at once, only if newer than the stored one (the check and the write are one transaction); a new history entry is downloaded shortly after.
- **Break in progress:** `SchedulerState.ongoingBreak` (schema 9) is set when a break starts on any device (`BreakScheduler.beginBreak`) and cleared by its outcome, start, stop, pause and resume. Other devices show it for the time left; when it is cleared elsewhere they close their break screen, or the Android overlay (`endBreak`), without recording anything.
- **App:** after a download the app shell reloads `BreakController`. On Android in the background the alarm is rescheduled. The realtime socket stays open in the background (`RealtimeLifecycleOptions.manual`).
- **Push:** after uploading a change, the sender calls the `notify-devices` Edge Function with the breaks it computed (`pushPayload`: the break in progress and the next break, each with its follow-up). The function sends a high-priority FCM data message to the account's other devices (`push_tokens`). On Android, `PushService` / `BreakPush` (Kotlin) apply it with the app closed: show the ongoing break (overlay) for the time left, end one that ended elsewhere, or schedule the next alarm, using the texts and look of the last plan the app gave. The function adds the sender's account id from its verified session, and `BreakPush` follows only pushes of the account signed in on the device (Dart tells it on sign-in and sign-out; sign-out also deletes the device's `push_tokens` row). The open app ignores pushes and follows realtime. The FCM token is read natively, so Dart has no Firebase dependency and Windows is unaffected. The phone registers with Firebase only while signed in.

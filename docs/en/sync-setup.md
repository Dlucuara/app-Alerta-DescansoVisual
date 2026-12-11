# Setting up sync

Sync (v0.2, [ADR 0007](../adr/0007-shared-countdown-with-supabase.md)) keeps one countdown, the settings and the history on every device signed in with the same email. It needs a Supabase project. Without one the app works as before, on each device alone.

## 1. Create the project

1. Create a free project at [supabase.com](https://supabase.com).
2. In **SQL Editor**, paste the contents of [`supabase/migrations/20261211000000_sync.sql`](../../supabase/migrations/20261211000000_sync.sql) and run it. It creates the tables, the row level security policies (each account sees only its own data), the upload functions and the realtime publication.

## 2. Sign-in by emailed code

The app asks for an email and then for the code Supabase sends to it; there is no password.

1. **Authentication → Sign In / Providers → Email**: keep it enabled.
2. **Authentication → Emails → Templates**: in both **Confirm signup** (first sign-in) and **Magic link** (later sign-ins), show the code, for example:

   ```html
   <h2>Off Screen</h2>
   <p>Your sign-in code: <strong>{{ .Token }}</strong></p>
   ```

   Without `{{ .Token }}` the email only has a link, which the app does not use.

The free plan sends only a few emails per hour with Supabase's own mail server: enough for one person. For more, set up custom SMTP.

## 3. Connect the app

1. In **Project Settings → API Keys**, copy the project URL and the **publishable** key. The publishable key may be public: the security comes from the policies of step 1. Never use the secret key in the app.
2. Copy `app/supabase.example.json` to `app/supabase.json` (git ignores it) and fill it in.
3. Build or run with the file:

   ```
   cd app
   flutter run -d windows --dart-define-from-file=supabase.json
   flutter build windows --release --dart-define-from-file=supabase.json
   flutter build apk --release --dart-define-from-file=supabase.json
   ```

4. In the app: **Settings → Sync devices**, enter the email and the code. Do the same on every device with the same email.

## How it behaves

- The newest change wins: settings and the countdown changed on a device replace the server's unless the server has a newer change. History entries are only added; a break that two devices showed at once is counted once.
- Open apps hear about changes at once (realtime) and also check every 5 minutes and when they come to the foreground. Without a connection the app keeps working and uploads later.
- A break that another device completes, snoozes or skips closes the break screen here.
- On Android with the app closed there is no push message (decided for now): the phone catches up when the app opens. A break shown over other apps (overlay) does not yet close when another device ends it.
- Free Supabase projects pause after a week without use; restore them from the dashboard.

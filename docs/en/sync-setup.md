# Setting up sync

Sync (v0.2, [ADR 0007](../adr/0007-shared-countdown-with-supabase.md)) keeps one countdown, the settings and the history on every device signed in with the same email. It needs a Supabase project. Without one the app works as before, on each device alone.

## 1. Create the project

1. Create a free project at [supabase.com](https://supabase.com).
2. In **SQL Editor**, paste the contents of [`supabase/migrations/20261211000000_sync.sql`](../../supabase/migrations/20261211000000_sync.sql) and run it. It creates the tables, the row level security policies (each account sees only its own data), the upload functions and the realtime publication.
3. Then run, in order, the later files in [`supabase/migrations/`](../../supabase/migrations/): `20261212000000_push_tokens.sql` (push, step 4), `20261213000000_away_outcome.sql` (lets the history record time away from the computer; without it the history stops syncing once there is such an entry), `20261221000000_limits.sql` (limits per account: data size, at most 10 devices with push, and 30 calls a minute to `notify-devices`) and `20261222000000_limits_fixes.sql` (at most 100,000 history entries per account, and changes dated more than a day ahead are refused). `20261223000000_delete_account.sql` lets users delete their account from the app (FR-20). Last, `20261224000000_realtime_no_deletes.sql` stops Realtime from announcing deleted rows, which row level security does not cover.

## 2. Sign-in by emailed code

The app asks for an email and then for the code Supabase sends to it; there is no password.

1. **Authentication → Sign In / Providers → Email**: keep it enabled and set **Email OTP Length** to **6** (the app shows six boxes).
2. **Authentication → Emails → Templates**: in both **Confirm signup** (first sign-in) and **Magic link** (later sign-ins), show the code, for example:

   ```html
   <h2>Off Screen</h2>
   <p>Your sign-in code: <strong>{{ .Token }}</strong></p>
   ```

   Without `{{ .Token }}` the email only has a link, which the app does not use.

Use one short text with both languages if your users speak different ones: the template is the same for everybody.

Editing the templates, and sending to anyone outside your Supabase team, needs your own mail service in **Authentication → Emails → SMTP Settings**. Free options:

| | Who gets the code | Sender |
| --- | --- | --- |
| [Resend](https://resend.com), no domain | Only your own Resend email | `onboarding@resend.dev` |
| [Brevo](https://www.brevo.com), no domain | Anyone; about 300 emails a day | Brevo replaces your address with one of its own, so more emails may land in spam |
| Either, with your own domain | Anyone | `no-reply@` your domain: the most reliable |

**Brevo without a domain:** create an account, and in **Senders, Domains & Dedicated IPs** add a sender with an email of yours and confirm it with the code they send. In **Settings → SMTP & API → SMTP**, generate an SMTP key. In Supabase set host `smtp-relay.brevo.com`, port `587`, user the login shown on that Brevo page, password the SMTP key, and as sender the email you confirmed. New accounts may need Brevo's approval before they can send.

**Resend:** create an API key and set host `smtp.resend.com`, port `465`, user `resend`, password the API key.

Then check **Authentication → Rate Limits**: with your own mail service Supabase starts at 30 emails an hour for the whole project. Test with an email that is not yours, and look in spam too.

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

## 4. Push to the phone (optional)

Without push, a phone with the app closed or asleep only catches up when the app opens. With push, a change made on another device reaches it at once.

1. In the [Firebase console](https://console.firebase.google.com), create a project and add an Android app with the package `com.dlucuara.descansovisual`. Download `google-services.json` into `app/android/app/` (git ignores it). Without it the app builds without push.
2. **Firebase → Project settings → Service accounts → Generate new private key**: keep the downloaded JSON private (not in git).
3. In Supabase, **SQL Editor**: run [`supabase/migrations/20261212000000_push_tokens.sql`](../../supabase/migrations/20261212000000_push_tokens.sql).
4. **Edge Functions → Secrets**: add `FCM_SERVICE_ACCOUNT` with the whole content of the JSON of step 2.
5. **Edge Functions → Deploy a new function → Via Editor**: name it `notify-devices`, paste [`supabase/functions/notify-devices/index.ts`](../../supabase/functions/notify-devices/index.ts) and deploy. (Or with the CLI: `npx supabase functions deploy notify-devices --project-ref <project-ref>`.)
6. Install the app on the phone again and open it once signed in, so it uploads its push token.

When `index.ts` changes, deploy the function again, together with the new app: a phone follows only pushes that carry the sender's account, which the function adds. Run `20261221000000_limits.sql` before deploying the current function: it calls `allow_notify`, defined there, and fails without it.

## 5. Captcha (before publishing the app)

Without it, a script can use up the emails per hour and stop everyone from signing in ([ADR 0012](../adr/0012-captcha-in-the-browser.md)). Follow the order: once it is on in Supabase, a version of the app without it cannot ask for codes. Open sessions keep working.

1. In GitHub, **Settings → Pages → Source: GitHub Actions**. The `Pages` workflow publishes [`site/`](../../site/) on each push to `main` that changes it. The page is then at `https://<user>.github.io/<repository>/captcha/`.
2. In [Cloudflare](https://dash.cloudflare.com), **Turnstile → Add widget**: hostname `<user>.github.io`, mode **Managed**. Copy the **site key** and the **secret key**.
3. Put the site key in `data-sitekey` in [`site/captcha/index.html`](../../site/captcha/index.html) (it is public) and push. The one in the repository is this project's and works only on its own page.
4. Set `CAPTCHA_URL` in `app/supabase.json` to the address of the page, build the app and install it on every device.
5. In Supabase, [**Authentication → Bot and Abuse Protection**](https://supabase.com/dashboard/project/_/auth/protection) → **Enable CAPTCHA protection**: choose Turnstile and paste the **secret key**. It goes only there, never in the repository or the app.
6. Sign out on one device and sign in again.

The same site has the [privacy policy](../../site/privacy/index.html) and the [account deletion page](../../site/delete-account/index.html). They name this project's contact and services: change them, and the address in `app/lib/platform/links.dart`, if you publish your own copy. To delete an account asked for by email, first check that the request comes from its address, then in Supabase, **Authentication → Users**, delete the user; its data goes with it.

## How it behaves

- The newest change wins: settings and the countdown changed on a device replace the server's unless the server has a newer change. History entries are only added; a break that two devices showed at once is counted once.
- Open apps hear about changes at once (realtime) and also check every 5 minutes and when they come to the foreground. Without a connection the app keeps working and uploads later.
- A break that starts on one device (when due or with "Start break now") shows on the others for the time left. When it is completed, snoozed or skipped on one, it closes on the others, also the Android overlay.
- Apps keep listening in the background (Windows tray, Android while the app is alive). With push set up (step 4), a phone with the app closed or asleep also follows each change at once: it shows or ends the break and schedules the next one. Without it, the phone catches up when the app opens.
- A phone follows only pushes sent by the account signed in on it. After signing out, it removes its push token and ignores the account's pushes, also when signing out offline.
- A change dated more than a day ahead is ignored, as it would win over every later one. If a device does not sync, check its date and time.
- Free Supabase projects pause after a week without use; restore them from the dashboard.

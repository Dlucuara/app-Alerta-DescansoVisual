# ADR 0013: A test account with a password for the stores' review

- Status: Accepted
- Date: 2026-12-30

## Context

The app signs in only with a code by email ([ADR 0007](0007-shared-countdown-with-supabase.md)). Google Play asks for [sign-in details](https://support.google.com/googleplay/android-developer/answer/15748846?hl=en) that work many times, from anywhere, without a one-time code. A review without access to sync can reject the app.

## Options considered

| Option | Pros | Cons |
| --- | --- | --- |
| **One test account with a password** (chosen) | What Google asks for; users see no change | A second way to sign in, for one account |
| Explain that the account is optional and any email works | Nothing to build | The review may reject it |
| Passwords for everyone | Common | Recovery, changes and leaked passwords to take care of |

## Decision

- `REVIEW_EMAIL` sets the account's email at build time. When someone types it, the app asks for a password instead of sending a code. Without it, this step does not exist.
- The password is only in Supabase and in the stores' forms, never in the repository or the app.
- The owner creates the account in the Supabase dashboard. The app never creates accounts with a password.
- The captcha ([ADR 0012](0012-captcha-in-the-browser.md)) comes before the password too: Supabase checks it on both.

## Consequences

- The email of the test account can be read in the published app, so it must have a long random password and hold no real data. Row level security keeps it out of other accounts.
- If a reviewer deletes the account from the app, the owner has to create it again.
- A reviewer still has to pass the captcha in the browser.

> Resumen (ES): La revisión de Google pide un acceso que no dependa de un código de un solo uso. Una única cuenta de prueba, indicada en `REVIEW_EMAIL` al compilar, entra con contraseña; el resto de usuarios sigue entrando con código. La contraseña está solo en Supabase y en los formularios de las tiendas. El CAPTCHA se mantiene.

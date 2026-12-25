# ADR 0012: A captcha in the browser before each sign-in code

- Status: Accepted
- Date: 2026-12-25

## Context

Anyone with the public address of the Supabase project, which is in the app, can ask for sign-in codes for any email. The email limit is shared by the whole project, so a script could stop everyone else from signing in and send unwanted mail to strangers (security audit, December 2026). Supabase Auth can require a captcha token (Cloudflare Turnstile or hCaptcha). Both need a web page; neither runs natively in Flutter.

## Options considered

| Option | Pros | Cons |
| --- | --- | --- |
| **A page in the browser** (chosen) | No new package (`url_launcher` and `app_links` come with `supabase_flutter`); the same site can hold the privacy policy | The user leaves the app for a moment |
| A web view inside the dialog | Stays in the app | `flutter_inappwebview`: heavier, last stable release in October 2024; still needs the page |
| Wait until there is abuse | Nothing to do now | Turning it on later locks out every older version of the app |

## Decision

- Turnstile, free, on a static page in `site/captcha/`, published on GitHub Pages by `.github/workflows/pages.yml`.
- The app opens the page with a random `state`, its language and where to send the result. The page returns the token with the same `state`; the app ignores any other.
- On Windows the result goes to a server on `127.0.0.1` with a random port, open only while waiting. On Android it goes to the link `com.dlucuara.descansovisual://captcha`, which brings the app back; Android would freeze a server behind the browser.
- `CAPTCHA_URL` turns the step on at build time. Without it the app asks for the code directly, as before.

## Consequences

- With captcha protection on in Supabase, a version of the app without `CAPTCHA_URL` cannot ask for codes. Sessions already open keep working: renewing them needs no captcha.
- Cloudflare sees the IP address and browser data of whoever asks for a code; the privacy policy must say so.
- Another app on the phone could register the same link and take a token. It is useless elsewhere: it works once, within five minutes, and only to ask for a code.

> Resumen (ES): Antes de pedir un código, la app abre en el navegador una página con Turnstile (gratis, en GitHub Pages) que confirma que hay una persona. El resultado vuelve a la app por un puerto local en Windows y por un enlace propio en Android. Se activa al compilar con `CAPTCHA_URL`. Al activar el CAPTCHA en Supabase, las versiones sin él no pueden pedir códigos, pero las sesiones abiertas siguen funcionando.

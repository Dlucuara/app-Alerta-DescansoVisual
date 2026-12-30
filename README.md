# Off Screen – blink & rest

> 🇪🇸 [Leer en español](README.es.md)

A cross-platform reminder app that tells you when to rest your eyes during long screen sessions. It runs on **Windows** and **Android** (phone and tablet), built with **Flutter**.

## Why

Long screen time causes digital eye strain and dry eye. Regular breaks help, but a [2023 study](https://research.aston.ac.uk/en/publications/the-effects-of-breaks-on-digital-eye-strain-dry-eye-and-binocular/) found that the benefit disappeared one week after people stopped getting reminders. This app keeps the reminders going.

## Default break schedule

| Break | Every | Duration | What to do | Source |
| --- | --- | --- | --- | --- |
| Active break (main) | 60 min | 5 min (adjustable) | Stand up, stretch, look away from screens | [OSHA](https://www.osha.gov/etools/computer-workstations/work-process) |
| 20-20-20 micro break (optional) | 20 min | 20 s | Look at something ~6 m (20 ft) away | [AAO](https://aao.org/newsroom/news-releases/detail/protect-your-eyes-in-home-office) |

See [docs/en/research.md](docs/en/research.md) for the evidence.

On Android phones and tablets, the app can **block other apps for the length of the break** with a full-screen layer (with an emergency exit), so the break actually happens. See [ADR 0003](docs/adr/0003-android-break-lock.md).

## Status

🚧 Planning. The MVP (v0.1) is not built yet. See the [roadmap](docs/en/roadmap.md).

## Documentation

| Topic | English | Español |
| --- | --- | --- |
| Research | [research.md](docs/en/research.md) | [investigacion.md](docs/es/investigacion.md) |
| Requirements | [requirements.md](docs/en/requirements.md) | [requisitos.md](docs/es/requisitos.md) |
| Architecture | [architecture.md](docs/en/architecture.md) | [arquitectura.md](docs/es/arquitectura.md) |
| Roadmap | [roadmap.md](docs/en/roadmap.md) | [roadmap.md](docs/es/roadmap.md) |
| Sync setup | [sync-setup.md](docs/en/sync-setup.md) | [configurar-sincronizacion.md](docs/es/configurar-sincronizacion.md) |
| Android release | [android-release.md](docs/en/android-release.md) | [publicar-android.md](docs/es/publicar-android.md) |
| Microsoft Store release | [microsoft-store.md](docs/en/microsoft-store.md) | [publicar-windows.md](docs/es/publicar-windows.md) |
| Store listing | [store-listing.md](docs/en/store-listing.md) | [fichas-tiendas.md](docs/es/fichas-tiendas.md) |
| Decisions (ADR) | [docs/adr](docs/adr) | [docs/adr](docs/adr) |

## Repository layout

```
app/       Flutter app (Windows + Android)
supabase/  Sync backend: schema and policies (ADR 0007)
docs/      Bilingual documentation and ADRs
```

## Getting started

Instructions will be added with the first version of the app in `app/`.

## Disclaimer

This app is a reminder tool, not medical advice. Follow the recommendations of your eye care professional.

## Privacy

[Privacy policy](https://dlucuara.github.io/app-Alerta-DescansoVisual/privacy/#en) · [Delete your account](https://dlucuara.github.io/app-Alerta-DescansoVisual/delete-account/#en)

## License

[MIT](LICENSE)

# Off Screen – parpadea y descansa

> 🇬🇧 [Read in English](README.md)

App multiplataforma que te avisa cuándo descansar la vista durante largas jornadas frente a pantallas. Funciona en **Windows** y **Android** (celular y tablet), hecha con **Flutter**.

## Por qué

El uso prolongado de pantallas causa fatiga visual y ojo seco. Los descansos regulares ayudan, pero un [estudio de 2023](https://research.aston.ac.uk/en/publications/the-effects-of-breaks-on-digital-eye-strain-dry-eye-and-binocular/) encontró que el beneficio desapareció una semana después de quitar los recordatorios. Esta app mantiene los recordatorios.

## Descansos por defecto

| Descanso | Cada | Duración | Qué hacer | Fuente |
| --- | --- | --- | --- | --- |
| Pausa activa (principal) | 60 min | 5 min (ajustable) | Levantarse, estirarse, mirar lejos de las pantallas | [OSHA](https://www.osha.gov/etools/computer-workstations/work-process) |
| Micro descanso 20-20-20 (opcional) | 20 min | 20 s | Mirar algo a unos 6 m | [AAO](https://aao.org/newsroom/news-releases/detail/protect-your-eyes-in-home-office) |

La evidencia está en [docs/es/investigacion.md](docs/es/investigacion.md).

En celulares y tablets Android, la app puede **bloquear las demás apps mientras dura el descanso** con una capa a pantalla completa (con salida de emergencia), para que el descanso sí ocurra. Ver [ADR 0003](docs/adr/0003-android-break-lock.md).

## Estado

🚧 En planeación. El MVP (v0.1) aún no está construido. Ver el [roadmap](docs/es/roadmap.md).

## Documentación

| Tema | Español | English |
| --- | --- | --- |
| Investigación | [investigacion.md](docs/es/investigacion.md) | [research.md](docs/en/research.md) |
| Requisitos | [requisitos.md](docs/es/requisitos.md) | [requirements.md](docs/en/requirements.md) |
| Arquitectura | [arquitectura.md](docs/es/arquitectura.md) | [architecture.md](docs/en/architecture.md) |
| Roadmap | [roadmap.md](docs/es/roadmap.md) | [roadmap.md](docs/en/roadmap.md) |
| Configurar la sincronización | [configurar-sincronizacion.md](docs/es/configurar-sincronizacion.md) | [sync-setup.md](docs/en/sync-setup.md) |
| Publicar en Android | [publicar-android.md](docs/es/publicar-android.md) | [android-release.md](docs/en/android-release.md) |
| Publicar en Microsoft Store | [publicar-windows.md](docs/es/publicar-windows.md) | [microsoft-store.md](docs/en/microsoft-store.md) |
| Fichas de las tiendas | [fichas-tiendas.md](docs/es/fichas-tiendas.md) | [store-listing.md](docs/en/store-listing.md) |
| Decisiones (ADR) | [docs/adr](docs/adr) | [docs/adr](docs/adr) |

## Estructura del repositorio

```
app/       App Flutter (Windows + Android)
supabase/  Backend de sincronización: esquema y políticas (ADR 0007)
docs/      Documentación bilingüe y ADRs
```

## Cómo empezar

Las instrucciones llegan con la primera versión de la app en `app/`.

## Aviso

Esta app es una herramienta de recordatorios, no un consejo médico. Sigue las indicaciones de tu profesional de la salud visual.

## Privacidad

[Política de privacidad](https://dlucuara.github.io/app-Alerta-DescansoVisual/privacy/#es) · [Borrar tu cuenta](https://dlucuara.github.io/app-Alerta-DescansoVisual/delete-account/#es)

## Licencia

[MIT](LICENSE)

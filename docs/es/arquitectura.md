# Arquitectura

Un núcleo común en Dart puro decide cuándo avisar; cada plataforma solo muestra el aviso.

```mermaid
flowchart TB
  subgraph UI[Interfaz Flutter]
    A[Ajustes de tiempos]
    B[Pantalla de descanso]
    C[Historial del día]
  end
  subgraph CORE[Núcleo en Dart puro]
    P[Planificador: calcula el próximo aviso]
    R[Repositorio: configuración e historial]
  end
  subgraph PLAT[Adaptadores de plataforma]
    N[Alarmas locales Android]
    L[Bloqueo de apps Android: overlay en servicio en primer plano]
    T[Bandeja con temporizador Windows]
    D[(Base de datos local)]
  end
  S[[Fase de sincronización: API NestJS + TypeORM]]
  UI --> CORE --> PLAT
  PLAT -.-> S
```

## Capas

| Capa | Carpeta | Responsabilidad |
| --- | --- | --- |
| Interfaz | `app/lib/ui/` | Pantallas y estado de la vista (providers de Riverpod, ver ADR 0004) |
| Núcleo | `app/lib/core/` | Modelos (`BreakRule`, `BreakEvent`) y planificador; sin dependencias de Flutter |
| Datos | `app/lib/data/` | Repositorio y base local (p. ej. SQLite con Drift) |
| Plataforma | `app/lib/platform/` | Notificaciones/alarmas en Android, bandeja e inicio automático en Windows |

## Cómo se disparan los avisos

- **Android:** el planificador calcula los próximos avisos del día y los entrega al sistema con `flutter_local_notifications` (`zonedSchedule`), así suenan aunque la app esté cerrada. Requiere permiso de alarmas exactas en Android 13+.
- **Windows:** la app vive en la bandeja del sistema y lleva el temporizador en proceso, porque Windows no soporta notificaciones repetitivas del sistema.

## Bloqueo de apps durante el descanso (Android)

Decisión en [ADR 0003](../adr/0003-android-break-lock.md).

1. Al llegar la hora, la alarma despierta la app, que inicia un **servicio en primer plano** con notificación visible.
2. El servicio dibuja una ventana `TYPE_APPLICATION_OVERLAY` a pantalla completa (permiso `SYSTEM_ALERT_WINDOW`, "Mostrar sobre otras apps") con la cuenta regresiva. Queda encima de cualquier app, también si el usuario pulsa Inicio o Recientes.
3. Al terminar la pausa, o con la salida de emergencia (mantener 3 s), el servicio quita la capa y registra el resultado.
4. Se implementa en Kotlin dentro de `app/android/` y se comunica con Dart mediante un *platform channel*.

**Límites:** el usuario puede revocar el permiso en Ajustes, bajar el panel de notificaciones o apagar la pantalla; algunas marcas cierran servicios en segundo plano. Es un compromiso personal, no un bloqueo inviolable. En v0.2 se evaluará un `AccessibilityService` que reabra la capa si se cambia de app, sabiendo que Google Play exige divulgación y declaración para ese uso.

## Sincronización (fase posterior)

API propia en `server/` con NestJS + TypeORM y PostgreSQL. Guarda perfil y historial; más adelante coordina qué dispositivo avisa (push con Firebase Cloud Messaging).

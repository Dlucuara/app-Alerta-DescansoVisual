# Requisitos del MVP (v0.1)

Plataformas: Windows 10/11 y Android (celular y tablet). Sin cuenta ni conexión a internet.

## Funcionales

| ID | Requisito | Criterio de aceptación |
| --- | --- | --- |
| RF-01 | Pausa activa configurable | Por defecto cada 60 min durante 5 min; intervalo 30–120 min, duración 1–15 min |
| RF-02 | Micro descanso 20-20-20 activable | Desactivado por defecto; al activarlo avisa cada 20 min durante 20 s |
| RF-03 | Notificación del sistema | Llega con la app cerrada (Android) o en bandeja (Windows); botón "Empezar descanso". En Android, con la app en segundo plano, una notificación fija lleva la cuenta atrás hasta el próximo descanso. Cuando un descanso llega a su fin, notificación "Descanso terminado" con sonido (y vibración en Android) |
| RF-04 | Pantalla de descanso | Cuenta regresiva y una sugerencia (mirar lejos, parpadear, estirarse) |
| RF-05 | Posponer y saltar | Posponer 5 min, máximo 2 veces seguidas; saltar queda registrado |
| RF-06 | Iniciar, pausar y detener | El contador empieza detenido: "Iniciar" empieza a contar hasta el próximo descanso y sigue en marcha (también al cerrar y abrir la app) hasta "Detener". "Pausar" 30 min o 1 h congela la cuenta; "Reanudar" sigue donde iba. "Detener" termina la cuenta; "Iniciar" vuelve a empezar desde cero. Una barra arriba en Inicio se llena a medida que se acerca el descanso: de turquesa a amarillo con una luz que la recorre en marcha, ámbar y quieta en pausa, vacía y gris detenida |
| RF-07 | Horario activo | Interruptor opcional "Limitar a un horario", apagado por defecto (avisa a cualquier hora). Si se enciende, solo avisa dentro del horario (por defecto 08:00–22:00) |
| RF-08 | Bandeja en Windows | Ícono con tiempo restante, menú y arranque con el sistema |
| RF-09 | Historial local | Descansos hechos, pospuestos y saltados por día |
| RF-10 | Bloqueo de apps durante el descanso (Android) | En celular y tablet, una capa a pantalla completa cubre cualquier app durante toda la pausa y no se puede cerrar con el botón Atrás |
| RF-11 | Salida de emergencia | Mantener presionado 3 s un botón termina el bloqueo y lo registra como "interrumpido"; las llamadas entrantes no se bloquean |
| RF-12 | Apariencia | Tema: según el dispositivo, claro u oscuro. Color: el del dispositivo (fondo de pantalla en Android 12+, color de acento en Windows, donde exista) o uno fijo (verde azulado, azul, índigo, morado, rosa, rojo, naranja, amarillo, verde); el texto mantiene contraste WCAG AA en todas las combinaciones. Estilo del temporizador del descanso: clásico (anillo), retro (dígitos de 7 segmentos), analógico (esfera) o minimalista, con vista previa en Ajustes |
| RF-13 | Ausencia del computador (Windows) | El tiempo sin usar teclado ni mouse cuenta como descanso: al menos la duración de la pausa activa (5 min por defecto) cuenta como pausa activa; si no, al menos la del microdescanso (20 s, si está activo) cuenta como microdescanso. Un descanso que llega estando ausente no se muestra; al volver se registra como "ausente" y el contador empieza de nuevo (en todos los dispositivos sincronizados). Con un celular o tablet vinculado (sincronización con push), la ausencia pudo pasarse mirándolo, así que solo cuenta si en ese tiempo llegó un descanso y pudo pasar completo: el celular se bloqueó entonces |
| RF-14 | No interrumpir si está ocupado | Ajuste de cada dispositivo, activado por defecto. Un descanso que llega mientras el usuario está ocupado espera y aparece cuando lleva unos 30 s libre. Ocupado significa, en Windows, una app a pantalla completa o presentación, o una app que usa el micrófono o la cámara; en Android, No molestar o una llamada. Cada dispositivo decide por su cuenta: otro puede mostrar el descanso. "Empezar descanso ahora" siempre funciona. En Windows, el tiempo ocupado no cuenta como ausencia (RF-13). En Android, un descanso en espera que el usuario pasa con la pantalla apagada al menos su duración (una noche con No molestar) se registra como "ausente" y el contador empieza de nuevo, así no aparece al tomar el celular |
| RF-15 | Descanso a pantalla completa (Windows) | Ajuste de cada dispositivo, activado por defecto. El descanso ocupa el monitor donde está la ventana de la app; los demás monitores quedan como están. Al terminar, la ventana vuelve a su tamaño y lugar. Desactivado, el descanso se muestra en la ventana de la app, por encima de las demás |
| RF-16 | Estadísticas semanales | Historial tiene una vista Semana: el porcentaje de pausas activas en las que se descansó (hechas o ausente) entre las que terminaron, comparado con la semana anterior (la semana en curso, con los mismos días), y una franja de cielo por día con una marca en cada descanso. Los saltados e interrumpidos cuentan como perdidos; los pospuestos y los descansos 20-20-20 van aparte. Indica a qué horas se pierde la mayoría, cuando hay un patrón así |
| RF-17 | Idioma | Ajustes > Idioma: el del dispositivo (por defecto) o siempre español, inglés, portugués, francés, alemán o italiano. Es propio de cada dispositivo y no se sincroniza. También cambia el menú de la bandeja de Windows, las notificaciones y la capa de descanso de Android. Un dispositivo en otro idioma muestra inglés |
| RF-18 | Contador olvidado | Windows: tras 2 h sin usar el computador, el contador se detiene en todos los dispositivos. Al volver lo dice una notificación con un botón Iniciar; Inicio lo dice en todos los dispositivos. Un video o una reunión (como en RF-14) cuentan como uso, y el tiempo fuera del horario activo no cuenta |
| RF-19 | Parpadeo guiado | Una pausa activa de 3 min o más empieza con 15 parpadeos lentos (cerrar, apretar, abrir; cerca de 1,5 min), hasta 3 veces al día y con al menos 3 h entre una y otra. La pantalla se oscurece y se aclara como los párpados; el PC suena y el celular vibra, para seguirlo con los ojos cerrados. Se puede omitir sin terminar la pausa. En Ajustes > Descansos se desactiva, o solo su sonido y vibración |
| RF-20 | Borrar la cuenta | Con la sesión iniciada, Ajustes > Borrar mi cuenta pregunta primero y luego borra la cuenta y sus datos en el servidor (ajustes, contador, historial, tokens de push) y cierra la sesión. Cada dispositivo conserva su propio historial |
| RF-21 | CAPTCHA | Antes de cada código para entrar, la app abre en el navegador una página que comprueba que lo pide una persona, y vuelve con el resultado. Se puede cancelar y reintentar. Solo en versiones compiladas con `CAPTCHA_URL` |
| RF-22 | Páginas de privacidad | Páginas web públicas con la política de privacidad y cómo borrar la cuenta, en los seis idiomas de RF-17: el del navegador o el del enlace (`#es`). Se pueden leer sin JavaScript. Ajustes enlaza a la política; si no se abre un navegador, muestra la dirección. Un cambio en lo que la app guarda o envía actualiza la política y su fecha |
| RF-23 | Cuenta de prueba | En versiones compiladas con `REVIEW_EMAIL`, ese correo entra con contraseña en lugar de código, para la revisión de las tiendas. El CAPTCHA se mantiene. Los demás entran con código |

## No funcionales

- El planificador está en Dart puro con pruebas unitarias (cobertura ≥ 80 % en `core/`).
- En Android, la app solicita los permisos de notificaciones y alarmas exactas y explica por qué.
- Los textos de la interfaz están en los seis idiomas de RF-17; un texto nuevo los necesita todos.
- El bloqueo pide el permiso "Mostrar sobre otras apps" con una pantalla que explica para qué se usa; si se niega, la app sigue funcionando solo con notificaciones.

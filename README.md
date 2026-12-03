# Internet por USB para Galaxy Tab A11

Comparte la conexión a internet de un PC con Windows con una Samsung Galaxy Tab A11 (SM-X133) por cable USB (*reverse tethering*), sin root ni Wi-Fi, usando ADB y [Gnirehtet](https://github.com/Genymobile/gnirehtet).

## Requisitos

- Windows 10/11 con `winget`
- [Git for Windows](https://git-scm.com/download/win) (el asistente usa Git Bash)
- Cable USB **de datos**

## Uso

Haz doble clic en `scripts\setup-gnirehtet.cmd`.

El asistente guía los pasos en la tablet y, en el PC, instala ADB y Gnirehtet v2.5.1 (verificando su SHA-256) en `C:\gnirehtet`. Al final ofrece activar el arranque automático al iniciar sesión.

Si prefieres hacerlo a mano, o algo falla, sigue la [guía paso a paso](internet-tablet-gnirehtet.md), que incluye solución de problemas.

## Limitaciones

- Solo TCP y UDP sobre IPv4: `ping` y los sitios solo IPv6 no funcionan.
- Gnirehtet no tiene mantenimiento activo.
- Requiere dejar desactivado el Bloqueador automático de Samsung y activada la depuración USB, lo que reduce la seguridad de la tablet.

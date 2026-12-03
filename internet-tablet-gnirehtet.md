# Internet por USB para Galaxy Tab A11 (SM-X133) con Gnirehtet

Comparte la conexión a internet del PC con Windows hacia la tablet a través del cable USB (*reverse tethering*), sin root ni Wi-Fi.

| Componente | Versión / dato |
|---|---|
| Tablet | Samsung Galaxy Tab A11 SM-X133 (Wi-Fi), Android 16 / One UI 8.5 |
| PC | Windows 10/11, un solo usuario |
| ADB | Android SDK Platform-Tools (winget `Google.PlatformTools`) |
| Gnirehtet | v2.5.1 (Rust, win64) — proyecto sin mantenimiento activo |
| Ruta de instalación | `C:\gnirehtet` |

---

## Paso 1. Preparar la tablet

1. **Habilitar Opciones de desarrollador**
   *Ajustes > Acerca de la tablet > Información de software* → tocar **Número de compilación** 7 veces.

2. **Desactivar el Bloqueador automático**
   *Ajustes > Seguridad y privacidad > Bloqueador automático* → **Desactivado**.
   - Con el bloqueador activo, la tablet rechaza los comandos que llegan por USB, así que ADB no funciona.
   - One UI 8.5 puede reactivarlo solo después de 30 minutos. Comprueba que sigue apagado pasado ese tiempo.

3. **Activar la depuración USB**
   *Ajustes > Opciones de desarrollador*:
   - **Depuración por USB** → Activado → **Aceptar**.
   - **Desactivar tiempo de espera de autorizaciones ADB** → Activado (si aparece).

4. **Proteger la batería** (la tablet estará siempre conectada)
   *Ajustes > Batería > Protección de la batería* → **Máxima (80 %)**.

---

## Paso 2. Instalar ADB en Windows

En PowerShell:

```powershell
winget install -e --id Google.PlatformTools
```

Cierra la terminal y abre una nueva para que el `PATH` se actualice. Luego:

```powershell
adb version
```

---

## Paso 3. Autorizar el PC en la tablet

1. Conecta la tablet al PC con un **cable USB de datos**.
2. Ejecuta:
   ```powershell
   adb devices
   ```
3. En la tablet aparece **¿Permitir depuración por USB?** → marca **Permitir siempre desde este equipo** → **Permitir**.
4. Repite `adb devices`. El estado debe ser `device` (no `unauthorized`).

> Si la tablet no aparece en la lista, instala el **Samsung Android USB Driver**, desconecta el cable y vuelve a conectarlo.

---

## Paso 4. Instalar Gnirehtet en `C:\gnirehtet`

En PowerShell (no hace falta abrirlo como administrador):

```powershell
$ver  = "v2.5.1"
$url  = "https://github.com/Genymobile/gnirehtet/releases/download/$ver/gnirehtet-rust-win64-$ver.zip"
$zip  = "$env:TEMP\gnirehtet.zip"
$tmp  = "$env:TEMP\gnirehtet-extract"
$dest = "C:\gnirehtet"

Invoke-WebRequest -UseBasicParsing -Uri $url -OutFile $zip -ErrorAction Stop

$hash = (Get-FileHash $zip -Algorithm SHA256).Hash
if ($hash -ne "7F5B1063E7895182AA60DEF1437E50363C3758144088DCD079037BB7C3C46A1C") { throw "Hash no coincide: $hash" }

Expand-Archive -Path $zip -DestinationPath $tmp -Force
New-Item -ItemType Directory -Path $dest -Force | Out-Null
Move-Item -Path "$tmp\gnirehtet-rust-win64\*" -Destination $dest -Force
Remove-Item $zip, $tmp -Recurse -Force

Get-ChildItem $dest
```

El script descarga el ZIP oficial, comprueba su SHA-256 y deja los archivos directamente en `C:\gnirehtet`, sin la subcarpeta `gnirehtet-rust-win64` que trae el ZIP.

**Resultado esperado** en `C:\gnirehtet`:

```
gnirehtet.apk
gnirehtet.exe
gnirehtet-run.cmd
```

> No hace falta copiar `adb.exe`, `AdbWinApi.dll` ni `AdbWinUsbApi.dll`: winget ya dejó ADB en el `PATH`.

---

## Paso 5. Prueba manual

Con la tablet conectada:

```powershell
cd C:\gnirehtet
.\gnirehtet.exe run
```

1. El comando instala `gnirehtet.apk`, configura `adb reverse` y arranca el reenvío.
2. En la tablet aparece una **solicitud de conexión VPN** → **Aceptar**.
3. En la barra de estado aparece un **icono de llave**.
4. Abre una página web en la tablet. **No uses ping para probar:** Gnirehtet solo pasa TCP y UDP sobre IPv4, así que el ping suele fallar.
5. Para detener la prueba: `Ctrl + C`.

---

## Paso 6. Evitar que Android cierre la aplicación

En la tablet: *Ajustes > Aplicaciones > Gnirehtet > Batería* → **Sin restricciones**.

---

## Paso 7. Arranque automático al iniciar sesión

`autorun` activa la conexión en cualquier dispositivo conectado, ahora o más adelante, y la recupera si se desconecta el cable.

Se registra en el inicio de sesión del usuario y se ejecuta en segundo plano, sin ventana (`conhost --headless`). No hace falta ser administrador, a diferencia de `schtasks /sc onlogon`.

```cmd
reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\Run" /v Gnirehtet /t REG_SZ /d "conhost.exe --headless C:\gnirehtet\gnirehtet.exe autorun" /f
```

- Para arrancarlo ahora sin reiniciar: `conhost.exe --headless C:\gnirehtet\gnirehtet.exe autorun`
- Para detenerlo: `taskkill /im gnirehtet.exe /f`
- Para quitar el arranque automático: `reg delete "HKCU\Software\Microsoft\Windows\CurrentVersion\Run" /v Gnirehtet /f`

---

## Verificación final

- [ ] `adb devices` muestra la tablet como `device`
- [ ] El icono de llave aparece en la tablet
- [ ] Una página web carga en la tablet
- [ ] Tras reiniciar el PC, la conexión vuelve sin intervención
- [ ] El Bloqueador automático sigue desactivado después de 30 minutos

---

## Solución de problemas

| Síntoma | Causa probable | Acción |
|---|---|---|
| `adb devices` no muestra la tablet | Falta el driver o el cable solo carga | Instalar Samsung Android USB Driver; usar un cable de datos |
| Estado `unauthorized` | No se autorizó el PC | Aceptar el aviso en la tablet; si no aparece: *Opciones de desarrollador > Revocar autorizaciones de depuración USB* y reconectar |
| ADB deja de responder sin motivo | El Bloqueador automático se reactivó | Desactivarlo otra vez (Paso 1.2) |
| Desaparece el icono de llave | Android cerró la app o se desconectó el cable | Revisar el Paso 6; `autorun` reconecta solo. Manualmente: `.\gnirehtet.exe tunnel` |
| Carga la web pero falla el ping | Limitación de Gnirehtet (no pasa ICMP) | Normal, no requiere acción |
| Fallan sitios que solo usan IPv6 | Gnirehtet no admite IPv6 | Sin solución con esta herramienta |

---

## Referencias

- Gnirehtet: https://github.com/Genymobile/gnirehtet
- Bloqueador automático de Samsung: https://www.samsung.com/latin_en/support/mobile-devices/protect-your-galaxy-device-with-the-new-auto-blocker-feature/
- Platform-Tools en winget: https://winstall.app/apps/Google.PlatformTools

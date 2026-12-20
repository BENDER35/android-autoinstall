# Mirror Status
- GitHub: https://github.com/BENDER35/sc_autoinst_and_C20
- GitLab: https://gitlab.com/BENDER_5000/sc_autoinst_and_C20

This project is mirrored between GitHub and GitLab for backup and accessibility.


**Inventaria las aplicaciones de este equipo Linux y genera un plan para instalar sus equivalentes en Android (Termux / F-Droid / Play Store).**

[English](README.en.md) · [Asturianu / bable](README.ast.md) · [Guía didáctica (ES)](docs/GUIA_DIDACTICA_ES.md) · [Tutorial (EN)](docs/TUTORIAL_EN.md) · [Guía (AST)](docs/GUIA_DIDACTICA_AST.md)

> **Importante:** el modo seguro es `--plan`: **no instala nada**. Las apps con interfaz de Play Store/F-Droid **no se pueden instalar en silencio** en Android sin permisos de sistema; el script abre sus fichas y guarda todos los enlaces para que confirmes tú. La paquetería de línea de órdenes sí se instala con `pkg` cuando usas `--apply`.

## Qué hace

1. **En el PC (Linux):** detecta aplicaciones de escritorio (`.desktop`), Snap, Flatpak y paquetes instalados manualmente con APT. En este equipo se detectaron **897 aplicaciones**.
2. **Traduce cada app** a un equivalente Android usando [`catalog/mapping.tsv`](catalog/mapping.tsv). Si no existe versión Android, propone una alternativa (p. ej. Thunderbird → K-9 Mail, LibreOffice → WPS Office, GIMP → editor de imágenes de F-Droid, Docker → `proot-distro`). Los juegos de Steam y las herramientas específicas de PC se marcan como *sin equivalente verificado*.
3. **En el móvil (Android/Termux):** detecta la partición de destino, su tamaño y espacio libre, la versión de Android (API), la arquitectura de CPU y qué tiendas hay instaladas. Calcula cuánto espacio se necesita y **descarta** lo que no cabe, lo que pide una API mayor o lo que no está disponible.
4. **Escribe un informe** en `inventory/plan.txt` y, con `--apply`, instala paquetes Termux y abre las fichas de las apps pendientes.
5. **Sincronización bidireccional automática** GitHub ↔ GitLab (GitHub Actions + GitLab CI), con resolución de conflictos por fecha.
6. **Release ZIP** publicable con `scripts/build_release.sh`.

## Requisitos

### En el PC
- Linux con `apt`, `snap` y/o `flatpak` (lo que no esté instalado se omite).
- Python 3.

### En Android
- [Termux](https://f-droid.org/packages/com.termux/) (NO la versión de Google Play, que está abandonada).
- `pkg install python` dentro de Termux.
- Opcional: F-Droid y/o Google Play Store para las apps con interfaz.
- Opcional: `termux-setup-storage` si quieres instalar APKs desde la tarjeta SD.

## Inicio rápido

### 1. Generar el inventario (en el PC)

```bash
python3 scripts/generar_inventario.py
cat inventory/resumen.txt
```

Salida real de este equipo:

```text
Aplicaciones detectadas: 897
Auto-instalables:        115
Sin equivalente directo: 591
```

Se crea `inventory/apps.json` con el origen, la categoría, el destino Android, el tamaño estimado, la API mínima, las alternativas y las notas de cada aplicación.

### 2. Copiar al móvil y planificar (en Termux)

```bash
pkg install python git
git clone https://github.com/BENDER35/android-autoinstall.git
cd android-autoinstall
bash scripts/auto_install_android.sh --plan
cat inventory/plan.txt
```

Ejemplo de salida:

```text
Partición de destino: /data/user/0/com.termux/files/usr
  tamaño: 2.10 GB | libre: 1.42 GB | margen mínimo: 512 MB
Ya instalados: 6
Descartados sin tienda: 29
Espacio estimado necesario: 453 MB
```

### 3. Aplicar y verificar

```bash
bash scripts/auto_install_android.sh --apply          # pregunta confirmación
bash scripts/auto_install_android.sh --apply --yes    # sin preguntar
bash scripts/auto_install_android.sh --verify
```

Opciones útiles: `--inventory ARCHIVO`, `--report ARCHIVO`, `--offline-dir DIR` (APKs locales), `--open-limit N`, `--min-free-mb N`, `--target PATH`.

## Estructura

```text
catalog/mapping.tsv              Reglas de equivalencia Linux -> Android
inventory/apps.json              Inventario generado en este equipo (897 apps)
inventory/resumen.txt            Resumen legible del inventario
inventory/plan.txt               Informe generado en el móvil (se ignora en git)
scripts/generar_inventario.py    Paso 1: detectar y mapear en Linux
scripts/auto_install_android.sh  Paso 2: planificar / instalar / verificar en Android
scripts/sync_mirror.sh           Sincronización bidireccional GitHub <-> GitLab
scripts/build_release.sh         Genera el ZIP de la release
docs/                            Guías en español, inglés y asturiano
.github/workflows/sync-mirror.yml  Mirror automático desde GitHub
.gitlab-ci.yml                   Mirror automático desde GitLab
```

## Mirror GitHub ↔ GitLab

- GitHub: <https://github.com/BENDER35/android-autoinstall>
- GitLab: <https://gitlab.com/BENDER_5000/android-autoinstall>

`scripts/sync_mirror.sh` compara los dos historiales:

| Situación | Acción |
|---|---|
| Iguales | No hace nada |
| GitLab rezagado | Empuja GitHub → GitLab |
| GitHub rezagado | Empuja GitLab → GitHub |
| Historiales divergentes | Fusiona; en conflicto gana la versión con commit más reciente para ese fichero |

Cada commit del bot lleva `[skip mirror]` para evitar bucles. GitHub Actions sincroniza en cada `push` a `main` y cada 15 minutos; GitLab CI hace lo propio en `push`, `schedule` y ejecución manual. Los tokens (`GL_TOKEN` en GitHub, `GH_TOKEN` y `GL_TOKEN` en GitLab) están como secretos ofuscados, nunca en el código.

## Release

```bash
scripts/build_release.sh 1.0.0
# Crea android-autoinstall-v1.0.0.zip
```

Publicada en <https://github.com/BENDER35/android-autoinstall/releases>.

## Privacidad y límites

- `inventory/apps.json` revela qué software tienes instalado. Revísalo antes de subirlo a un repo público.
- Los tamaños son **estimaciones** del catálogo, no valores reales de las tiendas.
- Android exige confirmación manual para instalar apps de usuario; ningún script de Termux puede eludirlo sin root o permisos de sistema.
- Revisa siempre `alternativas` y `notas` antes de aceptar una sustitución.

Licencia MIT. Hecho para automatizar inventario y planificación, no para saltarse permisos de Android.

## Uso en Windows

- **WSL2 (recomendado):** `wsl --install`, después abre Ubuntu y ejecuta los scripts `.sh` como en Linux.
- **PowerShell nativo:** los scripts de espejo tienen versión `.ps1` en `scripts/`:

```powershell
$env:GITLAB_TOKEN = "tu-token-de-gitlab"
.\scripts\mirror-to-gitlab.ps1
$env:GH_TOKEN = "tu-token-de-github"
.\scripts\mirror-to-github.ps1
```

- Si el script principal solo existe en Bash, ejecútalo desde WSL o Git Bash.


## Uso en Android

- **Termux (recomendado):** instala Termux desde F-Droid y ejecuta `pkg update && pkg install git openssh`; después clona el repositorio con `git clone <url>`.
- **Scripts de espejo para Termux:** están en `scripts/` con el sufijo `.termux.sh`:

```bash
export GITLAB_TOKEN="tu-token-de-gitlab"
./scripts/mirror-to-gitlab.termux.sh
export GH_TOKEN="tu-token-de-github"
./scripts/mirror-to-github.termux.sh
```

- Los scripts `.sh` originales también funcionan en Termux. Si alguna herramienta requiere escritorio, usa `proot-distro install ubuntu`.


## Versión Windows (.NET)

El espejo también está implementado en C#/.NET 10 en `dotnet/MirrorNet`:

```powershell
cd dotnet\MirrorNet
dotnet publish -c Release -r win-x64 --self-contained false
$env:GITLAB_TOKEN = "tu-token-de-gitlab"
.\bin\Release\net10.0\win-x64\publish\MirrorNet.exe --to=gitlab
$env:GH_TOKEN = "tu-token-de-github"
.\bin\Release\net10.0\win-x64\publish\MirrorNet.exe --to=github
```

Los repositorios de destino ya vienen configurados en `mirror.json`; también puedes indicarlos con `--repo=owner/name.git`.

<!-- PLATAFORMAS:INICIO -->
## Plataformas: Windows · Android (APK) · Termux y espejo GitHub <-> GitLab

| Plataforma | Versión en este repo | Uso |
|---|---|---|
| Linux | Programa principal del repo (`ver README`) | Ejecuta el programa como indica el README principal |
| Windows | `windows/android-autoinstall.cmd` / `windows/android-autoinstall.ps1` | `powershell -ExecutionPolicy Bypass -File windows\android-autoinstall.ps1 --list` · `windows\android-autoinstall.cmd` |
| Android (APK) | `android/android-autoinstall.apk` (WebView + puente a Termux) | Instala el APK y pulsa «Ejecutar en Termux» (requiere Termux de F-Droid) |
| Termux | `termux/android-autoinstall.sh` | `bash termux/android-autoinstall.sh --install` · `bash termux/android-autoinstall.sh --list` · `bash termux/android-autoinstall.sh --run 1` |

- **Espejo bidireccional automático:** GitHub: https://github.com/BENDER35/android-autoinstall · GitLab: https://gitlab.com/BENDER_5000/android-autoinstall
- GitLab → GitHub: *push mirror* nativo de GitLab (Settings → Repository → Mirroring) + respaldo `mirror-pull-gitlab.yml`.
- GitHub → GitLab: workflow `mirror-to-gitlab.yml` + `scripts/mirror.sh --to gitlab` (sin `--force`; si diverge, avisa).
- Verificar sin escribir: `bash scripts/mirror.sh --to gitlab --verify` y `bash scripts/mirror.sh --to github --verify`.
- Detalle completo y comandos de compilación: [`PLATAFORMAS.md`](PLATAFORMAS.md).
<!-- PLATAFORMAS:FIN -->

---

## Versión para Linux de bajos recursos / equipos antiguos (release aparte)

Se publica una release separada **`v2026.12.20-lowres`** pensada para equipos con pocos recursos o hardware antiguo.

### Artefactos (según el proyecto)
- `*-linux-portable.zip` / `.tar.gz`: paquete portable para Linux (scripts/JAR/binarios incluidos cuando aplica).
- `*_all.deb` / `*_amd64.deb`: paquete Debian/Ubuntu.
- `*-windows-x64.zip`: ejecutable/paquete para Windows x64 (cuando aplica).
- `*-linux-x64.zip`, `*-linux-arm64.zip`, `*-linux-armhf.zip`: binarios Linux (cuando aplica).
- `*.jar`: ejecutable Java (requiere JRE 8+), opción ligera para equipos antiguos.

### Recomendaciones para equipos antiguos / bajos recursos
- Preferir el binario/script/ JAR más simple (menor RAM/CPU).
- En Linux usar `.deb` o el paquete portable `.tar.gz`.
- Evitar modos con historial completo o ejecución paralela masiva; usar opciones de límite cuando existan.
- No requiere GPU ni servicios en segundo plano.

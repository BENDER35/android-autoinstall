# android-autoinstall

**Inventaria les aplicaciones instalaes nesti ordenador Linux y prepara un plan pa instalar les sos equivalentes n'Android (Termux / F-Droid / Play Store).**

[Español](README.md) · [English](README.en.md) · [Guía didáctica (ES)](docs/GUIA_DIDACTICA_ES.md) · [Tutorial (EN)](docs/TUTORIAL_EN.md) · [Guía didáctica (AST)](docs/GUIA_DIDACTICA_AST.md)

> **Atención:** el mou seguru ye `--plan`: **nun instala nada**. Les aplicaciones con interfaz de Play Store/F-Droid nun se puen instalar silenciosamente dende Termux; Android pide la to confirmación. El script abre les finesques y guarda tolos enllaces. Los paquetes de llinia de comandos sí s'instalen con `pkg` cuando uses `--apply`.

## Qué fai

1. N'ordinador atopa les aplicaciones d'escritoriu (`.desktop`), Snap, Flatpak y paquetes APT instalaos a mano. Nesti equipu atopáronse **897 aplicaciones**.
2. Traduz ca una a un equivalente d'Android usando [`catalog/mapping.tsv`](catalog/mapping.tsv). Si nun hai versión d'Android, propón una alternativa (Thunderbird → K-9 Mail, LibreOffice → WPS Office, GIMP → editor d'imáxenes de F-Droid, Docker → `proot-distro`). Los xuegos de Steam y les ferramientes propies de PC queden marcaes como *sen equivalente verificáu*.
3. Nel móvil detecta la partición de destino, el so tamañu y espaciu llibre, la versión d'Android (API), l'arquiteutura de la CPU y qué tiendes hai. Calcula cuánto espaciu fai falta y **refuga** lo que nun cabe, pide una API mayor o nun ta disponible.
4. Escribi l'informe en `inventory/plan.txt` y, con `--apply`, instala los paquetes de Termux y abre les finesques pendientes.
5. Caltién un **espeyu bidireccional automáticu** GitHub ↔ GitLab, con resolución de conflictos por data.
6. Prepara un ZIP de release con `scripts/build_release.sh`.

## Requisitos

- Ordenador: Linux con `apt`, `snap` y/o `flatpak` y Python 3.
- Móvil: [Termux de F-Droid](https://f-droid.org/packages/com.termux/) (non la versión de Play Store) y `pkg install python`.
- Opcional: F-Droid y/o Play Store, y `termux-setup-storage` pa instalar APKs de la tarxeta.

## Entamu rápidu

N'ordinador:

```bash
python3 scripts/generar_inventario.py
cat inventory/resumen.txt
# Aplicaciones detectaes: 897 | auto-instalables: 115 | ensin equivalente: 591
```

Nel móvil (Termux):

```bash
pkg install python git
git clone https://github.com/BENDER35/android-autoinstall.git
cd android-autoinstall
bash scripts/auto_install_android.sh --plan
cat inventory/plan.txt

bash scripts/auto_install_android.sh --apply          # pregunta confirmación
bash scripts/auto_install_android.sh --apply --yes    # ensin preguntar
bash scripts/auto_install_android.sh --verify
```

Opciones útiles: `--inventory ARCHIVU`, `--report ARCHIVU`, `--offline-dir DIR` (APKs locales), `--open-limit N`, `--min-free-mb N`, `--target PATH`.

## Estructura

```text
catalog/mapping.tsv              Regles d'equivalencia Linux -> Android
inventory/apps.json              Inventariu xenráu nesti equipu (897 apps)
scripts/generar_inventario.py    Pasu 1: detectar y traducir en Linux
scripts/auto_install_android.sh  Pasu 2: planiar / instalar / verificar n'Android
scripts/sync_mirror.sh           Sincronización bidireccional GitHub <-> GitLab
scripts/build_release.sh         Fai'l ZIP de la release
docs/                            Guíes n'español, inglés y asturianu
```

## Espeyu GitHub ↔ GitLab

- GitHub: <https://github.com/BENDER35/android-autoinstall>
- GitLab: <https://gitlab.com/BENDER_5000/android-autoinstall>

El script compara los dos historiales: si un va detrás, avanza l'otru; si divergieron, fusiona y en conflictu gana la versión col commit más reciente pa esi ficheru. Los commits del bot lleven `[skip mirror]` pa evitar bucles. GitHub Actions sincroniza en cada `push` a `main` y cada 15 minutos; GitLab CI fai lo mesmo en `push`, `schedule` y execución manual. Los tokens tan como secretos enmascarados, nunca nel códigu.

## Release

```bash
scripts/build_release.sh 1.0.0   # -> android-autoinstall-v1.0.0.zip
```

Publicada en <https://github.com/BENDER35/android-autoinstall/releases>.

## Avisos

- `inventory/apps.json` amuesa qué software tienes instalao: revísalo primero.
- Los tamaños son estimaciones del catálogu, non los reales de les tiendes.
- Android nun dexa saltase la confirmación manual ensin root o permisos de sistema.
- Revisa siempre `alternatives` y `notes` primero d'aceptar una sustitución.

Llicencia MIT.

# android-autoinstall

**Inventory the applications installed on a Linux PC and build a plan to install their Android equivalents (Termux / F-Droid / Play Store).**

[Español](README.md) · [Asturianu](README.ast.md) · [Didactic guide (ES)](docs/GUIA_DIDACTICA_ES.md) · [Tutorial (EN)](docs/TUTORIAL_EN.md) · [Guía (AST)](docs/GUIA_DIDACTICA_AST.md)

> **Important:** the safe mode is `--plan`: it **installs nothing**. GUI apps from Play Store/F-Droid cannot be silently installed by a normal Termux script — Android requires your confirmation. The script opens their store pages and saves every link. Command-line packages are installed with `pkg` only when you pass `--apply`.

## What it does

1. On the PC it detects desktop `.desktop` entries, Snap, Flatpak and manually installed APT packages. This machine has **897 applications**.
2. It maps each one to an Android equivalent via [`catalog/mapping.tsv`](catalog/mapping.tsv). When no native version exists it suggests an alternative (Thunderbird → K-9 Mail, LibreOffice → WPS Office, GIMP → an F-Droid image editor, Docker → `proot-distro`). Steam games and PC-only tools are marked as *no verified equivalent*.
3. On the phone it detects the target partition, its size and free space, Android API level, CPU architecture and available stores. It estimates the required space and **skips** items that do not fit, need a newer API, or are unavailable.
4. It writes `inventory/plan.txt` and, with `--apply`, installs Termux packages and opens the pending store pages.
5. It keeps a **bidirectional automatic mirror** GitHub ↔ GitLab, with timestamp-based conflict resolution.
6. It builds a release ZIP with `scripts/build_release.sh`.

## Requirements

- PC: Linux with `apt` / `snap` / `flatpak` (missing tools are skipped) and Python 3.
- Phone: [Termux from F-Droid](https://f-droid.org/packages/com.termux/) (not the abandoned Play Store build), plus `pkg install python`.
- Optional: F-Droid and/or Play Store, and `termux-setup-storage` for local APKs.

## Quick start

On the PC:

```bash
python3 scripts/generar_inventario.py
cat inventory/resumen.txt
# Applications detected: 897 | auto-installable: 115 | no equivalent: 591
```

On the phone (Termux):

```bash
pkg install python git
git clone https://github.com/BENDER35/android-autoinstall.git
cd android-autoinstall
bash scripts/auto_install_android.sh --plan
cat inventory/plan.txt

bash scripts/auto_install_android.sh --apply          # asks for confirmation
bash scripts/auto_install_android.sh --apply --yes    # non-interactive
bash scripts/auto_install_android.sh --verify
```

Useful flags: `--inventory FILE`, `--report FILE`, `--offline-dir DIR` (local APKs), `--open-limit N`, `--min-free-mb N`, `--target PATH`.

## Layout

| Path | Purpose |
|---|---|
| `catalog/mapping.tsv` | Linux → Android equivalence rules |
| `inventory/apps.json` | Generated inventory (897 apps) |
| `scripts/generar_inventario.py` | Step 1: detect + map on Linux |
| `scripts/auto_install_android.sh` | Step 2: plan / apply / verify on Android |
| `scripts/sync_mirror.sh` | Bidirectional GitHub ↔ GitLab sync |
| `scripts/build_release.sh` | Builds the release ZIP |
| `docs/` | Guides in Spanish, English and Asturian |

## Mirror

- GitHub: <https://github.com/BENDER35/android-autoinstall>
- GitLab: <https://gitlab.com/BENDER_5000/android-autoinstall>

The sync script fetches both histories: if one side is behind it fast-forwards the other; if they diverged it merges and resolves conflicts by choosing the newest commit for that file. Sync commits carry `[skip mirror]`. GitHub Actions runs on every push to `main` and every 15 minutes; GitLab CI runs on push, schedule and manual runs. Tokens are stored only as masked CI secrets.

## Release

```bash
scripts/build_release.sh 1.0.0   # -> android-autoinstall-v1.0.0.zip
```

Published at <https://github.com/BENDER35/android-autoinstall/releases>.

## Caveats

- `inventory/apps.json` reveals your installed software: review it before pushing to a public repo.
- Sizes are catalog estimates, not real store sizes.
- Manual confirmation in Android cannot be bypassed without root/system permissions.
- Always review `alternatives` and `notes` before accepting a substitution.

MIT license.

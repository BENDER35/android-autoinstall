# Tutorial — From your Linux PC to your Android phone, step by step

This tutorial explains what each command does and how to check the result. No programming knowledge is required, but you should be comfortable using a terminal.

## Key ideas

| Idea | Plain-English explanation |
|---|---|
| Inventory | A list of programs installed on your PC and where they came from (APT, Snap, Flatpak, desktop menu). |
| Equivalent | An Android app that does roughly the same job (Firefox instead of Chrome, K-9 Mail instead of Thunderbird). |
| Alternative | When the same app does not exist, a similar one is suggested (LibreOffice → WPS Office). |
| API level | Android's internal version number. Android 13 = API 33. An item with a higher `api_minima` is skipped. |
| Partition | A storage area with a fixed size and free space. The script measures the one used as the target. |
| Termux | A terminal and package manager inside Android. It installs command-line tools. |
| Mirror | An identical copy of the repository on another platform, synchronized automatically. |

## Lesson 1 — See what is installed (on the PC)

```bash
cd android-autoinstall
python3 scripts/generar_inventario.py
cat inventory/resumen.txt
```

**What happens inside:** the script reads `.desktop` files (the icons in your application menu), asks Snap and Flatpak, and runs `apt-mark showmanual` (packages you installed yourself, not automatic dependencies). It then applies `catalog/mapping.tsv`.

**Check it:**

```bash
python3 - <<'PY'
import json
d = json.load(open('inventory/apps.json'))
print('Total:', d['totales']['aplicaciones'])
for a in d['apps'][:5]:
    print(a['nombre'], '->', a['destino']['nombre'], '(', a['destino']['tipo'], ')')
PY
```

**Exercise:** find your favourite browser in `inventory/apps.json` and inspect its `destino`.

## Lesson 2 — Understand the catalog

Open `catalog/mapping.tsv`. Each line has 10 tab-separated columns:

```text
=firefox	Firefox	play	org.mozilla.firefox	WebBrowser	140	21	1	fdroid:org.mozilla.firefox	Official browser.
```

1. search pattern (`=` means exact match),
2. Android app name,
3. type (`termux`, `play`, `fdroid`, `apk`, `search`, `none`),
4. identifier (Termux package or Android package ID),
5. category,
6. estimated MB,
7. minimum API,
8. `1` if it can be automated,
9. alternatives,
10. explanatory note.

**Exercise:** add a rule for an app you use and regenerate the inventory.

## Lesson 3 — Measure the phone's storage

Inside Termux:

```bash
bash scripts/auto_install_android.sh --plan
```

The report shows:

- `size`: total capacity of the target partition;
- `free`: available space;
- `minimum margin`: space kept for the system (512 MB by default);
- `Skipped due to lack of space`: apps that will not fit.

It also lists partitions seen by Android (`/proc/partitions`) and mounts (`df -h`).

**Exercise:** change the margin and compare:

```bash
bash scripts/auto_install_android.sh --plan --min-free-mb 2048 --report inventory/plan-safe.txt
```

## Lesson 4 — Install carefully

```bash
bash scripts/auto_install_android.sh --apply
```

The script asks for confirmation. `--apply --yes` skips the question (useful for tests, risky if you have not read the plan).

- Termux packages are installed in one `pkg install -y` call.
- Store apps **are not installed silently**: their page is opened (10 by default) and all links are saved to `inventory/play_links.txt` and `inventory/fdroid_links.txt`. You tap "Install".
- If you have downloaded APKs, use `--offline-dir /sdcard/Download/apk`.

**Check it:**

```bash
bash scripts/auto_install_android.sh --verify
```

## Lesson 5 — The bidirectional mirror

The repository lives on GitHub and GitLab at the same time:

```text
push on GitHub ──> GitHub Actions ──> GitLab
push on GitLab ──> GitLab CI ──────> GitHub
every 15 min ────> GitHub Actions checks GitLab
```

Bot-generated commits carry `[skip mirror]`. When one bot pushes, the other sees the marker and does not push again: no infinite loop.

If two people edit the same file on different platforms, the version with the newest commit for that file wins. This is documented in `scripts/sync_mirror.sh`.

**Check the mirror:**

```bash
git ls-remote https://github.com/BENDER35/android-autoinstall.git refs/heads/main
git ls-remote https://gitlab.com/BENDER_5000/android-autoinstall.git refs/heads/main
```

Both should print the same hash.

## Lesson 6 — Release

```bash
scripts/build_release.sh 1.0.0
```

This creates `android-autoinstall-v1.0.0.zip` with code, catalog, inventory and guides, without `.git` or secrets. The ZIP is published on the GitHub *Releases* tab.

## Troubleshooting

| Problem | Fix |
|---|---|
| `Python required on device` | Run `pkg install python` in Termux. |
| `pkg: command not found` | You are outside Termux or using the abandoned Play Store build; install Termux from F-Droid. |
| `Skipped without store: N` | Install F-Droid/Play Store or review the saved links. |
| `Inventory not found` | Copy `inventory/apps.json` to the phone or clone the repo. |
| Many "no equivalent" apps | Normal: Steam games and PC-only tools have no Android version. Add catalog rules if you want. |
| Mirror does not push | Check that `GL_TOKEN` (GitHub) and `GH_TOKEN`/`GL_TOKEN` (GitLab) are still valid. |

## Summary

1. Inventory on Linux → `apps.json`.
2. Plan on Android → `plan.txt` (measures disk, API and stores).
3. Apply with `--apply` and check with `--verify`.
4. Automatic mirror and release ZIP.

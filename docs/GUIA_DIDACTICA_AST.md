# Guía didáctica — Del to Linux al to Android, pasu a pasu

Esta guía esplica qué fai cada comandu y cómo comprobar el resultáu. Nun fai falta saber programar, pero conviene manexar una terminal.

## Idees clave

| Idea | Esplicación sencilla |
|---|---|
| Inventariu | Llista de programes instalaos y d'ónde vienen (APT, Snap, Flatpak, menú d'aplicaciones). |
| Equivalente | App d'Android que fai más o menos lo mesmo (Firefox en llugar de Chrome, K-9 Mail en llugar de Thunderbird). |
| Alternativa | Si nun esiste la mesma app, propónse una paecida (LibreOffice → WPS Office). |
| API d'Android | Númberu internu de versión. Android 13 = API 33. Un elementu con `api_minima` mayor omítese. |
| Partición | Zona d'almacenamientu con un tamañu y un espaciu llibre determinaos. El script midi la que s'usa como destino. |
| Termux | Terminal y xestor de paquetes dientro d'Android. Instala ferramientes de llinia de comandos. |
| Espeyu | Copia idéntica del repositoriu n'otra plataforma, sincronizada automáticamente. |

## Lleición 1 — Ver qué tienes instao (n'ordenador)

```bash
cd android-autoinstall
python3 scripts/generar_inventario.py
cat inventory/resumen.txt
```

**Qué pasa per dientro:** el script llee los ficheros `.desktop` (los iconos del menú), pregunta a Snap y Flatpak y executa `apt-mark showmanual` (paquetes que instalasti tú, non dependencies automátiques). Dempués aplica `catalog/mapping.tsv`.

**Comprueba:**

```bash
python3 - <<'PY'
import json
d = json.load(open('inventory/apps.json'))
print('Total:', d['totales']['aplicaciones'])
for a in d['apps'][:5]:
    print(a['nombre'], '->', a['destino']['nombre'], '(', a['destino']['tipo'], ')')
PY
```

**Exerciciu:** atopa'l to navegador favoritu en `inventory/apps.json` y mira qué `destino` tien.

## Lleición 2 — Entender el catálogu

Abre `catalog/mapping.tsv`. Ca llinia tien 10 columnes separaes por tabuladores:

```text
=firefox	Firefox	play	org.mozilla.firefox	WebBrowser	140	21	1	fdroid:org.mozilla.firefox	Navegador oficial.
```

1. patrón de busca (`=` quier dicir coincidencia exacta),
2. nome de l'app n'Android,
3. tipu (`termux`, `play`, `fdroid`, `apk`, `search`, `none`),
4. identificador (paquete de Termux o d'Android),
5. categoría,
6. MB estimaos,
7. API mínima,
8. `1` si se pue automatizar,
9. alternatives,
10. nota esplicativa.

**Exerciciu:** añade una regla pa una app que uses y vuelve a xenerar l'inventariu.

## Lleición 3 — Midir l'almacenamientu nel móvil

Dientro de Termux:

```bash
bash scripts/auto_install_android.sh --plan
```

L'informe amuesa:

- `tamaño`: capacidá total de la partición de destino;
- `libre`: espaciu disponible;
- `margen mínimu`: espaciu que se reserva pal sistema (512 MB por defectu);
- `Descartados por falta de espacio`: apps que nun caben.

Tamién llista les particiones que ve Android (`/proc/partitions`) y los montaxes (`df -h`).

**Exerciciu:** cambia'l marxe y compara:

```bash
bash scripts/auto_install_android.sh --plan --min-free-mb 2048 --report inventory/plan-seguro.txt
```

## Lleición 4 — Instalar con sen

```bash
bash scripts/auto_install_android.sh --apply
```

El script pregunta confirmación. `--apply --yes` nun pregunta (útil en pruebes, peligrosu si nun lleisti'l plan).

- Los paquetes de Termux instálense d'una vez con `pkg install -y`.
- Les apps de tienda **nun s'instalen soles**: abrese la so finesca (10 por defectu) y guarden tolos enllaces en `inventory/play_links.txt` y `inventory/fdroid_links.txt`. Tu pulses «Instalar».
- Si tienes APKs descargaos, usa `--offline-dir /sdcard/Download/apk`.

**Comprueba:**

```bash
bash scripts/auto_install_android.sh --verify
```

## Lleición 5 — L'espeyu bidireccional

El repositoriu ta en GitHub y GitLab a la vez:

```text
push en GitHub ──> GitHub Actions ──> GitLab
push en GitLab ──> GitLab CI ──────> GitHub
cada 15 min ────> GitHub Actions comprueba GitLab
```

Los commits xeneraos polos bots lleven `[skip mirror]`. Cuando un bot empuja, l'otru ve la marca y nun vuelve a empujar: nun hai bucle infinitu.

Si dos persones editen el mesmu ficheru en plataformes distintes, gana la versión col commit más reciente pa esi ficheru. Ta documentao en `scripts/sync_mirror.sh`.

**Comprueba l'espeyu:**

```bash
git ls-remote https://github.com/BENDER35/android-autoinstall.git refs/heads/main
git ls-remote https://gitlab.com/BENDER_5000/android-autoinstall.git refs/heads/main
```

Diben amosar el mesmu hash.

## Lleición 6 — Release

```bash
scripts/build_release.sh 1.0.0
```

Créase `android-autoinstall-v1.0.0.zip` con códigu, catálogu, inventariu y guíes, ensin `.git` nin secretos. El ZIP publícase na pestaña *Releases* de GitHub.

## Solución de problemes

| Problema | Solución |
|---|---|
| `Se necesita Python en el dispositivo` | `pkg install python` en Termux. |
| `pkg: command not found` | Tás fuera de Termux o usas la versión de Play Store; instala Termux dende F-Droid. |
| `Descartados sin tienda: N` | Instala F-Droid/Play Store o revisa los enllaces guardaos. |
| `No existe el inventario` | Copia `inventory/apps.json` al móvil o clona'l repo. |
| Demasiaes apps «sin equivalente» | Normal: xuegos de Steam y ferramientes de PC nun tienen versión Android. Añade regles al catálogu. |
| L'espeyu nun empuja | Revisa que los secretos `GL_TOKEN` (GitHub) y `GH_TOKEN`/`GL_TOKEN` (GitLab) sigan vixentes. |

## Resumen

1. Inventariar en Linux → `apps.json`.
2. Planiar n'Android → `plan.txt` (mide discu, API y tiendes).
3. Aplicar con `--apply` y verificar con `--verify`.
4. Espeyu automáticu y release ZIP.

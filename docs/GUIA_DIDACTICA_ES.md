# Guía didáctica — De tu Linux a tu Android, paso a paso

Esta guía explica **qué hace cada comando** y cómo comprobar el resultado. No necesitas saber programación, pero sí sentirte cómodo con una terminal.

## Conceptos clave

| Concepto | Explicación sencilla |
|---|---|
| Inventario | Lista de programas que tienes instalados y de dónde vienen (APT, Snap, Flatpak, escritorio). |
| Equivalente | App de Android que hace más o menos lo mismo (Firefox en vez de Chrome, K-9 Mail en vez de Thunderbird). |
| Alternativa | Cuando no existe la misma app, se propone otra parecida (LibreOffice → WPS Office). |
| API de Android | Número de versión interna. Android 13 = API 33. Un paquete con `api_minima` mayor no se instalará. |
| Partición | Zona de almacenamiento con un tamaño y un espacio libre determinados. El script mide la que uses como destino. |
| Termux | Terminal y gestor de paquetes dentro de Android. Permite instalar herramientas de línea de órdenes. |
| Mirror | Copia idéntica del repositorio en otra plataforma, sincronizada automáticamente. |

## Lección 1 — Ver qué tienes instalado (en el PC)

```bash
cd android-autoinstall
python3 scripts/generar_inventario.py
cat inventory/resumen.txt
```

**Qué ocurre por dentro:** el script lee los ficheros `.desktop` (los iconos del menú de aplicaciones), pregunta a Snap y Flatpak y ejecuta `apt-mark showmanual` (paquetes que instalaste tú, no dependencias automáticas). Luego aplica el catálogo `catalog/mapping.tsv`.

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

**Ejercicio:** busca tu navegador favorito en `inventory/apps.json` y mira qué `destino` tiene.

## Lección 2 — Entender el catálogo

Abre `catalog/mapping.tsv`. Cada línea tiene 10 columnas separadas por tabuladores:

```text
=firefox	Firefox	play	org.mozilla.firefox	WebBrowser	140	21	1	fdroid:org.mozilla.firefox	Navegador oficial.
```

1. patrón de búsqueda (`=` significa coincidencia exacta),
2. nombre de la app en Android,
3. tipo (`termux`, `play`, `fdroid`, `apk`, `search`, `none`),
4. identificador (paquete de Termux o de Android),
5. categoría,
6. MB estimados,
7. API mínima,
8. `1` si se puede automatizar,
9. alternativas,
10. nota explicativa.

**Ejercicio:** añade una regla para una app que use tú y vuelve a generar el inventario.

## Lección 3 — Medir el disco en el móvil

Dentro de Termux:

```bash
bash scripts/auto_install_android.sh --plan
```

El informe muestra:

- `tamaño`: capacidad total de la partición de destino;
- `libre`: espacio disponible;
- `margen mínimo`: espacio que se reserva para que el sistema siga funcionando (512 MB por defecto);
- `Descartados por falta de espacio`: apps que no caben.

También se listan las particiones que ve Android (`/proc/partitions`) y los montajes (`df -h`).

**Ejercicio:** cambia el margen y compara:

```bash
bash scripts/auto_install_android.sh --plan --min-free-mb 2048 --report inventory/plan-seguro.txt
```

## Lección 4 — Instalar con cabeza

```bash
bash scripts/auto_install_android.sh --apply
```

El script pregunta confirmación. Con `--apply --yes` no pregunta (útil en pruebas, peligroso si no has leído el plan).

- Los paquetes Termux se instalan de una vez con `pkg install -y`.
- Las apps de tienda **no se instalan solas**: se abre su ficha (máximo 10 por defecto) y se guardan todos los enlaces en `inventory/play_links.txt` y `inventory/fdroid_links.txt`. Tú pulsas «Instalar».
- Si tienes APKs descargados, usa `--offline-dir /sdcard/Download/apk`.

**Comprueba:**

```bash
bash scripts/auto_install_android.sh --verify
```

## Lección 5 — El espejo bidireccional

El repositorio vive en GitHub y GitLab a la vez:

```text
push en GitHub ──> GitHub Actions ──> GitLab
push en GitLab ──> GitLab CI ──────> GitHub
cada 15 min ────> GitHub Actions comprueba GitLab
```

Los commits generados por los bots llevan `[skip mirror]`. Así, cuando un bot empuja, el otro bot ve la marca y no vuelve a empujar: no hay bucle infinito.

Si dos personas editan el mismo fichero en plataformas distintas, gana la versión con el commit más reciente para ese fichero. Está documentado en `scripts/sync_mirror.sh`.

**Comprueba el espejo:**

```bash
git ls-remote https://github.com/BENDER35/android-autoinstall.git refs/heads/main
git ls-remote https://gitlab.com/BENDER_5000/android-autoinstall.git refs/heads/main
```

Deben mostrar el mismo hash.

## Lección 6 — Release

```bash
scripts/build_release.sh 1.0.0
```

Se crea `android-autoinstall-v1.0.0.zip` con código, catálogo, inventario y guías, sin `.git` ni secretos. Ese ZIP se publica en la pestaña *Releases* de GitHub.

## Solución de problemas

| Problema | Solución |
|---|---|
| `Se necesita Python en el dispositivo` | `pkg install python` en Termux. |
| `pkg: command not found` | Estás fuera de Termux o usas la versión de Play Store; instala Termux desde F-Droid. |
| `Descartados sin tienda: N` | Instala F-Droid/Play Store o revisa los enlaces guardados. |
| `No existe el inventario` | Copia `inventory/apps.json` al móvil o clona el repo. |
| Demasiadas apps «sin equivalente» | Es normal: juegos de Steam y herramientas de PC no tienen versión Android. Añade reglas al catálogo si quieres. |
| El mirror no empuja | Revisa que los secretos `GL_TOKEN` (GitHub) y `GH_TOKEN`/`GL_TOKEN` (GitLab) sigan vigentes. |

## Resumen

1. Inventariar en Linux → `apps.json`.
2. Planificar en Android → `plan.txt` (mide disco, API y tiendas).
3. Aplicar con `--apply` y verificar con `--verify`.
4. Mirror automático y release ZIP.

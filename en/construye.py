"""construye.py · monta el libro en inglés en en/_obra y, con --web, lo construye con MyST en /en.

    python3 en/construye.py              capítulos, visualizadores y datos (sin web)
    python3 en/construye.py --web        además, la web en en/_obra/_build/html, lista para copiar a /en
    python3 en/construye.py --graba      antes, vuelve a ejecutar en R los programas en inglés (los de los capítulos, los
                                         guiones de en/scripts y el proyecto) y guarda lo que contestan en en/datos
    python3 en/construye.py --comprobar  lo mismo, sin guardar nada: se para si algo ha cambiado (menos los gráficos, que
                                         dependen de las letras instaladas y de la versión de ggplot2)

Lo que contesta R se guarda en el repositorio, como hace el libro en español con datos/: al publicar no hace falta R.
Tras cambiar un programa hay que pasar --graba. Hacen falta R, los paquetes del libro (también covr, devtools, usethis,
shiny, R6, bench…), pandoc y el locale en_US.UTF-8.
"""
import json, os, re, shutil, subprocess, sys, zipfile
from pathlib import Path

EN = Path(__file__).resolve().parent
RAIZ, OBRA = EN.parent, EN / "_obra"
WIDGETS = [f"widgets/{n}.mjs" for n in ("traza-r", "informe", "paquete", "reactivo", "rutas")]
HERRAMIENTAS = [f"herramientas/{n}.R" for n in ("trazar", "informe", "paquete", "shiny")]
GRABADO = ("trazas", "graficos", "informes", "paquetes", "reactivo")
TITULO_A_FONDO = 'content:"A fondo"', 'content:"In depth"'


def corre(*a, **k):
    subprocess.run(a, check=True, **k)


def traduce(archivos, tabla):
    corre(sys.executable, EN / "traduce.py", *[x for f in archivos for x in (RAIZ / f, EN / "textos" / tabla.format(Path(f).name), OBRA / f)])


shutil.rmtree(OBRA, ignore_errors=True)
OBRA.mkdir()
shutil.copytree(EN / "chapters", OBRA / "chapters")
for f in ("index.md", "myst.yml"):
    shutil.copy(EN / f, OBRA / f)
shutil.copytree(EN / "data", OBRA / "data")                                           # los programas leen data/penguins.csv
shutil.copy(RAIZ / "datos" / "pinguinos_crudo.csv", OBRA / "data" / "penguins_raw.csv")   # el crudo ya está en inglés
if (EN / "datos").exists():
    shutil.copytree(EN / "datos", OBRA / "datos")

# el proyecto de los pingüinos: la carpeta que lee el informe del capítulo 28 y el archivo que se descarga
proyecto = OBRA / "datos" / "proyectos" / "penguins"
shutil.copytree(EN / "projects" / "penguins", proyecto)
(proyecto / "data").mkdir(exist_ok=True)
for f in ("penguins.csv", "penguins_raw.csv"):
    shutil.copy(OBRA / "data" / f, proyecto / "data" / f)
with zipfile.ZipFile(proyecto.parent / "penguins.zip", "w", zipfile.ZIP_DEFLATED) as z:
    for f in sorted(p for p in proyecto.rglob("*") if p.is_file()):
        i = zipfile.ZipInfo("penguins/" + f.relative_to(proyecto).as_posix(), (2026, 12, 27, 0, 0, 0))
        i.external_attr, i.compress_type = 0o644 << 16, zipfile.ZIP_DEFLATED
        z.writestr(i, f.read_bytes())

shutil.copytree(RAIZ / "estilo", OBRA / "estilo")
css = OBRA / "estilo" / "ac-institut.css"
texto = css.read_text(encoding="utf-8")
if texto.count(TITULO_A_FONDO[0]) != 1:
    raise SystemExit("estilo/ac-institut.css: ya no está la cápsula «A fondo»")
css.write_text(texto.replace(*TITULO_A_FONDO) + (EN / "estilo-en.css").read_text(encoding="utf-8"), encoding="utf-8")
(OBRA / "node_modules").symlink_to(RAIZ / "node_modules")
shutil.copy(RAIZ / "package.json", OBRA)

traduce(WIDGETS, "{}.txt")
traduce(HERRAMIENTAS, "herramientas-{}.txt")                                          # trazar.R lo usa también el laboratorio


def sin_graficos(d):
    """Lo grabado, para compararlo: el nombre de cada gráfico es una huella de la imagen, que cambia con las letras."""
    return {p.relative_to(d).as_posix(): re.sub(r"datos/graficos/[\w.-]+\.png", "PNG", p.read_text(encoding="utf-8"))
            for p in sorted(d.rglob("*.json"))}


if "--graba" in sys.argv or "--comprobar" in sys.argv:
    antes = sin_graficos(EN / "datos") if (EN / "datos").exists() else {}
    for d in GRABADO:
        shutil.rmtree(OBRA / "datos" / d, ignore_errors=True)
        (OBRA / "datos" / d).mkdir(parents=True)
    shutil.copy(RAIZ / "herramientas" / "shinylive-url.mjs", OBRA / "herramientas")
    shutil.copytree(EN / "scripts", OBRA / "herramientas" / "guiones")
    entorno = {**os.environ, "LANG": "en_US.UTF-8", "LC_ALL": "en_US.UTF-8", "LANGUAGE": "en"}
    for h in HERRAMIENTAS:
        visor = {"trazar": "traza-r", "shiny": "reactivo"}.get(Path(h).stem, Path(h).stem) + ".mjs"
        for c in sorted((OBRA / "chapters").glob("*.md")):
            if "/" + visor in c.read_text(encoding="utf-8"):
                corre("Rscript", h, f"chapters/{c.name}", cwd=OBRA, env=entorno)
    # las herramientas reescriben la línea de cada visualizador en el capítulo: tiene que decir lo mismo que en en/chapters
    for c in sorted((EN / "chapters").glob("*.md")):
        a, b = ([json.loads(l) for l in (d / c.name).read_text(encoding="utf-8").split("\n") if l.startswith('{"config"')]
                for d in (EN / "chapters", OBRA / "chapters"))
        if a != b:
            raise SystemExit(f"{c.name}: la configuración de un visualizador o su archivo no son los que se han grabado")
    if "--graba" in sys.argv:
        shutil.rmtree(EN / "datos", ignore_errors=True)
        for d in GRABADO:
            shutil.copytree(OBRA / "datos" / d, EN / "datos" / d)
    else:
        ahora = sin_graficos(OBRA / "datos")
        cambian = [f for f in sorted({*antes, *ahora}) if antes.get(f) != ahora.get(f)]
        if cambian:
            raise SystemExit("ha cambiado lo que contesta R: " + ", ".join(cambian))
        print(f"{len(ahora)} grabaciones, iguales que las guardadas")
if "--web" in sys.argv:
    corre(RAIZ / "node_modules" / ".bin" / "myst", "build", "--html", cwd=OBRA, env={**os.environ, "BASE_URL": "/en"})
    web = OBRA / "_build" / "html" / "datos"
    shutil.copytree(OBRA / "datos", web)
    shutil.copy(OBRA / "herramientas" / "trazar.R", web)                               # los dos los pide el laboratorio
    shutil.copy(OBRA / "data" / "penguins.csv", web)
    # las descargas que enlazan los capítulos tienen que estar en la web
    enlaces = {(c.name, e) for c in (EN / "chapters").glob("*.md")
               for e in re.findall(r"\(https://[a-z]+\.antonychanes\.com/en/([^)#]+\.\w+)\)", c.read_text(encoding="utf-8"))}
    if rotos := [f"{c}: {e}" for c, e in sorted(enlaces) if not (web.parent / e).exists()]:
        raise SystemExit("descargas que no están en la web: " + ", ".join(rotos))

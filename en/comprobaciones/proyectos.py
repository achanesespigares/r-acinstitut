"""proyectos.py · los dos proyectos y las apps, como los usaría un lector.

    python3 en/construye.py && python3 en/comprobaciones/proyectos.py

1. penguins.zip: se descomprime en una carpeta vacía y se ejecuta analysis.R (sin generar los informes, que piden Quarto): la tabla
   limpia sale igual, byte a byte, y las pruebas pasan.
2. Las pruebas de las apps (testServer) de los capítulos 27 y 29, en las dos lenguas.
3. El enlace de Shinylive de cada app lleva dentro el código que se ve en el capítulo.
"""
import json, os, re, subprocess, sys, tempfile, zipfile
from pathlib import Path

RAIZ = Path(__file__).resolve().parents[2]
OBRA = RAIZ / "en" / "_obra"
mal = 0


def di(ok, texto):
    global mal
    mal += not ok
    print(("✓ " if ok else "✗ ") + texto)


def r(codigo, donde):
    return subprocess.run(["Rscript", "-e", codigo], cwd=donde, capture_output=True, text=True, env={**os.environ, "LANG": "en_US.UTF-8", "LC_ALL": "en_US.UTF-8"})


with tempfile.TemporaryDirectory() as d:
    zipfile.ZipFile(OBRA / "datos" / "proyectos" / "penguins.zip").extractall(d)
    p = Path(d) / "penguins"
    antes = (p / "data" / "penguins.csv").read_bytes()
    (p / "data" / "penguins.csv").unlink()
    x = r('quarto_quitado <- readLines("analysis.R"); i <- grep("^for", quarto_quitado); eval(parse(text = quarto_quitado[seq_len(i - 1)]))', p)
    di(x.returncode == 0 and "PASS 8" in x.stdout, "penguins.zip: analysis.R y sus 8 comprobaciones " + ("" if x.returncode == 0 else x.stderr[-300:]))
    di((p / "data" / "penguins.csv").read_bytes() == antes, "la tabla limpia que escribe es idéntica, byte a byte, a la del libro")

for nombre, md in (("es 27", RAIZ / "capitulos/27-shiny.md"), ("en 27", RAIZ / "en/chapters/27-shiny.md"),
                   ("es 29", RAIZ / "capitulos/29-proyecto-aula.md"), ("en 29", RAIZ / "en/chapters/29-classroom-project.md")):
    bl = [re.sub("^" + m[1], "", m[2], flags=re.M) for m in re.finditer(r"^( *)```r\n(.*?)^\1```$", md.read_text(encoding="utf-8"), re.S | re.M)]
    app = next(b for b in bl if "shinyApp(ui, server)" in b)
    pruebas = [b for b in bl if "testServer(" in b]
    cod = "library(shiny); library(testthat)\n" + app.replace("shinyApp(ui, server)", "") + "\n" + "\n".join(f'test_that("p{i}", {{ {b} }})' for i, b in enumerate(pruebas))
    with tempfile.TemporaryDirectory() as d:
        (Path(d) / "a.R").write_text(cod, encoding="utf-8")
        x = r('source("a.R", encoding = "UTF-8")', d)
    di(x.returncode == 0 and x.stdout.count("Test passed") == len(pruebas), f"{nombre}: {len(pruebas)} pruebas de la app con testServer() {x.stderr[-300:] if x.returncode else ''}")

for f in sorted((OBRA / "datos" / "reactivo").glob("*.json")):
    j = json.loads(f.read_text(encoding="utf-8"))
    js = "const L=require('lz-string');process.stdout.write(JSON.parse(L.decompressFromEncodedURIComponent(process.argv[1].split('#code=')[1]))[0].content)"
    x = subprocess.run(["node", "-e", js, j["shinylive"]], cwd=RAIZ, capture_output=True, text=True)
    di(x.stdout.strip() == j["codigo"].strip(), f"{f.name}: el enlace de Shinylive lleva el código del capítulo")
sys.exit(1 if mal else 0)

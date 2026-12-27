"""bloques.py · ejecuta todos los bloques de código R de los capítulos, en las dos lenguas, y los compara.

    python3 en/construye.py && python3 en/comprobaciones/bloques.py [-v] [07 12 …]

De cada bloque (los que llevan visualizador y los que no) mira si da error, cuántos avisos y qué números escribe: tienen
que ser los mismos en español y en inglés. No ejecuta los que instalan paquetes, crean carpetas o abren una app.
"""
import json, os, re, shutil, subprocess, sys, tempfile
from pathlib import Path

AQUI = Path(__file__).resolve().parent
RAIZ = AQUI.parents[1]
OBRA = RAIZ / "en" / "_obra"
ES = {p.name[:2]: p for p in (RAIZ / "capitulos").glob("[0-9]*.md")}
EN = {p.name[:2]: p for p in (RAIZ / "en" / "chapters").glob("[0-9]*.md")}
# los que cambian a propósito o por el azar de lo que se mide: (capítulo, bloque) → por qué
ESPERADOS = {("14", 4): "la misma tabla, pero con los nombres en inglés no cabe a lo ancho: el tibble deja más columnas sin imprimir"}
elegidos = [a for a in sys.argv[1:] if a.isdigit()] or sorted(ES)


def bloques(p):
    t = re.sub(r"^````.*?^````$", "", p.read_text(encoding="utf-8"), flags=re.S | re.M)      # los .qmd van aparte
    return [re.sub(r"^" + m[1], "", m[2], flags=re.M) for m in re.finditer(r"^( *)```(?:r|\{code-cell\} r)\n(.*?)^\1```$", t, re.S | re.M)]


def corre(lista, datos, locale):
    with tempfile.TemporaryDirectory() as d:                         # en una carpeta aparte: hay bloques que escriben archivos
        a, b, donde = Path(d) / "a.json", Path(d) / "b.json", Path(d) / "aqui"
        (donde / datos.name).mkdir(parents=True)
        for f in datos.glob("*.csv"):
            shutil.copy(f, donde / datos.name)
        a.write_text(json.dumps(lista), encoding="utf-8")
        subprocess.run(["Rscript", AQUI / "bloques.R", a, b], cwd=donde, check=True, capture_output=True,
                       env={**os.environ, "LANG": locale, "LC_ALL": locale, "LANGUAGE": locale[:2]})
        return json.loads(b.read_text(encoding="utf-8"))


def numeros(t):
    return sorted(re.findall(r"(?<![\w.])\d+(?:\.\d+)?", re.sub(r"0x[0-9a-f]+|\x1b\[[\d;]*m|^ *\[\d+\]", "", t, flags=re.M)))   # sin el [6] de cada fila


malos = total = 0
for n in elegidos:
    a, b = bloques(ES[n]), bloques(EN[n])
    if len(a) != len(b):
        print(f"✗ {EN[n].name}: {len(a)} bloques en español y {len(b)} en inglés"); malos += 1; continue
    ra, rb = corre(a, RAIZ / "datos", "es_ES.UTF-8"), corre(b, OBRA / "data", "en_US.UTF-8")
    total += len(a)
    for i, (x, y) in enumerate(zip(ra, rb), 1):
        dif = [k for k in ("estado", "avisos") if x.get(k) != y.get(k)] + (["números"] if numeros(x["salida"]) != numeros(y["salida"]) else [])
        if dif and (n, i) not in ESPERADOS:
            malos += 1
            print(f"✗ {EN[n].name}, bloque {i}: {', '.join(dif)}")
            if "-v" in sys.argv:
                print("   es:", x["estado"], x["error"][:200], x["salida"][:300].replace("\n", " ⏎ "))
                print("   en:", y["estado"], y["error"][:200], y["salida"][:300].replace("\n", " ⏎ "))
        elif "-vv" in sys.argv and y["estado"] != "bien":
            print(f"· {EN[n].name}, bloque {i}: {y['estado']}: {y['error'][:160]}")
print(f"{total} bloques en cada lengua; {malos} diferencias")
sys.exit(1 if malos else 0)

"""datos.py · compara lo que contesta R en las dos lenguas, programa a programa.

    python3 en/comprobaciones/datos.py [-v]

Cada grabación en inglés (en/datos) tiene que tener los mismos pasos, en las mismas líneas y del mismo tipo, que la
española (datos), y los mismos números en la consola, en la tabla de traza y en los errores. Las que cambian a propósito
están en ESPERADAS, con su porqué.
"""
import json, re, sys
from pathlib import Path

RAIZ = Path(__file__).resolve().parents[2]
ES, EN = RAIZ / "datos", RAIZ / "en" / "datos"
PAREJAS = {p.name.split("-")[0]: p.stem for p in (RAIZ / "capitulos").glob("[0-9]*.md")}
INGLES = {p.name.split("-")[0]: p.stem for p in (RAIZ / "en" / "chapters").glob("[0-9]*.md")}
TESTTHAT = "el inglés se ha grabado con testthat 3.3.2, que escribe cuántas comprobaciones han pasado; el español, con una versión anterior"
ESPERADAS = {("trazas/24-errors-and-testing-4.json", "números de la consola"): TESTTHAT,
             ("trazas/24-errors-and-testing-5.json", "números de la consola"): TESTTHAT,
             ("trazas/24-errors-and-testing-5.json", "números de avisos y errores"): TESTTHAT}
fallos, bien = [], 0


def numeros(t):
    return re.findall(r"(?<![\w.])-?\d+(?:\.\d+)?(?:e[+-]?\d+)?", re.sub(r"\x1b\[[\d;]*m", "", str(t or "")))


def pasos_traza(d):
    return [(p["tipo"], p.get("linea"), p.get("etapa"), p.get("vuelta"), len(p.get("marcos") or []), p.get("nfilas")) for p in d["pasos"]]


def compara(nombre, a, b, que):
    if a == b:
        return True
    fallos.append((nombre, que, a, b))
    return False


for carpeta in ("trazas", "informes", "paquetes", "reactivo"):
    for f in sorted((ES / carpeta).glob("*.json")):
        num, resto = f.stem.split("-")[0], f.stem.rsplit("-", 1)[1]
        g = EN / carpeta / f"{INGLES[num]}-{resto}.json"
        nombre = f"{carpeta}/{g.name}"
        if not g.exists():
            fallos.append((nombre, "no existe", "", ""))
            continue
        a, b = json.loads(f.read_text(encoding="utf-8")), json.loads(g.read_text(encoding="utf-8"))
        ok = True
        if carpeta == "trazas":
            ok &= compara(nombre, a["codigo"].count("\n"), b["codigo"].count("\n"), "líneas del programa")
            ok &= compara(nombre, pasos_traza(a), pasos_traza(b), "pasos")
            ok &= compara(nombre, numeros(a["pasos"][-1].get("salida")), numeros(b["pasos"][-1].get("salida")), "números de la consola")
            ok &= compara(nombre, [numeros(v) for r in a.get("filas") or [] for v in r.values()] if a.get("filas") and isinstance(a["filas"][0], dict) else numeros(a.get("filas")),
                          [numeros(v) for r in b.get("filas") or [] for v in r.values()] if b.get("filas") and isinstance(b["filas"][0], dict) else numeros(b.get("filas")), "números de la tabla de traza")
            ok &= compara(nombre, [[numeros(w) for w in p.get("avisos") or []] + [numeros(p.get("error"))] for p in a["pasos"]],
                          [[numeros(w) for w in p.get("avisos") or []] + [numeros(p.get("error"))] for p in b["pasos"]], "números de avisos y errores")
        elif carpeta == "informes":
            ok &= compara(nombre, a["qmd"].count("\n"), b["qmd"].count("\n"), "líneas del documento")
            va, vb = list(a["versiones"].values()), list(b["versiones"].values())
            ok &= compara(nombre, [[(p["tipo"], p.get("ini"), p.get("fin")) for p in v["pasos"]] for v in va], [[(p["tipo"], p.get("ini"), p.get("fin")) for p in v["pasos"]] for v in vb], "pasos")
            quita = lambda h: re.sub(r'src="[^"]*"', "", h or "")
            ok &= compara(nombre, [[numeros(re.sub("<[^>]*>", " ", quita(p.get("html")))) for p in v["pasos"]] for v in va], [[numeros(re.sub("<[^>]*>", " ", quita(p.get("html")))) for p in v["pasos"]] for v in vb], "números del informe")
        elif carpeta == "paquetes":
            ok &= compara(nombre, len(a["pasos"]), len(b["pasos"]), "pasos")
            ok &= compara(nombre, [(len(p["nuevos"]), len(p["cambiados"]), len(p["arbol"])) for p in a["pasos"]], [(len(p["nuevos"]), len(p["cambiados"]), len(p["arbol"])) for p in b["pasos"]], "archivos de cada paso")
        else:
            ok &= compara(nombre, [(len(e["registro"]), list(e["entradas"].values()), [numeros(s.get("texto")) for s in e["salidas"].values()]) for e in a["estados"]],
                          [(len(e["registro"]), list(e["entradas"].values()), [numeros(s.get("texto")) for s in e["salidas"].values()]) for e in b["estados"]], "estados")
            ok &= compara(nombre, [n["lineas"] for n in a["nodos"]], [n["lineas"] for n in b["nodos"]], "líneas de cada pieza")
        bien += ok

nuevos = [x for x in fallos if (x[0], x[1]) not in ESPERADAS]
for nombre, que, a, b in nuevos:
    print(f"✗ {nombre}: {que}")
    if "-v" in sys.argv:
        if isinstance(a, list) and isinstance(b, list):
            for i, (x, y) in enumerate(zip(a, b)):
                if x != y:
                    print("     ", i, x, "≠", y); break
            if len(a) != len(b): print("      longitud", len(a), "≠", len(b))
        else:
            print("     ", a, "≠", b)
for (n, q), por in ESPERADAS.items():
    print(f"· {n} ({q}): {por}")
print(f"{bien} grabaciones iguales; {len(nuevos)} diferencias sin explicar")
sys.exit(1 if nuevos else 0)

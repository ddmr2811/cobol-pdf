#!/usr/bin/env python3
"""Crea las tablas de numero de letra (CID) a Unicode a partir de los CMaps de Adobe.

    python3 herramientas/generar_unicode.py recursos/cmap

Lee cMap/Adobe-X/Adobe-X-UCS2 (licencia BSD de Adobe) y escribe unicode/Adobe-X:
una linea por letra, con su valor en hexadecimal, o 0 si no tiene.
"""
import re
import sys
from pathlib import Path


def unidad(valor):
    """El caracter, si cabe en 16 bits. Un selector de variante detras no cuenta."""
    return int(valor[:4], 16) if len(valor) == 4 or valor[4:8].lower() == "db40" else 0


carpeta = Path(sys.argv[1])
(carpeta / "unicode").mkdir(exist_ok=True)
for coleccion in ("GB1", "CNS1", "Japan1", "Korea1"):
    texto = (carpeta / "cMap" / f"Adobe-{coleccion}" / f"Adobe-{coleccion}-UCS2").read_text("latin-1")
    valores = {}
    for clase, cuerpo in re.findall(r"begin(bfchar|bfrange)(.*?)end\1", texto, re.S):
        if clase == "bfchar":
            for letra, valor in re.findall(r"<(\w+)>\s*<(\w+)>", cuerpo):
                valores[int(letra, 16)] = unidad(valor)
            continue
        for desde, hasta, lista, valor in re.findall(
                r"<(\w+)>\s*<(\w+)>\s*(?:\[(.*?)\]|<(\w+)>)", cuerpo, re.S):
            sueltos = re.findall(r"<(\w+)>", lista)
            for paso, letra in enumerate(range(int(desde, 16), int(hasta, 16) + 1)):
                if lista:
                    valores[letra] = unidad(sueltos[paso])
                elif len(valor) == 4:
                    valores[letra] = int(valor, 16) + paso
    lineas = (f"{0 if valores.get(letra, 0) == 0xFFFD else valores.get(letra, 0):x}\n"
              for letra in range(max(valores) + 1))
    (carpeta / "unicode" / f"Adobe-{coleccion}").write_text("".join(lineas))
    print(coleccion, len(valores))

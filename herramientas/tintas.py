#!/usr/bin/env python3
"""Escribe src/tintas-datos.cpy: el color de 9 x 9 x 9 x 9 mezclas de tintas, medido con MuPDF.

Solo hace falta para rehacer la tabla. El lector no usa Python ni MuPDF.
"""
import pathlib
import pymupdf

PASOS = [round(paso * 255 / 8) for paso in range(9)]
mezclas = bytes(tinta for negro in PASOS for amarillo in PASOS for magenta in PASOS for cian in PASOS
                for tinta in (cian, magenta, amarillo, negro))
muestra = pymupdf.Pixmap(pymupdf.csCMYK, 81, 81, mezclas, False)
colores = pymupdf.Pixmap(pymupdf.csRGB, muestra).samples
lineas = ["*> Color impreso de cada mezcla de tintas, con nueve pasos por tinta: primero",
          "*> el cian, luego el magenta, el amarillo y el negro. Rojo, verde y azul.",
          "*> Medido en la salida de MuPDF con herramientas/tintas.py.",
          "01  tintas-medidas."]
for inicio in range(0, len(colores), 27):
    lineas.append('    05 pic x(27) value x"%s".' % colores[inicio:inicio + 27].hex().upper())
lineas += ["01  redefines tintas-medidas.",
           "    05 filler               occurs 6561.",
           "       10 tinta-oct         binary-char unsigned occurs 3."]
destino = pathlib.Path(__file__).resolve().parent.parent / "src" / "tintas-datos.cpy"
destino.write_text("\n".join(lineas) + "\n")

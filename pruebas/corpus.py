#!/usr/bin/env python3
"""Pasa una carpeta de PDF por el lector y lo contrasta con MuPDF.

    python3 pruebas/corpus.py CARPETA [--lado 700] [--paginas 1] [--procesos 6] [--solo TEXTO]

Mira las primeras paginas de cada PDF. Clasifica el resultado y lo deja en
build/corpus/resultados.tsv, con imagenes de las paginas distintas (COBOL,
MuPDF y diferencia) en build/corpus/ver. MuPDF solo sirve de referencia: si el
PDF esta roto, tambien puede equivocarse. Necesita PyMuPDF y NumPy.
"""
import argparse
import collections
import concurrent.futures
import json
import shutil
import signal
import subprocess
import sys
import time
from pathlib import Path

import numpy

RAIZ = Path(__file__).resolve().parent.parent
BASE = RAIZ / "build" / "corpus"
LIMITE_S = 30
PARECIDA = 2.0


def referencia(fichero, lado, paginas, destino):
    """Se ejecuta aparte, porque MuPDF tambien puede caerse o colgarse."""
    import pymupdf
    pymupdf.TOOLS.mupdf_display_errors(False)
    documento = pymupdf.open(fichero)
    if documento.needs_pass:
        print("contrasena")
        return
    imagenes = {}
    for numero in range(1, min(paginas, len(documento)) + 1):
        pagina = documento[numero - 1]
        escala = lado / max(pagina.rect.width, pagina.rect.height)
        mapa = pagina.get_pixmap(matrix=pymupdf.Matrix(escala, escala), alpha=False)
        imagenes[str(numero)] = numpy.frombuffer(mapa.samples, numpy.uint8).reshape(
            mapa.height, mapa.width, 3)
    numpy.savez_compressed(destino, **imagenes)


def cargar_referencia(fichero, lado, paginas):
    destino = BASE / "referencia" / f"{fichero.stem}_{lado}_{paginas}.npz"
    fallo = destino.with_suffix(".txt")
    if not destino.exists() and not fallo.exists():
        try:
            proceso = subprocess.run([sys.executable, __file__, "--referencia", str(fichero), str(lado),
                                      str(paginas), str(destino)], capture_output=True, text=True, timeout=90)
            if not destino.exists():
                fallo.write_text(proceso.stdout.strip() or "error")
        except subprocess.TimeoutExpired:
            fallo.write_text("cuelgue")
    if fallo.exists():
        return fallo.read_text()
    with numpy.load(destino) as datos:
        return {int(clave): datos[clave] for clave in datos.files}


def suavizar(imagen):
    """Media de 3 x 3, para que no cuente medio pixel de diferencia en el borde."""
    borde = numpy.pad(imagen.astype(numpy.int32), ((1, 1), (1, 1), (0, 0)), "edge")
    filas = borde[:-2] + borde[1:-1] + borde[2:]
    return (filas[:, :-2] + filas[:, 1:-1] + filas[:, 2:]) / 9


def guardar_vista(ruta, nuestra, suya, error):
    import pymupdf
    diferencia = 255 - numpy.repeat(error[:, :, None], 3, 2)
    juntas = numpy.concatenate([nuestra, suya, diferencia], 1).clip(0, 255).astype(numpy.uint8)
    pymupdf.Pixmap(pymupdf.csRGB, juntas.shape[1], juntas.shape[0], juntas.tobytes(), False).save(ruta)


def mirar(fichero, lado, paginas):
    suyas = cargar_referencia(fichero, lado, paginas)
    filas = []
    for numero in range(1, (len(suyas) if isinstance(suyas, dict) else 1) + 1):
        suya = suyas.get(numero) if isinstance(suyas, dict) else None
        filas.append(mirar_pagina(fichero, lado, numero, suya, suyas))
    return filas


def mirar_pagina(fichero, lado, numero, suya, motivo):
    prefijo = BASE / "salida" / fichero.stem
    antes = time.monotonic()
    try:
        proceso = subprocess.run([str(BASE / "lector"), str(fichero), str(lado), str(prefijo),
                                  str(numero)], capture_output=True, text=True, errors="replace",
                                 timeout=LIMITE_S)
    except subprocess.TimeoutExpired:
        return fichero.stem, numero, "cuelgue", 0, LIMITE_S, ""
    segundos = time.monotonic() - antes
    avisos = " | ".join(sorted(set(proceso.stderr.replace("aviso: ", "").splitlines())))[:200]
    salida = Path(f"{prefijo}_p{numero}.ppm")
    if proceso.returncode < 0 or proceso.returncode > 4:
        senal = signal.Signals(-proceso.returncode).name if proceso.returncode < 0 else proceso.returncode
        return fichero.stem, numero, "caida", 0, segundos, f"{senal} {avisos}"
    if proceso.returncode:
        detalle = json.loads(proceso.stdout.splitlines()[-1]).get("error", "")
        return fichero.stem, numero, "error" if suya is not None else "error-ambos", 0, segundos, detalle
    if suya is None:
        salida.unlink()
        return fichero.stem, numero, "solo-cobol", 0, segundos, f"MuPDF: {motivo} {avisos}"
    cabecera = salida.read_bytes().split(b"\n", 3)
    salida.unlink()
    ancho, alto = map(int, cabecera[1].split())
    nuestra = numpy.frombuffer(cabecera[3], numpy.uint8).reshape(alto, ancho, 3)
    if abs(alto - suya.shape[0]) > 2 or abs(ancho - suya.shape[1]) > 2:
        return (fichero.stem, numero, "tamano", 100, segundos,
                f"{ancho}x{alto} y MuPDF {suya.shape[1]}x{suya.shape[0]} {avisos}")
    alto, ancho = min(alto, suya.shape[0]), min(ancho, suya.shape[1])
    nuestra, suya = nuestra[:alto, :ancho], suya[:alto, :ancho]
    error = numpy.abs(suavizar(nuestra) - suavizar(suya)).max(axis=2)
    distintos = 100 * (error > 48).mean()
    vista = BASE / "ver" / f"{fichero.stem}_p{numero}.png"
    vista.unlink(missing_ok=True)
    if distintos > 0.3:
        guardar_vista(str(vista), nuestra, suya, error)
    return (fichero.stem, numero, "parecida" if distintos <= PARECIDA else "distinta", distintos,
            segundos, avisos)


def main():
    if len(sys.argv) > 1 and sys.argv[1] == "--referencia":
        return referencia(sys.argv[2], int(sys.argv[3]), int(sys.argv[4]), sys.argv[5])
    opciones = argparse.ArgumentParser()
    opciones.add_argument("carpeta", type=Path)
    opciones.add_argument("--lado", type=int, default=700)
    opciones.add_argument("--paginas", type=int, default=1)
    opciones.add_argument("--procesos", type=int, default=6)
    opciones.add_argument("--solo", default="")
    opciones.add_argument("--salida", default="resultados.tsv")
    pedido = opciones.parse_args()
    for nombre in ("referencia", "salida", "ver"):
        (BASE / nombre).mkdir(parents=True, exist_ok=True)
    ficheros = [ruta for ruta in sorted(pedido.carpeta.rglob("*.pdf")) if pedido.solo in ruta.name]
    # Una copia, para poder recompilar mientras tanto.
    shutil.copy2(RAIZ / "build" / "cobolpdf", BASE / "lector")
    with concurrent.futures.ThreadPoolExecutor(pedido.procesos) as grupo:
        tandas = list(grupo.map(lambda ruta: mirar(ruta, pedido.lado, pedido.paginas), ficheros))
    filas = sorted((fila for tanda in tandas for fila in tanda), key=lambda fila: (fila[2], -fila[3]))
    texto = "".join(f"{clase}\t{distintos:.2f}\t{segundos:.2f}\t{nombre}\t{numero}\t{detalle}\n"
                    for nombre, numero, clase, distintos, segundos, detalle in filas)
    (BASE / pedido.salida).write_text(texto)
    print(f"{len(ficheros)} PDF, {len(filas)} paginas")
    for clase, cuantas in collections.Counter(fila[2] for fila in filas).most_common():
        print(f"{cuantas:6} {clase}")
    if pedido.solo:
        print(texto)


if __name__ == "__main__":
    sys.exit(main())

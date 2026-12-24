#!/usr/bin/env python3
"""Contrasta el lector COBOL con MuPDF, que solo sirve de referencia.

    python3 pruebas/comparar.py                       documentos de prueba
    python3 pruebas/comparar.py fichero.pdf 1000 1    un fichero, un lado y una pagina

Para cada pagina da el error medio de color (de 0 a 255) y el porcentaje de
pixeles muy distintos (mas de 64). Guarda en build/comparar una imagen con el
resultado de COBOL, el de MuPDF y la diferencia. Necesita PyMuPDF y NumPy.
"""
import json
import subprocess
import sys
from pathlib import Path

import numpy
import pymupdf

RAIZ = Path(__file__).resolve().parent.parent
SALIDA = RAIZ / "build" / "comparar"
FUENTES = Path("/usr/share/fonts")
FRASE = "Ñandú, café, 12 € (ÁÜç) «fin»"
LIMITE = 3.0


def comparar(fichero, lado, numero):
    prefijo = SALIDA / Path(fichero).stem
    proceso = subprocess.run([str(RAIZ / "build" / "cobolpdf"), str(fichero), str(lado),
                              str(prefijo), str(numero)],
                             capture_output=True, text=True, timeout=60)
    if proceso.returncode:
        return None, proceso.stdout.splitlines()[-1] + proceso.stderr
    cabecera = Path(f"{prefijo}_p{numero}.ppm").read_bytes().split(b"\n", 3)
    ancho, alto = map(int, cabecera[1].split())
    nuestra = numpy.frombuffer(cabecera[3], numpy.uint8).reshape(alto, ancho, 3).astype(int)
    pagina = pymupdf.open(fichero)[numero - 1]
    escala = lado / max(pagina.rect.width, pagina.rect.height)
    mapa = pagina.get_pixmap(matrix=pymupdf.Matrix(escala, escala), alpha=False)
    suya = numpy.frombuffer(mapa.samples, numpy.uint8).reshape(mapa.height, mapa.width, 3).astype(int)
    alto, ancho = min(alto, mapa.height), min(ancho, mapa.width)
    nuestra, suya = nuestra[:alto, :ancho], suya[:alto, :ancho]
    error = numpy.abs(nuestra - suya).max(axis=2)
    juntas = numpy.concatenate([nuestra, suya, 255 - numpy.repeat(error[:, :, None], 3, 2)], 1)
    pymupdf.Pixmap(pymupdf.csRGB, ancho * 3, alto, juntas.astype(numpy.uint8).tobytes(),
                   False).save(f"{prefijo}_p{numero}.png")
    segundos = json.loads(proceso.stdout.splitlines()[-1])["s"]
    distintos = 100 * (error > 64).mean()
    texto = f"error medio {error.mean():.2f}, muy distintos {distintos:.2f} %, {segundos:.3f} s"
    return distintos, texto + (" " + proceso.stderr.strip() if proceso.stderr else "")


def documento_con_fuentes():
    """TrueType, CFF y las fuentes basicas, que el PDF no trae incrustadas."""
    documento = pymupdf.open()
    pagina = documento.new_page()
    altura = 50
    for nombre in ("helv", "hebo", "heit", "tiro", "tibo", "tiit", "cour"):
        pagina.insert_text((40, altura), FRASE, fontname=nombre, fontsize=18)
        altura += 30
    rutas = [*sorted(FUENTES.glob("truetype/liberation/*.ttf"))[:8:3],
             *sorted(FUENTES.glob("opentype/urw-base35/*.otf"))[:30:6]]
    for lugar, ruta in enumerate(rutas):
        pagina.insert_font(fontname=f"X{lugar}", fontfile=str(ruta))
        pagina.insert_text((40, altura), FRASE, fontname=f"X{lugar}", fontsize=18)
        altura += 30
    pagina.insert_text((40, altura + 20), "Contorno", fontname="hebo", fontsize=40,
                       render_mode=2, color=(1, 0, 0), fill=(1, 1, 0))
    return documento


def documento_sin_anchos():
    """Helvetica con sus letras incrustadas pero sin /Widths, como en manuales antiguos."""
    documento = pymupdf.open()
    pagina = documento.new_page()
    ruta = FUENTES / "opentype/urw-base35/NimbusSans-Regular.otf"
    numero = pagina.insert_font(fontname="H", fontfile=str(ruta), set_simple=True)
    for altura in range(60, 700, 40):
        pagina.insert_text((40, altura), "Printing History, this manual was created", fontname="H", fontsize=20)
    documento.xref_set_key(numero, "BaseFont", "/Helvetica")
    documento.xref_set_key(numero, "Widths", "null")
    return documento


def documento_maquetado():
    """Un texto corriente: titulos, parrafos, lista y tabla, con fuentes recortadas."""
    parrafo = "En un lugar de la Mancha, de cuyo nombre no quiero acordarme, vivía un hidalgo. " * 9
    html = f"""<h1>Informe de prueba</h1><p>Texto con <b>negrita</b>, <i>cursiva</i> y acentos.</p>
    <p style="text-align:justify">{parrafo}</p><ul><li>Uno</li><li>Dos</li></ul>
    <table border="1"><tr><td>Enero</td><td>1.234,50 €</td></tr>
    <tr><td>Febrero</td><td style="color:#c00">-98,00 €</td></tr></table>"""
    documento = pymupdf.open()
    documento.new_page().insert_htmlbox(pymupdf.Rect(50, 50, 545, 790), html)
    documento.subset_fonts()
    return documento


def documento_con_fotos():
    """La misma imagen sin comprimir, en JPEG, transparente y girada."""
    fila, columna = numpy.mgrid[0:300, 0:400]
    canales = [columna * 255 // 400, fila * 255 // 300, (columna // 40 + fila // 40) % 2 * 200]
    foto = pymupdf.Pixmap(pymupdf.csRGB, 400, 300,
                          numpy.stack(canales, 2).astype(numpy.uint8).tobytes(), False)
    documento = pymupdf.open()
    pagina = documento.new_page()
    pagina.draw_rect(pagina.rect, fill=(0.9, 1, 0.9))
    pagina.insert_image(pymupdf.Rect(40, 40, 280, 220), pixmap=foto)
    pagina.insert_image(pymupdf.Rect(310, 40, 550, 220), stream=foto.tobytes("jpeg"))
    capa = pymupdf.Pixmap(foto, 1)
    capa.set_alpha((columna * 255 // 400).astype(numpy.uint8).tobytes())
    pagina.insert_image(pymupdf.Rect(40, 250, 280, 430), pixmap=capa)
    pagina.insert_image(pymupdf.Rect(310, 250, 490, 490), pixmap=foto, rotate=90)
    progresiva = Path(__file__).parent / "progresiva.jpg"
    pagina.insert_image(pymupdf.Rect(40, 520, 280, 700), stream=progresiva.read_bytes())
    return documento


def main():
    SALIDA.mkdir(parents=True, exist_ok=True)
    if len(sys.argv) == 4:
        distintos, texto = comparar(sys.argv[1], int(sys.argv[2]), int(sys.argv[3]))
        print(texto)
        return distintos is None
    trabajos = []
    for nombre, crear in (("fuentes", documento_con_fuentes), ("sin_anchos", documento_sin_anchos),
                          ("maquetado", documento_maquetado), ("fotos", documento_con_fotos)):
        fichero = SALIDA / f"{nombre}.pdf"
        crear().save(fichero, garbage=3, deflate=True, use_objstms=1)
        trabajos.append((fichero, 1))
    navegador = RAIZ / "pruebas" / "navegador.pdf"
    if navegador.exists():
        trabajos.append((navegador, 1))
    manual = Path("/usr/share/doc/shared-mime-info/shared-mime-info-spec.pdf")
    if manual.exists():
        trabajos += [(manual, numero) for numero in range(1, len(pymupdf.open(manual)) + 1)]
    malos = 0
    for fichero, numero in trabajos:
        distintos, texto = comparar(fichero, 1000, numero)
        bien = distintos is not None and distintos <= LIMITE
        malos += not bien
        print(f"{'BIEN ' if bien else 'FALLO'} {fichero.stem} pagina {numero}: {texto}")
    print("Todo parecido a MuPDF" if not malos else f"{malos} paginas con diferencias")
    return malos > 0


if __name__ == "__main__":
    sys.exit(main())

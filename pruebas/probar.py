#!/usr/bin/env python3
"""Crea PDF de prueba, ejecuta el lector COBOL y compara cada pixel.

El resultado esperado sale de un mapa escrito a mano o del area exacta que
cubre cada rectangulo. PyMuPDF solo cifra algunos de los PDF de prueba. Python
no participa en la lectura.
"""
import base64
import json
import os
import random
import shutil
import subprocess
import sys
import zlib
from fractions import Fraction
from pathlib import Path

import pymupdf

import formatos

RAIZ = Path(__file__).resolve().parent.parent
MOTOR = RAIZ / "build" / "cobolpdf"
INFLAR = RAIZ / "build" / "prueba_inflar"
SALIDA = RAIZ / "build" / "pruebas"


def stream(contenido, extra=b"", largo=None):
    largo = largo or str(len(contenido)).encode()
    return b"<< /Length " + largo + extra + b" >>\nstream\n" + contenido + b"\nendstream"


def crear_pdf(objetos, orden=None):
    """objetos: {numero: cuerpo}. El objeto 1 es siempre el catalogo."""
    datos = bytearray(b"%PDF-1.4\n%\xe2\xe3\xcf\xd3\n")
    posiciones = {}
    for numero in orden or sorted(objetos):
        posiciones[numero] = len(datos)
        datos += b"%d 0 obj\n" % numero + objetos[numero] + b"\nendobj\n"
    inicio = len(datos)
    total = max(objetos) + 1
    datos += b"xref\n0 %d\n0000000000 65535 f \n" % total
    for numero in range(1, total):
        datos += b"%010d 00000 n \n" % posiciones[numero]
    datos += b"trailer\n<< /Size %d /Root 1 0 R >>\nstartxref\n%d\n%%%%EOF\n" % (total, inicio)
    return bytes(datos)


def pdf_simple(contenido, caja=b"[0 0 8 6]", extra=b"", pagina=b"", cuenta=1):
    hijos = b" ".join([b"3 0 R"] * cuenta)
    return crear_pdf({
        1: b"<< /Type /Catalog /Pages 2 0 R >>",
        2: b"<< /Type /Pages /Kids [" + hijos + b"] /Count %d >>" % cuenta,
        3: b"<< /Type /Page /Parent 2 0 R /MediaBox " + caja + pagina
           + b" /Contents 4 0 R /Resources << >> >>",
        4: stream(contenido, extra),
    })


def con_png(datos, columnas, paso=1):
    """Aplica por turnos los cinco filtros PNG, linea a linea."""
    datos += b" " * (-len(datos) % columnas)
    salida, anterior = bytearray(), bytes(columnas)
    for numero in range(len(datos) // columnas):
        linea = datos[numero * columnas:(numero + 1) * columnas]
        filtro = (numero + 1) % 5
        salida.append(filtro)
        for indice, octeto in enumerate(linea):
            izquierda = linea[indice - paso] if indice >= paso else 0
            esquina = anterior[indice - paso] if indice >= paso else 0
            arriba = anterior[indice]
            estimado = izquierda + arriba - esquina
            paeth = min((izquierda, arriba, esquina), key=lambda vecino: abs(estimado - vecino))
            resta = (0, izquierda, arriba, (izquierda + arriba) // 2, paeth)[filtro]
            salida.append((octeto - resta) % 256)
        anterior = linea
    return bytes(salida)


def con_tiff(datos, columnas, paso):
    fila = columnas * paso
    datos += b" " * (-len(datos) % fila)
    return bytes((octeto - (datos[lugar - paso] if lugar % fila >= paso else 0)) % 256
                 for lugar, octeto in enumerate(datos))


def pdf_moderno(contenidos):
    """Xref en stream con predictor, objetos comprimidos y /Contents en lista."""
    datos = bytearray(b"%PDF-1.5\n")
    posiciones = {}

    def escribir(numero, cuerpo):
        posiciones[numero] = len(datos)
        datos.extend(b"%d 0 obj\n" % numero + cuerpo + b"\nendobj\n")

    numeros = list(range(10, 10 + len(contenidos)))
    for numero, contenido in zip(numeros, contenidos):
        if numero % 2:
            escribir(numero, stream(contenido))
        else:
            escribir(numero, stream(zlib.compress(contenido), b" /Filter [/FlateDecode]"))
    dentro = {
        1: b"<</Type/Catalog/Pages 2 0 R>>",
        2: b"<</Type/Pages/Kids[3 0 R]/Count 5 0 R>>",
        3: b"<</Type/Page/Parent 2 0 R/MediaBox 4 0 R/Contents["
           + b" ".join(b"%d 0 R" % numero for numero in numeros) + b"]>>",
        4: b"[0 0 200 100]",
        5: b"1",
    }
    indice, cuerpo = b"", b""
    for numero, valor in dentro.items():
        indice += b"%d %d " % (numero, len(cuerpo))
        cuerpo += valor + b" "
    escribir(7, stream(zlib.compress(indice + cuerpo),
                       b" /Type/ObjStm /N 5 /First %d /Filter/FlateDecode" % len(indice)))
    inicio = len(datos)
    posiciones[8] = inicio
    filas = b""
    for numero in [*range(1, 9), *numeros]:
        if numero in dentro:
            fila = (2, 7, numero - 1)
        elif numero in posiciones:
            fila = (1, posiciones[numero], 0)
        else:
            fila = (0, 0, 0)
        filas += fila[0].to_bytes(1, "big") + fila[1].to_bytes(3, "big") + fila[2].to_bytes(1, "big")
    datos.extend(b"8 0 obj\n" + stream(
        zlib.compress(con_png(filas, 5)),
        b"/Type/XRef/W[1 3 1]/Index[1 8 10 %d]/Size %d/Root 1 0 R/Filter/FlateDecode"
        b"/DecodeParms<</Predictor 12/Columns 5>>" % (len(numeros), numeros[-1] + 1))
        + b"\nendobj\nstartxref\n%d\n%%%%EOF\n" % inicio)
    return bytes(datos)


def con_revision(original, numero, cuerpo):
    """Guarda encima una version nueva del objeto, enlazada con /Prev."""
    anterior = int(original.split(b"startxref\n")[-1].split()[0])
    datos = original + b"%d 0 obj\n" % numero + cuerpo + b"\nendobj\n"
    inicio = len(datos)
    return (datos + b"xref\n0 1\n0000000000 65535 f \n%d 1\n%010d 00000 n \n" % (numero, len(original))
            + b"trailer\n<</Size 20/Root 1 0 R/Prev %d>>\nstartxref\n%d\n%%%%EOF\n" % (anterior, inicio))


def esperado(caja, lado, rellenos):
    """Cada pixel mezcla el color segun el area exacta que cubre el rectangulo.

    rellenos: [(rgb, [(x, y, ancho, alto), ...]), ...]; los de un mismo
    relleno no se tocan entre si.
    """
    izquierda, abajo, derecha, arriba = map(Fraction, caja)
    escala = Fraction(lado) / max(derecha - izquierda, arriba - abajo)
    ancho = int((derecha - izquierda) * escala + Fraction(1, 2))
    alto = int((arriba - abajo) * escala + Fraction(1, 2))

    def comun(desde, hasta, celda):
        return max(Fraction(0), min(hasta, celda + 1) - max(desde, celda))

    lienzo = [[Fraction(255)] * 3 for _ in range(ancho * alto)]
    for rgb, rectangulos in rellenos:
        for datos in rectangulos:
            pos_x, pos_y, largo_x, largo_y = map(Fraction, datos)
            lados_x = sorted(((pos_x - izquierda) * escala, (pos_x + largo_x - izquierda) * escala))
            lados_y = sorted(((arriba - pos_y) * escala, (arriba - pos_y - largo_y) * escala))
            for lugar, punto in enumerate(lienzo):
                parte = comun(*lados_x, lugar % ancho) * comun(*lados_y, lugar // ancho)
                for canal in range(3):
                    punto[canal] += (rgb[canal] - punto[canal]) * parte
    pixeles = bytes(int(valor + Fraction(1, 2)) for punto in lienzo for valor in punto)
    return b"P6\n%d %d\n255\n" % (ancho, alto) + pixeles


def diferencia(una, otra):
    """Mayor diferencia de color entre dos PPM, o 999 si no miden lo mismo."""
    if una.split(b"\n")[:3] != otra.split(b"\n")[:3] or len(una) != len(otra):
        return 999
    return max(abs(primero - segundo) for primero, segundo in zip(una, otra))


def desde_mapa(mapa, colores):
    filas = mapa.split()
    pixeles = b"".join(bytes(colores[letra]) for fila in filas for letra in fila)
    return b"P6\n%d %d\n255\n" % (len(filas[0]), len(filas)) + pixeles


def ejecutar(nombre, pdf, lado, pagina="1", entorno=None):
    fichero = SALIDA / f"{nombre}.pdf"
    prefijo = SALIDA / f"{nombre}_{lado}"
    fichero.write_bytes(pdf)
    proceso = subprocess.run(
        [str(MOTOR), str(fichero), str(lado), str(prefijo), pagina],
        capture_output=True, text=True, timeout=20, env={**os.environ, **(entorno or {})})
    lineas = [json.loads(linea) for linea in proceso.stdout.splitlines()]
    return proceso, lineas, Path(f"{prefijo}_p{pagina}.ppm")


fallos = 0


def anotar(nombre, bien, detalle):
    global fallos
    fallos += not bien
    print(f"{'BIEN ' if bien else 'FALLO'} {nombre}: {detalle}")


def es_tiempo(valor):
    return isinstance(valor, float) and 0 <= valor < 20


MOTOR_JSON = {"paso": "motor", "nombre": "COBOL PDF", "version": "0.6.2"}


def comprobar_dibujo(nombre, pdf, lado, puntos, imagen, margen=0, pagina=1, paginas=1, aviso=""):
    proceso, lineas, ppm = ejecutar(nombre, pdf, lado, str(pagina))
    obtenido = ppm.read_bytes() if ppm.exists() else b""
    medidas = imagen.split(b"\n")[1].decode()
    tiempos = [linea.pop("s", None) for linea in lineas[1:]]
    protocolo = [MOTOR_JSON, {"paso": "abrir", "paginas": paginas},
                 {"paso": "pagina", "n": pagina, "pt": puntos,
                  "px": [int(medida) for medida in medidas.split()]}]
    mayor = diferencia(obtenido, imagen)
    avisado = aviso in proceso.stderr if aviso else not proceso.stderr
    bien = (proceso.returncode == 0 and lineas == protocolo and avisado
            and all(map(es_tiempo, tiempos)) and mayor <= margen)
    anotar(f"{nombre} a {lado}px", bien,
           f"{medidas}, JSON correcto, diferencia maxima {mayor}" if bien else
           f"rc={proceso.returncode} diferencia={mayor} {proceso.stdout}{proceso.stderr}")


def comprobar_rechazo(nombre, pdf, codigo, paso, texto, pagina="1"):
    proceso, lineas, ppm = ejecutar(nombre, pdf, 8, pagina)
    if paso == "uso":
        forma, mensaje = not lineas, proceso.stderr
    else:
        pasos = ["motor", "abrir", "pagina"]
        ultimo = lineas[-1] if lineas else {}
        mensaje = ultimo.get("error", "")
        claves = {"paso", "n", "error"} if paso == "pagina" else {"paso", "error"}
        forma = ([linea["paso"] for linea in lineas] == pasos[:pasos.index(paso) + 1]
                 and set(ultimo) == claves and str(ultimo.get("n", pagina)) == pagina)
    bien = (proceso.returncode == codigo and forma and texto in mensaje
            and not ppm.exists())
    anotar(nombre, bien, f"rc={proceso.returncode} en {paso}: {mensaje.strip()}")


def inflar(comprimido, maximo=10_000_000):
    entrada, salida = SALIDA / "datos.z", SALIDA / "datos.bin"
    entrada.write_bytes(comprimido)
    salida.unlink(missing_ok=True)
    proceso = subprocess.run([str(INFLAR), str(entrada), str(salida), str(maximo)],
                             capture_output=True, timeout=20)
    return proceso.returncode, salida.read_bytes() if salida.exists() else None


def comprobar_inflar():
    azar = random.Random(554)
    muestras = [
        b"", b"a", b"a" * 100_000, azar.randbytes(70_000),
        b"".join(b"%d %d m\n" % (azar.randrange(999), azar.randrange(999)) for _ in range(20_000)),
        bytes(int(azar.expovariate(0.05)) % 256 for _ in range(50_000)),
    ]
    iguales = total = 0
    for muestra in muestras:
        for nivel in (0, 1, 6, 9):
            for estrategia in range(5):
                motor = zlib.compressobj(nivel, zlib.DEFLATED, 15, 9, estrategia)
                total += 1
                iguales += inflar(motor.compress(muestra) + motor.flush()) == (0, muestra)
    anotar("descompresor", iguales == total, f"{iguales} de {total} iguales a zlib")
    comprimido = zlib.compress(muestras[4])
    codigos = [inflar(comprimido[:5000])[0], inflar(comprimido, 1000)[0], inflar(b"\x78\x9c\x07")[0]]
    anotar("descompresor con datos malos", codigos == [2, 3, 1],
           f"cortado={codigos[0]} demasiado grande={codigos[1]} danado={codigos[2]}")


def pdf_con_recursos(contenido, caja, recursos, pagina=b"", otros=None):
    """Una pagina con sus recursos. Los objetos propios van del 5 en adelante."""
    return crear_pdf({
        1: b"<</Type/Catalog/Pages 2 0 R/OCProperties<</OCGs[90 0 R]/D<</OFF[90 0 R]>>>>>>"
           if b"90 0 R" in recursos else b"<</Type/Catalog/Pages 2 0 R>>",
        2: b"<</Type/Pages/Kids[3 0 R]/Count 1>>",
        3: b"<</Type/Page/Parent 2 0 R/MediaBox" + caja + b"/Contents 4 0 R/Resources<<"
           + recursos + b">>" + pagina + b">>",
        4: stream(contenido),
        **(otros or {}),
    })


def pdf_con_imagen(datos, ancho, alto, extra):
    medidas = b"%d 0 0 %d 0 0 cm /X Do" % (ancho, alto)
    return pdf_con_recursos(
        medidas, b"[0 0 %d %d]" % (ancho, alto), b"/XObject<</X 5 0 R>>",
        otros={5: stream(datos, b"/Subtype/Image/Width %d/Height %d" % (ancho, alto) + extra)})


def comprobar_escaneados(colores):
    mapa = """
        ................
        ..####....##..#.
        ..#..#....##..#.
        ..####.....#..#.
        .......#########
        #..............#
        ##.#.#.#.#.#.#.#
        ################
        ................
        .##.###.########
    """
    filas = formatos.filas_de(mapa)
    ancho, alto = len(filas[0]), len(filas)
    imagen = desde_mapa(mapa, {".": (255, 255, 255), "#": (0, 0, 0)})
    gris = b"/ColorSpace/DeviceGray/BitsPerComponent 1"
    fax = gris + b"/Filter/CCITTFaxDecode/DecodeParms<</Columns 16/Rows 10/K %d>>"
    for nombre, datos, extra in (
            ("fax_grupo_3", formatos.fax_1d(filas), fax % 0),
            ("fax_grupo_4", formatos.fax_g4(filas), fax % -1),
            ("jbig2", formatos.jbig2(filas), gris + b"/Filter/JBIG2Decode"),
            ("jbig2_con_fax", formatos.jbig2(filas, True), gris + b"/Filter/JBIG2Decode")):
        comprobar_dibujo(nombre, pdf_con_imagen(datos, ancho, alto, extra), ancho,
                         [ancho, alto], imagen)
    # Unos segmentos comunes que se piden a si mismos.
    comunes = b"/Filter/JBIG2Decode/DecodeParms<</JBIG2Globals 6 0 R>>"
    comprobar_dibujo("jbig2_ciclo", pdf_con_recursos(
        b"16 0 0 10 0 0 cm /X Do", b"[0 0 16 10]", b"/XObject<</X 5 0 R>>", otros={
            5: stream(formatos.jbig2(filas), b"/Subtype/Image/Width 16/Height 10" + gris + comunes),
            6: stream(b"", comunes)}), ancho, [ancho, alto], imagen, aviso="segmentos comunes")
    mapa = """
        RRVVAA..
        RRVVAA.N
        ..AARRVV
        N.AARRVN
    """
    imagen = desde_mapa(mapa, colores)
    comprobar_dibujo("jpeg_2000", pdf_con_imagen(formatos.JPEG_2000, 8, 4, b"/Filter/JPXDecode"),
                     8, [8, 4], imagen)
    puntos = [colores[letra] for fila in mapa.split() for letra in fila]
    ancha = bytearray()
    for lugar, punto in enumerate(puntos):
        previo = puntos[lugar - 1] if lugar % 8 else (0, 0, 0)
        for canal in range(3):
            ancha += ((punto[canal] - previo[canal]) * 257 % 65536).to_bytes(2, "big")
    comprobar_dibujo("tiff_16_bits", pdf_con_imagen(
        zlib.compress(bytes(ancha)), 8, 4,
        b"/ColorSpace/DeviceRGB/BitsPerComponent 16/Filter/FlateDecode"
        b"/DecodeParms<</Predictor 2/Colors 3/BitsPerComponent 16/Columns 8>>"), 8, [8, 4], imagen)


def comprobar_cifrados(letras, colores):
    """Contenido en trozos, letras y una paleta escrita como cadena, con cada cifrado."""
    trozos = crear_pdf({
        1: b"<</Type/Catalog/Pages 2 0 R>>",
        2: b"<</Type/Pages/Kids[3 0 R]/Count 1>>",
        3: b"<</Type/Page/Parent 2 0 R/MediaBox[0 0 4 2]/Contents[4 0 R 5 0 R]"
           b"/Resources<</XObject<</X 6 0 R>>>>>>",
        4: stream(b"q 1 0 0 rg 0 0 1"),
        5: stream(b"2 re f Q 2 0 0 2 2 0 cm /X Do"),
        6: stream(b"\x40\x80", b"/Subtype/Image/Width 2/Height 2/BitsPerComponent 1"
                                b"/ColorSpace[/Indexed/DeviceRGB 1<0000ff00ff00>]"),
    })
    dibujo_letras = desde_mapa("........ .RR...AA .RRRA.AA ........", colores)
    dibujo_trozos = desde_mapa("R.AV R.VA", colores)
    metodos = {"rc4_40": pymupdf.PDF_ENCRYPT_RC4_40, "rc4_128": pymupdf.PDF_ENCRYPT_RC4_128,
               "aes_128": pymupdf.PDF_ENCRYPT_AES_128, "aes_256": pymupdf.PDF_ENCRYPT_AES_256}
    for nombre, metodo in metodos.items():
        for parte, pdf, lado, puntos, imagen, paginas in (
                ("letras", letras, 8, [8, 4], dibujo_letras, 2),
                ("trozos", trozos, 4, [4, 2], dibujo_trozos, 1)):
            cifrado = pymupdf.open("pdf", pdf).tobytes(encryption=metodo, owner_pw="duenno", user_pw="")
            comprobar_dibujo(f"{nombre}_{parte}", cifrado, lado, puntos, imagen, paginas=paginas)
        cerrado = pymupdf.open("pdf", trozos).tobytes(encryption=metodo, owner_pw="duenno", user_pw="clave")
        comprobar_rechazo(f"{nombre}_con_clave", cerrado, 3, "abrir", "contrasena")


def comprobar_graficos(colores):
    blanco, rojo, azul = colores["."], colores["R"], colores["A"]
    de_rojo_a_azul = b"/Function<</FunctionType 2/Domain[0 1]/N 1/C0[1 0 0]/C1[0 0 1]>>"

    def degradado(diccionario, otros=None):
        return pdf_con_recursos(b"/S sh", b"[0 0 16 8]", b"/Shading<</S 5 0 R>>",
                                otros=otros or {5: b"<</ColorSpace/DeviceRGB" + diccionario + b">>"})

    def pintar(color):
        puntos = b"".join(bytes(round(255 * min(max(valor, 0), 1)) for valor in color(x + .5, 7.5 - y))
                          for y in range(8) for x in range(16))
        return b"P6\n16 8\n255\n" + puntos

    comprobar_dibujo("degradado_lineal", degradado(
        b"/ShadingType 2/Coords[0 0 16 0]" + de_rojo_a_azul), 16, [16, 8],
        pintar(lambda x, y: (1 - x / 16, 0, x / 16)), 2)
    comprobar_dibujo("degradado_radial", degradado(
        b"/ShadingType 3/Coords[8 4 0 8 4 10]/Extend[true true]" + de_rojo_a_azul), 16, [16, 8],
        pintar(lambda x, y: (1 - ((x - 8) ** 2 + (y - 4) ** 2) ** .5 / 10, 0,
                             ((x - 8) ** 2 + (y - 4) ** 2) ** .5 / 10)), 6)
    funcion = stream(b"{ 8 div exch 16 div exch 0 }", b"/FunctionType 4/Domain[0 16 0 8]/Range[0 1 0 1 0 1]")
    comprobar_dibujo("degradado_por_funcion", degradado(b"", {
        5: b"<</ColorSpace/DeviceRGB/ShadingType 1/Domain[0 16 0 8]/Function 6 0 R>>", 6: funcion}),
        16, [16, 8], pintar(lambda x, y: (x / 16, y / 8, 0)), 4)
    vertices = b"".join(bytes([0, x, y, *color]) for color, puntos in (
        (rojo, ((0, 0), (0, 255), (255, 255))), (rojo, ((0, 0), (255, 0), (255, 255))))
        for x, y in puntos)
    comprobar_dibujo("malla_de_triangulos", degradado(b"", {5: stream(
        vertices, b"/ShadingType 4/ColorSpace/DeviceRGB/BitsPerCoordinate 8/BitsPerComponent 8"
                  b"/BitsPerFlag 8/Decode[4 12 0 8 0 1 0 1 0 1]")}), 16, [16, 8],
        desde_mapa("....RRRRRRRR.... " * 8, colores))

    mezclas = pdf_con_recursos(
        b"0 0 1 rg 4 0 4 2 re f /A gs 1 0 0 rg 0 0 2 2 re f /B gs 1 1 0 rg 4 0 2 2 re f"
        b" /C gs 1 0 0 rg 8 0 4 2 re f /D gs /OC /O BDC 0 g 2 0 2 2 re f EMC",
        b"[0 0 12 2]", b"/ExtGState<</A<</ca .5>>/B<</ca 1/BM/Multiply>>"
        b"/C<</BM/Normal/SMask<</S/Luminosity/G 5 0 R>>>>/D<</SMask/None>>>>/Properties<</O 90 0 R>>",
        pagina=b"/Annots[6 0 R 7 0 R]", otros={
            5: stream(b"1 g 8 0 2 2 re f", b"/Subtype/Form/BBox[0 0 12 2]"
                                           b"/Group<</S/Transparency/CS/DeviceGray>>"),
            6: b"<</Subtype/Stamp/Rect[11 1 12 2]/F 4/AP<</N 8 0 R>>>>",
            7: b"<</Subtype/Stamp/Rect[2 0 3 1]/F 2/AP<</N 8 0 R>>>>",
            8: stream(b"0 1 0 rg 0 0 5 5 re f", b"/Subtype/Form/BBox[0 0 5 5]"),
            **{numero: b"null" for numero in range(9, 90)},
            90: b"<</Type/OCG/Name(Oculta)>>",
        })
    comprobar_dibujo("transparencias", mezclas, 12, [12, 2], desde_mapa(
        "MM..NNAARR.V MM..NNAARR..", {**colores, "M": (255, 128, 128)}), 1)

    # Con transparencia, el trazo no deja ver debajo el relleno de su misma figura.
    comprobar_dibujo("relleno_y_trazo", pdf_con_recursos(
        b"/A gs 1 0 0 rg 0 0 1 RG 2 w 2 2 4 4 re B", b"[0 0 8 8]",
        b"/ExtGState<</A<</ca .5/CA .5>>>>"), 8, [8, 8], desde_mapa(
        "........ .TTTTTT. .TTTTTT. .TTMMTT. .TTMMTT. .TTTTTT. .TTTTTT. ........",
        {**colores, "M": (255, 128, 128), "T": (128, 128, 255)}), 1)

    # Dos lineas casi encima una de otra: la punta del inglete llega a 40 puntos del vertice.
    agudo = b"0 G 1 w %d M 4 8.2 m 20 8 l 4 7.8 l S"
    for nombre, limite, tinta in (("inglete_largo", 100, 0), ("inglete_cortado", 10, 255)):
        proceso, _, ppm = ejecutar(nombre, pdf_simple(agudo % limite, b"[0 0 80 16]"), 800)
        pixeles = ppm.read_bytes()[-800 * 160 * 3:] if ppm.exists() else bytes(384000)
        vistos = [pixeles[(80 * 800 + columna) * 3] for columna in (100, 400, 640)]
        anotar(nombre, vistos == [0, tinta, 255] and not proceso.stderr,
               f"tinta en el trazo, la punta y mas alla {vistos} {proceso.stderr}")


def comprobar_chino():
    """Un texto sin letras incrustadas: cada una debe caer en su hueco."""
    pdf = pdf_con_recursos(
        b"BT /F 20 Tf 0 4 Td <65E500206587> Tj ET", b"[0 0 60 24]", b"/Font<</F 5 0 R>>", otros={
            5: b"<</Type/Font/Subtype/Type0/BaseFont/STSong/Encoding/UniGB-UTF16-H/DescendantFonts[6 0 R]>>",
            6: b"<</Type/Font/Subtype/CIDFontType0/BaseFont/STSong/DW 1000/FontDescriptor 7 0 R"
               b"/CIDSystemInfo<</Registry(Adobe)/Ordering(GB1)/Supplement 4>>/W[1[1000]]>>",
            7: b"<</Type/FontDescriptor/FontName/STSong/Flags 4/Ascent 880/Descent -120>>"})
    proceso, _, ppm = ejecutar("chino", pdf, 60)
    pixeles = ppm.read_bytes()[-60 * 24 * 3:] if ppm.exists() else b"\xff" * 4320
    tinta = [sum(255 - pixeles[(y * 60 + x) * 3] for y in range(24) for x in range(hueco, hueco + 20)) // 255
             for hueco in (0, 20, 40)]
    bien = proceso.returncode == 0 and not proceso.stderr and tinta[1] == 0 and min(tinta[0], tinta[2]) > 30
    anotar("chino", bien, f"pixeles de tinta por hueco {tinta} {proceso.stderr}")


def comprobar_texto_recorte():
    """Rellenar y recortar a la vez se ve igual que solo rellenar, y el recorte vale para todas las letras."""
    imagenes = []
    for modo, resto in ((0, b""), (4, b""), (7, b" 0 0 60 24 re f")):
        pdf = pdf_con_recursos(b"BT /F 14 Tf %d Tr 2 6 Td (minimo) Tj ET" % modo + resto, b"[0 0 60 24]",
                               b"/Font<</F<</Type/Font/Subtype/Type1/BaseFont/Times-Roman>>>>")
        proceso, _, ppm = ejecutar(f"texto_modo_{modo}", pdf, 120)
        imagenes.append(ppm.read_bytes() if ppm.exists() else b"")
    mayores = [diferencia(imagenes[0], otra) for otra in imagenes[1:]]
    anotar("texto_recorte", imagenes[0].count(b"\0\0\0") > 50 and mayores[0] == 0 and mayores[1] <= 32,
           f"diferencias con el relleno normal {mayores}")


def comprobar_varias_paginas(letras):
    """Varias paginas en una llamada: una linea por pagina, en orden, y la que falta no corta."""
    fichero, prefijo = SALIDA / "varias.pdf", SALIDA / "varias"
    fichero.write_bytes(letras)
    proceso = subprocess.run([str(MOTOR), str(fichero), "8", str(prefijo), "2", "5", "1"],
                             capture_output=True, text=True, timeout=20)
    lineas = [json.loads(linea) for linea in proceso.stdout.splitlines()]
    pasos = [(linea["paso"], linea.get("n"), "error" in linea) for linea in lineas]
    creadas = [Path(f"{prefijo}_p{pagina}.ppm").exists() for pagina in (1, 2, 5)]
    bien = (pasos == [("motor", None, False), ("abrir", None, False), ("pagina", 2, False),
                      ("pagina", 5, True), ("pagina", 1, False)] and creadas == [True, True, False])
    anotar("varias_paginas", bien, f"{pasos} {proceso.stderr}")


def comprobar_topes():
    """Cantidades que antes se salian de sus tablas o se ignoraban."""
    recortes = b"".join(b"0 0 m 8 0 l 8 %.3f l 0 %.3f l 0 0 l h -1 -1 1 1 re W n\n" % (alto, alto)
                        for alto in (8 - paso * 0.01 for paso in range(400)))
    # A 1000 pixeles solo caben unas 270 mascaras: el ultimo recorte tiene que contar.
    pdf = pdf_simple(recortes + b"1 0 0 rg 0 0 8 8 re f", b"[0 0 8 8]")
    proceso, _, ppm = ejecutar("muchos_recortes", pdf, 1000)
    pixeles = ppm.read_bytes()[-3_000_000:]
    dentro, fuera = (pixeles[(fila * 1000 + 500) * 3:][:3] for fila in (520, 470))
    anotar("muchos_recortes", dentro == b"\xff\0\0" and fuera == b"\xff" * 3 and not proceso.stderr,
           f"dentro {tuple(dentro)}, fuera {tuple(fuera)} {proceso.stderr}")
    aristas = b"0 0 m 0 8 l 4 8 l 4 0 l h\n" * 120000
    comprobar_dibujo("muchas_aristas", pdf_simple(zlib.compress(b"1 0 0 rg " + aristas + b"f"),
                                                  b"[0 0 8 8]", b" /Filter /FlateDecode"),
                     8, [8, 8], esperado((0, 0, 8, 8), 8, [((255, 0, 0), [(0, 0, 4, 8)])]))


def comprobar_tamanos(colores):
    """Lo muy grande, lo muy pequeno y lo muy repetido, que van por caminos propios."""
    # Un escaneo de 9200 x 9000 en color: 248 MB ya descomprimido.
    fila = b"\xff\0\0" * 4600 + b"\0\0\xff" * 4600
    comprobar_dibujo("escaneo_enorme", pdf_con_recursos(
        b"8 0 0 8 0 0 cm /X Do", b"[0 0 8 8]", b"/XObject<</X 5 0 R>>", otros={5: stream(
            zlib.compress(fila * 9000), b"/Subtype/Image/Width 9200/Height 9000/BitsPerComponent 8"
                                        b"/ColorSpace/DeviceRGB/Filter/FlateDecode")}),
        8, [8, 8], desde_mapa("RRRRAAAA " * 8, colores), 1)

    def motivo(matriz, celda, contenido, caja, relleno):
        return pdf_con_recursos(
            b"/Pattern cs /P scn " + relleno + b" re f", caja, b"/Pattern<</P 5 0 R>>",
            otros={5: stream(contenido, b"/PatternType 1/PaintType 1/TilingType 1/Resources<<>>/Matrix["
                             + matriz + b"]" + celda)})

    # Diez celdas por pixel, con la mitad de cada una sin pintar: se ve el blanco.
    comprobar_dibujo("mosaico_diminuto", motivo(
        b".05 0 0 .05 0 0", b"/BBox[0 0 2 2]/XStep 2/YStep 2", b"1 0 0 rg 0 0 1 2 re f",
        b"[0 0 8 8]", b"2 2 4 4"), 8, [8, 8], desde_mapa(
        "........ ........ ..MMMM.. ..MMMM.. ..MMMM.. ..MMMM.. ........ ........",
        {**colores, "M": (255, 128, 128)}), 2)
    # Y una sola celda que mide miles de millones de paginas.
    comprobar_dibujo("mosaico_gigante", motivo(
        b"60000000000000000000 0 0 60000000000000000000 0 0",
        b"/BBox[-50 -50 50 50]/XStep 100/YStep 100", b"1 0 0 rg 0 -50 50 100 re f",
        b"[-4 -4 4 4]", b"-4 -4 8 8"), 8, [8, 8], desde_mapa("....RRRR " * 8, colores))

    copias = b"".join(b"q 1 0 0 1 %d %d cm /F Do Q\n" % (20 * (n % 10), 20 * (n // 10)) for n in range(100))
    pares = b"".join(bytes(colores["R" if x % 20 < 5 and y % 20 >= 10 else "A" if x % 20 < 10 and y % 20 >= 10
                                   else "."]) for y in range(200) for x in range(200))
    comprobar_dibujo("grupo_repetido", pdf_con_recursos(
        copias, b"[0 0 200 200]", b"/XObject<</F 5 0 R>>", otros={5: stream(
            b"1 0 0 rg 0 0 5 10 re f 0 0 1 rg 5 0 5 10 re f",
            b"/Subtype/Form/BBox[0 0 10 10]/Group<</S/Transparency/I true/CS/DeviceRGB>>")}),
        200, [200, 200], b"P6\n200 200\n255\n" + pares, 1)


def comprobar_estado():
    """Lo mismo dicho de dos formas tiene que dar el mismo dibujo."""
    fuente = b"/Font<</F 5 0 R>>"
    linea = b" 1 0 0 RG 5 10 m 95 14 l S"
    texto = b" BT 10 30 Td (Ag) Tj ET"
    grupo = b"/Subtype/Form/BBox[0 0 100 60]/Group<</S/Transparency%s>>"
    trazo = b"8 w 0 0 1 RG 10 40 m 90 40 l S"
    otros = {5: b"<</Type/Font/Subtype/Type1/BaseFont/Helvetica>>", 6: stream(trazo, grupo % b""),
             7: stream(trazo, grupo % b"/I true")}
    for nombre, una, otra, recursos in (
            ("estado_guiones", b"/G gs" + linea, b"6 w 1 J [9 12 3] 4 d" + linea,
             b"/ExtGState<</G<</LW 6/LC 1/D[[9 12 3]4]>>>>"),
            ("estado_fuente", b"/G gs" + texto, b"/F 25 Tf" + texto,
             b"/ExtGState<</G<</Font[5 0 R 25]>>>>" + fuente),
            ("guiones_largos", b"6 w [" + b"4 7 " * 12 + b"] 3 d" + linea, b"6 w [4 7] 3 d" + linea, b""),
            ("alfa_en_grupo", b"/G gs /X Do", trazo, b"/ExtGState<</G<</CA .2>>>>/XObject<</X 6 0 R>>"),
            ("alfa_en_aislado", b"/G gs /X Do", trazo, b"/ExtGState<</G<</CA .2>>>>/XObject<</X 7 0 R>>")):
        dibujos = []
        for parte, contenido in (("a", una), ("b", otra)):
            proceso, _, ppm = ejecutar(f"{nombre}_{parte}", pdf_con_recursos(
                contenido, b"[0 0 100 60]", recursos, otros=otros), 200)
            dibujos.append(ppm.read_bytes() if proceso.returncode == 0 else None)
        anotar(nombre, dibujos[0] is not None and dibujos[0] == dibujos[1] and len(set(dibujos[0][15:])) > 1,
               "las dos formas dan el mismo dibujo")


def comprobar_reparto():
    """El dibujo no depende de cuantos nucleos se lo repartan."""
    # La funcion vacia su pila, que no debe guardar nada del pixel anterior.
    funcion = stream(b"{ " + b"dup 0 gt { add } if " * 8 + b"dup dup }",
                     b"/FunctionType 4/Domain[-1 1 -1 1]/Range[0 1 0 1 0 1]")
    pdf = pdf_con_recursos(
        b"/S sh .5 w 1 0 0 RG -1 -1 m 1 1 l S 0 0 1 rg .3 0 m 0 .7 l -.6 -.5 l f", b"[-1 -1 1 1]",
        b"/Shading<</S 5 0 R>>", otros={
            5: b"<</ColorSpace/DeviceRGB/ShadingType 1/Domain[-1 1 -1 1]/Function 6 0 R>>", 6: funcion})
    dibujos = []
    for nucleos in ("1", "7"):
        proceso, _, ppm = ejecutar(f"reparto_{nucleos}", pdf, 300, entorno={
            "COBOLPDF_NUCLEOS": nucleos, "COBOLPDF_ESPERA_MS": "0"})
        dibujos.append(ppm.read_bytes() if proceso.returncode == 0 else None)
    anotar("reparto", dibujos[0] is not None and dibujos[0] == dibujos[1],
           "mismo dibujo con 1 y con 7 nucleos")
    # Un contenido largo se descomprime entre varios procesos y se corta en tramos.
    azar = random.Random(7)
    ordenes = b"".join(b"%.2f %.2f %.2f rg %.3f %.3f %.2f %.2f re f\n" % (
        azar.random(), azar.random(), azar.random(), azar.random() * 200, azar.random() * 200,
        azar.random() * 9, azar.random() * 9) for _ in range(30000))
    compresor = zlib.compressobj(6, zlib.DEFLATED, 15, 5)
    comprimido = compresor.compress(ordenes) + compresor.flush()
    dibujos = []
    for nucleos in ("1", "7"):
        proceso, _, ppm = ejecutar(f"tramos_{nucleos}", pdf_simple(
            comprimido, b"[0 0 200 200]", b"/Filter/FlateDecode"), 300, entorno={
                "COBOLPDF_NUCLEOS": nucleos, "COBOLPDF_FRANJAS_MIN": "200"})
        dibujos.append(ppm.read_bytes() if proceso.returncode == 0 else None)
    anotar("tramos", dibujos[0] is not None and dibujos[0] == dibujos[1],
           "contenido largo, mismo dibujo con 1 y con 7 nucleos")


def comprobar_repetido():
    """Lo que se aprovecha de una vez para otra tiene que salir como si se dibujara entero."""
    # El formulario no trae recursos: usa los de cada pagina, y /G no es igual en todas.
    formulario = stream(b"/G gs 6 w " + b"0 .3 1 RG 5 5 m 95 40 l S .8 g 30 30 40 20 re f " * 9,
                        b"/Type/XObject/Subtype/Form/BBox[0 0 100 60]")
    contenidos = (b"/F Do 1 0 0 rg 5 5 20 20 re f", b"/F Do 0 0 1 rg 60 5 20 20 re f", b"/F Do",
                  b"0 1 0 rg 0 0 50 60 re f /F Do", b".5 0 0 .5 9 9 cm /F Do", b"/F Do 1 0 0 rg 5 5 20 20 re f")
    alfas = (b"1", b"1", b".4", b".4", b".4", b"1")
    objetos = {1: b"<</Type/Catalog/Pages 2 0 R>>", 5: formulario,
               2: b"<</Type/Pages/Count 6/Kids[" + b" ".join(b"%d 0 R" % (10 + n) for n in range(6)) + b"]>>"}
    for numero, (contenido, alfa) in enumerate(zip(contenidos, alfas)):
        objetos[10 + numero] = (b"<</Type/Page/Parent 2 0 R/MediaBox[0 0 100 60]/Contents %d 0 R" % (20 + numero)
                                + b"/Resources<</XObject<</F 5 0 R>>/ExtGState<</G<</ca " + alfa
                                + b"/CA " + alfa + b">>>>>>>>")
        objetos[20 + numero] = stream(contenido)
    for numero in range(1, max(objetos)):
        objetos.setdefault(numero, b"null")
    pdf = crear_pdf(objetos)
    paginas = [str(numero) for numero in range(1, 7)]
    sueltas = []
    for pagina in paginas:
        proceso, _, ppm = ejecutar("plantilla", pdf, 200, pagina)
        sueltas.append(ppm.read_bytes() if proceso.returncode == 0 else None)
    prefijo = SALIDA / "plantilla_juntas"
    subprocess.run([str(MOTOR), str(SALIDA / "plantilla.pdf"), "200", str(prefijo), *paginas],
                   capture_output=True, timeout=20)
    juntas = [Path(f"{prefijo}_p{pagina}.ppm").read_bytes() for pagina in paginas]
    anotar("plantilla", juntas == sueltas and len(set(juntas)) == 5,
           "seis paginas seguidas salen como de una en una")

    # Escalones encajados: con un relleno rectangular se aplazan y con un hexagono no.
    dibujos = []
    for relleno in (b"-9 -9 200 200 re f", b"-9 -9 m 90 -20 l 200 -9 l 200 200 l 90 220 l -9 200 l f"):
        pasos = b"".join(
            b"%d %d m %d %d l %d 50 l 50 50 l 50 %d l %d %d l h W n %.2f %.2f %.2f rg " % (
                paso, paso, 100 - paso, paso, 100 - paso, 100 - paso, paso, 100 - paso,
                paso % 3 / 2, paso % 5 / 4, paso % 7 / 6) + relleno + b"\n" for paso in range(40))
        proceso, _, ppm = ejecutar(f"recortes_{len(dibujos)}", pdf_simple(
            pasos + b"0 0 1 RG 0 0 m 100 100 l S", b"[0 0 100 100]"), 200)
        dibujos.append(ppm.read_bytes() if proceso.returncode == 0 else b"")
    mayor = diferencia(*dibujos)
    anotar("recortes_encadenados", mayor <= 1 and len(set(dibujos[0][15:])) > 3, f"diferencia maxima {mayor}")

    # Lo aplazado se pinta antes de un degradado, y al acabar un formulario aunque se dibuje por franjas.
    def encajados(relleno):
        return b"".join(
            b"%d %d m %d %d l %d 50 l 50 50 l 50 %d l %d %d l h W n %.2f %.2f %.2f rg " % (
                paso, paso, 100 - paso, paso, 100 - paso, 100 - paso, paso, 100 - paso,
                paso % 3 / 2, paso % 5 / 4, paso % 7 / 6) + relleno + b"\n" for paso in range(12))

    rellenos = (b"-9 -9 200 200 re f", b"-9 -9 m 90 -20 l 200 -9 l 200 200 l 90 220 l -9 200 l f")
    degradado = (b"/Pattern<</P<</PatternType 2/Shading<</ShadingType 2/ColorSpace/DeviceRGB/Coords[0 0 100 0]"
                 b"/Extend[true true]/Function<</FunctionType 2/Domain[0 1]/C0[1 0 0]/C1[0 0 1]/N 1>>>>>>>>")
    puntos = b"".join(b"q 1 0 0 rg %d %d 3 3 re f Q\n" % (paso % 97, paso * 7 % 97) for paso in range(20000))
    dibujos = []
    for relleno in rellenos:
        proceso, _, ppm = ejecutar("aplazado_degradado", pdf_con_recursos(
            encajados(relleno) + b"/Pattern cs /P scn 0 0 100 100 re f", b"[0 0 100 100]", degradado), 200)
        dibujos.append(ppm.read_bytes() if proceso.returncode == 0 else b"")
    mayor = diferencia(*dibujos)
    anotar("aplazado_degradado", mayor <= 1 and len(set(dibujos[0][15:])) > 50, f"diferencia maxima {mayor}")
    dibujos = []
    for relleno in rellenos:
        proceso, _, ppm = ejecutar("aplazado_formulario", pdf_con_recursos(
            puntos + b"/F Do\n0 0 1 rg 0 0 100 30 re f\n", b"[0 0 100 100]", b"/XObject<</F 5 0 R>>",
            otros={5: stream(encajados(relleno), b"/Type/XObject/Subtype/Form/BBox[0 0 100 100]")}), 200,
            entorno={"COBOLPDF_NUCLEOS": "4", "COBOLPDF_FRANJAS_MIN": "100000"})
        dibujos.append(ppm.read_bytes() if proceso.returncode == 0 else b"")
    mayor = diferencia(*dibujos)
    anotar("aplazado_formulario", mayor <= 1 and len(set(dibujos[0][15:])) > 3, f"diferencia maxima {mayor}")

    # Una paleta que dice tener mas colores, o menos, de los posibles.
    for nombre, ultimo in (("paleta_enorme", b"2147483647"), ("paleta_negativa", b"-2147483648")):
        proceso, _, ppm = ejecutar(nombre, pdf_con_imagen(
            bytes(4), 2, 2, b"/BitsPerComponent 8/ColorSpace[/Indexed/DeviceRGB " + ultimo + b"<FF0000>]"), 8)
        anotar(nombre, proceso.returncode == 0 and ppm.read_bytes()[-192:] == b"\xff\0\0" * 64, "todo rojo")

    # Un motivo girado, frente a sus celdas dibujadas una a una con el mismo giro.
    giro, celda = b".8 .6 -.6 .8 3 5", b"1 0 0 rg 0 0 5 10 re f 0 0 1 rg 5 5 5 5 re f"
    copias = b"".join(b"q 1 0 0 1 %d %d cm " % (10 * x, 10 * y) + celda + b" Q\n"
                      for x in range(-3, 16) for y in range(-10, 13))
    dibujos = [ejecutar(f"motivo_girado_{parte}", pdf, 200)[2].read_bytes()[-120000:] for parte, pdf in (
        ("a", pdf_con_recursos(b"/Pattern cs /P scn 0 0 100 100 re f", b"[0 0 100 100]", b"/Pattern<</P 5 0 R>>",
                               otros={5: stream(celda, b"/PatternType 1/PaintType 1/TilingType 1/Resources<<>>"
                                                b"/BBox[0 0 10 10]/XStep 10/YStep 10/Matrix[" + giro + b"]")})),
        ("b", pdf_simple(giro + b" cm " + copias, b"[0 0 100 100]")))]
    media = sum(abs(una - otra) for una, otra in zip(*dibujos)) / len(dibujos[0])
    anotar("motivo_girado", media < 3, f"diferencia media {media:.2f}")


def comprobar_bucles():
    """Lo que se dibuja a si mismo se corta, y lo demas de la pagina sale."""
    formulario = stream(b"/F Do /F Do 1 0 0 rg 0 0 10 10 re f",
                        b"/Type/XObject/Subtype/Form/BBox[0 0 20 20]/Resources 5 0 R")
    motivo = stream(b"/Pattern cs /P scn 0 0 10 10 re f",
                    b"/PatternType 1/PaintType 1/TilingType 1/BBox[0 0 10 10]/XStep 10/YStep 10/Resources 5 0 R")
    pdf = pdf_con_recursos(
        b"/F Do /Pattern cs /P scn 0 0 20 20 re f 0 0 1 rg 10 10 10 10 re f", b"[0 0 20 20]",
        b"/XObject<</F 6 0 R>>/Pattern<</P 7 0 R>>", otros={
            5: b"<</XObject<</F 6 0 R>>/Pattern<</P 7 0 R>>>>", 6: formulario, 7: motivo})
    proceso, _, ppm = ejecutar("bucles", pdf, 20)
    datos = ppm.read_bytes()[-1200:] if proceso.returncode == 0 else b""
    bien = datos[45:48] == b"\0\0\xff" and datos[-60:-57] == b"\xff\0\0"
    anotar("bucles", bien, "formulario y motivo que se usan a si mismos")


def comprobar_detalles(colores):
    """Casos sueltos: listas de modos, contenidos en miles de trozos, cuentas enormes, tintas y fuentes."""
    rojo = desde_mapa("RRRR " * 4, colores)
    comprobar_dibujo("lista_de_mezclas", pdf_con_recursos(
        b"0 0 1 rg 0 0 4 4 re f /A gs 1 0 0 rg 0 0 4 4 re f", b"[0 0 4 4]",
        b"/ExtGState<</A<</BM[/Inventado/Multiply/Normal]>>>>"), 4, [4, 4],
        desde_mapa("NNNN " * 4, colores))

    trozos = crear_pdf({
        1: b"<</Type/Catalog/Pages 2 0 R>>",
        2: b"<</Type/Pages/Kids[3 0 R]/Count 1>>",
        3: b"<</Type/Page/Parent 2 0 R/MediaBox[0 0 4 4]/Resources<<>>/Contents["
           + b"4 0 R " * 6000 + b"5 0 R]>>",
        4: stream(b"0 g"),
        5: stream(b"1 0 0 rg 0 0 4 4 re f"),
    })
    comprobar_dibujo("miles_de_trozos", trozos, 4, [4, 4], rojo)

    for nombre, cuenta in (("cuenta_enorme", b"{100000 mul 100000 mul 10000000000 div 0 0}"),
                           ("potencia_negativa", b"{pop -2 3 exp -8 div 0 0}")):
        comprobar_dibujo(nombre, pdf_con_recursos(
            b"/T cs 1 scn 0 0 4 4 re f", b"[0 0 4 4]",
            b"/ColorSpace<</T[/Separation/Tinta/DeviceRGB 5 0 R]>>",
            otros={5: stream(cuenta, b"/FunctionType 4/Domain[0 1]/Range[0 1 0 1 0 1]")}),
            4, [4, 4], rojo, 1)

    # El cian al 60 % no es la media entre papel y tinta: impreso queda mas oscuro.
    cian = desde_mapa("CCCC " * 4, {"C": (66, 200, 244)})
    comprobar_dibujo("tinta_a_medias", pdf_simple(b".6 0 0 0 k 0 0 4 4 re f", b"[0 0 4 4]"),
                     4, [4, 4], cian, 3)
    comprobar_dibujo("imagen_de_tintas", pdf_con_imagen(
        bytes([153, 0, 0, 0]) * 16, 4, 4, b"/ColorSpace/DeviceCMYK/BitsPerComponent 8"),
        4, [4, 4], cian, 3)

    comprobar_dibujo("recorte_a_medias", pdf_con_recursos(
        b"/F Do 0 0 1 rg 0 0 1 1 re f 1 0 0 rg 0 0 4 4 re f", b"[0 0 4 4]", b"/XObject<</F 5 0 R>>",
        otros={5: stream(b"q Q W", b"/Subtype/Form/BBox[0 0 4 4]")}), 4, [4, 4], rojo)
    comprobar_dibujo("degradado_con_dos_entradas", pdf_con_recursos(
        b"/S sh", b"[0 0 4 4]", b"/Shading<</S 5 0 R>>", otros={
            5: b"<</ShadingType 2/ColorSpace/DeviceRGB/Coords[0 0 4 0]/Function 6 0 R>>",
            6: stream(b"{0}", b"/FunctionType 4/Domain[0 1 0 1]/Range[0 1 0 1 0 1]")}),
        4, [4, 4], desde_mapa(".... " * 4, colores), aviso="entradas")

    # Una funcion por color: se miran las entradas de todas, y de nada mas.
    una = b"<</FunctionType 2/Domain[1 2]/C0[%d]/C1[%d]/N 1>>"
    dos = b"<</FunctionType 2/Domain[0 1 0 1]/C0[1]/C1[1]/N 1>>"
    for nombre, primera, mapa, aviso in (("lista_de_funciones", una % (1, 1), "RRRR ", ""),
                                         ("lista_con_dos_entradas", dos, ".... ", "entradas")):
        comprobar_dibujo(nombre, pdf_con_recursos(
            b"/S sh", b"[0 0 4 4]", b"/Shading<</S 5 0 R>>", otros={
                5: b"<</ShadingType 2/ColorSpace/DeviceRGB/Coords[0 0 4 0]/Domain[1 2]/Function["
                   + primera + (una % (0, 0)) * 2 + b"]>>"}),
            4, [4, 4], desde_mapa(mapa * 4, colores), aviso=aviso)

    # La fuente del sistema gana a la parecida solo si se llama como pide el PDF.
    carpeta = SALIDA / "sistema"
    carpeta.mkdir(exist_ok=True)
    fuentes = RAIZ / "recursos" / "fuentes" / "liberation"
    shutil.copy(fuentes / "LiberationMono-Bold.ttf", carpeta / "Arial Bold.ttf")
    vistas = []
    for nombre, sistema in ((b"Arial,Bold", "/no/existe/"), (b"Arial,Bold", f"{carpeta}/"),
                            (b"Helvetica-Bold", f"{carpeta}/")):
        pdf = pdf_con_recursos(b"BT /F 20 Tf 2 5 Td (WiW) Tj ET", b"[0 0 60 24]",
                               b"/Font<</F<</Type/Font/Subtype/TrueType/BaseFont/" + nombre + b">>>>")
        proceso, _, ppm = ejecutar("fuente_del_sistema", pdf, 60, entorno={"COBOLPDF_SISTEMA": sistema})
        vistas.append(ppm.read_bytes() if ppm.exists() and not proceso.stderr else None)
    anotar("fuente_del_sistema", None not in vistas and vistas[0] != vistas[1] and vistas[0] == vistas[2],
           "solo la usa quien la pide por su nombre")


def main():
    shutil.rmtree(SALIDA, ignore_errors=True)
    SALIDA.mkdir(parents=True)

    rojo, verde, azul = (255, 0, 0), (0, 255, 0), (0, 0, 255)
    mano = pdf_simple(b"0 0 0 rg 0 0 2 1 re f\n1 0 0 rg 3 2 3 3 re f\n0 0 1 rg 5 4 3 2 re f")
    comprobar_dibujo("mano", mano, 8, [8, 6], desde_mapa("""
        .....AAA
        ...RRAAA
        ...RRR..
        ...RRR..
        ........
        NN......
    """, {".": (255, 255, 255), "N": (0, 0, 0), "R": rojo, "A": azul}))

    # El suavizado usa 8 lineas por pixel: el margen es media linea, 16 de 255.
    apaisado = pdf_simple(
        b"1 0 0 rg\n10 10 80 40 re\nf\n0 1 0 rg 60 30 100 50 re f\n0 0 1 rg 150 -20 90 60 re f\n",
        caja=b"[0 0 200 100]")
    pintado = [(rojo, [(10, 10, 80, 40)]), (verde, [(60, 30, 100, 50)]),
               (azul, [(150, -20, 90, 60)])]
    for lado in (40, 77):
        comprobar_dibujo("apaisado", apaisado, lado, [200, 100],
                         esperado((0, 0, 200, 100), lado, pintado), 20)

    contenido = (b"% color por defecto: negro\n-15.5 20 +30.25 .75 re 5 40 20. 30 re f\n"
                 b".2 0.4 0.6 rg 10 80 60 60 re 70 100 -30 20 re f\r\n"
                 b"1 .5 0 rg 80 200 -25 -70 re f")
    vertical = crear_pdf({
        1: b"<</Pages 5 0 R/Type/Catalog>>",
        2: stream(contenido, largo=b"4 0 R"),
        3: b"<</Type/Page/Parent 5 0 R/Cont#65nts 2 0 R/Nota (parentesis \\) (y >>) aqui)>>",
        4: b"%d" % len(contenido),
        5: b"<</Type/Pages/Kids[3 0 R]/Count 1/MediaBox[90.5 210 -20 15]>>",
    }, orden=[4, 2, 5, 1, 3])
    # El segundo rectangulo azulado gira al reves que el primero y le abre un hueco.
    pintado = [((0, 0, 0), [("-15.5", 20, "30.25", "0.75"), (5, 40, 20, 30)]),
               ((51, 102, 153), [(10, 80, 60, 60)]),
               ((255, 255, 255), [(40, 100, 30, 20)]),
               ((255, 128, 0), [(80, 200, -25, -70)])]
    comprobar_dibujo("vertical", vertical, 390, [110.5, 195],
                     esperado((-20, 15, "90.5", 210), 390, pintado), 20)

    comprobar_inflar()
    flate = b" /Filter /FlateDecode"
    dibujo = b"1 0 0 rg 10 10 80 40 re f 0 1 0 rg 60 30 100 50 re f"
    caja = b"[0 0 200 100]"
    imagen = esperado((0, 0, 200, 100), 40,
                      [(rojo, [(10, 10, 80, 40)]), (verde, [(60, 30, 100, 50)])])
    a85 = base64.a85encode(zlib.compress(dibujo)) + b"~>"
    tiradas = b"".join(bytes([len(dibujo[lugar:lugar + 9]) - 1]) + dibujo[lugar:lugar + 9]
                       for lugar in range(0, len(dibujo), 9)) + b"\x80"
    variantes = {
        "flate": pdf_simple(zlib.compress(dibujo), caja, flate),
        "flate_png": pdf_simple(
            zlib.compress(con_png(dibujo, 6, 3)), caja,
            flate + b" /DecodeParms [<< /Predictor 15 /Colors 3 /Columns 2 >>]"),
        "flate_tiff": pdf_simple(
            zlib.compress(con_tiff(dibujo, 4, 3)), caja,
            flate + b" /DecodeParms << /Predictor 2 /Colors 3 /Columns 4 >>"),
        "hexadecimal": pdf_simple(dibujo.hex().encode() + b">", caja, b" /Filter /ASCIIHexDecode"),
        "tiradas": pdf_simple(tiradas, caja, b" /Filter /RunLengthDecode"),
        "dos_filtros": pdf_simple(a85, caja, b" /Filter [/ASCII85Decode /FlateDecode]"),
        "moderno": pdf_moderno([b"1 0 0 rg 10 10 80", b"40 re f 0 1 0 rg", b"60 30 100 50 re f"]),
    }
    variantes["revisado"] = con_revision(
        pdf_moderno([b"0 0 200 100 re f"]), 10, stream(zlib.compress(dibujo), flate))
    for nombre, pdf in variantes.items():
        comprobar_dibujo(nombre, pdf, 40, [200, 100], imagen, 1)
    sin_tabla = variantes["flate"]
    comprobar_dibujo("tabla_perdida", sin_tabla[:sin_tabla.rindex(b"xref\n0")], 40,
                     [200, 100], imagen, 1, aviso="")

    # Letras cuadradas (Type3): se sabe a mano que pixeles deben pintar.
    letras = crear_pdf({
        1: b"<</Type/Catalog/Pages 2 0 R>>",
        2: b"<</Type/Pages/Kids[3 0 R 8 0 R]/Count 2>>",
        3: b"<</Type/Page/Parent 2 0 R/MediaBox[0 0 8 4]/Contents 4 0 R/Resources<</Font<</F 5 0 R>>>>>>",
        4: stream(b"BT /F 2 Tf 1 1 Td 1 0 0 rg (ab) Tj 0 0 1 rg [(b) -500 (a)] TJ ET"),
        5: b"<</Type/Font/Subtype/Type3/FontMatrix[1 0 0 1 0 0]/FontBBox[0 0 1 1]/FirstChar 97"
           b"/LastChar 98/Widths[1 .5]/Encoding<</Differences[97/llena/media]>>"
           b"/CharProcs<</llena 6 0 R/media 7 0 R>>>>",
        6: stream(b"1 0 0 0 1 1 d1 0 0 1 1 re f"),
        7: stream(b".5 0 0 0 .5 1 d1 0 0 .5 .5 re f"),
        8: b"<</Type/Page/Parent 2 0 R/MediaBox[0 0 4 2]/Rotate 90/Contents 9 0 R>>",
        9: stream(b"q 1 0 0 1 1 0 cm 0 1 0 rg 0 0 1 1 re f Q 0 0 1 rg 3 1 1 1 re f"),
    })
    colores = {".": (255, 255, 255), "R": rojo, "V": verde, "A": azul}
    comprobar_dibujo("letras", letras, 8, [8, 4], desde_mapa("""
        ........
        .RR...AA
        .RRRA.AA
        ........
    """, colores), paginas=2)
    comprobar_dibujo("pagina_girada", letras, 4, [2, 4], desde_mapa("""
        ..
        V.
        ..
        .A
    """, colores), pagina=2, paginas=2)

    foto = crear_pdf({
        1: b"<</Type/Catalog/Pages 2 0 R>>",
        2: b"<</Type/Pages/Kids[3 0 R]/Count 1>>",
        3: b"<</Type/Page/Parent 2 0 R/MediaBox[0 0 8 4]/Contents 4 0 R"
           b"/Resources<</XObject<</X 5 0 R/M 6 0 R>>>>>>",
        4: stream(b"q 2 0 0 2 1 1 cm /X Do Q 1 0 0 rg q 2 0 0 2 5 1 cm /M Do Q"),
        5: stream(bytes([*rojo, *verde, *azul, 255, 255, 255]),
                  b"/Subtype/Image/Width 2/Height 2/ColorSpace/DeviceRGB/BitsPerComponent 8"),
        6: stream(b"\x40\x80", b"/Subtype/Image/Width 2/Height 2/ImageMask true"),
    })
    comprobar_dibujo("imagen", foto, 8, [8, 4], desde_mapa("""
        ........
        .RV..R..
        .A....R.
        ........
    """, colores))

    colores["N"] = (0, 0, 0)
    comprobar_escaneados(colores)
    comprobar_cifrados(letras, colores)
    comprobar_graficos(colores)
    comprobar_chino()
    comprobar_texto_recorte()
    comprobar_varias_paginas(letras)
    comprobar_topes()
    comprobar_tamanos(colores)
    comprobar_estado()
    comprobar_reparto()
    comprobar_repetido()
    comprobar_bucles()
    comprobar_detalles(colores)

    comprimido = zlib.compress(dibujo + b" " * 9000)
    comprobar_dibujo("flate_sin_final", pdf_simple(comprimido[:-12], caja, flate), 40,
                     [200, 100], imagen, 1, aviso="Flate")
    comprobar_dibujo("operador_raro", pdf_simple(dibujo + b" 1 2 inventado", caja), 40,
                     [200, 100], imagen, 1, aviso="operador desconocido")
    comprobar_rechazo("no_es_pdf", b"P6\n1 1\n255\n" + b"\0" * 60, 2, "abrir", "%PDF-")
    comprobar_rechazo("sin_paginas", b"%PDF-1.4\n" + b"nada " * 20, 2, "abrir", "")
    comprobar_rechazo("cifrado_raro", mano.replace(b"/Root 1 0 R", b"/Root 1 0 R /Encrypt << /V 1 >>"),
                      3, "abrir", "cifrado")
    comprobar_rechazo("pagina_2", mano, 2, "pagina", "esa pagina", pagina="2")
    comprobar_rechazo("pagina_0", mano, 1, "uso", "PAGINA", pagina="0")

    print("Todo bien" if not fallos else f"{fallos} pruebas con fallo")
    return 1 if fallos else 0


if __name__ == "__main__":
    sys.exit(main())

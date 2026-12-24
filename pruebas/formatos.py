"""Codificadores minimos para crear imagenes de prueba: fax, JBIG2 y JPEG 2000.

Solo saben lo justo para dibujos pequenos. El lector COBOL no los usa.
"""
import base64
import struct

# Codigos de fax T.4 para tiradas de 0 a 16 pixeles.
BLANCAS = """00110101 000111 0111 1000 1011 1100 1110 1111 10011 10100 00111 01000 001000
    000011 110100 110101 101010""".split()
NEGRAS = """0000110111 010 11 10 011 0011 0010 00011 000101 000100 0000100 0000101 0000111
    00000100 00000111 000011000 0000010111""".split()
VERTICAL = {0: "1", 1: "011", 2: "000011", 3: "0000011", -1: "010", -2: "000010", -3: "0000010"}

# 8x4 pixeles sin perdida, creada con Pillow. Su mapa esta en probar.py.
JPEG_2000 = base64.b64decode(
    "/0//UQAvAAAAAAAIAAAABAAAAAAAAAAAAAAACAAAAAQAAAAAAAAAAAADBwEBBwEBBwEB/1IADAAAAAEAAQQEAAH/"
    "XAAHQEBISFD/kAAKAAAAAAClAAH/k9+AWAI4yVqQdJUfTupz/xhYB71UklUJLxOzPn/fgFAGZppi8GfpGD5/z8Au"
    "fgFR+ASAAjigDLMtOPmwor8MHQe/Vj5RSf9/C0mlKoOhr7pfz8AqfgFR+AQABcQP9q4lrnxpfwkXRAVm3EF2jBoL"
    "SToHhmBR38/AJn4BUfgDAA5F7dkli4pCnwvLNJkz3+6cUh8LSZU92Kb/2Q==")

# Estados del codificador aritmetico MQ: Qe, siguiente si acierta, si falla, cambio.
MQ = [[int(campo, 16) if lugar == 0 else int(campo) for lugar, campo in enumerate(fila.split())]
      for fila in """5601 1 1 1;3401 2 6 0;1801 3 9 0;0AC1 4 12 0;0521 5 29 0;0221 38 33 0;5601 7 6 1;
5401 8 14 0;4801 9 14 0;3801 10 14 0;3001 11 17 0;2401 12 18 0;1C01 13 20 0;1601 29 21 0;5601 15 14 1;
5401 16 14 0;5101 17 15 0;4801 18 16 0;3801 19 17 0;3401 20 18 0;3001 21 19 0;2801 22 19 0;2401 23 20 0;
2201 24 21 0;1C01 25 22 0;1801 26 23 0;1601 27 24 0;1401 28 25 0;1201 29 26 0;1101 30 27 0;0AC1 31 28 0;
09C1 32 29 0;08A1 33 30 0;0521 34 31 0;0441 35 32 0;02A1 36 33 0;0221 37 34 0;0141 38 35 0;0111 39 36 0;
0085 40 37 0;0049 41 38 0;0025 42 39 0;0015 43 40 0;0009 44 41 0;0005 45 42 0;0001 45 43 0;
5601 46 46 0""".split(";")]


def a_bytes(bits):
    bits += "0" * (-len(bits) % 8)
    return bytes(int(bits[lugar:lugar + 8], 2) for lugar in range(0, len(bits), 8))


def filas_de(mapa):
    """Mapa de texto: # es negro. Devuelve filas de unos y ceros."""
    return [[int(letra == "#") for letra in fila] for fila in mapa.split()]


def fax_1d(filas):
    """Grupo 3 de una dimension, sin marcas de fin de linea."""
    bits = ""
    for fila in filas:
        color, lugar = 0, 0
        while lugar < len(fila):
            fin = cambio(fila, lugar, color)
            bits += (BLANCAS, NEGRAS)[color][fin - lugar]
            color, lugar = 1 - color, fin
    return a_bytes(bits)


def cambio(fila, lugar, color):
    """Primera posicion desde lugar cuyo color no es el dado."""
    while lugar < len(fila) and fila[lugar] == color:
        lugar += 1
    return lugar


def fax_g4(filas):
    ancho = len(filas[0])
    anterior, bits = [0] * ancho, ""
    for fila in filas:
        a0, color = -1, 0
        while a0 < ancho:
            a1 = cambio(fila, max(a0, 0), color)
            b1 = next((lugar for lugar in range(a0 + 1, ancho) if anterior[lugar] != color
                       and (anterior[lugar - 1] if lugar else 0) == color), ancho)
            b2 = cambio(anterior, b1, 1 - color)
            if b2 < a1:
                bits += "0001"
                a0 = b2
            elif abs(a1 - b1) <= 3:
                bits += VERTICAL[a1 - b1]
                a0, color = a1, 1 - color
            else:
                a2 = cambio(fila, a1, 1 - color)
                tiradas = (a1 - max(a0, 0), a2 - a1)
                tablas = (BLANCAS, NEGRAS) if color == 0 else (NEGRAS, BLANCAS)
                bits += "001" + tablas[0][tiradas[0]] + tablas[1][tiradas[1]]
                a0 = a2
        anterior = fila
    return a_bytes(bits + "000000000001" * 2)


class Aritmetico:
    """Codificador MQ de las normas JBIG2 y JPEG 2000."""

    def __init__(self):
        self.a, self.c, self.cuenta = 0x8000, 0, 12
        self.bytes, self.estados = bytearray(1), {}

    def sacar(self):
        if self.bytes[-1] != 0xFF and self.c >= 0x8000000:
            self.bytes[-1] += 1
            if self.bytes[-1] == 0xFF:
                self.c &= 0x7FFFFFF
        if self.bytes[-1] == 0xFF:
            self.bytes.append(self.c >> 20 & 0xFF)
            self.c, self.cuenta = self.c & 0xFFFFF, 7
        else:
            self.bytes.append(self.c >> 19 & 0xFF)
            self.c, self.cuenta = self.c & 0x7FFFF, 8

    def poner(self, contexto, bit):
        estado, probable = self.estados.get(contexto, (0, 0))
        parte, acierto, fallo, girar = MQ[estado]
        self.a -= parte
        if bit == probable:
            if self.a & 0x8000:
                self.c += parte
                return
            if self.a < parte:
                self.a = parte
            else:
                self.c += parte
            estado = acierto
        else:
            if self.a < parte:
                self.c += parte
            else:
                self.a = parte
            probable ^= girar
            estado = fallo
        self.estados[contexto] = estado, probable
        while not self.a & 0x8000:
            self.a, self.c, self.cuenta = self.a << 1, self.c << 1, self.cuenta - 1
            if self.cuenta == 0:
                self.sacar()

    def cerrar(self):
        tope = self.c + self.a
        self.c |= 0xFFFF
        if self.c >= tope:
            self.c -= 0x8000
        for _ in range(2):
            self.c <<= self.cuenta
            self.sacar()
        return bytes(self.bytes[1:]) + b"\xff\xac"


def jbig2(filas, con_fax=False):
    """Una pagina JBIG2 con una sola region generica, como la guarda un PDF."""
    alto, ancho = len(filas), len(filas[0])
    if con_fax:
        opciones, datos = b"\x01", fax_g4(filas)
    else:
        vecinos = [(-1, -2), (0, -2), (1, -2), (-2, -1), (-1, -1), (0, -1), (1, -1), (2, -1),
                   (-4, 0), (-3, 0), (-2, 0), (-1, 0), (3, -1), (-3, -1), (2, -2), (-2, -2)]
        motor = Aritmetico()
        for y in range(alto):
            for x in range(ancho):
                contexto = tuple(filas[y + dy][x + dx] if y + dy >= 0 and 0 <= x + dx < ancho else 0
                                 for dx, dy in vecinos)
                motor.poner(contexto, filas[y][x])
        opciones, datos = struct.pack(">B8b", 0, 3, -1, -3, -1, 2, -2, -2, -2), motor.cerrar()
    pagina = struct.pack(">4IBH", ancho, alto, 0, 0, 0, 0)
    region = struct.pack(">4IB", ancho, alto, 0, 0, 0) + opciones + datos
    return b"".join(struct.pack(">IBBBI", numero, tipo, 0, 1, len(cuerpo)) + cuerpo
                    for numero, (tipo, cuerpo) in enumerate([(48, pagina), (38, region)]))

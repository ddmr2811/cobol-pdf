#!/usr/bin/env python3
"""Genera src/nombres.cpy: nombres de letras, Unicode y codificaciones.

Son datos publicos de las normas PDF y CFF. Se ejecuta a mano y solo si hay
que cambiar las tablas; el lector no usa Python.
"""
import unicodedata
from pathlib import Path

# Cadenas estandar de CFF (apendice A de la norma), en orden de SID.
CFF = """.notdef space exclam quotedbl numbersign dollar percent ampersand quoteright
parenleft parenright asterisk plus comma hyphen period slash zero one two three four five six
seven eight nine colon semicolon less equal greater question at A B C D E F G H I J K L M N O P
Q R S T U V W X Y Z bracketleft backslash bracketright asciicircum underscore quoteleft a b c d
e f g h i j k l m n o p q r s t u v w x y z braceleft bar braceright asciitilde exclamdown cent
sterling fraction yen florin section currency quotesingle quotedblleft guillemotleft
guilsinglleft guilsinglright fi fl endash dagger daggerdbl periodcentered paragraph bullet
quotesinglbase quotedblbase quotedblright guillemotright ellipsis perthousand questiondown grave
acute circumflex tilde macron breve dotaccent dieresis ring cedilla hungarumlaut ogonek caron
emdash AE ordfeminine Lslash Oslash OE ordmasculine ae dotlessi lslash oslash oe germandbls
onesuperior logicalnot mu trademark Eth onehalf plusminus Thorn onequarter divide brokenbar
degree thorn threequarters twosuperior registered minus eth multiply threesuperior copyright
Aacute Acircumflex Adieresis Agrave Aring Atilde Ccedilla Eacute Ecircumflex Edieresis Egrave
Iacute Icircumflex Idieresis Igrave Ntilde Oacute Ocircumflex Odieresis Ograve Otilde Scaron
Uacute Ucircumflex Udieresis Ugrave Yacute Ydieresis Zcaron aacute acircumflex adieresis agrave
aring atilde ccedilla eacute ecircumflex edieresis egrave iacute icircumflex idieresis igrave
ntilde oacute ocircumflex odieresis ograve otilde scaron uacute ucircumflex udieresis ugrave
yacute ydieresis zcaron exclamsmall Hungarumlautsmall dollaroldstyle dollarsuperior
ampersandsmall Acutesmall parenleftsuperior parenrightsuperior twodotenleader onedotenleader
zerooldstyle oneoldstyle twooldstyle threeoldstyle fouroldstyle fiveoldstyle sixoldstyle
sevenoldstyle eightoldstyle nineoldstyle commasuperior threequartersemdash periodsuperior
questionsmall asuperior bsuperior centsuperior dsuperior esuperior isuperior lsuperior msuperior
nsuperior osuperior rsuperior ssuperior tsuperior ff ffi ffl parenleftinferior
parenrightinferior Circumflexsmall hyphensuperior Gravesmall Asmall Bsmall Csmall Dsmall Esmall
Fsmall Gsmall Hsmall Ismall Jsmall Ksmall Lsmall Msmall Nsmall Osmall Psmall Qsmall Rsmall
Ssmall Tsmall Usmall Vsmall Wsmall Xsmall Ysmall Zsmall colonmonetary onefitted rupiah
Tildesmall exclamdownsmall centoldstyle Lslashsmall Scaronsmall Zcaronsmall Dieresissmall
Brevesmall Caronsmall Dotaccentsmall Macronsmall figuredash hypheninferior Ogoneksmall Ringsmall
Cedillasmall questiondownsmall oneeighth threeeighths fiveeighths seveneighths onethird twothirds
zerosuperior foursuperior fivesuperior sixsuperior sevensuperior eightsuperior ninesuperior
zeroinferior oneinferior twoinferior threeinferior fourinferior fiveinferior sixinferior
seveninferior eightinferior nineinferior centinferior dollarinferior periodinferior
commainferior Agravesmall Aacutesmall Acircumflexsmall Atildesmall Adieresissmall Aringsmall
AEsmall Ccedillasmall Egravesmall Eacutesmall Ecircumflexsmall Edieresissmall Igravesmall
Iacutesmall Icircumflexsmall Idieresissmall Ethsmall Ntildesmall Ogravesmall Oacutesmall
Ocircumflexsmall Otildesmall Odieresissmall OEsmall Oslashsmall Ugravesmall Uacutesmall
Ucircumflexsmall Udieresissmall Yacutesmall Thornsmall Ydieresissmall 001.000 001.001 001.002
001.003 Black Bold Book Light Medium Regular Roman Semibold""".split()
assert len(CFF) == 391, len(CFF)

NOMBRES = {
    "space": 0x20, "exclam": 0x21, "quotedbl": 0x22, "numbersign": 0x23, "dollar": 0x24,
    "percent": 0x25, "ampersand": 0x26, "quotesingle": 0x27, "parenleft": 0x28, "parenright": 0x29,
    "asterisk": 0x2A, "plus": 0x2B, "comma": 0x2C, "hyphen": 0x2D, "period": 0x2E, "slash": 0x2F,
    "zero": 0x30, "one": 0x31, "two": 0x32, "three": 0x33, "four": 0x34, "five": 0x35, "six": 0x36,
    "seven": 0x37, "eight": 0x38, "nine": 0x39, "colon": 0x3A, "semicolon": 0x3B, "less": 0x3C,
    "equal": 0x3D, "greater": 0x3E, "question": 0x3F, "at": 0x40, "bracketleft": 0x5B,
    "backslash": 0x5C, "bracketright": 0x5D, "asciicircum": 0x5E, "underscore": 0x5F, "grave": 0x60,
    "braceleft": 0x7B, "bar": 0x7C, "braceright": 0x7D, "asciitilde": 0x7E, "exclamdown": 0xA1,
    "cent": 0xA2, "sterling": 0xA3, "currency": 0xA4, "yen": 0xA5, "brokenbar": 0xA6,
    "section": 0xA7, "dieresis": 0xA8, "copyright": 0xA9, "ordfeminine": 0xAA,
    "guillemotleft": 0xAB, "logicalnot": 0xAC, "registered": 0xAE, "macron": 0xAF, "degree": 0xB0,
    "plusminus": 0xB1, "twosuperior": 0xB2, "threesuperior": 0xB3, "acute": 0xB4, "mu": 0xB5,
    "paragraph": 0xB6, "periodcentered": 0xB7, "cedilla": 0xB8, "onesuperior": 0xB9,
    "ordmasculine": 0xBA, "guillemotright": 0xBB, "onequarter": 0xBC, "onehalf": 0xBD,
    "threequarters": 0xBE, "questiondown": 0xBF, "AE": 0xC6, "Eth": 0xD0, "multiply": 0xD7,
    "Oslash": 0xD8, "Thorn": 0xDE, "germandbls": 0xDF, "ae": 0xE6, "eth": 0xF0, "divide": 0xF7,
    "oslash": 0xF8, "thorn": 0xFE, "dotlessi": 0x131, "Lslash": 0x141, "lslash": 0x142,
    "OE": 0x152, "oe": 0x153, "Dcroat": 0x110, "dcroat": 0x111, "Hbar": 0x126, "hbar": 0x127,
    "Tbar": 0x166, "tbar": 0x167, "Eng": 0x14A, "eng": 0x14B, "IJ": 0x132, "ij": 0x133,
    "kgreenlandic": 0x138, "longs": 0x17F, "florin": 0x192, "circumflex": 0x2C6, "caron": 0x2C7,
    "breve": 0x2D8, "dotaccent": 0x2D9, "ring": 0x2DA, "ogonek": 0x2DB, "tilde": 0x2DC,
    "hungarumlaut": 0x2DD, "endash": 0x2013, "emdash": 0x2014, "horizontalbar": 0x2015,
    "quoteleft": 0x2018, "quoteright": 0x2019, "quotesinglbase": 0x201A, "quotereversed": 0x201B,
    "quotedblleft": 0x201C, "quotedblright": 0x201D, "quotedblbase": 0x201E, "dagger": 0x2020,
    "daggerdbl": 0x2021, "bullet": 0x2022, "onedotenleader": 0x2024, "twodotenleader": 0x2025,
    "ellipsis": 0x2026, "perthousand": 0x2030, "minute": 0x2032, "second": 0x2033,
    "guilsinglleft": 0x2039, "guilsinglright": 0x203A, "exclamdbl": 0x203C, "fraction": 0x2044,
    "Euro": 0x20AC, "trademark": 0x2122, "minus": 0x2212, "partialdiff": 0x2202, "Delta": 0x394,
    "product": 0x220F, "summation": 0x2211, "radical": 0x221A, "infinity": 0x221E,
    "integral": 0x222B, "approxequal": 0x2248, "notequal": 0x2260, "lessequal": 0x2264,
    "greaterequal": 0x2265, "lozenge": 0x25CA, "fi": 0xFB01, "fl": 0xFB02, "ff": 0xFB00,
    "ffi": 0xFB03, "ffl": 0xFB04, "nbspace": 0xA0, "sfthyphen": 0xAD, "figuredash": 0x2012,
    "estimated": 0x212E, "colonmonetary": 0x20A1, "franc": 0x20A3, "lira": 0x20A4,
    "peseta": 0x20A7, "onethird": 0x2153, "twothirds": 0x2154, "oneeighth": 0x215B,
    "threeeighths": 0x215C, "fiveeighths": 0x215D, "seveneighths": 0x215E, "arrowleft": 0x2190,
    "arrowup": 0x2191, "arrowright": 0x2192, "arrowdown": 0x2193, "arrowboth": 0x2194,
    "arrowupdn": 0x2195, "arrowdblleft": 0x21D0, "arrowdblup": 0x21D1, "arrowdblright": 0x21D2,
    "arrowdbldown": 0x21D3, "arrowdblboth": 0x21D4, "carriagereturn": 0x21B5, "universal": 0x2200,
    "existential": 0x2203, "emptyset": 0x2205, "gradient": 0x2207, "element": 0x2208,
    "notelement": 0x2209, "suchthat": 0x220B, "asteriskmath": 0x2217, "proportional": 0x221D,
    "angle": 0x2220, "logicaland": 0x2227, "logicalor": 0x2228, "intersection": 0x2229,
    "union": 0x222A, "therefore": 0x2234, "similar": 0x223C, "congruent": 0x2245,
    "equivalence": 0x2261, "propersubset": 0x2282, "propersuperset": 0x2283, "notsubset": 0x2284,
    "reflexsubset": 0x2286, "reflexsuperset": 0x2287, "circleplus": 0x2295,
    "circlemultiply": 0x2297, "perpendicular": 0x22A5, "dotmath": 0x22C5, "aleph": 0x2135,
    "Ifraktur": 0x2111, "Rfraktur": 0x211C, "weierstrass": 0x2118, "spade": 0x2660,
    "club": 0x2663, "heart": 0x2665, "diamond": 0x2666, "filledbox": 0x25A0, "H22073": 0x25A1,
    "triagup": 0x25B2, "triagdn": 0x25BC, "circle": 0x25CB, "H18533": 0x25CF, "checkmark": 0x2713,
    "angleleft": 0x2329, "angleright": 0x232A, "theta1": 0x3D1, "Upsilon1": 0x3D2, "phi1": 0x3D5,
    "omega1": 0x3D6, "sigma1": 0x3C2, "dotlessj": 0x237,
}
for letra in range(26):
    NOMBRES[chr(65 + letra)] = 65 + letra
    NOMBRES[chr(97 + letra)] = 97 + letra

# Letras con acento: el nombre es la letra base seguida del acento.
ACENTOS = {0x300: "grave", 0x301: "acute", 0x302: "circumflex", 0x303: "tilde", 0x304: "macron",
           0x306: "breve", 0x307: "dotaccent", 0x308: "dieresis", 0x30A: "ring",
           0x30B: "hungarumlaut", 0x30C: "caron", 0x327: "cedilla", 0x328: "ogonek"}
for codigo in [*range(0xC0, 0x180), *range(0x1CD, 0x1DD), *range(0x1E6, 0x1F0), 0x218, 0x219,
               0x21A, 0x21B, *range(0x1E80, 0x1E86), 0x1EF2, 0x1EF3]:
    partes = unicodedata.normalize("NFD", chr(codigo))
    if len(partes) == 2 and ord(partes[1]) in ACENTOS and partes[0].isascii():
        NOMBRES.setdefault(partes[0] + ACENTOS[ord(partes[1])], codigo)
for nombre, codigo in {"Gcommaaccent": 0x122, "gcommaaccent": 0x123, "Kcommaaccent": 0x136,
                       "kcommaaccent": 0x137, "Lcommaaccent": 0x13B, "lcommaaccent": 0x13C,
                       "Ncommaaccent": 0x145, "ncommaaccent": 0x146, "Rcommaaccent": 0x156,
                       "rcommaaccent": 0x157, "Tcommaaccent": 0x162, "tcommaaccent": 0x163,
                       "Scommaaccent": 0x218, "scommaaccent": 0x219, "Idotaccent": 0x130}.items():
    NOMBRES[nombre] = codigo

GRIEGO = ("Alpha Beta Gamma Delta Epsilon Zeta Eta Theta Iota Kappa Lambda Mu Nu Xi Omicron Pi Rho "
          "- Sigma Tau Upsilon Phi Chi Psi Omega").split()
for lugar, nombre in enumerate(GRIEGO):
    if nombre != "-":
        NOMBRES.setdefault(nombre, 0x391 + lugar)
        NOMBRES.setdefault(nombre.lower(), 0x3B1 + lugar)
for lugar in range(32):
    NOMBRES[f"afii{10017 + lugar + (lugar > 5)}"] = 0x410 + lugar
    NOMBRES[f"afii{10065 + lugar + (lugar > 5)}"] = 0x430 + lugar
NOMBRES["afii10023"], NOMBRES["afii10071"], NOMBRES["afii61352"] = 0x401, 0x451, 0x2116

POR_CODIGO = {}
for nombre, codigo in NOMBRES.items():
    POR_CODIGO.setdefault(codigo, nombre)

ESTANDAR = [""] * 256
for desde, hasta, sid in ((32, 126, 1), (161, 175, 96), (177, 180, 111), (182, 189, 115),
                          (191, 191, 123), (193, 200, 124), (202, 203, 132), (205, 208, 134),
                          (225, 225, 138), (227, 227, 139), (232, 235, 140), (241, 241, 144),
                          (245, 245, 145), (248, 251, 146)):
    for codigo in range(desde, hasta + 1):
        ESTANDAR[codigo] = CFF[sid + codigo - desde]


def desde_codec(codec, cambios):
    tabla = [""] * 256
    for codigo in range(32, 256):
        letra = bytes([codigo]).decode(codec, "ignore")
        tabla[codigo] = POR_CODIGO.get(ord(letra), "") if letra else ""
    tabla[127] = ""
    for codigo, nombre in cambios.items():
        tabla[codigo] = nombre
    return tabla


WIN = desde_codec("cp1252", {0xA0: "space", 0xAD: "hyphen"})
for codigo in range(127, 160):
    WIN[codigo] = WIN[codigo] or "bullet"
MAC = desde_codec("mac_roman", {0xCA: "space", 0xDB: "currency"})

SIMBOLO = {32: 0x20, 33: 0x21, 34: 0x2200, 35: 0x23, 36: 0x2203, 37: 0x25, 38: 0x26, 39: 0x220B,
           40: 0x28, 41: 0x29, 42: 0x2217, 43: 0x2B, 44: 0x2C, 45: 0x2212, 46: 0x2E, 47: 0x2F,
           64: 0x2245, 91: 0x5B, 92: 0x2234, 93: 0x5D, 94: 0x22A5, 95: 0x5F, 96: 0x203E,
           123: 0x7B, 124: 0x7C, 125: 0x7D, 126: 0x223C}
SIMBOLO.update({codigo: codigo for codigo in range(48, 64)})
for desde, letras in ((65, "ΑΒΧΔΕΦΓΗΙϑΚΛΜΝΟΠΘΡΣΤΥςΩΞΨΖ"), (97, "αβχδεφγηιϕκλμνοπθρστυϖωξψζ"),
                      (160, "€ϒ′≤⁄∞ƒ♣♦♥♠↔←↑→↓°±″≥×∝∂•÷≠≡≈…⏐⎯↵ℵℑℜ℘⊗⊕∅∩∪⊃⊇⊄⊂⊆∈∉∠∇®©™∏√⋅¬∧∨⇔⇐⇑⇒⇓"
                            "◊〈®©™∑⎛⎜⎝⎡⎢⎣⎧⎨⎩⎪"),
                      (241, "〉∫⌠⎮⌡⎞⎟⎠⎤⎥⎦⎫⎬⎭")):
    SIMBOLO.update({desde + lugar: ord(letra) for lugar, letra in enumerate(letras)})

DINGBATS = {32: 0x20}
DINGBATS.update({codigo: 0x2700 + codigo - 32 for codigo in range(33, 127)})
DINGBATS.update({0x25: 0x260E, 0x2A: 0x261B, 0x2B: 0x261E, 0x48: 0x2605, 0x6C: 0x25CF,
                 0x6E: 0x25A0, 0x73: 0x25B2, 0x74: 0x25BC, 0x75: 0x25C6, 0x77: 0x25D7})
DINGBATS.update({codigo: 0x2761 + codigo - 0xA1 for codigo in range(0xA1, 0xA8)})
DINGBATS.update({0xA8: 0x2663, 0xA9: 0x2666, 0xAA: 0x2665, 0xAB: 0x2660, 0xD5: 0x2192,
                 0xD6: 0x2194, 0xD7: 0x2195, 0xD4: 0x2794})
DINGBATS.update({codigo: 0x2460 + codigo - 0xAC for codigo in range(0xAC, 0xB6)})
DINGBATS.update({codigo: 0x2776 + codigo - 0xB6 for codigo in range(0xB6, 0xD4)})
DINGBATS.update({codigo: 0x2798 + codigo - 0xD8 for codigo in range(0xD8, 0xFF) if codigo != 0xF0})


def tabla(nombre, piezas, ancho, por_linea):
    """Una tabla de textos de ancho fijo como grupo de literales."""
    lineas = [f"01  {nombre}-texto."]
    for inicio in range(0, len(piezas), por_linea):
        trozo = "".join(pieza.ljust(ancho) for pieza in piezas[inicio:inicio + por_linea])
        lineas.append(f'    05 pic x({len(trozo)}) value')
        lineas.append(f'       "{trozo}".')
    return lineas


def main():
    orden = sorted(NOMBRES.items(), key=lambda par: par[0].encode())
    assert max(len(nombre) for nombre in [*NOMBRES, *CFF]) <= 20
    lineas = ["*> Generado por herramientas/generar_nombres.py. No editar a mano."]
    lineas += tabla("nombres", [f"{n:<20}{c:05d}" for n, c in orden], 25, 4)
    lineas += ["01  redefines nombres-texto.",
               f"    05 nombre-uni           occurs {len(orden)}.",
               "       10 nu-nombre         pic x(20).",
               "       10 nu-codigo         pic 9(5).",
               f"01  nu-total                binary-long value {len(orden)}."]
    lineas += tabla("cff-nombres", CFF, 20, 5)
    lineas += ["01  redefines cff-nombres-texto.",
               "    05 cff-nombre           pic x(20) occurs 391."]
    for nombre, codificacion in (("estandar", ESTANDAR), ("winansi", WIN), ("macroman", MAC)):
        lineas += tabla(nombre, codificacion, 20, 5)
        lineas += [f"01  redefines {nombre}-texto.",
                   f"    05 {nombre}-de".ljust(28) + "pic x(20) occurs 256."]
    for nombre, mapa in (("simbolo", SIMBOLO), ("dingbats", DINGBATS)):
        lineas += tabla(nombre, [f"{mapa.get(codigo, 0):05d}" for codigo in range(256)], 5, 20)
        lineas += [f"01  redefines {nombre}-texto.",
                   f"    05 {nombre}-de".ljust(28) + "pic 9(5) occurs 256."]
    destino = Path(__file__).resolve().parent.parent / "src" / "nombres.cpy"
    destino.write_text("\n".join(lineas) + "\n")
    print(f"{destino}: {len(orden)} nombres")


if __name__ == "__main__":
    main()

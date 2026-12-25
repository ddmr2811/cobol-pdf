# Qué hay aquí de otros

El código de `src/`, `pruebas/`, `herramientas/` y `terceros/gnucobol.sh` se escribió para este proyecto, con ayuda de IA. No contiene código de ningún motor PDF ni de bibliotecas de compresión, imagen, fuentes o cifrado. Se distribuye con la licencia GNU AGPL 3.0. Las piezas de la tabla conservan la suya.

| Qué | Para qué | Licencia | Dónde está |
|---|---|---|---|
| GnuCOBOL 3.2 | compilador (`cobc`) y su biblioteca `libcob`, que el lector usa al ejecutarse | GPL-3.0 o posterior el compilador, LGPL-3.0 o posterior la biblioteca | no se incluye; `terceros/gnucobol.sh` lo baja, cambia una línea de `cobc/cobc.h` para que en ARM de 64 bits genere el mismo código que en x86-64, y lo compila |
| GMP 6.3.0 | aritmética de `libcob` | LGPL-3.0 o posterior, o GPL-2.0 o posterior | no se incluye; lo baja el mismo guion |
| GNU M4 1.4.19 | compilar GMP | GPL-3.0 o posterior | solo se baja si el sistema no tiene `m4` |
| Liberation Sans, Serif y Mono | letras cuando el PDF no trae las suyas | SIL OFL 1.1 | `recursos/fuentes/liberation` |
| Nimbus Roman, D050000L y Standard Symbols PS, de URW | Times, Zapf Dingbats y Symbol cuando el PDF no los trae | AGPL 3.0, con la excepción de URW para los documentos que las incluyen | `recursos/fuentes/urw` |
| DejaVu Sans | símbolos que faltan en Liberation | licencia de Bitstream Vera y DejaVu | `recursos/fuentes/dejavu` |
| Droid Sans Fallback | chino, japonés y coreano | Apache 2.0 | `recursos/fuentes/droid` |
| CMap de Adobe para GB1, CNS1, Japan1 y Korea1 | pasar códigos de letra a glifos y a Unicode | BSD de tres cláusulas | `recursos/cmap/cMap`, sin cambios; `recursos/cmap/unicode` se genera a partir de ellos con `herramientas/generar_unicode.py` |

Los textos de las licencias de `recursos` están en `recursos/licencias`.

La tabla que relaciona las letras de Calibri con Unicode (`orden-calibri-texto`, en `src/texto-datos.cpy`) coincide con la de [pdf.js](https://github.com/mozilla/pdf.js), de Mozilla, con licencia Apache 2.0. Es el único dato que viene de otro lector de PDF, además de los colores de tinta que se explican más abajo.

Los nombres de letras, los códigos de fax, las tablas de JBIG2, JPEG 2000 y cifrado y los datos parecidos salen de las normas públicas de cada formato.

La tabla para pasar CMYK a RGB (`src/tintas-datos.cpy`, 6.561 colores) se midió en la salida de MuPDF con `herramientas/tintas.py`. No se copió su código.

En macOS, el lector abre las fuentes que ya trae el sistema cuando el PDF pide una por su nombre. No se copian ni se distribuyen.

PyMuPDF (AGPL-3.0) y NumPy solo se usan en las pruebas, para comparar. El lector no los necesita.

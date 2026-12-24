*> ================================================================= Fax
*> Lo que comparten quien pide una imagen de fax y el subprograma fax.
01  fax-datos.
*> Menor que 0, grupo 4. 0, grupo 3 de una dimension. Mayor, de dos.
    05 fx-k                 binary-long.
    05 fx-columnas          binary-long.
    05 fx-filas             binary-long.
*> 1 si el negro sale como 1. 1 si cada fila empieza en un octeto.
    05 fx-negro-uno         binary-long.
    05 fx-alinear           binary-long.
    05 fx-filas-hechas      binary-long.
    05 fx-ini               binary-double.
    05 fx-fin               binary-double.
    05 fx-sal               binary-double.
*> Primer octeto sin leer.
    05 fx-sigue             binary-double.

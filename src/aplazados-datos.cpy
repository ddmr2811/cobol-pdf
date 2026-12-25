*> ================================================ Rellenos aplazados
*> Recorte, relleno que lo tapa, otro recorte dentro, otro relleno... El color
*> se queda pendiente y cada recorte solo pinta lo que deja fuera.
78  apl-desde               value 2.
78  apl-tope                value 16777216.
01  apl-activa              binary-long value 0.
*> Parejas seguidas de recorte y relleno entero, y si falta el relleno.
01  apl-racha               binary-long value 0.
01  apl-recortado           binary-long value 0.
01  apl-por-franjas         binary-long value 0.
01  apl-llamada             binary-long value 0.
01  apl-tapa                binary-long.
*> Nivel de q en el que se hizo la mascara.
01  apl-nivel               binary-long value 0.
01  apl-bytes               binary-double value 0.
01  apl-y0                  binary-long.
01  apl-y1                  binary-long.
01  apl-x0                  binary-long.
01  apl-x1                  binary-long.
01  apl-turno               binary-long value 0.
01  apl-filas.
    05 apl-fila             occurs 4100.
       10 apl-ini           binary-long.
       10 apl-fin           binary-long.
       10 apl-visto         binary-long value 0.
01  apl-celda               binary-long.
01  apl-hasta               binary-long.
01  apl-base                binary-double.
01  apl-base-p redefines apl-base               usage pointer.
01  apl-mk                  binary-double.
01  apl-mk-p redefines apl-mk                   usage pointer.
01  apl-queda               binary-long.
01  apl-era                 binary-long.
*> Rojo, verde y azul en 16 bits cada uno: los pesos de un pixel suman 255.
01  apl-color               binary-double.
01  apl-color-p redefines apl-color             usage pointer.
01  redefines apl-color.
    05 apl-canal            binary-short unsigned occurs 4.
01  apl-valor               binary-double.
01  apl-valor-p redefines apl-valor             usage pointer.
01  redefines apl-valor.
    05 apl-parte            binary-short unsigned occurs 4.
01  apl-num                 binary-long.
01  apl-puntero             usage pointer value null.
01  apl-sumas               based.
    05 apl-suma             binary-double occurs 16777216.

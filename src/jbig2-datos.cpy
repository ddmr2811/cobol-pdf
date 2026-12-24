*> =============================================================== JBIG2
*> Lo que comparten quien pide una imagen JBIG2 y el subprograma jbig2.
01  jbig2-datos.
*> Segmentos comunes (JBIG2Globals): jbg-comun-fin es 0 si no hay.
    05 jbg-comun-ini         binary-double.
    05 jbg-comun-fin         binary-double.
    05 jbg-ini               binary-double.
    05 jbg-fin               binary-double.
    05 jbg-w                 binary-long.
    05 jbg-h                 binary-long.
*> Salida de un bit por pixel, 1 en blanco. Se trabaja hasta jbg-tope.
    05 jbg-sal               binary-double.
    05 jbg-tope              binary-double.
*> 0 bien, 1 datos danados o no admitidos.
    05 jbg-estado            binary-long.
    05 jbg-detalle           pic x(80).

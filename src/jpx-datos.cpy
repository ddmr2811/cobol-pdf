*> =========================================================== JPEG 2000
*> Lo que comparten quien pide una imagen JPEG 2000 y el subprograma jpx.
01  jpx-datos.
    05 jx-ini               binary-double.
    05 jx-fin               binary-double.
    05 jx-sal               binary-double.
    05 jx-tope              binary-double.
*> Tamano al que se va a dibujar: sobran las resoluciones mayores.
    05 jx-quiere-w          binary-long.
    05 jx-quiere-h          binary-long.
*> 1 si se quieren los valores sin escalar a 8 bits ni aplicar la paleta.
    05 jx-crudo             binary-long.
    05 jx-w                 binary-long.
    05 jx-h                 binary-long.
*> Canales de color, y uno mas si hay transparencia.
    05 jx-nc                binary-long.
    05 jx-hay-alfa          binary-long.
*> Espacio de color del fichero: 16 RGB, 17 gris, 18 YCC, 0 otro.
    05 jx-color             binary-long.
    05 jx-canal             occurs 17.
       10 jx-canal-ini      binary-double.
       10 jx-canal-w        binary-long.
       10 jx-canal-h        binary-long.
    05 jx-sigue             binary-double.
*> 0 bien, 1 a medias, 2 sin imagen.
    05 jx-estado            binary-long.
    05 jx-detalle           pic x(80).

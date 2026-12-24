*> ===================================================== Letras diminutas
*> Milmillonesimas de pixel que mide el cuerpo, y de pixel por unidad.
01  dim-tope                binary-double value 250000000.
01  dim-suelo               binary-double value -250000000.
01  dim-tope-tm             binary-double value 1000000000000.
01  dim-suelo-tm            binary-double value -1000000000000.
01  dim-vale                binary-long.
01  dim-i                   binary-long.
01  dim-j                   binary-long.
01  dim-ori-x               binary-double.
01  dim-ori-y               binary-double.
01  dim-kx                  binary-double.
01  dim-kx-p redefines dim-kx  usage pointer.
01  dim-ky                  binary-double.
01  dim-ky-p redefines dim-ky  usage pointer.
01  dim-suma                binary-double.
01  dim-suma-p redefines dim-suma  usage pointer.
01  dim-a                   binary-double.
01  dim-a-p redefines dim-a  usage pointer.
01  dim-b                   binary-double.
01  dim-b-p redefines dim-b  usage pointer.
01  dim-c                   binary-double.
01  dim-c-p redefines dim-c  usage pointer.
01  dim-d                   binary-double.
01  dim-d-p redefines dim-d  usage pointer.
01  dim-menor               binary-long.
01  dim-mayor               binary-long.
01  cj-puntos.
    05 cj-punto             occurs 5.
       10 cj-x              binary-long.
       10 cj-y              binary-long.
01  tnt-area                binary-double.
01  tnt-x                   binary-double.
01  tnt-y                   binary-double.
01  tnt-ini-x               binary-double.
01  tnt-ini-y               binary-double.
01  tnt-bx                  binary-double.
01  tnt-by                  binary-double.
01  tnt-px                  binary-double.
01  tnt-py                  binary-double.
01  tnt-x0                  binary-double.
01  tnt-y0                  binary-double.
01  tnt-x1                  binary-double.
01  tnt-y1                  binary-double.
01  tnt-ancho               binary-double.

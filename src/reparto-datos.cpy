*> ============================================== Reparto entre nucleos
*> Una pagina larga se divide en procesos. Cada uno sigue el dibujo entero,
*> pero solo pinta sus filas y las deja en memoria compartida.
78  max-partes              value 64.
01  partes-n                binary-long value 1.
01  parte                   binary-long value 0.
01  reparto-hecho           binary-long value 0.
*> Nanosegundos de dibujo en un solo proceso antes de dividirlo.
01  reparto-espera          binary-double value 250000000.
01  reparto-faltan          binary-long value 1.
*> Nucleos que se usan; 0 es preguntar al sistema.
01  nucleos                 binary-double value 0.
01  parte-i                 binary-long.
*> Desde estos pixeles, la hoja esta en memoria compartida y se divide antes
*> de empezar, sin esperar a ver si tarda.
01  hoja-minima             binary-double value 4000000.
78  max-pronto              value 6.
01  hoja-comun              binary-long value 0.
01  hijos-tabla.
    05 hijo                 binary-long occurs 64.
01  compartido-puntero      usage pointer value null.
01  compartido-direccion redefines compartido-puntero binary-double.
01  compartido-largo        binary-double.
01  compartido              based.
    05 compartido-texto     pic x(50331648).
*> filas-mias(fila + 1) es 1 si la fila es de este proceso.
01  filas-tabla.
    05 fila-mia             binary-long occurs 4100.
01  filas-fondo             binary-long value 0.
01  filas-guarda            pic x(16400).
01  esta-fila-mia           binary-long.
01  otra-fila-mia           binary-long.
01  revuelta                binary-long.

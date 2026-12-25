*> ========================================================= Transparencia
*> Cada grupo se dibuja en una capa: colores ya multiplicados por su opacidad
*> y, aparte, la opacidad ("tapa"). Sin capas se pinta directamente la hoja.
01  tapa                    based.
    05 tp-texto             pic x(16777216).
    05 redefines tp-texto.
       10 tp                binary-char unsigned occurs 16777216.
01  hecha-lienzo            based.
    05 hz                   binary-char unsigned occurs 50331648.
01  hecha-tapa              based.
    05 ht-texto             pic x(16777216).
    05 redefines ht-texto.
       10 ha                binary-char unsigned occurs 16777216.
*> Que parte de cada pixel ocupa el grupo, sea cual sea su opacidad. Solo
*> hace falta dentro de un grupo calado.
01  formas                  based.
    05 fp-texto             pic x(16777216).
    05 redefines fp-texto.
       10 fo-px             binary-char unsigned occurs 16777216.
*> Lo que habia debajo al empezar la capa actual, si no es aislada.
01  base-lienzo             based.
    05 bz                   binary-char unsigned occurs 50331648.
01  base-tapa               based.
    05 ba-tapa              binary-char unsigned occurs 16777216.
01  hoja-puntero            usage pointer value null.
01  hoja-bytes              binary-double value 0.
01  mascaras-puntero        usage pointer value null.
01  tablas-pedidas          binary-long value 0.
01  capa-n                  binary-long value 0.
01  capas.
    05 capa                 occurs 40.
       10 capa-color        usage pointer.
       10 capa-tapa         usage pointer.
       10 capa-base-color   usage pointer.
       10 capa-base-tapa    usage pointer.
       10 capa-propia-c     usage pointer.
       10 capa-propia-t     usage pointer.
       10 capa-forma        usage pointer.
       10 capa-con-forma    binary-long.
       10 capa-aislada      binary-long.
       10 capa-calada       binary-long.
       10 capa-base-hecha   binary-long.
       10 capa-alfa         binary-long.
       10 capa-mezcla       binary-long.
       10 capa-mascara      binary-long.
       10 capa-suave        binary-long.
       10 capa-x0           binary-long.
       10 capa-y0           binary-long.
       10 capa-x1           binary-long.
       10 capa-y1           binary-long.
01  nueva-aislada           binary-long.
01  nueva-calada            binary-long.
01  capa-abierta            binary-long.
01  sin-capa                binary-long value 0.
01  calada-ya               binary-long value 0.
01  aislada-ya              binary-long value 0.
01  forma-ya                binary-long value 0.
01  capa-i                  binary-long.
01  tapa-px                 binary-long.
01  suave-px                binary-long.
01  forma                   binary-long.
01  opaca                   binary-long.
01  opaca-ini               binary-long.
01  seis-de                 pic x(3) based.
01  seis-a                  pic x(3) based.
01  fondo-pixel.
    05 fon-c                binary-long occurs 3.
01  fon-a                   binary-long.
01  resultado-pixel.
    05 res-c                binary-long occurs 3.
01  origen-pixel.
    05 ori-c                binary-long occurs 3.
01  mez-s                   binary-long.
01  mez-b                   binary-long.
01  mez-r                   binary-double.
01  mez-r-p redefines mez-r                 usage pointer.
01  mez-d                   binary-double.
01  mez-d-p redefines mez-d                 usage pointer.
01  mez-min                 binary-long.
01  mez-max                 binary-long.
01  mez-luz-64 binary-double value 0.
01  mez-luz-p redefines mez-luz-64 usage pointer.
01  mez-luz redefines mez-luz-64 binary-long.
01  mez-sat                 binary-long.
*> Mascaras suaves, que pueden ir unas dentro de otras.
01  suave-n                 binary-long value 0.
01  suaves.
    05 suave-uno            occurs 40.
       10 sua-alfa          binary-long.
       10 sua-fondo         binary-long.
       10 sua-funcion       binary-long.
01  suave-pos               binary-double.
01  suave-tabla.
    05 sua-valor            binary-char unsigned occurs 256.

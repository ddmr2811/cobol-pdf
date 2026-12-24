*> ================================================= Motivos y degradados
01  patron-pos              binary-double.
01  patron-tipo             binary-long.
01  medio-de-31             binary-double value 1073741824.
01  medio                   pic s9v9 comp-3 value 0.5.
*> El degradado actual. Se guardan varios ya leidos: suelen repetirse.
01  degradado.
    05 deg-pos              binary-double.
    05 deg-tipo             binary-long.
    05 deg-espacio          binary-long.
    05 deg-coordenadas.
       10 deg-coord         binary-double occurs 6.
    05 deg-desde            binary-double.
    05 deg-hasta            binary-double.
    05 deg-antes            binary-long.
    05 deg-despues          binary-long.
    05 deg-funcion          binary-long.
    05 deg-bien             binary-long.
    05 deg-hay-fondo        binary-long.
    05 deg-fondo            pic x(4).
    05 deg-hay-caja         binary-long.
    05 deg-caja.
       10 deg-caja-num      binary-double occurs 4.
    05 deg-tabla.
       10 deg-color         pic x(4) occurs 256.
01  deg-guardados.
    05 deg-n                binary-long value 0.
    05 deg-sig              binary-long value 0.
    05 deg-uno              occurs 64.
       10 deg-uno-pos       binary-double.
       10 filler            pic x(1192).
01  deg-es-patron           binary-long value 0.
01  deg-i                   binary-double.
01  deg-i-p redefines deg-i                 usage pointer.
01  deg-num                 binary-long.
01  deg-cuatro              pic x(4).
01  redefines deg-cuatro.
    05 deg-oct              pic x occurs 4.
01  deg-det                 pic s9(36) comp-3.
01  deg-largo2              pic s9(36) comp-3.
01  deg-dx-real             pic s9(8)v9(18) comp-3.
01  deg-dy-real             pic s9(8)v9(18) comp-3.
01  deg-0-real              pic s9(8)v9(18) comp-3.
01  deg-t                   binary-double.
01  deg-dt                  binary-double.
*> Limites de /BBox en pixeles.
01  deg-x0                  binary-long.
01  deg-y0                  binary-long.
01  deg-x1                  binary-long.
01  deg-y1                  binary-long.
01  radial.
    05 rad-xa               pic s9(9)v9(12) comp-3.
    05 rad-ya               pic s9(9)v9(12) comp-3.
    05 rad-ra               pic s9(9)v9(12) comp-3.
    05 rad-dx               pic s9(9)v9(12) comp-3.
    05 rad-dy               pic s9(9)v9(12) comp-3.
    05 rad-dr               pic s9(9)v9(12) comp-3.
    05 rad-px               pic s9(9)v9(12) comp-3.
    05 rad-py               pic s9(9)v9(12) comp-3.
    05 rad-x                pic s9(9)v9(12) comp-3.
    05 rad-y                pic s9(9)v9(12) comp-3.
    05 rad-a                pic s9(18)v9(12) comp-3.
    05 rad-b                pic s9(18)v9(12) comp-3.
    05 rad-c                pic s9(18)v9(12) comp-3.
    05 rad-disc             pic s9(24)v9(12) comp-3.
    05 rad-raiz             pic s9(18)v9(12) comp-3.
    05 rad-t                pic s9(18)v9(12) comp-3.
    05 rad-largo            pic s9(9)v9(12) comp-3.
*> Lo mismo con enteros, en unidades de 2 ** 20 por longitud del eje.
01  circ-rapido             binary-long.
01  circ-datos.
    05 circ-a               binary-double.
    05 circ-r               binary-double.
    05 circ-dx              binary-double.
    05 circ-dy              binary-double.
    05 circ-dr              binary-double.
    05 circ-px              binary-double.
    05 circ-py              binary-double.
    05 circ-ix              binary-double.
    05 circ-iy              binary-double.
01  circ-x                  binary-double.
01  circ-x-p redefines circ-x               usage pointer.
01  circ-y                  binary-double.
01  circ-y-p redefines circ-y               usage pointer.
01  circ-b                  binary-double.
01  circ-b-p redefines circ-b               usage pointer.
01  circ-c                  binary-double.
01  circ-c-p redefines circ-c               usage pointer.
01  circ-t                  binary-double.
01  circ-t-p redefines circ-t               usage pointer.
01  circ-radio              binary-double.
01  circ-radio-p redefines circ-radio       usage pointer.

*> Mallas: los degradados 1, 4, 5, 6 y 7 se dibujan antes en un lienzo
*> aparte de cuatro octetos por pixel, el ultimo distinto de cero si hay color.
01  malla                   based.
    05 malla-texto          pic x(67108864).
01  malla-puntero           usage pointer value null.
01  malla-cuatro            pic x(4) based.
01  malla-hecha.
    05 mh-pos               binary-double value -1.
    05 mh-matriz            pic x(48).
    05 mh-x0                binary-long.
    05 mh-y0                binary-long.
    05 mh-x1                binary-long.
    05 mh-y1                binary-long.
01  malla-nueva             pic x(56).
01  malla-canales           binary-long.
01  malla-bits-xy           binary-long.
01  malla-bits-color        binary-long.
01  malla-bits-marca        binary-long.
01  malla-nc                binary-long.
01  malla-por-fila          binary-long.
01  malla-decode.
    05 malla-dec            binary-double occurs 64.
*> Origen y ejes en pantalla, en 256 avos de pixel.
01  malla-ejes.
    05 malla-ox             binary-double.
    05 malla-oy             binary-double.
    05 malla-xx             binary-double.
    05 malla-xy             binary-double.
    05 malla-yx             binary-double.
    05 malla-yy             binary-double.
01  fun-det                 pic s9(38) comp-3.
01  fun-x                   binary-double.
01  fun-y                   binary-double.
01  fun-x-col               binary-double.
01  fun-y-col               binary-double.
01  fun-lado                binary-double.
01  fun-col-ini             binary-long.
01  fun-col-fin             binary-long.
01  fun-fila-ini            binary-long.
01  fun-fila-fin            binary-long.
01  fun-lugar               binary-long.
01  fun-color               binary-long.
01  redefines fun-color.
    05 fun-octeto           pic x.
    05 filler               pic x(3).
01  bit-p                   binary-double.
01  bit-fin                 binary-double.
01  bit-acum                binary-double.
01  bit-acum-p redefines bit-acum           usage pointer.
01  bit-hay                 binary-long.
01  bit-pide                binary-long.
01  bit-valor               binary-double.
01  bit-valor-p redefines bit-valor         usage pointer.
01  bit-u                   binary-double.
01  bit-u-p redefines bit-u                 usage pointer.
01  bit-v                   binary-double.
01  bit-v-p redefines bit-v                 usage pointer.
01  marca                   binary-long.
01  vertice.
    05 ver-x                binary-double.
    05 ver-y                binary-double.
    05 ver-c                binary-double occurs 3.
01  redefines vertice.
    05 ver-x-p              usage pointer.
    05 ver-y-p              usage pointer.
    05 ver-c-p              usage pointer occurs 3.
01  triangulo.
    05 tri                  pic x(40) occurs 3.
01  redefines triangulo.
    05 filler               occurs 3.
       10 tri-x             binary-double.
       10 tri-y             binary-double.
       10 tri-c             binary-double occurs 3.
01  tri-suelto              pic x(40).
01  tri-guarda              pic x(120).
01  tri-canal               binary-long.
01  tri-fila                binary-double.
01  tri-fila-p redefines tri-fila           usage pointer.
01  tri-ultima              binary-double.
01  tri-ultima-p redefines tri-ultima       usage pointer.
01  tri-centro              binary-double.
01  tri-xa                  binary-double.
01  tri-xa-p redefines tri-xa               usage pointer.
01  tri-xb                  binary-double.
01  tri-xb-p redefines tri-xb               usage pointer.
01  tri-col                 binary-double.
01  tri-col-p redefines tri-col             usage pointer.
01  tri-fin                 binary-double.
01  tri-fin-p redefines tri-fin             usage pointer.
01  tri-lados.
    05 tri-ca               binary-double occurs 3.
    05 tri-cb               binary-double occurs 3.
    05 tri-paso             binary-double occurs 3.
    05 tri-va               binary-double occurs 3.
01  redefines tri-lados.
    05 tri-ca-p             usage pointer occurs 3.
    05 tri-cb-p             usage pointer occurs 3.
    05 tri-paso-p           usage pointer occurs 3.
    05 tri-va-p             usage pointer occurs 3.
01  redefines tri-lados.
    05 filler               pic x(72).
    05 filler               occurs 3.
       10 filler            pic xx.
       10 tri-va-oct        pic x.
       10 filler            pic x(5).
01  redefines tri-lados.
    05 filler               pic x(74).
    05 tri-indice           binary-char unsigned.
    05 filler               pic x(21).
01  tri-num                 binary-long.
01  tri-lugar               binary-double.
01  tri-lugar-p redefines tri-lugar         usage pointer.
01  fila-vertices.
    05 fila-ver             pic x(40) occurs 10000.
01  fila-n                  binary-long.
01  fila-otra               binary-long.
01  fila-esta               binary-long.
*> Parches: 16 puntos de control pt(columna fila) y cuatro colores.
01  parche.
    05 filler               occurs 4.
       10 filler            occurs 4.
          15 pt-x           binary-double.
          15 pt-y           binary-double.
01  parche-previo           pic x(256).
01  redefines parche-previo.
    05 filler               occurs 4.
       10 filler            occurs 4.
          15 pp-x           binary-double.
          15 pp-y           binary-double.
01  parche-colores.
    05 filler               occurs 4.
       10 pt-c              binary-double occurs 3.
01  parche-colores-antes.
    05 filler               occurs 4.
       10 pp-c              binary-double occurs 3.
01  par-i                   binary-long.
01  par-j                   binary-long.
01  par-k                   binary-long.
01  par-n                   binary-long.
01  par-desde               binary-long.
01  par-pasos               binary-long.
01  par-pesos.
    05 filler               occurs 41.
       10 par-peso          binary-double occurs 4.
01  par-tira.
    05 par-tx               binary-double occurs 4.
    05 par-ty               binary-double occurs 4.
01  redefines par-tira.
    05 par-tx-p             usage pointer occurs 4.
    05 par-ty-p             usage pointer occurs 4.
01  par-num                 binary-double.
01  par-num-p redefines par-num             usage pointer.
*> Orden de los puntos en el fichero: columna y fila de cada uno.
01  orden-texto             pic x(32)
        value "11121314243444434241312122233332".
01  redefines orden-texto.
    05 filler               occurs 16.
       10 orden-i           pic 9.
       10 orden-j           pic 9.

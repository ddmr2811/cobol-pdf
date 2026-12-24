*> ================================================ Motivos como tela
*> Una celda de un motivo girado, dibujada derecha y a mas resolucion en
*> tela-lado x tela-lado puntos. Cada punto guarda ya la media de lo que ve un
*> pixel centrado en el, asi que las celdas se tocan sin dejar juntas.
78  max-telas               value 64.
78  tela-mayor              value 512.
01  telas-n                 binary-long value 0.
01  tela-tabla.
    05 tela                 occurs 64.
       10 tela-pat          binary-long.
       10 tela-lado         binary-long.
       10 tela-escala       binary-long.
       10 tela-lista        binary-long.
       10 tela-base         binary-double occurs 4.
       10 tela-puntero      usage pointer.
01  tela-i                  binary-long value 0.
01  tela-hay                binary-long value 0.
*> Puntos por pixel de la hoja en la tela que se esta dibujando, o 0.
01  tela-grano              binary-long value 0.
01  tela-nivel              binary-long value 0.
01  tela-pila.
    05 tela-guarda          occurs 32.
       10 tg-tela           binary-long.
       10 tg-grano          binary-long.
       10 tg-regla          binary-long.
       10 tg-pendiente      binary-long.
01  tela-m                  binary-long.
01  tela-mm                 binary-long.
01  tela-largo              pic s9(9)v9(9) comp-3.
01  tela-largo-y            pic s9(9)v9(9) comp-3.
01  tela-pide               pic s9(9)v9(9) comp-3.
01  tela-minimo             pic s9(9)v9(9) comp-3.
01  tela-cabe               binary-long.
01  tela-matriz.
    05 te-m                 pic s9(9)v9(15) comp-3 occurs 6.
01  tela-det                pic s9(15)v9(18) comp-3.
01  tela-ux                 binary-double.
01  tela-uy                 binary-double.
01  tela-vx                 binary-double.
01  tela-vy                 binary-double.
01  tela-u0                 binary-double.
01  tela-v0                 binary-double.
01  tela-u                  binary-double.
01  tela-u-p redefines tela-u                   usage pointer.
01  tela-v                  binary-double.
01  tela-v-p redefines tela-v                   usage pointer.
01  tela-uu                 binary-double.
01  tela-uu-p redefines tela-uu                 usage pointer.
01  tela-vv                 binary-double.
01  tela-vv-p redefines tela-vv                 usage pointer.
01  tela-vuelta             binary-double.
01  tela-unidades           binary-long.
01  tela-lejos              binary-double.
01  tela-k                  binary-long.
01  tela-kn                 binary-long.
01  tela-fila               binary-long.
01  tela-col                binary-long.
01  tela-de                 binary-double.
01  tela-de-p redefines tela-de                 usage pointer.
01  tela-a                  binary-long.
01  tela-div                binary-long.
01  tela-total              binary-double.
01  tela-paso-tabla.
    05 tela-paso            occurs 16.
       10 tela-pu           binary-double.
       10 tela-pv           binary-double.
01  tela-media-puntero      usage pointer value null.
01  tela-medias             based.
    05 tela-medio           binary-double occurs 262144.
*> Rojo, verde, azul y opacidad por 4 en 16 bits: con cuatro pesos que suman 64
*> la media queda en el octeto alto de cada parte.
01  tela-puntos             based.
    05 tela-punto           binary-double occurs 262144.
01  tela-ocho               binary-double.
01  tela-ocho-p redefines tela-ocho             usage pointer.
01  redefines tela-ocho.
    05 tela-oct             pic x occurs 8.
01  redefines tela-ocho.
    05 tela-num             binary-char unsigned occurs 8.
01  redefines tela-ocho.
    05 tela-suma            binary-short unsigned occurs 4.
01  tela-suma-k             binary-long.
01  tela-suma-4             binary-long.
01  tela-m64                binary-double.
01  tela-ultima             binary-double.
01  tela-i1-64              binary-double value 0.
01  tela-i1-p redefines tela-i1-64              usage pointer.
01  tela-i1 redefines tela-i1-64                binary-long.
01  tela-t1                 binary-double.
01  tela-i2-64              binary-double value 0.
01  tela-i2-p redefines tela-i2-64              usage pointer.
01  tela-i2 redefines tela-i2-64                binary-long.
01  tela-t2                 binary-double.
01  tela-i3-64              binary-double value 0.
01  tela-i3-p redefines tela-i3-64              usage pointer.
01  tela-i3 redefines tela-i3-64                binary-long.
01  tela-t3                 binary-double.
01  tela-i4-64              binary-double value 0.
01  tela-i4-p redefines tela-i4-64              usage pointer.
01  tela-i4 redefines tela-i4-64                binary-long.
01  tela-t4                 binary-double.
01  tela-redondeo           binary-double value 36029346783166592.
01  tela-ai                 binary-double.
01  tela-ai-p redefines tela-ai                 usage pointer.
01  tela-aj                 binary-double.
01  tela-aj-p redefines tela-aj                 usage pointer.
01  tela-bi                 binary-double.
01  tela-bi-p redefines tela-bi                 usage pointer.
01  tela-bj                 binary-double.
01  tela-bj-p redefines tela-bj                 usage pointer.
01  tela-pa                 binary-double.
01  tela-pa-p redefines tela-pa                 usage pointer.
01  tela-pb                 binary-double.
01  tela-pb-p redefines tela-pb                 usage pointer.

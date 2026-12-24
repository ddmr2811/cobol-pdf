*> ==================================================== Grupos que se repiten
*> Un grupo aislado sale siempre igual, asi que si se pide muchas veces en
*> pequeno se dibuja una vez en una losa cuadrada, con sus reducciones a la
*> mitad, y las demas copias se toman de ahi.
*> Lado de la losa que se mira. En el repaso, el que haga falta entre dos.
01  losa-lado               binary-long value 128.
01  losa-menor              binary-long value 128.
01  losa-mayor              binary-long value 128.
78  max-losas               value 60.
01  losa-desde              binary-long value 64.
01  pedidos.
    05 ped-n                binary-long value 0.
    05 ped                  occurs 500.
       10 ped-dic           binary-double.
       10 ped-cuenta        binary-long.
       10 ped-x0            binary-double.
       10 ped-y0            binary-double.
       10 ped-w             binary-double.
       10 ped-h             binary-double.
01  ped-i                   binary-long value 0.
01  losas-n                 binary-long value 0.
01  losas-tabla.
    05 losa                 occurs 60.
       10 losa-dic          binary-double.
       10 losa-lista        binary-long.
       10 losa-tam          binary-long.
       10 losa-base         binary-long.
       10 losa-clave        pic x(412).
01  losa-i                  binary-long value 0.
01  losa-estado             pic x(412).
01  lla-losas.
    05 lla-losa             binary-long occurs 30.
    05 lla-pedido           binary-long occurs 30.
*> Cada punto lleva rojo, verde, azul y opacidad por 64 en 16 bits: la suma de
*> cuatro puntos deja la media en el octeto alto de cada parte.
01  losa-puntero            usage pointer value null.
01  losa-memoria            based.
    05 lt                   binary-double occurs 20971500.
    05 lt-partes redefines lt occurs 20971500.
       10 lt-c              binary-short unsigned occurs 4.
*> Lo que ya esta ocupado de losa-memoria.
01  losa-libre              binary-long value 0.
01  losa-ini                binary-long.
01  losa-de                 binary-long.
01  losa-a                  binary-long.
01  losa-m                  binary-long.
01  losa-x                  binary-long.
01  losa-y                  binary-long.
01  losa-suma               binary-long.
*> Lados del grupo en la pagina, en milmillonesimas de pixel.
01  los-ux                  binary-double.
01  los-uy                  binary-double.
01  los-vx                  binary-double.
01  los-vy                  binary-double.
01  los-ox                  binary-double.
01  los-oy                  binary-double.
01  los-largo               binary-double.
01  los-pide                binary-double.
01  los-det                 pic s9(36) comp-3.
*> Paso por la losa al avanzar un pixel, con 16 bits de fraccion.
01  los-dux                 binary-double.
01  los-dvx                 binary-double.
01  los-duy                 binary-double.
01  los-dvy                 binary-double.
01  los-u                   binary-double.
01  los-u-p redefines los-u usage pointer.
01  los-v                   binary-double.
01  los-v-p redefines los-v usage pointer.
01  los-tope                binary-double.
01  los-margen-u            binary-double.
01  los-margen-v            binary-double.
01  los-fuera-u             binary-double.
01  los-fuera-v             binary-double.
01  los-ini-u               binary-double.
01  los-ini-v               binary-double.
01  los-m                   binary-double.
01  los-puntos.
    05 los-pu               binary-double occurs 4.
    05 los-pv               binary-double occurs 4.
01  los-cu                  binary-double.
01  los-cv                  binary-double.
01  los-k                   binary-long.
01  los-i1-64               binary-double value 0.
01  los-i1-p redefines los-i1-64 usage pointer.
01  los-i1 redefines los-i1-64 binary-long.
01  los-i2-64               binary-double value 0.
01  los-i2-p redefines los-i2-64 usage pointer.
01  los-i2 redefines los-i2-64 binary-long.
01  los-i3-64               binary-double value 0.
01  los-i3-p redefines los-i3-64 usage pointer.
01  los-i3 redefines los-i3-64 binary-long.
01  los-i4-64               binary-double value 0.
01  los-i4-p redefines los-i4-64 usage pointer.
01  los-i4 redefines los-i4-64 binary-long.
01  los-suma                binary-double.
01  los-suma-p redefines los-suma usage pointer.
01  los-octetos redefines los-suma.
    05 los-oct              binary-char unsigned occurs 8.
*> 128 en cada una de las cuatro partes, para redondear.
01  los-redondeo            binary-double value 36029346783166592.

*> ================================= Descomprimir entre varios procesos
*> Cada uno busca un principio de bloque en su parte y descomprime desde ahi
*> sin saber lo que hay antes: lo que depende de ello queda apuntado y se
*> resuelve cuando el de delante dice cuales son sus ultimos 32768 octetos.
*> Octetos comprimidos desde los que merece la pena.
01  pl-minimo               binary-double value 4000000.
78  pl-ventana-largo        value 32768.
78  max-pl                  value 16.
01  pl-permitido            binary-long value 0.
01  pl-hecho                binary-long.
01  pl-usado                binary-long value 0.
01  pl-n                    binary-long.
01  pl-i                    binary-long.
01  pl-j                    binary-long.
01  pl-k                    binary-long.
01  pl-estado-inflar        binary-long.
01  pl-modo                 binary-long.
01  pl-intentos             binary-long.
01  pl-ent-ini              binary-double.
01  pl-ent-fin              binary-double.
01  pl-sal-ini              binary-double.
01  pl-sal-max              binary-double.
01  pl-sal-fin              binary-double.
01  pl-cuantos              binary-double.
01  pl-tipo-mapa            binary-long.
01  pl-total                binary-double.
01  pl-largo-comun          binary-double.
01  pl-largo-ancho          binary-double.
01  pl-parte                binary-double.
01  pl-cortes.
    05 pl-corte             binary-double occurs 17.
01  pl-corte-inflar.
    05 pl-octeto            binary-double.
    05 pl-meta              binary-double.
    05 pl-bit               binary-long.
01  pl-puntero              usage pointer.
01  pl-direccion redefines pl-puntero binary-double.
01  pl-ancho-puntero        usage pointer.
01  pl-ancho-direccion redefines pl-ancho-puntero binary-double.
*> Parte de la zona que pasa a ser compartida, desde pl-zona-ini.
01  pl-zona-ini             binary-double.
01  pl-zona-fin             binary-double.
01  pl-cola-ini             binary-double.
01  pl-cola-largo           binary-double.
01  pl-cola                 pic x(65536).
*> pl-estado: 1 sabe cuanto ocupa y como acaba, -1 no ha podido.
01  pl-comun                based.
    05 pl-tramo             occurs 16.
       10 pl-estado         binary-long.
       10 pl-ini-bit        binary-long.
       10 pl-ini-octeto     binary-double.
       10 pl-fin-octeto     binary-double.
       10 pl-largo          binary-double.
       10 pl-fin-bit        binary-long.
       10 filler            binary-long.
       10 pl-ventana        pic x(32768).
01  pl-ancho                based.
    05 pl-simbolo           binary-short unsigned occurs 268435456.
*> Lo que vale cada simbolo: el octeto, o lo que habia en la ventana.
01  pl-mapa                 pic x(65536).
01  redefines pl-mapa.
    05 pl-mapa-car          pic x occurs 65536.
01  redefines pl-mapa.
    05 filler               pic x(32768).
    05 pl-mapa-ventana      pic x(32768).
01  pl-salida               based.
    05 pl-salida-car        pic x occurs 268435456.
01  pl-numero               binary-long value 0.
01  redefines pl-numero.
    05 pl-octeto-uno        pic x.

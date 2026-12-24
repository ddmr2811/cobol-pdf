*> ================================================ Mosaicos muy pequenos
*> Si la celda de un motivo no llega a un pixel, se pinta su color medio. Cada
*> media se calcula una vez, dibujando un periodo del motivo en 16 x 16. Las que
*> mas pesan, con un punto por unidad si el paso es entero.
78  medio-basto             value 16.
78  medio-hondo             value 12.
01  medio-lado              binary-long value 16.
01  pat-n                   binary-long value 0.
01  pat-tabla.
    05 pat                  occurs 500.
       10 pat-pos           binary-double.
       10 pat-a             binary-double occurs 4.
       10 pat-paso-x        binary-double.
       10 pat-paso-y        binary-double.
       10 pat-tinta         binary-long.
*>        0 sin calcular, 1 a medias, 2 lista
       10 pat-estado        binary-long.
       10 pat-color         binary-long occurs 3.
       10 pat-alfa          binary-long.
       10 pat-enorme        binary-long.
       10 pat-e             binary-double.
       10 pat-f             binary-double.
01  pat-i                   binary-long value 1.
01  pat-este                binary-long.
01  mos-fino                binary-long.
*> 1 si el motivo esta girado y sus celdas dejarian ver el fondo en las juntas.
01  mos-juntas              binary-long.
*> Puntos por pixel de la hoja, cuando se dibuja en ella.
01  fin-grano               binary-long.
01  fin-tope                binary-double.
01  fin-lado                binary-double.
01  fin-area                binary-double.
01  fin-celdas              binary-double.
01  fin-x                   binary-double.
01  fin-y                   binary-double.
01  modo-medio              binary-long value 0.
01  medio-falta             binary-long.
01  medio-regla             binary-long.
01  medio-pendiente         binary-long.
01  pend-n                  binary-long value 0.
01  pend-tabla.
    05 pend                 binary-long occurs 2000.
01  medio-suma.
    05 medio-sum            binary-double occurs 4.
01  medio-px                binary-long.
01  medio-fila              binary-long.
01  medio-num               binary-double.
*> ================================================== Coordenadas enormes
*> Con escalas que no caben en 64 bits la matriz va en decimales de 38 cifras,
*> en eg-gran, y los puntos se llevan al borde de una caja mayor que la hoja.
78  caja-enorme             value 15000.
01  base-extra.
    05 base-grande          binary-long value 0.
    05 filler               pic x(4).
    05 base-gran            pic s9(28)v9(10) comp-3 occurs 6 value 0.
01  tok-gran                pic s9(28)v9(10) comp-3 value 0.
01  lista-hay-gran          binary-long value 0.
01  lista-granes.
    05 lista-gran           pic s9(28)v9(10) comp-3 occurs 64.
01  gran-a.
    05 ga                   pic s9(28)v9(10) comp-3 occurs 6.
01  gran-b.
    05 gb                   pic s9(28)v9(10) comp-3 occurs 6.
01  gran-c.
    05 gc                   pic s9(28)v9(10) comp-3 occurs 6.
01  gran-i                  binary-long.
01  gran-mayor              pic s9(28)v9(10) comp-3.
01  punto-gran.
    05 pg-x                 pic s9(28)v9(6) comp-3.
    05 pg-y                 pic s9(28)v9(6) comp-3.
01  actual-gran.
    05 act-gx               pic s9(28)v9(6) comp-3.
    05 act-gy               pic s9(28)v9(6) comp-3.
01  inicio-gran             pic x(36).
01  fin-gran.
    05 fin-gx               pic s9(28)v9(6) comp-3.
    05 fin-gy               pic s9(28)v9(6) comp-3.
01  curva-gran.
    05 curva-g              occurs 4.
       10 cu-gx             pic s9(28)v9(6) comp-3.
       10 cu-gy             pic s9(28)v9(6) comp-3.
01  corte-n                 binary-long.
01  cortes.
    05 corte                pic s9(5)v9(30) comp-3 occurs 5.
01  corte-t                 pic s9(5)v9(30) comp-3.
01  corte-i                 binary-long.
01  corte-j                 binary-long.
01  corte-lado              binary-long.
01  curva-k                 binary-long.
01  enc-y0                  binary-long.
01  enc-y1                  binary-long.
01  enc-x0                  binary-long.
01  enc-x1                  binary-long.
01  enc-lleno               binary-long.

*> ================================================== Imagenes gigantes
*> No caben descomprimidas: se deshacen por trozos en memoria compartida.
*> Desde aqui se reducen sin cargarlas enteras, en octetos descomprimidos.
78  gi-umbral               value 40000000.
78  gi-historia             value 32768.
*> Lo que puede pasarse de la meta el descompresor en cada trozo.
78  gi-exceso               value 70000.
78  max-obreros             value 3.
78  max-huecos              value 12.
01  gi-pide                 binary-long value 0.
01  ima-gigante             binary-long value 0.
01  gi-canales              binary-long.
01  gi-destino              binary-double.
01  gi-png                  binary-long.
*> Octetos por fila, con el del filtro si lo hay.
01  gi-paso                 binary-double.
01  gi-trozo                binary-double.
01  gi-margen               binary-double.
01  gi-hueco-largo          binary-double.
01  gi-sumas-n              binary-double.
01  gi-obreros              binary-long.
01  gi-huecos-n             binary-long.
01  gi-obrero               binary-long.
01  gi-hueco                binary-long.
01  redefines gi-hueco.
    05 gi-hueco-octeto      pic x.
01  gi-otro                 binary-long.
01  gi-i                    binary-long.
01  gi-ocupados.
    05 gi-ocupado           binary-long occurs 12.
*> Lo que se le pasa a poll: que tuberia y si tiene algo que leer.
01  gi-aviso.
    05 gi-aviso-de          binary-long.
    05 gi-aviso-que         binary-short.
    05 gi-aviso-hay         binary-short.
01  gi-hijos.
    05 gi-hijo              binary-long occurs 8.
*> Dos tuberias: trozos por hacer y trozos hechos. Un octeto por trozo.
01  gi-tuberia-pide.
    05 gi-pide-lee          binary-long.
    05 gi-pide-escribe      binary-long.
01  gi-tuberia-hecho.
    05 gi-hecho-lee         binary-long.
    05 gi-hecho-escribe     binary-long.
01  gi-leidos               binary-double.
01  gi-largo                binary-double.
01  gi-puntero              usage pointer.
01  gi-direccion redefines gi-puntero binary-double.
01  gi-mapa                 usage pointer.
01  gi-mapa-direccion redefines gi-mapa binary-double.
01  gi-mapa-largo           binary-double.
01  gi-mapa-ini             binary-double.
01  gi-zona-antes           usage pointer.
01  gi-entradas             based pic x(268435456).
01  gi-ent-ini              binary-double.
01  gi-ent-fin              binary-double.
01  gi-ent-quedan           binary-double.
01  gi-base                 binary-double.
01  gi-base-otra            binary-double.
01  gi-sal-ini              binary-double.
01  gi-sal-max              binary-double.
01  gi-sal-fin              binary-double.
01  gi-meta                 binary-double.
01  gi-hist                 binary-double.
01  gi-salido               binary-double.
01  gi-desde                binary-double.
01  gi-cuantos              binary-double.
01  gi-y                    binary-long.
01  gi-corte                binary-long.
01  gi-filas                binary-long.
01  gi-termina              binary-long.
01  gi-depende              binary-long.
01  gi-previo               binary-long.
01  gi-modo                 binary-long.
*> Cada hueco: ficha, fila anterior ya hecha, margen, datos y sumas.
01  ficha                   based.
    05 fi-y                 binary-long.
    05 fi-filas             binary-long.
    05 fi-depende           binary-long.
    05 fi-r                 binary-long.
    05 fi-rs                binary-long.
01  gi-sumas                based.
    05 gi-suma              binary-double occurs 200000000.
01  gi-sumas-r              based.
    05 gi-suma-r            usage pointer occurs 200000000.
01  gi-totales              based.
    05 gi-total             binary-double occurs 200000000.
01  gi-totales-r            based.
    05 gi-total-r           usage pointer occurs 200000000.
*> A que fila final va cada fila, y con que peso de 4096. El resto, a la
*> siguiente.
01  gi-reparto.
    05 gi-fila              occurs 65600.
       10 gi-fila-r         binary-long.
       10 gi-fila-peso      binary-long.
01  gi-s                    binary-long.
01  gi-t                    binary-long.
01  gi-u                    binary-long.
01  gi-sin-corte            binary-long.
01  gi-n                    binary-long.
01  gi-peso                 binary-long.
01  gi-resto                binary-long.
01  gi-pos                  binary-double.
01  gi-fila-i               binary-long.
01  gi-fila-y               binary-long.

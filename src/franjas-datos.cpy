*> ============================================ Contenidos muy largos
*> El contenido se corta en tramos y la pagina en franjas. Primero, los
*> procesos leen tramos y apuntan que octetos necesita cada franja; luego,
*> cada uno dibuja franjas leyendo solo lo apuntado.
78  max-franjas             value 64.
78  max-tramos              value 64.
78  max-guardados           value 16.
78  fr-pila-largo           value 10240.
*> Octetos de contenido desde los que merece la pena.
01  fr-minimo               binary-double value 4000000.
01  fr-esperas              binary-long value 0.
01  fr-larga                binary-long value 0.
01  fr-larga-fin            binary-double value 0.
01  fr-apuntando            binary-long value 0.
01  fr-forzar               binary-long value 0.
01  fr-padre                binary-long.
01  fr-padre-ahora          binary-long.
01  fr-n                    binary-long.
01  fr-tramos               binary-long.
01  fr-b                    binary-long.
01  fr-b-octeto redefines fr-b pic x.
01  fr-s                    binary-long.
01  fr-s-octeto redefines fr-s pic x.
01  fr-i                    binary-long.
01  fr-j                    binary-long.
01  fr-k                    binary-long.
01  fr-e                    binary-long.
01  fr-listos               binary-long.
01  fr-leidos               binary-double.
01  fr-mal                  binary-long.
01  fr-suma                 binary-double.
01  fr-fin                  binary-double.
01  fr-pos                  binary-double.
01  fr-tope-pos             binary-double.
01  fr-prueba               binary-double.
01  fr-solo-q               binary-long.
01  fr-vuelta               binary-double.
01  fr-cortes.
    05 fr-corte             binary-double occurs 65.
01  fr-tuberia-tramos.
    05 fr-tramos-lee        binary-long.
    05 fr-tramos-escribe    binary-long.
01  fr-tuberia-franjas.
    05 fr-franjas-lee       binary-long.
    05 fr-franjas-escribe   binary-long.
01  fr-filas-mias           pic x(16400).
01  fr-filas-antes          pic x(16400).
01  fr-tuberia-hecho.
    05 fr-hecho-lee         binary-long.
    05 fr-hecho-escribe     binary-long.
01  fr-tuberia-sigue.
    05 fr-sigue-lee         binary-long.
    05 fr-sigue-escribe     binary-long.
*> Limites de las franjas: la b va de fr-fila(b) a fr-fila(b + 1) - 1.
01  fr-filas.
    05 fr-fila              binary-long occurs 65.
01  fr-bandas.
    05 fr-banda-de          binary-long occurs 4100.
*> En memoria compartida: avisos, principio de cada lista y apuntes.
01  fr-puntero              usage pointer value null.
01  fr-direccion redefines fr-puntero binary-double.
01  fr-largo                binary-double.
01  fr-cabida               binary-double.
01  fr-comun                based.
    05 fr-listo             binary-long occurs 64.
    05 fr-tramo             occurs 64.
       10 fr-estado         binary-long.
       10 fr-hueco          binary-long.
       10 fr-octetos        binary-double.
       10 fr-cab            binary-long occurs 64.
01  fr-apuntes              based.
    05 fr-apunte            occurs 170000000.
       10 ap-ini            binary-long.
       10 ap-fin            binary-long.
       10 ap-sig            binary-long.
01  fr-ap-n                 binary-long.
01  fr-ap-tope              binary-long.
01  fr-ap-octetos           binary-double.
01  fr-ap-octetos-p redefines fr-ap-octetos usage pointer.
01  fr-listas.
    05 fr-lista             occurs 64.
       10 fl-cab            binary-long.
       10 fl-cola           binary-long.
       10 fl-orden          binary-long.
*> Estado al empezar, para cada tramo y para cada franja.
01  fr-guarda.
    05 fr-eg                pic x(640).
    05 fr-ml                pic x(48).
    05 fr-mt                pic x(48).
    05 fr-eg-n              binary-long.
    05 fr-pila              pic x(10240).
    05 fr-marca-n           binary-long.
    05 fr-oculto            binary-long.
    05 fr-previo            pic x(128).
01  fr-eg-ahora             pic x(640).
*> Ordenes que solo cambian el estado: vale la ultima de cada clase. Una
*> franja no las lee hasta que tiene algo que dibujar.
78  fr-clases-n             value 16.
01  fr-clases.
    05 fr-clase             occurs 16.
       10 cl-orden          binary-long.
       10 cl-ini            binary-long.
       10 cl-fin            binary-long.
01  fr-clases-otras         pic x(192).
01  tx-clases               pic x(192).
01  tx-orden                binary-long.
01  fr-orden                binary-long.
01  fr-orden-otra           binary-long.
01  fr-cl                   binary-long.
01  fr-menor                binary-long.
01  fr-menor-cl             binary-long.
*> Principio de la orden y del texto que le sigue.
01  fr-orden-ini            binary-long.
01  fr-orden-fin            binary-long.
01  fr-a-ini                binary-long.
01  fr-a-fin                binary-long.
01  fr-desde                binary-long.
01  fr-hasta                binary-long.
01  fr-pendiente            binary-long.
*> Figura en marcha: subruta sin apuntar y franjas ya tocadas.
01  sub-hay                 binary-long.
01  sub-ini                 binary-long.
01  fig-hay                 binary-long.
01  fig-todas               binary-long.
01  fig-cierra              binary-long.
01  fig-b0                  binary-long.
01  fig-b1                  binary-long.
*> Alturas en la pagina, en 256 partes de pixel.
01  alt-min                 binary-double.
01  alt-max                 binary-double.
01  alt-min-corto           binary-long.
01  alt-max-corto           binary-long.
01  alt                     binary-double.
01  alt-p redefines alt     usage pointer.
01  alt-x                   binary-double.
01  alt-x-p redefines alt-x usage pointer.
01  alt-y                   binary-double.
01  alt-y-p redefines alt-y usage pointer.
01  alt-kx                  binary-double.
01  alt-ky                  binary-double.
01  alt-k0                  binary-double.
01  alt-tope                binary-double.
01  alt-suelo               binary-double.
01  alt-lejos               binary-double value 4000000000.
01  alt-menos-lejos         binary-double value -4000000000.
01  alt-pagina              binary-double.
01  alt-margen              binary-double.
01  alt-margen-trazo        binary-double.
01  alt-grosor-visto        binary-double.
01  alt-forma-vista         binary-long.
01  alt-forma               binary-long.
01  fr-grosor-puesto        binary-long.
01  fr-forma-puesta         binary-long.
01  fr-supuesto             binary-double value 1024.
01  fr-ancho-antes          binary-double.
01  fr-union-antes          binary-long.
*> Si el grosor y la union se conocian en cada q.
01  fr-guardadas.
    05 fr-guardada          occurs 500.
       10 gu-grosor         binary-long.
       10 gu-forma          binary-long.
*> Texto en marcha, de BT a ET.
01  en-texto                binary-long value 0.
01  tx-ini                  binary-long.
01  tx-todas                binary-long.
01  tx-corrido              binary-double.
01  tx-corrido-p redefines tx-corrido usage pointer.
01  tx-alcance              binary-double.
01  tx-por-letra            binary-double.
01  tx-vuelo                binary-double.
01  tx-letras               binary-long.
01  tx-medida.
    05 tx-medida-mt         pic x(32).
    05 tx-medida-ctm        pic x(32).
    05 tx-medida-tamano     binary-double.
    05 tx-medida-tc         binary-double.
    05 tx-medida-tw         binary-double.
    05 tx-medida-tz         binary-double.
    05 tx-medida-fu         binary-long.
01  fr-fuentes.
    05 fr-fuente            occurs 250.
       10 ff-hecha          binary-long value 0.
       10 ff-dificil        binary-long value 0.
       10 ff-x              binary-double value 0.
       10 ff-y              binary-double value 0.
       10 ff-ancho          binary-double value 0.

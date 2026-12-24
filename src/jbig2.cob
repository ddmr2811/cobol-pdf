*> Imagenes JBIG2 (ITU-T T.88), escrito en COBOL.
*> Cada mapa de bits ocupa un octeto por pixel, con dos filas de ceros
*> encima y ocho columnas a cada lado, para no mirar los bordes.
identification division.
program-id. jbig2.

data division.
working-storage section.
copy "jbig2-tablas.cpy".
copy "mq-datos.cpy".
copy "fax-datos.cpy".
01  preparado               binary-long value 0.
*> Calculo de 64 bits con subindices: se explica en datos.cpy.
01  nada                    based.
    05 en-nada              pic x occurs 268435456.
01  nulo                    binary-double value 0.
01  nulo-p redefines nulo   usage pointer.

*> Contextos: generica, refinamiento, enteros y numero de simbolo.
78  cx-generica             value 0.
78  cx-refina               value 65536.
78  cx-enteros              value 73728.
78  cx-numero               value 80384.
78  cx-total                value 1130000.
01  contextos.
    05 cx-comunes           pic x(80384).
    05 cx-numeros           pic x(1049616).
01  redefines contextos.
    05 cx                   binary-char unsigned occurs 1130000.

*> --------------------------------------------------------------- Mapas
78  max-mapas               value 1200000.
01  mapas                   based.
    05 bm-n                 binary-long.
    05 bm                   occurs 1200000.
       10 bm-ini            binary-long.
       10 bm-w              binary-long.
       10 bm-h              binary-long.
01  pozo                    binary-double.
01  mp-w                    binary-long.
01  mapa-tope               binary-long value 65535.
01  mp-h                    binary-long.
01  mp-ini                  binary-long.
01  mp-fila                 binary-long.
01  mp-largo                binary-double.
01  pagina-ini              binary-long.
*> Una region que ocupa toda la pagina se dibuja en ella, sin copia.
01  pagina-blanca           binary-long.
01  directo                 binary-long value 0.
01  ventana-filas           binary-long.
01  ventana-fila            binary-long.
01  ventana-ini             binary-long.
01  destino                 binary-long.
01  pagina-w                binary-long.
01  pagina-h                binary-long.
01  pagina-op               binary-long.

*> ------------------------------------------------------------ Segmentos
78  max-segmentos           value 20000.
01  segmentos.
    05 sg-n                 binary-long.
    05 sg                   occurs 20000.
       10 sg-numero         binary-double.
       10 sg-tipo           binary-long.
*> Primer mapa y cuantos, tabla de Huffman o contextos guardados.
       10 sg-mapa           binary-long.
       10 sg-mapas          binary-long.
       10 sg-tabla          binary-long.
       10 sg-contextos      binary-double.
01  sg-i                    binary-long.
01  sg-actual               binary-long.
01  seg-numero              binary-double.
01  seg-tipo                binary-long.
01  seg-largo               binary-double.
01  seg-fin                 binary-double.
01  seg-marcas              binary-long.
01  seg-ancho-ref           binary-long.
01  ref-n                   binary-long.
01  referidos.
    05 referido             binary-long occurs 4000.
01  ref-i                   binary-long.
01  tramo-ini               binary-double.
01  tramo-fin               binary-double.

*> --------------------------------------------------- Lectura por octetos
01  lee                     binary-long.
01  leido-8                 binary-long.
01  leido-16                binary-long.
01  leido-32                binary-double.
01  redefines leido-32.
    05 leido-32-corto       binary-long.
01  leido-octetos redefines leido-32.
    05 leido-octeto         binary-char unsigned occurs 8.

*> Banderas: bandera(k) es el bit k - 1 del numero que se desmenuza.
01  desmenuza               binary-long.
01  banderas.
    05 bandera              binary-long occurs 16.
01  num                     binary-long.
01  otro                    binary-long.
01  cuenta                  binary-long.
01  resto                   binary-long.
01  resto-texto redefines resto pic x(4).
01  marca-final             pic x(2).
01  largo                   binary-double.
01  sitio                   binary-double.

*> ------------------------------------------------------------- Huffman
01  bit-lugar               binary-double.
01  bit-resto               binary-long.
01  bit-uno                 binary-long.
01  bits-pedidos            binary-long.
01  bits-valor              binary-double.
01  bits-vueltas            binary-long.
01  bits-octeto.
    05 occurs 256.
       10 bit-de            binary-long occurs 8.
*> Tablas 1 a 15 normalizadas, 16 a 97 propias, 98 y 99 para simbolos.
78  ht-tiradas              value 98.
78  ht-simbolos             value 99.
01  tablas-huffman.
    05 hl-n                 binary-long.
    05 hl-dadas             binary-long.
    05 ht-n                 binary-long.
    05 ht                   occurs 99.
       10 ht-base           binary-long.
       10 ht-lineas         binary-long.
       10 ht-largo          occurs 40.
          15 ht-primero     binary-double.
          15 ht-cuantos     binary-double.
          15 ht-desde       binary-long.
78  max-lineas              value 1400000.
01  lineas-huffman          based.
    05 hl                   occurs 1400000.
       10 hl-largo          binary-long.
       10 hl-rango          binary-long.
       10 hl-clase          binary-long.
       10 hl-bajo           binary-double.
       10 hl-orden          binary-long.
01  hu-tabla                binary-long.
01  hu-codigo               binary-double.
01  hu-largo                binary-long.
01  hu-linea                binary-long.
01  hu-base                 binary-long.

*> Numeros: 1 DT, 2 FS, 3 DS, 4 IT, 5 RI, 6 RDW, 7 RDH, 8 RDX, 9 RDY,
*> 10 DH, 11 DW, 12 EX, 13 AI, 14 tamano del refinado, 15 de la tira.
01  da-tipo                 binary-long.
01  da-valor                binary-double.
01  da-fuera                binary-long.
01  da-huffman              binary-long.
01  da-previo               binary-long.
01  da-signo                binary-long.
01  da-base                 binary-long.
01  da-bits                 binary-long.
01  da-marca                binary-long.
01  da-tablas.
    05 da-tabla             binary-long occurs 15.
01  propias-n               binary-long.
01  selector                binary-long.
01  selector-dada           binary-long.
01  selector-maximo         binary-long.

*> ----------------------------------------------------- Region generica
01  ge-plantilla            binary-long.
01  ge-prediccion           binary-long.
01  ge-salto-ini            binary-long.
01  ge-salto-lugar          binary-long.
01  ajustes.
    05 aj-x                 binary-long occurs 4.
    05 aj-y                 binary-long occurs 4.
01  ajustes-n               binary-long.
01  ge-normal               binary-long.
01  ge-hecha                binary-long value 99.
01  sigue-tabla.
    05 sigue                binary-long occurs 65536.
01  sigue-texto redefines sigue-tabla pic x(262144).
01  mascara-tabla.
    05 mascara              binary-long occurs 65536.
01  ctx-64                  binary-double value 0.
01  ctx-p redefines ctx-64  usage pointer.
01  ctx redefines ctx-64    binary-long.
*> Los subindices de tres o mas terminos se calculan antes en "ahi".
01  ahi-64                  binary-double value 0.
01  ahi-p redefines ahi-64  usage pointer.
01  ahi redefines ahi-64    binary-long.
01  px-antes                binary-long.
01  px-despues              binary-long.
01  px-blanco               binary-long.
01  px-tope                 binary-long.
01  salto-n                 binary-long.
01  cabe-a                  binary-long.
01  cabe-c                  binary-long.
01  ceros                   pic x(64) value low-values.
01  unos                    pic x(64) value all x"01".
01  octetos-resto           binary-long.
01  peso-1                  binary-long.
01  peso-2                  binary-long.
01  salto-1                 binary-long.
01  salto-2                 binary-long.
01  fila-0                  binary-long.
01  fila-1                  binary-long.
01  fila-2                  binary-long.
01  px                      binary-long.
01  py                      binary-long.
01  paso                    binary-long.
01  repetida                binary-long.
01  cx-especial             binary-long.
*> Por plantilla, normal o con pixeles movidos: bits que se conservan,
*> pesos y distancias de los que entran, y pesos de los movidos.
01  plantillas-texto.
    05 pic x(36) value "634700001630204802255500003220409601".
    05 pic x(36) value "076700000830051202076540001620051202".
    05 pic x(36) value "008900000420012801008820000810012801".
    05 pic x(36) value "010060001620000000009740003210000000".
01  redefines plantillas-texto.
    05 occurs 4.
       10 occurs 2.
          15 pl-mascara     pic 9(5).
          15 pl-peso-1      pic 9(5).
          15 pl-salto-1     pic 9.
          15 pl-peso-2      pic 9(5).
          15 pl-salto-2     pic 99.
01  pesos-texto             pic x(40) value
    "0001601024020483276800008000040001600000".
01  redefines pesos-texto.
    05 peso-dig             pic 9(5) occurs 8.
01  pesos-movidos.
    05 peso-movido          binary-long occurs 4.
01  mira-x                  binary-long.
01  mira-y                  binary-long.

*> -------------------------------------------------------- Refinamiento
01  rf-w                    binary-long.
01  rf-h                    binary-long.
01  rf-plantilla            binary-long.
01  rf-prediccion           binary-long.
01  rf-ref-ini              binary-long.
01  rf-ref-w                binary-long.
01  rf-ref-h                binary-long.
01  rf-dx                   binary-long.
01  rf-dy                   binary-long.
01  rf-ajustes.
    05 rf-ax                binary-long occurs 2.
    05 rf-ay                binary-long occurs 2.
01  rf-normal               binary-long.
01  rf-resultado            binary-long.
01  rf-copia                binary-long.
01  rf-paso                 binary-long.
01  rf-arriba               binary-long.
01  rf-medio                binary-long.
01  rf-abajo                binary-long.
01  rf-suma                 binary-long.
01  rf-sumas                binary-double.
01  rf-sumas-p redefines rf-sumas usage pointer.
01  desde                   binary-long.
01  hasta                   binary-long.

*> ---------------------------------------------------------- Composicion
01  cm-ini                  binary-long.
01  cm-w                    binary-long.
01  cm-h                    binary-long.
01  cm-x                    binary-double.
01  cm-y                    binary-double.
01  cm-op                   binary-long.
01  de-ini                  binary-long.
01  de-w                    binary-long.
01  de-h                    binary-long.
01  cm-largo                binary-long.
01  cm-filas                binary-long.
01  cm-de                   binary-long.
01  cm-a                    binary-long.
01  todo-unos               pic x(66000).

*> --------------------------------------------------------------- Region
01  rg-w                    binary-long.
01  rg-h                    binary-long.
01  rg-x                    binary-long.
01  rg-y                    binary-long.
01  rg-op                   binary-long.
01  rg-mapa                 binary-double.

*> --------------------------------------------------------------- Texto
01  tx-huffman              binary-long.
01  tx-refina               binary-long.
01  tx-w                    binary-long.
01  tx-h                    binary-long.
01  tx-cuantos              binary-double.
01  tx-hechos               binary-double.
01  tx-tira                 binary-long.
01  tx-tira-log             binary-long.
01  tx-esquina              binary-long.
01  tx-girado               binary-long.
01  tx-op                   binary-long.
01  tx-fondo                binary-long.
01  tx-separa               binary-long.
01  tx-numero-fijo          binary-long.
01  tx-numero-bits          binary-long.
01  tx-mapa                 binary-double.
01  tx-t                    binary-double.
01  tx-t-actual             binary-double.
01  tx-primero              binary-double.
01  tx-s                    binary-double.
01  tx-simbolo              binary-long.
01  tx-simbolo-largo        binary-double.
01  tx-ini                  binary-double.
01  tx-sw                   binary-long.
01  tx-sh                   binary-long.
01  tx-rdw                  binary-long.
01  tx-rdh                  binary-long.
01  tx-rdx                  binary-long.
01  tx-rdy                  binary-long.
01  tx-rlargo               binary-double.
01  tx-reserva              binary-double.
01  tx-rmapa                binary-double.
01  tx-lugar-refino         binary-double.
01  reserva                 binary-double.
01  uno-largo               binary-double value 1.
01  puntero                 usage pointer.
01  lista-simbolos          based.
    05 ls-n                 binary-long.
    05 ls-mapa              binary-long occurs 1200000.

*> ------------------------------------------------ Diccionario de simbolos
01  sd-huffman              binary-long.
01  sd-agrega               binary-long.
01  sd-usa                  binary-long.
01  sd-guarda               binary-long.
01  sd-plantilla            binary-long.
01  sd-rplantilla           binary-long.
01  sd-entran               binary-long.
01  sd-salen                binary-double.
01  sd-nuevos               binary-double.
01  sd-hechos               binary-long.
01  sd-alto                 binary-double.
01  sd-ancho                binary-double.
01  sd-ancho-total          binary-double.
01  sd-primero              binary-long.
01  sd-mapa-1               binary-long.
01  sd-tira                 binary-double.
01  sd-x                    binary-long.
01  sd-exporta              binary-long.
01  sd-i                    binary-double.
01  sd-corrida              binary-double.
01  sd-ajustes              pic x(32).
01  sd-rajustes             pic x(16).

*> --------------------------------------------------------------- Tramas
01  tr-mmr                  binary-long.
01  tr-plantilla            binary-long.
01  tr-w                    binary-long.
01  tr-h                    binary-long.
01  tr-maximo               binary-double.
01  tr-salto                binary-long.
01  tr-op                   binary-long.
01  tr-fondo                binary-long.
01  tr-rejilla-w            binary-double.
01  tr-rejilla-h            binary-double.
01  tr-x                    binary-double.
01  tr-y                    binary-double.
01  tr-rx                   binary-double.
01  tr-ry                   binary-double.
*> Para redondear hacia abajo tambien los negativos.
01  dos-40                  binary-double value 1099511627776.
01  dos-32                  binary-double value 4294967296.
01  tr-mapa-1               binary-long.
01  tr-mapas                binary-long.
01  tr-planos               binary-long.
01  tr-plano                binary-long.
01  tr-anterior             binary-double.
01  tr-gris                 binary-double.
01  tr-m                    binary-long.
01  tr-n                    binary-long.
01  tr-cual                 binary-long.
01  tr-px                   binary-double.
01  tr-px-p redefines tr-px usage pointer.
01  tr-py                   binary-double.
01  tr-py-p redefines tr-py usage pointer.
01  tr-a                    binary-long.
01  tr-saltos               binary-long.
01  tr-lugar                binary-double.

01  expansion.
    05 expande              pic x(8) occurs 256.
01  redefines expansion.
    05 occurs 256.
       10 expande-bit       binary-char unsigned occurs 8.
*> Multiplicar ocho octetos 0/1 por esto junta sus bits en el mas alto.
01  juntar-texto            pic x(8) value x"0102040810204080".
01  juntar redefines juntar-texto binary-double.
01  ocho                    binary-double.
01  ocho-texto redefines ocho pic x(8).
01  juntos                  binary-double.
01  juntos-p redefines juntos usage pointer.
01  redefines juntos.
    05 filler               pic x(7).
    05 juntos-alto          pic x.

linkage section.
01  zona.
    05 zona-octeto          binary-char unsigned occurs 268435456.
01  redefines zona.
    05 zona-texto           pic x(268435456).
01  redefines zona.
    05 zona-car             pic x occurs 268435456.
copy "jbig2-datos.cpy".

procedure division using zona jbig2-datos.
principal.
    if preparado = 0
        perform preparar-tablas
    end-if
    move 0 to jbg-estado sg-n bm-n pagina-ini
    move 65535 to mapa-tope
    move spaces to jbg-detalle
    move hl-dadas to hl-n
    move 15 to ht-n
    compute pozo = jbg-sal + function integer((jbg-w + 7) / 8) * jbg-h + 16
    move jbg-w to mp-w
    move jbg-h to mp-h
    perform crear-mapa
    move mp-ini to pagina-ini
    move 1 to pagina-blanca
    move 0 to directo
    move jbg-w to pagina-w
    move jbg-h to pagina-h
    move 0 to pagina-op
    if jbg-comun-fin > 0
        move jbg-comun-ini to tramo-ini
        move jbg-comun-fin to tramo-fin
        perform leer-segmentos
    end-if
    move jbg-ini to tramo-ini
    move jbg-fin to tramo-fin
    perform leer-segmentos.

*> Se entrega lo que haya en la pagina, tambien si algo ha fallado.
acabar.
    if pagina-ini > 0
        perform entregar-pagina
    end-if
    goback.

fallar.
    move 1 to jbg-estado
    go to acabar.

preparar-tablas.
    compute reserva = function length(mapas)
    call "calloc" using by value reserva uno-largo returning puntero
    set address of mapas to puntero
    compute reserva = function length(lineas-huffman)
    call "calloc" using by value reserva uno-largo returning puntero
    set address of lineas-huffman to puntero
    compute reserva = function length(lista-simbolos)
    call "calloc" using by value reserva uno-largo returning puntero
    set address of lista-simbolos to puntero
    move 1 to preparado
    set address of nada to nulo-p
    move all x"01" to todo-unos
    perform varying num from 1 by 1 until num > 256
        compute cuenta = num - 1
        perform varying otro from 1 by 1 until otro > 8
            divide cuenta by 2 giving cuenta remainder resto
            move resto to bit-de(num 9 - otro)
            move resto to expande-bit(num 9 - otro)
        end-perform
    end-perform
    move 0 to hl-n
    perform varying ht-n from 1 by 1 until ht-n > 15
        move hl-n to ht-base(ht-n)
        perform varying num from 1 by 1 until num > huff-dadas
            if hd-tabla(num) = ht-n
                add 1 to hl-n
                move hd-largo(num) to hl-largo(hl-n)
                move hd-rango(num) to hl-rango(hl-n)
                move hd-clase(num) to hl-clase(hl-n)
                move hd-bajo(num) to hl-bajo(hl-n)
            end-if
        end-perform
        compute ht-lineas(ht-n) = hl-n - ht-base(ht-n)
        move ht-n to hu-tabla
        perform repartir-codigos
    end-perform
    move hl-n to hl-dadas.

copy "mq.cpy".

*> =============================================================== Mapas
crear-mapa.
    if mp-w < 0 or mp-h < 0 or mp-w > mapa-tope or mp-h > 65535
        move "medidas JBIG2 no admitidas" to jbg-detalle
        perform fallar
    end-if
    compute mp-fila = mp-w + 16
    compute mp-largo = mp-fila * (mp-h + 2) + 16
    if pozo + mp-largo > jbg-tope
        move "JBIG2 demasiado grande" to jbg-detalle
        move 0 to mp-ini
        perform fallar
    end-if
    move low-values to zona-texto(pozo:mp-largo)
    compute mp-ini = pozo + mp-fila * 2 + 8
    add mp-largo to pozo.

apuntar-mapa.
    if bm-n >= max-mapas
        move "demasiados simbolos JBIG2" to jbg-detalle
        perform fallar
    end-if
    add 1 to bm-n
    move mp-ini to bm-ini(bm-n)
    move mp-w to bm-w(bm-n)
    move mp-h to bm-h(bm-n).

*> Pone el mapa cm sobre el mapa de en (cm-x, cm-y).
componer.
    if cm-x >= de-w or cm-y >= de-h or cm-x < -66000 or cm-y < -66000
        exit paragraph
    end-if
    move cm-w to cm-largo
    move cm-h to cm-filas
    move cm-ini to cm-de
    if cm-x < 0
        add cm-x to cm-largo
        subtract cm-x from cm-de
        move 0 to cm-x
    end-if
    if cm-y < 0
        add cm-y to cm-filas
        compute cm-de = cm-de - cm-y * (cm-w + 16)
        move 0 to cm-y
    end-if
    if cm-x + cm-largo > de-w
        compute cm-largo = de-w - cm-x
    end-if
    if cm-y + cm-filas > de-h
        compute cm-filas = de-h - cm-y
    end-if
    if cm-largo <= 0 or cm-filas <= 0
        exit paragraph
    end-if
    compute cm-a = de-ini + cm-y * (de-w + 16) + cm-x
    perform cm-filas times
        evaluate cm-op
            when 0
                call "CBL_OR" using zona-texto(cm-de:1) zona-texto(cm-a:1)
                    by value cm-largo
            when 1
                call "CBL_AND" using zona-texto(cm-de:1) zona-texto(cm-a:1)
                    by value cm-largo
            when 2
                call "CBL_XOR" using zona-texto(cm-de:1) zona-texto(cm-a:1)
                    by value cm-largo
            when 3
                call "CBL_XOR" using zona-texto(cm-de:1) zona-texto(cm-a:1)
                    by value cm-largo
                call "CBL_XOR" using todo-unos zona-texto(cm-a:1)
                    by value cm-largo
            when other
                move zona-texto(cm-de:cm-largo) to zona-texto(cm-a:cm-largo)
        end-evaluate
        compute cm-de = cm-de + cm-w + 16
        compute cm-a = cm-a + de-w + 16
    end-perform.

*> Junta los pixeles en bits. En el PDF, el negro es 0.
entregar-pagina.
    move jbg-sal to sitio
    move pagina-ini to largo
    compute cuenta = (jbg-w + 7) / 8
    perform jbg-h times
        move largo to fila-0
        call "CBL_XOR" using todo-unos zona-texto(fila-0:1)
            by value pagina-w
        move cuenta to octetos-resto
        perform until octetos-resto < 1
            if octetos-resto > 8 and zona-texto(fila-0:64) = unos
                move high-values to zona-texto(sitio:8)
                add 64 to fila-0
                add 8 to sitio
                subtract 8 from octetos-resto
            else
                move zona-texto(fila-0:8) to ocho-texto
                set juntos-p to address of en-nada(ocho * juntar + 1)
                move juntos-alto to zona-car(sitio)
                add 8 to fila-0
                add 1 to sitio
                subtract 1 from octetos-resto
            end-if
        end-perform
        compute largo = largo + pagina-w + 16
    end-perform.

*> =========================================================== Segmentos
leer-segmentos.
    move tramo-ini to lee
    if tramo-fin - lee > 13
        if zona-texto(lee:4) = x"974A4232"
            add 8 to lee
            perform leer-1
            if function mod(leido-8 4) < 2
                add 4 to lee
            end-if
        end-if
    end-if
    perform until lee + 10 > tramo-fin
        perform leer-cabecera-segmento
        compute seg-fin = lee + seg-largo
        if seg-fin > tramo-fin + 1
            compute seg-fin = tramo-fin + 1
        end-if
        perform hacer-segmento
        if seg-tipo = 51
            exit perform
        end-if
        move seg-fin to lee
    end-perform.

leer-cabecera-segmento.
    perform leer-4
    move leido-32 to seg-numero
    perform leer-1
    move leido-8 to seg-marcas
    compute seg-tipo = function mod(seg-marcas 64)
    perform leer-1
    if leido-8 >= 224
        subtract 1 from lee
        perform leer-4
        compute ref-n = function mod(leido-32 536870912)
        compute lee = lee + function integer((ref-n + 8) / 8)
    else
        compute ref-n = leido-8 / 32
    end-if
    evaluate true
        when seg-numero <= 256   move 1 to seg-ancho-ref
        when seg-numero <= 65536 move 2 to seg-ancho-ref
        when other               move 4 to seg-ancho-ref
    end-evaluate
    if ref-n > 4000 or lee + ref-n * seg-ancho-ref > tramo-fin
        move "cabecera JBIG2 danada" to jbg-detalle
        perform fallar
    end-if
    perform varying ref-i from 1 by 1 until ref-i > ref-n
        evaluate seg-ancho-ref
            when 1
                perform leer-1
                move leido-8 to leido-32
            when 2
                perform leer-2
                move leido-16 to leido-32
            when other
                perform leer-4
        end-evaluate
        move 0 to referido(ref-i)
        perform varying sg-i from sg-n by -1 until sg-i < 1
            if sg-numero(sg-i) = leido-32
                move sg-i to referido(ref-i)
                exit perform
            end-if
        end-perform
    end-perform
    move seg-marcas to desmenuza
    perform desmenuzar
    if bandera(7) = 1
        add 4 to lee
    else
        add 1 to lee
    end-if
    perform leer-4
    move leido-32 to seg-largo
    if seg-largo = 4294967295
        perform medir-segmento
    end-if.

*> Una region generica puede no decir su largo: se busca la marca final,
*> que va seguida del numero de filas.
medir-segmento.
    compute sitio = lee + 18
    move x"FFAC" to marca-final
    if function mod(zona-octeto(lee + 17) 2) = 1
        move x"0000" to marca-final
    end-if
    perform until sitio + 5 > tramo-fin
            or zona-texto(sitio:2) = marca-final
        add 1 to sitio
    end-perform
    move zona-texto(sitio + 2:4) to zona-texto(lee + 4:4)
    compute seg-largo = sitio + 6 - lee.

hacer-segmento.
    if sg-n >= max-segmentos
        move "demasiados segmentos JBIG2" to jbg-detalle
        perform fallar
    end-if
    add 1 to sg-n
    move sg-n to sg-actual
    initialize sg(sg-n)
    move seg-numero to sg-numero(sg-n)
    move seg-tipo to sg-tipo(sg-n)
    compute mq-fin = seg-fin - 1
    evaluate seg-tipo
        when 0
            perform diccionario-simbolos
        when 4 when 6 when 7
            perform region-texto
        when 16
            perform diccionario-tramas
        when 20 when 22 when 23
            perform region-trama
        when 36 when 38 when 39
            perform region-generica
        when 40 when 42 when 43
            perform region-refinada
        when 48
            perform leer-pagina
        when 53
            perform tabla-propia
    end-evaluate.

leer-1.
    move zona-octeto(lee) to leido-8
    add 1 to lee.

leer-2.
    compute leido-16 = zona-octeto(lee) * 256 + zona-octeto(lee + 1)
    add 2 to lee.

*> Sin signo en leido-32, con signo en leido-32-corto.
leer-4.
    move 0 to leido-32
    move zona-octeto(lee) to leido-octeto(4)
    move zona-octeto(lee + 1) to leido-octeto(3)
    move zona-octeto(lee + 2) to leido-octeto(2)
    move zona-octeto(lee + 3) to leido-octeto(1)
    add 4 to lee.

leer-banderas-1.
    perform leer-1
    move leido-8 to desmenuza
    perform desmenuzar.

leer-banderas-2.
    perform leer-2
    move leido-16 to desmenuza
    perform desmenuzar.

desmenuzar.
    perform varying num from 1 by 1 until num > 16
        divide desmenuza by 2 giving desmenuza remainder bandera(num)
    end-perform.

*> Octeto con signo.
leer-ajuste.
    perform leer-1
    if leido-8 > 127
        subtract 256 from leido-8
    end-if.

leer-ajustes.
    perform varying num from 1 by 1 until num > ajustes-n
        perform leer-ajuste
        move leido-8 to aj-x(num)
        perform leer-ajuste
        move leido-8 to aj-y(num)
    end-perform.

leer-ajustes-refino.
    perform varying num from 1 by 1 until num > 2
        perform leer-ajuste
        move leido-8 to rf-ax(num)
        perform leer-ajuste
        move leido-8 to rf-ay(num)
    end-perform.

leer-pagina.
    compute lee = lee + 16
    perform leer-banderas-1
    compute pagina-op = bandera(4) + bandera(5) * 2
    if bandera(3) = 1
        move 0 to pagina-blanca
        move pagina-ini to sitio
        perform pagina-h times
            move all x"01" to zona-texto(sitio:pagina-w)
            compute sitio = sitio + pagina-w + 16
        end-perform
    end-if.

leer-region.
    perform leer-4
    move leido-32-corto to rg-w
    perform leer-4
    move leido-32-corto to rg-h
    perform leer-4
    move leido-32-corto to rg-x
    perform leer-4
    move leido-32-corto to rg-y
    perform leer-1
    compute rg-op = function mod(leido-8 8)
    move 0 to directo
    if rg-x = 0 and rg-y = 0 and rg-w = pagina-w and rg-h = pagina-h
            and seg-tipo not = 4 and seg-tipo not = 20
            and seg-tipo not = 36 and seg-tipo not = 40
        if rg-op = 0 or rg-op = 2
            move 1 to directo
        end-if
        if pagina-blanca = 1 and rg-op not = 1 and rg-op not = 3
            move 2 to directo
        end-if
    end-if.

*> El resultado se guarda si es intermedio. Si no, va a la pagina.
entregar-region.
    move 0 to pagina-blanca
    if directo > 0
        move 0 to directo
        exit paragraph
    end-if
    move rg-mapa to cm-ini
    if seg-tipo = 4 or seg-tipo = 20 or seg-tipo = 36 or seg-tipo = 40
        move rg-mapa to mp-ini
        move rg-w to mp-w
        move rg-h to mp-h
        perform apuntar-mapa
        move bm-n to sg-mapa(sg-actual)
        move 1 to sg-mapas(sg-actual)
    else
        move rg-w to cm-w
        move rg-h to cm-h
        move rg-x to cm-x
        move rg-y to cm-y
        move rg-op to cm-op
        move pagina-ini to de-ini
        move pagina-w to de-w
        move pagina-h to de-h
        perform componer
    end-if.

*> ==================================================== Region generica
region-generica.
    perform leer-region
    perform leer-banderas-1
    move rg-w to mp-w
    move rg-h to mp-h
    move 0 to ge-salto-ini
    if bandera(1) = 1
        move 0 to directo
        move lee to bit-lugar
        perform mapa-de-fax
    else
        compute ge-plantilla = bandera(2) + bandera(3) * 2
        move bandera(4) to ge-prediccion
        if bandera(5) = 1
            move "plantilla JBIG2 ampliada no admitida" to jbg-detalle
            perform fallar
        end-if
        move 1 to ajustes-n
        if ge-plantilla = 0
            move 4 to ajustes-n
        end-if
        perform leer-ajustes
        perform limpiar-contextos
        move lee to mq-lugar
        perform iniciar-mq
        perform mapa-generico
    end-if
    move mp-ini to rg-mapa
    perform entregar-region.

limpiar-contextos.
    move all x"01" to cx-comunes.

*> Entran mp-w y mp-h. Los datos estan en bit-lugar, comprimidos como fax.
*> Deja bit-lugar detras.
mapa-de-fax.
    perform crear-mapa
    move -1 to fx-k
    move mp-w to fx-columnas
    move mp-h to fx-filas
    move 1 to fx-negro-uno
    move 0 to fx-alinear
    move bit-lugar to fx-ini fx-sigue
    move mq-fin to fx-fin
    move pozo to fx-sal
    if pozo + (mp-w / 8 + 1) * mp-h > jbg-tope
        move "JBIG2 demasiado grande" to jbg-detalle
        perform fallar
    end-if
    if mp-w > 0 and mp-h > 0
        call "fax" using zona fax-datos
        move fx-sal to sitio
        perform mapa-de-bits
    end-if
    move fx-sigue to bit-lugar.

*> Abre en el mapa actual los bits que empiezan en sitio.
mapa-de-bits.
    move mp-ini to fila-0
    compute cuenta = mp-w / 8
    compute resto = mp-w - cuenta * 8
    perform mp-h times
        move fila-0 to fila-1
        perform cuenta times
            move expande(zona-octeto(sitio) + 1) to zona-texto(fila-1:8)
            add 8 to fila-1
            add 1 to sitio
        end-perform
        if resto > 0
            move expande(zona-octeto(sitio) + 1)(1:resto)
                to zona-texto(fila-1:resto)
            add 1 to sitio
        end-if
        add mp-fila to fila-0
    end-perform.

preparar-plantilla.
    move 1 to ge-normal
    evaluate ge-plantilla
        when 0
            move 39717 to cx-especial
            if aj-x(1) not = 3 or aj-y(1) not = -1
                    or aj-x(2) not = -3 or aj-y(2) not = -1
                    or aj-x(3) not = 2 or aj-y(3) not = -2
                    or aj-x(4) not = -2 or aj-y(4) not = -2
                move 2 to ge-normal
            end-if
        when 1
            move 1941 to cx-especial
            if aj-x(1) not = 3 or aj-y(1) not = -1
                move 2 to ge-normal
            end-if
        when other
            move 229 to cx-especial
            if ge-plantilla = 3
                move 405 to cx-especial
            end-if
            if aj-x(1) not = 2 or aj-y(1) not = -1
                move 2 to ge-normal
            end-if
    end-evaluate
    compute num = ge-plantilla * 2 + ge-normal
    if num = ge-hecha
        exit paragraph
    end-if
    move num to ge-hecha
    move pl-peso-1(ge-plantilla + 1 ge-normal) to peso-1
    move pl-salto-1(ge-plantilla + 1 ge-normal) to salto-1
    move pl-peso-2(ge-plantilla + 1 ge-normal) to peso-2
    move pl-salto-2(ge-plantilla + 1 ge-normal) to salto-2
    move 1 to ajustes-n
    if ge-plantilla = 0
        move 4 to ajustes-n
    end-if
    perform varying num from 1 by 1 until num > 4
        move peso-dig(num) to peso-movido(num)
        if ge-plantilla > 0
            move peso-dig(4 + ge-plantilla) to peso-movido(num)
        end-if
    end-perform
    move pl-mascara(ge-plantilla + 1 ge-normal) to otro
    move 0 to cuenta
    perform varying num from 1 by 1 until num > 65536
        move cuenta to sigue(num)
        add 2 to cuenta
        move otro to mascara(num)
    end-perform
    call "CBL_AND" using mascara-tabla sigue-tabla by value 262144.

*> Entran mp-w, mp-h, ge-plantilla, ge-prediccion, ajustes y ge-salto-ini.
*> ctx son los vecinos ya leidos. En cada pixel se desplaza y entran tres.
mapa-generico.
    perform preparar-plantilla
    move 0 to ventana-filas
    if directo = 1 and (ge-normal not = 1 or ge-salto-ini not = 0)
        move 0 to directo
    end-if
    evaluate directo
        when 2
            move pagina-ini to mp-ini
            compute mp-fila = mp-w + 16
        when 1
            move mp-h to destino
            move 256 to mp-h ventana-filas
            perform crear-mapa
            move destino to mp-h
            move mp-ini to ventana-ini
            move pagina-ini to destino
            move 0 to ventana-fila
        when other
            perform crear-mapa
    end-evaluate
    move mp-ini to fila-0
    compute fila-1 = fila-0 - mp-fila + salto-1
    compute fila-2 = fila-0 - mp-fila * 2 + salto-2
    move ge-salto-ini to ge-salto-lugar
    move 0 to repetida
    perform varying py from 0 by 1 until py >= mp-h
        if ge-prediccion = 1
            compute cx-i = cx-especial + 1
            perform leer-bit-mq
            if mq-bit = 1
                compute repetida = 1 - repetida
            end-if
        end-if
        if repetida = 1
            if mp-w > 0
                move zona-texto(fila-0 - mp-fila:mp-w)
                    to zona-texto(fila-0:mp-w)
            end-if
        else
            move 0 to ctx mq-bit
            perform varying px from -4 by 1 until px > -1
                set ctx-p to address of en-nada(sigue(ctx + 1)
                    + peso-1 * zona-octeto(fila-1 + px)
                    + peso-2 * zona-octeto(fila-2 + px) + 1)
            end-perform
            if ge-normal = 1 and ge-salto-ini = 0
                perform fila-normal
            else
                perform fila-especial
            end-if
            if mq-pasado > 100000
                move "datos JBIG2 cortados" to jbg-detalle
                perform fallar
            end-if
        end-if
        if ventana-filas > 0 and mp-w > 0
            if rg-op = 0
                call "CBL_OR" using zona-texto(fila-0:1)
                    zona-texto(destino:1) by value mp-w
            else
                call "CBL_XOR" using zona-texto(fila-0:1)
                    zona-texto(destino:1) by value mp-w
            end-if
            add mp-fila to destino
            add 1 to ventana-fila
            if ventana-fila = ventana-filas
                perform mover-ventana
            end-if
        end-if
        add mp-fila to fila-0
        add mp-fila to fila-1
        add mp-fila to fila-2
    end-perform.

*> Las dos ultimas filas pasan a ser las de encima de la primera.
mover-ventana.
    compute largo = mp-fila * 2
    compute sitio = ventana-ini - largo
    move zona-texto(fila-0 - mp-fila:largo) to zona-texto(sitio:largo)
    compute largo = mp-fila * ventana-filas
    move low-values to zona-texto(ventana-ini:largo)
    move 0 to ventana-fila
    subtract largo from fila-0
    subtract largo from fila-1
    subtract largo from fila-2.

*> leer-bit-mq, copiado aqui en su caso mas frecuente. En lo blanco se
*> avanzan de una vez los pixeles que no agotan el intervalo.
fila-normal.
    move 0 to px px-blanco
    subtract 64 from mp-w giving px-tope
    perform until px >= mp-w
        if ctx = 0 and mq-bit = 0 and px >= px-blanco and px <= px-tope
            if zona-texto(fila-1 + px:64) = ceros
                    and zona-texto(fila-2 + px:64) = ceros
                perform saltar-blanco
                if px >= mp-w
                    exit perform
                end-if
            else
                add 16 to px giving px-blanco
            end-if
        end-if
        set ctx-p to address of en-nada(sigue(ctx + 1) + mq-bit
            + peso-1 * zona-octeto(fila-1 + px)
            + peso-2 * zona-octeto(fila-2 + px) + 1)
        move cx(ctx + 1) to mq-st
        move mq-qe(mq-st) to mq-q
        subtract mq-q from mq-a
        if mq-c-alto >= mq-q and mq-a >= 32768
            subtract mq-q from mq-c-alto
            move mq-probable(mq-st) to mq-bit
        else
            add mq-q to mq-a
            move 1 to cx-i
            add ctx to cx-i
            perform leer-bit-mq
        end-if
        if mq-bit = 1
            move 1 to zona-octeto(fila-0 + px)
        end-if
        add 1 to px
    end-perform.

*> Hay 64 pixeles sin vecinos. Mientras el intervalo no baje de la mitad
*> todos valen lo mas probable y el contexto no cambia.
saltar-blanco.
    move cx(1) to mq-st
    if mq-probable(mq-st) = 1
        exit paragraph
    end-if
    move mq-qe(mq-st) to mq-q
    move 64 to salto-n
    perform until salto-n = 0
        move mq-a to cabe-a
        subtract 32768 from cabe-a
        divide mq-q into cabe-a
        divide mq-c-alto by mq-q giving cabe-c
        if cabe-c < cabe-a
            move cabe-c to cabe-a
        end-if
        if cabe-a > salto-n
            move salto-n to cabe-a
        end-if
        if cabe-a = 0
            exit perform
        end-if
        subtract cabe-a from salto-n
        add cabe-a to px
        multiply mq-q by cabe-a
        subtract cabe-a from mq-a
        subtract cabe-a from mq-c-alto
        if salto-n > 0 or px > px-tope
            exit perform
        end-if
        if zona-texto(fila-1 + px:64) not = ceros
                or zona-texto(fila-2 + px:64) not = ceros
            exit perform
        end-if
        move 64 to salto-n
    end-perform.

*> Con pixeles movidos de sitio o que hay que saltar.
fila-especial.
    perform varying px from 0 by 1 until px >= mp-w
        set ctx-p to address of en-nada(sigue(ctx + 1) + mq-bit
            + peso-1 * zona-octeto(fila-1 + px)
            + peso-2 * zona-octeto(fila-2 + px) + 1)
        move 1 to cx-i
        add ctx to cx-i
        if ge-normal = 2
            perform varying num from 1 by 1 until num > ajustes-n
                compute mira-x = px + aj-x(num)
                compute mira-y = py + aj-y(num)
                if mira-x >= 0 and mira-x < mp-w and mira-y >= 0
                    set ahi-p to address of
                        en-nada(mp-ini + mira-y * mp-fila + mira-x + 1)
                    if zona-octeto(ahi) = 1
                        add peso-movido(num) to cx-i
                    end-if
                end-if
            end-perform
        end-if
        move 0 to otro
        if ge-salto-ini > 0
            move zona-octeto(ge-salto-lugar + px) to otro
        end-if
        if otro = 1
            move 0 to mq-bit
        else
            perform leer-bit-mq
        end-if
        move mq-bit to zona-octeto(fila-0 + px)
    end-perform
    add mp-fila to ge-salto-lugar.

*> ======================================================= Refinamiento
region-refinada.
    perform leer-region
    move 0 to directo
    perform leer-banderas-1
    move bandera(1) to rf-plantilla
    move bandera(2) to rf-prediccion
    if rf-plantilla = 0
        perform leer-ajustes-refino
    end-if
    move 0 to rf-ref-ini
    perform varying ref-i from 1 by 1 until ref-i > ref-n
        if referido(ref-i) > 0
            if sg-mapas(referido(ref-i)) = 1
                move sg-mapa(referido(ref-i)) to num
                move bm-ini(num) to rf-ref-ini
                move bm-w(num) to rf-ref-w
                move bm-h(num) to rf-ref-h
                move 0 to rf-dx rf-dy
            end-if
        end-if
    end-perform
    if rf-ref-ini = 0
        move pagina-ini to rf-ref-ini
        move pagina-w to rf-ref-w
        move pagina-h to rf-ref-h
        compute rf-dx = - rg-x
        compute rf-dy = - rg-y
        move 4 to rg-op
    end-if
    move rg-w to rf-w
    move rg-h to rf-h
    perform limpiar-contextos
    move lee to mq-lugar
    perform iniciar-mq
    perform refinar
    move rf-resultado to rg-mapa
    perform entregar-region.

*> Afina el mapa rf-ref, desplazado (rf-dx, rf-dy). La referencia se copia
*> antes, colocada y con un pixel de margen.
refinar.
    move rf-w to mp-w
    move rf-h to mp-h
    perform crear-mapa
    move mp-ini to rf-resultado
    compute rf-paso = mp-fila
    compute mp-w = rf-w + 2
    compute mp-h = rf-h + 2
    perform crear-mapa
    move mp-ini to rf-copia
    move rf-ref-ini to cm-ini
    move rf-ref-w to cm-w
    move rf-ref-h to cm-h
    compute cm-x = rf-dx + 1
    compute cm-y = rf-dy + 1
    move 4 to cm-op
    move mp-ini to de-ini
    move mp-w to de-w
    move mp-h to de-h
    perform componer
    move 1 to rf-normal
    if rf-plantilla = 0 and (rf-ax(1) not = -1 or rf-ay(1) not = -1
            or rf-ax(2) not = -1 or rf-ay(2) not = -1)
        move 0 to rf-normal
    end-if
    move rf-resultado to fila-0
    compute fila-1 = fila-0 - rf-paso
    compute rf-arriba = rf-copia + 1
    compute rf-medio = rf-arriba + mp-fila
    compute rf-abajo = rf-medio + mp-fila
    move 0 to repetida
    perform varying py from 0 by 1 until py >= rf-h
        if rf-prediccion = 1
            compute cx-i = cx-refina + 257
            if rf-plantilla = 1
                compute cx-i = cx-refina + 129
            end-if
            perform leer-bit-mq
            if mq-bit = 1
                compute repetida = 1 - repetida
            end-if
        end-if
        perform varying px from 0 by 1 until px >= rf-w
            perform refinar-pixel
        end-perform
        if mq-pasado > 100000
            move "datos JBIG2 cortados" to jbg-detalle
            perform fallar
        end-if
        add rf-paso to fila-0
        add rf-paso to fila-1
        add mp-fila to rf-arriba
        add mp-fila to rf-medio
        add mp-fila to rf-abajo
    end-perform.

refinar-pixel.
    subtract 1 from px giving px-antes
    add 1 to px giving px-despues
    if repetida = 1
        set rf-sumas-p to address of en-nada(
            zona-octeto(rf-arriba + px-antes) + zona-octeto(rf-arriba + px)
            + zona-octeto(rf-arriba + px-despues) + zona-octeto(rf-medio + px-antes)
            + zona-octeto(rf-medio + px) + zona-octeto(rf-medio + px-despues)
            + zona-octeto(rf-abajo + px-antes) + zona-octeto(rf-abajo + px)
            + zona-octeto(rf-abajo + px-despues) + 1)
        if rf-sumas = 0 or rf-sumas = 9
            move zona-octeto(rf-medio + px) to zona-octeto(fila-0 + px)
            exit paragraph
        end-if
    end-if
    if rf-plantilla = 0
        set ctx-p to address of en-nada(cx-refina
            + zona-octeto(fila-0 + px-antes)
            + 2 * zona-octeto(fila-1 + px-despues)
            + 4 * zona-octeto(fila-1 + px)
            + 16 * zona-octeto(rf-abajo + px-despues)
            + 32 * zona-octeto(rf-abajo + px)
            + 64 * zona-octeto(rf-abajo + px-antes)
            + 128 * zona-octeto(rf-medio + px-despues)
            + 256 * zona-octeto(rf-medio + px)
            + 512 * zona-octeto(rf-medio + px-antes)
            + 1024 * zona-octeto(rf-arriba + px-despues)
            + 2048 * zona-octeto(rf-arriba + px) + 1)
        if rf-normal = 1
            set ctx-p to address of en-nada(ctx
                + 8 * zona-octeto(fila-1 + px-antes)
                + 4096 * zona-octeto(rf-arriba + px-antes) + 1)
        else
            compute mira-x = px + rf-ax(1)
            compute mira-y = py + rf-ay(1)
            if mira-x >= 0 and mira-x < rf-w and mira-y >= 0
                set ahi-p to address of
                    en-nada(rf-resultado + mira-y * rf-paso + mira-x + 1)
                if zona-octeto(ahi) = 1
                    add 8 to ctx
                end-if
            end-if
            compute mira-x = px + rf-ax(2) - rf-dx
            compute mira-y = py + rf-ay(2) - rf-dy
            if mira-x >= 0 and mira-x < rf-ref-w
                    and mira-y >= 0 and mira-y < rf-ref-h
                set ahi-p to address of en-nada(rf-ref-ini
                    + mira-y * (rf-ref-w + 16) + mira-x + 1)
                if zona-octeto(ahi) = 1
                    add 4096 to ctx
                end-if
            end-if
        end-if
    else
        set ctx-p to address of en-nada(cx-refina
            + zona-octeto(fila-0 + px-antes)
            + 2 * zona-octeto(fila-1 + px-despues)
            + 4 * zona-octeto(fila-1 + px)
            + 8 * zona-octeto(fila-1 + px-antes)
            + 16 * zona-octeto(rf-abajo + px-despues)
            + 32 * zona-octeto(rf-abajo + px)
            + 64 * zona-octeto(rf-medio + px-despues)
            + 128 * zona-octeto(rf-medio + px)
            + 256 * zona-octeto(rf-medio + px-antes)
            + 512 * zona-octeto(rf-arriba + px) + 1)
    end-if
    move 1 to cx-i
    add ctx to cx-i
    perform leer-bit-mq
    move mq-bit to zona-octeto(fila-0 + px).

*> ============================================================= Numeros
*> Lee el numero de clase da-tipo, en Huffman o aritmetico.
leer-dato.
    move 0 to da-fuera
    if da-huffman = 1
        move da-tabla(da-tipo) to hu-tabla
        perform leer-huffman
    else
        perform leer-entero-mq
    end-if.

leer-entero-mq.
    compute da-base = cx-enteros + (da-tipo - 1) * 512 + 1
    move 1 to da-previo
    perform leer-bit-entero
    move mq-bit to da-signo
    move 0 to da-valor
    move 32 to da-bits
    move 4436 to da-marca
    perform leer-bit-entero
    if mq-bit = 0
        move 2 to da-bits
        move 0 to da-marca
    else
        perform leer-bit-entero
        if mq-bit = 0
            move 4 to da-bits
            move 4 to da-marca
        else
            perform leer-bit-entero
            if mq-bit = 0
                move 6 to da-bits
                move 20 to da-marca
            else
                perform leer-bit-entero
                if mq-bit = 0
                    move 8 to da-bits
                    move 84 to da-marca
                else
                    perform leer-bit-entero
                    if mq-bit = 0
                        move 12 to da-bits
                        move 340 to da-marca
                    end-if
                end-if
            end-if
        end-if
    end-if
    perform da-bits times
        perform leer-bit-entero
        add da-valor to da-valor
        add mq-bit to da-valor
    end-perform
    add da-marca to da-valor
    if da-signo = 1
        if da-valor = 0
            move 1 to da-fuera
        else
            compute da-valor = - da-valor
        end-if
    end-if.

leer-bit-entero.
    move da-base to cx-i
    add da-previo to cx-i
    perform leer-bit-mq
    if da-previo < 256
        add da-previo to da-previo
        add mq-bit to da-previo
    else
        add da-previo to da-previo
        add mq-bit to da-previo
        if da-previo >= 512
            subtract 512 from da-previo
        end-if
        if da-previo < 256
            add 256 to da-previo
        end-if
    end-if.

*> ============================================================= Huffman
iniciar-bits.
    move 0 to bit-resto.

leer-un-bit.
    move 0 to bit-uno
    if bit-lugar <= mq-fin
        move bit-de(zona-octeto(bit-lugar) + 1 bit-resto + 1) to bit-uno
    else
        add 1 to mq-pasado
        if mq-pasado > 100000
            move "datos JBIG2 cortados" to jbg-detalle
            perform fallar
        end-if
    end-if
    add 1 to bit-resto
    if bit-resto = 8
        move 0 to bit-resto
        add 1 to bit-lugar
    end-if.

leer-bits.
    move 0 to bits-valor
    perform bits-pedidos times
        perform leer-un-bit
        add bits-valor to bits-valor
        add bit-uno to bits-valor
    end-perform.

alinear-bits.
    if bit-resto > 0
        move 0 to bit-resto
        add 1 to bit-lugar
    end-if.

*> Codigos canonicos: cortos primero y, a igual largo, por orden de linea.
repartir-codigos.
    perform varying num from 1 by 1 until num > 40
        move 0 to ht-primero(hu-tabla num) ht-cuantos(hu-tabla num)
        move 0 to ht-desde(hu-tabla num)
    end-perform
    perform varying num from 1 by 1 until num > ht-lineas(hu-tabla)
        move hl-largo(ht-base(hu-tabla) + num) to otro
        if otro > 0
            add 1 to ht-cuantos(hu-tabla otro)
        end-if
    end-perform
    perform varying num from 2 by 1 until num > 40
        compute ht-primero(hu-tabla num) =
            (ht-primero(hu-tabla num - 1) + ht-cuantos(hu-tabla num - 1)) * 2
        compute ht-desde(hu-tabla num) =
            ht-desde(hu-tabla num - 1) + ht-cuantos(hu-tabla num - 1)
        if ht-primero(hu-tabla num) > 1099511627776
            move 1099511627776 to ht-primero(hu-tabla num)
        end-if
    end-perform
    perform varying num from 1 by 1 until num > ht-lineas(hu-tabla)
        move hl-largo(ht-base(hu-tabla) + num) to otro
        if otro > 0
            add 1 to ht-desde(hu-tabla otro)
            move num to hl-orden(ht-base(hu-tabla)
                + ht-desde(hu-tabla otro))
        end-if
    end-perform
    perform varying num from 1 by 1 until num > 40
        compute ht-desde(hu-tabla num) =
            ht-desde(hu-tabla num) - ht-cuantos(hu-tabla num)
    end-perform.

*> Deja la linea en hu-linea.
leer-codigo.
    move 0 to hu-codigo hu-largo hu-linea
    perform until hu-largo = 40
        perform leer-un-bit
        add hu-codigo to hu-codigo
        add bit-uno to hu-codigo
        add 1 to hu-largo
        if hu-codigo - ht-primero(hu-tabla hu-largo)
                < ht-cuantos(hu-tabla hu-largo)
                and hu-codigo >= ht-primero(hu-tabla hu-largo)
            set ahi-p to address of en-nada(ht-base(hu-tabla)
                + ht-desde(hu-tabla hu-largo) + hu-codigo
                - ht-primero(hu-tabla hu-largo) + 2)
            move hl-orden(ahi) to hu-linea
            exit paragraph
        end-if
    end-perform
    move "codigo JBIG2 no valido" to jbg-detalle
    perform fallar.

leer-huffman.
    perform leer-codigo
    compute hu-base = ht-base(hu-tabla) + hu-linea
    move hl-rango(hu-base) to bits-pedidos
    perform leer-bits
    evaluate hl-clase(hu-base)
        when 0     compute da-valor = hl-bajo(hu-base) + bits-valor
        when 1     compute da-valor = hl-bajo(hu-base) - bits-valor
        when other move 1 to da-fuera
    end-evaluate.

*> Tabla que viene en el propio fichero (segmento 53).
tabla-propia.
    if ht-n >= 97 or hl-n > max-lineas - 10000
        move "demasiadas tablas JBIG2" to jbg-detalle
        perform fallar
    end-if
    add 1 to ht-n
    move ht-n to hu-tabla sg-tabla(sg-actual)
    move hl-n to ht-base(hu-tabla)
    perform leer-banderas-1
    move bandera(1) to da-signo
    compute da-bits = bandera(2) + bandera(3) * 2 + bandera(4) * 4 + 1
    compute da-marca = bandera(5) + bandera(6) * 2 + bandera(7) * 4 + 1
    perform leer-4
    move leido-32-corto to sitio
    move sitio to largo
    perform leer-4
    move leido-32-corto to da-valor
    move lee to bit-lugar
    perform iniciar-bits
    perform until sitio >= da-valor or hl-n > max-lineas - 1000
        perform nueva-linea
        move da-marca to bits-pedidos
        perform leer-bits
        move bits-valor to hl-rango(hl-n)
        move sitio to hl-bajo(hl-n)
        compute sitio = sitio + 2 ** hl-rango(hl-n)
    end-perform
    perform nueva-linea
    move 32 to hl-rango(hl-n)
    move 1 to hl-clase(hl-n)
    compute hl-bajo(hl-n) = largo - 1
    perform nueva-linea
    move 32 to hl-rango(hl-n)
    move sitio to hl-bajo(hl-n)
    if da-signo = 1
        perform nueva-linea
        move 2 to hl-clase(hl-n)
    end-if
    compute ht-lineas(hu-tabla) = hl-n - ht-base(hu-tabla)
    perform repartir-codigos.

nueva-linea.
    add 1 to hl-n
    initialize hl(hl-n)
    move da-bits to bits-pedidos
    perform leer-bits
    move bits-valor to hl-largo(hl-n).

*> Elige la tabla da-tipo: selector-dada mas selector, o la siguiente propia.
elegir-tabla.
    if selector < selector-maximo
        compute da-tabla(da-tipo) = selector-dada + selector
        exit paragraph
    end-if
    add 1 to propias-n
    move 0 to num
    perform varying ref-i from 1 by 1 until ref-i > ref-n
        if referido(ref-i) > 0
            if sg-tipo(referido(ref-i)) = 53
                add 1 to num
                if num = propias-n
                    move sg-tabla(referido(ref-i)) to da-tabla(da-tipo)
                    exit paragraph
                end-if
            end-if
        end-if
    end-perform
    move "falta una tabla JBIG2" to jbg-detalle
    perform fallar.

*> =============================================================== Texto
region-texto.
    perform leer-region
    move rg-w to tx-w
    move rg-h to tx-h
    perform leer-banderas-2
    move bandera(1) to tx-huffman da-huffman
    move bandera(2) to tx-refina
    compute tx-tira-log = bandera(3) + bandera(4) * 2
    compute tx-tira = 2 ** tx-tira-log
    compute tx-esquina = bandera(5) + bandera(6) * 2
    move bandera(7) to tx-girado
    compute tx-op = bandera(8) + bandera(9) * 2
    move bandera(10) to tx-fondo
    compute tx-separa = bandera(11) + bandera(12) * 2 + bandera(13) * 4
        + bandera(14) * 8 - bandera(15) * 16
    move bandera(16) to rf-plantilla
    move 0 to propias-n tx-numero-fijo
    if tx-huffman = 1
        perform leer-banderas-2
        move 2 to da-tipo
        compute selector = bandera(1) + bandera(2) * 2
        move 6 to selector-dada
        move 3 to selector-maximo
        perform elegir-tabla
        move 3 to da-tipo
        compute selector = bandera(3) + bandera(4) * 2
        move 8 to selector-dada
        perform elegir-tabla
        move 1 to da-tipo
        compute selector = bandera(5) + bandera(6) * 2
        move 11 to selector-dada
        perform elegir-tabla
        move 14 to selector-dada
        move 6 to da-tipo
        compute selector = bandera(7) + bandera(8) * 2
        perform elegir-tabla
        move 7 to da-tipo
        compute selector = bandera(9) + bandera(10) * 2
        perform elegir-tabla
        move 8 to da-tipo
        compute selector = bandera(11) + bandera(12) * 2
        perform elegir-tabla
        move 9 to da-tipo
        compute selector = bandera(13) + bandera(14) * 2
        perform elegir-tabla
        move 14 to da-tipo
        move bandera(15) to selector
        move 1 to selector-dada selector-maximo
        perform elegir-tabla
    end-if
    if tx-refina = 1 and rf-plantilla = 0
        perform leer-ajustes-refino
    end-if
    perform leer-4
    move leido-32 to tx-cuantos
    perform juntar-simbolos
    move ls-n to sd-i
    perform bits-de-numero
    perform limpiar-contextos
    perform limpiar-numeros
    if tx-huffman = 1
        move lee to bit-lugar
        perform iniciar-bits
        perform leer-codigos-simbolo
    else
        move lee to mq-lugar
        perform iniciar-mq
    end-if
    if directo > 0 and (tx-op not = 0 or tx-fondo = 1)
            or directo = 1 and rg-op not = 0
        move 0 to directo
    end-if
    perform poner-texto
    move tx-mapa to rg-mapa
    perform entregar-region.

*> Los simbolos de todos los diccionarios a los que se refiere.
juntar-simbolos.
    move 0 to ls-n
    perform varying ref-i from 1 by 1 until ref-i > ref-n
        move referido(ref-i) to sg-i
        if sg-i > 0
            if sg-tipo(sg-i) = 0
                perform varying num from 0 by 1 until num >= sg-mapas(sg-i)
                    if ls-n >= max-mapas
                        move "demasiados simbolos JBIG2" to jbg-detalle
                        perform fallar
                    end-if
                    add 1 to ls-n
                    compute ls-mapa(ls-n) = sg-mapa(sg-i) + num
                end-perform
            end-if
        end-if
    end-perform.

*> tx-numero-bits: los que hacen falta para numerar sd-i simbolos.
bits-de-numero.
    move 0 to tx-numero-bits
    move 1 to largo
    perform until largo >= sd-i
        add largo to largo
        add 1 to tx-numero-bits
    end-perform.

limpiar-numeros.
    if tx-numero-bits > 20
        move "demasiados simbolos JBIG2" to jbg-detalle
        perform fallar
    end-if
    compute num = 2 ** tx-numero-bits + 16
    move all x"01" to cx-numeros(1:num).

*> Largos de los codigos de los simbolos, comprimidos por tiradas.
leer-codigos-simbolo.
    move ht-tiradas to hu-tabla
    move hl-n to ht-base(hu-tabla)
    move 35 to ht-lineas(hu-tabla)
    perform varying cuenta from 1 by 1 until cuenta > 35
        move 4 to bits-pedidos
        perform leer-bits
        move bits-valor to hl-largo(hl-n + cuenta)
    end-perform
    perform repartir-codigos
    compute hu-base = hl-n + 35
    move 0 to cuenta
    perform until cuenta >= ls-n
        perform leer-codigo
        subtract 1 from hu-linea
        move 0 to otro
        move 1 to resto
        evaluate true
            when hu-linea < 32
                move hu-linea to otro
            when hu-linea = 32
                if cuenta > 0
                    move hl-largo(hu-base + cuenta) to otro
                end-if
                move 2 to bits-pedidos
                perform leer-bits
                compute resto = bits-valor + 3
            when hu-linea = 33
                move 3 to bits-pedidos
                perform leer-bits
                compute resto = bits-valor + 3
            when other
                move 7 to bits-pedidos
                perform leer-bits
                compute resto = bits-valor + 11
        end-evaluate
        if hu-base + cuenta + resto > max-lineas - 1000
            move "demasiados simbolos JBIG2" to jbg-detalle
            perform fallar
        end-if
        perform resto times
            add 1 to cuenta
            move otro to hl-largo(hu-base + cuenta)
        end-perform
    end-perform
    perform alinear-bits
    move ht-simbolos to hu-tabla
    move hu-base to ht-base(hu-tabla)
    move ls-n to ht-lineas(hu-tabla)
    perform repartir-codigos.

*> Coloca tx-cuantos simbolos en un mapa nuevo, tx-mapa.
poner-texto.
    move tx-w to mp-w
    move tx-h to mp-h
    if directo > 0
        move pagina-ini to mp-ini
        compute mp-fila = mp-w + 16
    else
        perform crear-mapa
    end-if
    move mp-ini to tx-mapa
    if tx-fondo = 1
        move mp-ini to sitio
        perform tx-h times
            move all x"01" to zona-texto(sitio:tx-w)
            add mp-fila to sitio
        end-perform
    end-if
    move 1 to da-tipo
    perform leer-dato
    compute tx-t = - da-valor * tx-tira
    move 0 to tx-primero tx-hechos
    perform until tx-hechos >= tx-cuantos
        move 1 to da-tipo
        perform leer-dato
        compute tx-t = tx-t + da-valor * tx-tira
        move 2 to da-tipo
        perform leer-dato
        add da-valor to tx-primero
        move tx-primero to tx-s
        perform forever
            perform poner-simbolo
            add 1 to tx-hechos
            move 3 to da-tipo
            perform leer-dato
            if da-fuera = 1 or tx-hechos >= tx-cuantos
                exit perform
            end-if
            compute tx-s = tx-s + da-valor + tx-separa
*>          Pasado el final solo salen simbolos inventados.
            if mq-pasado > 200
                move "datos JBIG2 cortados" to jbg-detalle
                move tx-cuantos to tx-hechos
                exit perform
            end-if
        end-perform
    end-perform.

poner-simbolo.
    move tx-t to tx-t-actual
    if tx-tira > 1
        if tx-huffman = 1
            move tx-tira-log to bits-pedidos
            perform leer-bits
            add bits-valor to tx-t-actual
        else
            move 4 to da-tipo
            perform leer-dato
            add da-valor to tx-t-actual
        end-if
    end-if
    perform leer-numero-simbolo
    move 0 to da-valor
    if tx-refina = 1
        if tx-huffman = 1
            perform leer-un-bit
            move bit-uno to da-valor
        else
            move 5 to da-tipo
            perform leer-dato
        end-if
    end-if
*>  Falta si el fichero no trae el diccionario comun. Se deja el hueco.
    if tx-simbolo >= ls-n
        move "simbolo JBIG2 inexistente" to jbg-detalle
        exit paragraph
    end-if
    move ls-mapa(tx-simbolo + 1) to num
    move bm-ini(num) to tx-ini
    move bm-w(num) to tx-sw
    move bm-h(num) to tx-sh
    move pozo to tx-reserva
    if da-valor = 1
        perform afinar-simbolo
    end-if
    if tx-girado = 0 and tx-esquina > 1
        compute tx-s = tx-s + tx-sw - 1
    end-if
    if tx-girado = 1 and (tx-esquina = 0 or tx-esquina = 2)
        compute tx-s = tx-s + tx-sh - 1
    end-if
    if tx-girado = 0
        move tx-s to cm-x
        move tx-t-actual to cm-y
    else
        move tx-t-actual to cm-x
        move tx-s to cm-y
    end-if
    if tx-esquina > 1
        compute cm-x = cm-x - tx-sw + 1
    end-if
    if tx-esquina = 0 or tx-esquina = 2
        compute cm-y = cm-y - tx-sh + 1
    end-if
    move tx-ini to cm-ini
    move tx-sw to cm-w
    move tx-sh to cm-h
    move tx-op to cm-op
    move tx-mapa to de-ini
    move tx-w to de-w
    move tx-h to de-h
    perform componer
    move tx-reserva to pozo
    if tx-girado = 0 and tx-esquina < 2
        compute tx-s = tx-s + tx-sw - 1
    end-if
    if tx-girado = 1 and (tx-esquina = 1 or tx-esquina = 3)
        compute tx-s = tx-s + tx-sh - 1
    end-if.

leer-numero-simbolo.
    if tx-huffman = 1
        if tx-numero-fijo = 1
            move tx-numero-bits to bits-pedidos
            perform leer-bits
            move bits-valor to tx-simbolo
        else
            move ht-simbolos to hu-tabla
            perform leer-codigo
            compute tx-simbolo = hu-linea - 1
        end-if
        exit paragraph
    end-if
    move 1 to da-previo
    perform tx-numero-bits times
        compute cx-i = cx-numero + da-previo + 1
        perform leer-bit-mq
        add da-previo to da-previo
        add mq-bit to da-previo
    end-perform
    compute tx-simbolo = da-previo - 2 ** tx-numero-bits.

*> Un simbolo puede ir retocado sobre el del diccionario.
afinar-simbolo.
    move 6 to da-tipo
    perform leer-dato
    move da-valor to tx-rdw
    move 7 to da-tipo
    perform leer-dato
    move da-valor to tx-rdh
    move 8 to da-tipo
    perform leer-dato
    move da-valor to tx-rdx
    move 9 to da-tipo
    perform leer-dato
    move da-valor to tx-rdy
    perform entrar-en-refino
    compute rf-w = tx-sw + tx-rdw
    compute rf-h = tx-sh + tx-rdh
    move tx-ini to rf-ref-ini
    move tx-sw to rf-ref-w
    move tx-sh to rf-ref-h
    compute rf-dx = function integer(tx-rdw / 2) + tx-rdx
    compute rf-dy = function integer(tx-rdh / 2) + tx-rdy
    move 0 to rf-prediccion
    perform refinar
    perform salir-de-refino
    move rf-resultado to tx-ini
    move rf-w to tx-sw
    move rf-h to tx-sh.

*> En Huffman, cada refinado es un tramo aritmetico aparte.
entrar-en-refino.
    if da-huffman = 1
        move 14 to da-tipo
        perform leer-dato
        move da-valor to tx-rlargo
        perform alinear-bits
        move bit-lugar to tx-lugar-refino mq-lugar
        perform iniciar-mq
    end-if.

salir-de-refino.
    if da-huffman = 1
        compute bit-lugar = tx-lugar-refino + tx-rlargo
        move 0 to bit-resto
*>      Un largo falso haria leer lo mismo sin fin.
        if tx-rlargo < 0 or bit-lugar > mq-fin + 16
            move "datos JBIG2 cortados" to jbg-detalle
            perform fallar
        end-if
    end-if.

*> ============================================= Diccionario de simbolos
diccionario-simbolos.
    perform leer-banderas-2
    move bandera(1) to sd-huffman
    move bandera(2) to sd-agrega
    move bandera(9) to sd-usa
    move bandera(10) to sd-guarda
    compute sd-plantilla = bandera(11) + bandera(12) * 2
    move bandera(13) to sd-rplantilla
    move 0 to propias-n
    if sd-huffman = 1
        move 10 to da-tipo
        compute selector = bandera(3) + bandera(4) * 2
        move 4 to selector-dada
        move 3 to selector-maximo
        perform elegir-tabla
        move 11 to da-tipo
        compute selector = bandera(5) + bandera(6) * 2
        move 2 to selector-dada
        perform elegir-tabla
        move 1 to selector-dada selector-maximo
        move 15 to da-tipo
        move bandera(7) to selector
        perform elegir-tabla
        move 13 to da-tipo
        move bandera(8) to selector
        perform elegir-tabla
        move 1 to da-tabla(12) da-tabla(14)
        move 6 to da-tabla(2)
        move 8 to da-tabla(3)
        move 11 to da-tabla(1)
        move 15 to da-tabla(6) da-tabla(7) da-tabla(8) da-tabla(9)
    else
        move 1 to ajustes-n
        if sd-plantilla = 0
            move 4 to ajustes-n
        end-if
        perform leer-ajustes
    end-if
    if sd-agrega = 1 and sd-rplantilla = 0
        perform leer-ajustes-refino
    end-if
    move sd-huffman to da-huffman tx-huffman tx-numero-fijo
    move sd-rplantilla to rf-plantilla
    perform leer-4
    move leido-32 to sd-salen
    perform leer-4
    move leido-32 to sd-nuevos
    perform juntar-simbolos
    move ls-n to sd-entran
    if sd-entran + sd-nuevos > max-mapas
            or bm-n + sd-nuevos + sd-salen > max-mapas
        move "demasiados simbolos JBIG2" to jbg-detalle
        perform fallar
    end-if
    compute sd-i = sd-entran + sd-nuevos
    perform bits-de-numero
    if sd-huffman = 1 and tx-numero-bits = 0
        move 1 to tx-numero-bits
    end-if
    perform limpiar-contextos
    perform limpiar-numeros
    if sd-usa = 1
        perform recuperar-contextos
    end-if
    move lee to bit-lugar mq-lugar
    perform iniciar-bits
    perform iniciar-mq
    move 0 to sd-hechos sd-alto
    perform until sd-hechos >= sd-nuevos
        perform leer-clase-de-alto
    end-perform
    perform exportar-simbolos
    if sd-guarda = 1
        perform guardar-contextos
    end-if.

recuperar-contextos.
    perform varying ref-i from ref-n by -1 until ref-i < 1
        if referido(ref-i) > 0
            if sg-contextos(referido(ref-i)) > 0
                move zona-texto(sg-contextos(referido(ref-i)):73728)
                    to cx-comunes(1:73728)
                exit perform
            end-if
        end-if
    end-perform.

guardar-contextos.
    if pozo + 73728 > jbg-tope
        move "JBIG2 demasiado grande" to jbg-detalle
        perform fallar
    end-if
    move cx-comunes(1:73728) to zona-texto(pozo:73728)
    move pozo to sg-contextos(sg-actual)
    add 73728 to pozo.

*> Los simbolos de la misma altura van juntos, de menor a mayor.
leer-clase-de-alto.
    move 10 to da-tipo
    perform leer-dato
    add da-valor to sd-alto
    move 0 to sd-ancho sd-ancho-total
    move sd-hechos to sd-primero
    perform forever
        move 11 to da-tipo
        perform leer-dato
        if da-fuera = 1
            exit perform
        end-if
        if sd-hechos >= sd-nuevos or mq-pasado > 10000
            move "diccionario JBIG2 danado" to jbg-detalle
            perform fallar
        end-if
        add da-valor to sd-ancho
        add sd-ancho to sd-ancho-total
        if sd-ancho < 0 or sd-ancho > 65535 or sd-alto < 0
                or sd-alto > 65535
            move "medidas JBIG2 no admitidas" to jbg-detalle
            perform fallar
        end-if
        move sd-ancho to mp-w
        move sd-alto to mp-h
        evaluate true
            when sd-huffman = 1 and sd-agrega = 0
                move 0 to mp-ini
            when sd-agrega = 0
                move sd-plantilla to ge-plantilla
                move 0 to ge-prediccion ge-salto-ini
                perform mapa-generico
            when other
                perform simbolo-agregado
        end-evaluate
        perform apuntar-mapa
        add 1 to sd-hechos
        add 1 to ls-n
        move bm-n to ls-mapa(ls-n)
    end-perform
    if sd-huffman = 1 and sd-agrega = 0
        perform leer-tira-de-simbolos
    end-if.

*> En Huffman, todos los de una altura forman una sola imagen.
leer-tira-de-simbolos.
    move 15 to da-tipo
    perform leer-dato
    perform alinear-bits
*>  Con miles de simbolos la tira es mucho mas ancha que una pagina.
    if sd-ancho-total > 100000000
            or (da-valor not = 0 and sd-ancho-total > 4000000)
        move "medidas JBIG2 no admitidas" to jbg-detalle
        perform fallar
    end-if
    move 100000000 to mapa-tope
    move sd-ancho-total to mp-w
    move sd-alto to mp-h
    if da-valor = 0
        perform crear-mapa
        move bit-lugar to sitio
        compute bit-lugar = bit-lugar
            + function integer((mp-w + 7) / 8) * mp-h
        if bit-lugar > mq-fin + 1
            move "datos JBIG2 cortados" to jbg-detalle
            perform fallar
        end-if
        perform mapa-de-bits
    else
        compute largo = bit-lugar + da-valor
        perform mapa-de-fax
        move largo to bit-lugar
    end-if
    move 65535 to mapa-tope
    move mp-ini to sd-tira
    move mp-w to de-w
    move 0 to sd-x
    perform varying sd-i from sd-primero by 1 until sd-i >= sd-hechos
        compute num = ls-mapa(sd-entran + sd-i + 1)
        move bm-w(num) to mp-w
        move bm-h(num) to mp-h
        perform crear-mapa
        move mp-ini to bm-ini(num)
        compute fila-0 = sd-tira + sd-x
        move mp-ini to fila-1
        if mp-w > 0
            perform mp-h times
                move zona-texto(fila-0:mp-w) to zona-texto(fila-1:mp-w)
                compute fila-0 = fila-0 + de-w + 16
                add mp-fila to fila-1
            end-perform
        end-if
        add mp-w to sd-x
    end-perform.

*> Un simbolo hecho con otros: uno retocado o varios como en un texto.
simbolo-agregado.
    move 13 to da-tipo
    perform leer-dato
    if da-valor = 1
        perform leer-numero-simbolo
        if tx-simbolo >= ls-n
            move "simbolo JBIG2 inexistente" to jbg-detalle
            perform fallar
        end-if
        move 8 to da-tipo
        perform leer-dato
        move da-valor to rf-dx
        move 9 to da-tipo
        perform leer-dato
        move da-valor to rf-dy
        perform entrar-en-refino
        move ls-mapa(tx-simbolo + 1) to num
        move bm-ini(num) to rf-ref-ini
        move bm-w(num) to rf-ref-w
        move bm-h(num) to rf-ref-h
        move sd-ancho to rf-w
        move sd-alto to rf-h
        move 0 to rf-prediccion
        perform refinar
        perform salir-de-refino
        move rf-resultado to mp-ini
    else
        move da-valor to tx-cuantos
        move sd-ancho to tx-w
        move sd-alto to tx-h
        move 1 to tx-refina tx-tira tx-esquina
        move 0 to tx-tira-log tx-girado tx-op tx-fondo tx-separa
        perform poner-texto
        move tx-mapa to mp-ini
    end-if
    move sd-ancho to mp-w
    move sd-alto to mp-h.

*> Tiradas alternas de simbolos que no se exportan y que si.
exportar-simbolos.
    move 0 to sd-i sd-exporta
    compute sd-mapa-1 = bm-n + 1
    perform until sd-i >= ls-n
        move 12 to da-tipo
        perform leer-dato
        if da-valor < 0 or sd-i + da-valor > ls-n or mq-pasado > 10000
            move "diccionario JBIG2 danado" to jbg-detalle
            perform fallar
        end-if
        move da-valor to sd-corrida
        perform sd-corrida times
            add 1 to sd-i
            if sd-exporta = 1
                move ls-mapa(sd-i) to num
                move bm-ini(num) to mp-ini
                move bm-w(num) to mp-w
                move bm-h(num) to mp-h
                perform apuntar-mapa
            end-if
        end-perform
        compute sd-exporta = 1 - sd-exporta
    end-perform
    move sd-mapa-1 to sg-mapa(sg-actual)
    compute sg-mapas(sg-actual) = bm-n - sd-mapa-1 + 1.

*> ============================================================== Tramas
diccionario-tramas.
    perform leer-banderas-1
    move bandera(1) to tr-mmr
    compute ge-plantilla = bandera(2) + bandera(3) * 2
    perform leer-1
    move leido-8 to tr-w
    perform leer-1
    move leido-8 to tr-h
    perform leer-4
    move leido-32 to tr-maximo
    if tr-maximo > 65535 or tr-w = 0
        move "medidas JBIG2 no admitidas" to jbg-detalle
        perform fallar
    end-if
    if (tr-maximo + 1) * tr-w > 65535
        perform tramas-anchas
        exit paragraph
    end-if
    compute mp-w = (tr-maximo + 1) * tr-w
    move tr-h to mp-h
    move 0 to ge-prediccion ge-salto-ini
    move lee to bit-lugar mq-lugar
    if tr-mmr = 1
        perform mapa-de-fax
    else
        perform ajustes-de-trama
        compute aj-x(1) = - tr-w
        move 0 to aj-y(1)
        perform limpiar-contextos
        perform iniciar-mq
        perform mapa-generico
    end-if
    move mp-ini to sd-tira
    move mp-w to de-w
    compute sg-mapa(sg-actual) = bm-n + 1
    compute sg-mapas(sg-actual) = tr-maximo + 1
    perform varying tr-n from 0 by 1 until tr-n > tr-maximo
        move tr-w to mp-w
        move tr-h to mp-h
        perform crear-mapa
        perform apuntar-mapa
        compute fila-0 = sd-tira + tr-n * tr-w
        move mp-ini to fila-1
        perform tr-h times
            move zona-texto(fila-0:tr-w) to zona-texto(fila-1:tr-w)
            compute fila-0 = fila-0 + de-w + 16
            add mp-fila to fila-1
        end-perform
    end-perform.

tramas-anchas.
    move "diccionario de tramas JBIG2 demasiado ancho" to jbg-detalle
    perform fallar.

ajustes-de-trama.
    move 3 to aj-x(1)
    if ge-plantilla > 1
        move 2 to aj-x(1)
    end-if
    move -3 to aj-x(2)
    move 2 to aj-x(3)
    move -2 to aj-x(4)
    move -1 to aj-y(1) aj-y(2)
    move -2 to aj-y(3) aj-y(4).

region-trama.
    perform leer-region
    move 0 to directo
    perform leer-banderas-1
    move bandera(1) to tr-mmr
    compute tr-plantilla = bandera(2) + bandera(3) * 2
    move bandera(4) to tr-salto
    compute tr-op = bandera(5) + bandera(6) * 2 + bandera(7) * 4
    move bandera(8) to tr-fondo
    perform leer-4
    move leido-32 to tr-rejilla-w
    perform leer-4
    move leido-32 to tr-rejilla-h
    perform leer-4
    move leido-32-corto to tr-x
    perform leer-4
    move leido-32-corto to tr-y
    perform leer-2
    move leido-16 to tr-rx
    perform leer-2
    move leido-16 to tr-ry
    move 0 to tr-mapas
    perform varying ref-i from 1 by 1 until ref-i > ref-n
        if referido(ref-i) > 0
            if sg-tipo(referido(ref-i)) = 16
                move sg-mapa(referido(ref-i)) to tr-mapa-1
                move sg-mapas(referido(ref-i)) to tr-mapas
            end-if
        end-if
    end-perform
    if tr-mapas = 0 or tr-rejilla-w > 65535 or tr-rejilla-h > 65535
        move "trama JBIG2 danada" to jbg-detalle
        perform fallar
    end-if
    move bm-w(tr-mapa-1) to tr-w
    move bm-h(tr-mapa-1) to tr-h
    move rg-w to mp-w
    move rg-h to mp-h
    perform crear-mapa
    move mp-ini to rg-mapa
    if tr-fondo = 1
        move mp-ini to sitio
        perform rg-h times
            move all x"01" to zona-texto(sitio:rg-w)
            add mp-fila to sitio
        end-perform
    end-if
    if tr-rejilla-w > 0 and tr-rejilla-h > 0
        perform leer-grises
        perform poner-tramas
    end-if
    perform entregar-region.

*> El numero de trama de cada casilla viene en planos de bits con codigo
*> Gray, del mas alto al mas bajo. tr-gris guarda cuatro octetos por casilla.
leer-grises.
    move tr-mapas to sd-i
    perform bits-de-numero
    move tx-numero-bits to tr-planos
    compute mp-largo = tr-rejilla-w * tr-rejilla-h * 4
    if pozo + mp-largo > jbg-tope
        move "JBIG2 demasiado grande" to jbg-detalle
        perform fallar
    end-if
    move pozo to tr-gris
    move low-values to zona-texto(pozo:mp-largo)
    add mp-largo to pozo
    move 0 to tr-saltos ge-prediccion tr-anterior
    if tr-salto = 1
        perform marcar-saltos
    end-if
    move tr-plantilla to ge-plantilla
    perform ajustes-de-trama
    move lee to bit-lugar mq-lugar
    if tr-mmr = 0
        perform limpiar-contextos
        perform iniciar-mq
    end-if
    move pozo to tr-lugar
    perform tr-planos times
        move tr-rejilla-w to mp-w
        move tr-rejilla-h to mp-h
        if tr-mmr = 1
            move 0 to ge-salto-ini
            perform mapa-de-fax
        else
            move tr-saltos to ge-salto-ini
            perform mapa-generico
        end-if
        if tr-anterior > 0
            compute num = mp-fila * mp-h
            call "CBL_XOR" using zona-texto(tr-anterior:1)
                zona-texto(mp-ini:1) by value num
        end-if
        move mp-ini to tr-anterior
        perform sumar-plano
    end-perform.

sumar-plano.
    move mp-ini to fila-0
    move tr-gris to tr-a
    perform mp-h times
        perform varying px from 0 by 1 until px >= mp-w
            move zona-texto(tr-a:4) to resto-texto
            add resto to resto
            add zona-octeto(fila-0 + px) to resto
            move resto-texto to zona-texto(tr-a:4)
            add 4 to tr-a
        end-perform
        add mp-fila to fila-0
    end-perform.

*> Las casillas que caen fuera de la region no vienen en los datos.
marcar-saltos.
    move tr-rejilla-w to mp-w
    move tr-rejilla-h to mp-h
    perform crear-mapa
    move mp-ini to tr-saltos
    perform varying tr-m from 0 by 1 until tr-m >= tr-rejilla-h
        perform varying tr-n from 0 by 1 until tr-n >= tr-rejilla-w
            perform situar-casilla
            if tr-px + tr-w <= 0 or tr-px >= rg-w
                    or tr-py + tr-h <= 0 or tr-py >= rg-h
                set ahi-p to address of
                    en-nada(tr-saltos + tr-m * mp-fila + tr-n + 1)
                move 1 to zona-octeto(ahi)
            end-if
        end-perform
    end-perform.

situar-casilla.
    set tr-px-p to address of en-nada((tr-x + tr-ry * tr-m
        + tr-rx * tr-n + dos-40) / 256 - dos-32 + 1)
    set tr-py-p to address of en-nada((tr-y + tr-rx * tr-m
        - tr-ry * tr-n + dos-40) / 256 - dos-32 + 1).

poner-tramas.
    move tr-gris to tr-a
    move rg-mapa to de-ini
    move rg-w to de-w
    move rg-h to de-h
    move tr-op to cm-op
    move tr-w to cm-w
    move tr-h to cm-h
    perform varying tr-m from 0 by 1 until tr-m >= tr-rejilla-h
        perform varying tr-n from 0 by 1 until tr-n >= tr-rejilla-w
            perform situar-casilla
            move zona-texto(tr-a:4) to resto-texto
            add 4 to tr-a
            if resto >= tr-mapas
                compute resto = tr-mapas - 1
            end-if
            move bm-ini(tr-mapa-1 + resto) to cm-ini
            move tr-px to cm-x
            move tr-py to cm-y
            perform componer
        end-perform
    end-perform.

end program jbig2.

*> Imagenes JPEG 2000 (ITU-T T.800), escrito en COBOL.
*> Pasos: cajas JP2, cabeceras, paquetes, bloques (EBCOT), ondiculas,
*> mezcla de color y paso a 8 bits. Cada canal sale en su propio plano.
identification division.
program-id. jpx.

data division.
working-storage section.
copy "mq-datos.cpy".
01  preparado               binary-long value 0.
*> Calculo de 64 bits con subindices: se explica en datos.cpy.
01  nada                    based.
    05 en-nada              pic x occurs 268435456.
01  nulo                    binary-double value 0.
01  nulo-p redefines nulo   usage pointer.
01  memoria                 binary-double.
01  uno-largo               binary-double value 1.
01  puntero                 usage pointer.

78  max-comp                value 16.
78  max-bloques             value 1000000.
78  max-nodos               value 3000000.
78  max-tramos              value 4000000.
78  max-recintos            value 500000.
78  max-muestras            value 60000000.

*> --------------------------------------------------- Lectura por octetos
01  lee                     binary-long.
01  leido-8                 binary-long.
01  leido-16                binary-long.
01  leido-32                binary-double.
01  leido-octetos redefines leido-32.
    05 leido-octeto         binary-char unsigned occurs 8.
01  caja-tipo               pic x(4).
01  caja-largo              binary-double.
01  caja-fin                binary-double.
01  cajas-fin               binary-double.
01  marca                   binary-long.
01  marca-fin               binary-double.
01  num                     binary-long.
01  otro                    binary-long.
01  cuenta                  binary-long.
01  resto                   binary-long.
01  bits-octeto.
    05 occurs 256.
       10 bit-de            binary-long occurs 8.
01  dos.
    05 dos-a                binary-double occurs 48.

*> ------------------------------------------------------------ Cajas JP2
01  codigo-ini              binary-double.
01  codigo-fin              binary-double.
01  paleta-n                binary-long.
01  paleta-columnas         binary-long.
01  paleta.
    05 occurs 16.
       10 paleta-valor      binary-char unsigned occurs 1024.
01  paleta-bits.
    05 paleta-bit           binary-long occurs 16.
01  mapa-n                  binary-long.
01  mapa-canales.
    05 occurs 16.
       10 mapa-comp         binary-long.
       10 mapa-usa          binary-long.
       10 mapa-columna      binary-long.
01  definidos-n             binary-long.
01  definidos.
    05 occurs 16.
       10 def-canal         binary-long.
       10 def-tipo          binary-long.
       10 def-lugar         binary-long.

*> ------------------------------------------------------------ Cabeceras
01  im-x0                   binary-double.
01  im-y0                   binary-double.
01  im-x1                   binary-double.
01  im-y1                   binary-double.
01  te-ancho                binary-double.
01  te-alto                 binary-double.
01  te-x                    binary-double.
01  te-y                    binary-double.
01  te-columnas             binary-double.
01  te-filas                binary-double.
01  comps-n                  binary-long.
01  componentes.
    05 compo                occurs 16.
       10 cp-bits           binary-long.
       10 cp-signo          binary-long.
       10 cp-rx             binary-long.
       10 cp-ry             binary-long.
       10 cp-ini            binary-double.
       10 cp-w              binary-long.
       10 cp-h              binary-long.
       10 cp-x0             binary-double.
       10 cp-y0             binary-double.
01  quita                   binary-long.
*> Parametros por componente. Los de cada tesela parten de los generales.
01  parametros.
    05 pm-orden             binary-long.
    05 pm-capas             binary-long.
    05 pm-mezcla            binary-long.
    05 pm-cambios-n         binary-long.
    05 pm-cambios           occurs 64.
       10 pm-r0             binary-long.
       10 pm-c0             binary-long.
       10 pm-l1             binary-long.
       10 pm-r1             binary-long.
       10 pm-c1             binary-long.
       10 pm-o              binary-long.
    05 pm                   occurs 16.
       10 pm-niveles        binary-long.
       10 pm-xcb            binary-long.
       10 pm-ycb            binary-long.
       10 pm-estilo         binary-long.
       10 pm-entera         binary-long.
       10 pm-ppx            binary-long occurs 34.
       10 pm-ppy            binary-long occurs 34.
       10 pm-cuanta         binary-long.
       10 pm-guarda         binary-long.
       10 pm-eps            binary-long occurs 100.
       10 pm-mu             binary-long occurs 100.
       10 pm-roi            binary-long.
       10 pm-coc            binary-long.
       10 pm-qcc            binary-long.
01  parametros-generales    pic x(20000).
01  cual                    binary-long.
01  cual-a                  binary-long.
01  con-recintos            binary-long.

*> Partes de tesela, en el orden del fichero.
01  partes-n                binary-long.
01  partes.
    05 parte                occurs 70000.
       10 pt-tesela         binary-long.
       10 pt-ini            binary-double.
       10 pt-fin            binary-double.
01  pt-i                    binary-long.
01  tesela                  binary-long.
01  datos-n                 binary-long.
01  datos-tesela            binary-double.
01  dt                      binary-long.
01  dt-fin                  binary-long.

*> ---------------------------------------- Estructura de la tesela actual
01  tx0                     binary-double.
01  ty0                     binary-double.
01  tx1                     binary-double.
01  ty1                     binary-double.
01  tc-x0                   binary-double.
01  tc-y0                   binary-double.
01  tc-x1                   binary-double.
01  tc-y1                   binary-double.
01  escalon                 binary-double.
01  niveles                 binary-long.
01  ic                      binary-long.
01  ir                      binary-long.
01  ib                      binary-long.
01  il                      binary-long.
01  resoluciones.
    05 occurs 16.
       10 rs                occurs 34.
          15 rs-x0          binary-double.
          15 rs-y0          binary-double.
          15 rs-x1          binary-double.
          15 rs-y1          binary-double.
          15 rs-banda       occurs 3.
             20 bd-tipo     binary-long.
             20 bd-x0       binary-double.
             20 bd-y0       binary-double.
             20 bd-x1       binary-double.
             20 bd-y1       binary-double.
             20 bd-paso     binary-double.
             20 bd-planos   binary-long.
             20 bd-lugar    binary-double.
01  tc-tabla.
    05 occurs 16.
       10 tc-ini            binary-double.
       10 tc-ancho          binary-long.
       10 tc-alto           binary-long.
       10 tc-coma           binary-long.
01  bandas-n                binary-long.
01  primera-banda           binary-long.
01  ppx                     binary-long.
01  ppy                     binary-long.
01  xcb                     binary-long.
01  ycb                     binary-long.
01  px0                     binary-double.
01  py0                     binary-double.
01  px-n                    binary-double.
01  py-n                    binary-double.
01  ix                      binary-double.
01  iy                      binary-double.
01  bx0                     binary-double.
01  by0                     binary-double.
01  bx1                     binary-double.
01  by1                     binary-double.
01  gx0                     binary-double.
01  gy0                     binary-double.
01  gx1                     binary-double.
01  gy1                     binary-double.
01  jx                      binary-double.
01  jy                      binary-double.
01  lado-x                  binary-double.
01  lado-y                  binary-double.
01  a                       binary-double.
01  b                       binary-double.
01  c                       binary-double.

*> Un recinto es una resolucion de un componente en una zona: a cada uno le
*> toca un paquete por capa.
01  recintos-n              binary-long.
01  recintos                based.
    05 rc                   occurs 500000.
       10 rc-clave-1        binary-double.
       10 rc-clave-2        binary-double.
       10 rc-comp           binary-long.
       10 rc-res            binary-long.
       10 rc-capa           binary-long.
       10 rc-parte          occurs 3.
          15 rc-ancho       binary-long.
          15 rc-alto        binary-long.
          15 rc-bloque      binary-long.
          15 rc-entra       binary-long.
          15 rc-ceros       binary-long.
01  re-i                    binary-long.
01  orden-recintos          based.
    05 oc                   binary-long occurs 500000.
01  orden-aux               based.
    05 ox                   binary-long occurs 500000.
01  mz-tramo                binary-long.
01  mz-a                    binary-long.
01  mz-b                    binary-long.
01  mz-fa                   binary-long.
01  mz-fb                   binary-long.
01  mz-d                    binary-long.
01  mz-toma                 binary-long.

01  bloques-n               binary-long.
01  bloques                 based.
    05 bk                   occurs 1000000.
       10 bk-comp           binary-short.
       10 bk-res            binary-short.
       10 bk-banda          binary-short.
       10 bk-w              binary-short.
       10 bk-h              binary-short.
       10 bk-dentro         binary-short.
       10 bk-ceros          binary-short.
       10 bk-largo          binary-short.
       10 bk-segmento       binary-long.
       10 bk-pasadas        binary-short.
       10 bk-tope           binary-short.
       10 bk-primero        binary-long.
       10 bk-ultimo         binary-long.
       10 bk-lugar          binary-double.
01  bk-i                    binary-long.
01  tramos-n                binary-long.
01  tramos                  based.
    05 tr                   occurs 4000000.
       10 tr-ini            binary-double.
       10 tr-largo          binary-long.
       10 tr-pasadas        binary-long.
       10 tr-segmento       binary-long.
       10 tr-sigue          binary-long.
01  tr-i                    binary-long.
01  tr-a                    binary-long.
01  nodos-n                 binary-long.
01  nodos                   based.
    05 nd                   occurs 3000000.
       10 nd-valor          binary-long.
       10 nd-bajo           binary-long.
       10 nd-padre          binary-long.

*> ------------------------------------------------------------- Paquetes
01  hb-octeto               binary-long.
01  hb-n                    binary-long.
01  hb-bit                  binary-long.
01  hb-pedidos              binary-long.
01  hb-valor                binary-long.
01  capa                    binary-long.
01  fin-paquetes            binary-long.
01  arbol                   binary-long.
01  arbol-ancho             binary-long.
01  arbol-alto              binary-long.
01  arbol-hoja              binary-long.
01  arbol-tope              binary-long.
01  arbol-bajo              binary-long.
01  arbol-si                binary-long.
01  pila.
    05 pila-nodo            binary-long occurs 40.
01  pila-n                  binary-long.
01  nivel-w                 binary-long.
01  nivel-h                 binary-long.
01  nivel-base              binary-long.
01  nivel-sigue             binary-long.
01  pasadas                 binary-long.
01  ahora-pasan             binary-long.
01  vol                     binary-long.
01  orden                   binary-long.
01  rs-desde                binary-long.
01  rs-hasta                binary-long.
01  cp-desde                binary-long.
01  cp-hasta                binary-long.
01  capas-hasta             binary-long.

*> -------------------------------------------------------------- Bloques
*> Los coeficientes se guardan en el orden en que se recorren: bandas de
*> cuatro filas, columna a columna. est(k): vecinos con valor, contados como
*> horizontales + 3 * verticales + 9 * diagonales, y 64 mas si k ya lo tiene.
78  k-nadie                 value 4100.
01  bloque-est.
    05 est                  binary-char unsigned occurs 4104.
01  redefines bloque-est.
    05 est-cuatro           binary-long occurs 1026.
01  bloque-vis.
    05 vis                  binary-char unsigned occurs 4104.
01  bloque-ref.
    05 ref                  binary-char unsigned occurs 4104.
01  bloque-sig.
    05 signo                binary-long occurs 4104.
01  bloque-mag.
    05 mag                  binary-long occurs 4104.
01  vecindad.
    05 occurs 4104.
       10 v-o               binary-long.
       10 v-e               binary-long.
       10 v-n               binary-long.
       10 v-s               binary-long.
       10 a-n               binary-long.
       10 a-s               binary-long.
       10 a-no              binary-long.
       10 a-ne              binary-long.
       10 a-so              binary-long.
       10 a-se              binary-long.
01  vecindad-w              binary-long value 0.
01  vecindad-h              binary-long value 0.
01  vecindad-causal         binary-long value 0.
01  cx-tabla.
    05 cx                   binary-char unsigned occurs 19.
01  cx-inicio               pic x(19) value
    x"0901010101010101010101010101010101075D".
01  contextos-cero.
    05 occurs 3.
       10 zc                binary-long occurs 64.
01  zc-i                    binary-long.
*> Por suma horizontal y vertical de signos: contexto y si se invierte.
01  signos-texto            pic x(27) value
    "141131121111100110120130140".
01  redefines signos-texto.
    05 occurs 9.
       10 sc-dig-cx         pic 99.
       10 sc-dig-cambio     pic 9.
01  signos.
    05 sc-cx                binary-long occurs 25.
    05 sc-cambio            binary-long occurs 25.
01  k                       binary-long.
01  kk                      binary-long.
01  k-total                 binary-long.
01  grupo                   binary-long.
01  grupos                  binary-long.
01  grupos-llenos           binary-long.
01  plano                   binary-long.
01  medio                   binary-long.
01  medio-y-uno             binary-long.
01  causal                  binary-long.
01  crudo                   binary-long.
01  bw                      binary-long.
01  bh                      binary-long.
01  sh                      binary-long.
01  sv                      binary-long.
01  columna                     binary-long.
01  fila                    binary-long.
01  franja                  binary-long.
01  alto-franja             binary-long.
01  salto                   binary-long.
01  pasada                  binary-long.
01  clase-pasada            binary-long.
01  segmento                binary-long.
01  seg-pasadas             binary-long.
01  seg-ini                 binary-double.
01  seg-copia               binary-double.
01  estilo-bits.
    05 estilo-bit           binary-long occurs 8.
01  rw-octeto               binary-long.
01  rw-n                    binary-long.

*> ----------------------------------------------------------- Ondiculas
01  coeficientes            based.
    05 co                   binary-long occurs 67108864.
01  co-pedido               binary-long.
01  co-aux                  binary-long.
01  t                       binary-double.
01  t-p redefines t         usage pointer.
01  redefines t.
    05 filler               pic x(4).
    05 t-alto               binary-long.
01  redefines t.
    05 filler               pic x(2).
    05 t-medio              binary-long.
    05 filler               pic x(2).
01  on-w                    binary-long.
01  on-h                    binary-long.
01  on-wl                   binary-long.
01  on-hl                   binary-long.
01  on-x0                   binary-long.
01  on-y0                   binary-long.
01  on-paso                 binary-long.
01  on-de                   binary-long.
01  on-a                    binary-long.
01  on-b                    binary-long.
01  on-c                    binary-long.
01  on-d                    binary-long.
01  on-fila                 binary-long.
01  on-n                    binary-long.
01  on-i                    binary-long.
01  on-largo                binary-long.
01  on-e                    binary-long.
01  on-k                    binary-double.
01  on-r                    binary-double.
01  linea.
    05 li                   binary-long occurs 70100.
01  eslabones-n             binary-long.
01  eslabones.
    05 occurs 4.
       10 es-k              binary-double.
       10 es-r              binary-double.
       10 es-par            binary-long.
01  escala-baja             binary-double.
01  escala-alta             binary-double.

*> ---------------------------------------------------------------- Color
01  v1                      binary-long.
01  v2                      binary-long.
01  v3                      binary-long.
01  k-cr-r                  binary-double value 6021544149.
01  k-cb-g                  binary-double value -1478054183.
01  k-cr-g                  binary-double value -3067191994.
01  k-cb-b                  binary-double value 7610682049.
01  medio-32                binary-double value 2147483648.
01  cuarto-32               binary-double value 1073741824.
01  escalas.
    05 escala-de            binary-char unsigned occurs 65536.
01  escala-bits             binary-long value 0.
01  escala-cruda            binary-long value 0.
01  maximo                  binary-long.
01  centro                  binary-double.
01  factor                  binary-double.
01  sale                    binary-long.
01  sale-fila               binary-long.
01  canal                   binary-long.
01  canales-aux.
    05 ax                   occurs 17.
       10 ax-ini            binary-double.
       10 ax-w              binary-long.
       10 ax-h              binary-long.

linkage section.
01  zona.
    05 zona-octeto          binary-char unsigned occurs 268435456.
01  redefines zona.
    05 zona-texto           pic x(268435456).
copy "jpx-datos.cpy".

procedure division using zona jpx-datos.
principal.
    if preparado = 0
        perform preparar-tablas
    end-if
    move 2 to jx-estado
    move spaces to jx-detalle
    move 0 to jx-nc jx-hay-alfa jx-color paleta-n mapa-n definidos-n
    move 0 to codigo-ini partes-n
    move jx-sal to jx-sigue
    perform buscar-codigo
    if codigo-ini = 0
        move "JPEG 2000 sin datos de imagen" to jx-detalle
        perform acabar
    end-if
    perform leer-cabecera
    perform decidir-resolucion
    perform reservar-planos
    move 1 to jx-estado
    move parametros to parametros-generales
    perform varying pt-i from 1 by 1 until pt-i > partes-n
        if pt-tesela(pt-i) >= 0
            move pt-tesela(pt-i) to tesela
            perform hacer-tesela
        end-if
    end-perform
    if partes-n > 0
        move 0 to jx-estado
    end-if.

*> Si algo falla con los planos ya reservados, se entrega lo que haya.
acabar.
    if jx-estado < 2
        perform ordenar-canales
    end-if
    goback.

fallar.
    go to acabar.

preparar-tablas.
    move 1 to preparado
    set address of nada to nulo-p
    perform varying num from 1 by 1 until num > 256
        compute cuenta = num - 1
        perform varying otro from 1 by 1 until otro > 8
            divide cuenta by 2 giving cuenta remainder resto
            move resto to bit-de(num 9 - otro)
        end-perform
    end-perform
    move 1 to dos-a(1)
    perform varying num from 2 by 1 until num > 48
        compute dos-a(num) = dos-a(num - 1) * 2
    end-perform
    compute memoria = function length(recintos)
    allocate memoria characters returning puntero
    set address of recintos to puntero
    compute memoria = function length(orden-recintos)
    allocate memoria characters returning puntero
    set address of orden-recintos to puntero
    allocate memoria characters returning puntero
    set address of orden-aux to puntero
    compute memoria = function length(bloques)
    allocate memoria characters returning puntero
    set address of bloques to puntero
    compute memoria = function length(tramos)
    allocate memoria characters returning puntero
    set address of tramos to puntero
    compute memoria = function length(nodos)
    allocate memoria characters returning puntero
    set address of nodos to puntero
    perform preparar-contextos.

copy "mq.cpy".

*> Tablas D.1 y D.3 del estandar. zc: 1, bandas LL y LH. 2, HL. 3, HH.
preparar-contextos.
    perform varying num from 0 by 1 until num > 44
        divide num by 9 giving il remainder otro
        divide otro by 3 giving sv remainder sh
        perform varying ib from 1 by 1 until ib > 2
            evaluate true
                when sh = 2                          move 9 to zc(ib num + 1)
                when sh = 1 and sv > 0               move 8 to zc(ib num + 1)
                when sh = 1 and il > 0               move 7 to zc(ib num + 1)
                when sh = 1                          move 6 to zc(ib num + 1)
                when sv = 2                          move 5 to zc(ib num + 1)
                when sv = 1                          move 4 to zc(ib num + 1)
                when il > 1                          move 3 to zc(ib num + 1)
                when il = 1                          move 2 to zc(ib num + 1)
                when other                           move 1 to zc(ib num + 1)
            end-evaluate
            move sh to otro
            move sv to sh
            move otro to sv
        end-perform
        compute otro = sh + sv
        evaluate true
            when il > 2                 move 9 to zc(3 num + 1)
            when il = 2 and otro > 0    move 8 to zc(3 num + 1)
            when il = 2                 move 7 to zc(3 num + 1)
            when il = 1 and otro > 1    move 6 to zc(3 num + 1)
            when il = 1 and otro = 1    move 5 to zc(3 num + 1)
            when il = 1                 move 4 to zc(3 num + 1)
            when otro > 1               move 3 to zc(3 num + 1)
            when otro = 1               move 2 to zc(3 num + 1)
            when other                  move 1 to zc(3 num + 1)
        end-evaluate
    end-perform
    perform varying sh from -2 by 1 until sh > 2
        perform varying sv from -2 by 1 until sv > 2
            compute num = (sh + 2) * 5 + sv + 3
            compute otro = (function sign(sh) + 1) * 3
                + function sign(sv) + 2
            move sc-dig-cx(otro) to sc-cx(num)
            move sc-dig-cambio(otro) to sc-cambio(num)
        end-perform
    end-perform.

*> ============================================================ Cajas JP2
leer-1.
    move zona-octeto(lee) to leido-8
    add 1 to lee.

leer-2.
    compute leido-16 = zona-octeto(lee) * 256 + zona-octeto(lee + 1)
    add 2 to lee.

leer-4.
    move 0 to leido-32
    move zona-octeto(lee) to leido-octeto(4)
    move zona-octeto(lee + 1) to leido-octeto(3)
    move zona-octeto(lee + 2) to leido-octeto(2)
    move zona-octeto(lee + 3) to leido-octeto(1)
    add 4 to lee.

buscar-codigo.
    move jx-ini to lee
    if zona-texto(lee:2) = x"FF4F"
        move lee to codigo-ini
        move jx-fin to codigo-fin
        exit paragraph
    end-if
    move jx-fin to cajas-fin
    perform until lee + 8 > cajas-fin
        perform leer-caja
        evaluate caja-tipo
            when "jp2h"
                continue
            when "ihdr"
                move caja-fin to lee
            when "colr"
                perform leer-caja-color
                move caja-fin to lee
            when "pclr"
                perform leer-caja-paleta
                move caja-fin to lee
            when "cmap"
                perform leer-caja-mapa
                move caja-fin to lee
            when "cdef"
                perform leer-caja-canales
                move caja-fin to lee
            when "jp2c"
                move lee to codigo-ini
                compute codigo-fin = caja-fin - 1
                exit perform
            when other
                move caja-fin to lee
        end-evaluate
    end-perform
    if codigo-ini = 0
        perform varying lee from jx-ini by 1 until lee + 4 > jx-fin
            if zona-texto(lee:4) = x"FF4FFF51"
                move lee to codigo-ini
                move jx-fin to codigo-fin
                exit perform
            end-if
        end-perform
    end-if.

*> El contenido de jp2h son otras cajas: se entra en ella sin mas.
leer-caja.
    move lee to a
    perform leer-4
    move leido-32 to caja-largo
    move zona-texto(lee:4) to caja-tipo
    add 4 to lee
    if caja-largo = 1
        add 4 to lee
        perform leer-4
        move leido-32 to caja-largo
    end-if
    if caja-largo = 0
        compute caja-largo = cajas-fin + 1 - a
    end-if
    compute caja-fin = a + caja-largo
    if caja-fin > cajas-fin + 1 or caja-fin < lee
        compute caja-fin = cajas-fin + 1
    end-if.

leer-caja-color.
    perform leer-1
    move leido-8 to num
    add 2 to lee
    if num = 1 and jx-color = 0
        perform leer-4
        move leido-32 to jx-color
    end-if.

leer-caja-paleta.
    perform leer-2
    move leido-16 to paleta-n
    perform leer-1
    move leido-8 to paleta-columnas
    if paleta-n > 1024 or paleta-columnas > 16 or paleta-columnas = 0
        move 0 to paleta-n
        exit paragraph
    end-if
    perform varying num from 1 by 1 until num > paleta-columnas
        perform leer-1
        compute paleta-bit(num) = function mod(leido-8 128) + 1
    end-perform
    perform varying cuenta from 1 by 1 until cuenta > paleta-n
        perform varying num from 1 by 1 until num > paleta-columnas
            if paleta-bit(num) > 8
                perform leer-2
                compute paleta-valor(num cuenta) =
                    leido-16 / 2 ** (paleta-bit(num) - 8)
            else
                perform leer-1
                compute paleta-valor(num cuenta) rounded =
                    leido-8 * 255 / (2 ** paleta-bit(num) - 1)
            end-if
        end-perform
    end-perform.

leer-caja-mapa.
    perform until lee + 4 > caja-fin or mapa-n = 16
        add 1 to mapa-n
        perform leer-2
        compute mapa-comp(mapa-n) = leido-16 + 1
        perform leer-1
        move leido-8 to mapa-usa(mapa-n)
        perform leer-1
        compute mapa-columna(mapa-n) = leido-8 + 1
    end-perform.

leer-caja-canales.
    add 2 to lee
    perform until lee + 6 > caja-fin or definidos-n = 16
        add 1 to definidos-n
        perform leer-2
        compute def-canal(definidos-n) = leido-16 + 1
        perform leer-2
        move leido-16 to def-tipo(definidos-n)
        perform leer-2
        move leido-16 to def-lugar(definidos-n)
    end-perform.

*> ============================================================ Cabeceras
*> Recorre las marcas y apunta donde esta cada parte de tesela.
leer-cabecera.
    initialize parametros
    move 0 to comps-n
    compute lee = codigo-ini + 2
    perform until lee + 2 > codigo-fin
        perform leer-2
        move leido-16 to marca
        if marca = 65497
            exit perform
        end-if
        if marca = 65424
            perform apuntar-parte
        else
            if marca < 65280
                exit perform
            end-if
            move lee to marca-fin
            perform leer-2
            add leido-16 to marca-fin
            if marca = 65361
                perform leer-tamano
            else
                perform leer-marca
            end-if
            move marca-fin to lee
        end-if
    end-perform
    if comps-n = 0
        move "JPEG 2000 sin cabecera" to jx-detalle
        perform fallar
    end-if.

leer-tamano.
    add 2 to lee
    perform leer-4
    move leido-32 to im-x1
    perform leer-4
    move leido-32 to im-y1
    perform leer-4
    move leido-32 to im-x0
    perform leer-4
    move leido-32 to im-y0
    perform leer-4
    move leido-32 to te-ancho
    perform leer-4
    move leido-32 to te-alto
    perform leer-4
    move leido-32 to te-x
    perform leer-4
    move leido-32 to te-y
    perform leer-2
    move leido-16 to comps-n
    if comps-n < 1 or comps-n > max-comp or im-x1 <= im-x0
            or im-y1 <= im-y0 or te-ancho = 0 or te-alto = 0
            or im-x1 - im-x0 > 65000 or im-y1 - im-y0 > 65000
            or te-x > im-x0 or te-y > im-y0
        move "medidas JPEG 2000 no admitidas" to jx-detalle
        perform fallar
    end-if
    perform varying ic from 1 by 1 until ic > comps-n
        perform leer-1
        divide leido-8 by 128 giving cp-signo(ic) remainder cp-bits(ic)
        add 1 to cp-bits(ic)
        perform leer-1
        move leido-8 to cp-rx(ic)
        perform leer-1
        move leido-8 to cp-ry(ic)
        if cp-rx(ic) = 0 or cp-ry(ic) = 0 or cp-bits(ic) > 16
            move "componentes JPEG 2000 no admitidos" to jx-detalle
            perform fallar
        end-if
    end-perform
    compute te-columnas = function integer(
        (im-x1 - te-x + te-ancho - 1) / te-ancho)
    compute te-filas = function integer(
        (im-y1 - te-y + te-alto - 1) / te-alto).

apuntar-parte.
    compute a = lee - 2
    add 2 to lee
    if partes-n >= 70000
        move codigo-fin to lee
        exit paragraph
    end-if
    add 1 to partes-n
    perform leer-2
    move leido-16 to pt-tesela(partes-n)
    perform leer-4
    add 2 to lee
    move lee to pt-ini(partes-n)
    compute pt-fin(partes-n) = a + leido-32 - 1
    if leido-32 < 14 or pt-fin(partes-n) > codigo-fin
        move codigo-fin to pt-fin(partes-n)
    end-if
    compute lee = pt-fin(partes-n) + 1.

*> Marcas que valen tanto en la cabecera general como en la de tesela.
leer-marca.
    evaluate marca
        when 65362 perform leer-cod
        when 65363 perform leer-coc
        when 65372 perform leer-qcd
        when 65373 perform leer-qcc
        when 65374 perform leer-roi
        when 65375 perform leer-poc
        when 65376
        when 65377
            move "JPEG 2000 con cabeceras aparte, no admitido" to jx-detalle
            perform fallar
    end-evaluate.

leer-comp.
    if comps-n < 257
        perform leer-1
        compute ic = leido-8 + 1
    else
        perform leer-2
        compute ic = leido-16 + 1
    end-if
    if ic > comps-n
        move "componente JPEG 2000 inexistente" to jx-detalle
        perform fallar
    end-if.

leer-cod.
    perform leer-1
    move leido-8 to con-recintos
    perform leer-1
    move leido-8 to pm-orden
    perform leer-2
    move leido-16 to pm-capas
    perform leer-1
    move leido-8 to pm-mezcla
    move lee to a
    perform varying ic from 1 by 1 until ic > comps-n
        move a to lee
        if pm-coc(ic) = 0
            perform leer-estilo
        end-if
    end-perform.

leer-coc.
    perform leer-comp
    perform leer-1
    move leido-8 to con-recintos
    move 1 to pm-coc(ic)
    perform leer-estilo.

leer-estilo.
    perform leer-1
    move leido-8 to pm-niveles(ic)
    perform leer-1
    compute pm-xcb(ic) = function mod(leido-8 16) + 2
    perform leer-1
    compute pm-ycb(ic) = function mod(leido-8 16) + 2
    perform leer-1
    move leido-8 to pm-estilo(ic)
    perform leer-1
    move leido-8 to pm-entera(ic)
    if pm-niveles(ic) > 32 or pm-xcb(ic) + pm-ycb(ic) > 12
        move "parametros JPEG 2000 no validos" to jx-detalle
        perform fallar
    end-if
    perform varying num from 1 by 1 until num > pm-niveles(ic) + 1
        move 15 to pm-ppx(ic num) pm-ppy(ic num)
        if function mod(con-recintos 2) = 1
            perform leer-1
            divide leido-8 by 16 giving pm-ppy(ic num)
                remainder pm-ppx(ic num)
        end-if
    end-perform.

leer-qcd.
    move lee to a
    perform varying ic from 1 by 1 until ic > comps-n
        move a to lee
        if pm-qcc(ic) = 0
            perform leer-cuantos
        end-if
    end-perform.

leer-qcc.
    perform leer-comp
    move 1 to pm-qcc(ic)
    perform leer-cuantos.

leer-cuantos.
    perform leer-1
    divide leido-8 by 32 giving pm-guarda(ic) remainder pm-cuanta(ic)
    perform varying num from 1 by 1 until num > 97 or lee >= marca-fin
        if pm-cuanta(ic) = 0
            perform leer-1
            divide leido-8 by 8 giving pm-eps(ic num)
            move 0 to pm-mu(ic num)
        else
            perform leer-2
            divide leido-16 by 2048 giving pm-eps(ic num)
                remainder pm-mu(ic num)
        end-if
    end-perform.

leer-roi.
    perform leer-comp
    add 1 to lee
    perform leer-1
    move leido-8 to pm-roi(ic).

leer-poc.
    perform until lee + 7 > marca-fin or pm-cambios-n = 64
        add 1 to pm-cambios-n
        perform leer-1
        move leido-8 to pm-r0(pm-cambios-n)
        perform leer-1
        compute pm-c0(pm-cambios-n) = leido-8 + 1
        perform leer-2
        move leido-16 to pm-l1(pm-cambios-n)
        perform leer-1
        move leido-8 to pm-r1(pm-cambios-n)
        perform leer-1
        move leido-8 to pm-c1(pm-cambios-n)
        if pm-c1(pm-cambios-n) = 0
            move 256 to pm-c1(pm-cambios-n)
        end-if
        perform leer-1
        move leido-8 to pm-o(pm-cambios-n)
    end-perform.

*> Cuantas resoluciones sobran para el tamano que se va a dibujar.
decidir-resolucion.
    move 32 to otro
    perform varying ic from 1 by 1 until ic > comps-n
        if pm-niveles(ic) < otro
            move pm-niveles(ic) to otro
        end-if
    end-perform
    move 0 to quita
    perform until quita >= otro
        if (im-x1 - im-x0) / dos-a(quita + 2) < jx-quiere-w
                or (im-y1 - im-y0) / dos-a(quita + 2) < jx-quiere-h
            exit perform
        end-if
        add 1 to quita
    end-perform.

reservar-planos.
    move jx-sal to sale
    perform varying ic from 1 by 1 until ic > comps-n
        compute escalon = cp-rx(ic) * dos-a(quita + 1)
        compute cp-x0(ic) = function integer((im-x0 + escalon - 1) / escalon)
        compute cp-w(ic) = function integer((im-x1 + escalon - 1) / escalon)
            - cp-x0(ic)
        compute escalon = cp-ry(ic) * dos-a(quita + 1)
        compute cp-y0(ic) = function integer((im-y0 + escalon - 1) / escalon)
        compute cp-h(ic) = function integer((im-y1 + escalon - 1) / escalon)
            - cp-y0(ic)
        compute a = cp-w(ic)
        compute a = a * cp-h(ic)
        if sale + a > jx-tope or a <= 0
            move "JPEG 2000 demasiado grande" to jx-detalle
            perform fallar
        end-if
        move sale to cp-ini(ic)
        move low-values to zona-texto(sale:a)
        add a to sale
    end-perform
    move sale to jx-sigue
    move cp-w(1) to jx-w
    move cp-h(1) to jx-h.

*> ============================================================== Teselas
hacer-tesela.
    move parametros-generales to parametros
    perform varying ic from 1 by 1 until ic > comps-n
        move 0 to pm-coc(ic) pm-qcc(ic)
    end-perform
    perform juntar-partes
    if tesela >= te-columnas * te-filas
        exit paragraph
    end-if
    divide tesela by te-columnas giving iy remainder ix
    compute tx0 = function max(te-x + ix * te-ancho, im-x0)
    compute ty0 = function max(te-y + iy * te-alto, im-y0)
    compute tx1 = function min(te-x + (ix + 1) * te-ancho, im-x1)
    compute ty1 = function min(te-y + (iy + 1) * te-alto, im-y1)
    move 0 to recintos-n bloques-n tramos-n nodos-n co-pedido co-aux
    perform varying ic from 1 by 1 until ic > comps-n
        perform montar-componente
    end-perform
    move datos-tesela to dt
    move 0 to fin-paquetes
    if pm-cambios-n = 0
        move 1 to pm-cambios-n
        move 0 to pm-r0(1)
        move 1 to pm-c0(1)
        move pm-capas to pm-l1(1)
        move 33 to pm-r1(1)
        move comps-n to pm-c1(1)
        move pm-orden to pm-o(1)
    end-if
    perform varying vol from 1 by 1
            until vol > pm-cambios-n or fin-paquetes = 1
        perform leer-paquetes
    end-perform
    compute memoria = (co-pedido + co-aux + 8) * 4
    call "calloc" using by value memoria uno-largo returning puntero
    set address of coeficientes to puntero
    perform varying bk-i from 1 by 1 until bk-i > bloques-n
        if bk-primero(bk-i) > 0
                and bk-res(bk-i) <= pm-niveles(bk-comp(bk-i)) - quita
            perform hacer-bloque
        end-if
    end-perform
    perform varying ic from 1 by 1 until ic > comps-n
        perform deshacer-ondiculas
    end-perform
    perform mezclar-color
    perform varying ic from 1 by 1 until ic > comps-n
        perform guardar-componente
    end-perform
    set puntero to address of coeficientes
    call "free" using by value puntero.

*> Lee las cabeceras de las partes de la tesela y junta sus datos.
juntar-partes.
    move 0 to datos-n
    move jx-sigue to sale
    perform varying cual from pt-i by 1 until cual > partes-n
        if pt-tesela(cual) = tesela
            move -1 to pt-tesela(cual)
            move pt-ini(cual) to lee
            perform until lee + 2 > pt-fin(cual)
                perform leer-2
                move leido-16 to marca
                if marca = 65427 or marca < 65280
                    exit perform
                end-if
                move lee to marca-fin
                perform leer-2
                add leido-16 to marca-fin
                perform leer-marca
                move marca-fin to lee
            end-perform
            compute b = pt-fin(cual) - lee + 1
            if b > 0
                add 1 to datos-n
                if datos-n = 1
                    move lee to datos-tesela
                    compute dt-fin = lee + b - 1
                    move b to c
                else
                    if sale + c + b > jx-tope - 100000
                        move "JPEG 2000 demasiado grande" to jx-detalle
                        perform fallar
                    end-if
                    if datos-n = 2
                        move zona-texto(datos-tesela:c) to zona-texto(sale:c)
                        move sale to datos-tesela
                    end-if
                    move zona-texto(lee:b) to zona-texto(sale + c:b)
                    add b to c
                    compute dt-fin = sale + c - 1
                end-if
            end-if
        end-if
    end-perform
    if datos-n = 0
        move 1 to datos-tesela
        move 0 to dt-fin
    end-if
    move sale to seg-copia
    if datos-n > 1
        compute seg-copia = dt-fin + 1
    end-if.

*> Resoluciones, bandas, recintos y bloques de un componente.
montar-componente.
    move pm-niveles(ic) to niveles
    if niveles < quita
        move "tesela JPEG 2000 con menos resoluciones" to jx-detalle
        perform fallar
    end-if
    compute tc-x0 = function integer((tx0 + cp-rx(ic) - 1) / cp-rx(ic))
    compute tc-x1 = function integer((tx1 + cp-rx(ic) - 1) / cp-rx(ic))
    compute tc-y0 = function integer((ty0 + cp-ry(ic) - 1) / cp-ry(ic))
    compute tc-y1 = function integer((ty1 + cp-ry(ic) - 1) / cp-ry(ic))
    move 0 to tc-coma(ic)
    if pm-entera(ic) = 0
        compute tc-coma(ic) = 21 - cp-bits(ic)
    end-if
    perform varying ir from 0 by 1 until ir > niveles
        compute escalon = dos-a(niveles - ir + 1)
        compute rs-x0(ic ir + 1) =
            function integer((tc-x0 + escalon - 1) / escalon)
        compute rs-x1(ic ir + 1) =
            function integer((tc-x1 + escalon - 1) / escalon)
        compute rs-y0(ic ir + 1) =
            function integer((tc-y0 + escalon - 1) / escalon)
        compute rs-y1(ic ir + 1) =
            function integer((tc-y1 + escalon - 1) / escalon)
    end-perform
    compute num = niveles - quita + 1
    compute tc-ancho(ic) = rs-x1(ic num) - rs-x0(ic num)
    compute tc-alto(ic) = rs-y1(ic num) - rs-y0(ic num)
    move co-pedido to tc-ini(ic)
    compute a = tc-ancho(ic)
    compute a = a * tc-alto(ic)
    add a to co-pedido
    if a > co-aux
        move a to co-aux
    end-if
    if co-pedido + co-aux > max-muestras
        move "JPEG 2000 demasiado grande" to jx-detalle
        perform fallar
    end-if
    perform varying ir from 0 by 1 until ir > niveles
        perform montar-bandas
        perform montar-recintos
    end-perform.

montar-bandas.
    move 3 to bandas-n
    compute escalon = dos-a(niveles - ir + 2)
    if ir = 0
        move 1 to bandas-n
        compute escalon = dos-a(niveles + 1)
    end-if
    perform varying ib from 1 by 1 until ib > bandas-n
        move ib to bd-tipo(ic ir + 1 ib)
        move 0 to a b
        if ir = 0
            move 0 to bd-tipo(ic 1 1)
        else
            if ib not = 2
                compute a = escalon / 2
            end-if
            if ib not = 1
                compute b = escalon / 2
            end-if
        end-if
        compute bd-x0(ic ir + 1 ib) =
            function integer((tc-x0 - a + escalon - 1) / escalon)
        compute bd-x1(ic ir + 1 ib) =
            function integer((tc-x1 - a + escalon - 1) / escalon)
        compute bd-y0(ic ir + 1 ib) =
            function integer((tc-y0 - b + escalon - 1) / escalon)
        compute bd-y1(ic ir + 1 ib) =
            function integer((tc-y1 - b + escalon - 1) / escalon)
*>      Las bandas altas van a la derecha y debajo de la resolucion menor.
        move tc-ini(ic) to bd-lugar(ic ir + 1 ib)
        if ir > 0 and ib not = 2
            compute bd-lugar(ic ir + 1 ib) = bd-lugar(ic ir + 1 ib)
                + rs-x1(ic ir) - rs-x0(ic ir)
        end-if
        if ir > 0 and ib not = 1
            compute bd-lugar(ic ir + 1 ib) = bd-lugar(ic ir + 1 ib)
                + (rs-y1(ic ir) - rs-y0(ic ir)) * tc-ancho(ic)
        end-if
        perform medir-banda
    end-perform.

*> bd-paso lleva 16 bits de fraccion, y la mitad por como se guarda mag.
medir-banda.
    move 1 to num
    if ir > 0
        compute num = (ir - 1) * 3 + ib + 1
    end-if
    if pm-cuanta(ic) = 1
        move pm-eps(ic 1) to otro
        if ir > 1
            compute otro = otro - ir + 1
        end-if
        move pm-mu(ic 1) to cuenta
    else
        move pm-eps(ic num) to otro
        move pm-mu(ic num) to cuenta
    end-if
    compute bd-planos(ic ir + 1 ib) = pm-guarda(ic) + otro - 1 + pm-roi(ic)
    if pm-entera(ic) = 1
        move 32768 to bd-paso(ic ir + 1 ib)
    else
        move cp-bits(ic) to num
        if ir > 0
            add 1 to num
            if ib = 3
                add 1 to num
            end-if
        end-if
        compute bd-paso(ic ir + 1 ib) = (2048 + cuenta)
            * 2 ** (num - otro + 4 + tc-coma(ic))
    end-if.

montar-recintos.
    move pm-ppx(ic ir + 1) to ppx
    move pm-ppy(ic ir + 1) to ppy
    compute px0 = function integer(rs-x0(ic ir + 1) / dos-a(ppx + 1))
    compute py0 = function integer(rs-y0(ic ir + 1) / dos-a(ppy + 1))
    move 0 to px-n py-n
    if rs-x1(ic ir + 1) > rs-x0(ic ir + 1)
        compute px-n = function integer((rs-x1(ic ir + 1)
            + dos-a(ppx + 1) - 1) / dos-a(ppx + 1)) - px0
    end-if
    if rs-y1(ic ir + 1) > rs-y0(ic ir + 1)
        compute py-n = function integer((rs-y1(ic ir + 1)
            + dos-a(ppy + 1) - 1) / dos-a(ppy + 1)) - py0
    end-if
    if recintos-n + px-n * py-n > max-recintos
        move "demasiados recintos JPEG 2000" to jx-detalle
        perform fallar
    end-if
    if ir > 0
        subtract 1 from ppx
        subtract 1 from ppy
    end-if
    if ppx < 0 or ppy < 0
        move "recintos JPEG 2000 no validos" to jx-detalle
        perform fallar
    end-if
    compute xcb = function min(pm-xcb(ic) ppx)
    compute ycb = function min(pm-ycb(ic) ppy)
    move dos-a(xcb + 1) to lado-x
    move dos-a(ycb + 1) to lado-y
    perform varying iy from 0 by 1 until iy >= py-n
        perform varying ix from 0 by 1 until ix >= px-n
            add 1 to recintos-n
            move ic to rc-comp(recintos-n)
            move ir to rc-res(recintos-n)
            move 0 to rc-capa(recintos-n)
            perform situar-recinto
            perform varying ib from 1 by 1 until ib > 3
                move 0 to rc-ancho(recintos-n ib) rc-alto(recintos-n ib)
                if ib <= bandas-n
                    perform montar-bloques
                end-if
            end-perform
        end-perform
    end-perform.

*> Esquina del recinto en la imagen: es lo que ordena los paquetes.
situar-recinto.
    compute a = (px0 + ix) * dos-a(pm-ppx(ic ir + 1) + 1)
        * dos-a(niveles - ir + 1) * cp-rx(ic)
    compute b = (py0 + iy) * dos-a(pm-ppy(ic ir + 1) + 1)
        * dos-a(niveles - ir + 1) * cp-ry(ic)
    if a < tx0
        move tx0 to a
    end-if
    if b < ty0
        move ty0 to b
    end-if
    compute rc-clave-1(recintos-n) = b * 4294967296 + a.

montar-bloques.
    compute bx0 = function max((px0 + ix) * dos-a(ppx + 1)
        bd-x0(ic ir + 1 ib))
    compute by0 = function max((py0 + iy) * dos-a(ppy + 1)
        bd-y0(ic ir + 1 ib))
    compute bx1 = function min((px0 + ix + 1) * dos-a(ppx + 1)
        bd-x1(ic ir + 1 ib))
    compute by1 = function min((py0 + iy + 1) * dos-a(ppy + 1)
        bd-y1(ic ir + 1 ib))
    if bx1 <= bx0 or by1 <= by0
        exit paragraph
    end-if
    compute gx0 = function integer(bx0 / lado-x)
    compute gy0 = function integer(by0 / lado-y)
    compute gx1 = function integer((bx1 + lado-x - 1) / lado-x)
    compute gy1 = function integer((by1 + lado-y - 1) / lado-y)
    compute arbol-ancho = gx1 - gx0
    compute arbol-alto = gy1 - gy0
    move arbol-ancho to rc-ancho(recintos-n ib)
    move arbol-alto to rc-alto(recintos-n ib)
    if bloques-n + arbol-ancho * arbol-alto > max-bloques
        move "demasiados bloques JPEG 2000" to jx-detalle
        perform fallar
    end-if
    compute rc-bloque(recintos-n ib) = bloques-n + 1
    perform crear-arbol
    move arbol to rc-entra(recintos-n ib)
    perform crear-arbol
    move arbol to rc-ceros(recintos-n ib)
    perform varying jy from gy0 by 1 until jy >= gy1
        perform varying jx from gx0 by 1 until jx >= gx1
            add 1 to bloques-n
            initialize bk(bloques-n)
            move ic to bk-comp(bloques-n)
            move ir to bk-res(bloques-n)
            move ib to bk-banda(bloques-n)
            compute a = jx * lado-x
            compute b = a + lado-x
            if a < bx0
                move bx0 to a
            end-if
            if b > bx1
                move bx1 to b
            end-if
            compute bk-w(bloques-n) = b - a
            compute bk-lugar(bloques-n) = bd-lugar(ic ir + 1 ib)
                + a - bd-x0(ic ir + 1 ib)
            compute a = jy * lado-y
            compute b = a + lado-y
            if a < by0
                move by0 to a
            end-if
            if b > by1
                move by1 to b
            end-if
            compute bk-h(bloques-n) = b - a
            compute bk-lugar(bloques-n) = bk-lugar(bloques-n)
                + (a - bd-y0(ic ir + 1 ib)) * tc-ancho(ic)
        end-perform
    end-perform.

*> Arbol de etiquetas: cada nodo cubre dos por dos del nivel de abajo.
crear-arbol.
    compute arbol = nodos-n + 1
    move arbol-ancho to nivel-w
    move arbol-alto to nivel-h
    perform forever
        if nodos-n + nivel-w * nivel-h > max-nodos
            move "demasiados bloques JPEG 2000" to jx-detalle
            perform fallar
        end-if
        move nodos-n to nivel-base
        compute nivel-sigue = nodos-n + nivel-w * nivel-h
        perform varying fila from 0 by 1 until fila >= nivel-h
            divide fila by 2 giving num
            compute num = num * function integer((nivel-w + 1) / 2)
            perform varying columna from 0 by 1 until columna >= nivel-w
                add 1 to nodos-n
                move 9999 to nd-valor(nodos-n)
                move 0 to nd-bajo(nodos-n) nd-padre(nodos-n)
                if nivel-w > 1 or nivel-h > 1
                    divide columna by 2 giving otro
                    compute nd-padre(nodos-n) = nivel-sigue + num + otro + 1
                end-if
            end-perform
        end-perform
        if nivel-w <= 1 and nivel-h <= 1
            exit perform
        end-if
        compute nivel-w = (nivel-w + 1) / 2
        compute nivel-h = (nivel-h + 1) / 2
    end-perform.

*> ============================================================= Paquetes
leer-paquetes.
    move pm-o(vol) to orden
    move pm-r0(vol) to rs-desde
    compute rs-hasta = pm-r1(vol) - 1
    move pm-c0(vol) to cp-desde
    move pm-c1(vol) to cp-hasta
    move pm-l1(vol) to capas-hasta
    if capas-hasta > pm-capas
        move pm-capas to capas-hasta
    end-if
    perform ordenar-recintos
    evaluate orden
        when 0
            perform varying capa from 0 by 1
                    until capa >= capas-hasta or fin-paquetes = 1
                perform varying cual from 1 by 1
                        until cual > recintos-n or fin-paquetes = 1
                    move oc(cual) to re-i
                    perform quiza-paquete
                end-perform
            end-perform
        when 1
            perform varying ir from rs-desde by 1
                    until ir > rs-hasta or ir > 32 or fin-paquetes = 1
                perform varying capa from 0 by 1
                        until capa >= capas-hasta or fin-paquetes = 1
                    perform varying cual from 1 by 1
                            until cual > recintos-n or fin-paquetes = 1
                        move oc(cual) to re-i
                        if rc-res(re-i) = ir
                            perform quiza-paquete
                        end-if
                    end-perform
                end-perform
            end-perform
        when other
            perform varying cual from 1 by 1
                    until cual > recintos-n or fin-paquetes = 1
                move oc(cual) to re-i
                perform varying capa from 0 by 1
                        until capa >= capas-hasta or fin-paquetes = 1
                    perform quiza-paquete
                end-perform
            end-perform
    end-evaluate.

quiza-paquete.
    if rc-capa(re-i) = capa and rc-res(re-i) >= rs-desde
            and rc-res(re-i) <= rs-hasta and rc-comp(re-i) >= cp-desde
            and rc-comp(re-i) <= cp-hasta
        perform leer-paquete
        add 1 to rc-capa(re-i)
    end-if.

*> Mezcla de menor a mayor. Los recintos ya estan por componente,
*> resolucion y posicion, y la mezcla respeta ese orden a igual clave.
ordenar-recintos.
    perform varying re-i from 1 by 1 until re-i > recintos-n
        move re-i to oc(re-i)
        evaluate orden
            when 0
            when 1
                compute rc-clave-2(re-i) = rc-res(re-i) * 100 + rc-comp(re-i)
            when 2
                move rc-res(re-i) to rc-clave-2(re-i)
            when 4
                move rc-comp(re-i) to rc-clave-2(re-i)
            when other
                move 0 to rc-clave-2(re-i)
        end-evaluate
    end-perform
    move 1 to mz-tramo
    perform until mz-tramo >= recintos-n
        move 1 to mz-d
        move 1 to mz-a
        perform until mz-a > recintos-n
            compute mz-b = mz-a + mz-tramo
            move mz-b to mz-fa
            compute mz-fb = mz-b + mz-tramo
            if mz-fa > recintos-n + 1
                compute mz-fa = recintos-n + 1
                move mz-fa to mz-b
            end-if
            if mz-fb > recintos-n + 1
                compute mz-fb = recintos-n + 1
            end-if
            perform until mz-a >= mz-fa and mz-b >= mz-fb
                perform decidir-mezcla
                if mz-toma = 1
                    move oc(mz-a) to ox(mz-d)
                    add 1 to mz-a
                else
                    move oc(mz-b) to ox(mz-d)
                    add 1 to mz-b
                end-if
                add 1 to mz-d
            end-perform
            move mz-fb to mz-a
        end-perform
        compute memoria = recintos-n * 4
        move orden-aux(1:memoria) to orden-recintos(1:memoria)
        add mz-tramo to mz-tramo
    end-perform.

decidir-mezcla.
    move 1 to mz-toma
    if mz-b >= mz-fb
        exit paragraph
    end-if
    if mz-a >= mz-fa
        move 2 to mz-toma
        exit paragraph
    end-if
    if rc-clave-2(oc(mz-b)) < rc-clave-2(oc(mz-a))
        move 2 to mz-toma
    end-if
    if orden > 1 and rc-clave-2(oc(mz-b)) = rc-clave-2(oc(mz-a))
            and rc-clave-1(oc(mz-b)) < rc-clave-1(oc(mz-a))
        move 2 to mz-toma
    end-if.

*> Bits de la cabecera: tras un FF, el primer bit del siguiente no cuenta.
leer-bit-cabecera.
    if hb-n = 0
        move 8 to hb-n
        if hb-octeto = 255
            move 7 to hb-n
        end-if
        move 0 to hb-octeto
        if dt <= dt-fin
            move zona-octeto(dt) to hb-octeto
        else
            move 1 to fin-paquetes
        end-if
        add 1 to dt
    end-if
    move bit-de(hb-octeto + 1 9 - hb-n) to hb-bit
    subtract 1 from hb-n.

leer-bits-cabecera.
    move 0 to hb-valor
    perform hb-pedidos times
        perform leer-bit-cabecera
        add hb-valor to hb-valor
        add hb-bit to hb-valor
    end-perform.

leer-paquete.
    if dt > dt-fin
        move 1 to fin-paquetes
        exit paragraph
    end-if
    if zona-octeto(dt) = 255 and zona-octeto(dt + 1) = 145
        add 6 to dt
    end-if
    move 0 to hb-n hb-octeto
    compute tr-a = tramos-n + 1
    perform leer-bit-cabecera
    if hb-bit = 1
        perform varying ib from 1 by 1 until ib > 3
            compute arbol-tope = rc-ancho(re-i ib) * rc-alto(re-i ib)
            perform varying jx from 0 by 1
                    until jx >= rc-ancho(re-i ib) * rc-alto(re-i ib)
                    or fin-paquetes = 1
                perform leer-cabecera-bloque
            end-perform
        end-perform
    end-if
    if hb-octeto = 255
        add 1 to dt
    end-if
    if dt < dt-fin
        if zona-octeto(dt) = 255 and zona-octeto(dt + 1) = 146
            add 2 to dt
        end-if
    end-if
    perform varying tr-i from tr-a by 1 until tr-i > tramos-n
        move dt to tr-ini(tr-i)
        add tr-largo(tr-i) to dt
        if dt > dt-fin + 1
            move 1 to fin-paquetes
            compute tr-largo(tr-i) =
                function max(0 dt-fin + 1 - tr-ini(tr-i))
        end-if
    end-perform.

leer-cabecera-bloque.
    compute bk-i = rc-bloque(re-i ib) + jx
    if bk-dentro(bk-i) = 0
        compute arbol-hoja = rc-entra(re-i ib) + jx
        compute arbol-tope = capa + 1
        perform mirar-arbol
        move arbol-si to hb-bit
    else
        perform leer-bit-cabecera
    end-if
    if hb-bit = 0
        exit paragraph
    end-if
    if bk-dentro(bk-i) = 0
        move 1 to bk-dentro(bk-i)
        move 3 to bk-largo(bk-i)
        compute arbol-hoja = rc-ceros(re-i ib) + jx
        move 0 to arbol-si
        perform varying arbol-tope from 1 by 1
                until arbol-si = 1 or arbol-tope > 80
            perform mirar-arbol
        end-perform
        compute bk-ceros(bk-i) = arbol-tope - 2
    end-if
    perform leer-pasadas
    perform forever
        perform leer-bit-cabecera
        if hb-bit = 0 or fin-paquetes = 1
            exit perform
        end-if
        add 1 to bk-largo(bk-i)
    end-perform
    perform until pasadas <= 0
        perform leer-largo
    end-perform.

*> arbol-si = 1 si el valor de la hoja es menor que arbol-tope.
mirar-arbol.
    move 0 to pila-n arbol-bajo
    move arbol-hoja to num
    perform until num = 0
        add 1 to pila-n
        move num to pila-nodo(pila-n)
        move nd-padre(num) to num
    end-perform
    perform varying pila-n from pila-n by -1 until pila-n = 0
        move pila-nodo(pila-n) to num
        if arbol-bajo < nd-bajo(num)
            move nd-bajo(num) to arbol-bajo
        end-if
        perform until arbol-bajo >= arbol-tope
                or arbol-bajo >= nd-valor(num)
            perform leer-bit-cabecera
            if hb-bit = 1
                move arbol-bajo to nd-valor(num)
            else
                add 1 to arbol-bajo
            end-if
        end-perform
        move arbol-bajo to nd-bajo(num)
    end-perform
    move 0 to arbol-si
    if nd-valor(num) < arbol-tope
        move 1 to arbol-si
    end-if.

leer-pasadas.
    move 1 to pasadas
    perform leer-bit-cabecera
    if hb-bit = 0
        exit paragraph
    end-if
    move 2 to pasadas
    perform leer-bit-cabecera
    if hb-bit = 0
        exit paragraph
    end-if
    move 2 to hb-pedidos
    perform leer-bits-cabecera
    compute pasadas = 3 + hb-valor
    if hb-valor < 3
        exit paragraph
    end-if
    move 5 to hb-pedidos
    perform leer-bits-cabecera
    compute pasadas = 6 + hb-valor
    if hb-valor < 31
        exit paragraph
    end-if
    move 7 to hb-pedidos
    perform leer-bits-cabecera
    compute pasadas = 37 + hb-valor.

*> Un segmento es un tramo aritmetico entero. Normalmente hay uno por
*> bloque, salvo que se corte en cada pasada o haya pasadas sin comprimir.
leer-largo.
    if bk-segmento(bk-i) = 0 or bk-pasadas(bk-i) >= bk-tope(bk-i)
        move pm-estilo(rc-comp(re-i)) to num
        perform desmenuzar-estilo
        evaluate true
            when estilo-bit(3) = 1
                move 1 to bk-tope(bk-i)
            when estilo-bit(1) = 1
                evaluate true
                    when bk-segmento(bk-i) = 0
                        move 10 to bk-tope(bk-i)
                    when bk-tope(bk-i) = 2
                        move 1 to bk-tope(bk-i)
                    when other
                        move 2 to bk-tope(bk-i)
                end-evaluate
            when other
                move 9999 to bk-tope(bk-i)
        end-evaluate
        add 1 to bk-segmento(bk-i)
        move 0 to bk-pasadas(bk-i)
    end-if
    compute ahora-pasan = bk-tope(bk-i) - bk-pasadas(bk-i)
    if ahora-pasan > pasadas
        move pasadas to ahora-pasan
    end-if
    move bk-largo(bk-i) to hb-pedidos
    move ahora-pasan to num
    perform until num < 2
        divide 2 into num
        add 1 to hb-pedidos
    end-perform
    if hb-pedidos > 31 or tramos-n >= max-tramos
        move 1 to fin-paquetes
        move 0 to pasadas
        exit paragraph
    end-if
    perform leer-bits-cabecera
    add ahora-pasan to bk-pasadas(bk-i)
    subtract ahora-pasan from pasadas
    add 1 to tramos-n
    move hb-valor to tr-largo(tramos-n)
    move ahora-pasan to tr-pasadas(tramos-n)
    move bk-segmento(bk-i) to tr-segmento(tramos-n)
    move 0 to tr-sigue(tramos-n)
    if bk-primero(bk-i) = 0
        move tramos-n to bk-primero(bk-i)
    else
        move tramos-n to tr-sigue(bk-ultimo(bk-i))
    end-if
    move tramos-n to bk-ultimo(bk-i).

*> 1 sin comprimir, 2 reiniciar, 3 cortar, 4 causal, 6 marcas de control.
desmenuzar-estilo.
    perform varying otro from 1 by 1 until otro > 8
        divide num by 2 giving num remainder estilo-bit(otro)
    end-perform.

*> ============================================================== Bloques
hacer-bloque.
    move bk-w(bk-i) to bw
    move bk-h(bk-i) to bh
    move bk-comp(bk-i) to ic
    compute ir = bk-res(bk-i) + 1
    move bk-banda(bk-i) to ib
    move pm-estilo(ic) to num
    perform desmenuzar-estilo
    move estilo-bit(4) to causal
    if bw not = vecindad-w or bh not = vecindad-h
            or causal not = vecindad-causal
        perform preparar-vecindad
    end-if
    evaluate bd-tipo(ic ir ib)
        when 1     move 2 to zc-i
        when 3     move 3 to zc-i
        when other move 1 to zc-i
    end-evaluate
    compute k-total = bw * bh
    compute grupos-llenos = function integer(bh / 4) * bw
    compute grupos = (k-total + 3) / 4
    move low-values to bloque-est bloque-vis bloque-ref bloque-sig bloque-mag
    move cx-inicio to cx-tabla
    compute plano = bd-planos(ic ir ib) - 1 - bk-ceros(bk-i)
    if plano > 29 or plano < 0
        exit paragraph
    end-if
    move 0 to pasada
    move bk-primero(bk-i) to tr-i
    perform until tr-i = 0 or plano < 0
        perform reunir-segmento
        perform hacer-pasadas
    end-perform
    perform guardar-bloque.

*> Copia seguidos los tramos de un segmento, que pueden venir de varias capas.
reunir-segmento.
    move tr-segmento(tr-i) to segmento
    move 0 to seg-pasadas
    move seg-copia to seg-ini
    perform until tr-i = 0
        if tr-segmento(tr-i) not = segmento
            exit perform
        end-if
        add tr-pasadas(tr-i) to seg-pasadas
        if tr-largo(tr-i) > 0 and seg-ini + tr-largo(tr-i) < jx-tope
            move zona-texto(tr-ini(tr-i):tr-largo(tr-i))
                to zona-texto(seg-ini:tr-largo(tr-i))
            add tr-largo(tr-i) to seg-ini
        end-if
        move tr-sigue(tr-i) to tr-i
    end-perform
    move seg-copia to mq-lugar
    compute mq-fin = seg-ini - 1.

*> La primera pasada es de limpieza. Luego se repiten: propagar, afinar y
*> limpiar, y tras cada limpieza se baja un plano.
hacer-pasadas.
    move 0 to crudo
    compute clase-pasada = function mod(pasada 3)
    if estilo-bit(1) = 1 and pasada >= 10 and clase-pasada not = 0
        move 1 to crudo
        move 0 to rw-n rw-octeto
    else
        perform iniciar-mq
    end-if
    perform seg-pasadas times
        if plano < 0
            exit perform
        end-if
        move dos-a(plano + 1) to medio
        compute medio-y-uno = medio * 3
        evaluate function mod(pasada 3)
            when 1
                perform pasada-propagar
            when 2
                perform pasada-afinar
            when other
                perform pasada-limpiar
                if estilo-bit(6) = 1
                    move 19 to cx-i
                    perform 4 times
                        perform leer-bit-mq
                    end-perform
                end-if
                subtract 1 from plano
                move low-values to bloque-vis
        end-evaluate
        if estilo-bit(2) = 1
            move cx-inicio to cx-tabla
        end-if
        add 1 to pasada
    end-perform.

leer-bit-crudo.
    if rw-n = 0
        move 8 to rw-n
        if rw-octeto = 255
            move 7 to rw-n
        end-if
        move 255 to rw-octeto
        if mq-lugar <= mq-fin
            move zona-octeto(mq-lugar) to rw-octeto
        end-if
        add 1 to mq-lugar
    end-if
    move bit-de(rw-octeto + 1 9 - rw-n) to mq-bit
    subtract 1 from rw-n.

*> Los que aun no tienen valor pero si algun vecino que lo tiene.
pasada-propagar.
    perform varying grupo from 1 by 1 until grupo > grupos
        if est-cuatro(grupo) not = 0
            compute k = grupo * 4 - 4
            perform 4 times
                add 1 to k
                if est(k) > 0 and est(k) < 64
                    if crudo = 1
                        perform leer-bit-crudo
                    else
                        move zc(zc-i est(k) + 1) to cx-i
                        perform leer-bit-mq
                    end-if
                    move 1 to vis(k)
                    if mq-bit = 1
                        perform dar-valor
                    end-if
                end-if
            end-perform
        end-if
    end-perform.

*> Un bit mas para los que ya tenian valor antes de este plano.
pasada-afinar.
    perform varying grupo from 1 by 1 until grupo > grupos
        if est-cuatro(grupo) not = 0
            compute k = grupo * 4 - 4
            perform 4 times
                add 1 to k
                if est(k) > 63
                    if vis(k) = 0
                        if crudo = 1
                            perform leer-bit-crudo
                        else
                            if ref(k) = 0
                                move 16 to cx-i
                                if est(k) = 64
                                    move 15 to cx-i
                                end-if
                                move 1 to ref(k)
                            else
                                move 17 to cx-i
                            end-if
                            perform leer-bit-mq
                        end-if
                        if mq-bit = 1
                            add medio to mag(k)
                        else
                            subtract medio from mag(k)
                        end-if
                    end-if
                end-if
            end-perform
        end-if
    end-perform.

*> El resto. Cuatro seguidos sin vecinos van con un solo simbolo.
pasada-limpiar.
    perform varying grupo from 1 by 1 until grupo > grupos
        compute k = grupo * 4 - 4
        move 4 to salto
        if est-cuatro(grupo) = 0 and grupo <= grupos-llenos
            move 18 to cx-i
            perform leer-bit-mq
            if mq-bit = 0
                move 0 to salto
            else
                move 19 to cx-i
                perform leer-bit-mq
                move mq-bit to kk
                add kk to kk
                perform leer-bit-mq
                add mq-bit to kk
                add kk to k
                add 1 to k
                perform dar-valor
                compute salto = 3 - kk
            end-if
        end-if
        perform salto times
            add 1 to k
            if est(k) < 64 and k <= k-total
                if vis(k) = 0
                    move zc(zc-i est(k) + 1) to cx-i
                    perform leer-bit-mq
                    if mq-bit = 1
                        perform dar-valor
                    end-if
                end-if
            end-if
        end-perform
    end-perform.

*> El coeficiente k toma su primer bit: se lee el signo y se avisa a los
*> vecinos.
dar-valor.
    if crudo = 1
        perform leer-bit-crudo
    else
        move signo(v-o(k)) to sh
        add signo(v-e(k)) to sh
        move signo(v-n(k)) to sv
        add signo(v-s(k)) to sv
        move sh to num
        add sh to num
        add num to num
        add sh to num
        add sv to num
        add 13 to num
        move sc-cx(num) to cx-i
        perform leer-bit-mq
        if sc-cambio(num) = 1
            if mq-bit = 1
                move 0 to mq-bit
            else
                move 1 to mq-bit
            end-if
        end-if
    end-if
    if mq-bit = 1
        move -1 to signo(k)
    else
        move 1 to signo(k)
    end-if
    move medio-y-uno to mag(k)
    add 64 to est(k)
    add 1 to est(v-o(k))
    add 1 to est(v-e(k))
    add 3 to est(a-n(k))
    add 3 to est(a-s(k))
    add 9 to est(a-no(k))
    add 9 to est(a-ne(k))
    add 9 to est(a-so(k))
    add 9 to est(a-se(k))
    move 0 to est(k-nadie) signo(k-nadie).

*> Donde estan los vecinos de cada coeficiente en el orden de recorrido.
*> Los de fuera van a k-nadie. Si es causal, la franja de abajo no cuenta.
preparar-vecindad.
    move bw to vecindad-w
    move bh to vecindad-h
    move causal to vecindad-causal
    move 0 to k
    perform varying franja from 0 by 4 until franja >= bh
        compute alto-franja = function min(4 bh - franja)
        perform varying columna from 0 by 1 until columna >= bw
            perform varying fila from franja by 1
                    until fila >= franja + alto-franja
                add 1 to k
                move k-nadie to v-o(k) v-e(k) v-n(k) v-s(k) a-n(k) a-s(k)
                    a-no(k) a-ne(k) a-so(k) a-se(k)
                if columna > 0
                    compute v-o(k) = k - alto-franja
                end-if
                if columna < bw - 1
                    compute v-e(k) = k + alto-franja
                end-if
                if fila > franja
                    compute v-n(k) = k - 1
                    move v-n(k) to a-n(k)
                    if columna > 0
                        compute a-no(k) = v-o(k) - 1
                    end-if
                    if columna < bw - 1
                        compute a-ne(k) = v-e(k) - 1
                    end-if
                else
                    if franja > 0
                        compute v-n(k) = (franja - 4) * bw + columna * 4 + 4
                        if causal = 0
                            move v-n(k) to a-n(k)
                            if columna > 0
                                compute a-no(k) = v-n(k) - 4
                            end-if
                            if columna < bw - 1
                                compute a-ne(k) = v-n(k) + 4
                            end-if
                        end-if
                    end-if
                end-if
                if fila < franja + alto-franja - 1
                    compute v-s(k) = k + 1
                    move v-s(k) to a-s(k)
                    if columna > 0
                        compute a-so(k) = v-o(k) + 1
                    end-if
                    if columna < bw - 1
                        compute a-se(k) = v-e(k) + 1
                    end-if
                else
                    if franja + 4 < bh
                        compute kk = function min(4 bh - franja - 4)
                        compute a-s(k) = (franja + 4) * bw + columna * kk + 1
                        if causal = 0
                            move a-s(k) to v-s(k)
                        end-if
                        if columna > 0
                            compute a-so(k) = a-s(k) - kk
                        end-if
                        if columna < bw - 1
                            compute a-se(k) = a-s(k) + kk
                        end-if
                    end-if
                end-if
            end-perform
        end-perform
    end-perform.

*> Multiplica por el paso de la banda y lo deja en su sitio.
guardar-bloque.
    move bd-paso(ic ir ib) to on-k
    move tc-ancho(ic) to on-paso
    move 0 to k
    if pm-roi(ic) > 0
        perform bajar-region
    end-if
    perform varying franja from 0 by 4 until franja >= bh
        compute alto-franja = function min(4 bh - franja)
        perform varying columna from 0 by 1 until columna >= bw
            compute on-a = bk-lugar(bk-i) + franja * on-paso + columna + 1
            perform alto-franja times
                add 1 to k
                if mag(k) not = 0
                    set t-p to address of en-nada(mag(k) * on-k + 1)
                    if signo(k) < 0
                        subtract t-medio from 0 giving co(on-a)
                    else
                        move t-medio to co(on-a)
                    end-if
                end-if
                add on-paso to on-a
            end-perform
        end-perform
    end-perform.

*> Region de interes: sus coeficientes vienen desplazados hacia arriba.
bajar-region.
    perform varying kk from 1 by 1 until kk > k-total
        if mag(kk) >= dos-a(pm-roi(ic) + 2)
            divide dos-a(pm-roi(ic) + 1) into mag(kk)
        end-if
    end-perform.

*> ============================================================ Ondiculas
*> Cada nivel junta cuatro bandas. Un eslabon suma a las muestras pares, o
*> a las impares, sus dos vecinas por una constante de 32 bits de fraccion:
*> 0,443506852, 0,882911075, 0,052980118 y 1,586134342. Las escalas son
*> 1,230174105 y su inversa.
deshacer-ondiculas.
    if pm-entera(ic) = 1
        move 2 to eslabones-n
        move -1073741824 to es-k(1)
        move 1073741824 to es-r(1)
        move 2147483648 to es-k(2)
        move 0 to es-r(2)
    else
        move 4 to eslabones-n
        move -1904847425 to es-k(1)
        move -3792074195 to es-k(2)
        move 227547877 to es-k(3)
        move 6812395126 to es-k(4)
        perform varying num from 1 by 1 until num > 4
            move 2147483648 to es-r(num)
        end-perform
        move 5283557549 to escala-baja
        move 3491349134 to escala-alta
    end-if
    move 0 to es-par(1) es-par(3)
    move 1 to es-par(2) es-par(4)
    move tc-ancho(ic) to on-paso
    if on-paso = 0 or tc-alto(ic) = 0
        exit paragraph
    end-if
    perform varying ir from 1 by 1 until ir > pm-niveles(ic) - quita
        perform subir-nivel
    end-perform.

subir-nivel.
    compute on-w = rs-x1(ic ir + 1) - rs-x0(ic ir + 1)
    compute on-h = rs-y1(ic ir + 1) - rs-y0(ic ir + 1)
    compute on-wl = rs-x1(ic ir) - rs-x0(ic ir)
    compute on-hl = rs-y1(ic ir) - rs-y0(ic ir)
    compute on-x0 = function mod(rs-x0(ic ir + 1) 2)
    compute on-y0 = function mod(rs-y0(ic ir + 1) 2)
    if on-w = 0 or on-h = 0
        exit paragraph
    end-if
    perform varying on-fila from 0 by 1 until on-fila >= on-h
        compute on-de = tc-ini(ic) + on-fila * on-paso
        perform fila-horizontal
        if on-fila < on-hl
            compute on-n = on-fila * 2 + on-y0
        else
            compute on-n = (on-fila - on-hl) * 2 + 1 - on-y0
        end-if
        compute on-a = co-pedido + on-n * on-w
        perform copiar-linea
    end-perform
    perform vertical
    move co-pedido to on-de
    move tc-ini(ic) to on-a
    move on-w to on-largo
    perform on-h times
        perform copiar-fila
        add on-w to on-de
        add on-paso to on-a
    end-perform.

*> Entrelaza las dos mitades de la fila en li y aplica los eslabones. La
*> primera muestra queda en li(5) si cae en par y en li(6) si en impar.
fila-horizontal.
    compute on-i = 5 + on-x0
    compute on-e = on-i + on-w
    if on-w = 1
        move co(on-de + 1) to li(on-i)
        if on-x0 = 1 and pm-entera(ic) = 1
            divide 2 into li(on-i)
        end-if
        exit paragraph
    end-if
    compute on-c = on-de + 1
    move 5 to on-n
    if on-x0 = 1
        move 7 to on-n
    end-if
    if pm-entera(ic) = 1
        perform on-wl times
            move co(on-c) to li(on-n)
            add 1 to on-c
            add 2 to on-n
        end-perform
    else
        perform on-wl times
            set t-p to address of
                en-nada(co(on-c) * escala-baja + medio-32 + 1)
            move t-alto to li(on-n)
            add 1 to on-c
            add 2 to on-n
        end-perform
    end-if
    move 6 to on-n
    compute on-largo = on-w - on-wl
    if pm-entera(ic) = 1
        perform on-largo times
            move co(on-c) to li(on-n)
            add 1 to on-c
            add 2 to on-n
        end-perform
    else
        perform on-largo times
            set t-p to address of
                en-nada(co(on-c) * escala-alta + medio-32 + 1)
            move t-alto to li(on-n)
            add 1 to on-c
            add 2 to on-n
        end-perform
    end-if
    perform varying num from 1 by 1 until num > eslabones-n
        move li(on-i + 1) to li(on-i - 1)
        move li(on-e - 2) to li(on-e)
        move es-k(num) to on-k
        move es-r(num) to on-r
        compute on-n = 5 + es-par(num)
        if on-n < on-i
            add 2 to on-n
        end-if
        perform until on-n >= on-e
            set t-p to address of en-nada(
                (li(on-n - 1) + li(on-n + 1)) * on-k + on-r + 1)
            add t-alto to li(on-n)
            add 2 to on-n
        end-perform
    end-perform.

copiar-linea.
    move on-i to on-n
    perform on-w times
        add 1 to on-a
        move li(on-n) to co(on-a)
        add 1 to on-n
    end-perform.

copiar-fila.
    move on-de to on-b
    move on-a to on-c
    perform on-largo times
        add 1 to on-b
        add 1 to on-c
        move co(on-b) to co(on-c)
    end-perform.

*> Lo mismo por columnas, pero de fila en fila. En el borde, la vecina que
*> falta es la del otro lado.
vertical.
    if on-h = 1
        if on-y0 = 1 and pm-entera(ic) = 1
            perform varying on-n from 1 by 1 until on-n > on-w
                divide 2 into co(co-pedido + on-n)
            end-perform
        end-if
        exit paragraph
    end-if
    if pm-entera(ic) = 0
        perform varying on-fila from 0 by 1 until on-fila >= on-h
            move escala-baja to on-k
            if function mod(on-fila + on-y0 2) = 1
                move escala-alta to on-k
            end-if
            compute on-a = co-pedido + on-fila * on-w + 1
            perform on-w times
                set t-p to address of
                    en-nada(co(on-a) * on-k + medio-32 + 1)
                move t-alto to co(on-a)
                add 1 to on-a
            end-perform
        end-perform
    end-if
    perform varying num from 1 by 1 until num > eslabones-n
        move es-k(num) to on-k
        move es-r(num) to on-r
        compute on-fila = function mod(es-par(num) + on-y0 2)
        perform varying on-fila from on-fila by 2 until on-fila >= on-h
            compute on-a = co-pedido + on-fila * on-w + 1
            compute on-b = on-a - on-w
            compute on-c = on-a + on-w
            if on-fila = 0
                move on-c to on-b
            end-if
            if on-fila = on-h - 1
                move on-b to on-c
            end-if
            move 0 to on-n
            perform on-w times
                set t-p to address of en-nada(
                    (co(on-b + on-n) + co(on-c + on-n)) * on-k + on-r + 1)
                add t-alto to co(on-a + on-n)
                add 1 to on-n
            end-perform
        end-perform
    end-perform.

*> ================================================================ Color
mezclar-color.
    if pm-mezcla = 0 or comps-n < 3
        exit paragraph
    end-if
    if tc-ancho(1) not = tc-ancho(2) or tc-ancho(1) not = tc-ancho(3)
            or tc-alto(1) not = tc-alto(2) or tc-alto(1) not = tc-alto(3)
        exit paragraph
    end-if
    compute on-a = tc-ini(1) + 1
    compute on-b = tc-ini(2) + 1
    compute on-c = tc-ini(3) + 1
    compute a = tc-ancho(1)
    compute a = a * tc-alto(1)
    if pm-entera(1) = 1
        perform a times
            set t-p to address of
                en-nada((co(on-b) + co(on-c)) * cuarto-32 + 1)
            move co(on-a) to v1
            subtract t-alto from v1
            move co(on-c) to v2
            add v1 to v2
            move co(on-b) to v3
            add v1 to v3
            move v2 to co(on-a)
            move v1 to co(on-b)
            move v3 to co(on-c)
            add 1 to on-a
            add 1 to on-b
            add 1 to on-c
        end-perform
    else
        perform a times
            move co(on-a) to v1
            move v1 to v2
            move v1 to v3
            set t-p to address of
                en-nada(co(on-c) * k-cr-r + medio-32 + 1)
            add t-alto to v1
            set t-p to address of en-nada(co(on-b) * k-cb-g
                + co(on-c) * k-cr-g + medio-32 + 1)
            add t-alto to v2
            set t-p to address of
                en-nada(co(on-b) * k-cb-b + medio-32 + 1)
            add t-alto to v3
            move v1 to co(on-a)
            move v2 to co(on-b)
            move v3 to co(on-c)
            add 1 to on-a
            add 1 to on-b
            add 1 to on-c
        end-perform
    end-if.

preparar-escala.
    if escala-bits = cp-bits(ic) and escala-cruda = jx-crudo
        exit paragraph
    end-if
    move cp-bits(ic) to escala-bits
    move jx-crudo to escala-cruda
    compute maximo = 2 ** cp-bits(ic) - 1
    perform varying num from 0 by 1 until num > maximo
        evaluate true
            when cp-bits(ic) = 8
                move num to escala-de(num + 1)
            when jx-crudo = 1
                compute escala-de(num + 1) = function min(num 255)
            when other
                compute escala-de(num + 1) rounded = num * 255 / maximo
        end-evaluate
    end-perform.

*> Quita la coma, centra, recorta y pasa a 8 bits.
guardar-componente.
    perform preparar-escala
    compute maximo = 2 ** cp-bits(ic) - 1
    compute centro = 2 ** (cp-bits(ic) - 1)
    compute factor = 2 ** (32 - tc-coma(ic))
    compute centro = centro * 4294967296
    if tc-coma(ic) > 0
        add medio-32 to centro
    end-if
    compute num = pm-niveles(ic) - quita + 1
    compute sale-fila = cp-ini(ic) + (rs-y0(ic num) - cp-y0(ic)) * cp-w(ic)
        + rs-x0(ic num) - cp-x0(ic)
    compute on-a = tc-ini(ic) + 1
    if tc-ancho(ic) = 0 or rs-x0(ic num) - cp-x0(ic) + tc-ancho(ic) > cp-w(ic)
            or rs-y0(ic num) - cp-y0(ic) + tc-alto(ic) > cp-h(ic)
        exit paragraph
    end-if
    perform tc-alto(ic) times
        move sale-fila to sale
        perform tc-ancho(ic) times
            set t-p to address of en-nada(co(on-a) * factor + centro + 1)
            if t-alto < 0
                move 0 to t-alto
            else
                if t-alto > maximo
                    move maximo to t-alto
                end-if
            end-if
            move escala-de(t-alto + 1) to zona-octeto(sale)
            add 1 to on-a
            add 1 to sale
        end-perform
        add cp-w(ic) to sale-fila
    end-perform.

*> Aplica la paleta y pone los canales en su orden, con el alfa al final.
ordenar-canales.
    move comps-n to canal
    perform varying ic from 1 by 1 until ic > comps-n
        move cp-ini(ic) to ax-ini(ic)
        move cp-w(ic) to ax-w(ic)
        move cp-h(ic) to ax-h(ic)
    end-perform
    if paleta-n > 0 and mapa-n > 0 and jx-crudo = 0
        perform aplicar-paleta
    end-if
    move 0 to jx-nc jx-hay-alfa
    if definidos-n = 0
        perform varying num from 1 by 1 until num > canal
            move ax(num) to jx-canal(num)
        end-perform
        move canal to jx-nc
        exit paragraph
    end-if
    perform varying num from 1 by 1 until num > canal
        perform varying otro from 1 by 1 until otro > definidos-n
            if def-tipo(otro) = 0 and def-lugar(otro) = num
                    and def-canal(otro) <= canal
                add 1 to jx-nc
                move ax(def-canal(otro)) to jx-canal(jx-nc)
                exit perform
            end-if
        end-perform
    end-perform
    perform varying otro from 1 by 1 until otro > definidos-n
        if def-tipo(otro) = 1 and def-canal(otro) <= canal
            move ax(def-canal(otro)) to jx-canal(jx-nc + 1)
            move 1 to jx-hay-alfa
            exit perform
        end-if
    end-perform
    if jx-nc = 0
        move ax(1) to jx-canal(1)
        move 1 to jx-nc
        move 0 to jx-hay-alfa
    end-if.

aplicar-paleta.
    perform varying num from 1 by 1 until num > mapa-n
        move mapa-comp(num) to ic
        if ic > comps-n or mapa-columna(num) > paleta-columnas
            exit paragraph
        end-if
        compute a = cp-w(ic)
        compute a = a * cp-h(ic)
        if jx-sigue + a > jx-tope
            exit paragraph
        end-if
    end-perform
    perform varying num from 1 by 1 until num > mapa-n
        move mapa-comp(num) to ic
        move cp-ini(ic) to b
        move cp-w(ic) to ax-w(num)
        move cp-h(ic) to ax-h(num)
        if mapa-usa(num) = 1
            compute a = cp-w(ic)
            compute a = a * cp-h(ic)
            move jx-sigue to ax-ini(num) c
            perform a times
                move 1 to otro
                add zona-octeto(b) to otro
                move paleta-valor(mapa-columna(num) otro) to zona-octeto(c)
                add 1 to b
                add 1 to c
            end-perform
            move c to jx-sigue
        else
            move b to ax-ini(num)
        end-if
    end-perform
    move mapa-n to canal.

end program jpx.

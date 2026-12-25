*> ======================================================= Zonas grandes
*> La zona guarda el fichero y, a continuacion, los datos descomprimidos.
01  zona                    based.
    05 doc                  pic x(268435456).
    05 doc-octetos redefines doc.
       10 doc-byte          binary-char unsigned occurs 268435456.
01  lienzo                  based.
    05 lienzo-texto         pic x(50331648).
    05 lienzo-octetos redefines lienzo-texto.
       10 lz                binary-char unsigned occurs 50331648.
01  mascaras                based.
    05 mk-texto             pic x(268435456).
    05 mk-octetos redefines mk-texto.
       10 mk                binary-char unsigned occurs 268435456.
*> obj-visto: 0 sin leer, positivo en uso, negativo libre (numero de seccion).
*> obj-cont: contenedor del objeto si esta comprimido.
01  objetos                 based.
    05 objeto               occurs 8000000.
       10 obj-pos           binary-double.
       10 obj-visto         binary-long.
       10 obj-cont          binary-long.
       10 obj-abierto       binary-long.
01  ruta                    based.
    05 ruta-tabla           pic x(96000000).
    05 ruta-puntos redefines ruta-tabla.
       10 ruta-punto        occurs 8000000.
          15 ruta-x         binary-long.
          15 ruta-y         binary-long.
          15 ruta-tipo      binary-long.
01  copia                   based.
    05 copia-tabla          pic x(96000000).
    05 copia-puntos redefines copia-tabla.
       10 copia-punto       occurs 8000000.
          15 copia-x        binary-long.
          15 copia-y        binary-long.
          15 copia-tipo     binary-long.
01  aristas                 based.
    05 una-arista           occurs 32000000.
       10 ar-x              binary-long.
       10 ar-fin            binary-long.
*>     Avance por subfila, con 16 bits de fraccion mas que ar-x.
       10 ar-dx-p           usage pointer.
       10 ar-giro           binary-long.
       10 ar-sig            binary-long.

78  max-doc                 value 536870912.
78  max-zona                value 1750000000.
78  max-mascara             value 268435456.
*> Tope de un solo flujo descomprimido.
78  max-inflado             value 1200000000.
*> Memoria reservada. Solo ocupa lo que se usa: los planos escaneados a
*> 1200 puntos por pulgada necesitan un octeto por pixel.
78  max-reserva             value 2000000000.
78  max-lado                value 4096.
78  max-objetos             value 8000000.
78  max-ruta                value 7999990.
78  max-aristas             value 31999990.

*> Aritmetica rapida. GnuCOBOL 3.1.2 calcula COMPUTE y las sumas de 64 bits
*> con decimales de precision libre, pero los subindices, con enteros de la
*> maquina. "nada" empieza en la direccion 0, asi que la direccion de
*> en-nada(x + 1) es x: "set a-p to address of en-nada(x + 1)" hace lo mismo
*> que "compute a = x". a-p es a vista como puntero. Nunca se lee "nada". Cada
*> producto lleva algun dato de 64 bits o cabe en 32.
01  nada                    based.
    05 en-nada              pic x occurs 268435456.
*> Un subindice que lee un dato solo es rapido con uno o dos terminos de 32
*> bits. Los demas se calculan antes, con "nada", en ahi o en alli.
01  ahi-64                  binary-double value 0.
01  ahi-p redefines ahi-64  usage pointer.
01  ahi redefines ahi-64    binary-long.
01  alli-64                 binary-double value 0.
01  alli-p redefines alli-64 usage pointer.
01  alli redefines alli-64  binary-long.
*> Redondeos: los subindices no admiten literales de mas de 31 bits.
01  medio-de-32             binary-double value 2147483648.
01  medio-de-48             binary-double value 140737488355328.
01  redondeo-final          binary-double value 2155872256.

*> ============================================== Argumentos y ficheros
01  arg-num                 binary-long.
01  arg-texto               pic x(128).
01  arg-fichero             pic x(4096).
01  arg-prefijo             pic x(4096).
01  arg-valor               binary-double.
01  lado                    binary-double.
01  pagina-pedida           binary-double value 1.
78  max-pedidas             value 20000.
01  pedidas-n               binary-long value 0.
01  pedida-i                binary-long.
01  pedidas.
    05 pedida               binary-long occurs 20000.
01  proceso                 binary-long.
01  salida-hijo             binary-long.
01  estado-hijo             binary-long.
01  uno-largo               binary-double value 1.
01  reserva                 binary-double.
01  peor-codigo             binary-long.
01  sin-puntero             usage pointer value null.
01  modo-acceso             binary-char unsigned.
01  modo-compartir          binary-char unsigned value 0.
01  modo-dispositivo        binary-char unsigned value 0.
01  manejador               pic x(4) comp-x.
01  fichero-num redefines manejador binary-long.
*> Lo que falta en doc de un fichero enorme: tras hueco-ini, hueco-largo.
78  mitad-doc               value 268435456.
01  hueco-ini               binary-double value 0.
01  hueco-largo             binary-double value 0.
01  cola-ini                binary-double.
01  cantidad-mapa           binary-double.
01  en-fichero              binary-double.
01  en-doc                  binary-double.
01  stream-lejano           binary-long value 0.
01  desplazamiento          pic x(8) comp-x.
01  cantidad                pic x(4) comp-x.
01  indicador               binary-char unsigned.
01  puntero                 usage pointer.
01  puntero-num redefines puntero binary-double.
01  ruta-fichero            pic x(4200).
01  cabecera                pic x(64).
01  cabecera-largo          binary-long.

*> ==================================================== Analizador lexico
01  doc-largo               binary-double.
01  zona-fin                binary-double.
01  pos-nula                binary-double.
01  lugar                   binary-double.
01  lugar-p redefines lugar usage pointer.
01  lugar-corto redefines lugar binary-long.
01  lim                     binary-double.
01  pos-guardada            binary-double.
01  tok-ini                 binary-double.
01  car                     pic x.
    88 es-blanco            value x"00" x"09" x"0A" x"0C" x"0D" x"20".
    88 es-delim             value "(" ")" "<" ">" "[" "]" "{" "}" "/" "%".
    88 es-cifra             value "0" thru "9".
    88 es-inicio-numero     value "0" thru "9" "+" "-" ".".
01  car-num redefines car   binary-char unsigned.
01  tok-tipo                pic x.
    88 es-numero            value "N".
    88 es-palabra           value "P".
    88 es-nombre            value "L".
    88 es-cadena            value "S".
    88 es-dic-abre          value "<".
    88 es-dic-cierra        value ">".
    88 es-lista-abre        value "[".
    88 es-lista-cierra      value "]".
    88 es-fin               value "E".
    88 es-otro              value "X".
01  tok-texto               pic x(128).
01  redefines tok-texto.
    05 tok-oct-1            binary-char unsigned.
    05 tok-oct-2            binary-char unsigned.
01  tok-largo               binary-long.
01  tok-ent                 binary-double.
01  tok-ent-p redefines tok-ent usage pointer.
01  tok-num                 binary-double.
01  tok-num-p redefines tok-num usage pointer.
01  tok-con-punto           binary-long.
01  num-signo               binary-long.
01  num-digitos             binary-long.
01  num-sobran              binary-long.
01  num-decimales           binary-long.
01  num-corto               binary-long.
01  num-parte               binary-double.
01  num-parte-p redefines num-parte usage pointer.
01  num-doble               binary-long.
01  num-ent                 binary-double.
01  num-ent-p redefines num-ent usage pointer.
01  num-defecto             binary-double.
01  hay-numero              binary-long.
01  indice                  binary-long.
01  nivel                   binary-long.
01  cadena                  pic x(65536).
01  redefines cadena.
    05 cad-byte             binary-char unsigned occurs 65536.
01  cad-largo               binary-long value 0.
01  cad-nivel               binary-long.
01  hex-car                 pic x.
01  hex-num redefines hex-car binary-char unsigned.
01  hex-alto                binary-long.
01  hex-bajo                binary-long.
01  hex-valor               binary-long.
01  hex-octeto redefines hex-valor pic x.

*> ==================================================== Tablas de calculo
01  tablas.
    05 hex-de               binary-long occurs 256.
*>     1 cifra, 2 blanco, 3 delimitador, 0 lo demas
    05 clase-car            binary-long occurs 256.
    05 pot-diez             binary-long occurs 10.
    05 pot-dos              binary-long occurs 31.
    05 mitad-de             binary-long occurs 520.
    05 alfa-de              binary-long occurs 2100.
    05 prod-fila            occurs 256.
       10 prod              binary-char unsigned occurs 256.
    05 potencias-curva      occurs 6.
       10 potencia-curva    binary-double occurs 3.
01  tabla-operadores.
    05 tabla-op-fila        occurs 256.
       10 tabla-op          binary-short occurs 256.
01  tab-i                   binary-long.
01  tab-j                   binary-long.
01  tab-suma                binary-long.
01  tif-previos.
    05 tif-previo           binary-long occurs 256.
01  tif-base                binary-long.
01  tif-izq                 binary-long.
01  tif-dentro              binary-long.
01  tif-peso                binary-long.
01  tif-sale                binary-long.

*> =============================================== Estructura del documento
01  clave                   pic x(128).
01  categoria               pic x(128).
01  nombre-recurso          pic x(128).
01  dic-pos                 binary-double.
01  val-pos                 binary-double.
01  trailer-pos             binary-double.
*> Octetos leidos al reparar: los diccionarios sanos no se solapan.
01  leido-al-reparar        binary-double.
copy "cifra-datos.cpy".
copy "fax-datos.cpy".
copy "jbig2-datos.cpy".
*> Lo que hay que guardar para cargar un stream mientras se carga otro.
01  otro-stream.
    05 ot-dic               binary-double.
    05 ot-ini               binary-double.
    05 ot-fin               binary-double.
    05 ot-filtro-i          binary-long.
    05 ot-num-filtros       binary-long.
    05 ot-filtros           pic x(1024).
01  en-comunes              binary-long value 0.
01  logico                  binary-long.
*> cifra-pos: trailer con /Encrypt. cifrado: 1 si la clave esta lista.
*> Metodos: 0 sin cifrar, 1 RC4, 2 AES de 128 bits, 3 AES de 256.
01  cifra-pos               binary-double value 0.
01  cifra-dic               binary-double.
01  cifrado                 binary-long value 0.
01  cifra-v                 binary-long.
01  cifra-streams           binary-long.
01  cifra-cadenas           binary-long.
01  cifra-metodo            binary-long.
01  cifra-nombre            pic x(128).
01  cifra-permisos          binary-double.
01  redefines cifra-permisos.
    05 cifra-permisos-bajo  binary-long.
01  dueno-de                binary-double.
01  raiz-pos                binary-double value 0.
01  recursos-pos            binary-double value 0.
01  recursos-padre          binary-double value 0.
*> Trozos de /Contents ya descomprimidos
78  max-trozos              value 2000000.
01  trozo-n                 binary-long.
01  trozos-puntero          usage pointer value null.
01  trozos                  based.
    05 un-trozo             occurs 2000000.
       10 trozo-ini         binary-double.
       10 trozo-fin         binary-double.
01  trozo-i                 binary-long.
01  seguidos                binary-long.
*> Recursos por mirar en busca de mezclas
01  mirados.
    05 mirado-n             binary-long.
    05 mirado               binary-double occurs 300.
01  mirado-i                binary-long.
01  mirado-j                binary-long.
01  mirado-sig              binary-double.
01  mirado-cuenta           binary-long.
01  mezcla-rara             binary-long.
01  stream-dic              binary-double.
01  stream-largo            binary-double.
01  ref-num                 binary-double.
01  xref-num                binary-double.
01  xref-cuantos            binary-double.
01  xref-desplaz            binary-double.
01  xref-tipo               binary-double.
01  xref-mayor              binary-double value 0.
01  seccion                 binary-long value 0.
01  seccion-desplaz         binary-double.
01  seccion-dic             binary-double.
01  hibrida                 binary-long value 0.
01  campos-xref.
    05 campo-ancho          binary-long occurs 3.
    05 campo-valor          binary-double occurs 3.
01  campo                   binary-long.
01  entrada-largo           binary-long.
01  contenedor              binary-double.
01  contenedor-cuantos      binary-double.
01  contenedor-primero      binary-double.
01  objeto-num              binary-double.
01  busca                   binary-double.
01  hallado                 binary-double.
01  reparado                binary-long value 0.
01  tolerante               binary-long value 0.
01  cursores.
    05 cursor-n             binary-long value 0.
    05 uno-cursor           occurs 400.
       10 cursor-lugar      binary-double.
       10 cursor-lim        binary-double.
01  lista-pedidos           binary-long.
01  lista-n                 binary-long.
01  lista-lugar             binary-double.
01  lista-ini               binary-double value 1.
01  lista-numeros.
    05 lista-num            binary-double occurs 2100.

*> Paginas
01  paginas-total           binary-double value 0.
01  nodo-pos                binary-double.
01  hijos-pos               binary-double.
01  hijo-pos                binary-double.
01  hijo-dic                binary-double.
01  hijo-cuenta             binary-double.
01  hijo-hoja               binary-long.
01  pagina-resta            binary-double.
01  resta-antes             binary-double.
01  nodo-hijos              binary-double.
01  nodo-hereda             binary-long.
01  pagina-dic              binary-double.
01  profundidad             binary-long.
01  caja-tabla.
    05 caja                 binary-double occurs 4.
01  recorte-tabla.
    05 recorte-caja         binary-double occurs 4.
01  hay-caja                binary-long value 0.
01  hay-recorte             binary-long value 0.
01  giro-pagina             binary-long value 0.
01  intercambio             binary-double.
*> Capas (contenido opcional): las de /ON y /OFF; las demas, segun la base.
01  hay-capas               binary-long value 0.
01  capas-base              binary-long value 1.
01  capas-n                 binary-long value 0.
01  capas.
    05 una-capa             occurs 4000.
       10 capa-pos          binary-double.
       10 capa-se-ve        binary-long.
01  capa-valor              binary-long.
01  capa-dic                binary-double.
01  capa-antes              binary-double.
01  capa-norma              pic x(8).
01  capa-total              binary-long.
01  capa-vistas             binary-long.
01  capa-k                  binary-long.
01  visible                 binary-long value 1.
01  expresion.
    05 exp-n                binary-long.
    05 filler               occurs 20.
       10 exp-orden         pic x(4).
       10 exp-valor         binary-long.
01  marca-n                 binary-long value 0.
01  oculto-desde            binary-long value 0.
01  anotaciones-pos         binary-double.
01  anotacion               binary-double.
01  apariencia              binary-double.
01  contenido-ini           binary-double.
01  estado-nombre           pic x(128).

*> =============================================================== Streams
01  datos-ini               binary-double.
01  datos-fin               binary-double.
01  num-filtros             binary-long.
01  filtro-i                binary-long.
01  filtro-lugar            binary-double.
01  filtros.
    05 filtro               pic x(32) occurs 8.
01  filtro-imagen           pic x(32).
01  salida-ini              binary-double.
01  salida-pos              binary-double.
01  salida-max              binary-double.
01  estado                  binary-long.
01  predictor               binary-long.
01  colores                 binary-long.
01  bits-componente         binary-long.
01  columnas                binary-long.
01  punto-octetos           binary-long.
01  linea-octetos           binary-long.
01  linea-filtro            binary-long.
01  linea-primera           binary-long.
01  leido                   binary-double.
01  escrito                 binary-double.
01  vecino                  binary-double.
01  pos-izq                 binary-double.
01  pos-arr                 binary-double.
01  pos-esq                 binary-double.
01  suma-byte               binary-long.
01  suma-octeto redefines suma-byte binary-char unsigned.
01  suma-texto redefines suma-byte pic x.
01  suma-p-64               binary-double value 0.
01  suma-p redefines suma-p-64 usage pointer.
01  suma-p-texto redefines suma-p-64 pic x.
01  modo-inflar             binary-long.
01  cero-largo              binary-double value 0.
*> Filas de los filtros PNG: entrada, salida, izquierda, arriba y esquina.
01  fa-fila                 binary-long.
01  fila-largo              binary-long.
01  fila-cabeza             binary-long.
01  grupos-de-ocho          binary-long.
01  sueltos                 binary-long.
01  fe-pos                  binary-long.
01  fs-pos                  binary-long.
01  fi-pos                  binary-long.
01  fa-pos                  binary-long.
01  fq-pos                  binary-long.
01  fe-ocho                 based.
    05 fe-oct               binary-char unsigned occurs 8.
01  fs-ocho                 based.
    05 fs-car               pic x occurs 8.
01  fi-ocho                 based.
    05 fi-oct               binary-char unsigned occurs 8.
01  fa-ocho                 based.
    05 fa-oct               binary-char unsigned occurs 8.
01  fq-ocho                 based.
    05 fq-oct               binary-char unsigned occurs 8.
01  paeth-hecha             binary-long value 0.
01  paeth-lento             binary-double.
01  paeth-rampa             pic x(512).
01  paeth-tabla.
    05 paeth                binary-char unsigned occurs 262144.
01  redefines paeth-tabla.
    05 paeth-car            pic x occurs 262144.
01  redefines paeth-tabla.
    05 paeth-texto          pic x(262144).
01  paeth-x                 binary-long.
01  paeth-mitad             binary-long.
01  paeth-de                binary-long.
01  paeth-a                 binary-long.
01  vecino-izq              binary-long.
01  vecino-arr              binary-long.
01  vecino-esq              binary-long.
01  dist-izq                binary-long.
01  dist-arr                binary-long.
01  dist-esq                binary-long.
01  lzw-adelanto            binary-long.
01  lzw-ancho               binary-long.
01  lzw-libre               binary-long.
01  lzw-bits                binary-double.
01  lzw-cuantos             binary-long.
01  lzw-codigo              binary-long.
01  lzw-previo              binary-double.
01  lzw-previo-largo        binary-long.
01  lzw-nuevo               binary-double.
01  lzw-largo-nuevo         binary-long.
01  lzw-tabla.
    05 lzw-entrada          occurs 4200.
       10 lzw-inicio        binary-double.
       10 lzw-largo         binary-long.
01  grupo-valor             binary-double.
01  grupo-bytes redefines grupo-valor.
    05 grupo-byte           pic x occurs 8.
01  grupo-n                 binary-long.
01  hechos.
    05 hecho-n              binary-long value 0.
    05 hecho                occurs 500.
       10 hecho-dic         binary-double.
       10 hecho-ini         binary-double.
       10 hecho-fin         binary-double.
01  hecho-i                 binary-long.

*> ====================================================== Estado grafico
01  eg.
    05 eg-matriz.
       10 ctm               binary-double occurs 6.
    05 eg-rell-esp          binary-long.
    05 eg-traz-esp          binary-long.
    05 eg-rell-col.
       10 eg-rell           binary-long occurs 3.
    05 eg-traz-col.
       10 eg-traz           binary-long occurs 3.
    05 eg-rell-patron       binary-double.
    05 eg-traz-patron       binary-double.
    05 eg-alfa-rell         binary-long.
    05 eg-alfa-traz         binary-long.
    05 eg-mezcla            binary-long.
    05 eg-color-fijo        binary-long.
    05 eg-ancho             binary-double.
    05 eg-punta             binary-long.
    05 eg-union             binary-long.
    05 eg-inglete           binary-double.
    05 eg-disc-fase         binary-double.
    05 eg-discontinua.
       10 eg-disc           binary-double occurs 32.
    05 eg-disc-n            binary-long.
    05 eg-recorte-caja.
       10 eg-rec-x0         binary-long.
       10 eg-rec-y0         binary-long.
       10 eg-rec-x1         binary-long.
       10 eg-rec-y1         binary-long.
    05 eg-mascara           binary-long.
    05 eg-suave             binary-long.
    05 eg-mascara-tope      binary-long.
*>     Mascaras de este nivel de q: las de base hacia abajo son de otros. La
*>     libre ya no recorta nada y se puede volver a usar.
    05 eg-mascara-base      binary-long.
    05 eg-mascara-libre     binary-long.
    05 eg-tc                binary-double.
    05 eg-tw                binary-double.
    05 eg-tz                binary-double.
    05 eg-tl                binary-double.
    05 eg-ts                binary-double.
    05 eg-tamano            binary-double.
    05 eg-tr                binary-long.
    05 eg-fuente            binary-long.
*>     Matriz con escalas enormes: ver mosaicos.cpy.
    05 eg-extra.
       10 eg-grande         binary-long.
       10 filler            pic x(4).
       10 eg-gran           pic s9(28)v9(10) comp-3 occurs 6.
01  juntos-caja             pic x(16).
01  juntos-mezcla           binary-long.
01  juntos-margen           binary-double.
01  pila-estados.
    05 pila-eg              pic x(640) occurs 500.
01  eg-n                    binary-long value 0.
01  eg-base                 binary-long value 0.
01  gs-dic                  binary-double.
01  matriz-identidad.
    05 mi                   binary-double occurs 6.
01  matriz-a.
    05 ma                   binary-double occurs 6.
01  matriz-b.
    05 mb                   binary-double occurs 6.
01  matriz-c.
    05 mc                   binary-double occurs 6.
01  base-matriz.
    05 base-m               binary-double occurs 6.
01  matriz-linea.
    05 ml                   binary-double occurs 6.
01  matriz-texto.
    05 mt                   binary-double occurs 6.
*> sp-r = (sp-a * sp-b + sp-c * sp-d) / mil millones + sp-mas, sin pasar de 64
*> bits. sp-resto es lo que sobra, con el signo del total.
01  sp-a                    binary-double.
01  sp-b                    binary-double.
01  sp-c                    binary-double.
01  sp-d                    binary-double.
01  sp-mas                  binary-double.
01  sp-r                    binary-double.
01  sp-r-p redefines sp-r   usage pointer.
01  sp-resto                binary-double.
01  sp-resto-p redefines sp-resto           usage pointer.
01  sp-tope                 binary-double value 45000000000000.
01  sp-suelo                binary-double value -45000000000000.
01  sp-ah                   binary-double.
01  sp-ah-p redefines sp-ah usage pointer.
01  sp-bh                   binary-double.
01  sp-bh-p redefines sp-bh usage pointer.
01  sp-ch                   binary-double.
01  sp-ch-p redefines sp-ch usage pointer.
01  sp-dh                   binary-double.
01  sp-dh-p redefines sp-dh usage pointer.
01  llamadas.
    05 llamada-n            binary-long value 0.
*>     Cuantas ha habido en la pagina, y si lo que se pide ya esta a medias.
    05 llamadas-hechas      binary-double value 0.
    05 llamada-i            binary-long.
    05 ya-dentro            binary-long.
    05 llamada              occurs 30.
       10 lla-dic           binary-double.
       10 lla-recursos      binary-double.
       10 lla-base          binary-long.
       10 lla-nivel         binary-long.
       10 lla-capa          binary-long.
       10 lla-matriz        pic x(48).
       10 lla-linea         pic x(48).
       10 lla-texto         pic x(48).
       10 lla-marca         binary-long.
       10 lla-oculto        binary-long.
       10 lla-pendiente     binary-long.
       10 lla-extra         pic x(128).

*> Operadores
01  rutas-en-espera.
    05 espera-n             binary-long value 0.
    05 filler               occurs 100.
       10 espera-pos        binary-double.
       10 espera-cuantos    binary-long.
01  op-num                  binary-long.
01  op-nombre               pic x(128).
01  op-nombre-previo        pic x(128).
01  hay-nombre              binary-long value 0.
01  num-ops                 binary-long value 0.
01  operandos.
    05 operando             binary-double occurs 48.
01  operando-i              binary-long.
01  recorte-pendiente       binary-long value 0.
01  recorte-texto           binary-long value 0.
01  lado-color              binary-long.
78  op-b        value 1.    78  op-bb       value 2.
78  op-b-ast    value 3.    78  op-bb-ast   value 4.
78  op-bt       value 5.    78  op-et       value 6.
78  op-c        value 7.    78  op-cm       value 8.
78  op-cs       value 9.    78  op-ccs      value 10.
78  op-d        value 11.   78  op-d0       value 12.
78  op-d1       value 13.   78  op-do       value 14.
78  op-f        value 15.   78  op-ff       value 16.
78  op-f-ast    value 17.   78  op-g        value 18.
78  op-gg       value 19.   78  op-gs       value 20.
78  op-h        value 21.   78  op-j        value 22.
78  op-jj       value 23.   78  op-k        value 24.
78  op-kk       value 25.   78  op-l        value 26.
78  op-m        value 27.   78  op-mm       value 28.
78  op-n        value 29.   78  op-q        value 30.
78  op-qq       value 31.   78  op-re       value 32.
78  op-rg       value 33.   78  op-rrg      value 34.
78  op-s        value 35.   78  op-ss       value 36.
78  op-sc       value 37.   78  op-ssc      value 38.
78  op-sh       value 39.   78  op-t-ast    value 40.
78  op-tc       value 41.   78  op-td       value 42.
78  op-ttd      value 43.   78  op-tj       value 44.
78  op-ttj      value 45.   78  op-tl       value 46.
78  op-tm       value 47.   78  op-tr       value 48.
78  op-ts       value 49.   78  op-tw       value 50.
78  op-tz       value 51.   78  op-v        value 52.
78  op-w        value 53.   78  op-w-ast    value 54.
78  op-lw       value 55.   78  op-y        value 56.
78  op-comilla  value 57.   78  op-comillas value 58.
78  op-bi       value 59.   78  op-tf       value 60.
78  op-bdc      value 61.   78  op-bmc      value 62.
78  op-emc      value 63.   78  op-nada     value 64.
01  op-lista.
    05 pic x(42) value "B  b  B* b* BT ET c  cm cs CS d  d0 d1 Do ".
    05 pic x(42) value "f  F  f* g  G  gs h  j  J  k  K  l  m  M  ".
    05 pic x(42) value "n  q  Q  re rg RG S  s  sc SC sh T* Tc Td ".
    05 pic x(42) value "TD Tj TJ TL Tm Tr Ts Tw Tz v  W  W* w  y  ".
    05 pic x(12) value "'  ""  BI Tf ".
    05 pic x(30) value "BDCBMCEMCMP DP BX EX i  ri EI ".
01  redefines op-lista.
    05 op-texto             occurs 70.
       10 op-car-1          binary-char unsigned.
       10 op-car-2          binary-char unsigned.
       10 filler            pic x.

*> Trazado
01  matriz-vertical         pic x(48).
01  usu-xe                  binary-double.
01  usu-xe-p redefines usu-xe               usage pointer.
01  usu-xr                  binary-double.
01  usu-xr-p redefines usu-xr               usage pointer.
01  usu-ye                  binary-double.
01  usu-ye-p redefines usu-ye               usage pointer.
01  usu-yr                  binary-double.
01  usu-yr-p redefines usu-yr               usage pointer.
01  usu-x                   binary-double.
01  usu-x-p redefines usu-x usage pointer.
01  usu-y                   binary-double.
01  usu-y-p redefines usu-y usage pointer.
01  pun-largo-x             binary-double.
01  pun-largo-x-p redefines pun-largo-x     usage pointer.
01  redefines pun-largo-x.
    05 pun-corto-x          binary-long.
01  pun-largo-y             binary-double.
01  pun-largo-y-p redefines pun-largo-y     usage pointer.
01  redefines pun-largo-y.
    05 pun-corto-y          binary-long.
01  pun-x                   binary-long.
01  pun-y                   binary-long.
01  inicio-x                binary-long.
01  inicio-y                binary-long.
01  ruta-n                  binary-long value 0.
01  ruta-i                  binary-long.
01  copia-n                 binary-long.
01  copia-i                 binary-long.
01  ini-tramo               binary-long.
01  curva.
    05 cur-eje              occurs 2.
       10 cur               binary-long occurs 4.
01  redefines curva.
    05 cur-x                binary-long occurs 4.
    05 cur-y                binary-long occurs 4.
01  eje                     binary-long.
01  segunda                 binary-double.
01  segunda-p redefines segunda         usage pointer.
01  flecha                  binary-double.
01  orden-curva             binary-long.
01  paso-1                  binary-double.
01  paso-2                  binary-double.
01  paso-3                  binary-double.
01  coef-a                  binary-double.
01  coef-a-p redefines coef-a           usage pointer.
01  coef-b                  binary-double.
01  coef-b-p redefines coef-b           usage pointer.
01  coef-c                  binary-double.
01  coef-c-p redefines coef-c           usage pointer.
01  diferencias.
    05 dif-eje              occurs 2.
       10 dif-0             binary-double.
       10 redefines dif-0.
          15 filler         binary-long.
          15 dif-alta       binary-long.
       10 dif-1             binary-double.
       10 dif-2             binary-double.
       10 dif-3             binary-double.
01  redefines diferencias.
    05 filler               occurs 2.
       10 dif-0-p           usage pointer.
       10 dif-1-p           usage pointer.
       10 dif-2-p           usage pointer.
       10 dif-3-p           usage pointer.
01  tramos                  binary-long.
01  tramo                   binary-long.

*> Figuras
01  cubos.
    05 cubo                 binary-long occurs 32800 value 0.
*> Caben todas las aristas de una figura: ninguna fila puede desbordarlas.
01  activas                 based.
    05 act                  occurs 32000000.
*>     act-x son los bits altos de act-x-fina, con 16 de fraccion mas.
       10 act-x-fina        binary-double.
       10 act-x-p redefines act-x-fina      usage pointer.
       10 redefines act-x-fina.
          15 act-x-resto    binary-short unsigned.
          15 act-x          binary-long.
          15 filler         pic x(2).
       10 act-dx            binary-double.
       10 act-dx-p redefines act-dx         usage pointer.
       10 act-fin           binary-long.
       10 act-giro          binary-long.
01  act-suelta.
    05 filler               pic x(2).
    05 suelta-x             binary-long.
    05 filler               pic x(18).
01  activas-nuevas          based.
    05 act-nueva            occurs 32000000.
       10 filler            pic x(2).
       10 nueva-x           binary-long.
       10 filler            pic x(18).
*> Con muchisimas aristas a la vez no se ordenan: cada una suma su giro en su
*> sitio, a 256 por pixel, y se recorre la fila entera.
78  max-ordenadas           value 40000.
01  densa                   binary-long.
01  giros-por-sitio         based.
    05 giro-en              binary-long occurs 1048600.
01  cubeta                  binary-double.
01  cubeta-p redefines cubeta               usage pointer.
01  cubeta-ini              binary-long.
01  cubeta-fin              binary-long.
01  viejas-n                binary-long.
01  nueva                   binary-long.
01  orden-ini               binary-long.
01  orden-fin               binary-long.
01  hueco                   binary-long.
01  acumulado.
    05 acum                 binary-long occurs 4200 value 0.
*> Lo mismo de ocho en ocho, para saltar deprisa lo que no cambia.
01  redefines acumulado.
    05 acum-ocho            pic x(32) occurs 525.
01  ocho-ceros              pic x(32) value low-values.
01  acum-bloque             binary-long.
01  acum-bloque-fin         binary-long.
01  arista-n                binary-long.
01  entera                  binary-long value 0.
01  entera-de               binary-long.
01  entera-a                binary-long.
01  entera-fin              binary-long.
01  arista                  binary-long.
01  activa-n                binary-long.
01  activa                  binary-long.
01  previa                  binary-long.
01  queda-n                 binary-long.
01  ultima-x                binary-long.
01  desorden                binary-long.
01  figura-ini              binary-long.
01  figura-fin              binary-long.
01  subfila                 binary-long.
01  sub-en-fila             binary-long.
01  sub-a                   binary-long.
01  sub-b                   binary-long.
01  recorte-ultimo          pic x(16) value low-values.
01  x-minima                binary-long value -2147483647.
01  x-maxima                binary-long value 2147483647.
01  recorte-sub-ini         binary-long value 0.
01  recorte-sub-fin         binary-long value 0.
01  recorte-xa              binary-long value 0.
01  recorte-xb              binary-long value 0.
01  ari-xa                  binary-long.
01  ari-ya                  binary-long.
01  ari-xb                  binary-long.
01  ari-yb                  binary-long.
01  ari-giro                binary-long.
01  ari-alto                binary-double.
01  ari-alto-p redefines ari-alto           usage pointer.
01  ari-ancho               binary-double.
01  ari-ancho-p redefines ari-ancho         usage pointer.
01  producto                binary-double.
01  redefines producto.
    05 filler               pic x(2).
    05 producto-alto        binary-long.
01  producto-p redefines producto usage pointer.
01  redefines producto.
    05 producto-bajo        binary-long.
01  giro-poligono           binary-double.
01  giro-poligono-p redefines giro-poligono  usage pointer.
01  giros                   binary-long.
01  regla-par               binary-long value 0.
01  tramo-xa                binary-long.
01  redefines tramo-xa.
    05 filler               pic x.
    05 tramo-xa-frac        binary-char unsigned.
    05 tramo-xa-ent         binary-short.
01  tramo-xb                binary-long.
01  redefines tramo-xb.
    05 filler               pic x.
    05 tramo-xb-frac        binary-char unsigned.
    05 tramo-xb-ent         binary-short.
01  toca-min                binary-long.
01  toca-max                binary-long.
01  celda                   binary-long.
01  cubierto                binary-long.
01  destino                 binary-long value 1.
01  pintura                 binary-long value 1.
01  pinta-canales.
    05 pinta-r              binary-long.
    05 redefines pinta-r.
       10 pinta-r-oct       pic x.
    05 pinta-g              binary-long.
    05 redefines pinta-g.
       10 pinta-g-oct       pic x.
    05 pinta-b              binary-long.
    05 redefines pinta-b.
       10 pinta-b-oct       pic x.
01  redefines pinta-canales.
    05 pinta-canal          binary-long occurs 3.
01  pinta-rgb-num redefines pinta-canales pic x(12).
01  pinta-guardada          pic x(12).
01  canal                   binary-long.
01  pinta-rgb               pic x(3).
01  pinta-alfa              binary-long value 255.
01  fila-color              pic x(12300).
01  fila-color-rgb          pic x(3) value x"010203".
01  desplaz-fila            binary-long.
01  octeto-px               binary-long.
01  mascara-px              binary-long.
01  mascara-nueva           binary-long.
01  max-mascaras            binary-long.
01  tirada-ini              binary-long.
01  tirada                  binary-long.
01  alfa                    binary-long.
01  alfa-octeto redefines alfa binary-char unsigned.
01  resto-alfa              binary-long.
01  fondo                   binary-long.
01  mezcla                  binary-long.
01  mezcla-octeto redefines mezcla binary-char unsigned.
01  min-x                   binary-long.
01  min-y                   binary-long.
01  max-x                   binary-long.
01  max-y                   binary-long.
01  caja-x0                 binary-long.
01  caja-y0                 binary-long.
01  caja-x1                 binary-long.
01  caja-y1                 binary-long.
01  es-rectangulo           binary-long.

*> Trazos
*> El grosor y su circulo solo se calculan cuando cambian la matriz o el ancho.
01  grosor-ultimo.
    05 gro-matriz           pic x(32) value low-values.
    05 gro-ejes             binary-long value 0.
    05 gro-ancho            binary-double value -1.
    05 gro-medio            binary-double value 0.
    05 gro-oblicuo          binary-long value 0.
01  circulo-ultimo.
    05 cir-medio            binary-double value -1.
    05 cir-oblicuo          binary-long value -1.
*> Para que una cuenta entre numeros de 32 bits se haga con 64.
01  cero                    binary-double value 0.
01  escala-trazo            binary-double.
01  medio-ancho             binary-double.
01  tra-ini                 binary-long.
01  tra-fin                 binary-long.
01  tra-i                   binary-long.
01  tra-cerrada             binary-long.
01  hay-anterior            binary-long.
01  hay-primera             binary-long.
01  seg-xa                  binary-long.
01  seg-ya                  binary-long.
01  seg-xb                  binary-long.
01  seg-yb                  binary-long.
01  seg-dx                  binary-double.
01  seg-dx-p redefines seg-dx               usage pointer.
01  seg-dy                  binary-double.
01  seg-dy-p redefines seg-dy               usage pointer.
01  seg-largo               binary-double.
01  seg-largo-p redefines seg-largo         usage pointer.
01  seg-hecho               binary-double.
01  nor-x                   binary-long.
01  nor-y                   binary-long.
01  ant-nx                  binary-long.
01  ant-ny                  binary-long.
01  pri-nx                  binary-long.
01  pri-ny                  binary-long.
01  cen-x                   binary-long.
01  cen-y                   binary-long.
01  union-suave             binary-long.
01  lado-union              binary-long.
01  cruz                    binary-double.
01  cruz-p redefines cruz   usage pointer.
01  punto-esc               binary-double.
01  punto-esc-p redefines punto-esc         usage pointer.
01  cuadrado                binary-double.
01  cuadrado-p redefines cuadrado           usage pointer.
01  poligono.
    05 pol-punto            occurs 70.
       10 pol-x             binary-long.
       10 pol-y             binary-long.
01  pol-n                   binary-long.
*> 1 si el poligono quita en vez de poner.
01  pol-hueco               binary-long value 0.
*> Rectangulos trazados: sus puntos, las cuatro esquinas y los dos lados.
01  es-marco                binary-long.
01  mar-n                   binary-long.
01  mar-i                   binary-long.
01  mar-de                  binary-long.
01  mar-q                   binary-long.
01  mar-largo-a             binary-double.
01  mar-largo-b             binary-double.
01  mar-puntos.
    05 mar-punto            occurs 12.
       10 mar-x             binary-long.
       10 mar-y             binary-long.
       10 mar-tipo          binary-long.
01  esq-puntos.
    05 esq-punto            occurs 4.
       10 esq-x             binary-long.
       10 esq-y             binary-long.
       10 esq-tipo          binary-long.
01  mar-ax                  binary-double.
01  mar-ax-p redefines mar-ax  usage pointer.
01  mar-ay                  binary-double.
01  mar-ay-p redefines mar-ay  usage pointer.
01  mar-bx                  binary-double.
01  mar-bx-p redefines mar-bx  usage pointer.
01  mar-by                  binary-double.
01  mar-by-p redefines mar-by  usage pointer.
01  mar-ex                  binary-double.
01  mar-ex-p redefines mar-ex  usage pointer.
01  mar-ey                  binary-double.
01  mar-ey-p redefines mar-ey  usage pointer.
01  mar-fx                  binary-double.
01  mar-fx-p redefines mar-fx  usage pointer.
01  mar-fy                  binary-double.
01  mar-fy-p redefines mar-fy  usage pointer.
01  mar-holgura             binary-double.
01  mar-holgura-p redefines mar-holgura  usage pointer.
01  mar-menos               binary-double.
01  mar-menos-p redefines mar-menos  usage pointer.
78  max-punta               value 1000000000.
01  punta-x                 binary-double.
01  punta-y                 binary-double.
01  punta-mayor             binary-double.
01  pol-i                   binary-long.
01  pol-j                   binary-long.
01  circulo.
    05 circulo-punto        occurs 64.
       10 circulo-x         binary-long.
       10 circulo-y         binary-long.
01  circulo-n               binary-long.
01  circulo-paso            binary-long.
01  circulo-k               binary-long.
*> seno(k * pi / 32) * 2 ** 30, con k de 0 a 16.
01  senos-texto.
    05 pic x(40) value "0000000000010524510302094766380311690799".
    05 pic x(40) value "0410903207050615839205965389950681174602".
    05 pic x(40) value "0759250125083001365408927836980946955747".
    05 pic x(40) value "0992008094102750686210531101761068571464".
    05 pic x(10) value "1073741824".
01  redefines senos-texto.
    05 seno-de              pic 9(10) occurs 17.
01  circulo-seno-hecho      binary-long value 0.
01  circulo-senos.
    05 circulo-sen          binary-double occurs 81.
01  valor-corto             binary-double.
01  valor-corto-p redefines valor-corto usage pointer.
*> Con ejes de distinta escala, el trazo se calcula en un plano sin deformar
*> y cada poligono se lleva despues a la hoja.
01  oblicuo                 binary-long value 0.
01  obl-giro                binary-long.
01  obl-ruta                binary-long.
01  obl-matriz.
    05 obl                  binary-double occurs 4.
01  obl-x                   binary-double.
01  obl-x-p redefines obl-x             usage pointer.
01  obl-y                   binary-double.
01  obl-y-p redefines obl-y             usage pointer.
01  guiones.
    05 guion-largo          binary-double occurs 32.
01  guion                   binary-long.
01  guion-total             binary-double.
01  guion-tinta             binary-double.
01  guion-todo              binary-double.
01  guion-fase              binary-double.
01  guion-queda             binary-double.
01  pintando                binary-long.

*> =============================================================== Colores
01  espacios.
    05 espacio-n            binary-long value 4.
    05 espacio              occurs 200.
       10 es-pos            binary-double.
       10 es-tabla          binary-double.
       10 es-funcion        binary-double.
       10 es-tipo           binary-long.
       10 es-n              binary-long.
       10 es-base           binary-long.
       10 es-maximo         binary-long.
01  esp-indice              binary-long.
01  esp-actual              binary-long.
01  esp-nombre              pic x(128).
01  esp-padre               binary-long.
01  esp-primero             binary-long.
01  esp-vueltas             binary-long.
01  esp-sigue               binary-double.
01  esp-hallado             binary-long.
01  esp-lugar               binary-double.
01  esp-base-lugar          binary-double.
01  esp-guarda-dic          binary-double.
01  esp-tipo                binary-long.
01  esp-valor               binary-long.
01  esp-tabla-pos           binary-double.
01  componentes.
    05 compo                binary-double occurs 32.
01  comp-i                  binary-long.
01  comp-j                  binary-long.
01  cono-xyz.
    05 cono-x               binary-double occurs 3.
01  conos.
    05 cono                 binary-double occurs 3.
01  cono-factores.
    05 cono-factor          binary-double occurs 3.
01  color-r                 binary-long.
01  color-g                 binary-long.
01  color-b                 binary-long.
copy "funciones-datos.cpy".

copy "degradados-datos.cpy".

01  mos-datos.
    05 mos-paso-x           binary-double.
    05 mos-paso-y           binary-double.
    05 mos-caja.
       10 mos-bx0           binary-double.
       10 mos-by0           binary-double.
       10 mos-bx1           binary-double.
       10 mos-by1           binary-double.
    05 mos-ia               binary-double.
    05 mos-ib               binary-double.
    05 mos-ja               binary-double.
    05 mos-jb               binary-double.
01  mos-x0                  binary-double.
01  mos-x1                  binary-double.
01  mos-y0                  binary-double.
01  mos-y1                  binary-double.
01  mos-i                   binary-double.
01  mos-j                   binary-double.
01  mos-cuantos             binary-double.
01  mos-nivel               binary-long.
01  mos-pila.
    05 mos-uno              occurs 30.
       10 mos-guarda        pic x(80).
       10 mos-vi            binary-double.
       10 mos-vj            binary-double.
       10 mos-lugar         binary-double.
       10 mos-lim           binary-double.
copy "grupos-datos.cpy".

*> =============================================== Pagina, reloj y mensajes
01  ancho-pt                binary-double.
01  alto-pt                 binary-double.
01  mayor-pt                binary-double.
01  escala-pagina           binary-double.
01  ancho-px                binary-long.
01  alto-px                 binary-long.
01  total-px                binary-long.
01  total-bytes             binary-long.
01  punto                   binary-double.
01  fila                    binary-long.
01  reloj.
    05 reloj-seg            binary-double.
    05 reloj-nano           binary-double.
01  ahora                   binary-double.
01  inicio                  binary-double.
01  segundos-texto          pic z(8)9.999999.
01  valor-pt                binary-double.
01  pt-editado              pic z(8)9.999999.
01  pt-texto                pic x(20).
01  pt-ancho-texto          pic x(20).
01  num-texto-a             pic z(8)9.
01  num-texto-b             pic z(8)9.
01  num-texto-c             pic z(8)9.
01  fase                    pic x(10) value "uso".
01  fallo-detalle           pic x(200).
01  fallo-codigo            binary-long.
01  avisos-n                binary-long value 0.
01  aviso-ultimo            pic x(200).

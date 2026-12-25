copy "rutas.cpy".
*> ================================================================ Fuentes
copy "nombres.cpy".
78  max-fuentes             value 250.
78  max-contorno            value 3999000.

*> fu-tipo: 0 sin letras, 1 TrueType, 2 CFF, 3 Type1, 4 Type3.
01  fuentes.
    05 fuente-n             binary-long value 0.
    05 una-fuente           occurs 250.
       10 fu-dic            binary-double.
       10 fu-ini            binary-double.
       10 fu-fin            binary-double.
       10 fu-tipo           binary-long.
       10 fu-compuesta      binary-long.
       10 fu-sustituta      binary-long.
       10 fu-ancho-def      binary-long.
       10 fu-glifos-n       binary-long.
       10 fu-con-cmap       binary-long.
       10 fu-cid-directo    binary-long.
       10 fu-oriental       binary-long.
       10 fu-vertical       binary-long.
       10 fu-alto-origen    binary-long.
       10 fu-avance-alto    binary-long.
       10 fu-cid-mapa       binary-double.
       10 fu-cid-mapa-fin   binary-double.
       10 fu-matriz.
          15 fm             binary-double occurs 6.
*>        TrueType
       10 fu-em             binary-long.
       10 fu-glyf           binary-double.
       10 fu-loca           binary-double.
       10 fu-loca-largo     binary-long.
       10 fu-hmtx           binary-double.
       10 fu-hmtx-n         binary-long.
       10 fu-cmap-uni       binary-double.
       10 fu-cmap-sim       binary-double.
       10 fu-cmap-mac       binary-double.
*>        CFF
       10 fu-letras         binary-double.
       10 fu-globales       binary-double.
       10 fu-fd-ini         binary-long.
       10 fu-fd-n           binary-long.
       10 fu-fdselect       binary-double.
       10 fu-charset        binary-double.
*>        Type1
       10 fu-t1-letras      binary-long.
       10 fu-t1-sub         binary-long.
       10 fu-t1-sub-n       binary-long.
*>        Type3
       10 fu-letras-dic     binary-double.
       10 fu-recursos       binary-double.
01  fu                      binary-long.
01  fuente-guardada         pic x(400).
01  medir-letras            binary-long.

*> Una fila por fuente. Cero significa "sin dato"; el resto va mas uno.
01  tabla-anchos            based.
    05 filler               occurs 250.
       10 ancho-de          binary-long occurs 65537.
01  tabla-codigos           based.
    05 filler               occurs 250.
       10 glifo-de-codigo   binary-long occurs 65537.
01  tabla-cids              based.
    05 filler               occurs 250.
       10 cid-de-codigo     binary-long occurs 65537.
01  tabla-gids              based.
    05 filler               occurs 250.
       10 gid-de-cid        binary-long occurs 65537.
01  tabla-hechos            based.
    05 filler               occurs 250.
       10 glifo-hecho       binary-long occurs 65537.
01  tabla-un-byte.
    05 filler               occurs 250.
       10 un-byte           pic x occurs 256.

*> Contornos ya leidos, en 1/64 de unidad de la fuente.
*> con-op: 1 mover, 2 linea; 3, 4 y 5, los tres puntos de una curva.
01  contornos               based.
    05 contorno             occurs 4000000.
       10 con-op            binary-long.
       10 con-x             binary-long.
       10 con-y             binary-long.
01  contorno-n              binary-long value 0.
01  contorno-i              binary-long.
01  letras-hechas.
    05 hecha-n              binary-long value 0.
    05 hecha                occurs 60000.
       10 hecha-ini         binary-long.
       10 hecha-fin         binary-long.
       10 hecha-x0          binary-long.
       10 hecha-x1          binary-long.
       10 hecha-y0          binary-long.
       10 hecha-y1          binary-long.
*>        0 sin mirar, 1 con caja de tinta, 2 sin tinta
       10 hecha-caja        binary-long.
       10 caja-izq          binary-long.
       10 caja-der          binary-long.
       10 caja-aba          binary-long.
       10 caja-arr          binary-long.
01  letra                   binary-long.
*> De que subfila a cual llega una letra.
01  letra-fuera             binary-long.
01  alto-a                  binary-double.
01  alto-a-p redefines alto-a usage pointer.
01  alto-b                  binary-double.
01  alto-b-p redefines alto-b usage pointer.
01  alto-c                  binary-double.
01  alto-c-p redefines alto-c usage pointer.
01  alto-d                  binary-double.
01  alto-d-p redefines alto-d usage pointer.
01  alto-t                  binary-double.
01  alto-ini-64             binary-double.
01  alto-ini-p redefines alto-ini-64 usage pointer.
01  redefines alto-ini-64.
    05 filler               binary-long.
    05 alto-ini             binary-long.
01  alto-fin-64             binary-double.
01  alto-fin-p redefines alto-fin-64 usage pointer.
01  redefines alto-fin-64.
    05 filler               binary-long.
    05 alto-fin             binary-long.

*> Nombres por codigo de la fuente que se esta cargando
01  nombres-codigo.
    05 nombre-codigo        pic x(32) occurs 256.
01  nombres-propios.
    05 nombre-propio        pic x(32) occurs 256.
01  nombres-glifo.
    05 nombre-glifo         pic x(32) occurs 10000.
01  nombres-glifo-n         binary-long.
*> Nombres a1..a204 de ZapfDingbats: el codigo de cada uno en su orden propio.
01  zapf-texto.
    05 pic x(51) value "033034036037038061062063064065042043044045046047049".
    05 pic x(51) value "050051052053054055056057058059060066067068069070071".
    05 pic x(51) value "072073074075076077078079080081082083084085086087088".
    05 pic x(51) value "089090091092093094095096097098099100101102103104105".
    05 pic x(51) value "106107108109110111113115116117118000119120121122000".
    05 pic x(51) value "000000000000000000000000000000000123124125126161162".
    05 pic x(51) value "163164048165166167171170169168000000000000041040039".
    05 pic x(51) value "172173174175176177178179180181182183184185186187188".
    05 pic x(51) value "189190191192193194195196197198199200201202203204205".
    05 pic x(51) value "206207208209210211212213227214215217219220221222223".
    05 pic x(51) value "224225226228229230231232233235237239242243245248250".
    05 pic x(51) value "251252253254218234246249216244247236238241035112114".
01  redefines zapf-texto.
    05 zapf-codigo          pic 999 occurs 204.
01  zapf-num                binary-long.
01  loca-bytes              binary-double.
01  post-pos                binary-double.
01  post-leida              binary-long.
01  ancho-vuelta            binary-double.
01  post-tope               binary-double.
01  tabla-tope              binary-double.
01  post-indice             binary-long.
01  post-n                  binary-long.
01  post-unicodes.
    05 post-uni             binary-long occurs 10000.
01  post-lugares.
    05 post-lugar           binary-double occurs 10000.
01  hay-codificacion        binary-long.
01  fuente-base             pic x(128).
01  fuente-flags            binary-long.
01  subtipo-fuente          pic x(32).
01  descriptor-pos          binary-double.
01  cid-dic                 binary-double.
01  cid-orden               pic x(16).
    88 es-coleccion         value "GB1" "CNS1" "Japan1" "Korea1".
01  letra-oriental          binary-long.
01  fu-principal            binary-long.
01  latina-comun            binary-long value 0.
01  nombre-chino            pic x(4).
    88 es-nombre-chino      value x"CBCECCE5" x"BADACCE5" x"BFACCCE5"
                                  x"B7C2CBCE" x"C1A5CAE9" x"D0C2CBCE".
01  coleccion-hecha         pic x(16) value spaces.
01  coleccion.
    05 coleccion-uni        binary-long occurs 40000.
01  enc-nombre              pic x(32).
*> Unicode de las letras 98 a 257 del orden habitual en TrueType (Macintosh).
01  orden-mac-texto.
    05 pic x(60) value "001960019700199002010020900214002200022500224002260022800227".
    05 pic x(60) value "002290023100233002320023400235002370023600238002390024100243".
    05 pic x(60) value "002420024400246002450025000249002510025208224001760016200163".
    05 pic x(60) value "001670822600182002230017400169084820018000168088000019800216".
    05 pic x(60) value "087340017708804088050016500181087060872108719009600874700170".
    05 pic x(60) value "001860093700230002480019100161001720873000402087760871000171".
    05 pic x(60) value "001870823000160001920019500213003380033908211082120822008221".
    05 pic x(60) value "082160821700247096740025500376082600836408249082506425764258".
    05 pic x(60) value "082250018308218082220824000194002020019300203002000020500206".
    05 pic x(60) value "002070020400211002126374300210002180021900217003050071000732".
    05 pic x(60) value "001750072800729007300018400733007310071100321003220035200353".
    05 pic x(60) value "003810038200166002080024000221002530022200254087220021500185".
    05 pic x(60) value "001780017900189001880019008355002860028700304003500035100262".
    05 pic x(60) value "002630026800269002730000000000000000000000000000000000000000".
01  redefines orden-mac-texto.
    05 orden-mac            pic 9(5) occurs 160.
*> Pares letra-Unicode de Calibri, que tiene un orden propio. Es la tabla de
*> pdf.js (Apache 2.0): ver NOTICE.md.
01  orden-calibri-texto.
    05 pic x(60) value "000010003200004000650000500192000060019300009001960001700066".
    05 pic x(60) value "000180006700021002680002400068000280006900029002000003000201".
    05 pic x(60) value "000320028200038000700003900071000440007200047000730004800204".
    05 pic x(60) value "000490020500058000740006000075000610031000062000760006800077".
    05 pic x(60) value "000690007800075000790007600210000800021400087000800008900081".
    05 pic x(60) value "000900008200092003440009400083000970035200100000840010400085".
    05 pic x(60) value "001090022000115000860011600087001210008800122000890012400221".
    05 pic x(60) value "001270009000129003810025800097002590022400260002250026300228".
    05 pic x(60) value "002680026100271000980027200099002730026300275002690028200100".
    05 pic x(60) value "002860010100287002320028800233002900028300295002810029600102".
    05 pic x(60) value "003360010300346001040034900105003500023600351002370036100106".
    05 pic x(60) value "003640010700367001080037100322003730010900374001100038100111".
    05 pic x(60) value "003820024200383002430038600246003930011200395001130039600114".
    05 pic x(60) value "003980034500400001150040100347004030035300410001160043700117".
    05 pic x(60) value "004420025200448001180044900119004540012000455001210045700253".
    05 pic x(60) value "004600012200462003820046300380008530004400855000580085600046".
    05 pic x(60) value "008760004700882000450089400040008950004100896000910089700093".
    05 pic x(60) value "009230006401081000370108500043010040004801005000490100600050".
    05 pic x(60) value "010070005101008000520100900053010100005401011000550101200056".
    05 pic x(60) value "010130005700000000000000000000000000000000000000000000000000".
01  redefines orden-calibri-texto.
    05 filler               occurs 115.
       10 calibri-letra     pic 9(5).
       10 calibri-uni       pic 9(5).
01  fuente-dic              binary-double.
01  codigo                  binary-long.
01  cid                     binary-long.
01  gid                     binary-long.
01  unicode                 binary-long.
01  nombre                  pic x(32).
01  nombre-largo            binary-long.
01  nu-bajo                 binary-long.
01  nu-alto                 binary-long.
01  nu-indice               binary-long.
01  primer-codigo           binary-long.
01  ancho-codigo            binary-long.
01  ancho-hasta             binary-long.
01  ancho-lugar             binary-double.
01  car-fuente              pic x(8).

*> Lectura de enteros con el byte alto delante
01  fp                      binary-double.
01  u8                      binary-long.
01  u16                     binary-long.
01  u16-par                 binary-short unsigned.
01  redefines u16-par.
    05 u16-bajo             pic x.
    05 u16-alto             pic x.
01  s16-par redefines u16-par binary-short.
01  s16                     binary-long.
01  u32                     binary-double.

*> TrueType
01  tabla-pos               binary-double.
01  tablas-n                binary-long.
01  tabla-i                 binary-long.
01  tabla-nombre            pic x(4).
01  tabla-desplaz           binary-double.
01  fuente-sfnt             binary-double.
01  cff-ini                 binary-double.
01  cmap-pos                binary-double.
01  cmap-sub                binary-double.
01  cmap-plataforma         binary-long.
01  cmap-clave              binary-long.
01  cmap-formato            binary-long.
01  cmap-segmentos          binary-long.
01  cmap-i                  binary-long.
01  cmap-bajo               binary-long.
01  cmap-alto               binary-long.
01  cmap-desde              binary-long.
01  cmap-delta              binary-long.
01  cmap-codigo             binary-long.
01  cmap-resultado          binary-long.
01  tt-pila.
    05 tt-uno               occurs 200.
       10 tt-gid            binary-long.
       10 tt-nivel          binary-long.
       10 tt-m              binary-double occurs 6.
01  tt-n                    binary-long.
01  tt-pasos                binary-long.
01  tt-actual.
    05 tta-gid              binary-long.
    05 tta-nivel            binary-long.
    05 tta-m                binary-double occurs 6.
01  tt-contornos            binary-long.
01  tt-puntos               binary-long.
01  tt-i                    binary-long.
01  tt-j                    binary-long.
01  tt-bandera              binary-long.
01  tt-repite               binary-long.
01  tt-valor                binary-long.
01  tt-x                    binary-long.
01  tt-y                    binary-long.
01  tt-directa              binary-long.
01  tt-ini                  binary-long.
01  tt-fin                  binary-long.
01  tt-cuantos              binary-long.
01  tt-tabla.
    05 tt-final             binary-long occurs 5000.
    05 tt-marca             binary-long occurs 40000.
    05 tt-px                binary-long occurs 40000.
    05 tt-py                binary-long occurs 40000.
    05 bit-de               occurs 256.
       10 bandera-bit       binary-long occurs 8.
01  tt-cabo-x               binary-long.
01  tt-cabo-y               binary-long.
01  tt-inicio-x             binary-long.
01  tt-inicio-y             binary-long.
01  tt-control              binary-long.
01  tt-cx                   binary-long.
01  tt-cy                   binary-long.
01  tt-nx                   binary-long.
01  tt-ny                   binary-long.

*> CFF
01  ind-pos                 binary-double.
01  ind-n                   binary-long.
01  ind-ancho               binary-long.
01  ind-elegido             binary-long.
01  ind-datos               binary-double.
01  ind-despues             binary-double.
01  ele-ini                 binary-double.
01  ele-fin                 binary-double.
01  cff-pila.
    05 cff-num              binary-double occurs 64.
01  cff-n                   binary-long.
01  cff-rotas               binary-long.
01  nombre-conocido         binary-long.
01  cff-op                  binary-long.
01  cff-cadenas             binary-double.
01  cff-charset             binary-double.
01  cff-encoding            binary-double.
01  cff-letras              binary-double.
01  cff-fdarray             binary-double.
01  cff-privado             binary-double.
01  cff-privado-largo       binary-double.
01  cff-sub                 binary-double.
01  cff-es-cid              binary-long.
01  cff-hay-matriz          binary-long.
01  cff-matriz.
    05 cff-m                binary-double occurs 6.
01  cff-sid                 binary-long.
01  cff-formato             binary-long.
01  cff-restan              binary-long.
01  cff-real                pic x(40).
01  cff-real-n              binary-long.
01  cff-exponente           binary-long.
01  cff-mantisa             binary-double.
01  cff-decimales           binary-long.
01  cff-signo               binary-long.
01  cff-exp-signo           binary-long.
01  cff-en-exponente        binary-long.
01  cff-en-decimal          binary-long.
01  cff-medio               binary-long.
01  fds.
    05 fd-n                 binary-long value 0.
    05 fd-sub               binary-double occurs 5000.
01  fd-elegido              binary-long.

*> Interprete de letras Type1 y Type2. La pila va en 1/64 de unidad.
01  letra-pila.
    05 lp                   binary-long occurs 260.
01  lp-n                    binary-long.
01  lp-i                    binary-long.
01  lp-j                    binary-long.
01  lp-extra                binary-double.
01  pluma-x                 binary-long.
01  pluma-y                 binary-long.
01  abierta                 binary-long.
01  pistas-n                binary-long.
01  letra-op                binary-long.
01  letra-acaba             binary-long.
01  letra-pasos             binary-long.
01  letra-llamadas.
    05 letra-nivel          binary-long.
    05 letra-llamada        occurs 20.
       10 letra-vuelta      binary-double.
       10 letra-hasta       binary-double.
01  letra-fin               binary-double.
01  sub-global              binary-double.
01  sub-local               binary-double.
01  sub-numero              binary-long.
01  delta.
    05 de-x                 binary-long occurs 3.
    05 de-y                 binary-long occurs 3.
01  horizontal              binary-long.
01  acento-nivel            binary-long value 0.
01  acento-x                binary-long.
01  acento-y                binary-long.
01  acento-codigo           binary-long.
01  base-codigo             binary-long.
01  desvio-x                binary-long value 0.
01  desvio-y                binary-long value 0.
01  acento-lateral          binary-long value 0.
01  base-lateral            binary-long value 0.

*> Type3
01  letras-type3.
    05 type3-n              binary-long value 0.
    05 type3-pos            binary-double occurs 20000.

*> Type1
01  t1-tabla.
    05 t1-n                 binary-long value 0.
    05 t1-una               occurs 150000.
       10 t1-ini            binary-double.
       10 t1-largo          binary-long.
       10 t1-nombre         pic x(20).
01  t1-clave                binary-long.
01  t1-clave-doble          binary-double.
01  t1-clave-doble-p redefines t1-clave-doble usage pointer.
01  redefines t1-clave-doble.
    05 t1-clave-baja        binary-short unsigned.
01  t1-factor               binary-double value 52845.
01  t1-clave-par            binary-short unsigned.
01  redefines t1-clave-par.
    05 filler               pic x.
    05 t1-clave-alta        binary-char unsigned.
01  t1-cifrado              binary-long.
01  t1-claro                binary-long.
01  t1-claro-oct redefines t1-claro binary-char unsigned.
01  t1-saltar               binary-long.
01  sin-letra               binary-long.
01  letra-aparte            binary-long.
01  unir-n                  binary-long.
01  unir-lugar              binary-long.
01  t1-desde                binary-double.
01  t1-hasta                binary-double.
01  t1-destino              binary-double.
01  t1-indice               binary-long.
01  t1-otros.
    05 t1-otro              binary-long occurs 50.
01  t1-otros-n              binary-long.
01  t1-flexo                binary-long.
01  t1-flexo-n              binary-long.
01  t1-flexos.
    05 t1-fx                binary-long occurs 10.
    05 t1-fy                binary-long occurs 10.
01  tabla-xor.
    05 filler               occurs 256.
       10 xor-de            binary-char unsigned occurs 256.
01  xor-hecha               binary-long value 0.
01  xor-resto-a             binary-long.
01  xor-resto-b             binary-long.
01  xor-bit-a               binary-long.
01  xor-bit-b               binary-long.
01  xor-peso                binary-long.
01  xor-valor               binary-long.

*> CMap y ToUnicode
01  cm-modo                 binary-long.
01  cm-es-unicode           binary-long.
01  cm-n                    binary-long.
01  cm-valores.
    05 cm-valor             binary-double occurs 3.
    05 cm-largo             binary-long occurs 3.
01  cm-i                    binary-long.
01  cm-destino              binary-long.

*> Mostrar texto
01  tex-m.
    05 tm-a                 binary-double occurs 4.
01  tra-m.
    05 tr-a                 binary-double occurs 4.
01  letra-escala.
    05 gl-a                 binary-double.
    05 gl-b                 binary-double.
    05 gl-c                 binary-double.
    05 gl-d                 binary-double.
*> Con que se calculo la ultima escala, para no repetirla.
01  letra-ultima.
    05 letra-ultima-gl      pic x(32).
    05 letra-ultima-mt      pic x(32).
    05 letra-ultima-ctm     pic x(32).
    05 letra-ultima-tamano  binary-double.
    05 letra-ultima-tz      binary-double.
    05 letra-ultima-fu      binary-long value 0.
01  ori-x                   binary-double.
01  ori-x-p redefines ori-x                 usage pointer.
01  ori-y                   binary-double.
01  ori-y-p redefines ori-y                 usage pointer.
01  dos-32                  binary-double value 4294967296.
01  avance                  binary-double.
01  avance-p redefines avance               usage pointer.
01  tex-i                   binary-long.
01  tex-largo               binary-long.
01  tex-largo-codigo        binary-long.
01  tex-lista               binary-double.
01  tex-cadena              pic x(65536).
01  redefines tex-cadena.
    05 tex-byte             binary-char unsigned occurs 65536.
01  tex-estira              binary-double.
01  tex-propio              binary-double.
01  t3-pila.
    05 t3-uno               occurs 26.
       10 t3-cadena         pic x(1024).
       10 t3-largo          binary-long.
       10 t3-i              binary-long.
       10 t3-lista          binary-double.
       10 t3-fu             binary-long.
       10 t3-avance         binary-double.
01  sustituta-ruta          pic x(1200).
01  rec-ini                 binary-double.
01  rec-fin                 binary-double.
01  directorio-cmap         pic x(1000) value ruta-recursos.
01  juegos-texto            pic x(24) value "GB1   CNS1  Japan1Korea1".
01  redefines juegos-texto.
    05 juego-nombre         pic x(6) occurs 4.
01  cmap-juego              binary-long.
01  cmap-nivel              binary-long.
01  cmap-cadena.
    05 occurs 6.
       10 cmap-nombre       pic x(128).
       10 cmap-ini          binary-double.
       10 cmap-fin          binary-double.
01  nombre-previo           pic x(128).
*> Los nombres de fuente ya buscados, cada uno en el hueco de su resto.
01  nof-letras              pic x(16).
01  filler redefines nof-letras.
    05 nof-parte            binary-long unsigned occurs 4.
01  nof-suma                binary-double.
01  nof-i                   binary-long.
01  nof-ultimo              pic x(128) value low-values.
01  nof-ultimo-rec          binary-double value 0.
01  nof-ultimo-padre        binary-double value 0.
01  nof-ultima              binary-long value 0.
01  nombres-de-fuente.
    05 un-nombre-de-fuente  occurs 251.
       10 nof-fuente        binary-long value 0.
       10 nof-recursos      binary-double.
       10 nof-padre         binary-double.
       10 nof-nombre        pic x(128).
01  directorio-fuentes      pic x(1000) value ruta-fuentes.
*> Donde guarda el sistema sus fuentes, si se sabe, y la que se busca alli.
01  directorio-sistema      pic x(1000) value ruta-sistema.
01  sis-familia             pic x(40).
01  sis-fichero             pic x(40).
01  sis-i                   binary-long.
01  sis-n                   binary-long.
01  sustituta-nombre        pic x(40).
01  sustituta-estilo        pic x(12).
01  sustituta-urw           pic x(40).
01  cmap-destino            binary-long.
*> Letras de la codificacion que no trae la fuente prestada.
01  letras-sin-glifo        binary-long.
01  sustitutas.
    05 sustituta-n          binary-long value 0.
    05 una-sustituta        occurs 20.
       10 sus-ruta          pic x(1200).
       10 sus-ini           binary-double.
       10 sus-fin           binary-double.
01  sustituta-i             binary-long.
01  es-negrita              binary-long.
01  es-cursiva              binary-long.
01  letra-minuscula         pic x(128).

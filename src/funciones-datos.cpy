*> ============================================================ Funciones
*> Cada funcion del PDF se lee una vez. Sus numeros van seguidos en fnum y
*> las calculadoras, ya traducidas a ordenes, en cod.
78  max-funciones           value 2000.
78  max-fnum                value 4000000.
78  max-cod                 value 3000000.
01  funciones-datos.
    05 fn-n                 binary-long value 0.
    05 fn                   occurs 2000.
       10 fn-pos            binary-double.
       10 fn-exponente      binary-double.
       10 fn-tipo           binary-long.
       10 fn-ent            binary-long.
       10 fn-sal            binary-long.
       10 fn-dom            binary-long.
       10 fn-ran            binary-long.
       10 fn-a              binary-long.
       10 fn-b              binary-long.
       10 fn-c              binary-long.
01  fnum-n                  binary-long value 0.
01  fnum-tabla              based.
    05 fnum                 binary-double occurs 4000000.
01  fnum-puntero            usage pointer value null.
01  cod-n                   binary-long value 0.
01  ordenes                 based.
    05 una-orden            occurs 3000000.
       10 cod-valor         binary-double.
       10 cod-real redefines cod-valor      comp-2.
       10 cod-op            binary-long.
       10 cod-salto         binary-long.
01  fn-i                    binary-long.
01  fn-k                    binary-long.
01  fn-raiz                 binary-long.
01  fn-hallada              binary-long.
01  fn-lista                binary-long.
01  fn-lugar                binary-double.
01  fn-sigue                binary-double.
01  fn-primero              binary-long.
01  fn-copia                pic x(256).
01  fn-juntas.
    05 fn-junta             binary-double occurs 32.
01  fn-guarda.
    05 fng-dic              binary-double.
    05 fng-ini              binary-double.
    05 fng-fin              binary-double.
    05 fng-zona             binary-double.
    05 fng-filtro           pic x(40).

01  fun-pos                 binary-double.
01  fun-ent-n               binary-long.
01  fun-sal-n               binary-long.
01  fun-entradas.
    05 fun-ent              binary-double occurs 32.
01  fun-salidas.
    05 fun-sal              binary-double occurs 32.

*> Muestras
01  mue-total               binary-double.
01  mue-bits                binary-long.
01  mue-acum                binary-double.
01  mue-acum-p redefines mue-acum           usage pointer.
01  mue-hay                 binary-long.
01  mue-valor               binary-double.
01  mue-valor-p redefines mue-valor         usage pointer.
01  mue-tope                binary-double.
01  mue-p                   binary-double.
01  mue-canal               binary-long.
01  mue-base                binary-double.
01  mue-base-p redefines mue-base           usage pointer.
01  mue-paso                binary-double.
01  mue-paso-p redefines mue-paso           usage pointer.
01  mue-peso                binary-double.
01  mue-peso-p redefines mue-peso           usage pointer.
01  mue-suma                binary-double.
01  mue-suma-p redefines mue-suma           usage pointer.
01  mue-ejes.
    05 mue-eje              occurs 32.
       10 mue-ent           binary-double.
       10 mue-ent-p redefines mue-ent       usage pointer.
       10 mue-frac          binary-double.
       10 mue-frac-p redefines mue-frac     usage pointer.
       10 mue-salto         binary-double.
01  mue-esquina             binary-long.
01  mue-esquinas            binary-long.
01  mue-resto               binary-long.
01  mue-mitad               binary-long.
01  dos-listo               binary-long value 0.
01  dos-tabla.
    05 dos-de               binary-double occurs 63.

*> Calculadora. cal-r es el resultado; los demas, valores de paso.
01  cal-pila.
    05 cal                  binary-double occurs 300.
01  cal-pila-partes redefines cal-pila.
    05 cal-fondo            pic x(80).
01  cal-pila-reales redefines cal-pila.
    05 cal-real             comp-2 occurs 300.
*> 1 si alguna cuenta se sale de lo que cabe por mil millones.
01  cal-gran                binary-long value 0.
01  cal-tope                binary-double value 2000000000000000000.
01  cal-tope-menos          binary-double value -2000000000000000000.
01  cal-medio               binary-double value 9000000000000000.
01  cal-medio-menos         binary-double value -9000000000000000.
01  cal-m                   binary-double.
01  cal-m-p redefines cal-m                 usage pointer.
01  real-a                  comp-2.
01  real-b                  comp-2.
01  real-r                  comp-2.
01  real-suma               comp-2.
01  real-ent                binary-double.
01  real-ent-b              binary-double.
01  cal-copia.
    05 cal-c                binary-double occurs 300.
01  cal-n                   binary-long.
01  cal-a                   binary-double.
01  cal-b                   binary-double.
01  cal-b-p redefines cal-b                 usage pointer.
01  cal-r                   binary-double.
01  cal-r-p redefines cal-r                 usage pointer.
01  cal-op                  binary-long.
01  cal-i                   binary-long.
01  cal-j                   binary-long.
01  cal-cuantos             binary-long.
01  cal-giro                binary-long.
01  cod-i                   binary-long.
01  cod-hecho               binary-long.
01  bloques.
    05 blq-n                binary-long.
    05 blq                  occurs 100.
       10 blq-estado        binary-long.
       10 blq-jz            binary-long.
       10 blq-jmp           binary-long.
01  raz-n                   binary-double.
01  raz-d                   binary-double.
01  raz                     binary-double.
01  raz-p redefines raz                     usage pointer.
01  nat-x                   binary-double.
01  nat-x-p redefines nat-x                 usage pointer.
01  nat-y                   binary-double.
01  nat-y-p redefines nat-y                 usage pointer.
01  nat-z                   binary-double.
01  nat-z-p redefines nat-z                 usage pointer.
01  nat-z2                  binary-double.
01  nat-z2-p redefines nat-z2               usage pointer.
01  nat-s                   binary-double.
01  nat-s-p redefines nat-s                 usage pointer.
01  nat-k                   binary-double.
01  nat-k-p redefines nat-k                 usage pointer.
01  nat-i                   binary-long.
01  nat-par                 binary-double.
01  nat-e                   binary-double.
01  raiz-de                 binary-double.
01  raiz-de-p redefines raiz-de             usage pointer.
01  raiz                    binary-double.
01  raiz-p redefines raiz                   usage pointer.
01  raiz-otra               binary-double.
01  raiz-otra-p redefines raiz-otra         usage pointer.
01  raiz-previa             binary-double value 1.
*> 1/(2k+1) y los coeficientes del arco tangente, por 2 ** 30.
01  serie-ln-valores.
    05 binary-double value 1073741824.
    05 binary-double value 357913941.
    05 binary-double value 214748365.
    05 binary-double value 153391689.
    05 binary-double value 119304647.
    05 binary-double value 97612893.
    05 binary-double value 82595525.
    05 binary-double value 71582788.
01  redefines serie-ln-valores.
    05 serie-ln             binary-double occurs 8.
01  serie-atan-valores.
    05 binary-double value 1073741824.
    05 binary-double value -357911922.
    05 binary-double value 214679118.
    05 binary-double value -152566896.
    05 binary-double value 114420763.
    05 binary-double value -80841635.
    05 binary-double value 46073847.
    05 binary-double value -17357828.
    05 binary-double value 3077586.
01  redefines serie-atan-valores.
    05 serie-atan           binary-double occurs 9.
*> Seno cada decima de grado, por mil millones.
01  seno-listo              binary-long value 0.
01  seno-tabla.
    05 seno                 binary-double occurs 3602.
*> Los subindices no admiten literales de mas de 31 bits.
01  vuelta-entera           binary-double value 360000000000.
01  seno-a                  pic s9v9(18) comp-3.
01  seno-b                  pic s9v9(18) comp-3.
01  seno-c                  pic s9v9(18) comp-3.
01  seno-pa                 pic s9v9(18) comp-3 value 0.001745328365898309.
01  seno-pb                 pic s9v9(18) comp-3 value 0.999998476913287699.

*> =============================================================== Colores
01  lab-fx                  binary-double.
01  lab-fx-p redefines lab-fx               usage pointer.
01  lab-fy                  binary-double.
01  lab-fy-p redefines lab-fy               usage pointer.
01  lab-fz                  binary-double.
01  lab-fz-p redefines lab-fz               usage pointer.
01  lab-valor               binary-double.
01  lab-valor-p redefines lab-valor         usage pointer.
*> Curva de sRGB en 4096 pasos.
01  gama-hecha              binary-long value 0.
01  gama-tabla.
    05 gama                 binary-double occurs 4098.
01  gama-i-64               binary-double value 0.
01  gama-i-p redefines gama-i-64            usage pointer.
01  gama-i redefines gama-i-64              binary-long.
01  compo-p                 usage pointer.
01  compo-num redefines compo-p             binary-double.
copy "tintas-datos.cpy".
01  tinta                   binary-long.
01  tinta-partes.
    05 filler               occurs 4.
       10 tinta-parte       binary-double occurs 2.
       10 tinta-salto       binary-long.
01  tinta-celda             binary-long.
01  tinta-base              binary-long.
01  tinta-peso              binary-double.
01  tinta-peso-p redefines tinta-peso       usage pointer.
01  tinta-r                 binary-double.
01  tinta-r-p redefines tinta-r             usage pointer.
01  tinta-g                 binary-double.
01  tinta-g-p redefines tinta-g             usage pointer.
01  tinta-b                 binary-double.
01  tinta-b-p redefines tinta-b             usage pointer.
01  ti-c                    binary-long.
01  ti-m                    binary-long.
01  ti-y                    binary-long.
01  ti-k                    binary-long.

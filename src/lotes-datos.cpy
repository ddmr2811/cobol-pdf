*> ================================================ Calculadoras por lotes
*> Un programa de color largo se traduce de pila a registros y se ejecuta con
*> 64 pixeles a la vez. Cada registro tiene un valor por pixel, con 32 bits de
*> parte entera y 32 de fraccion. Las condiciones son 0 o -1.
78  max-ins                 value 3000000.
78  lote-minimo             value 300.
*> El registro 1 es cero; siguen los de paso y, desde primer-fijo, constantes.
78  ultimo-paso             value 121.
78  primer-fijo             value 122.
78  max-registros           value 320.
01  ins-tabla               based.
    05 ins                  occurs 3000000.
       10 ins-op            binary-long.
       10 ins-z             binary-long.
       10 ins-a             binary-long.
       10 ins-b             binary-long.
       10 ins-c             binary-long.
       10 ins-llave         binary-long.
       10 ins-repetida      binary-long.
       10 ins-s             binary-long.
       10 ins-k             binary-double.
       10 ins-m             binary-double.
01  una                     based.
    05 una-op               binary-long.
    05 una-z                binary-long.
    05 una-a                binary-long.
    05 una-b                binary-long.
    05 una-c                binary-long.
    05 una-llave            binary-long.
    05 una-repetida         binary-long.
    05 una-s                binary-long.
    05 una-k                binary-double.
    05 una-m                binary-double.
01  ins-puntero             usage pointer value null.
01  ins-n                   binary-long value 0.
01  ins-i                   binary-long.
01  carriles.
    05 registro             occurs 320.
       10 registro-valor    binary-double occurs 64.
*> El sello dice cuando se escribio y la llave, que calculo guarda.
01  registros-estado.
    05 filler               occurs 320.
       10 sello             binary-double.
       10 hay-sello         binary-double.
       10 llave-en          binary-long.
       10 hay               binary-long.
01  lote-reloj              binary-double value 0.
01  xa-numeros             based.
    05 xa                   binary-double occurs 64.
01  xa-mitades             based.
    05 filler               occurs 64.
       10 xa-bajo           binary-long unsigned.
       10 xa-alto           binary-long.
01  xb-numeros             based.
    05 xb                   binary-double occurs 64.
01  xb-mitades             based.
    05 filler               occurs 64.
       10 xb-bajo           binary-long unsigned.
       10 xb-alto           binary-long.
01  xc-numeros             based.
    05 xc                   binary-double occurs 64.
01  xc-mitades             based.
    05 filler               occurs 64.
       10 xc-bajo           binary-long unsigned.
       10 xc-alto           binary-long.
01  xz-numeros             based.
    05 xz                   binary-double occurs 64.
01  xz-mitades             based.
    05 filler               occurs 64.
       10 xz-bajo           binary-long unsigned.
       10 xz-alto           binary-long.
01  xz-punteros             based.
    05 xz-p                 usage pointer occurs 64.
01  carril                  binary-long.
01  cero-natural            binary-double unsigned value 0.
01  lote-hay                binary-double.
01  lote-hay-p redefines lote-hay           usage pointer.
01  lote-num                binary-double.
01  lote-num-p redefines lote-num           usage pointer.
01  base-32                  binary-double value 4294967296.
01  mitad-baja              binary-double value 4294967295.
*> Vueltas de grado, por 2 ** 48 y por 2 ** 32, y seno en 16384 pasos.
01  vuelta-48               binary-double value 781874935307.
01  vuelta-32               binary-double value 11930465.
01  paso-seno               binary-double value 17179869183.
01  paso-vuelta             binary-double value 281474976710655.
01  sen-pa                  pic s9v9(18) comp-3 value 0.000383495187571396.
01  sen-pb                  pic s9v9(18) comp-3 value 0.999999926465717851.
01  sen-listo               binary-long value 0.
01  sen-tabla.
    05 filler               occurs 16385.
       10 sen               binary-double.
       10 sen-salto         binary-double.
01  sen-giros-tabla.
    05 sen-giro             binary-double occurs 64.
01  redefines sen-giros-tabla.
    05 sen-giro-p           usage pointer occurs 64.
01  sen-casilla-64          binary-double value 0.
01  sen-casilla-p redefines sen-casilla-64  usage pointer.
01  sen-casilla redefines sen-casilla-64    binary-long.

*> Traduccion. sim es la pila: sim-r es el registro, o 0 si es la constante
*> sim-k. sim-t: 1 numero, 2 entero, 3 condicion.
01  lote-fn                 binary-long value 0.
01  lote-vale               binary-long value 0.
01  probar-x                binary-long.
01  probar-y                binary-long.
01  sim-n                   binary-long.
01  pila-sim.
    05 sim                  occurs 100.
       10 sim-r             binary-long.
       10 sim-t             binary-long.
       10 sim-k             binary-double.
01  otra-sim.
    05 osi                  occurs 100.
       10 osi-r             binary-long.
       10 osi-t             binary-long.
       10 osi-k             binary-double.
01  sim-suelta              pic x(16).
01  marco-n                 binary-long.
01  marcos.
    05 marco                occurs 20.
       10 marco-c           binary-long.
       10 marco-estado      binary-long.
       10 marco-fin         binary-long.
       10 marco-ins         binary-long.
       10 marco-altura      binary-long.
       10 marco-altura-si   binary-long.
       10 marco-antes.
          15 maa            occurs 100.
             20 maa-r       binary-long.
             20 maa-t       binary-long.
             20 maa-k       binary-double.
       10 marco-si.
          15 mas            occurs 100.
             20 mas-r       binary-long.
             20 mas-t       binary-long.
             20 mas-k       binary-double.
01  claves-tabla.
    05 filler               occurs 320.
       10 clv-op           binary-long.
       10 clv-a            binary-long.
       10 clv-b            binary-long.
       10 clv-id           binary-long.
       10 clv-k            binary-double.
       10 clv-viva         binary-long.
01  marca-viva              binary-long.
01  llave-n                 binary-long value 0.
01  fijos-n                 binary-long.
01  turno                   binary-long.
01  lot-op                  binary-long.
01  lot-a                   binary-long.
01  lot-b                   binary-long.
01  lot-z                   binary-long.
01  lot-t                   binary-long.
01  lot-k                   binary-double.
01  lot-uno.
    05 uno-r                binary-long.
    05 uno-t                binary-long.
    05 uno-k                binary-double.
01  lot-dos.
    05 dos-r                binary-long.
    05 dos-t                binary-long.
    05 dos-k                binary-double.
01  lot-i                   binary-long.
01  lot-j                   binary-long.
01  lot-veces               binary-long.
01  lot-cuantos             binary-long.
01  lote-salidas.
    05 lote-sal             binary-long occurs 32.
01  lote-sal-n              binary-long.
01  lote-col                binary-long.
01  lote-dentro             binary-long.
01  dentro-tabla.
    05 dentro               binary-long occurs 64.

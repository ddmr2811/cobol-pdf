*> ================================================================= JPEG
01  jp-mal                  binary-long.
01  jp-hay-tablas           binary-long value 0.
01  jp-p                    binary-long.
01  jp-fin                  binary-long.
01  jp-sig                  binary-long.
01  jp-marca                binary-long.
01  jp-w                    binary-long.
01  jp-h                    binary-long.
01  jp-nc                   binary-long.
01  jp-progresivo           binary-long.
01  jp-intervalo            binary-long.
01  jp-transforma           binary-long.
01  jp-letras               pic x(3).
*> Lado de cada bloque ya reducido: 8, 4, 2 o 1 pixeles.
01  jp-n                    binary-long.
01  jp-hmax                 binary-long.
01  jp-vmax                 binary-long.
01  jp-mcux                 binary-long.
01  jp-mcuy                 binary-long.
01  jp-componentes.
    05 jp-comp              occurs 4.
       10 jc-id             binary-long.
       10 jc-h              binary-long.
       10 jc-v              binary-long.
       10 jc-tq             binary-long.
       10 jc-bw             binary-long.
       10 jc-bh             binary-long.
       10 jc-cols           binary-long.
       10 jc-rows           binary-long.
       10 jc-w              binary-long.
       10 jc-alto           binary-long.
       10 jc-fila           binary-long.
       10 jc-ini            binary-double.
       10 jc-coef           binary-double.
       10 jc-pred           binary-long.
       10 jc-td             binary-long.
       10 jc-ta             binary-long.
01  jp-c                    binary-long.
01  jp-i                    binary-long.
01  jp-j                    binary-long.
01  jp-k                    binary-long.
01  jp-total                binary-double.
01  jp-reservado            binary-double value 0.
01  coeficientes            based.
    05 co                   binary-short occurs 134000000.
01  jp-cb                   binary-long.
01  jp-ca                   binary-double.
01  jp-ca-p redefines jp-ca             usage pointer.

*> Tablas de Huffman con 16 bits de vista: 1 a 4 de DC, 5 a 8 de AC.
01  huffman.
    05 ht-tabla             occurs 8.
       10 ht-entrada        occurs 65536.
          15 ht-largo       binary-char unsigned.
          15 ht-salto       binary-char unsigned.
          15 ht-talla       binary-char unsigned.
01  ht                      binary-long.
01  ht-cuentas.
    05 ht-cuenta            binary-long occurs 16.
01  ht-hechas               binary-long.
01  ht-octetos              binary-long.
01  ht-lugar                binary-long.
01  ht-largo-codigo         binary-long.
01  ht-valor                binary-long.
01  cuantos-jpeg.
    05 cq-tabla             occurs 4.
       10 cq                binary-long occurs 64.
01  zigzag-texto.
    05 pic x(64) value
     "0102091710030411182533261912050613202734414942352821140708152229".
    05 pic x(64) value
     "3643505758514437302316243138455259605346393240475461625548566364".
01  redefines zigzag-texto.
    05 zz                   pic 99 occurs 64.
01  zigzag.
    05 zn                   binary-long occurs 64.

*> Lector de bits
01  jb-p                    binary-double.
01  jb-tope                 binary-double.
01  jb-off                  binary-long.
01  jb-ventana              binary-double.
01  jb-ventana-p redefines jb-ventana   usage pointer.
01  redefines jb-ventana.
    05 jb-1                 pic x.
    05 jb-2                 pic x.
    05 jb-3                 pic x.
    05 jb-4                 pic x.
    05 filler               pic x(4).
01  redefines jb-ventana.
    05 filler               pic x(2).
    05 jb-16                binary-short unsigned.
01  jb-producto             binary-double.
01  redefines jb-producto.
    05 filler               pic x(2).
    05 jb-alto              binary-short unsigned.
01  jb-indice               binary-long.
01  jb-largo                binary-long.
01  jb-salto                binary-long.
01  jb-s                    binary-long.
01  jb-valor                binary-long.

*> Barridos
01  ba-n                    binary-long.
01  ba-comps.
    05 ba-c                 binary-long occurs 4.
01  ba-ss                   binary-long.
01  ba-se                   binary-long.
01  ba-ah                   binary-long.
01  ba-al                   binary-long.
01  ba-suma                 binary-long.
01  ba-eob                  binary-long.
01  ba-cuenta               binary-long.
01  ba-cols                 binary-long.
01  ba-rows                 binary-long.
01  ba-x                    binary-long.
01  ba-y                    binary-long.
01  ba-i                    binary-long.
01  ba-h                    binary-long.
01  ba-v                    binary-long.
01  ba-bx                   binary-long.
01  ba-by                   binary-long.
01  ba-tramo                binary-long.
01  ba-tramos-n             binary-long.
01  ba-tramos.
    05 ba-tramo-ini         binary-double occurs 300000.
01  ba-r                    binary-long.
01  ba-nuevo                binary-long.
01  ba-guarda               binary-double.

*> Bloque de 8 x 8 y su transformada inversa
01  bloque.
    05 bl                   binary-long occurs 64.
01  bloque-ultimo           binary-long.
01  medio-bloque.
    05 mbl                  binary-long occurs 64.
01  id-entra.
    05 en                   binary-double occurs 8.
01  redefines id-entra.
    05 en-p                 usage pointer occurs 8.
01  id-sale.
    05 sa-uno               occurs 8.
       10 sa                binary-double.
       10 sa-p redefines sa usage pointer.
       10 redefines sa.
          15 filler         pic x(2).
          15 sa-16          binary-long.
          15 filler         pic x(2).
       10 redefines sa.
          15 filler         pic x(3).
          15 sa-24          binary-long.
          15 filler         pic x.
01  id-redondeo             binary-double.
01  id-z1                   binary-double.
01  id-z1-p redefines id-z1             usage pointer.
01  id-z2                   binary-double.
01  id-z2-p redefines id-z2             usage pointer.
01  id-z3                   binary-double.
01  id-z3-p redefines id-z3             usage pointer.
01  id-z4                   binary-double.
01  id-z4-p redefines id-z4             usage pointer.
01  id-z5                   binary-double.
01  id-z5-p redefines id-z5             usage pointer.
01  id-t0                   binary-double.
01  id-t0-p redefines id-t0             usage pointer.
01  id-t1                   binary-double.
01  id-t1-p redefines id-t1             usage pointer.
01  id-t2                   binary-double.
01  id-t2-p redefines id-t2             usage pointer.
01  id-t3                   binary-double.
01  id-t3-p redefines id-t3             usage pointer.
01  id-e0                   binary-double.
01  id-e0-p redefines id-e0             usage pointer.
01  id-e1                   binary-double.
01  id-e1-p redefines id-e1             usage pointer.
01  id-e2                   binary-double.
01  id-e2-p redefines id-e2             usage pointer.
01  id-e3                   binary-double.
01  id-e3-p redefines id-e3             usage pointer.
01  id-d0                   binary-double.
01  id-d0-p redefines id-d0             usage pointer.
01  id-d1                   binary-double.
01  id-d1-p redefines id-d1             usage pointer.
01  id-i                    binary-long.
01  id-j                    binary-long.
01  id-valor                binary-long.
01  redefines id-valor.
    05 id-octeto            pic x.
01  id-destino              binary-double.
01  id-destino-p redefines id-destino   usage pointer.
01  id-q                    binary-double.
01  id-ocho                 pic x(8).

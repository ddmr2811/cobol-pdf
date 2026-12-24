*> ============================================ Anotaciones sin apariencia
01  anot-tipo               pic x(16).
01  anot-orden              pic x(4).
01  anot-edit               pic -(10)9.9(6).
01  anot-num                binary-double.
01  anot-grosor             binary-double.
01  anot-hay-color          binary-long.
01  anot-hay-fondo          binary-long.
01  anot-subruta            binary-long.
01  anot-lado               binary-long.
01  anot-n                  binary-long.
01  anot-i                  binary-long.
01  anot-j                  binary-long.
01  anot-x                  binary-double.
01  anot-y                  binary-double.
01  anot-cx                 binary-double.
01  anot-cy                 binary-double.
01  anot-rx                 binary-double.
01  anot-ry                 binary-double.
01  anot-parte              binary-long.
01  anot-lugar              binary-double.
01  anot-ini                binary-double.
01  anot-fin                binary-double.
*> Controles y extremos de las cuatro curvas, en diezmilesimas del radio.
01  elipse-texto.
    05 pic x(36) value "+10000+05523+05523+10000+00000+10000".
    05 pic x(36) value "-05523+10000-10000+05523-10000+00000".
    05 pic x(36) value "-10000-05523-05523-10000+00000-10000".
    05 pic x(36) value "+05523-10000+10000-05523+10000+00000".
01  redefines elipse-texto.
    05 filler               occurs 12.
       10 elipse-x          pic s9(5) sign leading separate.
       10 elipse-y          pic s9(5) sign leading separate.

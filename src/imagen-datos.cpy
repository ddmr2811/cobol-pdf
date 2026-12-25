*> ============================================================= Imagenes
copy "jpeg-datos.cpy".
copy "jpx-datos.cpy".
78  max-textura             value 268435456.
*> Imagenes ya reducidas a su tamano en pantalla: color (3) y alfa (1).
01  texturas                based.
    05 tx-texto             pic x(268435456).
    05 tx-octetos redefines tx-texto.
       10 tx                binary-char unsigned occurs 268435456.
01  tx-reservada            binary-long value 0.
01  tx-fin                  binary-double value 0.
01  tx-temporal             binary-double.

01  imagenes.
    05 ih-n                 binary-long value 0.
    05 ih                   occurs 2000.
       10 ih-dic            binary-double.
       10 ih-tw             binary-long.
       10 ih-th             binary-long.
       10 ih-mascara        binary-long.
       10 ih-vecino         binary-long.
       10 ih-suave          binary-long.
       10 ih-fino           binary-long.
       10 ih-ax             binary-double.
       10 ih-cy             binary-double.
       10 ih-textura        occurs 2.
          15 ih-ini         binary-double.
          15 ih-w           binary-long.
          15 ih-h           binary-long.
01  ih-i                    binary-long.

*> Colocacion en la pagina. El punto (s, t) de la imagen, de 0 a 1 desde
*> arriba a la izquierda, cae en o + s * a + t * c.
01  img-suave-antes         binary-long.
*> Letras hechas con imagenes: se colocan al cuarto de pixel, sin ajustar.
*> img-fino es 0, o 1 mas el desplazamiento en cuartos (x + 4 * y).
01  en-type3                binary-long value 0.
01  img-fino                binary-long value 0.
01  img-sin-fino            binary-long value 0.
01  img-qx                  binary-double.
01  img-qy                  binary-double.
01  img-dx                  binary-double.
01  img-dy                  binary-double.
01  img-fax                 binary-double.
01  img-fcy                 binary-double.
01  re-tope                 binary-double.
01  img-dic                 binary-double.
01  img-recta               binary-long.
01  img-tw                  binary-long.
01  img-th                  binary-long.
01  img-ox                  binary-double.
01  img-oy                  binary-double.
01  img-ax                  binary-double.
01  img-ay                  binary-double.
01  img-cx                  binary-double.
01  img-cy                  binary-double.
01  img-x0                  binary-double.
01  img-x1                  binary-double.
01  img-y0                  binary-double.
01  img-y1                  binary-double.
01  img-det                 pic s9(36) comp-3.
01  img-px                  binary-double.
01  img-py                  binary-double.

*> Cabecera de la imagen que se esta leyendo
01  ima-dic                 binary-double.
01  ima-w                   binary-long.
01  ima-h                   binary-long.
01  ima-bits                binary-long.
01  ima-es-mascara          binary-long.
01  ima-suave               binary-long.
01  ima-mal                 binary-long.
01  ima-esp                 binary-long.
01  ima-nc                  binary-long.
01  ima-ycc                 binary-long.
01  ima-hay-decode          binary-long.
01  ima-invertida           binary-long.
01  ima-decode.
    05 ima-dec              binary-double occurs 64.
01  ima-suave-pos           binary-double.
01  ima-mascara-pos         binary-double.
01  ima-hay-clave           binary-long.
01  ima-claves.
    05 ima-clave            binary-double occurs 64.
01  ima-tope                binary-long.
01  ima-fila                binary-double.
01  ima-falta               binary-double.
01  ima-necesita            binary-double.
01  ima-rw                  binary-long.
01  ima-rh                  binary-long.
01  ima-puntos              binary-double.
01  ima-guarda              binary-double.
01  canales.
    05 ca                   occurs 32.
       10 ca-ini            binary-double.
       10 ca-w              binary-long.
       10 ca-h              binary-long.
       10 ca-fila           binary-long.
       10 ca-paso           binary-long.
01  ca-i                    binary-long.
01  ca-j                    binary-long.
01  ca-k                    binary-double.
01  ca-p                    binary-long.
01  ca-q                    binary-long.
01  ca-v                    binary-long.
01  ca-v2                   binary-long.
01  ca-v3                   binary-long.
01  ca-r                    binary-long.
01  redefines ca-r.
    05 ca-r-oct             pic x.
01  ca-dentro               binary-long.
01  expansion.
    05 expande              pic x(8) occurs 256.
01  expansion-bits          binary-long value 0.
01  exp-hecho-bits          binary-long value 0.
01  exp-hecho-escala        binary-long value 0.
01  expansion-escala        binary-long.
01  exp-cuantos             binary-long.
*> Un MOVE a texto(posicion:3) pasa por la biblioteca. A un campo fijo que se
*> coloca donde toca, no.
01  tres-ya                 pic x(3) based.
01  ocho-ya                 pic x(8) based.
01  paleta.
    05 paleta-color         pic x(3) occurs 256.
01  tabla-decode.
    05 filler               occurs 32.
       10 dec-octeto        binary-char unsigned occurs 256.
01  tabla-decode-larga.
    05 filler               occurs 32.
       10 dec-valor         binary-double occurs 256.
01  clave-pixel             pic x(8).
01  clave-previa            pic x(8).
01  color-previo            pic x(3).
01  colores-hechos.
    05 hecho-color          occurs 4099.
       10 hecho-clave       pic x(8).
       10 hecho-rgb         pic x(3).
01  hecho-suma              binary-long.
01  tablas-ycc.
    05 ycc-hechas           binary-long value 0.
    05 ycc-y                binary-double occurs 256.
    05 ycc-rr               binary-double occurs 256.
    05 ycc-gb               binary-double occurs 256.
    05 ycc-gr               binary-double occurs 256.
    05 ycc-bb               binary-double occurs 256.
01  tablas-tinta.
    05 tintas-hechas        binary-long value 0.
    05 tin-paso             occurs 256.
       10 tin-celda         binary-long.
       10 tin-peso          binary-long.
       10 tin-lista         binary-long.
       10 tin-por-9         binary-long.
       10 tin-por-81        binary-long.
01  tin-puntero             usage pointer value null.
01  tin-tabla               based.
    05 filler               occurs 256.
       10 filler            occurs 729.
          15 tin-q          binary-long occurs 3.
*> Los ocho vecinos de una mezcla dentro de la tabla de su negro.
01  tin-n                   binary-double.
01  tin-n-p redefines tin-n             usage pointer.
01  tin-vecinos.
    05 tin-v                binary-double occurs 8.
01  redefines tin-vecinos.
    05 tin-v-p              usage pointer occurs 8.
01  tin-bajo                binary-long.
01  tin-c                   binary-long.
01  tin-m                   binary-long.
01  tin-y                   binary-long.
01  tin-k                   binary-long.
01  tin-a                   binary-double.
01  tin-a-p redefines tin-a             usage pointer.
01  tin-b                   binary-double.
01  tin-b-p redefines tin-b             usage pointer.
01  tin-d                   binary-double.
01  tin-d-p redefines tin-d             usage pointer.
01  tin-e                   binary-double.
01  tin-e-p redefines tin-e             usage pointer.
01  tin-f                   binary-double.
01  tin-f-p redefines tin-f             usage pointer.
01  redefines tin-f.
    05 filler               pic x(4).
    05 tin-octeto           pic x.
01  tin-color               pic x(3).

*> Cambio de tamano de un canal
01  re-ini                  binary-double.
01  re-ini-p redefines re-ini           usage pointer.
01  re-fila                 binary-double.
01  re-paso                 binary-long.
01  re-w                    binary-long.
01  re-h                    binary-long.
01  re-tw                   binary-long.
01  re-th                   binary-long.
01  re-q                    binary-double.
01  re-q-p redefines re-q               usage pointer.
01  re-tpaso                binary-long.
01  re-p-64 binary-double value 0.
01  re-p-p redefines re-p-64 usage pointer.
01  re-p redefines re-p-64 binary-long.
01  re-c                    binary-long.
01  re-r                    binary-long.
01  re-k                    binary-long.
01  re-n                    binary-long.
01  re-b                    binary-double.
01  re-b2                   binary-double.
01  re-f                    binary-long.
01  re-g                    binary-long.
01  re-suma                 binary-double.
01  re-suma-p redefines re-suma         usage pointer.
01  re-resto                binary-double.
01  re-resto-p redefines re-resto       usage pointer.
01  re-peso                 binary-double.
01  re-pesos                binary-double.
01  re-producto             binary-double.
01  re-producto-p redefines re-producto usage pointer.
01  redefines re-producto.
    05 filler               pic x(6).
    05 re-octeto            binary-char unsigned.
01  re-valor                binary-long.
01  re-hecho-w              binary-long value -1.
01  re-hecho-tw             binary-long value -1.
01  re-hecho-h              binary-long value -1.
01  re-hecho-th             binary-long value -1.
01  re-hecho-suave          binary-long value -1.
01  re-eje-de               binary-long.
01  re-eje-a                binary-long.
01  re-lim-a                binary-double.
01  re-lim-b                binary-double.
01  re-ent-a                binary-double.
01  re-ent-b                binary-double.
01  re-fila-a               binary-long.
01  re-fila-b               binary-long.
*> Imagen de un bit por punto que se reduce sin desplegarla.
01  ima-un-bit              binary-long value 0.
01  ima-admite-bit          binary-long value 0.
01  dos-colores.
    05 dos-color            binary-char unsigned occurs 6.
01  bit-a                   binary-double.
01  bit-b                   binary-double.
01  bit-o                   binary-double.
01  bit-o-p redefines bit-o             usage pointer.
01  bit-ob                  binary-double.
01  bit-r                   binary-long.
01  bit-rb                  binary-long.
01  bit-suma                binary-double.
01  bit-suma-p redefines bit-suma       usage pointer.
01  bit-tablas.
    05 bit-hecha            binary-long value 0.
*>  bit-cuantos(r + 1, byte + 1): unos entre los r primeros bits.
    05 filler               occurs 9.
       10 bit-cuantos       binary-char unsigned occurs 256.
*> Al reducir: pixeles enteros y parte del siguiente. Al ampliar: vecino y
*> peso del otro vecino. Todo en 1/4096.
01  ejes.
    05 filler               occurs 2.
       10 eje-uno           occurs 8200.
          15 eje-n          binary-long.
          15 eje-f          binary-long.
01  filas.
    05 fila-h               binary-double occurs 8200.
    05 fila-s               binary-double occurs 8200.
    05 fila-z               binary-double occurs 8200.
01  redefines filas.
    05 fila-h-p             usage pointer occurs 8200.
    05 fila-s-p             usage pointer occurs 8200.
    05 fila-z-p             usage pointer occurs 8200.

*> Lectura de las texturas al pintar
01  muestreos.
    05 mu                   occurs 2.
       10 mu-ini            binary-double.
       10 mu-w              binary-long.
       10 mu-h              binary-long.
       10 mu-du             binary-double.
       10 mu-dv             binary-double.
       10 mu-u              binary-double.
       10 mu-u-p redefines mu-u usage pointer.
       10 redefines mu-u.
          15 filler         pic x(3).
          15 mu-u-frac      binary-char unsigned.
          15 mu-u-ent       binary-long.
       10 mu-v              binary-double.
       10 mu-v-p redefines mu-v usage pointer.
       10 redefines mu-v.
          15 filler         pic x(3).
          15 mu-v-frac      binary-char unsigned.
          15 mu-v-ent       binary-long.
01  mu-i                    binary-long.
01  mu-celda                binary-long.
01  mu-col                  binary-long.
01  mu-fil                  binary-long.
01  mu-col2                 binary-long.
01  mu-fil2                 binary-long.
01  mu-p1-64 binary-double value 0.
01  mu-p1-p redefines mu-p1-64 usage pointer.
01  mu-p1 redefines mu-p1-64 binary-long.
01  mu-p2-64 binary-double value 0.
01  mu-p2-p redefines mu-p2-64 usage pointer.
01  mu-p2 redefines mu-p2-64 binary-long.
01  mu-p3-64 binary-double value 0.
01  mu-p3-p redefines mu-p3-64 usage pointer.
01  mu-p3 redefines mu-p3-64 binary-long.
01  mu-p4-64 binary-double value 0.
01  mu-p4-p redefines mu-p4-64 usage pointer.
01  mu-p4 redefines mu-p4-64 binary-long.
01  mu-fu                   binary-long.
01  mu-fv                   binary-long.
01  mu-canal                binary-long.
01  mu-valor                binary-long.
01  redefines mu-valor.
    05 filler               pic x(2).
    05 mu-octeto            binary-char unsigned.
01  mu-suave                binary-long.

*> Imagenes en linea (BI ... ID ... EI)
01  linea-dic               binary-double value 0.
01  linea-ini               binary-double.
01  linea-fin               binary-double.
01  linea-desde             binary-double.

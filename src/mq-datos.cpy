*> ============================================= Descodificador aritmetico
*> El "MQ" de JBIG2 (T.88, anexo E) y JPEG 2000 (T.800, anexo C). La tabla
*> trae, por estado: probabilidad, siguiente si acierta, si falla y cambio.
01  mq-texto.
    05 pic x(50) value "22017010111331302060061450309002753041200131305290".
    05 pic x(50) value "00545383302201707061215050814018433091401433710140".
    05 pic x(50) value "12289111700921712180071691320005633292102201715141".
    05 pic x(50) value "21505161402073717150184331816014337191701331320180".
    05 pic x(50) value "12289211901024122190092172320008705242100716925220".
    05 pic x(50) value "06145262300563327240051212825004609292600435330270".
    05 pic x(50) value "02753312800249732290022093330001313343100108935320".
    05 pic x(50) value "00673363300054537340003213835000273393600013340370".
    05 pic x(50) value "00073413800003742390000214340000009444100000545420".
    05 pic x(20) value "00001454302201746460".
01  redefines mq-texto.
    05 mq-linea             occurs 47.
       10 mq-dig-q          pic 9(5).
       10 mq-dig-mas        pic 9(2).
       10 mq-dig-menos      pic 9(2).
       10 mq-dig-cambio     pic 9.
*> Un estado y su simbolo probable se guardan juntos: 2 * estado + simbolo + 1.
01  mq-tablas.
    05 mq-qe                binary-long occurs 94.
    05 mq-mas               binary-char unsigned occurs 94.
    05 mq-menos             binary-char unsigned occurs 94.
    05 mq-probable          binary-long occurs 94.
01  mq-hechas               binary-long value 0.
01  mq-a                    binary-long.
01  mq-c                    binary-long unsigned.
01  redefines mq-c.
    05 filler               pic x(2).
    05 mq-c-alto            binary-short unsigned.
01  mq-doble                binary-double.
01  mq-doble-p redefines mq-doble usage pointer.
01  mq-doble-bajo redefines mq-doble binary-long unsigned.
01  mq-ct                   binary-long.
01  mq-b                    binary-long.
01  mq-q                    binary-long.
01  mq-st                   binary-long.
01  mq-bit                  binary-long.
01  mq-lugar                binary-long.
01  mq-fin                  binary-long.
01  mq-pasado               binary-long.
01  cx-i                    binary-long.
01  mq-i                    binary-long.
01  mq-j                    binary-long.

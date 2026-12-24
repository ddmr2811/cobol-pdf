*> Cifrado estandar de los PDF, escrito en COBOL: MD5, SHA-2, RC4 y AES.
*> Con ci-orden 1 calcula la clave del documento para la contrasena vacia.
*> Con ci-orden 2 descifra zona(ci-ini..ci-fin) y escribe desde ci-sal.
*> COBOL no tiene XOR: se usa CBL_XOR, que viene con el propio compilador.
identification division.
program-id. descifrar.

data division.
working-storage section.
copy "cifra-tablas.cpy".
01  preparado               binary-long value 0.
*> Suma y producto de 64 bits con subindices: se explica en datos.cpy.
01  nada                    based.
    05 en-nada              pic x occurs 268435456.
01  nulo                    binary-double value 0.
01  nulo-p redefines nulo   usage pointer.

01  relleno-clave           pic x(32) value
    x"28BF4E5E4E758A4164004E56FFFA01082E2E00B6D0683E802F0CA9FE6453697A".

*> Mensaje que se resume y resultado.
01  msj.
    05 msj-octeto           binary-char unsigned occurs 8448.
01  msj-texto redefines msj pic x(8448).
01  msj-n                   binary-long.
01  msj-total               binary-long.
01  msj-lugar               binary-long.
01  resumen                 pic x(64).
01  resumen-octetos redefines resumen.
    05 resumen-octeto       binary-char unsigned occurs 64.
01  largo-bits              binary-long.
01  largo-bits-octetos redefines largo-bits.
    05 largo-octeto         binary-char unsigned occurs 4.

*> alto-de(k + 1, b + 1): los k bits altos del octeto b.
01  altos.
    05 occurs 8.
       10 alto-de           binary-long occurs 256.
01  potencias.
    05 potencia             binary-long occurs 8.

*> ------------------------------------------------------------------ SHA-2
01  sha-tipo                binary-long.
01  sha-ancho               binary-long.
01  sha-bloque              binary-long.
01  sha-rondas              binary-long.
01  sha-fila                binary-long.
01  sha-ronda               binary-long.
01  sha-h.
    05 sha-h-num            binary-double occurs 8.
01  sha-h-p redefines sha-h.
    05 sha-h-suma           usage pointer occurs 8.
01  sha-w.
    05 sha-w-num            binary-double occurs 80.
01  sha-w-p redefines sha-w.
    05 sha-w-suma           usage pointer occurs 80.
01  sha-w-octetos redefines sha-w.
    05 occurs 80.
       10 sha-w-octeto      binary-char unsigned occurs 8.
01  sha-letras.
    05 sha-a                binary-double.
    05 sha-b                binary-double.
    05 sha-c                binary-double.
    05 sha-d                binary-double.
    05 sha-e                binary-double.
    05 sha-f                binary-double.
    05 sha-g                binary-double.
    05 sha-hh               binary-double.
01  redefines sha-letras.
    05 sha-letra            binary-double occurs 8.
01  redefines sha-letras.
    05 sha-a-p              usage pointer.
    05 filler               pic x(24).
    05 sha-e-p              usage pointer.
    05 filler               pic x(24).
01  sha-uno                 binary-double.
01  sha-uno-p redefines sha-uno usage pointer.
01  redefines sha-uno.
    05 filler               pic x(4).
    05 sha-uno-alto         pic x(4).
01  sha-elige               binary-double.
01  sha-mayoria             binary-double.
01  sha-par                 binary-double.
01  sha-kk                  binary-double.
01  redefines sha-kk.
    05 sha-kk-bajo          pic x(4).
    05 sha-kk-alto          pic x(4).
01  sha-kk-texto redefines sha-kk pic x(8).

*> giros: octetos y bits de cada rotacion, por ancho, funcion y termino.
01  giros-texto             pic x(48) value
    "061125021322071803171910141841283439010807196106".
01  redefines giros-texto.
    05 giro-dig             pic 9(2) occurs 24.
01  giros.
    05 occurs 24.
       10 giro-octetos      binary-long.
       10 giro-bits         binary-long.
01  giro-n                  binary-long.
01  giro-i                  binary-long.
01  doble.
    05 doble-octeto         binary-char unsigned occurs 24.
01  doble-texto redefines doble pic x(24).
01  parte                   binary-double.
01  parte-texto redefines parte pic x(8).
01  girado                  binary-double.
01  girado-p redefines girado usage pointer.
01  redefines girado.
    05 filler               pic x(4).
    05 girado-alto          pic x(4).
01  sigma                   binary-double.
01  redefines sigma.
    05 filler               pic x(4).
    05 sigma-alto           pic x(4).
01  sigma-0                 binary-double.
01  sigma-1                 binary-double.
01  sigma-de                binary-double.
01  sigma-de-texto redefines sigma-de pic x(8).

*> -------------------------------------------------------------------- MD5
01  md5-estado.
    05 md5-h                binary-long unsigned occurs 4.
01  md5-bloque.
    05 md5-m                binary-long unsigned occurs 16.
01  md5-a                   binary-double.
01  md5-b                   binary-double.
01  md5-b-p redefines md5-b usage pointer.
01  redefines md5-b.
    05 filler               pic x(4).
    05 md5-b-alto           pic x(4).
01  md5-c                   binary-double.
01  md5-d                   binary-double.
01  md5-f                   binary-double.
01  md5-f-p redefines md5-f usage pointer.
01  md5-f-texto redefines md5-f pic x(8).
01  md5-k-num               binary-long unsigned.
01  md5-k-de redefines md5-k-num pic x(4).
01  unos                    pic x(8) value x"FFFFFFFF00000000".
01  md5-giros-texto         pic x(32) value
    "07121722050914200411162306101521".
01  redefines md5-giros-texto.
    05 occurs 4.
       10 md5-giro          pic 9(2) occurs 4.
01  md5-tanda               binary-long.
01  md5-paso                binary-long.
01  md5-cual                binary-long.
01  md5-i                   binary-long.

*> -------------------------------------------------------------------- RC4
01  rc4-tabla.
    05 rc4-s                binary-char unsigned occurs 256.
01  rc4-j                   binary-long.
01  rc4-j-octeto redefines rc4-j binary-char unsigned.
01  rc4-i                   binary-long.
01  rc4-i-octeto redefines rc4-i binary-char unsigned.
01  rc4-suma                binary-long.
01  rc4-suma-octeto redefines rc4-suma binary-char unsigned.
01  rc4-x                   binary-long.
01  rc4-y                   binary-long.
01  rc4-k                   binary-long.
01  clave-obj.
    05 clave-octeto         binary-char unsigned occurs 32.
01  clave-obj-texto redefines clave-obj pic x(32).
01  clave-n                 binary-long.
01  clave-vuelta            pic x(32).
01  cuanto                  binary-long.
01  lugar                   binary-double.
01  destino                 binary-double.

*> -------------------------------------------------------------------- AES
*> Descifra por tandas de 256 bloques, para llamar pocas veces a CBL_XOR.
78  tanda-max               value 256.
01  caja.
    05 caja-s               binary-char unsigned occurs 256.
01  caja-inversa.
    05 caja-i               binary-char unsigned occurs 256.
01  exponentes.
    05 exponente            binary-long occurs 512.
01  logaritmos.
    05 logaritmo            binary-long occurs 256.
01  tablas-directas.
    05 td-1                 pic x(4) occurs 256.
    05 td-2                 pic x(4) occurs 256.
    05 td-3                 pic x(4) occurs 256.
    05 td-4                 pic x(4) occurs 256.
01  tablas-inversas.
    05 ti-1                 pic x(4) occurs 256.
    05 ti-2                 pic x(4) occurs 256.
    05 ti-3                 pic x(4) occurs 256.
    05 ti-4                 pic x(4) occurs 256.
01  aes-rondas              binary-long.
01  aes-ronda               binary-long.
01  aes-clave-n             binary-long.
01  aes-palabras.
    05 aes-palabra          pic x(4) occurs 60.
01  redefines aes-palabras.
    05 aes-clave-ronda      pic x(16) occurs 15.
01  aes-temp.
    05 aes-temp-octeto      binary-char unsigned occurs 4.
01  aes-cuarto.
    05 aes-cuarto-octeto    binary-char unsigned occurs 4.
01  aes-rcon                binary-long.
01  aes-rcon-octeto redefines aes-rcon pic x.
01  claves-anchas.
    05 clave-ancha          pic x(4096) occurs 15.
01  aes-estado.
    05 ae                   binary-char unsigned occurs 4096.
01  aes-estado-texto redefines aes-estado pic x(4096).
01  aes-columnas.
    05 aes-col-1            pic x(4096).
    05 aes-col-2            pic x(4096).
    05 aes-col-3            pic x(4096).
    05 aes-col-4            pic x(4096).
01  redefines aes-columnas.
    05 ac-1                 pic x(4) occurs 1024.
    05 ac-2                 pic x(4) occurs 1024.
    05 ac-3                 pic x(4) occurs 1024.
    05 ac-4                 pic x(4) occurs 1024.
01  redefines aes-columnas.
    05 ac-octeto            binary-char unsigned occurs 4096.
*> De donde sale cada octeto al desplazar las filas, al cifrar y al reves.
01  filas-texto             pic x(64) value
    "0106111605101504091403081302071201141108050215120906031613100704".
01  redefines filas-texto.
    05 fila-directa         pic 9(2) occurs 16.
    05 fila-inversa         pic 9(2) occurs 16.
01  desplazamientos.
    05 directo              binary-long occurs 16.
    05 desplazado           binary-long occurs 16.
01  aes-previo              pic x(4096).
01  aes-iv                  pic x(16).
01  aes-bloques             binary-long.
01  aes-bloque-i            binary-long.
01  aes-largo               binary-long.
01  aes-b                   binary-long.
01  aes-w                   binary-long.
01  quedan                  binary-double.
01  relleno                 binary-long.
01  sobrante                binary-long.

01  num                     binary-long.
01  num-octeto redefines num pic x.
01  otro                    binary-long.
01  otro-octeto redefines otro pic x.
01  bit-n                   binary-long.
01  vuelta                  binary-long.
01  resto                   binary-long.
01  resto-octeto redefines resto pic x.
01  producto                binary-long.
01  k-actual                pic x(64).
01  k-n                     binary-long.
01  k-total                 binary-long.

linkage section.
01  zona.
    05 zona-octeto          binary-char unsigned occurs 268435456.
01  redefines zona.
    05 zona-texto           pic x(268435456).
copy "cifra-datos.cpy".

procedure division using zona cifra.
principal.
    if preparado = 0
        perform preparar-tablas
    end-if
    move 0 to ci-estado
    if ci-preparar
        if ci-r >= 5
            perform clave-moderna
        else
            perform clave-clasica
        end-if
    else
        perform descifrar-datos
    end-if
    goback.

preparar-tablas.
    set address of nada to nulo-p
    move 1 to preparado potencia(1)
    perform varying num from 2 by 1 until num > 8
        compute potencia(num) = potencia(num - 1) * 2
    end-perform
    perform varying num from 1 by 1 until num > 8
        perform varying otro from 1 by 1 until otro > 256
            compute alto-de(num otro) = (otro - 1) * potencia(num) / 256
        end-perform
    end-perform
    perform varying num from 1 by 1 until num > 24
        compute giro-octetos(num) = (giro-dig(num) + 7) / 8
        compute giro-bits(num) = giro-octetos(num) * 8 - giro-dig(num) + 1
    end-perform.

*> ================================================================= SHA-2
*> Resume msj(1:msj-n) en resumen. sha-tipo: 256, 384 o 512.
hacer-sha.
    if sha-tipo = 256
        move 4 to sha-ancho
        move 64 to sha-bloque sha-rondas
        move 0 to sha-fila
        perform varying num from 1 by 1 until num > 8
            move 0 to sha-kk
            move sha-inicio-alto(num) to sha-kk-bajo
            move sha-kk to sha-h-num(num)
        end-perform
    else
        move 8 to sha-ancho
        move 128 to sha-bloque
        move 80 to sha-rondas
        move 12 to sha-fila
        move 0 to otro
        if sha-tipo = 384
            move 8 to otro
        end-if
        perform varying num from 1 by 1 until num > 8
            move sha-inicio-bajo(num + otro) to sha-kk-bajo
            move sha-inicio-alto(num + otro) to sha-kk-alto
            move sha-kk to sha-h-num(num)
        end-perform
    end-if
    compute msj-total = msj-n + 1 + sha-ancho * 2
    divide msj-total by sha-bloque giving num remainder otro
    if otro > 0
        compute msj-total = (num + 1) * sha-bloque
    end-if
    move low-values to msj-texto(msj-n + 1:msj-total - msj-n)
    move 128 to msj-octeto(msj-n + 1)
    compute largo-bits = msj-n * 8
    perform varying num from 1 by 1 until num > 4
        move largo-octeto(num) to msj-octeto(msj-total + 1 - num)
    end-perform
    perform varying msj-lugar from 0 by sha-bloque
            until msj-lugar >= msj-total
        perform bloque-sha
    end-perform
    perform varying num from 1 by 1 until num > 8
        move sha-h-num(num) to sha-w-num(1)
        perform varying otro from 1 by 1 until otro > sha-ancho
            move sha-w-octeto(1 otro) to
                resumen-octeto(num * sha-ancho + 1 - otro)
        end-perform
    end-perform.

bloque-sha.
    move low-values to sha-w
    move msj-lugar to aes-b
    perform varying num from 1 by 1 until num > 16
        perform varying otro from sha-ancho by -1 until otro = 0
            add 1 to aes-b
            move msj-octeto(aes-b) to sha-w-octeto(num otro)
        end-perform
    end-perform
    perform varying sha-ronda from 17 by 1 until sha-ronda > sha-rondas
        move sha-w-num(sha-ronda - 15) to sigma-de
        compute giro-n = sha-fila + 7
        perform calcular-sigma
        move sigma to sigma-0
        move sha-w-num(sha-ronda - 2) to sigma-de
        compute giro-n = sha-fila + 10
        perform calcular-sigma
        set sha-uno-p to address of en-nada(sigma-0 + sigma
            + sha-w-num(sha-ronda - 7) + sha-w-num(sha-ronda - 16) + 1)
        perform recortar-suma
        move sha-uno to sha-w-num(sha-ronda)
    end-perform
    move sha-h to sha-letras
    move sha-b to sha-par
    call "CBL_XOR" using sha-c sha-par by value 8
    perform varying sha-ronda from 1 by 1 until sha-ronda > sha-rondas
        move sha-e to sigma-de
        compute giro-n = sha-fila + 1
        perform calcular-sigma
        move sigma to sigma-1
        move sha-f to sha-elige
        call "CBL_XOR" using sha-g sha-elige by value 8
        call "CBL_AND" using sha-e sha-elige by value 8
        call "CBL_XOR" using sha-g sha-elige by value 8
        if sha-ancho = 4
            move 0 to sha-kk
            move sha-k-alto(sha-ronda) to sha-kk-bajo
        else
            move sha-k(sha-ronda) to sha-kk-texto
        end-if
        set sha-uno-p to address of en-nada(sha-hh + sigma-1 + sha-elige
            + sha-kk + sha-w-num(sha-ronda) + 1)
        perform recortar-suma
        move sha-uno to sha-mayoria
        move sha-a to sigma-de
        compute giro-n = sha-fila + 4
        perform calcular-sigma
        move sha-g to sha-hh
        move sha-f to sha-g
        move sha-e to sha-f
        set sha-uno-p to address of en-nada(sha-d + sha-mayoria + 1)
        perform recortar-suma
        move sha-uno to sha-e
        move sha-par to sha-elige
        move sha-a to sha-par
        call "CBL_XOR" using sha-b sha-par by value 8
        call "CBL_AND" using sha-par sha-elige by value 8
        call "CBL_XOR" using sha-b sha-elige by value 8
        move sha-c to sha-d
        move sha-b to sha-c
        move sha-a to sha-b
        set sha-uno-p to address of en-nada(sha-mayoria + sigma
            + sha-elige + 1)
        perform recortar-suma
        move sha-uno to sha-a
    end-perform
    perform varying num from 1 by 1 until num > 8
        set sha-uno-p to address of en-nada(sha-h-num(num)
            + sha-letra(num) + 1)
        perform recortar-suma
        move sha-uno to sha-h-num(num)
    end-perform.

recortar-suma.
    if sha-ancho = 4
        move low-values to sha-uno-alto
    end-if.

*> Dos giros y un tercero, que en las sigmas del mensaje es desplazamiento.
calcular-sigma.
    move sigma-de-texto(1:sha-ancho) to doble-texto(1:sha-ancho)
    move sigma-de-texto(1:sha-ancho) to
        doble-texto(sha-ancho + 1:sha-ancho)
    perform girar
    move girado to sigma
    add 1 to giro-n
    perform girar
    call "CBL_XOR" using girado sigma by value 8
    add 1 to giro-n
    if giro-n > sha-fila + 6
        move low-values to doble-texto(sha-ancho + 1:sha-ancho)
    end-if
    perform girar
    call "CBL_XOR" using girado sigma by value 8
    if sha-ancho = 4
        move low-values to sigma-alto
    end-if.

girar.
    move giro-octetos(giro-n) to giro-i
    move 0 to parte
    move doble-texto(giro-i + 1:sha-ancho) to parte-texto(1:sha-ancho)
    set girado-p to address of en-nada(parte * potencia(giro-bits(giro-n))
        + alto-de(giro-bits(giro-n) doble-octeto(giro-i) + 1) + 1).

*> =================================================================== MD5
*> Resume msj(1:msj-n) en resumen(1:16).
hacer-md5.
    move x"0123456789ABCDEFFEDCBA9876543210" to md5-estado
    compute msj-total = ((msj-n + 8) / 64 + 1)
    compute msj-total = msj-total * 64
    move low-values to msj-texto(msj-n + 1:msj-total - msj-n)
    move 128 to msj-octeto(msj-n + 1)
    compute largo-bits = msj-n * 8
    move largo-bits-octetos to msj-texto(msj-total - 7:4)
    move 4 to sha-ancho
    perform varying msj-lugar from 1 by 64 until msj-lugar > msj-total
        move msj-texto(msj-lugar:64) to md5-bloque
        perform bloque-md5
    end-perform
    move md5-estado to resumen(1:16).

bloque-md5.
    move md5-h(1) to md5-a
    move md5-h(2) to md5-b
    move md5-h(3) to md5-c
    move md5-h(4) to md5-d
    perform varying md5-i from 0 by 1 until md5-i > 63
        divide md5-i by 16 giving md5-tanda remainder md5-paso
        evaluate md5-tanda
            when 0
                move md5-c to md5-f
                call "CBL_XOR" using md5-d md5-f by value 8
                call "CBL_AND" using md5-b md5-f by value 8
                call "CBL_XOR" using md5-d md5-f by value 8
                move md5-paso to md5-cual
            when 1
                move md5-b to md5-f
                call "CBL_XOR" using md5-c md5-f by value 8
                call "CBL_AND" using md5-d md5-f by value 8
                call "CBL_XOR" using md5-c md5-f by value 8
                compute md5-cual = md5-paso * 5 + 1
            when 2
                move md5-b to md5-f
                call "CBL_XOR" using md5-c md5-f by value 8
                call "CBL_XOR" using md5-d md5-f by value 8
                compute md5-cual = md5-paso * 3 + 5
            when other
                move md5-d to md5-f
                call "CBL_XOR" using unos md5-f by value 8
                call "CBL_OR" using md5-b md5-f by value 8
                call "CBL_XOR" using md5-c md5-f by value 8
                compute md5-cual = md5-paso * 7
        end-evaluate
        compute md5-cual = function mod(md5-cual 16) + 1
        move md5-k(md5-i + 1) to md5-k-de
        set md5-f-p to address of en-nada(md5-f + md5-a + md5-k-num
            + md5-m(md5-cual) + 1)
        move md5-d to md5-a
        move md5-c to md5-d
        move md5-b to md5-c
        divide md5-paso by 4 giving num remainder otro
        compute num = 32 - md5-giro(md5-tanda + 1 otro + 1)
        compute giro-i = (num + 7) / 8
        compute otro = giro-i * 8 - num + 1
        move md5-f-texto(1:4) to doble-texto(1:4) doble-texto(5:4)
        move 0 to parte
        move doble-texto(giro-i + 1:4) to parte-texto(1:4)
        set girado-p to address of en-nada(parte * potencia(otro)
            + alto-de(otro doble-octeto(giro-i) + 1) + 1)
        move low-values to girado-alto
        set md5-b-p to address of en-nada(md5-b + girado + 1)
        move low-values to md5-b-alto
    end-perform
    set md5-f-p to address of en-nada(md5-h(1) + md5-a + 1)
    move md5-f-texto(1:4) to md5-estado(1:4)
    set md5-f-p to address of en-nada(md5-h(2) + md5-b + 1)
    move md5-f-texto(1:4) to md5-estado(5:4)
    set md5-f-p to address of en-nada(md5-h(3) + md5-c + 1)
    move md5-f-texto(1:4) to md5-estado(9:4)
    set md5-f-p to address of en-nada(md5-h(4) + md5-d + 1)
    move md5-f-texto(1:4) to md5-estado(13:4).

*> =================================================================== RC4
preparar-rc4.
    perform varying num from 1 by 1 until num > 256
        compute rc4-s(num) = num - 1
    end-perform
    move 0 to rc4-j
    move 0 to otro
    perform varying num from 1 by 1 until num > 256
        add 1 to otro
        if otro > clave-n
            move 1 to otro
        end-if
        move rc4-s(num) to rc4-x
        add rc4-x to rc4-j
        add clave-octeto(otro) to rc4-j
        move 0 to rc4-suma
        move rc4-j-octeto to rc4-suma-octeto
        move rc4-suma to rc4-j
        move rc4-s(rc4-j + 1) to rc4-s(num)
        move rc4-x to rc4-s(rc4-j + 1)
    end-perform
    move 0 to rc4-i rc4-j rc4-suma rc4-k.

*> Escribe la secuencia en destino y le aplica los datos de lugar.
aplicar-rc4.
    perform preparar-rc4
    move destino to quedan
    perform cuanto times
        add 1 to rc4-k
        move rc4-k to rc4-i
        move 0 to rc4-k
        move rc4-i-octeto to rc4-k
        move rc4-s(rc4-k + 1) to rc4-x
        add rc4-x to rc4-j
        move rc4-j-octeto to rc4-suma
        move rc4-suma to rc4-j
        move rc4-s(rc4-j + 1) to rc4-y
        move rc4-x to rc4-s(rc4-j + 1)
        move rc4-y to rc4-s(rc4-k + 1)
        add rc4-x to rc4-y
        move 0 to rc4-suma
        move rc4-y to rc4-i
        move rc4-i-octeto to rc4-suma
        move rc4-s(rc4-suma + 1) to zona-octeto(quedan)
        add 1 to quedan
    end-perform
    if cuanto > 0
        call "CBL_XOR" using zona-texto(lugar:1) zona-texto(destino:1)
            by value cuanto
    end-if.

*> =================================================================== AES
*> Cuerpo de 256 elementos con generador 3. Las tablas juntan la caja de
*> sustitucion con la mezcla de columnas, como propone el propio estandar.
preparar-aes.
    perform varying num from 1 by 1 until num > 16
        move fila-directa(num) to directo(num)
        move fila-inversa(num) to desplazado(num)
    end-perform
    move 1 to num
    perform varying otro from 0 by 1 until otro > 254
        move num to exponente(otro + 1) exponente(otro + 256)
        move otro to logaritmo(num + 1)
        move num to resto
        add num to num
        if num > 255
            subtract 256 from num
            call "CBL_XOR" using x"1B" num-octeto by value 1
        end-if
        call "CBL_XOR" using resto-octeto num-octeto by value 1
    end-perform
    move 0 to resto
    perform varying aes-b from 0 by 1 until aes-b > 255
        move 0 to num
        if aes-b > 0
            compute num = exponente(256 - logaritmo(aes-b + 1))
        end-if
        move num to otro
        perform 4 times
            add otro to otro
            if otro > 255
                subtract 255 from otro
            end-if
            call "CBL_XOR" using otro-octeto num-octeto by value 1
        end-perform
        call "CBL_XOR" using x"63" num-octeto by value 1
        move num to caja-s(aes-b + 1)
        move aes-b to caja-i(num + 1)
    end-perform
    perform varying aes-b from 1 by 1 until aes-b > 256
        move caja-s(aes-b) to num
        move num to aes-temp-octeto(2) aes-temp-octeto(3)
        move 25 to otro
        perform multiplicar-aes
        move producto to aes-temp-octeto(1)
        move 1 to otro
        perform multiplicar-aes
        move producto to aes-temp-octeto(4)
        move aes-temp to td-1(aes-b)
        string aes-temp(4:1) aes-temp(1:3) delimited by size
            into td-2(aes-b)
        string aes-temp(3:2) aes-temp(1:2) delimited by size
            into td-3(aes-b)
        string aes-temp(2:3) aes-temp(1:1) delimited by size
            into td-4(aes-b)
        move caja-i(aes-b) to num
        move 223 to otro
        perform multiplicar-aes
        move producto to aes-temp-octeto(1)
        move 199 to otro
        perform multiplicar-aes
        move producto to aes-temp-octeto(2)
        move 238 to otro
        perform multiplicar-aes
        move producto to aes-temp-octeto(3)
        move 104 to otro
        perform multiplicar-aes
        move producto to aes-temp-octeto(4)
        move aes-temp to ti-1(aes-b)
        string aes-temp(4:1) aes-temp(1:3) delimited by size
            into ti-2(aes-b)
        string aes-temp(3:2) aes-temp(1:2) delimited by size
            into ti-3(aes-b)
        string aes-temp(2:3) aes-temp(1:1) delimited by size
            into ti-4(aes-b)
    end-perform
    move 2 to preparado.

*> producto = num por el elemento cuyo logaritmo es otro.
multiplicar-aes.
    move 0 to producto
    if num > 0
        move exponente(logaritmo(num + 1) + otro + 1) to producto
    end-if.

*> Desarrolla clave-obj, de aes-clave-n palabras (4 u 8).
desarrollar-clave.
    if preparado < 2
        perform preparar-aes
    end-if
    compute aes-rondas = aes-clave-n + 6
    move 1 to aes-rcon
    move clave-obj-texto to aes-palabras(1:32)
    compute k-total = (aes-rondas + 1) * 4
    move aes-clave-n to resto
    perform varying aes-w from aes-clave-n by 1 until aes-w >= k-total
        move aes-palabra(aes-w) to aes-temp
        if resto = aes-clave-n
            move 0 to resto
            move aes-temp to aes-cuarto
            move caja-s(aes-cuarto-octeto(2) + 1) to aes-temp-octeto(1)
            move caja-s(aes-cuarto-octeto(3) + 1) to aes-temp-octeto(2)
            move caja-s(aes-cuarto-octeto(4) + 1) to aes-temp-octeto(3)
            move caja-s(aes-cuarto-octeto(1) + 1) to aes-temp-octeto(4)
            call "CBL_XOR" using aes-rcon-octeto aes-temp by value 1
            add aes-rcon to aes-rcon
            if aes-rcon > 255
                move 27 to aes-rcon
            end-if
        else
            if aes-clave-n = 8 and resto = 4
                perform varying num from 1 by 1 until num > 4
                    move caja-s(aes-temp-octeto(num) + 1)
                        to aes-temp-octeto(num)
                end-perform
            end-if
        end-if
        move aes-palabra(aes-w - aes-clave-n + 1) to aes-palabra(aes-w + 1)
        call "CBL_XOR" using aes-temp aes-palabra(aes-w + 1) by value 4
        add 1 to resto
    end-perform.

*> Las claves de descifrar pasan por la mezcla inversa de columnas y se
*> repiten a lo ancho de la tanda.
preparar-inversa.
    perform varying aes-ronda from 2 by 1 until aes-ronda > aes-rondas
        compute aes-w = (aes-ronda - 1) * 4
        perform 4 times
            add 1 to aes-w
            move aes-palabra(aes-w) to aes-temp
            move ti-1(caja-s(aes-temp-octeto(1) + 1) + 1)
                to aes-palabra(aes-w)
            call "CBL_XOR" using ti-2(caja-s(aes-temp-octeto(2) + 1) + 1)
                aes-palabra(aes-w) by value 4
            call "CBL_XOR" using ti-3(caja-s(aes-temp-octeto(3) + 1) + 1)
                aes-palabra(aes-w) by value 4
            call "CBL_XOR" using ti-4(caja-s(aes-temp-octeto(4) + 1) + 1)
                aes-palabra(aes-w) by value 4
        end-perform
    end-perform
    perform varying aes-ronda from 1 by 1 until aes-ronda > aes-rondas + 1
        move aes-clave-ronda(aes-ronda) to clave-ancha(aes-ronda)(1:16)
        move 16 to num
        perform until num >= 4096
            move clave-ancha(aes-ronda)(1:num)
                to clave-ancha(aes-ronda)(num + 1:num)
            add num to num
        end-perform
    end-perform.

*> Descifra cuanto octetos (multiplo de 16) de lugar en destino, en CBC.
descifrar-aes.
    perform preparar-inversa
    divide cuanto by 16 giving quedan
    perform until quedan <= 0
        move tanda-max to aes-bloques
        if quedan < tanda-max
            move quedan to aes-bloques
        end-if
        subtract aes-bloques from quedan
        compute aes-largo = aes-bloques * 16
        move aes-iv to aes-previo(1:16)
        if aes-largo > 16
            move zona-texto(lugar:aes-largo - 16)
                to aes-previo(17:aes-largo - 16)
        end-if
        move zona-texto(lugar + aes-largo - 16:16) to aes-iv
        move zona-texto(lugar:aes-largo) to aes-estado-texto(1:aes-largo)
        call "CBL_XOR" using clave-ancha(aes-rondas + 1) aes-estado
            by value aes-largo
        perform varying aes-ronda from aes-rondas by -1 until aes-ronda = 1
            perform ronda-inversa
        end-perform
        perform ultima-inversa
        call "CBL_XOR" using aes-previo aes-estado by value aes-largo
        move aes-estado-texto(1:aes-largo) to zona-texto(destino:aes-largo)
        add aes-largo to lugar
        add aes-largo to destino
    end-perform.

ronda-inversa.
    move 0 to aes-b
    move 0 to aes-w
    perform aes-bloques times
        move ti-1(ae(aes-b + 1) + 1) to ac-1(aes-w + 1)
        move ti-2(ae(aes-b + 14) + 1) to ac-2(aes-w + 1)
        move ti-3(ae(aes-b + 11) + 1) to ac-3(aes-w + 1)
        move ti-4(ae(aes-b + 8) + 1) to ac-4(aes-w + 1)
        move ti-1(ae(aes-b + 5) + 1) to ac-1(aes-w + 2)
        move ti-2(ae(aes-b + 2) + 1) to ac-2(aes-w + 2)
        move ti-3(ae(aes-b + 15) + 1) to ac-3(aes-w + 2)
        move ti-4(ae(aes-b + 12) + 1) to ac-4(aes-w + 2)
        move ti-1(ae(aes-b + 9) + 1) to ac-1(aes-w + 3)
        move ti-2(ae(aes-b + 6) + 1) to ac-2(aes-w + 3)
        move ti-3(ae(aes-b + 3) + 1) to ac-3(aes-w + 3)
        move ti-4(ae(aes-b + 16) + 1) to ac-4(aes-w + 3)
        move ti-1(ae(aes-b + 13) + 1) to ac-1(aes-w + 4)
        move ti-2(ae(aes-b + 10) + 1) to ac-2(aes-w + 4)
        move ti-3(ae(aes-b + 7) + 1) to ac-3(aes-w + 4)
        move ti-4(ae(aes-b + 4) + 1) to ac-4(aes-w + 4)
        add 16 to aes-b
        add 4 to aes-w
    end-perform
    move clave-ancha(aes-ronda)(1:aes-largo)
        to aes-estado-texto(1:aes-largo)
    call "CBL_XOR" using aes-col-1 aes-estado by value aes-largo
    call "CBL_XOR" using aes-col-2 aes-estado by value aes-largo
    call "CBL_XOR" using aes-col-3 aes-estado by value aes-largo
    call "CBL_XOR" using aes-col-4 aes-estado by value aes-largo.

*> La ultima ronda solo sustituye y desplaza filas.
ultima-inversa.
    move aes-estado-texto(1:aes-largo) to aes-col-1(1:aes-largo)
    move 1 to aes-w
    perform varying aes-b from 0 by 16 until aes-b >= aes-largo
        perform varying num from 0 by 1 until num > 15
            move desplazado(num + 1) to otro
            add aes-b to otro
            move ac-octeto(otro) to otro
            move caja-i(otro + 1) to ae(aes-w)
            add 1 to aes-w
        end-perform
    end-perform
    call "CBL_XOR" using clave-ancha(1) aes-estado by value aes-largo.

*> Cifra en CBC, sin relleno, msj(1:msj-n) en su sitio. Solo lo usa la
*> clave de la revision 6.
cifrar-aes.
    perform varying aes-b from 0 by 16 until aes-b >= msj-n
        call "CBL_XOR" using msj-texto(aes-b + 1:16) aes-iv by value 16
        call "CBL_XOR" using aes-clave-ronda(1) aes-iv by value 16
        perform varying aes-ronda from 2 by 1 until aes-ronda > aes-rondas
            move aes-iv to aes-estado-texto(1:16)
            move td-1(ae(1) + 1) to ac-1(1)
            move td-2(ae(6) + 1) to ac-2(1)
            move td-3(ae(11) + 1) to ac-3(1)
            move td-4(ae(16) + 1) to ac-4(1)
            move td-1(ae(5) + 1) to ac-1(2)
            move td-2(ae(10) + 1) to ac-2(2)
            move td-3(ae(15) + 1) to ac-3(2)
            move td-4(ae(4) + 1) to ac-4(2)
            move td-1(ae(9) + 1) to ac-1(3)
            move td-2(ae(14) + 1) to ac-2(3)
            move td-3(ae(3) + 1) to ac-3(3)
            move td-4(ae(8) + 1) to ac-4(3)
            move td-1(ae(13) + 1) to ac-1(4)
            move td-2(ae(2) + 1) to ac-2(4)
            move td-3(ae(7) + 1) to ac-3(4)
            move td-4(ae(12) + 1) to ac-4(4)
            move aes-clave-ronda(aes-ronda) to aes-iv
            call "CBL_XOR" using aes-col-1 aes-iv by value 16
            call "CBL_XOR" using aes-col-2 aes-iv by value 16
            call "CBL_XOR" using aes-col-3 aes-iv by value 16
            call "CBL_XOR" using aes-col-4 aes-iv by value 16
        end-perform
        move aes-iv to aes-col-1(1:16)
        perform varying num from 0 by 1 until num > 15
            move caja-s(ac-octeto(directo(num + 1)) + 1)
                to ae(num + 1)
        end-perform
        move aes-estado-texto(1:16) to aes-iv
        call "CBL_XOR" using aes-clave-ronda(aes-rondas + 1) aes-iv
            by value 16
        move aes-iv to msj-texto(aes-b + 1:16)
    end-perform.

*> ============================================== Clave del documento
*> Revisiones 2 a 4: MD5 y RC4.
clave-clasica.
    if ci-largo < 5 or ci-largo > 16
        move 5 to ci-largo
    end-if
    move relleno-clave to msj-texto(1:32)
    move ci-o(1:32) to msj-texto(33:32)
    move ci-p to largo-bits
    move largo-bits-octetos to msj-texto(65:4)
    move ci-id(1:ci-id-n) to msj-texto(69:ci-id-n)
    compute msj-n = 68 + ci-id-n
    if ci-r >= 4 and ci-metadatos = 0
        move high-values to msj-texto(msj-n + 1:4)
        add 4 to msj-n
    end-if
    perform hacer-md5
    if ci-r >= 3
        perform 50 times
            move resumen(1:ci-largo) to msj-texto(1:ci-largo)
            move ci-largo to msj-n
            perform hacer-md5
        end-perform
    end-if
    move low-values to ci-clave
    move resumen(1:ci-largo) to ci-clave(1:ci-largo)
    move ci-clave to clave-obj-texto
    move ci-largo to clave-n
    move ci-sal to lugar destino
    if ci-r = 2
        move relleno-clave to zona-texto(lugar:32)
        add 32 to destino
        move 32 to cuanto
        perform aplicar-rc4
        if zona-texto(destino:32) not = ci-u(1:32)
            move 1 to ci-estado
        end-if
        exit paragraph
    end-if
    move relleno-clave to msj-texto(1:32)
    move ci-id(1:ci-id-n) to msj-texto(33:ci-id-n)
    compute msj-n = 32 + ci-id-n
    perform hacer-md5
    move resumen(1:16) to zona-texto(lugar:16)
    move 16 to cuanto
    perform varying aes-w from 0 by 1 until aes-w > 19
        move aes-w to resto
        move ci-clave to clave-obj-texto
        perform varying num from 1 by 1 until num > ci-largo
            call "CBL_XOR" using resto-octeto clave-obj-texto(num:1)
                by value 1
        end-perform
        compute destino = lugar + 16
        perform aplicar-rc4
        move zona-texto(destino:16) to zona-texto(lugar:16)
    end-perform
    if zona-texto(lugar:16) not = ci-u(1:16)
        move 1 to ci-estado
    end-if.

*> Revisiones 5 y 6: SHA-2 y AES de 256 bits.
clave-moderna.
    move ci-u(33:8) to msj-texto(1:8)
    perform resumir-contrasena
    if resumen(1:32) not = ci-u(1:32)
        move 1 to ci-estado
        exit paragraph
    end-if
    move ci-u(41:8) to msj-texto(1:8)
    perform resumir-contrasena
    move resumen(1:32) to clave-obj-texto
    move 8 to aes-clave-n
    perform desarrollar-clave
    move low-values to aes-iv
    move ci-sal to lugar
    compute destino = ci-sal + 32
    move ci-ue to zona-texto(lugar:32)
    move 32 to cuanto
    perform descifrar-aes
    compute lugar = ci-sal + 32
    move zona-texto(lugar:32) to ci-clave
    move 32 to ci-largo.

*> En la revision 6 el resumen se endurece con 64 vueltas o mas.
resumir-contrasena.
    move 8 to msj-n
    move 256 to sha-tipo
    perform hacer-sha
    if ci-r = 5
        exit paragraph
    end-if
    move 32 to k-n
    move resumen to k-actual
    move 4 to aes-clave-n
    move 0 to vuelta
    perform forever
        move k-actual(1:16) to clave-obj-texto
        perform desarrollar-clave
        move k-actual(17:16) to aes-iv
        move 0 to msj-n
        perform 64 times
            move k-actual(1:k-n) to msj-texto(msj-n + 1:k-n)
            add k-n to msj-n
        end-perform
        perform cifrar-aes
        move 0 to otro
        perform varying num from 1 by 1 until num > 16
            add msj-octeto(num) to otro
        end-perform
        move function mod(otro 3) to otro
        evaluate otro
            when 0 move 256 to sha-tipo
            when 1 move 384 to sha-tipo
            when other move 512 to sha-tipo
        end-evaluate
        compute k-n = sha-tipo / 8
        move msj-octeto(msj-n) to resto
        perform hacer-sha
        move resumen to k-actual
        add 1 to vuelta
        if vuelta >= 64 and resto <= vuelta - 32
            exit perform
        end-if
    end-perform.

*> ============================================== Datos de un objeto
descifrar-datos.
    move ci-ini to lugar
    move ci-sal to destino
    compute cuanto = ci-fin - ci-ini + 1
    compute ci-sal-fin = ci-sal - 1
    if cuanto <= 0
        exit paragraph
    end-if
    if ci-metodo = 3
        move ci-clave to clave-obj-texto
        move 8 to aes-clave-n
    else
        perform clave-de-objeto
        move 4 to aes-clave-n
    end-if
    if ci-metodo = 1
        compute ci-sal-fin = ci-sal + cuanto - 1
        perform aplicar-rc4
        exit paragraph
    end-if
    if cuanto < 32
        if cuanto not = 16
            move 2 to ci-estado
        end-if
        exit paragraph
    end-if
    move zona-texto(lugar:16) to aes-iv
    add 16 to lugar
    subtract 16 from cuanto
    divide cuanto by 16 giving num remainder resto
    subtract resto from cuanto
    move resto to sobrante
    compute ci-sal-fin = ci-sal + cuanto - 1
    perform desarrollar-clave
    perform descifrar-aes
    move zona-octeto(ci-sal-fin) to relleno
    if relleno >= 1 and relleno <= 16 and sobrante = 0
        subtract relleno from ci-sal-fin
    end-if.

*> Cada objeto usa la clave comun mezclada con su numero y generacion.
clave-de-objeto.
    move ci-clave to msj-texto(1:ci-largo)
    move ci-largo to msj-n
    move ci-num to largo-bits
    move largo-bits-octetos(1:3) to msj-texto(msj-n + 1:3)
    move ci-gen to largo-bits
    move largo-bits-octetos(1:2) to msj-texto(msj-n + 4:2)
    add 5 to msj-n
    move msj-n to clave-n
    if clave-n > 16
        move 16 to clave-n
    end-if
    if ci-metodo = 2
        move "sAlT" to msj-texto(msj-n + 1:4)
        add 4 to msj-n
    end-if
    perform hacer-md5
    move resumen(1:16) to clave-obj-texto.

end program descifrar.

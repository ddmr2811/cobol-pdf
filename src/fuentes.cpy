*> ======================================================= Cargar fuentes
*> Entra fuente-dic. Deja la fuente nueva en fu.
cargar-fuente.
    if fuente-n = 0
        perform reservar-fuentes
    end-if
    add 1 to fuente-n
    move fuente-n to fu
    initialize una-fuente(fu)
    move fuente-dic to fu-dic(fu) dic-pos cid-dic
    move 1000000 to fm(fu 1) fm(fu 4)
    move 1 to fu-ancho-def(fu)
    move spaces to fuente-base subtipo-fuente nombres-codigo nombres-propios
    move spaces to enc-nombre
    move 0 to hay-codificacion fuente-flags descriptor-pos nombres-glifo-n
    move "Subtype" to clave
    perform buscar-valor
    if val-pos not = 0
        move val-pos to lugar
        perform leer-token
        move tok-texto to subtipo-fuente
    end-if
    move "BaseFont" to clave
    perform buscar-valor
    if val-pos not = 0
        move val-pos to lugar
        perform leer-token
        move tok-texto to fuente-base
        if fuente-base(7:1) = "+"
            move tok-texto(8:) to fuente-base
        end-if
    end-if
    if subtipo-fuente = "Type0"
        perform cargar-compuesta
    else
        perform cargar-simple
    end-if.

reservar-fuentes.
    compute punto = function length(tabla-anchos)
    call "calloc" using by value punto uno-largo returning puntero
    set address of tabla-anchos to puntero
    call "calloc" using by value punto uno-largo returning puntero
    set address of tabla-codigos to puntero
    call "calloc" using by value punto uno-largo returning puntero
    set address of tabla-cids to puntero
    call "calloc" using by value punto uno-largo returning puntero
    set address of tabla-gids to puntero
    call "calloc" using by value punto uno-largo returning puntero
    set address of tabla-hechos to puntero
    compute punto = function length(contornos)
    call "calloc" using by value punto uno-largo returning puntero
    set address of contornos to puntero
    perform varying tab-i from 1 by 1 until tab-i > 256
        perform varying tab-j from 1 by 1 until tab-j > 8
            set ahi-p to address of en-nada(
                ((tab-i - 1) / pot-dos(tab-j) b-and 1) + 1)
            move ahi to bandera-bit(tab-i tab-j)
        end-perform
    end-perform.

*> Lee un numero o una referencia a numero en lugar.
leer-numero-suelto.
    move 0 to hay-numero
    move lugar to val-pos
    perform leer-token
    if not es-numero
        exit paragraph
    end-if
    move 1 to hay-numero
    move tok-num to num-defecto
    move lugar to pos-guardada
    perform leer-token
    if es-numero
        perform leer-token
        if es-palabra and tok-texto = "R"
            move lugar to pos-guardada
            perform resolver
            move val-pos to lugar
            perform leer-token
            move tok-num to num-defecto
        end-if
    end-if
    move num-defecto to tok-num
    move pos-guardada to lugar.

*> ------------------------------------------------------ Fuentes simples
cargar-simple.
    move 0 to medir-letras
    perform leer-anchos-simples
    if subtipo-fuente = "Type3"
        perform leer-codificacion
        perform cargar-type3
        exit paragraph
    end-if
    perform leer-descriptor
    perform cargar-programa
    move fuente-base(1:4) to nombre-chino
    if fu-tipo(fu) = 0 and es-nombre-chino
        perform simple-en-chino
        exit paragraph
    end-if
    perform leer-codificacion
    evaluate fu-tipo(fu)
        when 0
            perform cargar-sustituta
        when 1
            perform anchos-de-sustituta
        when other
            perform prestar-anchos
    end-evaluate
    evaluate fu-tipo(fu)
        when 1
            perform asignar-truetype
        when 2
        when 3
            perform asignar-por-nombre
    end-evaluate
    if medir-letras = 1
        perform anchos-de-type1
    end-if.

leer-anchos-simples.
    move fuente-dic to dic-pos
    move "FirstChar" to clave
    move 0 to tok-num
    perform buscar-numero
    move tok-ent to primer-codigo
    move "Widths" to clave
    perform buscar-valor
    if val-pos = 0
        exit paragraph
    end-if
    move val-pos to lugar
    perform leer-token
    if not es-lista-abre
        exit paragraph
    end-if
    perform varying codigo from primer-codigo by 1 until codigo > 255
        perform leer-numero-suelto
        if hay-numero = 0
            exit perform
        end-if
        if codigo >= 0
            compute ancho-de(fu codigo + 1) rounded = tok-num / 1000000
            add 1 to ancho-de(fu codigo + 1)
        end-if
    end-perform.

leer-descriptor.
    move cid-dic to dic-pos
    move "FontDescriptor" to clave
    perform buscar-valor
    move val-pos to descriptor-pos
    if descriptor-pos = 0
        exit paragraph
    end-if
    move descriptor-pos to dic-pos
    move "Flags" to clave
    move 0 to tok-num
    perform buscar-numero
    move tok-ent to fuente-flags
    if fu-compuesta(fu) = 0
        move "MissingWidth" to clave
        move 0 to tok-num
        perform buscar-numero
        compute fu-ancho-def(fu) = tok-num / 1000000
        add 1 to fu-ancho-def(fu)
    end-if.

*> Busca el programa de letras incrustado y mira que clase es.
cargar-programa.
    if descriptor-pos = 0
        exit paragraph
    end-if
    move descriptor-pos to dic-pos
    move "FontFile2" to clave
    perform buscar-valor
    if val-pos = 0
        move "FontFile3" to clave
        perform buscar-valor
    end-if
    if val-pos = 0
        move "FontFile" to clave
        perform buscar-valor
    end-if
    if val-pos = 0
        exit paragraph
    end-if
    move val-pos to stream-dic
    perform cargar-stream
    move datos-ini to fu-ini(fu)
    move datos-fin to fu-fin(fu)
    if datos-fin - datos-ini < 20
        exit paragraph
    end-if
    perform identificar-programa.

identificar-programa.
    move doc(fu-ini(fu):4) to car-fuente
    evaluate true
        when car-fuente(1:4) = x"00010000" or car-fuente(1:4) = "true"
                or car-fuente(1:4) = "ttcf"
            perform abrir-truetype
        when car-fuente(1:4) = "OTTO"
            perform abrir-truetype
            if cff-ini > 0
                perform abrir-cff
            end-if
        when car-fuente(1:2) = "%!" or car-fuente(1:1) = x"80"
            perform abrir-type1
        when car-fuente(1:1) = x"01"
            move fu-ini(fu) to cff-ini
            perform abrir-cff
        when other
            move "programa de fuente desconocido" to fallo-detalle
            perform avisar
    end-evaluate.

*> nombre-codigo queda con el nombre de cada codigo, o blancos.
leer-codificacion.
    move fuente-dic to dic-pos
    move "Encoding" to clave
    perform buscar-valor
    move nombres-propios to nombres-codigo
    if val-pos = 0
        if fu-tipo(fu) not = 1 and nombres-codigo = spaces
            perform codificacion-por-defecto
        end-if
        exit paragraph
    end-if
    move val-pos to lugar dic-pos
    perform leer-token
    if es-nombre
        perform poner-codificacion-base
        exit paragraph
    end-if
    move "BaseEncoding" to clave
    perform buscar-valor
    if val-pos not = 0
        move val-pos to lugar
        perform leer-token
        perform poner-codificacion-base
    else
        if nombres-codigo = spaces
            perform codificacion-por-defecto
        end-if
    end-if
    move "Differences" to clave
    perform buscar-valor
    if val-pos = 0
        exit paragraph
    end-if
    move 1 to hay-codificacion
    move val-pos to lugar
    perform leer-token
    move 0 to codigo
    perform forever
        perform leer-token
        evaluate true
            when es-numero
                move tok-ent to codigo
            when es-nombre
                if codigo >= 0 and codigo < 256
                    move tok-texto to nombre-codigo(codigo + 1)
                end-if
                add 1 to codigo
            when other
                exit perform
        end-evaluate
    end-perform.

codificacion-por-defecto.
    if fuente-base = "Symbol" or fuente-base = "ZapfDingbats"
        exit paragraph
    end-if
    perform varying tab-i from 1 by 1 until tab-i > 256
        move estandar-de(tab-i) to nombre-codigo(tab-i)
    end-perform.

poner-codificacion-base.
    if fuente-base = "Symbol" or fuente-base = "ZapfDingbats"
        exit paragraph
    end-if
    evaluate tok-texto
        when "WinAnsiEncoding"
            move 1 to hay-codificacion
            perform varying tab-i from 1 by 1 until tab-i > 256
                move winansi-de(tab-i) to nombre-codigo(tab-i)
            end-perform
        when "MacRomanEncoding"
            move 1 to hay-codificacion
            perform varying tab-i from 1 by 1 until tab-i > 256
                move macroman-de(tab-i) to nombre-codigo(tab-i)
            end-perform
        when "StandardEncoding"
            move 1 to hay-codificacion
            perform varying tab-i from 1 by 1 until tab-i > 256
                move estandar-de(tab-i) to nombre-codigo(tab-i)
            end-perform
    end-evaluate.

*> nombre -> unicode. Cero si no se conoce.
nombre-a-unicode.
    move 0 to unicode
    if nombre = spaces
        exit paragraph
    end-if
    perform buscar-nombre-uni
    if unicode > 0
        exit paragraph
    end-if
    move 0 to nombre-largo
    inspect nombre tallying nombre-largo for characters before initial "."
    if nombre-largo > 0 and nombre-largo < 32
        if nombre(nombre-largo + 1:1) = "."
            move spaces to nombre(nombre-largo + 1:)
            perform buscar-nombre-uni
        end-if
    end-if
    evaluate true
        when unicode > 0
            continue
        when nombre(1:3) = "uni"
            move 4 to tab-i
            perform nombre-hexadecimal
        when nombre(1:1) = "u" and nombre(5:1) not = space
            move 2 to tab-i
            perform nombre-hexadecimal
        when nombre(1:1) = "a" and nombre(2:1) numeric
            perform nombre-de-dingbats
    end-evaluate.

nombre-de-dingbats.
    move 0 to zapf-num
    perform varying tab-i from 2 by 1 until tab-i > 4
        if nombre(tab-i:1) not numeric
            exit perform
        end-if
        move nombre(tab-i:1) to hex-car
        compute zapf-num = zapf-num * 10 + hex-num - 48
    end-perform
    if zapf-num > 0 and zapf-num < 205 and nombre(tab-i:1) = space
        if zapf-codigo(zapf-num) > 0
            move dingbats-de(zapf-codigo(zapf-num) + 1) to unicode
        end-if
    end-if.

*> Busqueda binaria a mano: GnuCOBOL 3.1.2 se cuelga con ASCENDING KEY aqui.
buscar-nombre-uni.
    move 1 to nu-bajo
    move nu-total to nu-alto
    perform until nu-bajo > nu-alto
        set ahi-p to address of en-nada((nu-bajo + nu-alto) / 2 + 1)
        move ahi to nu-indice
        evaluate true
            when nu-nombre(nu-indice) = nombre
                move nu-codigo(nu-indice) to unicode
                exit perform
            when nu-nombre(nu-indice) < nombre
                move nu-indice to nu-bajo
                add 1 to nu-bajo
            when other
                move nu-indice to nu-alto
                subtract 1 from nu-alto
        end-evaluate
    end-perform.

nombre-hexadecimal.
    perform varying tab-i from tab-i by 1 until tab-i > 32
        move nombre(tab-i:1) to hex-car
        if hex-car = space
            exit perform
        end-if
        if hex-de(hex-num + 1) > 15
            move 0 to unicode
            exit perform
        end-if
        compute unicode = unicode * 16 + hex-de(hex-num + 1)
    end-perform
    if unicode > 65535
        move 0 to unicode
    end-if.

*> Une cada codigo con la letra que lleva su nombre.
asignar-por-nombre.
    move 0 to sin-letra
    perform varying tab-j from 1 by 1 until tab-j > nombres-glifo-n
        if nombre-glifo(tab-j) = ".notdef"
            move tab-j to sin-letra
            exit perform
        end-if
    end-perform
    perform varying codigo from 0 by 1 until codigo > 255
        move nombre-codigo(codigo + 1) to nombre
        if nombre not = spaces and nombre not = ".notdef"
            perform varying tab-j from 1 by 1 until tab-j > nombres-glifo-n
                if nombre-glifo(tab-j) = nombre
                    move tab-j to glifo-de-codigo(fu codigo + 1)
                    exit perform
                end-if
            end-perform
        end-if
        if glifo-de-codigo(fu codigo + 1) = 0
            move sin-letra to glifo-de-codigo(fu codigo + 1)
        end-if
    end-perform.

asignar-truetype.
    move 0 to letras-sin-glifo
    perform varying codigo from 0 by 1 until codigo > 255
        move 0 to cmap-resultado
        move nombre-codigo(codigo + 1) to nombre
        if fu-cmap-sim(fu) > 0 and fu-sustituta(fu) = 0
            perform probar-codigo-simbolico
        end-if
        if cmap-resultado = 0 and nombre not = spaces
            perform nombre-a-unicode
            if unicode > 0 and fu-cmap-uni(fu) > 0
                move fu-cmap-uni(fu) to cmap-sub
                move unicode to cmap-codigo
                perform buscar-en-cmap
            end-if
            if cmap-resultado = 0 and fu-cmap-mac(fu) > 0
                move nombre-codigo(codigo + 1) to nombre
                perform probar-nombre-mac
            end-if
        end-if
        if cmap-resultado = 0 and fu-sustituta(fu) = 1
            if fu-cmap-uni(fu) = 0
                perform probar-simbolo-propio
            else
                if nombre = spaces
                    perform probar-simbolo
                end-if
            end-if
        end-if
        if cmap-resultado = 0 and fu-sustituta(fu) = 1
            if nombre not = spaces and (unicode > 160 and unicode not = 173
                    or unicode > 32 and fu-cmap-uni(fu) = 0)
                add 1 to letras-sin-glifo
            end-if
            move fu-cmap-uni(fu) to cmap-sub
            move 32 to cmap-codigo
            perform buscar-en-cmap
        end-if
        if cmap-resultado = 0 and fu-sustituta(fu) = 0
                and (nombre = spaces or hay-codificacion = 0)
            move codigo to cmap-codigo
            move fu-cmap-mac(fu) to cmap-sub
            perform buscar-en-cmap
            if cmap-resultado = 0
                move fu-cmap-uni(fu) to cmap-sub
                perform buscar-en-cmap
            end-if
        end-if
        if cmap-resultado = 0 and fu-sustituta(fu) = 0 and post-pos > 0
                and nombre-codigo(codigo + 1) not = spaces
            move nombre-codigo(codigo + 1) to nombre
            perform probar-nombre-post
        end-if
        if cmap-resultado = 0 and fu-sustituta(fu) = 0
            perform probar-nombre-numerado
        end-if
        if cmap-resultado = 0 and fu-cmap-mac(fu) = 0
                and fu-cmap-uni(fu) = 0 and fu-cmap-sim(fu) = 0
            move codigo to cmap-resultado
        end-if
        compute glifo-de-codigo(fu codigo + 1) = cmap-resultado + 1
    end-perform.

*> Nombres como g5167: el numero es el de la letra dentro de la fuente.
probar-nombre-numerado.
    if nombre-codigo(codigo + 1)(1:1) not = "g"
        exit paragraph
    end-if
    move 0 to u32
    perform varying tab-j from 2 by 1 until tab-j > 7
            or nombre-codigo(codigo + 1)(tab-j:1) not numeric
        move nombre-codigo(codigo + 1)(tab-j:1) to hex-car
        compute u32 = u32 * 10 + hex-de(hex-num + 1)
    end-perform
    if tab-j > 2 and nombre-codigo(codigo + 1)(tab-j:1) = space
            and u32 < fu-glifos-n(fu)
        move u32 to cmap-resultado
    end-if.

*> La tabla post da el nombre de cada letra: sirve si no hay cmap.
probar-nombre-post.
    if post-leida = 0
        move 1 to post-leida
        perform leer-post
    end-if
    if post-n = 0 or nombre = ".notdef"
        exit paragraph
    end-if
    perform varying tab-j from 2 by 1 until tab-j > post-n
        if nombre-glifo(tab-j) = nombre
            compute cmap-resultado = tab-j - 1
            exit perform
        end-if
    end-perform
    if cmap-resultado = 0
        perform nombre-a-unicode
        if unicode > 0
            perform varying tab-j from 2 by 1 until tab-j > post-n
                if post-uni(tab-j) = unicode
                    compute cmap-resultado = tab-j - 1
                    exit perform
                end-if
            end-perform
        end-if
    end-if.

*> Formato 2: un numero por letra. Hasta 257 son nombres fijos; el resto,
*> cadenas con su largo delante, una tras otra.
leer-post.
    move 0 to post-n
    move post-pos to fp
    perform leer-u32
    if u32 not = 131072
        exit paragraph
    end-if
    compute fp = post-pos + 32
    perform leer-u16
    move u16 to post-n
    if post-n > 10000
        move 10000 to post-n
    end-if
    compute tabla-desplaz = post-pos + 34 + u16 * 2
    move 0 to tab-j
    perform until tab-j >= 10000 or tabla-desplaz >= post-tope
        add 1 to tab-j
        move tabla-desplaz to post-lugar(tab-j)
        compute tabla-desplaz = tabla-desplaz + doc-byte(tabla-desplaz) + 1
    end-perform
    compute fp = post-pos + 34
    perform varying tab-i from 1 by 1 until tab-i > post-n
        move spaces to nombre-glifo(tab-i)
        move 0 to post-uni(tab-i)
        perform leer-u16
        move u16 to post-indice
        evaluate true
            when post-indice > 257
                subtract 257 from post-indice
                if post-indice <= tab-j
                    move post-lugar(post-indice) to tabla-desplaz
                    move doc-byte(tabla-desplaz) to nombre-largo
                    if nombre-largo > 0 and nombre-largo < 33
                        move doc(tabla-desplaz + 1:nombre-largo)
                            to nombre-glifo(tab-i)
                    end-if
                end-if
            when post-indice > 97
                move orden-mac(post-indice - 97) to post-uni(tab-i)
            when post-indice > 2
                compute post-uni(tab-i) = post-indice + 29
        end-evaluate
    end-perform.

probar-codigo-simbolico.
    move fu-cmap-sim(fu) to cmap-sub
    compute cmap-codigo = 61440 + codigo
    perform buscar-en-cmap
    if cmap-resultado = 0
        move codigo to cmap-codigo
        perform buscar-en-cmap
    end-if.

probar-nombre-mac.
    move fu-cmap-mac(fu) to cmap-sub
    perform varying tab-j from 1 by 1 until tab-j > 256
        if macroman-de(tab-j) = nombre
            compute cmap-codigo = tab-j - 1
            perform buscar-en-cmap
            exit perform
        end-if
    end-perform.

probar-simbolo.
    if fuente-base = "ZapfDingbats"
        move dingbats-de(codigo + 1) to cmap-codigo
    else
        move simbolo-de(codigo + 1) to cmap-codigo
    end-if
    if cmap-codigo > 0
        move fu-cmap-uni(fu) to cmap-sub
        perform buscar-en-cmap
    end-if.

*> Las fuentes de simbolos prestadas van por el codigo de siempre de Symbol y
*> de ZapfDingbats, desde 61440, y no por Unicode.
probar-simbolo-propio.
    move codigo to cmap-codigo
    if nombre not = spaces
        move 0 to cmap-codigo
        perform varying tab-j from 1 by 1 until tab-j > 256 or unicode = 0
            if letra-minuscula = "zapfdingbats"
                move dingbats-de(tab-j) to cmap-destino
            else
                move simbolo-de(tab-j) to cmap-destino
            end-if
            if cmap-destino = unicode
                move tab-j to cmap-codigo
                subtract 1 from cmap-codigo
                exit perform
            end-if
        end-perform
    end-if
    if cmap-codigo > 31
        add 61440 to cmap-codigo
        move fu-cmap-sim(fu) to cmap-sub
        perform buscar-en-cmap
    end-if.

*> ------------------------------------------------------ Fuentes prestadas
*> El PDF no trae las letras: se toma una fuente libre parecida.
cargar-sustituta.
    move function lower-case(fuente-base) to letra-minuscula
    perform buscar-en-sistema
    if rec-ini > 0
        move rec-ini to fu-ini(fu)
        move rec-fin to fu-fin(fu)
        move 1 to fu-sustituta(fu)
        perform abrir-truetype
        perform anchos-de-sustituta
        exit paragraph
    end-if
    move 0 to es-negrita es-cursiva tab-i
    inspect letra-minuscula tallying tab-i for all "bold" all "black"
        all "heavy" all "demi"
    if tab-i > 0
        move 1 to es-negrita
    end-if
    move 0 to tab-i
    inspect letra-minuscula tallying tab-i for all "italic" all "oblique"
    if tab-i > 0
        move 1 to es-cursiva
    end-if
    move "LiberationSans" to sustituta-nombre
    if function mod(fuente-flags, 4) > 1
        move "LiberationSerif" to sustituta-nombre
    end-if
    move 0 to tab-i
    inspect letra-minuscula tallying tab-i for all "times" all "serif"
        all "roman" all "georgia" all "garamond" all "palatino" all "book"
        all "cambria" all "minion"
    move 0 to nombre-conocido
    if tab-i > 0
        move "LiberationSerif" to sustituta-nombre
        move 1 to nombre-conocido
    end-if
    move 0 to tab-i
    inspect letra-minuscula tallying tab-i for all "helvetica" all "arial"
        all "sans" all "calibri" all "verdana"
    if tab-i > 0
        move "LiberationSans" to sustituta-nombre
        move 1 to nombre-conocido
    end-if
    move 0 to tab-i
    inspect letra-minuscula tallying tab-i for all "courier" all "mono"
        all "consol"
    if tab-i > 0
            or nombre-conocido = 0 and function mod(fuente-flags, 2) = 1
        move "LiberationMono" to sustituta-nombre
    end-if
    move spaces to sustituta-ruta
    if fu-compuesta(fu) = 1
        perform mirar-si-oriental
    end-if
    if fu-compuesta(fu) = 1 and letra-oriental = 1
        string function trim(directorio-fuentes) delimited by size
            "droid/DroidSansFallbackFull.ttf" delimited by size
            into sustituta-ruta
    end-if
    if letra-minuscula = "symbol" or letra-minuscula = "zapfdingbats"
        if fu-compuesta(fu) = 0
            move "StandardSymbolsPS" to sustituta-urw
            if letra-minuscula = "zapfdingbats"
                move "D050000L" to sustituta-urw
            end-if
            perform probar-urw
        end-if
        if sustituta-ruta = spaces
            string function trim(directorio-fuentes) delimited by size
                "dejavu/DejaVuSans.ttf" delimited by size
                into sustituta-ruta
        end-if
    end-if
    if sustituta-ruta = spaces
        move "Regular" to sustituta-estilo
        evaluate true
            when es-negrita = 1 and es-cursiva = 1
                move "BoldItalic" to sustituta-estilo
            when es-negrita = 1
                move "Bold" to sustituta-estilo
            when es-cursiva = 1
                move "Italic" to sustituta-estilo
        end-evaluate
        if sustituta-nombre = "LiberationSerif" and fu-compuesta(fu) = 0
            move spaces to sustituta-urw
            string "NimbusRoman-" sustituta-estilo delimited by size
                into sustituta-urw
            perform probar-urw
        end-if
    end-if
    if sustituta-ruta = spaces
        string function trim(directorio-fuentes) delimited by size
            "liberation/" delimited by size
            sustituta-nombre delimited by space "-" delimited by size
            sustituta-estilo delimited by space ".ttf" delimited by size
            into sustituta-ruta
    end-if
    perform leer-sustituta
    if fu-ini(fu) > 0
        move 1 to fu-sustituta(fu)
        perform abrir-truetype
        perform anchos-de-sustituta
    end-if.

*> Si el sistema tiene la fuente que pide el PDF, vale mas que una parecida.
*> letra-minuscula -> rec-ini, que es 0 si no esta.
buscar-en-sistema.
    move 0 to rec-ini es-negrita es-cursiva sis-n
    if directorio-sistema = spaces
        exit paragraph
    end-if
    if fu-compuesta(fu) = 1
        perform mirar-si-oriental
        if letra-oriental = 1
            exit paragraph
        end-if
    end-if
    move spaces to sis-familia sis-fichero
    move 1 to sis-i
    perform until sis-i > 100
        evaluate true
            when letra-minuscula(sis-i:4) = "bold"
                move 1 to es-negrita
                add 4 to sis-i
            when letra-minuscula(sis-i:6) = "italic"
                move 1 to es-cursiva
                add 6 to sis-i
            when letra-minuscula(sis-i:7) = "oblique"
                move 1 to es-cursiva
                add 7 to sis-i
            when letra-minuscula(sis-i:7) = "regular"
                add 7 to sis-i
            when letra-minuscula(sis-i:2) = "ps"
            when letra-minuscula(sis-i:2) = "mt"
                add 2 to sis-i
            when letra-minuscula(sis-i:1) = space or "-" or ","
                add 1 to sis-i
            when other
                if sis-n < 40
                    add 1 to sis-n
                    move letra-minuscula(sis-i:1) to sis-familia(sis-n:1)
                end-if
                add 1 to sis-i
        end-evaluate
    end-perform
    evaluate sis-familia
        when "arial"
            move "Arial" to sis-fichero
        when "arialnarrow"
            move "Arial Narrow" to sis-fichero
        when "timesnewroman"
            move "Times New Roman" to sis-fichero
        when "couriernew"
            move "Courier New" to sis-fichero
        when "georgia"
            move "Georgia" to sis-fichero
        when "verdana"
            move "Verdana" to sis-fichero
        when "trebuchetms"
            move "Trebuchet MS" to sis-fichero
        when "tahoma"
            move "Tahoma" to sis-fichero
        when "comicsansms"
            move "Comic Sans MS" to sis-fichero
        when "impact"
            move "Impact" to sis-fichero
        when "arialblack"
            move "Arial Black" to sis-fichero
        when other
            exit paragraph
    end-evaluate
    move spaces to sustituta-ruta
    move 1 to sis-n
    string function trim(directorio-sistema) function trim(sis-fichero)
        delimited by size into sustituta-ruta with pointer sis-n
    if es-negrita = 1
        string " Bold" delimited by size
            into sustituta-ruta with pointer sis-n
    end-if
    if es-cursiva = 1
        string " Italic" delimited by size
            into sustituta-ruta with pointer sis-n
    end-if
    string ".ttf" delimited by size
        into sustituta-ruta with pointer sis-n
    perform leer-recurso.

*> Las fuentes de URW son las que mas se parecen a las basicas de PDF, pero
*> traen menos letras. Si falta alguna de la codificacion, no valen.
probar-urw.
    string function trim(directorio-fuentes) delimited by size
        "urw/" delimited by size
        sustituta-urw delimited by space ".ttf" delimited by size
        into sustituta-ruta
    perform leer-sustituta
    if fu-ini(fu) > 0
        move 1 to fu-sustituta(fu)
        perform abrir-truetype
        perform asignar-truetype
    end-if
    if fu-ini(fu) = 0 or letras-sin-glifo > 0
        move spaces to sustituta-ruta
        move 0 to fu-tipo(fu) fu-cmap-uni(fu)
            fu-cmap-mac(fu) fu-cmap-sim(fu)
    end-if.

*> Hay chino, japones o coreano si lo dice la coleccion o el Unicode.
mirar-si-oriental.
    move 0 to letra-oriental
    if es-coleccion or enc-nombre(1:3) = "Uni"
        move 1 to letra-oriental
        exit paragraph
    end-if
    perform varying codigo from 1 by 1
            until codigo > 65535 or letra-oriental = 1
        if gid-de-cid(fu codigo + 1) > 11903
                and gid-de-cid(fu codigo + 1) < 55204
            move 1 to letra-oriental
        end-if
    end-perform.

leer-sustituta.
    perform leer-recurso
    move rec-ini to fu-ini(fu)
    move rec-fin to fu-fin(fu)
    if rec-ini = 0
        move spaces to fallo-detalle
        string "falta la fuente " function trim(sustituta-ruta)
            delimited by size into fallo-detalle
        perform avisar
    end-if.

*> Carga un fichero del sistema una sola vez. rec-ini es 0 si no esta.
leer-recurso.
    move 0 to rec-ini rec-fin
    perform varying sustituta-i from 1 by 1 until sustituta-i > sustituta-n
        if sus-ruta(sustituta-i) = sustituta-ruta
            move sus-ini(sustituta-i) to rec-ini
            move sus-fin(sustituta-i) to rec-fin
            exit paragraph
        end-if
    end-perform
    move 1 to modo-acceso
    call "CBL_OPEN_FILE" using sustituta-ruta modo-acceso modo-compartir
        modo-dispositivo manejador
    if return-code not = 0
        move 0 to return-code
        exit paragraph
    end-if
    move 0 to desplazamiento cantidad
    move 128 to indicador
    call "CBL_READ_FILE" using manejador desplazamiento cantidad
        indicador cabecera
    move desplazamiento to cantidad
    perform preparar-salida
    if cantidad > 0 and salida-ini + cantidad < salida-max
        move 0 to desplazamiento indicador
        call "CBL_READ_FILE" using manejador desplazamiento cantidad
            indicador doc(salida-ini:1)
        add cantidad to salida-pos
        move salida-ini to rec-ini
    end-if
    perform cerrar-salida
    move datos-fin to rec-fin
    call "CBL_CLOSE_FILE" using manejador
    if sustituta-n < 20 and rec-ini > 0
        add 1 to sustituta-n
        move sustituta-ruta to sus-ruta(sustituta-n)
        move rec-ini to sus-ini(sustituta-n)
        move rec-fin to sus-fin(sustituta-n)
    end-if.

*> Las 14 fuentes basicas pueden traer sus letras y no sus anchos. En Type1
*> los dice cada letra; en CFF se toman de la fuente libre que mide lo mismo.
prestar-anchos.
    move fuente-dic to dic-pos
    move "Widths" to clave
    perform buscar-valor
    if val-pos not = 0
        move val-pos to lugar
        perform leer-token
        if es-lista-abre
            exit paragraph
        end-if
    end-if
    if fu-tipo(fu) = 3
        move 1 to medir-letras
        exit paragraph
    end-if
    move una-fuente(fu) to fuente-guardada
    initialize una-fuente(fu)
    perform cargar-sustituta
    move fuente-guardada to una-fuente(fu)
    perform varying codigo from 1 by 1 until codigo > 256
        move 0 to glifo-de-codigo(fu codigo)
    end-perform.

*> Cada letra Type1 empieza por su margen, su ancho y hsbw (13).
anchos-de-type1.
    perform varying codigo from 0 by 1 until codigo > 255
        move glifo-de-codigo(fu codigo + 1) to gid
        subtract 1 from gid
        if gid >= 0
            perform preparar-letra-type1
            perform until letra-acaba = 1 or fp > letra-fin
                perform leer-u8
                evaluate true
                    when u8 > 31
                        perform apilar-numero-letra
                    when u8 = 12
                        perform leer-u8
                        if u8 = 12
                            perform operar-type1-doble
                        else
                            move 1 to letra-acaba
                        end-if
                    when other
                        if u8 = 13 and lp-n = 2
                            compute ancho-de(fu codigo + 1) rounded =
                                lp(2) * fm(fu 1) / 64000
                            add 1 to ancho-de(fu codigo + 1)
                        end-if
                        move 1 to letra-acaba
                end-evaluate
            end-perform
        end-if
    end-perform.

*> Sin /Widths, valen los anchos de la fuente prestada.
anchos-de-sustituta.
    if fu-compuesta(fu) = 1
        exit paragraph
    end-if
    move 0 to tab-suma
    perform varying codigo from 1 by 1 until codigo > 256 or tab-suma > 0
        move ancho-de(fu codigo) to tab-suma
    end-perform
    if tab-suma > 0
        exit paragraph
    end-if
    perform asignar-truetype
    perform varying codigo from 0 by 1 until codigo > 255
        move glifo-de-codigo(fu codigo + 1) to gid
        if gid > 1
            subtract 1 from gid
            perform ancho-de-glifo-tt
            compute ancho-de(fu codigo + 1) rounded =
                u16 * 1000000 / fu-em(fu)
            add 1 to ancho-de(fu codigo + 1)
        end-if
    end-perform.

*> --------------------------------------------------------------- Type3
cargar-type3.
    move 4 to fu-tipo(fu)
    move fuente-dic to dic-pos
    move "FontMatrix" to clave
    perform leer-matriz
    move matriz-a to fu-matriz(fu)
    perform varying codigo from 1 by 1 until codigo > 256
        if ancho-de(fu codigo) > 0
            compute ancho-de(fu codigo) =
                (ancho-de(fu codigo) - 1) * ma(1) / 1000000
            add 1 to ancho-de(fu codigo)
        end-if
    end-perform
    move "Resources" to clave
    perform buscar-valor
    move val-pos to fu-recursos(fu)
    move "CharProcs" to clave
    perform buscar-valor
    if val-pos = 0
        exit paragraph
    end-if
    move val-pos to fu-letras-dic(fu)
    perform varying codigo from 0 by 1 until codigo > 255
        if nombre-codigo(codigo + 1) not = spaces
                and ancho-de(fu codigo + 1) > 0 and type3-n < 20000
            move fu-letras-dic(fu) to dic-pos
            move nombre-codigo(codigo + 1) to clave
            perform buscar-valor
            if val-pos not = 0
                add 1 to type3-n
                move val-pos to type3-pos(type3-n)
                move type3-n to glifo-de-codigo(fu codigo + 1)
            end-if
        end-if
    end-perform.

*> --------------------------------------------- Fuentes compuestas (Type0)
cargar-compuesta.
    move 1 to fu-compuesta(fu)
    move 1000001 to fu-ancho-def(fu)
    move all "0" to tabla-un-byte((fu - 1) * 256 + 1:256)
    move "DescendantFonts" to clave
    perform buscar-valor
    if val-pos = 0
        exit paragraph
    end-if
    move val-pos to lugar
    perform leer-token
    if es-lista-abre
        move lugar to val-pos
        perform resolver
    end-if
    move val-pos to cid-dic dic-pos
    move "DW" to clave
    move 1000000000000 to tok-num
    perform buscar-numero
    compute fu-ancho-def(fu) = tok-num / 1000000
    add 1 to fu-ancho-def(fu)
    perform leer-anchos-cid
    perform leer-descriptor
    perform cargar-programa
    move cid-dic to dic-pos
    move "CIDToGIDMap" to clave
    perform buscar-valor
    if val-pos not = 0
        move val-pos to lugar
        perform leer-token
        if es-dic-abre
            move val-pos to stream-dic
            perform cargar-stream
            move datos-ini to fu-cid-mapa(fu)
            move datos-fin to fu-cid-mapa-fin(fu)
        end-if
    end-if
    if fu-tipo(fu) = 1 or fu-tipo(fu) = 3
        move 1 to fu-cid-directo(fu)
    end-if
    move fuente-dic to dic-pos
    move "Encoding" to clave
    perform buscar-valor
    if val-pos not = 0
        move val-pos to lugar
        perform leer-token
        if es-dic-abre
            move val-pos to stream-dic
            move 0 to cm-es-unicode
            move 1 to fu-con-cmap(fu)
            move val-pos to dic-pos
            move "WMode" to clave
            move 0 to tok-num
            perform buscar-numero
            if tok-ent = 1
                move "Incrustado-V" to enc-nombre
            end-if
            perform leer-cmap
        else
            move tok-texto to enc-nombre
            if tok-texto not = "Identity-H" and tok-texto not = "Identity-V"
                perform cmap-con-nombre
            end-if
        end-if
    end-if
    perform leer-vertical
    if fu-tipo(fu) = 0
        perform leer-orden-cid
        perform sustituir-compuesta
        perform preparar-latina
    end-if.

*> Una sola fuente latina para los huecos de todas las orientales.
preparar-latina.
    if letra-oriental = 0
        exit paragraph
    end-if
    move 1 to fu-oriental(fu)
    if latina-comun > 0 or fuente-n >= max-fuentes
        exit paragraph
    end-if
    move fu to fu-principal
    add 1 to fuente-n
    move fuente-n to fu
    initialize una-fuente(fu)
    move 1000000 to fm(fu 1) fm(fu 4)
    move spaces to sustituta-ruta
    string function trim(directorio-fuentes) delimited by size
        "liberation/LiberationSans-Regular.ttf" delimited by size
        into sustituta-ruta
    perform leer-sustituta
    if fu-ini(fu) > 0
        move fu to latina-comun
        move 1 to fu-sustituta(fu)
        perform abrir-truetype
    end-if
    move fu-principal to fu.

*> Fuente simple con nombre chino y sin incrustar: el texto va en GBK, de
*> dos en dos octetos, aunque el PDF no lo diga.
simple-en-chino.
    move 1 to fu-compuesta(fu)
    move 1000001 to fu-ancho-def(fu)
    move all "0" to tabla-un-byte((fu - 1) * 256 + 1:256)
    move "GBK-EUC-H" to enc-nombre
    move "GB1" to cid-orden
    perform cmap-con-nombre
    perform varying codigo from 1 by 1 until codigo > 256
        move 0 to ancho-de(fu codigo)
    end-perform
    perform varying codigo from 32 by 1 until codigo > 126
        move cid-de-codigo(fu codigo + 1) to cid
        if cid > 0
            move 500001 to ancho-de(fu cid)
        end-if
    end-perform
    perform unicode-sin-tabla
    perform cargar-sustituta
    perform preparar-latina.

*> Los CMap con nombre no van en el fichero: se leen de las tablas publicas
*> de Adobe que trae el sistema. Uno puede partir de otro (usecmap). Sin
*> ellas se conoce el texto de los de Unicode y la parte ASCII del resto.
cmap-con-nombre.
    move 1 to fu-con-cmap(fu)
    move 1 to cmap-nivel
    move enc-nombre to cmap-nombre(1)
    perform until cmap-nivel > 5
        perform abrir-cmap
        if rec-ini = 0
            exit perform
        end-if
        move rec-ini to cmap-ini(cmap-nivel)
        move rec-fin to cmap-fin(cmap-nivel)
        add 1 to cmap-nivel
        perform buscar-cmap-base
        if cmap-nombre(cmap-nivel) = spaces
            exit perform
        end-if
    end-perform
    if cmap-nivel > 1
        move 0 to cm-es-unicode
        perform varying cmap-nivel from cmap-nivel by -1 until cmap-nivel < 2
            move cmap-ini(cmap-nivel - 1) to datos-ini
            move cmap-fin(cmap-nivel - 1) to datos-fin
            perform recorrer-cmap
        end-perform
        exit paragraph
    end-if
    if enc-nombre(1:3) = "Uni"
        exit paragraph
    end-if
    move "CMap predefinido no admitido" to fallo-detalle
    perform avisar
    perform varying codigo from 0 by 1 until codigo > 128
        move "1" to un-byte(fu codigo + 1)
        if codigo > 31 and codigo < 127
            compute cid-de-codigo(fu codigo + 1) = codigo - 30
            if enc-nombre(1:8) = "90ms-RKS"
                compute cid-de-codigo(fu codigo + 1) = codigo + 200
            end-if
        end-if
    end-perform
    if enc-nombre(1:8) = "90ms-RKS" or enc-nombre(1:8) = "90msp-RK"
            or enc-nombre(1:8) = "83pv-RKS" or enc-nombre(1:8) = "90pv-RKS"
        perform varying codigo from 160 by 1 until codigo > 223
            move "1" to un-byte(fu codigo + 1)
        end-perform
    end-if.

*> Fichero de cmap-nombre(cmap-nivel), en la coleccion que lo tenga.
abrir-cmap.
    move 0 to rec-ini tab-j
    inspect cmap-nombre(cmap-nivel) tallying tab-j for all "/" all "."
    if tab-j > 0 or cmap-nombre(cmap-nivel) = spaces
        exit paragraph
    end-if
    perform varying cmap-juego from 1 by 1
            until cmap-juego > 4 or rec-ini > 0
        move spaces to sustituta-ruta
        string function trim(directorio-cmap) "cMap/Adobe-"
            delimited by size
            juego-nombre(cmap-juego) delimited by space "/"
            cmap-nombre(cmap-nivel) delimited by space into sustituta-ruta
        perform leer-recurso
    end-perform.

*> Nombre del CMap de partida en cmap-nombre(cmap-nivel), o blancos.
buscar-cmap-base.
    move spaces to cmap-nombre(cmap-nivel) nombre-previo
    move rec-ini to lugar
    move rec-fin to lim
    perform forever
        perform leer-token
        evaluate true
            when es-fin
                exit perform
            when es-nombre
                move tok-texto to nombre-previo
            when es-palabra
                if tok-texto = "usecmap"
                    move nombre-previo to cmap-nombre(cmap-nivel)
                    exit perform
                end-if
                if tok-texto(1:5) = "begin" and tok-texto not = "begincmap"
                        and tok-texto not = "begin"
                    exit perform
                end-if
        end-evaluate
    end-perform
    move zona-fin to lim.

*> De numero de caracter a Unicode, con la tabla de su coleccion. Hay un
*> valor hexadecimal por linea.
unicode-de-coleccion.
    move spaces to sustituta-ruta
    string function trim(directorio-cmap) "unicode/Adobe-"
        delimited by size
        cid-orden delimited by space into sustituta-ruta
    perform leer-recurso
    if rec-ini = 0
        exit paragraph
    end-if
    if cid-orden not = coleccion-hecha
        move cid-orden to coleccion-hecha
        initialize coleccion
        move 1 to cid
        move 0 to unicode
        perform varying fp from rec-ini by 1 until fp > rec-fin or cid > 40000
            move doc(fp:1) to hex-car
            if hex-num = 10
                move unicode to coleccion-uni(cid)
                add 1 to cid
                move 0 to unicode
            else
                move hex-de(hex-num + 1) to hex-bajo
                if hex-bajo < 16
                    compute unicode = unicode * 16 + hex-bajo
                end-if
            end-if
        end-perform
    end-if
    perform varying codigo from 1 by 1 until codigo > 65535
        move codigo to cid
        if fu-con-cmap(fu) = 1
            move cid-de-codigo(fu codigo + 1) to cid
            subtract 1 from cid
        end-if
        if cid > 0 and cid < 40000
            move coleccion-uni(cid + 1) to unicode
            if unicode < 65536
                move unicode to gid-de-cid(fu codigo + 1)
            end-if
        end-if
    end-perform.

*> Escritura de arriba abajo: origen y avance de /DW2.
leer-vertical.
    move enc-nombre to letra-minuscula
    move 0 to tab-i
    inspect letra-minuscula tallying tab-i for all "-V "
    if enc-nombre = "V"
        move 1 to tab-i
    end-if
    if tab-i = 0
        exit paragraph
    end-if
    move 1 to fu-vertical(fu)
    move cid-dic to dic-pos
    move "DW2" to clave
    move 2 to lista-pedidos
    perform leer-lista-numeros
    if lista-n < 2
        move 880000000000 to lista-num(1)
        move -1000000000000 to lista-num(2)
    end-if
    divide lista-num(1) by 1000000 giving fu-alto-origen(fu)
    divide lista-num(2) by 1000000 giving fu-avance-alto(fu).

*> Sin letras incrustadas, el Unicode de cada codigo sale de /ToUnicode.
sustituir-compuesta.
    move fuente-dic to dic-pos
    move "ToUnicode" to clave
    perform buscar-valor
    if val-pos = 0
        perform unicode-sin-tabla
    else
        move val-pos to stream-dic lugar
        perform leer-token
        if es-dic-abre
            move 1 to cm-es-unicode
            perform leer-cmap
        else
            perform varying codigo from 32 by 1 until codigo > 65535
                move codigo to gid-de-cid(fu codigo + 1)
            end-perform
        end-if
    end-if
    perform cargar-sustituta.

*> Coleccion de caracteres: GB1, CNS1, Japan1, Korea1 o Identity.
leer-orden-cid.
    move spaces to cid-orden
    move cid-dic to dic-pos
    move "CIDSystemInfo" to clave
    perform buscar-valor
    if val-pos not = 0
        move val-pos to dic-pos
        move "Ordering" to clave
        perform buscar-valor
        if val-pos not = 0
            move val-pos to lugar
            perform leer-token
            if es-cadena and cad-largo > 0 and cad-largo < 17
                perform descifrar-cadena
                move cadena(1:cad-largo) to cid-orden
            end-if
        end-if
    end-if.

*> Ni letras ni Unicode. Si los codigos son numeros de letra, casi siempre
*> siguen el orden comun de TrueType, con el espacio en la 3.
unicode-sin-tabla.
    move 0 to tab-i rec-ini
    move function lower-case(fuente-base) to letra-minuscula
    inspect letra-minuscula tallying tab-i for all "calibri"
    if es-coleccion and enc-nombre(1:3) not = "Uni"
        perform unicode-de-coleccion
    end-if
    evaluate true
        when enc-nombre(1:3) = "Uni"
            perform varying codigo from 32 by 1 until codigo > 65535
                move codigo to gid-de-cid(fu codigo + 1)
            end-perform
        when rec-ini > 0
            continue
        when enc-nombre(1:8) not = "Identity"
            perform varying codigo from 32 by 1 until codigo > 126
                move codigo to gid-de-cid(fu codigo + 1)
            end-perform
        when es-coleccion
            move "letras chinas, japonesas o coreanas sin incrustar"
                to fallo-detalle
            perform avisar
            perform varying codigo from 1 by 1 until codigo > 95
                compute gid-de-cid(fu codigo + 1) = codigo + 31
            end-perform
        when tab-i > 0
            perform varying tab-i from 1 by 1 until tab-i > 115
                move calibri-letra(tab-i) to codigo
                move calibri-uni(tab-i) to gid-de-cid(fu codigo + 1)
            end-perform
        when other
            perform varying codigo from 3 by 1 until codigo > 97
                compute gid-de-cid(fu codigo + 1) = codigo + 29
            end-perform
            perform varying codigo from 98 by 1 until codigo > 257
                move orden-mac(codigo - 97) to gid-de-cid(fu codigo + 1)
            end-perform
    end-evaluate.

*> /W: "c [a b c]" o "desde hasta ancho".
leer-anchos-cid.
    move cid-dic to dic-pos
    move "W" to clave
    perform buscar-valor
    if val-pos = 0
        exit paragraph
    end-if
    move val-pos to lugar
    perform leer-token
    perform forever
        perform leer-numero-suelto
        if hay-numero = 0
            exit perform
        end-if
        divide tok-num by 1000000000 giving cid
        move lugar to ancho-lugar val-pos
        perform resolver
        move 0 to ancho-vuelta
        move ancho-lugar to lugar
        if val-pos not = ancho-lugar
            perform saltar-valor
            move lugar to ancho-vuelta
            move val-pos to lugar
        end-if
        perform leer-token
        if es-numero
            move ancho-lugar to lugar
            perform leer-numero-suelto
            divide tok-num by 1000000000 giving ancho-hasta
            perform leer-numero-suelto
            compute ancho-codigo = tok-num / 1000000
            add 1 to ancho-codigo
            if cid < 0
                move 0 to cid
            end-if
            perform varying cid from cid by 1
                    until cid > ancho-hasta or cid > 65535
                move ancho-codigo to ancho-de(fu cid + 1)
            end-perform
        else
            perform until cid > 65535
                perform leer-numero-suelto
                if hay-numero = 0
                    exit perform
                end-if
                if cid >= 0
                    compute ancho-de(fu cid + 1) = tok-num / 1000000
                    add 1 to ancho-de(fu cid + 1)
                end-if
                add 1 to cid
            end-perform
            if ancho-vuelta > 0
                move ancho-vuelta to lugar
            end-if
        end-if
    end-perform.

*> Lee un CMap incrustado. Con cm-es-unicode, llena gid-de-cid.
leer-cmap.
    perform cargar-stream
    perform recorrer-cmap.

recorrer-cmap.
    move datos-ini to lugar
    move datos-fin to lim
    move 0 to cm-modo cm-n
    perform forever
        perform leer-token
        evaluate true
            when es-fin
                exit perform
            when es-palabra
                evaluate tok-texto
                    when "begincodespacerange" move 1 to cm-modo
                    when "begincidrange"       move 2 to cm-modo
                    when "beginbfrange"        move 2 to cm-modo
                    when "begincidchar"        move 3 to cm-modo
                    when "beginbfchar"         move 3 to cm-modo
                    when other                 move 0 to cm-modo
                end-evaluate
                move 0 to cm-n
            when cm-modo > 0 and (es-cadena or es-numero)
                perform apuntar-valor-cmap
            when cm-modo = 2 and es-lista-abre and cm-n = 2
                perform lista-de-cmap
        end-evaluate
    end-perform
    move zona-fin to lim.

apuntar-valor-cmap.
    add 1 to cm-n
    if es-numero
        move tok-ent to cm-valor(cm-n)
        move 0 to cm-largo(cm-n)
    else
        move 0 to cm-valor(cm-n)
        move cad-largo to cm-largo(cm-n)
        perform varying tab-i from 1 by 1 until tab-i > cad-largo or tab-i > 2
            compute cm-valor(cm-n) = cm-valor(cm-n) * 256 + cad-byte(tab-i)
        end-perform
    end-if
    evaluate true
        when cm-modo = 1 and cm-n = 2
            if cm-largo(1) = 1
                perform varying tab-i from cm-valor(1) by 1
                        until tab-i > cm-valor(2) or tab-i > 255
                    move "1" to un-byte(fu tab-i + 1)
                end-perform
            end-if
            move 0 to cm-n
        when cm-modo = 3 and cm-n = 2
            move cm-valor(1) to cm-i
            move cm-valor(2) to cm-destino
            perform poner-en-cmap
            move 0 to cm-n
        when cm-modo = 2 and cm-n = 3
            move cm-valor(3) to cm-destino
            perform varying cm-i from cm-valor(1) by 1
                    until cm-i > cm-valor(2) or cm-i > 65535
                perform poner-en-cmap
                add 1 to cm-destino
            end-perform
            move 0 to cm-n
    end-evaluate.

lista-de-cmap.
    move cm-valor(1) to cm-i
    perform forever
        perform leer-token
        if not es-cadena
            exit perform
        end-if
        move 0 to cm-destino
        perform varying tab-i from 1 by 1 until tab-i > cad-largo or tab-i > 2
            compute cm-destino = cm-destino * 256 + cad-byte(tab-i)
        end-perform
        perform poner-en-cmap
        add 1 to cm-i
    end-perform
    move 0 to cm-n.

*> Los codigos de mas de dos octetos no caben en la tabla.
poner-en-cmap.
    if cm-largo(1) > 2
        exit paragraph
    end-if
    if cm-i < 0 or cm-i > 65535 or cm-destino < 0 or cm-destino > 65535
        exit paragraph
    end-if
    if cm-es-unicode = 1
        move cm-destino to gid-de-cid(fu cm-i + 1)
    else
        compute cid-de-codigo(fu cm-i + 1) = cm-destino + 1
    end-if.

*> ====================================================== Enteros en bytes
leer-u8.
    if fp < 1 or fp > max-zona - 8
        move 1 to fp
    end-if
    move 0 to u8
    add doc-byte(fp) to u8
    add 1 to fp.

leer-u16.
    if fp < 1 or fp > max-zona - 8
        move 1 to fp
    end-if
    move doc(fp:1) to u16-alto
    move doc(fp + 1:1) to u16-bajo
    move 0 to u16
    add u16-par to u16
    add 2 to fp.

leer-s16.
    if fp < 1 or fp > max-zona - 8
        move 1 to fp
    end-if
    move doc(fp:1) to u16-alto
    move doc(fp + 1:1) to u16-bajo
    move 0 to s16
    add s16-par to s16
    add 2 to fp.

leer-u32.
    if fp < 1 or fp > max-zona - 8
        move 1 to fp
    end-if
    perform leer-u16
    move u16 to u32
    perform leer-u16
    compute u32 = u32 * 65536 + u16.

*> ============================================================= TrueType
*> Entra fu-ini. Localiza las tablas; si es OpenType con CFF, deja cff-ini.
abrir-truetype.
    move 0 to cff-ini cmap-pos post-pos post-leida
    move fu-ini(fu) to fuente-sfnt
    if doc(fuente-sfnt:4) = "ttcf"
        compute fp = fuente-sfnt + 12
        perform leer-u32
        compute fuente-sfnt = fu-ini(fu) + u32
    end-if
    move 1000 to fu-em(fu)
    compute fp = fuente-sfnt + 4
    perform leer-u16
    move u16 to tablas-n
    if tablas-n > 100
        move 100 to tablas-n
    end-if
    perform varying tabla-i from 0 by 1 until tabla-i >= tablas-n
        compute tabla-pos = fuente-sfnt + 12 + tabla-i * 16
        if tabla-pos + 16 > fu-fin(fu)
            exit perform
        end-if
        move doc(tabla-pos:4) to tabla-nombre
        compute fp = tabla-pos + 8
        perform leer-u32
        compute tabla-desplaz = fu-ini(fu) + u32
        perform leer-u32
        compute tabla-tope = tabla-desplaz + u32
        if tabla-desplaz < fu-fin(fu)
            move tabla-desplaz to fp
            evaluate tabla-nombre
                when "CFF "
                    move tabla-desplaz to cff-ini
                when "glyf"
                    move tabla-desplaz to fu-glyf(fu)
                    move 1 to fu-tipo(fu)
                when "loca"
                    move tabla-desplaz to fu-loca(fu)
                    compute loca-bytes = tabla-tope - tabla-desplaz
                when "hmtx"
                    move tabla-desplaz to fu-hmtx(fu)
                when "cmap"
                    move tabla-desplaz to cmap-pos
                when "post"
                    move tabla-desplaz to post-pos
                    move function min(tabla-tope fu-fin(fu)) to post-tope
                when "head"
                    add 18 to fp
                    perform leer-u16
                    move u16 to fu-em(fu)
                    add 30 to fp
                    perform leer-u16
                    move u16 to fu-loca-largo(fu)
                when "maxp"
                    add 4 to fp
                    perform leer-u16
                    move u16 to fu-glifos-n(fu)
                when "hhea"
                    add 34 to fp
                    perform leer-u16
                    move u16 to fu-hmtx-n(fu)
            end-evaluate
        end-if
    end-perform
*>  Si la cabecera no vale, el resto tampoco: mejor una fuente prestada.
    if fu-em(fu) < 16 or fu-em(fu) > 16384
        move 0 to fu-tipo(fu)
        exit paragraph
    end-if
    if fu-loca-largo(fu) > 1
        move 0 to fu-loca-largo(fu)
        if loca-bytes >= fu-glifos-n(fu) * 4
            move 1 to fu-loca-largo(fu)
        end-if
    end-if
    compute fm(fu 1) rounded = 1000000000 / fu-em(fu)
    move fm(fu 1) to fm(fu 4)
    if cmap-pos > 0
        perform elegir-cmaps
    end-if.

elegir-cmaps.
    compute fp = cmap-pos + 2
    perform leer-u16
    move u16 to tablas-n
    perform varying tabla-i from 0 by 1
            until tabla-i >= tablas-n or tabla-i > 40
        compute fp = cmap-pos + 4 + tabla-i * 8
        perform leer-u16
        move u16 to cmap-plataforma
        perform leer-u16
        move u16 to cmap-clave
        perform leer-u32
        compute cmap-sub = cmap-pos + u32
        if cmap-sub < fu-fin(fu)
            evaluate true
                when cmap-plataforma = 3 and cmap-clave = 0
                    move cmap-sub to fu-cmap-sim(fu)
                when cmap-plataforma = 3 and cmap-clave = 1
                when cmap-plataforma = 3 and cmap-clave = 10
                    move cmap-sub to fu-cmap-uni(fu)
                when cmap-plataforma = 0
                    if fu-cmap-uni(fu) = 0
                        move cmap-sub to fu-cmap-uni(fu)
                    end-if
                when cmap-plataforma = 1
                    move cmap-sub to fu-cmap-mac(fu)
            end-evaluate
        end-if
    end-perform.

*> cmap-codigo en la subtabla cmap-sub -> cmap-resultado (0 si no esta).
buscar-en-cmap.
    move 0 to cmap-resultado
    if cmap-sub = 0
        exit paragraph
    end-if
    move cmap-sub to fp
    perform leer-u16
    move u16 to cmap-formato
    evaluate cmap-formato
        when 0
            if cmap-codigo < 256
                compute fp = cmap-sub + 6 + cmap-codigo
                perform leer-u8
                move u8 to cmap-resultado
            end-if
        when 4
            perform buscar-en-cmap-4
        when 6
            compute fp = cmap-sub + 6
            perform leer-u16
            move u16 to cmap-desde
            perform leer-u16
            if cmap-codigo >= cmap-desde and cmap-codigo < cmap-desde + u16
                compute fp = cmap-sub + 10 + (cmap-codigo - cmap-desde) * 2
                perform leer-u16
                move u16 to cmap-resultado
            end-if
        when 12
            perform buscar-en-cmap-12
    end-evaluate.

*> Busqueda binaria del primer segmento que acaba en el codigo o despues.
buscar-en-cmap-4.
    compute fp = cmap-sub + 6
    perform leer-u16
    compute cmap-segmentos = u16 / 2
    move 0 to cmap-bajo
    move cmap-segmentos to cmap-alto
    perform until cmap-bajo >= cmap-alto
        set ahi-p to address of en-nada((cmap-bajo + cmap-alto) / 2 + 1)
        move ahi to cmap-i
        set ahi-p to address of en-nada(cmap-sub + 14 + cmap-i * 2 + 1)
        move ahi-64 to fp
        perform leer-u16
        if u16 < cmap-codigo
            move cmap-i to cmap-bajo
            add 1 to cmap-bajo
        else
            move cmap-i to cmap-alto
        end-if
    end-perform
    if cmap-bajo >= cmap-segmentos
        exit paragraph
    end-if
    compute fp = cmap-sub + 16 + (cmap-segmentos + cmap-bajo) * 2
    perform leer-u16
    move u16 to cmap-desde
    if cmap-codigo < cmap-desde
        exit paragraph
    end-if
    compute fp = cmap-sub + 16 + (cmap-segmentos * 2 + cmap-bajo) * 2
    perform leer-u16
    move u16 to cmap-delta
    set ahi-p to address of
        en-nada(cmap-sub + 16 + (cmap-segmentos * 3 + cmap-bajo) * 2 + 1)
    move ahi-64 to fp
    perform leer-u16
    if u16 = 0
        compute cmap-resultado =
            function mod(cmap-codigo + cmap-delta, 65536)
    else
        compute fp = fp - 2 + u16 + (cmap-codigo - cmap-desde) * 2
        if fp < fu-fin(fu)
            perform leer-u16
            if u16 not = 0
                compute cmap-resultado = function mod(u16 + cmap-delta, 65536)
            end-if
        end-if
    end-if.

buscar-en-cmap-12.
    compute fp = cmap-sub + 12
    perform leer-u32
    move 0 to cmap-bajo
    move u32 to cmap-alto
    perform until cmap-bajo >= cmap-alto
        compute cmap-i = (cmap-bajo + cmap-alto) / 2
        compute fp = cmap-sub + 20 + cmap-i * 12
        perform leer-u32
        if u32 < cmap-codigo
            compute cmap-bajo = cmap-i + 1
        else
            move cmap-i to cmap-alto
        end-if
    end-perform
    compute fp = cmap-sub + 16 + cmap-bajo * 12
    if fp + 12 > fu-fin(fu)
        exit paragraph
    end-if
    perform leer-u32
    if cmap-codigo >= u32
        compute cmap-desde = cmap-codigo - u32
        perform leer-u32
        if cmap-codigo <= u32
            perform leer-u32
            compute cmap-resultado = u32 + cmap-desde
        end-if
    end-if.

*> Ancho de gid en unidades de la fuente -> u16.
ancho-de-glifo-tt.
    move 0 to u16
    if fu-hmtx(fu) = 0 or fu-hmtx-n(fu) = 0
        exit paragraph
    end-if
    move gid to tt-valor
    if tt-valor >= fu-hmtx-n(fu)
        compute tt-valor = fu-hmtx-n(fu) - 1
    end-if
    compute fp = fu-hmtx(fu) + tt-valor * 4
    perform leer-u16.

*> ================================================================== CFF
*> Lee la cabecera del indice de ind-pos. ind-despues apunta detras.
abrir-indice.
    move ind-pos to fp
    perform leer-u16
    move u16 to ind-n
    if ind-n = 0
        compute ind-despues = ind-pos + 2
        exit paragraph
    end-if
    perform leer-u8
    move u8 to ind-ancho
    if ind-ancho > 4
        move 0 to ind-n
        compute ind-despues = ind-pos + 3
        exit paragraph
    end-if
    compute ind-datos = ind-pos + 2 + (ind-n + 1) * ind-ancho
    move ind-n to ind-elegido
    perform leer-desplazamiento
    compute ind-despues = ind-datos + u32.

leer-desplazamiento.
    compute fp = ind-pos + 3 + ind-elegido * ind-ancho
    move 0 to u32
    perform ind-ancho times
        perform leer-u8
        compute u32 = u32 * 256 + u8
    end-perform.

*> Elemento ind-elegido (desde 0) del indice abierto -> ele-ini, ele-fin.
elemento-de-indice.
    move 1 to ele-ini
    move 0 to ele-fin
    if ind-elegido < 0 or ind-elegido >= ind-n
        exit paragraph
    end-if
    perform leer-desplazamiento
    compute ele-ini = ind-datos + u32
    add 1 to ind-elegido
    perform leer-desplazamiento
    compute ele-fin = ind-datos + u32 - 1
    subtract 1 from ind-elegido
    if ele-fin > fu-fin(fu)
        move fu-fin(fu) to ele-fin
    end-if
    if ele-ini < 1
        move 1 to ele-ini
        move 0 to ele-fin
    end-if.

abrir-cff.
    move 0 to cff-charset cff-encoding cff-letras cff-fdarray cff-es-cid
    move 0 to cff-privado cff-privado-largo cff-hay-matriz fu-fdselect(fu)
    compute fp = cff-ini + 2
    perform leer-u8
    compute ind-pos = cff-ini + u8
    perform abrir-indice
    move ind-despues to ind-pos
    perform abrir-indice
    move 0 to ind-elegido
    perform elemento-de-indice
    move ind-despues to cff-cadenas
    perform leer-dic-cff
    move cff-cadenas to ind-pos
    perform abrir-indice
    move ind-despues to fu-globales(fu)
    if cff-letras = 0
        move "fuente CFF sin letras" to fallo-detalle
        perform avisar
        exit paragraph
    end-if
    compute fu-letras(fu) = cff-ini + cff-letras
    move fu-letras(fu) to ind-pos
    perform abrir-indice
    move ind-n to fu-glifos-n(fu)
    perform contar-letras-rotas
    if cff-rotas * 2 > ind-n
        move "fuente CFF estropeada" to fallo-detalle
        perform avisar
        exit paragraph
    end-if
    move 2 to fu-tipo(fu)
    move fd-n to fu-fd-ini(fu)
    if cff-hay-matriz = 1
        move cff-matriz to fu-matriz(fu)
    else
        initialize fu-matriz(fu)
        move 1000000 to fm(fu 1) fm(fu 4)
    end-if
    if cff-es-cid = 1 and cff-fdarray > 0
        perform leer-fdarray
    else
        perform apuntar-subrutinas
    end-if
    perform leer-charset
    if cff-charset > 2
        compute fu-charset(fu) = cff-ini + cff-charset
    end-if
    if cff-es-cid = 0
        perform leer-encoding-cff
    end-if.

*> Toda letra acaba en endchar, return o una llamada a subrutina. Si la
*> mayoria no lo hace, el programa esta danado y se usa otra fuente.
contar-letras-rotas.
    move 0 to cff-rotas
    perform varying ind-elegido from 0 by 1 until ind-elegido >= ind-n
        perform elemento-de-indice
        if ele-fin >= ele-ini
            evaluate doc-byte(ele-fin)
                when 10 when 11 when 14 when 29
                    continue
                when other
                    add 1 to cff-rotas
            end-evaluate
        end-if
    end-perform.

leer-fdarray.
    move cff-hay-matriz to tab-suma
    compute ind-pos = cff-ini + cff-fdarray
    perform abrir-indice
    move ind-n to fu-fd-n(fu)
    perform varying tab-j from 0 by 1 until tab-j >= fu-fd-n(fu)
        compute ind-pos = cff-ini + cff-fdarray
        perform abrir-indice
        move tab-j to ind-elegido
        perform elemento-de-indice
        move 0 to cff-privado cff-privado-largo cff-hay-matriz
        perform leer-dic-cff
        if cff-hay-matriz = 1 and tab-j = 0
            if tab-suma = 0
                move cff-matriz to fu-matriz(fu)
            else
                move fu-matriz(fu) to matriz-b
                move cff-matriz to matriz-a
                perform multiplicar-matrices
                move matriz-c to fu-matriz(fu)
            end-if
        end-if
        perform apuntar-subrutinas
    end-perform.

*> Subrutinas locales del diccionario privado, o cero.
apuntar-subrutinas.
    move 0 to cff-sub
    if cff-privado > 0 and cff-privado-largo > 0
        compute ele-ini = cff-ini + cff-privado
        compute ele-fin = ele-ini + cff-privado-largo - 1
        perform leer-dic-cff
    end-if
    if fd-n < 5000
        add 1 to fd-n
    end-if
    move 0 to fd-sub(fd-n)
    if cff-sub > 0
        compute fd-sub(fd-n) = cff-ini + cff-privado + cff-sub
    end-if.

*> Recorre un diccionario CFF y anota las claves que interesan.
leer-dic-cff.
    move ele-ini to fp
    move 0 to cff-n
    perform until fp > ele-fin
        perform leer-u8
        evaluate true
            when u8 < 22
                move u8 to cff-op
                if u8 = 12
                    perform leer-u8
                    compute cff-op = 100 + u8
                end-if
                perform clave-de-cff
                move 0 to cff-n
            when u8 = 30
                perform leer-real-cff
            when other
                perform leer-entero-cff
                if cff-n < 64
                    add 1 to cff-n
                    compute cff-num(cff-n) = tt-valor * 1000000000
                end-if
        end-evaluate
    end-perform.

*> u8 ya leido -> tt-valor.
leer-entero-cff.
    evaluate true
        when u8 = 28
            perform leer-s16
            move s16 to tt-valor
        when u8 = 29
            perform leer-u32
            if u32 > 2147483647
                subtract 4294967296 from u32
            end-if
            move u32 to tt-valor
        when u8 < 247
            compute tt-valor = u8 - 139
        when u8 < 251
            compute tt-valor = (u8 - 247) * 256 + 108
            perform leer-u8
            add u8 to tt-valor
        when other
            compute tt-valor = - (u8 - 251) * 256 - 108
            perform leer-u8
            subtract u8 from tt-valor
    end-evaluate.

leer-real-cff.
    move 0 to cff-mantisa cff-decimales cff-exponente cff-signo
    move 0 to cff-exp-signo cff-en-exponente cff-en-decimal cff-medio
    perform until cff-medio = 15 or fp > ele-fin
        perform leer-u8
        divide u8 by 16 giving cff-medio remainder tab-i
        perform cifra-real-cff
        if cff-medio not = 15
            move tab-i to cff-medio
            perform cifra-real-cff
        end-if
    end-perform
    if cff-exp-signo = 1
        compute cff-exponente = - cff-exponente
    end-if
    compute cff-exponente = cff-exponente - cff-decimales
    if cff-n < 64
        add 1 to cff-n
    end-if
    if cff-exponente > 9 or cff-exponente < -25
        move 0 to cff-num(cff-n)
    else
        compute cff-num(cff-n) rounded =
            cff-mantisa * 1000000000 * 10 ** cff-exponente
    end-if
    if cff-signo = 1
        compute cff-num(cff-n) = - cff-num(cff-n)
    end-if.

cifra-real-cff.
    evaluate true
        when cff-medio < 10
            if cff-en-exponente = 1
                compute cff-exponente = cff-exponente * 10 + cff-medio
            else
                if cff-mantisa < 10000000000000
                    compute cff-mantisa = cff-mantisa * 10 + cff-medio
                    add cff-en-decimal to cff-decimales
                end-if
            end-if
        when cff-medio = 10
            move 1 to cff-en-decimal
        when cff-medio = 11
            move 1 to cff-en-exponente
        when cff-medio = 12
            move 1 to cff-en-exponente cff-exp-signo
        when cff-medio = 14
            move 1 to cff-signo
    end-evaluate.

clave-de-cff.
    evaluate cff-op
        when 15 compute cff-charset = cff-num(1) / 1000000000
        when 16 compute cff-encoding = cff-num(1) / 1000000000
        when 17 compute cff-letras = cff-num(1) / 1000000000
        when 18
            compute cff-privado-largo = cff-num(1) / 1000000000
            compute cff-privado = cff-num(2) / 1000000000
        when 19 compute cff-sub = cff-num(1) / 1000000000
        when 107
            if cff-n = 6
                move cff-pila(1:48) to cff-matriz
                move 1 to cff-hay-matriz
            end-if
        when 130 move 1 to cff-es-cid
        when 136 compute cff-fdarray = cff-num(1) / 1000000000
        when 137 compute fu-fdselect(fu) = cff-ini + cff-num(1) / 1000000000
    end-evaluate.

*> Da nombre a cada letra, o une cada CID con su letra.
leer-charset.
    move fu-glifos-n(fu) to nombres-glifo-n
    if nombres-glifo-n > 10000
        move 10000 to nombres-glifo-n
    end-if
    move ".notdef" to nombre-glifo(1)
    if cff-es-cid = 1
        move 1 to gid-de-cid(fu 1)
    else
        if fu-compuesta(fu) = 1
            move 1 to fu-cid-directo(fu)
        end-if
    end-if
    if cff-charset < 3
        perform varying gid from 1 by 1 until gid >= fu-glifos-n(fu)
            move gid to cff-sid
            perform apuntar-letra-cff
        end-perform
        exit paragraph
    end-if
    compute fp = cff-ini + cff-charset
    perform leer-u8
    move u8 to cff-formato
    move 1 to gid
    perform until gid >= fu-glifos-n(fu) or fp > fu-fin(fu)
        perform leer-u16
        move u16 to cff-sid
        move 0 to cff-restan
        evaluate cff-formato
            when 1
                perform leer-u8
                move u8 to cff-restan
            when 2
                perform leer-u16
                move u16 to cff-restan
        end-evaluate
        move fp to ind-datos
        perform until cff-restan < 0 or gid >= fu-glifos-n(fu)
            perform apuntar-letra-cff
            add 1 to cff-sid
            add 1 to gid
            subtract 1 from cff-restan
        end-perform
        move ind-datos to fp
    end-perform.

apuntar-letra-cff.
    if cff-es-cid = 1
        if cff-sid < 65536
            compute gid-de-cid(fu cff-sid + 1) = gid + 1
        end-if
    else
        if gid < 10000
            perform cadena-de-cff
            move nombre to nombre-glifo(gid + 1)
        end-if
    end-if.

*> Texto del identificador cff-sid -> nombre.
cadena-de-cff.
    move spaces to nombre
    if cff-sid < 391
        move cff-nombre(cff-sid + 1) to nombre
        exit paragraph
    end-if
    move ind-datos to t1-destino
    move cff-cadenas to ind-pos
    perform abrir-indice
    compute ind-elegido = cff-sid - 391
    perform elemento-de-indice
    compute nombre-largo = ele-fin - ele-ini + 1
    if nombre-largo > 0
        if nombre-largo > 32
            move 32 to nombre-largo
        end-if
        move doc(ele-ini:nombre-largo) to nombre
    end-if
    move t1-destino to ind-datos.

leer-encoding-cff.
    if cff-encoding < 2
        perform varying tab-i from 1 by 1 until tab-i > 256
            move estandar-de(tab-i) to nombre-propio(tab-i)
        end-perform
        exit paragraph
    end-if
    compute fp = cff-ini + cff-encoding
    perform leer-u8
    move u8 to cff-formato
    perform leer-u8
    move u8 to cff-restan
    move 1 to gid
    perform cff-restan times
        perform leer-u8
        move u8 to codigo
        move 0 to tab-i
        if cff-formato = 1 or cff-formato = 129
            perform leer-u8
            move u8 to tab-i
        end-if
        perform until tab-i < 0 or codigo > 255 or gid >= nombres-glifo-n
            move nombre-glifo(gid + 1) to nombre-propio(codigo + 1)
            add 1 to gid
            add 1 to codigo
            subtract 1 from tab-i
        end-perform
    end-perform
    if cff-formato > 127
        perform leer-u8
        move u8 to cff-restan
        perform cff-restan times
            perform leer-u8
            move u8 to codigo
            perform leer-u16
            move u16 to cff-sid
            move fp to tabla-pos
            perform cadena-de-cff
            move tabla-pos to fp
            move nombre to nombre-propio(codigo + 1)
        end-perform
    end-if.

*> ================================================================ Type1
abrir-type1.
    if doc(fu-ini(fu):1) = x"80"
        perform quitar-segmentos-pfb
    end-if
    move fu-ini(fu) to busca
    perform until busca > fu-fin(fu) - 6
        if doc(busca:1) = "e"
            if doc(busca:5) = "eexec"
                exit perform
            end-if
        end-if
        add 1 to busca
    end-perform
    if busca > fu-fin(fu) - 6
        move "fuente Type1 sin parte cifrada" to fallo-detalle
        perform avisar
        exit paragraph
    end-if
    move busca to t1-hasta
    perform leer-cabecera-type1
    compute t1-desde = t1-hasta + 5
    perform until doc(t1-desde:1) > space
        add 1 to t1-desde
    end-perform
    if doc(t1-desde - 1:1) not = x"0A" and doc(t1-desde - 1:1) not = x"0D"
            and doc(t1-desde - 1:1) not = space
            and doc(t1-desde - 1:1) not = x"09"
        compute t1-desde = t1-hasta + 6
    end-if
    perform descifrar-type1
    perform leer-letras-type1.

quitar-segmentos-pfb.
    move fu-ini(fu) to fp
    move fu-fin(fu) to t1-hasta
    perform preparar-salida
    perform until fp > t1-hasta - 6
        if doc(fp:1) not = x"80" or doc(fp + 1:1) = x"03"
            exit perform
        end-if
        compute t1-saltar = doc-byte(fp + 2) + doc-byte(fp + 3) * 256
            + doc-byte(fp + 4) * 65536 + doc-byte(fp + 5) * 16777216
        add 6 to fp
        if t1-saltar <= 0 or fp + t1-saltar > t1-hasta + 1
            exit perform
        end-if
        move doc(fp:t1-saltar) to doc(salida-pos:t1-saltar)
        add t1-saltar to salida-pos
        add t1-saltar to fp
    end-perform
    perform cerrar-salida
    move datos-ini to fu-ini(fu)
    move datos-fin to fu-fin(fu).

*> Matriz y codificacion propia, que van en claro.
leer-cabecera-type1.
    move fu-ini(fu) to busca
    perform until busca >= t1-hasta
        if doc(busca:1) = "/"
            evaluate true
                when doc(busca:11) = "/FontMatrix"
                    compute lugar = busca + 11
                    perform matriz-type1
                when doc(busca:9) = "/Encoding"
                    compute lugar = busca + 9
                    perform codificacion-type1
            end-evaluate
        end-if
        add 1 to busca
    end-perform.

matriz-type1.
    perform leer-token
    perform varying tab-i from 1 by 1 until tab-i > 6
        perform leer-token
        if es-numero
            move tok-num to fm(fu tab-i)
        end-if
    end-perform
    if fm(fu 1) = 0
        move 1000000 to fm(fu 1) fm(fu 4)
    end-if.

codificacion-type1.
    perform leer-token
    if es-palabra and tok-texto = "StandardEncoding"
        perform varying tab-i from 1 by 1 until tab-i > 256
            move estandar-de(tab-i) to nombre-propio(tab-i)
        end-perform
        exit paragraph
    end-if
    perform until lugar >= t1-hasta
        perform leer-token
        if es-palabra and tok-texto = "def"
            exit perform
        end-if
        if es-palabra and tok-texto = "dup"
            perform leer-token
            if es-numero and tok-ent >= 0 and tok-ent < 256
                move tok-ent to codigo
                perform leer-token
                if es-nombre
                    move tok-texto to nombre-propio(codigo + 1)
                end-if
            end-if
        end-if
        if es-palabra and tok-texto = "readonly"
            exit perform
        end-if
    end-perform.

*> xor-de(a + 1, b + 1): COBOL no tiene XOR, asi que se tabula una vez.
preparar-xor.
    move 1 to xor-hecha
    perform varying tab-i from 0 by 1 until tab-i > 255
        perform varying tab-j from 0 by 1 until tab-j > 255
            move 0 to xor-valor
            perform varying indice from 1 by 1 until indice > 8
                if bandera-bit(tab-i + 1 indice)
                        not = bandera-bit(tab-j + 1 indice)
                    add pot-dos(indice) to xor-valor
                end-if
            end-perform
            move xor-valor to xor-de(tab-i + 1 tab-j + 1)
        end-perform
    end-perform.

*> Descifra la parte privada en una zona nueva: t1-desde..t1-hasta.
descifrar-type1.
    if xor-hecha = 0
        perform preparar-xor
    end-if
    move 0 to tab-suma
    perform varying tab-i from 0 by 1 until tab-i > 3
        move doc(t1-desde + tab-i:1) to hex-car
        if hex-de(hex-num + 1) < 16
            add 1 to tab-suma
        end-if
    end-perform
    if tab-suma = 4
        move t1-desde to datos-ini
        move fu-fin(fu) to datos-fin
        perform descodificar-hex
        move datos-ini to t1-desde
        move datos-fin to t1-hasta
    else
        move fu-fin(fu) to t1-hasta
    end-if
    perform preparar-salida
    move salida-ini to t1-destino
    move 55665 to t1-clave
    perform descifrar-tramo
    move t1-destino to salida-pos
    perform cerrar-salida
    compute t1-desde = datos-ini + 4
    move datos-fin to t1-hasta.

*> Cifrado de Adobe: claro = c xor (r / 256); r = (c + r) * 52845 + 22719.
descifrar-tramo.
    move t1-clave to t1-clave-par
    move t1-desde to fp
    perform until fp > t1-hasta
        move 1 to t1-cifrado
        add doc-byte(fp) to t1-cifrado
        move 1 to tab-i
        add t1-clave-alta to tab-i
        move xor-de(t1-cifrado tab-i) to doc-byte(t1-destino)
        move 0 to t1-clave
        add t1-clave-par to t1-clave
        add t1-cifrado to t1-clave
        set t1-clave-doble-p to address of
            en-nada((t1-clave - 1) * t1-factor + 22719 + 1)
        move t1-clave-baja to t1-clave-par
        add 1 to fp
        add 1 to t1-destino
    end-perform.

*> Recorre /Subrs y /CharStrings y descifra cada letra en su sitio.
leer-letras-type1.
    move 4 to t1-saltar
    move 3 to fu-tipo(fu)
    move t1-n to fu-t1-sub(fu)
    move 0 to fu-t1-sub-n(fu) nombres-glifo-n
    move t1-desde to busca
    move zona-fin to lim
    perform until busca > t1-hasta - 12
        if doc(busca:1) = "/"
            evaluate true
                when doc(busca:6) = "/lenIV"
                    compute lugar = busca + 6
                    perform leer-token
                    move tok-ent to t1-saltar
                when doc(busca:6) = "/Subrs"
                    compute lugar = busca + 6
                    perform leer-subrutinas-type1
                    compute busca = lugar - 1
                when doc(busca:12) = "/CharStrings"
                    compute lugar = busca + 12
                    perform leer-tabla-letras-type1
                    exit perform
            end-evaluate
        end-if
        add 1 to busca
    end-perform
    move nombres-glifo-n to fu-glifos-n(fu).

leer-subrutinas-type1.
    perform leer-token
*>  Si hay dos tablas, la segunda es para otra resolucion: vale la primera.
    if fu-t1-sub-n(fu) > 0
        exit paragraph
    end-if
    move tok-ent to fu-t1-sub-n(fu)
    if fu-t1-sub-n(fu) < 0 or t1-n + fu-t1-sub-n(fu) > 140000
        move 0 to fu-t1-sub-n(fu)
        exit paragraph
    end-if
    perform varying tab-i from 1 by 1 until tab-i > fu-t1-sub-n(fu)
        move 0 to t1-largo(t1-n + tab-i)
    end-perform
    add fu-t1-sub-n(fu) to t1-n
    perform leer-token
    perform forever
        move lugar to pos-guardada
        perform leer-token
        if not es-palabra or tok-texto not = "dup"
            move pos-guardada to lugar
            exit perform
        end-if
        perform leer-token
        move tok-ent to t1-indice
        perform leer-token
        move tok-ent to u32
        perform leer-token
        add 1 to lugar
        if t1-indice >= 0 and t1-indice < fu-t1-sub-n(fu)
                and lugar + u32 <= t1-hasta + 1
            compute t1-indice = fu-t1-sub(fu) + t1-indice + 1
            perform apuntar-letra-type1
        end-if
        add u32 to lugar
        perform leer-token
        if tok-texto = "noaccess"
            perform leer-token
        end-if
    end-perform.

leer-tabla-letras-type1.
    move t1-n to fu-t1-letras(fu)
    perform forever
        perform leer-token
        evaluate true
            when es-fin
                exit perform
            when es-palabra and tok-texto = "end"
                exit perform
            when es-nombre and nombres-glifo-n < 10000 and t1-n < 149990
                move tok-texto to nombre
                perform leer-token
                move tok-ent to u32
                perform leer-token
                add 1 to lugar
                if lugar + u32 > t1-hasta + 1
                    exit perform
                end-if
                add 1 to nombres-glifo-n
                move nombre to nombre-glifo(nombres-glifo-n)
                add 1 to t1-n
                move t1-n to t1-indice
                move nombre to t1-nombre(t1-n)
                perform apuntar-letra-type1
                add u32 to lugar
        end-evaluate
    end-perform.

*> Letra de u32 bytes en lugar -> entrada t1-indice, ya descifrada.
apuntar-letra-type1.
    move lugar to t1-ini(t1-indice)
    move u32 to t1-largo(t1-indice)
    if t1-saltar < 0 or u32 < t1-saltar
        exit paragraph
    end-if
    move t1-desde to leido
    move t1-hasta to escrito
    move lugar to t1-desde t1-destino
    compute t1-hasta = lugar + u32 - 1
    move 4330 to t1-clave
    perform descifrar-tramo
    move leido to t1-desde
    move escrito to t1-hasta
    add t1-saltar to t1-ini(t1-indice)
    subtract t1-saltar from t1-largo(t1-indice).

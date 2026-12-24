*> =============================================================== Streams
*> Entra stream-dic. Salen datos-ini y datos-fin con los filtros deshechos.
*> Si el ultimo filtro es de imagen, queda su nombre en filtro-imagen.
cargar-stream.
    move spaces to filtro-imagen
    move 1 to datos-ini
    move 0 to datos-fin
    move stream-dic to dic-pos
    if stream-dic = linea-dic
        move linea-ini to datos-ini
        move linea-fin to datos-fin
        perform leer-filtros
        move stream-dic to dic-pos
        perform varying filtro-i from 1 by 1 until filtro-i > num-filtros
            perform deshacer-filtro
        end-perform
        move stream-dic to dic-pos
        exit paragraph
    end-if
    move "F" to clave
    perform buscar-clave
    if val-pos not = 0
        move "stream en un fichero externo" to fallo-detalle
        perform fallo-no-admitido
        exit paragraph
    end-if
    move 0 to stream-largo
    move "Length" to clave
    perform buscar-valor
    if val-pos not = 0
        move val-pos to lugar
        perform leer-token
        if es-numero and tok-ent > 0
            move tok-ent to stream-largo
        end-if
    end-if
    move stream-dic to lugar
    perform saltar-valor
    perform leer-token
    if not es-palabra or tok-texto(1:6) not = "stream"
        move "se esperaba un stream" to fallo-detalle
        perform fallo-no-valido
        exit paragraph
    end-if
    compute lugar = tok-ini + 6
    if doc(lugar:1) = x"0D"
        add 1 to lugar
    end-if
    if doc(lugar:1) = x"0A"
        add 1 to lugar
    end-if
    move lugar to datos-ini
    perform fijar-final-stream
    perform leer-filtros
    if cifrado = 1 and stream-dic <= doc-largo
        perform descifrar-stream
    end-if
    move stream-dic to dic-pos
    perform varying filtro-i from 1 by 1 until filtro-i > num-filtros
        perform deshacer-filtro
    end-perform
    move stream-dic to dic-pos.

*> Si /Length no lleva a endstream, se busca la palabra.
fijar-final-stream.
    compute datos-fin = datos-ini + stream-largo - 1
    if datos-fin < doc-largo
        compute lugar = datos-fin + 1
        perform saltar-blancos
        if doc(lugar:9) = "endstream"
            exit paragraph
        end-if
    end-if
    move datos-ini to lugar
    perform until lugar > doc-largo
        if doc(lugar:1) = "e"
            if doc(lugar:9) = "endstream" or doc(lugar:6) = "endobj"
                exit perform
            end-if
        end-if
        add 1 to lugar
    end-perform
    compute datos-fin = lugar - 1
    if datos-fin >= datos-ini and doc(datos-fin:1) = x"0A"
        subtract 1 from datos-fin
    end-if
    if datos-fin >= datos-ini and doc(datos-fin:1) = x"0D"
        subtract 1 from datos-fin
    end-if.

leer-filtros.
    move 0 to num-filtros
    move "Filter" to clave
    perform buscar-valor
    if val-pos = 0
        exit paragraph
    end-if
    move val-pos to lugar
    perform leer-token
    if es-nombre
        move 1 to num-filtros
        move tok-texto to filtro(1)
        exit paragraph
    end-if
    if not es-lista-abre
        exit paragraph
    end-if
    perform forever
        move lugar to val-pos
        perform leer-token
        if es-lista-cierra or es-fin or num-filtros = 8
            exit perform
        end-if
        if es-numero
            move val-pos to lugar
            perform saltar-valor
            move lugar to filtro-lugar
            perform resolver
            move val-pos to lugar
            perform leer-token
            move filtro-lugar to lugar
        end-if
        add 1 to num-filtros
        move tok-texto to filtro(num-filtros)
    end-perform.

deshacer-filtro.
    if filtro-imagen not = spaces
        exit paragraph
    end-if
    evaluate filtro(filtro-i)
        when "FlateDecode"
        when "Fl"
            perform leer-parametros
            perform descomprimir
            perform deshacer-predictor
        when "LZWDecode"
        when "LZW"
            perform leer-parametros
            perform descomprimir-lzw
            perform deshacer-predictor
        when "ASCII85Decode"
        when "A85"
            perform descodificar-85
        when "ASCIIHexDecode"
        when "AHx"
            perform descodificar-hex
        when "RunLengthDecode"
        when "RL"
            perform descodificar-tiradas
        when "DCTDecode"
        when "DCT"
            move "DCT" to filtro-imagen
        when "JPXDecode"
            move "JPX" to filtro-imagen
        when "CCITTFaxDecode"
        when "CCF"
            perform leer-parametros
            perform descodificar-fax
        when "JBIG2Decode"
            perform leer-parametros
            perform descodificar-jbig2
        when "Crypt"
            continue
        when other
            move filtro(filtro-i) to filtro-imagen tok-texto
            move function length(function trim(tok-texto)) to tok-largo
            perform limpiar-token
            move spaces to fallo-detalle
            string "filtro no admitido: /" function trim(tok-texto)
                delimited by size into fallo-detalle
            perform fallo-no-admitido
    end-evaluate.

*> Busca los parametros que corresponden al filtro filtro-i.
leer-parametros.
    move 1 to predictor colores columnas lzw-adelanto
    move 8 to bits-componente
    move stream-dic to dic-pos
    move "DecodeParms" to clave
    perform buscar-valor
    if val-pos = 0
        move "DP" to clave
        perform buscar-valor
    end-if
    if val-pos = 0
        exit paragraph
    end-if
    move val-pos to lugar
    perform leer-token
    if es-lista-abre
        perform varying campo from 1 by 1 until campo >= filtro-i
            perform saltar-valor
        end-perform
        move lugar to val-pos
        perform resolver
        move val-pos to lugar
        perform leer-token
    end-if
    if not es-dic-abre
        exit paragraph
    end-if
    move val-pos to dic-pos
    move "Predictor" to clave
    move 1000000000 to tok-num
    perform buscar-numero
    move tok-ent to predictor
    move "Colors" to clave
    move 1000000000 to tok-num
    perform buscar-numero
    move tok-ent to colores
    move "BitsPerComponent" to clave
    move 8000000000 to tok-num
    perform buscar-numero
    move tok-ent to bits-componente
    move "Columns" to clave
    move 1000000000 to tok-num
    perform buscar-numero
    move tok-ent to columnas
    move "EarlyChange" to clave
    move 1000000000 to tok-num
    perform buscar-numero
    move tok-ent to lzw-adelanto.

*> Un byte cero, que es espacio en PDF, separa cada stream del anterior.
preparar-salida.
    move x"00" to doc(zona-fin + 1:1)
    compute salida-ini = zona-fin + 2
    move salida-ini to salida-pos
    compute salida-max = function min(max-zona salida-ini + max-inflado)
        - 1024.

cerrar-salida.
    compute zona-fin = salida-pos - 1
    move salida-ini to datos-ini
    move zona-fin to datos-fin lim
    if salida-pos >= salida-max
        move "demasiados datos descomprimidos" to fallo-detalle
        perform fallo-no-admitido
    end-if.

*> Los datos de fax quedan como una imagen de un bit sin comprimir.
descodificar-fax.
    move columnas to fx-columnas
    move 0 to fx-filas fx-k fx-negro-uno fx-alinear
    if dic-pos not = stream-dic
        move "K" to clave
        move 0 to tok-num
        perform buscar-numero
        move tok-ent to fx-k
        move "Columns" to clave
        move 1728000000000 to tok-num
        perform buscar-numero
        move tok-ent to fx-columnas
        move "Rows" to clave
        move 0 to tok-num
        perform buscar-numero
        move tok-ent to fx-filas
        move "BlackIs1" to clave
        perform buscar-logico
        move logico to fx-negro-uno
        move "EncodedByteAlign" to clave
        perform buscar-logico
        move logico to fx-alinear
    else
        move 1728 to fx-columnas
    end-if
    move stream-dic to dic-pos
    move "Height" to clave
    move 0 to tok-num
    perform buscar-numero
    if tok-ent = 0
        move "H" to clave
        move 0 to tok-num
        perform buscar-numero
    end-if
    if tok-ent > 0
        move tok-ent to fx-filas
    end-if
    if fx-filas < 1 or fx-filas > 65000
        move 65000 to fx-filas
    end-if
    if fx-columnas < 1 or fx-columnas > 65000
        move "medidas de fax no admitidas" to fallo-detalle
        perform fallo-no-admitido
        exit paragraph
    end-if
    perform preparar-salida
    compute salida-pos = salida-ini
        + function integer((fx-columnas + 7) / 8) * fx-filas
    if salida-pos < salida-max
        move datos-ini to fx-ini
        move datos-fin to fx-fin
        move salida-ini to fx-sal
        call "fax" using zona fax-datos
        if fx-filas-hechas < fx-filas
            move "faltan filas en una imagen de fax" to fallo-detalle
            perform avisar
        end-if
    else
        move salida-max to salida-pos
    end-if
    perform cerrar-salida.

*> Igual que el fax: sale una imagen de un bit sin comprimir.
descodificar-jbig2.
    if en-comunes = 1
        move "segmentos comunes JBIG2 no admitidos" to fallo-detalle
        perform fallo-no-admitido
        move 0 to datos-fin
        exit paragraph
    end-if
    move 0 to jbg-comun-ini jbg-comun-fin
    if dic-pos not = stream-dic
        move "JBIG2Globals" to clave
        perform buscar-valor
        if val-pos not = 0 and val-pos not = pos-nula
            perform cargar-comunes-jbig2
        end-if
    end-if
    move stream-dic to dic-pos
    move "Width" to clave
    move 0 to tok-num
    perform buscar-numero
    move tok-ent to jbg-w
    move "Height" to clave
    move 0 to tok-num
    perform buscar-numero
    move tok-ent to jbg-h
    if jbg-w < 1 or jbg-h < 1 or jbg-w > 65000 or jbg-h > 65000
        move "medidas JBIG2 no admitidas" to fallo-detalle
        perform fallo-no-admitido
        exit paragraph
    end-if
    perform preparar-salida
    compute salida-pos = salida-ini
        + function integer((jbg-w + 7) / 8) * jbg-h
    if salida-pos < salida-max
        move datos-ini to jbg-ini
        move datos-fin to jbg-fin
        move salida-ini to jbg-sal
        compute jbg-tope = max-reserva - 1024
        move high-values to doc(salida-ini:salida-pos - salida-ini)
        call "jbig2" using zona jbig2-datos
        if jbg-detalle not = spaces
            move jbg-detalle to fallo-detalle
            perform avisar
        end-if
    else
        move salida-max to salida-pos
    end-if
    perform cerrar-salida.

*> Los segmentos comunes son otro stream, que se carga a mitad de este.
cargar-comunes-jbig2.
    move stream-dic to ot-dic
    move datos-ini to ot-ini
    move datos-fin to ot-fin
    move filtro-i to ot-filtro-i
    move num-filtros to ot-num-filtros
    move filtros to ot-filtros
    move val-pos to stream-dic
    move 1 to en-comunes
    perform cargar-stream
    move 0 to en-comunes
    move datos-ini to jbg-comun-ini
    move datos-fin to jbg-comun-fin
    move ot-dic to stream-dic
    move ot-ini to datos-ini
    move ot-fin to datos-fin
    move ot-filtro-i to filtro-i
    move ot-num-filtros to num-filtros
    move ot-filtros to filtros
    move spaces to filtro-imagen.

*> logico = 1 si la clave vale true en el diccionario dic-pos.
buscar-logico.
    move 0 to logico
    perform buscar-valor
    if val-pos not = 0
        move val-pos to lugar
        perform leer-token
        if es-palabra and tok-texto = "true"
            move 1 to logico
        end-if
    end-if.

*> De un stream danado se aprovecha lo que se haya podido leer.
descomprimir.
    perform preparar-salida
    call "inflar" using zona datos-ini datos-fin salida-ini salida-max
        zona-fin estado
    compute salida-pos = zona-fin + 1
    evaluate estado
        when 0
            continue
        when 2
            move "datos Flate cortados" to fallo-detalle
            perform fallo-no-valido
        when 3
            move salida-max to salida-pos
        when other
            move "datos Flate danados" to fallo-detalle
            perform fallo-no-valido
    end-evaluate
    perform cerrar-salida.

*> Cada codigo nuevo es el anterior mas un byte: basta con guardar donde
*> empieza y cuanto mide su texto dentro de la propia salida.
descomprimir-lzw.
    perform preparar-salida
    move datos-ini to leido
    move 9 to lzw-ancho
    move 258 to lzw-libre
    move 0 to lzw-previo-largo lzw-bits lzw-cuantos
    perform forever
        perform until lzw-cuantos >= lzw-ancho or leido > datos-fin
            compute lzw-bits = lzw-bits * 256 + doc-byte(leido)
            add 8 to lzw-cuantos
            add 1 to leido
        end-perform
        if lzw-cuantos < lzw-ancho
            exit perform
        end-if
        subtract lzw-ancho from lzw-cuantos
        divide lzw-bits by pot-dos(lzw-cuantos + 1) giving lzw-codigo
            remainder lzw-bits
        if lzw-codigo = 257 or salida-pos > salida-max - 5000
            exit perform
        end-if
        if lzw-codigo = 256
            move 9 to lzw-ancho
            move 258 to lzw-libre
            move 0 to lzw-previo-largo
        else
            perform poner-codigo-lzw
        end-if
    end-perform
    perform cerrar-salida.

poner-codigo-lzw.
    move salida-pos to lzw-nuevo
    if lzw-codigo < 256
        move lzw-codigo to doc-byte(salida-pos)
        add 1 to salida-pos
        move 1 to lzw-largo-nuevo
    else
        if lzw-codigo > lzw-libre
                or (lzw-codigo = lzw-libre and lzw-previo-largo = 0)
            exit paragraph
        end-if
        if lzw-codigo = lzw-libre
            move lzw-previo to vecino
            move lzw-previo-largo to lzw-largo-nuevo
            add 1 to lzw-largo-nuevo
        else
            move lzw-inicio(lzw-codigo) to vecino
            move lzw-largo(lzw-codigo) to lzw-largo-nuevo
        end-if
        perform lzw-largo-nuevo times
            move doc-byte(vecino) to doc-byte(salida-pos)
            add 1 to vecino
            add 1 to salida-pos
        end-perform
    end-if
    if lzw-previo-largo > 0 and lzw-libre < 4096
        move lzw-previo to lzw-inicio(lzw-libre)
        compute lzw-largo(lzw-libre) = lzw-previo-largo + 1
        add 1 to lzw-libre
    end-if
    move lzw-nuevo to lzw-previo
    move lzw-largo-nuevo to lzw-previo-largo
    move lzw-libre to campo
    add lzw-adelanto to campo
    evaluate true
        when campo >= 2048 move 12 to lzw-ancho
        when campo >= 1024 move 11 to lzw-ancho
        when campo >= 512  move 10 to lzw-ancho
        when other         move 9 to lzw-ancho
    end-evaluate.

descodificar-85.
    perform preparar-salida
    move datos-ini to leido
    move 0 to grupo-valor grupo-n
    perform until leido > datos-fin
        move doc(leido:1) to car
        add 1 to leido
        evaluate true
            when car >= "!" and car <= "u"
                compute grupo-valor = grupo-valor * 85 + car-num - 33
                add 1 to grupo-n
                if grupo-n = 5
                    perform poner-grupo-85
                end-if
            when car = "z" and grupo-n = 0
                move 5 to grupo-n
                perform poner-grupo-85
            when car = "~"
                exit perform
        end-evaluate
    end-perform
    if grupo-n > 1
        move grupo-n to campo
        perform until campo = 5
            compute grupo-valor = grupo-valor * 85 + 84
            add 1 to campo
        end-perform
        perform poner-grupo-85
    end-if
    perform cerrar-salida.

poner-grupo-85.
    move grupo-byte(4) to doc(salida-pos:1)
    move grupo-byte(3) to doc(salida-pos + 1:1)
    move grupo-byte(2) to doc(salida-pos + 2:1)
    move grupo-byte(1) to doc(salida-pos + 3:1)
    add grupo-n to salida-pos
    subtract 1 from salida-pos
    move 0 to grupo-valor grupo-n.

descodificar-hex.
    move datos-ini to lugar
    subtract 1 from lugar
    perform preparar-salida
    move 0 to grupo-n
    move datos-ini to leido
    perform until leido > datos-fin
        move doc(leido:1) to hex-car
        add 1 to leido
        if hex-car = ">"
            exit perform
        end-if
        move hex-de(hex-num + 1) to hex-bajo
        if hex-bajo < 16
            if grupo-n = 0
                move hex-bajo to hex-alto
                move 1 to grupo-n
            else
                compute hex-valor = hex-alto * 16 + hex-bajo
                move hex-octeto to doc(salida-pos:1)
                add 1 to salida-pos
                move 0 to grupo-n
            end-if
        end-if
    end-perform
    if grupo-n = 1
        compute hex-valor = hex-alto * 16
        move hex-octeto to doc(salida-pos:1)
        add 1 to salida-pos
    end-if
    perform cerrar-salida.

descodificar-tiradas.
    perform preparar-salida
    move datos-ini to leido
    perform until leido > datos-fin or salida-pos > salida-max - 200
        move doc-byte(leido) to campo
        add 1 to leido
        evaluate true
            when campo = 128
                exit perform
            when campo < 128
                add 1 to campo
                move doc(leido:campo) to doc(salida-pos:campo)
                add campo to leido
                add campo to salida-pos
            when other
                compute campo = 257 - campo
                move doc(leido:1) to car
                inspect doc(salida-pos:campo)
                    replacing characters by car
                add 1 to leido
                add campo to salida-pos
        end-evaluate
    end-perform
    perform cerrar-salida.

*> ------------------------------------------------------------ Predictores
deshacer-predictor.
    if predictor < 2
        exit paragraph
    end-if
    if colores < 1 or colores > 32 or columnas < 1 or columnas > 1000000
            or bits-componente < 1 or bits-componente > 16
        move "/DecodeParms incorrecto" to fallo-detalle
        perform fallo-no-valido
        exit paragraph
    end-if
    compute punto-octetos = (colores * bits-componente + 7) / 8
    compute linea-octetos = (colores * bits-componente * columnas + 7) / 8
    if predictor >= 10
        perform deshacer-png
    else
        evaluate bits-componente
            when 8     perform deshacer-tiff
            when 16    perform deshacer-tiff-doble
            when 1
            when 2
            when 4     perform deshacer-tiff-corto
            when other
                move "bits de predictor no admitidos" to fallo-detalle
                perform fallo-no-admitido
        end-evaluate
    end-if.

*> Se deshace sobre el mismo sitio: la salida es mas corta que la entrada.
*> pos-izq, pos-arr y pos-esq apuntan a los tres vecinos ya calculados.
deshacer-png.
    move datos-ini to leido escrito
    move 1 to linea-primera
    perform until leido > datos-fin
        move doc-byte(leido) to linea-filtro
        add 1 to leido
        move escrito to pos-izq pos-arr pos-esq
        subtract punto-octetos from pos-izq
        subtract linea-octetos from pos-arr
        subtract linea-octetos from pos-esq
        subtract punto-octetos from pos-esq
        if linea-primera = 1
            evaluate linea-filtro
                when 2 move 0 to linea-filtro
                when 4 move 1 to linea-filtro
            end-evaluate
        end-if
        perform varying indice from 1 by 1
                until indice > linea-octetos or leido > datos-fin
            move 0 to suma-byte
            add doc-byte(leido) to suma-byte
            if linea-filtro not = 0
                perform sumar-vecinos
            end-if
            move suma-octeto to doc-byte(escrito)
            add 1 to leido
            add 1 to escrito
            add 1 to pos-izq
            add 1 to pos-arr
            add 1 to pos-esq
        end-perform
        move 0 to linea-primera
    end-perform
    compute datos-fin = escrito - 1
    move datos-fin to zona-fin lim.

*> La suma se recorta a un byte al guardar solo suma-octeto.
sumar-vecinos.
    evaluate true
        when linea-filtro = 2
            add doc-byte(pos-arr) to suma-byte
        when linea-filtro = 1
            if indice > punto-octetos
                add doc-byte(pos-izq) to suma-byte
            end-if
        when linea-filtro = 4
            perform sumar-paeth
        when linea-filtro = 3
            move 0 to vecino-izq
            if indice > punto-octetos
                add doc-byte(pos-izq) to vecino-izq
            end-if
            if linea-primera = 0
                add doc-byte(pos-arr) to vecino-izq
            end-if
            add mitad-de(vecino-izq + 1) to suma-byte
    end-evaluate.

sumar-paeth.
    if indice <= punto-octetos
        add doc-byte(pos-arr) to suma-byte
        exit paragraph
    end-if
    move 0 to vecino-izq vecino-arr vecino-esq
    add doc-byte(pos-izq) to vecino-izq
    add doc-byte(pos-arr) to vecino-arr
    add doc-byte(pos-esq) to vecino-esq
    move vecino-arr to dist-izq
    subtract vecino-esq from dist-izq
    move vecino-izq to dist-arr
    subtract vecino-esq from dist-arr
    move dist-izq to dist-esq
    add dist-arr to dist-esq
    if dist-izq < 0
        move dist-izq to num-doble
        subtract num-doble from dist-izq
        subtract num-doble from dist-izq
    end-if
    if dist-arr < 0
        move dist-arr to num-doble
        subtract num-doble from dist-arr
        subtract num-doble from dist-arr
    end-if
    if dist-esq < 0
        move dist-esq to num-doble
        subtract num-doble from dist-esq
        subtract num-doble from dist-esq
    end-if
    evaluate true
        when dist-izq <= dist-arr and dist-izq <= dist-esq
            add vecino-izq to suma-byte
        when dist-arr <= dist-esq
            add vecino-arr to suma-byte
        when other
            add vecino-esq to suma-byte
    end-evaluate.

*> Dos octetos por componente, el alto primero.
deshacer-tiff-doble.
    move datos-ini to escrito
    perform until escrito + linea-octetos - 1 > datos-fin
        move escrito to tif-izq tif-dentro
        add punto-octetos to tif-dentro
        add linea-octetos to escrito
        perform until tif-dentro >= escrito
            set ahi-p to address of en-nada((doc-byte(tif-dentro)
                + doc-byte(tif-izq)) * 256 + doc-byte(tif-dentro + 1)
                + doc-byte(tif-izq + 1) + 1)
            divide ahi by 256 giving tab-suma remainder tab-j
            move tab-j to doc-byte(tif-dentro + 1)
            divide tab-suma by 256 giving tab-suma remainder tab-j
            move tab-j to doc-byte(tif-dentro)
            add 2 to tif-dentro
            add 2 to tif-izq
        end-perform
    end-perform.

*> Varios componentes por octeto, de 1, 2 o 4 bits.
deshacer-tiff-corto.
    move datos-ini to escrito
    compute tif-base = 2 ** bits-componente
    perform until escrito > datos-fin
        move low-values to tif-previos
        move 1 to tab-i
        perform varying indice from 1 by 1
                until indice > linea-octetos or escrito > datos-fin
            move doc-byte(escrito) to tab-suma
            move 256 to tif-peso
            move 0 to tif-sale
            perform until tif-peso = 1
                divide tif-base into tif-peso
                divide tab-suma by tif-peso giving tab-j remainder tab-suma
                add tif-previo(tab-i) to tab-j
                if tab-j >= tif-base
                    subtract tif-base from tab-j
                end-if
                move tab-j to tif-previo(tab-i)
                compute tif-sale = tif-sale + tab-j * tif-peso
                add 1 to tab-i
                if tab-i > colores
                    move 1 to tab-i
                end-if
            end-perform
            move tif-sale to doc-byte(escrito)
            add 1 to escrito
        end-perform
    end-perform.

deshacer-tiff.
    move datos-ini to escrito
    perform until escrito > datos-fin
        move escrito to pos-izq
        subtract punto-octetos from pos-izq
        perform varying indice from 1 by 1
                until indice > linea-octetos or escrito > datos-fin
            if indice > punto-octetos
                move 0 to suma-byte
                add doc-byte(escrito) to suma-byte
                add doc-byte(pos-izq) to suma-byte
                move suma-octeto to doc-byte(escrito)
            end-if
            add 1 to escrito
            add 1 to pos-izq
        end-perform
    end-perform.

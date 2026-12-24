*> =============================================================== Streams
*> Entra stream-dic. Salen datos-ini y datos-fin con los filtros deshechos.
*> Si el ultimo filtro es de imagen, queda su nombre en filtro-imagen.
cargar-stream.
    move spaces to filtro-imagen
    move 1 to datos-ini
    move 0 to datos-fin
    move 0 to stream-lejano ima-gigante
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
    if gi-pide = 1
        perform mirar-gigante
        if ima-gigante = 1
            move stream-dic to dic-pos
            exit paragraph
        end-if
    end-if
    if stream-lejano = 1
        move "stream demasiado grande" to fallo-detalle
        perform fallo-no-admitido
        move 0 to datos-fin
        exit paragraph
    end-if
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
    if hueco-largo > 0 and datos-ini <= hueco-ini and datos-fin > hueco-ini
        move datos-fin to en-fichero
        perform situar-en-doc
        if en-doc > 0 and en-doc <= doc-largo
            move en-doc to lugar
            perform saltar-blancos
            if doc(lugar:9) = "endstream"
                move 1 to stream-lejano
                exit paragraph
            end-if
        end-if
    end-if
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
    if pl-permitido = 1 and datos-fin - datos-ini > pl-minimo
        perform descomprimir-a-la-vez
        if pl-hecho = 1
            move 1 to pl-usado
            perform cerrar-salida
            exit paragraph
        end-if
    end-if
    move 0 to modo-inflar
    call "inflar" using zona zona datos-ini datos-fin salida-ini salida-max
        zona-fin estado modo-inflar salida-max cero-largo
        pl-corte-inflar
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
deshacer-png.
    move datos-ini to leido escrito
    move 0 to fa-fila
    compute paeth-lento = datos-fin - datos-ini
    if paeth-lento > 100000
        move 0 to paeth-lento
    end-if
    perform until leido > datos-fin
        move doc-byte(leido) to linea-filtro
        add 1 to leido
        move leido to fe-pos
        move escrito to fs-pos
        move linea-octetos to fila-largo
        if leido + fila-largo - 1 > datos-fin
            compute fila-largo = datos-fin - leido + 1
        end-if
        perform deshacer-fila-png
        move escrito to fa-fila
        add fila-largo to leido
        add fila-largo to escrito
    end-perform
    compute datos-fin = escrito - 1
    move datos-fin to zona-fin lim.

*> Deshace fila-largo octetos con linea-filtro, de fe-pos a fs-pos, que puede ser
*> el mismo sitio. fa-fila es la fila anterior, o 0 si no la hay. Los primeros
*> punto-octetos no tienen vecino a la izquierda.
deshacer-fila-png.
    if linea-filtro > 4
        move 0 to linea-filtro
    end-if
    if fa-fila = 0
        evaluate linea-filtro
            when 2 move 0 to linea-filtro
            when 3 move 5 to linea-filtro
            when 4 move 1 to linea-filtro
        end-evaluate
    end-if
    move fs-pos to fi-pos
    move fa-fila to fa-pos fq-pos
    move punto-octetos to fila-cabeza
    if fila-cabeza > fila-largo
        move fila-largo to fila-cabeza
    end-if
    if linea-filtro = 0
        move 0 to fila-cabeza
        if fe-pos = fs-pos
            exit paragraph
        end-if
    end-if
    perform fila-cabeza times
        move 0 to suma-byte
        add doc-byte(fe-pos) to suma-byte
        evaluate linea-filtro
            when 2
            when 4
                add doc-byte(fa-pos) to suma-byte
            when 3
                add mitad-de(doc-byte(fa-pos) + 1) to suma-byte
        end-evaluate
        move suma-octeto to doc-byte(fs-pos)
        add 1 to fe-pos
        add 1 to fs-pos
        add 1 to fa-pos
    end-perform
    compute grupos-de-ocho = (fila-largo - fila-cabeza) / 8
    compute sueltos = fila-largo - fila-cabeza - grupos-de-ocho * 8
    evaluate linea-filtro
        when 0 perform copiar-fila
        when 1 perform sumar-izquierda
        when 2 perform sumar-arriba
        when 3 perform sumar-media
        when 5 perform sumar-media-primera
        when 4
            if paeth-lento > 0
                compute sueltos = fila-largo - fila-cabeza
                perform sumar-paeth sueltos times
            else
                if paeth-hecha = 0
                    perform preparar-paeth
                end-if
                perform sumar-mas-parecido
            end-if
    end-evaluate.

copiar-fila.
    perform grupos-de-ocho times
        set address of fe-ocho to address of doc-byte(fe-pos)
        set address of fs-ocho to address of doc-byte(fs-pos)
        move fe-ocho to fs-ocho
        add 8 to fe-pos
        add 8 to fs-pos
    end-perform
    perform sueltos times
        move doc(fe-pos:1) to doc(fs-pos:1)
        add 1 to fe-pos
        add 1 to fs-pos
    end-perform.

sumar-media-primera.
    compute sueltos = fila-largo - fila-cabeza
    perform sueltos times
        move 0 to suma-byte
        add doc-byte(fe-pos) to suma-byte
        add mitad-de(doc-byte(fi-pos) + 1) to suma-byte
        move suma-octeto to doc-byte(fs-pos)
        add 1 to fe-pos
        add 1 to fs-pos
        add 1 to fi-pos
    end-perform.

sumar-izquierda.
    perform grupos-de-ocho times
        set address of fe-ocho to address of doc-byte(fe-pos)
        set address of fs-ocho to address of doc-byte(fs-pos)
        set address of fi-ocho to address of doc-byte(fi-pos)
        set suma-p to address of en-nada(fe-oct(1) + fi-oct(1) + 1)
        move suma-p-texto to fs-car(1)
        set suma-p to address of en-nada(fe-oct(2) + fi-oct(2) + 1)
        move suma-p-texto to fs-car(2)
        set suma-p to address of en-nada(fe-oct(3) + fi-oct(3) + 1)
        move suma-p-texto to fs-car(3)
        set suma-p to address of en-nada(fe-oct(4) + fi-oct(4) + 1)
        move suma-p-texto to fs-car(4)
        set suma-p to address of en-nada(fe-oct(5) + fi-oct(5) + 1)
        move suma-p-texto to fs-car(5)
        set suma-p to address of en-nada(fe-oct(6) + fi-oct(6) + 1)
        move suma-p-texto to fs-car(6)
        set suma-p to address of en-nada(fe-oct(7) + fi-oct(7) + 1)
        move suma-p-texto to fs-car(7)
        set suma-p to address of en-nada(fe-oct(8) + fi-oct(8) + 1)
        move suma-p-texto to fs-car(8)
        add 8 to fe-pos
        add 8 to fs-pos
        add 8 to fi-pos
    end-perform
    perform sueltos times
        set address of fe-ocho to address of doc-byte(fe-pos)
        set address of fs-ocho to address of doc-byte(fs-pos)
        set address of fi-ocho to address of doc-byte(fi-pos)
        set suma-p to address of en-nada(fe-oct(1) + fi-oct(1) + 1)
        move suma-p-texto to fs-car(1)
        add 1 to fe-pos
        add 1 to fs-pos
        add 1 to fi-pos
    end-perform.

sumar-arriba.
    perform grupos-de-ocho times
        set address of fe-ocho to address of doc-byte(fe-pos)
        set address of fs-ocho to address of doc-byte(fs-pos)
        set address of fa-ocho to address of doc-byte(fa-pos)
        set suma-p to address of en-nada(fe-oct(1) + fa-oct(1) + 1)
        move suma-p-texto to fs-car(1)
        set suma-p to address of en-nada(fe-oct(2) + fa-oct(2) + 1)
        move suma-p-texto to fs-car(2)
        set suma-p to address of en-nada(fe-oct(3) + fa-oct(3) + 1)
        move suma-p-texto to fs-car(3)
        set suma-p to address of en-nada(fe-oct(4) + fa-oct(4) + 1)
        move suma-p-texto to fs-car(4)
        set suma-p to address of en-nada(fe-oct(5) + fa-oct(5) + 1)
        move suma-p-texto to fs-car(5)
        set suma-p to address of en-nada(fe-oct(6) + fa-oct(6) + 1)
        move suma-p-texto to fs-car(6)
        set suma-p to address of en-nada(fe-oct(7) + fa-oct(7) + 1)
        move suma-p-texto to fs-car(7)
        set suma-p to address of en-nada(fe-oct(8) + fa-oct(8) + 1)
        move suma-p-texto to fs-car(8)
        add 8 to fe-pos
        add 8 to fs-pos
        add 8 to fa-pos
    end-perform
    perform sueltos times
        set address of fe-ocho to address of doc-byte(fe-pos)
        set address of fs-ocho to address of doc-byte(fs-pos)
        set address of fa-ocho to address of doc-byte(fa-pos)
        set suma-p to address of en-nada(fe-oct(1) + fa-oct(1) + 1)
        move suma-p-texto to fs-car(1)
        add 1 to fe-pos
        add 1 to fs-pos
        add 1 to fa-pos
    end-perform.

sumar-media.
    perform grupos-de-ocho times
        set address of fe-ocho to address of doc-byte(fe-pos)
        set address of fs-ocho to address of doc-byte(fs-pos)
        set address of fi-ocho to address of doc-byte(fi-pos)
        set address of fa-ocho to address of doc-byte(fa-pos)
        set suma-p to address of
            en-nada(fe-oct(1) + (fi-oct(1) + fa-oct(1)) / 2 + 1)
        move suma-p-texto to fs-car(1)
        set suma-p to address of
            en-nada(fe-oct(2) + (fi-oct(2) + fa-oct(2)) / 2 + 1)
        move suma-p-texto to fs-car(2)
        set suma-p to address of
            en-nada(fe-oct(3) + (fi-oct(3) + fa-oct(3)) / 2 + 1)
        move suma-p-texto to fs-car(3)
        set suma-p to address of
            en-nada(fe-oct(4) + (fi-oct(4) + fa-oct(4)) / 2 + 1)
        move suma-p-texto to fs-car(4)
        set suma-p to address of
            en-nada(fe-oct(5) + (fi-oct(5) + fa-oct(5)) / 2 + 1)
        move suma-p-texto to fs-car(5)
        set suma-p to address of
            en-nada(fe-oct(6) + (fi-oct(6) + fa-oct(6)) / 2 + 1)
        move suma-p-texto to fs-car(6)
        set suma-p to address of
            en-nada(fe-oct(7) + (fi-oct(7) + fa-oct(7)) / 2 + 1)
        move suma-p-texto to fs-car(7)
        set suma-p to address of
            en-nada(fe-oct(8) + (fi-oct(8) + fa-oct(8)) / 2 + 1)
        move suma-p-texto to fs-car(8)
        add 8 to fe-pos
        add 8 to fs-pos
        add 8 to fi-pos
        add 8 to fa-pos
    end-perform
    perform sueltos times
        set address of fe-ocho to address of doc-byte(fe-pos)
        set address of fs-ocho to address of doc-byte(fs-pos)
        set address of fi-ocho to address of doc-byte(fi-pos)
        set address of fa-ocho to address of doc-byte(fa-pos)
        set suma-p to address of
            en-nada(fe-oct(1) + (fi-oct(1) + fa-oct(1)) / 2 + 1)
        move suma-p-texto to fs-car(1)
        add 1 to fe-pos
        add 1 to fs-pos
        add 1 to fi-pos
        add 1 to fa-pos
    end-perform.

*> La tabla paeth ya sabe cual de los tres vecinos es, sin preguntar nada.
sumar-mas-parecido.
    perform grupos-de-ocho times
        set address of fe-ocho to address of doc-byte(fe-pos)
        set address of fs-ocho to address of doc-byte(fs-pos)
        set address of fi-ocho to address of doc-byte(fi-pos)
        set address of fa-ocho to address of doc-byte(fa-pos)
        set address of fq-ocho to address of doc-byte(fq-pos)
        set ahi-p to address of en-nada((fi-oct(1) - fq-oct(1)) * 512
            + fa-oct(1) - fq-oct(1) + 130817)
        set suma-p to address of en-nada(fe-oct(1) + fq-oct(1) + paeth(ahi) + 1)
        move suma-p-texto to fs-car(1)
        set ahi-p to address of en-nada((fi-oct(2) - fq-oct(2)) * 512
            + fa-oct(2) - fq-oct(2) + 130817)
        set suma-p to address of en-nada(fe-oct(2) + fq-oct(2) + paeth(ahi) + 1)
        move suma-p-texto to fs-car(2)
        set ahi-p to address of en-nada((fi-oct(3) - fq-oct(3)) * 512
            + fa-oct(3) - fq-oct(3) + 130817)
        set suma-p to address of en-nada(fe-oct(3) + fq-oct(3) + paeth(ahi) + 1)
        move suma-p-texto to fs-car(3)
        set ahi-p to address of en-nada((fi-oct(4) - fq-oct(4)) * 512
            + fa-oct(4) - fq-oct(4) + 130817)
        set suma-p to address of en-nada(fe-oct(4) + fq-oct(4) + paeth(ahi) + 1)
        move suma-p-texto to fs-car(4)
        set ahi-p to address of en-nada((fi-oct(5) - fq-oct(5)) * 512
            + fa-oct(5) - fq-oct(5) + 130817)
        set suma-p to address of en-nada(fe-oct(5) + fq-oct(5) + paeth(ahi) + 1)
        move suma-p-texto to fs-car(5)
        set ahi-p to address of en-nada((fi-oct(6) - fq-oct(6)) * 512
            + fa-oct(6) - fq-oct(6) + 130817)
        set suma-p to address of en-nada(fe-oct(6) + fq-oct(6) + paeth(ahi) + 1)
        move suma-p-texto to fs-car(6)
        set ahi-p to address of en-nada((fi-oct(7) - fq-oct(7)) * 512
            + fa-oct(7) - fq-oct(7) + 130817)
        set suma-p to address of en-nada(fe-oct(7) + fq-oct(7) + paeth(ahi) + 1)
        move suma-p-texto to fs-car(7)
        set ahi-p to address of en-nada((fi-oct(8) - fq-oct(8)) * 512
            + fa-oct(8) - fq-oct(8) + 130817)
        set suma-p to address of en-nada(fe-oct(8) + fq-oct(8) + paeth(ahi) + 1)
        move suma-p-texto to fs-car(8)
        add 8 to fe-pos
        add 8 to fs-pos
        add 8 to fi-pos
        add 8 to fa-pos
        add 8 to fq-pos
    end-perform
    perform sueltos times
        set address of fe-ocho to address of doc-byte(fe-pos)
        set address of fs-ocho to address of doc-byte(fs-pos)
        set address of fi-ocho to address of doc-byte(fi-pos)
        set address of fa-ocho to address of doc-byte(fa-pos)
        set address of fq-ocho to address of doc-byte(fq-pos)
        set ahi-p to address of en-nada((fi-oct(1) - fq-oct(1)) * 512
            + fa-oct(1) - fq-oct(1) + 130817)
        set suma-p to address of en-nada(fe-oct(1) + fq-oct(1) + paeth(ahi) + 1)
        move suma-p-texto to fs-car(1)
        add 1 to fe-pos
        add 1 to fs-pos
        add 1 to fi-pos
        add 1 to fa-pos
        add 1 to fq-pos
    end-perform.

*> Con x = izquierda - esquina e y = arriba - esquina, la fila x y columna y
*> de paeth dice cuanto sumar a la esquina: x, y o nada. Si x no es negativa,
*> es y hasta -2x, nada hasta -x/2, x hasta x, y otra vez y. Si lo es, igual
*> con el signo de y cambiado.
preparar-paeth.
    move 1 to paeth-hecha
    perform varying tab-i from 1 by 1 until tab-i > 512
        compute suma-byte = tab-i
        move suma-texto to paeth-rampa(tab-i:1)
    end-perform
    perform varying tab-i from -255 by 1 until tab-i > 255
        compute tab-j = (tab-i + 255) * 512 + 1
        move paeth-rampa to paeth-texto(tab-j:512)
        add 255 to tab-j
        move function abs(tab-i) to paeth-x
        compute paeth-mitad = paeth-x / 2
        if tab-i >= 0
            compute paeth-de = tab-j - 2 * paeth-x + 1
            compute paeth-a = tab-j + paeth-x
        else
            compute paeth-de = tab-j - paeth-x
            compute paeth-a = tab-j + 2 * paeth-x - 1
        end-if
        if paeth-de < tab-j - 255
            compute paeth-de = tab-j - 255
        end-if
        if paeth-a > tab-j + 255
            compute paeth-a = tab-j + 255
        end-if
        if paeth-a >= paeth-de
            move low-values to paeth-texto(paeth-de:paeth-a - paeth-de + 1)
        end-if
        if tab-i >= 0
            compute paeth-de = tab-j - paeth-mitad
            compute paeth-a = tab-j + paeth-x
        else
            compute paeth-de = tab-j - paeth-x
            compute paeth-a = tab-j + paeth-mitad
        end-if
        compute suma-byte = tab-i + 256
        perform varying tab-suma from paeth-de by 1 until tab-suma > paeth-a
            move suma-texto to paeth-car(tab-suma)
        end-perform
    end-perform.

*> Lo mismo octeto a octeto, para datos cortos.
sumar-paeth.
    move 0 to suma-byte vecino-izq vecino-arr vecino-esq
    add doc-byte(fe-pos) to suma-byte
    add doc-byte(fi-pos) to vecino-izq
    add doc-byte(fa-pos) to vecino-arr
    add doc-byte(fq-pos) to vecino-esq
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
    end-evaluate
    move suma-octeto to doc-byte(fs-pos)
    add 1 to fe-pos
    add 1 to fs-pos
    add 1 to fi-pos
    add 1 to fa-pos
    add 1 to fq-pos.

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

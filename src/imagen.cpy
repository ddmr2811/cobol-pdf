copy "jpeg.cpy".
*> ============================================================= Imagenes
*> Entra stream-dic. Pinta la imagen en el cuadrado unidad de ctm.
dibujar-imagen.
    move 0 to img-sin-fino
    perform dibujar-imagen-medida
    if img-sin-fino = 1
        move img-dic to stream-dic
        perform dibujar-imagen-medida
    end-if.

dibujar-imagen-medida.
    move stream-dic to img-dic
    if tx-reservada = 0
        move max-textura to reserva
        call "calloc" using by value reserva uno-largo returning puntero
        set address of texturas to puntero
        move 1 to tx-reservada
    end-if
    perform medir-destino
    if img-tw = 0 or oculto-desde > 0
        exit paragraph
    end-if
    perform varying ih-i from 1 by 1 until ih-i > ih-n
        if ih-dic(ih-i) = img-dic and ih-tw(ih-i) = img-tw
                and ih-th(ih-i) = img-th and ih-fino(ih-i) = img-fino
                and (img-fino = 0
                or (ih-ax(ih-i) = img-fax and ih-cy(ih-i) = img-fcy))
            exit perform
        end-if
    end-perform
    if ih-i > ih-n
        perform preparar-imagen
        if img-fino > 0 and img-sin-fino = 1
            subtract 1 from ih-n
            exit paragraph
        end-if
    end-if
    if ih-ini(ih-i 1) > 0 or ih-ini(ih-i 2) > 0
        if ih-mascara(ih-i) = 1 and eg-rell-patron not = 0
                and eg-mascara-tope < max-mascaras
            perform pintar-molde
        else
            move eg-suave to img-suave-antes
            if ih-suave(ih-i) = 1
                move 0 to eg-suave
            end-if
            perform pintar-imagen
            move img-suave-antes to eg-suave
        end-if
    end-if.

*> Si esta recta, se ajusta hacia fuera a pixeles enteros.
medir-destino.
    move 0 to img-tw img-recta img-fino
    move ctm(1) to img-ax
    move ctm(2) to img-ay
    compute img-cx = - ctm(3)
    compute img-cy = - ctm(4)
    compute img-ox = ctm(3) + ctm(5)
    compute img-oy = ctm(4) + ctm(6)
    evaluate true
        when function abs(img-ay) < 10000000
                and function abs(img-cx) < 10000000
            move 1 to img-recta
            move 0 to img-ay img-cx
        when function abs(img-ax) < 10000000
                and function abs(img-cy) < 10000000
            move 2 to img-recta
            move 0 to img-ax img-cy
    end-evaluate
    if en-type3 > 0 and img-sin-fino = 0 and img-recta = 1
            and img-ax > 0 and img-cy > 0
            and img-ax < 200000000000 and img-cy < 200000000000
        perform medir-destino-fino
        exit paragraph
    end-if
    compute img-x0 = img-ox + function min(0 img-ax img-cx img-ax + img-cx)
    compute img-x1 = img-ox + function max(0 img-ax img-cx img-ax + img-cx)
    compute img-y0 = img-oy + function min(0 img-ay img-cy img-ay + img-cy)
    compute img-y1 = img-oy + function max(0 img-ay img-cy img-ay + img-cy)
    compute img-x0 = function integer((img-x0 + 1000000) / 1000000000)
    compute img-y0 = function integer((img-y0 + 1000000) / 1000000000)
    compute img-x1 = - function integer((1000000 - img-x1) / 1000000000)
    compute img-y1 = - function integer((1000000 - img-y1) / 1000000000)
    if img-x1 <= img-x0
        compute img-x1 = img-x0 + 1
    end-if
    if img-y1 <= img-y0
        compute img-y1 = img-y0 + 1
    end-if
    if img-x0 >= eg-rec-x1 or img-x1 <= eg-rec-x0
            or img-y0 >= eg-rec-y1 or img-y1 <= eg-rec-y0
        exit paragraph
    end-if
    if img-x1 - img-x0 > 1000000 or img-y1 - img-y0 > 1000000
        exit paragraph
    end-if
    if img-recta = 0
        compute img-tw = function sqrt((img-ax / 1000000000) ** 2
            + (img-ay / 1000000000) ** 2) + 0.999
        compute img-th = function sqrt((img-cx / 1000000000) ** 2
            + (img-cy / 1000000000) ** 2) + 0.999
        if img-tw = 0
            move 1 to img-tw
        end-if
        if img-th = 0
            move 1 to img-th
        end-if
    else
        if img-ax + img-cx >= 0
            compute img-ox = img-x0 * 1000000000
            compute img-px = (img-x1 - img-x0) * 1000000000
        else
            compute img-ox = img-x1 * 1000000000
            compute img-px = (img-x0 - img-x1) * 1000000000
        end-if
        if img-ay + img-cy >= 0
            compute img-oy = img-y0 * 1000000000
            compute img-py = (img-y1 - img-y0) * 1000000000
        else
            compute img-oy = img-y1 * 1000000000
            compute img-py = (img-y0 - img-y1) * 1000000000
        end-if
        if img-recta = 1
            move img-px to img-ax
            move img-py to img-cy
            compute img-tw = img-x1 - img-x0
            compute img-th = img-y1 - img-y0
        else
            move img-py to img-ay
            move img-px to img-cx
            compute img-tw = img-y1 - img-y0
            compute img-th = img-x1 - img-x0
        end-if
    end-if.

medir-destino-fino.
    compute img-qx = function integer((img-ox + 125000000) / 250000000)
    compute img-qy = function integer((img-oy + 125000000) / 250000000)
    compute img-x0 = function integer(img-qx / 4)
    compute img-y0 = function integer(img-qy / 4)
    compute img-dx = img-qx - img-x0 * 4
    compute img-dy = img-qy - img-y0 * 4
    compute img-x1 = img-x0
        - function integer(- (img-dx * 250000000 + img-ax) / 1000000000)
    compute img-y1 = img-y0
        - function integer(- (img-dy * 250000000 + img-cy) / 1000000000)
    if img-x0 >= eg-rec-x1 or img-x1 <= eg-rec-x0
            or img-y0 >= eg-rec-y1 or img-y1 <= eg-rec-y0
        exit paragraph
    end-if
    compute img-fino = 1 + img-dx + img-dy * 4
    move img-ax to img-fax
    move img-cy to img-fcy
    compute img-tw = img-x1 - img-x0
    compute img-th = img-y1 - img-y0
    compute img-ox = img-x0 * 1000000000
    compute img-oy = img-y0 * 1000000000
    compute img-ax = img-tw * 1000000000
    compute img-cy = img-th * 1000000000.

*> ------------------------------------------------------ Leer la imagen
preparar-imagen.
    if ih-n >= 2000 or tx-fin > 150000000
        move 0 to ih-n tx-fin
    end-if
    add 1 to ih-n
    move ih-n to ih-i
    initialize ih(ih-i)
    move img-dic to ih-dic(ih-i) ima-dic dic-pos
    move img-fino to ih-fino(ih-i)
    move img-fax to ih-ax(ih-i)
    move img-fcy to ih-cy(ih-i)
    move img-tw to ih-tw(ih-i)
    move img-th to ih-th(ih-i)
    move 0 to ima-suave-pos ima-mascara-pos ima-hay-clave
    move "SMask" to clave
    perform buscar-valor
    move val-pos to ima-suave-pos
    if ima-suave-pos not = 0
        move 1 to ih-suave(ih-i)
    else
        move "Mask" to clave
        perform buscar-valor
        if val-pos not = 0
            move val-pos to ima-mascara-pos lugar
            perform leer-token
            if es-lista-abre
                move 0 to ima-mascara-pos
                move 64 to lista-pedidos
                perform leer-lista-en-val
                move lista-numeros to ima-claves
                move 1 to ima-hay-clave
            end-if
        end-if
    end-if
    perform leer-cabecera-imagen
    if ima-mal = 1
        exit paragraph
    end-if
    if img-fino > 0 and (ima-es-mascara = 0
            or ima-w * 1000000000 < img-fax
            or ima-h * 1000000000 < img-fcy)
        move 1 to img-sin-fino
        exit paragraph
    end-if
    if ima-suave = 0
            and (img-tw > 2 * ima-w or img-th > 2 * ima-h)
        move 1 to ih-vecino(ih-i)
    end-if
    if ima-es-mascara = 1
        move 1 to ih-mascara(ih-i)
        compute ima-invertida = 1 - ima-invertida
        perform cargar-alfa
        exit paragraph
    end-if
    perform cargar-color
    if ima-mal = 1 or (ima-suave-pos = 0 and ima-mascara-pos = 0)
        exit paragraph
    end-if
    if ima-suave-pos not = 0
        move ima-suave-pos to ima-dic
    else
        move ima-mascara-pos to ima-dic
    end-if
    perform leer-cabecera-imagen
    if ima-mal = 0 and (ima-suave-pos not = 0 or ima-es-mascara = 1)
        if ima-suave-pos = 0
            compute ima-invertida = 1 - ima-invertida
        end-if
        perform cargar-alfa
    end-if.

leer-cabecera-imagen.
    move 0 to ima-mal ima-es-mascara ima-suave ima-hay-decode ima-invertida
    move 1 to ima-esp
    move ima-dic to dic-pos
    move "Width" to clave
    move 0 to tok-num
    perform buscar-numero
    move tok-ent to ima-w
    move "Height" to clave
    move 0 to tok-num
    perform buscar-numero
    move tok-ent to ima-h
    if ima-w < 1 or ima-h < 1 or ima-w > 65500 or ima-h > 65500
        move "medidas de imagen no admitidas" to fallo-detalle
        perform avisar
        move 1 to ima-mal
        exit paragraph
    end-if
    move "BitsPerComponent" to clave
    move 8000000000 to tok-num
    perform buscar-numero
    move tok-ent to ima-bits
    move "ImageMask" to clave
    perform buscar-valor
    if val-pos not = 0
        move val-pos to lugar
        perform leer-token
        if tok-texto = "true"
            move 1 to ima-es-mascara ima-bits
        end-if
    end-if
    if ima-bits not = 1 and ima-bits not = 2 and ima-bits not = 4
            and ima-bits not = 16
        move 8 to ima-bits
    end-if
    move "Interpolate" to clave
    perform buscar-valor
    if val-pos not = 0
        move val-pos to lugar
        perform leer-token
        if tok-texto = "true"
            move 1 to ima-suave
        end-if
    end-if
    move "Decode" to clave
    move 64 to lista-pedidos
    perform leer-lista-numeros
    if lista-n > 1
        move 1 to ima-hay-decode
        move lista-numeros to ima-decode
        if ima-dec(1) > ima-dec(2)
            move 1 to ima-invertida
        end-if
    end-if.

*> Deja un canal por componente, de 8 bits, en la tabla ca.
cargar-canales.
    move ima-dic to stream-dic
    if ima-hay-clave = 0
        move 1 to gi-pide
    end-if
    perform cargar-stream
    move 0 to gi-pide
    move 0 to ima-ycc ima-un-bit
    if ima-gigante = 1
        move ima-w to ca-w(1)
        move ima-h to ca-h(1)
        exit paragraph
    end-if
    evaluate true
        when filtro-imagen = "DCT"
            perform canales-de-jpeg
        when filtro-imagen = "JPX"
            perform canales-de-jpx
        when filtro-imagen not = spaces
            move 1 to ima-mal
        when other
            perform canales-sin-comprimir
    end-evaluate.

canales-de-jpeg.
    perform descodificar-jpeg
    if jp-mal = 1
        move 1 to ima-mal
        exit paragraph
    end-if
    move jp-w to ima-w
    move jp-h to ima-h
    move 8 to ima-bits
    move jp-nc to ima-nc
    perform varying ca-i from 1 by 1 until ca-i > jp-nc
        move jc-ini(ca-i) to ca-ini(ca-i)
        move jc-w(ca-i) to ca-w(ca-i)
        move jc-alto(ca-i) to ca-h(ca-i)
        move jc-fila(ca-i) to ca-fila(ca-i)
        move 1 to ca-paso(ca-i)
    end-perform
    if jp-nc = 3 and jp-transforma not = 0 and jp-letras not = "RGB"
        move 1 to ima-ycc
    end-if
    if jp-nc = 4 and jp-transforma = 2
        move 1 to ima-ycc
    end-if.

*> Los datos mandan sobre lo que diga el diccionario.
canales-de-jpx.
    move datos-ini to jx-ini
    move datos-fin to jx-fin
    move img-tw to jx-quiere-w
    move img-th to jx-quiere-h
    move 0 to jx-crudo
    if ima-esp > 0
        if es-tipo(ima-esp) = 5
            move 1 to jx-crudo
        end-if
    end-if
    perform preparar-salida
    move salida-ini to jx-sal
    move salida-max to jx-tope
    call "jpx" using zona jpx-datos
    if jx-detalle not = spaces
        move jx-detalle to fallo-detalle
        perform avisar
    end-if
    if jx-estado = 2
        move 1 to ima-mal
        exit paragraph
    end-if
    move jx-sigue to salida-pos
    perform cerrar-salida
    move jx-w to ima-w
    move jx-h to ima-h
    move 8 to ima-bits
    move jx-nc to ima-nc
    compute ca-j = jx-nc + jx-hay-alfa
    perform varying ca-i from 1 by 1 until ca-i > ca-j
        move jx-canal-ini(ca-i) to ca-ini(ca-i)
        move jx-canal-w(ca-i) to ca-w(ca-i)
        move jx-canal-h(ca-i) to ca-h(ca-i)
        move jx-canal-w(ca-i) to ca-fila(ca-i)
        move 1 to ca-paso(ca-i)
    end-perform
    if ima-esp = 0 and jx-color = 18 and jx-nc = 3
        move 1 to ima-ycc
    end-if.

canales-sin-comprimir.
    compute ima-fila = (ima-w * ima-nc * ima-bits + 7) / 8
    compute ima-necesita = ima-fila * ima-h
    if ima-necesita > max-inflado
            or zona-fin + ima-necesita > max-zona - 100000
        move "imagen demasiado grande" to fallo-detalle
        perform avisar
        move 1 to ima-mal
        exit paragraph
    end-if
    compute ima-falta = ima-necesita - (datos-fin - datos-ini + 1)
    if ima-falta > 200000000
        move "imagen con menos datos de los que anuncia" to fallo-detalle
        perform avisar
        move 1 to ima-mal
        exit paragraph
    end-if
    if ima-falta > 0
        move "imagen con menos datos de los que anuncia" to fallo-detalle
        perform avisar
        compute punto = ima-necesita - ima-falta
        move datos-ini to leido
        perform preparar-salida
        if punto > 0
            move doc(leido:punto) to doc(salida-ini:punto)
        end-if
        move low-values to doc(salida-ini + punto:ima-falta)
        compute salida-pos = salida-ini + ima-necesita
        perform cerrar-salida
    end-if
    if ima-bits = 1 and ima-admite-bit = 1 and ima-nc = 1
            and ima-w > img-tw * 2 and ima-h >= img-th
        move 1 to ima-un-bit
        perform preparar-cuentas-bit
    end-if
    if ima-bits < 8 and ima-un-bit = 0
        perform expandir-bits
    end-if
    perform varying ca-i from 1 by 1 until ca-i > ima-nc
        move ima-w to ca-w(ca-i)
        move ima-h to ca-h(ca-i)
        move ima-fila to ca-fila(ca-i)
        if ima-bits = 16
            compute ca-ini(ca-i) = datos-ini + (ca-i - 1) * 2
            compute ca-paso(ca-i) = ima-nc * 2
        else
            compute ca-ini(ca-i) = datos-ini + ca-i - 1
            move ima-nc to ca-paso(ca-i)
        end-if
    end-perform.

preparar-cuentas-bit.
    if bit-hecha = 1
        exit paragraph
    end-if
    move 1 to bit-hecha
    perform varying ca-i from 0 by 1 until ca-i > 255
        perform varying ca-j from 0 by 1 until ca-j > 8
            compute ca-v = ca-i / 2 ** (8 - ca-j)
            move 0 to ca-r
            perform until ca-v = 0
                divide ca-v by 2 giving ca-v remainder ca-v2
                add ca-v2 to ca-r
            end-perform
            move ca-r to bit-cuantos(ca-j + 1 ca-i + 1)
        end-perform
    end-perform.

*> De 1, 2 o 4 bits a un byte por muestra, con una tabla por byte.
expandir-bits.
    evaluate true
        when es-tipo(ima-esp) = 5 move 1 to expansion-escala
        when ima-bits = 1         move 255 to expansion-escala
        when ima-bits = 2         move 85 to expansion-escala
        when other                move 17 to expansion-escala
    end-evaluate
    compute exp-cuantos = 8 / ima-bits
    if ima-bits not = exp-hecho-bits or expansion-escala not = exp-hecho-escala
        move ima-bits to exp-hecho-bits
        move expansion-escala to exp-hecho-escala
        compute ca-v2 = 2 ** ima-bits
        perform varying ca-i from 1 by 1 until ca-i > 256
            compute ca-v = ca-i - 1
            perform varying ca-j from exp-cuantos by -1 until ca-j < 1
                divide ca-v by ca-v2 giving ca-v remainder ca-r
                compute ca-r = ca-r * expansion-escala
                move ca-r-oct to expande(ca-i)(ca-j:1)
            end-perform
        end-perform
    end-if
    if zona-fin + ima-necesita * exp-cuantos > max-zona - 100000
        move "imagen demasiado grande" to fallo-detalle
        perform avisar
        move 1 to ima-mal
        exit paragraph
    end-if
    move datos-ini to leido
    perform preparar-salida
    perform ima-necesita times
        move 1 to ca-i
        add doc-byte(leido) to ca-i
        set address of ocho-ya to address of doc(salida-pos:1)
        move expande(ca-i) to ocho-ya
        add 1 to leido
        add exp-cuantos to salida-pos
    end-perform
    perform cerrar-salida
    compute ima-fila = ima-fila * exp-cuantos.

*> -------------------------------------------------------- Capa de alfa
*> ima-invertida: 1 si el valor alto es transparente.
cargar-alfa.
    move zona-fin to ima-guarda
    move 1 to ima-nc ima-admite-bit
    perform cargar-canales
    move 0 to ima-admite-bit
    if ima-mal = 0
        perform remuestrear-alfa
    end-if
    move ima-guarda to zona-fin.

remuestrear-alfa.
    perform decidir-medidas
    compute ih-ini(ih-i 2) = tx-fin + 1
    move ima-rw to ih-w(ih-i 2)
    move ima-rh to ih-h(ih-i 2)
    add ima-puntos to tx-fin
    move 1 to ca-i
    move ih-ini(ih-i 2) to re-q
    move 1 to re-tpaso
    if ima-gigante = 1
        compute gi-destino = ih-ini(ih-i 2) - 1
        move 1 to gi-canales
        perform reducir-gigante
    else
        perform remuestrear-canal
    end-if
    if ima-invertida = 1
        move ih-ini(ih-i 2) to ca-q
        perform ima-puntos times
            move 255 to ca-v
            subtract tx(ca-q) from ca-v
            move ca-v to tx(ca-q)
            add 1 to ca-q
        end-perform
    end-if.

*> Recta y razonable: el tamano exacto en pantalla. Si no, como mucho el suyo.
decidir-medidas.
    move img-tw to ima-rw
    move img-th to ima-rh
    compute ima-puntos = ima-rw * ima-rh
    if img-recta = 0 or ima-rw > 8192 or ima-rh > 8192
            or ima-puntos > 4 * total-px + 1000000
        if ima-rw > ca-w(1)
            move ca-w(1) to ima-rw
        end-if
        if ima-rh > ca-h(1)
            move ca-h(1) to ima-rh
        end-if
        if ima-rw > 8192
            move 8192 to ima-rw
        end-if
        if ima-rh > 8192
            move 8192 to ima-rh
        end-if
        compute ima-puntos = ima-rw * ima-rh
    end-if.

remuestrear-canal.
    move ca-ini(ca-i) to re-ini
    move ca-fila(ca-i) to re-fila
    move ca-paso(ca-i) to re-paso
    move ca-w(ca-i) to re-w
    move ca-h(ca-i) to re-h
    move ima-rw to re-tw
    move ima-rh to re-th
    perform remuestrear.

*> --------------------------------------------------------------- Color
cargar-color.
    move ima-dic to dic-pos
    move "ColorSpace" to clave
    perform buscar-valor
    move 0 to ima-esp
    if val-pos not = 0
        perform espacio-en-val
        move esp-indice to ima-esp
    end-if
    if ima-esp = 0 or ima-esp = 4
        move 1 to ima-nc
    else
        move es-n(ima-esp) to ima-nc
    end-if
    move zona-fin to ima-guarda
    if ima-hay-clave = 0
        move 1 to ima-admite-bit
    end-if
    perform cargar-canales
    move 0 to ima-admite-bit
    if ima-mal = 0
        if ima-esp = 0 or ima-esp = 4
            perform espacio-por-canales
        end-if
        if es-n(ima-esp) > ima-nc
            perform espacio-por-canales
        end-if
        if ima-nc > es-n(ima-esp)
            if filtro-imagen = "JPX"
                move es-n(ima-esp) to ima-nc
            else
                perform espacio-por-canales
            end-if
        end-if
        if ima-hay-clave = 1 and ima-ycc = 0 and ima-bits < 16
            perform alfa-por-clave
        end-if
        perform preparar-decode
        if es-tipo(ima-esp) = 5 and ima-un-bit = 0
            perform aplicar-paleta
        end-if
        perform montar-color
        if filtro-imagen = "JPX" and jx-hay-alfa = 1 and ima-mal = 0
            perform alfa-de-jpx
        end-if
    end-if
    move ima-guarda to zona-fin.

*> Gris, RGB o CMYK, segun cuantos canales hayan salido.
espacio-por-canales.
    evaluate ima-nc
        when 3     move 2 to ima-esp
        when 4     move 3 to ima-esp
        when other
            move 1 to ima-esp
            if filtro-imagen not = spaces
                move 1 to ima-nc
            end-if
    end-evaluate.

*> /SMaskInData: la transparencia viene dentro de la propia imagen.
alfa-de-jpx.
    move ima-dic to dic-pos
    move "SMaskInData" to clave
    move 0 to tok-num
    perform buscar-numero
    if tok-ent > 0 and ima-suave-pos = 0
        move ca(jx-nc + 1) to ca(1)
        move 0 to ima-invertida
        perform remuestrear-alfa
    end-if.

*> Los colores que caen dentro de /Mask no se pintan.
alfa-por-clave.
    move 1 to ca-v
    if ima-bits < 8
        move expansion-escala to ca-v
    end-if
    perform varying ca-i from 1 by 1 until ca-i > ima-nc * 2
        compute ima-clave(ca-i) = ima-clave(ca-i) / 1000000000 * ca-v
    end-perform
    perform preparar-salida
    move ca-ini(1) to ca-p
    perform varying ca-j from 1 by 1 until ca-j > ima-h
        compute ca-p = ca-ini(1) + (ca-j - 1) * ca-fila(1)
        perform ima-w times
            move 0 to ca-r
            perform varying ca-i from 1 by 1 until ca-i > ima-nc
                set ahi-p to address of en-nada(ca-i * 2)
                if doc-byte(ca-p) < ima-clave(ahi)
                        or doc-byte(ca-p) > ima-clave(ahi + 1)
                    move 255 to ca-r
                end-if
                add 1 to ca-p
            end-perform
            move ca-r-oct to doc(salida-pos:1)
            add 1 to salida-pos
        end-perform
    end-perform
    perform cerrar-salida
    move ca(1) to ca(32)
    move datos-ini to ca-ini(1)
    move ima-w to ca-fila(1)
    move 1 to ca-paso(1)
    move 0 to ima-invertida
    perform remuestrear-alfa
    move ca(32) to ca(1).

*> Valor de cada muestra de 0 a 255 en el espacio de color, segun /Decode.
preparar-decode.
    if es-tipo(ima-esp) = 5
        compute ima-tope = 2 ** ima-bits - 1
        perform varying ca-j from 0 by 1 until ca-j > 255
            initialize componentes
            if ima-hay-decode = 1
                compute compo(1) rounded = ima-dec(1)
                    + ca-j * (ima-dec(2) - ima-dec(1)) / ima-tope
            else
                compute compo(1) = ca-j * 1000000000
            end-if
            move ima-esp to esp-indice
            perform convertir-color
            perform color-en-octetos
            move tin-color to paleta-color(ca-j + 1)
        end-perform
        exit paragraph
    end-if
    perform varying ca-i from 1 by 1 until ca-i > ima-nc or ca-i > 32
        perform varying ca-j from 0 by 1 until ca-j > 255
            if ima-hay-decode = 1
                compute compo(ca-i) = ima-dec(ca-i * 2 - 1) + ca-j
                    * (ima-dec(ca-i * 2) - ima-dec(ca-i * 2 - 1)) / 255
            else
                compute compo(ca-i) rounded = ca-j * 1000000000 / 255
                if es-tipo(ima-esp) = 6
                    move ima-esp to esp-actual
                    move ca-i to comp-i
                    perform desplegar-lab
                end-if
            end-if
            move compo(ca-i) to dec-valor(ca-i ca-j + 1)
            compute ca-v rounded = compo(ca-i) * 255 / 1000000000
            if ca-v < 0
                move 0 to ca-v
            end-if
            if ca-v > 255
                move 255 to ca-v
            end-if
            move ca-v to dec-octeto(ca-i ca-j + 1)
        end-perform
    end-perform.

color-en-octetos.
    move color-r to ca-r
    move ca-r-oct to tin-color(1:1)
    move color-g to ca-r
    move ca-r-oct to tin-color(2:1)
    move color-b to ca-r
    move ca-r-oct to tin-color(3:1).

aplicar-paleta.
    if ima-ycc = 1 or ima-nc not = 1
        exit paragraph
    end-if
    if zona-fin + ima-w * ima-h * 3 > max-zona - 100000
        move 1 to ima-mal
        exit paragraph
    end-if
    perform preparar-salida
    perform varying ca-j from 0 by 1 until ca-j >= ca-h(1)
        compute ca-p = ca-ini(1) + ca-j * ca-fila(1)
        perform ca-w(1) times
            move 1 to ca-i
            add doc-byte(ca-p) to ca-i
            set address of tres-ya to address of doc(salida-pos:1)
            move paleta-color(ca-i) to tres-ya
            add ca-paso(1) to ca-p
            add 3 to salida-pos
        end-perform
    end-perform
    perform cerrar-salida
    move 3 to ima-nc
    move 2 to ima-esp
    move 0 to ima-hay-decode
    perform varying ca-i from 3 by -1 until ca-i < 1
        move ca-w(1) to ca-w(ca-i)
        move ca-h(1) to ca-h(ca-i)
        compute ca-ini(ca-i) = datos-ini + ca-i - 1
        move 3 to ca-paso(ca-i)
        compute ca-fila(ca-i) = ca-w(1) * 3
    end-perform.

*> Cambia de tamano cada canal y pasa a RGB solo los puntos finales.
montar-color.
    if ima-mal = 1
        exit paragraph
    end-if
    perform decidir-medidas
    compute ih-ini(ih-i 1) = tx-fin + 1
    move ima-rw to ih-w(ih-i 1)
    move ima-rh to ih-h(ih-i 1)
    compute tx-fin = tx-fin + ima-puntos * 3
    move tx-fin to tx-temporal
    if ima-nc = 3
        compute tx-temporal = ih-ini(ih-i 1) - 1
    end-if
    if tx-temporal + ima-puntos * ima-nc > max-textura
        move "imagen demasiado grande" to fallo-detalle
        perform avisar
        move 0 to ih-ini(ih-i 1)
        exit paragraph
    end-if
    if ima-gigante = 1
        move tx-temporal to gi-destino
        move ima-nc to gi-canales
        perform reducir-gigante
    else
        perform varying ca-i from 1 by 1 until ca-i > ima-nc
            compute re-q = tx-temporal + ca-i
            move ima-nc to re-tpaso
            perform remuestrear-canal
        end-perform
    end-if
    if ima-ycc = 1
        perform convertir-ycc
    end-if
    compute ca-p = tx-temporal + 1
    move ih-ini(ih-i 1) to ca-q
    evaluate true
        when ima-nc = 1
            perform color-de-un-canal
        when ima-esp = 2
            if ima-hay-decode = 1
                perform color-con-decode
            end-if
        when ima-esp = 3
            perform color-de-tintas
        when other
            perform color-general
    end-evaluate.

color-de-un-canal.
    if ima-un-bit = 1 and es-tipo(ima-esp) = 5
        perform mezclar-dos-colores
    else
        perform escala-de-un-canal
    end-if
    perform ima-puntos times
        move 1 to ca-i
        add tx(ca-p) to ca-i
        set address of tres-ya to address of tx(ca-q)
        move paleta-color(ca-i) to tres-ya
        add 1 to ca-p
        add 3 to ca-q
    end-perform.

*> Paleta de dos colores ya reducida: cada valor es una mezcla de ambos.
mezclar-dos-colores.
    move paleta-color(1) to dos-colores(1:3)
    move paleta-color(2) to dos-colores(4:3)
    perform varying ca-j from 1 by 1 until ca-j > 256
        perform varying ca-i from 1 by 1 until ca-i > 3
            compute ca-r rounded = (dos-color(ca-i) * (256 - ca-j)
                + dos-color(ca-i + 3) * (ca-j - 1)) / 255
            move ca-r-oct to paleta-color(ca-j)(ca-i:1)
        end-perform
    end-perform.

escala-de-un-canal.
    perform varying ca-j from 1 by 1 until ca-j > 256
        initialize componentes
        move dec-valor(1 ca-j) to compo(1)
        move ima-esp to esp-indice
        perform convertir-color
        perform color-en-octetos
        move tin-color to paleta-color(ca-j)
    end-perform.

color-con-decode.
    perform ima-puntos times
        move tx(ca-q) to ca-v
        move dec-octeto(1 ca-v + 1) to tx(ca-q)
        move tx(ca-q + 1) to ca-v
        move dec-octeto(2 ca-v + 1) to tx(ca-q + 1)
        move tx(ca-q + 2) to ca-v
        move dec-octeto(3 ca-v + 1) to tx(ca-q + 2)
        add 3 to ca-q
    end-perform.

*> Del brillo y dos diferencias de color a RGB. Con cuatro canales, a CMY.
convertir-ycc.
    if ycc-hechas = 0
        move 1 to ycc-hechas
        perform varying ca-j from 0 by 1 until ca-j > 255
            compute ycc-y(ca-j + 1) = ca-j * 65536 + 32768
            compute ycc-rr(ca-j + 1) = 91881 * (ca-j - 128)
            compute ycc-gb(ca-j + 1) = -22554 * (ca-j - 128)
            compute ycc-gr(ca-j + 1) = -46802 * (ca-j - 128)
            compute ycc-bb(ca-j + 1) = 116130 * (ca-j - 128)
        end-perform
    end-if
    compute ca-p = tx-temporal + 1
    perform ima-puntos times
        move 1 to ca-v ca-v2 ca-v3
        add tx(ca-p) to ca-v
        add tx(ca-p + 1) to ca-v2
        add tx(ca-p + 2) to ca-v3
        set producto-p to address of en-nada(ycc-y(ca-v) + ycc-rr(ca-v3) + 1)
        move producto-alto to ca-r
        perform acotar-canal
        move ca-r to tx(ca-p)
        set producto-p to address of
            en-nada(ycc-y(ca-v) + ycc-gb(ca-v2) + ycc-gr(ca-v3) + 1)
        move producto-alto to ca-r
        perform acotar-canal
        move ca-r to tx(ca-p + 1)
        set producto-p to address of en-nada(ycc-y(ca-v) + ycc-bb(ca-v2) + 1)
        move producto-alto to ca-r
        perform acotar-canal
        move ca-r to tx(ca-p + 2)
        add ima-nc to ca-p
    end-perform.

acotar-canal.
    if ca-r < 0
        move 0 to ca-r
    end-if
    if ca-r > 255
        move 255 to ca-r
    end-if
    if ima-nc = 4
        subtract ca-r from 255 giving ca-r
    end-if.

*> CMYK. Cada valor de negro deja una tabla de 9 x 9 x 9 con las otras tres.
color-de-tintas.
    if tintas-hechas = 0
        perform preparar-tintas
    end-if
    move spaces to clave-previa
    perform ima-puntos times
        if tx-texto(ca-p:4) not = clave-previa(1:4)
                or clave-previa(8:1) = space
            move tx-texto(ca-p:4) to clave-previa(1:4)
            move "x" to clave-previa(8:1)
            move tx(ca-p) to ca-v
            move dec-octeto(1 ca-v + 1) to ca-v
            move tin-peso(ca-v + 1) to tin-c
            move tin-celda(ca-v + 1) to tin-n
            move tx(ca-p + 1) to ca-v
            move dec-octeto(2 ca-v + 1) to ca-v
            move tin-peso(ca-v + 1) to tin-m
            set tin-n-p to address of
                en-nada(tin-n + tin-por-9(ca-v + 1) + 1)
            move tx(ca-p + 2) to ca-v
            move dec-octeto(3 ca-v + 1) to ca-v
            move tin-peso(ca-v + 1) to tin-y
            set tin-n-p to address of
                en-nada(tin-n + tin-por-81(ca-v + 1) + 1)
            set tin-v-p(1) to address of en-nada(tin-n + 2)
            set tin-v-p(2) to address of en-nada(tin-n + 3)
            set tin-v-p(3) to address of en-nada(tin-n + 11)
            set tin-v-p(4) to address of en-nada(tin-n + 12)
            set tin-v-p(5) to address of en-nada(tin-n + 83)
            set tin-v-p(6) to address of en-nada(tin-n + 84)
            set tin-v-p(7) to address of en-nada(tin-n + 92)
            set tin-v-p(8) to address of en-nada(tin-n + 93)
            move tx(ca-p + 3) to ca-v
            move dec-octeto(4 ca-v + 1) to tin-k
            add 1 to tin-k
            if tin-lista(tin-k) = 0
                perform preparar-negro
            end-if
            perform varying ca-i from 1 by 1 until ca-i > 3
                set tin-a-p to address of en-nada(
                    tin-q(tin-k tin-v(1) ca-i) * 256
                    + (tin-q(tin-k tin-v(2) ca-i)
                    - tin-q(tin-k tin-v(1) ca-i)) * tin-c + 1)
                set tin-b-p to address of en-nada(
                    tin-q(tin-k tin-v(3) ca-i) * 256
                    + (tin-q(tin-k tin-v(4) ca-i)
                    - tin-q(tin-k tin-v(3) ca-i)) * tin-c + 1)
                set tin-d-p to address of en-nada(
                    tin-q(tin-k tin-v(5) ca-i) * 256
                    + (tin-q(tin-k tin-v(6) ca-i)
                    - tin-q(tin-k tin-v(5) ca-i)) * tin-c + 1)
                set tin-e-p to address of en-nada(
                    tin-q(tin-k tin-v(7) ca-i) * 256
                    + (tin-q(tin-k tin-v(8) ca-i)
                    - tin-q(tin-k tin-v(7) ca-i)) * tin-c + 1)
                set tin-a-p to address of
                    en-nada(tin-a * 256 + (tin-b - tin-a) * tin-m + 1)
                set tin-d-p to address of
                    en-nada(tin-d * 256 + (tin-e - tin-d) * tin-m + 1)
                set tin-f-p to address of en-nada(
                    tin-a * 256 + (tin-d - tin-a) * tin-y + medio-de-32 + 1)
                move tin-octeto to tin-color(ca-i:1)
            end-perform
        end-if
        set address of tres-ya to address of tx(ca-q)
        move tin-color to tres-ya
        add 4 to ca-p
        add 3 to ca-q
    end-perform.

preparar-tintas.
    move 1 to tintas-hechas
    move 2239488 to punto
    call "malloc" using by value punto returning tin-puntero
    set address of tin-tabla to tin-puntero
    perform varying ca-j from 0 by 1 until ca-j > 255
        divide ca-j by 32 giving tin-celda(ca-j + 1)
        if ca-j * 8 < tin-celda(ca-j + 1) * 255
            subtract 1 from tin-celda(ca-j + 1)
        end-if
        if ca-j * 8 >= tin-celda(ca-j + 1) * 255 + 255
            add 1 to tin-celda(ca-j + 1)
        end-if
        if tin-celda(ca-j + 1) > 7
            move 7 to tin-celda(ca-j + 1)
        end-if
        compute tin-peso(ca-j + 1) rounded =
            (ca-j * 8 / 255 - tin-celda(ca-j + 1)) * 256
        multiply tin-celda(ca-j + 1) by 9 giving tin-por-9(ca-j + 1)
        multiply tin-celda(ca-j + 1) by 81 giving tin-por-81(ca-j + 1)
        move 0 to tin-lista(ca-j + 1)
    end-perform.

*> La tabla del negro tin-k, la primera vez que sale.
preparar-negro.
    move 1 to tin-lista(tin-k)
    compute tin-bajo = tin-celda(tin-k) * 729
    perform varying ca-j from 1 by 1 until ca-j > 729
        perform varying ca-i from 1 by 1 until ca-i > 3
            compute tin-q(tin-k ca-j ca-i) =
                tinta-oct(tin-bajo + ca-j ca-i) * 256
                + (tinta-oct(tin-bajo + 729 + ca-j ca-i)
                - tinta-oct(tin-bajo + ca-j ca-i)) * tin-peso(tin-k)
        end-perform
    end-perform.

*> Lab, tintas planas y demas: se recuerdan los ultimos colores vistos.
color-general.
    initialize colores-hechos
    perform ima-puntos times
        move low-values to clave-pixel
        if ima-nc < 8
            move tx-texto(ca-p:ima-nc) to clave-pixel(1:ima-nc)
            move "x" to clave-pixel(8:1)
        end-if
        move 1 to hecho-suma
        perform varying ca-i from 1 by 1 until ca-i > ima-nc
            add hecho-suma to hecho-suma
            add hecho-suma to hecho-suma
            set ahi-p to address of en-nada(ca-p + ca-i)
            add tx(ahi) to hecho-suma
            perform until hecho-suma <= 4099
                subtract 4099 from hecho-suma
            end-perform
        end-perform
        add 1 to hecho-suma
        if hecho-suma > 4099
            move 1 to hecho-suma
        end-if
        if hecho-clave(hecho-suma) not = clave-pixel or ima-nc > 7
            initialize componentes
            perform varying ca-i from 1 by 1 until ca-i > ima-nc
                set ahi-p to address of en-nada(ca-p + ca-i)
                move tx(ahi) to ca-v
                move dec-valor(ca-i ca-v + 1) to compo(ca-i)
            end-perform
            move ima-esp to esp-indice
            perform convertir-color
            perform color-en-octetos
            move clave-pixel to hecho-clave(hecho-suma)
            move tin-color to hecho-rgb(hecho-suma)
        end-if
        set address of tres-ya to address of tx(ca-q)
        move hecho-rgb(hecho-suma) to tres-ya
        add ima-nc to ca-p
        add 3 to ca-q
    end-perform.

*> --------------------------------------------------- Cambio de tamano
*> Un canal de re-w x re-h a re-tw x re-th. Al reducir, media por areas;
*> al ampliar, interpolacion o el vecino mas proximo.
remuestrear.
    if re-w = re-tw and re-h = re-th and img-fino = 0
        perform re-h times
            move re-ini to re-p
            perform re-w times
                move doc-byte(re-p) to tx(re-q)
                set re-p-p to address of en-nada(re-p + re-paso + 1)
                set re-q-p to address of en-nada(re-q + re-tpaso + 1)
            end-perform
            set re-ini-p to address of en-nada(re-ini + re-fila + 1)
        end-perform
        exit paragraph
    end-if
    perform preparar-ejes
    if re-h >= re-th or img-fino > 0
        perform reducir-filas
    else
        perform ampliar-filas
    end-if.

*> Que puntos caen en cada uno de los finales, y el peso total de cada uno.
preparar-ejes.
    if re-w not = re-hecho-w or re-tw not = re-hecho-tw
            or re-h not = re-hecho-h or re-th not = re-hecho-th
            or ih-vecino(ih-i) not = re-hecho-suave
            or img-fino > 0
        move re-w to re-hecho-w re-eje-de
        move re-tw to re-hecho-tw re-eje-a
        move 1 to re-n
        perform preparar-eje
        move re-h to re-hecho-h re-eje-de
        move re-th to re-hecho-th re-eje-a
        move 2 to re-n
        perform preparar-eje
        move ih-vecino(ih-i) to re-hecho-suave
        if img-fino > 0
            move -1 to re-hecho-w
        end-if
    end-if
    compute re-pesos = 16777216
    if img-fino > 0
        compute re-pesos = 16777216 * re-w * 1000000000 / img-fax
            * re-h * 1000000000 / img-fcy
    else
        if re-w > re-tw
            compute re-pesos = re-pesos * re-w / re-tw
        end-if
        if re-h > re-th
            compute re-pesos = re-pesos * re-h / re-th
        end-if
    end-if
    compute re-peso = 281474976710656 / re-pesos.

preparar-eje.
    if img-fino > 0
        perform preparar-eje-fino
        exit paragraph
    end-if
    move 0 to re-lim-a
    perform varying re-c from 1 by 1 until re-c > re-eje-a
        if re-eje-de >= re-eje-a
            compute re-lim-b = re-c * re-eje-de * 4096 / re-eje-a
            compute re-ent-a = (re-lim-a + 4095) / 4096
            compute re-ent-b = re-lim-b / 4096
            compute eje-n(re-n re-c) = re-ent-b - re-ent-a
            compute eje-f(re-n re-c) = re-lim-b - re-ent-b * 4096
            move re-lim-b to re-lim-a
        else
            if ih-vecino(ih-i) = 1
                compute eje-n(re-n re-c) =
                    (2 * re-c - 1) * re-eje-de / (2 * re-eje-a)
                move 0 to eje-f(re-n re-c)
            else
                compute re-lim-b = (2 * re-c - 1) * re-eje-de * 2048
                    / re-eje-a
                subtract 2048 from re-lim-b
                if re-lim-b < 0
                    move 0 to re-lim-b
                end-if
                divide re-lim-b by 4096 giving eje-n(re-n re-c)
                    remainder eje-f(re-n re-c)
                if eje-n(re-n re-c) >= re-eje-de - 1
                    compute eje-n(re-n re-c) = re-eje-de - 1
                    move 0 to eje-f(re-n re-c)
                end-if
            end-if
        end-if
    end-perform.

*> La imagen empieza a img-dx o img-dy cuartos del borde y no lo llena: lo
*> que queda fuera cuenta como vacio.
preparar-eje-fino.
    move 0 to re-lim-a
    compute re-tope = re-eje-de * 4096
    perform varying re-c from 1 by 1 until re-c > re-eje-a
        if re-n = 1
            compute re-lim-b = (re-c * 1000000000 - img-dx * 250000000)
                * re-tope / img-fax
        else
            compute re-lim-b = (re-c * 1000000000 - img-dy * 250000000)
                * re-tope / img-fcy
        end-if
        if re-lim-b > re-tope
            move re-tope to re-lim-b
        end-if
        compute re-ent-a = (re-lim-a + 4095) / 4096
        compute re-ent-b = re-lim-b / 4096
        compute eje-n(re-n re-c) = re-ent-b - re-ent-a
        compute eje-f(re-n re-c) = re-lim-b - re-ent-b * 4096
        move re-lim-b to re-lim-a
    end-perform.

*> La fila de re-ini, ya con el ancho final, en fila-h.
hacer-fila.
    if re-w = re-tw and img-fino = 0
        move re-ini to re-p
        perform varying re-c from 1 by 1 until re-c > re-tw
            set fila-h-p(re-c) to address of en-nada(doc-byte(re-p) * 4096 + 1)
            set re-p-p to address of en-nada(re-p + re-paso + 1)
        end-perform
        exit paragraph
    end-if
    if re-w < re-tw and img-fino = 0
        perform varying re-c from 1 by 1 until re-c > re-tw
            set re-p-p to address of
                en-nada(re-ini + eje-n(1 re-c) * re-paso + 1)
            move doc-byte(re-p) to re-b
            move eje-f(1 re-c) to re-f
            if re-f = 0
                set fila-h-p(re-c) to address of en-nada(re-b * 4096 + 1)
            else
                set re-p-p to address of en-nada(re-p + re-paso + 1)
                move doc-byte(re-p) to re-b2
                set fila-h-p(re-c) to address of
                    en-nada(re-b * 4096 + (re-b2 - re-b) * re-f + 1)
            end-if
        end-perform
        exit paragraph
    end-if
    move re-ini to re-p
    move 0 to re-resto
    if ima-un-bit = 1
        perform hacer-fila-de-bits
        exit paragraph
    end-if
    perform varying re-c from 1 by 1 until re-c > re-tw
        move 0 to re-suma
        move eje-n(1 re-c) to re-k
        perform until re-k < 4
            set ahi-p to address of en-nada(re-p + re-paso * 2 + 1)
            set re-suma-p to address of en-nada(re-suma + doc-byte(re-p)
                + doc-byte(re-p + re-paso) + doc-byte(ahi)
                + doc-byte(ahi + re-paso) + 1)
            set re-p-p to address of en-nada(re-p + re-paso * 4 + 1)
            subtract 4 from re-k
        end-perform
        perform until re-k < 1
            set re-suma-p to address of en-nada(re-suma + doc-byte(re-p) + 1)
            set re-p-p to address of en-nada(re-p + re-paso + 1)
            subtract 1 from re-k
        end-perform
        move eje-f(1 re-c) to re-f
        if re-f = 0
            set fila-h-p(re-c) to address of
                en-nada(re-suma * 4096 + re-resto + 1)
            move 0 to re-resto
        else
            move doc-byte(re-p) to re-b
            set re-p-p to address of en-nada(re-p + re-paso + 1)
            set fila-h-p(re-c) to address of
                en-nada(re-suma * 4096 + re-resto + re-b * re-f + 1)
            set re-resto-p to address of en-nada(re-b * (4096 - re-f) + 1)
        end-if
    end-perform.

*> Cuenta los unos de cada tramo: por bytes enteros y las dos puntas.
hacer-fila-de-bits.
    move 0 to bit-a
    perform varying re-c from 1 by 1 until re-c > re-tw
        move eje-n(1 re-c) to bit-b
        add bit-a to bit-b
        set bit-o-p to address of en-nada(bit-a / 8 + 1)
        set re-p-p to address of en-nada(bit-b / 8 + 1)
        move re-p to bit-ob
        set re-p-p to address of en-nada(bit-a - bit-o * 8 + 1)
        move re-p to bit-r
        set re-p-p to address of en-nada(bit-b - bit-ob * 8 + 1)
        move re-p to bit-rb
        add re-ini to bit-o
        add re-ini to bit-ob
        set bit-suma-p to address of en-nada(
            bit-cuantos(bit-rb + 1 doc-byte(bit-ob) + 1)
            - bit-cuantos(bit-r + 1 doc-byte(bit-o) + 1) + 1)
        perform until bit-o >= bit-ob
            set bit-suma-p to address of en-nada(bit-suma
                + bit-cuantos(9 doc-byte(bit-o) + 1) + 1)
            add 1 to bit-o
        end-perform
        move eje-f(1 re-c) to re-f
        if re-f = 0
            set fila-h-p(re-c) to address of
                en-nada(bit-suma * 1044480 + re-resto + 1)
            move 0 to re-resto
        else
            set re-p-p to address of en-nada(
                (bit-cuantos(bit-rb + 2 doc-byte(bit-ob) + 1)
                - bit-cuantos(bit-rb + 1 doc-byte(bit-ob) + 1)) * 255 + 1)
            move re-p to re-b
            set fila-h-p(re-c) to address of
                en-nada(bit-suma * 1044480 + re-resto + re-b * re-f + 1)
            set re-resto-p to address of en-nada(re-b * (4096 - re-f) + 1)
            add 1 to bit-b
        end-if
        move bit-b to bit-a
    end-perform.

reducir-filas.
    perform varying re-c from 1 by 1 until re-c > re-tw
        move 0 to fila-z(re-c)
    end-perform
    perform varying re-r from 1 by 1 until re-r > re-th
        perform varying re-c from 1 by 1 until re-c > re-tw
            move 0 to fila-s(re-c)
        end-perform
        move eje-n(2 re-r) to re-n
        if re-w = re-tw and re-h = re-th and img-fino = 0
            move 1 to re-n
        end-if
        perform until re-n < 1
            perform hacer-fila
            set re-ini-p to address of en-nada(re-ini + re-fila + 1)
            perform varying re-c from 1 by 1 until re-c > re-tw
                set fila-s-p(re-c) to address of
                    en-nada(fila-s(re-c) + fila-h(re-c) + 1)
            end-perform
            subtract 1 from re-n
        end-perform
        move eje-f(2 re-r) to re-g
        if re-g > 0
            perform hacer-fila
            set re-ini-p to address of en-nada(re-ini + re-fila + 1)
        end-if
        perform varying re-c from 1 by 1 until re-c > re-tw
            set re-suma-p to address of
                en-nada(fila-s(re-c) * 4096 + fila-z(re-c) + 1)
            if re-g > 0
                set re-suma-p to address of
                    en-nada(re-suma + fila-h(re-c) * re-g + 1)
                set fila-z-p(re-c) to address of
                    en-nada(fila-h(re-c) * (4096 - re-g) + 1)
            else
                move 0 to fila-z(re-c)
            end-if
            perform poner-muestra
        end-perform
    end-perform.

*> Con reducciones enormes la division exacta evita perder precision.
poner-muestra.
    if re-peso > 4000
        set re-producto-p to address of
            en-nada(re-suma * re-peso + medio-de-48 + 1)
        move re-octeto to tx(re-q)
    else
        compute re-valor rounded = re-suma / re-pesos
        if re-valor > 255
            move 255 to re-valor
        end-if
        move re-valor to tx(re-q)
    end-if
    set re-q-p to address of en-nada(re-q + re-tpaso + 1).

ampliar-filas.
    move -1 to re-fila-a re-fila-b
    move re-ini to ca-k
    perform varying re-r from 1 by 1 until re-r > re-th
        move eje-n(2 re-r) to re-n
        move eje-f(2 re-r) to re-g
        if re-fila-a not = re-n
            if re-fila-b = re-n
                perform varying re-c from 1 by 1 until re-c > re-tw
                    move fila-z(re-c) to fila-s(re-c)
                end-perform
            else
                set re-ini-p to address of en-nada(ca-k + re-n * re-fila + 1)
                perform hacer-fila
                perform varying re-c from 1 by 1 until re-c > re-tw
                    move fila-h(re-c) to fila-s(re-c)
                end-perform
            end-if
            move re-n to re-fila-a
        end-if
        if re-g > 0 and re-fila-b not = re-n + 1
            compute re-fila-b = re-n + 1
            set re-ini-p to address of en-nada(ca-k + re-fila-b * re-fila + 1)
            perform hacer-fila
            perform varying re-c from 1 by 1 until re-c > re-tw
                move fila-h(re-c) to fila-z(re-c)
            end-perform
        end-if
        perform varying re-c from 1 by 1 until re-c > re-tw
            set re-suma-p to address of en-nada(fila-s(re-c) * 4096 + 1)
            if re-g > 0
                set re-suma-p to address of en-nada(
                    re-suma + (fila-z(re-c) - fila-s(re-c)) * re-g + 1)
            end-if
            perform poner-muestra
        end-perform
    end-perform.

*> --------------------------------------------------------------- Pintar
pintar-imagen.
    perform preparar-relleno
    if img-recta = 1 and img-ax > 0 and img-cy > 0
            and ih-ini(ih-i 1) > 0 and ih-ini(ih-i 2) = 0
            and ih-w(ih-i 1) = img-tw and ih-h(ih-i 1) = img-th
            and pinta-alfa = 255 and eg-mezcla = 0 and eg-mascara = 0
            and eg-suave = 0 and calada-ya = 0 and forma-ya = 0
        perform copiar-imagen
        exit paragraph
    end-if
    perform colocar-imagen
    if img-det not = 0
        move 3 to pintura
        move 0 to regla-par
        perform figura-desde-ruta
        perform rasterizar
        move 1 to pintura
    end-if
    move 0 to ruta-n.

*> Un molde relleno con un motivo: el molde recorta y el motivo pinta.
pintar-molde.
    perform guardar-estado
    perform colocar-imagen
    perform ajustar-recorte
    if img-det not = 0 and eg-rec-x1 > 0
        move 3 to pintura
        move 0 to regla-par
        perform figura-desde-ruta
        perform recortar-con-figura
        move 1 to pintura
        move 0 to ruta-n
        perform ruta-de-recorte
        perform preparar-relleno
        perform rellenar-con-patron
    end-if
    move 0 to ruta-n
    move pila-eg(eg-n) to eg
    subtract 1 from eg-n.

*> Deja el contorno en la ruta y los pasos por la imagen en mu-.
colocar-imagen.
    move 0 to ruta-n
    move img-ox to img-px
    move img-oy to img-py
    perform esquina-de-imagen
    perform ruta-mover
    add img-ax to img-px
    add img-ay to img-py
    perform esquina-de-imagen
    perform ruta-linea
    add img-cx to img-px
    add img-cy to img-py
    perform esquina-de-imagen
    perform ruta-linea
    subtract img-ax from img-px
    subtract img-ay from img-py
    perform esquina-de-imagen
    perform ruta-linea
    compute img-det = img-ax * img-cy - img-ay * img-cx
    if img-det = 0
        exit paragraph
    end-if
    perform varying mu-i from 1 by 1 until mu-i > 2
        move ih-ini(ih-i mu-i) to mu-ini(mu-i)
        move ih-w(ih-i mu-i) to mu-w(mu-i)
        move ih-h(ih-i mu-i) to mu-h(mu-i)
        compute mu-du(mu-i) rounded = img-cy * 1000000000 * mu-w(mu-i)
            * 4294967296 / img-det
        compute mu-dv(mu-i) rounded = - img-ay * 1000000000 * mu-h(mu-i)
            * 4294967296 / img-det
    end-perform
    move 0 to mu-suave
    if img-recta = 0 and ih-vecino(ih-i) = 0
        move 1 to mu-suave
    end-if.

esquina-de-imagen.
    compute pun-largo-x = img-px * 65536 / 1000000000
    compute pun-largo-y = img-py * 65536 / 1000000000
    perform acotar-punto.

*> Caso mas comun: opaca, recta y a su tamano. Se copian filas enteras.
copiar-imagen.
    move img-x0 to caja-x0
    move img-x1 to caja-x1
    move img-y0 to caja-y0
    move img-y1 to caja-y1
    if caja-x0 < eg-rec-x0 move eg-rec-x0 to caja-x0 end-if
    if caja-y0 < eg-rec-y0 move eg-rec-y0 to caja-y0 end-if
    if caja-x1 > eg-rec-x1 move eg-rec-x1 to caja-x1 end-if
    if caja-y1 > eg-rec-y1 move eg-rec-y1 to caja-y1 end-if
    if caja-x1 <= caja-x0
        exit paragraph
    end-if
    compute tirada = (caja-x1 - caja-x0) * 3
    perform varying fila from caja-y0 by 1 until fila >= caja-y1
        compute octeto-px = (fila * ancho-px + caja-x0) * 3 + 1
        compute mu-p1 = ih-ini(ih-i 1)
            + ((fila - img-y0) * img-tw + caja-x0 - img-x0) * 3
        if fila-mia(fila + 1) = 1
            move tx-texto(mu-p1:tirada) to lienzo-texto(octeto-px:tirada)
        end-if
        if capa-n > 0
            compute tapa-px = fila * ancho-px + caja-x0 + 1
            compute num-doble = caja-x1 - caja-x0
            move all x"FF" to tp-texto(tapa-px:num-doble)
        end-if
    end-perform.

preparar-fila-imagen.
    compute img-px = toca-min * 1000000000 - 500000000 - img-ox
    compute img-py = fila * 1000000000 + 500000000 - img-oy
    perform varying mu-i from 1 by 1 until mu-i > 2
        compute mu-u(mu-i) = (img-px * img-cy - img-py * img-cx)
            * mu-w(mu-i) * 4294967296 / img-det
        compute mu-v(mu-i) = (img-py * img-ax - img-px * img-ay)
            * mu-h(mu-i) * 4294967296 / img-det
        if mu-suave = 1
            subtract 2147483648 from mu-u(mu-i)
            subtract 2147483648 from mu-v(mu-i)
        end-if
    end-perform
    move toca-min to mu-celda.

tomar-pixel-imagen.
    perform until mu-celda >= celda
        set mu-u-p(1) to address of en-nada(mu-u(1) + mu-du(1) + 1)
        set mu-v-p(1) to address of en-nada(mu-v(1) + mu-dv(1) + 1)
        set mu-u-p(2) to address of en-nada(mu-u(2) + mu-du(2) + 1)
        set mu-v-p(2) to address of en-nada(mu-v(2) + mu-dv(2) + 1)
        add 1 to mu-celda
    end-perform
    if mu-ini(1) > 0
        move 1 to mu-i
        perform situar-muestra
        if mu-suave = 0
            set mu-p1-p to address of
                en-nada(mu-ini(1) + (mu-fil * mu-w(1) + mu-col) * 3 + 1)
            move tx(mu-p1) to pinta-r
            move tx(mu-p1 + 1) to pinta-g
            move tx(mu-p1 + 2) to pinta-b
        else
            set mu-p1-p to address of
                en-nada(mu-ini(1) + (mu-fil * mu-w(1) + mu-col) * 3 + 1)
            set mu-p2-p to address of
                en-nada(mu-ini(1) + (mu-fil * mu-w(1) + mu-col2) * 3 + 1)
            set mu-p3-p to address of
                en-nada(mu-ini(1) + (mu-fil2 * mu-w(1) + mu-col) * 3 + 1)
            set mu-p4-p to address of
                en-nada(mu-ini(1) + (mu-fil2 * mu-w(1) + mu-col2) * 3 + 1)
            perform varying mu-canal from 1 by 1 until mu-canal > 3
                perform interpolar-muestra
                move mu-octeto to pinta-canal(mu-canal)
                add 1 to mu-p1
                add 1 to mu-p2
                add 1 to mu-p3
                add 1 to mu-p4
            end-perform
        end-if
    end-if
    if mu-ini(2) > 0
        move 2 to mu-i
        perform situar-muestra
        if mu-suave = 0
            set mu-p1-p to address of
                en-nada(mu-ini(2) + mu-fil * mu-w(2) + mu-col + 1)
            move tx(mu-p1) to mu-valor
        else
            set mu-p1-p to address of
                en-nada(mu-ini(2) + mu-fil * mu-w(2) + mu-col + 1)
            set mu-p2-p to address of
                en-nada(mu-ini(2) + mu-fil * mu-w(2) + mu-col2 + 1)
            set mu-p3-p to address of
                en-nada(mu-ini(2) + mu-fil2 * mu-w(2) + mu-col + 1)
            set mu-p4-p to address of
                en-nada(mu-ini(2) + mu-fil2 * mu-w(2) + mu-col2 + 1)
            perform interpolar-muestra
            move mu-octeto to mu-fu
            move mu-fu to mu-valor
        end-if
        move prod(alfa + 1 mu-valor + 1) to alfa
    end-if.

situar-muestra.
    move mu-u-ent(mu-i) to mu-col mu-col2
    move mu-v-ent(mu-i) to mu-fil mu-fil2
    add 1 to mu-col2
    add 1 to mu-fil2
    if mu-col < 0
        move 0 to mu-col
    end-if
    if mu-fil < 0
        move 0 to mu-fil
    end-if
    if mu-col >= mu-w(mu-i)
        subtract 1 from mu-w(mu-i) giving mu-col
    end-if
    if mu-fil >= mu-h(mu-i)
        subtract 1 from mu-h(mu-i) giving mu-fil
    end-if
    if mu-suave = 1
        if mu-col2 < 0
            move 0 to mu-col2
        end-if
        if mu-fil2 < 0
            move 0 to mu-fil2
        end-if
        if mu-col2 >= mu-w(mu-i)
            move mu-col to mu-col2
        end-if
        if mu-fil2 >= mu-h(mu-i)
            move mu-fil to mu-fil2
        end-if
        move mu-u-frac(mu-i) to mu-fu
        move mu-v-frac(mu-i) to mu-fv
    end-if.

interpolar-muestra.
    compute mu-valor = (tx(mu-p1) * (256 - mu-fu) + tx(mu-p2) * mu-fu)
        * (256 - mu-fv)
        + (tx(mu-p3) * (256 - mu-fu) + tx(mu-p4) * mu-fu) * mu-fv
        + 32768.

*> --------------------------------------------- Imagen dentro del contenido
*> Se escribe en la zona un diccionario normal, con las claves completas.
hacer-imagen-en-linea.
    perform preparar-salida
    move "<<" to doc(salida-pos:2)
    add 2 to salida-pos
    perform forever
        perform leer-token
        if es-fin or es-palabra
            exit perform
        end-if
        if es-nombre
            perform clave-en-linea
            move lugar to linea-desde
            perform saltar-valor
            compute punto = lugar - linea-desde
            if punto > 0 and punto < 100000
                move doc(linea-desde:punto) to doc(salida-pos:punto)
                add punto to salida-pos
            end-if
            move space to doc(salida-pos:1)
            add 1 to salida-pos
        end-if
    end-perform
    move ">> " to doc(salida-pos:3)
    add 3 to salida-pos
    compute linea-ini = lugar + 1
    perform buscar-final-en-linea
    move salida-ini to linea-dic
    compute zona-fin = salida-pos - 1
    perform entrar-estructura
    move linea-dic to stream-dic
    perform dibujar-imagen
    perform salir-estructura.

clave-en-linea.
    evaluate tok-texto
        when "W"   move "Width" to tok-texto
        when "H"   move "Height" to tok-texto
        when "BPC" move "BitsPerComponent" to tok-texto
        when "CS"  move "ColorSpace" to tok-texto
        when "F"   move "Filter" to tok-texto
        when "DP"  move "DecodeParms" to tok-texto
        when "D"   move "Decode" to tok-texto
        when "IM"  move "ImageMask" to tok-texto
        when "I"   move "Interpolate" to tok-texto
    end-evaluate
    move function length(function trim(tok-texto)) to tab-i
    move "/" to doc(salida-pos:1)
    move tok-texto(1:tab-i) to doc(salida-pos + 1:tab-i)
    move space to doc(salida-pos + 1 + tab-i:1)
    compute salida-pos = salida-pos + tab-i + 2.

*> EI vale si va entre blancos y lo que sigue parece texto.
buscar-final-en-linea.
    move linea-ini to busca
    move 0 to hallado
    perform until busca > lim - 1 or hallado > 0
        if doc(busca:1) = "E"
            if doc(busca:2) = "EI"
                move doc(busca - 1:1) to car
                if es-blanco or busca = linea-ini
                    move busca to hallado
                    perform varying punto from 2 by 1 until punto > 7
                        move doc(busca + punto:1) to car
                        if busca + punto <= lim
                            if not es-blanco and (car < space or car > "~"
                                    or punto = 2)
                                move 0 to hallado
                            end-if
                        end-if
                    end-perform
                end-if
            end-if
        end-if
        add 1 to busca
    end-perform
    if hallado = 0
        move "imagen en linea sin final" to fallo-detalle
        perform avisar
        move lim to linea-fin
        compute lugar = lim + 1
    else
        compute linea-fin = hallado - 1
        compute lugar = hallado + 2
    end-if.

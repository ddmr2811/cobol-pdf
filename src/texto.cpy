*> ==================================================== Operadores de texto
mover-linea.
    move operando(1) to sp-a
    move ml(1) to sp-b
    move operando(2) to sp-c
    move ml(3) to sp-d
    move ml(5) to sp-mas
    perform sumar-productos
    move sp-r to ml(5)
    move ml(2) to sp-b
    move ml(4) to sp-d
    move ml(6) to sp-mas
    perform sumar-productos
    move sp-r to ml(6)
    move matriz-linea to matriz-texto.

linea-siguiente.
    move operando(1) to intercambio
    move 0 to operando(1)
    compute operando(2) = - eg-tl
    perform mover-linea
    move intercambio to operando(1).

*> Lo ya buscado se recuerda, porque hay paginas que cambian de fuente un
*> millon de veces. Solo vale para el fichero, que no cambia de sitio.
elegir-fuente.
    if op-nombre = nof-ultimo and recursos-pos = nof-ultimo-rec
            and recursos-padre = nof-ultimo-padre
        move nof-ultima to eg-fuente fu
        exit paragraph
    end-if
    move op-nombre(1:16) to nof-letras
    compute nof-suma = nof-parte(1) + nof-parte(2) * 3 + nof-parte(3) * 5
        + nof-parte(4) * 7
    divide nof-suma by 251 giving nof-suma remainder nof-i
    add 1 to nof-i
    if nof-fuente(nof-i) > 0 and nof-recursos(nof-i) = recursos-pos
            and nof-padre(nof-i) = recursos-padre
            and nof-nombre(nof-i) = op-nombre
        move nof-fuente(nof-i) to eg-fuente fu nof-ultima
        move op-nombre to nof-ultimo
        move recursos-pos to nof-ultimo-rec
        move recursos-padre to nof-ultimo-padre
        exit paragraph
    end-if
    perform buscar-fuente
    if eg-fuente > 0 and recursos-pos <= doc-largo
            and recursos-padre <= doc-largo
        move recursos-pos to nof-recursos(nof-i)
        move recursos-padre to nof-padre(nof-i)
        move op-nombre to nof-nombre(nof-i)
        move eg-fuente to nof-fuente(nof-i)
    end-if.

buscar-fuente.
    perform entrar-estructura
    move "Font" to categoria
    move op-nombre to nombre-recurso
    perform buscar-recurso
    move 0 to eg-fuente
    if val-pos not = 0
        perform fuente-de-diccionario
    else
        move "fuente inexistente" to fallo-detalle
        perform avisar
    end-if
    perform salir-estructura.

*> val-pos es el diccionario. Se carga solo la primera vez.
fuente-de-diccionario.
    move 0 to eg-fuente
    perform varying fu from 1 by 1 until fu > fuente-n
        if fu-dic(fu) = val-pos
            move fu to eg-fuente
            exit perform
        end-if
    end-perform
    if eg-fuente = 0 and fuente-n < max-fuentes
        move val-pos to fuente-dic
        perform cargar-fuente
        move fu to eg-fuente
    end-if.

mostrar-cadena.
    if eg-fuente = 0 or cad-largo = 0
        exit paragraph
    end-if
    perform preparar-texto
    move cad-largo to tex-largo
    move cadena(1:cad-largo) to tex-cadena(1:cad-largo)
    perform dibujar-texto.

*> Lista de TJ: cadenas y ajustes en milesimas del tamano.
mostrar-lista.
    if eg-fuente = 0
        exit paragraph
    end-if
    perform preparar-texto
    add 1 to cursor-n
    move lugar to cursor-lugar(cursor-n)
    move lista-ini to lugar
    perform forever
        perform leer-token
        evaluate true
            when es-numero
                compute avance = - tok-num * eg-tamano / 1000000000000
                    * eg-tz / 1000000000
                if fu-vertical(fu) = 1
                    compute avance = - tok-num * eg-tamano / 1000000000000
                end-if
                perform avanzar-texto
            when es-cadena
                if cad-largo > 0
                    move cad-largo to tex-largo
                    move cadena(1:cad-largo) to tex-cadena(1:cad-largo)
                    move lugar to tex-lista
                    perform dibujar-texto
                    move tex-lista to lugar
                end-if
            when other
                exit perform
        end-evaluate
    end-perform
    move cursor-lugar(cursor-n) to lugar
    subtract 1 from cursor-n.

avanzar-texto.
    if fu-vertical(fu) = 1
        move mt(3) to sp-b
        move mt(4) to sp-d
    else
        move mt(1) to sp-b
        move mt(2) to sp-d
    end-if
    move avance to sp-a
    move 0 to sp-c
    move mt(5) to sp-mas
    perform sumar-productos
    move sp-r to mt(5)
    move sp-d to sp-b
    move mt(6) to sp-mas
    perform sumar-productos
    move sp-r to mt(6).

situar-letra.
    move mt(5) to sp-a
    move ctm(1) to sp-b
    move mt(6) to sp-c
    move ctm(3) to sp-d
    move ctm(5) to sp-mas
    perform sumar-productos
    set ori-x-p to address of en-nada(sp-r / 1000000000 * dos-32
        + ((sp-r - sp-r / 1000000000 * 1000000000) * dos-32
        + sp-resto * dos-32 / 1000000000) / 1000000000 + 1)
    move mt(5) to sp-a
    move ctm(2) to sp-b
    move mt(6) to sp-c
    move ctm(4) to sp-d
    move ctm(6) to sp-mas
    perform sumar-productos
    set ori-y-p to address of en-nada(sp-r / 1000000000 * dos-32
        + ((sp-r - sp-r / 1000000000 * 1000000000) * dos-32
        + sp-resto * dos-32 / 1000000000) / 1000000000 + 1).

*> La parte lineal no cambia dentro de una cadena: se calcula una vez.
preparar-texto.
    move eg-fuente to fu
    if matriz-texto(1:32) = letra-ultima-mt and eg(1:32) = letra-ultima-ctm
            and eg-tamano = letra-ultima-tamano and eg-tz = letra-ultima-tz
            and fu = letra-ultima-fu
        move letra-ultima-gl to letra-escala
        move 1000000000 to tex-estira
        if eg-tr = 0 or eg-tr = 2 or eg-tr = 4 or eg-tr = 6
            perform preparar-relleno
        end-if
        exit paragraph
    end-if
    compute tm-a(1) = (mt(1) * ctm(1) + mt(2) * ctm(3)) / 1000000000
    compute tm-a(2) = (mt(1) * ctm(2) + mt(2) * ctm(4)) / 1000000000
    compute tm-a(3) = (mt(3) * ctm(1) + mt(4) * ctm(3)) / 1000000000
    compute tm-a(4) = (mt(3) * ctm(2) + mt(4) * ctm(4)) / 1000000000
    compute tr-a(1) = tm-a(1) * eg-tamano / 1000000000 * eg-tz / 1000000000
    compute tr-a(2) = tm-a(2) * eg-tamano / 1000000000 * eg-tz / 1000000000
    compute tr-a(3) = tm-a(3) * eg-tamano / 1000000000
    compute tr-a(4) = tm-a(4) * eg-tamano / 1000000000
    move 1000000000 to tex-estira
    perform escalar-letra
    move matriz-texto(1:32) to letra-ultima-mt
    move eg(1:32) to letra-ultima-ctm
    move eg-tamano to letra-ultima-tamano
    move eg-tz to letra-ultima-tz
    move fu to letra-ultima-fu
    move letra-escala to letra-ultima-gl
    if eg-tr = 0 or eg-tr = 2 or eg-tr = 4 or eg-tr = 6
        perform preparar-relleno
    end-if.

*> Unidades de contorno -> pixeles con 32 bits de fraccion.
escalar-letra.
    compute gl-a = (fm(fu 1) * tr-a(1) * tex-estira / 1000000000
        + fm(fu 2) * tr-a(3)) / 1000000000 * 67108864 / 1000000000
    compute gl-b = (fm(fu 1) * tr-a(2) * tex-estira / 1000000000
        + fm(fu 2) * tr-a(4)) / 1000000000 * 67108864 / 1000000000
    compute gl-c = (fm(fu 3) * tr-a(1) + fm(fu 4) * tr-a(3))
        / 1000000000 * 67108864 / 1000000000
    compute gl-d = (fm(fu 3) * tr-a(2) + fm(fu 4) * tr-a(4))
        / 1000000000 * 67108864 / 1000000000.

dibujar-texto.
    if ruta-n > 0 and recorte-texto = 0
        perform guardar-ruta
        move 0 to ruta-n
        perform dibujar-texto-suelto
        perform reponer-ruta
    else
        perform dibujar-texto-suelto
    end-if.

dibujar-texto-suelto.
    move 1 to tex-i
    perform mirar-diminutas
    if dim-vale = 1
        perform dibujar-diminutas
    end-if
    perform until tex-i > tex-largo
        perform leer-codigo
        perform medir-codigo
        if fu-tipo(fu) = 4
            perform dibujar-letra-type3
        else
            if eg-tr not = 3 and fu-tipo(fu) not = 0
                perform buscar-glifo
                if fu-vertical(fu) = 1
                    perform dibujar-letra-vertical
                else
                    perform dibujar-letra
                end-if
            end-if
        end-if
        if fu-vertical(fu) = 1
            compute avance = fu-avance-alto(fu) * eg-tamano / 1000000
                + eg-tc
        else
            if eg-tc = 0 and eg-tamano < 1000000000000
                    and eg-tamano > -1000000000000
                set avance-p to address of
                    en-nada(ancho-codigo * eg-tamano / 1000000 + 1)
            else
                compute avance = ancho-codigo * eg-tamano / 1000000 + eg-tc
            end-if
        end-if
        if codigo = 32 and tex-largo-codigo = 1
            add eg-tw to avance
        end-if
        if eg-tz not = 1000000000 and fu-vertical(fu) = 0
            compute avance = avance * eg-tz / 1000000000
        end-if
        perform avanzar-texto
    end-perform.

leer-codigo.
    move 0 to codigo
    add tex-byte(tex-i) to codigo
    add 1 to tex-i
    move 1 to tex-largo-codigo
    if fu-compuesta(fu) = 1
        if un-byte(fu codigo + 1) not = "1" and tex-i <= tex-largo
            compute codigo = codigo * 256 + tex-byte(tex-i)
            add 1 to tex-i
            move 2 to tex-largo-codigo
        end-if
    end-if.

*> ancho-codigo queda en millonesimas del tamano.
medir-codigo.
    move codigo to cid
    if fu-compuesta(fu) = 1 and fu-con-cmap(fu) = 1
        move cid-de-codigo(fu codigo + 1) to cid
        if cid > 0
            subtract 1 from cid
        end-if
    end-if
    move ancho-de(fu cid + 1) to ancho-codigo
    if ancho-codigo = 0
        move fu-ancho-def(fu) to ancho-codigo
    end-if
    subtract 1 from ancho-codigo.

*> Letra del codigo actual en gid; se recuerda para la proxima vez.
buscar-glifo.
    move glifo-de-codigo(fu codigo + 1) to gid
    if gid = 0
        if fu-compuesta(fu) = 1
            perform glifo-de-compuesta
        end-if
        add 1 to gid
        move gid to glifo-de-codigo(fu codigo + 1)
    end-if
    subtract 1 from gid.

glifo-de-compuesta.
    evaluate true
        when fu-sustituta(fu) = 1
            move gid-de-cid(fu codigo + 1) to unicode
            move fu-cmap-uni(fu) to cmap-sub
            move unicode to cmap-codigo
            perform buscar-en-cmap
            if cmap-resultado = 0 and fu-oriental(fu) = 1 and unicode > 32
                    and latina-comun > 0
                perform buscar-en-latina
            end-if
            if cmap-resultado = 0
                move 32 to cmap-codigo
                perform buscar-en-cmap
            end-if
            move cmap-resultado to gid
        when fu-cid-mapa(fu) > 0
            move 0 to gid
            compute fp = fu-cid-mapa(fu) + cid * 2
            if fp < fu-cid-mapa-fin(fu)
                perform leer-u16
                move u16 to gid
                if fu-tipo(fu) = 2 and fu-cid-directo(fu) = 0
                    move gid-de-cid(fu u16 + 1) to gid
                    if gid > 0
                        subtract 1 from gid
                    end-if
                end-if
            end-if
        when fu-cid-directo(fu) = 1
            move cid to gid
        when other
            move gid-de-cid(fu cid + 1) to gid
            if gid > 0
                subtract 1 from gid
            end-if
    end-evaluate.

*> La fuente oriental prestada no trae letras latinas: se toman de otra. Se
*> distinguen por su numero, a partir de 100000.
buscar-en-latina.
    move fu to fu-principal
    move latina-comun to fu
    move fu-cmap-uni(fu) to cmap-sub
    perform buscar-en-cmap
    move fu-principal to fu
    move fu-cmap-uni(fu) to cmap-sub
    if cmap-resultado > 0
        add 100000 to cmap-resultado
    end-if.

*> El origen de la letra es el centro de su borde superior.
dibujar-letra-vertical.
    move matriz-texto to matriz-vertical
    compute avance = - ancho-codigo * eg-tamano / 2000000 * eg-tz
        / 1000000000
    compute mt(5) = mt(5) + avance * mt(1) / 1000000000
    compute mt(6) = mt(6) + avance * mt(2) / 1000000000
    compute avance = - fu-alto-origen(fu) * eg-tamano / 1000000
    compute mt(5) = mt(5) + avance * mt(3) / 1000000000
    compute mt(6) = mt(6) + avance * mt(4) / 1000000000
    perform dibujar-letra
    move matriz-vertical to matriz-texto.

*> Pasa el contorno a la ruta y la pinta segun el modo de texto.
dibujar-letra.
    if gid < 100000
        perform dibujar-letra-propia
        exit paragraph
    end-if
    move fu to fu-principal
    move latina-comun to fu
    subtract 100000 from gid
    move 1000000000 to tex-estira
    perform escalar-letra
    perform dibujar-letra-propia
    move fu-principal to fu
    move 1000000000 to tex-estira
    perform escalar-letra.

dibujar-letra-propia.
    if eg-ts = 0
        perform situar-letra
    else
        compute ori-x = ((mt(5) * ctm(1) + mt(6) * ctm(3)) / 1000000000
            + ctm(5) + tm-a(3) * eg-ts / 1000000000)
            * 4294967296 / 1000000000
        compute ori-y = ((mt(5) * ctm(2) + mt(6) * ctm(4)) / 1000000000
            + ctm(6) + tm-a(4) * eg-ts / 1000000000)
            * 4294967296 / 1000000000
    end-if
    if ori-x > 60000000000000 or ori-x < -60000000000000
            or ori-y > 60000000000000 or ori-y < -60000000000000
        exit paragraph
    end-if
    perform preparar-contorno
    if hecha-fin(letra) < hecha-ini(letra)
        exit paragraph
    end-if
    if fu-sustituta(fu) = 1
        perform estirar-sustituta
    end-if
    if eg-tr = 0 and recorte-texto = 0
        perform mirar-si-toca
        if letra-fuera = 1
            exit paragraph
        end-if
    end-if
*>  Las letras de un recorte se juntan, pero cada una se pinta sola.
    move 0 to letra-aparte
    if recorte-texto = 0
        move 0 to ruta-n
    else
        if eg-tr not = 7
            move 1 to letra-aparte
            perform guardar-ruta
            move 0 to ruta-n
        end-if
    end-if
    perform varying contorno-i from hecha-ini(letra) by 1
            until contorno-i > hecha-fin(letra)
        set producto-p to address of en-nada(
            gl-a * con-x(contorno-i) + gl-c * con-y(contorno-i) + ori-x +
            1)
        move producto-alto to pun-x
        set producto-p to address of en-nada(
            gl-b * con-x(contorno-i) + gl-d * con-y(contorno-i) + ori-y +
            1)
        move producto-alto to pun-y
        evaluate con-op(contorno-i)
            when 1
                perform ruta-mover
            when 2
                perform ruta-linea
            when 3
                move pun-x to cur-x(2)
                move pun-y to cur-y(2)
            when 4
                move pun-x to cur-x(3)
                move pun-y to cur-y(3)
            when 5
                move pun-x to cur-x(4)
                move pun-y to cur-y(4)
                perform ruta-curva
        end-evaluate
    end-perform
    perform pintar-letra
    if letra-aparte = 1
        perform unir-letra
    end-if.

*> letra-fuera = 1 si la letra no llega al centro de ninguna subfila que se
*> pinte aqui. Se decide con su caja y dos partes de 65536 de margen.
mirar-si-toca.
    move 0 to letra-fuera
    set alto-a-p to address of en-nada(gl-b * hecha-x0(letra) + 1)
    set alto-b-p to address of en-nada(gl-b * hecha-x1(letra) + 1)
    if alto-a > alto-b
        move alto-a to alto-t
        move alto-b to alto-a
        move alto-t to alto-b
    end-if
    set alto-c-p to address of en-nada(gl-d * hecha-y0(letra) + 1)
    set alto-d-p to address of en-nada(gl-d * hecha-y1(letra) + 1)
    if alto-c > alto-d
        move alto-c to alto-t
        move alto-d to alto-c
        move alto-t to alto-d
    end-if
    set alto-ini-p to address of en-nada(
        (alto-a + alto-c + ori-y - 131072) * 8 + 2146959360 + 1)
    set alto-fin-p to address of en-nada(
        (alto-b + alto-d + ori-y + 131072) * 8 + 2146959360 + 1)
    if alto-ini = alto-fin
        move 1 to letra-fuera
        exit paragraph
    end-if
    set ahi-p to address of en-nada(eg-rec-y0 * 8 + 1)
    if alto-fin <= ahi
        move 1 to letra-fuera
        exit paragraph
    end-if
    set ahi-p to address of en-nada(eg-rec-y1 * 8 + 1)
    if alto-ini >= ahi
        move 1 to letra-fuera
        exit paragraph
    end-if
*>  En las pequenas se mira tambien si alguna de sus filas es de este proceso.
    set ahi-p to address of en-nada(alto-fin + cero - alto-ini + 1)
    if ahi > 16 or alto-ini < 0
        exit paragraph
    end-if
    set ahi-p to address of en-nada(alto-ini / 8 + 1)
    set alli-p to address of en-nada((alto-fin + cero - 1) / 8 + 1)
    move 1 to letra-fuera
    perform varying ahi from ahi by 1 until ahi > alli
        if fila-mia(ahi + 1) = 1
            move 0 to letra-fuera
            exit perform
        end-if
    end-perform.

*> Pone detras de la letra las anteriores del recorte: el orden da igual.
unir-letra.
    move espera-cuantos(espera-n) to unir-n
    if unir-n > 0 and ruta-n + unir-n <= max-ruta
        compute unir-lugar = ruta-n * 12 + 1
        compute punto = unir-n * 12
        move doc(espera-pos(espera-n):punto) to ruta-tabla(unir-lugar:punto)
        add unir-n to ruta-n
    end-if
    subtract 1 from espera-n.

pintar-letra.
    if oculto-desde = 0
            and (eg-tr = 0 or eg-tr = 2 or eg-tr = 4 or eg-tr = 6)
        move 0 to regla-par
        if eg-rell-patron not = 0
            perform rellenar-con-patron
            perform preparar-relleno
        else
            perform figura-desde-ruta
            perform rasterizar
        end-if
    end-if
    if eg-tr = 1 or eg-tr = 2 or eg-tr = 5 or eg-tr = 6
        perform cerrar-subrutas
        perform trazar-ruta
        perform preparar-relleno
    end-if
    if eg-tr > 3
        move 1 to recorte-texto
    else
        move 0 to ruta-n
    end-if.

*> Las letras siempre son contornos cerrados al trazarlas.
cerrar-subrutas.
    perform varying ruta-i from 2 by 1 until ruta-i > ruta-n
        if ruta-tipo(ruta-i) = 0
            if ruta-i = ruta-n
                move 4 to ruta-tipo(ruta-i)
            else
                if ruta-tipo(ruta-i + 1) = 1
                    move 4 to ruta-tipo(ruta-i)
                end-if
            end-if
        end-if
    end-perform.

*> Una letra prestada se estrecha o ensancha hasta el ancho que pide el PDF.
estirar-sustituta.
    if fu-tipo(fu) not = 1 or fu-hmtx(fu) = 0
        exit paragraph
    end-if
    perform ancho-de-glifo-tt
    move 1000000000 to tex-propio
    if u16 > 0 and ancho-codigo > 0
        compute tex-propio = ancho-codigo * fu-em(fu) / u16 * 1000
        if tex-propio > 950000000 and tex-propio < 1050000000
            move 1000000000 to tex-propio
        end-if
        if tex-propio < 300000000 or tex-propio > 1500000000
            move 1000000000 to tex-propio
        end-if
    end-if
    if tex-propio not = tex-estira
        move tex-propio to tex-estira
        perform escalar-letra
    end-if.

*> ------------------------------------------------- Letras Type3 (dibujos)
dibujar-letra-type3.
    if llamada-n >= 24 or eg-tr = 3 or codigo > 255 or oculto-desde > 0
        exit paragraph
    end-if
    if glifo-de-codigo(fu codigo + 1) = 0
        exit paragraph
    end-if
    move glifo-de-codigo(fu codigo + 1) to num-doble
    move type3-pos(num-doble) to stream-dic
    perform mirar-si-dentro
    if ya-dentro = 1
        exit paragraph
    end-if
    perform entrar-llamada
    move tex-largo to t3-largo(llamada-n)
    move tex-cadena(1:1024) to t3-cadena(llamada-n)
    move tex-i to t3-i(llamada-n)
    move tex-lista to t3-lista(llamada-n)
    move fu to t3-fu(llamada-n)
    move ancho-codigo to t3-avance(llamada-n)
    add 1 to cursor-n
    move lugar to cursor-lugar(cursor-n)
    move lim to cursor-lim(cursor-n)
    move matriz-texto to matriz-a
    compute ma(5) = ma(5) + eg-ts * ma(3) / 1000000000
    compute ma(6) = ma(6) + eg-ts * ma(4) / 1000000000
    perform multiplicar-ctm
    move matriz-identidad to matriz-a
    compute ma(1) = eg-tamano * eg-tz / 1000000000
    move eg-tamano to ma(4)
    perform multiplicar-ctm
    move fu-matriz(fu) to matriz-a
    perform multiplicar-ctm
    if fu-recursos(fu) > 0
        move fu-recursos(fu) to recursos-pos
    end-if
    move eg-rell-col to eg-traz-col
    move 1000000000 to eg-ancho
    move 0 to ruta-n eg-disc-n
    perform abrir-contenido
    add 1 to en-type3
    perform interpretar
    subtract 1 from en-type3
    move cursor-lugar(cursor-n) to lugar
    move cursor-lim(cursor-n) to lim
    subtract 1 from cursor-n
    move t3-largo(llamada-n) to tex-largo
    move t3-cadena(llamada-n) to tex-cadena(1:1024)
    move t3-i(llamada-n) to tex-i
    move t3-lista(llamada-n) to tex-lista
    move t3-fu(llamada-n) to fu
    move t3-avance(llamada-n) to ancho-codigo
    perform salir-llamada
    perform preparar-texto
    move 0 to codigo
    add tex-byte(tex-i - 1) to codigo
    move 1 to tex-largo-codigo.

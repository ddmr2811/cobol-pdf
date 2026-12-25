*> ================================================= Catalogo y paginas
localizar-raiz.
    if raiz-pos = 0
        move trailer-pos to dic-pos
        move "Root" to clave
        perform exigir-clave
        move val-pos to raiz-pos
    end-if
    move raiz-pos to dic-pos
    move "Pages" to clave
    perform exigir-clave
    move val-pos to nodo-pos dic-pos
    move 0 to tok-num
    move "Count" to clave
    perform buscar-numero
    move tok-ent to paginas-total
    if paginas-total < 1
        move nodo-pos to dic-pos
        move "Type" to clave
        perform buscar-valor
        if val-pos > 0
            move val-pos to lugar
            perform leer-token
            if es-nombre and tok-texto = "Page"
                move 1 to paginas-total
                exit paragraph
            end-if
        end-if
        move nodo-pos to dic-pos
        move "Kids" to clave
        perform exigir-clave
        move val-pos to lugar
        perform leer-token
        if not es-lista-abre
            move "el PDF no tiene paginas" to fallo-detalle
            perform fallo-no-valido
        end-if
        perform until es-lista-cierra or es-fin
            perform leer-token
            if es-palabra and tok-texto = "R"
                add 1 to paginas-total
            end-if
        end-perform
    end-if.

leer-capas.
    move raiz-pos to dic-pos
    move "OCProperties" to clave
    perform buscar-valor
    if val-pos = 0
        exit paragraph
    end-if
    move val-pos to dic-pos
    move "D" to clave
    perform buscar-valor
    if val-pos = 0
        exit paragraph
    end-if
    move 1 to hay-capas
    move val-pos to capa-dic dic-pos
    move "BaseState" to clave
    perform buscar-valor
    if val-pos not = 0
        move val-pos to lugar
        perform leer-token
        if tok-texto = "OFF"
            move 0 to capas-base
        end-if
    end-if
    move 1 to capa-valor
    move "ON" to clave
    perform leer-lista-capas
    move 0 to capa-valor
    move "OFF" to clave
    perform leer-lista-capas.

leer-lista-capas.
    move capa-dic to dic-pos
    perform buscar-valor
    if val-pos = 0
        exit paragraph
    end-if
    move val-pos to lugar
    perform leer-token
    if not es-lista-abre
        exit paragraph
    end-if
    perform until capas-n = 4000
        move lugar to val-pos
        perform leer-token
        if not es-numero
            exit perform
        end-if
        move val-pos to lugar
        perform saltar-valor
        move lugar to lista-lugar
        perform resolver
        add 1 to capas-n
        move val-pos to capa-pos(capas-n)
        move capa-valor to capa-se-ve(capas-n)
        move lista-lugar to lugar
    end-perform.

*> Baja por el arbol hasta la pagina pedida, heredando atributos. El limite de
*> niveles, contra arboles circulares, solo cuenta los que no dejan paginas
*> atras.
localizar-pagina.
    move pagina-pedida to pagina-resta
    move 0 to pagina-dic
    perform varying profundidad from 1 by 1
            until profundidad > 64 or pagina-dic > 0
        perform mirar-nodo
        if nodo-hereda = 1
            move nodo-pos to dic-pos
            perform heredar-atributos
        end-if
        move 0 to val-pos
        if nodo-hijos > 0
            move nodo-hijos to val-pos
            perform resolver
        end-if
        if val-pos = 0
            move nodo-pos to pagina-dic
        else
            move pagina-resta to resta-antes
            perform elegir-hijo
            if pagina-resta < resta-antes
                move 0 to profundidad
            end-if
        end-if
    end-perform
    if pagina-dic = 0
        move "no se encuentra la pagina" to fallo-detalle
        perform fallo-no-valido
    end-if.

*> Una sola lectura del nodo: donde estan sus hijos y si trae algo que heredar.
mirar-nodo.
    move 0 to nodo-hijos nodo-hereda
    move nodo-pos to lugar
    perform leer-token
    if not es-dic-abre
        exit paragraph
    end-if
    perform forever
        perform leer-token
        if not es-nombre
            exit perform
        end-if
        evaluate tok-texto
            when "Kids"
                if nodo-hijos = 0
                    move lugar to nodo-hijos
                end-if
            when "MediaBox"
            when "CropBox"
            when "Rotate"
            when "Resources"
                move 1 to nodo-hereda
        end-evaluate
        perform saltar-valor
    end-perform.

elegir-hijo.
    move val-pos to lugar
    perform leer-token
    perform forever
        move lugar to hijo-pos
        perform leer-token
        if not es-numero and not es-dic-abre
            move "no se encuentra la pagina" to fallo-detalle
            perform fallo-no-valido
            exit perform
        end-if
        move hijo-pos to lugar
        perform saltar-valor
        move lugar to hijos-pos
        move hijo-pos to val-pos
        perform resolver
        move val-pos to hijo-dic dic-pos
        move 1 to hijo-cuenta
        move "Kids" to clave
        perform buscar-clave
        if val-pos not = 0
            move "Count" to clave
            move 0 to tok-num
            perform buscar-numero
            move tok-ent to hijo-cuenta
        end-if
        if pagina-resta <= hijo-cuenta
            move hijo-dic to nodo-pos
            exit perform
        end-if
        subtract hijo-cuenta from pagina-resta
        move hijos-pos to lugar
    end-perform.

heredar-atributos.
    move 4 to lista-pedidos
    move "MediaBox" to clave
    perform leer-lista-numeros
    if lista-n = 4
        move lista-numeros(1:32) to caja-tabla
        move 1 to hay-caja
    end-if
    move "CropBox" to clave
    perform leer-lista-numeros
    if lista-n = 4
        move lista-numeros(1:32) to recorte-tabla
        move 1 to hay-recorte
    end-if
    compute tok-num = giro-pagina * 1000000000
    move "Rotate" to clave
    perform buscar-numero
    move tok-ent to giro-pagina
    move "Resources" to clave
    perform buscar-valor
    if val-pos not = 0
        move recursos-pos to recursos-padre
        move val-pos to recursos-pos
    end-if.

ordenar-caja.
    if caja(1) > caja(3)
        move caja(1) to intercambio
        move caja(3) to caja(1)
        move intercambio to caja(3)
    end-if
    if caja(2) > caja(4)
        move caja(2) to intercambio
        move caja(4) to caja(2)
        move intercambio to caja(4)
    end-if.

*> Tamano visible: el recorte dentro de la hoja. Sin caja, carta.
medir-pagina.
    if hay-caja = 0
        move 0 to caja(1) caja(2)
        move 612000000000 to caja(3)
        move 792000000000 to caja(4)
    end-if
    perform ordenar-caja
    if caja(1) = caja(3) or caja(2) = caja(4)
        move 0 to caja(1) caja(2)
        move 612000000000 to caja(3)
        move 792000000000 to caja(4)
    end-if
    if hay-recorte = 1
        move caja-tabla to lista-numeros(1:32)
        move recorte-tabla to caja-tabla
        perform ordenar-caja
        move function max(caja(1) lista-num(1)) to caja(1)
        move function max(caja(2) lista-num(2)) to caja(2)
        move function min(caja(3) lista-num(3)) to caja(3)
        move function min(caja(4) lista-num(4)) to caja(4)
        if caja(1) >= caja(3) or caja(2) >= caja(4)
            move lista-numeros(1:32) to caja-tabla
        end-if
    end-if
    compute ancho-pt = caja(3) - caja(1)
    compute alto-pt = caja(4) - caja(2)
    if ancho-pt <= 0 or alto-pt <= 0
        move "pagina de tamano cero" to fallo-detalle
        move 0 to tolerante
        perform fallo-no-valido
    end-if
    compute giro-pagina = function mod(giro-pagina, 360)
    if giro-pagina = 90 or giro-pagina = 270
        move ancho-pt to intercambio
        move alto-pt to ancho-pt
        move intercambio to alto-pt
    end-if.

preparar-lienzo.
    move function max(ancho-pt alto-pt) to mayor-pt
    compute ancho-px rounded = ancho-pt * lado / mayor-pt
    compute alto-px rounded = alto-pt * lado / mayor-pt
    move function max(ancho-px 1) to ancho-px
    move function max(alto-px 1) to alto-px
    perform pedir-lienzo
    if tablas-pedidas = 0
        move 1 to tablas-pedidas
        perform pedir-tablas
    end-if.

pedir-lienzo.
    compute total-px = ancho-px * alto-px
    compute total-bytes = total-px * 3
    compute max-mascaras = max-mascara / total-px - 1
    move 0 to hoja-comun
    if total-px >= hoja-minima
        perform contar-nucleos
        if nucleos > 1
            perform pedir-compartido
            if compartido-direccion not = 0
                move 1 to hoja-comun
            end-if
        end-if
    end-if
    if hoja-comun = 1
        set address of lienzo to compartido-puntero
        set hoja-puntero to compartido-puntero
        move 0 to hoja-bytes
    else
        perform pedir-hoja-propia
    end-if
    perform varying capa-i from 1 by 1 until capa-i > 40
        set capa-color(capa-i) to null
        set capa-propia-c(capa-i) to null
        set capa-forma(capa-i) to null
    end-perform
    set malla-puntero to null
*>  Sirve de una pagina a otra: cada mascara se borra al empezarla, y macOS
*>  tarda en limpiar un trozo tan grande si se devuelve y se vuelve a pedir.
    if mascaras-puntero = null
        move max-mascara to reserva
        call "calloc" using by value reserva uno-largo
            returning mascaras-puntero
        set address of mascaras to mascaras-puntero
    end-if.

pedir-hoja-propia.
    if hoja-puntero = null or total-bytes not = hoja-bytes
        allocate total-bytes characters returning hoja-puntero
        move total-bytes to hoja-bytes
    end-if
    set address of lienzo to hoja-puntero
    move all x"FF" to lienzo-texto(1:total-bytes).

pedir-tablas.
    compute punto = function length(ruta)
    call "calloc" using by value punto uno-largo returning puntero
    set address of ruta to puntero
    call "calloc" using by value punto uno-largo returning puntero
    set address of copia to puntero
    compute punto = function length(aristas)
    call "calloc" using by value punto uno-largo returning puntero
    set address of aristas to puntero
    compute punto = function length(activas)
    call "calloc" using by value punto uno-largo returning puntero
    set address of activas to puntero
    call "calloc" using by value punto uno-largo returning puntero
    set address of activas-nuevas to puntero
    compute punto = function length(giros-por-sitio)
    call "calloc" using by value punto uno-largo returning puntero
    set address of giros-por-sitio to puntero.

*> Estado inicial: negro, trazo de 1 punto y la hoja puesta del derecho.
preparar-estado.
    initialize eg matriz-identidad
    move 1000000000 to mi(1) mi(4)
    move 1 to eg-rell-esp eg-traz-esp
    move 255 to eg-alfa-rell eg-alfa-traz
    move 1000000000 to eg-ancho eg-tz
    move 10000000000 to eg-inglete
    move ancho-px to eg-rec-x1
    move alto-px to eg-rec-y1
    compute escala-pagina = lado * 1000000000000000000 / mayor-pt
    evaluate giro-pagina
        when 90
            move escala-pagina to ctm(2) ctm(3)
            compute ctm(5) = - caja(2) * escala-pagina / 1000000000
            compute ctm(6) = - caja(1) * escala-pagina / 1000000000
        when 180
            compute ctm(1) = - escala-pagina
            move escala-pagina to ctm(4)
            compute ctm(5) = caja(3) * escala-pagina / 1000000000
            compute ctm(6) = - caja(2) * escala-pagina / 1000000000
        when 270
            compute ctm(2) = - escala-pagina
            compute ctm(3) = - escala-pagina
            compute ctm(5) = caja(4) * escala-pagina / 1000000000
            compute ctm(6) = caja(3) * escala-pagina / 1000000000
        when other
            move escala-pagina to ctm(1)
            compute ctm(4) = - escala-pagina
            compute ctm(5) = - caja(1) * escala-pagina / 1000000000
            compute ctm(6) = caja(4) * escala-pagina / 1000000000
    end-evaluate
    move eg-matriz to base-matriz
    move matriz-identidad to matriz-linea matriz-texto
    move 1 to es-tipo(1) es-n(1)
    move 2 to es-tipo(2)
    move 3 to es-n(2)
    move 3 to es-tipo(3)
    move 4 to es-n(3) es-tipo(4).

dibujar-pagina.
    move zona-fin to lim
    move pagina-dic to dic-pos
    move "Contents" to clave
    perform buscar-valor
    if val-pos not = 0
        move 1 to pl-permitido
        perform juntar-contenidos
        move 0 to pl-permitido
        perform repartir-hoja
        perform mirar-mezclas
        if mezcla-rara = 1
            move 1 to nueva-aislada
            move 0 to nueva-calada
            perform abrir-capa
            move 255 to capa-alfa(capa-n)
            move 0 to capa-mezcla(capa-n) capa-mascara(capa-n)
                capa-suave(capa-n)
        end-if
        perform interpretar
        if mezcla-rara = 1
            perform cerrar-grupo
        end-if
    end-if
    perform repartir-hoja
    perform dibujar-anotaciones.

*> La pagina se mezcla sobre un fondo transparente, no sobre el papel. Solo
*> se nota con los modos que cambian algo al pintar sobre blanco.
mirar-mezclas.
    move 0 to mezcla-rara mirado-cuenta
    if recursos-pos = 0
        exit paragraph
    end-if
    perform entrar-estructura
    move 1 to mirado-n
    move recursos-pos to mirado(1)
    perform varying mirado-i from 1 by 1
            until mirado-i > mirado-n or mezcla-rara = 1
        move mirado(mirado-i) to dic-pos
        move "ExtGState" to clave
        move 1 to mirado-j
        perform mirar-entradas
        move mirado(mirado-i) to dic-pos
        move "XObject" to clave
        move 2 to mirado-j
        perform mirar-entradas
    end-perform
    perform salir-estructura.

mirar-entradas.
    perform buscar-valor
    if val-pos = 0
        exit paragraph
    end-if
    move val-pos to lugar
    perform leer-token
    if not es-dic-abre
        exit paragraph
    end-if
    perform until mirado-cuenta > 3000
        add 1 to mirado-cuenta
        perform leer-token
        if not es-nombre
            exit perform
        end-if
        move lugar to val-pos
        perform saltar-valor
        move lugar to mirado-sig
        perform resolver
        if val-pos not = 0 and val-pos not = pos-nula
            move val-pos to dic-pos
            if mirado-j = 1
                perform mirar-una-mezcla
            else
                perform mirar-otros-recursos
            end-if
        end-if
        move mirado-sig to lugar
    end-perform.

mirar-una-mezcla.
    move "BM" to clave
    perform buscar-valor
    if val-pos not = 0
        perform leer-nombre-mezcla
        if es-nombre and tok-texto not = "Normal"
                and tok-texto not = "Compatible"
                and tok-texto not = "Multiply" and tok-texto not = "Darken"
            move 1 to mezcla-rara
        end-if
    end-if.

mirar-otros-recursos.
    move "Resources" to clave
    perform buscar-valor
    if val-pos = 0 or mirado-n >= 300
        exit paragraph
    end-if
    perform varying indice from 1 by 1 until indice > mirado-n
        if mirado(indice) = val-pos
            exit paragraph
        end-if
    end-perform
    add 1 to mirado-n
    move val-pos to mirado(mirado-n).

*> Deja seguidos en la zona todos los trozos de /Contents.
juntar-contenidos.
    move val-pos to lugar
    perform leer-token
    if not es-lista-abre
        move val-pos to stream-dic
        if es-dic-abre
            perform cargar-stream
        else
            move 1 to datos-ini
            move 0 to datos-fin
        end-if
        move datos-ini to lugar
        move datos-fin to lim
        exit paragraph
    end-if
    move lugar to hijos-pos
    move 0 to grupo-n
    move zona-fin to lista-ini
    move 0 to contenido-ini trozo-n
    if trozos-puntero = null
        compute punto = max-trozos * 16
        call "malloc" using by value punto returning trozos-puntero
        if trozos-puntero = null
            move "sin memoria" to fallo-detalle
            perform fallo-no-admitido
            exit paragraph
        end-if
        set address of trozos to trozos-puntero
    end-if
    perform until trozo-n = max-trozos
        move zona-fin to lim
        move hijos-pos to lugar val-pos
        perform leer-token
        if not es-numero
            exit perform
        end-if
        move hijos-pos to lugar
        perform saltar-valor
        move lugar to hijos-pos
        perform resolver
        if val-pos not = pos-nula
            move val-pos to stream-dic
            perform cargar-stream
            add 1 to trozo-n
            move datos-ini to trozo-ini(trozo-n)
            move datos-fin to trozo-fin(trozo-n)
        end-if
    end-perform
*>  Si ya estan seguidos, con solo el separador en medio, no se copian.
    move 1 to seguidos
    perform varying trozo-i from 2 by 1 until trozo-i > trozo-n
        if trozo-ini(trozo-i) not = trozo-fin(trozo-i - 1) + 2
            move 0 to seguidos
        end-if
    end-perform
    if seguidos = 1 and trozo-n > 0
        move trozo-ini(1) to lugar
        move trozo-fin(trozo-n) to lim
        exit paragraph
    end-if
    perform varying trozo-i from 1 by 1 until trozo-i > trozo-n
        move trozo-ini(trozo-i) to datos-ini
        move trozo-fin(trozo-i) to datos-fin
        if trozo-n > 1
            perform copiar-a-la-zona
        end-if
        if contenido-ini = 0
            move datos-ini to contenido-ini
        end-if
    end-perform
    if trozo-n = 1
        move datos-ini to lugar
        move datos-fin to lim
        exit paragraph
    end-if
    move contenido-ini to lugar
    move zona-fin to lim
    if contenido-ini = 0
        move 1 to lugar
        move 0 to lim
    end-if.

copiar-a-la-zona.
    compute stream-largo = datos-fin - datos-ini + 1
    perform preparar-salida
    if stream-largo > 0 and salida-ini + stream-largo < salida-max
        move doc(datos-ini:stream-largo) to doc(salida-ini:stream-largo)
        add stream-largo to salida-pos
    else
        if stream-largo > 0
            move "el contenido no cabe entero en memoria" to fallo-detalle
            perform avisar
        end-if
    end-if
    perform cerrar-salida.

*> --------------------------------------------------------- Anotaciones
*> Solo se dibuja la apariencia normal que trae el propio PDF.
dibujar-anotaciones.
    move zona-fin to lim
    move 0 to ruta-n eg-n eg-base
    perform preparar-estado
    move pagina-dic to dic-pos
    move "Annots" to clave
    perform buscar-valor
    if val-pos = 0
        exit paragraph
    end-if
    move val-pos to lugar
    perform leer-token
    if not es-lista-abre
        exit paragraph
    end-if
    move lugar to anotaciones-pos
    perform forever
        move zona-fin to lim
        move anotaciones-pos to lugar val-pos
        perform leer-token
        if es-lista-cierra or es-fin
            exit perform
        end-if
        move anotaciones-pos to lugar
        perform saltar-valor
        move lugar to anotaciones-pos
        perform resolver
        move val-pos to anotacion
        perform dibujar-anotacion
    end-perform.

dibujar-anotacion.
    move spaces to anot-tipo
    move anotacion to dic-pos
    move "F" to clave
    move 0 to tok-num
    perform buscar-numero
    if function mod(tok-ent, 4) > 1 or function mod(tok-ent, 64) > 31
        exit paragraph
    end-if
    move "Subtype" to clave
    perform buscar-valor
    if val-pos not = 0
        move val-pos to lugar
        perform leer-token
        move tok-texto to anot-tipo
        if tok-texto = "Popup"
            exit paragraph
        end-if
    end-if
    perform es-visible
    if visible = 0
        exit paragraph
    end-if
    move spaces to estado-nombre
    move "AS" to clave
    perform buscar-valor
    if val-pos not = 0
        move val-pos to lugar
        perform leer-token
        move tok-texto to estado-nombre
    end-if
    move "AP" to clave
    perform buscar-valor
    if val-pos = 0
        perform dibujar-sin-apariencia
        exit paragraph
    end-if
    move val-pos to dic-pos
    move "N" to clave
    perform buscar-valor
    if val-pos = 0
        exit paragraph
    end-if
    move val-pos to apariencia lugar
    perform saltar-valor
    perform leer-token
    if tok-texto(1:6) not = "stream"
        if estado-nombre = spaces
            exit paragraph
        end-if
        move apariencia to dic-pos
        move estado-nombre to clave
        perform buscar-valor
        if val-pos = 0
            exit paragraph
        end-if
        move val-pos to apariencia
    end-if
    perform encajar-apariencia.

*> Lleva la caja de la apariencia, ya transformada, al /Rect.
encajar-apariencia.
    move apariencia to dic-pos
    move "Matrix" to clave
    perform leer-matriz
    move 4 to lista-pedidos
    move "BBox" to clave
    perform leer-lista-numeros
    if lista-n < 4
        exit paragraph
    end-if
    move 9000000000000000 to mos-x0 mos-y0
    move -9000000000000000 to mos-x1 mos-y1
    perform varying pol-i from 0 by 1 until pol-i > 3
        move lista-num(1) to usu-x
        move lista-num(2) to usu-y
        if pol-i = 1 or pol-i = 3
            move lista-num(3) to usu-x
        end-if
        if pol-i > 1
            move lista-num(4) to usu-y
        end-if
        compute intercambio = (ma(1) * usu-x + ma(3) * usu-y) / 1000000000
            + ma(5)
        move function min(mos-x0 intercambio) to mos-x0
        move function max(mos-x1 intercambio) to mos-x1
        compute intercambio = (ma(2) * usu-x + ma(4) * usu-y) / 1000000000
            + ma(6)
        move function min(mos-y0 intercambio) to mos-y0
        move function max(mos-y1 intercambio) to mos-y1
    end-perform
    move anotacion to dic-pos
    move "Rect" to clave
    perform leer-lista-numeros
    if lista-n < 4 or mos-x0 >= mos-x1 or mos-y0 >= mos-y1
        exit paragraph
    end-if
    move lista-numeros(1:32) to caja-tabla
    perform ordenar-caja
    perform guardar-estado
    move matriz-identidad to matriz-a
    compute ma(1) = (caja(3) - caja(1)) * 1000000000 / (mos-x1 - mos-x0)
    compute ma(4) = (caja(4) - caja(2)) * 1000000000 / (mos-y1 - mos-y0)
    compute ma(5) = caja(1) - mos-x0 * ma(1) / 1000000000
    compute ma(6) = caja(2) - mos-y0 * ma(4) / 1000000000
    perform multiplicar-ctm
    move apariencia to stream-dic
    perform dibujar-formulario
    move pila-eg(eg-n) to eg
    subtract 1 from eg-n.

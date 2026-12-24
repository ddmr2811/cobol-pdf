*> =============================================== Objetos y diccionarios
*> Busca clave en el diccionario de dic-pos. val-pos = 0 si no esta.
buscar-clave.
    move 0 to val-pos
    if dic-pos = 0
        exit paragraph
    end-if
    move dic-pos to lugar
    perform leer-token
    if not es-dic-abre
        exit paragraph
    end-if
    perform forever
        perform leer-token
        if not es-nombre
            exit perform
        end-if
        if tok-texto = clave
            move lugar to val-pos
            exit perform
        end-if
        perform saltar-valor
    end-perform.

*> Igual, pero sigue la referencia si la hay.
buscar-valor.
    perform buscar-clave
    if val-pos not = 0
        perform resolver
    end-if.

*> Lee un numero del diccionario. Si falta, conserva el que trae tok-num.
buscar-numero.
    move tok-num to num-defecto
    perform buscar-valor
    move 0 to hay-numero
    if val-pos not = 0
        move val-pos to lugar
        perform leer-token
        if es-numero
            move 1 to hay-numero
        end-if
    end-if
    if hay-numero = 0
        move num-defecto to tok-num
        divide tok-num by 1000000000 giving tok-ent
    end-if.

exigir-clave.
    perform buscar-clave
    if val-pos = 0
        move spaces to fallo-detalle
        string "falta la clave /" function trim(clave)
            delimited by size into fallo-detalle
        perform fallo-no-valido
        move pos-nula to val-pos
    end-if
    perform resolver.

*> Si en val-pos hay una referencia "n g R", salta al objeto n.
resolver.
    move val-pos to lugar
    perform leer-token
    if not es-numero or tok-con-punto = 1
        exit paragraph
    end-if
    move tok-ent to ref-num
    perform leer-token
    if not es-numero
        exit paragraph
    end-if
    perform leer-token
    if not es-palabra or tok-texto not = "R"
        exit paragraph
    end-if
    perform ir-a-objeto.

*> Deja en val-pos el cuerpo del objeto ref-num. Si no existe, null.
ir-a-objeto.
    move pos-nula to val-pos
    if ref-num < 1 or ref-num > max-objetos
        exit paragraph
    end-if
    if obj-pos(ref-num) <= 0
        if obj-pos(ref-num) < 0
            move "objeto en la parte del fichero que no se carga"
                to fallo-detalle
            perform fallo-no-admitido
        end-if
        exit paragraph
    end-if
    move obj-pos(ref-num) to lugar
    if obj-cont(ref-num) = 0
        perform leer-token
        if not es-numero or tok-ent not = ref-num
            move "la tabla xref no apunta al objeto" to fallo-detalle
            perform fallo-no-valido
            exit paragraph
        end-if
        perform leer-cabecera-objeto
    end-if
    move lugar to val-pos.

leer-cabecera-objeto.
    perform leer-entero
    perform leer-token
    if not es-palabra or tok-texto(1:3) not = "obj"
        move "la tabla xref no apunta al objeto" to fallo-detalle
        perform fallo-no-valido
    end-if.

*> Busca nombre-recurso dentro de la categoria de los recursos actuales.
buscar-recurso.
    move recursos-pos to dic-pos
    perform buscar-en-recursos
    if val-pos = 0 and recursos-padre > 0
        move recursos-padre to dic-pos
        perform buscar-en-recursos
    end-if.

buscar-en-recursos.
    move categoria to clave
    perform buscar-valor
    if val-pos = 0
        exit paragraph
    end-if
    move val-pos to dic-pos
    move nombre-recurso to clave
    perform buscar-valor.

*> Guarda el cursor del contenido para ir a mirar la estructura.
entrar-estructura.
    add 1 to cursor-n
    move lugar to cursor-lugar(cursor-n)
    move lim to cursor-lim(cursor-n)
    move zona-fin to lim.

salir-estructura.
    move cursor-lugar(cursor-n) to lugar
    move cursor-lim(cursor-n) to lim
    subtract 1 from cursor-n.

*> ===================================================== Tabla de objetos
leer-xref.
    move zona-fin to lim
    compute lugar = doc-largo - 8
    perform until lugar < 1
        if doc(lugar:9) = "startxref"
            exit perform
        end-if
        subtract 1 from lugar
    end-perform
    if lugar < 1
        move "falta startxref" to fallo-detalle
        perform fallo-no-valido
    end-if
    add 9 to lugar
    perform leer-entero
    move tok-ent to seccion-desplaz
    move 0 to trailer-pos
    perform until seccion-desplaz < 0
        add 1 to seccion
        if seccion > 1000
            move "demasiadas revisiones en el fichero" to fallo-detalle
            perform fallo-no-valido
        end-if
        perform leer-seccion-xref
    end-perform.

*> Lee una seccion y deja en seccion-desplaz la anterior, o -1.
*> Las secciones van de la mas nueva a la mas vieja: manda la primera.
leer-seccion-xref.
    perform ir-a-seccion
    evaluate true
        when es-numero
            perform leer-xref-stream
        when es-palabra and tok-texto = "xref"
            perform leer-xref-tabla
        when other
            move "startxref no apunta a una tabla xref" to fallo-detalle
            perform fallo-no-valido
    end-evaluate
    move dic-pos to seccion-dic
    if trailer-pos = 0
        move seccion-dic to trailer-pos
    end-if
    perform apuntar-cifrado
    move "XRefStm" to clave
    perform buscar-clave
    if val-pos not = 0
        move val-pos to lugar
        perform leer-entero
        move tok-ent to seccion-desplaz
        perform ir-a-seccion
        move 1 to hibrida
        perform leer-xref-stream
        move 0 to hibrida
        move seccion-dic to dic-pos
    end-if
    move -1 to seccion-desplaz
    move "Prev" to clave
    perform buscar-clave
    if val-pos not = 0
        move val-pos to lugar
        perform leer-entero
        move tok-ent to seccion-desplaz
    end-if.

*> dic-pos es un trailer: recuerda si dice como esta cifrado el fichero.
apuntar-cifrado.
    move "Encrypt" to clave
    perform buscar-clave
    if val-pos not = 0 and cifra-pos = 0
        move dic-pos to cifra-pos
    end-if.

ir-a-seccion.
    move seccion-desplaz to en-fichero
    perform situar-en-doc
    if en-doc < 1 or en-doc > doc-largo
        move "la tabla xref apunta fuera del fichero" to fallo-detalle
        perform fallo-no-valido
    end-if
    move en-doc to lugar
    perform leer-token.

leer-xref-tabla.
    perform forever
        move lugar to pos-guardada
        perform leer-token
        if es-palabra and tok-texto = "trailer"
            exit perform
        end-if
        move pos-guardada to lugar
        perform leer-entero
        move tok-ent to xref-num
        perform leer-entero
        move tok-ent to xref-cuantos
        perform xref-cuantos times
            perform leer-entrada-xref
        end-perform
    end-perform
    move lugar to dic-pos.

leer-entrada-xref.
    perform leer-entero
    move tok-ent to xref-desplaz
    perform leer-entero
    perform leer-token
    if not es-palabra or (tok-texto not = "n" and tok-texto not = "f")
        move "entrada xref mal formada" to fallo-detalle
        perform fallo-no-valido
    end-if
    move 0 to xref-tipo
    if tok-texto = "n"
        move 1 to xref-tipo
    end-if
    perform registrar-objeto.

*> xref-tipo: 0 libre, 1 en el fichero, 2 dentro del contenedor xref-desplaz.
registrar-objeto.
    if xref-num > max-objetos
        move "mas de 8000000 objetos" to fallo-detalle
        perform fallo-no-valido
    end-if
    if xref-num > 0
        if obj-visto(xref-num) = 0
                or (hibrida = 1 and obj-visto(xref-num) = - seccion)
            move seccion to obj-visto(xref-num)
            evaluate xref-tipo
                when 0
                    compute obj-visto(xref-num) = - seccion
                when 1
                    if hueco-largo > 0
                        perform registrar-en-enorme
                    else
                        if xref-desplaz > 0 and xref-desplaz < doc-largo
                            compute obj-pos(xref-num) = xref-desplaz + 1
                        end-if
                    end-if
                when 2
                    if xref-desplaz < 1 or xref-desplaz > max-objetos
                        move "contenedor de objetos inexistente"
                            to fallo-detalle
                        perform fallo-no-valido
                    end-if
                    move xref-desplaz to obj-cont(xref-num)
            end-evaluate
            if xref-num > xref-mayor
                move xref-num to xref-mayor
            end-if
        end-if
    end-if
    add 1 to xref-num.

registrar-en-enorme.
    move xref-desplaz to en-fichero
    perform situar-en-doc
    if en-doc = 0
        move -1 to en-doc
    end-if
    if xref-desplaz > 0 and en-doc <= doc-largo
        move en-doc to obj-pos(xref-num)
    end-if.

*> Tabla xref guardada como stream. Entra tras leer el numero de objeto.
leer-xref-stream.
    perform leer-cabecera-objeto
    move lugar to stream-dic
    perform cargar-stream
    move "W" to clave
    perform exigir-clave
    move val-pos to lugar
    perform leer-token
    if not es-lista-abre
        move "/W no es una lista" to fallo-detalle
        perform fallo-no-valido
    end-if
    move 0 to entrada-largo
    perform varying campo from 1 by 1 until campo > 3
        perform leer-entero
        if tok-ent > 7
            move "campo de /W demasiado ancho" to fallo-detalle
            perform fallo-no-valido
        end-if
        move tok-ent to campo-ancho(campo)
        add campo-ancho(campo) to entrada-largo
    end-perform
    if entrada-largo = 0
        move "/W vacio" to fallo-detalle
        perform fallo-no-valido
    end-if
    move "Index" to clave
    perform buscar-valor
    if val-pos = 0
        move "Size" to clave
        perform exigir-clave
        move val-pos to lugar
        perform leer-entero
        move tok-ent to xref-cuantos
        move 0 to xref-num
        perform leer-entradas-binarias
        exit paragraph
    end-if
    move val-pos to lugar
    perform leer-token
    if not es-lista-abre
        move "/Index no es una lista" to fallo-detalle
        perform fallo-no-valido
    end-if
    perform forever
        move lugar to pos-guardada
        perform leer-token
        if es-lista-cierra
            exit perform
        end-if
        move pos-guardada to lugar
        perform leer-entero
        move tok-ent to xref-num
        perform leer-entero
        move tok-ent to xref-cuantos
        perform leer-entradas-binarias
    end-perform.

leer-entradas-binarias.
    if xref-cuantos * entrada-largo > datos-fin - datos-ini + 1
        move "tabla xref en stream demasiado corta" to fallo-detalle
        perform fallo-no-valido
    end-if
    perform xref-cuantos times
        perform varying campo from 1 by 1 until campo > 3
            move 0 to campo-valor(campo)
            perform campo-ancho(campo) times
                compute campo-valor(campo) =
                    campo-valor(campo) * 256 + doc-byte(datos-ini)
                add 1 to datos-ini
            end-perform
        end-perform
        if campo-ancho(1) = 0
            move 1 to campo-valor(1)
        end-if
        move campo-valor(1) to xref-tipo
        move campo-valor(2) to xref-desplaz
        perform registrar-objeto
    end-perform.

*> ------------------------------------------------- Objetos comprimidos
cargar-contenedores.
    perform varying objeto-num from 1 by 1 until objeto-num > xref-mayor
        move obj-cont(objeto-num) to contenedor
        if contenedor > 0
            if obj-abierto(contenedor) = 0
                perform cargar-contenedor
            end-if
        end-if
    end-perform.

cargar-contenedor.
    move 1 to obj-abierto(contenedor)
    if obj-cont(contenedor) not = 0
        move "contenedor de objetos dentro de otro" to fallo-detalle
        perform fallo-no-valido
    end-if
    move contenedor to ref-num
    perform ir-a-objeto
    if val-pos = pos-nula
        exit paragraph
    end-if
    move val-pos to stream-dic
    perform cargar-stream
    move "N" to clave
    perform exigir-clave
    move val-pos to lugar
    perform leer-entero
    move tok-ent to contenedor-cuantos
    if contenedor-cuantos > max-objetos
        move max-objetos to contenedor-cuantos
    end-if
    move "First" to clave
    perform exigir-clave
    move val-pos to lugar
    perform leer-entero
    compute contenedor-primero = datos-ini + tok-ent
    move datos-ini to lugar
    perform contenedor-cuantos times
        perform leer-entero
        move tok-ent to xref-num
        perform leer-entero
        compute xref-desplaz = contenedor-primero + tok-ent
        if xref-num > 0 and xref-num <= max-objetos
                and xref-desplaz <= datos-fin
            if reparado = 1 and obj-pos(xref-num) = 0
                move contenedor to obj-cont(xref-num)
            end-if
            if obj-cont(xref-num) = contenedor and obj-pos(xref-num) = 0
                move xref-desplaz to obj-pos(xref-num)
            end-if
        end-if
    end-perform.

*> ----------------------------------------- Reparacion de la tabla xref
*> Recorre el fichero en busca de "n g obj" y de los trailer.
*> Cada posicion de la tabla debe caer sobre su propio numero de objeto.
comprobar-xref.
    perform varying objeto-num from 1 by 1 until objeto-num > xref-mayor
        if obj-pos(objeto-num) > 0 and obj-cont(objeto-num) = 0
            move obj-pos(objeto-num) to busca
            perform until doc-byte(busca) > 32 or busca > doc-largo
                add 1 to busca
            end-perform
            move 0 to hallado
            perform until doc-byte(busca) < 48 or doc-byte(busca) > 57
                    or hallado > max-objetos
                compute hallado = hallado * 10 + doc-byte(busca) - 48
                add 1 to busca
            end-perform
            if hallado not = objeto-num
                move "la tabla xref no apunta al objeto" to fallo-detalle
                perform fallo-no-valido
            end-if
        end-if
    end-perform.

reconstruir-xref.
    perform varying objeto-num from 1 by 1 until objeto-num > xref-mayor
        initialize objeto(objeto-num)
    end-perform
    move 0 to xref-mayor trailer-pos raiz-pos leido-al-reparar
    move zona-fin to lim
    move 4 to busca
    perform until busca > doc-largo - 8
        if doc(busca:1) = "o"
            if doc(busca:3) = "obj" and doc(busca - 1:1) not = "d"
                perform apuntar-objeto-hallado
            end-if
        else
            if doc(busca:7) = "trailer"
                    and leido-al-reparar <= doc-largo
                compute dic-pos = busca + 7
                perform apuntar-cifrado
                move "Root" to clave
                perform buscar-clave
                compute leido-al-reparar =
                    leido-al-reparar + lugar - dic-pos
                if val-pos not = 0
                    compute trailer-pos = busca + 7
                end-if
            end-if
        end-if
        add 1 to busca
    end-perform
    if cifra-pos = 0
        perform buscar-cifrado-suelto
    end-if
    perform preparar-cifrado
    move 0 to leido-al-reparar
    perform varying objeto-num from 1 by 1 until objeto-num > xref-mayor
            or leido-al-reparar > zona-fin
        if obj-pos(objeto-num) > 0
            perform mirar-objeto-hallado
        end-if
    end-perform.

*> Sin trailer, el cifrado se declara en un stream XRef.
buscar-cifrado-suelto.
    move 0 to leido-al-reparar
    perform varying objeto-num from 1 by 1
            until objeto-num > xref-mayor or cifra-pos > 0
            or leido-al-reparar > zona-fin
        if obj-pos(objeto-num) > 0
            move objeto-num to ref-num
            perform ir-a-objeto
            move val-pos to dic-pos
            move "Type" to clave
            perform buscar-clave
            compute leido-al-reparar =
                leido-al-reparar + lugar - dic-pos
            if val-pos > 0
                move val-pos to lugar
                perform leer-token
                if tok-texto = "XRef"
                    perform apuntar-cifrado
                end-if
            end-if
        end-if
    end-perform.

*> Retrocede sobre la generacion y el numero.
apuntar-objeto-hallado.
    compute hallado = busca - 1
    perform 2 times
        perform until hallado < 1
            move doc(hallado:1) to car
            if not es-blanco
                exit perform
            end-if
            subtract 1 from hallado
        end-perform
        move 0 to num-digitos
        perform until hallado < 1
            move doc(hallado:1) to car
            if not es-cifra
                exit perform
            end-if
            add 1 to num-digitos
            subtract 1 from hallado
        end-perform
        if num-digitos = 0
            exit paragraph
        end-if
    end-perform
    compute lugar = hallado + 1
    perform leer-entero
    if tok-ent > 0 and tok-ent <= max-objetos
        compute obj-pos(tok-ent) = hallado + 1
        if tok-ent > xref-mayor
            move tok-ent to xref-mayor
        end-if
    end-if.

mirar-objeto-hallado.
    move objeto-num to ref-num
    perform ir-a-objeto
    move val-pos to dic-pos
    move "Type" to clave
    perform buscar-clave
    compute leido-al-reparar = leido-al-reparar + lugar - dic-pos
    if val-pos = 0
        exit paragraph
    end-if
    move val-pos to lugar
    perform leer-token
    evaluate tok-texto
        when "Catalog"
            move dic-pos to raiz-pos
        when "ObjStm"
            move objeto-num to contenedor
            perform cargar-contenedor
        when "XRef"
            if trailer-pos = 0
                move dic-pos to trailer-pos
            end-if
    end-evaluate.

*> Tras reparar, el catalogo puede estar dentro de un contenedor.
buscar-catalogo.
    perform varying objeto-num from 1 by 1
            until objeto-num > max-objetos or raiz-pos > 0
        if obj-cont(objeto-num) > 0 and obj-pos(objeto-num) > 0
            move obj-pos(objeto-num) to dic-pos
            move "Type" to clave
            perform buscar-clave
            if val-pos > 0
                move val-pos to lugar
                perform leer-token
                if tok-texto = "Catalog"
                    move dic-pos to raiz-pos
                end-if
            end-if
        end-if
    end-perform.

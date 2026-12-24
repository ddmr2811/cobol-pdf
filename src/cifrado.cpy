*> ============================================= Documentos cifrados
*> Prepara la clave de los PDF que se abren sin contrasena. Se llama cuando
*> la tabla de objetos ya esta leida y antes de abrir los contenedores.
preparar-cifrado.
    if cifra-pos = 0 or cifrado = 1
        exit paragraph
    end-if
    move "Encrypt" to clave
    move cifra-pos to dic-pos
    perform buscar-valor
    if val-pos = 0 or val-pos = pos-nula
        exit paragraph
    end-if
*>  Si eso no es un diccionario, no dice como descifrar nada.
    move val-pos to lugar
    perform leer-token
    if not es-dic-abre
        exit paragraph
    end-if
    move val-pos to cifra-dic
    perform leer-identificador
    move cifra-dic to dic-pos
    move "Filter" to clave
    perform leer-nombre-de
    if tok-texto not = "Standard" and tok-texto not = spaces
        move "cifrado que no es el estandar" to fallo-detalle
        perform fallo-de-cifrado
    end-if
    move "V" to clave
    perform buscar-entero
    move tok-ent to cifra-v
    move "R" to clave
    perform buscar-entero
    move tok-ent to ci-r
    move "Length" to clave
    perform buscar-entero
    if tok-ent >= 40
        divide tok-ent by 8 giving tok-ent
    end-if
    move tok-ent to ci-largo
    move 1 to cifra-streams cifra-cadenas
    evaluate cifra-v
        when 1
            move 5 to ci-largo
        when 2
            continue
        when 4
        when 5
            move 16 to ci-largo
            move "StmF" to clave
            perform leer-nombre-de
            perform buscar-metodo
            move cifra-metodo to cifra-streams
            move "StrF" to clave
            perform leer-nombre-de
            perform buscar-metodo
            move cifra-metodo to cifra-cadenas
        when other
            move "version de cifrado no admitida" to fallo-detalle
            perform fallo-de-cifrado
    end-evaluate
*>  Solo van cifrados los adjuntos: la pagina se lee sin clave.
    if cifra-v > 3 and cifra-streams = 0 and cifra-cadenas = 0
        exit paragraph
    end-if
    if ci-r < 2 or ci-r > 6
        move "version de cifrado no admitida" to fallo-detalle
        perform fallo-de-cifrado
    end-if
    move "P" to clave
    perform buscar-entero
    move tok-ent to cifra-permisos
    move cifra-permisos-bajo to ci-p
    move 1 to ci-metadatos
    move "EncryptMetadata" to clave
    perform buscar-valor
    if val-pos > 0
        move val-pos to lugar
        perform leer-token
        if tok-texto = "false" and es-palabra
            move 0 to ci-metadatos
        end-if
    end-if
    move "O" to clave
    perform leer-cadena-de
    move cadena(1:48) to ci-o
    move "U" to clave
    perform leer-cadena-de
    move cadena(1:48) to ci-u
    move "UE" to clave
    perform leer-cadena-de
    move cadena(1:32) to ci-ue
    set ci-preparar to true
    compute ci-sal = zona-fin + 2
    call "descifrar" using zona cifra
    if ci-estado not = 0
        move "hace falta una contrasena para abrirlo" to fallo-detalle
        perform fallo-de-cifrado
    end-if
    move 1 to cifrado.

*> Sin clave no hay nada que dibujar: se para aunque se este reparando.
fallo-de-cifrado.
    move 0 to tolerante
    perform fallo-no-admitido.

leer-identificador.
    move 0 to ci-id-n
    move cifra-pos to dic-pos
    move "ID" to clave
    perform buscar-valor
    if val-pos = 0
        exit paragraph
    end-if
    move val-pos to lugar
    perform leer-token
    if not es-lista-abre
        exit paragraph
    end-if
    perform leer-token
    if es-cadena and cad-largo > 0
        move cad-largo to ci-id-n
        if ci-id-n > 256
            move 256 to ci-id-n
        end-if
        move cadena(1:ci-id-n) to ci-id
    end-if.

*> Estas tres leen una clave del diccionario de cifrado.
leer-nombre-de.
    move cifra-dic to dic-pos
    perform buscar-valor
    move spaces to tok-texto
    if val-pos > 0
        move val-pos to lugar
        perform leer-token
    end-if.

buscar-entero.
    move cifra-dic to dic-pos
    move 0 to tok-num
    perform buscar-numero.

leer-cadena-de.
    move cifra-dic to dic-pos
    perform buscar-valor
    move low-values to cadena(1:128)
    if val-pos > 0
        move val-pos to lugar
        perform leer-token
    end-if.

*> Del nombre de un filtro de cifrado, en tok-texto, a su metodo.
buscar-metodo.
    move 0 to cifra-metodo
    if tok-texto = "Identity" or tok-texto = spaces
        exit paragraph
    end-if
    move tok-texto to cifra-nombre
    move cifra-dic to dic-pos
    move "CF" to clave
    perform buscar-valor
    move val-pos to dic-pos
    move cifra-nombre to clave
    perform buscar-valor
    move val-pos to dic-pos
    move "CFM" to clave
    perform buscar-valor
    if val-pos = 0
        exit paragraph
    end-if
    move val-pos to lugar
    perform leer-token
    evaluate tok-texto
        when "V2"    move 1 to cifra-metodo
        when "AESV2" move 2 to cifra-metodo
        when "AESV3" move 3 to cifra-metodo
    end-evaluate.

*> Entra stream-dic con datos-ini y datos-fin. Los deja descifrados.
descifrar-stream.
    move cifra-streams to cifra-metodo
    if num-filtros > 0
        if filtro(1) = "Crypt"
            perform metodo-del-stream
        end-if
    end-if
    move stream-dic to dic-pos
    move "Type" to clave
    perform buscar-valor
    if val-pos > 0
        move val-pos to lugar
        perform leer-token
        if tok-texto = "XRef"
            move 0 to cifra-metodo
        end-if
    end-if
    move stream-dic to dueno-de
    perform descifrar-tramo-de-objeto.

*> /Crypt puede dejar un stream sin cifrar o elegir otro metodo.
metodo-del-stream.
    move 0 to cifra-metodo
    move stream-dic to dic-pos
    move "DecodeParms" to clave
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
    move val-pos to dic-pos
    move "Name" to clave
    perform buscar-valor
    if val-pos > 0
        move val-pos to lugar
        perform leer-token
        perform buscar-metodo
    end-if.

*> Una cadena suelta del fichero, ya leida en cadena(1:cad-largo).
descifrar-cadena.
    if cifrado = 0 or tok-ini > doc-largo or cad-largo = 0
        exit paragraph
    end-if
    move cifra-cadenas to cifra-metodo
    move tok-ini to dueno-de
    perform preparar-salida
    move cadena(1:cad-largo) to doc(salida-ini:cad-largo)
    compute salida-pos = salida-ini + cad-largo
    perform cerrar-salida
    perform descifrar-tramo-de-objeto
    compute cad-largo = datos-fin - datos-ini + 1
    if cad-largo > 0
        move doc(datos-ini:cad-largo) to cadena(1:cad-largo)
    end-if.

descifrar-tramo-de-objeto.
    if cifra-metodo = 0
        exit paragraph
    end-if
    perform buscar-dueno
    if ci-num = 0
        exit paragraph
    end-if
    perform preparar-salida
    set ci-descifrar to true
    move cifra-metodo to ci-metodo
    move datos-ini to ci-ini
    move datos-fin to ci-fin
    move salida-ini to ci-sal
    if ci-sal + ci-fin - ci-ini >= salida-max
        move "demasiados datos descomprimidos" to fallo-detalle
        perform fallo-no-admitido
        exit paragraph
    end-if
    call "descifrar" using zona cifra
    if ci-estado not = 0
        move "datos cifrados danados" to fallo-detalle
        perform fallo-no-valido
    end-if
    compute salida-pos = ci-sal-fin + 1
    perform cerrar-salida.

*> Numero y generacion del objeto que contiene la posicion dueno-de: se
*> retrocede hasta "n g obj".
buscar-dueno.
    move 0 to ci-num ci-gen
    compute hallado = dueno-de - 1
    perform until hallado < 4
        if doc(hallado:1) = "o"
            if doc(hallado:3) = "obj" and doc(hallado - 1:1) not = "d"
                exit perform
            end-if
        end-if
        subtract 1 from hallado
    end-perform
    if hallado < 4
        exit paragraph
    end-if
    subtract 1 from hallado
    perform 2 times
        perform until hallado < 1
            move doc(hallado:1) to car
            if not es-blanco
                exit perform
            end-if
            subtract 1 from hallado
        end-perform
        perform until hallado < 1
            move doc(hallado:1) to car
            if not es-cifra
                exit perform
            end-if
            subtract 1 from hallado
        end-perform
    end-perform
    compute lugar = hallado + 1
    perform leer-token
    if not es-numero
        exit paragraph
    end-if
    move tok-ent to ci-num
    perform leer-token
    if es-numero
        move tok-ent to ci-gen
    end-if.

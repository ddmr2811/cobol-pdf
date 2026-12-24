*> ================================================ Lo que se repite
*> En un documento con plantilla, cada pagina empieza con el mismo formulario.
*> Si al llegar a el todo esta como en la pagina anterior, estado y lienzo, el
*> resultado tambien sera el mismo: se copia. Solo entre paginas seguidas.
mirar-calco.
    move 0 to calco-copiado calco-nivel
    if pedidas-n < 2 or llamada-n not = 1 or capa-n not = 0
            or calco-fallos > 2 or calco-en = pedida-i
            or cuenta-direccion = 0 or partes-n > 1 or reparto-hecho not = 0
            or filas-fondo not = 0 or fino > 1 or hoja-comun = 1
            or eg-mascara not = 0 or eg-suave not = 0 or eg-grande = 1
            or modo-medio = 1 or total-bytes > calco-tope
        exit paragraph
    end-if
    move pedida-i to calco-en
    if calco-dic = stream-dic and calco-recursos = recursos-pos
            and calco-ancho = ancho-px and calco-bytes = total-bytes
            and calco-eg = eg
        call "memcmp" using by value hoja-puntero calco-antes-puntero
            total-bytes returning calco-igual
        if calco-igual = 0
            move calco-despues(1:total-bytes) to lienzo-texto(1:total-bytes)
            add calco-bordes to fino-bordes
            add calco-figuras to fino-figuras
            move 1 to calco-copiado
            exit paragraph
        end-if
    end-if
    if calco-dic not = 0
        add 1 to calco-fallos
    end-if
    move 0 to calco-dic
    if pedida-i >= pedidas-n
        exit paragraph
    end-if
    if calco-antes-puntero = null or calco-bytes not = total-bytes
        call "free" using by value calco-antes-puntero
        compute calco-cuanto = total-bytes * 2
        call "malloc" using by value calco-cuanto
            returning calco-antes-puntero
        if calco-antes-puntero = null
            move 9 to calco-fallos
            exit paragraph
        end-if
        set address of calco-antes to calco-antes-puntero
        set address of calco-despues to address of calco-antes(total-bytes + 1:1)
    end-if
    move total-bytes to calco-bytes
    move ancho-px to calco-ancho
    move eg to calco-eg
    move recursos-pos to calco-recursos
    move fino-bordes to calco-bordes
    move fino-figuras to calco-figuras
    move lienzo-texto(1:total-bytes) to calco-antes(1:total-bytes)
    move llamada-n to calco-nivel.

guardar-calco.
    move 0 to calco-nivel
    if partes-n > 1 or reparto-hecho not = 0
        exit paragraph
    end-if
    compute calco-bordes = fino-bordes - calco-bordes
    compute calco-figuras = fino-figuras - calco-figuras
    move lienzo-texto(1:total-bytes) to calco-despues(1:total-bytes)
    move stream-dic to calco-dic.

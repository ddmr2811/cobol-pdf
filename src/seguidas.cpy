*> ============================================ Paginas seguidas
pedir-cuenta.
    call "mmap" using by value sin-puntero cuenta-tamano 3
        mapa-compartido -1 cero-largo returning cuenta-puntero
    if cuenta-direccion = -1
        move 0 to cuenta-direccion
    end-if
    if cuenta-direccion not = 0
        set address of cuenta to cuenta-puntero
    end-if.

apuntar-hechas.
    if cuenta-direccion not = 0
        move hechas-aqui to cuenta-hechas
    end-if.

*> El hijo ha acabado, bien o mal, en la pagina apuntada.
mirar-hechas.
    if cuenta-direccion not = 0
        move cuenta-hechas to pedida-i
        move pedida(pedida-i) to pagina-pedida
    end-if.

paginas-seguidas.
    move nodo-pos to paginas-arbol
    perform una-pagina
    perform mirar-si-seguir
    perform until se-puede-seguir = 0
        add 1 to pedida-i
        move pedida-i to hechas-aqui
        perform apuntar-hechas
        move pedida(pedida-i) to pagina-pedida
        perform olvidar-pagina
        perform una-pagina
        perform mirar-si-seguir
    end-perform.

*> Texto, trazos y formas, sin avisos ni reparto entre nucleos.
mirar-si-seguir.
    move 0 to se-puede-seguir
    if cuenta-direccion = 0 or pedida-i >= pedidas-n
            or reparto-hecho not = 0 or hoja-comun not = 0 or fr-esperas > 0
            or pl-usado = 1
            or avisos-n > 0 or hay-capas = 1 or mezcla-rara = 1
            or pat-n > 0 or losas-n > 0 or ped-n > 0 or deg-n > 0
            or ih-n > 0 or suave-n > 0 or fn-n > 0 or type3-n > 0
            or linea-dic > 0 or base-grande = 1 or eg-grande = 1
            or modo-medio = 1 or fr-forzar = 1 or fino-forzado > 0
            or capa-color(1) not = null or malla-puntero not = null
        exit paragraph
    end-if
    if fuente-n > max-fuentes / 2 or contorno-n > max-contorno / 2
            or hecha-n > 30000 or zona-fin > doc-largo + 200000000
        exit paragraph
    end-if
    move 1 to se-puede-seguir.

*> Deja todo como antes de la primera, menos lo que vale para cualquiera.
olvidar-pagina.
    move paginas-arbol to nodo-pos
    move 0 to hay-caja hay-recorte giro-pagina recursos-pos recursos-padre
        tolerante cursor-n marca-n oculto-desde eg-n eg-base llamada-n
        llamadas-hechas espera-n hay-nombre num-ops recorte-pendiente recorte-texto ruta-n
        regla-par en-texto fr-larga capa-n sin-capa calada-ya aislada-ya
        forma-ya fino-bordes fino-figuras grosor-fondo
    move 1 to visible destino pintura fino grano
    move 255 to pinta-alfa
    move -1 to cir-medio
    move low-values to recorte-ultimo
    move zona-fin to lim
    move x"010203" to fila-color-rgb
    call "free" using by value mascaras-puntero.

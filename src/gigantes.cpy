*> ================================================== Imagenes gigantes
*> Un proceso descomprime y los demas deshacen los filtros y reducen. La
*> memoria se reparte en huecos con unas cuantas filas cada uno. El corte se
*> hace donde el filtro de la fila no mira a la anterior; si no lo hay, el
*> trozo espera a que acabe el que va delante.

*> Entra con el stream localizado. ima-gigante = 1 si la imagen va por aqui.
mirar-gigante.
    if num-filtros not = 1 or ima-bits not = 8 or cifrado = 1
            or img-recta = 0 or img-fino > 0
        exit paragraph
    end-if
    if filtro(1) not = "FlateDecode" and filtro(1) not = "Fl"
        exit paragraph
    end-if
    compute ima-fila = ima-w * ima-nc
    compute ima-necesita = ima-fila * ima-h
    if ima-necesita < gi-umbral or ima-w < 2 * img-tw or ima-h < 2 * img-th
            or img-tw > 8192 or img-th > 8192
            or img-tw * img-th > 4 * total-px + 1000000
        exit paragraph
    end-if
    if ima-esp > 0
        if es-tipo(ima-esp) = 5
            exit paragraph
        end-if
    end-if
    move 1 to filtro-i
    perform leer-parametros
    move stream-dic to dic-pos
    move 0 to gi-png
    if predictor > 1
        if predictor < 10 or colores not = ima-nc or columnas not = ima-w
                or bits-componente not = 8
            exit paragraph
        end-if
        move 1 to gi-png
    end-if
    move 1 to ima-gigante.

*> Sustituye a remuestrear-canal para los gi-canales canales de la imagen.
*> El canal c del punto p queda en tx(gi-destino + c + p * gi-canales).
reducir-gigante.
    move ima-w to re-w
    move ima-h to re-h
    move ima-rw to re-tw
    move ima-rh to re-th
    move gi-canales to re-paso
    perform preparar-ejes
    perform repartir-filas-gigante
    compute gi-paso = ima-fila + gi-png
    compute gi-filas = 8000000 / gi-paso + 8
    if gi-filas > ima-h
        move ima-h to gi-filas
    end-if
    compute gi-trozo = gi-filas * gi-paso
    compute gi-n = re-tw * gi-canales
    compute gi-sumas-n = (function integer(gi-filas * 2 * re-th / re-h) + 4)
        * gi-n
    perform contar-nucleos
    compute gi-obreros = nucleos - 1
    if gi-obreros > max-obreros
        move max-obreros to gi-obreros
    end-if
    if partes-n > 1
        move 0 to gi-obreros
    end-if
    compute gi-huecos-n = gi-obreros + 3
    compute gi-margen = 64 + gi-paso + gi-historia + 64
    compute gi-hueco-largo = (function integer((gi-margen + gi-trozo
        + gi-exceso + gi-paso + gi-sumas-n * 8) / 65536) + 1) * 65536
    compute gi-largo = gi-hueco-largo * gi-huecos-n
    call "mmap" using by value sin-puntero gi-largo 3 mapa-compartido -1
        cero-largo returning gi-puntero
    if gi-direccion = -1 or gi-direccion = 0
        move "no hay memoria para la imagen" to fallo-detalle
        perform fallo-sistema
    end-if
    compute gi-cuantos = gi-n * re-th
    move 8 to reserva
    call "calloc" using by value gi-cuantos reserva returning puntero
    set address of gi-totales to puntero
    set address of gi-totales-r to puntero
    perform abrir-entrada-gigante
    set gi-zona-antes to address of zona
    set address of zona to gi-puntero
    move 0 to gi-previo
    if gi-obreros > 0
        perform crear-obreros
    end-if
    perform recorrer-gigante
    if gi-obreros > 0
        perform despedir-obreros
    end-if
    set address of zona to gi-zona-antes
    call "munmap" using by value gi-puntero gi-largo
    if stream-lejano = 1
        call "munmap" using by value gi-mapa gi-mapa-largo
    end-if
    perform varying ca-i from 1 by 1 until ca-i > gi-canales
        compute re-q = gi-destino + ca-i
        move gi-canales to re-tpaso
        perform varying re-r from 1 by 1 until re-r > re-th
            compute gi-s = (re-r - 1) * gi-n + (ca-i - 1) * re-tw
            perform re-tw times
                add 1 to gi-s
                move gi-total(gi-s) to re-suma
                perform poner-muestra
            end-perform
        end-perform
    end-perform
    call "free" using by value puntero.

repartir-filas-gigante.
    move 1 to gi-i
    perform varying re-r from 1 by 1 until re-r > re-th
        perform eje-n(2 re-r) times
            move re-r to gi-fila-r(gi-i)
            move 4096 to gi-fila-peso(gi-i)
            add 1 to gi-i
        end-perform
        if eje-f(2 re-r) > 0
            move re-r to gi-fila-r(gi-i)
            move eje-f(2 re-r) to gi-fila-peso(gi-i)
            add 1 to gi-i
        end-if
    end-perform.

*> Los datos estan en el documento o, si no se cargaron, en el fichero.
abrir-entrada-gigante.
    compute gi-ent-quedan = datos-fin - datos-ini + 1
    if stream-lejano = 0
        set address of gi-entradas to address of doc(datos-ini:1)
        exit paragraph
    end-if
    compute gi-mapa-ini = function integer((datos-ini - 1) / 65536) * 65536
    compute gi-mapa-largo = datos-fin - gi-mapa-ini
    call "mmap" using by value sin-puntero gi-mapa-largo 1 2 fichero-num
        gi-mapa-ini returning gi-mapa
    if gi-mapa-direccion = -1 or gi-mapa-direccion = 0
        move "no se puede leer el fichero" to fallo-detalle
        perform fallo-sistema
    end-if
    set address of gi-entradas to gi-mapa
    compute gi-desde = datos-ini - gi-mapa-ini
    set address of gi-entradas to address of gi-entradas(gi-desde:1).

*> Si no se pueden crear, sigue solo.
crear-obreros.
    call "pipe" using by reference gi-tuberia-pide returning gi-i
    if gi-i not = 0
        move 0 to gi-obreros
        exit paragraph
    end-if
    call "pipe" using by reference gi-tuberia-hecho returning gi-i
    if gi-i not = 0
        move 0 to gi-obreros
        exit paragraph
    end-if
    move low-values to gi-ocupados
    perform varying gi-obrero from 1 by 1 until gi-obrero > gi-obreros
        call "CBL_GC_FORK" returning proceso
        if proceso = 0
            move 30 to avisos-n
            perform trabajar-de-obrero
        end-if
        if proceso < 0
            compute gi-obreros = gi-obrero - 1
        else
            move proceso to gi-hijo(gi-obrero)
        end-if
    end-perform
    call "close" using by value gi-hecho-escribe.

trabajar-de-obrero.
    call "close" using by value gi-pide-escribe
    perform forever
        move 0 to gi-hueco
        call "read" using by value gi-pide-lee by reference gi-hueco
            by value uno-largo returning gi-leidos
        if gi-leidos not = 1 or gi-hueco = 0
            exit perform
        end-if
        perform hacer-trozo
        call "write" using by value gi-hecho-escribe
            by reference gi-hueco by value uno-largo returning gi-leidos
    end-perform
    move 0 to return-code
    stop run.

despedir-obreros.
    move 0 to gi-hueco
    perform gi-obreros times
        call "write" using by value gi-pide-escribe by reference gi-hueco
            by value uno-largo returning gi-leidos
    end-perform
    move 0 to peor-codigo
    perform varying gi-obrero from 1 by 1 until gi-obrero > gi-obreros
        move 0 to estado-hijo
        call "waitpid" using by value gi-hijo(gi-obrero)
            by reference estado-hijo by value 0
        if estado-hijo not = 0
            move 4 to peor-codigo
        end-if
    end-perform
    call "close" using by value gi-pide-lee
    call "close" using by value gi-pide-escribe
    call "close" using by value gi-hecho-lee
    if peor-codigo > 0
        move "el dibujo no ha terminado" to fallo-detalle
        perform fallo-sistema
    end-if.

*> Espera un trozo hecho, recoge sus sumas y deja libre su hueco. Si un obrero
*> muere, su trozo no llega nunca: cada segundo se mira si siguen todos.
esperar-trozo.
    move gi-hecho-lee to gi-aviso-de
    move 1 to gi-aviso-que
    move 0 to gi-i
    perform until gi-i not = 0
        call "poll" using by reference gi-aviso by value uno-largo
            by value 1000 returning gi-i
        if gi-i = 0
            perform varying gi-obrero from 1 by 1
                    until gi-obrero > gi-obreros
                move 0 to estado-hijo
                call "waitpid" using by value gi-hijo(gi-obrero)
                    by reference estado-hijo by value 1 returning proceso
                if proceso not = 0
                    move "el dibujo no ha terminado" to fallo-detalle
                    perform fallo-sistema
                end-if
            end-perform
        end-if
    end-perform
    move 0 to gi-hueco
    call "read" using by value gi-hecho-lee by reference gi-hueco
        by value uno-largo returning gi-leidos
    if gi-leidos not = 1 or gi-hueco = 0
        move "el dibujo no ha terminado" to fallo-detalle
        perform fallo-sistema
    end-if
    perform recoger-trozo.

recoger-trozo.
    perform situar-hueco
    move 0 to gi-ocupado(gi-hueco)
    compute gi-s = (fi-r - 1) * gi-n
    compute gi-t = fi-rs * gi-n
    perform varying gi-u from 1 by 1 until gi-u > gi-t
        add 1 to gi-s
        set gi-total-r(gi-s) to address of
            en-nada(gi-total(gi-s) + gi-suma(gi-u) + 1)
    end-perform.

*> La ficha de gi-hueco, sus sumas, y en gi-base su primera fila.
situar-hueco.
    compute gi-base = (gi-hueco - 1) * gi-hueco-largo + 1
    set address of ficha to address of doc(gi-base:1)
    compute gi-pos = gi-base + gi-hueco-largo - gi-sumas-n * 8
    set address of gi-sumas to address of doc(gi-pos:1)
    set address of gi-sumas-r to address of doc(gi-pos:1)
    add gi-margen to gi-base.

recorrer-gigante.
    move 1 to gi-hueco gi-modo
    move low-values to gi-ocupados
    move 1 to gi-ocupado(1)
    perform situar-hueco
    move gi-base to gi-sal-ini
    move 0 to gi-y gi-termina gi-depende gi-salido
    perform until gi-termina = 1
        perform llenar-trozo
        perform cortar-trozo
        if gi-depende = 1
            perform traer-fila-previa
        end-if
        perform situar-hueco
        move gi-y to fi-y
        move gi-corte to fi-filas
        move gi-depende to fi-depende
        move 0 to gi-depende
        if gi-termina = 0
            perform pasar-al-siguiente
        end-if
        move gi-hueco to gi-previo
        if gi-obreros > 0
            call "write" using by value gi-pide-escribe
                by reference gi-hueco by value uno-largo returning gi-leidos
        else
            perform hacer-trozo
            perform recoger-trozo
        end-if
        add gi-corte to gi-y
        if gi-termina = 0
            move gi-otro to gi-hueco
            perform situar-hueco
        end-if
    end-perform
    if gi-obreros > 0
        perform varying gi-otro from 1 by 1 until gi-otro > gi-huecos-n
            perform until gi-ocupado(gi-otro) = 0
                perform esperar-trozo
            end-perform
        end-perform
    end-if.

*> Descomprime hasta tener gi-trozo octetos desde gi-base.
llenar-trozo.
    compute gi-meta = gi-base + gi-trozo
    compute gi-sal-max = gi-meta + gi-exceso
    move gi-salido to gi-hist
    if gi-hist > gi-historia
        move gi-historia to gi-hist
    end-if
    move gi-sal-ini to gi-sal-fin
    subtract 1 from gi-sal-fin
    if gi-sal-ini < gi-meta
        move 1 to gi-ent-ini
        move gi-ent-quedan to gi-ent-fin
        if gi-ent-fin > 2000000000
            move 2000000000 to gi-ent-fin
        end-if
        call "inflar" using gi-entradas zona gi-ent-ini gi-ent-fin gi-sal-ini
            gi-sal-max gi-sal-fin estado gi-modo gi-meta gi-hist
            pl-corte-inflar
        if estado not = 0
            move "datos Flate danados en una imagen" to fallo-detalle
            perform avisar
        end-if
        if gi-modo = 3 or estado not = 0
            move 1 to gi-termina
        else
            compute gi-ent-quedan = gi-ent-quedan - gi-ent-ini + 1
            set address of gi-entradas to address of gi-entradas(gi-ent-ini:1)
        end-if
        compute gi-salido = gi-salido + gi-sal-fin - gi-sal-ini + 1
    end-if.

*> gi-corte: filas de este trozo. Lo demas pasa al siguiente.
cortar-trozo.
    compute gi-filas = (gi-sal-fin + 1 - gi-base) / gi-paso
    if gi-y + gi-filas >= ima-h
        compute gi-filas = ima-h - gi-y
        move 1 to gi-termina
    end-if
    move gi-filas to gi-corte
    move 0 to gi-sin-corte
    if gi-png = 0 or gi-termina = 1
        exit paragraph
    end-if
    compute gi-pos = gi-base + gi-filas * gi-paso
    if gi-pos > gi-sal-fin
        subtract gi-paso from gi-pos
        subtract 1 from gi-corte
    end-if
    perform until gi-corte < 1
        if doc-byte(gi-pos) < 2
            exit perform
        end-if
        subtract gi-paso from gi-pos
        subtract 1 from gi-corte
    end-perform
    if gi-corte < 1
        move gi-filas to gi-corte
        move 1 to gi-sin-corte
    end-if.

*> Ningun corte limpio: hace falta la ultima fila del trozo de delante.
traer-fila-previa.
    move gi-hueco to gi-otro
    if gi-obreros > 0
        perform until gi-ocupado(gi-previo) = 0
            perform esperar-trozo
        end-perform
    end-if
    move gi-previo to gi-hueco
    perform situar-hueco
    compute gi-desde = gi-base + (fi-filas - 1) * gi-paso
    move gi-otro to gi-hueco
    perform situar-hueco
    compute gi-pos = gi-base - gi-margen + 64
    move doc(gi-desde:gi-paso) to doc(gi-pos:gi-paso).

*> Copia lo que sobra, y lo que el descompresor necesita recordar.
pasar-al-siguiente.
    move gi-sin-corte to gi-depende
    move gi-hueco to gi-previo
    move gi-base to gi-base-otra
    move 0 to gi-otro
    perform until gi-otro > 0
        perform varying gi-hueco from 1 by 1 until gi-hueco > gi-huecos-n
            if gi-ocupado(gi-hueco) = 0
                move gi-hueco to gi-otro
                exit perform
            end-if
        end-perform
        if gi-otro = 0
            perform esperar-trozo
        end-if
    end-perform
    move gi-otro to gi-hueco
    move 1 to gi-ocupado(gi-otro)
    perform situar-hueco
    compute gi-pos = gi-base-otra + gi-corte * gi-paso
    compute gi-desde = gi-sal-fin + 1 - function min(gi-historia gi-salido)
    if gi-desde > gi-pos
        move gi-pos to gi-desde
    end-if
    compute gi-cuantos = gi-sal-fin + 1 - gi-desde
    compute gi-sal-ini = gi-base + gi-sal-fin + 1 - gi-pos
    compute gi-pos = gi-base - gi-pos + gi-desde
    if gi-cuantos > 0
        move doc(gi-desde:gi-cuantos) to doc(gi-pos:gi-cuantos)
    end-if
    move gi-previo to gi-hueco
    perform situar-hueco.

*> Lo que hace cada obrero con el trozo gi-hueco.
hacer-trozo.
    perform situar-hueco
    move 0 to fi-rs
    move 1 to fi-r
    if fi-filas < 1
        exit paragraph
    end-if
    move gi-fila-r(fi-y + 1) to fi-r
    compute fi-rs = gi-fila-r(fi-y + fi-filas) - fi-r + 2
    if fi-r + fi-rs - 1 > re-th
        compute fi-rs = re-th - fi-r + 1
    end-if
    perform varying gi-s from 1 by 1 until gi-s > fi-rs * gi-n
        move 0 to gi-suma(gi-s)
    end-perform
    move 0 to fa-fila paeth-lento
    if fi-depende = 1
        compute fa-fila = gi-base - gi-margen + 64 + 1
    end-if
    move gi-base to gi-pos
    perform varying gi-fila-i from 1 by 1 until gi-fila-i > fi-filas
        if gi-png = 1
            move doc-byte(gi-pos) to linea-filtro
            add 1 to gi-pos
            move gi-pos to fe-pos fs-pos
            move ima-fila to fila-largo
            move gi-canales to punto-octetos
            perform deshacer-fila-png
            move gi-pos to fa-fila
        end-if
        compute gi-fila-y = fi-y + gi-fila-i
        move gi-fila-peso(gi-fila-y) to gi-peso
        perform varying ca-i from 1 by 1 until ca-i > gi-canales
            compute re-ini = gi-pos + ca-i - 1
            perform hacer-fila
            compute gi-s = (gi-fila-r(gi-fila-y) - fi-r) * gi-n
                + (ca-i - 1) * re-tw
            perform varying re-c from 1 by 1 until re-c > re-tw
                add 1 to gi-s
                set gi-suma-r(gi-s) to address of
                    en-nada(gi-suma(gi-s) + fila-h(re-c) * gi-peso + 1)
            end-perform
            if gi-peso < 4096 and gi-fila-r(gi-fila-y) < re-th
                compute gi-resto = 4096 - gi-peso
                compute gi-s = gi-s - re-tw + gi-n
                perform varying re-c from 1 by 1 until re-c > re-tw
                    add 1 to gi-s
                    set gi-suma-r(gi-s) to address of
                        en-nada(gi-suma(gi-s) + fila-h(re-c) * gi-resto + 1)
                end-perform
            end-if
        end-perform
        add ima-fila to gi-pos
    end-perform.

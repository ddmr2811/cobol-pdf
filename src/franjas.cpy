*> ================================= Contenidos muy largos: por franjas
*> Se llama entre dos ordenes, sin figura ni texto a medias. Al volver, el
*> contenido se ha dibujado entero o, si no se podia, cada proceso sigue con
*> sus filas alternas.
mirar-franjas.
    if fr-larga = 1 and lim not = fr-larga-fin
        exit paragraph
    end-if
    move 0 to fr-larga
    if reparto-hecho = 1 or filas-fondo > 0 or fr-esperas > 20000
            or lim - lugar < fr-minimo or eg-grande = 1
            or eg-n > max-guardados
        exit paragraph
    end-if
    move 1 to fr-larga
    move lim to fr-larga-fin
    add 1 to fr-esperas
    if fr-esperas > 1 and ruta-n = 0 and en-texto = 0 and recorte-texto = 0
            and recorte-pendiente = 0
        move 99999 to fr-esperas
        move 0 to fr-larga
        perform contar-nucleos
        perform soltar-aplazado
        if nucleos > 1
            perform dividir-en-franjas
        end-if
    end-if.

dividir-en-franjas.
    move lugar to fr-vuelta
    move lim to fr-fin
    perform cortar-contenido
    if fr-tramos < 2
        exit paragraph
    end-if
    perform cortar-pagina
    perform reservar-apuntes
    if fr-puntero = null
        exit paragraph
    end-if
    perform guardar-comienzo
    move 1 to reparto-hecho
    perform dividir-pagina
    call "close" using by value fr-tramos-escribe
    call "close" using by value fr-franjas-escribe
    if partes-n > 1
        move 1 to fr-apuntando
        perform apuntar-tramos
        move 0 to fr-apuntando
        perform esperar-a-todos
    end-if
    if partes-n > 1
        perform mirar-si-conviene
        if fr-mal = 0
            perform dibujar-franjas
        else
            perform volver-al-comienzo
            move fr-vuelta to lugar
            move fr-fin to lim
        end-if
    end-if
    call "close" using by value fr-tramos-lee
    call "close" using by value fr-franjas-lee
    call "close" using by value fr-hecho-lee
    call "close" using by value fr-hecho-escribe
    call "close" using by value fr-sigue-lee
    call "close" using by value fr-sigue-escribe
    call "munmap" using by value fr-puntero fr-largo.

*> Cortes detras de una orden que cierra algo. Si el corte cae en mal sitio,
*> se nota al leer el tramo anterior.
cortar-contenido.
    compute fr-tramos = function min(max-tramos function max(8 nucleos * 4))
    compute fr-tope-pos = (fr-fin - fr-vuelta) / 200
    if fr-tramos > fr-tope-pos
        move fr-tope-pos to fr-tramos
    end-if
    move lugar to fr-corte(1)
    move 1 to fr-j
    perform varying fr-i from 2 by 1 until fr-i > fr-tramos
        compute fr-pos = fr-vuelta
            + (fr-fin - fr-vuelta) / fr-tramos * (fr-i - 1)
        if fr-pos > fr-corte(fr-j) + 20
            perform buscar-corte
            if fr-pos > 0
                add 1 to fr-j
                move fr-pos to fr-corte(fr-j)
            end-if
        end-if
    end-perform
    move fr-j to fr-tramos
    compute fr-corte(fr-tramos + 1) = fr-fin + 1.

buscar-corte.
    move fr-pos to fr-prueba
    compute fr-tope-pos = function min(fr-fin - 10 fr-pos + 5000
        fr-pos + (fr-fin - fr-vuelta) / fr-tramos / 2)
    move 1 to fr-solo-q
    perform buscar-corte-hasta
    if fr-pos = 0
        move fr-prueba to fr-pos
        compute fr-tope-pos = function min(fr-fin - 10 fr-pos + 100000)
        move 0 to fr-solo-q
        perform buscar-corte-hasta
    end-if.

*> Lo mejor es detras de un Q, donde el estado suele ser el de partida.
buscar-corte-hasta.
    perform until fr-pos > fr-tope-pos
        if doc(fr-pos:1) = " " or doc(fr-pos:1) = x"0A"
            move 0 to fr-k
            evaluate true
                when doc(fr-pos + 1:1) = "Q"
                    move 2 to fr-k
                when fr-solo-q = 1
                    continue
                when doc(fr-pos + 1:2) = "ET" or doc(fr-pos + 1:2) = "re"
                    move 3 to fr-k
                when doc(fr-pos + 1:1) = "f" or doc(fr-pos + 1:1) = "S"
                        or doc(fr-pos + 1:1) = "h" or doc(fr-pos + 1:1) = "n"
                    move 2 to fr-k
            end-evaluate
            if fr-k > 0
                if doc(fr-pos + fr-k:1) = " "
                        or doc(fr-pos + fr-k:1) = x"0A"
                    perform mirar-comentario
                    if fr-k > 0
                        add fr-k to fr-pos
                        exit paragraph
                    end-if
                end-if
            end-if
        end-if
        add 1 to fr-pos
    end-perform
    move 0 to fr-pos.

mirar-comentario.
    perform varying fr-e from 0 by 1 until fr-e > 300
        if doc(fr-pos - fr-e:1) = x"0A" or fr-pos - fr-e <= fr-vuelta
            exit perform
        end-if
        if doc(fr-pos - fr-e:1) = "%"
            move 0 to fr-k
            exit perform
        end-if
    end-perform.

cortar-pagina.
    compute fr-n = function min(max-franjas nucleos * 4 alto-px / 16)
    if fr-n < 2
        move 2 to fr-n
    end-if
    perform varying fr-b from 1 by 1 until fr-b > fr-n + 1
        compute fr-fila(fr-b) = alto-px * (fr-b - 1) / fr-n
    end-perform
    perform varying fr-b from 1 by 1 until fr-b > fr-n
        perform varying fr-i from fr-fila(fr-b) by 1
                until fr-i >= fr-fila(fr-b + 1)
            move fr-b to fr-banda-de(fr-i + 1)
        end-perform
    end-perform.

*> Cada tramo tiene su parte de los apuntes. Las tuberias reparten tramos y
*> franjas: quien lee un octeto se queda con ese numero.
reservar-apuntes.
    move null to fr-puntero
    compute fr-cabida = function min(2000000
        function max(20000 (fr-fin - fr-vuelta) / fr-tramos / 20))
    compute fr-largo = function length(fr-comun)
        + fr-cabida * fr-tramos * 12
    call "pipe" using by reference fr-tuberia-tramos returning fr-i
    if fr-i = 0
        call "pipe" using by reference fr-tuberia-franjas returning fr-i
    end-if
    if fr-i = 0
        call "pipe" using by reference fr-tuberia-hecho returning fr-i
    end-if
    if fr-i = 0
        call "pipe" using by reference fr-tuberia-sigue returning fr-i
    end-if
    if fr-i not = 0
        exit paragraph
    end-if
    call "mmap" using by value sin-puntero fr-largo 3
        mapa-compartido -1 cero-largo returning fr-puntero
    if fr-direccion = -1 or fr-direccion = 0
        move null to fr-puntero
        exit paragraph
    end-if
    set address of fr-comun to fr-puntero
    compute fr-pos = fr-direccion + function length(fr-comun)
    move fr-pos to ahi-64
    set address of fr-apuntes to ahi-p
    perform varying fr-s from 1 by 1 until fr-s > fr-tramos
        call "write" using by value fr-tramos-escribe
            by reference fr-s by value uno-largo returning fr-leidos
    end-perform
    perform varying fr-b from 1 by 1 until fr-b > fr-n
        call "write" using by value fr-franjas-escribe
            by reference fr-b by value uno-largo returning fr-leidos
    end-perform.

guardar-comienzo.
    move eg to fr-eg
    move matriz-linea to fr-ml
    move matriz-texto to fr-mt
    move eg-n to fr-eg-n
    move pila-estados(1:fr-pila-largo) to fr-pila
    move marca-n to fr-marca-n
    move oculto-desde to fr-oculto
    move op-nombre-previo to fr-previo
*>  Como tras un q: las mascaras que ya hay no se tocan.
    move eg-mascara-tope to eg-mascara-base
    move 0 to eg-mascara-libre
    move eg to fr-eg-ahora.

volver-al-comienzo.
    move fr-eg-ahora to eg
    move fr-ml to matriz-linea
    move fr-mt to matriz-texto
    move fr-eg-n to eg-n
    move fr-pila to pila-estados(1:fr-pila-largo)
    move fr-marca-n to marca-n
    move fr-oculto to oculto-desde
    move fr-previo to op-nombre-previo
    move 0 to ruta-n recorte-pendiente recorte-texto num-ops hay-nombre
        en-texto.

*> El primero vigila a los demas: si uno muere, sigue solo. El octeto que va
*> por la tuberia asegura que lo apuntado antes ya se ve.
esperar-a-todos.
    if parte > 0
        call "write" using by value fr-hecho-escribe
            by reference fr-s by value uno-largo returning fr-leidos
        move 1 to fr-listo(parte + 1)
        call "getppid" returning fr-padre
        perform until fr-listo(1) = 2
            call "usleep" using by value 300
            call "getppid" returning fr-padre-ahora
            if fr-padre-ahora not = fr-padre
                stop run
            end-if
        end-perform
        call "read" using by value fr-sigue-lee by reference fr-s
            by value uno-largo returning fr-leidos
        exit paragraph
    end-if
    move 0 to fr-listos
    perform until fr-listos = partes-n
        move 1 to fr-listos
        perform varying parte-i from 1 by 1 until parte-i >= partes-n
            if fr-listo(parte-i + 1) = 1
                add 1 to fr-listos
            else
                move 0 to estado-hijo
                call "waitpid" using by value hijo(parte-i)
                    by reference estado-hijo by value 1 returning proceso
                if proceso not = 0
                    perform quedarse-solo
                    exit paragraph
                end-if
            end-if
        end-perform
        if fr-listos < partes-n
            call "usleep" using by value 300
        end-if
    end-perform
    perform varying parte-i from 1 by 1 until parte-i >= partes-n
        call "read" using by value fr-hecho-lee by reference fr-s
            by value uno-largo returning fr-leidos
    end-perform
    perform varying parte-i from 1 by 1 until parte-i >= partes-n
        call "write" using by value fr-sigue-escribe by reference fr-s
            by value uno-largo returning fr-leidos
    end-perform
    move 2 to fr-listo(1).

quedarse-solo.
    perform parar-partes
    perform varying parte-i from 1 by 1 until parte-i > 4100
        move 1 to fila-mia(parte-i)
    end-perform
    perform volver-al-comienzo
    move fr-vuelta to lugar
    move fr-fin to lim.

*> Todos ven los mismos datos y deciden lo mismo.
mirar-si-conviene.
    move 0 to fr-mal fr-suma
    perform varying fr-s from 1 by 1 until fr-s > fr-tramos
        if fr-estado(fr-s) not = 1
            move 1 to fr-mal
        end-if
        add fr-octetos(fr-s) to fr-suma
    end-perform
    if fr-suma > (fr-fin - fr-vuelta) * partes-n * 0.6 and fr-forzar = 0
        move 1 to fr-mal
    end-if.

dibujar-franjas.
    move low-values to fr-filas-mias
    perform forever
        move 0 to fr-b
        call "read" using by value fr-franjas-lee by reference fr-b
            by value uno-largo returning fr-leidos
        if fr-leidos not = 1
            exit perform
        end-if
        perform dibujar-franja
    end-perform
    move fr-filas-mias to filas-tabla
    move fr-fin to lim
    compute lugar = fr-fin + 1.

dibujar-franja.
    move fr-filas-mias to filas-tabla
    perform varying fr-i from fr-fila(fr-b) by 1
            until fr-i >= fr-fila(fr-b + 1)
        move 1 to fila-mia(fr-i + 1)
    end-perform
    move filas-tabla to fr-filas-mias
    move low-values to filas-tabla
    perform varying fr-i from fr-fila(fr-b) by 1
            until fr-i >= fr-fila(fr-b + 1)
        move 1 to fila-mia(fr-i + 1)
    end-perform
    perform volver-al-comienzo
    move 1 to apl-por-franjas
    move llamada-n to apl-llamada
    perform varying fr-s from 1 by 1 until fr-s > fr-tramos
        move fr-cab(fr-s fr-b) to fr-e
        perform until fr-e = 0
            move ap-ini(fr-e) to lugar
            compute lim = ap-fin(fr-e) - 1
            move ap-sig(fr-e) to fr-e
            perform interpretar
        end-perform
    end-perform
    move 0 to apl-por-franjas
    perform soltar-aplazado.

*> ------------------------------------------------ Apuntar lo que se lee
apuntar-tramos.
    perform forever
        move 0 to fr-s
        call "read" using by value fr-tramos-lee by reference fr-s
            by value uno-largo returning fr-leidos
        if fr-leidos not = 1
            exit perform
        end-if
        perform apuntar-un-tramo
    end-perform.

apuntar-un-tramo.
    perform volver-al-comienzo
    move 0 to fr-mal fr-ap-octetos fr-orden fr-pendiente
    compute fr-ap-n = fr-cabida * (fr-s - 1)
    compute fr-ap-tope = fr-cabida * fr-s
    perform varying fr-b from 1 by 1 until fr-b > fr-n
        move 0 to fl-cab(fr-b) fl-cola(fr-b) fl-orden(fr-b)
    end-perform
    perform varying fr-cl from 1 by 1 until fr-cl > fr-clases-n
        move 0 to cl-orden(fr-cl)
    end-perform
    move 0 to sub-hay fig-hay fig-todas fr-grosor-puesto fr-forma-puesta
    move -1 to alt-grosor-visto
    if fr-s > 1
        move 1 to fig-todas
        move 0 to eg-fuente
    else
        move 1 to fr-grosor-puesto fr-forma-puesta
    end-if
*>  Lo que restaura un Q de antes del tramo si se conoce.
    perform varying fr-i from 1 by 1 until fr-i > eg-n
        move 1 to gu-grosor(fr-i) gu-forma(fr-i)
    end-perform
    move low-values to tx-medida
    perform preparar-alturas
    move fr-corte(fr-s) to lugar
    compute lim = fr-corte(fr-s + 1) - 1
    move fr-corte(fr-s) to fr-orden-fin
    perform until fr-mal > 0
        perform leer-token
        evaluate true
            when es-numero
                move 1 to fr-pendiente
                if num-ops < 40
                    add 1 to num-ops
                    move tok-num to operando(num-ops)
                end-if
            when es-palabra
                move fr-orden-fin to fr-orden-ini
                move lugar-corto to fr-orden-fin
                perform apuntar-orden
                move 0 to num-ops fr-pendiente
            when es-nombre
                move 1 to fr-pendiente
                move op-nombre to op-nombre-previo
                move tok-texto to op-nombre
                move 1 to hay-nombre
            when es-lista-abre
                move 1 to fr-pendiente
                move lugar to lista-ini
                move 0 to tx-letras tx-alcance
                perform until es-lista-cierra or es-fin
                    perform leer-token
                    if es-cadena
                        add cad-largo to tx-letras
                    end-if
                    if es-numero
                        if tok-num < 0
                            subtract tok-num from tx-alcance
                        else
                            add tok-num to tx-alcance
                        end-if
                    end-if
                end-perform
                if es-fin
                    move 2 to fr-mal
                end-if
                move spaces to tok-tipo
            when es-dic-abre
                move 1 to fr-pendiente
                move 1 to nivel
                perform until nivel = 0 or es-fin
                    perform leer-token
                    if es-dic-abre
                        add 1 to nivel
                    end-if
                    if es-dic-cierra
                        subtract 1 from nivel
                    end-if
                end-perform
                if es-fin
                    move 2 to fr-mal
                end-if
            when es-cadena
                move 1 to fr-pendiente
            when es-fin
                exit perform
            when other
                move 3 to fr-mal
        end-evaluate
    end-perform
    if fr-mal = 0
        perform cerrar-tramo
    end-if
    perform varying fr-b from 1 by 1 until fr-b > fr-n
        move fl-cab(fr-b) to fr-cab(fr-s fr-b)
    end-perform
    move fr-ap-octetos to fr-octetos(fr-s)
    if fr-mal = 0
        move 1 to fr-estado(fr-s)
    else
        move fr-mal to fr-estado(fr-s)
        add 100 to fr-estado(fr-s)
    end-if.

*> El tramo siguiente empezo suponiendo que nada de esto cambiaba.
cerrar-tramo.
    if sub-hay = 1
        perform medir-trazo
        move alt-margen-trazo to alt-margen
        perform buscar-franjas
        move sub-ini to fr-a-ini
        move fr-orden-fin to fr-a-fin
        perform apuntar-en-franjas
    end-if
    perform varying fr-b from 1 by 1 until fr-b > fr-n
        perform poner-al-dia
    end-perform
    if fr-s < fr-tramos
        move fr-eg to fr-eg-ahora
        if fr-pendiente = 1 or en-texto = 1 or eg-n not = fr-eg-n
            move 4 to fr-mal
        end-if
        perform medir-trazo
        if fr-grosor-puesto = 1 and alt-margen-trazo > fr-supuesto
            move 5 to fr-mal
        end-if
        perform mirar-si-ha-cambiado
    end-if.

mirar-si-ha-cambiado.
    move eg to fr-eg-ahora
    move fr-eg to eg
    move eg-matriz to matriz-a
    move eg-inglete to sp-a
    move eg-tc to usu-x
    move eg-tw to usu-y
    move eg-tz to sp-b
    move eg-tl to sp-c
    move eg-ts to sp-d
    move eg-tr to fr-j
    move fr-eg-ahora to eg
    if eg-matriz not = matriz-a or eg-inglete not = sp-a
            or eg-tc not = usu-x
            or eg-tw not = usu-y or eg-tz not = sp-b or eg-tl not = sp-c
            or eg-ts not = sp-d or eg-tr not = fr-j
        move 6 to fr-mal
    end-if
    move fr-eg to eg
    move eg-mascara-tope to eg-mascara-base
    move 0 to eg-mascara-libre
    move eg to fr-eg-ahora.

*> alt = usu-x * ctm(2) + usu-y * ctm(4) + ctm(6), en 256 partes de pixel.
preparar-alturas.
    compute alt-kx rounded = ctm(2) * 0.0274877906944
    compute alt-ky rounded = ctm(4) * 0.0274877906944
    compute alt-k0 rounded = ctm(6) * 256 / 1000000000
    compute alt-tope = function min(20000000000 4000000000000000000
        / function max(1 function abs(alt-kx) function abs(alt-ky)))
    compute alt-suelo = - alt-tope
    compute alt-pagina = alto-px * 256
    move -1 to alt-grosor-visto
    if eg-grande = 1
        move 7 to fr-mal
    end-if.

apuntar-punto.
    set alt-x-p to address of en-nada(usu-x / 100000 + 1)
    set alt-y-p to address of en-nada(usu-y / 100000 + 1)
    if alt-x > alt-tope or alt-x < alt-suelo
            or alt-y > alt-tope or alt-y < alt-suelo
        move alt-menos-lejos to alt-min
        move alt-lejos to alt-max
        exit paragraph
    end-if
    set alt-p to address of en-nada((alt-x * alt-kx + alt-y * alt-ky)
        / 1073741824 + alt-k0 + 1)
    if alt < alt-min
        move alt to alt-min
    end-if
    if alt > alt-max
        move alt to alt-max
    end-if.

*> Lo mas que sobresale un trazo. Si el tramo aun no ha dicho el grosor, se
*> suponen cuatro pixeles, y se comprueba al acabar el anterior. Si no ha
*> dicho la union, se cuenta con el inglete.
medir-trazo.
    compute alt-forma = eg-union * 16
    if eg-ancho = alt-grosor-visto and alt-forma = alt-forma-vista
        exit paragraph
    end-if
    move eg-ancho to alt-grosor-visto
    move alt-forma to alt-forma-vista
    if fr-grosor-puesto = 0
        move fr-supuesto to alt-margen-trazo
        exit paragraph
    end-if
    compute alt-margen-trazo = function sqrt((ctm(1) / 1000000000) ** 2
        + (ctm(2) / 1000000000) ** 2 + (ctm(3) / 1000000000) ** 2
        + (ctm(4) / 1000000000) ** 2) * eg-ancho / 1000000000 * 128
*>  Los mismos minimos que medir-grosor: cero es un pixel entero.
    if alt-margen-trazo < 24
        move 24 to alt-margen-trazo
    end-if
    if eg-ancho <= 0
        move 128 to alt-margen-trazo
    end-if
    evaluate true
        when fr-forma-puesta = 0
            compute alt-margen-trazo = alt-margen-trazo
                * function max(10 eg-inglete / 1000000000)
        when eg-union = 0
            compute alt-margen-trazo = alt-margen-trazo
                * function max(1.5 eg-inglete / 1000000000)
        when other
            compute alt-margen-trazo = alt-margen-trazo * 1.5
    end-evaluate
    add 128 to alt-margen-trazo.

*> De alt-min y alt-max a franjas. Ninguna si fr-desde > fr-hasta.
buscar-franjas.
    move 1 to fr-desde
    move 0 to fr-hasta
    if alt-min > alt-max
        exit paragraph
    end-if
    set alt-p to address of en-nada(alt-min - alt-margen + 1)
    if alt >= alt-pagina
        exit paragraph
    end-if
    if alt > 0
        set ahi-p to address of en-nada(alt / 256 + 1)
        move fr-banda-de(ahi + 1) to fr-desde
    end-if
    set alt-p to address of en-nada(alt-max + alt-margen + 1)
    if alt < 0
        exit paragraph
    end-if
    if alt >= alt-pagina
        move fr-n to fr-hasta
    else
        set ahi-p to address of en-nada(alt / 256 + 1)
        move fr-banda-de(ahi + 1) to fr-hasta
    end-if.

apuntar-en-franjas.
    perform varying fr-b from fr-desde by 1 until fr-b > fr-hasta
        perform apuntar-en-una
    end-perform.

*> fr-a-ini..fr-a-fin en la lista de fr-b. Lo seguido se junta.
apuntar-en-una.
    move fl-cola(fr-b) to fr-e
    if fr-e > 0
        if ap-fin(fr-e) = fr-a-ini
            move fr-a-fin to ap-fin(fr-e)
            set fr-ap-octetos-p to address of
                en-nada(fr-ap-octetos + fr-a-fin - fr-a-ini + 1)
            exit paragraph
        end-if
    end-if
    if fr-ap-n >= fr-ap-tope
        move 8 to fr-mal
        exit paragraph
    end-if
    add 1 to fr-ap-n
    move fr-a-ini to ap-ini(fr-ap-n)
    move fr-a-fin to ap-fin(fr-ap-n)
    move 0 to ap-sig(fr-ap-n)
    if fr-e > 0
        move fr-ap-n to ap-sig(fr-e)
    else
        move fr-ap-n to fl-cab(fr-b)
    end-if
    move fr-ap-n to fl-cola(fr-b)
    set fr-ap-octetos-p to address of
        en-nada(fr-ap-octetos + fr-a-fin - fr-a-ini + 21).

*> Pone en la lista de fr-b los cambios de estado que aun no conoce.
poner-al-dia.
    if fl-orden(fr-b) = fr-orden
        exit paragraph
    end-if
    perform forever
        move 2147483647 to fr-menor
        perform varying fr-cl from 1 by 1 until fr-cl > fr-clases-n
            if cl-orden(fr-cl) > fl-orden(fr-b)
                    and cl-orden(fr-cl) < fr-menor
                move cl-orden(fr-cl) to fr-menor
                move fr-cl to fr-menor-cl
            end-if
        end-perform
        if fr-menor = 2147483647
            exit perform
        end-if
        move cl-ini(fr-menor-cl) to fr-a-ini
        move cl-fin(fr-menor-cl) to fr-a-fin
        perform apuntar-en-una
        move fr-menor to fl-orden(fr-b)
    end-perform
    move fr-orden to fl-orden(fr-b).

*> La orden actual es la ultima de la clase fr-cl.
anotar-clase.
    add 1 to fr-orden
    move fr-orden to cl-orden(fr-cl)
    move fr-orden-ini to cl-ini(fr-cl)
    move fr-orden-fin to cl-fin(fr-cl).

*> Una orden que tienen que ver todas las franjas.
apuntar-en-todas.
    if sub-hay = 1 or fig-hay = 1
        move 9 to fr-mal
        exit paragraph
    end-if
    if en-texto = 1
        move 1 to tx-todas
        exit paragraph
    end-if
    perform varying fr-b from 1 by 1 until fr-b > fr-n
        perform poner-al-dia
        move fr-orden-ini to fr-a-ini
        move fr-orden-fin to fr-a-fin
        perform apuntar-en-una
    end-perform.

apuntar-orden.
    move 0 to op-num
    add tabla-op(tok-oct-1 + 1 tok-oct-2 + 1) to op-num
    perform varying operando-i from num-ops by 1 until operando-i >= 6
        move 0 to operando(operando-i + 1)
    end-perform
    evaluate op-num
        when op-l
            perform seguir-subruta
            move operando(1) to usu-x
            move operando(2) to usu-y
            perform apuntar-punto
        when op-m
            perform empezar-subruta
            move operando(1) to usu-x
            move operando(2) to usu-y
            perform apuntar-punto
        when op-c
        when op-v
        when op-y
            perform seguir-subruta
            move operando(1) to usu-x
            move operando(2) to usu-y
            perform apuntar-punto
            move operando(3) to usu-x
            move operando(4) to usu-y
            perform apuntar-punto
            if op-num = op-c
                move operando(5) to usu-x
                move operando(6) to usu-y
                perform apuntar-punto
            end-if
        when op-h
            if sub-hay = 0
                perform seguir-subruta
            end-if
        when op-re
            perform empezar-subruta
            move operando(1) to usu-x
            move operando(2) to usu-y
            perform apuntar-punto
            set usu-x-p to address of en-nada(usu-x + operando(3) + 1)
            perform apuntar-punto
            set usu-y-p to address of en-nada(usu-y + operando(4) + 1)
            perform apuntar-punto
            move operando(1) to usu-x
            perform apuntar-punto
        when op-f
        when op-ff
        when op-f-ast
            move 64 to alt-margen
            perform apuntar-pintura
        when op-s
        when op-ss
        when op-b
        when op-bb
        when op-b-ast
        when op-bb-ast
            perform medir-trazo
            move alt-margen-trazo to alt-margen
            perform apuntar-pintura
        when op-n
            if fig-hay = 0 and fig-todas = 0 and recorte-pendiente = 0
                move 0 to sub-hay
            else
                move 64 to alt-margen
                perform apuntar-pintura
            end-if
        when op-w
        when op-w-ast
            if fig-hay = 1 or fig-todas = 1 or en-texto = 1
                move 10 to fr-mal
            end-if
            move 1 to fig-todas recorte-pendiente
        when op-rg
        when op-g
        when op-k
        when op-cs
            move 2 to fr-cl
            move 0 to cl-orden(fr-cl)
            move 1 to fr-cl
            perform anotar-clase
        when op-sc
            move 2 to fr-cl
            perform anotar-clase
        when op-rrg
        when op-gg
        when op-kk
        when op-ccs
            move 4 to fr-cl
            move 0 to cl-orden(fr-cl)
            move 3 to fr-cl
            perform anotar-clase
        when op-ssc
            move 4 to fr-cl
            perform anotar-clase
        when op-lw
            move 5 to fr-cl
            move 1 to fr-grosor-puesto
            move -1 to alt-grosor-visto
            perform anotar-estado
        when op-jj
            move 6 to fr-cl
            perform anotar-estado
        when op-j
            move 7 to fr-cl
            move 1 to fr-forma-puesta
            move -1 to alt-grosor-visto
            perform anotar-estado
        when op-mm
            move 8 to fr-cl
            move -1 to alt-grosor-visto
            perform anotar-estado
        when op-d
            move 9 to fr-cl
            perform anotar-clase
        when op-tf
            move 10 to fr-cl
            perform anotar-estado
        when op-tc
            move 11 to fr-cl
            perform anotar-estado
        when op-tw
            move 12 to fr-cl
            perform anotar-estado
        when op-tz
            move 13 to fr-cl
            perform anotar-estado
        when op-tl
            move 14 to fr-cl
            perform anotar-estado
        when op-tr
            move 15 to fr-cl
            perform anotar-estado
        when op-ts
            move 16 to fr-cl
            perform anotar-estado
        when op-bt
            if sub-hay = 1 or fig-hay = 1 or en-texto = 1
                move 11 to fr-mal
            end-if
            perform ejecutar-operador
            move fr-orden-ini to tx-ini
            move 0 to tx-todas tx-corrido
            move fr-clases to tx-clases
            move fr-orden to tx-orden
            move alt-lejos to alt-min
            move alt-menos-lejos to alt-max
        when op-td
        when op-tm
        when op-t-ast
            perform ejecutar-operador
            move 0 to tx-corrido
        when op-ttd
            move 14 to fr-cl
            perform anotar-estado
            move 0 to tx-corrido
        when op-tj
            move cad-largo to tx-letras
            move 0 to tx-alcance
            perform apuntar-texto
        when op-ttj
            perform apuntar-texto
        when op-comilla
        when op-comillas
            move 12 to fr-mal
        when op-et
            perform cerrar-texto
        when op-q
            perform apuntar-en-todas
            perform ejecutar-operador
            move fr-grosor-puesto to gu-grosor(eg-n)
            move fr-forma-puesta to gu-forma(eg-n)
        when op-gs
            perform apuntar-en-todas
            perform apuntar-estado-grafico
        when op-qq
        when op-cm
            perform apuntar-en-todas
            if op-num = op-qq and eg-n > 0
                move gu-grosor(eg-n) to fr-grosor-puesto
                move gu-forma(eg-n) to fr-forma-puesta
            end-if
            perform ejecutar-operador
            perform preparar-alturas
        when op-do
        when op-sh
        when op-bdc
        when op-bmc
        when op-emc
            perform apuntar-en-todas
        when op-nada
            continue
        when other
            move 14 to fr-mal
    end-evaluate
    move 0 to hay-nombre.

*> Puede traer grosor y union, o no.
apuntar-estado-grafico.
    move eg-ancho to fr-ancho-antes
    move eg-union to fr-union-antes
    if fr-grosor-puesto = 0
        move -7 to eg-ancho
    end-if
    if fr-forma-puesta = 0
        move 9 to eg-union
    end-if
    perform ejecutar-operador
    if eg-ancho = -7 and fr-grosor-puesto = 0
        move fr-ancho-antes to eg-ancho
    else
        move 1 to fr-grosor-puesto
    end-if
    if eg-union = 9 and fr-forma-puesta = 0
        move fr-union-antes to eg-union
    else
        move 1 to fr-forma-puesta
    end-if
    move -1 to alt-grosor-visto.

anotar-estado.
    perform anotar-clase
    perform ejecutar-operador.

*> Una subruta nueva: la anterior ya se puede apuntar. Aun no se sabe si se
*> rellena o se traza, asi que cuenta el grosor.
empezar-subruta.
    if en-texto = 1
        move 15 to fr-mal
    end-if
    if sub-hay = 1
        if recorte-pendiente = 1
            move 10 to fr-mal
        end-if
        perform medir-trazo
        move alt-margen-trazo to alt-margen
        perform buscar-franjas
        move sub-ini to fr-a-ini
        move fr-orden-ini to fr-a-fin
        perform apuntar-en-franjas
        if fr-desde <= fr-hasta
            perform ampliar-figura
        end-if
    end-if
    move 1 to sub-hay
    move fr-orden-ini to sub-ini
    move alt-lejos to alt-min
    move alt-menos-lejos to alt-max.

*> Sin principio conocido, la subruta va a todas las franjas.
seguir-subruta.
    if sub-hay = 0
        if fr-orden-ini = fr-corte(fr-s) and op-num not = op-h
            move 16 to fr-mal
        end-if
        perform empezar-subruta
        move alt-menos-lejos to alt-min
        move alt-lejos to alt-max
    end-if.

ampliar-figura.
    if fig-hay = 0
        move 1 to fig-hay
        move fr-desde to fig-b0
        move fr-hasta to fig-b1
    else
        if fr-desde < fig-b0
            move fr-desde to fig-b0
        end-if
        if fr-hasta > fig-b1
            move fr-hasta to fig-b1
        end-if
    end-if.

*> Orden que pinta la figura: la ven las franjas que tienen algo de ella. Si
*> ademas cierra la ultima subruta, todas necesitan leer cual es.
apuntar-pintura.
    move 0 to fig-cierra
    if op-num = op-ss or op-num = op-bb or op-num = op-bb-ast
        move 1 to fig-cierra
        if sub-hay = 0 and fig-todas = 1 and fr-s > 1
            move 19 to fr-mal
        end-if
    end-if
    move 1 to fr-desde
    move 0 to fr-hasta
    if sub-hay = 1
        if recorte-pendiente = 1
            move alt-menos-lejos to alt-min
            move alt-lejos to alt-max
        end-if
        perform buscar-franjas
    end-if
    if fr-desde <= fr-hasta
        perform ampliar-figura
    end-if
    if fig-todas = 1
        move 1 to fig-hay fig-b0
        move fr-n to fig-b1
    end-if
    if fig-hay = 1
        perform varying fr-b from fig-b0 by 1 until fr-b > fig-b1
            if fl-orden(fr-b) not = fr-orden
                perform poner-al-dia
            end-if
            move fr-orden-ini to fr-a-ini
            if sub-hay = 1 and (fig-cierra = 1
                    or (fr-b >= fr-desde and fr-b <= fr-hasta))
                move sub-ini to fr-a-ini
            end-if
            move fr-orden-fin to fr-a-fin
            perform apuntar-en-una
        end-perform
    end-if
    move 0 to sub-hay fig-hay fig-todas recorte-pendiente.

*> ----------------------------------------------------------------- Texto
apuntar-texto.
    if en-texto = 0
        move 17 to fr-mal
        exit paragraph
    end-if
    if tx-todas = 1 or tx-letras = 0
        exit paragraph
    end-if
    if eg-fuente = 0 or (eg-tr not = 0 and eg-tr not = 3) or eg-ts not = 0
        move 1 to tx-todas
        exit paragraph
    end-if
    if matriz-texto(1:32) not = tx-medida-mt or eg(1:32) not = tx-medida-ctm
            or eg-tamano not = tx-medida-tamano or eg-tc not = tx-medida-tc
            or eg-tw not = tx-medida-tw or eg-tz not = tx-medida-tz
            or eg-fuente not = tx-medida-fu
        perform medir-tipo
    end-if
    if ff-dificil(eg-fuente) = 1
        move 1 to tx-todas
        exit paragraph
    end-if
*>  tx-alcance trae los ajustes de TJ, en milesimas del tamano.
    if tx-alcance > 0
        compute tx-alcance = tx-alcance / 1000000000 / 1000
            * function abs(eg-tamano / 1000000000)
            * function abs(tm-a(2) / 1000000000) * 256 + 1
        add tx-alcance to tx-corrido
    end-if
    set tx-corrido-p to address of
        en-nada(tx-corrido + tx-letras * tx-por-letra / 65536 + 2)
    move alt-min to sp-a
    move alt-max to sp-b
    move alt-lejos to alt-min
    move alt-menos-lejos to alt-max
    move mt(5) to usu-x
    move mt(6) to usu-y
    perform apuntar-punto
    set alt-p to address of en-nada(alt-min - tx-corrido - tx-vuelo + 1)
    if alt > sp-a
        move sp-a to alt
    end-if
    move alt to alt-min
    set alt-p to address of en-nada(alt-max + tx-corrido + tx-vuelo + 1)
    if alt < sp-b
        move sp-b to alt
    end-if
    move alt to alt-max.

*> Cuanto sube o baja el texto por letra (en 65536 partes) y cuanto
*> sobresale una letra de su origen.
medir-tipo.
    move matriz-texto(1:32) to tx-medida-mt
    move eg(1:32) to tx-medida-ctm
    move eg-tamano to tx-medida-tamano
    move eg-tc to tx-medida-tc
    move eg-tw to tx-medida-tw
    move eg-tz to tx-medida-tz
    move eg-fuente to tx-medida-fu
    perform preparar-texto
    if ff-hecha(fu) = 0
        perform medir-fuente
        move eg-fuente to fu
    end-if
    if ff-dificil(fu) = 1
        exit paragraph
    end-if
    compute tx-por-letra = (ff-ancho(fu) * function abs(eg-tamano) / 1000000
        + function abs(eg-tc) + function abs(eg-tw)) / 1000000000
        * function max(1 function abs(eg-tz / 1000000000))
        * function abs(tm-a(2)) / 1000000000 * 256 * 65536 + 1
    compute tx-vuelo = (function abs(gl-b) * ff-x(fu) * 1.6
        + function abs(gl-d) * ff-y(fu)) / 16777216 + 64.

*> Lo mas ancho, lo mas alto y el mayor avance de sus 256 letras.
medir-fuente.
    move 1 to ff-hecha(fu)
    if fu-compuesta(fu) = 1 or fu-vertical(fu) = 1 or fu-tipo(fu) = 0
            or fu-tipo(fu) = 4
        move 1 to ff-dificil(fu)
        exit paragraph
    end-if
    perform varying fr-i from 0 by 1 until fr-i > 255
        move fr-i to codigo
        perform medir-codigo
        if ancho-codigo > ff-ancho(fu)
            move ancho-codigo to ff-ancho(fu)
        end-if
        if - ancho-codigo > ff-ancho(fu)
            compute ff-ancho(fu) = - ancho-codigo
        end-if
        perform buscar-glifo
        if gid >= 100000
            move 1 to ff-dificil(fu)
            exit perform
        end-if
        perform preparar-contorno
        perform varying contorno-i from hecha-ini(letra) by 1
                until contorno-i > hecha-fin(letra)
            if function abs(con-x(contorno-i)) > ff-x(fu)
                compute ff-x(fu) = function abs(con-x(contorno-i))
            end-if
            if function abs(con-y(contorno-i)) > ff-y(fu)
                compute ff-y(fu) = function abs(con-y(contorno-i))
            end-if
        end-perform
    end-perform.

cerrar-texto.
    if en-texto = 0
        move 18 to fr-mal
        exit paragraph
    end-if
    move 0 to en-texto recorte-texto
    move 64 to alt-margen
    perform buscar-franjas
    if tx-todas = 1
        move 1 to fr-desde
        move fr-n to fr-hasta
    end-if
    perform varying fr-b from fr-desde by 1 until fr-b > fr-hasta
        if fl-orden(fr-b) < tx-orden
            perform poner-texto-al-dia
        end-if
        move tx-ini to fr-a-ini
        move fr-orden-fin to fr-a-fin
        perform apuntar-en-una
        move fr-orden to fl-orden(fr-b)
    end-perform.

*> El texto necesita el estado que habia al empezarlo.
poner-texto-al-dia.
    move fr-clases to fr-clases-otras
    move fr-orden to fr-orden-otra
    move tx-clases to fr-clases
    move tx-orden to fr-orden
    perform poner-al-dia
    move fr-clases-otras to fr-clases
    move fr-orden-otra to fr-orden.

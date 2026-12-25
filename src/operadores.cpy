*> ============================================ Interprete del contenido
*> Ejecuta doc(lugar..lim). Se llama a si mismo para los formularios, los
*> motivos y las letras Type3, asi que no debe usarse dentro de TIMES.
interpretar.
    move 0 to num-ops
    perform forever
        perform leer-token
        evaluate true
            when es-numero
                if num-ops < 40
                    add 1 to num-ops
                    move tok-num to operando(num-ops)
                end-if
            when es-palabra
                perform ejecutar-operador
                move 0 to num-ops
                subtract 1 from reparto-faltan
                if reparto-faltan = 0
                    move 64 to reparto-faltan
                    perform mirar-franjas
                    perform mirar-reparto
                end-if
            when es-nombre
                move op-nombre to op-nombre-previo
                move tok-texto to op-nombre
                move 1 to hay-nombre
            when es-lista-abre
                move lugar to lista-ini
                perform until es-lista-cierra or es-fin
                    perform leer-token
                end-perform
                move spaces to tok-tipo
            when es-dic-abre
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
            when es-fin
                exit perform
        end-evaluate
    end-perform
*>  Por franjas solo sigue pendiente entre los trozos del primer nivel.
    if (apl-por-franjas = 0 or llamada-n > apl-llamada)
            and (apl-activa = 1 or apl-racha > 0)
        perform soltar-aplazado
    end-if.

*> Lo que pinta, y volver a antes de que hubiera recorte, suelta el relleno
*> pendiente.
mirar-si-soltar.
    evaluate op-num
        when op-b
        when op-bb
        when op-b-ast
        when op-bb-ast
        when op-s
        when op-ss
        when op-sh
        when op-do
        when op-bi
        when op-tj
        when op-ttj
        when op-comilla
        when op-comillas
        when op-et
        when op-gs
        when op-d0
        when op-d1
            perform soltar-aplazado
        when op-qq
            if apl-activa = 0 or eg-n <= apl-nivel
                perform soltar-aplazado
            end-if
        when other
            continue
    end-evaluate.

ejecutar-operador.
    move 0 to op-num
    add tabla-op(tok-oct-1 + 1 tok-oct-2 + 1) to op-num
    perform varying operando-i from num-ops by 1 until operando-i >= 6
        move 0 to operando(operando-i + 1)
    end-perform
    if eg-grande = 1
        if op-num = op-tj or op-num = op-ttj or op-num = op-comilla
                or op-num = op-comillas or op-num = op-do
                or op-num = op-sh or op-num = op-bi
            move op-nada to op-num
            move "contenido ampliado en exceso" to fallo-detalle
            perform avisar
        end-if
*>      Lo que se cierra solo al rellenar tiene que ir por el borde de la caja.
        if op-num = op-m or op-num = op-re or op-num = op-n
                or op-num = op-f or op-num = op-ff or op-num = op-f-ast
                or op-num = op-b or op-num = op-bb or op-num = op-b-ast
                or op-num = op-bb-ast
            perform ruta-cerrar
        end-if
    end-if
    if apl-activa = 1 or apl-racha > 0
        perform mirar-si-soltar
    end-if
    evaluate op-num
        when op-re
            perform hacer-rectangulo
        when op-l
            move operando(1) to usu-x
            move operando(2) to usu-y
            perform transformar-punto
            perform ruta-linea
        when op-m
            move operando(1) to usu-x
            move operando(2) to usu-y
            perform transformar-punto
            perform ruta-mover
        when op-c
            perform hacer-curva
        when op-v
            perform varying operando-i from 6 by -1 until operando-i < 3
                move operando(operando-i - 2) to operando(operando-i)
            end-perform
            perform hacer-curva
            continue
        when op-y
            move operando(3) to operando(5)
            move operando(4) to operando(6)
            perform hacer-curva
        when op-h
            perform ruta-cerrar
        when op-q
            perform guardar-estado
        when op-qq
            if eg-n > eg-base
                move pila-eg(eg-n) to eg
                subtract 1 from eg-n
            end-if
        when op-cm
            move operandos(1:48) to matriz-a
            perform multiplicar-ctm
        when op-tj
            perform mostrar-cadena
        when op-ttj
            perform mostrar-lista
        when op-td
            perform mover-linea
        when op-ttd
            compute eg-tl = - operando(2)
            perform mover-linea
        when op-tm
            move operandos(1:48) to matriz-linea matriz-texto
        when op-tf
            move operando(1) to eg-tamano
            perform elegir-fuente
        when op-bt
            move matriz-identidad to matriz-linea matriz-texto
            move 0 to recorte-texto
            move 1 to en-texto
        when op-et
            move 0 to en-texto
            if recorte-texto = 1
                move 0 to regla-par
                perform recortar-con-ruta
                move 0 to ruta-n recorte-texto
            end-if
        when op-tc move operando(1) to eg-tc
        when op-tw move operando(1) to eg-tw
        when op-tz compute eg-tz = operando(1) / 100
        when op-tl move operando(1) to eg-tl
        when op-tr
            divide operando(1) by 1000000000 giving eg-tr
        when op-ts move operando(1) to eg-ts
        when op-t-ast
            perform linea-siguiente
        when op-comilla
            perform linea-siguiente
            perform mostrar-cadena
        when op-comillas
            move operando(1) to eg-tw
            move operando(2) to eg-tc
            perform linea-siguiente
            perform mostrar-cadena
        when op-f
        when op-ff
            move 0 to regla-par
            perform rellenar-ruta
            perform terminar-ruta
        when op-f-ast
            move 1 to regla-par
            perform rellenar-ruta
            perform terminar-ruta
        when op-s
            perform trazar-ruta
            perform terminar-ruta
        when op-ss
            perform ruta-cerrar
            perform trazar-ruta
            perform terminar-ruta
        when op-b
        when op-b-ast
        when op-bb
        when op-bb-ast
            if op-num = op-bb or op-num = op-bb-ast
                perform ruta-cerrar
            end-if
            move 0 to regla-par
            if op-num = op-b-ast or op-num = op-bb-ast
                move 1 to regla-par
            end-if
            if ruta-n > 0 and oculto-desde = 0 and capa-n < 38
                    and eg-rec-x0 < eg-rec-x1 and (eg-alfa-traz < 255
                    or eg-mezcla not = 0 or eg-suave not = 0)
                perform rellenar-y-trazar-juntos
            else
                perform rellenar-ruta
                perform trazar-ruta
            end-if
            perform terminar-ruta
        when op-n
            perform terminar-ruta
        when op-w
            move 1 to recorte-pendiente
        when op-w-ast
            move 2 to recorte-pendiente
        when op-g
            move 1 to lado-color esp-indice
            perform color-directo
        when op-gg
            move 2 to lado-color
            move 1 to esp-indice
            perform color-directo
        when op-rg
            move 1 to lado-color
            move 2 to esp-indice
            perform color-directo
        when op-rrg
            move 2 to lado-color esp-indice
            perform color-directo
        when op-k
            move 1 to lado-color
            move 3 to esp-indice
            perform color-directo
        when op-kk
            move 2 to lado-color
            move 3 to esp-indice
            perform color-directo
        when op-cs
            move 1 to lado-color
            perform elegir-espacio
        when op-ccs
            move 2 to lado-color
            perform elegir-espacio
        when op-sc
            move 1 to lado-color
            perform poner-color-espacio
        when op-ssc
            move 2 to lado-color
            perform poner-color-espacio
        when op-lw move operando(1) to eg-ancho
        when op-jj
            divide operando(1) by 1000000000 giving eg-punta
        when op-j
            divide operando(1) by 1000000000 giving eg-union
        when op-mm move operando(1) to eg-inglete
        when op-d
            perform poner-guiones
        when op-gs
            perform poner-estado-grafico
        when op-do
            perform hacer-objeto-externo
        when op-sh
            perform hacer-degradado
        when op-bi
            perform hacer-imagen-en-linea
        when op-d0
            continue
        when op-bmc
            add 1 to marca-n
        when op-bdc
            add 1 to marca-n
            if op-nombre-previo = "OC" and hay-capas = 1 and oculto-desde = 0
                perform mirar-capa-marcada
            end-if
        when op-emc
            if marca-n = oculto-desde
                move 0 to oculto-desde
            end-if
            if marca-n > 0
                subtract 1 from marca-n
            end-if
        when op-d1
            move 1 to eg-color-fijo
        when op-nada
            continue
        when other
            perform limpiar-token
            move spaces to fallo-detalle
            string "operador desconocido: " function trim(tok-texto)
                delimited by size into fallo-detalle
            perform avisar
    end-evaluate
    move 0 to hay-nombre.

guardar-estado.
    if eg-n < 500
        add 1 to eg-n
        move eg to pila-eg(eg-n)
        move eg-mascara-tope to eg-mascara-base
        move 0 to eg-mascara-libre
    else
        move "demasiados q anidados" to fallo-detalle
        perform avisar
    end-if.

hacer-rectangulo.
    move operando(1) to usu-x
    move operando(2) to usu-y
    perform transformar-punto
    perform ruta-mover
    set usu-x-p to address of en-nada(usu-x + operando(3) + 1)
    perform transformar-punto
    perform ruta-linea
    set usu-y-p to address of en-nada(usu-y + operando(4) + 1)
    perform transformar-punto
    perform ruta-linea
    move operando(1) to usu-x
    perform transformar-punto
    perform ruta-linea
    perform ruta-cerrar.

*> En "v" el primer control es el punto actual.
hacer-curva.
    if eg-grande = 1
        perform curva-enorme
        exit paragraph
    end-if
    if op-num = op-v
        if ruta-n > 0
            move ruta-x(ruta-n) to cur-x(2)
            move ruta-y(ruta-n) to cur-y(2)
        end-if
    else
        move operando(1) to usu-x
        move operando(2) to usu-y
        perform transformar-punto
        move pun-x to cur-x(2)
        move pun-y to cur-y(2)
    end-if
    move operando(3) to usu-x
    move operando(4) to usu-y
    perform transformar-punto
    move pun-x to cur-x(3)
    move pun-y to cur-y(3)
    move operando(5) to usu-x
    move operando(6) to usu-y
    perform transformar-punto
    move pun-x to cur-x(4)
    move pun-y to cur-y(4)
    perform ruta-curva.

*> --------------------------------------------------------------- Pintar
*> Con transparencia, relleno y trazo son un solo objeto (11.7.4.4): un grupo
*> calado y no aislado, para que el relleno no se vea debajo del trazo.
rellenar-y-trazar-juntos.
    move eg-mezcla to juntos-mezcla
    move eg-recorte-caja to juntos-caja
    perform acotar-a-la-ruta
    if eg-rec-x0 < eg-rec-x1 and eg-rec-y0 < eg-rec-y1
        move 0 to nueva-aislada
        move 1 to nueva-calada
        perform abrir-capa
        move 255 to capa-alfa(capa-n)
        move 0 to capa-mezcla(capa-n) capa-mascara(capa-n) capa-suave(capa-n)
        perform rellenar-ruta
        perform trazar-ruta
        perform cerrar-grupo
    end-if
    move juntos-caja to eg-recorte-caja
    move juntos-mezcla to eg-mezcla.

*> El recorte, hasta donde puede llegar el trazo con su inglete.
acotar-a-la-ruta.
    perform medir-ruta
    compute juntos-margen = function sqrt((ctm(1) / 1000000000) ** 2
        + (ctm(2) / 1000000000) ** 2 + (ctm(3) / 1000000000) ** 2
        + (ctm(4) / 1000000000) ** 2) * eg-ancho / 1000000000
*>  Un trazo de grosor cero mide un pixel.
    if juntos-margen < 1
        move 1 to juntos-margen
    end-if
    compute juntos-margen = juntos-margen
        * function max(1.5 eg-inglete / 1000000000) + 3
    if juntos-margen > 100000
        move 100000 to juntos-margen
    end-if
    compute eg-rec-x0 = function max(eg-rec-x0 caja-x0 - juntos-margen)
    compute eg-rec-y0 = function max(eg-rec-y0 caja-y0 - juntos-margen)
    compute eg-rec-x1 = function min(eg-rec-x1 caja-x1 + juntos-margen)
    compute eg-rec-y1 = function min(eg-rec-y1 caja-y1 + juntos-margen).

rellenar-ruta.
    if ruta-n = 0 or oculto-desde > 0
        exit paragraph
    end-if
    perform preparar-relleno
    if eg-rell-patron not = 0
        perform soltar-aplazado
        perform rellenar-con-patron
    else
        perform mirar-aplazado
        if apl-tapa = 0
            perform figura-desde-ruta
            perform apuntar-bordes
            perform llenar-entera
            if entera = 0
                perform rasterizar
            end-if
        end-if
    end-if.

preparar-relleno.
    move 1 to pintura
    move eg-rell(1) to pinta-r
    move eg-rell(2) to pinta-g
    move eg-rell(3) to pinta-b
    move eg-alfa-rell to pinta-alfa
    perform preparar-pinta-rgb.

preparar-pinta-rgb.
    move pinta-r-oct to pinta-rgb(1:1)
    move pinta-g-oct to pinta-rgb(2:1)
    move pinta-b-oct to pinta-rgb(3:1).

trazar-ruta.
    if ruta-n = 0 or oculto-desde > 0 or eg-grande = 1
        exit paragraph
    end-if
    move 0 to regla-par
    move eg-traz(1) to pinta-r
    move eg-traz(2) to pinta-g
    move eg-traz(3) to pinta-b
    move eg-alfa-traz to pinta-alfa
    perform preparar-pinta-rgb
    move 1 to pintura
    if eg-traz-patron not = 0
        move eg-traz-patron to patron-pos
        perform preparar-patron-degradado
        if pintura not = 2 and patron-tipo = 1
                and eg-mascara-tope < max-mascaras
            perform trazar-con-mosaico
            exit paragraph
        end-if
    end-if
    perform figura-de-trazo
    perform apuntar-bordes
    perform rasterizar
    move 1 to pintura.

*> El trazo hace de recorte y el motivo se pinta detras.
trazar-con-mosaico.
    perform guardar-estado
    perform guardar-ruta
    perform figura-de-trazo
    divide figura-ini by 8 giving caja-y0
    compute caja-y1 = figura-fin / 8 + 1
    if caja-y0 > eg-rec-y0 move caja-y0 to eg-rec-y0 end-if
    if caja-y1 < eg-rec-y1 move caja-y1 to eg-rec-y1 end-if
    if eg-rec-y0 < eg-rec-y1
        perform recortar-con-figura
        move 0 to ruta-n regla-par
        perform ruta-de-recorte
        move eg-traz-patron to eg-rell-patron
        move eg-traz-col to eg-rell-col
        move eg-alfa-traz to eg-alfa-rell
        perform rellenar-con-patron
    end-if
    perform reponer-ruta
    move pila-eg(eg-n) to eg
    subtract 1 from eg-n.

*> La ruta espera en la zona mientras se dibuja otra cosa.
guardar-ruta.
    add 1 to espera-n
    move 0 to espera-cuantos(espera-n)
    if ruta-n > 0 and zona-fin + ruta-n * 12 < max-zona - 1000
        move ruta-n to espera-cuantos(espera-n)
        compute espera-pos(espera-n) = zona-fin + 1
        compute punto = ruta-n * 12
        move ruta-tabla(1:punto) to doc(espera-pos(espera-n):punto)
        add punto to zona-fin
    end-if.

reponer-ruta.
    move espera-cuantos(espera-n) to ruta-n
    if ruta-n > 0
        compute punto = ruta-n * 12
        move doc(espera-pos(espera-n):punto) to ruta-tabla(1:punto)
    end-if
    subtract 1 from espera-n.

terminar-ruta.
    if recorte-pendiente > 0
        compute regla-par = recorte-pendiente - 1
        perform recortar-con-ruta
        move 0 to recorte-pendiente
    end-if
    move 0 to ruta-n.

poner-guiones.
    move operando(num-ops) to eg-disc-fase
    perform entrar-estructura
    move lista-ini to lugar
    move cursor-lim(cursor-n) to lim
    perform leer-guiones
    perform salir-estructura.

*> Desde lugar, que esta dentro de la lista, hasta pasar su final.
leer-guiones.
    move 0 to eg-disc-n guion-total
    perform forever
        perform leer-token
        if not es-numero
            exit perform
        end-if
        if eg-disc-n < 32
            add 1 to eg-disc-n
            move function max(tok-num 0) to eg-disc(eg-disc-n)
            add eg-disc(eg-disc-n) to guion-total
        end-if
    end-perform
    if guion-total = 0
        move 0 to eg-disc-n
    end-if
    if function mod(eg-disc-n 2) = 1 and eg-disc-n <= 16
        perform varying guion from 1 by 1 until guion > eg-disc-n
            move eg-disc(guion) to eg-disc(eg-disc-n + guion)
        end-perform
        add eg-disc-n to eg-disc-n
    end-if.

poner-estado-grafico.
    perform entrar-estructura
    move "ExtGState" to categoria
    move op-nombre to nombre-recurso
    perform buscar-recurso
    if val-pos not = 0
        move val-pos to dic-pos gs-dic
        move eg-ancho to tok-num
        move "LW" to clave
        perform buscar-numero
        move tok-num to eg-ancho
        compute tok-num = eg-punta * 1000000000
        move "LC" to clave
        perform buscar-numero
        move tok-ent to eg-punta
        compute tok-num = eg-union * 1000000000
        move "LJ" to clave
        perform buscar-numero
        move tok-ent to eg-union
        move eg-inglete to tok-num
        move "ML" to clave
        perform buscar-numero
        move tok-num to eg-inglete
        move -1 to tok-num
        move "ca" to clave
        perform buscar-numero
        if hay-numero = 1
            perform acotar-unidad
            compute eg-alfa-rell rounded = tok-num * 255 / 1000000000
        end-if
        move -1 to tok-num
        move "CA" to clave
        perform buscar-numero
        if hay-numero = 1
            perform acotar-unidad
            compute eg-alfa-traz rounded = tok-num * 255 / 1000000000
        end-if
        move "D" to clave
        perform buscar-valor
        if val-pos not = 0
            perform poner-guiones-de-estado
        end-if
        move "Font" to clave
        perform buscar-valor
        if val-pos not = 0
            perform poner-fuente-de-estado
        end-if
        move gs-dic to dic-pos
        perform leer-modo-mezcla
        perform leer-mascara-suave
    end-if
    perform salir-estructura.

*> [[guiones] fase]
poner-guiones-de-estado.
    move val-pos to lugar
    perform leer-token
    if es-lista-abre
        perform leer-token
        if es-lista-abre
            perform leer-guiones
            move 0 to eg-disc-fase
            perform leer-token
            if es-numero
                move tok-num to eg-disc-fase
            end-if
        end-if
    end-if.

*> [fuente tamano]
poner-fuente-de-estado.
    move val-pos to lugar
    perform leer-token
    if es-lista-abre
        move lugar to val-pos
        perform saltar-valor
        perform leer-token
        if es-numero
            move tok-num to eg-tamano
            perform resolver
            perform fuente-de-diccionario
        end-if
    end-if.

acotar-unidad.
    if tok-num < 0
        move 0 to tok-num
    end-if
    if tok-num > 1000000000
        move 1000000000 to tok-num
    end-if.

*> ----------------------------------------------------- Formularios (Do)
hacer-objeto-externo.
    if oculto-desde > 0
        exit paragraph
    end-if
    perform entrar-estructura
    move "XObject" to categoria
    move op-nombre to nombre-recurso
    perform buscar-recurso
    if val-pos not = 0
        move val-pos to dic-pos stream-dic
        perform es-visible
        move "Subtype" to clave
        perform buscar-valor
        if val-pos not = 0 and visible = 1
            move val-pos to lugar
            perform leer-token
            evaluate tok-texto
                when "Form"
                    perform dibujar-formulario
                when "Image"
                    perform dibujar-imagen
            end-evaluate
        end-if
    else
        move "XObject inexistente" to fallo-detalle
        perform avisar
    end-if
    perform salir-estructura.

*> ------------------------------------------------------ Capas (contenido
*> opcional), segun la configuracion inicial del documento.
es-visible.
    move 1 to visible
    if hay-capas = 0
        exit paragraph
    end-if
    move dic-pos to capa-antes
    move "OC" to clave
    perform buscar-valor
    if val-pos not = 0
        perform mirar-capa
    end-if
    move capa-antes to dic-pos.

mirar-capa-marcada.
    perform entrar-estructura
    move "Properties" to categoria
    move op-nombre to nombre-recurso
    perform buscar-recurso
    if val-pos not = 0
        perform mirar-capa
        if visible = 0
            move marca-n to oculto-desde
        end-if
    end-if
    perform salir-estructura.

*> val-pos es una capa, o un grupo de capas con su norma o su expresion.
mirar-capa.
    move val-pos to capa-dic dic-pos
    move "VE" to clave
    perform buscar-valor
    if val-pos not = 0
        perform mirar-expresion
        exit paragraph
    end-if
    move "OCGs" to clave
    perform buscar-valor
    if val-pos = 0
        move capa-dic to val-pos
        perform mirar-una-capa
        exit paragraph
    end-if
    move val-pos to capa-dic
    move "AnyOn" to capa-norma
    move "P" to clave
    perform buscar-valor
    if val-pos not = 0
        move val-pos to lugar
        perform leer-token
        move tok-texto(1:8) to capa-norma
    end-if
    move 0 to capa-total capa-vistas
    move capa-dic to lugar
    perform leer-token
    if es-lista-abre
        perform forever
            move lugar to val-pos
            perform leer-token
            if not es-numero
                exit perform
            end-if
            move val-pos to lugar
            perform saltar-valor
            move lugar to lista-lugar
            perform resolver
            perform contar-capa
            move lista-lugar to lugar
        end-perform
    else
        move capa-dic to val-pos
        perform contar-capa
    end-if
    move 1 to visible
    if capa-total > 0
        evaluate capa-norma
            when "AllOn"
                if capa-vistas < capa-total move 0 to visible end-if
            when "AnyOff"
                if capa-vistas = capa-total move 0 to visible end-if
            when "AllOff"
                if capa-vistas > 0 move 0 to visible end-if
            when other
                if capa-vistas = 0 move 0 to visible end-if
        end-evaluate
    end-if.

contar-capa.
    if val-pos not = 0 and val-pos not = pos-nula
        perform mirar-una-capa
        add 1 to capa-total
        add visible to capa-vistas
    end-if.

mirar-una-capa.
    move capas-base to visible
    perform varying capa-k from 1 by 1 until capa-k > capas-n
        if capa-pos(capa-k) = val-pos
            move capa-se-ve(capa-k) to visible
        end-if
    end-perform
    if visible = 1
        perform mirar-uso-capa
    end-if.

*> /Usage puede decir que la capa es solo para imprimir.
mirar-uso-capa.
    move val-pos to dic-pos
    move "Usage" to clave
    perform buscar-valor
    if val-pos not = 0
        move val-pos to dic-pos
        move "View" to clave
        perform buscar-valor
    end-if
    if val-pos not = 0
        move val-pos to dic-pos
        move "ViewState" to clave
        perform buscar-valor
    end-if
    if val-pos not = 0
        move val-pos to lugar
        perform leer-token
        if tok-texto = "OFF"
            move 0 to visible
        end-if
    end-if.

*> /VE: [/And a b], [/Or a b] y [/Not a], unas dentro de otras.
mirar-expresion.
    move val-pos to lugar
    move 0 to exp-n
    move 1 to visible
    perform forever
        move lugar to val-pos
        perform leer-token
        evaluate true
            when es-lista-abre and exp-n < 20
                perform leer-token
                add 1 to exp-n
                move tok-texto(1:4) to exp-orden(exp-n)
                move 0 to exp-valor(exp-n)
                if exp-orden(exp-n) = "And"
                    move 1 to exp-valor(exp-n)
                end-if
            when es-lista-cierra and exp-n > 0
                move exp-valor(exp-n) to visible
                if exp-orden(exp-n) = "Not"
                    compute visible = 1 - visible
                end-if
                subtract 1 from exp-n
                if exp-n = 0
                    exit perform
                end-if
                perform juntar-expresion
            when es-numero and exp-n > 0
                move val-pos to lugar
                perform saltar-valor
                move lugar to lista-lugar
                perform resolver
                perform mirar-una-capa
                move lista-lugar to lugar
                perform juntar-expresion
            when other
                move 1 to visible
                exit perform
        end-evaluate
    end-perform.

juntar-expresion.
    if exp-orden(exp-n) = "And"
        if visible = 0
            move 0 to exp-valor(exp-n)
        end-if
    else
        if visible = 1
            move 1 to exp-valor(exp-n)
        end-if
    end-if.

*> Entra stream-dic. Usa el estado grafico actual.
dibujar-formulario.
    perform mirar-si-dentro
    if llamada-n >= 24 or ya-dentro = 1
        move "formularios demasiado anidados" to fallo-detalle
        perform avisar
        exit paragraph
    end-if
    perform entrar-llamada
    move stream-dic to dic-pos
    move "Matrix" to clave
    perform leer-matriz
    perform multiplicar-ctm
    move eg-matriz to base-matriz
    move "BBox" to clave
    move 4 to lista-pedidos
    perform leer-lista-numeros
    if lista-n = 4
        move 0 to ruta-n
        move lista-num(1) to operando(1)
        move lista-num(2) to operando(2)
        compute operando(3) = lista-num(3) - lista-num(1)
        compute operando(4) = lista-num(4) - lista-num(2)
        perform hacer-rectangulo
        move 0 to regla-par
        perform recortar-con-ruta
        move 0 to ruta-n
    end-if
    move 0 to capa-abierta
    if sin-capa = 0
        perform abrir-grupo
    end-if
    move 0 to sin-capa
    move capa-abierta to lla-capa(llamada-n)
    move stream-dic to dic-pos
    move "Resources" to clave
    perform buscar-valor
    if val-pos not = 0
        move val-pos to recursos-pos
    end-if
    if eg-rec-x0 < eg-rec-x1
        perform mirar-losa
        if losa-i > 0
            perform pegar-losa
        else
            perform mirar-calco
            if calco-copiado = 1
                move 0 to calco-copiado
            else
                perform abrir-contenido
                perform interpretar
                if calco-nivel = llamada-n
                    move lla-dic(llamada-n) to stream-dic
                    perform guardar-calco
                end-if
            end-if
        end-if
    end-if
    if lla-capa(llamada-n) = 1
        perform cerrar-grupo
    end-if
    perform salir-llamada.

*> Lo que se dibuja a si mismo no acaba nunca. Tampoco lo que se multiplica en
*> cada nivel: tres millones de llamadas ya son varios segundos.
mirar-si-dentro.
    move 0 to ya-dentro
    if llamadas-hechas > 3000000
        move 1 to ya-dentro
        exit paragraph
    end-if
    perform varying llamada-i from llamada-n by -1 until llamada-i < 1
        if lla-dic(llamada-i) = stream-dic
            move 1 to ya-dentro
            exit perform
        end-if
    end-perform.

*> Entra stream-dic, que es lo que se va a dibujar.
entrar-llamada.
    perform guardar-estado
    add 1 to llamada-n
    add 1 to llamadas-hechas
    move stream-dic to lla-dic(llamada-n)
    move recursos-pos to lla-recursos(llamada-n)
    move eg-base to lla-base(llamada-n)
    move eg-n to lla-nivel(llamada-n)
    move base-matriz to lla-matriz(llamada-n)
    move base-extra to lla-extra(llamada-n)
    move matriz-linea to lla-linea(llamada-n)
    move matriz-texto to lla-texto(llamada-n)
    move marca-n to lla-marca(llamada-n)
    move oculto-desde to lla-oculto(llamada-n)
    move recorte-pendiente to lla-pendiente(llamada-n)
    move 0 to marca-n oculto-desde recorte-pendiente
    perform guardar-ruta
    move eg-n to eg-base.

salir-llamada.
    move lla-nivel(llamada-n) to eg-n
    move pila-eg(eg-n) to eg
    subtract 1 from eg-n
    move lla-recursos(llamada-n) to recursos-pos
    move lla-base(llamada-n) to eg-base
    move lla-matriz(llamada-n) to base-matriz
    move lla-extra(llamada-n) to base-extra
    move lla-linea(llamada-n) to matriz-linea
    move lla-texto(llamada-n) to matriz-texto
    move lla-marca(llamada-n) to marca-n
    move lla-oculto(llamada-n) to oculto-desde
    move lla-pendiente(llamada-n) to recorte-pendiente
    perform reponer-ruta
    subtract 1 from llamada-n.

*> Descomprime stream-dic una sola vez y deja el cursor sobre su contenido.
abrir-contenido.
    perform varying hecho-i from 1 by 1 until hecho-i > hecho-n
        if hecho-dic(hecho-i) = stream-dic
            move hecho-ini(hecho-i) to lugar
            move hecho-fin(hecho-i) to lim
            exit paragraph
        end-if
    end-perform
    move zona-fin to lim
    perform cargar-stream
    if hecho-n < 500
        add 1 to hecho-n
        move stream-dic to hecho-dic(hecho-n)
        move datos-ini to hecho-ini(hecho-n)
        move datos-fin to hecho-fin(hecho-n)
    end-if
    move datos-ini to lugar
    move datos-fin to lim.

*> Lee la matriz de dic-pos en matriz-a. Si falta, la identidad.
leer-matriz.
    move matriz-identidad to matriz-a
    move 6 to lista-pedidos
    perform leer-lista-numeros
    if lista-n = 6
        move lista-numeros(1:48) to matriz-a
    end-if.

*> Lee la lista de numeros de la clave, siguiendo referencias.
leer-lista-numeros.
    move 0 to lista-n lista-hay-gran
    perform buscar-valor
    if val-pos = 0
        exit paragraph
    end-if
    perform leer-lista-en-val.

leer-lista-en-val.
    move 0 to lista-n
    move val-pos to lugar
    perform leer-token
    if not es-lista-abre
        exit paragraph
    end-if
    perform until lista-n >= lista-pedidos
        move lugar to lista-lugar
        perform leer-token
        if not es-numero
            exit perform
        end-if
        add 1 to lista-n
        move tok-num to lista-num(lista-n)
        if tok-num > 1000000000000000 or tok-num < -1000000000000000
            if lista-n < 65
                move 1 to lista-hay-gran
                move tok-gran to lista-gran(lista-n)
            end-if
        end-if
        move lugar to pos-guardada
        perform leer-token
        if es-numero
            perform leer-token
            if es-palabra and tok-texto = "R"
                move lugar to pos-guardada
                move lista-lugar to val-pos
                perform resolver
                move val-pos to lugar
                perform leer-token
                move tok-num to lista-num(lista-n)
            end-if
        end-if
        move pos-guardada to lugar
    end-perform.

*> ============================================================== Colores
*> esp-indice: 1 gris, 2 RGB, 3 CMYK, 4 motivo, y los que se van leyendo.
color-directo.
    if eg-color-fijo = 1
        exit paragraph
    end-if
    if lado-color = 1
        move esp-indice to eg-rell-esp
        move 0 to eg-rell-patron
    else
        move esp-indice to eg-traz-esp
        move 0 to eg-traz-patron
    end-if
    move operandos to componentes
    perform convertir-color
    perform fijar-color.

fijar-color.
    if lado-color = 1
        move color-r to eg-rell(1)
        move color-g to eg-rell(2)
        move color-b to eg-rell(3)
    else
        move color-r to eg-traz(1)
        move color-g to eg-traz(2)
        move color-b to eg-traz(3)
    end-if.

elegir-espacio.
    if eg-color-fijo = 1
        exit paragraph
    end-if
    perform entrar-estructura
    move op-nombre to esp-nombre
    perform espacio-por-nombre
    perform salir-estructura
    if lado-color = 1
        move esp-indice to eg-rell-esp
        move 0 to eg-rell-patron
    else
        move esp-indice to eg-traz-esp
        move 0 to eg-traz-patron
    end-if
    initialize componentes
    if es-tipo(esp-indice) = 3
        move 1000000000 to compo(4)
    end-if
    if es-tipo(esp-indice) = 7
        perform varying comp-i from 1 by 1 until comp-i > 32
            move 1000000000 to compo(comp-i)
        end-perform
    end-if
    perform convertir-color
    perform fijar-color.

poner-color-espacio.
    if eg-color-fijo = 1
        exit paragraph
    end-if
    if lado-color = 1
        move eg-rell-esp to esp-indice
    else
        move eg-traz-esp to esp-indice
    end-if
    if hay-nombre = 1 and es-tipo(esp-indice) not = 4
        move 4 to esp-indice
        if lado-color = 1
            move 4 to eg-rell-esp
        else
            move 4 to eg-traz-esp
        end-if
    end-if
    if es-tipo(esp-indice) = 4
        if es-base(esp-indice) > 0
            move es-base(esp-indice) to esp-indice
            move operandos to componentes
            perform convertir-color
            perform fijar-color
        end-if
        if hay-nombre = 1
            perform entrar-estructura
            move "Pattern" to categoria
            move op-nombre to nombre-recurso
            perform buscar-recurso
            perform salir-estructura
            if lado-color = 1
                move val-pos to eg-rell-patron
            else
                move val-pos to eg-traz-patron
            end-if
        end-if
        exit paragraph
    end-if
    move operandos to componentes
    perform convertir-color
    perform fijar-color.

*> esp-nombre -> esp-indice, con los nombres directos o los recursos.
espacio-por-nombre.
    evaluate esp-nombre
        when "DeviceGray"
        when "CalGray"
        when "G"
            move 1 to esp-indice
        when "DeviceRGB"
        when "CalRGB"
        when "RGB"
            move 2 to esp-indice
        when "DeviceCMYK"
        when "CMYK"
            move 3 to esp-indice
        when "Pattern"
            move 4 to esp-indice
        when other
            move "ColorSpace" to categoria
            move esp-nombre to nombre-recurso
            perform buscar-recurso
            if val-pos = 0
                move 1 to esp-indice
            else
                perform leer-espacio
            end-if
    end-evaluate.

*> Lee el espacio de color de val-pos y los espacios en que se apoya.
leer-espacio.
    move 0 to esp-padre esp-primero esp-vueltas
    perform until val-pos = 0 or esp-vueltas > 6
        add 1 to esp-vueltas
        move 0 to esp-sigue
        move 1 to esp-hallado
        perform leer-un-espacio
        if esp-primero = 0
            move esp-hallado to esp-primero
        end-if
        if esp-padre > 0
            move esp-hallado to es-base(esp-padre)
        end-if
        move esp-hallado to esp-padre
        move esp-sigue to val-pos
    end-perform
    move esp-primero to esp-indice.

leer-un-espacio.
    perform varying esp-hallado from 5 by 1 until esp-hallado > espacio-n
        if es-pos(esp-hallado) = val-pos
            exit paragraph
        end-if
    end-perform
    move val-pos to esp-lugar lugar
    move 1 to esp-hallado
    perform leer-token
    if es-lista-abre
        perform leer-token
    end-if
    evaluate tok-texto
        when "DeviceGray"
        when "G"
            continue
        when "DeviceRGB"
        when "RGB"
            move 2 to esp-hallado
        when "DeviceCMYK"
        when "CMYK"
            move 3 to esp-hallado
        when "ICCBased"
            move lugar to val-pos
            perform resolver
            move val-pos to dic-pos
            move "N" to clave
            move 3000000000 to tok-num
            perform buscar-numero
            evaluate tok-ent
                when 1     move 1 to esp-hallado
                when 4     move 3 to esp-hallado
                when other move 2 to esp-hallado
            end-evaluate
        when "Pattern"
            move lugar to val-pos
            perform leer-token
            if es-lista-cierra or es-fin
                move 4 to esp-hallado
            else
                move 4 to esp-tipo
                perform nuevo-espacio
                perform resolver
                move val-pos to esp-sigue
            end-if
        when "Lab"
            move 6 to esp-tipo
            perform nuevo-espacio
            move 3 to es-n(esp-hallado)
            perform leer-lab
        when "CalGray"
            move 8 to esp-tipo
            perform nuevo-espacio
            perform leer-calibrado
        when "CalRGB"
            move 9 to esp-tipo
            perform nuevo-espacio
            move 3 to es-n(esp-hallado)
            perform leer-calibrado
        when "Indexed"
        when "I"
            perform leer-indexado
        when "Separation"
        when "DeviceN"
            perform leer-separacion
    end-evaluate.

*> El diccionario que sigue al nombre del espacio, en dic-pos.
abrir-datos-espacio.
    move lugar to val-pos
    perform resolver
    move val-pos to dic-pos.

leer-lab.
    perform abrir-datos-espacio
    move "Range" to clave
    move 4 to lista-pedidos
    perform leer-lista-numeros
    if lista-n < 4
        move 4 to lista-n
        move -100000000000 to lista-num(1) lista-num(3)
        move 100000000000 to lista-num(2) lista-num(4)
    end-if
    perform guardar-lista
    move fn-primero to es-tabla(esp-hallado).

*> Guarda las tres gammas y la matriz, con el blanco llevado a D50.
leer-calibrado.
    perform abrir-datos-espacio
    move "WhitePoint" to clave
    move 3 to lista-pedidos
    perform leer-lista-numeros
    if lista-n < 3 or lista-num(1) <= 0 or lista-num(3) <= 0
        move 950500000 to lista-num(1)
        move 1000000000 to lista-num(2)
        move 1089000000 to lista-num(3)
    end-if
    move lista-numeros(1:24) to deg-coordenadas(1:24)
    move "Gamma" to clave
    if esp-tipo = 8
        move 1000000000 to tok-num
        perform buscar-numero
        move tok-num to lista-num(1)
        move 1 to lista-n
        perform guardar-lista
        move fn-primero to es-tabla(esp-hallado)
        exit paragraph
    end-if
    perform leer-lista-numeros
    if lista-n < 3
        move 3 to lista-n
        move 1000000000 to lista-num(1) lista-num(2) lista-num(3)
    end-if
    perform guardar-lista
    move fn-primero to es-tabla(esp-hallado)
    move "Matrix" to clave
    move 9 to lista-pedidos
    perform leer-lista-numeros
    if lista-n < 9
        move 9 to lista-n
        initialize lista-numeros
        move 1000000000 to lista-num(1) lista-num(5) lista-num(9)
    end-if
*>  Paso de su blanco a D50 por el metodo de Bradford.
    move deg-coordenadas(1:24) to cono-xyz(1:24)
    perform xyz-a-conos
    compute cono-factor(1) = 996317000 * 1000000000 / cono(1)
    compute cono-factor(2) = 1020431000 * 1000000000 / cono(2)
    compute cono-factor(3) = 818324000 * 1000000000 / cono(3)
    perform varying comp-i from 1 by 3 until comp-i > 7
        move lista-numeros(comp-i * 8 - 7:24) to cono-xyz(1:24)
        perform xyz-a-conos
        compute cono(1) = cono(1) * cono-factor(1) / 1000000000
        compute cono(2) = cono(2) * cono-factor(2) / 1000000000
        compute cono(3) = cono(3) * cono-factor(3) / 1000000000
        compute lista-num(comp-i) = 0.9869929 * cono(1)
            - 0.1470543 * cono(2) + 0.1599627 * cono(3)
        compute lista-num(comp-i + 1) = 0.4323053 * cono(1)
            + 0.5183603 * cono(2) + 0.0492912 * cono(3)
        compute lista-num(comp-i + 2) = -0.0085287 * cono(1)
            + 0.0400428 * cono(2) + 0.9684867 * cono(3)
    end-perform
    perform guardar-lista.

xyz-a-conos.
    compute cono(1) = 0.8951 * cono-x(1) + 0.2664 * cono-x(2)
        - 0.1614 * cono-x(3)
    compute cono(2) = -0.7502 * cono-x(1) + 1.7135 * cono-x(2)
        + 0.0367 * cono-x(3)
    compute cono(3) = 0.0389 * cono-x(1) - 0.0685 * cono-x(2)
        + 1.0296 * cono-x(3)
    perform varying comp-j from 1 by 1 until comp-j > 3
        if cono(comp-j) = 0
            move 1 to cono(comp-j)
        end-if
    end-perform.

nuevo-espacio.
    if espacio-n < 200
        add 1 to espacio-n
    end-if
    move espacio-n to esp-hallado
    move esp-lugar to es-pos(esp-hallado)
    move esp-tipo to es-tipo(esp-hallado)
    move 1 to es-n(esp-hallado)
    move 1 to es-base(esp-hallado)
    move 0 to es-funcion(esp-hallado) es-tabla(esp-hallado).

leer-indexado.
    move 5 to esp-tipo
    perform nuevo-espacio
    move lugar to esp-base-lugar
    perform saltar-valor
    perform leer-token
    move tok-ent to es-maximo(esp-hallado)
    if tok-ent < 0
        move 0 to es-maximo(esp-hallado)
    end-if
    if tok-ent > 255
        move 255 to es-maximo(esp-hallado)
    end-if
    move lugar to val-pos
    perform resolver
    move val-pos to lugar
    perform leer-token
    if es-cadena
        perform descifrar-cadena
        perform preparar-salida
        if cad-largo > 0
            move cadena(1:cad-largo) to doc(salida-ini:cad-largo)
        end-if
        compute salida-pos = salida-ini + cad-largo
        perform cerrar-salida
        move salida-ini to es-tabla(esp-hallado)
    else
        if es-dic-abre
            move stream-dic to esp-guarda-dic
            move val-pos to stream-dic
            perform cargar-stream
            move datos-ini to es-tabla(esp-hallado)
            move esp-guarda-dic to stream-dic
        end-if
    end-if
    move esp-base-lugar to val-pos
    perform resolver
    move val-pos to esp-sigue.

leer-separacion.
    move 7 to esp-tipo
    perform nuevo-espacio
    move lugar to esp-base-lugar
    perform leer-token
    if es-lista-abre
        move 0 to es-n(esp-hallado)
        perform forever
            perform leer-token
            if not es-nombre
                exit perform
            end-if
            add 1 to es-n(esp-hallado)
        end-perform
    end-if
    move lugar to esp-base-lugar
    perform saltar-valor
    move lugar to val-pos
    perform resolver
    move val-pos to fun-pos
    perform preparar-funcion
    move fn-raiz to es-funcion(esp-hallado)
    move esp-base-lugar to val-pos
    perform resolver
    move val-pos to esp-sigue.

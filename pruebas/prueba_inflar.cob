*> Solo para pruebas: descomprime un fichero zlib y guarda los bytes.
*> Uso: prueba_inflar entrada.z salida.bin MAXIMO
identification division.
program-id. prueba-inflar.

data division.
working-storage section.
01  zona                    pic x(201326592) based.
01  puntero                 usage pointer.
01  ruta-entrada            pic x(1024).
01  ruta-salida             pic x(1024).
01  maximo-texto            pic x(12).
01  acceso                  binary-char unsigned value 1.
01  compartir               binary-char unsigned value 0.
01  dispositivo             binary-char unsigned value 0.
01  indicador               binary-char unsigned value 128.
01  manejador               pic x(4) comp-x.
01  desplazamiento          pic x(8) comp-x value 0.
01  cantidad                pic x(4) comp-x value 0.
01  ent-ini                 binary-double value 1.
01  ent-fin                 binary-double.
01  sal-ini                 binary-double.
01  sal-max                 binary-double.
01  sal-fin                 binary-double.
01  estado                  binary-long.
01  modo                    binary-long value 0.
01  cero                    binary-double value 0.
01  corte                   pic x(24).

procedure division.
principal.
    accept ruta-entrada from argument-value
    accept ruta-salida from argument-value
    accept maximo-texto from argument-value
    allocate 201326592 characters initialized returning puntero
    set address of zona to puntero
    call "CBL_OPEN_FILE" using ruta-entrada acceso compartir dispositivo
        manejador
    call "CBL_READ_FILE" using manejador desplazamiento cantidad
        indicador zona
    move desplazamiento to ent-fin cantidad
    move 0 to desplazamiento indicador
    call "CBL_READ_FILE" using manejador desplazamiento cantidad
        indicador zona
    call "CBL_CLOSE_FILE" using manejador

    compute sal-ini = ent-fin + 1
    compute sal-max = ent-fin + function numval(maximo-texto)
    call "inflar" using zona zona ent-ini ent-fin sal-ini sal-max sal-fin
        estado modo sal-max cero corte

    if estado = 0
        move 2 to acceso
        call "CBL_CREATE_FILE" using ruta-salida acceso compartir
            dispositivo manejador
        compute cantidad = sal-fin - sal-ini + 1
        if cantidad > 0
            call "CBL_WRITE_FILE" using manejador desplazamiento cantidad
                indicador zona(sal-ini:cantidad)
        end-if
        call "CBL_CLOSE_FILE" using manejador
    end-if
    move estado to return-code
    stop run.

end program prueba-inflar.

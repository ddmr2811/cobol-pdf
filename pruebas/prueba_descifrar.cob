*> Prueba el descifrado con los ejemplos publicados de cada algoritmo.
identification division.
program-id. prueba-descifrar.
data division.
working-storage section.
01  zona                    pic x(268435456) based.
01  puntero                 usage pointer.
copy "cifra-datos.cpy".
01  vuelta                  binary-long.
01  malos                   binary-long value 0.

procedure division.
    allocate 1048576 characters initialized returning puntero
    set address of zona to puntero
*> AES-256 en CBC, SP 800-38A, F.2.6.
    set ci-descifrar to true
    move 3 to ci-metodo
    move x"603DEB1015CA71BE2B73AEF0857D77811F352C073B6108D72D9810A30914DFF4"
        to ci-clave
    move x"000102030405060708090A0B0C0D0E0F" to zona(1:16)
    move x"F58C4C04D6E5F1BA779EABFB5F7BFBD6" to zona(17:16)
    move x"9CFC4E967EDB808D679F777BC6702C7D" to zona(33:16)
    move 1 to ci-ini
    move 48 to ci-fin
    move 1001 to ci-sal
    call "descifrar" using zona cifra
    if zona(1001:32) not =
            x"6BC1BEE22E409F96E93D7E117393172AAE2D8A571E03AC9C9EB76FAC45AF8E51"
        display "FALLO AES-256"
        add 1 to malos
    end-if
    if malos = 0
        display "BIEN"
    else
        move 1 to return-code
    end-if
    stop run.

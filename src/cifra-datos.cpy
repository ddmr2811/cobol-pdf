*> ============================================================== Cifrado
*> Lo que comparten el lector y el subprograma descifrar.
01  cifra.
    05 ci-orden             binary-long.
       88 ci-preparar       value 1.
       88 ci-descifrar      value 2.
*> 0 bien, 1 hace falta contrasena, 2 datos danados.
    05 ci-estado            binary-long.
    05 ci-r                 binary-long.
    05 ci-largo             binary-long.
    05 ci-metadatos         binary-long.
    05 ci-p                 binary-long.
    05 ci-id-n              binary-long.
    05 ci-id                pic x(256).
    05 ci-o                 pic x(48).
    05 ci-u                 pic x(48).
    05 ci-ue                pic x(32).
    05 ci-clave             pic x(32).
*> 0 sin cifrar, 1 RC4, 2 AES con clave por objeto, 3 AES con la clave comun.
    05 ci-metodo            binary-long.
    05 ci-num               binary-long.
    05 ci-gen               binary-long.
    05 ci-ini               binary-double.
    05 ci-fin               binary-double.
    05 ci-sal               binary-double.
    05 ci-sal-fin           binary-double.

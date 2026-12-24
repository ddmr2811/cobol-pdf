*> ================================================== Repaso mas fino
*> Donde dos figuras se tocan, cada una suaviza su borde y entre las dos dejan
*> ver el fondo. En una pagina llena de bordes asi, o de grupos repetidos, se
*> dibuja otra vez a mas resolucion y se reduce.
*> Subfilas con borde por pixel de la hoja que lo piden, y las que ya cuestan
*> demasiado. Un borde vertical deja 8 en cada pixel que cruza.
78  fino-desde              value 6.
78  fino-hasta              value 480.
*> Puntos por lado de pixel: como mucho, y ahora mismo.
01  fino-tope               binary-long value 4.
01  fino                    binary-long value 1.
*> Puntos por pixel de lo que se esta pintando: en una losa, uno.
01  grano                   binary-long value 1.
01  grosor-fondo            binary-long value 0.
01  fino-forzado            binary-long value 0.
*> Subfilas que cruzan las aristas de la figura, y las de toda la hoja.
01  figura-bordes           binary-double value 0.
01  fino-bordes             binary-double value 0.
01  fino-figuras            binary-long value 0.
01  fino-ancho              binary-long.
01  fino-alto               binary-long.
01  fino-suma               binary-long.
01  fino-mitad              binary-long.
01  fino-de                 binary-long.
01  fino-fila               binary-long.
01  fino-celda              binary-long.
01  fino-i                  binary-long.
01  fino-sumas.
    05 fino-sum             binary-long occurs 12300.

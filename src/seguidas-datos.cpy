*> ============================================ Paginas seguidas
*> Un mismo proceso dibuja varias paginas y aprovecha las fuentes y los
*> flujos ya leidos. Solo si la anterior ha sido sencilla: lo demas deja
*> demasiadas cosas a medias, y es mas seguro empezar en un proceso nuevo.
01  se-puede-seguir         binary-long.
01  paginas-arbol           binary-double.
*> La pagina que esta dibujando el hijo, a la vista del padre.
01  hechas-aqui             binary-long.
01  cuenta-puntero          usage pointer value null.
01  cuenta-direccion redefines cuenta-puntero binary-double.
01  cuenta                  based.
    05 cuenta-hechas        binary-long.
01  cuenta-tamano           binary-double value 4096.

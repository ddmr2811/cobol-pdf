# COBOL PDF

Lector de PDF con motor propio en COBOL. Abre el fichero, interpreta la página y dibuja cada píxel sin usar otro motor PDF. Entiende PDF corrientes con texto, fotos y gráficos, también cifrados y escaneados.

## Compilar y probar

```bash
terceros/gnucobol.sh
./compilar.sh pruebas
python3 pruebas/probar.py
python3 pruebas/comparar.py
```

`terceros/gnucobol.sh` baja GnuCOBOL 3.2 y GMP 6.3.0, comprueba su SHA-256 y los compila en `build/gnucobol`, sin instalar nada en el sistema. Necesita un compilador de C, `make` y `curl`. Con `GNUCOBOL=carpeta` se usa otro GnuCOBOL.

El guion cambia una línea del compilador, porque en los chips ARM GnuCOBOL 3.2 recorta a 32 bits los números de 64 que están en tablas y el lector dibujaría mal. `compilar.sh` comprueba ese recorte y se para si lo encuentra.

Está probado en Linux x86-64 y en un MacBook Air M5 con macOS 27.2. En el Mac, con la 0.6.2, salen idénticas a las de Linux las 70 páginas de prueba (las 68 de una versión anterior de la conformidad de PDF Arena y dos más) y 96 casos hostiles y de los arreglos, sin ninguna caída. Los monstruos se probaron allí con la 0.6.1: 15 de las 16 sesiones salieron idénticas a las de Linux, y la que falta, `gigapixel`, solo se comprobó con la 0.6.0, y también salió idéntica. Las demás pruebas de este documento son de Linux.

El binario `build/cobolpdf` lee sus fuentes y tablas de `recursos`, en la carpeta donde se compiló. Si se mueve la carpeta, hay que compilar otra vez.

- `probar.py` comprueba dibujos cuyo resultado se conoce de antemano, incluidos los cifrados y escaneados, el descompresor contra zlib y los errores.
- `comparar.py` contrasta documentos con MuPDF y deja en `build/comparar` una imagen con el resultado de COBOL, el de MuPDF y la diferencia. Con `fichero.pdf LADO_PX PAGINA` compara solo ese.
- `corpus.py CARPETA` pasa una carpeta entera de PDF y deja en `build/corpus` una tabla y las páginas distintas. Los PDF públicos descargados están en `build/corpus` y no forman parte del proyecto.

Las tres necesitan PyMuPDF y NumPy en Python.

## Usarlo

```bash
./build/cobolpdf pruebas/navegador.pdf 1000 build/ejemplo 1
```

Los argumentos son `fichero.pdf LADO_PX PREFIJO PAGINA [PAGINA...]`, como pide `medir/adaptadores/comun.h` de PDF Arena. Crea `build/ejemplo_p1.ppm` (P6) y escribe una línea JSON por paso, en cuanto termina:

```json
{"paso":"motor","nombre":"COBOL PDF","version":"0.6.2"}
{"paso":"abrir","s":0.003,"paginas":1}
{"paso":"pagina","n":1,"s":0.03,"pt":[612,792],"px":[773,1000]}
```

`s` son segundos de reloj, sin contar la escritura del PPM. Con varias páginas, el fichero se abre una vez y las páginas se dibujan una detrás de otra en un proceso hijo. Las sencillas comparten proceso, y tras una complicada se crea otro. Si una falla, sale su línea con `"error"` y se sigue con las demás.

Una página que pasa de 0,25 segundos se reparte entre todos los núcleos, con un proceso para cada uno y filas distintas. Las hojas de cuatro millones de píxeles o más se reparten desde el principio, y un contenido muy largo se descomprime y se lee también entre varios. El dibujo es el mismo con cualquier número de núcleos. `COBOLPDF_NUCLEOS=4` pone un tope, y con `1` no se reparte.

`COBOLPDF_SISTEMA=carpeta/` cambia la carpeta donde se buscan las fuentes del sistema. En macOS es `/System/Library/Fonts/Supplemental/`; en Linux no se busca en ninguna.

## Resultados con PDF públicos

Medidos el 23 de diciembre de 2026 con la versión 0.3.0 a 700 px de lado, frente a MuPDF. «Parecida» significa que, tras suavizar un píxel, no más del 2 % de los píxeles cambia mucho. Con la 0.6.0 se ha repetido la primera página de los 1.133 PDF de pdf.js, a 800 px y con el criterio de PDF Arena: 1.000 coinciden con MuPDF, frente a 973 de la 0.4.0, y ninguna de las que coincidían ha empeorado.

| Colección | Páginas | Parecidas | Distintas | Sin comparar |
|---|---|---|---|---|
| Pruebas de pdf.js, primera página de cada PDF | 1.119 | 993 | 108 | 18 |
| PDF reales enlazados por pdf.js, hasta cinco páginas de cada uno | 521 | 511 | 10 | 0 |

- De las 18 de pdf.js, 11 tampoco las abre MuPDF, 6 las dibuja solo COBOL y una falla solo en COBOL, porque usa Brotli.
- Las distintas no son todas fallos nuestros: unas 25 son JBIG2 que MuPDF dibuja mal, y muchas otras son páginas pequeñas con una fuente prestada diferente.
- Ninguna se cuelga ni se cae. Tampoco lo hacen miles de PDF estropeados a propósito.
- La colección de pdf.js son pruebas difíciles hechas para romper lectores. No representa el uso normal ni la puntuación de PDF Arena.

## Resultados locales con PDF Arena

**No son oficiales.** Medidos el 25 de diciembre de 2026 con la versión 0.6.2, salvo donde se dice otra cosa, y los programas de la arena en su commit `b6d85e4` (conformidad, estabilidad y páginas corrientes, en `0f8deee`), en un Linux x86-64 de 8 núcleos y 16 hilos compartido con otros trabajos y con la semilla 90417. La arena mide en un Apple M1 Pro y con sus propias semillas.

| Prueba | Resultado |
|---|---|
| Páginas corrientes | 320 de 320 |
| Conformidad | 98 de 98 |
| Estabilidad | 120 de 120, y 150 de 150 PDF estropeados al azar |
| Interactividad | 0,89 con la 0.6.1 y la máquina a media carga (desplazarse 2 ms, saltar de página 4 ms, ampliar 14 ms, página gigante 1,5 s) |
| Monstruos | las 16 sesiones terminadas y dadas por buenas antes de 90 s |
| Fidelidad | 0,96 |

- **Tiempos de los monstruos**, con la 0.6.0 y la máquina cargada: babel 0,1 y 0,2 s, guiones 0,3 s, abismo 1,7 s, infinito 1,8, 4 y 5,9 s, oráculo 3,2 s, helipuerto 3,5 s, fractal 5,2 s, cebolla 9,4 s, ovillo 13 s, gigapixel 14 s, malla 19 s y enigma y firmamento 22 s.
- **Diferencia con la imagen exacta**, donde 0 es idéntica y desde 16 no puntúa: enigma y firmamento 0, helipuerto 0,4, infinito de 0,5 a 1,7, ovillo 0,7, oráculo 0,7, fractal 0,8, guiones 0,9, cebolla 0,2, babel 0,6 y 0,9, y gigapixel 1,9.
- **Memoria**: gigapixel llega a 2 GB en el proceso mayor, y abismo reparte más de 1 GB entre varios.
- **PDF reales**: la prueba completa compara con cuatro motores y aquí solo hay dos, MuPDF y PDFium. De las 813 páginas que juzga la arena, 808 coinciden con alguno de los dos. De las otras cinco, cuatro piden fuentes que no están en este Linux (Arial Narrow, Arial Bold, Times New Roman Bold e Impact) y una pide contraseña.
- **Fuentes del sistema**: en el MacBook Air M5, 22 de las páginas reales que juzga la arena usan las letras de macOS. Comparadas con PDFKit, con el margen de la arena, 17 coinciden; con las letras que trae el lector coincidían 16. No coinciden `bug1050040`, `bug1671312_ArialNarrow` y `bug864847`, estas dos últimas por muy poco (1,04 % de bloques distintos, con un límite del 1 %), ni `issue2840` e `issue5244`, donde PDFKit dibuja otra cosa.
- **En el MacBook Air M5**, con la versión 0.6.1 y sus 10 núcleos, la interactividad da 0,90 en tres vueltas (desplazarse 1,8 ms, saltar de página 3,3 ms, ampliar de 11 a 13 ms, página gigante 1,4 s); con la 0.6.0 daba 0,85, y desplazarse costaba 4 ms. Tiempo de dibujo de los monstruos, sin contar abrir el fichero: babel 0,05 y 0,2 s, guiones 0,3 s, infinito 1,3, 3 y 3,1 s, abismo 1,4 s, oráculo 2,3 s, fractal 3,7 s, helipuerto 4,1 s, cebolla 5,9 s, ovillo 9 s, firmamento 13 s, malla 14 s y enigma 20 s. Gigapixel, con la 0.6.0, 14 s.

## Qué dibuja de forma aproximada

Algunos casos no se dibujan copia a copia. Se deciden por el tamaño en pantalla y las repeticiones, no por el fichero:

- **Mosaicos diminutos**: si cada celda mide 1,25 píxeles o menos, se pinta su color medio. Llega hasta 4 píxeles cuando harían falta más de 20.000 celdas.
- **Mosaicos girados**: si hay 8 celdas o más, se dibuja una celda ampliada y cada píxel sale de ahí, con la media de lo que ve. Así no quedan juntas entre celdas.
- **Letras diminutas**: por debajo de un cuarto de píxel de alto, cada letra es una caja con la misma tinta.
- **Grupos repetidos**: un grupo de transparencia aislado que se pide más de 64 veces a 65 píxeles o menos se dibuja una vez en una losa, y las demás copias salen de ahí reducidas.

Tres atajos no aproximan nada:

- **Plantillas**: si una página empieza con el mismo formulario que la anterior, con el mismo estado y sobre los mismos píxeles, se copia el resultado de la anterior. Se comprueban los tres.
- **Fondos lisos**: un rectángulo opaco de filas enteras se pinta copiando el color, con sus bordes laterales calculados una vez.
- **Recortes encadenados**: cuando a cada recorte le sigue un relleno que lo tapa entero, el color queda pendiente y solo se pinta lo que el siguiente recorte deja fuera.

Además, una página pequeña llena de bordes que se tocan, o con grupos repetidos, se dibuja otra vez a 2 o 4 veces su tamaño y se reduce. Se decide contando los bordes de la página, no por el tiempo ni por el fichero.

## De quién es el código

El lector está escrito desde cero para este proyecto, con IA. No copia ni envuelve ningún motor PDF, ni zlib, ni FreeType, ni libjpeg, ni OpenJPEG, ni jbig2dec, ni OpenSSL. Lo que sí viene de fuera:

- **GnuCOBOL** compila el programa, y su biblioteca `libcob` aporta la lectura de ficheros y la aritmética decimal. El reloj, la memoria y los procesos hijos son llamadas al sistema.
- **Normas públicas**: los formatos PDF, Deflate, JPEG, JPEG 2000, JBIG2, fax T.4 y T.6, TrueType, CFF y Type1, los cifrados RC4, AES, MD5 y SHA-2, y los algoritmos conocidos para leerlos. Sus tablas son datos de esas normas.
- **Fuentes libres** en `recursos/fuentes` (Liberation, URW, DejaVu y Droid Sans Fallback), para cuando el PDF no trae sus letras. En macOS, si el PDF pide Arial, Times New Roman, Courier New, Impact u otra de las que trae el sistema, se usa la del sistema.
- **Una tabla de pdf.js** (Apache 2.0), con el orden de las letras de Calibri: 115 parejas de números.
- **CMap de Adobe** para chino, japonés y coreano, en `recursos/cmap`.
- **Colores de tinta**: la tabla para pasar CMYK a RGB (`src/tintas-datos.cpy`, nueve pasos por tinta) se midió en la salida de MuPDF con `herramientas/tintas.py`.

El código propio es Copyright (C) 2026 ddmr2811 y se distribuye con la licencia GNU AGPL 3.0, en `LICENSE`. [NOTICE.md](NOTICE.md) detalla cada pieza ajena y su licencia.

MuPDF y Python solo crean pruebas y comparan resultados. El lector no los usa.

## Qué admite

- **Estructura**: tablas xref clásicas, en stream y mixtas, objetos comprimidos, revisiones, varias páginas, giros, `CropBox`, capas y anotaciones con aspecto propio. Reconstruye la tabla si está rota.
- **Cifrado**: RC4 de 40 a 128 bits y AES de 128 y 256, si el PDF se abre sin contraseña.
- **Compresión**: Flate, LZW, ASCII85, hexadecimal y RunLength.
- **Escaneados**: fax de grupo 3 y 4, JBIG2, JPEG 2000 y JPEG base y progresivo.
- **Texto**: fuentes TrueType, CFF, Type1 y Type3, simples y compuestas, incrustadas o sustituidas. Chino, japonés y coreano, también en vertical.
- **Dibujo**: curvas, trazos, guiones, recortes, motivos, los siete tipos de degradado, grupos de transparencia, máscaras y modos de mezcla, con bordes suavizados.
- **Imágenes**: de 1 a 16 bits, con paleta, máscaras y transparencia, giradas o dentro del contenido.
- **Color**: gris, RGB, CMYK, Lab, tintas planas e ICC. El perfil ICC no se aplica, solo se mira cuántos canales tiene.

`LADO_PX` va de 1 a 4096 y de un fichero de más de 512 MB solo se cargan el principio y el final. Lo de en medio solo puede ser una imagen Flate de 8 bits, que se lee por trozos. Si algo suelto de la página no se entiende, se avisa por stderr y se dibuja el resto. Los errores que impiden seguir salen en JSON, con `"error"`, salvo los de uso, que van por stderr. Códigos de salida: 1 uso, 2 PDF no válido, 3 no admitido, 4 sistema.

## Qué falta

- PDF que piden contraseña y cifrado con certificado.
- Compresión Brotli, todavía muy rara en PDF.
- Aplicar los perfiles ICC.
- Dibujar los campos de formulario que no traen su aspecto hecho.
- Sustituir mejor las fuentes no incrustadas cuando el sistema no las tiene: a veces cambia el grosor o la forma de la letra.
- Velocidad en algunas páginas enormes: `enigma`, `firmamento` y `malla` tardan unos 20 segundos, aun con varios núcleos.
- Ficheros de más de 512 MB con otra cosa que no sea una imagen enorme en el centro.

## Dónde está cada cosa

- `src/cobolpdf.cob`: programa principal. `datos.cpy` explica cómo se hacen las cuentas rápidas.
- `src/lexico.cpy`, `objetos.cpy`, `streams.cpy` e `inflar.cob`: leer y descomprimir.
- `src/cifrado.cpy` y `descifrar.cob`: PDF cifrados.
- `src/pagina.cpy`, `operadores.cpy` y `trazado.cpy`: interpretar la página y pintar. `anotaciones.cpy` añade las anotaciones.
- `src/degradados.cpy`, `funciones.cpy` y `grupos.cpy`: degradados, funciones de color y transparencia.
- `src/mosaicos.cpy`, `telas.cpy` y `losas.cpy`: motivos repetidos, los girados y grupos repetidos. `aplazados.cpy`: recortes encadenados. `diminutas.cpy`: letras diminutas. `fino.cpy`: segunda pasada con más detalle.
- `src/reparto.cpy`: el reparto entre núcleos. `franjas.cpy` e `inflado.cpy` reparten los contenidos muy largos y su descompresión, `seguidas.cpy` pasa de una página a otra y `calcos.cpy` guarda la plantilla. `lotes.cpy` calcula por filas las funciones PostScript largas.
- `src/texto.cpy`, `fuentes.cpy`, `letras.cpy` y `nombres.cpy`: texto.
- `src/imagen.cpy` y `jpeg.cpy`: imágenes. `gigantes.cpy`: las que no caben descomprimidas. `fax.cob`, `jbig2.cob`, `jpx.cob` y `mq.cpy`: formatos de escáner.
- `pruebas/formatos.py`: crea las imágenes de fax y JBIG2 de las pruebas.

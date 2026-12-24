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

Está probado en Linux x86-64 y en un MacBook Air M5 con macOS 27.2. En el Mac salen idénticas a las de Linux las 70 páginas de prueba (las 68 de conformidad de PDF Arena y dos más) y las 15 sesiones de los PDF monstruo que se abren. Las demás pruebas de este documento son de Linux.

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
{"paso":"motor","nombre":"COBOL PDF","version":"0.4.0"}
{"paso":"abrir","s":0.003,"paginas":1}
{"paso":"pagina","n":1,"s":0.03,"pt":[612,792],"px":[773,1000]}
```

`s` son segundos de reloj, sin contar la escritura del PPM. Con varias páginas, el fichero se abre una vez y cada página se dibuja en un proceso hijo, una detrás de otra. Si una falla, sale su línea con `"error"` y se sigue con las demás.

Una página que pasa de 0,25 segundos se reparte entre todos los núcleos, con un proceso para cada uno y filas distintas. El dibujo es el mismo con cualquier número de núcleos. `COBOLPDF_NUCLEOS=4` pone un tope, y con `1` no se reparte.

## Resultados con PDF públicos

Medidos el 23 de diciembre de 2026 con la versión 0.3.0 a 700 px de lado, frente a MuPDF. «Parecida» significa que, tras suavizar un píxel, no más del 2 % de los píxeles cambia mucho.

| Colección | Páginas | Parecidas | Distintas | Sin comparar |
|---|---|---|---|---|
| Pruebas de pdf.js, primera página de cada PDF | 1.119 | 993 | 108 | 18 |
| PDF reales enlazados por pdf.js, hasta cinco páginas de cada uno | 521 | 511 | 10 | 0 |

- De las 18 de pdf.js, 11 tampoco las abre MuPDF, 6 las dibuja solo COBOL y una falla solo en COBOL, porque usa Brotli.
- Las distintas no son todas fallos nuestros: unas 25 son JBIG2 que MuPDF dibuja mal, y muchas otras son páginas pequeñas con una fuente prestada diferente.
- Ninguna se cuelga ni se cae. Tampoco lo hacen miles de PDF estropeados a propósito.
- La colección de pdf.js son pruebas difíciles hechas para romper lectores. No representa el uso normal ni la puntuación de PDF Arena.

## Resultados locales con PDF Arena

**No son oficiales.** Medidos el 24 de diciembre de 2026 con la versión 0.4.0 y los programas de la arena en su commit `7c0612b`, en un Linux x86-64 de 16 núcleos compartido con otros trabajos y con la semilla 90417. La arena mide en un Apple M1 Pro y con sus propias semillas.

| Prueba | Resultado |
|---|---|
| Páginas corrientes | 200 de 200, también con la semilla 551203 |
| Conformidad | 68 de 68, también con las semillas 551203 y 7 |
| Estabilidad | 58 de 58, y 150 de 150 PDF estropeados al azar |
| Interactividad | 0,54 (desplazarse 12 ms, saltar de página 11 ms, ampliar 39 ms, página gigante 50 s). Con la máquina menos cargada, 0,62 y 27 s |
| Monstruos | 15 de 16 sesiones terminadas y dadas por buenas antes de 90 s |

- **Tiempos de los monstruos**, con la máquina cargada: guiones 0,1 s, fractal 1,1 s, babel 1,1 y 5,1 s, oráculo 4,6 s, infinito 7, 9 y 10 s, ovillo 24 s, malla 28 s, enigma 36 s, firmamento 39 s, abismo 48 s, helipuerto 49 s y cebolla 61 s.
- **El ovillo se queda lejos de la imagen exacta**: su diferencia es 21, y la arena deja de sumar fidelidad a partir de 16.
- **No se abre**: gigapixel, que mide 2,5 GB y pasa del tope de 512 MB.
- **PDF reales**: no se ha podido pasar la prueba completa, porque compara con cuatro motores y aquí solo hay MuPDF. En sus 816 páginas, con MuPDF como único juez y su mismo criterio, 789 coinciden, 22 no y 5 no las abre MuPDF.
- **En el MacBook Air M5**, con sus 10 núcleos, terminan las mismas 15 sesiones. Tiempo de dibujo, sin contar abrir el fichero: guiones 0,1 s, babel 0,4 y 1,7 s, infinito 0,6, 1,8 y 2 s, fractal 0,6 s, oráculo 2,7 s, ovillo 9 s, firmamento 14 s, malla 15 s, helipuerto 17 s, abismo 21 s, enigma 22 s y cebolla 42 s.

## Qué dibuja de forma aproximada

Dos casos no se dibujan copia a copia. Se deciden por el tamaño en pantalla y las repeticiones, no por el fichero:

- **Mosaicos diminutos**: si cada celda mide 1,25 píxeles o menos, se pinta su color medio. Llega hasta 4 píxeles cuando harían falta más de 20.000 celdas.
- **Grupos repetidos**: un grupo de transparencia aislado que se pide más de 64 veces a 65 píxeles o menos se dibuja una vez en 128 × 128, y las demás copias salen de ahí reducidas.

## De quién es el código

El lector está escrito desde cero para este proyecto, con IA. No copia ni envuelve ningún motor PDF, ni zlib, ni FreeType, ni libjpeg, ni OpenJPEG, ni jbig2dec, ni OpenSSL. Lo que sí viene de fuera:

- **GnuCOBOL** compila el programa, y su biblioteca `libcob` aporta la lectura de ficheros y la aritmética decimal. El reloj, la memoria y los procesos hijos son llamadas al sistema.
- **Normas públicas**: los formatos PDF, Deflate, JPEG, JPEG 2000, JBIG2, fax T.4 y T.6, TrueType, CFF y Type1, los cifrados RC4, AES, MD5 y SHA-2, y los algoritmos conocidos para leerlos. Sus tablas son datos de esas normas.
- **Fuentes libres** en `recursos/fuentes` (Liberation, DejaVu y Droid Sans Fallback), para cuando el PDF no trae sus letras.
- **CMap de Adobe** para chino, japonés y coreano, en `recursos/cmap`.
- **Colores de tinta**: los 16 colores base para pasar CMYK a RGB se midieron en la salida de MuPDF.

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

`LADO_PX` va de 1 a 4096 y el fichero puede medir hasta 512 MB. Si algo suelto de la página no se entiende, se avisa por stderr y se dibuja el resto. Los errores que impiden seguir salen en JSON, con `"error"`, salvo los de uso, que van por stderr. Códigos de salida: 1 uso, 2 PDF no válido, 3 no admitido, 4 sistema.

## Qué falta

- PDF que piden contraseña y cifrado con certificado.
- Compresión Brotli, todavía muy rara en PDF.
- Aplicar los perfiles ICC.
- Dibujar los campos de formulario que no traen su aspecto hecho.
- Sustituir mejor las fuentes no incrustadas: a veces cambia el grosor o la forma de la letra.
- Velocidad en páginas enormes: algunas tardan de medio minuto a un minuto, aun con varios núcleos.
- Ficheros de más de 512 MB.

## Dónde está cada cosa

- `src/cobolpdf.cob`: programa principal. `datos.cpy` explica cómo se hacen las cuentas rápidas.
- `src/lexico.cpy`, `objetos.cpy`, `streams.cpy` e `inflar.cob`: leer y descomprimir.
- `src/cifrado.cpy` y `descifrar.cob`: PDF cifrados.
- `src/pagina.cpy`, `operadores.cpy` y `trazado.cpy`: interpretar la página y pintar. `anotaciones.cpy` añade las anotaciones.
- `src/degradados.cpy`, `funciones.cpy` y `grupos.cpy`: degradados, funciones de color y transparencia.
- `src/mosaicos.cpy` y `losas.cpy`: motivos repetidos y grupos repetidos.
- `src/reparto.cpy`: el reparto entre núcleos. `lotes.cpy` calcula por filas las funciones PostScript largas.
- `src/texto.cpy`, `fuentes.cpy`, `letras.cpy` y `nombres.cpy`: texto.
- `src/imagen.cpy` y `jpeg.cpy`: imágenes. `fax.cob`, `jbig2.cob`, `jpx.cob` y `mq.cpy`: formatos de escáner.
- `pruebas/formatos.py`: crea las imágenes de fax y JBIG2 de las pruebas.

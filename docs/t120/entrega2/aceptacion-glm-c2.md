# T-120 · Aceptación de la corrección 2 de la entrega 2 (GLM, 23-nov)

**Dictamen: PASA**, con dos observaciones nuevas, las dos **P3** y ninguna de la
corrección: T120-E2-04 (el teléfono acostado a 800 × 360 arma la oficina sin
errores, pero al montar no enseña ninguna celda del plano) y T120-E2-05 (con un
arrastre en curso, un segundo contacto que baja y sube sobre la celda de origen
abre el detalle y corta el arrastre). Y un dato que importa para la decisión de
Carlos sobre el arreglo de fondo: **O-120-8 no es solo de la laptop táctil;
llega al teléfono acostado de 915 × 412 y a la tableta de 1280 × 800**, medido.

La punta que acepto: `58c677f` (la decisión 10.173), con la corrección 2 en
`52ec877`, sobre `f828860`. Todo lo que cito está en `build/t120/glm-e2c2/` de
esta carpeta (las rutas de abajo son relativas a ella); las corridas del banco
se corrieron en `%TEMP%\t120-glm2\banco\` y se copiaron aquí. Cada cifra sale de
un archivo; de cada sonda cito la **última corrida**. «Despues» es la copia
limpia de `58c677f`; «antes», la de `f828860` con los seis archivos de pruebas
de la punta encima donde se dice.

## O-120-7 · Un arrastre de celda cancelado propone algo — **CORREGIDA**

**En despues, en los 16 escenarios, al cancelarse el arrastre no sale ni la hoja
ni el aviso; el «up» tardío no lanza nada; no se registra nada; y un arrastre
nuevo de la misma celda termina en su hoja.** En antes sale lo que medí en la
tarde (10.172). Es la sonda de la tarde, **tal cual** (misma huella,
`66047b21…`), sobre el arnés de T-105, a 1366 × 690.

Últimas salidas: `sondas/t120glm_c1_o1207_sonda_test-despues.txt` (16 de 16,
09:43) y `sondas/t120glm_c1_o1207_sonda_test-antes.txt` (16 de 16, 09:44). La
tabla armada con lo que imprimió la sonda: `sondas/o1207-por-escenario.txt`.
«Ciclo» es perder el foco (`inactive` y de vuelta); «gesto», la cancelación del
sistema (`PointerCancelEvent` directo).

| Caso (dónde está el puntero) | Dispositivo | Cómo se cancela | **Despues**, al cancelarse → tras el «up» tardío | **Antes**, al cancelarse → tras el «up» tardío |
|---|---|---|---|---|
| (a) válida, 0030382 (intercambio) | dedo | ciclo | nada, copia fuera → nada | **la hoja**, ya abierta → sigue |
| (a) válida | dedo | gesto | nada, copia fuera → nada | **la hoja** → sigue |
| (a) válida | mouse | ciclo | nada, copia fuera → nada | **la hoja** → sigue |
| (a) válida | mouse | gesto | nada, copia fuera → nada | **la hoja** → sigue |
| (b) que no lo admite, 0030182 | dedo | ciclo | nada, copia fuera → nada | **el aviso** → sigue |
| (b) que no lo admite | dedo | gesto | nada, copia fuera → nada | **el aviso** → sigue |
| (b) que no lo admite | mouse | ciclo | nada, copia fuera → nada | **el aviso** → sigue |
| (b) que no lo admite | mouse | gesto | nada, copia fuera → nada | **el aviso** → sigue |
| (c) la de origen, 0030282 | dedo | ciclo | nada, copia fuera → nada | **el aviso** → sigue |
| (c) la de origen | dedo | gesto | nada, copia fuera → nada | **el aviso** → sigue |
| (c) la de origen | mouse | ciclo | nada, copia fuera → nada | **el aviso** → sigue |
| (c) la de origen | mouse | gesto | nada, copia fuera → nada | **el aviso** → sigue |
| (d) fuera de las celdas | dedo | ciclo | nada → nada | nada → nada |
| (d) fuera de las celdas | dedo | gesto | nada → nada | nada → nada |
| (d) fuera de las celdas | mouse | ciclo | nada → nada | nada → nada |
| (d) fuera de las celdas | mouse | gesto | nada → nada | nada → nada |

En los 32 escenarios, `registros=0`: sin «Confirmar» no se guarda nada, y al
final de cada uno el arrastre nuevo termina en su hoja (la sonda lo comprueba;
por eso pasa en las dos copias).

**Soltar de verdad no cambió** (`sondas/t120glm_c2_soltar_test-despues.txt` y
`-antes.txt`, 6 de 6 en cada una): con el dedo y con el mouse, sobre la válida
sale la hoja; sobre la que no lo admite, el aviso; sobre la de origen, el aviso
(que se queda así). En las dos copias, igual.

**Las pruebas vecinas, en despues** (`rojas/despues-*.txt`): T-105
(`t105_drag_widget`, `t105_physical_collision`, `t105_preview`,
`t105_timonel_shadow40`): 22 + 29 + 13 + 6 = **70**; T-106 (`t106_messages`,
`t106_plan_widget`, `t106_reestiba`): 9 + 10 + 1 = **20**; T-122
(`t122_arrastre`, `t122_dominio`, `t122_hallazgos`): 3 + 8 + 14 = **25**;
T-123 (`t123_mezcla`): **5**. En total **120**, todas en verde.

### Tratar de romper la marca de cancelado: no se rompió

Sonda mía: `sondas/t120glm_c2_marca_test-despues.txt` (10 de 10, 10:24);
fuente en `sondas/fuentes/t120glm_c2_marca_test.dart`. Cada caso, sobre una
página recién montada. En los ocho, `registros=0`.

| Caso | Lo que salió |
|---|---|
| **R1** · con un arrastre en curso, un segundo contacto baja sobre la celda de origen y el sistema lo cancela; después, el primero suelta de verdad sobre la válida | tras cancelar el segundo: hoja=false aviso=false copia=true, vista previa `plan-preview-swap-0030382`. **Al soltar el primero de verdad: hoja=true.** Sale la hoja, como tiene que ser |
| **R2** · con un arrastre en curso, un segundo contacto baja y sube sobre la celda de origen; después, el primero se cancela (por el sistema, y por el foco) | tras bajar y subir el segundo: hoja=false aviso=false copia=false vista_previa=[] **dialogo=true**; al cancelar el primero: igual. **Ni hoja ni aviso**, pero el segundo contacto abrió el detalle de la celda: es T120-E2-05 |
| **R3 y R4** · después de un arrastre cancelado (por el sistema, y por el foco) | no queda la copia ni ninguna celda con vista previa; un toque sobre la celda abre su detalle (lo de siempre); un arrastre desde **otra** celda (el lleno `C:FULL0005678`, de 0030682 a 0030282) termina en **su hoja**; y uno nuevo de la misma celda, en la suya |
| **R5** · cancelado durante la espera de la pulsación larga, antes de que el arrastre empiece | no llega a empezar; un arrastre de verdad después termina en su hoja: la marca vieja no estorba |
| **R6** · alternando en la misma página, con el dedo y con el mouse | soltado → hoja; cancelado → nada; soltado → hoja; cancelado → nada |
| **R7** · el segundo contacto baja sobre otra celda (la válida) y se cancela; el primero suelta de verdad | la hoja |
| **R8** · el segundo contacto, sobre el origen, se cancela y después el primero también | nada |

Del arnés: en T-105 se pueden arrastrar siete celdas (`plan-drag-C:FULL0001234`,
`C:FULL0005678` y las reservas `R:0030182`, `R:0030382`, `R:0030482`,
`R:0030582`, `R:0030882`); por eso hubo «otra celda» de dónde arrastrar.

## La tabla de la sección 3

| # | Punto | Resultado | Evidencia |
|---|---|---|---|
| 0 | La punta, la entrada de T-124, el banco, el disco, `pub get` | ✓ `58c677f` / `52ec877` / `f828860`; 15 rutas; T-124 `d4384834…d1162`; el banco con su SDK; 40.7 GB al empezar; `pub get` en 0. La carpeta quedó igual a HEAD antes y después (2188 archivos: 2174 iguales y 14 que solo difieren en el fin de línea, los mismos) | `paso0/` |
| 1 | Dos copias limpias, la entrada de T-124 y su `pub get` | ✓ `despues` 2188 archivos, `antes` 2185; la entrada por su huella en las dos; dos `pub get` en 0 | `a/pubget-*.txt`, `a/t124-en-las-copias.txt` |
| 2 | `flutter analyze --no-pub` en despues | ✓ **«No issues found!»**; no hizo falta la caché nueva | `a/analyze-despues.txt` |
| 3 | La suite, en una sola corrida | ✓ **`+2586: All tests passed!`** (2563 + 23), sin omitidas ni fallidas | `a/suite-despues.txt` |
| 4 | `pubspec.yaml` y `pubspec.lock` contra `f828860` | ✓ la misma huella en la carpeta, en despues y en antes (`f4eb96c8…`, `b035f52c…`) | `paso0/huellas-paso0.txt` |
| 5 | Las rojas contra antes | ✓ **19 de 48**, cada una en su comprobación, ninguna de compilación (abajo) | `rojas/` |
| 6 | O-120-7 contra la corrección | ✓ **corregida** (arriba); soltar de verdad igual; 120 vecinas en verde | `sondas/` |
| 7 | B2, la clave de la tarjeta, por elemento | ✓ 13 tarjetas por elemento, dos o tres iguales cuentan cada una; 13 claves distintas; sin errores (abajo) | `sondas/t120glm_c2_tarjetas_test-despues.txt` |
| 8 | B1, el Plano con la matrícula repetida | ✓ 16 casos sin errores; en Contenido, Orden, Carga y Descarga; tres celdas, dos niveles, dos bahías y los dos resultados seguidos (abajo) | `sondas/t120glm_c2_plano_test-despues.txt` |
| 9 | C: la causa y hasta dónde llega O-120-8 | ✓ la causa confirmada; la tabla, abajo; un dedo mueve la columna | `sondas/t120glm_c2_pellizco_test-despues.txt`, `sondas/pellizco-lineas.txt` |
| 10 | El banco al día y su build de Windows | ✓ `lib/` 212 de 212 y `tool/` 279 de 279, byte a byte, en los dos sentidos; build en 0 (35.4 s) | `cotejo/` |
| 11 | Las entradas | ✓ `T120_PLANO_REPETIDA.edi`: 13 contenedores, 12 matrículas, TSTU0000003 en 0020382 y 0020782 | `windows/entradas.txt` |
| 12 | Dos corridas en Windows | ✓ `buscador`: «fin», 4 capturas, sin errores; `capturas`: «fin», 20 capturas, sin errores | `windows/` |
| 13 | Dos corridas en la Web | ✓ las dos con `programa.es_el_que_se_sirve: true`, nada cortado fuera de 127.0.0.1, consola sin errores | `web/` |
| 14 | Los dos monitores y el pellizco de verdad | — **no los hice ni los doy por vistos**: piden la mano de Carlos | — |

### Las rojas, una por una (en antes; `rojas/resumen-rojas.txt`)

Los seis archivos salen de la punta con `git archive` y tienen la misma huella
en despues, en antes y en la carpeta (`rojas/seis-pruebas-por-su-huella.txt`).
En despues los mismos seis pasan enteros (12, 2, 1, 2, 15 y 16).

| Archivo | En antes | Por qué falla |
|---|---|---|
| `t120_e2c2_arrastre_cancelado_test.dart` | **12 de 12** | Sobre la celda válida, al cancelarse sale **la hoja** (`hoja=true`): falla en «un arrastre cancelado no propone». Sobre la que no lo admite y sobre la de origen, sale **el aviso** (`aviso=true`): falla en «ni avisa». Con las dos formas de cancelar y los dos dispositivos, en cada caso en su comprobación |
| `t120_e2c2_plano_repetida_test.dart` | **2 de 2**; y cada una sola (**1 de 1** y **1 de 1**) | «Duplicate keys found.» y detrás las aserciones del marco (línea 6420 y `_dependents.isEmpty`, dos veces). Juntas, la segunda trae **24** avisos de «TooltipState is a SingleTickerProviderStateMixin but multiple tickers were created», del árbol roto que dejó la primera; sola, da también «Duplicate keys found» |
| `t120_e2c2_misma_celda_test.dart` | **1 de 1** | Antes del filtro enseña 13 tarjetas, dos con la clave `tarjeta-TSTU0000003-0020382`; con el filtro, 4 («Contenedores (4), naviera LNB»); **al quitarlo**, `'child == null || indexOf(child) > index'` (`sliver_multi_box_adaptor.dart` 277), «A RenderSliverPadding expected a child of type RenderSliver…», «type 'RenderErrorBox' is not a subtype of type 'RenderSemanticsGestureHandler?'» y `'_dependents.isEmpty'` |
| `t120_e2c1_claves_test.dart` | **2 de 2** | Espera la clave con el identificador (`tarjeta-TSTU0000003-0020382-<uuid>`) y no la encuentra: la de antes no lo lleva |
| `t120_e2_lista_test.dart` | **2 de 15** | Espera «a string starting with 'tarjeta-TSTU0000003-0020382-'» y encuentra `'tarjeta-TSTU0000003-0020382'`, a 1366 y a 360 dp |
| `t120_pellizco_test.dart` | **0 de 16** | C no cambia código |

Suma: 12 + 2 + 1 + 2 + 2 = **19**. El texto entero del error del Plano en antes,
con la clave repetida (`Row(…) has multiple children with key [<'TSTU0000003'>]`,
armado en `bay_plan_view.dart:1222`), está en
`sondas/t120glm_c2_plano_test-antes-recortado.txt`.

## B2 · La clave de la tarjeta, contada por elemento

**Cómo conté:** cada tarjeta por la altura a la que está en la Lista (el
desplazamiento más su posición en la vista), recorriéndola de arriba abajo
hasta el final y de vuelta; dos tarjetas iguales caen en dos alturas y cuentan
como dos. Última corrida: `sondas/t120glm_c2_tarjetas_test-despues.txt` y
`-antes.txt` (11:03 y 11:04). Cada caso, sobre una página recién montada.

| Caso | Antes del filtro | Con el filtro | Hasta el final y de vuelta | Sin el filtro | Claves de la repetida | Errores |
|---|---|---|---|---|---|---|
| DOS · el 4.º en la celda del 3.º, 13 contenedores | 13 tarjetas, «Contenedores (13)» | 4, «Contenedores (4), naviera LNB», las dos de TSTU0000003 seguidas (Fila 03) | sin errores | 13, en el mismo orden | dos, `tarjeta-TSTU0000003-0020382-<id>` con identificadores distintos | 0 |
| TRES · el 4.º y el 5.º en la misma celda | 13; tres de TSTU0000003 (LNB, LNB, LNC) | 4, LNB; dos de la repetida | sin errores | 13, en el mismo orden | tres, con identificadores distintos; 13 claves distintas de 13 | 0 |
| NAVIERA A · dos veces en la misma celda, de LNB y de LNA; filtro de LNB | 13 | 3, «Contenedores (3), naviera LNB»; una de la repetida | sin errores | 13, en el mismo orden | dos; 13 distintas de 13 | 0 |
| NAVIERA B · lo mismo; filtro de LNA | 13 | 6, «Contenedores (6), naviera LNA»; una de la repetida | sin errores | 13, en el mismo orden | dos; 13 distintas de 13 | 0 |

**En antes** (mismo archivo, `-antes.txt`): DOS y TRES dan **4 errores de
Flutter al quitar el filtro**, con el texto entero en el registro (la aserción
de T120-E2-01, la de `RenderSliverPadding` y `_dependents.isEmpty`). NAVIERA A
y B no fallan en antes: el filtro deja una sola de las dos a la vista, así que
las dos claves iguales no coinciden nunca en el árbol; y cuentan «12 claves
distintas de 13».

Al volver arriba, mi sonda cuenta 0 tarjetas construidas: es el arranque de la
página (los avisos del lector, el título y el resumen), donde no hay ninguna
cerca. Lo comprobé imprimiendo los textos que hay a la vista y repitiendo la
vuelta con un desplazamiento animado: lo mismo, sin errores.

## B1 · El Plano con la matrícula repetida, elegida en el buscador

Últimas salidas: `sondas/t120glm_c2_plano_test-despues.txt` (16 de 16, 10:47)
y, en antes, `sondas/t120glm_c2_plano_test-antes-recortado.txt` (el crudo traía
22 896 bloques de excepción: conservo enteros los 48 que no son de cascada, con
los 12 «Duplicate keys found», y de la cascada de mi sonda solo una muestra).

| Caso (celdas de la repetida) | Resultados | Al elegir cada uno, en despues |
|---|---|---|
| El archivo de la prueba, **Contenido** (0020382 y 0020782) | 2 (Fila 03 y Fila 07) | sin errores; el Plano, bahía 2; **las dos celdas resaltadas** (`cell-3-82`, `cell-7-82`), dentro de `revelar-0020382-TSTU0000003` y `revelar-0020782-TSTU0000003` |
| **Orden** | 2 | lo mismo |
| **Carga** (viaje sin escala) | 2 | lo mismo |
| **Descarga** (sí la ofrece el viaje publicado con escala GTSTC) | 2 | sin errores; bahía 2; **una sola celda resaltada**, la que se queda la operación (0020782, `revelar-0020782-TSTU0000003`); la otra sale como `repeated-0020382`. En mi lectura, ese `BsCelda` resaltado no lleva clave |
| **Tres celdas del mismo nivel** (0020382, 0020482 y 0020782) | 3 | sin errores; las tres resaltadas, con sus tres claves `revelar-…` |
| **Dos niveles de la misma bahía** (0020382 y 0020184) | 2 | sin errores; bahía 2; las dos resaltadas (`cell-1-84`, `cell-3-82`) |
| **Dos bahías** (0020382 y 0060182) | 2 | sin errores; **al de la bahía 002 va a la 2, al de la 006 va a la 6**; resaltada la de esa bahía |
| **Seguidos**: el primero y, sin volver a montar, el segundo | 2 | sin errores |

Que cada resultado resalte solo su celda no entra (O-120-6): en Contenido,
Orden y Carga resalta la matrícula, en todas sus celdas.

**En antes:** los casos de celdas del mismo nivel (Contenido, Orden, Carga,
Descarga, las tres celdas y los dos seguidos) dan «Duplicate keys found.»:
`Row(direction: horizontal…) has multiple children with key [<'TSTU0000003'>]`.
Los de dos niveles y los de dos bahías no fallan en antes: no son hermanas.

## C · La causa y la tabla de O-120-8

Todo en despues (C no cambia código). Son **pruebas de widgets**, con eventos
sintéticos: no es una pantalla táctil ni Android de verdad.

**La causa, en la oficina (1366 × 690, Windows, 100 %)** — es la que leyó
Timonel, y coincide con sus 88 → 55 entradas:

| | Celda vacía (`cell-0-90`) | Un contenedor (`cell-1-82`) |
|---|---|---|
| Al montar: actividad de la columna | `IdleScrollActivity`; la rejilla no se desplaza (tope 0.0) | `IdleScrollActivity`; tope 0.0 |
| Al montar: acierto bajo el dedo | 88 entradas, **con** el `Listener` del plano | 98 entradas, **con** el `Listener` |
| Con el dedo apoyado, sin mover: actividad de la columna | **`DragScrollActivity`** | **`HoldScrollActivity`** |
| Con el dedo apoyado: acierto bajo el dedo | 55 entradas, **sin** el `Listener` | 98, **con** el `Listener` |
| Con el dedo apoyado: acierto en otro punto del plano | 55, **sin** el `Listener` | (el punto cayó fuera de la rejilla en esa corrida: del instrumento) |
| Con el dedo apoyado: acierto donde bajaría el segundo dedo | 55, **sin** el `Listener` | 88, **con** el `Listener` |

Sobre una celda vacía la columna se pone a arrastrar en cuanto el dedo se
apoya, y desde entonces ningún punto del plano trae el `Listener`: el segundo
dedo no puede llegarle. Sobre un contenedor la columna solo se «retiene», y el
plano sigue viendo los contactos.

**Un dedo solo, en la oficina al 100 %** (la línea base): desde la celda vacía,
la columna pasa de 82.2 a 172.2 (**90.0 dp de 90 arrastrados**,
`DragScrollActivity`); desde el contenedor, de 290.2 a 350.2 (**60.0 dp de 90**).
Los dos sin errores.

**La tabla de O-120-8** (`sondas/pellizco-lineas.txt`): dos dedos a 40 dp que se
separan hasta 160 dp en seis cuadros.

| Plataforma | Tamaño | Layout | Rejilla horizontal (tope) | Vertical (tope) | Dónde cae el primer dedo | Escala al final | Errores de Flutter al montar |
|---|---|---|---|---|---|---|---|
| Windows | 1366 × 690, al 100 % | oficina (riel) | 0.0 | 571.2 | celda vacía | **1.000** (defecto conocido) | 0 |
| Windows | 1366 × 690, al 100 % | oficina | 0.0 | 2021.2 | un contenedor | **3.000** | 0 |
| Windows | 1366 × 690, escala en 2 | oficina | 390.3 | 2021.2 | celda vacía | **3.000** | 0 |
| Windows | 1366 × 690, escala en 2 | oficina | 390.3 | 2021.2 | un contenedor | **3.000** | 0 |
| Android | 360 × 800, buque de T-117 | teléfono (barra de abajo) | 304.0 | 476.2 | celda vacía | **3.000** | 0 |
| Android | 360 × 800, buque de T-117 | teléfono | 304.0 | 476.2 | un contenedor | **3.000** | 0 |
| Android | 360 × 800, **bahía chica** (`t120Baplie(1)`, cabe entera; trae una celda vacía) | teléfono | **0.0** | **0.0** | celda vacía | **3.000** | 0 |
| Android | **800 × 360** | oficina | — | — | **no hay celdas armadas**: no se midió | — | 0 |
| Android | **915 × 412**, al 100 % | oficina | 0.0 | 849.2 | celda vacía | **1.000** | 0 |
| Android | **915 × 412**, al 100 % | oficina | 0.0 | 2299.2 | un contenedor | **3.000** | 0 |
| Android | **tableta 1280 × 800**, al 100 % | oficina | 0.0 | 461.2 | celda vacía | **1.000** | 0 |
| Android | **tableta 1280 × 800**, al 100 % | oficina | 0.0 | 1911.2 | un contenedor | **3.000** | 0 |

- En ninguna fila se movió la rejilla ni el vertical durante el pellizco
  (0.0 dp), y la celda del primer dedo estaba a la vista.
- El tope del vertical cambia entre la fila de la celda vacía y la del
  contenedor (571.2 y 2021.2 en la oficina): en la segunda llevé la celda a la
  vista antes de medir y la columna midió más contenido. Es del instrumento.
- **Lo que suma a O-120-8:** el pellizco que empieza en una celda vacía tampoco
  amplía a **915 × 412** ni a **1280 × 800**, donde la app arma la oficina. El
  que empieza sobre un contenedor amplía hasta el tope en todos los tamaños
  medidos, y en el teléfono de pie amplía desde cualquier celda, también con
  una bahía que cabe entera (lo que Timonel dejó sin probar).
- Que las pruebas que fijan el defecto lo digan en su nombre: sí, tres en la
  salida de `rojas/despues-t120_pellizco.txt` («DEFECTO CONOCIDO, sin
  corregir»: dos de T120-E2-02 y una de O-120-8).

## Lo que vi en pantalla

**Windows, `buscador`** (`windows/glm-c2-buscador/capturas/`; abrí las cuatro):

- `1366x690_buscador_1_plano.png` — el Plano de BUQUE LISTA, «Bahía 02»,
  Contenido, 100 %. **El nivel 82 con sus nueve celdas en orden**, de babor a
  estribor: 08 USHOU 19.0, 06 GTSTC 24.0, 04 GTSTC 22.0, 02 GTSTC 20.0, 00
  vacía, 01 GTSTC 19.0, 03 GTSTC 21.0, 05 GTSTC 23.0, 07 GTSTC 18.0; **las de
  las filas 03 y 07 con el borde de resaltado**. Encima, el nivel 84 (PAMIT
  23.0, USHOU 21.0, USHOU 20.0, USHOU 22.0, PAMIT 24.0). Abajo, la leyenda
  (GTSTC 7, USHOU 4, PAMIT 2, Lleno 13, Vacío 0, IMO 0, Refrigerado 1) y
  «Bahía 02: 13 contenedores, 276.0 t…». A la derecha, «En vivo». Ninguna
  pantalla de error.
- `1366x690_buscador_2_plano.png` — **igual a la anterior**, byte a byte
  (`capturas-por-su-huella.txt`): elegir el segundo resultado deja el mismo
  plano, con las dos celdas marcadas.
- `360x800_buscador_1_plano.png` — el teléfono: «Contenido», «100 %», la línea
  de la bahía cortada con «…», la silueta con la 02 elegida, y **la rejilla
  corrida a estribor (00 a 07), con las de las filas 03 y 07 marcadas a la
  vista**. La línea cortada es la que anota el conductor en
  `textos_que_no_caben`: «Bahía 02, carga: cub. 12 (12 llenos, 0 vacíos), bod. 0
  (0 llenos, 0 vacíos)». No es un error de Flutter.
- `360x800_buscador_2_plano.png` — igual a la anterior, byte a byte.

En las cuatro, `pasos.jsonl` dice: dos resultados («Fila 03» LNB y «Fila 07»
LNA), `pestana: plano`, `bahia: 2`, `resaltado: TSTU0000003`, y
`celdas_resaltadas` trae `cell-3-82` y `cell-7-82`, las dos `visible: true`;
`errores_de_flutter: []`. El registro acaba en «fin» y no hay ningún paso
`error-de-flutter`.

**Windows, `capturas` con `T120_REPETIDA_TRES.edi`**
(`windows/glm-c2-capturas/capturas/`; abrí cinco):

- `1366x690_claro_letra1.0_repetida_4_filtro_LNB.png` — de día:
  **«Contenedores (4), naviera LNB»**, «4 llenos», «0 vacíos», «Quitar filtros»;
  **las dos tarjetas de TSTU0000003 seguidas**, la de 22G1 en **Fila 03** (21 000
  kg, GTSTC) y la de 42G1 en **Fila 04** (22 000 kg, GTSTC), las dos LNB; después
  TSTU0000010 (refrigerado, −18 °C) y TSTU0000011.
- `1366x690_oscuro_letra1.0_repetida_4_filtro_LNB.png` — lo mismo de noche.
- `1366x690_claro_letra1.0_repetida_5_filtro_soltado.png` —
  **«Contenedores (13)»**, «13 llenos», en su orden: 0000001 (Fila 01), 0000002
  (Fila 02), 0000003 (Fila 03), 0000003 (Fila 04), 0000005…
- `360x800_claro_letra1.0_repetida_4_filtro_LNB.png` — el teléfono de día: lo
  mismo del primer punto, nada cortado.
- `360x800_oscuro_letra1.0_repetida_5_filtro_soltado.png` — el teléfono de
  noche: «Contenedores (13)» en su orden, con las dos de 0000003 seguidas.

Las claves del conductor, en el orden en que se ven y **cada una con su celda y
su identificador**: con el filtro, `tarjeta-TSTU0000003-0020382-2a42b96f-…`,
`tarjeta-TSTU0000003-0020482-a8dc02d0-…`, `tarjeta-TSTU0000010-0020284-005b4d33-…`
y `tarjeta-TSTU0000011-0020384-57f901b2-…`; soltado, a 1366, siete construidas,
con la tercera celda de la matrícula (`-0020782-9aaabbf7-…`) más abajo, y a 360,
cinco. «Fin», 20 capturas, sin errores.

**La Web** (`web/`; abrí ocho). En las dos corridas, `navegador.json`:
Chrome 157.0.8103.79, ventana de 1366 × 690, `programa.es_el_que_se_sirve:
true`, con `cargado_sha256` y `servido_sha256` iguales
(`155e65b748803ad360f32a9a0d1057983f3e98177f5349c08b4c23c2108121e8`), el
*service worker* borrado antes de cargar. `red.json`: `cortadas: []`. La consola,
sin errores. **Esa huella es la misma que anota Timonel para su «después»
(E2c2.3): compilé el mismo programa que él probó.**

- `web/glm-c2-buscador/capturas/1366x690_buscador_1_plano.png` y
  `…_2_plano.png` — **lo mismo que en Windows a 1366**: el nivel 82 con sus nueve
  celdas en orden y las de las filas 03 y 07 con el borde. Los dos resultados,
  la misma imagen.
- `web/glm-c2-buscador/capturas/360x800_buscador_1_plano.png` y `…_2_plano.png`
  — lo mismo que en Windows a 360: la rejilla corrida a estribor, las dos
  marcadas a la vista. Los rectángulos de las dos celdas coinciden con Windows
  (620/732 a 348 a 1366; 104/216 a 407 a 360).
- `web/glm-c2-capturas/capturas/1366x690_claro_letra1_repetida_4_filtro_LNB.png`
  — «Contenedores (4), naviera LNB», las dos de TSTU0000003 en Fila 03 y Fila 04.
- `…/1366x690_oscuro_letra1_repetida_5_filtro_soltado.png` — de noche,
  «Contenedores (13)», en su orden.
- `…/360x800_oscuro_letra1_repetida_4_filtro_LNB.png` y
  `…/360x800_claro_letra1_repetida_5_filtro_soltado.png` — el teléfono, de noche
  y de día, lo mismo.

Windows y la Web no dan los mismos bytes (cada una 20 imágenes distintas de 20
en `capturas`; en `buscador`, dos de cuatro en cada plataforma); a la vista,
digo lo mismo.

**Las capturas de mi sonda de pantalla** (`sondas/capturas-de-sonda/`,
`sondas/t120glm_c2_pantalla_test-despues.txt`; son de una prueba de widgets,
con la banda de «debug» de Flutter en la esquina, que no es del producto). Abrí
cinco de seis:

- `t117-acostado-800x360.png` — **el teléfono acostado**: el riel a la izquierda
  (cortado bajo «Más»), la cabecera de BUQUE MANUAL, «Contenido» como lista
  desplegable, **la silueta del buque y la barra de «Bahía 02»**, y abajo la
  línea «Bahía 02: 12 contenedores, 202.0 t…». **Entre la barra y la línea no se
  ve ninguna celda.**
- `t117-acostado-915x412.png` — lo mismo, y asoma la fila de los pesos de la
  rejilla, cortada por la línea de estado.
- `t117-tableta-1280x800.png` — **la tableta**: la oficina entera, con la
  bahía 02 y sus celdas (92 a 82) a la vista y el panel «Toca una celda del
  plano para ver su detalle aquí». Bien.
- `t117-lista-acostado-800x360.png` — la Lista a 800 × 360: los dos avisos del
  lector del texto de T-117 y el título; ninguna tarjeta a la vista.
- `bahia-chica-de-pie-360x800.png` — la bahía de un contenedor, entera: una
  celda vacía (00) y GTSTC 19.0 (01). No abrí `t117-de-pie-360x800.png`.

## Hallazgos

### T120-E2-04 (P3, nuevo) · En el teléfono acostado (800 × 360, Android) la oficina se arma sin errores, pero al montar el plano no enseña ninguna celda

- **Qué medí:** a 800 × 360, Android, la página arma la oficina (con el riel) y
  no lanza ningún error de Flutter; pero hay **0 celdas del plano armadas** (108
  en 915 × 412 y en la tableta). La columna del plano mide, de arriba abajo,
  232 dp (y = 64 a 296): se lo comen la silueta del buque y la barra de la
  bahía. En la Lista, 0 tarjetas armadas al montar.
- **Qué no sé:** si al desplazar la columna o al plegar la silueta aparecen las
  celdas (no lo medí, y por eso la fila de 800 × 360 de la tabla no tiene
  escala); no lo comparé con antes (no es de esta corrección, sino de la oficina
  de T-117); no es un aparato de verdad.
- **Cómo reproducirlo:** prueba de widgets con `t117Pump(tester, tamano:
  Size(800, 360))` y la variante de Android; buscar claves `cell-`: ninguna.
- **Evidencia:** `sondas/t120glm_c2_pantalla_test-despues.txt`,
  `sondas/capturas-de-sonda/t117-acostado-800x360.png` y
  `t117-lista-acostado-800x360.png`, `sondas/t120glm_c2_pellizco_test-despues.txt`.

### T120-E2-05 (P3, nuevo) · Con un arrastre en curso, un segundo contacto que baja y sube sobre la celda de origen abre el detalle y corta el arrastre

- **Qué medí** (despues): con el dedo 1 arrastrando, el dedo 2 baja y sube sobre
  la celda de origen → queda `dialogo=true` y la copia del arrastre ya no está
  (`hoja=false aviso=false copia=false vista_previa=[]`). No sale ni la hoja ni
  el aviso, que es lo que pide el punto 6; sale el detalle de la celda, por el
  toque del segundo contacto. Con el dedo 1 cancelado después, igual. Con el
  foco, igual. 0 registros.
- **Lectura mía:** no es de la corrección (el arrastre cancelado no propone:
  correcto). Es del toque de la celda (T-105), que abre su detalle también con
  un arrastre en curso. Pide dos dedos sobre la misma celda: raro. Que Yov vea
  si vale como observación o si se queda así.
- **Cómo reproducirlo:** el caso R2 de `sondas/fuentes/t120glm_c2_marca_test.dart`.
- **Evidencia:** `sondas/t120glm_c2_marca_test-despues.txt`.

### Conocidas, con datos que sumo (no son hallazgo)

- **O-120-8:** llega a 915 × 412 y a 1280 × 800 (tabla). El pellizco sobre un
  contenedor amplía en todos los tamaños medidos.
- **T120-E2-02:** sus cuatro pruebas de la suite pasan fijando el defecto; no
  hice sonda propia.
- **O-120-6:** en Contenido, Orden y Carga el buscador resalta la matrícula en
  todas sus celdas; en Descarga, solo la que se queda la operación.
- Soltar una celda sobre sí misma da el aviso: se queda así (medido en
  `t120glm_c2_soltar_test-despues.txt`).

## Lo que no se pudo

- **Los dos monitores y el pellizco de verdad** (el escenario `mano`): piden la
  mano de Carlos; siguen pendientes, con Timonel. No los hice ni los doy por
  vistos. `DESIGN.md` 14.9 sigue esperando.
- **Una pantalla táctil de verdad, y Android:** lo de C son pruebas de widgets.
  Si Windows manda el final del segundo contacto tras un Alt + Tab con dos dedos
  puestos, no lo medí.
- **El pellizco a 800 × 360:** no había celdas que tomar (T120-E2-04).
- **El pellizco con la escala en 2 fuera de la oficina de 1366** (teléfono,
  tableta): no lo pedían y no lo medí.
- **B1 en un banco de depuración** (E2c2.9 lo sugería): solo en release. La
  diferencia la ven las pruebas de widgets, que corren con las aserciones.
- **Un lector de pantalla hablando.**

## Cómo trabajé

- **Modelo y esfuerzo.** El encargo me dirige como «GLM 5.3 Flash, con el
  esfuerzo en Max» (10.137). **El identificador que da mi propia consola es
  otro: `account:zai-individual-coding-plan/GLM-5.4`.** Desde aquí no puedo
  comprobar el nivel de esfuerzo, ni si ese nombre y el del encargo son el mismo
  modelo. Lo dejo dicho para que Yov lo contraste antes de dar por cumplida la
  10.137.
- **La consola** corre desde la aplicación de escritorio de ZCode
  (`C:\Program Files\ZCode\ZCode.exe`, que no es una ruta de paquete MSIX) en la
  laptop de Carlos; el intérprete es Git Bash. `%TEMP%` y `%LOCALAPPDATA%` salen
  sin desviar (`C:\Users\Giova\AppData\Local\Temp` y `…\Local`).
- **El semáforo.** El prompt dice que Carlos da la luz verde de cada ventana.
  Le pregunté una vez, antes de la primera, si la luz iba por ventana o para
  toda la sesión, **y no hubo respuesta**. Seguí sin parar, ventana por ventana,
  porque el prompt dice que Timonel no corre nada mientras acepto; con una línea
  `SEMÁFORO:` al empezar y al terminar cada una; un solo comando de Flutter a la
  vez; y antes de cada ventana comprobé que no hubiera otro Dart ni Flutter en
  la máquina: lo miré antes de cada ventana, salvo antes de E1, que siguió en
  seguida a D2, y nunca apareció otro). Si Carlos prefiere que pare entre
  ventanas, que lo diga. **Un desliz:** antes de la primera línea `SEMÁFORO:`
  corrí un `flutter --version` para ver la versión.
- **Git y lo que no toqué.** Nunca `git status`, ni escrituras de Git, ni
  `firebase deploy`, ni `flutter run` contra el Honor, ni `flutter test --platform
  chrome`; no toqué `%LOCALAPPDATA%\BayStream`, la MSIX, el corpus ni el Firebase
  real. De Git solo `git log --oneline -4`, `git show --stat HEAD~1` y `git
  archive`. La carpeta de trabajo quedó **igual a la punta al terminar**
  (`paso0/arbol-contra-cabeza-al-terminar.txt`): los mismos 14 archivos que solo
  difieren en el fin de línea que ya estaban así al empezar, y nada más.
- **Lo que dejé limpio.** No queda ningún `dart`, `flutter_tester`, `baystream`
  ni `python` mío; el puerto 5948, libre; mis dos perfiles de Chrome
  (`glm-c2-buscador` y `glm-c2-capturas`) borrados, y los otros nueve de
  `%TEMP%\t120-e2\perfiles\` sin tocarlos (`cierre.txt`, `web/ventana-e2-marcas.txt`).
- **El disco.** 40.72 GB al empezar; nunca bajó de 39.49; **subió solo hasta
  50.07 entre las 09:44 y las 10:44**, sin que yo borrara nada (solo un registro
  mío de 108 MB, después). No sé quién liberó; lo digo. Al cerrar, 49.91 GB.
- **Lo que se queda en `%TEMP%\t120-glm2\`: 13 GB.** El banco, 11 GB (con el
  SDK de Firebase, que no se volvió a extraer, y ya con el `lib/` y el `tool/` de
  la punta); `c2\`, 834 MB (las dos copias limpias con su `pub get`, otra
  extracción de la punta, la compilación Web y las capturas de la sonda); `c1\`,
  707 MB; y lo de la mañana y la tarde. La evidencia aquí ocupa **8.8 MB en 179
  archivos**.

### Incidencias de mi instrumento, para que no confundan

1. **La ventana C tardó nueve intentos; la última corrida de cada sonda es la
   que vale.** El intento 1 no corrió nada (una ruta mal en mi script). En el 2,
   cuatro sondas mías no compilaban (imports que faltaban, una ruta, un `const`,
   una llamada mal escrita y un acento en un nombre): míos, corregidos
   (`sondas/errores-de-compilacion-intento-2.txt`).
2. **R2 fallaba por un temporizador de 350 ms de `_RevealPosition`** que mi
   sonda dejaba pendiente al no cerrar el detalle: instrumento, no producto.
3. **El intento 8 se trabó** porque esperé un desplazamiento animado sin bombear
   cuadros. Detuve mis dos procesos (PIDs 10924 y 17556, arrancados por mi
   script a las 10:50) y repetí.
4. **El borrado de mis perfiles de Chrome no funcionó a la primera** (le pasé a
   PowerShell una ruta de Git Bash); borrados después, por nombre exacto.
5. **Recorté un registro mío de 108 MB** (el Plano en antes): 22 896 bloques,
   48 enteros y 22 848 de la cascada de mi sonda, con una muestra de cada clase.
6. **Las dos líneas «imágenes distintas» de `capturas-por-su-huella.txt` salieron
   mal** (contaron solo Windows); las corregí al principio de ese archivo.
7. **En mi sonda del Plano sobre antes, el árbol queda roto y la sonda sigue
   bombeando:** de ahí los miles de avisos de `TooltipState`. Son de la cascada,
   no errores del producto por sí mismos; el error del producto son los 12
   «Duplicate keys found».

**Horas del reloj** (UTC−6, de las fechas de mis archivos; `horas.txt`):

- **Inicio:** 05:23 (el primer comando; el primer archivo es de las 05:46, las
  copias limpias). Paso 0, a las 05:52.
- **Ventana A** (copias, `analyze`, suite): 06:07 a 06:10. La suite, a las 06:10.
- **Ventana B** (las rojas y las vecinas): 06:36 a 06:39.
- **Ventana D1** (el banco y su build de Windows): 07:11 a 07:12.
- **Ventana D2** (entradas y corridas de Windows): 07:28 a 07:29.
- **Ventana E1** (la Web del banco): 07:37 a 07:38. **E2** (sus corridas):
  07:52 a 07:53.
- **Ventana C** (las sondas): de las 09:06 a las 11:04. Las últimas corridas:
  soltar y O-120-7 a las 09:43 y 09:44; la marca, 10:24; el Plano, 10:47; el
  pellizco, 10:12; pantalla, 10:50; tarjetas, 11:03 y 11:04.
- **El informe:** la fecha de su archivo está en la última parte de `horas.txt`.

## Git, para que lo ejecute Carlos

Desde esta carpeta (`baystream-qa-r4`, con HEAD separado en la punta de
`sprint-4`):

```powershell
git add -- docs/t120/entrega2/aceptacion-glm-c2.md
git commit -m "Sprint 4: aceptacion de la correccion 2 de la entrega 2 de T-120"
git push origin HEAD:sprint-4
```

Solo ese archivo: mi informe. La evidencia queda sin seguimiento en
`build/t120/glm-e2c2/`. `pubspec.yaml` y `pubspec.lock` no cambian.

## En tres líneas

- **O-120-7 corregida:** en los 16 escenarios de la sonda de la tarde, en
  despues un arrastre cancelado no propone nada ni registra nada, con el dedo y
  con el mouse, por el sistema o por el foco; en antes salía la hoja o el aviso.
  No se rompió la marca en ocho intentos, y soltar de verdad no cambia.
- **Las claves, por contenedor, se sostienen:** la Lista enseña dos y tres
  tarjetas iguales contadas por elemento, con el filtro puesto y quitado y con
  la Lista hasta el final y de vuelta, sin errores; el Plano se arma sin errores
  en los cuatro modos, con tres celdas, dos niveles y dos bahías. Suite 2586 de
  2586, `analyze` cero, rojas 19 de 48.
- **Dos observaciones P3 nuevas y un dato para la versión:** el teléfono acostado
  a 800 × 360 arma la oficina sin ver el plano (T120-E2-04), y un segundo
  contacto sobre la celda que se arrastra abre el detalle (T120-E2-05). O-120-8
  llega al 915 × 412 y a la tableta. Monitores y pellizco de verdad, pendientes
  de Carlos.

## Mensaje para Yov

> Yov, acepté la corrección 2 de la entrega 2 de T-120: **PASA**. **A:** la
> sonda de la tarde, tal cual, da 16 de 16 limpios en despues (nada al
> cancelarse, nada tras el «up» tardío, 0 registros, y el arrastre nuevo acaba
> en su hoja) y en antes la hoja o el aviso. Traté de romper la marca con dos
> contactos y con cancelaciones antes de que el arrastre empiece: no se rompió
> (10 de 10). Soltar de verdad, igual en las dos copias; T-105, T-106, T-122 y
> T-123, 120 en verde. **B1 y B2:** 16 casos del Plano sin errores (Contenido,
> Orden, Carga y Descarga; tres celdas, dos niveles, dos bahías) y la Lista con
> dos y tres tarjetas iguales contadas por elemento, sin errores. **C:** tu
> causa es la que medí (88 → 55 entradas, `DragScrollActivity` en la columna).
> **O-120-8 llega más lejos de lo que se había leído:** a 915 × 412 y a la
> tableta de 1280 × 800, también en la oficina, el pellizco que empieza en una
> celda vacía deja la escala en 1.000; sobre un contenedor amplía en todos los
> tamaños. Dos observaciones P3 nuevas: a 800 × 360 la oficina se arma sin ver
> el plano (T120-E2-04), y un segundo contacto sobre la celda arrastrada abre el
> detalle (T120-E2-05). Suite 2586/2586, `analyze` cero, rojas 19 de 48. **Una
> cosa para que contrastes:** mi consola me identifica como
> `GLM-5.4`, no como GLM 5.3 Flash. D, pendiente de Carlos. Informe en
> `docs/t120/entrega2/aceptacion-glm-c2.md`, evidencia en
> `build/t120/glm-e2c2/`.

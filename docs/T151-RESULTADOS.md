# T-151 · Arreglo de fondo de O-120-8 y T120-E2-02

En el layout de oficina (desde 600 dp de ancho), al 100 %, el pellizco de dos
dedos que empieza sobre una celda vacía deja la escala en `1.000`.

## Fase 1 · Diagnóstico y propuesta técnica (T-151 · O-120-8)

- **Fecha:** 4-dic de 2026. **Punta:** `0f63467`, la decisión `10.187`, piso `2682`.
- **Qué es:** solo lectura de código y diseño. No se tocó `lib/`, `test/`, `tool/`,
  `pubspec.*`, `DESIGN.md` ni `SPRINT-4.md`; no se corrió Flutter ni Dart; de Git
  solo `git log --oneline -3`.
- **Lo que no trae:** ninguna medición nueva. Los números que aparecen salen de las
  aceptaciones de T-120 y de la suite, y se citan. Lo demás es lectura de código, y
  se marca como **leído** o como **deducido** (lo que el código dice que debería
  pasar y nadie ha medido todavía).

**En tres líneas:**

- **Causa.** En la oficina el plano va dentro de la columna. Sobre una celda vacía
  el primer dedo deja sola en la arena al arrastre de la columna, que arranca sin
  que el dedo se mueva y tapa el plano: el segundo dedo nunca llega. Es lo que
  T-120 ya leyó; aquí queda con archivo y línea, y se suman tres cosas: en Carga
  también falla, el caso del contenedor solo funciona si el segundo dedo llega
  antes de que el primero camine 18 dp, y el `Listener` de adentro no puede
  arreglarlo.
- **Propuesta.** Un `Listener` por encima de la columna que le dé al plano todos
  sus contactos, y congelar la columna con dos. Tres archivos de `lib/`, sin
  `ScrollPhysics` propio; el teléfono no cambia de camino, y cierra también
  T120-E2-02.
- **Para decidir.** D1 a D8. Lo táctil de verdad no se midió en esta fase y
  sigue pendiente de la mano de Carlos.

### 1. Paso 0

`git log --oneline -3` en `C:\Proyectos\baystream-rediseno`, rama `sprint-4`:

```
0f63467 Sprint 4: decision 10.187, T-150 aceptada por GLM (PASA); piso 2682
8678259 Sprint 4: aceptacion independiente de GLM para T-150 (PASA)
714f437 Sprint 4: decision 10.186, T-150 revisada y pasa a aceptacion independiente de GLM
```

**`<BASE>` = `0f63467`.** Trae la `10.187` y el piso `2682`; se sigue.

**Leídos:**

- `AGENTS.md` y `CLAUDE.md`, completos.
- `SPRINT-4.md`: las doce líneas que mencionan `O-120-8` y `T120-E2-02`, en cuatro
  decisiones: 10.172, 10.173, 10.175 y la línea de «lo que sigue» de 10.187. De
  10.172 a 10.175, enteras.
- `docs/t120/entrega2/aceptacion-glm.md`, `aceptacion-glm-c1.md` y
  `aceptacion-glm-c2.md`, completos.
- `docs/T120-RESULTADOS.md`: 1.5.2 y de E2c2.3 a E2c2.12.
- `DESIGN.md`: 14.1 y de 16.1 a 16.3.
- En `lib/`, completos: `bay_plan_view.dart`, `vessel_overview_page.dart` y
  `plan_drag_confirmation.dart`. Además: `bs_celda.dart`,
  `barra_de_la_rejilla.dart`, `bs_rueda_horizontal.dart`, `plano_providers.dart`,
  `navegacion_del_viaje.dart` (`PanelLateralDisponible` y los anchos) y
  `LoadingCell` en `loading_controls.dart`. De `zoom_del_plano.dart`, sus botones.
- En `test/`: `t120_pellizco_test.dart`, completo, y `t117Pump` en
  `support/t117_oficina_support.dart`. De las vecinas (t105, t106, t117, t118, t119,
  t122, t123, t114 y t131) solo los nombres de sus pruebas.
- En el SDK (`C:\flutter`, 3.38.9), lo que se cita en 2.3: `scrollable.dart`,
  `scroll_activity.dart`, `scroll_position.dart`,
  `scroll_position_with_single_context.dart`, `scroll_physics.dart`,
  `scroll_configuration.dart`, `arena.dart`, `monodrag.dart`, `recognizer.dart`,
  `binding.dart` y `RenderIgnorePointer` en `rendering/proxy_box.dart`.

**Tres precisiones al encargo.** Este archivo manda contrastar con el código real,
y el encargo nombra piezas que el Plano no tiene. El diagnóstico va sobre las que
sí hay:

1. **No hay `InteractiveViewer`.** El zoom vive en un widget propio,
   `PlanZoomViewport` (`plan_drag_confirmation.dart:46`), que escala con
   `_TamanoAmpliado` o con `Transform.scale` y guarda la escala en
   `planZoomProvider` (`plano_providers.dart:78-104`). Los topes son 0.75 y 3.
2. **No hay `ScaleGestureRecognizer`**, ni `panEnabled`, `scaleEnabled`,
   `trackpadScrollCausesScale` ni `boundaryMargin`. El pellizco de dos dedos se
   calcula a mano en un `Listener` crudo, con la distancia entre dos contactos
   (`plan_drag_confirmation.dart:299-307`). Un `Listener` solo observa: **nunca
   entra en la arena de gestos**. Ahí está la mitad de la causa.
3. **El arrastre de la columna es un `VerticalDragGestureRecognizer`**
   (`scrollable.dart:789-808`), el que todo `Scrollable` vertical pone en la arena.

### 2. Diagnóstico

**La causa en una línea.** En la oficina el `Listener` del plano
(`plan_drag_confirmation.dart:292`) va *por dentro* del `Scrollable` de la columna
(`bay_plan_view.dart:475`). Cuando la columna arrastra, Flutter la hace ignorar el
puntero en todo su contenido (`scrollable.dart:1037-1041`). El segundo dedo hace
una prueba de acierto nueva (`binding.dart:399-411`) y se topa con eso: no llega al
plano. Y la columna arranca apenas el primer dedo se apoya, porque sobre una celda
vacía es el único miembro de la arena (`arena.dart:251-255`).

Es la causa que Timonel leyó en la corrección 2 de T-120 (`docs/T120-RESULTADOS.md`,
E2c2.3) y GLM confirmó. Aquí se cierra con archivo y línea, y se suman tres cosas
que faltaban: por qué la columna arranca sin que el dedo se mueva, hasta cuándo
funciona el caso del contenedor, y que en Carga también falla.

#### 2.1 La cadena, de afuera hacia adentro

```
OFICINA (ancho ≥ 600 dp)                         TELÉFONO DE PIE (ancho < 600 dp)
vessel_overview_page.dart:564-601                vessel_overview_page.dart:428-458
Row[riel, columna, panel]                        PanelLateralDisponible(false)
  BayPlanView → ancha = true                       BayPlanView → ancha = false
  _columnaDeOficina (bay_plan_view.dart:470-487)  Column[controles, silueta, rejilla, pie]
    CustomScrollView «columna-del-plano»            rejilla → PlanZoomViewport(alturaNatural: false)
      IgnorePointer: todo lo de dentro               Listener «plan-zoom-gesture»  ← ve los dos dedos
      puente · franja · REJILLA · leyenda              Scrollable vertical de la rejilla
        PlanZoomViewport(alturaNatural: true)            Scrollable horizontal de la rejilla
          Listener «plan-zoom-gesture»  ← tapado        celdas
          Scrollable «rejilla-horizontal»
          celdas
```

- La oficina o el teléfono lo decide la página, por el ancho y sin mirar el alto:
  `conRiel = ancho >= AnchosDeNavegacion.riel` (`vessel_overview_page.dart:305-307`;
  el riel son 600 dp, `navegacion_del_viaje.dart:333-336`). El plano hace lo mismo
  (`bay_plan_view.dart:192-195`).
- En la oficina la rejilla no tiene desplazamiento vertical propio
  (`bay_plan_view.dart:1372-1373`): la desplaza la columna. Por eso el plano queda
  debajo de un `Scrollable` que no es suyo.
- En el teléfono, `PlanZoomViewport` envuelve los dos desplazables de la rejilla
  (`plan_drag_confirmation.dart:342-358`, `bay_plan_view.dart:1375-1381` y
  `1392-1403`). El `Listener` está arriba de todo.

#### 2.2 Quién compite en la arena según qué hay bajo el dedo

La columna tiene siempre su arrastre en la arena. Lo que cambia es si hay alguien
más, porque con un solo miembro la arena se resuelve sola y con dos o más espera.

| Bajo el primer dedo | Otros reconocedores en su arena | La columna con el dedo apoyado | ¿El plano ve al segundo dedo? | Al 100 % |
|---|---|---|---|---|
| Celda vacía (`_hueco`), sin plan de carga: Contenido, Orden, Descarga | ninguno | arrastra ya | no | **1.000** |
| Celda vacía con plan de carga (Carga) | ninguno | arrastra ya | no | **1.000** (deducido) |
| Lo que no es celda: etiquetas de nivel, cabecera de filas, línea de tapa, pesos, aire | ninguno | arrastra ya | no | **1.000** (deducido) |
| Contenedor, reserva, `LoadingCell` | el toque | solo retiene | sí, si llega a tiempo | 3.000 (contenedor, medido; reserva y `LoadingCell`, deducido) |
| Contenedor con carga pendiente y cuenta autorizada | el toque y la pulsación larga | solo retiene | sí | 3.000 (deducido) |
| Contenedor con carga pendiente y cuenta sin autorizar | el toque y la pulsación larga | solo retiene | sí | 3.000 (deducido) |

- **La celda vacía no pone a nadie.** `BsCelda` sin `onTap` no lleva `InkWell`
  (`bs_celda.dart:440-449`) y `_hueco` no le pasa `onTap`
  (`bay_plan_view.dart:1979-2013`).
- **Con plan de carga, tampoco.** Toda celda va dentro de `PlanDragCell`
  (`bay_plan_view.dart:1624-1634`), que es `MetaData` y `DragTarget`
  (`plan_drag_confirmation.dart:794-851`). Ninguno de los dos es un reconocedor.
  La pulsación larga solo existe en la celda con carga pendiente
  (`plan_drag_confirmation.dart:758-787`).
- **«A tiempo» quiere decir antes de que el primer dedo camine 18 dp.** Está en 2.4.

#### 2.3 La secuencia del fallo

Oficina, al 100 %, con pantalla táctil. Bahía 002 del buque de T-117, dos dedos
sobre `cell-0-90`. Es la reproducción de `test/t120_pellizco_test.dart:543-573`.

1. **Baja el primer dedo sobre la celda vacía.** La prueba de acierto incluye al
   `Listener` del plano, que anota el contacto (`plan_drag_confirmation.dart:295-298`),
   y al detector de gestos de la columna. A la arena de ese dedo entra el
   `VerticalDragGestureRecognizer` de la columna, que pone la columna en
   `HoldScrollActivity` (`scrollable.dart:862-866`). No entra nadie más: la celda no
   tiene reconocedor y `rejilla-horizontal` tampoco puede, porque la bahía cabe.
   Con `ClampingScrollPhysics`, que es la de Windows y Android
   (`scroll_configuration.dart:243-257`), un desplazable que no desborda no acepta
   al usuario (`scroll_physics.dart:218-227`) y su `Scrollable` se queda sin
   reconocedor (`scroll_position_with_single_context.dart:109-112`,
   `scrollable.dart:779-784`).
2. **La arena se cierra y se resuelve sola.** Con un solo miembro,
   `_tryToResolveArena` lo declara ganador en una microtarea (`arena.dart:134-142`,
   `251-255` y `265-276`). Es `acceptGesture` (`monodrag.dart:738-745`) y, como
   `onlyAcceptDragOnThreshold` es falso por omisión (`monodrag.dart:90`), el arrastre
   empieza ahí mismo, **sin que el dedo se mueva**: `_checkDrag` llama a `onStart`
   (`monodrag.dart:796-815`) y la columna entra en `DragScrollActivity`
   (`scrollable.dart:868-879`).
3. **La columna tapa lo suyo.** Al empezar a arrastrar, `beginActivity` enciende el
   `IgnorePointer` (`scroll_position.dart:1029-1031`, `scrollable.dart:845-855`).
   Para un dedo, `DragScrollActivity` ignora el puntero
   (`scroll_activity.dart:538`); `HoldScrollActivity` no (`scroll_activity.dart:230`).
   El `IgnorePointer` envuelve el viewport de la columna
   (`scrollable.dart:1037-1041`) y su prueba de acierto devuelve falso
   (`rendering/proxy_box.dart:3722-3724`). El detector de gestos de la columna queda
   fuera del `IgnorePointer` y es opaco (`scrollable.dart:136`): por eso sus
   antepasados sí siguen en el camino.
4. **Baja el segundo dedo y no llega.** Cada bajada hace una prueba de acierto
   nueva y cada movimiento reutiliza la de su bajada (`binding.dart:397-429`). La
   del segundo dedo se corta en el `IgnorePointer`: el `Listener` del plano no
   recibe nada, `pointers` sigue con uno y `beginPinch` sale sin hacer nada
   (`plan_drag_confirmation.dart:101-105`). La columna, en cambio, sí lo toma: con
   su arrastre ya aceptado, acepta al puntero nuevo (`monodrag.dart:426-427`) y lo
   pone como puntero activo (`monodrag.dart:741`).
5. **Los dedos se separan.** Los movimientos del primero le siguen llegando al
   plano por la prueba de acierto guardada, pero con un solo contacto no se
   amplía (`plan_drag_confirmation.dart:299-307`). Los del segundo no llegan. La
   columna sigue al último puntero (`monodrag.dart:456-457`). **Escala: `1.000`.**
6. **Los dedos se levantan.** `endPointer` borra el primero; el segundo nunca
   estuvo. No hay excepción: por eso la suite solo ve un `1.000`.

**Medido por GLM** (`aceptacion-glm-c2.md`, «La causa, en la oficina»): sobre la
celda vacía la columna pasa a `DragScrollActivity` con el dedo apoyado y quieto, y
el acierto bajo el segundo dedo baja de 88 entradas, con el `Listener` del plano, a
55, sin él. Sobre un contenedor la columna solo se retiene.

#### 2.4 Por qué sobre un contenedor sí amplía, y hasta cuándo

Sobre un contenedor el `InkWell` de la celda pone su toque en la arena. Con dos
miembros, cerrar la arena no la resuelve (`arena.dart:254-262`): la columna se
queda reteniendo y no tapa nada. Si el segundo dedo baja en esa ventana, el plano
lo ve, `beginPinch` toma la separación y el pellizco amplía.

La ventana se cierra cuando el toque se rinde: en cuanto el primer dedo pasa de
`kTouchSlop`, que son 18 dp (`recognizer.dart:704-725`,
`gestures/constants.dart:65`). Queda un solo miembro, la columna gana por omisión y
tapa el plano como en la celda vacía.

- **Deducido, sin medir:** sobre un contenedor, si el primer dedo camina más de
  18 dp antes de que baje el segundo, el pellizco tampoco amplía. La prueba de la
  suite baja el segundo dedo antes de mover el primero
  (`t120_pellizco_test.dart:547-556`), por eso da 3.000.
- **Por qué con la escala en 2 sí amplía desde la celda vacía** (medido, 3.000): la
  bahía ya no cabe, `rejilla-horizontal` desborda y pone su propio arrastre en la
  arena. Es el rival que a la celda vacía le falta.
- **Por qué la columna no se movió en el caso del contenedor** (GLM midió 0.0 dp):
  el pellizco sintético es puramente horizontal y la columna es vertical. Con un
  pellizco de verdad, que también baja o sube, la columna se movería con el último
  dedo mientras el plano amplía. Es deducido, y es el motivo por el que el arreglo
  también congela la columna (4.2).

#### 2.5 Por qué en la oficina (1280 × 800 y 915 × 412) y no en el teléfono de pie

- **La tableta y el teléfono acostado arman la oficina** porque su ancho pasa de
  600 dp (`vessel_overview_page.dart:305-307`). La altura y la orientación no
  entran en la cuenta. En esa oficina el plano va dentro de la columna, y ahí se
  da la secuencia de 2.3.
- **En el teléfono de pie (360 × 800) no hay columna por fuera del plano.** Sobre
  una celda vacía la arena la ganan los desplazables de la rejilla: empiezan a
  arrastrar y ponen su `IgnorePointer`. Pero ese `IgnorePointer` queda *debajo* del
  `Listener`, que es su antepasado y es opaco
  (`plan_drag_confirmation.dart:294`). El segundo dedo sigue llegando al plano. Al
  ver dos contactos, `_fisica` pone la rejilla en `NeverScrollableScrollPhysics`
  (`plan_drag_confirmation.dart:285-287`) y ese cambio suelta el arrastre que la
  rejilla había empezado.
- **Medido:** 3.000 a 360 × 800 y a 412 × 915 (Timonel), y a 360 × 800 también con
  una bahía que cabe entera (GLM). Y `1.000` a 915 × 412 y a 1280 × 800 (GLM).
- **El teléfono bajo (360 × 640, plano anidado)** usa el mismo camino del teléfono.
  Por lectura no debería fallar; no está medido. Entra en la Fase 2 como
  no-regresión (N7).
- **800 × 360** arma la oficina pero no enseña celdas (T120-E2-04). Ahí no hay
  pellizco que medir y no es de T-151.

#### 2.6 Windows con ratón, rueda y touchpad (1366 × 690 y 1920 × 1080)

- **El ratón es un puntero solo.** Nunca son dos contactos, así que O-120-8 no le
  ocurre. En Windows hace falta una pantalla táctil: laptop o monitor táctil.
- **La rueda** es una señal: cada paso hace su propia prueba de acierto
  (`binding.dart:399-402`) y la recibe la columna (`scrollable.dart:953-970`). No
  pasa por la arena y no tapa nada.
- **Ctrl + rueda y el pellizco de la Web** (`PointerScaleEvent`) llegan al
  `Listener` del plano (`plan_drag_confirmation.dart:195-210`). **El touchpad**
  (`PointerPanZoomStart`) hace prueba de acierto nueva y entra por
  `plan_drag_confirmation.dart:311-313`. Su arrastre no tapa: con trackpad,
  `DragScrollActivity` no ignora el puntero (`scroll_activity.dart:538`).
- **Los botones «−», «100 %» y «+»** cambian `planZoomProvider` directo
  (`zoom_del_plano.dart:66-84`). No pasan por la arena.
- **El estado trabado de T120-E2-02.** Con dos dedos puestos y el foco perdido,
  `_soltarTodo` cancela los contactos que conoce (`plan_drag_confirmation.dart:229-241`)
  y el que tiene la columna no lo conoce. La columna sigue arrastrando, y su
  `IgnorePointer` tapa todo lo de dentro hasta que ese dedo termine: el plano y,
  por lectura, también la franja, donde vive el chip del zoom
  (`bay_plan_view.dart:215`, `437-451` y `463`). Solo la rueda sigue moviendo la
  columna, porque su `Listener` está fuera del `IgnorePointer`
  (`scrollable.dart:1028-1030`).

**Medido por GLM:** a 1366 × 690, al 100 %, desde una celda vacía, `1.000`; desde
un contenedor, 3.000. **A 1920 × 1080 no hay medición**: es la misma oficina, con
el panel fijo desde 1200 dp (`vessel_overview_page.dart:307`). Por lectura se
comporta igual; entra en la Fase 2 como roja R4.

#### 2.7 Qué está medido, qué leído y qué deducido

| | Qué |
|---|---|
| Medido (GLM, Timonel, la suite) | `1.000` desde celda vacía a 1366 × 690, 915 × 412 y 1280 × 800. 3.000 desde contenedor en todos esos tamaños, y desde celda vacía con escala en 2 y en el teléfono de pie. `DragScrollActivity` contra `HoldScrollActivity` y 88 → 55 entradas. T120-E2-02 con los dos ciclos. |
| Leído en el código y en el SDK | Todo lo de 2.1 a 2.3: la cadena, quién está en cada arena, la resolución por omisión y el `IgnorePointer`. |
| Deducido, sin medir | El fallo en Carga y en lo que no es celda (2.2). El caso del contenedor cuando el primer dedo camina antes (2.4). 1920 × 1080 (2.6). Que un toque en un contenedor no abre su detalle en el estado trabado. Que en un pellizco de verdad la columna se mueve con el último dedo. Que el teléfono bajo no falla. |

La regla para la Fase 2 es la de T-119: **si alguna deducida no sale roja contra
`<BASE>`, se queda como prueba de no-regresión y se dice en el informe.**

### 3. Alternativas

| | Pellizco táctil | Regresiones vecinas | Superficie | Veredicto |
|---|---|---|---|---|
| **A1 · Congelar la columna con `pointerCount >= 2`, contando desde el `Listener` de adentro** | No arregla nada: el plano nunca se entera del segundo dedo. Contar uno solo mataría el desplazamiento a un dedo al 100 % | — | — | Descartada |
| **A2 · Un `Listener` por encima de la columna y congelarla con dos contactos** | Arregla en celda vacía, ocupada y en el hueco, en 1280 × 800 y 915 × 412, en Descarga y en Carga | Ninguna por diseño: a un dedo no cambia nada, el teléfono no cambia de camino y las señales y el arrastre no se tocan | Tres archivos de `lib/`, sin `ScrollPhysics` propio | **Recomendada** |
| **B · Ruta global de punteros** | Arregla lo mismo | Riesgo con lo que se dibuja encima del plano: la ruta ve todo, sin prueba de acierto | Dos archivos de `lib/` y el proveedor | Reserva |
| **C · El plano con su propio viewport vertical en la oficina** | Arregla de raíz | Cambia 14.1 entera y rompe T-119: punto fijo, barra, franja fijada | Grande, y toca `DESIGN.md` | Descartada |
| **D · Un reconocedor propio que retenga la arena** | Arregla, si se afina | Retrasa el desplazamiento a un dedo o se come sus primeros 18 dp | Un reconocedor nuevo, difícil de probar | Descartada |

- **A1 es la primera del encargo, tomada al pie de la letra.** `NeverScrollable` en
  la columna con dos contactos es necesario, pero no suficiente: la condición la
  tiene que encender alguien que vea el segundo dedo, y el `Listener` del plano no
  lo ve. Si se cuenta desde uno solo, al 100 % ya no se desplaza la página desde el
  plano. Hoy, desde una celda vacía, la columna recorre 90 de 90 dp con un dedo
  (GLM).
- **A2 y B hacen lo mismo por dos caminos.** Las dos dan al plano todos sus
  contactos, congelan la columna con dos y dejan que `_soltarTodo` cancele todos.
- **B se queda de reserva** por una cosa: una ruta global
  (`GestureBinding.instance.pointerRouter.addGlobalRoute`) recibe todo lo que toca
  la pantalla, y corre antes que el camino de acierto (`binding.dart:445` y
  `527-528`). Para saber si un contacto es del plano haría falta una prueba de
  acierto aparte, y con un diálogo, una hoja, un menú o el panel flotante encima,
  el plano se ampliaría por debajo. A2 no tiene ese problema porque el marco hace
  esa prueba: al `Listener` de arriba solo llegan los contactos que tocan la
  columna.
- **C y D no son un arreglo de fondo.** C cambia cómo se usa la oficina. D obliga a
  decidir cuándo un dedo ya es un desplazamiento, y cualquier respuesta se nota en
  el gesto más común.

### 4. Recomendación: A2

#### 4.1 El diseño, en cinco pasos

1. **Un `Listener` por encima de la columna**, en `_columnaDeOficina`
   (`bay_plan_view.dart:470-487`). Es antepasado del `Scrollable` de la columna,
   así que está en el camino de acierto de cualquier contacto que toque la columna,
   con o sin `IgnorePointer`. Reenvía al plano las bajadas, los movimientos, las
   subidas y las cancelaciones de los contactos que bajaron dentro de la caja del
   plano. Para eso necesita la caja, que hoy queda abajo: se baja con el mismo
   patrón que ya usa `BarraDeLaRejilla.controladorDe`
   (`barra_de_la_rejilla.dart:27-31`).
2. **`PlanZoomViewport` toma un parámetro opcional** con ese receptor. En la oficina
   los contactos los cuenta el `Listener` de arriba y el de adentro se queda solo
   con las señales y el touchpad. En el teléfono el parámetro no va y el código es
   el de hoy.
3. **La columna se congela con dos contactos sobre el plano.** Su física pasa a
   `NeverScrollableScrollPhysics` cuando hay pellizco del touchpad **o** dos o más
   contactos (`bay_plan_view.dart:477-479`). El cambio de física es el que ya suelta
   el arrastre empezado: `setCanDrag(false)` llama a `_handleDragCancel`
   (`scrollable.dart:779-784`). Es el camino que la rejilla usa desde T-119.
4. **`_soltarTodo` no cambia** (`plan_drag_confirmation.dart:229-241`). Con el
   `Listener` de arriba el plano ya conoce todos sus contactos, también los que
   tomó la columna, y los cancela a todos. Ahí se cierra T120-E2-02.
5. **El proveedor** del conteo vive en `plano_providers.dart`, junto a
   `pellizcoDelPlanoProvider` (`plano_providers.dart:106-121`). Ver D2.

#### 4.2 Qué cambia en el gesto, y qué no

| Gesto | Hoy, en la oficina | Con A2 |
|---|---|---|
| Un dedo, al 100 %, desde cualquier punto del plano | Desplaza la columna | **Igual** |
| Dos dedos que empiezan en celda vacía, ocupada o en el hueco | `1.000` desde la vacía | La columna se detiene, con lo poco que alcanzó a moverse, y el plano amplía desde donde están los dedos |
| Pellizco en curso | La columna puede moverse con el último dedo (deducido) | La columna quieta mientras duran los dos contactos |
| Al levantar uno de los dos dedos | — | La columna se queda donde está; el dedo que queda no la desplaza hasta levantarse. Es lo que ya pasa en el teléfono |
| Un dedo en el plano y otro en la silueta | La columna sigue al último | **Igual**: solo cuentan los contactos que bajan sobre el plano |
| Toque en celda ocupada, reserva, `LoadingCell` | Abre el detalle o actúa | **Igual** |
| Arrastre de celdas (`LongPressDraggable`) y su autodesplazamiento | — | **Igual**: es un contacto, y el autodesplazamiento es programático |
| Rueda, Ctrl + rueda, touchpad, botones del zoom | — | **Igual**, salvo que ya no se traban tras dos contactos y una pérdida de foco |
| Teléfono de pie y teléfono bajo | — | **Igual**: ese camino no se toca |

### 5. Plan de pruebas de la Fase 2

Todo con el arnés de T-117 (`t117Pump`, `support/t117_oficina_support.dart:155`),
dos `TestPointer` de 40 a 160 dp en seis cuadros (el `separar` de
`t120_pellizco_test.dart:543-562`) y la variante de plataforma de cada tamaño.

#### 5.1 Rojas de hoy, verdes con el arreglo

| # | Caso | Tamaño y plataforma | Vista | Hoy | Con el arreglo |
|---|---|---|---|---|---|
| R1 | Celda vacía, al 100 % | 1366 × 690, Windows | Contenido | `1.000` | `3.000` |
| R2 | Igual | 915 × 412, Android | Contenido | `1.000` | `3.000` |
| R3 | Igual | 1280 × 800, Android | Contenido | `1.000` | `3.000` |
| R4 | Igual | 1920 × 1080, Windows | Contenido | `1.000` | `3.000` |
| R5 | Celda ocupada; el primer dedo camina 30 dp antes de que baje el segundo | 1280 × 800 y 915 × 412 | Contenido | `1.000` | `3.000` |
| R6 | El hueco entre bloques (la línea de tapa) | 1280 × 800 | Contenido | `1.000` | `3.000` |
| R7 | Celda vacía | 915 × 412 | Descarga | `1.000` | `3.000` |
| R8 | Celda vacía, destino de un arrastre, con plan de carga | 1280 × 800 y 915 × 412 | Carga | `1.000` | `3.000` |
| R9 | Dos contactos sin levantar y el ciclo de vida; después, el pellizco del touchpad | 1366 × 690, Windows | Contenido | `1.000` y `1.000` | `1.200` y `1.080` |
| R10 | Lo mismo, y después un toque en un contenedor | 1366 × 690, Windows | Contenido | No abre el detalle | Lo abre |

- **R1 y R9 ya están en la suite** con «DEFECTO CONOCIDO, sin corregir» en el
  nombre (`t120_pellizco_test.dart:456-527` y `564-573`). Cambian de expectativa y
  de nombre; no suben el conteo.
- **R2 y R3** repiten lo que GLM midió en su sonda, que no está en el árbol.
- **R4 a R8 y R10** son las deducidas de 2.7. R8 necesita un arnés con plan de
  carga publicado: el de T-105, que vive dentro de su archivo de prueba y arma el
  teléfono, o `t133PumpCarga` (`test/support/t133_marca_support.dart:211`), que no
  leí en esta fase. Primero contra `<BASE>`: si alguna sale verde, se queda como
  no-regresión y se dice.

#### 5.2 No-regresión: verdes hoy y después

| # | Qué se comprueba |
|---|---|
| N1 | Un dedo desde una celda vacía, al 100 %, desplaza la columna: 1366 × 690, 1280 × 800 y 915 × 412 |
| N2 | Un dedo desde un contenedor, al 100 %, desplaza la columna y no abre el detalle |
| N3 | Con la escala en 2: un dedo en vertical desplaza la columna; en horizontal, la rejilla |
| N4 | Toque en contenedor (Contenido, Descarga y Carga), en reserva y en `LoadingCell`; en celda vacía no hace nada |
| N5 | Arrastre de celdas y solicitud de cambio: `t105_drag_widget`, `t105_physical_collision`, `t105_preview`, `t105_timonel_shadow40`, `t106_plan_widget`, `t122_arrastre`, `t120_e2c2_arrastre_cancelado` y `t123_mezcla` |
| N6 | Rueda, Ctrl + rueda, touchpad y botones: `t119_mouse_touchpad_test` y los grupos de O-119-1 y O-128-4 de `t120_pellizco_test` |
| N7 | Teléfono: 360 × 800, 412 × 915 y el bajo 360 × 640. El pellizco sigue en `3.000` |
| N8 | Pellizco desde un contenedor, al 100 %, sin mover el primer dedo: sigue en `3.000` |
| N9 | Pellizco desde una celda vacía con la escala en 2: sigue en `3.000` |
| N10 | Un dedo en el plano y otro en la silueta: no amplía y no congela la columna |
| N11 | Al terminar el pellizco la columna vuelve a desplazarse con un dedo nuevo |
| N12 | Suite completa sin omitidas, por encima de `2682`, y `flutter analyze` en cero |

T120-E2-04 y T120-E2-05 no son de T-151 y quedan como están.

#### 5.3 Con pantalla táctil de verdad

Las pruebas de widgets no cubren el muestreo táctil, el rechazo de palma ni los
gestos del sistema. Eso lo mide Carlos, con el escenario `mano` del conductor de
T-120 (`tool/t120e2_conductor.dart`), extendido a contactos táctiles:

- en una pantalla táctil de Windows y en Chrome: dos dedos que empiezan en una
  celda vacía y en una llena, al 100 % y al 200 %, con la escala y cuánto se movió
  la columna;
- un dedo solo desplaza la columna desde el primer cuadro;
- Alt + Tab con dos dedos puestos y, después, un pellizco del touchpad;
- en el Honor acostado y en una tableta, si los hay: lo mismo, y en el teléfono de
  pie el pellizco no cambió.

#### 5.4 Qué tan determinista es

Es determinista. El mecanismo entero es prueba de acierto, arena y cambio de
física: no tiene temporizadores, salvo la microtarea de la resolución por omisión,
que vacía el primer `pump`. Los cuatro tamaños se arman con `t117Pump(tamano: …)` y
la plataforma con `TargetPlatformVariant`. Lo único que depende de una distancia es
2.4 (los 18 dp), y R5 lo provoca con un movimiento, no con una espera.

### 6. Archivos de la Fase 2

**Cambian:**

- `lib/features/vessel/presentation/widgets/plan_drag_confirmation.dart`:
  `PlanZoomViewport`, el parámetro del receptor y el conteo.
- `lib/features/vessel/presentation/widgets/bay_plan_view.dart`: el `Listener`
  sobre la columna, la física de la columna y el paso del receptor a `_Rejilla`.
- `lib/features/vessel/presentation/providers/plano_providers.dart`: el proveedor
  del conteo (D2).
- `test/t120_pellizco_test.dart`: R1 y R9 cambian de expectativa y de nombre, y los
  comentarios que hoy describen el defecto.
- `DESIGN.md`: 16.2, el punto «Lo que no suelta», y el renglón de 14.1 que dice que
  la rejilla conserva el pellizco (D4).

**Nuevos:**

- `test/t151_contactos_del_plano_test.dart`: 5.1 y 5.2.
- `tool/t151_mano.dart`, solo si sale D5: el escenario `mano` con contactos.
- Este informe, con la sección de la Fase 2.

**No cambian:** `pubspec.yaml` ni `pubspec.lock`, `firestore.rules`, `lib/main.dart`,
`firebase_options.dart`, los congelados de H5,
`lib/latency_test_screen.dart`, `lib/c3_reconciliation_screen.dart`,
`vessel_overview_page.dart` y `bs_celda.dart`.

### 7. Riesgos y límites de A2

- **Un supuesto que la Fase 2 confirma con su primera roja.** A2 depende de que el
  `Listener` de arriba reciba el segundo dedo mientras la columna arrastra. Lo
  apoya la sonda de GLM: con el dedo apoyado, el acierto bajo el segundo dedo da
  55 entradas, las de la columna y sus antepasados, sin el plano. Si no fuera así,
  queda B.
- **La franja de la bahía fijada cuenta como plano.** Si la columna está
  desplazada y la franja tapa lo alto de la rejilla, un dedo ahí entra en la caja
  del plano. Con dos dedos en ese borde el plano amplía. Los toques de la franja
  siguen funcionando. Es raro y no rompe nada; se anota para que no sorprenda.
- **La columna puede moverse un cuadro.** Entre la bajada del segundo dedo y el
  cuadro que cambia la física, el primero todavía la arrastra. Son 16 ms como
  máximo; es lo que T-120 ya anotaba como «lo poco que alcanzó a moverse».
- **Lo táctil de verdad queda para la mano de Carlos.** Hasta que no lo mida, el
  cierre de O-120-8 es por pruebas de widgets.
- **Un pellizco con la columna quieta cambia el gesto de la oficina.** Es la
  intención, pero es un cambio que se ve: hay que mirarlo en pantalla.
- **Fuera de T-151, anotado:** el pellizco de dos dedos no tiene punto fijo. Amplía
  con `fijar` directo (`plan_drag_confirmation.dart:302-306`) y no pasa por
  `_dejarQuieto`, que es del touchpad y de Ctrl + rueda
  (`plan_drag_confirmation.dart:114-120`). En la oficina el punto bajo los dedos se
  corre. Es deducido, sin medir, y no cambia con A2.

### 8. Decisiones para Carlos

- **D1 · Alternativa.** ¿A2, el `Listener` por encima de la columna? **Sí, A2.**
  Arregla el pellizco y T120-E2-02 con la misma pieza, no toca el teléfono y no
  pone en riesgo lo que se dibuja encima del plano. B queda de reserva si A2 sale
  con alguna sorpresa en las rojas.
- **D2 · El proveedor del conteo.** ¿Uno nuevo, o se ensancha
  `pellizcoDelPlanoProvider`? **Uno nuevo** (`contactosDelPlanoProvider`). El del
  touchpad significa «pellizco del touchpad en curso», siete aserciones de la suite
  lo leen y su engranaje con `_terminarElPellizco` no tiene por qué mezclarse con
  los contactos de la pantalla.
- **D3 · Las tres pruebas «DEFECTO CONOCIDO».** ¿Cambiarlas en su sitio o moverlas
  a un archivo nuevo? **En su sitio.** El lector encuentra el cierre donde estuvo
  el defecto, y el conteo de la suite no se mueve.
- **D4 · `DESIGN.md`.** ¿Lo actualiza el programador en la Fase 2 o Yov? **El
  programador**, en dos puntos: 16.2 y el renglón de 14.1. Fue lo que se hizo en
  T-120. Si Yov prefiere redactarlo él, la Fase 2 se lo entrega como nota.
- **D5 · La pantalla táctil de verdad.** ¿Con qué equipo se mide y cuándo? **Con
  una laptop o un monitor táctil de Windows**, que es lo que el banco admite. Si
  Carlos no tiene la ventana, la Fase 2 sale con las pruebas de widgets y el
  escenario `mano` listo, y el pellizco de verdad queda pendiente, dicho así.
- **D6 · Alcance.** ¿T-151 cierra también T120-E2-02? **Sí.** Es la misma causa y el
  encargo lo trae en el título; las dos pruebas cambian con R9.
- **D7 · El dedo que queda.** ¿Se acepta que, tras un pellizco, el dedo que queda no
  desplaza la columna hasta levantarse? **Sí.** Es lo que ya pasa en el teléfono y
  evita un salto de la página al soltar.
- **D8 · Cuándo.** ¿Antes o después de la candidata `1.0.5+14`? **Después**, salvo
  que el teléfono acostado en el muelle sea un uso real. En pie el muelle no se
  toca. La comprobación de un minuto que propuso Yov en la 10.173 lo decide:
  acostar el teléfono, abrir un plano al 100 % y separar dos dedos desde una celda
  vacía.

### 9. Git de esta fase

De esta fase solo sale este informe. Para que lo ejecute Carlos, si quiere
versionarlo antes de la Fase 2:

```powershell
git add -- docs/T151-RESULTADOS.md
git commit -m "Sprint 4: T-151 fase 1, diagnostico y propuesta tecnica del pellizco tactil en la oficina (O-120-8 y T120-E2-02)"
git push origin sprint-4
```

**ALTO: Carlos decide**

## Fase 2 · Implementación y verificación (T-151)

- **Fecha:** 4-dic de 2026. **Punta:** `<BASE>` = `241845f`, la decisión `10.188`, piso
  `2682`.
- **Qué es:** la Alternativa A2 con las cuatro guardias de la 10.188, sus pruebas y las
  validaciones, en la carpeta y en una copia limpia. Flutter 3.38.9.
- **Resultado:** R1 a R10 pasan de rojas a verdes. La suite completa da `2722`
  (`2682 + 40`) en la carpeta y en la copia limpia, sin omitidas, y `flutter analyze`
  da `No issues found!` en las dos. `pubspec.yaml` y `pubspec.lock` no cambian.
- **Lo que no trae:** nada medido en una pantalla táctil de verdad. Todos los toques son
  eventos sintéticos (`tester.sendEventToBinding`), como en T-120. Sin Honor, sin ADB,
  sin `--platform chrome`, sin Firebase y sin `tool/t151_mano.dart`, como pidió la
  10.188. El cierre de O-120-8 es, por ahora, por pruebas de widgets.

### 10. Paso 0

- `git log --oneline -3`: `241845f` (10.188, D1 a D8 aprobados), `5be4132` (Fase 1) y
  `0f63467` (10.187). `<BASE>` = `241845f`, que seguía siendo la punta al cerrar.
- Sin cambios al empezar ni al cerrar: `pubspec.yaml`, `pubspec.lock`, `lib/main.dart`,
  `firestore.rules`, `tool/`, `vessel_overview_page.dart`, `bs_celda.dart`, los
  congelados de H5 y los archivos restringidos. El `git diff --stat` del árbol entero
  solo lista archivos de la tarea.
- De Git solo lecturas: `git log`, `git show`, `git diff`, `git ls-files`,
  `git ls-tree`, `git rev-parse`, `git config` y `git archive`. No quedó ningún
  `index.lock`.

### 11. Qué cambió en `lib/`

Tres archivos: 257 líneas añadidas y 33 quitadas.

**`plano_providers.dart`** (+35, líneas 123 a 156). El proveedor nuevo de D2,
`contactosDelPlanoProvider`, con `ContactosDelPlanoNotifier`: `build()` da `0`;
`fijar(conteo)` solo avisa si el número cambió; `soltarAlTerminarElArbol()` (151) lo
deja en `0` en una microtarea, y antes mira `ref.mounted`. `pellizcoDelPlanoProvider`
(110 a 121) no se toca. Un import nuevo, `dart:async`, por `scheduleMicrotask`.

**`plan_drag_confirmation.dart`** (+171, −25).

- `ContactosDelPlano` (48 a 76) es el receptor. Vive en el estado de `BayPlanView`, por
  encima de la columna, y el plano se inscribe en él. `entregar(evento)` le pasa al
  plano solo el `PointerDownEvent` que bajó dentro de su caja; los movimientos, los
  levantamientos y las cancelaciones, solo de los contactos que el plano ya conoce.
- `PlanZoomViewport.contactos` (118) es el parámetro opcional. Sin él, el teléfono,
  nada cambia.
- El estado del lienzo cumple la interfaz privada `_ContactosDelPlano` (82): `dentro`
  (184), `bajar` (192), `mover` (199) y `terminar` (206). Se inscribe en `initState`
  (341).
- `_publicar()` (225) le dice al proveedor cuántos contactos siguen puestos.
- `_gestos` (441): en la oficina el `Listener` del plano se queda sin `onPointerDown`,
  `onPointerMove`, `onPointerUp` y `onPointerCancel`. Conserva la rueda, Ctrl + rueda
  y el touchpad.
- `_soltarTodo()` (349), `dispose()` (401) y `didUpdateWidget()` (417) devuelven el
  conteo a 0 (sección 12, guardia (a)).

**`bay_plan_view.dart`** (+51, −8).

- `_columnaDeOficina` (480 a 502): la columna queda `_ContactosSobreLaColumna` →
  `Listener` (`contactos-sobre-la-columna`, 487) → `Consumer` → `CustomScrollView`
  (`columna-del-plano`). La física: `NeverScrollableScrollPhysics` si hay pellizco del
  touchpad **o** `contactosDelPlanoProvider >= 2` (495 a 498).
- `_ContactosSobreLaColumna` (930 a 941) es el `InheritedWidget` que lleva el receptor
  hasta `_Rejilla`, como el controlador de `BarraDeLaRejilla`.
- `_Rejilla` (1265 a 1268) le pasa el receptor al lienzo cuando `grid.alturaNatural`,
  y `null` en el teléfono.

**Cómo queda el gesto.** Con un dedo no cambia nada: sobre una celda vacía la columna
arranca su arrastre igual que antes (N1). Al bajar el segundo, el `Listener` de arriba
lo ve, porque sigue en el camino de acierto aunque el `Scrollable` tenga su
`IgnorePointer`, y se lo entrega al plano. El conteo pasa a 2, la columna cambia de
física y suelta el arrastre que había empezado, y desde ahí los dos dedos son del
plano, que amplía con su separación.

**`DESIGN.md`** (+18, −9; D4). Dos puntos: el renglón de 14.1 (1758), que ahora dice
que el pellizco lo ve el `Listener` que la columna lleva por encima de su `Scrollable`,
y en 16.2 el punto «Lo que no suelta», que pasa a «Lo que suelta (T120-E2-02 y
O-120-8, corregidos por T-151)» (2675 a 2687). No se tocaron 5.3, 13.14, 14.9, 17.7
ni 17.8.

### 12. Las cuatro guardias de la 10.188

**(a) Cero congelamientos permanentes.** El conteo vuelve a `0` en los cuatro casos.
En cada uno la prueba lo comprueba y mira que la columna no quede con
`NeverScrollableScrollPhysics`:

| Cuándo | Dónde vuelve a 0 | Prueba |
|---|---|---|
| Al levantar o cancelar el último contacto | `terminar` (206) llama a `_publicar` | «guardias (a) y (b) · un contacto cuenta uno…»: cancela el último y da 0 |
| Al perder el foco | `_soltarTodo()` (349): cancela los contactos y publica | «guardia (a) · al perder el foco con dos contactos puestos» |
| Al desmontarse el plano | `dispose()` (401) llama a `soltarAlTerminarElArbol()` | «guardia (a) · al desmontarse el plano a mitad de un pellizco» |
| Al cruzar los 600 dp a media seña | `didUpdateWidget()` (417) si el lienzo sobrevive; `dispose()` si no | «guardia (a) · 1280 × 800 → 360 × 800 → 1280 × 800» |

En las dos últimas, después del cruce o del remonte un dedo nuevo desplaza la columna.

**(b) Cero doble conteo.** En la oficina los contactos los cuenta una sola vez, en el
`Listener` de la columna. Lo prueban «guardia (b) · en la oficina el `Listener` del
plano no cuenta contactos» (sus cuatro callbacks de puntero están en `null` y quedan
los de la rueda y el touchpad) y «guardias (a) y (b)»: con dos dedos cuenta dos, no
cuatro. El teléfono no cambia: «guardia (b) · en el teléfono el `Listener` del plano
cuenta los contactos, como siempre» y las tres de N7.

**(c) Límite estricto a la caja del plano.** `dentro()` (184) devuelve `false` si el
`RenderBox` no es una caja, no está montado o no tiene tamaño, sin lanzar. Solo se
entrega una bajada que cayó dentro de esa caja. Y lo que se dibuja encima del plano no
le deja pasar nada:

| Prueba de la guardia (c) | Qué mide |
|---|---|
| «un dedo en el plano y otro en la silueta: cuenta uno y no congela», y N10 | No amplía y la columna sigue con los dedos |
| «con el panel flotante abierto encima» (915 × 412) | Tapa 360 × 284 dp de la caja del plano; dos dedos ahí dejan la escala en `1` y el conteo en 0; cerrado, el plano vuelve a pellizcar |
| «Carga con plan · con el diálogo de detalle abierto encima» (1280 × 800) | Una franja de 1280 × 200 dp de la caja; igual. El rect del `AlertDialog` es el ancho disponible: la superficie es más angosta y el resto lo tapa la barrera modal |
| `test/t151_receptor_test.dart` | Sin un plano inscrito, el receptor ignora una bajada, un movimiento, un levantamiento y una cancelación sin lanzar |

Las dos de «encima» pasan en la base y ahora: son no-regresión. `LongPressDraggable` y
los arrastres siguen (N5).

Un dato que corrigió esta fase: en la oficina el detalle nunca abre hoja. Desde
1200 dp va al panel fijo, y antes abre el panel flotante, que vive en el mismo `Stack`
de la página. Por eso se midió el panel flotante y un diálogo. Una hoja modal
(`showModalBottomSheet`) no se probó; es el mismo mecanismo de ruta que el diálogo.

**(d) Rojas honestas contra `0f63467`.** Sección 14.

### 13. Un hallazgo de la propia implementación, corregido

La primera corrida de la prueba del cruce de 600 dp lanzó una aserción del marco:
«Tried to modify a provider while the widget tree was building». La causa estaba en mi
primer `dispose()`: ponía el proveedor en 0 ahí mismo, y Riverpod 3 no deja tocar un
proveedor en ningún ciclo de vida, `dispose` incluido
(`flutter_riverpod-3.1.0/lib/src/core/provider_scope.dart:266` y `329`; solo se
comprueba con `kDebugMode`, que es donde corren las pruebas y el banco). La corrección
es `soltarAlTerminarElArbol()`: la escritura queda para una microtarea, cuando el árbol
ya terminó de armarse, y mira `ref.mounted` por si el contenedor ya se fue. El registro
de aquella corrida está en `build/t151/trabajo/t151-1.txt`.

### 14. Tabla real: R1 a R10 contra `0f63467`

Corrida sobre una copia de `0f63467` hecha con `git archive` en `%TEMP%`, con encima
solo `plano_providers.dart` de la tarea (para que la prueba nueva compile; en la base
nada enciende el proveedor) y los dos archivos de pruebas. Ningún otro archivo de
`lib/`. Resultado de los dos archivos: `+34 -21`. Registro:
`build/t151/rojas-contra-base.txt`.

| # | Caso | Prueba | Base `0f63467` | Ahora |
|---|---|---|---|---|
| R1 | Oficina 1366 × 690, celda vacía, al 100 % | `t120`, «O-120-8 (corregido por T-151)» | `1.000` | `3.000` |
| R2 | 915 × 412, celda vacía, al 100 % | `t151` | `1.000` | `3.000` |
| R3 | 1280 × 800, igual | `t151` | `1.000` | `3.000` |
| R4 | 1920 × 1080, igual | `t151` | `1.000` | `3.000` |
| R5 | Celda ocupada, y el primer dedo camina 30 dp | `t151`, dos | `1.000`, `1.000` | `3.000`, `3.000` |
| R6 | La línea de tapa, 1280 × 800 | `t151` | `1.000` | `3.000` |
| R7 | Descarga, 915 × 412 | `t151` | `1.000` | `3.000` |
| R8 | Carga con plan, 1280 × 800 y 915 × 412 | `t151`, dos | `1.000`, `1.000` | `3.000`, `3.000` |
| R9 | Dos contactos sin levantar, el ciclo de vida y después el touchpad | `t120`, dos: ciclo corto y entero | primer gesto `1.000`; la prueba cae ahí | `1.200` y `1.080`, en los dos ciclos |
| R10 | Lo mismo, y después un toque en un contenedor | `t151` | cae antes: el plano conoce 0 contactos, esperaba 2 | 2, y 0 al perder el foco; el toque abre el detalle de `TSTU0000011` |

- Las diez caen en la base por la razón correcta: la escala quieta en `1.0` o el plano
  sin conocer los contactos. Ninguna por un error ajeno.
- **Las deducidas (R4 a R8 y R10: ocho pruebas) fallan de verdad en la base.** Ninguna
  estaba verde; no hay nada que reclasificar como no-regresión.
- Dos correcciones a lo que la Fase 1 puso como deducido. R10: la base no llega a medir
  si el detalle abre, porque la prueba cae antes. R9: el `1.000` del segundo gesto en la
  base es el que fijaba la prueba antigua en la punta, no una medida de esta corrida.
- R1 y R9 siguen en `t120_pellizco_test.dart`, y el archivo sigue teniendo 16 pruebas:
  el conteo de la suite no se mueve por ellas (D3).
- Las otras ocho rojas de la base son las seis pruebas de guardia de la oficina, que
  miden comportamiento nuevo, y las dos de N11 desde una celda vacía, que en la base no
  pasan de su precondición (sección 15).

### 15. Tabla real: N1 a N12

Verdes en la base y ahora, con las mismas cifras. Lo de N5 y N6 no se repitió contra la
copia de la base: lo verdea el piso `2682` que aceptó la 10.187, y esta fase lo volvió
a correr en la carpeta y en la copia limpia.

| # | Qué se comprueba | Base `0f63467` | Ahora |
|---|---|---|---|
| N1 | Un dedo desde una celda vacía desplaza la columna: 1366 × 690, 1280 × 800 y 915 × 412 | `90.0 dp` en las tres | igual |
| N2 | Un dedo desde un contenedor la desplaza y no abre el detalle: 1366 × 690 y 1280 × 800 | `60.0 dp` | igual |
| N3 | Con la escala en 2: en vertical la columna, en horizontal la rejilla | pasa | pasa |
| N4 | Toque en contenedor en Contenido, Descarga y Carga; en celda vacía no hace nada | pasa | pasa |
| N5 | Arrastres de celdas y colisiones: T-105, T-106, T-122 y T-123 | verdes en el piso `2682` | pasan |
| N6 | Rueda, Ctrl + rueda, touchpad y botones: T-119 y T-120 | verdes en el piso `2682` | pasan |
| N7 | Teléfono 360 × 800, 412 × 915 y 360 × 640; y del teléfono a la oficina a media seña | `3.000` en las tres; la columna nace libre | igual |
| N8 | Pellizco desde un contenedor sin mover el primer dedo, 1366 × 690 | `3.000` | igual |
| N9 | Celda vacía con la escala en 2, 1366 × 690 | `3.000` | igual |
| N10 | Un dedo en el plano y otro en la silueta | no amplifica; la columna se mueve | igual |
| N11 | Tras un pellizco, un dedo nuevo desplaza la columna. Desde un contenedor: 1280 × 800 y 1366 × 690 | `60.0 dp` | `60.0 dp` |
| N11 | Lo mismo, desde una celda vacía | no llega: en la base ese pellizco no ocurre | `60.0 dp` |
| N12 | Suite completa sin omitidas, por encima de `2682`, y `analyze` en cero | — | `2722`, 0 omitidas, `No issues found!` |

N11 se partió en las dos variantes a propósito. La del contenedor es la no-regresión
de verdad, medible en la base. La de la celda vacía es la recuperación que pidió la
10.188 después de un pellizco, y solo existe con el arreglo.

### 16. Las pruebas

- **`test/t120_pellizco_test.dart`** (+40, −41). R1 y R9 cambian en su sitio (D3):
  nombre con «(corregido por T-151)», una sola expectativa, y los comentarios que
  describían el defecto cuentan ahora la corrección.
- **`test/t151_contactos_del_plano_test.dart`** (nuevo, 869 líneas, 39 pruebas): R2 a
  R8 y R10 (10), N1 a N11 (20) y las de guardia (9).
- **`test/t151_receptor_test.dart`** (nuevo, 28 líneas, 1 prueba): la unitaria del
  receptor. Va en su propio archivo para que la prueba de los contactos siga
  compilando contra `0f63467`, donde `ContactosDelPlano` no existe, y la corrida roja
  sea la base y nada más.

Cuarenta pruebas nuevas en total: `2682 + 40 = 2722`.

### 17. Validaciones y evidencia

Cada ventana de Flutter y Dart se anunció con `SEMÁFORO:`, y corrió un comando a la
vez. Los registros quedan fuera de Git, en `build/t151/`.

| Qué | Dónde | Resultado | Registro |
|---|---|---|---|
| `flutter analyze --no-pub`, el paquete entero | carpeta | `No issues found!` | `analyze-carpeta.txt` |
| `flutter test --no-pub`, una sola corrida | carpeta | `+2722: All tests passed!` en 3:39, 0 omitidas | `suite-carpeta.txt` |
| `flutter analyze --no-pub` | copia limpia | `No issues found!` | `analyze-limpia.txt` |
| `flutter test --no-pub`, una sola corrida | copia limpia | `+2722: All tests passed!` en 3:53, 0 omitidas | `suite-limpia.txt` |
| Vecinas: 57 archivos (`t105_*`, `t106_*`, `t114_*`, `t117_*`, `t119_*`, `t120_*`, `t122_*`, `t123_*`, `t131_*`, `t150_*`) | carpeta | `+1029: All tests passed!` en 2:05 | `vecinas.txt` |
| R1 a R10, N1 a N11 y guardias | copia de `0f63467` | `+34 -21` | `rojas-contra-base.txt` |

- **La copia limpia.** `git -c core.autocrlf=false archive 241845f` en
  `%TEMP%\t151-limpia`, más los siete archivos de la tarea que no son este informe:
  2220 archivos, los 2218 de la punta y las dos pruebas nuevas. Sin `build/`, con
  `.dart_tool/` creado por `flutter pub get --offline --enforce-lockfile`. Las dos
  copias se borraron al cerrar, y no quedó ninguna sonda en `test/`.
- 0 `// ignore:` y 0 `SnackBar(` en lo añadido.
- `build/t151/trabajo/` guarda las corridas intermedias del ajuste del instrumento. No
  son evidencia de cierre.

### 18. Archivos de la Fase 2

**Modificados (5):**

- `lib/features/vessel/presentation/providers/plano_providers.dart`
- `lib/features/vessel/presentation/widgets/plan_drag_confirmation.dart`
- `lib/features/vessel/presentation/widgets/bay_plan_view.dart`
- `test/t120_pellizco_test.dart`
- `DESIGN.md`

**Nuevos (3):**

- `test/t151_contactos_del_plano_test.dart`
- `test/t151_receptor_test.dart`
- Esta sección en `docs/T151-RESULTADOS.md`.

**No cambian:** `pubspec.yaml` ni `pubspec.lock`, `firestore.rules`, `lib/main.dart`,
`tool/`, `vessel_overview_page.dart`, `bs_celda.dart`, `SPRINT-4.md`, `AGENTS.md`,
`CLAUDE.md`. `build/t151/` queda fuera de Git.

### 19. Git de esta fase

Para que lo ejecute Carlos. Un `git add` por ruta; `build/t151/` no entra.

```powershell
git add -- docs/T151-RESULTADOS.md
git add -- DESIGN.md
git add -- lib/features/vessel/presentation/providers/plano_providers.dart
git add -- lib/features/vessel/presentation/widgets/plan_drag_confirmation.dart
git add -- lib/features/vessel/presentation/widgets/bay_plan_view.dart
git add -- test/t120_pellizco_test.dart
git add -- test/t151_contactos_del_plano_test.dart
git add -- test/t151_receptor_test.dart
git commit -m "Sprint 4: T-151 fase 2, arreglo de fondo del pellizco tactil en la oficina (O-120-8 y T120-E2-02)"
git push origin sprint-4
```

### 20. Observaciones para Yov (no se tocaron)

- **El mismo riesgo en la línea de arriba (leído, no medido).** En ese `dispose()`,
  `_pellizco?.terminar()` es de T-119 y toca un proveedor en las mismas condiciones: si
  el plano se desmonta con un pellizco del touchpad a medias, en depuración lanzaría la
  misma aserción. No está en el alcance de la 10.188.
- **`DESIGN.md` 16.1** dice que la tableta conserva el pellizco de dos dedos «que no
  cambia». Con T-151 el camino de la oficina sí cambió. Solo tenía permiso sobre 14.1
  y 16.2.
- **Un comentario impreciso, de antes.** Encima de `celdaSeleccionadaProvider`
  (`plano_providers.dart`, 158 a 160) dice que en pantallas angostas el detalle abre
  como hoja y ese proveedor no se usa. En la oficina el detalle abre el panel flotante,
  y el proveedor sí se usa.
- **Finales de línea.** `plano_providers.dart` tiene finales LF en la copia de trabajo,
  como otros 80 archivos de `lib/`. Git avisa «LF will be replaced by CRLF», pero al
  añadir normaliza y el diff son solo las 35 líneas.

**ALTO: Yov revisa y pasa a aceptación**

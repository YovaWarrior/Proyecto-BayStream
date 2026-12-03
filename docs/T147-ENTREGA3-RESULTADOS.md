# T-147 · Entrega 3 + hallazgo del Piloto 5 — Resultados

## Fase 1 · Diagnóstico y propuesta

### Paso 0 · Punto de partida y lecturas

- **Rama y punta verificadas:** `sprint-4` en `967b5d3` (`Sprint 4: decision 10.175, la correccion 2 de la entrega 2 de T-120 aceptada por GLM; piso 2586 y alcance de O-120-8`).
- **Piso de pruebas:** `2586` (sin ejecutar Flutter ni Dart en esta fase; sin modificar código ni reglas).
- **Versión objetivo:** `1.0.4+13` (`msix_version: 1.0.4.0`), compatible hacia atrás con clientes `1.0.3+12` ya publicados.
- **Archivos leídos:**
  - `AGENTS.md`, `CLAUDE.md`, `SPRINT-4.md` (sección 2 y decisiones `10.164`, `10.165`, `10.166`, `10.168`, `10.174`, `10.175`).
  - `docs/T130-firestore.rules.propuesta`.
  - `lib/features/vessel/presentation/providers/plan_attach_provider.dart`.
  - `lib/features/vessel/presentation/widgets/aviso_del_plan.dart`.
  - `lib/features/vessel/presentation/pages/vessel_overview_page.dart`.
  - `lib/features/vessel/presentation/pages/cloud_page.dart`.
  - `lib/features/vessel/presentation/providers/vessel_providers.dart`.
  - `lib/features/vessel/presentation/providers/voyage_ui_state.dart`.
  - `lib/features/vessel/presentation/widgets/bay_plan_view.dart`.
  - `lib/features/vessel/data/repositories/firestore_operation_sync.dart`.
  - `lib/features/vessel/data/repositories/sync_engine.dart`.
  - `lib/features/vessel/domain/services/operation_sources.dart`.
  - `lib/features/vessel/presentation/providers/discharge_provider.dart`.
  - `lib/features/vessel/presentation/widgets/avisos_del_viaje.dart`.
  - `tool/t147_web.py` y `test/t147e2b_otra_operacion_test.dart`.

---

### Punto 1 · Piloto 5: ampliación del perfil del buque al agregar un plan de carga

#### Diagnóstico (archivo y línea)

Cuando la operación se publica con un plano de llegada (ej. cubierta hasta nivel `88`, sintético `TSTU0000001`) y luego la oficina agrega un plan de carga que trae reservas en un nivel superior (ej. bahía `30`, nivel `90`):

1. **Oficina amplía localmente:** en `vessel_overview_page.dart:1084-1121`, `notifier.outsideProfilePositions` detecta las posiciones fuera del perfil y muestra «La carga excede el perfil guardado» → «Revisar ampliación». Al confirmar en `VesselGeometryPage`, `vessel_overview_page.dart:1224-1232` llama a `notifier.confirmGeometry(..., attachTo: attachTo, sync: attachSync)`.
2. **Solo se guarda el perfil en local:** `vessel_providers.dart:566` guarda el perfil ampliado (con nivel `90`) en el almacén local de la oficina, y luego `vessel_providers.dart:573` → `_publish` (`vessel_providers.dart:500`) llama a `OperationSources.save(..., attachTo: attachTo, sync: sync)`.
3. **La ampliación no viaja a Firestore:** `operation_sources.dart:352` llama a `sync.addSource(existing, source.withVoyage(declared))`. En `firestore_operation_sync.dart:423-489` y `_writeSource` (`firestore_operation_sync.dart:496-521`), el lote escribe únicamente los trozos en `sources/` y actualiza `FieldPath(['sources', kind.wire])`. No toca `profile`.
4. **Reglas de Firestore vigentes (`docs/T130-firestore.rules.propuesta:212-220`):** `validPlanAddition()` exige explícitamente `after.diff(before).affectedKeys().hasOnly(['sources'])`. Cualquier escritura que modifique `profile` al agregar un plan sería rechazada por producción sin una nueva propuesta de reglas en consola.
5. **Muelle recibe el plan sin ampliar el perfil:** `sync_engine.dart:435-482` (`_syncPlans`) baja el plan de carga y guarda `current.copyWith(sources: [...current.sources, source])`, manteniendo `current.profile` (hasta nivel `88`).
6. **Celdas ocultas en la rejilla:** en `bay_plan_view.dart:981`, `1109-1136` y `1304-1310`, la rejilla dibuja solo las filas/niveles de `bay.geometry` (del viaje abierto, hasta `88`). Las posiciones del nivel `90` proyectadas desde el plan de carga caen en `outsideGeometry` / `outsideReserved`, no se dibujan y disparan el aviso encima de la bahía `30`.
7. **Bucle al tocar «Abrir» en el muelle:** en `aviso_del_plan.dart:109-112`, «Abrir» llama a `openOperationSource(ref, abrir, llegada.kind)` (`cloud_page.dart:589-625`):
   - `cloud_page.dart:596-603` guarda `operation.profile` (nivel `88`) en el almacén local.
   - `cloud_page.dart:605-606` parsea el plan de carga (`vessel_providers.dart:356-391`); como `saved.geometry.coversAll(voyage.stowagePositions)` es `false`, abre en previo con `PreviewReason.fueraDelPerfil` («El perfil guardado no cubre esta carga: revisa la ampliación.», `voyage_ui_state.dart:94`) y devuelve `needsGeometry: true`.
   - `cloud_page.dart:614-622` intenta `notifier.confirmGeometry((profile ?? draft!).geometry, ...)` con el mismo `profile.geometry` (nivel `88`), que falla en `vessel_providers.dart:542-545` («La geometría deja posiciones del archivo fuera del plano...»), dejando al usuario atrapado en el previo.

#### Comparación de alternativas

| Criterio | **Opción A · Ampliación efectiva en vista/apertura (sin tocar reglas de Firestore)** | **Opción B · Enviar `profile` ampliado en Firestore al agregar el plan** |
| :--- | :--- | :--- |
| **Reglas de Firestore** | **No requiere cambios** en `docs/T130-firestore.rules.propuesta` ni publicación en consola. | **Requiere nueva propuesta de reglas** (`validPlanAddition()` tendría que aceptar `profile` y validar ampliación monotónica) y publicación previa en consola. |
| **Compatibilidad con `1.0.3`** | **Total:** los clientes `1.0.3` siguen leyendo `operations/{id}` sin cambios; los `1.0.4` amplían automáticamente la rejilla efectiva al proyectar o abrir cualquier plan adjunto (incluso operaciones ya publicadas desde `1.0.3`). | **Parcial:** un cliente `1.0.3` que ya se unió antes de agregar el plan NO escucha cambios de `profile` en `SyncEngine._onDocument` (`sync_engine.dart:290`), por lo que seguiría sin ver el nivel `90` hasta volver a unirse. |
| **Plano de llegada abierto en oficina y muelle** | Resuelve ambos casos de raíz: si el plan de carga adjunto trae posiciones fuera de `bay.geometry`, la geometría efectiva de la vista se amplía automáticamente (unión de `portRows`, `starboardRows`, `holdTiers`, `deckTiers`, sin inventar umbrales de peso). | Incluso enviando `profile`, si el plano de llegada abierto en la oficina o muelle conserva la geometría del viaje guardado, habría que actualizar igual la vista del viaje abierto. |
| **Bucle de «Abrir» en el muelle** | `openOperationSource` calcula la geometría efectiva que cubre las posiciones del plan (`union(profile.geometry, VesselGeometry.proposeFrom(positions))`) antes de llamar a `confirmGeometry`, abriendo el plan sin quedar atrapado en el previo. | Dependería de que la oficina haya publicado con `1.0.4` y de que el muelle haya descargado el nuevo `profile`. |
| **Riesgo de regresión** | Bajo: lógica pura de unión de geometría en `domain/` + consumo en `presentation/`. | Medio-alto: toca transporte Firestore, `SyncEngine`, reglas de seguridad y emulador. |

#### Propuesta técnica recomendada: **Opción A**

1. **Dominio (`lib/features/vessel/domain/entities/vessel_geometry.dart` o helper puro en `domain/services/`):**
   - Añadir un método puro `VesselGeometry expandToCover(Iterable<StowagePosition> positions)` que, si `coversAll(positions)` ya es `true`, devuelve `this`; si no, devuelve la unión monotónica de `portRows`, `starboardRows`, `holdTiers` y `deckTiers` con `VesselGeometry.proposeFrom(positions, parameters: this)` (preservando `stackWeightLimitKg`, anclas y demás parámetros declarados).
2. **Proyección en vista (`lib/features/vessel/presentation/widgets/bay_plan_view.dart`):**
   - Cuando se proyectan contenedores o reservas del plan de carga sobre una bahía (`loadingPlanProgress` / `projected`), calcular `effectiveGeometry = bay.geometry!.expandToCover(allBayPositions)` para dibujar todas las celdas (incluido el nivel `90` en bahía `30`) sin ocultarlas ni disparar el aviso de celdas fuera de la rejilla.
3. **Apertura de fuente publicada (`lib/features/vessel/presentation/pages/cloud_page.dart`):**
   - En `openOperationSource` (`cloud_page.dart:614-622`), si `result.needsGeometry`, calcular `final base = (profile ?? draft!).geometry;` y ampliar con `base.expandToCover(notifier.pendingVoyage!.stowagePositions)` antes de pasarla a `confirmGeometry(...)`. Así «Abrir» desde `AvisoDelPlan` o desde «Nube y cuenta» nunca queda atrapado en «El perfil guardado no cubre esta carga».
4. **Impacto en `data/` y Firestore:** **ninguno.** 100 % compatible con `1.0.3` y con las reglas de T-130 vigentes.

---

### Punto 2 · O-147-13 (y O-143-1): bloquear el registro cuando el equipo ya sabe que la operación está cerrada

#### Diagnóstico (archivo y línea)

Actualmente, las reglas de la nube rechazan movimientos posteriores al cierre (`d.createdAt <= op.closedAt`, `docs/T130-firestore.rules.propuesta:376`), pero la UI solo bloquea algunos flujos y deja abiertos los de campo:

- **Ya bloquean cuando `operation.closed == true`:**
  - `office_plan_controls.dart:72` (cancelar embarque / cambios de oficina).
  - `change_requests_page.dart:122, 168` (pedir/aprobar/rechazar cambios).
  - `plan_drag_confirmation.dart:700, 746` (arrastrar para re-estibar / cambiar posición).
- **NO bloquean cuando el equipo ya sabe del cierre (`operation.closed || (syncStatus?.closed ?? false)`):**
  - `discharge_controls.dart` (toque de descarga, re-estiba y «Deshacer»): llama a `appendMovement` (`discharge_provider.dart:82`) sin comprobar si la operación está cerrada.
  - `loading_controls.dart` (registrar carga llena, asignar vacío, corregir y «Deshacer»): llama a `appendMovement` sin comprobar cierre.
  - `hatch_operation_controls.dart` (quitar/reponer tapa de escotilla y «Deshacer»): llama a `appendMovement` sin comprobar cierre.
  - Además, `office_plan_controls.dart`, `change_requests_page.dart` y `plan_drag_confirmation.dart` solo revisan `operation.closed`, no `syncStatus?.closed ?? false` (cuando el cierre acaba de llegar por `SyncEngine` antes de re-emitir `activeOperationProvider`).

#### Propuesta técnica

1. **Helper único de estado cerrado en presentación (`lib/features/vessel/presentation/formatters/operation_text.dart`):**
   - Ya existe la comprobación `operation.closed || (status?.closed ?? false)` en `operation_text.dart:44`. Exponerla como función reutilizable (p. ej. `isOperationClosed(Operation? operation, SyncStatus? status)`) y un mensaje claro único:
     > *«La operación está cerrada y es solo de consulta: no se pueden registrar ni deshacer movimientos.»*
2. **Bloqueo limpio en todos los puntos de registro:**
   - En `discharge_controls.dart`, `loading_controls.dart` y `hatch_operation_controls.dart`: antes de abrir hojas de registro o llamar a `appendMovement` / `annulMovement`, comprobar `isOperationClosed(operation, syncStatus)`. Si está cerrada, no registrar nada y mostrar el aviso claro con `avisoDelViaje` (sin ocultar ni deshabilitar la consulta de detalle de celda).
   - En `office_plan_controls.dart`, `change_requests_page.dart` y `plan_drag_confirmation.dart`: alinear la guarda para usar también `isOperationClosed(operation, syncStatus)`.
   - En los botones de «Deshacer» que aparecen en hojas o controles de celda: deshabilitarlos u ocultarlos si `isOperationClosed` es `true`, y mantener la guarda en el callback por seguridad.
3. **Qué queda intacto:**
   - Consulta de detalle de contenedor/celda, pestaña Avance, Estadísticas, Lista/búsqueda y exportación del BAPLIE de salida siguen funcionando sin cambios.
   - Si el equipo está **sin red** y todavía **no sabe** que la oficina cerró la operación, sigue pudiendo registrar offline y al reconectar la nube aplicará la regla `d.createdAt <= op.closedAt` (T-79 / T-143) exactamente como hoy.
4. **Impacto en `domain/` y `data/`:** ninguno (solo `presentation/`).

---

### Punto 3 · O-147-12: aviso legible al abrir otro BAPLIE de una escala ya cerrada

#### Diagnóstico (archivo y línea)

- En `operation_sources.dart:376-382`, `OperationSources.closedMessage({bool added = false})` devuelve un texto único de **58 palabras** dirigido a la vez a oficina y muelle:
  > *«La operación de esta escala ya está cerrada y sus BAPLIE no cambian: este archivo no se guardó. Para trabajar la escala otra vez, pulsa «Empezar una operación nueva» en «Nube y cuenta» y confirma este archivo de nuevo. En el muelle no se empieza: únete a la que publique la oficina, en «Operaciones abiertas en la nube».»*
- Cuando `vessel_overview_page.dart:1234-1239` (o el flujo de publicación directa/confirmación) captura ese error, lo muestra en un `SnackBar` vía `avisoDelViaje(...)` (`avisos_del_viaje.dart:341-363`) con la duración por defecto de **4 segundos** (`const Duration(milliseconds: 4000)`).
- La prueba-guarda en `test/t114_candidata_correccion2_test.dart:587` y `test/t114_candidata_correccion3_test.dart:444` exige que no existan `SnackBar(` hechos a mano fuera de `avisoDelViaje` en `lib/`.

#### Propuesta técnica

1. **Diferenciar por rol y sustituir el `SnackBar` efímero por un diálogo claro (`AlertDialog`) para el rechazo por operación cerrada:**
   - Mantener `OperationSources.closedMessage` (o un `ValidationFailure` identificable, p. ej. `field: 'closed_operation'` o código específico, conservando el texto base para no romper tests de dominio de T-147 2b que verifiquen el rechazo en `OperationSources.save`).
   - En `vessel_overview_page.dart`, al recibir el rechazo por operación cerrada:
     - **En oficina (`operator?.role != OperatorRole.dock`):** mostrar un `AlertDialog` sin límite de tiempo:
       - Título: *«Operación ya cerrada»*
       - Cuerpo: *«La operación de esta escala ya está cerrada y sus BAPLIE no cambian: este archivo no se guardó. Para trabajar la escala otra vez, empieza una operación nueva en «Nube y cuenta» y ábrelo de nuevo.»*
       - Acciones: «Cerrar» y botón primario **«Ir a Nube y cuenta»** (que navega directo a la pantalla «Nube y cuenta», donde ya está «Operaciones cerradas en este dispositivo»).
     - **En muelle (`operator?.role == OperatorRole.dock`):** mostrar un `AlertDialog` corto y exacto para su rol:
       - Título: *«Operación ya cerrada»*
       - Cuerpo: *«La operación de esta escala ya está cerrada y este archivo no se guardó. En el muelle no se empieza otra: únete a la que publique la oficina en «Operaciones abiertas en la nube».»*
       - Acciones: «Cerrar» y **«Ir a Nube y cuenta»**.
2. **Regla general de duración para otros avisos largos (`avisoDelViaje` en `avisos_del_viaje.dart:341`):**
   - Como pidió Yov en `10.165` y `10.166`, si un `avisoDelViaje` recibe un texto largo (p. ej. `> 120` caracteres) y el llamador no especificó `duracion`, elevar su duración por omisión de `4 s` a `10 s` (igual que `avisoDelParametroConservado` en `avisos_del_viaje.dart:371`).
3. **Guarda de `SnackBar(` y compatibilidad con T-147 2b:**
   - No se crea ningún `SnackBar(` fuera de `avisoDelViaje`; los tests-guarda de `t114_candidata_correccion2_test.dart` y `t114_candidata_correccion3_test.dart` pasan intactos.
   - Los tests unitarios de `OperationSources.save` en `test/t147e2b_otra_operacion_test.dart` siguen pasando sin aflojar aserciones.

---

### Punto 4 · Los dos detalles menores de la decisión `10.165` y alcance de `O-147-11`

#### Diagnóstico (archivo y línea)

En `SPRINT-4.md:5065` (decisión `10.165`), Yov anotó exactamente dos detalles menores:

1. **`tool/t147_web.py:107-115` (`programa_cargado`):**
   - Si `respuesta.body()` lanza excepción en la **primera** respuesta de `main.dart.js` (la que realmente arrancó la app), el `except Exception: continue` pasa a la **segunda** respuesta (la que el *service worker* descarga por detrás para la siguiente carga), pudiendo dar un falso positivo de huella.
   - **Corrección:** inspeccionar solo la primera respuesta (`respuestas[0]`); si no se puede leer su cuerpo, no continuar con las siguientes: dejar `cargado = None` para que `es_el_que_se_sirve` sea `False` y la corrida falle como debe.
2. **`test/t147e2b_otra_operacion_test.dart:11-12`:**
   - El comentario de cabecera sigue diciendo *«Compila también contra `v1.0.2`, para que la roja sea por comportamiento...»*, pero desde la corrección de la `10.165` el archivo llama a `OperationSources.startNew`, que no existe en `v1.0.2`.
   - **Corrección:** actualizar esas 2 líneas de comentario para reflejar con exactitud que las rojas contra `v1.0.2` corresponden a `f71675c` (9 de 11) y que desde `528ea3b` cubre además `startNew` y `closedToRestart`.

#### Evaluación

- **¿Conviene incluir ambos detalles en esta misma entrega?** **Sí.** Son ~6 líneas en total, riesgo prácticamente nulo, no tocan producción (`lib/`) y dejan limpios el arnés Web y la documentación de pruebas antes de cerrar T-147.
- **Confirmación de `O-147-11` (selector de operaciones cerradas):** queda **fuera de alcance** de esta Entrega 3, salvo que Carlos decida sumarlo expresamente.

---

### Archivos a tocar y plan de pruebas (previsto sobre piso 2586)

#### Archivos previstos en `lib/`
1. `lib/features/vessel/domain/entities/vessel_geometry.dart` — método puro `expandToCover(Iterable<StowagePosition>)`.
2. `lib/features/vessel/presentation/widgets/bay_plan_view.dart` — geometría efectiva ampliada al proyectar el plan de carga adjunto.
3. `lib/features/vessel/presentation/pages/cloud_page.dart` — `openOperationSource` amplía la geometría si el plan adjunto excede `operation.profile`.
4. `lib/features/vessel/presentation/formatters/operation_text.dart` — helper `isOperationClosed` y texto único de operación cerrada solo consulta.
5. `lib/features/vessel/presentation/widgets/discharge_controls.dart` — bloqueo de registro/deshacer con operación cerrada.
6. `lib/features/vessel/presentation/widgets/loading_controls.dart` — bloqueo de registro/asignar vacío/deshacer con operación cerrada.
7. `lib/features/vessel/presentation/widgets/hatch_operation_controls.dart` — bloqueo de tapas/deshacer con operación cerrada.
8. `lib/features/vessel/presentation/widgets/office_plan_controls.dart` — alinear guarda con `isOperationClosed`.
9. `lib/features/vessel/presentation/pages/change_requests_page.dart` — alinear guarda con `isOperationClosed`.
10. `lib/features/vessel/presentation/widgets/plan_drag_confirmation.dart` — alinear guarda con `isOperationClosed`.
11. `lib/features/vessel/presentation/pages/vessel_overview_page.dart` — diálogo diferenciado por rol (oficina vs muelle) con botón «Ir a Nube y cuenta» para rechazo por escala cerrada.
12. `lib/features/vessel/presentation/widgets/avisos_del_viaje.dart` — duración automática de `10 s` para avisos largos sin `duracion` explícita.

#### Archivos previstos en `tool/` y `test/`
13. `tool/t147_web.py` — detalle 1 de `10.165` (`programa_cargado` no salta a la segunda respuesta).
14. `test/t147e2b_otra_operacion_test.dart` — detalle 2 de `10.165` (actualizar comentario de cabecera).
15. **Pruebas nuevas previstas** (en `test/t147e3_piloto5_y_cierre_test.dart`, ~18–22 pruebas sobre el piso `2586` → ~`2604–2608`):
    - **Piloto 5 (dominio + widget):** `VesselGeometry.expandToCover` con nivel `90` en bahía `30` (sintético `TSTU…`); proyección en `BayPlanView` dibuja nivel `90` sin aviso de fuera de rejilla; `openOperationSource` abre el plan adjunto sin caer en «El perfil guardado no cubre esta carga».
    - **O-147-13 (widget):** operación cerrada bloquea Descarga, Carga, Asignar vacío, Tapas, Deshacer y re-estiba con mensaje claro y 0 movimientos escritos; detalle de celda y exportación siguen activos.
    - **O-147-12 (widget):** rechazo por escala cerrada abre diálogo diferenciado en oficina (con «Ir a Nube y cuenta») y en muelle (sin mencionar «Empezar una operación nueva»); `avisoDelViaje` usa `10 s` en textos largos; prueba-guarda de `SnackBar(` en verde.

---

### Decisiones para Carlos

- **D1 · Piloto 5 (ampliación de perfil al agregar plan de carga):** ¿Aprobamos **Opción A** (ampliación automática de geometría efectiva en vista y al abrir fuente publicada, sin tocar reglas de Firestore y 100 % compatible con `1.0.3`)?
  - **Recomendación:** **Sí, Opción A.** Resuelve oficina y muelle de raíz sin despliegue de reglas ni riesgo de incompatibilidad con `1.0.3`.
- **D2 · O-147-13 (bloqueo de registro en operación cerrada):** ¿Confirmamos bloquear todos los registros y «Deshacer» cuando `operation.closed || status.closed`, mostrando aviso de solo consulta y manteniendo intactas consulta, búsqueda y exportación?
  - **Recomendación:** **Sí.** Evita el falso «Carga registrada» seguido de rechazo de la nube.
- **D3 · O-147-12 (aviso de escala cerrada):** ¿Aprobamos reemplazar el `SnackBar` de 4 s por un `AlertDialog` diferenciado por rol (oficina vs muelle) con botón directo a «Nube y cuenta», más la regla general de `10 s` para avisos largos en `avisoDelViaje`?
  - **Recomendación:** **Sí.** Elimina la prisa de lectura y evita mostrar instrucciones de oficina en el muelle.
- **D4 · Detalles menores de `10.165` y alcance de `O-147-11`:** ¿Incluimos los dos detalles menores de `10.165` (`tool/t147_web.py` y comentario en `test/t147e2b_otra_operacion_test.dart`) y dejamos `O-147-11` fuera de esta entrega?
  - **Recomendación:** **Sí.** Son 6 líneas sin riesgo y mantienen acotada la `1.0.4+13`.

**ALTO: Carlos decide**

---

## Fase 2 · Implementación y resultados

### Punto de partida
- **Rama y `<BASE>`:** `sprint-4` en `14334fb` (decisión `10.176`).
- **`pubspec.yaml` y `pubspec.lock`:** sin cambios (`version: 1.0.3+12`).
- **Reglas de Firestore:** sin cambios (siguen las vigentes de T-130).

### Qué cambió por decisión (D1–D4) y cumplimiento de guardias

1. **D1 · Piloto 5 (Opción A — ampliación efectiva sin tocar reglas de Firestore):**
   - `lib/features/vessel/domain/entities/vessel_geometry.dart`: nuevo método puro `VesselGeometry expandToCover(Iterable<IsoCoordinate> positions)`. Devuelve `this` si `coversAll(positions)` ya es `true`; si no, retorna la unión monotónica de `portRows`, `starboardRows`, `holdTiers`, `deckTiers` y `centerRowOnDeck`/`centerRowInHold` preservando `stackWeightLimitKg`, `deckTierFloor`, `firstHoldTier` y `firstDeckTier`.
   - `lib/features/vessel/presentation/widgets/bay_plan_view.dart`: cuando se proyecta el plan de carga adjunto (`loading != null`), `displayedVoyage` aplica `expandToCover(rawDisplayed.stowagePositions)` para dibujar niveles nuevos (ej. nivel `90` en bahía `30`) sin aviso de fuera de rejilla ni alterar el perfil guardado.
   - `lib/features/vessel/presentation/pages/cloud_page.dart`: en `openOperationSource`, si `result.needsGeometry` es `true`, amplía `baseGeometry` con `expandToCover(pendingPositions)` antes de `confirmGeometry`, eliminando el bucle de previo en el muelle.
   - **Guardia D1 verificada:** parámetros declarados intactos; el previo normal de oficina (`parseBaplieContent`) sigue detectando `PreviewReason.fueraDelPerfil` («El perfil guardado no cubre esta carga: revisa la ampliación.»).

2. **D2 · O-147-13 y O-143-1 (operación cerrada en modo solo consulta):**
   - `lib/features/vessel/presentation/formatters/operation_text.dart`: expone `isOperationClosed(Operation? operation, SyncStatus? status)` y `closedOperationReadOnlyMessage` (*«La operación está cerrada y es solo de consulta: no se pueden registrar ni deshacer movimientos.»*).
   - `lib/features/vessel/presentation/providers/discharge_provider.dart`: `appendMovement` (que respalda también `annulMovement` y los callbacks «Deshacer» de `SnackBar` ya visibles) verifica `repository.getOperation(draft.operationId)` y bloquea con `closedOperationReadOnlyMessage` si la operación ya está cerrada en la bitácora local.
   - Bloqueo alineado con `isOperationClosed(operation, syncStatus)` en los seis puntos: `discharge_controls.dart`, `loading_controls.dart`, `hatch_operation_controls.dart`, `office_plan_controls.dart`, `change_requests_page.dart` y `plan_drag_confirmation.dart`.
   - **Guardias D2 verificadas:** callback «Deshacer» en aviso visible blindado; consulta de detalle, Avance, Estadísticas, Lista/búsqueda y exportación del BAPLIE de salida intactos; flujo offline de T-143 preservado (operación abierta en local sigue anexando). **Ninguna prueba existente de T-143 tuvo que ser modificada.**

3. **D3 · O-147-12 (diálogo legible por rol + regla de 10 s para avisos largos):**
   - `lib/features/vessel/domain/services/operation_sources.dart`: nueva constante `closedOperationCode = 'closed_operation'` en los `ValidationFailure` de operación cerrada, conservando `OperationSources.closedMessage` intacto.
   - `lib/features/vessel/presentation/providers/vessel_providers.dart`: `LoadFileResult.closedOperation` y `VoyageNotifier.lastErrorWasClosedOperation` propagan el código estructurado sin comparar texto en español.
   - `lib/features/vessel/presentation/pages/vessel_overview_page.dart`: nuevo `mostrarDialogoOperacionCerrada` (`AlertDialog` sin límite de tiempo, diferenciado para oficina vs muelle y con botón «Ir a Nube y cuenta»).
   - `lib/features/vessel/presentation/widgets/avisos_del_viaje.dart`: `avisoDelViaje` aplica `10 s` por omisión cuando `duracion == null` y `texto.length > 120` (mantiene `4 s` en textos cortos y respeta `duracion` explícita).
   - **Guardia D3 verificada:** cero `SnackBar(` hechos a mano fuera de `avisoDelViaje`; `test/t114_candidata_correccion2_test.dart`, `test/t114_candidata_correccion3_test.dart` y `test/t147e2b_otra_operacion_test.dart` pasaron intactas (`46/46`).

4. **D4 · Detalles menores de la 10.165 y `DESIGN.md` 17.8:**
   - `tool/t147_web.py`: `programa_cargado` inspecciona únicamente `respuestas[0]` y deja `cargado = None` si no puede leer su cuerpo.
   - `test/t147e2b_otra_operacion_test.dart`: comentario de cabecera actualizado (`v1.0.2` / `f71675c` / `528ea3b`).
   - `DESIGN.md`: agregada subsección `17.8` sin tocar `17.7` ni `14.9`. `O-147-11` queda fuera de alcance.

### Pruebas nuevas, rojas contra `<BASE>` y suite completa
- **Pruebas nuevas (`test/t147e3_piloto5_y_cierre_test.dart`):** **15 pruebas** (todas sintéticas `TSTU…`) cubriendo D1 (6), D2 (6) y D3 (3). **15/15 en verde.**
- **Pruebas existentes ajustadas:** ninguna (solo el comentario de cabecera de D4 en `test/t147e2b_otra_operacion_test.dart`).
- **Pruebas rojas contra `<BASE>` (`14334fb`) en copia limpia:** las 2 pruebas de comportamiento que compilan directamente contra `14334fb` (`appendMovement` en cerrada y `avisoDelViaje` 10 s en texto `> 120`) fallaron por comportamiento (`+0 -2: Some tests failed.`). Las demás pruebas nuevas dependen de símbolos introducidos en esta entrega (`expandToCover`, `isOperationClosed`, `closedOperationCode`, `mostrarDialogoOperacionCerrada`).
- **Validaciones en la carpeta de trabajo:**
  - `flutter analyze --no-pub`: **No issues found!** (9.6 s, cero `// ignore:`).
  - `flutter test --no-pub`: **`+2601: All tests passed!`** (piso 2586 + 15 nuevas, 0 omitidas, 0 fallidas).
- **Validaciones en copia limpia (`/tmp/t147-e3-limpia`, desde `14334fb` + 19 archivos de la entrega + entrada T-124, `flutter pub get --offline --enforce-lockfile`):**
  - `flutter analyze --no-pub`: **No issues found!** (3.1 s).
  - `flutter test --no-pub`: **`+2601: All tests passed!`** (02:15, 0 omitidas, 0 fallidas). Carpeta temporal eliminada al finalizar.

### Verificación visual en pantalla (`build/t147/e3/capturas/`, fuera de Git)
Se generaron y revisaron 8 capturas sintéticas (`TSTU…`):
- `01_bahia30_nivel90.png` (`1366×690`, día): bahía 30 dibujando las 5 filas de cubierta (`90, 88, 86, 84, 82`) con la celda reservada del nivel 90 visible y cero aviso de fuera de rejilla encima.
- `02_cerrada_solo_consulta.png` (`360×800`, día): aviso de solo consulta flotante abajo sin recortes ni desbordes.
- `03_dialogo_oficina_360x800_dia.png`, `04_dialogo_oficina_360x800_noche.png`, `05_dialogo_muelle_360x800_dia.png`, `06_dialogo_muelle_360x800_noche.png`, `07_dialogo_oficina_1366x690_dia.png`, `08_dialogo_muelle_1366x690_noche.png`: diálogo «Operación ya cerrada» centrado, legible y sin recortes ni desbordes en ambos roles, tamaños y temas.

### Lista exacta de archivos modificados y nuevos (20 rutas)
1. `lib/features/vessel/domain/entities/vessel_geometry.dart`
2. `lib/features/vessel/domain/services/operation_sources.dart`
3. `lib/features/vessel/presentation/formatters/operation_text.dart`
4. `lib/features/vessel/presentation/providers/discharge_provider.dart`
5. `lib/features/vessel/presentation/providers/vessel_providers.dart`
6. `lib/features/vessel/presentation/pages/change_requests_page.dart`
7. `lib/features/vessel/presentation/pages/cloud_page.dart`
8. `lib/features/vessel/presentation/pages/vessel_overview_page.dart`
9. `lib/features/vessel/presentation/widgets/avisos_del_viaje.dart`
10. `lib/features/vessel/presentation/widgets/bay_plan_view.dart`
11. `lib/features/vessel/presentation/widgets/discharge_controls.dart`
12. `lib/features/vessel/presentation/widgets/hatch_operation_controls.dart`
13. `lib/features/vessel/presentation/widgets/loading_controls.dart`
14. `lib/features/vessel/presentation/widgets/office_plan_controls.dart`
15. `lib/features/vessel/presentation/widgets/plan_drag_confirmation.dart`
16. `tool/t147_web.py`
17. `test/t147e2b_otra_operacion_test.dart`
18. `test/t147e3_piloto5_y_cierre_test.dart` *(nuevo)*
19. `DESIGN.md`
20. `docs/T147-ENTREGA3-RESULTADOS.md`

### Bloque de Git para Carlos

```bash
git add -- lib/features/vessel/domain/entities/vessel_geometry.dart
git add -- lib/features/vessel/domain/services/operation_sources.dart
git add -- lib/features/vessel/presentation/formatters/operation_text.dart
git add -- lib/features/vessel/presentation/providers/discharge_provider.dart
git add -- lib/features/vessel/presentation/providers/vessel_providers.dart
git add -- lib/features/vessel/presentation/pages/change_requests_page.dart
git add -- lib/features/vessel/presentation/pages/cloud_page.dart
git add -- lib/features/vessel/presentation/pages/vessel_overview_page.dart
git add -- lib/features/vessel/presentation/widgets/avisos_del_viaje.dart
git add -- lib/features/vessel/presentation/widgets/bay_plan_view.dart
git add -- lib/features/vessel/presentation/widgets/discharge_controls.dart
git add -- lib/features/vessel/presentation/widgets/hatch_operation_controls.dart
git add -- lib/features/vessel/presentation/widgets/loading_controls.dart
git add -- lib/features/vessel/presentation/widgets/office_plan_controls.dart
git add -- lib/features/vessel/presentation/widgets/plan_drag_confirmation.dart
git add -- tool/t147_web.py
git add -- test/t147e2b_otra_operacion_test.dart
git add -- test/t147e3_piloto5_y_cierre_test.dart
git add -- DESIGN.md
git add -- docs/T147-ENTREGA3-RESULTADOS.md
git commit -m "Sprint 4: T-147 entrega 3, piloto 5, O-147-13, O-147-12 y detalles de 10.165"
git push
```

**ALTO: Yov revisa y pasa a aceptación**

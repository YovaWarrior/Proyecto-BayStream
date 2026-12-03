# Aceptación independiente GLM · T-147, Entrega 3 + hallazgo del Piloto 5

- **Fecha y ventana de trabajo:** 1 al 2 de diciembre de 2026 (`23:33:16` a `00:13:31 -0600`, hora local de los archivos).
- **Agente / modelo de consola:** `account:zai-individual-coding-plan/GLM-5.4` (en ZCode Desktop).
- **Carpeta y punta auditadas:** `C:\Proyectos\baystream-qa-r4`, HEAD separado en `acc7be6` (decisión `10.177`); entrega en `HEAD~1 = 1323cdc` sobre base `14334fb` (decisión `10.176`).
- **Herramientas:** Flutter `3.38.9` (channel stable, rev. `67323de285`), Dart `3.10.8`, Python 3 (`-I -X utf8`).
- **Evidencia (fuera de Git):** `build/t147/glm-e3/`.

---

## Dictamen

**PASA (con 4 observaciones P3; 0 hallazgos P1 y 0 hallazgos P2).**

La Entrega 3 de T-147 (`1323cdc`) cumple los cuatro pilares aprobados en la decisión `10.176` (**D1** Piloto 5, **D2** O-147-13 / O-143-1, **D3** O-147-12, **D4** detalles de `10.165` + `DESIGN.md` `17.8`) y todas sus guardias:

- Alcance exacto de 20 rutas, archivos congelados/restringidos intactos por SHA-256 y cero `// ignore:` nuevos.
- Copia limpia de `HEAD`: `flutter analyze --no-pub` en **cero incidencias** y suite completa en **`+2601: All tests passed!`** en una sola corrida sin omitidas ni fallidas.
- Pruebas rojas contra `14334fb` reproducidas por comportamiento sin errores de compilación (`+2 -3` en el subconjunto verbatim compilable de la entrega y `+0 -9` en la sonda independiente GLM → `+9: All tests passed!` contra `HEAD`).
- D1–D4 verificados con sondas independientes, prueba unitaria Python (5/5, incluyendo contraste rojo contra `14334fb`), vecinas de D3 intactas (`46/46`) y 8 capturas PNG inspeccionadas visualmente con tipografía real del producto (`IBM Plex Sans/Mono` + `BayStreamIconos`) sin recortes ni desbordes.
- Los cuatro hallazgos detectados (`T147-E3-01` a `T147-E3-04`) son casos borde **P3** de baja probabilidad que no comprometen la integridad de datos ni las reglas de producción y no impiden aprobar el pase a candidata `1.0.4+13`.

---

## Tabla resumen de verificaciones y evidencia

| Área | Resultado | Detalle verificado | Evidencia (`build/t147/glm-e3/`) | Hora real |
| :--- | :--- | :--- | :--- | :--- |
| **Paso 0 · Alcance y congelados** | **OK** | `1323cdc` vs `14334fb`: 20 rutas exactas; 6 archivos restringidos/congelados con SHA-256 (LF) idéntico; 0 `// ignore:` nuevos; `t124_entradas.dart` presente (`d4384834…`) | `paso0.txt`, `paso0-detalle.txt` | `23:33:19` – `23:33:59` |
| **Copia limpia HEAD · `analyze`** | **OK** | `git -c core.autocrlf=false archive HEAD` + T-124 + `flutter pub get --offline --enforce-lockfile`; `flutter analyze --no-pub`: **No issues found!** (39.3 s) | `analyze-limpia.txt` | `23:40:42` – `23:41:23` |
| **Copia limpia HEAD · Suite** | **OK** | `flutter test --no-pub -r expanded`: **`+2601: All tests passed!`** (02:21, 0 omitidas, 0 fallidas; piso 2586 + 15 nuevas) | `suite-limpia.txt` | `23:43:23` – `23:45:52` |
| **Rojas contra `14334fb` (verbatim E3)** | **OK** | Subconjunto compilable de `test/t147e3_piloto5_y_cierre_test.dart`: **`+2 -3`** (3 rojas por comportamiento en D1/D3; 2 guardias en verde) | `rojas/e3-compilables-contra-14334fb.txt`, `sondas/rojas_e3_compilables_test.dart` | `23:53:45` – `23:53:58` |
| **Rojas contra `14334fb` (sonda GLM)** | **OK** | 9 pruebas independientes (D1a/D1b, D2a/b/c/d, D3a/b/c): **`+0 -9`** en `14334fb` (0 errores de compilación) → **`+9: All tests passed!`** en `HEAD` | `rojas/sonda-independiente-contra-14334fb.txt`, `rojas/sonda-independiente-contra-head-verde.txt`, `sondas/sonda_rojas_14334fb_test.dart` | `23:55:10` – `23:55:20` |
| **D1–D3 · Sonda profunda GLM** | **OK con 3 notas P3** | 11/11 pruebas en verde en copia limpia `HEAD`; confirmó `centerRow null/false`, Carga/Orden/Contenido, preservación en `openOperationSource`, 6 puntos + Deshacer (subcaso A), solo consulta, offline T-143, navegación a `CloudPage`, frontera `120/121` y reprodujo bordes P3 (`T147-E3-01..03`) | `sondas/sonda-profunda-e3.txt`, `sondas/sonda_profunda_e3_test.dart` | `00:06:30` – `00:06:35` |
| **D3 · Vecinas intactas** | **OK** | `t114_candidata_correccion2_test`, `t114_candidata_correccion3_test`, `t147e2b_otra_operacion_test`: **`+46: All tests passed!`** | `sondas/vecinas-d3-intactas.txt` | `00:01:48` – `00:01:55` |
| **D3 · Revisión `tool/t147_conductor.dart`** | **OK** | Revisados los 6 escenarios (`preparar`, `medir`, `recorrido`, `recorrido2a`, `recorrido2b`, `repetida2b`): ninguno cierra operación ni esperaba `SnackBar` por escala cerrada | Inspección directa de `tool/t147_conductor.dart` | `23:35` – `23:47` |
| **D4 · Python `programa_cargado`** | **OK** | 5/5 aserciones en `%TEMP%` con `python -I -X utf8`: `HEAD` devuelve `cargado_sha256: None` / `es_el_que_se_sirve: False` si `respuestas[0].body()` falla; `14334fb` reproducido en rojo devolvía falso positivo `True` | `sondas/sonda-d4-python.txt`, `sondas/sonda_d4_web_py.py` | `00:01:14` – `00:01:15` |
| **D4 · Comentario y `DESIGN.md` 17.8** | **OK** | Cabecera actualizada en `test/t147e2b_otra_operacion_test.dart:11-13` y subsección `17.8` en `DESIGN.md:2801-2807` sin alterar `17.7` ni `14.9` | `paso0.txt` + lectura directa | `23:33` – `23:49` |
| **Evidencia visual (8 PNG)** | **OK** | 8 capturas con fuentes reales (`t117CargarFuentes`): bahía 30 nivel 90 (Carga y Orden, `1366×690`) y diálogo oficina/muelle (`360×800` y `1366×690`, día y noche), sin recortes ni desbordes | `capturas/01_…` a `capturas/08_…`, `capturas/capturas-e3-log.txt`, `sondas/capturas_e3_test.dart` | `00:10:59` – `00:11:04` |

---

## 1. Paso 0 y alcance

- **`git log --oneline -4`:**
  - `acc7be6` — `Sprint 4: decision 10.177, entrega 3 de T-147 revisada y pasa a aceptacion independiente de GLM` (toca únicamente `SPRINT-4.md`).
  - `1323cdc` — `Sprint 4: T-147 entrega 3, piloto 5, O-147-13, O-147-12 y detalles de 10.165` (`HEAD~1`).
  - `14334fb` — `Sprint 4: decision 10.176, propuesta de la entrega 3 de T-147 aprobada y arranca la fase 2 con GLM`.
  - `a5bb573` — `Sprint 4: T-147, entrega 3: propuesta del hallazgo del piloto 5, O-147-13, O-147-12 y detalles de 10.165`.
- **Rutas en `14334fb..HEAD~1`:** exactamente **20 archivos** (`1087 insertions(+), 40 deletions(-)`), coincidentes uno a uno con las 20 rutas declaradas en `docs/T147-ENTREGA3-RESULTADOS.md:242-261`.
- **Huellas SHA-256 (normalizadas a LF; los blobs de `14334fb` y `HEAD` son idénticos byte a byte y en disco solo cambia CRLF por `core.autocrlf` en Windows):**

| Archivo restringido / congelado | `git diff 14334fb..HEAD` | SHA-256 (LF, igual en `14334fb`, `HEAD` y disco) |
| :--- | :---: | :--- |
| `pubspec.yaml` | 0 líneas | `123ddc61ea11d4690ee71ee69df341f277e6f4ee18a98cd0b0770ff583d7565d` |
| `pubspec.lock` | 0 líneas | `f45cee7bb2a5edec9c427cd8008dee6a5717ffe52fc503999fac37342600010b` |
| `lib/main.dart` | 0 líneas | `c5189b1d8711837a05c68306d424c9fdbcc977ba3bbb6c823089ffe4ca5339d5` |
| `lib/latency_test_screen.dart` | 0 líneas | `599310db13a713e82fc0d6a411be2d7757cbc2b803d772c1caa16c471725cdff` |
| `lib/c3_reconciliation_screen.dart` | 0 líneas | `3af478364a8c5386e1f921e0142dc4f847594beca00b6743563cb09a8a4112a5` |
| `docs/T130-firestore.rules.propuesta` | 0 líneas | `8b9039496cccda9fbc1412cc1f8610b3183d58fb4ba779efb0c0c7d920eeff71` |

- **`// ignore:` en el repositorio:** 0 en `lib/` y 0 en `test/`; en `tool/` solo existen las dos directivas `// ignore_for_file:` preexistentes ya presentes en `14334fb` (`tool/prepare_block5_probe.ps1:118` y `tool/t98_firestore_bootstrap.dart:5`). **Cero `// ignore:` nuevos.**
- **Entrada de T-124 (O-143-3):** `build/t124/entradas/t124_entradas.dart` presente (`229 930` bytes, SHA-256 `d4384834fb9fc9cb18632b87180a7998cc3f91109edcbd33dbbf9787542d1162`), copiada íntegra a las copias limpias en `%TEMP%`.

---

## 2. Suite completa, `analyze` y pruebas rojas

### Copia limpia de `HEAD` (`acc7be6`)
Creada en `%TEMP%\t147-glm-e3-limpia` con `git -c core.autocrlf=false archive HEAD`, entrada de T-124 copiada y `flutter pub get --offline --enforce-lockfile` (`exit 0`, `23:39:47`–`23:39:52`):
- **`flutter analyze --no-pub`** (`23:40:42`–`23:41:23`): `No issues found! (ran in 39.3s)`, `EXIT_CODE: 0` (`build/t147/glm-e3/analyze-limpia.txt`).
- **`flutter test --no-pub -r expanded`** (`23:43:23`–`23:45:52`): **`02:21 +2601: All tests passed!`**, `EXIT_CODE: 0`, 0 omitidas y 0 fallidas verificadas con `grep` sobre el log completo (`build/t147/glm-e3/suite-limpia.txt`).

### Pruebas rojas contra `14334fb`
Copia limpia de `14334fb` en `%TEMP%\t147-glm-e3-base14334fb` (+ T-124 + `flutter pub get --offline --enforce-lockfile`):
1. **Subconjunto verbatim compilable de `test/t147e3_piloto5_y_cierre_test.dart`** (`rojas_e3_compilables_test.dart`, 5 pruebas que no invocan símbolos nuevos de `1323cdc`): **`+2 -3`** (`23:53:45`–`23:53:58`, `rojas/e3-compilables-contra-14334fb.txt`).
   - Fallaron en rojo por comportamiento las **3** pruebas de comportamiento nuevo: `BayPlanView` nivel 90 (`Found 0 widgets with text "90"`), `openOperationSource` nivel 90 (devolvió `'La geometría deja posiciones del archivo fuera del plano...'`) y `avisoDelViaje` texto > 120 (`Actual: Duration(4s)` en vez de `10s`).
   - Pasaron las **2** de guardia/preservación (`fueraDelPerfil` en previo normal y flujo offline T-143).
   - *(Nota factual de auditoría: `docs/T147-ENTREGA3-RESULTADOS.md:227` había reportado solo 2 pruebas compilables en rojo; en realidad las 2 pruebas de widgets D1 también compilan directamente contra `14334fb` y fallan en rojo por comportamiento.)*
2. **Sonda independiente GLM sobre los 3 frentes** (`sonda_rojas_14334fb_test.dart`, 9 pruebas):
   - Contra `14334fb` (`23:55:10`–`23:55:16`): **`+0 -9`** (9 de 9 fallan por comportamiento, 0 errores de compilación: `D1a` `BayPlanView` nivel 90, `D1b` `openOperationSource` nivel 90, `D2a` `appendMovement`, `D2b` `onDischargeTap`/`chooseLoadingRow`, `D2c` `ChangeRequestsPage` con `SyncStatus.closed`, `D2d` `HatchOperationPage` con `SyncStatus.closed`, `D3a` `ValidationFailure.code == null`, `D3b` `avisoDelViaje` 4 s, `D3c` `VesselOverviewPage` sin `AlertDialog`).
   - Contraste contra `HEAD` (`23:55:16`–`23:55:20`): **`+9: All tests passed!`** (`rojas/sonda-independiente-contra-head-verde.txt`).

---

## 3. Auditoría profunda por frente (D1–D4)

### D1 · Piloto 5 (`expandToCover`, `BayPlanView`, `openOperationSource`)
- **`centerRowOnDeck` y `centerRowInHold` (`null` vs `false`) con fila `00`** (`lib/features/vessel/domain/entities/vessel_geometry.dart:136-180`, sonda `D1-1`):
  - Con `centerRowOnDeck == null` y posición `0300088` (nivel ya presente): `covers` devuelve `true` (`null != false`) y `expandToCover` devuelve `this` manteniendo `null`.
  - Con `centerRowOnDeck == null` y posición `0300090` (nivel nuevo `90`): `covers` devuelve `false` por nivel `90`; `expandToCover` añade `90` a `deckTiers`, mantiene `centerRowOnDeck == null` (sin promover «sin declarar» a «declarado») y `expanded.covers(0300090)` / `coversAll` pasan a `true` sin fallo.
  - Con `centerRowOnDeck == false` y `0300088`/`0300090`: `expandToCover` cambia `centerRowOnDeck` a `true` (conservando `centerRowInHold == false`), añade `90` y `coversAll` pasa a `true`.
  - Mismo resultado verificado en bodega para `centerRowInHold == null` vs `false` con `0300002` y `0300006`.
- **`BayPlanView` con llegada hasta `88` y plan de carga adjunto con reserva en nivel `90` (bahía `30`, sintético `TSTU…`)** (`lib/features/vessel/presentation/widgets/bay_plan_view.dart:101-114`, sonda `D1-2`):
  - **Modo Carga (`BayPlanMode.loading`):** `porCarga == true`, proyecta el plan de carga adjunto, amplía la rejilla efectiva y dibuja el nivel `90` con `0` avisos `outside-reserved-geometry-notice` y `0` `outside-geometry-notice`.
  - **Modo Orden (`BayPlanMode.order`):** `porCarga == true`, también proyecta el plan adjunto y dibuja el nivel `90` sin avisos de fuera de rejilla.
  - **Modo Contenido (`BayPlanMode.content`):** `porCarga == false` (`loading == null`), muestra el viaje abierto (`arrival`, hasta nivel `88`) sin proyectar el plan adjunto y sin mutar `arrival.geometry` (`90` no aparece y hay `0` avisos). Es el comportamiento esperado del modo Contenido; cuando el usuario abre el plan de carga adjunto mediante `openOperationSource`, el viaje abierto ya trae la geometría ampliada y Contenido también dibuja el nivel `90`.
- **`openOperationSource` y guardia del previo normal de oficina** (`lib/features/vessel/presentation/pages/cloud_page.dart:589-629`, sonda `D1-3`):
  - Antes de `openOperationSource`, `parseBaplieContent` sobre el plan con nivel `90` frente al perfil guardado hasta `88` (`declaredByUser`) entra en previo con `PreviewReason.fueraDelPerfil` y texto «El perfil guardado no cubre esta carga: revisa la ampliación.».
  - `openOperationSource` abre el plan adjunto con nivel `90` sin error y sin quedar atrapado en previo (`isPreview == false`, `deckTiers` contiene `90`), conservando `stackWeightLimitKg` (`72500`), `reeferSlots` (`{'0300182'}`), `reeferSlotsOrigin` (`declaredByUser`) y `hatchCovers` (`bahía 30` con dos tapas de grúa `{4,2,0}` y `{1,3}`).

### D2 · O-147-13 / O-143-1 (operación cerrada solo consulta)
- **Bloqueo en los 6 puntos con `SyncStatus.closed == true` y `activeOperation.closed == false`** (sonda `D2-1`):
  1. `discharge_controls.dart` (`onDischargeTap` + `DischargeDetailSection`): bloquea con `closedOperationReadOnlyMessage`, `0` movimientos escritos y oculta «Deshacer».
  2. `loading_controls.dart` (`chooseLoadingRow(empties: true)`, `chooseLoadingRow(slot: ...)`, `openLoadingRow`, `showLoadingDetails`): bloquea con `closedOperationReadOnlyMessage`, `0` movimientos escritos.
  3. `hatch_operation_controls.dart` (`HatchOperationPage`): muestra `closedOperationReadOnlyMessage` y deshabilita `hatch-remove-*` / `hatch-replace-*` / «Deshacer». *(Ver observación menor `T147-E3-04` sobre «Deshacer conflicto».)*
  4. `office_plan_controls.dart` (`OfficePlanActions`): oculta `office-move` y `office-cancel` para oficina.
  5. `change_requests_page.dart` (`ChangeRequestsPage`): muestra «Operación cerrada.» y oculta `new-change-request`.
  6. `plan_drag_confirmation.dart` (`PlanDragCell`): desactiva la fuente de arrastre `plan-drag-*`.
- **«Deshacer» en un `SnackBar` ya visible** (sonda `D2-2`):
  - **Subcaso A (flujo real de `SyncEngine._markClosed`, `sync_engine.dart:314-338`):** el motor persiste `closedAt` en la bitácora local antes de emitir `SyncStatus.closed = true`, mientras `activeOperationProvider` sigue stale (`closed == false`). Al tocar «Deshacer» en el `SnackBar` ya visible, `annulMovement` → `appendMovement` bloquea con `closedOperationReadOnlyMessage` y **no escribe anulación** (queda en 1 movimiento).
  - **Subcaso B (borde cuando `SyncStatus.closed == true` pero `repository.getOperation` aún tiene `closed == false`):** la sonda reprodujo que sí se escribe una anulación (ver hallazgo P3 `T147-E3-01`).
- **Funciones de solo consulta intactas en operación cerrada** (sonda `D2-3`): `DischargeDetailSection` (sin «Deshacer»), `OperationProgressPage` (Avance), `VoyageStatsView` (Estadísticas), `ContainersListView` (Lista/búsqueda) y `DepartureBapliePage` (exportación del BAPLIE de salida) operan sin errores.
- **Flujo offline de T-143** (sonda `D2-4`): con operación abierta en local y `SyncStatus(SyncState.offline, closed: false)`, `onDischargeTap` anexa el movimiento normalmente (`SendState.pending`, sin bloqueo).

### D3 · O-147-12 (diálogo por rol, regla 10 s y conductor)
- **`mostrarDialogoOperacionCerrada` en `VesselOverviewPage` real** (sonda `D3-1`):
  - **Oficina:** título «Operación ya cerrada», cuerpo exacto «La operación de esta escala ya está cerrada y sus BAPLIE no cambian: este archivo no se guardó. Para trabajar la escala otra vez, empieza una operación nueva en «Nube y cuenta» y ábrelo de nuevo.» (sin frases de muelle). Al pulsar «Ir a Nube y cuenta» navega a `CloudPage`.
  - **Muelle:** título «Operación ya cerrada», cuerpo exacto «La operación de esta escala ya está cerrada y este archivo no se guardó. En el muelle no se empieza otra: únete a la que publique la oficina en «Operaciones abiertas en la nube».» (sin mencionar «empieza una operación nueva»). Al pulsar «Ir a Nube y cuenta» navega a `CloudPage`.
- **Regla de `10 s` en `avisoDelViaje`** (`lib/features/vessel/presentation/widgets/avisos_del_viaje.dart:350-355`, sonda `D3-2`):
  - `texto.length == 120` → `Duration(milliseconds: 4000)`.
  - `texto.length == 121` → `Duration(seconds: 10)`.
  - `duracion` explícita (`7 s` con 200 caracteres) → respetada (`7 s`).
  - Vecinas intactas: `test/t114_candidata_correccion2_test.dart`, `test/t114_candidata_correccion3_test.dart` y `test/t147e2b_otra_operacion_test.dart` pasan **`46/46`** (`sondas/vecinas-d3-intactas.txt`), incluyendo la guarda de cero `SnackBar(` fuera de `avisoDelViaje`.
- **Compatibilidad de `tool/t147_conductor.dart`:** se revisaron los seis escenarios (`preparar`, `medir`, `recorrido`, `recorrido2a`, `recorrido2b`, `repetida2b`). Ninguno cierra una operación ni intenta cargar un segundo BAPLIE sobre una escala cerrada; `_sinAvisos()` solo limpia `SnackBar` informativos tras cargas o importaciones exitosas. **Ningún escenario del conductor esperaba un `SnackBar` donde ahora aparece el `AlertDialog`.**
- **Bordes reproducidos en D3:** ver hallazgos P3 `T147-E3-02` (estado pegajoso de `_lastErrorWasClosedOperation` tras retorno temprano) y `T147-E3-03` (`resolveIdentity` con homónimos sobre escala cerrada).

### D4 · Detalles de la decisión `10.165` y `DESIGN.md` 17.8
- **`programa_cargado` en `tool/t147_web.py:97-126`:** prueba unitaria en Python ejecutada en `%TEMP%` con `python -I -X utf8` (`sondas/sonda-d4-python.txt`, `5/5` en verde):
  - Cuando `respuestas[0].body()` lanza `RuntimeError` y `respuestas[1]` tiene el SHA servido: en `HEAD` devuelve `cargado_sha256: None`, `es_el_que_se_sirve: False`, `respuestas_de_main_dart_js: 2`, `url: None`, `desde_el_service_worker: None`. En `14334fb` el mismo caso devolvía falso positivo `es_el_que_se_sirve: True`.
  - Casos adicionales verificados en `HEAD`: primera OK (`True`), primera SW viejo + segunda nueva (`False` con SHA viejo), lista vacía (`None` / `False`).
- **`test/t147e2b_otra_operacion_test.dart:11-13`:** comentario de cabecera actualizado con precisión (`f71675c` 9 de 11 contra `v1.0.2`, y `528ea3b` cubriendo `startNew` y `closedToRestart`).
- **`DESIGN.md:2801-2807`:** subsección `17.8` agregada con las cuatro decisiones; `17.7` y `14.9` intactas. `O-147-11` permanece fuera de alcance.

---

## 4. Evidencia visual revisada (`build/t147/glm-e3/capturas/`)

*(Nota metodológica: la primera generación a las `00:02` usó la fuente de prueba Ahem; se corrigió cargando las fuentes del producto con `t117CargarFuentes()` y se regeneraron e inspeccionaron visualmente los 8 PNG finales a las `00:11`.)*

1. `01_bahia30_nivel90_carga_1366x690_dia.png` (`1366×690`, día): Bahía 30 en modo **Carga** dibujando las 5 filas de cubierta (`90, 88, 86, 84, 82`) y bodega (`04, 02`), celda reservada en fila `01` nivel `90` («— Sube») visible, sin aviso de fuera de rejilla ni recortes.
2. `02_bahia30_nivel90_orden_1366x690_dia.png` (`1366×690`, día): Bahía 30 en modo **Orden** con los mismos 5 niveles de cubierta y reserva del nivel `90` visible, sin aviso de fuera de rejilla.
3. `03_dialogo_oficina_360x800_dia.png` y `04_dialogo_oficina_360x800_noche.png` (`360×800`, día y noche): diálogo «Operación ya cerrada» en oficina con texto completo legible, contraste correcto y botones «Cerrar» / «Ir a Nube y cuenta» sin recortes ni desbordes.
4. `05_dialogo_muelle_360x800_dia.png` y `06_dialogo_muelle_360x800_noche.png` (`360×800`, día y noche): diálogo en muelle con texto corto específico de su rol (sin instrucciones de oficina), sin recortes ni desbordes.
5. `07_dialogo_oficina_1366x690_dia.png` y `08_dialogo_muelle_1366x690_noche.png` (`1366×690`, día y noche): diálogo centrado y legible sin recortes. *(Nota cosmética menor sin hallazgo: al no acotar `maxWidth` en el contenido del `AlertDialog`, en `1366 dp` se ensancha a casi todo el viewport en 1–2 líneas.)*

---

## 5. Hallazgos clasificados (P1 / P2 / P3)

- **P1 (bloqueantes):** ninguno (`0`).
- **P2 (funcionales relevantes):** ninguno (`0`).
- **P3 (observaciones de borde / endurecimiento menor):** `4`.

| ID | Severidad | Frente | Ubicación | Descripción y evidencia |
| :--- | :---: | :---: | :--- | :--- |
| **T147-E3-01** | **P3** | D2 | `lib/features/vessel/presentation/widgets/discharge_controls.dart:180`, `loading_controls.dart:496,561`, `hatch_operation_controls.dart:80`, `discharge_provider.dart:90-99` | Los callbacks «Deshacer» de `SnackBar` ya visibles y `_LoadingEntry.save()` dependen únicamente de `appendMovement` (que consulta `repository.getOperation`) y no comprueban `syncStatus.closed`. En el flujo normal de `SyncEngine._markClosed` (`sync_engine.dart:314-338`) el cierre se persiste antes de emitir `SyncStatus.closed = true`, por lo que `D2-2` Subcaso A bloquea (`movimientos = 1`). Sin embargo, si `SyncStatus.closed == true` se emite mientras `saveOperation` aún no terminó o devolvió `Left` (caso de fallo de disco de T-143 c2), «Deshacer» sí escribe la anulación local (`D2-2` Subcaso B: `movimientos = 2`), que luego Firestore rechazaría por `d.createdAt <= op.closedAt`. |
| **T147-E3-02** | **P3** | D3 | `lib/features/vessel/presentation/providers/vessel_providers.dart:540-581`, `vessel_overview_page.dart:1251` | `_lastErrorWasClosedOperation` solo se reinicia a `false` en `vessel_providers.dart:581`, después de las validaciones tempranas de `confirmGeometry`. Reproducido en `D3-3`: si tras un rechazo por operación cerrada se vuelve a invocar `confirmGeometry` y ocurre un retorno temprano (p. ej. geometría que no cubre la carga o `hatchCoverError`), `lastErrorWasClosedOperation` queda pegajoso en `true` y `VesselOverviewPage` abriría el diálogo de operación cerrada en vez de mostrar el error de validación. Corrección de 1 línea: reiniciar al inicio de `confirmGeometry`. |
| **T147-E3-03** | **P3** | D3 | `lib/features/vessel/presentation/providers/vessel_providers.dart:356-361`, `vessel_overview_page.dart:1000-1011` | En desambiguación de buques homónimos (`resolveIdentity`), si el perfil elegido dispara publicación directa sobre una escala ya cerrada, el `catch` de `resolveIdentity` devuelve `LoadFileResult.error(...)` con `closedOperation: false` y `VesselOverviewPage` muestra un `SnackBar` (de `10 s` por la nueva regla > 120 caracteres) en lugar de `mostrarDialogoOperacionCerrada`. Reproducido en `D3-4`. |
| **T147-E3-04** | **P3** | D2 | `lib/features/vessel/presentation/widgets/hatch_operation_controls.dart:224` | En `HatchOperationPage`, el botón «Deshacer conflicto» comprueba solo `_busy ? null : ...` en lugar de `_busy || closed ? null : ...` (a diferencia de «Deshacer» en línea `186`). Si una operación cerrada tiene un conflicto de tapa `T:`, el botón permite abrir el diálogo de motivo antes de que `_register` (línea `56`) bloquee la escritura y muestre `closedOperationReadOnlyMessage`. No escribe movimientos. |

---

## 6. Lo que no se probó

- No se ejecutó el emulador de Firebase ni Firebase de producción (no se modificaron `firestore.rules`, `docs/T130-firestore.rules.propuesta` ni `data/`).
- No se compilaron ni ejecutaron los bancos reales de cliente Windows, Web (Chrome) ni Android/Honor ni la MSIX instalada; la verificación visual se realizó mediante pruebas de widgets con las fuentes reales del producto (`t117CargarFuentes`) y capturas `RenderRepaintBoundary`.
- No se usó ningún archivo real del corpus (`CORPUS_A01`–`A09`, `LISTADO_A08`/`A09`) ni `baystream-privado` ni `%LOCALAPPDATA%\BayStream`; todas las pruebas y capturas usaron únicamente datos sintéticos (`TSTU…`).
- No se verificó en cliente vivo el caso de `O-147-11` (explícitamente fuera de alcance en `10.176`).

---

## 7. Inventario de evidencia y limpieza

- **Árbol de trabajo:** `git diff --stat HEAD` vacío; ningún archivo de `lib/`, `test/` ni `tool/` modificado; carpetas temporales `%TEMP%\t147-glm-e3-*` eliminadas al cierre.
- **Archivos generados en `build/t147/glm-e3/` (24 archivos, fuera de Git):**
  - `paso0.txt` (`2026-12-01 23:33:19`), `paso0-detalle.txt` (`23:33:59`)
  - `analyze-limpia.txt` (`23:41:23`), `suite-limpia.txt` (`23:45:52`)
  - `rojas/e3-compilables-contra-14334fb.txt` (`23:53:58`)
  - `rojas/sonda-independiente-contra-14334fb.txt` (`23:55:16`)
  - `rojas/sonda-independiente-contra-head-verde.txt` (`23:55:20`)
  - `sondas/rojas_e3_compilables_test.dart` (`23:51:46`), `sondas/sonda_rojas_14334fb_test.dart` (`23:55:10`)
  - `sondas/sonda_d4_web_py.py` (`2026-12-02 00:00:57`), `sondas/sonda-d4-python.txt` (`00:01:15`)
  - `sondas/vecinas-d3-intactas.txt` (`00:01:55`)
  - `sondas/sonda_profunda_e3_test.dart` (`00:06:30`), `sondas/sonda-profunda-e3.txt` (`00:06:35`)
  - `sondas/capturas_e3_test.dart` (`00:09:57`), `capturas/capturas-e3-log.txt` (`00:11:04`)
  - `capturas/01_bahia30_nivel90_carga_1366x690_dia.png` a `08_dialogo_muelle_1366x690_noche.png` (`00:11:03`)

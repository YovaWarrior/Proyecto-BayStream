# Aceptación independiente · Bloque 2 · Entrega 1 (Reglas unificadas T-149 + T-115 colores de puerto)

- **Dictamen:** **PASA**
- **Agente de aceptación:** independiente (modelo en consola: `account:zai-individual-coding-plan/GLM-5.3-Flash`)
- **Carpeta de trabajo:** `C:\Proyectos\baystream-qa-r4` (HEAD separado en `31fd334`, decisión `10.182` de `SPRINT-4.md`)
- **Commit de la Entrega 1 auditado:** `723a4de` (`HEAD~1`) frente a la base `8c483d2` (decisión `10.181`)
- **Ventana de ejecución real:** `2026-12-02 20:28:39 -0600` → `2026-12-02 21:08:00 -0600`
- **Evidencia local (fuera de Git):** `build/t115/glm-e1/`

---

## 1. Resumen ejecutivo

La **Entrega 1 del Bloque 2** (`723a4de`, reglas unificadas T-149 + colores de puerto T-115) **PASA** la aceptación independiente sin hallazgos bloqueantes (`0 P1`, `0 P2`; `3 P3` observaciones menores no bloqueantes).

Se verificó de forma independiente y reproducible:
1. **Alcance y archivos protegidos:** exactamente 20 rutas tocadas (9 nuevas, 11 modificadas) entre `8c483d2` y `723a4de`; SHA-256 intacto en todos los archivos protegidos y congelados; SHA-256 normalizado (LF) exacto de `docs/T149-firestore.rules.propuesta` (`4BBCBD282F43D4AA92F6156CE019CC17967E3C5E75A7CC471B7933EB93FD44A3`); `0` líneas cambiadas en `operations/**` y catch-all respecto a `T-130`; `0` `// ignore:` nuevos y `0` `SnackBar(` hechos a mano (`port_colors_section.dart:95` solo invoca `showSnackBar(avisoDelViaje(...))`).
2. **Reglas de Firestore en emulador local (`demo-t149`, puerto `8286`):** **234/234** en las 6 baterías oficiales (`t80` 69, `t113` 25, `t127` 31, `t130` 38, `t141` 18, `t149` 53) con `0` bytes en `emulador-error.log`; prueba roja contra `docs/T130-firestore.rules.propuesta` confirmada (**39/53**, rechazando en HTTP 403 exactamente los 14 casos positivos nuevos); y **54/54** en sonda independiente de bordes de seguridad adicionales sin encontrar ningún hueco explotable.
3. **Calidad y suite completa en copia limpia (`%TEMP%`):** `flutter pub get --offline --enforce-lockfile`, `flutter analyze --no-pub` → **«No issues found!»**, y `flutter test --no-pub` en una sola corrida → **`+2617: All tests passed!`** (`0` fallidas, `0` omitidas), con las 3 pruebas intactas de T-114 (`test/t114_tema_cache_test.dart`, `test/t114_candidata_correccion2_test.dart` y `test/t114_candidata_correccion3_test.dart`) verificadas en verde (`+32: All tests passed!`).
4. **Prueba roja contra `8c483d2` y sondas profundas de T-115 en `HEAD`:** confirmada la ausencia de asignaciones en `8c483d2` (`MXVER` → FNV-1a ranura `21`, error de compilación al pasar `asignacionesDePuertos` a `bayStreamTemaClaro`/`Oscuro`) y verde en `HEAD`; **21/21** en la sonda profunda independiente (repositorio con Hive real, propagación viva al tema en claro y oscuro con `identical` y sin `AnimatedTheme`, validación estricta y paridad de los 15 puertos fijos, UI de oficina/muelle/sin cuenta y 12 combinaciones de `meetsGuideline`).
5. **Revisión visual independiente:** **7/7** capturas PNG sintéticas generadas con las fuentes IBM Plex reales y revisadas visualmente, con **0 recortes, 0 textos solapados y 0 desbordes** (incluyendo `360×800` a escala de letra `2.0`).

---

## 2. Tabla consolidada de verificaciones y evidencia

| # | Verificación | Resultado | Evidencia (`build/t115/glm-e1/`) |
|---|---|---|---|
| 1 | Paso 0: `git log -4`, `git show --stat HEAD~1` (20 rutas: 9 A, 11 M), SHA-256 protegidos, paridad `operations/**` + catch-all (`0` líneas distintas), `// ignore:` (`0`), `SnackBar(` (`0` manuales, `port_colors_section.dart:95` usa `avisoDelViaje`) | **PASA** | `paso0.txt` |
| 2 | SHA-256 normalizado (LF) de `docs/T149-firestore.rules.propuesta` (`29 406` B LF; `30 019` B CRLF en disco) = `4BBCBD282F43D4AA92F6156CE019CC17967E3C5E75A7CC471B7933EB93FD44A3` | **PASA** | `paso0.txt`, `reglas/t149-reglas-huella.json` |
| 3 | Emulador local (`demo-t149`, puerto `8286`): 6 baterías oficiales (`tool/t149_baterias.ps1`) — `t80` 69/69, `t113` 25/25, `t127` 31/31, `t130` 38/38, `t141` 18/18, `t149` 53/53 (`emulador-error.log`: 0 B) | **PASA (234/234)** | `reglas/baterias-consola.log`, `reglas/baterias-resumen.json`, `reglas/reglas-*.log`, `reglas/emulador-error.log` |
| 4 | Prueba roja de `tool/t149_reglas.mjs` contra `docs/T130-firestore.rules.propuesta` | **PASA (rojo 39/53, 14 positivos en 403)** | `reglas/reglas-t149-rojo-contra-t130.log` |
| 5 | Sonda independiente de bordes de seguridad en emulador (`dock+admin`, admin inactivo `list`/`get`, UIDs inválidos, consistencia en `update`, `updateMask` parcial en legacy/self/`port_colors`, batch auto-degradación, tipos inválidos, **los 15 puertos fijos completos**, duplicados no adyacentes, `XXOPT`, `*****`, subcolecciones) | **PASA (54/54)** | `reglas/sonda_bordes_reglas.mjs`, `reglas/sonda-bordes-reglas.log`, `reglas/sonda-emulador-error.log` (0 B) |
| 6 | Copia limpia de `HEAD` en `%TEMP%` (`git archive HEAD` + `build/t124/entradas/t124_entradas.dart`): `flutter pub get --offline --enforce-lockfile` + `flutter analyze --no-pub` | **PASA (`No issues found!`)** | `analyze-limpia.txt` |
| 7 | Copia limpia de `HEAD` en `%TEMP%`: `flutter test --no-pub -r expanded` (una sola corrida, 02:05) | **PASA (`+2617: All tests passed!`, 0 fallidas, 0 omitidas)** | `suite-limpia.txt` |
| 8 | Verificación explícita de los 3 archivos intactos de T-114 (`t114_tema_cache_test.dart`, `t114_candidata_correccion2_test.dart`, `t114_candidata_correccion3_test.dart`) | **PASA (`+32: All tests passed!`, SHA-256 idéntico a `8c483d2`)** | `paso0.txt`, `sondas/verificacion-t114-intactos.log` |
| 9 | Prueba roja en copia limpia de `8c483d2` (`%TEMP%`) vs verde en `HEAD`: `MXVER` cae en FNV-1a (`21`) y `bayStreamTemaClaro/Oscuro` no aceptaban `asignacionesDePuertos` en `8c483d2`; en `HEAD` pasa en verde | **PASA (rojo en `8c483d2`, verde `+1` en `HEAD`)** | `rojas/sonda_base_fnv1a_test.dart`, `rojas/sonda-base-fnv1a-8c483d2.log`, `rojas/sonda_roja_t115_test.dart`, `rojas/sonda-roja-8c483d2.log`, `rojas/sonda-verde-head.log` |
| 10 | Sonda profunda independiente de T-115 en `HEAD`: `FirestorePortColorsRepository` + Hive real, propagación viva al tema (`claro`/`oscuro`, `identical`, 0 `AnimatedTheme`, vuelta a base exacta), validación estricta y paridad 15 puertos fijos, UI oficina/muelle/sin cuenta y 12 combinaciones `meetsGuideline` (`360×800` y `1366×690`, claro/oscuro, letra `1.0 / 1.45 / 2.0`) | **PASA (21/21)** | `sondas/sonda_profunda_t115_test.dart`, `sondas/sonda-profunda-t115.log` |
| 11 | Revisión visual independiente: 7 capturas PNG sintéticas con fuentes IBM Plex reales | **PASA (7/7, 0 recortes ni desbordes)** | `sondas/sonda_capturas_t115_test.dart`, `sondas/sonda-capturas-t115.log`, `capturas/01-*.png` … `capturas/07-*.png` |

---

## 3. Detalle técnico de las verificaciones

### 3.1 Paso 0 y alcance (`build/t115/glm-e1/paso0.txt`)
- `git log --oneline -4`:
  - `31fd334` Sprint 4: decision 10.182, entrega 1 de T-115 y reglas T-149 revisada y pasa a aceptacion de GLM
  - `723a4de` Sprint 4: T-115 colores de puerto de la oficina y reglas unificadas T-149 (entrega 1)
  - `8c483d2` Sprint 4: decision 10.181, propuesta de T-115 y T-149 aprobada (D1-D7) y arranca entrega 1 con GLM
  - `bd90f16` Sprint 4: T-115 y T-149 (RF-035), fase 1: propuesta unificada de colores de puerto, rol de administrador y reglas
- `git diff --name-status 8c483d2 HEAD~1` devolvió **20 rutas exactas** (`9 A`, `11 M`), coincidentes 1 a 1 con lo declarado en `docs/T115-T149-RESULTADOS.md`. Entre `HEAD~1` y `HEAD` solo cambió `SPRINT-4.md` (decisión `10.182`).
- Verificación por SHA-256 (`git show 8c483d2:<f>` vs `git show HEAD:<f>`) confirmó identidad exacta en: `pubspec.yaml`, `pubspec.lock`, `lib/main.dart`, `lib/latency_test_screen.dart`, `lib/c3_reconciliation_screen.dart`, `firestore.rules`, `docs/T130-firestore.rules.propuesta`, `test/t114_tema_cache_test.dart`, `test/t114_candidata_correccion2_test.dart` y `test/t114_candidata_correccion3_test.dart`.
- Comparación línea a línea desde `match /operations/{operationId}` hasta el final (353 líneas): **0 diferencias** entre `docs/T130-firestore.rules.propuesta` (desde línea 132) y `docs/T149-firestore.rules.propuesta` (desde línea 261).
- `port_colors_section.dart:95-103` invoca `ScaffoldMessenger.of(context).showSnackBar(error == null ? avisoDelViaje(...) : avisoDelViaje(...))` — cumple estrictamente la guardia (d) de `10.181`.

### 3.2 Reglas de Firestore y auditoría de seguridad (`build/t115/glm-e1/reglas/`)
- **6 baterías oficiales (`tool/t149_baterias.ps1`, puerto `8286`, `demo-t149`):** `234/234` en una sola ejecución limpia, `emulador-error.log` en `0` bytes, ningún caso tocó el límite de 1000 expresiones ni el presupuesto de accesos a documentos.
- **Prueba roja contra `docs/T130-firestore.rules.propuesta`:** `39/53`. Los `14` rechazos en HTTP `403` correspondieron exactamente a los 5 casos positivos de `config/port_colors` y los 9 casos positivos de `authorized/{uid}`, mientras que los 3 casos operativos de admin en `operations/**` siguieron pasando (compatibilidad `1.0.4` verificada).
- **Auditoría manual + sonda independiente (`54/54`):** se verificó adicionalmente que:
  - Una cuenta mal sembrada en Console con `role: 'dock'` y `admin: true` **no** pasa `isAdmin()` (porque `isOffice()` exige `role() == 'office'`) y queda bloqueada en `authorized/` y en escritura de `config/port_colors`.
  - Un admin inactivo (`active: false, admin: true`) no puede listar `authorized/` ni leer documentos ajenos, pero sí puede leer su propio documento para mostrar el estado de cuenta desactivada.
  - Los 15 puertos fijos (`JMKIN`..`USMSY`) son todos rechazados en `config/port_colors`.
  - Un `updateMask` parcial sobre una cuenta legacy de 3 campos (sin completar los 6 campos), sobre la propia cuenta del admin para auto-desactivarse, en un batch de 2 escrituras con auto-degradación, o sobre `config/port_colors` omitiendo refrescar `updatedAt`, son todos rechazados con `403`.
  - UIDs inválidos (`abc`, `uid malo 1`, 129 caracteres, `uid$invalido`), tipos erróneos (`schema: 2`, `schema: '1'`, `slots: []`, `slots: null`, `15: null`, `15: 12345`, `name: ''`, `name: 12345`, `active: 'true'`, `admin: null`), duplicados no adyacentes (`15` y `23`), `XXOPT`, `*****` y subcolecciones (`config/port_colors/sub/doc`) son todos rechazados con `403`.

### 3.3 Sondas profundas de T-115 (`build/t115/glm-e1/sondas/sonda-profunda-t115.log`)
- **Grupo 1 · `FirestorePortColorsRepository` con Hive real (`3/3`):** primera escritura sobre `!snap.exists` (`schema: 1`, `slots: {'15': 'MXVER'}`, `updatedBy`); dos escrituras concurrentes (`Future.wait` en ranuras `15` y `16`) preservando ambas en Firestore y Hive; liberación hasta `slots: {}` conservando el documento; lectura offline con caché Hive intacta ante `!exists && isFromCache`; revocación en vivo (`authorized: true` → `false`) cancelando la escucha remota y emitiendo `PortColorAssignments.empty`; y `dispose()` seguro ante eventos posteriores, re-suscripción y doble llamada sin `StateError`.
- **Grupo 2 · Propagación viva al tema (`2/2`, claro y oscuro):** al asignar `15: 'MXVER'`, `BsColoresSemanticos.de(context).categorico('MXVER')` cambia de ranura `21` (FNV-1a) a ranura `15` (`Uva intensa`); en rebuild con igual tabla se mantiene `identical` tanto en `MaterialApp.theme`/`darkTheme` como en `Theme.of(context)` con `tester.hasRunningAnimations == false`; al liberar la ranura `15`, el tema vuelve exactamente a `identical(activeAppTheme, bayStreamTemaClaro/Oscuro(muelle: bayStreamEsMuelle))` y `MXVER` regresa a ranura `21`.
- **Grupo 3 · Validación estricta y paridad (`2/2`):** confirmados `'  mxver  '`, `'US123'`, `'  pa9a1 '`, rechazo de `'XXOPT'`, `'XXVSL'`, `'ZZZZZ'`, `'*****'`, `''`, `'12ABC'`, rechazo de los 15 puertos fijos, rechazo de duplicados en ranuras distintas (permitiendo re-confirmar la misma ranura), y paridad exacta en conjunto y orden (`0..14`) entre `PortColorAssignments.fixedPorts`, `tablaFijaDePuertos` (`bs_categorico.dart`) y `fixedPorts()` en `docs/T149-firestore.rules.propuesta`.
- **Grupo 4 · UI de `PortColorsSection` en `ParametersPage` (`14/14`):** flujo completo de oficina (errores visibles con `XXOPT` y `GTSTC`, asignar `'  mxver  '` → `MXVER`, cambiar a `PABLB`, liberar), muelle en solo lectura con `0` botones de edición, transición a sin cuenta + expansión de los 15 puertos fijos, y las 12 combinaciones de `360×800` y `1366×690`, claro y oscuro, letra `1.0 / 1.45 / 2.0` superando las 4 pautas `meetsGuideline` (`androidTapTargetGuideline`, `iOSTapTargetGuideline`, `labeledTapTargetGuideline`, `textContrastGuideline`) con `0` excepciones.

### 3.4 Revisión visual independiente (`build/t115/glm-e1/capturas/`)
Se generaron y revisaron visualmente las 7 capturas PNG independientes (con las fuentes IBM Plex cargadas):
- `01-oficina-asignadas-1366x690-oscuro.png`: layout horizontal en escritorio oscuro, muestras `BsCajaDeCodigo` (`PABLB`, `NLRTM`) y pastillas `Libre` legibles, botones «Cambiar», «Liberar» y «Asignar» alineados sin recortes.
- `02-oficina-asignadas-360x800-claro.png`: layout apilado en móvil claro, separación clara y áreas táctiles amplias.
- `03-dialogo-asignar-360x800-claro.png`: diálogo claro de ranura 18 («Verde mar intensa») con vista previa `BsCajaDeCodigo` (`USMIA`), campo UN/LOCODE, texto de ayuda y botones «Cancelar» / «Guardar».
- `04-dialogo-error-360x800-oscuro.png`: diálogo oscuro con `XXOPT`, mensaje completo de error en 4 líneas sin truncamiento y botón «Guardar» deshabilitado.
- `05-muelle-solo-lectura-360x800-claro.png`: las 9 ranuras (`15..23`) en solo lectura con `0` botones de edición y `ExpansionTile` «Puertos con color fijo (15)» colapsado al pie.
- `06-escala-2x-oficina-360x800-claro.png` y `07-escala-2x-muelle-360x800-oscuro.png`: escala de letra `2.0` en `360×800` (oficina claro y muelle oscuro), sin recortes, sin solapamientos ni desbordes.

---

## 4. Hallazgos clasificados

- **P1 (bloqueantes):** ninguno (`0`).
- **P2 (importantes):** ninguno (`0`).
- **P3 (observaciones menores, no bloqueantes):**
  1. **`P3-1` · Normalización defensiva en `lib/core/app.dart:85,106`:** `_firmaDeAsignaciones` normaliza las llaves a `trim().toUpperCase()`, pero al fusionar `tablaFija: <String, int>{...tablaFijaConfirmada, ...extra}` en `bayStreamTemaClaro`/`bayStreamTemaOscuro` conserva la capitalización original de `extra`. En la app esto nunca falla porque `PortColorAssignments.toPortSlotMap()` siempre produce claves en mayúsculas; solo aplicaría si un invocador externo llamara directamente `bayStreamTemaClaro(asignacionesDePuertos: {'mxver': 15})`.
  2. **`P3-2` · Entorno de pruebas sin fuentes IBM Plex (`parameters_page.dart:33`, preexistente fuera de T-115):** si una prueba monta `ParametersPage` a `360×800` con escala `2.0` sin cargar las fuentes reales IBM Plex (`t117CargarFuentes`), la fuente cuadrada `Ahem` de Flutter Test desborda `2.5 px` el `DropdownButtonFormField` preexistente de «Apariencia». Con las fuentes reales IBM Plex del producto hay `0` desbordes en todas las combinaciones; `PortColorsSection` no desborda ni siquiera bajo `Ahem`.
  3. **`P3-3` · Comentarios de conteo en `tool/t149_reglas.mjs:212,265`:** los comentarios de cabecera dicen `(21 casos)` y `(25 casos)`, aunque la batería ejecuta realmente `23 + 30 = 53` casos (coincidiendo el reporte real `53 de 53` con `docs/T115-T149-RESULTADOS.md`).

---

## 5. Lo que no se probó (fuera del alcance de esta aceptación)

- Publicación o cotejo en vivo de `docs/T149-firestore.rules.propuesta` en Firebase Console (`baystream-app`) ni en `baystream-privado` (por decisión `10.181`, las reglas unificadas se publican una sola vez tras aceptar también la Entrega 2 antes de la candidata `1.0.5+14`).
- Ejecución en navegador Web (`flutter test --platform chrome` / Chrome), dispositivo físico Honor, instalador MSIX o almacén real `%LOCALAPPDATA%\BayStream` (excluidos de esta verificación).
- Funcionalidades de la **Entrega 2** (`Operator.isAdmin`, `AccountAdminPage` y aviso único en caliente al desactivar una cuenta), que corresponden a la siguiente entrega y aceptación independiente.

---

## 6. Limpieza verificada

- Carpetas temporales en `%TEMP%` (`bs_glm_e1_head` y `bs_glm_e1_base`) eliminadas.
- `0` archivos temporales en `test/`; `git diff --stat` vacío antes de redactar este informe.
- Ningún archivo de `lib/`, `test/`, `tool/` ni `docs/` fuera de este informe fue modificado.

# Aceptación independiente GLM · T-150 (deuda técnica de herramientas y cierre de observaciones P3)

- **Fecha y ventana de trabajo:** 4 de diciembre de 2026 (`17:54:19` a `18:09:45 -0600`, hora local).
- **Agente / modelo de consola:** `account:zai-individual-coding-plan/GLM-5.3-Flash` (en ZCode Desktop).
- **Carpeta y punta auditadas:** `C:\Proyectos\baystream-qa-r4`, HEAD separado en `714f437` (decisión `10.186`); entrega en `HEAD~1 = a0c7baf` sobre base `c0b0ad2` (decisión `10.185`).
- **Herramientas:** Flutter `3.38.9` (channel stable, rev. `67323de285`), PowerShell `5.1.26100.9818`, Node `v24.14.0`.
- **Evidencia (fuera de Git):** `build/t150/glm/` (11 archivos).

---

## Dictamen

**PASA (0 hallazgos P1, 0 P2, 0 P3 nuevos).**

La entrega T-150 (`a0c7baf`) cumple lo declarado en `docs/T150-RESULTADOS.md` y cierra los seis frentes que le asignó la decisión `10.186`:

- Alcance exacto de **16 rutas** (13 modificadas, 3 nuevas) contra `c0b0ad2`; `pubspec.*`, `lib/main.dart`, congelados H5, reglas de Firestore, las dos propuestas de reglas y `DESIGN.md` con SHA-256 idéntico; entre `HEAD~1` y `HEAD` solo cambió `SPRINT-4.md`.
- **O-143-3 cerrado de verdad:** una copia limpia armada **solo** con `git -c core.autocrlf=false archive HEAD`, sin `build/t124/` ni nada copiado a mano, analiza en **`No issues found!`** y pasa la suite completa **`03:26 +2682: All tests passed!`** en una sola corrida (0 fallidas, 0 omitidas). `analysis_options.yaml` solo añade `"build/**"` al `exclude:` (con comentario), sin tocar el bloque `linter:` ni excluir nada de `lib/`, `test/` o `tool/`; ningún archivo de `tool/` importa de `build/`.
- **O-128-1 cerrado:** el parser AST real de PowerShell da **0 errores de sintaxis** en `t93_msix.ps1` y `t93_version.ps1`, y `Get-MsixVersionDelPubspec` probada funcionalmente (dot-sourcing, sin compilar MSIX) devuelve `1.0.4.0` del pubspec real, `2.3.4.0` de un sintético con comentario final, y lanza errores claros y distintos para pubspec sin línea, formato inválido y ruta inexistente.
- **Las 4 P3 de T-147 E3 y las 2 P3 de `10.183` cerradas:** las 17 pruebas nuevas dan **`+0 -17`** contra la base pura `c0b0ad2` por comportamiento (0 errores de compilación) y **`+17`** en `HEAD`; los cinco bordes (no-despertar proveedores, bloqueo con cierre vivo, bandera no pegajosa, `closedOperation` en `resolveIdentity`, «Deshacer conflicto» y llaves canónicas con `identical`) revisados por lectura y confirmados con una **sonda independiente** (`+3`).
- **Higiene `t102`:** `t102_weight_display_test.dart` pasa (`+7`) sin dejar **ninguna** carpeta nueva en `%TEMP%` (382 → 382 carpetas; `t102-synthetic-*` se queda en las 65 huérfanas previas, ninguna nueva).

---

## Tabla resumen de verificaciones y evidencia

| # | Verificación | Resultado | Evidencia (`build/t150/glm/`) | Hora real |
| :--- | :--- | :--- | :--- | :--- |
| 1 | Paso 0: `git log --oneline -4`, `git show --stat HEAD~1`, `git diff --name-status c0b0ad2..HEAD~1` = 16 rutas exactas (13 M + 3 A); `HEAD~1..HEAD` = solo `SPRINT-4.md`; SHA-256 (blobs) idéntico en 9 archivos protegidos; 0 `// ignore:` y conteos `showSnackBar(` idénticos base/entrega en los 7 archivos de `lib/` tocados; 4 llamadas multilínea verificadas por contexto | **OK** | `paso0.txt` | `17:55:41` |
| 2 | `analysis_options.yaml`: diff completo = solo `- "build/**"` + comentario bajo `analyzer: exclude:`; `linter:` intacto; grep de imports/exports/parts con `build/` en `tool/*.dart` y `tool/*.mjs` de `a0c7baf`: vacío | **OK** | `paso0.txt` | `17:55:41` |
| 3 | Copia limpia REAL de `HEAD` en `%TEMP%\t150-glm-limpia` solo con `git -c core.autocrlf=false archive HEAD` (sin `build/`, sin `t124`): `flutter pub get --offline --enforce-lockfile` → exit 0 | **OK** | (consola; copia borrada al cierre) | `17:55:52` aprox. |
| 4 | Copia limpia: `flutter analyze --no-pub` (sin `build/` al correr) → **`No issues found! (ran in 24.3s)`**, exit 0 | **OK** | `analyze-limpia.txt` | `17:56:34` – `17:57:00` |
| 5 | Copia limpia: `flutter test --no-pub -r expanded`, una sola corrida → **`03:26 +2682: All tests passed!`**, exit 0, 0 `[E]`, 0 omitidas | **OK** | `suite-limpia.txt` | cierre `18:00:40` |
| 6 | `build/t124` nunca apareció en la copia limpia (`build/` se creó por la propia corrida de pruebas: `test_cache`, `native_assets`, salidas de t69/t72/t73; sin ningún `t124`) | **OK** | verificación directa | `18:00:41` – `18:00:45` |
| 7 | Parser AST real (`[System.Management.Automation.Language.Parser]::ParseFile`) sobre `tool/t93_msix.ps1` y `tool/t93_version.ps1` → **0 errores** (775 y 128 tokens) | **OK** | `scripts.txt` | `18:01:44` |
| 8 | `Get-MsixVersionDelPubspec` funcional (dot-sourcing, sin compilar): pubspec real → `1.0.4.0`; sintético con comentario (`2.3.4.0 # nota`) → `2.3.4.0`; sin línea → error claro; formato `1.0.4` → error claro; ruta inexistente → error claro; pubspecs sintéticos borrados | **OK (5/5)** | `scripts.txt`, `sonda-scripts.ps1` | `18:01:44` |
| 9 | `node --check tool/t149_reglas.mjs` → exit 0; `git diff c0b0ad2..HEAD~1 -- tool/t149_reglas.mjs` = exactamente los dos comentarios (`21→23` y `25→30`), nada más | **OK** | `scripts.txt` | `18:01:44` |
| 10 | Rojo O-143-3: copia limpia de `c0b0ad2` en `%TEMP%\t150-glm-base` (sin `build/t124/`), `flutter analyze --no-pub` → **3 errores**, todos en `tool\t124_main.dart` (`uri_does_not_exist` + 2 `undefined_identifier`), exit 1 | **OK (rojo confirmado)** | `analyze-base-rojo.txt` | `18:03:05` – `18:03:31` |
| 11 | `test/t150_deuda_y_p3_test.dart` (verbatim de HEAD) contra la base pura → **`00:03 +0 -17`**, 17 `[E]` por comportamiento, **0 errores de compilación** | **OK** | `rojas-t150-contra-base.txt`, `rojas-y-bordes.txt` | `18:03:57` |
| 12 | Contraste: el mismo archivo en copia limpia de HEAD → **`00:03 +17: All tests passed!`**, exit 0 | **OK** | `verde-t150-head.txt` | `18:04:10` |
| 13 | Higiene `t102`: `flutter test --no-pub test/t102_weight_display_test.dart` → **`00:01 +7: All tests passed!`**, exit 0; carpetas de `%TEMP%` 382 antes → 382 después, **0 nuevas**; `t102-synthetic-*`: 65 antes → 65 después (solo las huérfanas previas) | **OK** | `t102-corrida.txt`, `rojas-y-bordes.txt` | `18:04:22` |
| 14 | Bordes T147-E3-01..04 y `app.dart` revisados por lectura del código en `a0c7baf` (detalles en `rojas-y-bordes.txt`) | **OK** | `rojas-y-bordes.txt` | `18:09:17` |
| 15 | Sonda GLM independiente (fuente en `sonda-no-despierta_test.dart`): (a) `appendMovement` y (b) `annulMovement` con contenedor sin proveedores vivos escriben y dejan `contenedor.exists(...)` en `false` para ambos; (c) con `SyncStatus.closed` vivo (oyente permanente, como `ref.watch` en las pantallas) y bitácora abierta, `appendMovement` devuelve el mensaje de cerrada y escribe 0 → **`00:00 +3: All tests passed!`** | **OK** | `sonda-no-despierta.txt`, `sonda-no-despierta_test.dart` | `18:08:57` |

---

## 1. Paso 0 y alcance

- `git log --oneline -4`: `714f437` (decisión 10.186) → `a0c7baf` (**T-150**, `HEAD~1`) → `c0b0ad2` (base, 10.185) → `af056b0` (aceptación GLM de T-149 E2).
- `git diff --name-status c0b0ad2..HEAD~1`: **16 rutas exactas** (13 M + 3 A), coincidentes 1 a 1 con la lista de `docs/T150-RESULTADOS.md`. Entre `HEAD~1` y `HEAD` solo cambió `SPRINT-4.md`.
- SHA-256 (blobs, idénticos en `c0b0ad2` y `a0c7baf`): `pubspec.yaml` `7fbb8a56…039c4b`, `pubspec.lock` `f45cee7b…00010b`, `lib/main.dart` `c5189b1d…5339d5`, `lib/latency_test_screen.dart` `599310db…5cdff`, `lib/c3_reconciliation_screen.dart` `3af47836…112a5`, `firestore.rules` `01125109…8e60a`, `docs/T130-firestore.rules.propuesta` `8b903949…ff71`, `docs/T149-firestore.rules.propuesta` `4bbcbd28…fd44a3`, `DESIGN.md` `6586b070…e232`. *(Huellas completas en `paso0.txt`.)*
- `// ignore:` en los 7 archivos de `lib/` tocados: **0 en la base y 0 en la entrega**. Conteos de `showSnackBar(` idénticos base/entrega en los 7 archivos; las 4 llamadas sin `avisoDelViaje` en la misma línea se verificaron por contexto: 3 son multilínea cuyo argumento **es** `avisoDelViaje` y 1 (`vessel_overview_page.dart:919`) usa `avisoDelParametroConservado`, ayudante preexistente de T-61 con conteos idénticos en base y entrega. **Cero `SnackBar(` manuales nuevos.**

## 2. Prueba de fuego de O-143-3 (copia limpia REAL)

- Armada en `%TEMP%\t150-glm-limpia` únicamente con `git -c core.autocrlf=false archive HEAD | tar -x`. `build/` no existía al correr `analyze`; no se copió `build/t124/` ni ningún archivo a mano (a diferencia de las aceptaciones de T-147 E3 y T-115 E1).
- `flutter pub get --offline --enforce-lockfile`: `Got dependencies!`, exit 0.
- `flutter analyze --no-pub`: **`No issues found! (ran in 24.3s)`**, exit 0.
- `flutter test --no-pub -r expanded` en una sola corrida: **`03:26 +2682: All tests passed!`** (2665 + 17), exit 0, con `grep` verificado: 0 líneas `[E]` y 0 omitidas.
- `build/` **sí** apareció después, creado por la propia corrida de `flutter test` (`test_cache`, `native_assets`, salidas de t69/t72/t73); `find … -iname "*t124*"` no devolvió nada: **`build/t124` nunca existió en la copia**.
- `analysis_options.yaml`: el diff completo solo añade el comentario y `- "build/**"` dentro de `analyzer: exclude:`; el bloque `linter:` no aparece en el diff y la prueba 1 de la entrega exige además que no se excluyan `lib/`, `test/` ni `tool/` y que las 31 reglas sigan exactas.
- Ningún `.dart`/`.mjs` de `tool/` en `a0c7baf` importa, exporta o es parte de algo bajo `build/` (grep vacío registrado en `paso0.txt`).

## 3. Verificación independiente de scripts (O-128-1 y `t149_reglas.mjs`)

- **Parser AST real** (PowerShell 5.1.26100.9818, `[System.Management.Automation.Language.Parser]::ParseFile`): `t93_msix.ps1` → **0 errores** (775 tokens); `t93_version.ps1` → **0 errores** (128 tokens). Coincide con lo declarado por la entrega.
- **Pruebas funcionales de `Get-MsixVersionDelPubspec`** (dot-sourcing sobre `tool/t93_version.ps1` del árbol, que coincide con el blob del commit, sin compilar ni empaquetar nada):
  1. `pubspec.yaml` real del repositorio → **`1.0.4.0`**.
  2. Sintético en `%TEMP%` con `msix_version: 2.3.4.0 # nota` → **`2.3.4.0`** (ignora el comentario).
  3. Sin línea `msix_version` → lanza: «pubspec.yaml no trae la linea msix_version…».
  4. `msix_version: 1.0.4` → lanza: «no tiene la forma X.Y.Z.W (cuatro numeros): '1.0.4'…».
  5. Ruta inexistente → lanza: «No existe el pubspec.yaml…».
  Los tres pubspecs sintéticos se borraron al cierre de la sonda.
- **`node --check tool/t149_reglas.mjs`** (Node v24.14.0): exit **0**.
- **`git diff c0b0ad2..HEAD~1 -- tool/t149_reglas.mjs`:** exactamente dos hunks, ambos comentarios de conteo: `(21 casos)` → `(23 casos)` y `(25 casos)` → `(30 casos)`. Lógica y casos intactos.

## 4. Pruebas rojas contra `c0b0ad2`, higiene `t102` y bordes

- **Rojo de O-143-3 en la base:** copia limpia de `c0b0ad2` en `%TEMP%\t150-glm-base` (solo `git archive`, sin `build/`): `flutter analyze --no-pub` falla con **exactamente 3 errores**, los tres en `tool\t124_main.dart` (`Target of URI doesn't exist: '../build/t124/entradas/t124_entradas.dart'` en la línea 47 y los dos `undefined_identifier` derivados), exit 1. Es el estado que O-143-3 documentaba desde 10.119.
- **17 rojas por comportamiento:** `test/t150_deuda_y_p3_test.dart` copiado verbatim de HEAD a la base → **`00:03 +0 -17`**, 0 errores de compilación. En HEAD el mismo archivo da **`00:03 +17: All tests passed!`**.
- **Higiene `t102`:** corrida aislada en la copia limpia de HEAD → `+7` verde. Conteo de carpetas de `%TEMP%` (el real `C:\Users\Giova\AppData\Local\Temp`, que es `/tmp` en esta consola): **382 antes → 382 después**, lista de carpetas nuevas **vacía**; `t102-synthetic-*` se queda en **65** (las huérfanas previas a T-150; la entrega evita las nuevas, no limpia las viejas, fuera de alcance).
- **Bordes revisados por lectura** (detalles con citas en `rojas-y-bordes.txt`):
  - **T147-E3-01:** `_cerradaParaElMotor` solo lee si `contenedor.exists(activeOperationProvider)` **y** `contenedor.exists(syncStatusProvider)` — nunca despierta; `appendMovement` bloquea con `operation?.closed == true || _cerradaParaElMotor(contenedor)`; `annulMovement` propaga el contenedor; `_LoadingEntry.save()` revisa el cierre en su primera línea; `discharge_controls.dart`, `loading_controls.dart` y `hatch_operation_controls.dart` capturan el contenedor antes de cualquier espera y se lo pasan a los «Deshacer». **Confirmado con sonda independiente (`+3`):** sin proveedores vivos, `append`/`annul` escriben y los `exists` siguen en `false`; con `SyncStatus.closed` vivo y bitácora abierta (el subcaso B de `D2-2` de la aceptación de T-147 E3), `appendMovement` devuelve el mensaje de cerrada y escribe 0 movimientos.
  - **T147-E3-02:** `_lastErrorWasClosedOperation = false;` es la primera línea del cuerpo de `confirmGeometry`, antes de las validaciones tempranas.
  - **T147-E3-03:** el `catch` de `resolveIdentity` marca `closedOperation` con `OperationSources.closedOperationCode`, y `vessel_overview_page.dart` abre `_mostrarDialogoOperacionCerrada` cuando `!success && closedOperation`.
  - **T147-E3-04:** «Deshacer conflicto» usa `onPressed: _busy || closed ? null : …`, igual que «Deshacer».
  - **`app.dart`:** `_llavesCanonicas` (`trim().toUpperCase()`) se aplica antes de `_firmaDeAsignaciones` y de la mezcla en ambos temas; sin asignaciones se devuelve la instancia base vía `putIfAbsent` y con la misma firma canónica el tema guardado (`identical`). Cubierto por la prueba 15 (roja contra base, verde en HEAD) y por la vecina `t114_tema_cache_test.dart` dentro de la suite.

---

## Hallazgos clasificados (P1 / P2 / P3)

- **P1 (bloqueantes): ninguno (0).**
- **P2 (funcionales relevantes): ninguno (0).**
- **P3 (observaciones de borde): ninguno nuevo (0).**

Notas menores sin clasificación de hallazgo (transparentes para la bitácora):

1. En la copia limpia, `build/` existe **después** de la corrida de la suite porque `flutter test` lo genera (`test_cache`, `native_assets`, salidas de t69/t72/t73). No afecta O-143-3 (el `analyze` corrió antes y `build/t124` nunca apareció), pero conviene saberlo para futuras aceptaciones: «sin `build/`» se refiere al momento del `analyze`.
2. Las **65** carpetas `t102-synthetic-*` huérfanas **previas** siguen en `%TEMP%`: T-150 evita las nuevas y no promete limpiar las viejas. Si se quiere, la limpieza de esas 65 es una acción manual fuera del repositorio.
3. La sonda GLM del borde «no despierta» tomó 6 iteraciones por tropiezos de la propia sonda (un doble sin `payload`, y dos particularidades de Riverpod 3: `listen` con dos parámetros y los proveedores que **pausan** su suscripción sin oyentes permanentes — un `read` suelto no los mantiene vivos). Ningún defecto del producto: la versión final está en `sonda-no-despierta_test.dart` y su registro en `sonda-no-despierta.txt`.

## Lo que no se probó (fuera del alcance de esta aceptación)

- No se corrió el generador de T-124 (`python -I -X utf8 tool/t124_entradas.py`) en esta aceptación: Python no está en la luz verde de esta sesión. Su corrección quedó cubierta indirectamente por las pruebas 2 y 3 de la entrega (verde en la suite) y por el `analyze` en copia limpia sin `build/`.
- No se corrió `tool/t93_msix.ps1` completo ni se empaquetó MSIX (requiere compilación y certificado); de O-128-1 se probaron la sintaxis AST y la función de lectura.
- No se corrió la batería de `tool/t149_reglas.mjs` contra el emulador (solo cambian dos comentarios; `node --check` en 0 y diff limitado a esos comentarios).
- Nada de emulador de Firebase, Firebase de producción, `baystream-privado`, Honor, MSIX instalada, `%LOCALAPPDATA%\BayStream`, `flutter test --platform chrome` ni corpus real (`CORPUS_A01…A09`); solo datos sintéticos (`TSTU…`).
- No se compilaron los bancos reales de Windows, Web ni Android.

## Limpieza verificada

- Copias temporales `%TEMP%\t150-glm-limpia` y `%TEMP%\t150-glm-base` **borradas** (verificado que ya no existen), junto con los archivos auxiliares de la sonda (`t150-temp-*.txt`, `t150-glm-pubget.txt` y los pubspecs sintéticos).
- `git diff --stat HEAD` **vacío**: ningún archivo de `lib/`, `test/`, `tool/` ni `docs/` modificado en el repositorio; la única escritura nueva es `docs/t150/aceptacion-glm.md` (este informe) y la evidencia en `build/t150/glm/` (fuera de Git).
- `t102-synthetic-*` en `%TEMP%`: 65 antes → 65 después; **0 carpetas nuevas** en todo `%TEMP%` durante la ventana completa.

## En tres líneas

1. **Alcance y protecciones exactos:** 16 rutas (13 M + 3 A) contra `c0b0ad2`, 9 archivos protegidos con SHA-256 idéntico, 0 `// ignore:` y 0 `SnackBar(` nuevos, y entre la entrega y la punta solo `SPRINT-4.md`.
2. **O-143-3 y O-128-1 cerrados de verdad:** copia limpia solo con `git archive` (sin `build/t124/`) analiza en `No issues found!` y pasa `+2682` en una corrida; los scripts de PowerShell dan 0 errores de AST y `Get-MsixVersionDelPubspec` se comporta 5/5; `node --check` en 0 y `t149_reglas.mjs` solo cambió dos comentarios.
3. **Las 6 observaciones P3 cerradas con roja/verde y sonda propia:** `+0 -17` contra la base pura y `+17` en HEAD; bordes E3-01..04 y llaves canónicas revisados por lectura y confirmados con una sonda independiente de 3 pruebas; `t102` no deja huérfanos nuevos en `%TEMP%` (382 → 382).

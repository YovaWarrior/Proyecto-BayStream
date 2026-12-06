# Aceptación independiente de T-151 fase 2 · O-120-8 y T120-E2-02 (pellizco táctil en el layout de oficina)

- **Aceptador:** GLM-5.3-Flash (identificado en la consola de ZCode como
  `account:zai-individual-coding-plan/GLM-5.3-Flash`), como aceptador
  independiente, en `C:\Proyectos\baystream-qa-r4`.
- **Ventana real:** 5-dic-2026, de las **14:54:30** a las **15:18:46** (-06:00).
  Ventanas de Flutter anunciadas con `SEMÁFORO:`; un comando de Flutter a la
  vez; ningún otro agente corriendo.
- **Lo que se acepta:** T-151 Fase 2, commit `c8320eb` (sobre `241845f`,
  decisión `10.188`), tal como lo describe `docs/T151-RESULTADOS.md` (Fases 1
  y 2) y las decisiones `10.172`, `10.173`, `10.175`, `10.188` y `10.189` de
  `SPRINT-4.md`.
- **Punta revisada:** `HEAD` = `cbdcf3b` (decisión `10.189`), separado en la
  punta de `sprint-4`. **Base de código previo:** `0f63467` (decisión
  `10.187`, piso `2682`).
- **Dictamen: PASA.** Tres observaciones, todas P3 y ninguna bloqueante
  (sección 7). El piso de `sprint-4` puede subir a **2722**.

## 1. Paso 0 y alcance — CUMPLE

(`build/t151/glm/paso0.txt`)

- `git log --oneline -4`: `cbdcf3b` → `c8320eb` → `241845f` → `5be4132`.
  `git show --stat HEAD~1`: el commit de T-151 Fase 2 (`c8320eb`) frente a
  `241845f` toca **exactamente 8 rutas**: 6 modificadas (`DESIGN.md`,
  `docs/T151-RESULTADOS.md`, `plano_providers.dart`, `bay_plan_view.dart`,
  `plan_drag_confirmation.dart`, `test/t120_pellizco_test.dart`) y 2 nuevas
  (`test/t151_contactos_del_plano_test.dart`, `test/t151_receptor_test.dart`).
  Coincide con lo declarado en `10.189`.
- **SHA-256 idénticos entre `241845f` y `HEAD`** en los diez archivos
  protegidos: `pubspec.yaml`, `pubspec.lock`, `lib/main.dart`, los dos
  congelados H5 (`lib/latency_test_screen.dart`,
  `lib/c3_reconciliation_screen.dart`), `firestore.rules`,
  `docs/T130-firestore.rules.propuesta`,
  `docs/T149-firestore.rules.propuesta`,
  `vessel_overview_page.dart` y `bs_celda.dart`.
- **Cero `// ignore:` y cero `SnackBar(`** añadidos en los 3 archivos de
  `lib/` del commit (y ninguno quitado).
- **`DESIGN.md`:** el diff tiene dos hunks, uno en las líneas base 1754–1760
  (dentro de `14.1`, que va de 1734 a 1769) y otro en 2671–2684 (dentro de
  `16.2`, que va de 2638 a 2684). Solo cambiaron `14.1` y `16.2`.

## 2. Suite completa y `analyze` en copia limpia — CUMPLE

Copia limpia de `HEAD` en `%TEMP%` hecha solo con
`git -c core.autocrlf=false archive HEAD` (2220 archivos, **sin `build/`**),
más `flutter pub get --offline --enforce-lockfile`. Flutter 3.38.9.

| Qué | Resultado | Registro |
|---|---|---|
| `flutter analyze --no-pub` | **`No issues found!`** (33.6 s) | `build/t151/glm/analyze-limpia.txt` |
| `flutter test --no-pub`, una sola corrida | **`+2722: All tests passed!`** (02:14), 0 fallidas, 0 omitidas (`2682 + 40`) | `build/t151/glm/suite-limpia.txt` |

## 3. Rojas contra `0f63467` — CUMPLE (las diez caen por la causa real)

Copia limpia de `0f63467` en `%TEMP%`, con encima solo `plano_providers.dart`
de la punta (para que la prueba nueva compile; en la base nada enciende el
proveedor) y los dos archivos de pruebas de la punta
(`t151_contactos_del_plano_test.dart` y el `t120_pellizco_test.dart`
actualizado, porque `R1` y `R9` viven ahí). Corrida de los dos archivos:

**`+34 -21`** — igual al registro del implementador
(`build/t151/glm/rojas-base.txt`). Las 21 rojas: 13 de `R1` a `R10`, las 6
guardias de oficina (comportamiento nuevo, inexistente en la base) y las 2 de
N11 desde celda vacía (en la base ese pellizco no ocurre).

| # | Caso (medido por la sonda) | Base `0f63467` | `HEAD` `cbdcf3b` |
|---|---|---|---|
| R1 | Oficina 1366 × 690, celda vacía, al 100 % (`t120`) | **`1.000`** — el plano nunca ve el segundo dedo | `3.000` |
| R2 | 915 × 412, celda vacía | **`1.000`** | `3.000` |
| R3 | 1280 × 800, celda vacía | **`1.000`** | `3.000` |
| R4 | 1920 × 1080, celda vacía | **`1.000`** | `3.000` |
| R5 | Celda ocupada, primer dedo camina 30 dp (2 tamaños) | **`1.000`**, `1.000` | `3.000`, `3.000` |
| R6 | Línea de tapa, 1280 × 800 | **`1.000`** | `3.000` |
| R7 | Descarga, 915 × 412 | **`1.000`** | `3.000` |
| R8 | Carga con plan (2 tamaños) | **`1.000`**, `1.000` | `3.000`, `3.000` |
| R9 | 2 contactos + ciclo de vida + touchpad (`t120`, ciclo corto y entero) | **`1.000` «sin pellizco»** en los dos ciclos — la prueba cae en el primer gesto | `1.200` y `1.080` en los dos ciclos |
| R10 | Lo mismo + toque en contenedor | **cae con `Expected: <2>` y el plano conociendo `0` contactos** | `2` → `0` al perder el foco, y el detalle de `TSTU0000011` abre |

Las diez caen en la base por la causa real de `O-120-8` / `T120-E2-02`: la
escala quieta en `1.000` o el plano sin conocer los contactos — ninguna por un
error ajeno. Las deducidas (`R4`–`R8`, `R10`) **fallan de verdad**; no hay
nada que reclasificar como no-regresión. En verde: la misma corrida dentro de
la suite limpia de `HEAD` (sección 2).

**Revisión de `test/t120_pellizco_test.dart` (R1 y R9):** el diff completo
contra `241845f` solo toca comentarios y las dos pruebas volteadas. `R9` pasa
de esperar `closeTo(1)` (el defecto congelado) a exigir `1.200` y `1.200×0.9`,
las mismas aserciones estrictas del caso de 1 contacto, conservando la
comprobación de `pellizcoDelPlanoProvider` y `takeException`. `R1` pasa de
`closeTo(1)` a `greaterThan(2.5)`. **Ninguna aserción de touchpad, rueda o
teléfono se debilitó**; el archivo conserva sus 16 pruebas (el conteo de la
suite no se mueve).

## 4. Sondas profundas independientes — 16/16 verdes

Sonda propia (`16` pruebas, `~550` líneas) escrita para esta aceptación,
corrida sobre la copia limpia de `HEAD`; su fuente y su corrida final se
conservan en `build/t151/glm/sondas/` (`sonda_t151_aceptacion_test.dart`,
`sondas-corrida.txt`; `+16: All tests passed!`). Nunca estuvo en el `test/`
del árbol real: solo en el `test/` de la copia de `%TEMP%`, borrada al cerrar.

*Honestidad sobre el instrumento: la sonda pidió cuatro rondas de corrección
propia antes de la corrida final (una transición ilegal del ciclo de vida —a
`paused` solo se llega desde `hidden`—, un helper que leía la columna que en
el teléfono no existe, un bug propio al pasar el receptor, y el conteo de
arrastre que el arnés sin operación abierta no puede montar). Ninguna de esas
correcciones tocó el producto; las corridas intermedias no se conservaron y la
preservada es la final.*

### 4.1 Pellizco diagonal con desplazamiento vertical

| Sonda | Medido |
|---|---|
| S1 · 1280 × 800, celda vacía, al 100 % | Dos dedos separándose **en diagonal** (40 → 160 dp horizontales y 0 → ±24 dp verticales, 6 cuadros): escala **`3.000`**, conteo `2`; la columna **no se movió ni un dp** durante la separación (`27.2 → 27.2`). Levantados los dos, un dedo nuevo desplaza la columna (`27.2 → 67.2`). |
| S1 · 915 × 412, igual | Escala **`3.000`**, conteo `2`, columna quieta (`221.2 → 221.2`); dedo nuevo: `221.2 → 261.2`. |

### 4.2 Guardia (a) — cero congelamientos permanentes

| Sonda | Medido |
|---|---|
| S2 · pérdida de foco con 2 contactos (`inactive → hidden → paused → hidden → inactive → resumed`, transiciones legales) | Conteo **`0`**, columna desplazable (`+60 dp` con un dedo nuevo), `pellizcoDelPlanoProvider` en falso, y el touchpad **vuelve a ampliar** (`1.200`). |
| S2b · lo mismo en 915 × 412, y toque en contenedor | El toque abre el **panel flotante** con el detalle de `TSTU0000011`. |
| S3 · cruce de ancho `1280 × 800 → 360 × 800 → 1280 × 800` a mitad de pellizco | Sin excepción de Riverpod en el `dispose()`, conteo **`0`**, la columna nace libre y un dedo nuevo la desplaza (`0.0 → 40.0`, en su tope). |
| S4a · contenedor cerrado **de inmediato** tras el `dispose()` con contactos activos | Sin excepción. En este entorno la microtarea ya corrió dentro del primer `await` del `pumpWidget` (el registro lo dice); la ruta con la microtarea realmente pendiente se probó determinista en S4c. |
| S4b · contenedor vivo tras el `dispose()` | La microtarea deja el conteo en `0`. |
| S4c · determinista: `soltarAlTerminarElArbol()` programado y contenedor **cerrado antes** de que la microtarea corra | `ref.mounted` en falso: **nadie lanza** (con la guarda ausente, aquí habría error de contenedor cerrado). |
| S4d · determinista: la misma microtarea con contenedor vivo | El conteo queda en `0`. |
| S5 · revisión explícita de `didUpdateWidget` con `contactos` de no-null a `null` con contactos puestos | El estado publica `0` en el cuadro siguiente **sin lanzar**; el receptor viejo queda mudo (mover y terminar no hacen nada); un receptor nuevo inscrito cuenta de nuevo desde cero. Clasificación honesta: la única diferencia con `_soltarTodo()` es que aquí **no se cancelan** los flujos crudos de puntero (`cancelPointer`); en el producto esa transición no ocurre en la misma posición de elemento —el cruce oficina↔teléfono desmonta el plano (S3 y la guardia de la suite lo prueban)— y aun si ocurriera, el conteo vuelve a `0` sin excepción y el residuo (dedos crudos en la arena) se cierra al levantar el dedo. **Sin riesgo real. P3-informativo (H2).** |

### 4.3 Guardias (b) y (c) — sin doble conteo y caja estricta

| Sonda | Medido |
|---|---|
| S6 · 1366 × 690: un dedo en el plano + segundo en la **silueta** | Conteo sigue en `1`, escala `1.000`, columna sin congelar; el mismo dedo camina hasta la **cabecera**: sigue en `1`. Al levantar, `0`. |
| S7a · panel flotante abierto en 915 × 412 | El panel tapa `360 × 284 dp` de la caja del plano; dos dedos sobre la zona tapada: escala `1.000`, conteo `0`, columna libre; cerrado el panel, el plano vuelve a ampliar (`> 2.5`). |
| S7b · diálogo modal de Carga con plan en 1280 × 800 | El diálogo tapa `1280 × 200 dp` de la caja; dos dedos encima: `1.000`, conteo `0`; cerrado el diálogo, vuelve a ampliar. |
| S8 · teléfono de pie `360 × 800` y bajo `360 × 640` | El pellizco amplía igual (**`3.000`** en los dos) y un espía montado sobre `contactosDelPlanoProvider` registra **cero construcciones y cero escrituras**: en el teléfono el gesto no pasa por el proveedor nuevo. La primera corrida de S8 marcó `1` construcción; la pila mostró que era **la propia sonda** leyendo el conteo al final del gesto (helper de la sonda, corregido con `contar: false`). |

### 4.4 No-regresión vecina

| Sonda | Medido |
|---|---|
| S9 · un dedo sobre celda vacía, al 100 % | La columna desplaza `60.0 dp`; el detalle **no** abre. |
| S9 · un dedo sobre un contenedor | La columna desplaza (`290.2 → 330.2`, en el tope del desplazamiento); el detalle **no** abre. |
| S9 · al 200 % | En vertical desplaza la columna; en horizontal la rejilla (`0.0 → 53.3`). |
| S9 · controles de zoom | `+`: `2.000 → 2.250`; «Restablecer»: `1.000`; `−`: `0.750`; **Ctrl + rueda**: `e^(120/200) = 1.822`; **touchpad**: `1.200`. |
| S9 · arrastre (`LongPressDraggable`) | Sin medición directa: las fuentes de arrastre solo se montan con operación abierta y actor autorizado (`plan_drag_confirmation.dart`, `enableDrag && pending && open && actor?.authorized`), y este arnés no las tiene. Se cierra con dos evidencias sobre este mismo código: (1) el diff de `plan_drag_confirmation.dart` termina en la línea 464 — la maquinaria de arrastre (líneas 693–970) no entra en el cambio; (2) las suites de arrastre `t105_drag_widget`, `t105_physical_collision`, `t105_preview`, `t105_timonel_shadow40`, `t106_plan_widget` y `t122_arrastre` están verdes en la corrida limpia (`+2722`). |

## 5. Lo que ya estaba anotado y confirmo

- **El riesgo de `_pellizco?.terminar()` en `dispose()`** (informe del
  implementador, sección 20): confirmo que existía en la base `241845f`
  (línea 244 del archivo de entonces). Es de T-119, no entró con T-151 y no
  cambia el dictamen. Queda como observación P3 preexistente (**H3**).
- **`DESIGN.md` 16 (encabezado)** dice que el teléfono y la tableta
  «conservan el pellizco de dos dedos sobre la pantalla, que no cambia». Con
  T-151 la tableta (≥ 600 dp, layout de oficina) **sí** cambió de camino; lo
  nuevo está bien contado en `14.1` y `16.2`, pero ese renglón quedó
  desactualizado. El implementador solo tenía permiso sobre `14.1` y `16.2`
  (D4) y lo anotó en su sección 20 (**H1**). Corrección de documento, no de
  código.
- El hallazgo de la propia implementación (la aserción de Riverpod en el
  primer `dispose()` y su arreglo con `soltarAlTerminarElArbol()` +
  `ref.mounted`) quedó documentado en la sección 13 del informe del
  implementador y mi S4c/S4d lo confirma por los dos lados de la guarda.

## 6. Validez y límites

- Todo lo medido es **pruebas de widgets con eventos sintéticos**
  (`tester.sendEventToBinding`), igual que T-120 y T-151. **No es una pantalla
  táctil de verdad.**
- No se corrió `flutter test --platform chrome`, ni ADB/Honor, ni Firebase, ni
  la MSIX instalada. No se dejó ningún archivo modificado en `lib/`, `test/`,
  `tool/` ni `docs/` (solo este informe). Las copias de `%TEMP%`
  (`t151-acept-glm`, `t151-rojas-base`) se borraron al cerrar, igual que los
  temporales de `DESIGN.md`; el `git diff` del árbol real queda vacío.
- De Git solo lecturas: `git log`, `git show`, `git diff`, `git archive` y
  `git ls-files`.

## 7. Dictamen y hallazgos

**PASA.** `c8320eb` hace lo que la `10.188` aprobó y la `10.189` declara: las
diez rojas caen en la base por la causa real y pasan en verde; las guardias
(a), (b), (c) y (d) se sostienen en código y en sondas independientes; los
protegidos no se tocaron; `analyze` y suite completa limpios en copia sin
`build/`.

| # | Hallazgo | Clase | Tratamiento |
|---|---|---|---|
| H1 | El encabezado de `DESIGN.md` 16 dice que tableta y teléfono conservan el pellizco «que no cambia»; con T-151 la tableta sí cambió de camino. Texto preexistente, fuera del permiso D4 (solo `14.1` y `16.2`). | P3 | Corrección de documento, junto con la precisión de `16.1` que ya anotó el implementador; no bloquea. |
| H2 | `didUpdateWidget` con `contactos` de no-null a `null` no cancela los flujos crudos de puntero (a diferencia de `_soltarTodo()`). En el producto la ruta no ocurre en la misma posición de elemento; la sonda S5 muestra conteo `0` sin lanzar y receptor nuevo contando desde cero. | P3 | Riesgo teórico, sin impacto real; sin cambio pedido. |
| H3 | `_pellizco?.terminar()` dentro de `dispose()` toca un proveedor en ciclo de vida (lanzaría en depuración si el plano se desmonta con un pellizco de touchpad a medias). Existía en `241845f` (línea 244): es de T-119, no de T-151. | P3 | Preexistente, ya anotado por el implementador; para el backlog, no bloquea. |

**Lo que queda pendiente (no era de esta aceptación):** la verificación táctil
real con la mano de Carlos en el **Honor acostado (`915 × 412`)** al
actualizar a la **`1.0.5 (14)`** desde Play Console (Prueba interna), según
D5/D8 de la `10.188`. Hasta entonces, el cierre de `O-120-8` queda sustentado
por pruebas de widgets, dicho así.

## 8. Git para Carlos

```powershell
git add -- docs/t151/aceptacion-glm.md
git commit -m "Sprint 4: aceptacion independiente de GLM para T-151 (PASA)"
git push origin sprint-4
```

Los registros de esta aceptación quedan fuera de Git, en `build/t151/glm/`.

| Evidencia | Ruta |
|---|---|
| Paso 0 (alcance, SHA-256, higiene, `DESIGN.md`) | `build/t151/glm/paso0.txt` |
| `analyze` en copia limpia | `build/t151/glm/analyze-limpia.txt` |
| Suite completa en copia limpia | `build/t151/glm/suite-limpia.txt` |
| Rojas contra `0f63467` | `build/t151/glm/rojas-base.txt` |
| Sonda (fuente) | `build/t151/glm/sondas/sonda_t151_aceptacion_test.dart` |
| Sonda (corrida final, `+16`) | `build/t151/glm/sondas/sondas-corrida.txt` |

# T-150 · Deuda técnica de herramientas y cierre de observaciones P3 — Resultados

Fecha: 2026-12-04  
Rama: `sprint-4` (`C:\Proyectos\baystream-rediseno`)  
Alcance: una sola entrega quirúrgica, sin reglas de Firestore ni `pubspec.*`.

## Paso 0 · Estado inicial

- **`<BASE>`:** `c0b0ad2` (`Sprint 4: decision 10.185, entrega 2 de T-149 aceptada por GLM; piso 2665 y Bloque 2 completo`), confirmado con `git log --oneline -3`.
- **Leídos antes de tocar nada:** `AGENTS.md`, `CLAUDE.md`, `SPRINT-4.md` (O-143-3 en 10.119, 10.121 y 10.131; O-128-1 en 10.81 y 10.82; y las decisiones 10.178, 10.183 y 10.185 completas), `docs/t147/entrega3/aceptacion-glm.md`, `docs/t115/entrega1/aceptacion-glm.md` y los archivos implicados.
- **Montajes de las rojas:** se reprodujeron los de la sonda profunda con la que GLM halló los bordes (`baystream-qa-r4/build/t147/glm-e3/sondas/sonda_profunda_e3_test.dart`, solo lectura), no una variante.
- **Árbol al llegar:** la sesión abrió con `test/t114_fase3_correccion_test.dart` y `windows/flutter/generated_*` listados como modificados. En el primero comprobé que solo era fin de línea; los otros no los miré. No se tocaron y quedan fuera del bloque de Git.

## Resultado

Los cinco frentes están cerrados. **17 pruebas nuevas**, todas rojas contra `c0b0ad2` por comportamiento y verdes después. `analyze` en **`No issues found!`** y la suite en **`+2682: All tests passed!`** (piso 2665 + 17), en la carpeta y en una **copia limpia hecha sin copiar `build/t124/`**.

## Frente 1 · O-143-3: `build/` sale del análisis y `tool/` deja de depender de él

**Qué había.** `tool/t124_main.dart:47` importaba `../build/t124/entradas/t124_entradas.dart`, un archivo que genera `tool/t124_entradas.py` fuera de Git y que solo existe en la carpeta del rediseño. Toda copia limpia daba 3 errores de `analyze` hasta que alguien copiara ese archivo a mano (10.73 lo anotó como O-126-1, y 10.118, 10.119 y 10.131 lo repitieron).

**Qué cambió.**

| Archivo y línea | Corrección |
| :--- | :--- |
| `analysis_options.yaml:41-44` | Se agrega `- "build/**"` bajo `analyzer: exclude:`. Ningún lint se relaja: el bloque `linter:` sigue con sus 31 reglas, y no hay exclusiones sobre `lib/`, `test/` ni `tool/`. |
| `tool/t124_main.dart:47` | Desaparece el import de `build/`. |
| `tool/t124_main.dart:99-101, 122-125, 152-175` | El banco deja de tener `main` y expone `bancoT124({t100LlegadaBase64, sintetico977Base64})`. `_Selector` recibe las dos entradas por parámetro en vez de leerlas de un archivo generado. |
| `tool/t124_entradas.py:22-24, 46-54` | El generador sigue escribiendo `build/t124/entradas/t124_entradas.dart` igual que antes **y además** escribe `build/t124/t124_main.dart`, el punto de entrada que se compila. |
| `tool/t124_main.dart:1-26` | La cabecera documenta el flujo nuevo. |

**Cómo queda resuelto.** La dependencia se invierte: antes `tool/` dependía de `build/`; ahora es `build/` el que depende de `tool/`. El archivo generado importa el banco y las entradas, y le pasa unas a otro:

```dart
// build/t124/t124_main.dart (generado, fuera de Git, excluido del análisis)
import '../../tool/t124_main.dart';
import 'entradas/t124_entradas.dart';

void main() => bancoT124(
    t100LlegadaBase64: t124T100LlegadaBase64,
    sintetico977Base64: t124Sintetico977Base64);
```

El flujo de T-124 conserva su primer paso y cambia el objetivo de los tres builds:

```
python -X utf8 tool/t124_entradas.py <T100_LLEGADA.edi> <T99_SINTETICO_977.edi>
flutter build windows --release -t build/t124/t124_main.dart
flutter build web --release -t build/t124/t124_main.dart --output=build/t124/web
flutter build apk --debug -t build/t124/t124_main.dart
```

- **Por qué así y no versionando la entrada:** la entrada de T-124 sale de un sintético que deriva del corpus y, por decisión de T-124, vive fuera de Git en un repositorio público.
- **Los scripts que usan el banco** (`tool/t124_capturas_web.py`, `tool/t124_capturas_android.py`, `tool/t125_capturas_web.py`, `tool/t125_capturas_android.py`) no se tocaron: solo nombran el banco en su cabecera, no invocan la compilación, y el código del banco sigue en `tool/t124_main.dart`.
- **Un efecto colateral a tener presente:** un `flutter clean` ahora borra también el punto de entrada del banco, así que hay que volver a correr el generador antes de recompilarlo (antes solo se perdían las entradas y el error aparecía en `analyze`).

**Prueba de fuego.** Ver «Validaciones», copia limpia.

## Frente 2 · O-128-1: `tool/t93_msix.ps1` lee `msix_version` del pubspec

**Qué había.** `tool/t93_msix.ps1:19` traía `-Version '1.0.0.0'` por omisión, y eso mandaba sobre el pubspec (10.81): sin `-Version` salía un `BayStream_1.0.0.0.msix` y Windows ya no dejaba instalar una 0.4.x encima.

**Qué cambió.**

| Archivo y línea | Corrección |
| :--- | :--- |
| `tool/t93_msix.ps1:20-21` | `[string]$Version` queda sin valor por omisión. |
| `tool/t93_msix.ps1:92-96` | Si `-Version` no vino (`$PSBoundParameters.ContainsKey('Version')`), carga `tool/t93_version.ps1` y lee `msix_version` del `pubspec.yaml` del repositorio. |
| `tool/t93_msix.ps1:97-98` | La validación de siempre (`^\d+\.\d+\.\d+\.0$`) no cambia y vale para las dos vías. |
| `tool/t93_version.ps1:12-28` (nuevo) | `Get-MsixVersionDelPubspec -Ruta`: exige que exista el archivo, que traiga la línea `msix_version` y que tenga la forma `X.Y.Z.W`. Si falta o no coincide, falla diciendo cuál de las dos cosas pasó y que se puede pasar `-Version`. |
| `tool/t93_msix.ps1:10-15` | La cabecera de uso: `[-Version X.Y.Z.W]` y la nota de la omisión. |

- **Con `-Version` explícito el comportamiento es el de antes**, sin ningún paso nuevo.
- El archivo auxiliar sigue el precedente de `t136_sdk_firebase.ps1`: un vecino en `tool/`, sin acentos (PowerShell 5.1 lee sin BOM), que solo define una función.
- **No se agregó** un cotejo entre `msix_version` y la línea `version:` del pubspec: ese invariante ya lo exige `test/t93_msix_config_test.dart`, y sumarlo al script de publicación sería una vía de fallo nueva en el camino crítico.

**Prueba que lo fija.** Dos guardias de fuente y dos funcionales. Las funcionales corren la función real de PowerShell sobre un pubspec —el del repositorio y tres sintéticos en `%TEMP%`— a través de un corredor mínimo, **sin compilar ni empaquetar nada**.

## Frente 3 · Las cuatro P3 de T-147, entrega 3 (10.178)

### T147-E3-01 · «Deshacer» escribía la anulación con el cierre conocido solo por el motor

**Qué había.** Los «Deshacer» de los avisos y `_LoadingEntry.save()` dependían solo de `appendMovement`, que mira la bitácora. Si `SyncStatus.closed` llegaba antes de que el cierre se guardara —o cuando ese guardado falla, caso de disco de T-143, corrección 2—, la anulación sí se escribía en el equipo.

**Corrección.** `appendMovement` y `annulMovement` aceptan un `ProviderContainer? contenedor` opcional. Con él miran también el cierre que el motor ya conoce, además de la bitácora.

| Archivo y línea | Cambio |
| :--- | :--- |
| `providers/discharge_provider.dart:85-124` | Firma con `{ProviderContainer? contenedor}` y el bloqueo en `operation?.closed == true \|\| _cerradaParaElMotor(contenedor)`. |
| `providers/discharge_provider.dart:124-133` | `_cerradaParaElMotor`: `isOperationClosed` con `activeOperationProvider` y `syncStatusProvider`. |
| `providers/discharge_provider.dart:135-144` | `annulMovement` le pasa el contenedor. |
| `widgets/discharge_controls.dart:113-115, 184-190` | `onDischargeTap` captura el contenedor junto al `messenger`, antes de cualquier espera, y se lo pasa a los dos «Deshacer» del aviso. |
| `widgets/loading_controls.dart:498-505` | `_LoadingEntry.save()` revisa el cierre al empezar, como `_register` de tapas, y captura el contenedor. |
| `widgets/loading_controls.dart:545-559, 578-587` | Los tres `appendMovement` y los tres «Deshacer» del aviso llevan el contenedor. |
| `widgets/hatch_operation_controls.dart:76-86` | El «Deshacer» del aviso de tapa lleva el contenedor. |

**Por qué un contenedor y no el `ref`.** Esos callbacks siguen vivos cuando la hoja ya no está en pantalla; es el motivo por el que `appendMovement` recibe el repositorio y el autor en vez del `ref` (su propio comentario lo dice). El contenedor de la app sobrevive a la hoja.

**Dos límites declarados.**

- `_cerradaParaElMotor` solo consulta si esos dos proveedores ya están vivos (`ProviderContainer.exists`). Así la función no despierta repositorios en pruebas que no los sobrescriben. En el uso normal los mantienen vivos las pantallas del plan, que los miran.
- La hoja de tapas no avisa con `SnackBar` cuando «Deshacer» falla: escribe el error en su cuerpo. Es su comportamiento de antes y se conservó; la prueba lo afirma tal cual.

### T147-E3-02 · `lastErrorWasClosedOperation` quedaba pegajoso

**Qué había.** La bandera solo se reiniciaba en `vessel_providers.dart:581`, después de cuatro retornos tempranos de `confirmGeometry`. Tras un rechazo por cierre, un retorno temprano posterior (geometría que no cubre la carga) dejaba la bandera en `true` y la pantalla abría el diálogo de operación cerrada en vez del error de validación.

**Corrección.** `providers/vessel_providers.dart:555-558`: el reinicio pasa a la primera línea de `confirmGeometry`. Es la corrección de una línea que sugería la aceptación.

### T147-E3-03 · Homónimo sobre escala cerrada: aviso en vez de diálogo

**Qué había.** Dos mitades. El `catch` de `resolveIdentity` devolvía `LoadFileResult.error(...)` sin `closedOperation`, y `VesselOverviewPage` respondía con un `SnackBar` de 10 s.

**Corrección.**

- `providers/vessel_providers.dart:359-366`: el `catch` marca `closedOperation` como ya lo hace `parseBaplieContent`.
- `pages/vessel_overview_page.dart:1015-1020`: si el resultado trae `closedOperation`, abre `_mostrarDialogoOperacionCerrada`, igual que al abrir el archivo.

### T147-E3-04 · «Deshacer conflicto» no se deshabilitaba

**Qué había.** `hatch_operation_controls.dart:224` miraba solo `_busy`, a diferencia de «Deshacer» de la línea 186.

**Corrección.** `widgets/hatch_operation_controls.dart:227-230`: `onPressed: _busy || closed ? null : …`.

## Frente 4 · Los dos P3 de T-115, entrega 1 (10.183)

- **`lib/core/app.dart:70-78, 89, 95, 111, 117`.** `_firmaDeAsignaciones` normalizaba las llaves, pero la tabla que se mezclaba con `tablaFijaConfirmada` conservaba la escritura original. Nueva `_llavesCanonicas` (`trim().toUpperCase()`), aplicada antes de la firma y de la mezcla en `bayStreamTemaClaro` y `bayStreamTemaOscuro`. El contrato de caché no cambia: sin asignaciones sigue devolviendo la instancia base exacta, y con la misma firma canónica, la misma instancia (`identical`).
- **`tool/t149_reglas.mjs:212, 265`.** Solo comentarios: `(21 casos)` → `(23 casos)` y `(25 casos)` → `(30 casos)`. Es lo que corre: 23 + 30 = 53 casos. Lógica y casos intactos.

## Frente 5 · `test/t102_weight_display_test.dart`

**Tenía deuda real.** Creaba `t102-synthetic-*` en `%TEMP%` en cada corrida y no la borraba: había 65 carpetas huérfanas en el `%TEMP%` de esta consola (SPRINT-4.md, 10.75, ya lo anotaba con 86).

**Corrección.** `test/t102_weight_display_test.dart:90-96`: `Directory.systemTemp.createTempSync(...)` y `addTearDown` que borra la carpeta.

**Un efecto colateral.** Esa prueba imprimía la ruta del PDF para verificarlo con `tool/t102_verify_pdf.py`. La línea se retiró porque la ruta dejaría de servir: el archivo se borra al terminar. El verificador sigue en `tool/` y se usa con un PDF generado aparte.

## Las 17 pruebas nuevas (`test/t150_deuda_y_p3_test.dart`)

Solo datos sintéticos (`TSTU…`); nada de almacén real, nube ni corpus. Todas compilan contra `c0b0ad2` y fallan por comportamiento.

| # | Prueba | Qué fija | Roja contra `c0b0ad2` porque |
| :--- | :--- | :--- | :--- |
| 1 | `analysis_options.yaml` excluye `build/**` sin tocar lints ni lib, test, tool | Frente 1 | Solo excluye `**/*.g.dart` y `**/*.freezed.dart`. |
| 2 | Ningún Dart de `tool/` importa, exporta ni parte de `build/` | Frente 1 | `tool\t124_main.dart` importa de `build/`. |
| 3 | El banco de T-124 recibe sus entradas y el generador escribe la entrada | Frente 1 | El banco referencia `t124_entradas.dart`. |
| 4 | `-Version` ya no trae `1.0.0.0` por omisión | Frente 2 | `[string]$Version = '1.0.0.0'`. |
| 5 | Con el pubspec del repositorio devuelve su `msix_version` | Frente 2 | No existe `tool/t93_version.ps1` (`CommandNotFoundException`). |
| 6 | Lee `msix_version` sintético y exige `X.Y.Z.W` | Frente 2 | Ídem. |
| 7 | El aviso de descarga no escribe la anulación | E3-01 | 2 movimientos donde deben ser 1. |
| 8 | El aviso de tapa no escribe la anulación | E3-01 | 2 donde deben ser 1. |
| 9 | El formulario de carga bloquea si cierra con él abierto | E3-01 | Abre «Quitar tapa y continuar». |
| 10 | El aviso de carga no deshace los tres movimientos | E3-01 | 6 donde deben ser 3. |
| 11 | «Deshacer conflicto» se deshabilita y no abre el motivo | E3-04 | `onPressed` no es nulo. |
| 12 | `confirmGeometry` reinicia la bandera aunque regrese antes | E3-02 | `lastErrorWasClosedOperation` queda en `true`. |
| 13 | `resolveIdentity` marca el rechazo por operación cerrada | E3-03 | `closedOperation` es `false`. |
| 14 | La página de inicio abre el diálogo de operación cerrada | E3-03 | Aparece un `SnackBar`. |
| 15 | Los temas claro y oscuro normalizan las llaves | 10.183 | `' mxver '` no cae en la ranura 15. |
| 16 | Los comentarios de conteo de `t149_reglas.mjs` dicen lo que corre | 10.183 | Dicen 21 y 25. |
| 17 | `t102` borra su carpeta de `%TEMP%` | Frente 5 | Usa `createTemp` y no borra. |

## Validaciones ejecutadas

Todas entre las 16:39 y las 17:14 del 4-dic, con **un comando de Flutter a la vez** y aviso de `SEMÁFORO:` al abrir y cerrar cada ventana. Registros en `build/t150/` (fuera de Git).

| Validación | Resultado | Registro |
| :--- | :--- | :--- |
| Parser AST real de PowerShell 5.1.26100.9818 sobre `t93_msix.ps1` y `t93_version.ps1` | **0 errores de sintaxis** (775 y 128 tokens), `EXIT_CODE: 0` | `ps-parser.txt` |
| `node --check tool/t149_reglas.mjs` (Node v24.14.0) | **`EXIT_CODE: 0`** | `node-check.txt` |
| El banco de T-124 compila desde `build/t124/t124_main.dart` (`flutter build bundle`) | `EXIT_CODE: 0` | `t124-compila.txt` |
| `flutter analyze --no-pub`, todo el paquete, **en la carpeta** | **`No issues found!`** | `analyze-carpeta.txt` |
| Archivo nuevo solo, tras el cambio | **`+17: All tests passed!`** | `verde-tras-el-cambio.txt` |
| `flutter test --no-pub -r expanded`, **en la carpeta** (17:00:19 → 17:03:40) | **`+2682: All tests passed!`**, 0 fallidas, 0 omitidas | `suite-carpeta.txt` |
| 25 archivos vecinos exigidos, corridos juntos | **`+435: All tests passed!`** | `vecinas-intactas.txt` |
| **Copia limpia:** `flutter pub get --offline --enforce-lockfile` | `EXIT_CODE: 0`; `pubspec.yaml` y `pubspec.lock` idénticos a la base | `pub-get-limpia.txt` |
| **Copia limpia:** `flutter analyze --no-pub` (17:07:22) | **`No issues found!`** (24.1 s) | `analyze-limpia.txt` |
| **Copia limpia:** `flutter test --no-pub -r expanded` (17:07:58 → 17:11:39) | **`+2682: All tests passed!`**, 0 fallidas, 0 omitidas | `suite-limpia.txt` |
| **Rojas de la prueba final contra la base pura `c0b0ad2`** | **`+0 -17`**, 0 errores de compilación | `rojas-contra-base.txt` |
| 16 archivos protegidos, huella LF del árbol contra el blob de `HEAD` | **16 idénticos** | `lineas-y-protegidos.txt` |

**Vecinas corridas juntas (25 archivos):** `t93_msix_config_test`, `t114_tema_cache_test`, `t114_candidata_correccion2_test`, `t114_candidata_correccion3_test`, `t114_paquete_test`, `t114_paquete_correccion_test`, `t115_port_colors_test`, los tres `t131_*`, los catorce de T-147 (`t147_hoja_vacios`, `t147_lector`, `t147_listado`, los cinco `t147e2_*`, los cinco `t147e2b_*` y `t147e3_piloto5_y_cierre`) y `t149_account_admin_test`. Sin cambios en ninguno de esos archivos.

**Cómo se armó la copia limpia (la prueba de fuego de O-143-3).** En `C:\Users\Giova\AppData\Local\Temp\t150-limpia`: `git -c core.autocrlf=false archive c0b0ad2`, encima el diff de los 13 archivos modificados aplicado como parche (para que los finales de línea sean los que Git versionará) y los 2 archivos nuevos. **No se copió nada de `build/`**: la carpeta no existía al correr `analyze` ni al terminar la suite (`build/t124` nunca apareció). La copia de la base pura para las rojas se armó igual, con solo el archivo de pruebas nuevo. Las dos se borraron al cierre, junto con las carpetas temporales de las pruebas.

**Sobre la copia limpia.** Las aceptaciones anteriores tenían que copiar `build/t124/entradas/t124_entradas.dart` a mano para que `analyze` diera cero. Esta vez no hizo falta: es lo que O-143-3 pedía desde 10.119.

**El generador de T-124, ejecutado.** `python -I -X utf8 tool/t124_entradas.py` sobre las dos entradas decodificadas del archivo ya generado (mismos bytes): reprodujo `t124_entradas.dart` con **la misma huella SHA-256 de siempre** (`d4384834…d1162`, la que registró la aceptación de T-147) y escribió el punto de entrada nuevo (`t124-generador.txt`).

## Lo que no se ejecutó

- No se compilaron los bancos reales de Windows, Web ni Android: solo la compilación de kernel del banco, que no toca `build/windows`, `build/web` ni `build/app`.
- No se empaquetó ningún MSIX ni se corrió `tool/t93_msix.ps1` completo (necesita compilación y certificado). De su cambio se probó la función de lectura y la sintaxis.
- No se corrió la batería de `tool/t149_reglas.mjs` contra el emulador: solo cambian dos comentarios.
- Nada de emulador, Firebase, `baystream-privado`, Honor, MSIX instalada, `flutter test --platform chrome` ni corpus real.

## Supuestos y decisiones que conviene revisar

1. **Python.** La luz verde de esta sesión nombraba Flutter, Dart, Node y PowerShell. Corrí Python una sola vez, en modo aislado, para ejecutar el generador de T-124: es el paso 1 de su propio flujo y su único efecto son dos archivos bajo `build/t124/`. Si se prefiere, no vuelve a correrse en esta tarea.
2. **Un registro preliminar.** `rojas-contra-base-1-preliminar.txt` es de una versión anterior del archivo de pruebas, antes de corregir cuatro defectos de mis propios dobles (un doble que no exponía sus operaciones, un `watch` sin cambios en vivo, un `TDT` mal formado y un viewport corto). El rojo que vale es `rojas-contra-base.txt`, con el archivo final contra la base pura.
3. **El reporte expandido no lista todos los archivos.** En la corrida de la suite completa, ese reporte imprimió líneas de 88 de los 198 archivos. Por eso las vecinas se corren aparte y no se cuentan desde el registro de la suite.
4. **Las listas de publicación quedaron desfasadas.** `docs/piloto/PUBLICACION-1.0.2.md`, `1.0.3` y `1.0.4` dicen «`-Version` va siempre: el valor por omisión del script sigue siendo `1.0.0.0`». Son documentos históricos de Yov y no se tocaron; la lista de la `1.0.5` debería decir que ya es opcional.
5. **`tool/t146_oraculo.dart:187`** conserva una nota que nombra «los imports de `tool/t124_main.dart`»: sigue siendo cierta y es de otra tarea.

## Archivos tocados (16 exactos, más este informe)

**Modificados (13):**

```
analysis_options.yaml
lib/core/app.dart
lib/features/vessel/presentation/pages/vessel_overview_page.dart
lib/features/vessel/presentation/providers/discharge_provider.dart
lib/features/vessel/presentation/providers/vessel_providers.dart
lib/features/vessel/presentation/widgets/discharge_controls.dart
lib/features/vessel/presentation/widgets/hatch_operation_controls.dart
lib/features/vessel/presentation/widgets/loading_controls.dart
test/t102_weight_display_test.dart
tool/t124_entradas.py
tool/t124_main.dart
tool/t149_reglas.mjs
tool/t93_msix.ps1
```

**Nuevos (3):**

```
test/t150_deuda_y_p3_test.dart
tool/t93_version.ps1
docs/T150-RESULTADOS.md
```

- **`pubspec.yaml` y `pubspec.lock` no cambian.** Tampoco `lib/main.dart`, `lib/latency_test_screen.dart`, `lib/c3_reconciliation_screen.dart`, `firestore.rules`, las dos propuestas de reglas, `DESIGN.md`, `SPRINT-4.md`, `AGENTS.md`, `CLAUDE.md` ni `.claude/settings.local.json`.
- **Cero `// ignore:` nuevos y cero `SnackBar(` nuevos.**
- Ninguno de los archivos está ignorado por `.gitignore`; no hace falta `git add -f`.
- Fuera de Git: `build/t150/` y `build/t124/t124_main.dart` (generado).

## Bloque de Git para Carlos

```powershell
git add -- analysis_options.yaml
git add -- lib/core/app.dart
git add -- lib/features/vessel/presentation/pages/vessel_overview_page.dart
git add -- lib/features/vessel/presentation/providers/discharge_provider.dart
git add -- lib/features/vessel/presentation/providers/vessel_providers.dart
git add -- lib/features/vessel/presentation/widgets/discharge_controls.dart
git add -- lib/features/vessel/presentation/widgets/hatch_operation_controls.dart
git add -- lib/features/vessel/presentation/widgets/loading_controls.dart
git add -- test/t102_weight_display_test.dart
git add -- test/t150_deuda_y_p3_test.dart
git add -- tool/t124_entradas.py
git add -- tool/t124_main.dart
git add -- tool/t149_reglas.mjs
git add -- tool/t93_msix.ps1
git add -- tool/t93_version.ps1
git add -- docs/T150-RESULTADOS.md
git commit -m "Sprint 4: T-150 deuda tecnica de herramientas y cierre de observaciones P3 (O-143-3, O-128-1, T147-E3 y 10.183)"
git push
```

Quedan fuera, como se pidió: `test/t114_fase3_correccion_test.dart`, `windows/flutter/*` y `build/t150/`.

## En tres líneas

1. **O-143-3 cerrado:** `analysis_options.yaml` excluye `build/**` sin relajar nada, y el banco de T-124 ya no importa archivos generados: el generador escribe también su punto de entrada, así que una copia limpia analiza en cero y pasa la suite completa sin copiar `build/t124/`.
2. **O-128-1 y las seis observaciones P3 cerradas:** `t93_msix.ps1` lee `msix_version` del pubspec cuando no recibe `-Version`; los «Deshacer» y el formulario de carga ya respetan el cierre que conoce el motor, la bandera de último error no se pega, el homónimo cerrado abre diálogo, «Deshacer conflicto» se deshabilita, el tema normaliza llaves y los comentarios de `t149_reglas.mjs` dicen 23 y 30.
3. **Evidencia:** 17 pruebas nuevas rojas contra `c0b0ad2` y verdes después; `analyze` en `No issues found!` y **`+2682: All tests passed!`** en la carpeta y en copia limpia; parser de PowerShell en 0 errores y `node --check` en 0.

## Mensaje para Yov

> Yov: T-150 entregada en `C:\Proyectos\baystream-rediseno` sobre `c0b0ad2` (10.185, piso 2665). Informe en `docs/T150-RESULTADOS.md`, evidencia en `build/t150/`.
>
> **Qué cerró.** (1) O-143-3: `build/**` excluido del análisis sin tocar un lint, y `tool/` ya no depende de `build/`: `tool/t124_entradas.py` ahora escribe también el punto de entrada `build/t124/t124_main.dart`, que es el que se compila. (2) O-128-1: sin `-Version`, `tool/t93_msix.ps1` lee `msix_version` del pubspec con formato `X.Y.Z.W` exigido y mensaje claro si falta o no coincide. (3) Las cuatro P3 de T-147 E3 y los dos P3 de T-115 E1. (4) `t102` ya no deja carpetas en `%TEMP%` (había 65).
>
> **Evidencia.** 17 pruebas nuevas en `test/t150_deuda_y_p3_test.dart`: `+0 -17` contra la base pura, por comportamiento y sin errores de compilación, y `+17` en HEAD. `flutter analyze --no-pub` en `No issues found!` y suite **`+2682: All tests passed!`** (2665 + 17, 0 omitidas) en la carpeta y en copia limpia en `%TEMP%` armada **sin copiar `build/t124/`**. Vecinas exigidas corridas juntas: 25 archivos, `+435`. Parser AST de PowerShell: 0 errores en `t93_msix.ps1` y en el nuevo `t93_version.ps1`. `node --check`: 0. Banco de T-124 compilando desde el punto de entrada generado. `pubspec.*`, congelados y 16 protegidos con huella idéntica a `HEAD`.
>
> **Para tu revisión.** (a) Corrí Python una vez, aislado, para ejecutar el generador de T-124; no estaba en la luz verde. (b) Para E3-01, `appendMovement` recibe opcionalmente el `ProviderContainer` de la app, porque los callbacks del aviso no pueden usar `ref`; solo consulta el estado del motor si esos proveedores ya están vivos. (c) No agregué cotejo entre `msix_version` y `version:` en el script; ya lo exige `t93_msix_config_test`. (d) Las listas `PUBLICACION-1.0.2/3/4.md` siguen diciendo que la omisión de `-Version` es `1.0.0.0`; conviene corregirlo en la lista de la `1.0.5`. (e) La prueba de `t102` ya no imprime la ruta de su PDF, porque lo borra al terminar.
>
> `pubspec.*`, reglas de Firestore, `lib/main.dart`, H5 y `DESIGN.md` intactos. Cero `// ignore:` y cero `SnackBar(` nuevos. Bloque de Git para Carlos en el informe, 16 rutas explícitas.

**ALTO: Yov revisa y pasa a aceptación**

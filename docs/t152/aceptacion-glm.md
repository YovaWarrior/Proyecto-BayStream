# Aceptación independiente · T-152 (RNF-005, O-143-2 y O-134-2)

- **Fecha:** 2026-12-08
- **Auditor:** Capitán Codex (GLM-5.3-Flash) · revisión independiente de solo lectura sobre el producto
- **Repositorio de auditoría:** `C:\Proyectos\baystream-qa-r4` (detached `HEAD` alineado a `origin/sprint-4`)
- **Commit auditado (`HEAD`):** `38d04db87f7e8089e895738814a632923f19135b` (*Sprint 4: decision 10.196, cierre T-152 fase 2 bis y pase a aceptacion independiente*)
- **Base previa a T-152:** `ac6f0ea` (12 commits en `ac6f0ea..HEAD`; 87 archivos tocados, +4398 / −446 líneas)
- **Referencia histórica para censo T-112:** `5406e20` (`lib/` extraído en `%TEMP%\t152-acc\antes-5406e20`)
- **Copia limpia de verificación:** `C:\Users\Giova\AppData\Local\Temp\t152-acc\limpia` (extraída vía `git archive HEAD`, sin `build/` ni `.dart_tool/`)

---

## Dictamen explícito

**PASA**

Los seis bloques exigidos por la aceptación independiente de T-152 cumplen sus criterios con evidencia reproducible sobre copia limpia de `HEAD`. No se encontraron hallazgos bloqueantes (**P1 = 0**) ni defectos mayores (**P2 = 0**). Se dejan registradas dos observaciones informativas menores (**P3 = 2**) sin impacto sobre el cierre de T-152.

---

## Resumen ejecutivo de corridas

| # | Bloque auditado | Criterio requerido | Resultado obtenido | Estado |
|---|---|---|---|---|
| 1 | Alcance y archivos protegidos vs `ac6f0ea` | SHA-256 idéntico en 7 archivos; 0 `// ignore:` y 0 `SnackBar(` nuevos en `lib/` | 7/7 SHA-256 idénticos (`ac6f0ea == HEAD == árbol LF`); 0 `// ignore:` nuevos (total 0); 0 `SnackBar(` nuevos (total 52) | **CUMPLE** |
| 2 | Copia limpia de `HEAD` (`pub get`, `analyze`, `test`) | `No issues found!`; `+2724: All tests passed!` (0 fallidas, 0 omitidas) en una sola corrida | `Got dependencies!`; `No issues found!` (45.2 s); `07:56 +2724: All tests passed!` | **CUMPLE** |
| 3 | RNF-005 · Capas y prueba de guarda | `Violaciones: 0` (incluyendo `di/`); 2 pruebas negativas fallan en `test/t152_capas_guard_test.dart` | `Violaciones: 0` (225 archivos, 0 informativas Hive/Firebase); ambas pruebas negativas fallaron (rc 1) con la regla exacta y pasaron tras revertir | **CUMPLE** |
| 4 | RNF-005 · Documentación (regla D7) | 4 pasos `tool/t99_documentacion.dart` → `≥ 92.84 %`, 0 sin documentar en `domain/` y `data/`; 15 `///` con sustancia | **92.84 %** (922 totales, 66 sin documentar; 0 en `domain/`, 0 en `data/`, 0 en `di/`); 15/15 comentarios con sustancia técnica real | **CUMPLE** |
| 5 | O-143-2 · Censo T-112 (sin `-X utf8`) | rc 0, 7 artefactos, 0 sin decisión, 0 claves muertas, idioma (a) 100 %, M3 limpio, mensajes 326/326 (318 + 8) | **rc 0**, `en_verde: true`, 7 artefactos + `huellas.json`, 0 sin decisión, 0 claves muertas, 2517/2517 español (100 %), M3 limpio, **326/326** (318 + 8) | **CUMPLE** |
| 6 | O-134-2 · Android Debug (`debug` / `profile` / `release`) | HTTP sin cifrar solo para `10.0.2.2` y `127.0.0.1` en `debug`; `profile` y `release` sin heredar atributo ni XML | Confirmado en fuentes y en artefactos mezclados por Gradle (`BUILD SUCCESSFUL in 12m 41s`): solo `debug` incluye `networkSecurityConfig` y el XML | **CUMPLE** |

---

## Evidencia detallada por bloque

### 1. Alcance y archivos protegidos (`ac6f0ea..HEAD`)

Verificación criptográfica (SHA-256 sobre el blob de Git en `ac6f0ea`, el blob de Git en `HEAD` y el archivo del árbol de trabajo normalizado a LF —el checkout de Windows usa CRLF por `core.autocrlf`):

| Archivo protegido | SHA-256 (`ac6f0ea` = `HEAD` = árbol LF) | Tamaño (bytes LF) | Diferencia |
|---|---|---|---|
| `pubspec.yaml` | `75070343216806a0225421a70c671699978bafc7db6c16e5d83d637329d518f5` | 5318 | Ninguna |
| `pubspec.lock` | `f45cee7bb2a5edec9c427cd8008dee6a5717ffe52fc503999fac37342600010b` | 26443 | Ninguna |
| `lib/main.dart` | `c5189b1d8711837a05c68306d424c9fdbcc977ba3bbb6c823089ffe4ca5339d5` | 2661 | Ninguna |
| `lib/latency_test_screen.dart` | `599310db13a713e82fc0d6a411be2d7757cbc2b803d772c1caa16c471725cdff` | 6836 | Ninguna |
| `lib/c3_reconciliation_screen.dart` | `3af478364a8c5386e1f921e0142dc4f847594beca00b6743563cb09a8a4112a5` | 10849 | Ninguna |
| `analysis_options.yaml` | `f8b45363971ab9dd97909291a68cbd0d276f19cbbe38fbda5a38df31d7651966` | 1345 | Ninguna |
| `docs/T149-firestore.rules.propuesta` | `4bbcbd282f43d4aa92f6156ce019cc17967e3c5e75a7cc471b7933eb93fd44a3` | 29406 | Ninguna |

- `git diff --stat ac6f0ea..HEAD` sobre los 7 archivos devolvió vacío.
- Revisión de supresiones y `SnackBar(` manuales en `lib/`:
  - Líneas añadidas en `ac6f0ea..HEAD` con `// ignore:` o `// ignore_for_file:`: **0** (conteo total en `lib/`: 0 en `ac6f0ea`, 0 en `HEAD`).
  - Líneas añadidas en `ac6f0ea..HEAD` con `SnackBar(`: **0** (conteo total en `lib/`: 52 en `ac6f0ea`, 52 en `HEAD`, sin nuevas construcciones manuales).

---

### 2. Copia limpia de `HEAD` (sin `build/`)

Extracción con `git archive HEAD | tar -x -C "$TEMP/t152-acc/limpia"` (verificado sin carpetas `build/` ni `.dart_tool/` previas). Ejecución secuencial bajo `SEMÁFORO`:

1. `flutter pub get`: completado con `Got dependencies!` (rc 0).
2. `flutter analyze --no-pub`: `Analyzing limpia... No issues found! (ran in 45.2s)` (rc 0).
3. `flutter test --reporter=compact`: `07:56 +2724: All tests passed!` (rc 0; 2724 aprobadas, 0 fallidas, 0 omitidas en una sola corrida).

---

### 3. RNF-005 · Capas y prueba de guarda

1. **Instrumento `tool/t99_capas.dart`** ejecutado sobre la copia limpia (`dart tool/t99_capas.dart . C:/Users/Giova/AppData/Local/Temp/t152-acc/capas-out`):
   - `Capas: 225 archivos de lib/ (otra 55, datos 31, di 1, dominio 56, presentacion 82).`
   - `Violaciones: 0 (); informativas Hive/Firebase en dominio: 0.`
   - Confirmada la regla 3 (`3 · di → presentación`) en `tool/t99_capas.dart:81-85` y el módulo único de composición en `lib/features/vessel/di/composicion.dart`.
2. **Pruebas negativas en la copia limpia** (sin tocar el repositorio):
   - **Negativa 1 (`presentation/` → `data/`):** se inyectó `import '../../data/services/baplie_parser_service.dart';` al inicio de `lib/features/vessel/presentation/providers/vessel_providers.dart` en la copia limpia y se corrió `flutter test --no-pub test/t152_capas_guard_test.dart`.
     - **Resultado:** falló con **rc 1** (`+0 -1: Some tests failed.`), reportando:
       `lib/features/vessel/presentation/providers/vessel_providers.dart:1 · 2 · presentación → datos · ../../data/services/baplie_parser_service.dart`
     - Archivo revertido inmediatamente desde respaldo.
   - **Negativa 2 (`di/` → `presentation/`):** se inyectó `import '../presentation/providers/vessel_providers.dart';` al inicio de `lib/features/vessel/di/composicion.dart` en la copia limpia y se corrió `flutter test --no-pub test/t152_capas_guard_test.dart`.
     - **Resultado:** falló con **rc 1** (`+0 -1: Some tests failed.`), reportando:
       `lib/features/vessel/di/composicion.dart:1 · 3 · di → presentación · ../presentation/providers/vessel_providers.dart`
     - Archivo revertido inmediatamente desde respaldo.
   - **Comprobación post-reversión:** `flutter test --no-pub test/t152_capas_guard_test.dart` → `+1: All tests passed!` (rc 0).

---

### 4. RNF-005 · Documentación (regla D7)

Ejecución de los 4 pasos de `tool/t99_documentacion.dart` sobre la copia limpia (cada comando Dart bajo `SEMÁFORO`):

1. `dart tool/t99_documentacion.dart preparar . C:/Users/Giova/AppData/Local/Temp/t152-acc/docs-work` → copias `con-docs` y `sin-docs` generadas.
2. `dart analyze --format=machine lib > analisis.txt` en `con-docs` → rc 0, 1198 líneas, 0 stderr.
3. `dart analyze --format=machine lib > analisis.txt` en `sin-docs` → rc 0, 3493 líneas, 0 stderr.
4. `dart tool/t99_documentacion.dart resumir .../docs-work .../docs-out`:
   - `Señaladas: 3493 sin documentación posible, 1198 con la documentación actual (0 fuera del denominador).`
   - `Clases y métodos (5.1 a): 922, sin documentar 66, cobertura 92.84 %.` (exacto en JSON: `92.84164859002169 %`).
   - Lectura alternativa con funciones de nivel superior: 1091 totales, 85 sin documentar, `92.21 %`.

Desglose de elementos sin documentar (denominador 5.1 a) verificado desde `documentacion_por_archivo.csv`:
- `domain/`: **0 archivos, 0 elementos**
- `data/`: **0 archivos, 0 elementos**
- `di/`: **0 archivos, 0 elementos**
- `presentation/`: 20 archivos, 61 elementos
- `otra`: 5 archivos, 5 elementos (`lib/c3_reconciliation_screen.dart` [1, H5 congelado], `lib/latency_test_screen.dart` [1, H5 congelado], `lib/core/app.dart` [1], `lib/core/design/bs_iconos.dart` [1], `lib/core/utils/iso_coordinate_parser.dart` [1]).

#### Muestra independiente de 15 comentarios `///` en `domain/` y `data/`

De los 208 bloques `///` añadidos (947 líneas `///` en 56 archivos de `domain/` y `data/` en `ac6f0ea..HEAD`), se auditó una muestra estratificada de 15 comentarios repartidos en los 6 subgrupos (`domain/entities`, `domain/repositories`, `domain/services`, `data/datasources`, `data/repositories`, `data/services`):

| # | Subcapa | Archivo y línea | Declaración | Evaluación de sustancia técnica |
|---|---|---|---|---|
| 1 | `domain/entities` | `lib/features/vessel/domain/entities/export_list.dart:52` | `CodeEquivalences.remove` | Precisa inmutabilidad e idempotencia cuando el código no existe. |
| 2 | `domain/entities` | `lib/features/vessel/domain/entities/operation.dart:158` | `class OperationSource` | Explica función de huella contra el manifiesto al descargar y semántica de revisiones/viajes. |
| 3 | `domain/entities` | `lib/features/vessel/domain/entities/vessel_geometry.dart:275` | `VesselGeometry.copyWith` | Documenta la excepción semántica de `null` en las dos filas centrales («sin fila central»). |
| 4 | `domain/repositories` | `lib/features/vessel/domain/repositories/local_vessel_repository.dart:70` | `saveCodeEquivalences` | Conciso y explícito sobre la semántica de reemplazo completo. |
| 5 | `domain/repositories` | `lib/features/vessel/domain/repositories/session_repository.dart:117` | `signIn` | Especifica contrato de error (`Left(ServerFailure)` con código) y efecto secundario en copia local. |
| 6 | `domain/services` | `lib/features/vessel/domain/services/container_stacking_validator.dart:12` | `validate` | Detalla alcance exacto de la regla (solo carga inmediatamente inferior, sin duplicar avisos, excluye sin posición/fuera de geometría). |
| 7 | `domain/services` | `lib/features/vessel/domain/services/discharge_progress.dart:140` | `class BayDischargePending` | Explica acumulación durante el recorrido, lectura posterior y formato de `[label]` a dos dígitos. |
| 8 | `domain/services` | `lib/features/vessel/domain/services/loading_operation.dart:245` | `slots` | Enumera los criterios de elegibilidad del vacío y el ordenamiento (`[selectedBay]` primero, luego posición). |
| 9 | `domain/services` | `lib/features/vessel/domain/services/segregation_rules.dart:3` | `enum SegregationCode` | Mapea los códigos a la tabla IMDG 42-24 (`X`, niveles 1–4, `*`) y delimita lo que BayStream no resuelve. |
| 10 | `data/datasources` | `lib/features/vessel/data/datasources/hive_movement_data_source.dart:153` | `deleteOperation` | Aclara borrado solo local (sin tocar movimientos ni nube), idempotencia y serialización en cola de escritura. |
| 11 | `data/datasources` | `lib/features/vessel/data/datasources/hive_vessel_data_source.dart:203` | `saveCodeEquivalences` | Indica formato JSON, destino (ajustes del dispositivo) y reemplazo. |
| 12 | `data/repositories` | `lib/features/vessel/data/repositories/firebase_session_repository.dart:20` | `write` | Define con claridad el efecto de pasar `null` (borrar copia local). |
| 13 | `data/repositories` | `lib/features/vessel/data/repositories/local_vessel_repository_impl.dart:12` | `class LocalVesselRepositoryImpl` | Documenta `_guard`, las 4 reglas adicionales de `saveProfile` (tapas, cola anti-homónimos, confirmación, fallo de lectura) y `close`. |
| 14 | `data/repositories` | `lib/features/vessel/data/repositories/sync_engine.dart:71` | `authorizationOf` | Explica los 4 estados de `[RemoteAuthorization]` y el comportamiento conservador ante `unknown`. |
| 15 | `data/services` | `lib/features/vessel/data/services/pdf_report_service.dart:23` | `generate` | Justifica la asincronía (carga de fuentes Roboto), estructura del documento y formateo con `voyageNumberLabel`. |

**Conclusión de la muestra:** 15/15 comentarios aportan sustancia técnica real (invariantes, efectos secundarios, casos borde, contratos de error o reglas del dominio marítimo); 0 comentarios de relleno.

---

### 5. O-143-2 · Censo T-112

Ejecución sin `-X utf8` y limpiando explícitamente `PYTHONUTF8` y `PYTHONIOENCODING` en consola Windows `cp1252`:

```bash
env -u PYTHONUTF8 -u PYTHONIOENCODING python -I tool/t112_censos.py . \
  "C:/Users/Giova/AppData/Local/Temp/t152-acc/censo-out" \
  --antes "C:/Users/Giova/AppData/Local/Temp/t152-acc/antes-5406e20"
```

- **Código de salida:** `0` (`en_verde: true`). Se comprobó empíricamente que la consola usa `cp1252` (un comando `python -I -c` sin `reconfigure` falló con `UnicodeEncodeError` al imprimir `→`), confirmando que `flujo.reconfigure(encoding='utf-8')` en `tool/t112_censos.py:853-857` resuelve la ejecución sin `-X utf8`.
- **Artefactos generados:** los 7 archivos del censo (`envolturas.csv`, `framework.csv`, `idioma.csv`, `material3.csv`, `mensajes.csv`, `resumen.json`, `tablas.md`) más `huellas.json` con los SHA-256 de los 7.
- **Decisiones y anclas:** 0 cadenas sin decisión (`PENDIENTE`), 0 claves muertas (248 anclas de idioma vivas).
- **Idioma (a):** 8476 cadenas analizadas, 2646 visibles: **2517 en español** + 129 sin idioma (siglas, nombres o unidades), **0 en inglés o mixtas** (**100 % en (a)**); 20 textos del framework en español.
- **Material 3:** 303 controles incluidos, 18 excluidos, **0 excepciones**, **0 con color fijo**, **0 sin pantalla** (16 con color por variable sin resolver estáticamente; ver P3-2).
- **Mensajes:** **326/326 cubiertos** (`causa_y_accion_estricto = 318` + `declarados = 8`; 0 sin declarar; 17/17 de parseo EDIFACT con segmento; 39 envolturas; 1 retirado `M117`).
  - Los 8 mensajes declarados verificados en `mensajes.csv`:
    - *Aviso de estado sin acción propio (6):* `M302`, `M315`, `M316`, `M318`, `M326`, `M327`.
    - *Aviso con la acción en pantalla (2):* `M306`, `M312`.

---

### 6. O-134-2 · Android Debug

1. **Inspección de fuentes:**
   - `android/app/src/debug/AndroidManifest.xml:14` declara `<application android:networkSecurityConfig="@xml/network_security_config"/>` únicamente bajo `src/debug/`.
   - `android/app/src/debug/res/xml/network_security_config.xml:9-14` define un único `<domain-config cleartextTrafficPermitted="true">` con lista cerrada de dos hosts locales:
     - `<domain includeSubdomains="false">10.0.2.2</domain>`
     - `<domain includeSubdomains="false">127.0.0.1</domain>`
   - `android/app/src/main/AndroidManifest.xml` y `android/app/src/profile/AndroidManifest.xml` no referencian `networkSecurityConfig` ni `usesCleartextTraffic`; no existe `src/release/`.

2. **Verificación en artefactos mezclados por Gradle (copia limpia):**
   Se ejecutaron bajo `SEMÁFORO` las tareas `:app:processDebugMainManifest`, `:app:processProfileMainManifest`, `:app:processReleaseMainManifest`, `:app:mergeDebugResources`, `:app:mergeProfileResources` y `:app:mergeReleaseResources` (`BUILD SUCCESSFUL in 12m 41s`). Resultados sobre `build/app/intermediates/`:

| Variante | `targetSdkVersion` | `android:networkSecurityConfig` en manifiesto mezclado | `android:usesCleartextTraffic` | Recurso `network_security_config` en `merged_res` |
|---|---|---|---|---|
| `debug` | `36` | **Sí** (`@xml/network_security_config`) | No | **Sí** (`xml_network_security_config.xml.flat`) |
| `profile` | `36` | **No** | No | **No** (0 coincidencias) |
| `release` | `36` | **No** | No | **No** (0 coincidencias) |

Con `targetSdkVersion="36"` y sin configuración de red alternativa ni `usesCleartextTraffic`, `profile` y `release` conservan intacta la política por omisión de Android (solo HTTPS).

---

## Hallazgos clasificados

### P1 — Bloqueantes
- Ninguno.

### P2 — Mayores
- Ninguno.

### P3 — Informativos / Menores (no bloqueantes)
1. **P3-1 · Validación temprana de `--antes` en `tool/t112_censos.py`:** si se pasa `--antes` apuntando a la subcarpeta `lib/` en lugar de la raíz que contiene `lib/`, `anclas_de_t98` produce un diccionario vacío y el script falla más adelante con `REANCLADAS apunta a un ancla que no sale de la referencia: ...`. Aunque `--help` documenta correctamente que espera la raíz con `lib/`, validar `(antes / 'lib').is_dir()` al inicio daría un error más claro en usos futuros.
2. **P3-2 · Seguimiento de `color_por_variable_sin_resolver` en el censo Material 3:** el resumen reporta 16 controles con color proveniente de variable no resuelta estáticamente por el analizador léxico (con 0 colores fijos, 0 excepciones y 0 sin pantalla). Conviene mantener la cifra visible en corridas futuras para evitar regresiones encubiertas, sin que afecte el cierre en verde de T-152.

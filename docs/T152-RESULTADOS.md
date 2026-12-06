# T-152 · Fase 1 · Diagnóstico y propuesta de arquitectura

**RNF-005** (capas y documentación) · **O-143-2** (censo de cadenas de T-112) · **O-134-2** (red
sin cifrar solo en debug de Android)

- **Fecha:** 6-dic de 2026. **Punta:** `eef07c3`, la decisión `10.193`, piso `2722`.
- **Qué es:** diagnóstico **sin código**. El único archivo que cambia es este. No se tocó `lib/`,
  `test/`, `tool/`, `android/`, `windows/`, `web/`, `pubspec.*`, `DESIGN.md` ni
  `docs/T149-firestore.rules.propuesta`; no hubo commits, compilaciones de distribución, Firebase
  ni el Honor.
- **Qué trae:** las mediciones de los tres instrumentos sobre el árbol de hoy, más dos corridas
  aparte en `%TEMP%` (un ensayo del censo y un ensayo de Android) que **no son cifra oficial**.
- **Cómo leerlo:** **medido** salió de un instrumento en esta fase; **leído** está en el código,
  con archivo y línea; **deducido** es lo que el código hace prever y nadie ha medido;
  **ensayo** es una corrida en `%TEMP%` que reemplaza lo que el instrumento oficial todavía no
  puede producir.

**En cuatro líneas:**

- **Capas.** Hay **15 violaciones**, todas de presentación → datos, en 9 archivos (T-99 midió 11).
  Una sola causa: el cableado de implementaciones vive en la presentación. Se cierra con un
  módulo de composición y sin tocar ninguna prueba.
- **Documentación.** **70.39 %** (922 clases y métodos públicos, 273 sin documentar; T-99 midió
  59.02 %). Para llegar al 80 % faltan 89; propongo llegar al 92.8 %.
- **Censo.** Se detiene con **662 cadenas sin decisión** y además **decide mal sin avisar**: 27
  de sus 36 claves por línea ya no caen sobre su cadena. No es solo ponerse al día: el instrumento
  necesita dejar de depender de números de línea.
- **Android.** Hoy el HTTP sin cifrar está bloqueado en las tres variantes. La configuración
  propuesta, ensayada en una copia, deja a `profile` y `release` **idénticos byte a byte**.
- **Para decidir:** D1 a D17, en la sección 5. Cada una trae mi recomendación.

---

## 0. Línea base comprobada

### 0.1 El árbol medido

- **HEAD:** `eef07c3` («Sprint 4: decision 10.193, apertura Bloque 3 (T-152 a T-154)»), rama
  `sprint-4`, carpeta `C:\Proyectos\baystream-rediseno`.
- **Es la base de la 10.193.** Entre `ac6f0ea` y `eef07c3`, `lib/`, `tool/`, `android/`,
  `pubspec.yaml`, `pubspec.lock` y `analysis_options.yaml` son idénticos (leído con
  `git diff --stat`; solo cambia `SPRINT-4.md`, +13 líneas).
- **El árbol de trabajo coincide con HEAD en todo lo medido.** `git diff` sobre `lib`, `tool`,
  `android`, `pubspec.*`, `analysis_options.yaml`, `web`, `windows/runner` e `integration_test`
  no devuelve ninguna diferencia. Git marca como modificados cuatro archivos que no son de esta
  tarea y no toqué (`test/t114_fase3_correccion_test.dart` y los tres
  `windows/flutter/generated_*`), pero `git diff --name-only` no muestra contenido distinto en
  ellos: solo el aviso de finales de línea (LF contra CRLF).
- **Entorno:** Flutter 3.38.9 (Dart 3.10.8), Python 3.14.3, Gradle 8.14, Android Gradle Plugin
  8.11.1, Java 21.0.12.1. Corridas entre las 15:29 y las 15:50.

### 0.2 Cómo se corrió cada instrumento

El encargo nombraba los comandos «a secas». Los tres instrumentos exigen argumentos, así que corrí
la forma que cada uno documenta en su cabecera. Estas son las diferencias:

| Instrumento | Decía el encargo | Lo que corrí | Por qué |
|---|---|---|---|
| `t99_capas.dart` | `dart run tool/t99_capas.dart` | `dart tool/t99_capas.dart . %TEMP%\t152\capas` | Exige dos argumentos (raíz y salida en `%TEMP%`); sin ellos sale con código 64. Usé `dart <archivo>`, la forma de su cabecera, y no `dart run`, que puede disparar un `pub get` implícito y tocar `pubspec.lock`. |
| `t99_documentacion.dart` | `dart run tool/t99_documentacion.dart` | Sus cuatro pasos: `preparar`, un `dart analyze --format=machine lib` en `con-docs`, otro en `sin-docs`, y `resumir` | No tiene un solo paso. En los dos `analyze` usé `--cache=<carpeta nueva>`, por la regla de 10.141 (O-146-1). Después repetí los dos con el comando documentado, sin `--cache`: **idénticos byte a byte**. |
| `t112_censos.py` | `python tool/t112_censos.py` | `python -I -X utf8 tool/t112_censos.py . %TEMP%\t152\censos --antes %TEMP%\t152\head` | `--antes` es obligatorio y pide el `lib/` de `5406e20`: lo exporté con `git archive` (155 archivos, consulta de solo lectura). `-X utf8` porque sin eso el script se cae (0.3). |

Cada comando de Dart corrió solo, bajo `SEMÁFORO: ABRO` / `SEMÁFORO: CIERRO`.

### 0.3 Resultados exactos

**1 · Capas** (`dart tool/t99_capas.dart . %TEMP%\t152\capas`, rc 0, 15:29):

```
Capas: 223 archivos de lib/ (otra 55, datos 31, dominio 55, presentacion 82).
Violaciones: 15 (2 · presentación → datos: 15); informativas Hive/Firebase en dominio: 0.
```

Un conteo independiente por `grep` de las importaciones de `data/` desde
`lib/features/*/presentation/` da **las mismas 15**. La regla 1 (dominio) da 0.

**2 · Documentación** (los cuatro pasos, rc 0 en todos):

```
Copias listas en C:/Users/Giova/AppData/Local/Temp/t152/documentacion (con-docs y sin-docs).
Señaladas: 3490 sin documentación posible, 1405 con la documentación actual (0 fuera del denominador).
Clases y métodos (5.1 a): 922, sin documentar 273, cobertura 70.39 %.
```

`con-docs` dio 1405 señales y `sin-docs` 3490, todas `PUBLIC_MEMBER_API_DOCS`. La repetición con
la caché compartida dio 1405 y 3490, con los archivos idénticos byte a byte.

**3 · Censo de T-112.** Con la invocación documentada (`python -I`, sin `-X utf8`):

```
PENDIENTE lib/core/design/componentes/bs_barra_de_magnitud.dart:35: contenedor
… (626 líneas PENDIENTE)
  File "C:\Proyectos\baystream-rediseno\tool\t112_censos.py", line 451, in main
UnicodeEncodeError: 'charmap' codec can't encode character '\u2011' in position 80
```

Sale con rc 1 **antes del renglón del total**: imprime 626 y se cae al imprimir la 627.ª, que
lleva un guion inseparable (`re‑estibas`, `U+2011`) que la consola (cp1252) no puede escribir.
Quien lo cuente a ojo se queda en 626 y son más. Con `-X utf8` (rc 1):

```
… (662 líneas PENDIENTE)
662 cadenas sin decisión
```

En los dos casos la carpeta de salida queda **vacía**: el censo se frena antes de los tres
recuentos y no escribe ni un CSV. No hay, por tanto, cifra oficial de idioma, Material 3 ni
mensajes para el árbol de hoy.

### 0.4 Lo que no se hizo en la Fase 1

- **No corrí la suite.** No cambió ningún archivo de código, y el piso `2722` es el que dejaron
  escrita las decisiones 10.191 y 10.193. La Fase 2 sí lo corre (sección 4).
- **No compilé Dart para Android.** El ensayo de la sección 3 solo mezcla manifiestos y recursos.
- **No abrí el Honor, los emuladores ni Firebase.**

### 0.5 Dónde quedó la evidencia

Todo en `C:\Users\Giova\AppData\Local\Temp\t152\`, fuera del repositorio:

| Carpeta | Qué hay |
|---|---|
| `capas\` | `capas.json` y `capas.csv` del instrumento de capas |
| `documentacion\` y `documentacion-resumen\` | Las dos copias, los dos análisis y el resumen, con `documentacion_por_archivo.csv` y `documentacion_detalle.csv` |
| `head\` | El `lib/` de `5406e20`, referencia de `--antes` |
| `censo-oficial.txt`, `censo-oficial-utf8.txt` | Las dos corridas del censo oficial |
| `ensayo\` con `ensayo_censo.py` | El ensayo del censo: `pendientes.csv`, `material3_ensayo.csv`, `mensajes_faltantes.csv` y `resumen_ensayo.json` |
| `android-copia\` | La copia del proyecto Android y `evidencia\`, con la línea base y el resultado con el cambio |

---

## 1. RNF-005 · Mantenibilidad

### 1.1 Capas: las 15 violaciones, una por una

Todas son de la regla 2 (la presentación no importa la capa de datos). Las rutas están bajo
`lib/features/vessel/presentation/`; «usa» es la línea donde aparece el símbolo de datos.

| # | Archivo | Línea | Import infractor | Usa | Sitio | Entró con |
|---|---|---|---|---|---|---|
| 1 | `providers/vessel_providers.dart` | 8 | `../../data/repositories/vessel_repository_impl.dart` | `VesselRepositoryImpl(` en :59 | `vesselRepositoryProvider` | T-99 (ya estaba) |
| 2 | `providers/vessel_providers.dart` | 9 | `../../data/services/baplie_parser_service.dart` | el tipo en :52 y `BaplieParserService()` en :53 | `baplieParserServiceProvider` | T-99 (ya estaba) |
| 3 | `providers/vessel_providers.dart` | 21 | `../../data/repositories/local_vessel_repository_factory.dart` | `openLocalVesselRepository()` en :32 | `localVesselRepositoryProvider` | T-99 (ya estaba) |
| 4 | `providers/movement_log_provider.dart` | 5 | `…/data/repositories/local_vessel_repository_factory.dart` | `openMovementLogRepository()` en :17 | `movementLogRepositoryProvider` | T-99 (ya estaba) |
| 5 | `providers/sync_providers.dart` | 5 | `…/data/repositories/operation_sync_factory.dart` | `openSessionRepository()` en :18, `openOperationSync(` en :48, `cloudAvailable` en :102 | `sessionRepositoryProvider`, `operationSyncProvider`, `syncStatusProvider` | T-99 (ya estaba) |
| 6 | `providers/export_list_providers.dart` | 7 | `…/data/repositories/export_list_repository_impl.dart` | `const ExportListRepositoryImpl()` en :21 | `exportListRepositoryProvider` | T-99 (ya estaba) |
| 7 | `providers/voice_recognizer_provider.dart` | 4 | `…/data/services/browser_voice_support.dart` | `browserVoiceSupported` en :14 | `voiceRecognizerProvider` | T-99 (ya estaba) |
| 8 | `providers/voice_recognizer_provider.dart` | 5 | `…/data/services/speech_to_text_recognizer.dart` | `SpeechToTextRecognizer(` en :10 | `voiceRecognizerProvider` | T-99 (ya estaba) |
| 9 | `pages/departure_baplie_page.dart` | 6 | `…/data/repositories/departure_export_repository_impl.dart` | `const DepartureExportRepositoryImpl()` en :23 | `departureExportRepositoryProvider` (:22) | T-99 (ya estaba) |
| 10 | `pages/vessel_overview_page.dart` | 12 | `…/data/services/export_service.dart` | `const ExportService().saveVoyage(` en :834 | `_exportVoyage` | T-99 (ya estaba) |
| 11 | `pages/vessel_overview_page.dart` | 13 | `…/data/services/pdf_report_service.dart` | `const PdfReportService().generate(` en :828 | `_exportVoyage` | T-99 (ya estaba) |
| 12 | `providers/account_admin_providers.dart` | 5 | `…/data/repositories/firestore_account_admin_repository.dart` | `const LocalOnlyAccountAdminRepository()` en :18 y :20 | `accountAdminRepositoryProvider` | **T-149 (nueva)** |
| 13 | `providers/account_admin_providers.dart` | 6 | `…/data/repositories/operation_sync_factory.dart` | `openAccountAdminRepository(` en :21 | `accountAdminRepositoryProvider` | **T-149 (nueva)** |
| 14 | `providers/port_colors_providers.dart` | 5 | `…/data/repositories/firestore_port_colors_repository.dart` | `const LocalOnlyPortColorsRepository()` en :19 y :21 | `portColorsRepositoryProvider` | **T-115 (nueva)** |
| 15 | `providers/port_colors_providers.dart` | 6 | `…/data/repositories/operation_sync_factory.dart` | `openPortColorsRepository(` en :23 | `portColorsRepositoryProvider` | **T-115 (nueva)** |

**Desde T-99.** `docs/T99-RESULTADOS.md` anotó 11 violaciones en 7 archivos, con este mismo
reparto. Las 4 nuevas son de T-115 y T-149 y repiten el patrón: cada tarea que agrega un repositorio
lo cablea en `presentation/providers`, y nada se lo impide (la suite no mira esto).

### 1.2 Capas: causa raíz

**No hay una raíz de composición fuera de `lib/main.dart`.** Leído:

- `lib/main.dart:41-45` solo crea el `ProviderScope` con `BayStreamApp`, y ese archivo no se
  puede tocar. No existe `lib/core/di/` ni ninguna carpeta de inyección de dependencias.
- Con Riverpod, el proveedor que necesita una implementación la construye él mismo. Y como los
  proveedores viven en `presentation/providers/`, la presentación termina importando `data/`.

Por eso **13 de las 15 importaciones corresponden a 11 proveedores de cableado**, cuyo único uso
de datos es instanciar una implementación detrás de un contrato del dominio. Las otras **2 son
peores**: construcciones directas dentro de un método de una pantalla (`vessel_overview_page.dart`,
:828 y :834), que además nadie puede reemplazar en una prueba.

**Una limitación fuerte para el arreglo (leído):** esos proveedores los sobrescriben las pruebas
en todas partes, por su nombre y por su ruta de importación:

| Proveedor | Archivos que lo sobrescriben (de `test/`, `integration_test/` y `tool/`) |
|---|---|
| `movementLogRepositoryProvider` | 91 (121 sobreescrituras) |
| `localVesselRepositoryProvider` | 84 (97) |
| `vesselRepositoryProvider` | 68 (94) |
| `sessionRepositoryProvider` | 32 (35) |
| `operationSyncProvider` | 7 |
| `departureExportRepositoryProvider` | 4 |
| `exportListRepositoryProvider` | 2 |
| `portColorsRepositoryProvider`, `voiceRecognizerProvider`, `accountAdminRepositoryProvider` | 1 cada uno |

Y `providers/vessel_providers.dart` lo importan 139 archivos de `test/`, `integration_test/` y
`tool/`. La refactorización **tiene que conservar los identificadores y sus rutas** o rompe la
suite por cientos de lados.

**Un punto ciego del instrumento (leído):** `lib/c3_reconciliation_screen.dart:8` importa
`vessel_repository_impl.dart` y en :21 construye `VesselRepositoryImpl()` directamente. Es una
violación real de la misma regla, pero el instrumento solo mira
`lib/features/<función>/(domain|data|presentation)/`, así que no la ve. Es un archivo congelado y
no se toca sin tu autorización (D4). `lib/core/` y `lib/latency_test_screen.dart` están limpios.

### 1.3 Capas: refactorización propuesta

**Un módulo de composición.** Nuevo archivo `lib/features/vessel/di/composicion.dart`: el único
sitio, fuera de `data/`, que construye implementaciones. Importa de dominio y de datos, **nunca**
de presentación.

1. **Se mudan tal cual 11 proveedores**, cortados y pegados sin tocar una línea de su cuerpo:
   `localVesselRepositoryProvider`, `baplieParserServiceProvider`, `vesselRepositoryProvider`,
   `movementLogRepositoryProvider`, `sessionRepositoryProvider`, `operationSyncProvider`,
   `accountAdminRepositoryProvider`, `portColorsRepositoryProvider`,
   `exportListRepositoryProvider`, `departureExportRepositoryProvider` y
   `voiceRecognizerProvider`.
2. **Cada archivo original los reexporta** por su nombre con `export '…/di/composicion.dart'
   show …`. Las rutas de importación no cambian y las pruebas no se tocan.
3. **Tres proveedores nuevos** en el mismo módulo:
   - `cloudAvailableProvider`, porque `syncStatusProvider` (que se queda en presentación, pues
     depende de `activeOperationProvider`) lee `cloudAvailable` de datos en `sync_providers.dart:102`;
   - `exportServiceProvider` y `pdfReportServiceProvider`, para que `_exportVoyage` los lea con
     `ref.read(...)` en vez de construir `ExportService()` y `PdfReportService()`.
4. **Cero cambios de comportamiento (deducido, a confirmar con la suite):** una declaración de
   proveedor es el mismo objeto viva donde viva; la inicialización perezosa, el `ref.onDispose`
   y las sobreescrituras de las pruebas no cambian.

**Por qué queda en 0 y no es un truco de métrica:** la presentación deja de importar `data/` de
verdad; lo único que importa es el módulo de composición, que no es datos. El instrumento cuenta
ese archivo como «otra» capa y no lo revisa, por eso propongo además una guarda (D3).

Descarté dejar los proveedores donde están y llamar a funciones de fábrica del módulo: añade una
indirección por proveedor y no quita el cableado de la presentación.

### 1.4 Documentación: diagnóstico

**Medido:** 70.39 % (922 clases y métodos públicos, 273 sin documentar). Umbral: ≥ 80 %.
T-99 midió 59.02 % (549 y 225). Con las funciones de nivel superior dentro (lectura alternativa):
1091, 292 sin documentar, 73.24 %.

| Capa | Archivos | Miembros | Sin documentar | Cobertura |
|---|---:|---:|---:|---:|
| dominio | 50 | 424 | **150** | 64.6 % |
| datos | 20 | 126 | **57** | 54.8 % |
| presentación | 67 | 237 | 61 | 74.3 % |
| `lib/core/design` | 38 | 108 | 1 | 99.1 % |
| `lib/core` (otro) | 6 | 25 | 2 | 92.0 % |
| raíz de `lib/` (las dos pantallas congeladas de H5) | 2 | 2 | 2 | 0 % |
| **Total** | **183** | **922** | **273** | **70.39 %** |

103 archivos están al 100 %; 80 tienen al menos un miembro sin documentar.

**Qué cuenta la regla.** Solo clases, enumeraciones, mixins, extensiones y métodos **que no
sobrescriben** (ninguno de los 197 métodos sin documentar lleva `@override`). No cuenta
constructores, campos, getters ni constantes de enumeración, aunque la regla también los señala.

| Clase de declaración | Total en el denominador | Sin documentar |
|---|---:|---:|
| clase | 356 | 57 |
| método | 495 | 197 |
| enumeración | 70 | 18 |
| mixin | 0 | 0 |
| extensión | 1 | 1 |

**Los archivos con más rezago:**

| Sin documentar | De | Archivo |
|---:|---:|---|
| 16 | 21 | `data/datasources/hive_vessel_data_source.dart` |
| 16 | 25 | `presentation/providers/plano_providers.dart` |
| 14 | 33 | `domain/entities/operation.dart` |
| 11 | 21 | `domain/entities/export_list.dart` |
| 11 | 36 | `presentation/providers/vessel_providers.dart` |
| 10 | 24 | `data/repositories/sync_engine.dart` |
| 10 | 23 | `domain/repositories/local_vessel_repository.dart` |
| 9 | 12 | `data/datasources/hive_movement_data_source.dart` |
| 7 | 16 | `domain/entities/movement.dart` |
| 7 | 11 | `domain/services/change_requests.dart` |
| 7 | 10 | `domain/services/departure_baplie_review.dart` |
| 6 | 10 | `domain/repositories/session_repository.dart` |

En dominio y datos, de los 160 métodos sin documentar, 19 son `toJson`, 9 son `copyWith`, 5 son
`validate`, 4 son `close` y 4 son `dispose`.

### 1.5 Documentación: objetivo y criterio

**Cuánto hace falta** (con el denominador de hoy):

| Opción | Miembros a documentar | Cobertura |
|---|---:|---:|
| Cumplir justo | 89 | 80.04 % |
| Todo el dominio | 150 | 86.66 % |
| **Todo el dominio y todos los datos (recomendada)** | **207** | **92.84 %** |
| Todo, salvo las dos pantallas congeladas | 271 | 99.78 % |

**Recomiendo documentar los 207 del dominio y de los datos.** Son 55 archivos (42 de dominio y 13
de datos), son los contratos que otra tarea tiene que entender para no romper nada, y dejan
margen para que el denominador crezca. Los 61 de presentación son en su mayoría notificadores de
Riverpod con nombres que ya se explican (`clear()`, `select()`); ahí un comentario fácil se vuelve
vacío.

**Para que ningún comentario sea vacío** (va con D5): cada `///` debe decir algo que la firma no diga.
Vale nombrar el contrato: unidades, qué significa `null`, qué lanza, qué queda guardado y con qué
claves, quién lo llama. No vale repetir el nombre («Constructor de la clase X», «Devuelve una
copia»). En `toJson` y `copyWith` el contrato real suele ser de compatibilidad: si las claves se
persisten en Hive o viajan a Firestore, el comentario lo dice y avisa de que no se renombran sin
una migración. Si un miembro no tiene nada que decir además de su nombre, se deja sin documentar y
entra en la lista de «sin comentario posible».

**Para que no vuelva a bajar** (D7): la regla `public_member_api_docs` no está en
`analysis_options.yaml` y encenderla exigiría documentar las 3490 señales, no solo las 922 del
indicador. Propongo una regla de proceso, que escribe Yov: toda aceptación que toque `lib/` repite
el instrumento y anota la cifra.

---

## 2. O-143-2 · Censo de cadenas de T-112

### 2.1 Estado actual

El censo de `tool/t112_censos.py` hace tres recuentos (idioma, Material 3 y mensajes). Hoy no
produce ninguno: se detiene en **662 cadenas sin decisión**. La 10.118 anotaba 143 en la punta de
T-143; hoy son casi cinco veces más.

Lo que sigue en 2.2 a 2.6 es **ensayo**: repetí en `%TEMP%`, con un script aparte que no toca
`tool/`, la misma pasada del censo y seguí midiendo donde él se frena.

### 2.2 Las 662, por archivo y por pantalla

- **654 están en 30 archivos que no existían en la referencia `5406e20`**; solo 8 son cadenas
  nuevas en archivos que ya existían.
- **255 (el 38.5 %) salen de un solo archivo:** `domain/services/un_locode.dart`, la tabla de
  códigos de país de la validación UN/LOCODE (T-144). Es dato, no texto de interfaz.
- **Idioma:** si todas fueran visibles, 645 estarían en español, 12 no tendrían idioma y 5 serían
  «otro idioma»: tres `slots[{slot}]` internos de `port_color_assignments.dart` y dos `'reefer'`
  de las tablas de sinónimos del buscador. Ninguna es un texto mal traducido.
- **25 son cadenas anidadas** (dentro de una interpolación).

| Archivo (bajo `lib/features/vessel/` salvo `lib/core/…`) | Sin decisión | Llega a | Qué son (lectura propuesta) |
|---|---:|---|---|
| `domain/services/un_locode.dart` | 255 | — | Códigos ISO de país. Dato. |
| `presentation/widgets/resumen_del_modo.dart` | 59 | S02 | Rótulos y avisos del resumen del plan; 7 claves internas de revisión |
| `presentation/pages/account_admin_page.dart` | 50 | S20 | Textos de la pantalla nueva «Administrar cuentas», que se abre desde S19 |
| `presentation/formatters/consulta_de_busqueda.dart` | 42 | S01, S04 | Sinónimos de búsqueda (internos) y rótulos de carga especial |
| `domain/entities/port_color_assignments.dart` | 40 | S07 | Códigos de puerto fijos y mensajes de invariantes |
| `data/repositories/firestore_account_admin_repository.dart` | 32 | S20 | Campos de Firestore y mensajes de error |
| `presentation/widgets/filtros_de_la_lista.dart` | 29 | S01 | Rótulos de los filtros de la Lista; claves internas |
| `data/repositories/firestore_port_colors_repository.dart` | 17 | S07 | Campos, códigos de error y mensajes |
| `presentation/formatters/carga_especial.dart` | 17 | S01, S02, S04 | Rótulos de carga especial y de sobredimensión |
| `domain/services/departure_baplie_review.dart` | 15 | S13 | Códigos EDIFACT (`FAH`, `CEL`, `UNOA`…) y valores (`°C`, `sin declarar`) |
| `lib/core/utils/fecha_corta.dart` | 12 | S01, S19, S20 | Abreviaturas de mes de las fechas cortas |
| `domain/services/repeated_containers.dart` | 12 | S01, S02, S16 | Textos de rechazo por matrícula repetida (T-147) |
| `presentation/widgets/aviso_del_plan.dart` | 10 | S01, S02 | Avisos del plan agregado |
| `presentation/widgets/port_colors_section.dart` | 9 | S07 | Textos de la sección de colores de puerto |
| `presentation/providers/oficina_providers.dart` | 7 | S01, S07 | Valores guardados de la preferencia (`completo`, `plegado`, `si`, `no`…) |
| `lib/core/design/componentes/bs_buque_en_corte.dart` | 6 | S03 | Etiquetas de «El buque en corte» |
| `domain/entities/authorized_account.dart` | 6 | S20 | Validaciones del formulario de cuentas |
| `presentation/widgets/franjas_del_plano.dart` | 6 | S02 | Rótulos y accesibilidad de las franjas |
| `presentation/formatters/estadisticas_del_viaje.dart` | 5 | S03 | Rótulos de Estadísticas |
| `presentation/providers/plan_attach_provider.dart` | 5 | S01 | Avisos al agregar un plan |
| `presentation/pages/parameters_page.dart` (archivo viejo) | 4 | S07 | Avisos de tema y preferencia |
| `lib/core/design/componentes/bs_selector_de_modo.dart` | 3 | S02 | Etiqueta del selector y un `debugLabel` |
| `presentation/pages/vessel_profiles_page.dart` (archivo viejo) | 3 | S06 | Avisos del perfil |
| `presentation/widgets/avisos_del_viaje.dart` | 3 | S01, S02 | Aviso del perfil vigente y su acción |
| `presentation/widgets/dialogo_agregar_plan.dart` | 3 | S01 | Acción y fechas del diálogo |
| `lib/core/design/componentes/bs_barra_de_magnitud.dart` | 2 | S03 | Plurales de las barras |
| `lib/core/design/componentes/bs_distintivo_de_rol.dart` | 2 | S01 | Etiquetas del distintivo de rol |
| `presentation/widgets/aviso_del_cierre.dart` | 2 | S01, S02 | Aviso del cierre de la operación |
| `data/repositories/source_revisions.dart` | 1 | — | Identificador interno de revisión |
| `presentation/formatters/cuentas_de_los_filtros.dart` | 1 | S01 | «Sin destino» |
| `presentation/providers/sync_providers.dart` (archivo viejo) | 1 | S01, S02, S16 | Acción del rechazo «No se publica» |
| `presentation/widgets/aviso_de_la_desactivacion.dart` | 1 | S01 | Aviso de cuenta desactivada |
| `presentation/widgets/aviso_del_listado.dart` | 1 | S01 | Aviso de listado actualizado |
| `presentation/widgets/puente_del_plano.dart` | 1 | S02 | `debugLabel` de un foco |
| **Total** | **662** | | |

Agrupado por donde se ve:

| Origen | Sin decisión |
|---|---:|
| Sin pantalla (dato interno): `un_locode.dart` y `source_revisions.dart` | 256 |
| S01 (Lista, filtros, carga especial y avisos; comparte con S04 Búsqueda y S02) | 129 |
| S20 «Administrar cuentas», pantalla nueva (T-149) | 88 |
| S07 Parámetros (colores de puerto de T-115) | 77 |
| S02 Bay Plan (resumen del modo, franjas y puente) | 69 |
| S13 BAPLIE de salida | 15 |
| S03 Estadísticas | 13 |
| Fechas cortas (varias pantallas) | 12 |
| S06 Perfiles guardados | 3 |

La columna «Llega a» sale de seguir los `import` hacia arriba hasta la página que los usa; es una
lectura para ordenar el trabajo, y la Fase 2 la confirma mirando cada cadena.

### 2.3 Lo que el censo decide mal sin avisar

Esto es lo que más importa, porque no detiene el censo: **las decisiones anotadas por número de
línea se vencieron.**

T-112 y T-114 dejaron 59 decisiones: 23 por archivo y **36 por línea**. Las 23 por archivo siguen
sirviendo. De las 36 por línea (medido sobre el árbol de hoy):

| Estado de la clave | Cuántas | Efecto |
|---|---:|---|
| No caen sobre ninguna cadena: el código se movió | **27** | La cadena que quisieron decidir recibe hoy la decisión por omisión de su archivo |
| Caen sobre la cadena correcta | 5 | Ninguno |
| Caen sobre otra cadena, pero la regla automática decide antes | 3 | Ninguno |
| Caen sobre otras cadenas y **sí** deciden | 1 | Daña |

La que daña es `baplie_parser_service.dart:163`: se escribió para el aviso «la cabecera UNH
declara…»; hoy esa línea contiene `'SMDG20'`, `'SMDG21'` y `'SMDG22'`, y el censo los cuenta como
**texto visible en pantalla**, siendo códigos internos de versión.

Y bajo las 27 muertas había 24 cadenas en la referencia. Su suerte hoy:

- **19 que T-112 decidió visibles hoy cuentan como no visibles.** Son mensajes de error y valores
  de archivo: «No se pudo iniciar sesión por un error inesperado del servicio…»,
  «plano de llegada», «listado de la agencia», y los valores del CSV «lleno», «vacío»,
  «desconocido», «sí» y «no». La prueba de que es así: el canal «archivo» baja de 29 en el último
  censo oficial a 24 hoy, justo esos 5 valores.
- **2 que T-112 decidió no visibles hoy cuentan como visibles:** el código de idioma `'es'` de
  `lib/core/app.dart`.
- 2 conservan la decisión por otra regla; 1 quedó entre las 662 sin decisión.

Con las 3 de `baplie_parser_service.dart`, son **24 cadenas mal decididas: 19 visibles contadas
como no visibles y 5 no visibles contadas como visibles.** Las 2315 visibles ya decididas son, en
realidad, 2329 antes de decidir las 662.

**La causa (leída):** `tool/t112_censos.py:257-258` aplica las claves de T-112 y T-114 tal cual
sobre el árbol de hoy, sin trasladarlas. Las de T-98 sí se trasladan (`:256`, `:272` y `:308`), pero
el traslado es por posición dentro del bloque que cambió, y en los archivos que se reescribieron
aterriza en otra parte.

**Material 3 sufre lo mismo:** sus **11 claves por línea (6 de rejilla y 5 de no interactivos)
cayeron fuera de su control**, las 11. La de «pulsación larga sin sesión sobre una celda» apunta
hoy a una línea `if`; las celdas están en 797, 905 y 943.

### 2.4 Material 3 (ensayo)

| Medida | Último censo oficial (corrección de la travesía) | Hoy (ensayo) |
|---|---:|---:|
| Controles incluidos | 250 | 310 |
| Excluidos | 7 | 11 |
| Excepciones | 3 | 5 |
| Colores fijos (`Colors.*`) | 0 | **0** |
| Controles incluidos sin pantalla asignada | 0 | **45**, en 11 archivos |

- **Sin regresión de color.** Ningún control usa un color fijo.
- **Las 5 excepciones** son widgets de gesto, que no tienen componente Material: las 3 celdas de la
  rejilla que ya estaban (ahora en `plan_drag_confirmation.dart:797`, `:905` y `:943`) y **2
  nuevos**, los bordes para redimensionar el panel flotante
  (`vessel_overview_page.dart:1978`) y el puente del plano (`puente_del_plano.dart:210`). Los dos
  son `GestureDetector` con `excludeFromSemantics: true`.
- **45 controles sin pantalla:** 19 son de `account_admin_page.dart`, que no existe en la tabla de
  pantallas; el resto, de archivos nuevos (selector de modo, franjas, filtros de la Lista,
  colores de puerto, avisos).

### 2.5 Mensajes (ensayo)

- **La tabla conoce 217 mensajes** y ubica 208. **Faltan 9**, porque su texto o su sitio cambió:
  el aviso del perfil vigente (M025), el de la operación ya publicada (M057), dos de carga y
  descarga (M117 y M119) y cinco del escritor del BAPLIE de salida (M143, M144, M147, M148 y
  M150). **Faltan 6 de 29 envolturas.**
- **Aunque se decidieran las 662, el censo se volvería a frenar aquí:** `t98c_mensajes.py:733`
  se detiene en el primer fragmento que no encuentra, que sería M025.
- **Los mensajes nuevos no los mide nadie.** La tabla es la de T-112. Todo lo que entró desde
  T-117 (el cierre de operación, las cuentas, los colores de puerto, los rechazos de T-147) queda
  fuera del «217 de 217». Por `grep` hay hoy 46 llamadas a `avisoDelViaje(`, 110 líneas con
  constructores de fallo y 70 con `StateError(`; es un orden de magnitud, no un inventario.

### 2.6 ¿Hay regresiones de idioma o de Material 3?

- **Idioma: no hay texto mal traducido.** De las cadenas ya decididas, 2315 son visibles: 2195 en
  español, 119 sin idioma y **1 mixta**, el aviso del buscador que sugiere escribir «reefer»
  (`container_search_delegate.dart:368`). No es un error de traducción: es una palabra que el
  usuario puede teclear y que el vocabulario del censo etiqueta como inglés (D11).
- **Lo que sí hay es una medición rota**: 662 sin decidir y 24 mal decididas (2.3).
- **Material 3:** sin regresión de color; 2 excepciones nuevas por bordes de redimensionado y 45
  controles sin pantalla (D9 y D10).

### 2.7 Plan para volver a verde

1. **Decisiones para los 34 archivos.** Por archivo (`'*'`) donde hay un solo canal; por línea
   donde se mezclan (los repositorios de Firestore, el listado de la tabla).
2. **Reparar lo vencido:** reanclar las 27 claves muertas y la que daña, y devolver su decisión a
   las 24 cadenas mal decididas. En Material 3, reanclar las 11.
3. **Pantallas:** dar de alta S20 «Administrar cuentas» y asignar los 11 archivos que no tienen.
4. **Mensajes:** reubicar los 9 y las 6 envolturas, y reponer el inventario desde T-117 con causa
   y acción.
5. **Que no vuelva a pudrirse (D8):**
   - **anclas por texto**, que no dependen del número de línea: la decisión se amarra al inicio
     del texto de la cadena y el script la resuelve al correr;
   - **parar si una clave queda muerta:** tras preparar las tablas, el censo comprueba que cada
     clave por línea cae sobre al menos una cadena y se detiene con la lista si no;
   - **salida UTF-8**, para que la invocación documentada no dependa de la consola.

El punto 5 son cambios en `tool/t112_censos.py` solamente; los módulos de T-98 (`t98c_*`) no se
tocan, igual que en T-112.

---

## 3. O-134-2 · Red sin cifrar solo en debug de Android

### 3.1 Estado actual (leído)

- **`android/app/src/debug/AndroidManifest.xml`** (7 líneas): solo el permiso `INTERNET`.
- **`android/app/src/main/AndroidManifest.xml`** (54 líneas): `RECORD_AUDIO`, la `<application>`
  sin ningún atributo de red, la actividad y las `<queries>`. **No declara
  `android:usesCleartextTraffic` ni `android:networkSecurityConfig`.**
- **`android/app/src/profile/AndroidManifest.xml`** (7 líneas): igual a `debug`.
- **No existe** `network_security_config.xml` ni la carpeta `src/debug/res/`.
- **Versiones** (`android/app/build.gradle.kts:21`, `:37`, `:38`): las fija Flutter 3.38.9 —
  `compileSdk` 36, `minSdk` 24, `targetSdk` 36. Sin *flavors*; `buildTypes` solo personaliza la
  firma de `release`.
- **Cómo falla:** el banco de pruebas (`tool/t79_replay_main.dart:39`) apunta por omisión a
  `127.0.0.1`, puertos 9199 y 8181, con `automaticHostMapping: false` (`:61` y `:63`). Dentro del
  emulador, `127.0.0.1` es el propio emulador; el bucle local de la máquina anfitriona se alcanza
  por `10.0.2.2`. Ese comportamiento del emulador no lo pude confirmar contra su documentación en
  esta fase (la página se corta antes de esa sección) y queda para la Fase 2, con el banco corriendo.

**Por qué hoy está bloqueado en las tres variantes.** `targetSdk` es 36 y la documentación de
Android dice, sobre `android:usesCleartextTraffic`:

> The default value for apps that target API level 27 or lower is "true". Apps that target API
> level 28 or higher default to "false".

Como ningún manifiesto lo declara, el HTTP sin cifrar se rechaza en `debug`, `profile` y `release`.

### 3.2 Configuración mínima propuesta

**Dos archivos, los dos solo en `android/app/src/debug/`.** Es lo que ensayé en la copia.

`android/app/src/debug/AndroidManifest.xml` (se agrega el elemento `<application>` al final; lo
demás queda igual):

```xml
<manifest xmlns:android="http://schemas.android.com/apk/res/android">
    <!-- The INTERNET permission is required for development. Specifically,
         the Flutter tool needs it to communicate with the running application
         to allow setting breakpoints, to provide hot reload, etc.
    -->
    <uses-permission android:name="android.permission.INTERNET"/>
    <!-- T-152 (O-134-2): solo en debug. El banco de pruebas habla por HTTP sin
         cifrar con los emuladores de Firebase que corren en la máquina
         anfitriona. La lista cerrada de hosts está en
         res/xml/network_security_config.xml, que solo existe en esta carpeta
         (src/debug): release y profile no la heredan y conservan la política
         por omisión de Android, que con targetSdk 36 solo permite HTTPS.
    -->
    <application android:networkSecurityConfig="@xml/network_security_config"/>
</manifest>
```

`android/app/src/debug/res/xml/network_security_config.xml` (nuevo):

```xml
<?xml version="1.0" encoding="utf-8"?>
<!-- T-152 (O-134-2). Solo se empaqueta en compilaciones debug (src/debug).
     Permiten HTTP sin cifrar únicamente hacia los emuladores de Firebase que
     corren en la máquina anfitriona: 10.0.2.2 es la dirección con la que el
     emulador de Android ve el bucle local del anfitrión, y 127.0.0.1 sirve
     cuando se usa «adb reverse». Todo lo demás hereda la configuración base
     por omisión de Android para apps con destino API 28 o mayor: solo HTTPS.
-->
<network-security-config>
    <domain-config cleartextTrafficPermitted="true">
        <domain includeSubdomains="false">10.0.2.2</domain>
        <domain includeSubdomains="false">127.0.0.1</domain>
    </domain-config>
</network-security-config>
```

**Por qué así y no con `android:usesCleartextTraffic="true"` en el manifiesto de debug** (D13).
La vía corta es un atributo en vez de dos archivos, pero permite HTTP sin cifrar **hacia cualquier
host** y está en desuso. La misma documentación dice:

> This attribute is getting deprecated and will be ignored for apps targeting API levels 38 and
> above. Specify a Network Security Configuration to control cleartext traffic for API levels 24
> and above.

Con la configuración de red, lo que no está en la lista hereda la base por omisión, que para apps
con destino API 28 o mayor es `<base-config cleartextTrafficPermitted="false">`. El atributo
`android:networkSecurityConfig` existe desde el nivel de API 24, que es justo el `minSdk`: cubre
todo el rango de la app. La regla es por host y no por puerto, así que sirve para 8181 y 9199 y
para cualquier otro puerto del emulador.

### 3.3 Demostración: `release` y `profile` quedan intactos

**Ensayo en una copia.** Copié a `%TEMP%\t152\android-copia\` el proyecto Android, `pubspec.*` y
el `package_config.json`, sin `key.properties`. Corrí ahí solo el mezclador de manifiestos y
recursos de Gradle (`:app:process{Debug,Profile,Release}Resources`, con `--offline --no-daemon` y
excluyendo las tareas que compilan Dart y assets), dos veces: primero la copia tal cual (**línea
base**) y después con los dos archivos de 3.2.

| Variante | Manifiesto mezclado | Atributo de red | `network_security_config.xml` entre los recursos |
|---|---|---|---|
| `debug` | cambia: `b0265c13…` → `1c3aa280…` | `android:networkSecurityConfig="@xml/network_security_config"` | sí, idéntico al propuesto (`88127539…`) |
| `profile` | **idéntico byte a byte** a la línea base (`b0265c13…`) | ninguno | no |
| `release` | **idéntico byte a byte** a la línea base (`c3eefee1…`) | ninguno | no |

Lectura de la evidencia:

- **La única diferencia del manifiesto de `debug`** es el comentario nuevo y el atributo
  `android:networkSecurityConfig` en `<application>`.
- **En `profile` y `release` el cambio no deja rastro.** Su recurso `xml/` solo contiene
  `data_extraction_rules.xml`, igual que antes.
- **La referencia `@xml/network_security_config` resuelve en `debug`**: Gradle enlazó los recursos
  de las tres variantes sin error (rc 0 en las dos corridas).
- **Ningún plugin aporta atributos de red.** Los manifiestos mezclados de la línea base no traen
  `usesCleartextTraffic` ni `networkSecurityConfig` en ninguna variante, y la copia es todo el
  `android/` del proyecto, con sus complementos de Flutter resueltos desde la caché de Pub.
- Los tres manifiestos mezclados declaran `minSdkVersion="24"` y `targetSdkVersion="36"`.
- El proyecto real no se tocó: `android/app/src/debug/` sigue con su único archivo de 7 líneas.

### 3.4 Lo que la demostración no cubre

- No compiló Dart ni empaquetó un APK. Muestra lo que Gradle mezcla y empaqueta como recursos por
  variante; el APK final y la prueba en el emulador son de la Fase 2 (sección 4).
- No probó en un dispositivo que el banco inicie sesión contra los emuladores. Eso es la prueba
  de campo y necesita el emulador (D15).
- Nota para el futuro, sin verificar en equipo: la documentación dice que desde Android 17 (API
  37) el sistema permite por omisión el HTTP sin cifrar hacia el bucle local (`127.0.0.1`), pero
  no hacia `10.0.2.2`, que no es una dirección de bucle local. La configuración sigue haciendo
  falta para esa dirección.

### 3.5 Fuentes

Consultadas el 6-dic de 2026. Las dos citas en inglés de esta sección son textuales.

- [Atributo `android:usesCleartextTraffic`](https://developer.android.com/guide/topics/manifest/application-element#usesCleartextTraffic)
  y [atributo `android:networkSecurityConfig`](https://developer.android.com/guide/topics/manifest/application-element#networkSecurityConfig),
  en la referencia del elemento `<application>`.
- [Network security configuration](https://developer.android.com/privacy-and-security/security-config):
  la base por omisión según el API de destino, `<domain-config>` y la sección «Localhost
  configuration».
- [Android Emulator](https://developer.android.com/studio/run/emulator): la sección de direcciones
  de red **no se pudo consultar** en esta fase (el texto recibido se corta antes). Lo de `10.0.2.2`
  está marcado arriba como no confirmado.

---

## 4. Archivos y verificaciones de la Fase 2

Con las recomendaciones de la sección 5. **No cambia `pubspec.yaml`, `pubspec.lock`,
`lib/main.dart`, las dos pantallas congeladas ni `analysis_options.yaml`.**

### 4.1 Archivos

| Paso | Nuevos | Modificados |
|---|---|---|
| Capas | `lib/features/vessel/di/composicion.dart`; `test/t152_capas_guard_test.dart` | `providers/vessel_providers.dart`, `sync_providers.dart`, `movement_log_provider.dart`, `account_admin_providers.dart`, `port_colors_providers.dart`, `export_list_providers.dart`, `voice_recognizer_provider.dart`, `pages/departure_baplie_page.dart`, `pages/vessel_overview_page.dart` (los nueve bajo `lib/features/vessel/presentation/`); `tool/t99_capas.dart` y `test/t99_instrumentos_test.dart` solo si se toma la opción (a) de D3 |
| Documentación | ninguno | 55 archivos: 42 de `lib/features/vessel/domain/` y 13 de `lib/features/vessel/data/` (la lista exacta, miembro por miembro, está en `%TEMP%\t152\documentacion-resumen\sin_documentar_5_1_a.txt`) |
| Censo | ninguno | `tool/t112_censos.py`, `tool/t112_mensajes.py` |
| Android | `android/app/src/debug/res/xml/network_security_config.xml` | `android/app/src/debug/AndroidManifest.xml` |
| Informe | — | `docs/T152-RESULTADOS.md` (esta misma sección, ampliada con los resultados) |

### 4.2 El orden importa

**Capas → documentación → censo → Android, cada uno su commit** (D16). La refactorización y los
comentarios nuevos mueven líneas, y el censo se ancla por línea: si se pone al día antes, vuelve a
quedar vencido el mismo día. Android no toca Dart y puede ir en cualquier momento.

### 4.3 Verificaciones que exige cada paso

Todas bajo semáforo, un comando a la vez.

**Capas**

1. `dart tool/t99_capas.dart . <salida en %TEMP%>` → `Violaciones: 0`, con la regla 1 también en 0.
2. `flutter analyze --no-pub` → `No issues found!`, sin `// ignore:`.
3. La suite completa: **≥ 2723** (2722 más la prueba de guarda), sin omitidas.
4. `git diff --stat -- test integration_test tool` → solo `test/t152_capas_guard_test.dart` (y los
   dos archivos de la opción (a) de D3, si se toma). Ninguna prueba existente cambia.
5. `git diff --stat -- lib/main.dart lib/latency_test_screen.dart lib/c3_reconciliation_screen.dart`
   → vacío.
6. La prueba de guarda falla a propósito si se vuelve a importar `data/` desde `presentation/`
   (se comprueba una vez, con un import falso y sin dejarlo).

**Documentación**

1. Los cuatro pasos del instrumento → cobertura ≥ 92.84 %.
2. `flutter analyze --no-pub` y la suite, igual que antes.
3. **Revisión de sustancia:** una muestra de al menos 40 de los 207 comentarios, elegida por Yov,
   contra el código. Un comentario que repita el nombre devuelve el paso.

**Censo**

1. `python -I tool/t112_censos.py . <salida en %TEMP%> --antes <lib/ de 5406e20>` — **sin
   `-X utf8`** — termina con rc 0 y escribe los 7 archivos.
2. `0` cadenas sin decisión y `0` claves muertas.
3. Idioma: **0** cadenas visibles en inglés o mixtas; la métrica (a) en 100 %.
4. Material 3: **0** colores fijos, **0** controles sin pantalla, y todas las excepciones
   declaradas (las 3 celdas de la rejilla y los 2 bordes).
5. Mensajes: todos los de la tabla ubicados, y los nuevos desde T-117 dentro, con causa y acción
   en 100 %.

**Android**

1. Compilar los tres APK (debug, profile y release), bajo semáforo, y mirar dentro de cada uno:
   `debug` trae el atributo y el recurso; `profile` y `release`, ninguno de los dos.
2. Repetir la comparación de manifiestos mezclados de 3.3 sobre el árbol real.
3. **Prueba de campo, contigo y el emulador:** el banco de Android inicia sesión contra los
   emuladores con `T79_HOST=10.0.2.2` y ya no sale «Cleartext HTTP traffic … not permitted».
4. La app `release` sigue subiendo solo HTTPS: no hay cambio que probar, pero se anota en la
   prueba corta de la siguiente candidata.

---

## 5. Decisiones para Carlos

Si estás de acuerdo con las recomendaciones, basta con un «aprobado con recomendaciones» y nombrar
las que cambies.

**Capas**

- **D1 · Dónde vive el módulo de composición.**
  (a) `lib/features/vessel/di/composicion.dart`, junto a las tres capas que cablea. **(Recomendada)**
  (b) `lib/core/di/composicion.dart`.
- **D2 · Alcance.**
  (a) Mínimo: se mudan 11 proveedores y se agregan 3; ninguna prueba existente cambia. La
  presentación deja de importar datos. **(Recomendada)**
  (b) Lo mismo, y además interfaces de dominio para el lector BAPLIE y los dos exportadores, para
  que la presentación tampoco maneje tipos de datos por inferencia. Toca más archivos y tres
  contratos nuevos.
- **D3 · Para que no vuelva a crecer.**
  (a) Una prueba de guarda en la suite que corre el instrumento sobre el `lib/` real y falla si hay
  una violación, y que el instrumento aprenda la capa `di` con su propia regla (nunca importa
  presentación). **(Recomendada)**
  (b) Solo la prueba de guarda.
  (c) Nada; se confía en repetir el instrumento a mano.
- **D4 · El punto ciego.** `lib/c3_reconciliation_screen.dart` (congelada) construye una
  implementación de datos directa y el instrumento no la ve.
  (a) Se declara como excepción conocida en el informe y no se toca. **(Recomendada)**
  (b) Autorizas cambiarla para que use `vesselRepositoryProvider`.

**Documentación**

- **D5 · Objetivo.**
  (a) Todo el dominio y todos los datos: 207 miembros en 55 archivos, 92.84 %. **(Recomendada)**
  (b) Solo cumplir: 89 miembros, 80.04 %.
  (c) Todo lo que no esté congelado: 271 miembros, 99.78 %.
- **D6 · Las dos pantallas congeladas de H5**, un miembro sin documentar cada una.
  (a) Quedan sin documentar y se declara. **(Recomendada)**
  (b) Autorizas una línea de `///` en cada una.
- **D7 · Para que la documentación no vuelva a bajar.**
  (a) Regla de proceso, que escribe Yov: toda aceptación que toque `lib/` repite el instrumento y
  anota la cifra. **(Recomendada)**
  (b) Nada; se mide cuando se mida.

**Censo**

- **D8 · Cómo se anclan las decisiones.**
  (a) Anclas por texto, parar si una clave queda muerta y salida UTF-8. La referencia de `--antes`
  sigue siendo `5406e20`. **(Recomendada)**
  (b) Seguir con claves por línea y reanclarlas a mano cada vez.
- **D9 · Pantallas.** Se da de alta S20 «Administrar cuentas» y los 11 archivos sin pantalla se
  asignan según la tabla de 2.2.
  (a) Se aprueba la tabla. **(Recomendada)**
  (b) Cambias alguna asignación (cuál).
- **D10 · Los dos bordes de redimensionado** (`vessel_overview_page.dart:1978` y
  `puente_del_plano.dart:210`).
  (a) Se excluyen declarándolos, como las celdas de la rejilla. **(Recomendada)**
  (b) Se convierten en un control Material. Toca la interfaz y se sale de T-152.
- **D11 · «reefer» en el aviso del buscador.**
  (a) Se etiqueta como término de búsqueda admitido y cuenta como «sin idioma». **(Recomendada)**
  (b) Se quita la palabra del aviso. Toca un texto visible y su prueba.
- **D12 · Mensajes.**
  (a) Se repone el inventario completo desde T-117, con causa y acción. **(Recomendada)**
  (b) Solo se reubican los 9 mensajes y las 6 envolturas que faltan; lo nuevo sigue sin medirse.

**Android**

- **D13 · Configuración.**
  (a) Configuración de seguridad de red en `src/debug`, solo con `10.0.2.2` y `127.0.0.1`.
  **(Recomendada)**
  (b) `android:usesCleartextTraffic="true"` en el manifiesto de debug. Un atributo, pero permite
  HTTP sin cifrar hacia cualquier host y está en desuso.
- **D14 · Cómo corre el banco en el emulador.** Las dos formas quedan permitidas.
  (a) `--dart-define=T79_HOST=10.0.2.2`, sin `adb reverse`. **(Recomendada)**
  (b) El `127.0.0.1` de hoy, con `adb reverse` para 8181 y 9199.
- **D15 · Prueba de campo.** Yo no toco dispositivos.
  (a) Tú corres el banco en el emulador con la guía que deje en el informe, o me autorizas el
  emulador para esa prueba solamente. **(Recomendada)**
  (b) Se publica sin esa prueba, solo con la evidencia de manifiestos.

**Orden**

- **D16 · Orden y commits.**
  (a) Capas → documentación → censo → Android, un commit por paso, y la aceptación al final de
  T-152. **(Recomendada)**
  (b) Otro orden (cuál).
- **D17 · Dónde entra.**
  (a) Todo T-152 en una sola candidata posterior a la `1.0.5 (14)`; la versión y el número los
  decide Yov. **(Recomendada)**
  (b) Android sale antes, solo, para destrabar el banco.

---

ALTO: Carlos elige.

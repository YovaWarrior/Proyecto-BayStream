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
- **Fase 2 (7-dic):** ya está hecha, con D1 a D17 tomadas en (a) (10.194). El resultado está en la
  segunda parte, desde la sección 6. Esta primera parte queda como se escribió el 6-dic.
- **Fase 2 bis (7-dic):** también hecha, con la decisión `10.195`. El cierre de los 23 mensajes está
  en la tercera parte, desde la sección 17. Las dos primeras quedan como se escribieron.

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

---

# T-152 · Fase 2 · Lo que se hizo

**RNF-005** (capas y documentación) · **O-143-2** (censo de T-112) · **O-134-2** (red sin cifrar en
debug de Android)

- **Fecha:** 7-dic de 2026. **Punta:** `72d7b20`, la decisión `10.194`, con D1 a D17 tomadas **con
  recomendación**. No hay commits: los hace Carlos con el bloque de la sección 13.
- **Qué es:** los cuatro pasos de la sección 4 en el orden de D16, cada uno con sus verificaciones.
- **Qué no cambia:** `pubspec.yaml`, `pubspec.lock`, `lib/main.dart`,
  `lib/latency_test_screen.dart`, `lib/c3_reconciliation_screen.dart`, `analysis_options.yaml`,
  `docs/T149-firestore.rules.propuesta` ni `.claude/settings.local.json`. Huellas antes y después
  de todo el día: `pubspec.lock` `b035f52c…`, `pubspec.yaml` `40ad8d61…`, idénticas.
- **Cómo leerlo:** como la Fase 1 (medido, leído, deducido). Todo lo **medido** de esta fase está
  en `%TEMP%\t152-f2\`; lo de la Fase 1 sigue en `%TEMP%\t152\`.

**En seis líneas:**

- **Capas:** de 15 violaciones a **0**, con un módulo de composición y una prueba de guarda.
- **Documentación:** de 70.39 % a **92.84 %** (922 miembros, 66 sin documentar; dominio y datos en 0).
- **Censo:** corre **sin `-X utf8`**. Idioma en **100 %**; Material 3 sin colores fijos ni controles
  sin pantalla. Mensajes: **303 de 326 con causa y acción explícitas (92.9 %)**.
- **Lo único que no cierra en verde:** **23 mensajes nuevos desde T-117** no dicen la causa o la
  acción. Están en la tabla tal cual, con el texto que les falta. Cambiar un texto visible es
  decisión de Carlos y Yov, no del censo (sección 10.5).
- **Android:** `debug` permite HTTP sin cifrar **solo** hacia `10.0.2.2` y `127.0.0.1`; `profile` y
  `release` no traen nada de eso, probado dentro de los tres APK.
- **Validación final:** `flutter analyze --no-pub` limpio; `flutter test` **2724 passed, 0 failed,
  0 skipped**, en una sola corrida.

---

## 6. Resultado, paso por paso

| Paso | Antes (Fase 1) | Después | Verificación |
|---|---|---|---|
| 1 · Capas | 15 violaciones en 9 archivos, sobre 223 | **0 violaciones**, sobre 225 archivos | instrumento rc 0; analyze limpio; suite en verde; guarda positiva y negativa |
| 2 · Documentación | 70.39 % (922, 273 sin documentar) | **92.84 %** (922, 66) | los cuatro pasos, rc 0, repetidos sobre el árbol final |
| 3 · Censo | no producía nada: 662 sin decisión y se caía sin `-X utf8` | 7 archivos; 0 sin decisión; 0 claves muertas; (a) 100 %; 0 colores fijos; 0 controles sin pantalla | rc 1, **solo** por 23 mensajes sin causa o acción (10.5) |
| 4 · Android | HTTP sin cifrar bloqueado en las tres variantes | `debug` con el atributo y el recurso; `profile` y `release` sin ninguno | 3 APK compilados e inspeccionados con `aapt2` |
| — · Validación | piso 2722 | analyze limpio; 2724 passed | sección 12 |

Ninguna cifra de «después» es ensayo: todas salieron del instrumento oficial, sobre el árbol final.

---

## 7. Cómo se trabajó

- **Orden de D16.** Capas (6-dic, 18:17 a 18:23) → documentación (6-dic, 18:23 a 7-dic, 0:04) →
  censo (7-dic, 0:09 a 12:17) → Android (12:19 a 12:24) → validación final (17:50 a 17:55).
  Una repetición del censo a las 12:24 coincidió con las compilaciones de Android: no comparte
  nada con ellas (Python contra Gradle), y no cambió nada después de Android.
- **Semáforo.** Un solo comando de Dart o Flutter a la vez, cada uno anunciado. Los tres APK, uno
  por uno. `pub get` no se corrió a mano en ningún momento.
- **Git.** Solo consultas de lectura y con `GIT_OPTIONAL_LOCKS=0`: `git diff`, `git log`, `git show`,
  `git archive` (para sacar a `%TEMP%` el `lib/` anterior a T-117) y `git ls-files`. La excepción
  está en 14.1.
- **Agentes.** Siete agentes auxiliares cayeron por el límite de uso de la cuenta; seguí a mano
  (14.2).

---

## 8. Paso 1 · Capas

**Qué se hizo (leído en el diff):**

1. **Nuevo `lib/features/vessel/di/composicion.dart`** (164 líneas): el único sitio fuera de
   `data/` que construye implementaciones. Importa dominio y datos, nunca presentación. Tiene los
   **11 proveedores** mudados sin tocar una línea de su cuerpo
   (`localVesselRepositoryProvider`, `baplieParserServiceProvider`, `vesselRepositoryProvider`,
   `movementLogRepositoryProvider`, `sessionRepositoryProvider`, `operationSyncProvider`,
   `accountAdminRepositoryProvider`, `portColorsRepositoryProvider`, `exportListRepositoryProvider`,
   `departureExportRepositoryProvider`, `voiceRecognizerProvider`) y **3 nuevos**:
   `cloudAvailableProvider`, `exportServiceProvider` y `pdfReportServiceProvider`.
2. **Los nueve archivos de presentación los reexportan por su nombre** con
   `export '…/di/composicion.dart' show …`. Las rutas de importación no cambian y ninguna prueba
   existente se toca.
3. **Las dos construcciones directas** de `vessel_overview_page.dart` (`ExportService()` y
   `PdfReportService()`) leen ahora los proveedores nuevos con `ref.read(...)`.
4. **`VoyageExportFormat` se muda al dominio** (`domain/entities/voyage_export_format.dart`,
   dentro del barrel `entities.dart`): la pantalla lo nombra para el menú «Exportar» y era un tipo
   de `data/`. Por eso `export_service.dart` pierde los 12 renglones de la enumeración y gana dos
   de comentario.
5. **`tool/t99_capas.dart`** aprende la capa `di` con su propia regla (regla 3: cablea dominio y
   datos, nunca importa presentación), con su prueba en `test/t99_instrumentos_test.dart`. Es la
   opción (a) de D3.
6. **Nuevo `test/t152_capas_guard_test.dart`:** corre el instrumento sobre el `lib/` real y frena la
   suite en cuanto aparece una violación. La comprobé en negativo una vez, con un import falso de
   `data/` desde `presentation/`: falla como debe (`test-guarda-negativa.txt`) y el import se quitó.

**Medido:**

```
Capas: 225 archivos de lib/ (otra 55, datos 31, di 1, dominio 56, presentacion 82).
Violaciones: 0 (); informativas Hive/Firebase en dominio: 0.
```

- Un conteo independiente por `grep` de `^import .*/data/` en `lib/features/*/presentation` da
  **0**.
- **Excepción conocida (D4, opción a):** `lib/c3_reconciliation_screen.dart` (congelada) sigue
  importando `vessel_repository_impl.dart` (:8) y construyendo `VesselRepositoryImpl()` (:21). El
  instrumento no la ve porque solo revisa `lib/features/<función>/(domain|data|presentation)/`. No
  se tocó.
- La suite pasó con **2724**: el piso 2722 más la prueba de guarda y la de la regla `di`.

---

## 9. Paso 2 · Documentación

**Qué se hizo:** comentarios `///` con sustancia en los 207 miembros públicos que faltaban del
dominio y de los datos: 42 archivos de `domain/` y 13 de `data/`. Cada uno dice algo que la firma
no dice: unidades, qué significa `null`, qué lanza, qué queda guardado y con qué claves, quién lo
llama. En `toJson` y `copyWith`, el contrato de compatibilidad.

- **944 líneas `///`** en 55 archivos. En el diff del dominio y los datos hay 947 líneas agregadas:
  las otras 3 son del paso de capas (2 de comentario en `export_service.dart` y el `export` del
  barrel). **0 líneas de más de 80 columnas, 0 con espacio al final.** No se cambió ninguna línea
  de código.
- **Un hallazgo documentado, no arreglado:** `ContainerSlot.copyWith(container: null)` conserva el
  contenedor (así funciona `copyWith` cuando el campo acepta nulo). Está dicho en su documentación.
- **Las dos pantallas congeladas de H5** quedan sin documentar (D6, opción a).

**Medido, antes y después (los cuatro pasos del instrumento, repetidos sobre el árbol final):**

```
Señaladas: 3493 sin documentación posible, 1198 con la documentación actual (0 fuera del denominador).
Clases y métodos (5.1 a): 922, sin documentar 66, cobertura 92.84 %.
```

| Clase de declaración | En el denominador | Sin documentar antes | Sin documentar después |
|---|---:|---:|---:|
| clase | 356 | 57 | 29 |
| método | 495 | 197 | 37 |
| enumeración | 70 | 18 | 0 |
| extensión | 1 | 1 | 0 |
| **Total 5.1 (a)** | **922** | **273** | **66** |

Las señales con documentación bajan de 1405 a 1198. Las sin documentación pasaron de 3490 (Fase 1)
a 3493 con el paso de capas, y no se movieron con la documentación: la enumeración mudada ocupa
tres señales más en su archivo nuevo que en el viejo. Fuera del denominador, y solo como dato:
constructores 255, getters 112, funciones 19, campos 535, variables 17 y constantes de enumeración
194 siguen sin documentar, como en T-99.

**Los 66 que quedan (medido):** presentación 61, raíz de `lib/` (las dos de H5) 2, `lib/core` 2 y
`lib/core/design` 1. **Dominio 0, datos 0.**

---

## 10. Paso 3 · Censo

### 10.1 Qué cambió en el instrumento (D8)

Solo cambian `tool/t112_censos.py` y `tool/t112_mensajes.py`. Los módulos de T-98 (`t98c_*`) no se
tocan, igual que en T-112.

1. **Anclas por texto.** Una decisión se amarra al archivo y al inicio del texto de la cadena, o a
   su texto exacto (`Exacta('…')`), y el script la resuelve al correr. Las **174 claves por línea
   de T-98** se leen en la referencia de `--antes` (`5406e20`) y quedan en **155 anclas por texto**;
   sus **99 decisiones por archivo** se conservan tal cual. Cuatro de esos textos se reanclan a
   donde viven hoy, y quedan 151: `PDF`, `CSV` y `JSON` (el paso de capas los llevó al dominio) y
   `CODIGO` (el lector ya no compara con ese literal; se declara).
2. **Las 36 claves por línea de T-112 y T-114** se reanclaron por texto, recuperándolo del
   historial con `git show <commit>:<ruta>` (solo lectura). Eran las que se habían vencido: 27 no
   caían sobre ninguna cadena y 1 dañaba (`baplie_parser_service.dart`, que hacía contar
   `SMDG20`, `SMDG21` y `SMDG22` como texto visible).
3. **Para si una clave queda muerta.** Tras preparar las tablas, el censo comprueba que cada ancla
   cae sobre al menos una cadena y, si no, escribe `CLAVE MUERTA` y sale. Me sirvió en el camino:
   pilló dos errores míos (un ancla escrita en la carpeta equivocada y otra a la que le faltaba un
   signo).
4. **Salida UTF-8.** El script reconfigura su salida al arrancar: la invocación documentada ya no
   necesita `-X utf8`.
5. **Los archivos se escriben siempre.** Antes, si algo estaba en rojo no quedaba nada que mirar.
   Ahora escribe los 7 archivos y sale con código 1 si algo no cierra en verde, con la lista.
6. **Identificadores estables.** `M001…M218` son los de T-112 y no se corren aunque un mensaje se
   retire.

### 10.2 Idioma

**Las 661 cadenas sin decisión** (662 en la Fase 1; en el árbol con capas y documentación ya
puestas eran 661, y entre ellas una cadena nueva de `di/composicion.dart`) quedaron así (medido
sobre `idioma.csv`):

| Quedan | Cuántas |
|---|---:|
| Visibles, en español | 280 |
| Visibles, sin idioma (siglas, nombres o unidades) | 7 |
| No visibles: datos (255 de `un_locode.dart`, código ISO de país) | 316 |
| No visibles: valores guardados (campos de Firestore, preferencias) | 20 |
| No visibles: códigos y nombres de campo | 19 |
| No visibles: claves internas de revisión y de filtro | 13 |
| No visibles: medición, depuración y ramas que no se ejecutan | 6 |

Ninguna es un texto mal traducido. «reefer» entra como término de búsqueda admitido y cuenta como
sin idioma (D11, opción a).

**Medido, sobre el árbol final:**

```
cadenas: 8476 · visibles: 2646 (español 2517, sin idioma 129, inglés o mixto 0)
anclas: 248 vivas, 0 muertas · cadenas sin decisión: 0
```

| Alcance | Español (con Flutter) | Sin idioma | Inglés o mixto | (a) | (b) |
|---|---:|---:|---:|---:|---:|
| Interfaz (pantalla, accesibilidad y diálogos del sistema) | 2441 | 109 | 0 | 100.0 % | 100.0 % |
| Todo lo visible, también el PDF y el CSV | 2517 | 129 | 0 | 100.0 % | 100.0 % |

Las 24 cadenas mal decididas de la sección 2.3 tienen hoy su decisión correcta. Corregí además
ocho cadenas (cinco textos) que el vocabulario leía como español visible sin serlo: `'crane'` y
`'automatic'` (valores ocultos de un desplegable), `'closed_operation'` y `'order-sin-listado'`
(código y clave) y `'permission-denied'` (cuatro sitios de `firestore_operation_sync.dart`). Por
eso los visibles bajan de 2653 a 2646 respecto de la corrida anterior.

### 10.3 Material 3

- **S20 «Administrar cuentas» (`AccountAdminPage`)** queda dada de alta, y con ella **11 archivos
  sin pantalla** (D9, opción a): `account_admin_page.dart` (S20),
  `port_colors_section.dart` (S07), `filtros_de_la_lista.dart` (S01), `dialogo_agregar_plan.dart`
  (S01), `bs_distintivo_de_rol.dart` (S01), `bs_selector_de_modo.dart` (S02),
  `franjas_del_plano.dart` (S02), `puente_del_plano.dart` (S02), `avisos_del_viaje.dart` (S01 y
  S02), `bs_barra_de_magnitud.dart` (S03) y `bs_buque_en_corte.dart` (S03).
- **Los dos bordes de redimensionado** (`vessel_overview_page.dart`, `puente_del_plano.dart`) se
  excluyen declarándolos (D10, opción a): son `GestureDetector` con `excludeFromSemantics`, sin
  componente Material.
- **Las once claves por línea de T-98 que cayeron fuera de su control** quedan reancladas o
  retiradas con su motivo (4 retiros: las celdas antiguas de `bay_plan_view.dart` y
  `loading_controls.dart`, los tres `ListTile` del antiguo menú «Más», una observación y un color
  resuelto que ya no tienen control).

**Medido, sobre el árbol final:**

| Medida | Último censo oficial | Ensayo de la Fase 1 | Hoy |
|---|---:|---:|---:|
| Controles incluidos | 250 | 310 | 303 |
| Excluidos, todos declarados | 7 | 11 | 18 |
| Excepciones | 3 | 5 | 0 |
| Colores fijos (`Colors.*`) | 0 | 0 | **0** |
| Controles incluidos sin pantalla | 0 | **45** | **0** |
| Color tomado de una variable | — | — | 16 |

- **Por qué las excepciones bajan a 0:** los cinco widgets de gesto (las tres celdas de `PlanDragCell`
  y los dos bordes) son exclusiones **declaradas**: la regla de la rejilla de T-98 ya los trataba
  así. En el ensayo salían como excepciones solo porque las claves viejas ya no caían sobre ellos.
- **Los 18 excluidos:** 11 fábricas de estilo (`*.styleFrom`, que el patrón cuenta sin ser
  controles), 3 celdas de la rejilla, 2 `ListTile` sin `onTap`, 2 bordes.
- **Los 16 colores por variable:** el instrumento solo ve el tramo del constructor, y ahí el color
  es una variable. Leídos: salen del esquema (`Theme.of(context).colorScheme`) o de las paletas del
  sistema de diseño de T-114 (`BsColoresSemanticos`, `BsPaleta`, elegida por el brillo del tema).
  Heredado de T-114; ninguno es fijo.
- **Los únicos `Colors.*` de `lib/`** están en las dos pantallas congeladas de H5, fuera del censo
  desde T-98.

### 10.4 Mensajes

**Los 9 que faltaban y las 6 envolturas.** De los nueve que faltaban (M025, M057, M117, M119,
M143, M144, M147, M148 y M150), **ocho se reubicaron** con el texto que tienen hoy y **uno se
retiró con su motivo**: M117, porque T-122 hizo que un lleno del plan sin fila en el listado ya se
cargue por su número de contenedor, y ese aviso dejó de existir. Además **M007**, que T-114 había
retirado en silencio, recupera a su sucesor: el aviso de la preferencia del panel lateral, en
`parameters_page.dart`. Las seis envolturas se reanclaron a su forma de hoy, que es
`avisoDelViaje(...)` con su versión corta, y hay diez envolturas nuevas para los mensajes nuevos.

**El inventario desde T-117 (D12).** Busqué con tres barridos distintos (sitios de excepción y de
aviso; frases con vocabulario de mensaje; todo texto nuevo con punto final) y leí los 186
candidatos contra el código. Entraron **109 mensajes nuevos** (M219 a M327), de T-115, T-117, T-122,
T-127, T-130, T-132, T-143, T-144, T-147 y T-149:

| Grupo | Mensajes | Con causa y acción explícitas |
|---|---:|---:|
| Administrar cuentas: la nube (T-149) | 14 | 13 |
| Administrar cuentas: la pantalla y el aviso de la cuenta | 7 | 4 |
| Cuentas autorizadas: el formulario | 6 | 5 |
| Colores de puerto (T-115 y T-144) | 18 | 17 |
| Publicar, reemplazar y agregar: la nube (T-127 y T-130) | 12 | 12 |
| Publicar, reemplazar y agregar: lo que decide este equipo | 8 | 7 |
| Agregar un plan: la banda y el diálogo (T-130) | 5 | 4 |
| Matrícula repetida en más de una celda (T-147) | 4 | 4 |
| Avisos de lectura del BAPLIE, los nuevos (T-144 y T-147) | 4 | 3 |
| BAPLIE de salida, los nuevos (T-132 y T-147) | 15 | 8 |
| Listado de la agencia, los nuevos (T-122, T-127 y T-147) | 13 | 8 |
| La operación cerrada (T-143 y T-147) | 3 | 1 |
| **Total nuevos** | **109** | **86 (78.9 %)** |

No entraron, porque no son mensajes de RNF-006: rótulos, ayudas (`Tooltip`), títulos y cuerpos de
los diálogos de confirmación, avisos de éxito («UID copiado», «Exportación BAPLIE completada») y
textos de estado vacío.

**Medido, sobre el árbol final:**

| Medida | Antes | Hoy |
|---|---|---|
| Mensajes en la tabla | 217 | 326 (217 de T-112 y 109 nuevos; M117 retirado) |
| Ubicados | 208 | 326 de 326 |
| Envolturas | 29, 6 sin ubicar | 39, todas ubicadas |
| Dicen la causa | sin medir | 324 de 326 (99.4 %) |
| Dicen la acción | sin medir | 304 de 326 (93.3 %) |
| **Causa y acción explícitas** | «217 de 217» | **303 de 326 (92.9 %)** |
| De lectura de un BAPLIE que nombran el segmento | — | 17 de 17 |

Los 217 de T-112 siguen en **217 de 217**. Lo que baja la cifra es lo nuevo: 86 de 109.

### 10.5 Lo que no cierra en verde: 23 mensajes

El censo sale con **código 1** por esto y solo por esto. No cambié ningún texto de la app: son
textos visibles aceptados en T-130, T-132, T-143, T-147 y T-149, y su redacción es de Carlos y Yov.
La tabla T8 de `tablas.md` los trae completos, con el texto que falta en la columna `arreglo`.

**A. Con arreglo de una frase (15).**

| # | Dónde | Lo que dice hoy | Lo que falta | Texto propuesto |
|---|---|---|---|---|
| M225 | `firestore_account_admin_repository.dart:344` | La cuenta no tiene UID con qué guardarla. | acción | Guardia de un estado que la pantalla no produce. «…: es un error interno de la aplicación. Inténtalo de nuevo y, si se repite, reinicia la aplicación.» |
| M235 | `account_admin_page.dart:277` | Tu cuenta está desactivada. Se cerró la administración de cuentas: lo que registres se queda solo en este equipo hasta que el responsable la reactive. | acción (se deduce) | «… Pídele al responsable que la reactive.» |
| M236 | `account_admin_page.dart:280` | Esta cuenta ya no es administradora: otro administrador le quitó el rol. Se cerró la administración de cuentas. | acción | «…; para recuperarlo, pídeselo a otro administrador.» |
| M239 | `aviso_de_la_desactivacion.dart:11` | Tu cuenta fue desactivada: lo que registres se queda solo en este equipo hasta que el responsable la reactive. | acción (se deduce) | «… Pídele al responsable que la reactive.» |
| M243 | `authorized_account.dart:110` | Falta el nombre: es lo que lee quien revisa quién registró cada movimiento. | acción (se deduce) | «… Escríbelo.» |
| M263 | `port_colors_section.dart:163` | No se pudieron leer los colores compartidos: se usa la tabla local hasta recuperar la conexión. | causa y acción | La lectura también falla por permiso. «…: se usa la tabla local. Si tienes red, revisa que tu cuenta sea de oficina autorizada e inténtalo de nuevo.» |
| M276 | `operation_sources.dart:157` | La operación de esta escala sigue abierta: solo se empieza otra cuando la oficina la cierra. | acción (se deduce) | «… Espera a que la oficina la cierre para empezar otra.» |
| M288 | `dialogo_agregar_plan.dart:58` | «{archivo}» declara el viaje {n}. La operación publicada es el viaje {m}. | acción (está en los botones) | «… Confirma solo si es la escala y el viaje correctos.» |
| M295 | `voyage_summary_card.dart:331` | Celdas sin matrícula en EQD: … el vacío de cada una se asigna al cargar. | acción (se deduce) | «… Revisa esas celdas con quien hizo el plan.» |
| M298 | `departure_baplie_writer.dart:247` | Elige el dato válido en cada discrepancia antes de guardar el BAPLIE de salida. | causa (se deduce) | «Hay discrepancias sin resolver. Elige el dato válido…» |
| M301 | `departure_baplie_writer.dart:489` | … el POD «{pod}» del listado no tiene forma de UN/LOCODE; el destino final no se escribió. | acción | «… Corrige el POD en el listado y vuelve a importarlo.» |
| M304 | `departure_baplie_writer.dart:587` | … el plan declara mercancías peligrosas y el listado no las declara. Se conserva el DGS completo del plan. | acción (se deduce) | «…; verifica la declaración de peligrosas con la agencia.» |
| M309 | `departure_baplie_page.dart:153` | … llenos van con los datos del plan de carga porque no tienen fila en el listado: {cuáles}. | acción | «… Importa el listado de la agencia que los incluye.» |
| M311 | `departure_baplie_page.dart:211` | La operación no tiene un listado de la agencia. | acción | «…: impórtalo desde «Listado de la agencia» para ver qué filas no cargaron.» |
| M322 | `loading_controls.dart:53` | {contenedor} espera el listado de la agencia. | acción (se deduce) | «…: impórtalo para cargarlo.» |

**B. Con la acción en otra parte de la misma pantalla (2).** No propongo texto: repetiría lo que
ya se lee al lado.

| # | Dónde | Lo que dice hoy | Dónde está la acción |
|---|---|---|---|
| M306 | `departure_baplie_writer.dart:562, 565, 663` | El plan dice {a}; el listado, {b}. (temperatura y mercancías peligrosas) | Encabezado de la lista: «Elige el dato válido para cada contenedor. No se puede guardar hasta resolver todas las discrepancias.» |
| M312 | `export_list_import_page.dart:122` | No se puede importar: {conflictos}. | En cada conflicto: «…corrige uno con el lápiz o quita el «también llena» que sobra.» |

**C. Avisos de estado: dicen lo que pasó o lo que la app hizo, no qué hacer (6).**

| # | Dónde | Lo que dice hoy |
|---|---|---|
| M302 | `departure_baplie_writer.dart:502` | … destino final {pod}, del listado; el plan decía {código}. |
| M315 | `export_list_import_page.dart:436` | En este dispositivo estaba guardada {código} → {tipo}, y {por qué}: no se usó. |
| M316 | `export_list_import_page.dart:853` | {n} cancelada(s) en el listado: el plan no carga ninguna. |
| M318 | `export_list_import_page.dart:960` | {n} contenedor(es) ya cargado(s) no están en el listado nuevo. + «Los movimientos registrados no se pierden ni cambian…» |
| M326 | `aviso_del_cierre.dart:12` | La oficina cerró la operación de {puerto}. Lo que registres desde ahora se rechazará. |
| M327 | `sync_status_chip.dart:42` | {n} rechazado(s): la operación ya estaba cerrada |

**Para decidir.** Recomiendo: reescribir los 15 de A con el texto propuesto, en un paso aparte y
con sus pruebas (toca textos visibles); y declarar los 8 de B y C como avisos sin acción propia,
dejándolos escritos. Si se declara, añado al censo la lista de declarados, como las exclusiones de
Material 3, y el código de salida vuelve a 0. Si se prefieren otras palabras, las cambio.

### 10.6 Lo que el censo todavía decide mal o no ve

Para que nadie lea más de lo que hay:

- **Al menos 24 claves de `ValueKey` de archivos antiguos siguen contándose como texto visible**
  (por ejemplo `'mas-alertas'`, `'socket-range-bays'`, `'merged-covers'`). La regla que las decide
  es la misma que en los censos anteriores; no cambia la métrica (a) porque se leen como «español»
  neutral. No las toqué: son decisiones anteriores a T-117.
- **El vocabulario.** Una palabra inglesa que no esté en el vocabulario se lee como español. Por
  eso pasé aparte una lista de palabras inglesas sobre las 2646 visibles: 244 apariciones, y todas
  dentro de `{…}` (identificadores de interpolación), abreviaturas o claves.
- **Mensajes.** El censo mide la tabla, y la tabla se alimenta a mano. Los tres barridos cubren
  las formas habituales; un mensaje con una forma distinta podría quedar fuera.
- **Antes de T-117.** El último censo oficial de mensajes es anterior a T-122. Lo que entró entre
  T-122 y T-116 no lo inventarié: solo entra lo que comparte fila con algo nuevo (dos avisos de
  mercancías peligrosas de T-132, en M306).
- **Textos viejos contra el código de hoy.** Comparé las palabras del texto anotado con el literal
  que el fragmento ubica, para los 326: los 218 de T-112 coinciden en su frase central.

---

## 11. Paso 4 · Android

### 11.1 Los dos archivos

Solo en `android/app/src/debug/`, con finales de línea CRLF como sus vecinos. El contenido es el
de la sección 3.2, sin cambios.

- **Nuevo `android/app/src/debug/res/xml/network_security_config.xml`** (sha256
  `71A65343A9D19664AD6E74D3A9B5BFADF09C82584F33E89A77B264608EA3C51C`; el de la Fase 1 era el
  mismo texto en LF).
- **`android/app/src/debug/AndroidManifest.xml`**: se agrega el comentario y
  `<application android:networkSecurityConfig="@xml/network_security_config"/>`. Lo demás queda
  igual.

`android/app/src/main/`, `src/profile/`, `build.gradle.kts` y `firebase.json` no se tocan.

### 11.2 Los tres APK

Compilados el 7-dic, de 12:19 a 12:24, uno a la vez, para `android-arm64`:

| Variante | Comando | Gradle | Tamaño | sha256 |
|---|---|---:|---:|---|
| debug | `flutter build apk --debug --target-platform android-arm64 --no-pub` | 72.7 s | 97,647,626 | `49d2590f…6d8162` |
| profile | `flutter build apk --profile --target-platform android-arm64 --no-pub` | 53.1 s | 41,340,906 | `53534d59…410d066` |
| release | `flutter build apk --release --target-platform android-arm64` | 38.1 s | 26,255,451 | `401fa56e…f396b3` |

**Medido dentro de cada APK, con `aapt2 dump` del SDK (build-tools 36.1.0):**

| Lo que se busca | debug | profile | release |
|---|---|---|---|
| `android:networkSecurityConfig` en `<application>` | **sí**: `@0x7f0f0002` | no | no |
| `android:usesCleartextTraffic` | no | no | no |
| `xml/network_security_config` en la tabla de recursos | **sí** | no | no |
| Algún XML con `cleartextTrafficPermitted` | **sí**, uno | ninguno | ninguno |
| Algún XML que declare `10.0.2.2` o `127.0.0.1` | **sí**, el mismo | ninguno | ninguno |
| `minSdkVersion` / `targetSdkVersion` | 24 / 36 | 24 / 36 | 24 / 36 |

**Los manifiestos mezclados del árbol real** (`build/app/intermediates/merged_manifests/`): el de
`debug` se diferencia del de `profile` únicamente por el atributo `networkSecurityConfig` y el
comentario que lo explica; el de `release` se diferencia del de `profile` por el permiso
`INTERNET` y `android:debuggable`. Ninguno de los dos trae atributos de red.

Tres cosas que debes saber de estos APK:

- **El `release` está firmado con la clave de depuración** (`CN=Android Debug`): en el árbol no hay
  `android/key.properties`. Sirve como evidencia; no es para distribuir.
- **El primer intento de `release` falló** con `--no-pub`: `GeneratedPluginRegistrant.java` (archivo
  ignorado, generado el 11-nov en modo depuración) registraba `integration_test`, que no entra en
  release. No tiene que ver con este cambio. Se compiló sin `--no-pub`, que regenera ese archivo;
  `pubspec.lock` y `pubspec.yaml` quedaron idénticos byte a byte (sección 14.4).
- **`build/app/outputs/flutter-apk/app-debug.apk`** del 27-oct quedó reemplazado por el de hoy: es
  la carpeta de salida de Flutter. Las carpetas `build/candidata-1.0.5` y
  `build/publicacion-1.0.5` no se tocaron. Los tres APK de hoy están copiados en
  `%TEMP%\t152-f2\android\`.

### 11.3 Lo que esto no demuestra

- Que desde el emulador de Android se llegue al emulador de Firebase por `10.0.2.2`. Eso es la prueba
  de campo (11.4). `10.0.2.2` es el uso que el proyecto ya le da (`SPRINT-4.md`, 10.96:
  `T130_HOST=10.0.2.2`); la página de Android no se dejó leer completa, se corta antes de esa
  sección.
- Nada sobre la app instalada: no se tocó el Honor ni ningún emulador (D15, opción a).

### 11.4 Guía para la prueba de campo en el emulador (D15)

**Qué necesitas:**

1. Los emuladores de Firebase en tu máquina: Auth en **9199** y Firestore en **8181**, bajo el
   proyecto `demo-t79`, como en T-79 (`docs/T79-RESULTADOS.md`, 6.1). `firebase.json` no tiene
   sección de emuladores, así que se arrancan con las opciones de entonces.
2. La **compilación privada del banco**, con el corpus en `assets/t77-corpus/`: el corpus no está en
   el repositorio.
3. Un **dispositivo virtual de Android** (AVD) arrancado, con API 24 o mayor.
4. Una **cuenta del emulador** (correo y contraseña), que no entra al repositorio.

**Pasos:**

1. Arranca los emuladores de Firebase y el AVD. Comprueba el AVD con `flutter devices`.
2. Instala y corre el banco **en debug** (es la única variante con la configuración) y sin
   `adb reverse`. En una sola línea, para PowerShell:

   ```
   flutter run -t tool/t79_replay_main.dart -d <id del AVD> --dart-define=T79_PROJECT=demo-t79 --dart-define=T79_HOST=10.0.2.2 --dart-define=T79_NS=t79emu3 --dart-define=T79_EMAIL=<correo del emulador> --dart-define=T79_PASSWORD=<contraseña del emulador>
   ```

   - `T79_NS` es el almacén local del banco: usa un nombre nuevo para no mezclar con corridas
     anteriores.
   - Los puertos se pueden cambiar con `T79_AUTH_PORT` y `T79_FIRESTORE_PORT` (9199 y 8181 por
     omisión).
   - La otra forma de D14 sigue valiendo: sin `T79_HOST`, con
     `adb reverse tcp:9199 tcp:9199` y `adb reverse tcp:8181 tcp:8181`.
3. Pulsa **«Entrar»** en la barra del banco.
4. **Tiene que pasar:** la barra dice `Sesión: <nombre> · <rol>`, y en `adb logcat` no aparece
   `Cleartext HTTP traffic`.
5. **Control en negativo (deducido, no lo corrí):** el mismo banco con `--profile` no tiene la
   configuración y ahí sí debe salir «Cleartext HTTP traffic … not permitted».
6. Si quieres seguir el caso de T-79 (Preparar oficina, Aprobar solicitudes, Reproducir 177), es el
   mismo banco; esta prueba solo necesita el paso 4.
7. Al terminar: desinstala del AVD (`adb uninstall gt.cmartinez.baystream`) y detén los emuladores.

**Qué anotar:** la línea de `Sesión:` (captura), el AVD y su API, y que `logcat` no tuvo el aviso.

---

## 12. Validación final

Todo bajo semáforo, un comando a la vez, sobre el árbol final (7-dic, 17:50 a 17:55). Evidencia en
`%TEMP%\t152-f2\validacion\`.

| Verificación | Resultado |
|---|---|
| `flutter analyze --no-pub` | `No issues found! (ran in 42.1s)`, rc 0 |
| `flutter test` (una sola corrida) | **2724 passed, 0 failed, 0 skipped**, `All tests passed!`, 2:21, rc 0 |
| `dart tool/t99_capas.dart . …` | 225 archivos, **0 violaciones**, rc 0 |
| Los cuatro pasos de `tool/t99_documentacion.dart` | 922, 66 sin documentar, **92.84 %**, rc 0 |
| `python -I tool/t112_censos.py . … --antes …` (sin `-X utf8`) | 7 archivos; todo en verde salvo **23 mensajes**; rc 1 |
| `// ignore:` nuevos en el diff de `lib`, `test` y `tool` | 0 |
| `SnackBar(` nuevos en el diff de `lib` | 0 |
| `pubspec.lock` y `pubspec.yaml` | idénticos (huellas de la cabecera) |

Ninguna prueba existente cambió. Las dos nuevas son la guarda de capas y la regla `di` en la
autoprueba del instrumento.

---

## 13. Archivos y bloque de Git

**75 rutas**, en cinco commits. `pubspec.yaml` y `pubspec.lock` no cambian.

| Commit | Rutas | Nuevos | Modificados |
|---|---:|---|---|
| 1 · Capas | 16 | `lib/features/vessel/di/composicion.dart`, `lib/features/vessel/domain/entities/voyage_export_format.dart`, `test/t152_capas_guard_test.dart` | 9 archivos de `presentation/`, `domain/entities/entities.dart`, `data/services/export_service.dart`, `tool/t99_capas.dart`, `test/t99_instrumentos_test.dart` |
| 2 · Documentación | 54 | — | 42 de `domain/` y 12 de `data/` |
| 3 · Censo | 2 | — | `tool/t112_censos.py`, `tool/t112_mensajes.py` |
| 4 · Android | 2 | `android/app/src/debug/res/xml/network_security_config.xml` | `android/app/src/debug/AndroidManifest.xml` |
| 5 · Informe | 1 | — | `docs/T152-RESULTADOS.md` |

`export_service.dart` va en el commit de capas y lleva consigo sus dos comentarios de
documentación: `git add` es por archivo y no se puede partir.

**No entran en ningún commit**, aunque `git` los muestre: `docs/entrega-7nov/**` y `docs/t117/**`
(material tuyo que no toqué) ni los archivos ignorados que Flutter regenera.

```bash
# capas: modulo de composicion en di y prueba de guarda
git add -- lib/features/vessel/di/composicion.dart
git add -- lib/features/vessel/domain/entities/voyage_export_format.dart
git add -- test/t152_capas_guard_test.dart
git add -- lib/features/vessel/presentation/pages/departure_baplie_page.dart
git add -- lib/features/vessel/presentation/pages/vessel_overview_page.dart
git add -- lib/features/vessel/presentation/providers/account_admin_providers.dart
git add -- lib/features/vessel/presentation/providers/export_list_providers.dart
git add -- lib/features/vessel/presentation/providers/movement_log_provider.dart
git add -- lib/features/vessel/presentation/providers/port_colors_providers.dart
git add -- lib/features/vessel/presentation/providers/sync_providers.dart
git add -- lib/features/vessel/presentation/providers/vessel_providers.dart
git add -- lib/features/vessel/presentation/providers/voice_recognizer_provider.dart
git add -- lib/features/vessel/domain/entities/entities.dart
git add -- lib/features/vessel/data/services/export_service.dart
git add -- tool/t99_capas.dart
git add -- test/t99_instrumentos_test.dart
git commit -m "Sprint 4: T-152 fase 2, capas: modulo de composicion en di y prueba de guarda"

# documentacion del dominio y los datos al 92.84 por ciento
git add -- lib/features/vessel/data/datasources/hive_movement_data_source.dart
git add -- lib/features/vessel/data/datasources/hive_vessel_data_source.dart
git add -- lib/features/vessel/data/datasources/local_vessel_codec.dart
git add -- lib/features/vessel/data/repositories/departure_export_repository_impl.dart
git add -- lib/features/vessel/data/repositories/export_list_repository_impl.dart
git add -- lib/features/vessel/data/repositories/firebase_session_repository.dart
git add -- lib/features/vessel/data/repositories/firestore_operation_sync.dart
git add -- lib/features/vessel/data/repositories/local_vessel_repository_impl.dart
git add -- lib/features/vessel/data/repositories/movement_log_repository_impl.dart
git add -- lib/features/vessel/data/repositories/source_revisions.dart
git add -- lib/features/vessel/data/repositories/sync_engine.dart
git add -- lib/features/vessel/data/services/pdf_report_service.dart
git add -- lib/features/vessel/domain/entities/bay.dart
git add -- lib/features/vessel/domain/entities/container_slot.dart
git add -- lib/features/vessel/domain/entities/container_unit.dart
git add -- lib/features/vessel/domain/entities/dangerous_goods.dart
git add -- lib/features/vessel/domain/entities/export_list.dart
git add -- lib/features/vessel/domain/entities/hatch_covers.dart
git add -- lib/features/vessel/domain/entities/movement.dart
git add -- lib/features/vessel/domain/entities/operation.dart
git add -- lib/features/vessel/domain/entities/port_color_assignments.dart
git add -- lib/features/vessel/domain/entities/reserved_slot.dart
git add -- lib/features/vessel/domain/entities/stowage_validation_result.dart
git add -- lib/features/vessel/domain/entities/vessel.dart
git add -- lib/features/vessel/domain/entities/vessel_geometry.dart
git add -- lib/features/vessel/domain/entities/vessel_profile.dart
git add -- lib/features/vessel/domain/entities/vessel_voyage.dart
git add -- lib/features/vessel/domain/repositories/account_admin_repository.dart
git add -- lib/features/vessel/domain/repositories/departure_export_repository.dart
git add -- lib/features/vessel/domain/repositories/local_vessel_repository.dart
git add -- lib/features/vessel/domain/repositories/movement_log_repository.dart
git add -- lib/features/vessel/domain/repositories/operation_sync_repository.dart
git add -- lib/features/vessel/domain/repositories/port_colors_repository.dart
git add -- lib/features/vessel/domain/repositories/session_repository.dart
git add -- lib/features/vessel/domain/repositories/voice_recognizer.dart
git add -- lib/features/vessel/domain/services/change_requests.dart
git add -- lib/features/vessel/domain/services/container_stacking_validator.dart
git add -- lib/features/vessel/domain/services/dangerous_goods_validator.dart
git add -- lib/features/vessel/domain/services/departure_baplie_review.dart
git add -- lib/features/vessel/domain/services/departure_baplie_writer.dart
git add -- lib/features/vessel/domain/services/discharge_progress.dart
git add -- lib/features/vessel/domain/services/discharge_sequence.dart
git add -- lib/features/vessel/domain/services/imdg_42_24_data.dart
git add -- lib/features/vessel/domain/services/load_check.dart
git add -- lib/features/vessel/domain/services/loading_operation.dart
git add -- lib/features/vessel/domain/services/loading_plan_progress.dart
git add -- lib/features/vessel/domain/services/operation_progress.dart
git add -- lib/features/vessel/domain/services/operation_sources.dart
git add -- lib/features/vessel/domain/services/operation_state_deriver.dart
git add -- lib/features/vessel/domain/services/reefer_socket_validator.dart
git add -- lib/features/vessel/domain/services/repeated_containers.dart
git add -- lib/features/vessel/domain/services/segregation_rules.dart
git add -- lib/features/vessel/domain/services/stack_weight_validator.dart
git add -- lib/features/vessel/domain/services/voyage_comparison.dart
git commit -m "Sprint 4: T-152 fase 2, documentacion del dominio y los datos al 92.84 por ciento"

# censo de T-112 con anclas por texto e inventario de mensajes desde T-117
git add -- tool/t112_censos.py
git add -- tool/t112_mensajes.py
git commit -m "Sprint 4: T-152 fase 2, censo de T-112 con anclas por texto e inventario de mensajes desde T-117"

# Android: red sin cifrar solo en debug, hacia los emuladores
git add -- android/app/src/debug/res/xml/network_security_config.xml
git add -- android/app/src/debug/AndroidManifest.xml
git commit -m "Sprint 4: T-152 fase 2, Android: red sin cifrar solo en debug, hacia los emuladores"

# informe de resultados
git add -- docs/T152-RESULTADOS.md
git commit -m "Sprint 4: T-152 fase 2, informe de resultados"

git push
```

---

## 14. Incidencias y avisos

1. **Un `git status` que no debí correr.** En el paso de capas ejecuté una vez
   `git status --porcelain`, contra la regla de `AGENTS.md`. Comprobé entonces que no dejó
   `index.lock`. Desde ahí solo hubo consultas de lectura con `GIT_OPTIONAL_LOCKS=0`.
2. **Siete agentes auxiliares cayeron** por el límite de uso de la cuenta, a mitad de la
   documentación. Uno había escrito 10 comentarios antes de caer: los revisé contra el código y
   siguieron valiendo. El resto lo escribí a mano.
3. **Errores míos que el instrumento pilló antes de medir:** un ancla escrita en la carpeta
   equivocada, otra a la que le faltaba un signo, dos decisiones por archivo de T-114 que había
   omitido y una errata («ambiguëdad»). Todos corregidos antes de la primera cifra.
4. **`pub get` corrió una vez**, dentro de la compilación de `release` sin `--no-pub` (11.2).
   Regeneró `android/app/src/main/java/io/flutter/plugins/GeneratedPluginRegistrant.java`
   (ignorado) sin `integration_test`. `pubspec.lock` y `pubspec.yaml`: idénticos. Ningún archivo
   rastreado cambió por fuera de los 75.
5. **Finales de línea.** Git avisa que varios archivos que tocé están en LF y pasarán a CRLF la
   próxima vez que los toque. Es el comportamiento normal de `core.autocrlf`; el diff solo muestra
   contenido.
6. **El censo sale con código 1** hasta que se decida lo de los 23 mensajes (10.5). No es un fallo
   del instrumento: los 7 archivos quedan escritos.

---

## 15. Lo que queda abierto

| # | Qué | De quién |
|---|---|---|
| 1 | Decidir sobre los 23 mensajes sin causa o acción explícita (10.5) | Carlos y Yov |
| 2 | Prueba de campo: el banco en el emulador con `T79_HOST=10.0.2.2` (11.4) | Carlos |
| 3 | Revisión de sustancia de una muestra de 40 comentarios de la documentación (sección 4.3) | Yov |
| 4 | Regla de proceso: repetir los instrumentos en cada aceptación que toque `lib/` (D7) | Yov |
| 5 | Versión y número de la candidata que lleva todo T-152 (D17) | Yov |
| 6 | `lib/c3_reconciliation_screen.dart`: excepción conocida (D4) | anotada |
| 7 | 16 controles con color por variable, heredados de T-114 (10.3) | anotado |
| 8 | Al menos 24 claves de `ValueKey` contadas como visibles desde antes de T-117 (10.6) | anotado |

**Actualizado en la Fase 2 bis (7-dic):** el punto 1 quedó cerrado con la decisión `10.195`. La
lista al día está en la sección 24.

---

## 16. Mensaje para Yov

```text
Yov: T-152 Fase 2 quedó implementada y verificada en el orden de D16 (Capas → Documentación → Censo
→ Android), con D1 a D17 en (a). Sin commits: el bloque para Carlos está en
docs/T152-RESULTADOS.md, sección 13.

- **Capas:** de 15 a 0 violaciones. Nuevo `lib/features/vessel/di/composicion.dart` (11 proveedores
  mudados y 3 nuevos), `VoyageExportFormat` pasado al dominio, regla `di` en `tool/t99_capas.dart`
  y prueba de guarda `test/t152_capas_guard_test.dart`. Ninguna prueba existente cambió.
  `lib/c3_reconciliation_screen.dart` queda como excepción conocida (D4, opción a).
- **Documentación:** de 70.39 % a 92.84 % (922 miembros, 66 sin documentar; dominio y datos en 0).
  944 líneas `///` con contrato real en 55 archivos. Falta tu revisión de sustancia de una muestra
  de 40 y la regla de proceso de D7.
- **Censo:** corre sin `-X utf8` y escribe los 7 archivos. 0 cadenas sin decisión, 0 claves muertas
  (anclas por texto), idioma (a) 100 %, S20 y 11 archivos con pantalla, 2 bordes excluidos,
  Material 3 con 0 colores fijos y 0 controles sin pantalla.
- **Mensajes:** tabla completa, 326 (217 de T-112 y 109 nuevos desde T-117; M117 retirado con su
  motivo). 303 de 326 con causa y acción explícitas (92.9 %): los 217 de T-112 siguen al 100 %,
  pero 23 mensajes nuevos de T-130, T-132, T-143, T-147 y T-149 no dicen la causa o la acción. Los
  dejé tal cual, con el texto que les falta en la tabla T8. Decisión de ustedes: reescribir 15 con
  el texto propuesto y declarar 8, u otra redacción. Hasta decidirlo, el censo sale con código 1
  solo por eso.
- **Android:** `network_security_config.xml` y el manifiesto, solo en `src/debug`. Tres APK
  compilados e inspeccionados con `aapt2`: `debug` trae el atributo y el recurso; `profile` y
  `release`, ninguno. Falta la prueba de campo de Carlos en el emulador (guía en 11.4).
- **Validación final:** `flutter analyze --no-pub` limpio; `flutter test` 2724 passed, 0 failed,
  0 skipped, en una sola corrida. `pubspec.yaml` y `pubspec.lock` sin cambio.

Incidencias: corrí una vez `git status --porcelain` por error en el paso de capas (no dejó
`index.lock`); siete agentes auxiliares cayeron por el límite de uso y seguí a mano; `pub get`
corrió una vez dentro de la compilación de `release`, sin tocar `pubspec`. Detalles en la sección 14
del informe.
```

---

# T-152 · Fase 2 bis · Cierre de los 23 mensajes del censo

**O-143-2** (censo de cadenas de T-112) · RNF-006 (mensajes con causa y acción)

- **Fecha:** 7-dic de 2026. **Punta:** `f624406`, la decisión `10.195`: aplicar la sección 10.5 tal
  cual. No hay commits: los hace Carlos con el bloque de la sección 22.
- **Qué es:** los 15 mensajes de A con el texto propuesto, los 8 de B y C declarados en la tabla del
  censo y las cuatro comprobaciones de siempre, repetidas sobre el árbol final.
- **Qué no cambia:** ningún texto de la app fuera de esos 15, y ninguno de los 8 declarados;
  `pubspec.yaml`, `pubspec.lock`, `lib/main.dart`, `lib/latency_test_screen.dart`,
  `lib/c3_reconciliation_screen.dart`, `analysis_options.yaml`,
  `docs/T149-firestore.rules.propuesta` ni `.claude/settings.local.json`. Huellas antes y después:
  `pubspec.lock` `b035f52c…`, `pubspec.yaml` `40ad8d61…`, idénticas.
- **Cómo leerlo:** como las fases anteriores (medido, leído, deducido). Todo lo **medido** está en
  `%TEMP%\t152-f2bis\`.

**En cuatro líneas:**

- **Censo:** de código 1 a **código 0**. Mensajes: **318 con causa y acción explícitas (97.5 %) y 8
  declarados: 326 de 326**. Lo demás no se movió.
- **Textos:** 15 mensajes reescritos con la redacción de 10.5, en 11 archivos de `lib/`. Cuatro
  aserciones de tres pruebas cambian su texto esperado; ninguna pierde fuerza.
- **Instrumento:** la tabla declara a los 8 con su clase y su motivo, como las exclusiones de
  Material 3. Nada de T-98 (`tool/t98c_*.py`) se toca.
- **Validación:** capas con 0 violaciones; `flutter analyze --no-pub` limpio; `flutter test`
  **2724 passed, 0 failed, 0 skipped**, en una sola corrida.

---

## 17. Resultado

| Medida | Fase 2 | Hoy |
|---|---|---|
| Código de salida del censo | 1 | **0** |
| Mensajes con causa y acción explícitas | 303 de 326 (92.9 %) | **318 de 326 (97.5 %)** |
| Declarados, con su clase y su motivo | 0 | **8** (2 con la acción en pantalla, 6 de estado) |
| **Cubiertos (explícitas y declarados)** | 303 de 326 | **326 de 326** |
| Dicen la causa | 324 | 326 |
| Dicen la acción | 304 | 318 |
| Capas | 0 violaciones | 0 violaciones |
| `flutter analyze --no-pub` | limpio | limpio |
| `flutter test` | 2724 passed | 2724 passed |

Los que no dicen la acción, o la dicen implícita, son hoy exactamente los 8 declarados: en el
resumen, la lista `sin_causa_o_accion` y la lista `ids_declarados` traen los mismos identificadores.

**Por grupo, lo nuevo desde T-117.** Los 217 de T-112 siguen en 217 de 217.

| Grupo | Mensajes | Explícitas en la Fase 2 | Explícitas hoy | Declarados | Cubiertos |
|---|---:|---:|---:|---:|---:|
| Administrar cuentas: la nube (T-149) | 14 | 13 | 14 | 0 | 14 |
| Administrar cuentas: la pantalla y el aviso de la cuenta | 7 | 4 | 7 | 0 | 7 |
| Cuentas autorizadas: el formulario | 6 | 5 | 6 | 0 | 6 |
| Colores de puerto (T-115 y T-144) | 18 | 17 | 18 | 0 | 18 |
| Publicar, reemplazar y agregar: la nube | 12 | 12 | 12 | 0 | 12 |
| Publicar, reemplazar y agregar: lo que decide este equipo | 8 | 7 | 8 | 0 | 8 |
| Agregar un plan: la banda y el diálogo (T-130) | 5 | 4 | 5 | 0 | 5 |
| Matrícula repetida en más de una celda (T-147) | 4 | 4 | 4 | 0 | 4 |
| Avisos de lectura del BAPLIE, los nuevos | 4 | 3 | 4 | 0 | 4 |
| BAPLIE de salida, los nuevos (T-132 y T-147) | 15 | 8 | 13 | 2 | 15 |
| Listado de la agencia, los nuevos | 13 | 8 | 9 | 4 | 13 |
| La operación cerrada (T-143 y T-147) | 3 | 1 | 1 | 2 | 3 |
| **Total nuevos** | **109** | **86** | **101** | **8** | **109** |

**Lo que no se movió, medido renglón por renglón contra el censo de la Fase 2** (18.2): 8476
cadenas, 2646 visibles (2517 en español y 129 sin idioma), (a) y (b) en 100 % en las cuatro
lecturas, 0 cadenas sin decisión, 248 anclas de idioma vivas y 0 muertas, Material 3 con 303
controles incluidos y 18 excluidos, 0 colores fijos y 0 controles sin pantalla, 39 envolturas y
M117 retirado con su motivo.

---

## 18. Grupo A: los 15 textos

### 18.1 Qué se hizo

Cada texto con la redacción de la tabla de 10.5. Donde esa tabla corta con «…», la frase completa
de la T8 del censo de la Fase 2, que es la que 10.5 manda leer. Dos aplicaciones que conviene que
sepan:

- **M276.** La propuesta parte el texto en «sigue abierta» y cambia el resto. La regla («solo se
  empieza otra cuando la oficina la cierra») queda dicha como acción: «Espera a que la oficina la
  cierre para empezar otra». Si quieren conservar también la regla, es una línea.
- **M309.** La propuesta está escrita para el plural («que los incluye»). La variante de un solo
  lleno dice «que lo incluye», para que concuerde.

| # | Archivo:línea | Antes | Hoy |
|---|---|---|---|
| M225 | `firestore_account_admin_repository.dart:344` | La cuenta no tiene UID con qué guardarla. | La cuenta no tiene UID con qué guardarla: es un error interno de la aplicación. Inténtalo de nuevo y, si se repite, reinicia la aplicación. |
| M235 | `account_admin_page.dart:277` | …hasta que el responsable la reactive. | …hasta que el responsable la reactive. Pídele al responsable que la reactive. |
| M236 | `account_admin_page.dart:280` | …le quitó el rol. Se cerró la administración de cuentas. | …le quitó el rol. Se cerró la administración de cuentas; para recuperarlo, pídeselo a otro administrador. |
| M239 | `aviso_de_la_desactivacion.dart:11` | …hasta que el responsable la reactive. | …hasta que el responsable la reactive. Pídele al responsable que la reactive. |
| M243 | `authorized_account.dart:110` | …quién registró cada movimiento. | …quién registró cada movimiento. Escríbelo. |
| M263 | `port_colors_section.dart:163` | …se usa la tabla local hasta recuperar la conexión. | …se usa la tabla local. Si tienes red, revisa que tu cuenta sea de oficina autorizada e inténtalo de nuevo. |
| M276 | `operation_sources.dart:157` | …sigue abierta: solo se empieza otra cuando la oficina la cierra. | …sigue abierta. Espera a que la oficina la cierre para empezar otra. |
| M288 | `dialogo_agregar_plan.dart:58` | …es el viaje {m}. | …es el viaje {m}. Confirma solo si es la escala y el viaje correctos. |
| M295 | `voyage_summary_card.dart:391` | …el vacío de cada una se asigna al cargar. | …el vacío de cada una se asigna al cargar. Revisa esas celdas con quien hizo el plan. |
| M298 | `departure_baplie_writer.dart:247` | Elige el dato válido en cada discrepancia antes de guardar el BAPLIE de salida. | Hay discrepancias sin resolver. Elige el dato válido en cada una antes de guardar el BAPLIE de salida. |
| M301 | `departure_baplie_writer.dart:489` | …el destino final no se escribió. | …el destino final no se escribió. Corrige el POD en el listado y vuelve a importarlo. |
| M304 | `departure_baplie_writer.dart:588` | …Se conserva el DGS completo del plan. | …Se conserva el DGS completo del plan; verifica la declaración de peligrosas con la agencia. |
| M309 | `departure_baplie_page.dart:153` | …porque no tienen fila en el listado: {cuáles}. | …porque no tienen fila en el listado: {cuáles}. Importa el listado de la agencia que los incluye. |
| M311 | `departure_baplie_page.dart:214` | La operación no tiene un listado de la agencia. | La operación no tiene un listado de la agencia: impórtalo desde «Listado de la agencia» para ver qué filas no cargaron. |
| M322 | `loading_controls.dart:53` | {contenedor} espera el listado de la agencia. | {contenedor} espera el listado de la agencia: impórtalo para cargarlo. |

Las líneas son las de hoy. Tres difieren de la tabla de 10.5 porque los textos de arriba sumaron
líneas (M304 y M311) o porque el censo ancla el mensaje en su rótulo y el texto está más abajo
(M295: ancla en la 331, texto en la 391).

### 18.2 Cómo se comprobó

**Medido**, con un script aparte que vive solo en `%TEMP%\t152-f2bis\verifica.py` (99
comprobaciones, 0 fallos):

- **La redacción es la aprobada.** Cada frase nueva está en el código (con las piezas del literal
  pegadas, como las une Dart) y en la tabla del censo.
- **De la vieja no queda nada.** Los restos del texto anterior no siguen en el archivo. Y el
  control al revés: esos mismos restos sí están en `HEAD` (15 de 15) y las frases nuevas no están
  (ninguna). Así se prueba que la comprobación distingue.
- **No cambió nada más.** Del censo de la Fase 2 al de hoy cambian exactamente 16 cadenas, las de
  esos 15 mensajes (M309 tiene dos variantes), en los 11 archivos de `lib/`. Las otras 8460 son
  iguales en regla, visibilidad, canal e idioma; las 13 nuevas visibles están en español.
- **La tabla también.** Las únicas filas de mensajes que cambian son las 23 de 10.195. 18 mensajes
  y 52 controles bajan de línea por las ediciones, y solo en archivos tocados.

### 18.3 Las pruebas

Busqué los textos viejos en `test/` e `integration_test/` con dos barridos (la frase exacta y
fragmentos sueltos). Solo cuatro aserciones comparan la cadena completa. Cambian su texto esperado
y nada más:

| Prueba | Mensaje | Qué cambia |
|---|---|---|
| `test/t149_account_admin_test.dart` (dos aserciones) | M236 y M235 | `find.text(…)` con el texto nuevo |
| `test/t130_plan_pantallas_test.dart` | M288 | `find.text(…)` con el texto nuevo |
| `test/t147e2_salida_test.dart` | M301 | `contains(…)` del aviso, ahora con la acción |

Las demás pruebas que tocan estos textos siguen tal cual y siguen pasando: comparan por la constante
`textoDeLaDesactivacion`, por clave o por un fragmento que no cambió (`test/t147_lector_test.dart`,
`test/t132_departure_fidelity_test.dart`, `test/t122c2_vacio_con_numero_test.dart` y dos `contains`
de `t149`). No se agregó ni se quitó ninguna prueba: la suite sigue en 2724.

---

## 19. Grupos B y C: los 8 declarados

Un aviso se declara en su fila de la tabla con dos cosas: su **clase** (`declarado=`) y su
**motivo** (la columna `arreglo`, que antes decía qué faltaba). El censo lo cuenta como cubierto, lo
lista en la T8 con su clase y su motivo, y no le exige arreglo. Declararlo no cambia su texto: los 8
dicen hoy lo mismo que en la Fase 2 (medido). Las dos clases:

- **Aviso con la acción en pantalla.** La acción se lee en la misma pantalla, al lado del aviso;
  repetirla sería decirlo dos veces.
- **Aviso de estado sin acción propia.** Dice lo que pasó o lo que la app hizo; no hay nada que
  hacer.

| # | Dónde | Clase | Motivo escrito |
|---|---|---|---|
| M306 | `departure_baplie_writer.dart:665` | acción en pantalla | La fila solo enfrenta los dos datos; la acción está en el encabezado de la misma lista («Elige el dato válido para cada contenedor. No se puede guardar hasta resolver todas las discrepancias.») y en sus botones de elección. Con las dos filas de mercancías peligrosas. |
| M312 | `export_list_import_page.dart:122` | acción en pantalla | El encabezado dice que no se importó; la acción viene en cada conflicto que lista («…corrige uno con el lápiz o quita el «también llena» que sobra»). |
| M302 | `departure_baplie_writer.dart:503` | estado | Dice qué dato mandó en el destino final (el del listado, D6 de T-132) y cuál decía el plan; no hay nada que hacer. |
| M315 | `export_list_import_page.dart:436` | estado | Dice lo que la app hizo con la equivalencia guardada en este dispositivo (no la usó) y por qué; la ficha donde aparece es la de la equivalencia que se aplicó, con su botón para corregirla. |
| M316 | `export_list_import_page.dart:853` | estado | Cuenta las canceladas del listado que no afectan a esta escala: el plan no carga ninguna y no hay nada que hacer. Su hermana, la de las que el plan sí carga, trae la acción. |
| M318 | `export_list_import_page.dart:960` | estado | Dice el efecto del listado nuevo sobre lo ya registrado, que no se pierde ni cambia (lo dice el encabezado de la tarjeta); no hay nada que hacer. |
| M326 | `aviso_del_cierre.dart:12` | estado | Avisa de un hecho de la oficina y de su consecuencia: la operación queda de consulta, y la píldora y «Nube y cuenta» la dicen cerrada; en esta pantalla no hay nada que hacer. |
| M327 | `sync_status_chip.dart:42` | estado | Cuenta lo que la nube rechazó y por qué: con la operación cerrada, registrar de nuevo se rechaza otra vez; no hay nada que hacer. |

Cada motivo se leyó en el código de esa pantalla; no se supuso. **Si más adelante se quiere que
alguno diga la acción**, basta con quitar su `declarado=` y cambiar el texto: el censo vuelve a
exigírselo y, si no lo dice, sale con código 1.

---

## 20. Qué cambió en el instrumento

**`tool/t112_mensajes.py` (la tabla).**

- `m()` recibe `declarado=`: la clase del aviso, `EN_PANTALLA` o `DE_ESTADO`. Dos guardas en la
  misma función: no se declara un mensaje que ya dice la causa y la acción (se contaría dos veces),
  ni con una clase que no sea esas dos. El censo se detiene si pasa.
- Los 8 declarados conservan su juicio (`accion='no'` o `'impl.'`) y su texto; `arreglo` trae su
  motivo. Desaparece `NO_HAY_ACCION`, el genérico de «decisión de producto».
- Los 15 de A pasan a causa y acción «sí», sin `arreglo`, con su texto nuevo y el fragmento que los
  ubica.

**`tool/t112_censos.py`.**

- Métricas nuevas: `declarados`, `declarados_por_clase` y `cubiertos` (explícitas más declarados).
- La comprobación de cierre se llama ahora «mensajes sin causa o sin acción explícitas **y sin
  declarar**». Las otras tres no cambian.
- T6 gana tres renglones (las dos clases de declarados y los cubiertos). T8 ya no es la lista de
  pendientes: trae a los declarados con su clase y su motivo, y una sección «sin declarar» solo si
  queda alguno (hoy no queda).
- `mensajes.csv` gana la columna `declarado`. En `resumen.json`, `declarados` es el conteo; los
  identificadores van en `ids_declarados`; `sin_causa_o_accion_sin_declarar` es lo que impide cerrar
  en verde.

**No se tocan** los módulos de T-98 (`tool/t98c_*.py`). La invocación es la de siempre, sin
`-X utf8`:

```
python -I tool/t112_censos.py . %TEMP%\t152-f2bis\censo --antes %TEMP%\t152-f2bis\head
```

`--antes` es el `lib/` de `5406e20`, exportado de nuevo para esta fase con `git archive` (155
archivos).

---

## 21. Validación final

Todo sobre el árbol final (7-dic, 23:38 a 23:41), con un comando de Dart o Flutter a la vez.
Evidencia en `%TEMP%\t152-f2bis\`: `censo\`, `censo-salida.txt`, `capas-2\` y
`validacion\*-final.txt`.

| Verificación | Resultado |
|---|---|
| `python -I tool/t112_censos.py . … --antes …` (sin `-X utf8`) | **rc 0**; 7 archivos y `huellas.json`; 318 explícitas + 8 declaradas = 326 |
| Verificación aparte del censo (`verifica.py`) | 99 comprobaciones, 0 fallos (18.2) |
| `dart tool/t99_capas.dart . …` | 225 archivos, **0 violaciones**, rc 0 |
| `flutter analyze --no-pub` | `No issues found! (ran in 5.8s)`, rc 0 |
| `flutter test` (una sola corrida) | **2724 passed, 0 failed, 0 skipped**, `All tests passed!`, 2:19, rc 0 |
| `// ignore:` añadidos en `lib`, `test` y `tool` | 0 |
| `SnackBar(` añadidos en `lib` | 0 |
| `pubspec.lock` y `pubspec.yaml` | idénticos (huellas de la cabecera) |

**Por qué hay dos corridas de la suite.** La primera (23:34, 2724 passed) sirvió de ensayo: al
revisar el diff después encontré dos detalles de formato míos en `dialogo_agregar_plan.dart` (una
línea de 82 columnas y un `key:` con dos espacios menos que en `HEAD`), los corregí y repetí la
secuencia completa. La que vale es la segunda, sobre el árbol que queda (23.2).

**Lo que esto no demuestra.** Los 15 textos no se vieron en un dispositivo: se probaron por las
pruebas que los dibujan y por la comparación con la redacción aprobada.

---

## 22. Archivos y bloque de Git

**17 rutas**, en dos commits. `pubspec.yaml` y `pubspec.lock` no cambian.

| Commit | Rutas | Qué lleva |
|---|---:|---|
| 1 · Mensajes y censo | 16 | 11 archivos de `lib/`, 3 de `test/` y los 2 del censo (`tool/t112_censos.py`, `tool/t112_mensajes.py`) |
| 2 · Informe | 1 | `docs/T152-RESULTADOS.md` |

Los textos y el censo van en el mismo commit a propósito. La tabla ubica cada mensaje por un
fragmento de su código, y esos fragmentos cambian con los 15 textos: partidos en dos commits, el
censo quedaría roto entre uno y otro («Fragmento no encontrado»). Además `tool/t112_censos.py` lee
la columna `declarado` que ahora escribe `tool/t112_mensajes.py`.

**No entran en ningún commit**, aunque `git` los muestre: `docs/entrega-7nov/**` y `docs/t117/**`
(material tuyo que no toqué); ni `test/t114_fase3_correccion_test.dart` ni los tres
`windows/flutter/generated_*`, que al empezar la sesión la foto del árbol mostraba como modificados
sin cambio de contenido (23.5).

```bash
# cierre de los 23 mensajes del censo: 15 reescritos y 8 declarados
git add -- lib/features/vessel/data/repositories/firestore_account_admin_repository.dart
git add -- lib/features/vessel/domain/entities/authorized_account.dart
git add -- lib/features/vessel/domain/services/departure_baplie_writer.dart
git add -- lib/features/vessel/domain/services/operation_sources.dart
git add -- lib/features/vessel/presentation/pages/account_admin_page.dart
git add -- lib/features/vessel/presentation/pages/departure_baplie_page.dart
git add -- lib/features/vessel/presentation/widgets/aviso_de_la_desactivacion.dart
git add -- lib/features/vessel/presentation/widgets/dialogo_agregar_plan.dart
git add -- lib/features/vessel/presentation/widgets/loading_controls.dart
git add -- lib/features/vessel/presentation/widgets/port_colors_section.dart
git add -- lib/features/vessel/presentation/widgets/voyage_summary_card.dart
git add -- test/t130_plan_pantallas_test.dart
git add -- test/t147e2_salida_test.dart
git add -- test/t149_account_admin_test.dart
git add -- tool/t112_mensajes.py
git add -- tool/t112_censos.py
git commit -m "Sprint 4: T-152 fase 2 bis, cierre de los 23 mensajes del censo: 15 reescritos y 8 declarados"

# informe de resultados
git add -- docs/T152-RESULTADOS.md
git commit -m "Sprint 4: T-152 fase 2 bis, informe de resultados"

git push
```

---

## 23. Incidencias y avisos

1. **Una palabra que se me cayó.** Al partir M225 en líneas quedó «si repite» en vez de «si **se**
   repite». Lo pilló la comprobación de 18.2 contra la redacción aprobada, antes de la primera
   corrida de la suite. Corregido.
2. **Dos detalles de formato míos**, encontrados al revisar el diff después de la primera corrida
   de la suite: en `dialogo_agregar_plan.dart`, una línea de 82 columnas (el archivo no pasaba de
   79) y un `key:` que quedó con dos espacios menos que en `HEAD`. Corregidos, y la validación se
   repitió completa (21).
3. **Errores míos que pillé antes de medir:** texto basura que se coló al final de un reemplazo en
   `tool/t112_censos.py` (lo leí y lo quité), y en `resumen.json` la lista de identificadores pisaba
   al conteo con la misma clave `declarados` (lo pilló la verificación aparte; hoy la lista es
   `ids_declarados`).
4. **Git.** No corrido `git status`. Solo consultas de lectura con `GIT_OPTIONAL_LOCKS=0`:
   `git diff`, `git log`, `git show`, `git ls-files` y `git archive` (para sacar a `%TEMP%` el
   `lib/` de `5406e20`).
5. **Cuatro archivos modificados que no son de esta fase.** Al empezar la sesión, la foto del árbol
   mostraba `test/t114_fase3_correccion_test.dart` y los tres `windows/flutter/generated_*` como
   modificados. `git diff --numstat` no les encuentra cambio de contenido y su fecha de modificación
   es de octubre. No los toqué; no van en el bloque.
6. **La documentación (92.84 %) no se midió de nuevo.** No cambió ningún miembro público ni ningún
   `///` de dominio ni de datos. El único comentario que toqué es el de `textoDeLaDesactivacion`
   (presentación), y sigue documentando a su constante.
7. **Los scripts de captura web de T-122** (`tool/t122_c1_captura_web.py` y
   `tool/t122_c2_captura_web.py`) esperan dos fragmentos de los textos que cambiaron («porque no
   tiene fila en el listado», «espera el listado de la agencia»). Los dos siguen en el texto nuevo
   (leído). No los corrí.
8. **El instrumento de capas no reutiliza una carpeta de salida.** La corrida definitiva está en
   `%TEMP%\t152-f2bis\capas-2\`.
9. **Finales de línea**, como en la Fase 2: Git avisa que varios archivos que toqué están en LF y
   pasarán a CRLF la próxima vez que los toque; el diff solo muestra contenido.
10. **Flutter avisó de una versión nueva disponible.** No actualicé nada.
11. **La conexión con la API se cortó** a mitad de la sesión, con la verificación de los 15 ya en
    verde. Se retomó desde ahí; el árbol no cambió durante el corte.

---

## 24. Lo que queda abierto

El punto 1 de la sección 15 quedó cerrado con la decisión `10.195` y esta fase. Lo que sigue:

| # | Qué | De quién |
|---|---|---|
| 1 | Ver los 15 textos en pantalla en la próxima aceptación; en especial M276, donde la regla quedó dicha como acción (18.1) | Carlos y Yov |
| 2 | Prueba de campo: el banco en el emulador con `T79_HOST=10.0.2.2` (11.4) | Carlos |
| 3 | Revisión de sustancia de una muestra de 40 comentarios de la documentación (sección 4.3) | Yov |
| 4 | Regla de proceso: repetir los instrumentos en cada aceptación que toque `lib/` (D7) | Yov |
| 5 | Versión y número de la candidata que lleva todo T-152 (D17) | Yov |
| 6 | `lib/c3_reconciliation_screen.dart`: excepción conocida (D4) | anotada |
| 7 | 16 controles con color por variable, heredados de T-114 (10.3) | anotado |
| 8 | Al menos 24 claves de `ValueKey` contadas como visibles desde antes de T-117 (10.6) | anotado |

---

## 25. Mensaje para Yov

```text
Yov: T-152 Fase 2 bis quedó implementada y verificada, aplicando la sección 10.5 tal cual (10.195).
Sin commits: el bloque para Carlos está en docs/T152-RESULTADOS.md, sección 22.

- **Censo en verde:** sale con código 0 (en la Fase 2 salía 1 solo por estos 23 mensajes).
  Mensajes: 318 de 326 con causa y acción explícitas (97.5 %, antes 92.9 %) y 8 declarados con su
  clase y su motivo: 326 de 326 cubiertos. Lo demás es idéntico al censo de la Fase 2, comparado
  renglón por renglón: idioma (a) 100 %, 0 cadenas sin decisión, 0 claves muertas, Material 3
  limpio.
- **Los 15 textos** de A se reescribieron con la redacción propuesta (11 archivos de lib/). Dos
  notas: en M276 la regla quedó dicha como acción, como literalmente decía la propuesta; y el
  singular de M309 dice «que lo incluye». Cuatro aserciones de tres pruebas cambiaron su texto
  esperado; ninguna pierde fuerza.
- **Los 8 de B y C** están declarados en la tabla del censo, como las exclusiones de Material 3:
  2 «con la acción en pantalla» y 6 «de estado sin acción propia», cada uno con su motivo leído en
  el código. Su texto no cambió.
- **Validación final:** capas 0 violaciones; flutter analyze --no-pub limpio; flutter test 2724
  passed, 0 failed, 0 skipped, en una sola corrida. pubspec.yaml y pubspec.lock sin cambio.
- **Incidencias:** se me cayó una palabra en un texto (el «se» de «si se repite») y la pilló la
  comprobación contra la redacción aprobada antes de cualquier prueba; dos detalles de formato míos
  que corregí tras la primera corrida, con la validación repetida completa. Sin git status, sin
  dispositivos, sin Firebase. Detalles en la sección 23 del informe.
- **Pendiente suyo:** ver los 15 textos en pantalla en la próxima aceptación; en especial M276.
```


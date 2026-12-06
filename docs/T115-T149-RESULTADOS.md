# T-115 y T-149 (RF-035) · Colores de puerto de la oficina y rol de administrador

**Rama:** `sprint-4` · **Carpeta:** `C:\Proyectos\baystream-rediseno`
**Base verificada:** commit `e505528` (Fase 1) → `8c483d2` (Fase 2 · Entrega 1, decisión `10.181`, piso `2601`) → `1c5d925` (Fase 2 · Entrega 2, decisión `10.183`, piso `2617`).
**Estado:** Fase 2 · Entrega 1 completada y aceptada por GLM (PASA; decisión `10.183`). Fase 2 · Entrega 2 (T-149 / RF-035) completada (piso `2617`; la suite queda en `2665`, `analyze` en cero en carpeta y copia limpia). Pendiente revisión de Yov y aceptación independiente.

---

## Fase 1 · Diagnóstico y propuesta unificada (T-115 y RF-035)

### 0. Paso 0 · Verificación de entorno y archivos leídos

- **Punta confirmada** (`git log --oneline -5`, solo lectura):
  - `e505528 Sprint 4: decision 10.180, la 1.0.4 publicada y cotejada en vivo en los tres clientes`
  - `a45d267 Sprint 4: mezcla de master a sprint-4, con la 1.0.4`
  - `4090b81 Sprint 4: la 1.0.4, mezcla de sprint-4 a master`
  - `c37ec7c Sprint 4: corrige formato de decisiones 10.177 y 10.179 en SPRINT-4.md`
  - `a760411 Sprint 4: decision 10.179, candidata 1.0.4+13 y lista de publicacion revisadas y listas`
- **Restricciones respetadas en esta fase:** no se tocó `lib/`, `test/`, `tool/`, `pubspec.*`, `firestore.rules`, `DESIGN.md` ni `SPRINT-4.md`; no se creó ningún archivo `*.rules*`; no se ejecutó `git status`, comandos Git de escritura, Flutter, Dart ni Firebase; todos los ejemplos usan identificadores sintéticos (`TSTU…`, `uid-admin-1`, `MXVER`, `PABLB`).
- **Archivos leídos completos o en las secciones pertinentes:**
  - Gobierno y diseño: `AGENTS.md`, `CLAUDE.md`, `SPRINT-3.md` (sección 2), `SPRINT-4.md` (sección 2 y decisiones `10.6`, `10.14`, `10.111`, `10.114`, `10.117`, `10.122`, `10.123`, `10.179`, `10.180`), `DESIGN.md` (secciones `5.3`, `13.4`, `13.12`), `docs/T130-firestore.rules.propuesta`.
  - Paleta, tema y diseño: `lib/core/design/bs_categorico.dart`, `lib/core/design/bs_colores_semanticos.dart`, `lib/core/design/bs_tema.dart`, `lib/core/design/bs_paleta.dart`, `lib/core/design/bs_iconos.dart`, `lib/core/design/design.dart`, `lib/core/design/componentes/bs_distintivo_de_rol.dart`, `lib/core/design/componentes/bs_caja_de_codigo.dart`, `lib/core/design/componentes/bs_panel_en_vivo.dart`, `lib/core/app.dart`.
  - Dominio: `lib/features/vessel/domain/services/un_locode.dart`, `lib/features/vessel/domain/entities/movement.dart`, `lib/features/vessel/domain/repositories/session_repository.dart`, `lib/features/vessel/domain/repositories/local_vessel_repository.dart`, `lib/features/vessel/domain/services/change_requests.dart`.
  - Datos y sincronización: `lib/features/vessel/data/repositories/firebase_session_repository.dart`, `lib/features/vessel/data/repositories/firestore_operation_sync.dart`, `lib/features/vessel/data/repositories/sync_engine.dart`, `lib/features/vessel/data/repositories/local_only_operation_sync.dart`, `lib/features/vessel/data/repositories/operation_sync_factory.dart`, `lib/features/vessel/data/datasources/hive_vessel_data_source.dart`, `lib/features/vessel/data/repositories/local_vessel_repository_impl.dart`.
  - Presentación: `lib/features/vessel/presentation/providers/sync_providers.dart`, `lib/features/vessel/presentation/providers/plano_providers.dart`, `lib/features/vessel/presentation/providers/theme_preference_provider.dart`, `lib/features/vessel/presentation/providers/oficina_providers.dart`, `lib/features/vessel/presentation/pages/cloud_page.dart`, `lib/features/vessel/presentation/pages/parameters_page.dart`, `lib/features/vessel/presentation/pages/vessel_overview_page.dart`, `lib/features/vessel/presentation/pages/departure_baplie_page.dart`, `lib/features/vessel/presentation/pages/change_requests_page.dart`, `lib/features/vessel/presentation/widgets/bay_plan_view.dart`, `lib/features/vessel/presentation/widgets/filtros_de_la_lista.dart`, `lib/features/vessel/presentation/widgets/containers_list_view.dart`, `lib/features/vessel/presentation/widgets/voyage_stats_view.dart`, `lib/features/vessel/presentation/widgets/sync_status_chip.dart`, `lib/features/vessel/presentation/widgets/office_plan_controls.dart`, `lib/features/vessel/presentation/widgets/loading_plan_controls.dart`, `lib/features/vessel/presentation/widgets/loading_controls.dart`, `lib/features/vessel/presentation/widgets/hatch_operation_controls.dart`, `lib/features/vessel/presentation/widgets/plan_drag_confirmation.dart`, `lib/features/vessel/presentation/formatters/operation_text.dart`.
  - Pruebas y baterías de reglas: `test/t114_tema_cache_test.dart`, `test/t79_cloud_page_test.dart`, `test/t131_distintivo_test.dart`, `tool/t80_reglas.mjs`, `tool/t113_reglas.mjs`, `tool/t113_reglas_abuso.mjs`, `tool/t127_reglas_revision.mjs`, `tool/t130_reglas_plan.mjs`, `tool/t141_reglas_abuso.mjs`, `tool/t141_baterias.ps1`.

---

### 1. Diagnóstico en código (archivo y línea)

#### 1.1 T-115 · Colores de puerto asignados por la oficina

1. **Tabla fija, ranuras libres y respaldo FNV-1a (`lib/core/design/bs_categorico.dart`)**
   - `ranurasCategoricas = 24` (`bs_categorico.dart:5`): 12 tonos (`nombresDeTono`, líneas `8–21`) en dos luminosidades (`0–11` suaves, `12–23` intensas), repartidos a saltos mediante `tonosPorRanura = [11, 6, 3, 9, 1, 8, 4, 0, 10, 5, 2, 7]` (`bs_categorico.dart:30–33`, decisión `10.14` / `DESIGN.md` 13.4).
   - `tablaFijaDePuertos` (`bs_categorico.dart:40–56`): 15 puertos fijos en ranuras `0–14` (`JMKIN: 0`, `USHOU: 1`, `GTSTC: 2`, `JMKCT: 3`, `PAMIT: 4`, `COSPC: 5`, `JMKWL: 6`, `PACCT: 7`, `GTPBR: 8`, `USPEF: 9`, `PAONX: 10`, `VEPBL: 11`, `VELAG: 12`, `COCTG: 13`, `USMSY: 14`).
   - `primeraRanuraLibreDePuertos = 15` (`bs_categorico.dart:60`): las **9 ranuras libres (`15–23`)** corresponden todas a tonos intensos ya verificados en contraste AA (15 uva, 16 ámbar, 17 índigo, 18 verde mar, 19 arcilla, 20 magenta, 21 turquesa, 22 oliva, 23 cobalto; `bs_colores_semanticos.dart:483–500` en claro y `:534–551` en oscuro).
   - `tablaFijaDeTipos` (`bs_categorico.dart:64–78`): 13 tipos ISO de vacío en ranuras `0–12`.
   - `tablaFijaConfirmada` (`bs_categorico.dart:85–88`): combina ambas tablas (sin colisión de llaves porque los puertos tienen 5 caracteres y los tipos ISO 4).
   - `ranuraCategorica(codigo, {tablaFija})` (`bs_categorico.dart:117–122`): normaliza con `codigo.trim().toUpperCase()`, consulta `tablaFija[clave]` y, si no está, aplica `fnv1a32(clave) % 24` (`bs_categorico.dart:95–108`, seguro en VM y JS).

2. **Extensión semántica, tema y caché (`bs_colores_semanticos.dart`, `bs_tema.dart`, `app.dart`, `t114_tema_cache_test.dart`)**
   - `BsColoresSemanticos` (`bs_colores_semanticos.dart:89–441`) ya almacena `final Map<String, int> tablaFija` (`:112`, `:350`) y expone `BsRol categorico(String codigo)` (`:353–354`). En `lerp` (`:438`) conmuta la tabla en `t < 0.5`.
   - `BayStreamTema.claro` (`bs_tema.dart:20–28`) y `BayStreamTema.oscuro` (`bs_tema.dart:32–40`) **ya reciben** `Map<String, int> tablaFija = tablaFijaConfirmada`.
   - `lib/core/app.dart:44–53` cachea los `ThemeData` en `_temasClaros` y `_temasOscuros` indexados solo por `bool muelle`. `BayStreamApp.build` (`app.dart:61–82`) pasa siempre `bayStreamTemaClaro(muelle: muelle)` y `bayStreamTemaOscuro(muelle: muelle)` sin inyectar asignaciones externas.
   - `test/t114_tema_cache_test.dart:25–86` exige tres contratos que deben conservarse intactos:
     - `identical(bayStreamTemaClaro(), bayStreamTemaClaro())` y por densidad/brillo (`:26–39`);
     - `BayStreamTema.claro()` sigue construyendo instancia nueva cada vez (`:46`);
     - en `BayStreamApp`, `identical(temaDeLaApp, bayStreamTemaClaro(muelle: bayStreamEsMuelle))` es `true` (`:70–71`) y un rebuild de la raíz deja `tester.hasRunningAnimations == false` (`:77`).

3. **Consumo actual de `BsColoresSemanticos.categorico` en la interfaz**
   - **Plano (celdas):** `bay_plan_view.dart:1824` (vista `ColorearPor.destino` → `semanticos.categorico(pod)`), `:1829` (vista `ColorearPor.tipo` en vacíos → `semanticos.categorico(iso)`), `:1966` (celdas reservadas en vista `tipo`).
   - **Leyenda (cartela del plano):** `bay_plan_view.dart:667` (destinos) y `:686` (tipos de vacío).
   - **Lista (filtros por destino con `BsCajaDeCodigo`):** `filtros_de_la_lista.dart:92` (`semanticos.categorico(f.clave)`), renderizado con `BsCajaDeCodigo` en `:334` y `:391` (`lib/core/design/componentes/bs_caja_de_codigo.dart:13–50`). Las tarjetas en `containers_list_view.dart` no invocan `categorico`.
   - **Estadísticas («Por puerto de descarga»):** `voyage_stats_view.dart:465` (`semanticos.categorico(fila.codigo!)`) pasado a `BsBarraDeMagnitud` (`bs_barra_de_magnitud.dart:127`), que dibuja `BsCajaDeCodigo`.
   - **Consecuencia arquitectónica:** las cuatro vistas leen `BsColoresSemanticos.de(context).categorico(...)` desde el tema; **ninguna necesita cambios de código** cuando la tabla combinada se inyecta en `BayStreamApp`.

4. **Validación UN/LOCODE existente (`lib/features/vessel/domain/services/un_locode.dart`)**
   - `formaDeUnLocode = RegExp(r'^[A-Z]{2}[A-Z0-9]{3}$')` (`un_locode.dart:17`), idéntica a la validación de `portOfCall` en `docs/T130-firestore.rules.propuesta:150`.
   - `paisesIso3166` (`un_locode.dart:28–50`): 249 códigos alfa-2 ISO 3166-1 oficiales (248 de ONU M49 + `TW`).
   - `problemaDeUnLocode(String? codigo, {String? agencia})` (`un_locode.dart:62–75`) se diseñó para avisos no bloqueantes al leer BAPLIE (`T-144`, `10.123`):
     - devuelve `null` para vacío y para asteriscos (`*****`) (`:64`);
     - devuelve `null` para agencia US Census `'112'` (`:65`);
     - **no** normaliza a mayúsculas antes de evaluar `formaDeUnLocode` (`:66`);
     - devuelve `null` para el prefijo de convenio `XX` (`XXOPT`, `XXVSL`) (`:70`);
     - atrapa países inexistentes como `ZZZZZ` (`'el país ZZ no existe en ISO 3166-1'`, `:71–73`).
   - **Brecha para T-115:** para asignar una ranura de color en Parámetros se requiere una validación **estricta** que normalice a mayúsculas, exija valor no vacío (sin `*****`), **rechace `XX…`** (cumpliendo `10.6` y `10.123`: los códigos de convenio no entran en la tabla fija), exija `formaDeUnLocode` y país en `paisesIso3166`, y rechace tanto los 15 puertos fijos como duplicados entre ranuras `15–23`.

---

#### 1.2 T-149 (RF-035) · Rol de administrador y gestión de cuentas desde la app

1. **Cómo modela hoy el código los roles y `authorized/{uid}`**
   - `enum OperatorRole { dock, office }` (`lib/features/vessel/domain/entities/movement.dart:49`) — solo dos valores.
   - `MovementAuthor` (`movement.dart:53–75`) serializa `role.name` y en `fromJson` (`:72–73`) usa `orElse: () => OperatorRole.dock`.
   - La identidad de sesión en código se llama **`Operator`** (`lib/features/vessel/domain/repositories/session_repository.dart:10–47`, no `OperatorIdentity`), con campos `uid`, `name`, `role`, `authorized`, `cached`. `Operator.fromJson` (`:39–46`) también degrada cualquier rol desconocido a `OperatorRole.dock`.
   - **`FirebaseSessionRepository._fromDocument` (`lib/features/vessel/data/repositories/firebase_session_repository.dart:123–140`) — hallazgo crítico de compatibilidad con `1.0.4`:**
     ```dart
     role: data['role'] == 'office' ? OperatorRole.office : OperatorRole.dock,
     authorized: data['active'] == true &&
         (data['role'] == 'office' || data['role'] == 'dock'),
     ```
     - Si en Firestore se escribe `role: 'admin'`, **todo cliente `1.0.4` ya publicado evalúa `authorized == false` y `role == OperatorRole.dock`**, bloqueando a esa cuenta como «Cuenta sin autorizar» (sin acceso a operaciones ni sincronización).
     - Adicionalmente, en `firestore_operation_sync.dart:809–810`, `FirestoreMovementCodec.decode` decodifica cualquier `author.role` desconocido como `OperatorRole.dock`, de modo que un movimiento firmado con `author.role: 'admin'` aparecería como «Muelle» en clientes `1.0.4`.

2. **Inventario exhaustivo de lecturas de `OperatorRole` en `lib/` (18 archivos, 38 referencias)**
   - **Dominio y reglas de negocio:**
     - `domain/entities/movement.dart:49, 56, 72–73` (enum y `MovementAuthor`).
     - `domain/repositories/session_repository.dart:13, 42–43` (`Operator`).
     - `domain/services/change_requests.dart:62, 71, 96, 110–116, 263, 273` (`_access` compara igualdad exacta `actor.role != role`).
   - **Datos / nube:**
     - `data/repositories/firebase_session_repository.dart:88, 128, 136–138`.
     - `data/repositories/firestore_operation_sync.dart:66` (`_office()` exige `operator.role == OperatorRole.office`), `:809–810` (`FirestoreMovementCodec.decode`).
   - **Presentación (permisos, flujos y distintivo):**
     - `presentation/providers/sync_providers.dart:40–43` (`rolDelDistintivoProvider`).
     - `presentation/providers/discharge_provider.dart:18` (`dockOperator`).
     - `presentation/providers/plano_providers.dart:214–216, 313` (mapeo a `BsEquipo`).
     - `presentation/pages/cloud_page.dart:128, 138, 243, 275, 289` (etiqueta de rol, publicar, cerrar, reiniciar cerradas).
     - `presentation/pages/departure_baplie_page.dart:28` (generar BAPLIE de salida).
     - `presentation/pages/change_requests_page.dart:39, 107` (bandeja vs solicitudes).
     - `presentation/pages/vessel_overview_page.dart:955, 1445–1452` (diálogo cerrada y distintivo).
     - `presentation/widgets/bay_plan_view.dart:260, 880` (toque en reserva y `BsEquipo` en descarga).
     - `presentation/widgets/office_plan_controls.dart:75` (mover y cancelar embarque).
     - `presentation/widgets/loading_plan_controls.dart:494` (menú «Acciones»).
     - `presentation/widgets/loading_controls.dart:42, 825, 960` (tocar en Carga y «Pedir cambio»).
     - `presentation/widgets/hatch_operation_controls.dart:183–184, 216, 222` (deshacer tapas).
     - `presentation/widgets/plan_drag_confirmation.dart:931, 952` (arrastre: mover vs pedir cambio).
   - **Sistema de diseño (T-131):** `bs_panel_en_vivo.dart:11–22` (`BsEquipo` con solo `muelle` y `oficina`), `bs_distintivo_de_rol.dart:29–68`, `bs_paleta.dart:153–177` (cobre y oro), `bs_iconos.dart:38, 50` (paquete v3 con `muelle` `U+E017` y `oficina` `U+E023`; no existe glifo de administrador).

3. **Alcance real y límites de Firebase Client SDK en plan Spark (sin Cloud Functions)**
   - **Viable 100 % en Spark desde la app (sobre Firestore `authorized/{uid}`):**
     - Listar en vivo todas las cuentas autorizadas/desactivadas de `authorized/`.
     - Activar o desactivar cuentas (`active: true` / `false`) con efecto inmediato en los clientes conectados.
     - Cambiar rol operativo (`dock` / `office`), otorgar o revocar privilegio de administrador y editar `name`.
     - Autorizar una cuenta nueva creando `authorized/{uid}` a partir del UID recién creado en Firebase Console → Authentication.
   - **Imposible en Spark con Client SDK (requiere Firebase Admin SDK / Cloud Functions o Firebase Console):**
     - Crear usuarios en Firebase Authentication sin cerrar/perturbar la sesión del administrador (usar una segunda instancia `FirebaseApp` es frágil, deja cuentas sin verificación ni limpieza atómica y viola la restricción de no tocar la inicialización de Firebase ni manejar contraseñas de terceros en la app).
     - Deshabilitar o eliminar usuarios en Firebase Authentication, revocar tokens de actualización o listar correos desde Authentication.
     - Ejecutar consultas/conteos (`count()`) entre documentos dentro de `firestore.rules`.

4. **Cómo reacciona hoy un equipo cuando `active` pasa a `false` en `authorized/{uid}`**
   - `FirebaseSessionRepository._onUser` (`firebase_session_repository.dart:110–120`) escucha en tiempo real `authorized/{uid}` con `.snapshots()`.
   - Cuando `active` pasa a `false` en Firestore:
     1. Con red, el snapshot llega en tiempo real (en segundos o menos); sin red, llega al reconectar (mientras no hay red, `!snapshot.exists && snapshot.metadata.isFromCache` en `:114` evita falsas bajas).
     2. `_fromDocument` emite `Operator(..., authorized: false)` y lo guarda en `HiveLastOperatorStore` (`:116–117`).
     3. `SyncEngine.setOperator` (`sync_engine.dart:215–232`) detecta `!operator.authorized`, cancela los listeners remotos (`_listen(false)`, líneas `247–260`), detiene el envío de pendientes (`flush()` en `:500`) y emite `SyncState.notAuthorized`.
     4. `SyncStatusChip` (`sync_status_chip.dart:34–36, 66, 74`) pasa a rojo con ícono de bloqueo («Tu cuenta no está autorizada…»), `rolDelDistintivoProvider` (`sync_providers.dart:42`) retira el distintivo de cabecera, `openOperationsProvider` (`:143–145`) cierra su escucha y `CloudPage` (`:248–249`) oculta operaciones abiertas y botones de oficina.
     5. Los movimientos locales pendientes **no se borran ni se rechazan** (regla T-79a 4.5), quedan en espera por si la cuenta se reactiva.
   - **Brechas a cerrar en Fase 2:**
     - Detener también en vivo los listeners nuevos de T-115 (`config/port_colors`, volviendo a tabla fija + FNV-1a) y de T-149 (si estaba en la pantalla de administración, bloquearla/cerrarla de inmediato al perder `isAdmin` o `authorized`).
     - Emitir un aviso visible en pantalla una sola vez cuando una sesión activa transiciona de `authorized: true` → `false` en caliente (hoy solo cambia el chip superior y desaparece el distintivo).

---

### 2. Propuesta técnica · T-115 (Colores de puerto asignados por la oficina)

#### 2.1 Modelo y documento en Firestore
- **Ruta única:** `config/port_colors` (colección raíz `config`, documento fijo `port_colors`; el resto de `config/*` permanece cerrado por la regla catch-all).
- **Esquema mínimo:**
  ```json
  {
    "schema": 1,
    "slots": {
      "15": "MXVER",
      "16": "PABLB"
    },
    "updatedAt": "<ServerTimestamp>",
    "updatedBy": "<uid>"
  }
  ```
- **Invariantes exigidas tanto en dominio/UI como en `firestore.rules`:**
  - `slots` es un mapa escaso cuyas llaves solo pueden ser `'15'..'23'` (las 9 ranuras libres; una ranura libre simplemente se omite del mapa).
  - Cada valor debe cumplir UN/LOCODE válido (`^[A-Z]{2}[A-Z0-9]{3}$`, sin prefijo `XX`, y en cliente además país en `paisesIso3166`).
  - Ningún valor puede coincidir con los 15 puertos fijos (`tablaFijaDePuertos`: `JMKIN`..`USMSY`).
  - No puede repetirse el mismo código de puerto en dos ranuras distintas.
  - Al liberar todas las ranuras se escribe `slots: {}` (no se borra el documento).

#### 2.2 Capas Clean Architecture, sincronización y modo offline
- **Dominio (Dart puro, sin importar `flutter`, `hive` ni `core/design/`):**
  - `domain/services/un_locode.dart`: agregar `validarPuertoAsignable(String entrada)` que normaliza `trim().toUpperCase()`, rechaza vacío/`*****`, exige `formaDeUnLocode`, rechaza `XX…` y verifica `paisesIso3166`.
  - `domain/entities/port_color_assignments.dart`: entidad inmutable `PortColorAssignments extends Equatable` (`Map<int, String> slots`, `DateTime? updatedAt`, `String? updatedBy`), con `toPortSlotMap()`, `canonicalKey` (ej. `'15=MXVER;16=PABLB'`, vacío `''` si no hay asignaciones), validación contra los 15 puertos fijos y unicidad, y serialización JSON.
  - `domain/repositories/port_colors_repository.dart`: contrato `PortColorsRepository`:
    - `Stream<PortColorAssignments> watchAssignments();`
    - `Future<Either<Failure, PortColorAssignments>> assignSlot(int slot, String portCode);`
    - `Future<Either<Failure, PortColorAssignments>> clearSlot(int slot);`
    - `Future<void> dispose();`
- **Datos (`data/`):**
  - **Caché local en Hive:** reutilizar la caja `${namespace}_settings` de `HiveVesselDataSource` (`hive_vessel_data_source.dart:34`, mismo patrón que `codeEquivalences` en `:150–160`), clave `'portColorAssignments'`, expuesta por `LocalVesselRepository`. No agrega ninguna caja nueva ni altera perfiles ni viajes.
  - **Adaptador Firestore (`FirestorePortColorsRepository`):**
    - Observa `SessionRepository.watchOperator()`.
    - Si `operator == null || !operator.authorized`: cancela el listener de Firestore y emite `PortColorAssignments.empty` (cumple `10.6`: sin cuenta, solo tabla fija + FNV-1a).
    - Si `operator.authorized`: emite primero la caché local de Hive (soporte offline inmediato para muelle y oficina) y abre `snapshots()` sobre `config/port_colors`. Si `!snapshot.exists && snapshot.metadata.isFromCache`, conserva la caché local; si llega confirmación del servidor, actualiza Hive y emite el nuevo estado.
    - **Escritura concurrente segura (`assignSlot` / `clearSlot`):** solo si `operator.authorized && operator.role == OperatorRole.office` (incluye administrador bajo Opción 2). Usa `runTransaction` sobre `config/port_colors` con `timeout` (45 s, igual que `FirestoreOperationSync._networkTimeout`), de modo que si dos oficinas asignan ranuras diferentes al mismo tiempo (ej. ranura 15 y ranura 16) no se sobrescriben entre sí. Requiere red; ante error de red o permiso devuelve `Left(FirestoreFailure)` con mensaje de causa y acción (T-112) sin corromper el estado local.
  - **Modo sin Firebase (`LocalOnlyPortColorsRepository`):** devuelve siempre `PortColorAssignments.empty` y rechaza escrituras con el mensaje estándar de compilación sin nube.

#### 2.3 Conexión con el tema sin romper `t114_tema_cache_test.dart`
- En `presentation/providers/port_colors_providers.dart`:
  - `portColorsRepositoryProvider` (`FutureProvider`) y `portColorAssignmentsProvider` (`StreamProvider<PortColorAssignments>`).
- En `lib/core/app.dart`:
  - Extender `bayStreamTemaClaro` y `bayStreamTemaOscuro` con parámetro opcional compatible hacia atrás:
    ```dart
    ThemeData bayStreamTemaClaro({
      bool muelle = false,
      Map<String, int>? asignacionesDePuertos,
    })
    ```
  - **Estrategia de caché:**
    - Si `asignacionesDePuertos == null || asignacionesDePuertos.isEmpty`: devuelve exactamente `_temasClaros[muelle]` / `_temasOscuros[muelle]` (la **misma instancia** que hoy).
    - Si tiene asignaciones: calcula la firma canónica ordenada (`'15=MXVER;16=PABLB'`). Guarda una única entrada activa por densidad (`({String firma, ThemeData tema})`) para que no crezca sin límite. Si la firma coincide con la última construida para esa densidad, devuelve la misma instancia `ThemeData`.
    - Al construir con asignaciones, pasa `tablaFija: {...tablaFijaConfirmada, ...asignacionesDePuertos}` a `BayStreamTema.claro` / `.oscuro`.
  - **Resultado verificado frente a `test/t114_tema_cache_test.dart`:**
    - Sin asignaciones (caso de `t114_tema_cache_test.dart`), `BayStreamApp` entrega la instancia exacta de `bayStreamTemaClaro(muelle: bayStreamEsMuelle)` → **0 cambios en la prueba existente**.
    - Con asignaciones, rebuilds de la raíz con la misma tabla devuelven la misma instancia → **`AnimatedTheme` no corre animaciones espurias**.
    - Solo cuando cambia efectivamente una ranura en vivo, el tema se actualiza y repinta Plano, Leyenda, Lista (`BsCajaDeCodigo`) y Estadísticas en el mismo frame.

#### 2.4 UI en `ParametersPage`
- Nueva sección **«Colores de puertos»** en `ParametersPage` (`parameters_page.dart`), debajo de «Panel lateral» y antes de «Política de privacidad»:
  - **Estado y permisos:**
    - *Sin cuenta o sin nube:* texto explicativo breve («Sin cuenta, los puertos fuera de los 15 fijos toman un color automático. Inicia sesión con una cuenta de oficina para gestionar las 9 ranuras compartidas.») + acceso consultable a las 15 fijas.
    - *Muelle (`dock`, autorizado):* lista en **solo lectura** de las 9 ranuras (`15–23`) mostrando el nombre del tono (p. ej. «Uva intensa», «Ámbar intensa»…), la muestra de color con `BsColoresSemanticos.de(context).categoricos[k]` (`BsCajaDeCodigo` si hay puerto asignado, o pastilla con relleno/contorno y «Libre» en `rol.texto`, garantizando contraste AA ≥ 5.1:1 claro y ≥ 6.1:1 oscuro), y nota «Solo la oficina asigna estos colores; llegan a este equipo por la nube.»
    - *Oficina (y administrador):* la misma lista de las 9 ranuras con botones táctiles ≥ 48 dp:
      - Si está libre: botón «Asignar».
      - Si está ocupada: «Cambiar» y «Liberar».
      - Diálogo «Asignar puerto a ranura N» con `TextField` en mayúsculas (5 caracteres), muestra en vivo de cómo se verá el código en la celda/ficha (`BsCajaDeCodigo`), y validación instantánea con mensajes de causa y acción (forma, `XX…`, país ISO 3166-1, puerto fijo no reasignable, duplicado en otra ranura).
      - `ExpansionTile` colapsado por omisión: «Puertos con color fijo (15)» en solo lectura, con su `BsCajaDeCodigo` real para consulta rápida.
  - Adaptable a `360 dp` y escala de letra `1.0 / 1.45 / 2.0` (acciones con `Wrap` o botones de ancho completo en móvil; sin texto cortado ni desbordes).

#### 2.5 Compatibilidad con clientes `1.0.4`
- `1.0.4` nunca lee `config/port_colors` ni la clave `'portColorAssignments'` de Hive.
- Los clientes `1.0.4` siguen funcionando sin errores ni alertas; simplemente colorean puertos fuera de los 15 fijos con FNV-1a hasta actualizar a `1.0.5`.

---

### 3. Propuesta técnica · T-149 / RF-035 (Rol de administrador y gestión de cuentas)

#### 3.1 Comparación de alternativas para modelar el administrador

| Criterio | Opción 1 · Tercer valor `role: 'admin'` en `authorized/{uid}` | Opción 2 · Campo `admin: true` junto a `role: 'office'` (Recomendada) |
|---|---|---|
| **Compatibilidad con `1.0.4` publicada** | **Se rompe para la cuenta admin.** `firebase_session_repository.dart:136–138` exige `role == 'office' \|\| role == 'dock'`; con `'admin'`, `1.0.4` marca `authorized: false` y bloquea la cuenta. Además, `FirestoreMovementCodec.decode:809` leería movimientos del admin como `dock`. | **100 % compatible.** `1.0.4` ignora el campo `admin` y lee `role: 'office'`, `active: true`. La cuenta sigue operando como Oficina en `1.0.4`, los movimientos llevan `author.role: 'office'` y el rollback a `1.0.4` no bloquea a nadie. |
| **Fidelidad a RF-035 (tres roles en la app)** | Literal en el campo `role`, pero obliga a decidir si `admin` hereda todos los permisos de `office` y tocar 18 archivos de `lib/`. | En la UI de administración se presenta como **3 roles** (*Muelle*, *Oficina*, *Administrador*), mapeados de forma biyectiva a `{role: 'dock', admin: false}`, `{role: 'office', admin: false}` y `{role: 'office', admin: true}`. Cumple RF-035 sin combinaciones inconsistentes (`dock + admin`). |
| **Impacto en `lib/`** | Alto: obliga a revisar las 38 referencias de `OperatorRole` en 18 archivos (`change_requests.dart`, `firestore_operation_sync.dart`, `cloud_page.dart`, `bay_plan_view.dart`, etc.). | Quirúrgico: `OperatorRole` (`dock`, `office`) y `MovementAuthor` **no cambian**. `Operator` suma `final bool isAdmin` (default `false`). Cero riesgo de regresión en el flujo operativo del plano/muelle/oficina. |
| **Impacto en `firestore.rules` y 181 pruebas existentes** | Obliga a reescribir `isOffice()`, `validMovement`, `validAnnul` y `author.role` en toda la sección `operations/`. | La sección `operations/**` queda **100 % intacta**. Solo se agrega `isAdmin()` y el bloque de `authorized/{uid}` + `config/port_colors`. Las 5 baterías existentes (`181/181`) pasan sin modificar expectativas. |
| **Impacto en el distintivo T-131 (`DESIGN.md` 13.12)** | Exige nuevo metal, nuevo glifo en `BayStreamIconos.ttf` v4 (o ícono Material) y recalibrar `t131_cabeceras_test.dart` en 360/600/1366/1920 dp a 2.0. | En la cabecera operativa el admin trabaja como Oficina → mantiene el distintivo Oro «Oficina» sin tocar la fuente v3 ni romper `t131_*`; en «Nube y cuenta» se identifica como «Oficina · Administrador». |
| **Migración de cuentas existentes** | Exige migrar cuentas o tolerar valores legacy. | Cuentas existentes `{name, role, active}` sin campo `admin` se tratan como `admin: false` tanto en Dart (`data['admin'] == true`) como en reglas. Bootstrap: Carlos agrega una sola vez `admin: true` a su propio documento `authorized/{uid}` en Firebase Console. |

**Recomendación:** **Opción 2 (`role: 'office'` + `admin: true`, con `Operator.isAdmin`)**.

#### 3.2 Modelo de dominio y repositorio de administración
- **Extensión mínima en `Operator` (`domain/repositories/session_repository.dart`):**
  - Agregar `final bool isAdmin` (por omisión `false`), serializado en `toJson`/`fromJson` (en `1.0.4`, una caché de Hive con `isAdmin` se ignora sin error; en `1.0.5`, una caché de `1.0.4` sin `isAdmin` lee `false` hasta recibir el snapshot de Firestore).
  - En `FirebaseSessionRepository._fromDocument`: `isAdmin: data['active'] == true && data['role'] == 'office' && data['admin'] == true`.
- **Nueva entidad y contrato (Clean Architecture):**
  - `domain/entities/authorized_account.dart`: `AuthorizedAccount extends Equatable` (`uid`, `name`, `role`, `active`, `isAdmin`, `updatedAt`, `updatedBy`). Sin correo ni contraseña.
  - `domain/repositories/account_admin_repository.dart`:
    - `Stream<List<AuthorizedAccount>> watchAccounts();` (solo se suscribe cuando `operator.authorized && operator.isAdmin`).
    - `Future<Either<Failure, void>> authorizeAccount({required String uid, required String name, required OperatorRole role, required bool isAdmin, required bool active});`
    - `Future<Either<Failure, void>> updateAccount(AuthorizedAccount account);`
    - `Future<void> dispose();`
- **Implementación Firestore (`FirestoreAccountAdminRepository`):**
  - `watchAccounts()` escucha `_db.collection('authorized').snapshots()`, ordenado en cliente (activas primero, luego por nombre) para no requerir índices compuestos en Firestore.
  - `authorizeAccount(...)` usa `runTransaction` comprobando que el documento `authorized/{uid}` no exista todavía (evita pisar por accidente una cuenta existente; si ya existe, informa al admin para editarla desde la lista). Escribe los 6 campos exactos con `updatedAt: FieldValue.serverTimestamp()` y `updatedBy: currentUid`.
  - `updateAccount(...)` actualiza con `set` completo de los 6 campos (lo que además normaliza documentos antiguos de 3 campos creados antes de T-149).

#### 3.3 Pantalla de administración de cuentas (`AccountAdminPage`)
- **Acceso:** desde «Nube y cuenta» (`CloudPage`), en la sección «Cuenta», cuando `operator.authorized && operator.isAdmin`:
  - La línea de cuenta muestra `'{name} · Oficina · Administrador'`.
  - Botón `FilledButton.tonalIcon` (o `OutlinedButton.icon`): **«Administrar cuentas»**, que navega a `AccountAdminPage`.
  - Si durante el uso en `AccountAdminPage` el usuario pierde `isAdmin` o `authorized` (porque otro admin lo modificó en tiempo real), la pantalla detiene la escucha y muestra estado bloqueado con botón «Volver».
- **Funciones en `AccountAdminPage`:**
  1. **Listado de cuentas (`authorized/`):**
     - Filtro rápido opcional (Todas / Activas / Desactivadas) y conteo («N activas · M desactivadas»).
     - Cada tarjeta muestra: **Nombre**, **Rol** (*Muelle*, *Oficina* o *Administrador*), **Estado** (`Activa` / `Desactivada`, con ícono + texto, nunca solo color) y un resumen corto del UID (`uid-…` en Plex Mono con botón copiar si hace falta, sin correos ni contraseñas).
     - La tarjeta de la propia sesión lleva la etiqueta «Tu cuenta» y deshabilita desactivar o quitar privilegio de administrador (explicando por qué).
  2. **Activar / desactivar cuenta:** interruptor o acción con diálogo de confirmación («Al desactivar a {nombre}, su equipo dejará de sincronizar en tiempo real. Sus movimientos locales no se borran.»).
  3. **Editar nombre y rol:** diálogo con `TextField` para `name` (1–80 caracteres, sin espacios vacíos) y selector de 3 opciones (*Muelle*, *Oficina*, *Administrador*). Si se edita la propia cuenta, solo permite cambiar `name`.
  4. **Autorizar nueva cuenta (botón «Autorizar cuenta»):**
     - Nota clara en la parte superior del diálogo sobre el límite de Firebase Spark: *«Crea primero el usuario con correo y contraseña en Firebase Console (Authentication), copia su UID y regístralo aquí para darle acceso.»*
     - Campos: **UID** (trim, 4–128 caracteres `[A-Za-z0-9_.:-]`), **Nombre visible** (1–80 caracteres), **Rol** (*Muelle* / *Oficina* / *Administrador*) y estado inicial (`Activa`, por omisión `true`).
     - Nunca solicita ni almacena correo ni contraseña (ni en Firestore ni en logs).

#### 3.4 Guardias anti-bloqueo (invariante de seguridad)
1. **En `firestore.rules` (obligatorio en servidor):**
   - `allow delete: if false;` en `authorized/{uid}` (nadie borra cuentas desde cliente).
   - Al actualizar `authorized/{uid}` cuando `uid == request.auth.uid`, la regla exige `d.active == true && d.role == 'office' && d.admin == true`.
   - **Garantía inductiva:** como solo un administrador activo (`isAdmin()`) puede escribir en `authorized/` y nunca puede desactivarse ni quitarse el rol de administrador a sí mismo, después de cualquier escritura individual el autor sigue siendo un administrador activo; por tanto, **es imposible quedar con 0 administradores activos por error individual desde la app**.
2. **En la interfaz (`AccountAdminPage`):**
   - Impide desactivar o degradar la propia cuenta (`account.uid == current.uid`) y deshabilita esos controles con explicación.
   - Si solo quedan 1 o 2 administradores activos y se va a desactivar/degradar a otro administrador, muestra confirmación reforzada recordando que siempre debe quedar al menos un administrador activo.
   - **Límite declarado:** Firestore Rules no admite agregaciones `count()` entre documentos, por lo que una carrera exacta en el mismo milisegundo entre dos administradores distintos desactivándose mutuamente no es bloqueable en reglas sin Cloud Functions; sigue siendo recuperable por Carlos en Firebase Console.

#### 3.5 Efecto inmediato en el equipo desactivado
- **Ya funciona en vivo** gracias al listener en tiempo real de `FirebaseSessionRepository` (`firebase_session_repository.dart:110–120`) y `SyncEngine.setOperator` (`sync_engine.dart:215–232`).
- **Refuerzos de Fase 2:**
  1. Al transicionar `authorized` de `true` a `false` en una sesión abierta, cancelar también los listeners de `config/port_colors` (T-115) y `authorized/` (T-149).
  2. (Sujeto a D6) Mostrar una vez un `avisoDelViaje` discreto informando: *«Tu cuenta fue desactivada: lo que registres se queda solo en este equipo hasta que el responsable la reactive.»*
  3. Verificar en prueba automatizada (con `FakeFirebaseFirestore` y en el emulador) que al desactivar una cuenta desde el equipo A, el equipo B detiene la escucha de movimientos y la sincronización sin reiniciar la app.

---

### 4. Propuesta unificada de reglas de Firestore (`docs/T149-firestore.rules.propuesta`)

> **Nota de Fase 1:** este borrador vive únicamente en este documento para revisión de Carlos y Yov. El archivo `docs/T149-firestore.rules.propuesta` se creará en la Fase 2.

#### 4.1 Delta exacto sobre `docs/T130-firestore.rules.propuesta`

Las secciones `operations/{operationId}`, `sources/{sourceId}`, `movements/{movementId}` y el catch-all `/{document=**}` **no cambian ni una sola línea**. Los cambios exactos son tres:

1. **En la sección `identidad` (después de `isOffice()`, línea 94 de T-130):**
```js
    // T-149 (RF-035): administrador = cuenta de oficina activa con admin == true.
    // Mantiene compatibilidad total con clientes 1.0.4 (que exigen role en
    // ['office', 'dock']). El privilegio siempre sale del documento en
    // Firestore, nunca de claims del token JWT.
    function isAdmin() {
      return isOffice()
        && 'admin' in get(authorizedPath()).data
        && get(authorizedPath()).data.admin == true;
    }
```

2. **Reemplazo del bloque `authorized/{uid}` (líneas 122–126 de T-130):**
```js
    // ---------------------------------------------------- lista de autorizados

    // Cada usuario lee su propio registro para conocer su rol y estado.
    // T-149 (RF-035): solo un administrador activo lista, autoriza y actualiza
    // cuentas. Nadie borra documentos (desactivar es active == false). Ningun
    // administrador puede desactivarse ni quitarse el rol de admin a si mismo.
    match /authorized/{uid} {
      allow get: if (signedIn() && request.auth.uid == uid) || isAdmin();
      allow list: if isAdmin();
      allow create: if isAdmin() && validAuthorizedCreate(uid);
      allow update: if isAdmin() && validAuthorizedUpdate(uid);
      allow delete: if false;

      function validAuthorizedUid(id) {
        return id is string && id.matches('^[A-Za-z0-9_.:-]{4,128}$');
      }

      function validAuthorizedFields(d) {
        let fields = ['name', 'role', 'active', 'admin', 'updatedAt', 'updatedBy'];
        return d.keys().hasOnly(fields) && d.keys().hasAll(fields)
          && d.name is string
          && d.name.trim().size() >= 1 && d.name.size() <= 80
          && d.role in ['dock', 'office']
          && d.active is bool
          && d.admin is bool
          && (!d.admin || d.role == 'office')
          && d.updatedAt == request.time
          && d.updatedBy == request.auth.uid;
      }

      function validAuthorizedCreate(id) {
        return id != request.auth.uid
          && validAuthorizedUid(id)
          && validAuthorizedFields(request.resource.data);
      }

      function validAuthorizedUpdate(id) {
        let d = request.resource.data;
        return validAuthorizedFields(d)
          // Guardia anti-bloqueo: un admin nunca se desactiva ni se degrada.
          && (id != request.auth.uid
              || (d.active == true && d.role == 'office' && d.admin == true));
      }
    }
```

3. **Nuevo bloque `config/port_colors` (después de `authorized/{uid}`, antes de `operations/{operationId}`):**
```js
    // -------------------------------------------- configuracion: colores T-115

    // T-115 (10.6): las 9 ranuras libres de puertos (15..23) asignadas por la
    // oficina. Las leen todas las cuentas autorizadas y las escribe solo la
    // oficina (incluido el administrador). El resto de `config/*` sigue cerrado.
    match /config/port_colors {
      allow get: if isAuthorized();
      allow list: if false;
      allow create, update: if isOffice() && validPortColors();
      allow delete: if false;

      function fixedPorts() {
        return ['JMKIN', 'USHOU', 'GTSTC', 'JMKCT', 'PAMIT',
                'COSPC', 'JMKWL', 'PACCT', 'GTPBR', 'USPEF',
                'PAONX', 'VEPBL', 'VELAG', 'COCTG', 'USMSY'];
      }

      // Misma forma UN/LOCODE que `portOfCall` y `un_locode.dart:17`,
      // excluyendo codigos de convenio `XX...` y los 15 puertos fijos.
      // (Si Carlos elige D5 opcion B, se cambia a '^[A-Z]{5}$'.)
      function validPortCode(v) {
        return v is string
          && v.matches('^[A-Z]{2}[A-Z0-9]{3}$')
          && !v.matches('^XX.*')
          && !(v in fixedPorts());
      }

      function validSlot(slots, key) {
        return !(key in slots) || validPortCode(slots[key]);
      }

      function validPortColors() {
        let d = request.resource.data;
        let fields = ['schema', 'slots', 'updatedAt', 'updatedBy'];
        let allowedSlots = ['15', '16', '17', '18', '19', '20', '21', '22', '23'];
        return d.keys().hasOnly(fields) && d.keys().hasAll(fields)
          && d.schema == 1
          && d.updatedBy == request.auth.uid
          && d.updatedAt == request.time
          && d.slots is map
          && d.slots.keys().hasOnly(allowedSlots)
          && validSlot(d.slots, '15')
          && validSlot(d.slots, '16')
          && validSlot(d.slots, '17')
          && validSlot(d.slots, '18')
          && validSlot(d.slots, '19')
          && validSlot(d.slots, '20')
          && validSlot(d.slots, '21')
          && validSlot(d.slots, '22')
          && validSlot(d.slots, '23')
          && d.slots.values().toSet().size() == d.slots.size();
      }
    }
```

#### 4.2 Matriz de permisos resultante

| Recurso | Sin sesión / No listado / Inactivo | Muelle (`dock`, activo) | Oficina (`office`, `admin != true`, activo) | Administrador (`office`, `admin == true`, activo) |
|---|---|---|---|---|
| `authorized/{propioUid}` | `get` (si autenticado) | `get` | `get` | `get`, `update` (solo `name`; no puede desactivarse ni degradarse) |
| `authorized/{otroUid}` | Denegado | Denegado | Denegado | `get`, `list`, `create`, `update` (nunca `delete`) |
| `config/port_colors` | Denegado | `get` | `get`, `create`, `update` (validado; nunca `delete`) | `get`, `create`, `update` (validado; nunca `delete`) |
| `config/{otro}` | Denegado | Denegado | Denegado | Denegado |
| `operations/**` | Sin cambios (`T-130`) | Sin cambios (`T-130`) | Sin cambios (`T-130`) | Como Oficina (`T-130`) |

#### 4.3 Impacto sobre las 5 baterías existentes (181 casos)

| Batería | Casos | Impacto verificado | Motivo |
|---|---:|---|---|
| `tool/t80_reglas.mjs` | 69 | **0 cambios (69/69)** | `DOCK`/`OFFICE` sembrados sin `admin: true`; `operations/**`, `voyages/x`, `latency_test/x` y lectura propia/ajena de `authorized/` siguen igual. |
| `tool/t113_reglas_abuso.mjs` | 25 | **0 cambios (25/25)** | `OFFICE` sin `admin: true` sigue sin poder crear ni borrar en `authorized/`; `DOCK` sigue sin listar `authorized/` ni escalar con claims JWT `{role: 'office', admin: true}`; `users/x` sigue cerrada. |
| `tool/t127_reglas_revision.mjs` | 31 | **0 cambios (31/31)** | Solo ejercita revisiones del listado sobre `operations/` y `sources/`. |
| `tool/t130_reglas_plan.mjs` | 38 | **0 cambios (38/38)** | Solo ejercita adición de BAPLIE y presupuesto de accesos en `operations/` y `sources/`. |
| `tool/t141_reglas_abuso.mjs` | 18 | **0 cambios (18/18)** | Solo ejercita abuso en `operations/`, `sources/`, `movements/` y `get(DOCK, authorized/{OFFICE})`. |

#### 4.4 Casos nuevos de emulador (`tool/t149_reglas.mjs`, ~40 casos)

- **A · T-115 (`config/port_colors`) — positivos y abuso (~19 casos):**
  1. Oficina crea `config/port_colors` con 2 ranuras válidas (`15: 'MXVER'`, `16: 'PABLB'`) → permitido.
  2. Admin actualiza `config/port_colors` agregando ranura `23: 'NLRTM'` → permitido.
  3. Oficina libera todas las ranuras (`slots: {}`) → permitido.
  4. Muelle lee `config/port_colors` (`get`) → permitido.
  5. Muelle intenta escribir `config/port_colors` → denegado.
  6. Cuenta inactiva lee o escribe `config/port_colors` → denegado.
  7. Cuenta no listada o sin sesión lee `config/port_colors` → denegado.
  8. Oficina intenta listar colección `config` → denegado.
  9. Oficina intenta escribir otro doc `config/otro` → denegado.
  10. Oficina intenta borrar `config/port_colors` → denegado.
  11. Ranura fuera de rango (`'14': 'MXVER'` o `'24': 'MXVER'`) → denegado.
  12. Puerto fijo en ranura libre (`'15': 'GTSTC'` o `'15': 'JMKIN'`) → denegado.
  13. Puerto duplicado en dos ranuras (`'15': 'MXVER'`, `'16': 'MXVER'`) → denegado.
  14. Código `XX…` de convenio (`'15': 'XXVSL'`) → denegado.
  15. Código inválido (`'15': 'mxver'`, `'15': 'ABC'`, `'15': '12345'`) → denegado.
  16. Campo extra en documento (`extra: true`) o `schema != 1` → denegado.
  17. Suplantación de `updatedBy` (oficina firma con UID del muelle) → denegado.
  18. Sin `REQUEST_TIME` en `updatedAt` (timestamp del cliente) → denegado.
  19. Llenar las 9 ranuras (`15..23`) con puertos válidos distintos → permitido (verifica también que no roza el límite de 1000 expresiones).

- **B · T-149 (`authorized/{uid}`) — positivos y abuso (~21 casos):**
  1. Admin lista `authorized/` → permitido.
  2. Admin lee `authorized/{otro}` (`get`) → permitido.
  3. Admin autoriza nuevo UID como `dock` (`admin: false`) → permitido.
  4. Admin autoriza nuevo UID como `office` (`admin: false`) → permitido.
  5. Admin autoriza nuevo UID como segundo administrador (`role: 'office', admin: true`) → permitido.
  6. Admin desactiva a `dock` (`active: false`) y luego lo reactiva (`active: true`) → permitido.
  7. Admin cambia rol de `dock` a `office` y edita `name` → permitido.
  8. Admin actualiza un documento legacy de 3 campos (sin `admin`/`updatedAt`/`updatedBy`) agregando los 6 campos → permitido.
  9. Admin edita solo su propio `name` conservando `active: true, role: 'office', admin: true` → permitido.
  10. **Anti-bloqueo:** admin intenta desactivarse a sí mismo (`active: false`) → denegado.
  11. **Anti-bloqueo:** admin intenta quitarse `admin: false` a sí mismo → denegado.
  12. **Anti-bloqueo:** admin intenta cambiarse `role: 'dock'` a sí mismo → denegado.
  13. **Consistencia:** admin intenta crear cuenta `role: 'dock', admin: true` → denegado.
  14. **No borrado:** admin intenta borrar `authorized/{dock}` → denegado.
  15. **No escalada:** oficina (sin `admin: true`) intenta list, create o update en `authorized/` (incluyendo ponerse `admin: true`) → denegado.
  16. **No escalada:** muelle intenta ponerse `admin: true` o listar `authorized/` → denegado.
  17. **No escalada:** admin desactivado (`active: false, admin: true`) intenta reactivarse o listar `authorized/` → denegado.
  18. **No escalada por token:** oficina con claim JWT `{admin: true}` intenta listar/escribir `authorized/` → denegado.
  19. **Higiene / no PII:** admin intenta incluir campo `email` o campo extra en `authorized/{uid}` → denegado.
  20. **Validación:** `name` vacío o solo espacios (`'   '`), `name` > 80 chars, `role: 'admin'` o `'superuser'`, `updatedBy` ajeno, o `updatedAt` sin `REQUEST_TIME` → denegado.
  21. **Operación como admin:** admin publica operación, aprueba cambio de posición y cierra operación (verifica compatibilidad total con `operations/**`) → permitido.

---

### 5. Plan de entregas, archivos a tocar en Fase 2 y pruebas

#### 5.1 Estrategia recomendada: dos entregas secuenciales en `sprint-4`

Conviene dividir Fase 2 en **dos entregas** (cada una con su aceptación independiente) y publicar las reglas unificadas una sola vez antes de la candidata **`1.0.5+14`**:

- **Entrega 1 · Reglas unificadas + T-115 (≈ 4–5 h):**
  - Crea `docs/T149-firestore.rules.propuesta` y `tool/t149_reglas.mjs` (+ actualizador de baterías `tool/t149_baterias.ps1`), corre las 6 baterías (`69 + 25 + 31 + 38 + 18 + ~40`) contra el emulador local `demo-*`.
  - Implementa T-115 completo (validación estricta en `un_locode.dart`, entidad, repositorio Hive + Firestore, caché de tema en `app.dart`, sección «Colores de puertos» en `ParametersPage`).
  - Pruebas unitarias, de widget (360 dp y escritorio, claro/oscuro, letra 1.0/1.45/2.0, `meetsGuideline`, `t114_tema_cache_test.dart` intacto) y de sincronización con `FakeFirebaseFirestore`.
- **Entrega 2 · T-149 / RF-035 (≈ 5–6 h):**
  - Agrega `Operator.isAdmin`, `AuthorizedAccount`, `AccountAdminRepository` y `FirestoreAccountAdminRepository`.
  - Crea `AccountAdminPage` y la conecta desde `CloudPage`, refuerza la reacción inmediata en vivo al perder autorización o privilegio de administrador.
  - Pruebas unitarias, de widget (360 dp y escritorio, claro/oscuro, letra 2.0, `meetsGuideline`), de sincronización/desactivación en vivo con `FakeFirebaseFirestore` y prueba de punta a punta contra el emulador local.

#### 5.2 Lista exacta de archivos a crear / modificar en Fase 2

**Entrega 1 (Reglas unificadas + T-115):**
- *Nuevos:*
  - `docs/T149-firestore.rules.propuesta`
  - `tool/t149_reglas.mjs` y `tool/t149_baterias.ps1`
  - `lib/features/vessel/domain/entities/port_color_assignments.dart`
  - `lib/features/vessel/domain/repositories/port_colors_repository.dart`
  - `lib/features/vessel/data/repositories/firestore_port_colors_repository.dart`
  - `lib/features/vessel/presentation/providers/port_colors_providers.dart`
  - `lib/features/vessel/presentation/widgets/port_colors_section.dart`
  - `test/t115_port_colors_test.dart`
- *Modificados:*
  - `lib/features/vessel/domain/services/un_locode.dart` (añadir `validarPuertoAsignable`)
  - `lib/features/vessel/domain/repositories/local_vessel_repository.dart` (lectura/escritura de caché de colores)
  - `lib/features/vessel/data/datasources/hive_vessel_data_source.dart` (clave `'portColorAssignments'` en `_settings`)
  - `lib/features/vessel/data/repositories/local_vessel_repository_impl.dart`
  - `lib/features/vessel/data/repositories/operation_sync_factory.dart` (fábrica `openPortColorsRepository`)
  - `lib/core/app.dart` (caché por `(muelle, firmaCanonica)` + lectura de asignaciones)
  - `lib/features/vessel/presentation/pages/parameters_page.dart` (integrar `PortColorsSection`)

**Entrega 2 (T-149 / RF-035):**
- *Nuevos:*
  - `lib/features/vessel/domain/entities/authorized_account.dart`
  - `lib/features/vessel/domain/repositories/account_admin_repository.dart`
  - `lib/features/vessel/data/repositories/firestore_account_admin_repository.dart`
  - `lib/features/vessel/presentation/providers/account_admin_providers.dart`
  - `lib/features/vessel/presentation/pages/account_admin_page.dart`
  - `test/t149_account_admin_test.dart`
- *Modificados:*
  - `lib/features/vessel/domain/repositories/session_repository.dart` (`Operator.isAdmin`)
  - `lib/features/vessel/data/repositories/firebase_session_repository.dart` (leer `admin == true`)
  - `lib/features/vessel/data/repositories/operation_sync_factory.dart` (fábrica `openAccountAdminRepository`)
  - `lib/features/vessel/presentation/pages/cloud_page.dart` (etiqueta `Oficina · Administrador` y entrada «Administrar cuentas»)
  - `lib/features/vessel/presentation/pages/vessel_overview_page.dart` (solo si Carlos aprueba D6 opción A: aviso único al desactivarse la cuenta en caliente)

**Archivos restringidos que NO se tocan en ninguna entrega:**
- `lib/main.dart`, `lib/latency_test_screen.dart`, `lib/c3_reconciliation_screen.dart`, `firestore.rules` (raíz de H5), `pubspec.yaml`, `pubspec.lock`, `.claude/settings.local.json`, ni `assets/fonts/`.

---

### 6. Decisiones requeridas antes de programar

- **D1 · Modelo del administrador en `authorized/{uid}`:**
  - **Opción A (Recomendada):** `role: 'office'` + `admin: true` en Firestore (presentado en la UI de gestión como 3 roles: *Muelle*, *Oficina*, *Administrador*). 100 % compatible con `1.0.4`, rollback seguro y sin tocar `operations/**` en reglas ni las 38 referencias de `OperatorRole`.
  - **Opción B:** Tercer valor `role: 'admin'`. Deja a la cuenta admin como «no autorizada» en clientes `1.0.4` ya publicados y exige modificar ~18 archivos de `lib/` y las reglas de `operations/`.

- **D2 · Capacidad operativa del administrador:**
  - **Opción A (Recomendada):** El administrador opera además como Oficina (publica/cierra operaciones, aprueba cambios, asigna colores de puerto en T-115) y gestiona cuentas.
  - **Opción B:** Solo administra cuentas (sin permisos operativos de Oficina ni colores de puerto).

- **D3 · Distintivo de rol en cabecera (T-131) para el administrador:**
  - **Opción A (Recomendada):** Mantener el distintivo Oro «Oficina» en la cabecera (sin tocar `BayStreamIconos.ttf` v3 ni los altos medidos en `t131_cabeceras_test.dart`) y mostrar «Oficina · Administrador» en «Nube y cuenta».
  - **Opción B:** Diseñar un tercer distintivo de cabecera para Administrador (nuevo metal en `DESIGN.md`, nuevo glifo/ícono y nueva matriz de pruebas de cabeceras).

- **D4 · Ubicación de la gestión de cuentas (RF-035):**
  - **Opción A (Recomendada):** Entrada «Administrar cuentas» dentro de «Nube y cuenta» (`CloudPage`, solo visible para administradores activos), que abre la subpágina dedicada `AccountAdminPage`.
  - **Opción B:** Incrustar la lista de cuentas directamente dentro de `CloudPage`.

- **D5 · Patrón UN/LOCODE en T-115 (`config/port_colors` y diálogo de Parámetros):**
  - **Opción A (Recomendada):** `^[A-Z]{2}[A-Z0-9]{3}$` (2 letras ISO 3166-1 válidas + 3 caracteres alfanuméricos, rechazando `XX…`, `*****`, los 15 puertos fijos y duplicados) — coherente con `un_locode.dart:17` y `portOfCall` (`T130:150`).
  - **Opción B:** Restringir solo a 5 letras `^[A-Z]{5}$`.

- **D6 · Aviso en caliente al desactivar una cuenta activa:**
  - **Opción A (Recomendada):** Además de pausar la sincronización en vivo, quitar el distintivo, revertir colores de T-115 a tabla fija y cerrar la vista de administración si estaba abierta, mostrar un aviso discreto una sola vez («Tu cuenta fue desactivada: lo que registres se queda solo en este equipo hasta que el responsable la reactive.»).
  - **Opción B:** Sin aviso emergente adicional (solo los indicadores actuales del chip de nube y «Nube y cuenta»).

- **D7 · Plan de entregas para Fase 2:**
  - **Opción A (Recomendada):** Dos entregas secuenciales (Entrega 1: reglas unificadas + emulador + T-115; Entrega 2: T-149 / RF-035), con una única publicación de reglas antes de la `1.0.5+14`.
  - **Opción B:** Una sola entrega conjunta con T-115 y T-149.

**ALTO: Carlos decide**

---

## Fase 2 · Entrega 1 (Reglas unificadas + T-115) — Resultados

**Base (`<BASE>`):** `8c483d2` («Sprint 4: decision 10.181, propuesta de T-115 y T-149 aprobada (D1-D7) y arranca entrega 1 con GLM»).
**Protegidos intactos:** `pubspec.yaml`, `pubspec.lock`, `lib/main.dart`, `lib/latency_test_screen.dart`, `lib/c3_reconciliation_screen.dart`, `firestore.rules` (H5), `docs/T130-firestore.rules.propuesta`, `SPRINT-4.md`, `AGENTS.md`, `CLAUDE.md`, `test/t114_tema_cache_test.dart`, `test/t114_candidata_correccion2_test.dart` y `test/t114_candidata_correccion3_test.dart`.

### 1. Reglas unificadas (`docs/T149-firestore.rules.propuesta`) y baterías del emulador

- **Huella SHA-256 (`build/t115/e1/reglas/t149-reglas-huella.json`):**
  - Archivo: `docs/T149-firestore.rules.propuesta` (`29 406` bytes, `614` líneas).
  - Cruda / LF / **Normalizada:** `4BBCBD282F43D4AA92F6156CE019CC17967E3C5E75A7CC471B7933EB93FD44A3`.
  - La sección `operations/**` y el cierre por omisión `/{document=**}` permanecen idénticos a `docs/T130-firestore.rules.propuesta`.
- **Ejecución de las 6 baterías + prueba roja contra T-130** (`powershell -NoProfile -File tool/t149_baterias.ps1`, proyecto local `demo-t149`, puerto aislado `8284`; logs UTF-8 en `build/t115/e1/reglas/`):

| Batería | Reglas evaluadas | Resultado | Estado |
|---|---|---:|---|
| `tool/t80_reglas.mjs` | `docs/T149-firestore.rules.propuesta` | **69 / 69** | PASA |
| `tool/t113_reglas_abuso.mjs` | `docs/T149-firestore.rules.propuesta` | **25 / 25** | PASA |
| `tool/t127_reglas_revision.mjs` | `docs/T149-firestore.rules.propuesta` | **31 / 31** | PASA |
| `tool/t130_reglas_plan.mjs` | `docs/T149-firestore.rules.propuesta` | **38 / 38** | PASA |
| `tool/t141_reglas_abuso.mjs` | `docs/T149-firestore.rules.propuesta` | **18 / 18** | PASA |
| `tool/t149_reglas.mjs` | `docs/T149-firestore.rules.propuesta` | **53 / 53** | PASA |
| `tool/t149_reglas.mjs` (rojo) | `docs/T130-firestore.rules.propuesta` | **39 / 53** (14 fallos esperados) | PASA (rojo verificado) |

- **Detalle de `tool/t149_reglas.mjs` (53 casos):** 23 casos sobre `config/port_colors` (incluyendo llenar las 9 ranuras `15..23` simultáneamente sin tocar el límite de 1000 expresiones ni el de accesos a documentos, rechazo de puertos fijos, duplicados, `XXVSL`, ranuras `14`/`24`, campos extra, suplantación de `updatedBy`, falta de `REQUEST_TIME` y borrado) + 30 casos sobre `authorized/{uid}` y compatibilidad operativa del administrador (list/get/create/update de 6 campos, migración de documento legacy de 3 campos, guardia anti-auto-bloqueo en los 3 ejes, rechazo de `dock + admin: true`, rechazo de borrado, rechazo de escalada por JWT `{admin: true}`, rechazo de PII `email`, y publicación/cambio/cierre de operación como admin).
- **Detalle del rojo contra T-130:** fallaron en 403 `PERMISSION_DENIED` exactamente los **14** casos positivos nuevos (5 de `config/port_colors` + 9 de `authorized/`), mientras pasaron los 36 negativos y los **3** casos de operación como admin (`role: 'office'`), demostrando en vivo la compatibilidad total con `1.0.4` y T-130.
- **Observación técnica anotada:** en una corrida previa se observó un fallo transitorio de reloj (< 1 ms en el emulador) en `opG` de `tool/t130_reglas_plan.mjs` (`createdG` y el siguiente `commit` recibieron el mismo `request.time`); tras fijar `[Console]::OutputEncoding = UTF-8` y re-ejecutar `tool/t149_baterias.ps1`, las 6 baterías dieron `234 / 234` (181 heredados + 53 nuevos) en una sola pasada limpia.

### 2. Implementación de T-115 y cumplimiento de las guardias (`10.181`)

- **Dominio puro (`domain/`):**
  - `lib/features/vessel/domain/services/un_locode.dart`: agrega `validarPuertoAsignable(String entrada)` (normaliza `trim().toUpperCase()`, rechaza vacío/`*****`, valida `formaDeUnLocode`, rechaza códigos de convenio `XX…` y verifica país en `paisesIso3166`, devolviendo mensaje con causa y acción). `problemaDeUnLocode` queda intacto.
  - `lib/features/vessel/domain/entities/port_color_assignments.dart`: entidad inmutable `PortColorAssignments extends Equatable` (`slots` en `15..23`, `fixedPorts`, `canonicalKey`, `toPortSlotMap()`, `validateAssignment`, `withSlot`, `withoutSlot`, `toJson`/`fromJson`/`tryFromJson`), exportada en `entities.dart`.
  - `lib/features/vessel/domain/repositories/port_colors_repository.dart`: contrato `PortColorsRepository`.
- **Datos (`data/`):**
  - Caché local en `${namespace}_settings` (`hive_vessel_data_source.dart`, `local_vessel_repository.dart`, `local_vessel_repository_impl.dart`), clave `'portColorAssignments'` (se borra cuando vuelve a vacío).
  - `lib/features/vessel/data/repositories/firestore_port_colors_repository.dart`: `FirestorePortColorsRepository` + `LocalOnlyPortColorsRepository`, conectados desde `operation_sync_factory.dart`:
    - **Guardia (c) transacciones:** `assignSlot` y `clearSlot` ejecutan `runTransaction` con timeout de `45 s`, manejando explícitamente `!snap.exists` en la primera escritura (`schema: 1`, `slots`, `updatedAt: FieldValue.serverTimestamp()`, `updatedBy`).
    - **Guardia de sesión y offline:** sin cuenta o sin autorización, cancela el listener y emite `PortColorAssignments.empty`; con cuenta autorizada, emite primero la caché local de Hive y escucha `config/port_colors` preservando la caché ante `!snapshot.exists && snapshot.metadata.isFromCache`.
- **Tema y presentación:**
  - `lib/features/vessel/presentation/providers/port_colors_providers.dart`: comprueba `cloudAvailable` y `session.supportsAccounts` antes de abrir Hive, evitando tocar el almacén local en tests sin Firebase.
  - `lib/core/app.dart`: `bayStreamTemaClaro` y `bayStreamTemaOscuro` aceptan `Map<String, int>? asignacionesDePuertos`, devuelven la misma instancia cacheada base cuando está vacío y cachean una entrada activa por densidad + firma canónica cuando hay asignaciones. **Guardia (b):** `BayStreamApp` resuelve `portColorAssignmentsProvider` con `maybeWhen(data: ..., orElse: () => PortColorAssignments.empty)`, manteniendo `test/t114_tema_cache_test.dart` 100 % intacta y sin disparar `AnimatedTheme`.
  - `lib/features/vessel/presentation/widgets/port_colors_section.dart` integrado en `parameters_page.dart` (debajo de los enlaces cortos para no desplazar `privacy-policy` en `800×600`): 9 ranuras (`15..23`) con nombre de tono y muestra AA en claro y oscuro (`BsCajaDeCodigo` cuando ocupada, `_MuestraLibre` con `BsRol` cuando libre), layout horizontal desde `480 dp` y apilado en móvil, diálogo con vista previa `BsCajaDeCodigo` y validación instantánea, modo solo lectura en muelle, nota informativa sin cuenta y `ExpansionTile` colapsado con los 15 puertos fijos.
  - **Guardia (d):** cero `SnackBar(` manuales; todos los avisos usan `avisoDelViaje(...)`.
- **`DESIGN.md`:** actualizada únicamente la sección `5.3` (`14.9`, `17.7` y `17.8` sin cambios).

### 3. Pruebas, análisis y capturas (`build/t115/e1/`)

- **`test/t115_port_colors_test.dart` (+16 pruebas nuevas):**
  - Validación estricta de `validarPuertoAsignable` (2 pruebas).
  - **Guardia (a) de paridad:** verifica igualdad exacta entre `PortColorAssignments.fixedPorts`, `tablaFijaDePuertos.keys` (`bs_categorico.dart`) y `fixedPorts()` leído de `docs/T149-firestore.rules.propuesta` (1 prueba).
  - `PortColorAssignments` y serialización JSON (2 pruebas) + persistencia real en Hive `_settings` (1 prueba).
  - `FirestorePortColorsRepository` sobre `test/support/t129_fake_firestore.dart` ampliado de forma aditiva con `runTransaction`, `set` e `initialFromCache` (sin añadir dependencias a `pubspec.yaml`): primera escritura `!snap.exists`, 2 escrituras concurrentes en ranuras distintas, duplicado en transacción, error `permission-denied`, liberación a `slots: {}`, rechazo de rol `dock`/sin sesión, arranque offline `!exists && isFromCache` conservando Hive y cancelación de listener + vuelta a vacío al desautorizar o cerrar sesión (3 pruebas).
  - Caché de tema en `app.dart` y respaldo en `BayStreamApp` ante error/asignaciones (2 pruebas).
  - Interfaz de `ParametersPage` / `PortColorsSection` (oficina asignar/validar/cambiar/liberar, muelle solo lectura, sin cuenta + 15 fijos, matriz `360×800` y `1366×690` claro/oscuro letra `1.0/1.45/2.0` con las 4 pautas `meetsGuideline`, y generación/verificación de las 8 capturas PNG) (5 pruebas).
- **Validaciones en carpeta y en copia limpia en `%TEMP%`** (`git -c core.autocrlf=false archive 8c483d2` + archivos de esta entrega + entrada de T-124, `flutter pub get --offline --enforce-lockfile`; carpeta temporal borrada al cerrar):
  - `flutter analyze --no-pub` (carpeta → `build/t115/e1/analyze-carpeta.txt`): **`No issues found!`** (0 `// ignore:`).
  - `flutter analyze --no-pub` (copia limpia → `build/t115/e1/analyze-limpia.txt`): **`No issues found!`**.
  - `flutter test --no-pub` (carpeta → `build/t115/e1/suite-carpeta.txt`): **`+2617: All tests passed!`** (`2601 + 16`, 0 omitidas, 0 fallidas).
  - `flutter test --no-pub` (copia limpia → `build/t115/e1/suite-limpia.txt`): **`+2617: All tests passed!`** (`2601 + 16`, 0 omitidas, 0 fallidas).
- **Capturas sintéticas revisadas visualmente (`build/t115/e1/capturas/`, 8 PNG, 0 recortes ni desbordes):**
  - `oficina-360x800-dia.png`, `oficina-360x800-noche.png`
  - `oficina-1366x690-dia.png`, `oficina-1366x690-noche.png`
  - `muelle-360x800-dia.png`, `muelle-360x800-noche.png`
  - `dialogo-asignar-360x800-dia.png`, `dialogo-asignar-360x800-noche.png`

### 4. Lista exacta de archivos y bloque de Git para Carlos

**Nuevos (9):**
- `docs/T149-firestore.rules.propuesta`
- `tool/t149_reglas.mjs`
- `tool/t149_baterias.ps1`
- `lib/features/vessel/domain/entities/port_color_assignments.dart`
- `lib/features/vessel/domain/repositories/port_colors_repository.dart`
- `lib/features/vessel/data/repositories/firestore_port_colors_repository.dart`
- `lib/features/vessel/presentation/providers/port_colors_providers.dart`
- `lib/features/vessel/presentation/widgets/port_colors_section.dart`
- `test/t115_port_colors_test.dart`

**Modificados (11):**
- `DESIGN.md`
- `docs/T115-T149-RESULTADOS.md`
- `lib/core/app.dart`
- `lib/features/vessel/domain/services/un_locode.dart`
- `lib/features/vessel/domain/entities/entities.dart`
- `lib/features/vessel/domain/repositories/local_vessel_repository.dart`
- `lib/features/vessel/data/datasources/hive_vessel_data_source.dart`
- `lib/features/vessel/data/repositories/local_vessel_repository_impl.dart`
- `lib/features/vessel/data/repositories/operation_sync_factory.dart`
- `lib/features/vessel/presentation/pages/parameters_page.dart`
- `test/support/t129_fake_firestore.dart`

*(No cambian `pubspec.yaml` ni `pubspec.lock`. Se excluyen explícitamente `test/t114_fase3_correccion_test.dart`, `windows/flutter/*` y `build/t115/e1/`.)*

```powershell
git add -- DESIGN.md
git add -- docs/T115-T149-RESULTADOS.md
git add -- docs/T149-firestore.rules.propuesta
git add -- tool/t149_reglas.mjs
git add -- tool/t149_baterias.ps1
git add -- lib/core/app.dart
git add -- lib/features/vessel/domain/services/un_locode.dart
git add -- lib/features/vessel/domain/entities/entities.dart
git add -- lib/features/vessel/domain/entities/port_color_assignments.dart
git add -- lib/features/vessel/domain/repositories/local_vessel_repository.dart
git add -- lib/features/vessel/domain/repositories/port_colors_repository.dart
git add -- lib/features/vessel/data/datasources/hive_vessel_data_source.dart
git add -- lib/features/vessel/data/repositories/local_vessel_repository_impl.dart
git add -- lib/features/vessel/data/repositories/operation_sync_factory.dart
git add -- lib/features/vessel/data/repositories/firestore_port_colors_repository.dart
git add -- lib/features/vessel/presentation/providers/port_colors_providers.dart
git add -- lib/features/vessel/presentation/widgets/port_colors_section.dart
git add -- lib/features/vessel/presentation/pages/parameters_page.dart
git add -- test/support/t129_fake_firestore.dart
git add -- test/t115_port_colors_test.dart
git commit -m "Sprint 4: T-115 colores de puerto de la oficina y reglas unificadas T-149 (entrega 1)"
git push
```

**ALTO: Yov revisa y pasa a aceptación**

---

## Fase 2 · Entrega 2 (T-149 / RF-035 — Rol de administrador y gestión de cuentas) — Resultados

**Base (`<BASE>`):** `1c5d925` («Sprint 4: decision 10.183, entrega 1 de T-115 y reglas T-149 aceptada por GLM; piso 2617 y arranca entrega 2»).
**Paso 0:** punta confirmada con `git log --oneline -3`; `pubspec.yaml`, `pubspec.lock`, `docs/T130-firestore.rules.propuesta` y `docs/T149-firestore.rules.propuesta` sin cambios, antes y después.
**Protegidos intactos:** `pubspec.yaml`, `pubspec.lock`, `lib/main.dart`, `lib/latency_test_screen.dart`, `lib/c3_reconciliation_screen.dart`, `firestore.rules` (H5), `docs/T130-firestore.rules.propuesta`, `docs/T149-firestore.rules.propuesta`, `SPRINT-4.md`, `AGENTS.md`, `CLAUDE.md`, `test/t79_cloud_page_test.dart`, `test/t114_tema_cache_test.dart`, `test/t114_candidata_correccion2_test.dart`, `test/t114_candidata_correccion3_test.dart`, `test/t114_paquete_test.dart`, `test/t115_port_colors_test.dart` y `test/t131_*`. `git diff --stat` solo lista los archivos de esta entrega.

### 1. Qué cambió, por capa

- **Dominio (`domain/`, sin Flutter):**
  - `lib/features/vessel/domain/repositories/session_repository.dart:28`: `Operator.isAdmin`, por omisión `false`, con dos aserciones (un administrador inactivo no administra; el administrador es una oficina). `copyWith` lo degrada si deja de estar autorizado o de ser oficina; `props`, `toJson` y `fromJson` lo llevan, y una copia local de `1.0.4`, que no trae la clave, se lee como `false` (línea 90). `OperatorRole` y `MovementAuthor` no cambian.
  - `lib/features/vessel/domain/entities/authorized_account.dart`: `AccountRole` (muelle, oficina y administrador, como `OperatorRole` + `isAdmin`) y `AuthorizedAccount extends Equatable` (`uid`, `name`, `role`, `active`, `isAdmin`, `updatedAt`, `updatedBy`; sin correo ni contraseña), con los validadores puros `uidProblem` (`^[A-Za-z0-9_.:-]{4,128}$`, línea 43), `nameProblem` (de 1 a 80, sin los espacios de los extremos) y `roleProblem` (el administrador es una oficina), y el orden de la lista (`sortedAccounts`: activas primero y por nombre sin distinguir mayúsculas). Exportada en `entities.dart`.
  - `lib/features/vessel/domain/repositories/account_admin_repository.dart`: el contrato `AccountAdminRepository` (`watchAccounts()`, `authorizeAccount(...)`, `updateAccount(...)` y `dispose()`).
- **Datos (`data/`):**
  - `lib/features/vessel/data/repositories/firebase_session_repository.dart:141`: `isAdmin` se lee como `active == true && role == 'office' && admin == true` (D1).
  - `lib/features/vessel/data/repositories/firestore_account_admin_repository.dart`: `FirestoreAccountAdminRepository` y `LocalOnlyAccountAdminRepository` (lista vacía; rechaza las escrituras con el texto de siempre cuando no hay nube), conectados en `operation_sync_factory.dart:51`.
    - **La escucha:** observa la sesión y solo abre `authorized` con `authorized && isAdmin`; ordena en el cliente; cancela en el acto al perder cualquiera de las dos, cuando se va el último mirón y en `dispose()`. Si la nube rechaza la lectura, se suelta la escucha y se puede volver a intentar.
    - **Guardia (c):** las dos escrituras van por `_commit` (línea 399), una transacción con plazo de 45 s. `authorizeAccount` (línea 275) exige `!snap.exists`; `updateAccount` (línea 330) exige `snap.exists`. Escriben exactamente los 6 campos (`name`, `role`, `active`, `admin`, `updatedAt`, `updatedBy`), con la hora del servidor, y completan una cuenta antigua de 3 campos. En el cliente nadie se desactiva ni se degrada a sí mismo, y un UID que ya está no se pisa.
    - Sin correos ni contraseñas en documentos, excepciones ni registros. Los errores (`timeout`, `permission-denied`, `unavailable` y los que no se conocen) llegan con su causa y su acción.
- **Presentación (`presentation/`):**
  - `lib/features/vessel/presentation/providers/account_admin_providers.dart`: `accountAdminRepositoryProvider`, `accountsProvider` (`StreamProvider.autoDispose`) y `puedeAdministrarCuentasProvider`.
  - `lib/features/vessel/presentation/pages/cloud_page.dart:246–270`: la línea de la cuenta dice «Oficina · Administrador» y el botón tonal «Administrar cuentas» (clave `admin-accounts-button`) abre `AccountAdminPage`; solo con `authorized && isAdmin`. El distintivo de cabecera de T-131 no se toca.
  - `lib/features/vessel/presentation/pages/account_admin_page.dart`: la pantalla, tal como queda escrita en `DESIGN.md` 13.14: bloqueo en vivo con «Volver»; filtros «Todas», «Activas» y «Desactivadas»; conteo «N activas · M desactivadas»; tarjeta con nombre, rol, estado con ícono y texto, UID abreviado en monoespaciada con botón de copiar, «Último cambio» y las acciones «Editar» y «Desactivar»/«Activar»; «Tu cuenta»; confirmaciones al activar y al desactivar; confirmación reforzada cuando van a quedar dos administradores activos o menos; el diálogo «Autorizar cuenta» con la nota de Spark, validación al escribir, rol con su descripción y el interruptor «Activa»; y el diálogo «Editar cuenta», que en la propia cuenta solo cambia el nombre. El fallo de lectura se mira antes que la carga, para que «Reintentar» sea alcanzable.
  - `lib/features/vessel/presentation/widgets/aviso_de_la_desactivacion.dart` y `vessel_overview_page.dart:274, 369`: el aviso de D6, una sola vez y solo en la transición en caliente de la misma cuenta, con el texto de la decisión y 10 s.
  - Cero `SnackBar(` a mano: todos los avisos de estas piezas pasan por `avisoDelViaje`.
- **`DESIGN.md`:** subsección nueva `13.14` (70 líneas añadidas, ninguna quitada); `5.3`, `14.9`, `17.7` y `17.8` sin cambios.

### 2. Cumplimiento de D1–D6 y de las guardias de `10.181`

| Decisión | Cómo se cumple | Prueba que lo fija |
|---|---|---|
| D1 y D2 | `role: 'office'` + `admin: true`; tres roles en la interfaz; `OperatorRole` y `MovementAuthor` iguales; una caché de `1.0.4` lee `false` | «lee el administrador de la nube», «la copia local guarda isAdmin y una de 1.0.4 se lee como falso», «OperatorRole y MovementAuthor no cambian» |
| D3 y D4 | «Oficina · Administrador» en «Nube y cuenta»; botón «Administrar cuentas» de 48 dp o más; `t131_*` y `BayStreamIconos.ttf` sin tocar | «el administrador autorizado lee «Oficina · Administrador» y entra con el botón»; «Nube y cuenta» en las 12 combinaciones |
| D5 | Es la Entrega 1, aceptada en `10.183` | `t115_port_colors_test.dart` sigue en verde |
| D6 | Al perder `authorized`, la escucha de administración se cancela y el aviso sale una sola vez por `avisoDelViaje`; nunca al arrancar desactivada ni al cerrar sesión. Las escuchas de sincronización y de T-115 ya se cancelaban y no cambiaron | «al perder isAdmin o authorized cancela la escucha de inmediato» y las 5 del grupo del aviso |
| Guardia (c) | Transacción con `!snap.exists` al autorizar y `snap.exists` al actualizar | «authorizeAccount escribe los 6 campos exactos y no pisa un UID que ya está», «updateAccount exige que la cuenta exista y normaliza una de 3 campos» |
| Guardia (d) | Cero `SnackBar(` fuera de `avisoDelViaje` | Búsqueda en los archivos de la entrega: 0 |
| Guardia (e) | Reglas sin publicar y `pubspec.*` sin cambiar | `pubspec.yaml` y `pubspec.lock` con el mismo contenido que la base |

Las guardias (a) y (b) son de la Entrega 1 y sus pruebas siguen en verde en la suite. Además, una prueba lee `docs/T149-firestore.rules.propuesta` y exige los mismos 6 campos y el mismo patrón de UID («paridad con docs/T149-firestore.rules.propuesta»).

### 3. Pruebas, análisis y capturas (`build/t149/e2/`)

- **`test/t149_account_admin_test.dart` (+48 pruebas, solo datos sintéticos):**
  - `Operator.isAdmin` (D1 y D2): 4.
  - `AuthorizedAccount` y sus validadores: 7.
  - `FirestoreAccountAdminRepository` sobre la nube falsa de T-129: 12 (lista en vivo; dos mirones y uno que llega después; los 6 campos exactos; cuenta inexistente y cuenta antigua de 3 campos; nadie contra sí mismo; quien no es administrador ni escucha ni escribe; lo que la nube rechazaría se rechaza sin escribir; cancelación al perder `isAdmin` o `authorized`; lectura rechazada y reintento; fallo al escribir con causa y acción; plazo de 45 s; `dispose()`).
  - Sin la nube: 3. La entrada en «Nube y cuenta»: 2. La pantalla: 10. El aviso (D6): 5, una de ellas con un almacén de perfil real en un directorio temporal.
  - Accesibilidad: 5 (una guarda, tres de pautas y la de capturas).
  - `test/support/t129_fake_firestore.dart`, ampliado de forma aditiva: `collectionListeners()`, `emitCollection()` y `failCollection()`, y el registro de las escuchas de una colección entera.
- **Accesibilidad:** `meetsGuideline` con las 4 pautas (`androidTapTargetGuideline`, `iOSTapTargetGuideline`, `labeledTapTargetGuideline` y `textContrastGuideline`) en las 12 combinaciones (360 × 800 y 1366 × 690, claro y oscuro, letra 1.0, 1.45 y 2.0) sobre «Nube y cuenta» (con el botón de 48 dp o más), «Administrar cuentas» arriba y en las tarjetas, y el diálogo «Autorizar cuenta».
- **Validaciones en carpeta y en copia limpia en `%TEMP%`** (`git -c core.autocrlf=false archive 1c5d925` + los archivos de esta entrega + `build/t124/entradas/t124_entradas.dart`, `flutter pub get --offline --enforce-lockfile`; la carpeta temporal se borró al cerrar):
  - `flutter analyze --no-pub` (carpeta → `analyze-carpeta.txt`): **`No issues found!`** (0 `// ignore:` en los archivos de la entrega).
  - `flutter analyze --no-pub` (copia limpia → `analyze-limpia.txt`): **`No issues found!`**.
  - `flutter test --no-pub` (carpeta → `suite-carpeta.txt`): **`+2665: All tests passed!`** (`2617 + 48`, 0 omitidas, 0 fallidas).
  - `flutter test --no-pub` (copia limpia → `suite-limpia.txt`): **`+2665: All tests passed!`** (`2617 + 48`, 0 omitidas, 0 fallidas).
  - Intactas: `t114_tema_cache_test.dart`, `t114_candidata_correccion2/3` y `t131_*` aparecen en verde en la suite y sin cambios en el árbol. `t79_cloud_page_test.dart`, `t115_port_colors_test.dart` y `t114_paquete_test.dart`, corridos juntos, dan `+35: All tests passed!` (`intactas.txt`).
- **Capturas sintéticas revisadas una por una (`build/t149/e2/capturas/`, 19 PNG con las fuentes del producto, 0 recortes ni desbordes):**
  - `nube-entrada-360x800-dia.png`, `nube-entrada-360x800-noche.png`, `nube-entrada-1366x690-dia.png`, `nube-entrada-1366x690-noche.png`
  - `cuentas-360x800-dia.png`, `cuentas-360x800-noche.png`, `cuentas-360x800-dia-tarjetas.png`, `cuentas-360x800-noche-tarjetas.png`
  - `cuentas-1366x690-dia.png`, `cuentas-1366x690-noche.png`, `cuentas-1366x690-dia-tarjetas.png`, `cuentas-1366x690-noche-tarjetas.png`
  - `cuentas-360x800-letra2-dia.png`, `cuentas-360x800-letra2-noche.png`, `cuentas-360x800-letra2-noche-tarjetas.png`
  - `autorizar-360x800-dia.png`, `autorizar-360x800-noche.png`, `autorizar-1366x690-dia.png`, `autorizar-1366x690-noche.png`

### 4. Hallazgos de la entrega, tal como ocurrieron

- **Dos defectos reales, encontrados por las pruebas y corregidos antes de entregar.**
  1. **Una carrera en `watchAccounts()`.** La primera versión perdía la instantánea más reciente de la nube en el arranque: entre entregar la lista en caché y suscribirse a los cambios, el canal no tenía oyentes y descartaba lo que llegaba en ese hueco. Se reescribió con una vista por cada mirón, que arranca sin hueco. Lo fija «dos mirones a la vez, y uno que llega después, ven lo mismo».
  2. **«Reintentar» inalcanzable.** La pantalla miraba «todavía sin valor» antes que el error, así que una lectura que fallaba a la primera se quedaba en «Leyendo las cuentas…» para siempre. Ahora el error va primero. Lo fija «si la lectura falla lo dice y «Reintentar» vuelve a pedir la lista».
- **Una desviación de diseño que destapó la suite completa.** La primera corrida en carpeta cerró `+2664 -1`: `t114_paquete_test.dart`, «junto a los íconos nuevos, los genéricos van rellenos» (`DESIGN.md` 13.11, regla 2). Siete íconos genéricos iban en contorno. Pasaron a relleno: `check_circle`, `copy` (el glifo con el que ya se copia en el resto de la app), `lock`, `person`, `person_add`, `manage_accounts` y `admin_panel_settings`. Se regeneraron las capturas y el censo pasó (`censo.txt`, `+3`).
- **Un límite del banco de pruebas, dejado por escrito y con guarda.** La pauta de contraste de `flutter_test` cuenta los píxeles de cada texto y se queda con el color claro y el oscuro más frecuentes. Con la fuente cuadrada de las pruebas cada letra es un bloque del color exacto. Con las fuentes reales del producto, que carga `t117CargarFuentes()` desde `t131Pump()`, los bordes suavizados de las letras pequeñas dan un color mezclado y la pauta falla sin que el diseño haya cambiado. Y las fuentes, una vez cargadas, no se descargan del proceso. Al correr el archivo completo, dos pruebas de accesibilidad que pasaban sueltas dieron 1.42:1 y 1.85:1 por esto. El grupo de accesibilidad va ahora antes del grupo del aviso, y su primera prueba comprueba que sigue la fuente cuadrada. Una sonda temporal lo confirmó (sin fuentes, `iiiiW` y `WWWWW` miden 71.25; con ellas, 27.72 y 63.90; `sonda-fuentes.txt`) y se borró: quedan 0 sondas en `test/`.
- **Proceso.** Varias ventanas intermedias de `dart analyze` y de `flutter test` parciales se ejecutaron sin sus líneas `SEMÁFORO:` de apertura o cierre: las de la primera mitad del trabajo y, después, la de regenerar capturas, que llevó cierre pero no apertura. En ningún caso hubo dos comandos de Flutter a la vez; las dos suites completas y la de la copia limpia corrieron en segundo plano y se esperó su cierre antes del siguiente comando.
- **Lo que no se ejecutó.** La prueba de punta a punta con dos equipos contra el emulador de Firestore: en esta entrega el repositorio se prueba sobre la nube falsa de T-129, y las reglas son las ya aceptadas en `10.183`. Tampoco el Honor, la app de Windows instalada, la Web ni mediciones H5.
- **Supuestos y límites que conviene saber:**
  1. Una caché local obsoleta con `authorized: true`, seguida de una instantánea del servidor con la cuenta desactivada, cuenta como transición en caliente y muestra el aviso.
  2. El aviso de D6 se lanza desde la página del viaje, donde vive el widget. No se probó que se vea en una pantalla montada encima de ella; en «Administrar cuentas» lo que se probó es el estado bloqueado, que también dice qué pasó.
  3. `updatedAt` llega en hora local (`Timestamp.toDate()`); `fechaCorta` lo muestra bien.
  4. Con la letra a 2.0 en 360 de ancho, el botón de copiar del UID más largo pasa al renglón de debajo del UID. Se ve en `cuentas-360x800-letra2-noche-tarjetas.png`.
  5. Los diálogos no llevan ancho propio: en la oficina usan el que les da Material 3 por omisión.

### 5. Lista exacta de archivos y bloque de Git para Carlos

**Nuevos (7):**
- `lib/features/vessel/domain/entities/authorized_account.dart`
- `lib/features/vessel/domain/repositories/account_admin_repository.dart`
- `lib/features/vessel/data/repositories/firestore_account_admin_repository.dart`
- `lib/features/vessel/presentation/providers/account_admin_providers.dart`
- `lib/features/vessel/presentation/pages/account_admin_page.dart`
- `lib/features/vessel/presentation/widgets/aviso_de_la_desactivacion.dart`
- `test/t149_account_admin_test.dart`

**Modificados (9):**
- `DESIGN.md`
- `docs/T115-T149-RESULTADOS.md`
- `lib/features/vessel/domain/entities/entities.dart`
- `lib/features/vessel/domain/repositories/session_repository.dart`
- `lib/features/vessel/data/repositories/firebase_session_repository.dart`
- `lib/features/vessel/data/repositories/operation_sync_factory.dart`
- `lib/features/vessel/presentation/pages/cloud_page.dart`
- `lib/features/vessel/presentation/pages/vessel_overview_page.dart`
- `test/support/t129_fake_firestore.dart`

*(No cambian `pubspec.yaml` ni `pubspec.lock`. Quedan fuera `test/t114_fase3_correccion_test.dart`, `windows/flutter/*` y `build/t149/e2/`.)*

```powershell
git add -- DESIGN.md
git add -- docs/T115-T149-RESULTADOS.md
git add -- lib/features/vessel/domain/entities/authorized_account.dart
git add -- lib/features/vessel/domain/entities/entities.dart
git add -- lib/features/vessel/domain/repositories/account_admin_repository.dart
git add -- lib/features/vessel/domain/repositories/session_repository.dart
git add -- lib/features/vessel/data/repositories/firebase_session_repository.dart
git add -- lib/features/vessel/data/repositories/firestore_account_admin_repository.dart
git add -- lib/features/vessel/data/repositories/operation_sync_factory.dart
git add -- lib/features/vessel/presentation/providers/account_admin_providers.dart
git add -- lib/features/vessel/presentation/pages/account_admin_page.dart
git add -- lib/features/vessel/presentation/pages/cloud_page.dart
git add -- lib/features/vessel/presentation/pages/vessel_overview_page.dart
git add -- lib/features/vessel/presentation/widgets/aviso_de_la_desactivacion.dart
git add -- test/support/t129_fake_firestore.dart
git add -- test/t149_account_admin_test.dart
git commit -m "Sprint 4: T-149 rol de administrador y administracion de cuentas desde la app (entrega 2)"
git push
```

**ALTO: Yov revisa y pasa a aceptación**

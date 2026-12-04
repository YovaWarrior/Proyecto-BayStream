# T-149 / RF-035 · Bloque 2, Entrega 2 · Aceptación independiente (GLM)

**Dictamen: PASA** (0 hallazgos P1, 0 P2; 3 observaciones P3, ninguna bloqueante).

- **Entrega aceptada:** `8256c6e` («Sprint 4: T-149 rol de administrador y administracion de
  cuentas desde la app (entrega 2)»), sobre la base `1c5d925` (decisión `10.183`), revisada por
  Yov en `10.184` y pasada a aceptación en la punta `7675a0a`.
- **Aceptador:** GLM (`GLM-5.3-Flash` en ZCode), agente de aceptación independiente.
- **Ventana de ejecución real:** 4-dic-2026, 15:24 a 15:49 (-0600). Ventanas Flutter:
  15:27–15:31 (copia limpia: pub get 15:27:03, analyze 15:27:20, suite 15:27:20–15:31:20),
  15:33–15:34 (protegidas), 15:36–15:45 (sonda Dart, 4 corridas), 15:47–15:49 (capturas).
  Ventanas del emulador (Java/Node): 15:41–15:52 (sonda v1, repros y sonda final, 31/31).
  Ventanas de pruebas rojas: 15:52–15:56. Un comando de Flutter a la vez; nadie más corriendo.
- **Alcance de la lectura previa:** `AGENTS.md`, `CLAUDE.md`, `SPRINT-4.md` (10.181–10.184),
  `docs/T115-T149-RESULTADOS.md` (Fase 2 · Entrega 2 completa, incluido el apartado 4),
  `docs/T149-firestore.rules.propuesta` (bloques `authorized/{uid}`, `config/port_colors`,
  `movements/{movementId}`) y `DESIGN.md` 13.14.

---

## 1. Paso 0 · Alcance y huella (`build/t149/glm-e2/paso0-*.txt`)

- `git log --oneline -4`: punta `7675a0a` (10.184), entrega `8256c6e`, base `1c5d925` ✓
  (`paso0-gitlog.txt`).
- `git show --stat HEAD~1` y `git diff --stat 1c5d925..8256c6e`: **exactamente 16 rutas**
  (7 nuevas + 9 modificadas), las mismas de la sección 5 del informe de la entrega, 1 a 1
  (`paso0-showstat.txt`). `7675a0a` solo toca `SPRINT-4.md` (la decisión 10.184 de Yov,
  +12/−1): no es parte de la entrega ✓.
- **SHA-256 por blob contra `1c5d925`** (`paso0-sha256.txt`): todos los protegidos **INTACTOS**
  — `pubspec.yaml`, `pubspec.lock`, `lib/main.dart`, `lib/latency_test_screen.dart`,
  `lib/c3_reconciliation_screen.dart`, `firestore.rules` (H5), `docs/T130-firestore.rules.propuesta`,
  `docs/T149-firestore.rules.propuesta` (huella `4BBCBD28…FD44A3`, igual a la declarada en
  10.182), `test/t79_cloud_page_test.dart`, `test/t114_tema_cache_test.dart`,
  `test/t114_candidata_correccion2_test.dart`, `test/t114_candidata_correccion3_test.dart`,
  `test/t114_paquete_test.dart`, `test/t115_port_colors_test.dart`, `test/t131_*` (3 archivos),
  y de propina `AGENTS.md` y `CLAUDE.md`.
- **Cero `// ignore:`** en `lib/`, `test/` y `tool/` de HEAD y de la base (búsqueda por blobs) ✓.
- **`SnackBar(`** (`paso0-snackbar.txt`): la base tenía 17 archivos de `lib/`; HEAD tiene los
  mismos 17 con los mismos conteos, más los 2 nuevos de la entrega:
  `account_admin_page.dart` (3: líneas 335, 352 y 359) y `aviso_de_la_desactivacion.dart` (1:
  línea 55) — **los 4 revisados expresamente: todos pasan por `avisoDelViaje(...)`**. El único
  constructor directo `return SnackBar(` de `lib/` sigue siendo el de `avisos_del_viaje.dart:356`,
  la fábrica misma. Guardia (d) de `10.181` cumplida ✓.

## 2. Copia limpia de HEAD (`analyze-limpia.txt`, `suite-limpia.txt`, `intactas.txt`)

Copia con `git -c core.autocrlf=false archive HEAD` en `%TEMP%\baystream-glm-e2-head`, más
`build/t124/entradas/t124_entradas.dart` (O-143-3) y `flutter pub get --offline
--enforce-lockfile` (verde). La carpeta se borró al cerrar.

| Verificación | Resultado | Estado |
|---|---|---|
| `flutter analyze --no-pub` | **`No issues found!`** (14.4 s) | PASA |
| `flutter test --no-pub` (una sola corrida) | **`+2665: All tests passed!`** (2617 + 48; 0 fallidas, 0 omitidas, 0 líneas de fallo) | PASA |
| Protegidas corridas juntas aparte (9 archivos) | **`+174: All tests passed!`**: `t79_cloud_page` (3), `t114_tema_cache` (1), `t114_candidata_correccion2` (53), `t114_candidata_correccion3` (33), `t115_port_colors` (19), `t131_cabeceras` (69), `t131_capturas` (11), `t131_distintivo` (6) y el grupo nuevo `t149_account_admin` en la suite completa (95 líneas en verde) | PASA |

Nota de registro: el reporter compact de la suite completa imprime solo la última prueba de
cada lote, así que 4 archivos protegidos quedan sin línea propia en `suite-limpia.txt`; por eso
se corrió la corrida conjunta aparte (`intactas.txt`, `protegidas-lista.txt`), que los muestra
uno a uno en verde. `t114_paquete_test.dart` corre dentro de los `+174` y `+2665` sin línea
propia por el mismo motivo; su verde en cabeza queda fijado por la suite completa (exit 0) y por
`test/t114_paquete_test.dart` con SHA intacto.

## 3. Prueba pendiente de la entrega · Dos equipos contra el emulador (`build/t149/glm-e2/emulador/`)

Emulador local de Firestore (`demo-t149`, puerto aislado `8287`, reglas
`docs/T149-firestore.rules.propuesta` cargadas por REST), sonda independiente
`sonda_dos_equipos_t149.mjs` (conservada junto a su log). **`emulador-error.log`: 0 bytes.**

**Resultado final: 31 de 31 casos dieron lo esperado** (`sonda-log.txt` normalizado a UTF-8;
`ventana-emulador.txt`).

- **G1 · Paridad de `documentFor` (6 casos):** el payload exacto de 6 campos
  (`name`, `role`, `active`, `admin`, `updatedAt` REQUEST_TIME, `updatedBy`) que genera
  `FirestoreAccountAdminRepository.documentFor` es **aceptado por las reglas** al crear
  `authorized/uid-dock-1` nuevo, al actualizar la cuenta existente (desactivación) y al
  **normalizar una legacy de 3 campos**; en los tres casos el documento queda verificado campo
  a campo con exactamente las 6 llaves (`active,admin,name,role,updatedAt,updatedBy`) y
  `updatedAt` del servidor ✓.
- **G2 · Dos equipos en vivo (17 casos):** A (admin) lista `authorized/`; A autoriza a B
  (`uid-office-1`, oficina) y a C (`uid-admin-2`, segundo admin) con `documentFor`; B lee su
  propio `authorized/{B}` (`active: true`), lee `config/port_colors` (creada por A, que opera
  como oficina por D2) y **opera** (publica operación con fuentes y registra `change_position`
  en `operations/`). A desactiva a B con los 6 campos → permitido; **la primera lectura de B
  tras la escritura ya ve `active: false` (23 ms)**; desde entonces la nube rechaza a B con
  **403** al leer `config/port_colors`, al leer su operación y al registrar movimientos; B
  desactivado **sigue pudiendo leer su propio `authorized/{B}`** (lo que el cliente necesita
  para saberse desactivado). A reactiva a B → la lectura inmediata ve `active: true` y B vuelve
  a leer `port_colors` y a operar ✓.
- **G3 · Anti-bloqueo y escalada (8 casos):** A no puede desactivarse (`active: false`),
  quitarse el rol (`admin: false`) ni degradarse (`role: 'dock'`) → 403 en los tres ejes; B
  (oficina sin admin) no lista `authorized/`, no escribe `authorized/` ajeno ni se
  auto-promueve → 403; nadie borra `authorized/{uid}` → 403 ✓.

**Dos notas honestas del instrumento (no de la entrega):**
1. El emulador REST no expone `:listen` (responde 404), así que la entrega «en vivo» al cliente
   se verificó con lectura inmediata tras la escritura de A (23 ms) y no con streaming: la
   entrega en vivo del listener es responsabilidad del SDK y ya la fija la suite Dart del
   cliente sobre la nube falsa de T-129 (cancelación al perder `authorized`/`isAdmin`, R3/R4 de
   mi sonda) y el motor de T-79a 4.5. Las reglas se evaluaron en cada operación real del flujo.
2. Durante el diagnóstico, la primera versión de mi sonda serializaba `changes` como mapa en
   lugar de lista y el evaluador respondía «evaluation error» (403). Reproduje la secuencia
   completa con un repro (`repro_secuencia.mjs`, `repro-mov-log.txt`) y quedó demostrado que el
   defecto era del instrumento: corregido el serializador, el mismo `change_position` pasa
   (31/31). Las reglas no cambiaron en ningún momento.

## 4. Pruebas rojas contra `1c5d925` (`build/t149/glm-e2/rojas/`)

Copia limpia de `1c5d925` en `%TEMP%\baystream-glm-e2-base` (borrada al cerrar):

| Corrida | Resultado | Lectura |
|---|---|---|
| `test/t149_account_admin_test.dart` (HEAD) sobre la base (`roja-test-completo.txt`, exit 1) | Fallo de compilación: los 5 archivos nuevos de `lib/` no existen en la base y `AuthorizedAccount`/`AccountRole` no están definidos | **Rojo esperado** ✓ |
| `test/t149_glm_roja_test.dart` sobre la base (`roja-portable.txt`, `+1 -1`) | «el toJson de Operator de 1c5d925 no trae isAdmin» → **PASA en la base** (evidencia de que el campo no existía; en HEAD esa aserción es roja por diseño, como muestran O1/O2); «CloudPage sin `admin-accounts-button`» → **falla con `Found 0 widgets`** | **Rojo esperado** ✓ |
| Verde en HEAD | Suite `+2665` con las 48 nuevas y sonda independiente `+23` (U1: el botón solo lo ve el administrador) | **Verde** ✓ |

## 5. Sondas profundas independientes en HEAD (`build/t149/glm-e2/sondas/`)

`t149_glm_sonda_test.dart`, escrita por el aceptador (no es la suite de la entrega), corrida
**solo en la copia limpia** de `%TEMP%` (nunca estuvo en el `test/` del árbol). Resultado:
**`+23: All tests passed!`** (`sonda-log.txt`).

- **Repositorio (`FirestoreAccountAdminRepository` sobre la nube falsa de T-129, 10 pruebas R):**
  R1 carrera del arranque con dos mirones simultáneos y uno tardío (los tres ven la lista
  entera, una sola escucha de la colección); R2 primera lectura rechazada → error `permission-denied`
  dicho, lista vacía, escucha solta, y el reintento reabre y recupera la lista; R3 pérdida de
  `isAdmin` en vivo → cancelación inmediata (escuchas 1→0) y lista vacía, con reapertura al
  volver el privilegio; R4 pérdida de `authorized` y cierre de sesión → igual; R5 no pisa un
  UID existente (`ValidationFailure` en `uid`, documento intacto); R6 no actualiza una cuenta
  inexistente (`uid`, sin documento nuevo); R7 normaliza una legacy de 3 campos con los 6
  exactos y hora del servidor; R8 auto-desactivación/auto-degradación rechazada en el cliente
  (3 variantes, documento propio intacto); R9 crear el propio UID se rechaza antes de la nube;
  R10 `dispose()` sin `StateError`, entrega lo último, cierra la suscripción tardía y no deja
  escuchas; segunda llamada a `dispose()` tampoco lanza.
- **`Operator` y `FirebaseSessionRepository` (3 pruebas O):** O1 `fromJson` de una copia de
  `1.0.4` (sin la clave) lee `isAdmin: false` y 4 combinaciones contradictorias de la clave
  también caen a falso; O2 `copyWith` degrada al pasar a muelle o a desautorizado y conserva el
  privilegio solo al cambiar el nombre; O3 con `FirebaseSessionRepository` real sobre la nube
  falsa, un documento `role: 'dock' + admin: true` se lee `authorized: true, isAdmin: false`,
  el administrador legítimo lee el privilegio con `author.role: 'office'` (compatibilidad
  `1.0.4`), y al poner `active: false` pierde autorización y privilegio.
- **UI y D6 (10 pruebas U):** U1 el botón «Administrar cuentas» solo aparece para el
  administrador autorizado (oficina normal, muelle y desactivado: no; etiqueta
  «Oficina · Administrador» en «Nube y cuenta»); U2 filtros «Todas/Activas/Desactivadas» con
  conteo exacto («2 activas · 1 desactivada», «Se ven 2 cuentas de 3.», «Se ven 1 cuenta de 3.»)
  y tarjetas filtradas correctas; U3 «Tu cuenta» con chip, nota explicativa, «Desactivar»
  propio deshabilitado y ajeno habilitado, y en «Editar cuenta» el selector de rol propio
  deshabilitado (el ajeno habilitado); U4 desactivar al otro admin con dos en pie abre la
  confirmación con el recordatorio reforzado (`account-confirm-reinforced`), cancelar no
  escribe, y desactivar a una oficina no la refuerza; U5 «Autorizar cuenta» con la nota de
  Spark, validación al escribir (UID con caracteres fuera del patrón, nombre vacío y propio UID
  mantienen «Autorizar» apagado; UID+nombre válidos lo encienden); U6 perder `isAdmin` con la
  pantalla abierta la bloquea en vivo («Administración de cuentas cerrada» + «Volver», que
  regresa a la pantalla que la abrió); U7 el aviso D6 sale una sola vez en la página del viaje
  (banda del muelle, oficina), no se duplica con otra emisión desactivada ni al reactivar, y
  re-desactivar es otra noticia; U8 arrancar ya desactivada no es noticia (tampoco repetida con
  `cached`) y cerrar sesión no es noticia; U9 el aviso también sale en el inicio sin plano
  (almacén de perfil real temporal).

## 6. Revisión visual independiente (`build/t149/glm-e2/capturas/`, 18 PNG)

Generadas por mi propia sonda (`t149_glm_capturas_test.dart`, `capturas-log.txt`: `+1: All
tests passed!`), con las fuentes reales del producto (`t117CargarFuentes`) y aserción de cero
excepciones de disposición en cada pantalla y en cada diálogo. Revisión visual del aceptador
sobre 6 vistas representativas:

- «Nube y cuenta» `360×800` día y `1366×690` noche: etiqueta «Admin Uno · Oficina ·
  Administrador», botón tonal «Administrar cuentas» con su ícono, «Cerrar sesión»; sin recortes.
- «Administrar cuentas» `360×800` día y `1366×690` día (tarjetas): intro con la nota de Firebase
  Console, «Autorizar cuenta», 3 filtros, «2 activas · 1 desactivada», «Tu cuenta» con
  «Desactivar» apagado y nota, oficina activa con «Desactivar» encendido, muelle desactivado con
  «Activar» tonal y estado con ícono + texto; íconos genéricos rellenos (13.11, regla 2).
- «Administrar cuentas» `360×800` letra `2.0` noche (tarjetas): el botón de copiar del UID largo
  pasa al renglón de debajo (exactamente lo que declara 13.14 y el supuesto 4); nada recortado.
- Diálogo «Autorizar cuenta» `360×800` día: nota de Spark, UID con ayuda de caracteres,
  «Nombre visible», 3 roles con su descripción, «Activa» encendida y «Autorizar» apagado con
  campos vacíos.
- Las 18 salieron sin excepción de disposición y con `RepaintBoundary`; las 12 restantes
  (combinaciones día/noche restantes y tarjetas) pasaron la misma aserción programática.
  **0 recortes ni desbordes.**

## 7. Evaluación de los 5 supuestos del apartado 4 del informe

| # | Supuesto | Evaluación del aceptador |
|---|---|---|
| 1 | Caché local obsoleta `authorized: true` + snapshot del servidor desactivado cuenta como transición en caliente y muestra el aviso | **Aceptable (no es bug).** Es la semántica correcta de «en caliente» desde el equipo: el usuario pasó de operar creyéndose autorizado a estar desactivado; el aviso informa una transición real, no falsa. Verificado en el código (`AvisoDeLaDesactivacion.initState` toma el valor al armarse la página y `ref.listen` solo dispara misma cuenta `true → false`). Lo cubre U7/U8. |
| 2 | El aviso vive en la página del viaje; no se probó verlo con una pantalla encima; en «Administrar cuentas» se probó el estado bloqueado | **Aceptable, con observación P3-1.** El `ScaffoldMessenger` está en la raíz: si hay una ruta encima, el SnackBar sale en el Scaffold activo (se ve); si otro administrador desactiva a quien administra cuentas, verá a la vez el aviso D6 y la pantalla bloqueada («Administración de cuentas cerrada»), que es verídico y complementario, no contradictorio. U6 comprueba el bloqueo con «Volver»; el aviso simultáneo es solo informativo adicional. |
| 3 | `updatedAt` llega en hora local y `fechaCorta` lo muestra bien | **Correcto (no es bug).** `fechaCorta` hace `instante.toLocal()` (`lib/core/utils/fecha_corta.dart`); en las capturas el «Último cambio: 2-dic, 12:30» sale en la hora local del equipo de la corrida. Sin hallazgo. |
| 4 | Con letra 2.0 en 360, el copiar del UID largo baja al renglón del UID | **Aceptable, tal como está documentado.** Confirmado en `glm-cuentas-360x800-letra2-noche-tarjetas.png` (UID largo: botón debajo; UID corto: al lado). Es el comportamiento que `DESIGN.md` 13.14 declara; nada recortado ni desbordado. |
| 5 | Los diálogos no llevan ancho propio: usan el de Material 3 | **Aceptable.** Es el estándar M3 y en `360×800` y `1366×690` el diálogo «Autorizar cuenta» respeta márgenes y sin desbordes (captura revisada). Nada que corregir. |

**Conclusión sobre supuestos:** ninguno esconde un bug P1/P2; los 5 son comportamientos
aceptables (dos de ellos ya documentados por diseño) y uno merece observación P3.

## 8. Hallazgos

- **P1:** ninguno.
- **P2:** ninguno.
- **P3-1 (aviso + pantalla bloqueada simultáneos):** cuando a un administrador lo desactiva
  otro mientras está en «Administrar cuentas», ve el estado bloqueado y además el aviso D6 del
  messenger raíz. Ambos mensajes son verídicos y el botón «Volver» funciona (U6); si se
  quisiera evitar el doble mensaje bastaría suprimir el aviso cuando la ruta superior es la de
  administración, pero no es necesario: la información no se contradice.
- **P3-2 (límite declarado del modelo):** por reglas, un administrador activo **puede** editar
  su propio documento conservando `active/office/admin` (es la edición legítima del nombre) y
  no existe por REST una forma de distinguir «crear el propio UID» de esa edición — la guardia
  de no pisar el propio UID vive en el cliente y está verificada (R9 de mi sonda y la prueba de
  la entrega). Es el mismo límite que el informe declara en 3.4; sin acción.
- **P3-3 (higiene del registro de la entrega):** el apartado «Proceso» del informe declara
  ventanas de Flutter intermedias sin sus líneas `SEMÁFORO:` de apertura/cierre. Es una falta
  de registro, no de ejecución (no hubo dos comandos de Flutter a la vez); se anota para que
  las siguientes entregas anuncien todas las ventanas.

## 9. Lo que no se probó (y queda fuera de esta aceptación)

- El Honor, la MSIX instalada, la Web publicada, `%LOCALAPPDATA%\BayStream` y Firebase de
  producción (`baystream-privado`): prohibidos para esta sesión.
- El transporte real de listeners del SDK (gRPC/web) contra el emulador: el REST del emulador
  no expone `:listen`; la entrega en vivo al cliente quedó cubierta con las pruebas Dart sobre
  la nube falsa de T-129 (incluida la cancelación inmediata) y con lecturas inmediatas tras
  cada escritura (23 ms).
- El bootstrap real de Carlos en Firebase Console (escribir `admin: true` a su propio
  documento); la sonda lo modeló con la semilla del administrador en el emulador.
- `flutter test --platform chrome`, mediciones H5 y pruebas con el corpus BAPLIE: fuera del
  alcance de esta entrega (sin piezas nuevas de lectura BAPLIE).
- Lectores de pantalla y teclado físico (las pautas de accesibilidad ya miden tamaños de toque
  y contraste en la suite de la entrega).

## 10. Registros y evidencia (todo en `build/t149/glm-e2/`, fuera de Git)

| Registro | Ruta |
|---|---|
| Paso 0: log y show | `paso0-gitlog.txt`, `paso0-showstat.txt` |
| Paso 0: SHA-256 de protegidos | `paso0-sha256.txt` |
| Paso 0: `// ignore:` y `SnackBar(` | `paso0-snackbar.txt` |
| Copia limpia de HEAD | `pubget-limpia.txt`, `analyze-limpia.txt`, `suite-limpia.txt`, `intactas.txt`, `protegidas-limpia.txt`, `protegidas-lista.txt`, `corrida-limpia.sh` |
| Emulador | `emulador/sonda_dos_equipos_t149.mjs`, `emulador/sonda-log.txt`, `emulador/ventana-emulador.txt`, `emulador/emulador-salida.log`, `emulador/emulador-error.log` (0 bytes), `emulador/corrida-sonda.ps1`, `emulador/repro_mov.mjs`, `emulador/repro_secuencia.mjs`, `emulador/repro-mov-log.txt` |
| Pruebas rojas | `rojas/t149_glm_roja_test.dart`, `rojas/roja-portable.txt`, `rojas/roja-test-completo.txt`, `rojas/pubget-base.txt` |
| Sonda profunda | `sondas/t149_glm_sonda_test.dart`, `sondas/sonda-log.txt` (+23), `sondas/t149_glm_capturas_test.dart`, `sondas/capturas-log.txt` |
| Capturas | `capturas/*.png` (18: 4 «Nube y cuenta», 12 «Administrar cuentas» con tarjetas, 2 «Autorizar cuenta») |

---

## Bloque de Git para Carlos

```powershell
git add -- docs/t149/entrega2/aceptacion-glm.md
git commit -m "Sprint 4: aceptacion independiente de GLM para entrega 2 de T-149 (PASA)"
git push
```

*(Solo el informe: `build/t149/glm-e2/` queda fuera de Git; no cambian `pubspec.yaml` ni
`pubspec.lock`; nada de `lib/`, `test/`, `tool/` ni otros `docs/`.)*

## Resumen en 3 líneas

1. **PASA**: la entrega 2 de T-149 (`8256c6e`) cumple D1–D7 y las guardias de `10.181`; 16
   rutas exactas, protegidos y congelados con SHA intactos, cero `// ignore:` y avisos solo por
   `avisoDelViaje`.
2. Verificaciones: `analyze` en cero y suite **`+2665`** en copia limpia, protegidas `+174`,
   sonda independiente **`+23`**, emulador con reglas propuestas **31/31** (paridad de
   `documentFor`, dos equipos en vivo con desactivación al instante, anti-bloqueo), rojas
   contra `1c5d925` confirmadas y **18 capturas** propias sin recortes.
3. Sin hallazgos P1/P2; 3 observaciones P3 (aviso + bloqueo simultáneos, límite declarado del
   propio UID, higiene de `SEMÁFORO:` en la entrega). Piso sugerido: **2665**; las reglas
   siguen sin publicarse hasta que Carlos lo ordene.

---

**Mensaje para Yov**

Yov: GLM (`GLM-5.3-Flash` en ZCode) aceptó la entrega 2 de T-149 / RF-035 (`8256c6e`, sobre
`1c5d925`) el 4-dic entre las 15:24 y las 15:49 (-0600), con dictamen **PASA**
(`docs/t149/entrega2/aceptacion-glm.md`, evidencia en `build/t149/glm-e2/` de
`baystream-qa-r4`):

- **Alcance y huella:** 16 rutas exactas (7 nuevas, 9 modificadas); `pubspec.*`, `lib/main.dart`,
  congelados H5, `firestore.rules`, las propuestas T-130 y T-149 y las pruebas protegidas
  (`t79_cloud_page`, `t114_tema_cache`, `t114_candidata_correccion2/3`, `t114_paquete`,
  `t115_port_colors`, `t131_*`) con SHA-256 intactos; cero `// ignore:` nuevos y los 4
  `showSnackBar(` de los archivos nuevos pasan por `avisoDelViaje`
  (`account_admin_page.dart:335,352,359` y `aviso_de_la_desactivacion.dart:55`).
- **Copia limpia de HEAD:** `flutter analyze --no-pub` en cero (`No issues found!`) y suite
  completa **`+2665: All tests passed!`** (2617 + 48, 0 omitidas, 0 fallidas) en una sola
  corrida, más las 9 protegidas corridas juntas (`+174`) y el grupo nuevo `t149_account_admin`
  en verde.
- **Prueba pendiente de la entrega (dos equipos contra el emulador local, `demo-t149`, puerto
  8287, reglas propuestas):** sonda independiente **31 de 31**: paridad exacta de los 6 campos
  de `documentFor` al crear, actualizar y normalizar una legacy de 3 campos; A admin autoriza a
  B oficina y a C segundo admin; B lee lo suyo, `config/port_colors` y opera en `operations/`;
  al desactivar a B, su primera lectura ya ve `active: false` (23 ms) y la nube le niega 403
  `port_colors`, su operación y movimientos (sigue leyendo su propio documento); al reactivar,
  todo vuelve; A no puede desactivarse/degradarse (3 ejes) ni B escalar; `emulador-error.log`
  en 0 bytes. Nota de instrumento: el emulador REST no soporta `:listen`; la entrega en vivo se
  verificó con lectura inmediata y queda cubierta por las pruebas Dart del cliente (T-129 fake).
- **Rojas contra `1c5d925`:** el test de la entrega completo no compila en la base (los 5
  archivos de `lib/` nuevos no existen), y la prueba portable da el rojo exacto
  (`CloudPage` sin `admin-accounts-button`, `Found 0 widgets`) con el verde en HEAD.
- **Sonda profunda independiente `+23`:** carrera de `watchAccounts` con mirones simultáneos y
  tardío, error y reintento, cancelación en vivo al perder `isAdmin`/`authorized`, no pisar UID,
  no actualizar inexistente, normalización de legacy, guardias contra sí mismo, `dispose()` sin
  fugas; `fromJson` de `1.0.4`, degradación en `copyWith` y documento `dock+admin` leído sin
  privilegio; entrada solo de administrador, filtros y conteo, «Tu cuenta» protegida,
  confirmación reforzada, diálogo de Spark, bloqueo en vivo con «Volver» y el aviso D6 una sola
  vez (en viaje y en inicio, sin noticias falsas). **18 capturas** propias con fuentes reales,
  0 recortes (letra 2.0 incluida).
- **Los 5 supuestos del apartado 4:** ninguno esconde P1/P2; todos aceptables, con una
  observación P3 (aviso D6 + pantalla bloqueada simultáneos, verídicos y complementarios),
  más el límite ya declarado del propio UID y la higiene de `SEMÁFORO:` en la entrega
  (P3). **Sin hallazgos P1 ni P2.**
- **Nota de despliegue:** `docs/T149-firestore.rules.propuesta` sigue sin publicarse en Firebase
  Console; con esta aceptación, ambas entregas del Bloque 2 quedan aceptadas y las reglas ya
  pueden publicarse antes de la candidata `1.0.5+14`, cuando Carlos lo ordene.

**El piso de `sprint-4` queda en 2665.**

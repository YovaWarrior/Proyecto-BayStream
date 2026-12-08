# BayStream · Sprint 4 — instrucciones de implementación

**Abierto:** 21-oct-2026 · rama **`sprint-4`**, en su propia carpeta (`C:\Proyectos\baystream-rediseno`, un worktree de `master` en `063d2ae`: el código de `v3.0` más los documentos del cierre).
**Alcance hoy:** el rediseño visual (T-114). El resto del sprint (la tabla de pendientes de 10.91 de `SPRINT-3.md`, los «no cumple» de los RNF, T-87, el pentest de `docs/PENTEST-PLAN.md` y las observaciones de T-98, T-99 y T-111) se planifica después de la entrega del 24-oct y del piloto.

Este archivo es la fuente de verdad del Sprint 4. `SPRINT-3.md` queda como bitácora cerrada (decisiones 10.1 … 10.113) y se conserva. Los acuerdos permanentes están en `AGENTS.md`.

---

## 2. Restricciones duras

**Siguen vigentes las de la sección 2 de `SPRINT-3.md`** (archivos congelados, Firebase, datos reales, pruebas, arquitectura, dependencias, convenciones, Git y consolas, un carril de `lib/` a la vez), con estos cambios:

- **Dos carpetas, dos ramas.** El Sprint 4 trabaja en `C:\Proyectos\baystream-rediseno`, rama `sprint-4`. La carpeta de siempre, `C:\Proyectos\proyecto-baystream`, se queda en `sprint-3` con `v3.0`, para el piloto y para cualquier arreglo urgente. Ningún agente del rediseño trabaja en ella, y ningún otro agente trabaja en la del rediseño.
- **Pruebas:** el piso es **1063** y solo sube; `analyze` en cero, sin `// ignore:`.
- **Commits:** empiezan con «Sprint 4:».
- **Clientes del rediseño:** compilaciones aparte con el namespace `r4`. No se tocan las apps instaladas (el MSIX 3.0.0.0 y la de Play en el Honor), «PRUEBA T-105» ni `C:\Proyectos\baystream-demo17\`.
- **Fuente empaquetada:** se autoriza como asset (no es una dependencia), con su licencia y su procedencia, como `web/fonts/`. Carlos aprueba la familia al elegir la dirección de la Fase 1 (10.2).
- **Dependencias nuevas:** ninguna sin la autorización de Carlos. `shadcn_flutter` y `go_router` no se adoptan por defecto (10.1).

---

## 5. Las tareas

### T-114 · Rediseño visual completo

**Lo hace** Timonel (Claude Code, Fable 5.1) en un chat propio, en la carpeta del rediseño. **Lo acepta** Codex, por fase y por pantalla. **Carlos** elige la dirección; **Yov** revisa cada fase.

**El objetivo.** Que la interfaz sea intuitiva y de impacto (el tutor la vio pobre el 17-oct, 10.80 de `SPRINT-3.md`), sin tocar la lógica, y que en el camino se muevan los RNF que no cumplen por la interfaz:
- RNF-002: la primera visualización, de 6 pasos a 3 (10.2);
- RNF-003: ningún texto cortado ni tapado a 360 y 600 dp con letra 1.0, 1.45 y 2.0;
- RNF-001 y RNF-007, en lo que es de la interfaz: la Lista y la rejilla con construcción perezosa, medidas antes y después con los instrumentos de T-99;
- los pendientes de interfaz de 10.91 y de T-111;
- sin retroceder en T-112: idioma 100 %, Material 3 sin excepciones y 218/218 mensajes con causa y acción.

**El alcance.** La capa de presentación (`lib/features/vessel/presentation/**`), el tema en `lib/core/app.dart` y lo nuevo en `lib/core/design/`. `domain/` y `data/` no se tocan: un cambio de comportamiento se propone y espera decisión. Material 3 se queda como base.

**Las fases.**
0. **Inventario**, sin código. Entregada (10.2).
1. **Dirección**, sin tocar `lib/`: `DESIGN.md` con dos direcciones (paleta, tipografía, tokens, movimiento, reglas de texto), wireframes en ASCII de las cinco pantallas clave a 360 dp y a 1920 px, y cómo resuelve cada una los objetivos. Termina en «ALTO: Carlos elige».
2. **Fundación:** tokens, tema claro y oscuro, `ThemeExtension` semántica y biblioteca de componentes, cada uno con vista previa, documentación y prueba (incluidas las de accesibilidad con `meetsGuideline`). Ninguna pantalla cambia. La acepta Codex.
3. **Pantallas, una por entrega:** inicio, plano por bahía (con los modos de carga y descarga), avance en la oficina y estadísticas; después, las demás. Cada una con capturas del antes y del después en los tres clientes, las pruebas, `analyze`, la auditoría de `flutter-ui` y los censos de T-112. La acepta Codex antes de la siguiente.

**Terminada cuando** las cinco pantallas clave y las demás pasaron la Fase 3, la auditoría de `flutter-ui` queda en cero críticos y cero avisos en `presentation/` y `core/`, el piso sube, y RNF-002 y RNF-003 se vuelven a medir.

**El informe:** `docs/REDISENO-RESULTADOS.md`, una sección por fase; las capturas sintéticas en `docs/rediseno/`.

---

## 10. Decisiones tomadas durante el sprint

### 10.1 · Apertura del Sprint 4 con el rediseño visual (21-oct)

**Carlos abre el rediseño la noche del 21-oct,** con el Sprint 3 cerrado y desplegado (10.113 de `SPRINT-3.md`).
- La carpeta y la rama: `C:\Proyectos\baystream-rediseno`, `sprint-4`, desde `origin/master` (`063d2ae`), ya en GitHub.
- **El encargo:** a Timonel en un chat de Fable 5.1, con el prompt que redactaron Carlos y Yov (en el proyecto de Claude, `claude/BayStream_Rediseno_Prompt_Fable.md`). Esfuerzo Max en las Fases 0 y 1, y Ultracode desde la Fase 2.
- **Las skills:** el catálogo global de Carlos. `shadcn-flutter` queda solo como referencia estética, porque es una dependencia nueva y saca la app de Material 3, que RNF-002 mide. GoRouter tampoco va por defecto. Las de React y Vercel no aplican.
- **Los MCP** `flutter-mcp` y `maestro` cuentan en el semáforo como cualquier comando de Flutter. `maestro` trabaja en el emulador; en el Honor, solo con el permiso de Carlos.

### 10.2 · La Fase 0 del rediseño, revisada · Las decisiones para la Fase 1 (21-oct)

**La Fase 0** (Timonel, ≈ 0.4 h, sin tocar `lib/`) está en `docs/REDISENO-RESULTADOS.md`:
- el mapa de 19 pantallas y 9 recorridos, con las 103 capturas del manual;
- los problemas por pantalla, con archivo y línea;
- el inventario de lo escrito a mano: 28 colores, 46 tamaños de letra, 84 estilos, diez radios, y tres letras distintas según el cliente (Segoe UI, Roboto y Roboto con Noto);
- la auditoría de `flutter-ui` como línea base: 18 críticos, 74 avisos y 19 informativos, con cuatro falsos positivos identificados;
- seis causas de raíz, todas en la capa de presentación.

**Yov la revisó** y comprobó tres afirmaciones en el código: el límite obligatorio (`_limitResolved`, `vessel_geometry_page.dart:213`), el `shrinkWrap` de la Lista y de Estadísticas, y el `animateTo(1)` que ya existe en `vessel_overview_page.dart`. Coinciden. **La Fase 0 se acepta.**

**Carlos decide (21-oct, 22:35):**
1. **La primera visualización: ver primero, confirmar después.**
   - El plano abre de una vez con el perfil que propone el archivo: abrir la app, «Seleccionar archivo» y elegirlo son los 3 pasos.
   - Para **operar** (descargar, cargar, publicar) primero se confirman la escala y el límite de apilamiento. Mientras no se confirmen, hay un aviso visible, con la escala propuesta a la vista, y el peso por pila sale «sin evaluar».
   - «No lo tengo» no se marca por omisión: el planificador tiene que ver que el límite no se declaró.
   - El hallazgo 5 del manual (la llegada propone el puerto de salida como escala) hace que la confirmación de la escala importe: el aviso la muestra antes de operar.
   - **El límite de la tarea:** en la Fase 1, Timonel diseña el flujo y anota qué capas toca. Si cabe en la presentación (páginas, widgets y providers), entra en la pantalla de inicio de la Fase 3. Si exige tocar `domain/` o `data/`, se detiene, y Yov escribe una tarea aparte (T-115) para un programador, que acepta Codex.
2. **El color del plano: por destino o por tipo de vacío, con selector.** Como en el plano impreso, que a veces se colorea por el puerto de destino de la carga y a veces por el tipo de vacío (aclaración de Carlos, 22:37). Un control «Colorear por» ofrece:
   - el puerto de destino (descarga);
   - el tipo de vacío (el tamaño y tipo ISO, como los grupos de vacíos del caso MAGELLAN STAR);
   - el estado de la operación (pendiente, hecho, cancelado).
   Cada vista lleva su leyenda. El mismo puerto o tipo tiene el mismo color en la oficina y en el muelle, y en todos los viajes. El color nunca es la única señal: la celda lleva también el código. La Fase 1 propone la paleta categórica (con contraste AA en claro y en oscuro) y qué vista abre por omisión en cada modo.

**Yov decide el resto de 0.9:**
- **(a) Al confirmar, se abre la pestaña «Plano».** El botón dice «Confirmar y ver el plano», así que lo que hoy hace es un defecto (hallazgo 1 del manual). Con el punto 1, queda dentro del flujo nuevo.
- **(c) Los viajes recientes, en el inicio.** Solo presentación. Con perfil, la primera visualización queda en dos toques.
- **(e) La entrada a la matriz de segregación, desde «Alertas de estiba».** Solo navegación (10.89 de `SPRINT-3.md`).
- **(f) La fuente empaquetada:** autorizada como asset (sección 2). La Fase 1 propone la familia, con licencia OFL o equivalente, cifras tabulares y cobertura de `· ‑ … × •`. Las flechas y los triángulos (`▲ ▼ → ↔`) pasan a iconos.
- **(g) Una sola hoja de detalle del contenedor y una sola unidad de peso.** En pantalla, toneladas con un decimal y un espacio («28.7 t»). La hoja de detalle muestra además los kilos exactos del VGM.
- **El conductor de T-99** (`tool/t99_conductor.dart`) y los instrumentos de T-98 se actualizan antes de volver a medir, y el cambio se declara.
- **Los MCP que no conectan** no bloquean: las Fases 2 y 3 van por la CLI con el semáforo de Carlos. Carlos los revisa cuando pueda.
- **Los tres archivos de `windows/flutter/`** con cambios de fin de línea no son del rediseño y no se versionan.

**Siguiente:** Timonel hace la Fase 1 y se detiene en «ALTO: Carlos elige». Yov revisa `DESIGN.md` antes de que Carlos elija.

La siguiente decisión es la **10.3**.

### 10.3 · Los MCP de Flutter y de Maestro, conectados (21-oct, 22:53)

Carlos los dejó funcionando en su configuración de usuario de Claude Code (`claude mcp list`: los dos «Connected»):
- **flutter-mcp:** `cmd /c dart mcp-server`, el servidor que trae el propio Dart 3.10.8. Fallaba porque en Windows `dart` es un `.bat` y Claude Code no lo arranca directamente.
- **maestro:** Maestro 2.11.0 en `C:\maestro`, con Java 21 (Temurin). Se registra con la ruta completa, su propio `JAVA_HOME` y las variables que apagan las estadísticas y el aviso de «Analyze with AI», para que no ensucien el canal del MCP. El `JAVA_HOME` del sistema no se tocó, así que Flutter sigue compilando Android con su Java de siempre.
- **Una trampa de PowerShell:** se come el `--` de `claude mcp add`. Las variables van antes del nombre, como `"--env=CLAVE=valor"`, y sin `--`.
- **Las reglas de 10.1 siguen:** cada compilación o arranque de la app desde estos MCP cuenta en el semáforo, y Maestro instala su controlador en el dispositivo la primera vez, así que trabaja en el emulador; en el Honor, solo con el permiso de Carlos.
- Una sesión de Claude Code abierta antes de esto los toma con `/mcp` y «reconectar».

La siguiente decisión es la **10.4**.

### 10.4 · La Fase 1 del rediseño, revisada · Carlos elige la dirección A con la barra de operación de B (21-oct, 23:20)

**La Fase 1** (Timonel, commit `8c999ec`): `DESIGN.md` con dos direcciones completas, A «Plano de a bordo» y B «Consola de muelle»; lo que comparten (los roles semánticos, la paleta categórica y «Colorear por»); el flujo «ver primero, confirmar después» con la tabla de capas; la navegación adaptable, y 20 wireframes. El contraste se verificó con `tool/rediseno_contraste.py` (`docs/rediseno/fase1/contraste.md`, 0 pares bajos).

**Yov la revisó:**
- **El flujo cabe en la presentación.** Comprobado en el código: `_publish` (`vessel_providers.dart:312`) es la única escritura; los validadores de peso por pila y de tomas no evalúan sin `publishedProfile`, y `activeOperationProvider` (`sync_providers.dart:41`) devuelve nulo sin escala. **No hace falta T-115.**
- **El contraste cuadra:** Yov recalculó once pares a mano y coinciden con el informe.
- **Cinco correcciones, que entran en la Fase 2:**
  1. La celda del muelle de A medía 56×44, por debajo del mínimo de 48 dp que el mismo documento fija para tocar. Pasa a 56×48 como mínimo.
  2. **«Sin evaluar» se dice, no se deja en blanco.** Sin perfil confirmado, los validadores devuelven una lista vacía. Ninguna pantalla puede mostrar eso como «sin alertas»: el peso por pila y las tomas dicen «sin evaluar hasta confirmar el perfil», con su icono.
  3. **En el plano sin confirmar no se exporta** (PDF, CSV ni JSON), para que no circule un documento con una escala y un límite sin confirmar. Exportar cuenta como operar.
  4. Los wireframes usaban el nombre real del buque del caso de campo. Pasan a nombres sintéticos (2.4 de `SPRINT-3.md`).
  5. **La asignación del color por cálculo choca mucho:** con 12 tonos y 6 puertos en un viaje, dos coinciden el 78 % de las veces; con 24, el 49 %. Se cambia por una tabla fija (abajo).
- **Una regla que falta escribir:** cuándo un viaje con perfil guardado abre publicado sin pasar por el previo. Tiene que ser estricto, por el hallazgo 5 del manual: el perfil cubre la carga **y** la escala propuesta coincide con la última confirmada para ese buque. Si no, abre en previo.

**Carlos decide (23:15 a 23:20):**
1. **La dirección A, «Plano de a bordo», con la barra de operación de B en el muelle.** Carlos preguntó cuál tiene más impacto. Yov respondió que la B a primera vista, y la A en lo que dura: es inconfundible (la silueta del buque como selector y la rejilla como la hoja impresa) y es lo que pidió el tutor, que la app sea más intuitiva.
2. **La letra:** IBM Plex Sans y Plex Mono, más **Plex Sans Condensed** para el código de la celda.
3. **El código del puerto en la celda, con sus 5 letras** (USHOU, GTSTC), como en el plano impreso. Por eso la celda usa la condensada.
4. **La paleta: una tabla fija y 24 tonos** (los 12 de la Fase 1 en dos luminosidades). Timonel propone la tabla con los puertos de destino y los tipos ISO de vacío que salen en el corpus: **solo los códigos**, sin cuentas ni viajes. Carlos la confirma o le agrega puertos antes de que entre al código. Lo que no esté en la tabla usa el cálculo, y si choca dentro del viaje, la leyenda y el código escrito lo separan.
5. **La barra inferior del teléfono:** Plano, Lista, Avance, Estadísticas y Más, como la propuso Timonel. Alertas va en «Más», y el botón «Más» lleva un contador cuando hay alertas, para que nunca queden escondidas.

**Yov decide:**
- **La descarga sigue con un solo toque y «Deshacer»,** como hoy (T-75). Se repite cien veces por turno y ya se probó en campo.
- **La vista por omisión de «Colorear por»,** la que propuso Timonel: el destino al mirar el plano; el tipo de vacío en número de orden y en carga; el estado en la descarga.
- **La cobertura de glifos** se comprueba con los TTF al empaquetar. Lo que falte (quizá el U+2011 de «re‑estiba») sale de Roboto, que ya está empaquetada, con `fontFamilyFallback` en el tema.

**Siguiente:** Timonel reduce `DESIGN.md` a la dirección elegida, con estas decisiones y correcciones, y hace la Fase 2 (fundación) con el esfuerzo en Ultracode. Codex la acepta.

La siguiente decisión es la **10.5**.

### 10.5 · La Fase 2 del rediseño, entregada: la fundación · Las tablas de color, para Carlos (22-oct)

**Timonel entregó la Fase 2** (≈ 0.8 h, la noche del 21-oct). Ninguna pantalla cambia:
- **`DESIGN.md`** queda solo con la dirección A y todo lo de 10.4: la celda del muelle de 56×48, «sin evaluar hasta confirmar el perfil», sin exportar en el previo, buques sintéticos y la regla estricta de publicación directa (7.2).
- **`lib/core/design/`** (18 archivos nuevos): la paleta, la tipografía, las medidas, trece roles semánticos, las 24 ranuras categóricas con FNV-1a, los formatos, el movimiento, el tema claro y oscuro con densidad de oficina o de muelle, y ocho componentes, cada uno con su vista previa, su documentación y su prueba.
- **Las fuentes:** siete TTF de IBM Plex (Sans, Sans Condensed y Mono) en `assets/fonts/plex/`, 1.26 MB, con su licencia OFL 1.1 y un `provenance.json` con la URL, el commit de IBM y el SHA-256 de cada una. fontTools comprobó la cobertura: traen `· ‑ … × •` y el español completo; faltan `▲ ▼`, que pasan a iconos. Roboto queda de respaldo.
- **`pubspec.yaml`** suma solo el bloque `fonts:`; `pubspec.lock` no cambia.
- **Pruebas: 1126/1126** (1063 + 63, ninguna omitida), con las tres pautas de accesibilidad de Flutter. El contraste da 0 pares bajos. La auditoría de `flutter-ui` no tiene críticos nuevos; los avisos nuevos son los hexadecimales de los dos archivos de tokens, que son la única fuente de color.
- **Un defecto real que encontró una prueba:** 28 650 kg salían como «28.6 t» por el redondeo binario de `toStringAsFixed`. El formato nuevo redondea la décima hacia arriba.
- **El tema todavía no se conecta** en `lib/core/app.dart`, a propósito: se conecta con la primera pantalla de la Fase 3, para comparar las capturas del antes y del después.

**Yov la revisó** contra los archivos: la licencia y la procedencia de las fuentes, el bloque `fonts:`, el formato de toneladas y la regla de publicación directa. Coinciden con el informe.

**Un aviso de `analyze` que no es del rediseño.** `tool/t100_sintetico.dart:21` tiene un `import 'dart:convert'` sin uso desde `f7e38a3` (T-100, el manual, 21-oct). Entró después de los commits de cierre: `sprint3-cierre` y `sprint3-cierre-2` sí daban cero, y es lo que dice el documento del Incremento 3. `v3.0` lleva ese aviso en `tool/`, no en `lib/`. **Yov autoriza quitar esa línea** en `sprint-4`: lo hace Timonel al empezar la Fase 3, para que `analyze` vuelva a cero absoluto.

**Las tablas fijas de color (5.3 de `DESIGN.md`) esperan a Carlos.** Timonel las sacó del corpus, solo los códigos:
- **16 puertos de destino:** JMKIN, USHOU, GTSTC, JMKCT, PAMIT, COSPC, JMKWL, PACCT, GTPBR, USPEF, PAONX, VEPBL, VELAG, COCTG, USMSY y XXVSL.
- **13 tipos ISO de vacío:** 45G1, 22G1, 45G0, L5G1, 45R1, 42G1, 42U1, 42P3, L5G0, 22K2, 22U1, 22T1 y 45R8.
- **`XXVSL` no es un UN/LOCODE real** (`XX` no es un país). Probablemente es un marcador del corpus. Yov propone sacarlo de la tabla, salvo que Carlos sepa qué es.
- **Carlos confirma** la lista, quita lo que sobre y agrega los puertos frecuentes de COMAR que falten. Las 24 ranuras dan para 8 puertos más. El orden importa poco: las ranuras 0 a 11 son tonos suaves y las 12 a 23, intensos.

**Siguiente:**
1. Carlos versiona la Fase 2.
2. Carlos confirma las tablas.
3. Codex acepta la Fase 2 en una copia limpia: `C:\Proyectos\baystream-qa-r4`, un worktree aparte, porque en la carpeta del rediseño solo trabaja Timonel.
4. Después, la Fase 3, que empieza por el inicio.

La siguiente decisión es la **10.6**.

### 10.6 · Las tablas de color, confirmadas · Las ranuras libres las asigna la oficina (nace T-115) (22-oct, 10:39)

**Carlos confirma las tablas fijas de 10.5, con un cambio:** las ranuras que quedan libres no se dejan solo al cálculo; la oficina decide a mano qué puerto va en cada una.
- **Puertos fijos (15):** JMKIN, USHOU, GTSTC, JMKCT, PAMIT, COSPC, JMKWL, PACCT, GTPBR, USPEF, PAONX, VEPBL, VELAG, COCTG y USMSY. `XXVSL` sale, porque no es un UN/LOCODE (10.5).
- **Tipos de vacío fijos (13):** los de 10.5, sin cambios.
- **Quedan 9 ranuras libres de puertos (15 a 23).** La oficina asigna en ellas los puertos que maneje seguido. Lo que no esté ni en la tabla fija ni en las asignadas usa el cálculo, como antes.

**Por qué es una tarea aparte y no parte del rediseño.** La regla de 10.2 exige que un puerto tenga el mismo color en la oficina y en el muelle. Si la oficina asigna un color, la asignación tiene que viajar al muelle: se guarda en Firestore y en la copia local del dispositivo, y eso toca `data/` y las reglas de Firestore. El rediseño solo toca la presentación.

**Nace T-115 · Colores de puerto asignados por la oficina** (≈ 3 h; la hace un programador, la acepta otro; la ficha completa la escribe Yov al programarla):
- **Dónde vive:** un documento de configuración en Firestore. Lo leen todas las cuentas autorizadas y lo escribe solo el rol de oficina. Hay copia local para trabajar sin red. Cambia `firestore.rules`: lo publica Carlos desde la consola, después de la batería del emulador.
- **Qué ve la oficina:** en Parámetros, las 9 ranuras libres con su color de muestra. A cada una le asigna un puerto con sus 5 letras, validado como UN/LOCODE (con la lista de UNECE, que también resuelve el `ZZZZZ` de 10.92 de `SPRINT-3.md`). También puede liberar una ranura. Los 15 puertos fijos no se reasignan.
- **Qué ve el muelle:** los mismos colores, que llegan por la sincronización como el resto de la operación.
- **Sin cuenta:** solo la tabla fija y el cálculo.
- **Cómo se engancha al rediseño:** la Fase 2 ya deja la tabla como un parámetro del tema (`tablaFija`). T-115 aporta un provider que junta la tabla fija con las asignaciones de la oficina, y la Fase 3 no cambia.

**Para el rediseño:** Timonel pone las tablas fijas confirmadas en el tema al empezar la Fase 3, y `DESIGN.md` 5.3 anota las 9 ranuras de la oficina (T-115).

La siguiente decisión es la **10.7**.

### 10.7 · La Fase 2 no pasa la aceptación: dos defectos de `BsCelda` · La corrección, antes de la Fase 3 (22-oct, 11:00)

**Codex aceptó la Fase 2 con dictamen NO PASA** (`docs/rediseno/fase2/aceptacion-codex.md`, sobre `8c591c8`, en la copia limpia `C:\Proyectos\baystream-qa-r4`).
- **Lo que pasa:**
  - el alcance: 38 archivos exactos;
  - la suite: 1126/1126, sin omitidas, y `analyze` solo con el aviso de T-100;
  - las siete fuentes: idénticas al origen de IBM, descargadas y comparadas byte a byte, con su licencia;
  - los tokens, el contraste de los colores opacos, los formatos y las ranuras FNV-1a (recalculados por su cuenta);
  - la Web sin conexión: `t92_verify` en verde, con las Plex servidas desde el sitio.
- **H1, el defecto que bloquea: la celda atenuada no cumple el contraste.** Con `atenuada: true` (lo que «Resaltar» usa para lo que no coincide), el alfa de 0.35 cae también sobre el texto. El código de la celda queda en **2.08:1 en claro y 2.89:1 en oscuro**, frente a 4.5:1, y la celda sigue siendo tocable.
  - **Peor:** la prueba de accesibilidad lo da por bueno. La celda expone una etiqueta accesible distinta del texto dibujado, así que `textContrastGuideline` no encuentra el código y no lo mide. Las pruebas de contraste de la celda daban una seguridad falsa.
- **H2: la segunda línea de 10 sp se dibuja también en el muelle.** `DESIGN.md` 4.2 la reserva para la oficina con zoom de 100 % o más.
- **O1, la auditoría:** los 161 avisos nuevos son 128 en `bs_colores_semanticos.dart`, 32 en `bs_paleta.dart` y 1 de movimiento reducido (`bs_movimiento.dart:36`, un falso positivo, porque es el interruptor de accesibilidad). El informe de Timonel los atribuía a un solo archivo. Corrige también la frase de 10.5, que olvidó el aviso de movimiento.
- **Una observación:** la compilación Web avisa que falta la familia `CupertinoIcons`. Está por confirmar si viene de antes; se revisa en la Fase 3.

**Yov acepta el dictamen.** Los dos hallazgos están bien reproducidos, y H1 importa más de lo que parece: era un hueco en la forma de probar el contraste, no solo un color.

**La corrección (Timonel, antes de la Fase 3):**
1. **Atenuar sin perder la lectura.** La celda atenuada baja el relleno y el contorno, pero el código queda en una tinta que cumple **4.5:1 sobre el color ya compuesto**, y el contorno, **3:1**. Esto vale para todos los estados de la celda (normal, atenuada, cancelada, de paso, reservada y en movimiento), en claro y en oscuro, y en las dos densidades. No se quita la etiqueta accesible para hacer pasar la prueba.
2. **Una prueba que mida lo que se dibuja.** Para cada estado y tema, calcula con `Color.alphaBlend` el color del texto y del fondo tal como se componen sobre el papel, y exige 4.5:1 y 3:1. No depende de `textContrastGuideline`. Las pruebas de Codex de `diagnostico_test.dart` sirven de punto de partida.
3. **La segunda línea, solo en la oficina.** `BsCelda` la oculta en la densidad de muelle, aunque se la pasen, y en la oficina la muestra solo con zoom de 100 % o más, con un parámetro de zoom explícito. Se ajustan la vista previa y las pruebas.
4. **Las tablas fijas de 10.6, en el tema:** los 15 puertos y los 13 tipos de vacío, con su prueba. `DESIGN.md` 5.3 anota las 9 ranuras de la oficina (T-115) y quita `XXVSL`.
5. **El aviso de T-100:** se borra el `import 'dart:convert'` sin uso de `tool/t100_sintetico.dart` (autorizado en 10.5), para que `analyze` quede en cero absoluto.
6. **El informe:** se corrige el reparto de los avisos de la auditoría (O1).

**Después:** Carlos versiona la corrección y pone la copia limpia en el commit nuevo, y Codex vuelve a aceptar. Basta con repetir los puntos 2, 4, 5, 8 y 10, más los dos hallazgos, con sus pruebas de diagnóstico.

La siguiente decisión es la **10.8**.

### 10.8 · La corrección de la Fase 2, entregada: la prueba nueva encontró dos defectos más (22-oct, 11:40)

**Timonel corrigió lo de 10.7** (≈ 0.6 h; sección «Fase 2 · Corrección» del informe). Ninguna pantalla cambia:
- **H1, la celda atenuada:** ya no pone alfa en el texto. El relleno baja al 35 %, compuesto sobre el papel y opaco; el código va en tinta suave y el contorno en línea fuerte. Vale para todos los estados, en claro y en oscuro, y en las dos densidades. La etiqueta accesible se conserva.
- **La prueba que mide lo que se dibuja** (`test/t114_celda_contraste_test.dart`): compone con `Color.alphaBlend` el relleno sobre el fondo, y el texto, los iconos y el contorno sobre el relleno. Son 75 estados, sobre papel, cubierta y bodega, en dos temas y dos densidades: 900 casos. Exige 4.5:1 al texto y 3:1 a iconos y contorno, sin depender de `textContrastGuideline`.
- **Esa prueba encontró dos defectos más, ya corregidos:**
  - la línea fuerte de la Fase 1 quedaba en 2.87:1 sobre el acero tenue de la bodega; el token pasa a `#6D809F` en claro y `#6983A3` en oscuro (Yov recalculó: 3.76 y 3.39 en claro; 4.65 y 3.44 en oscuro);
  - la insignia de carga especial no llegaba a 3:1 sobre los rellenos intensos en oscuro; ahora toma el primer color de su rol que llega a 3:1.
- **H2:** `BsCelda` recibe un `zoom` explícito. La segunda línea sale solo en la oficina, con zoom de 100 % o más, y si cabe con la escala de letra; en el muelle, nunca.
- **Las tablas de 10.6, en el tema por omisión:** 15 puertos sin `XXVSL` y 13 tipos; las ranuras 15 a 23 quedan para T-115.
- **El aviso de T-100,** quitado: `analyze` da **«No issues found»**.
- **El reparto de la auditoría,** corregido en el informe (128, 32 y 1).
- **Validaciones:** **1143/1143** (1126 + 17, ninguna omitida), el contraste con 0 pares bajos y la auditoría igual a la entrega. La celda de la oficina pasa de 52×44 a 52×48.

**Yov la revisó** contra el informe y `bs_celda.dart`, y recalculó la línea fuerte nueva. Que la prueba nueva encontrara dos defectos más confirma lo de 10.7: la forma de probar era el problema.

**Para la Fase 3, una condición que pasa a ser obligatoria.** El código de cinco letras con la letra del sistema a 2.0 no cabe en una celda de 52 o 56 dp, y se corta con elipsis (`DESIGN.md`, 12). Para RNF-003, un código cortado es un texto cortado. La rejilla del plano tiene que dimensionar la celda según la escala de letra: más ancha, con desplazamiento y zoom, pero con el código completo a 1.0, 1.45 y 2.0. Se comprueba con las capturas.

**Siguiente:** Carlos versiona la corrección y pone la copia limpia en el commit nuevo, y Codex vuelve a aceptar lo que tocó la corrección.

La siguiente decisión es la **10.9**.

### 10.9 · La Fase 2 del rediseño, terminada · La Fase 3 arranca por el inicio (22-oct, 12:15)

**Codex aceptó la corrección: ACEPTADA con observaciones** (`docs/rediseno/fase2/reaceptacion-codex.md`, sobre `5406e20`).
- **Pasa:** el alcance (17 archivos exactos); 1143/1143 y `analyze` limpio; la prueba compuesta (900 casos), más dos estados que Codex probó por su cuenta; la línea fuerte nueva sobre los cuatro fondos; las 144 combinaciones de insignias (la peor, 3.12:1); las 60 de la segunda línea; las tablas, iguales en Dart y en el script; y en T-100, solo la línea del `import`.
- **O1:** su diagnóstico de la primera ronda ya no compila con la firma nueva de `BsRol.atenuado`. Hizo una copia compatible, y pasa 10/10. No es un defecto del producto.
- **O2:** el contorno se exige 3:1 contra el fondo exterior, que es lo que delimita la celda. Hacia su propio relleno puede quedar por debajo (2.55:1 en «en movimiento» atenuada sobre la bodega en oscuro). **Yov acepta ese criterio:** es el de WCAG 1.4.11 para el borde de un componente.
- **O3:** que nada desborde a 2.0 no significa que el código de cinco letras se vea entero. Sigue siendo una obligación de la Fase 3 (10.8).
- **`CupertinoIcons`:** el aviso de la compilación Web también sale en `v3.0`. `lib/` no usa `CupertinoIcons` ni depende de `cupertino_icons`, así que es inofensivo, y se deja.

**T-114, Fase 2: Terminada.** El piso sube a **1143**, con `analyze` en cero absoluto.

**La Fase 3 arranca** con Timonel en Ultracode, una pantalla por entrega y Codex aceptando cada una. **La primera entrega es el inicio, con la primera visualización en tres pasos:**
- el tema conectado en `lib/core/app.dart`;
- el estado de previo («ver primero, confirmar después», `DESIGN.md` 7), con su banda, «sin evaluar hasta confirmar el perfil» y sin exportar;
- los recientes en el inicio, y la regla estricta de publicación directa;
- los instrumentos de T-98 y T-99 actualizados, y RNF-002 medido otra vez.

La navegación adaptable y el plano van en la entrega siguiente, salvo que Timonel justifique que el inicio no se puede entregar sin ellas.

La siguiente decisión es la **10.10**.

### 10.10 · Nace T-116: pruebas automatizadas para la exposición del curso (22-oct, 12:30)

**El encargo del curso.** Hay que exponer la automatización de pruebas aplicada al proyecto: elegir una herramienta distinta de las de los compañeros, explicar sus funciones y mostrar ejemplos de pruebas de requerimientos funcionales, de caja blanca y de interfaz, más un entregable de las pruebas. **Carlos elige el stack del propio proyecto:** `flutter_test`, `integration_test` y `fake_cloud_firestore`, más el emulador de Firebase, que el proyecto ya usa para las reglas (T-113). Firebase Test Lab se presenta como opción y no se usa, porque tocaría Firebase.

**Lo que el proyecto ya tiene** y la exposición aprovecha: 1063 pruebas en `v3.0` (1143 en `sprint-4`); `integration_test` en el arnés de rendimiento de T-99; y la batería de reglas de Firestore en el emulador (69/69 y 25/25 de abuso, T-113).

**T-116 · Pruebas para la exposición** (≈ 2 h; la hace Codex, que está libre mientras Timonel hace la Fase 3; la revisa Yov):
- **Dónde:** una carpeta y una rama propias, `C:\Proyectos\baystream-pruebas` en `pruebas-curso`, desde `origin/master` (el código de `v3.0`, el publicado). Así no se cruza con el rediseño ni con la carpeta del piloto. Después de la exposición, Carlos la mezcla en `sprint-4`.
- **Caja blanca:** `Iso6346CheckDigit.isValid` (`domain/services/iso6346_check_digit.dart`). Hay que cubrir cada camino: el formato que no cumple la expresión regular, la rama de dígitos, la de letras (con el salto de los múltiplos de 11), el residuo 10 que se escribe 0, y el dígito correcto y el incorrecto.
- **Requerimiento funcional:** la sincronización entre la oficina y el muelle (RF-032), con `FakeFirebaseFirestore` inyectado en `FirestoreOperationSync` y `FirestoreRemoteMovementStore`. La oficina publica, el muelle se une y registra una descarga, y la oficina la recibe. Más las reglas de negocio: sin sesión no se publica, y el muelle no publica. El falso no evalúa las reglas de seguridad: eso lo hace la batería de T-113.
- **Interfaz:** el buscador de contenedores (`ContainerSearchDelegate`) dentro de `showSearch`: escribir, ver los resultados, tocar uno, y el caso sin resultados.
- **El entregable:** `flutter test --reporter expanded`, `flutter test --coverage` y un reporte HTML de cobertura hecho con un script de Python sin dependencias en `tool/`, porque en Windows `genhtml` no viene instalado. `/coverage/` entra al `.gitignore`.
- **`fake_cloud_firestore` se autoriza** como dependencia de desarrollo, con versión fija y sin mover ningún paquete existente del `pubspec.lock`. Si para resolverla hay que mover alguno, Codex se detiene y avisa.
- **Reglas:** no se toca `lib/`; solo `test/curso/`, el script, `pubspec.*` y `.gitignore`. Cuenta el semáforo con Timonel, porque comparten la máquina.

**Yov** prepara el contenido de la exposición (la explicación de la herramienta y el guion de las diapositivas) cuando Codex entregue, con los números reales.

La siguiente decisión es la **10.11**.

### 10.11 · T-116: `fake_cloud_firestore` 4.1.1, para no mover `equatable` (22-oct, 12:35)

**Codex se detuvo, como pedía la ficha:** `fake_cloud_firestore` 4.2.0 movía `equatable` de 2.0.8 a 2.1.0. Los otros nueve paquetes eran nuevos, y no tocó ningún archivo.

**Yov no autoriza el cambio.** `equatable` es una dependencia de la app (las entidades del dominio comparan con ella), y una herramienta solo de pruebas no debe cambiar el código que se publica.
- **La alternativa, comprobada en pub.dev:** `fake_cloud_firestore` **4.1.1** pide `equatable ^2.0.5`, `cloud_firestore ^6.4.0` y `cloud_firestore_platform_interface ^8.0.0`. El `pubspec.lock` de `master` trae 2.0.8, 6.8.0 y 8.0.6, así que encaja sin mover nada.
- Codex fija 4.1.1 y repite la resolución en seco. Si aun así se mueve algún paquete existente, se detiene otra vez.

La siguiente decisión es la **10.12**.

### 10.12 · T-116: 4.1.1 no compila; se autoriza `equatable` 2.1.0 con `fake_cloud_firestore` 4.2.0 (22-oct, 12:45)

**Codex comprobó que 4.1.1 no sirve.** Conserva los 117 paquetes, pero no compila con `cloud_firestore` 6.8.0: su `update` de las transacciones tiene la firma vieja (`Map<Object, Object?>`), y 6.8.0 exige `update<T>(DocumentReference<T>, T)`. Codex propuso una copia local de 4.1.1 con esa corrección.

**Yov no recomienda la copia corregida:** sería mantener código de terceros modificado dentro del repo, solo para una prueba. En cambio, revisó qué cambia de `equatable` 2.0.8 a 2.1.0, comparando el código de los dos paquetes de pub.dev:
- **La lógica de igualdad no cambia** (`equatable_utils.dart` solo suma un comentario).
- `Equatable` pasa a ser `abstract mixin class`, y `EquatableMixin` queda obsoleto.
- El proyecto no usa `EquatableMixin` en `lib/`, `test/` ni `tool/`: sus 19 clases usan `extends Equatable`, que sigue igual. No hay aviso nuevo de `analyze`, ni cambio de comportamiento.

**Se autoriza, con la conformidad de Carlos:** `fake_cloud_firestore` **4.2.0**, fija, hecha para `cloud_firestore` ^6.7.1, y con ella `equatable` 2.0.8 → **2.1.0**, el único paquete existente que se mueve.
- **Condiciones:** la resolución en seco no mueve nada más; la suite completa de `master` (1063) sigue en verde; `analyze` no suma avisos (el de T-100 ya es conocido); el informe anota el cambio y por qué.
- Al mezclar `pruebas-curso` en `sprint-4`, se repiten la suite y `analyze`.
- **10.11 queda sustituida.**

La siguiente decisión es la **10.13**.

### 10.13 · T-116, entregada y revisada (22-oct, 13:00)

**Codex terminó T-116** en `pruebas-curso` (`docs/PRUEBAS-CURSO.md`):
- **21 pruebas nuevas en `test/curso/`:**
  - **16 de caja blanca** sobre `Iso6346CheckDigit`, con la tabla de camino → caso y los dígitos calculados por su cuenta (Yov recomprobó el residuo 10 de `AAAU0000060`);
  - **3 funcionales de RF-032** con `FakeFirebaseFirestore`: la oficina publica, el muelle se une y la descarga llega por la escucha; sin sesión, `no_session`; el muelle no publica, `not_office`;
  - **2 de interfaz** sobre el buscador abierto con `showSearch`.
- **La suite:** **1084/1084** (1063 + 21), sin omitidas. `analyze` da solo el aviso conocido de T-100, que en `master` sigue.
- **Las dependencias:** `fake_cloud_firestore` 4.2.0 fija, y entre los 117 paquetes originales solo cambia `equatable` (10.12).
- **La cobertura:** **89.28 % de las líneas instrumentadas.** Son las de los 122 archivos de `lib/` que la suite carga; los otros 15 no entran en el denominador, y así se dice en la exposición. Iso 6346 tiene el 100 %, la sincronización el 62 % y el buscador el 89 %.
- **El reporte HTML** (`tool/cobertura_html.py`) se abre sin red; Codex lo verificó en Edge con la red cortada.
- **La prueba de integración opcional no se hizo:** `main()` exige Firebase, y la ficha decía que entonces no.
- **Los límites, declarados:** el falso no evalúa las reglas de seguridad (eso lo hace la batería de T-113), y la cobertura de LCOV es de líneas, no de ramas.

**Yov la revisó y la acepta** como material del curso. Después de la exposición, Carlos mezcla `pruebas-curso` en `sprint-4`, repitiendo la suite y `analyze` (10.12).

**Yov** prepara el contenido de la exposición: la explicación de la herramienta y el guion de las diapositivas.

La siguiente decisión es la **10.14**.

### 10.14 · El rediseño cambia de dirección: «Puente de mando» (22-oct, 15:51)

**Por qué.** Carlos vio la entrega 1 de la Fase 3 y la sintió pobre y sin impacto. Yov coincide, y una parte es suya: recomendó la dirección A pensando en leer al sol, y el encargo era impacto. Además:
- lo que se vio era el tema nuevo sobre las pantallas de antes; el plano por bahía todavía no se rediseñaba;
- la tabla fija (10.6) da a los cinco primeros puertos (JMKIN, USHOU, GTSTC, JMKCT y PAMIT) cinco tonos seguidos de la rueda, a 30° uno de otro, y en claro casi no se distinguen;
- del ícono se tomaron los colores, no su forma.

**Carlos aprueba el concepto completo (15:51)**, que Yov dibujó en un lienzo de diseño con las siete referencias que reunió Carlos y lo útil de las sugerencias de Google. Las fuentes de sus cuatro mesas (oficina, muelle, inicio y sistema) quedan en `docs/rediseno/concepto/`, con su `LEEME.md`.

**La dirección C, «Puente de mando»: la app es el ícono en grande.**
- **El tema por omisión depende del equipo:** oscuro en Windows y la Web (la oficina) y claro en Android (el muelle). La preferencia de T-90 (claro, oscuro o sistema) sigue igual: solo cambia lo que pasa cuando el usuario nunca eligió.
- **La noche (oscuro):** noche `#07111F`, con la rejilla de plano al 5 % de `#6E9DE6`; panel `#0C1A31`; panel alto `#11223F`; línea `#1E3457`; línea fuerte `#5272A6` (3.6:1 sobre el panel); tinta `#EAF0F9`; tinta suave `#A9B9D2`; tinta tenue `#8DA0BE`; selección `#4F8EF7`; hecho `#3DD68C`; aviso `#F5B83D`; crítico `#F2777A`. La marca `#0D47A1` va como superficie con texto blanco (8.6:1): el riel activo y la banda del muelle. **El día (claro) no cambia:** es el de la Fase 2.
- **El plano se dibuja como el ícono (vista Estado):** por bajar, en el blanco de la cubierta `#F5F8FC` y el acero de la bodega `#6E9DE6`, con tinta oscura (17:1 y 6.6:1); de paso, apagado (panel alto con tinta suave, 7.9:1); bajado, la celda vacía con su contorno punteado y la marca de hecho. La bodega se cierra con la curva del casco, y sus celdas de los extremos llevan esa curva, como en el ícono.
- **El naranja marca solo lo que se acaba de mover.** La celda que otro equipo acaba de bajar o cargar sale de su celda, como el contenedor del ícono, y se apaga en 1.5 s; la bahía donde pasó destella en la silueta. En el muelle, el toque en «Baja» hace lo mismo antes del aviso con «Deshacer». Sin animación si el sistema pide reducir movimiento, y siempre con su anuncio para el lector de pantalla.
- **No se inventan datos.** La app no sabe qué grúa mueve qué ni dónde está la superestructura del buque, y el panel «En vivo» dice el rol (Muelle u Oficina), nunca un nombre ni un identificador. El «Grúa 2» del lienzo es solo ilustración.
- **El muelle:** una banda azul de la marca arriba, con el ícono sin recuadro, el buque, la nube y Descarga o Carga; «Baja» en el azul de la marca con texto blanco; «Hecho» y «Paso» con los roles de la Fase 2.
- **Destino y tipo en oscuro, como fichas:** relleno profundo del tono, y código y contorno en el tono vivo (≈ 7:1). En claro, los rellenos suaves de la Fase 2.
- **La tabla reparte los tonos dando saltos:** ranura k → tono [11, 6, 3, 9, 1, 8, 4, 0, 10, 5, 2, 7][k mod 12], suave hasta la 11 e intensa desde la 12. Los cinco primeros puertos quedan a 60° o más: JMKIN rosa, USHOU cielo, GTSTC hierba, JMKCT uva y PAMIT ámbar. Las tablas de códigos de 10.6 y la ranura de reserva (FNV-1a) no cambian.
- **Piezas nuevas:** la marca en código (con recuadro, sin él y monocroma, y la espera: el contenedor naranja que sube y baja); la silueta del buque de proa a popa, con el avance por bahía; el casco de la bodega; las tarjetas de cifra grande y el anillo de avance; el panel «En vivo»; la banda del muelle.
- **De las sugerencias de Google entra** el mosaico de cifras, el oscuro técnico solo en la oficina, CustomPainter para la silueta y el casco (las celdas siguen siendo widgets, por el toque, el foco y la etiqueta accesible) y el pulso de lo que llega por Firebase. **No entra:** los mapas (no hay geografía en el alcance, y los mapas en línea rompen el trabajo sin conexión), arrastrar contenedores (es una función nueva que toca el dominio), shimmer, hugeicons ni lucide.
- **Ninguna dependencia nueva.** Los íconos del dominio y las ilustraciones los hace el chat de la nube de Carlos, con el prompt de `claude/BayStream_Puente_de_mando.md` (proyecto de Claude): primero tres estilos y después un zip con una fuente empaquetada, sus códigos, los SVG y las ilustraciones como JSON de trazos que la app pinta sola. Lo integra Timonel en una entrega y lo acepta Codex, como el ícono en T-88. Mientras tanto, Material Symbols.

**Lo que se queda:** todo lo de la Fase 2 (tokens, tema, `ThemeExtension`, componentes, Plex y pruebas) y lo funcional de la entrega 1. Cambian valores y se suman piezas. Material 3 sigue de base.

**La entrega 1 de la Fase 3 quedó cerrada en lo funcional** (sección «Fase 3 · Entrega 1» de `docs/REDISENO-RESULTADOS.md` y `docs/rediseno/fase3/traspaso-entrega1.md`): el tema conectado, los estados del viaje en una `sealed class`, «ver primero, confirmar después» y RNF-002 en tres pasos en los tres clientes, antes seis (Windows 1.83–1.90 s, la Web 0.30–0.42 s y el emulador 2.98–3.25 s). El piso sube a **1156**: 13 pruebas nuevas, 19 actualizadas y ninguna omitida. **Yov revisó** que el bloque de git cubre los 190 archivos que cambiaron (fuera quedan solo los `__pycache__` de `tool/`) y una muestra de las capturas, sin datos reales, correos ni el corpus. La acepta Codex en la copia limpia.

**Lo que sigue:**
1. Timonel, en un chat nuevo, porque el anterior se llenó: la Fase 1 bis (`DESIGN.md` con la dirección C, sin tocar `lib/`) y la Fase 2 bis (la noche, la tabla reordenada, las fichas, el tema por equipo y las piezas nuevas, con sus pruebas y sus vistas previas). Se detiene: Codex acepta y Yov revisa `DESIGN.md`.
2. La Fase 3 sigue con el plano por bahía, ya en la dirección C; después, el muelle, el avance, las estadísticas y el inicio, con la ilustración cuando llegue el paquete.

La siguiente decisión es la **10.15**.

### 10.15 · La entrega 1 no pasa la aceptación: «No lo tengo» viene marcado con una plantilla · La corrección va antes de la Fase 2 bis (22-oct, 16:50)

**Codex aceptó la entrega 1 con dictamen NO PASA** (`docs/rediseno/fase3/aceptacion-codex.md`, sobre `16fa15d`, en la copia limpia).
- **Pasa:**
  - el alcance, salvo O1;
  - 1156/1156 sin omitidas, y `analyze` limpio;
  - el previo no guarda nada, `publishedVoyage` no lo ve, no se exporta ni se opera, y descartar pregunta;
  - la regla estricta de 7.2 y el hallazgo 5;
  - RNF-002 en Windows (su corrida: 3 pasos, 2.722 s), en la Web y en el emulador;
  - las 115 capturas, sin correos, cuentas ni corpus (revisadas a mano y con OCR);
  - la auditoría, sin críticos reales ni avisos en lo tocado;
  - los censos (1816 cadenas; M3 259/8/5);
  - la Web sin conexión (T-92).
- **H1, que bloquea:** al confirmar el previo con una plantilla sin límite, «No lo tengo» ya viene marcado. Está en `vessel_geometry_page.dart:171–173`, que lo marca si hay geometría inicial, si es solo el perfil o si el origen es una plantilla, siempre que el límite sea nulo. Eso incumple 10.2: «No lo tengo» no se marca por omisión. La condición es anterior al rediseño, pero el recorrido nuevo la deja a la vista.
  - **La regla:** solo viene marcado si el perfil es del mismo buque, lo declaró el usuario (`declaredByUser`) y no tiene límite. Con una plantilla o con la propuesta del archivo, empieza sin marcar.
- **O1, la evidencia Web «con perfil» no entró a git.** Los cinco archivos existen, pero en una carpeta llamada `con`, que en Windows es un nombre reservado, como `prn`, `aux` o `nul`. Git y las herramientas de Windows no la ven, y por eso fallaron los cinco `git add`; Codex los dio por ausentes y la causa la encontró Yov. Se renombra a `con-perfil`, el instrumento deja de usar nombres reservados y el informe se corrige.
- **O2:** en `test/profile_loading_test.dart:142,147,152` se debilitaron tres comparaciones del perfil: ahora miran solo `.key` o `hasLength(1)`. Vuelven a comparar los campos que importan, salvo `updatedAt`.
- **O3:** los censos se reproducen con la referencia `5406e20`. El informe la declara y se actualiza la ayuda de `tool/t112_censos.py`.
- **O4:** en la copia limpia faltaba en disco `docs/rediseno/fase2/reaceptacion-codex.md`, porque en la Fase 2 el informe se movió a la rama en vez de copiarse. Carlos lo restaura en `qa-r4`, y de aquí en adelante los informes se copian.
- **La incidencia de semáforo** que Codex declaró no afectó ninguna medición: empezó a compilar Windows antes de recoger el fin de `analyze`. Queda anotada.

**Yov acepta el dictamen y los cuatro hallazgos.** La corrección la hace Timonel ahora, antes de seguir con la Fase 2 bis, con su propio bloque de git. Después, Codex vuelve a aceptar solo lo que toque la corrección.

La siguiente decisión es la **10.16**.

### 10.16 · La corrección de la entrega 1 y las Fases 1 bis y 2 bis, entregadas · El tema sigue al sistema (22-oct, 17:30)

**Timonel entregó dos commits:** `3144b64`, con la corrección de 10.15, y `36f5784`, con las Fases 1 bis y 2 bis.
- **La corrección.**
  - «No lo tengo» viene marcado solo si el perfil es del mismo buque, lo declaró el usuario y no tiene límite. Con una plantilla o con la propuesta, empieza sin marcar, y sin elegir no se confirma. Cuatro pruebas lo fijan, incluido el caso de BUQUE BETA como plantilla para BUQUE ALFA.
  - La carpeta `con` pasa a ser `con-perfil`, con los mismos cinco archivos, que ya están en git. El instrumento rechaza los nombres reservados.
  - Las tres aserciones vuelven a comparar el perfil, salvo `updatedAt`.
  - La referencia `5406e20` de los censos queda declarada.
  - El piso sube a 1160.
- **La Fase 1 bis.** `DESIGN.md` 13 es la dirección C, y la A queda como historia. Timonel tomó dos decisiones que el concepto no fijaba, y Yov las acepta:
  - de noche, `primary` es la selección `#4F8EF7`, porque la marca como texto no llega (1.6:1); la marca va como superficie;
  - de noche, la selección de los segmentos y de los chips se invierte.
- **La Fase 2 bis.**
  - Lo hecho: la noche, los roles de la vista Estado, las fichas en OKLCH y la tabla a saltos. Las fichas intensas llevan el relleno en L 0.44 C 0.12, y el código y el contorno en L 0.93 C 0.06.
  - Nueve piezas nuevas: `BsMarca`, `BsSiluetaBuque`, `BsCascoBodega`, los estados y la curva de `BsCelda`, `BsTarjetaCifra`, `BsAnilloAvance`, `BsPanelEnVivo`, `BsBandaMuelle` y `BsFondoDePlano`. Cada una tiene su prueba, su vista previa y las tres pautas, y con `disableAnimations` nada se mueve.
  - Las cifras: **suite 1223**; `analyze` en cero; el contraste, sin pares bajos; la auditoría, sin críticos ni avisos en `lib/core/design/` fuera de los dos archivos de tokens.
  - Ninguna pantalla cambia, y no hay cambios en `domain/`, `data/`, `lib/main.dart` ni `pubspec.*`.
- **Un hallazgo del instrumento.** Con los rellenos de «por bajar», la celda atenuada dejaba el código en 3.5:1 y en 3.1:1. La regla pasa a «tinta suave, y si no llega a 4.5:1, tinta».

**Yov revisó** los dos bloques de git, que cubren los 38 archivos que cambiaron; `DESIGN.md` 13 contra 10.14; y la corrección en el código. Quedan dos observaciones, que se corrigen en la entrega 2:
- **El contador de «Más» en el color de la grúa** (13.3, punto 6) contradice la regla del naranja. Las alertas van en aviso o en error.
- **Una prueba frágil.** `t114_fuentes_test` mide `LICENSE-IBMPlex.txt` con fin de línea CRLF, y falla en una copia con LF, como la que saca `git archive`. La prueba no debe depender del fin de línea.

**El tema por omisión: Carlos decide que siga al sistema (17:30).** `bayStreamTemaPorOmision` queda preparado y sin conectar, y `domain/` y `data/` no cambian. Para ver la noche en Windows o en la Web: Parámetros → Oscuro (T-90). `DESIGN.md` 13.5 lo anota.

**Lo que sigue:**
1. Codex acepta la corrección y la Fase 2 bis en la copia limpia.
2. En paralelo, Timonel empieza la entrega 2 de la Fase 3: el plano por bahía en la dirección C. Si Codex encuentra algo, eso va primero.

La siguiente decisión es la **10.17**.

### 10.17 · La corrección 10.15, aceptada · La Fase 2 bis no pasa: la celda salta en vez de salir (22-oct, 17:45)

**Codex aceptó en la copia limpia, sobre `c287792`** (`docs/rediseno/fase2bis/aceptacion-codex.md`).
- **La corrección 10.15 (`3144b64`): ACEPTADA.** Repitió su diagnóstico: la plantilla y la propuesta empiezan sin marcar, y el perfil propio declarado viene marcado. Pasan las cuatro pruebas nuevas, los cinco archivos de `con-perfil` coinciden con la medición, el instrumento rechaza los 22 nombres reservados, `_mismoPerfil` compara los ocho campos y la referencia `5406e20` está declarada.
- **La Fase 2 bis (`36f5784`): NO PASA por un hallazgo nuevo (H1).** La celda recién movida salta a su sitio final sin recorrer los 150 ms. `AnimatedSlide` se crea ya en `Offset(0, -0.5)` (`bs_celda.dart:369–391`), así que no tiene desde dónde interpolar: a los 0, 75 y 150 ms la posición y los píxeles son iguales. La prueba entregada solo mira el destino. Es justo la firma de la dirección C, el contenedor que sale de su celda.
- **Pasa todo lo demás:** el alcance (11 + 27 + `SPRINT-4.md`); 1223/1223 sin omitidas; `analyze` en cero; el contraste y su cálculo independiente (seis fichas OKLCH recalculadas por su cuenta); la tabla reordenada (60° en la rueda y 55° en OKLCH); 16 casos propios de inmovilidad con reducción de movimiento; T-90 sigue al sistema y el tema por equipo no está conectado; la Web sin conexión (T-92). Tampoco hay datos inventados: `BsPanelEnVivo` solo acepta el rol del equipo, y la silueta no dibuja superestructura ni grúa.
- **O1 y O2, de documentación:** `DESIGN.md` 13.6 dice que la silueta tiene alto 112 y botones de 48 dp, y que la cifra va a 40. El código, que es lo correcto, usa 56 dp de ancho por bahía, una altura que se adapta y la cifra a 34. Se corrige el documento, no el código.
- **O3:** siguen pendientes el naranja de «Más» y la prueba de la licencia, de 10.16.
- **O4, precisión:** fuera de los tokens queda un aviso automático, el `Duration.zero` del interruptor de accesibilidad. Ya se conocía, está justificado y no se quita.

**Yov acepta el dictamen.** Timonel corrige H1 antes de seguir con la entrega 2, en un bloque aparte:
- la celda sale de verdad, de 0 a media celda en 150 ms, con `Transform`, y con reducción de movimiento se queda quieta;
- al volver a «bajado» no se ve regresar;
- una prueba compara el fotograma inicial, uno intermedio y el final, y falla con la versión de `36f5784`.

En el mismo bloque, `DESIGN.md` 13.6 y 13.3 (O1, O2 y el naranja de «Más»). Después, Codex vuelve a aceptar solo la pieza.

La siguiente decisión es la **10.18**.

### 10.18 · Íconos del dominio: estilo B, sólido (22-oct, 17:55)

**Nube entregó los conceptos del encargo 1** (10.14): ocho íconos de muestra en tres estilos, a 16, 20, 24 y 32 px sobre claro y oscuro, más el boceto de la ilustración de inicio. La página es el artefacto «Puente de mando · íconos», privado de Carlos. Nube recomendó B, y Yov revisó la página y el boceto:
- **A, trazo:** el más ligero. A 16 px y al sol, la línea queda en 1.2 px: la descarga parece un monitor y la grúa, un par de letras.
- **B, sólido:** el que mejor se lee a 16 px. Es el más cercano al ícono, que también es de formas llenas (la bahía es el ícono en chico), y es de la familia de los Material que ya usa la app: 186 de sus 224 usos son la variante rellena.
- **C, trazo con pieza maciza:** tiene jerarquía, pero a 16 px el contenedor 40 y la grúa quedan débiles, y los genéricos tendrían que pasar a contorno.

**Carlos elige B.** En el paquete se corrigen cinco íconos:
- la grúa parece una mesa; tiene que leerse como grúa pórtico;
- la re-estiba parece un candado abierto a 16 y 20 px;
- el refrigerado no dice «frío» (hoy la app usa el copo de nieve, `ac_unit`, en 12 lugares);
- la peligrosa queda gris a 16 px;
- la descarga parece «descargar un archivo» y tiene que distinguirse de `baplie_salida`.

**El boceto de inicio se aprueba:** el buque es el ícono ampliado, la grúa pórtico iza el contenedor naranja y su celda queda punteada. Nube lo afina en el paquete, como propuso.

**Además:**
- La carpeta de conceptos no se versiona y la rama del chat de la nube no se sube: ningún agente escribe en git. Nube la entrega en un zip, y Carlos lo guarda fuera del repo, en `C:\Proyectos\`.
- El paquete llega en un zip, como se acordó: Timonel lo integra en una entrega y Codex la acepta, como en T-88. Trae la captura de los tres estilos, para que el repo guarde por qué B.
- Son 31 íconos (10 + 7 + 8 + 6), no los 29 que contó Nube.
- La espera sale del paquete: `BsMarca` ya la anima en código desde la Fase 2 bis.
- En las vistas previas, solo los estados que la app tiene. «En grúa» no existe (10.14).
- El chat de la nube es Nube; Timonel es el agente que integra en el repo.

La siguiente decisión es la **10.19**.

### 10.19 · H1 cerrado · El paquete de íconos, revisado · Cómo se reparten modelos y esfuerzo (22-oct, 21:33)

**Codex volvió a aceptar la corrección de la Fase 2 bis, en `8543cd2`: ACEPTADA con observaciones; H1 queda cerrado** (`docs/rediseno/fase2bis/reaceptacion-codex.md`).
- La celda sale desde su sitio: 0 dp a los 0 ms, −21 dp a los 75 ms y −24 dp a los 150 ms. Con reducción de movimiento se queda quieta, y vuelve a «bajado» sin animación de regreso.
- La prueba nueva falla con la celda de `36f5784` y pasa con la de ahora. Las dos pruebas reescritas conservan sus contratos.
- En un plano de 960 celdas no hay controladores activos en reposo, y todos se liberan.
- Suite 1224/1224 sin omitidas; `analyze` en cero.
- **Observación 1:** el `AnimatedTheme` corre 200 ms de más cada vez que se reconstruye la raíz. Carlos decide corregirlo: Timonel lo hace al cerrar la entrega 2, en un bloque aparte.
- **Observación 2:** el `BadgeThemeData` global usa grúa (`bs_tema.dart`) y el contador de «Acciones» lo hereda (`loading_plan_controls.dart`). Va contra 13.3, punto 6: los contadores van en aviso, o en error si alguna alerta es crítica. Se corrige dentro de la entrega 2.

**El límite de Fable.** A las 20:40 se acabaron el límite semanal de Fable y los créditos. Carlos amplió el plan y los límites volvieron a cero. Desde ahora:
- Timonel: Fable 5.1 en Ultracode para construir la entrega 2; las correcciones, la integración del paquete y los documentos, en Max.
- Nube: Fable 5.1 en Extra o Max.
- Codex: GPT-6 Astra en xhigh para aceptar la entrega 2; GPT-6.1 Sol en high para lo demás.
- Yov: Opus 5.5.
- Al cerrar la entrega 2, Timonel pasa a un chat nuevo con su traspaso. Si la barra semanal de Fable pasa de 75 % antes del lunes, todo baja a Max; si llega a 90 %, Timonel pasa a Opus 5.5 en Alto y Nube espera al miércoles.

**Nube entregó el paquete 1, y Yov lo revisó.**
- Trae 31 íconos y 4 insignias en SVG y en `BayStreamIconos.ttf` (U+E000 a U+E022), seis ilustraciones en SVG claro y oscuro y en JSON de trazos, el generador y un LEEME con la tabla de Material que reemplaza cada ícono.
- Yov comprobó los 84 SHA-256; las métricas de la fuente (em 1024, ascendente 1024, descendente 0 y avance 1024, iguales en hhea, typo y win); que los SVG son de un solo color, sin trazos; y que los JSON solo usan M, L, C y Z, con colores por nombre.
- Las cinco correcciones de 10.18 están hechas.
- **Carlos decide que la descarga y la carga digan lo mismo que los botones:** la descarga con la flecha hacia abajo («Baja», «BAJÓ») y la carga hacia arriba («Sube»). Nube las había dibujado desde el buque: la descarga subía porque sale del casco. Nube las vuelve a dibujar con el buque o el muelle en el dibujo, para que no parezcan «descargar un archivo», y corrige en el LEEME la fecha (22-oct) y la decisión (10.18).
- **Carlos autoriza tocar `pubspec.yaml` solo para declarar la familia `BayStreamIconos`.** No hay dependencias nuevas, y `pubspec.lock` no cambia.
- La integración la hace Timonel después de la entrega 2, con el paquete corregido, y la acepta Codex.

La siguiente decisión es la **10.20**.

### 10.20 · La entrega 2 de la Fase 3, entregada · Lo que decide Carlos (23-oct, 00:23)

**Timonel entregó la entrega 2 de la Fase 3** (`d1ce1db`) y, aparte, el tema en caché (`f62f709`), en ≈ 9.5 h.
- Es el plano por bahía en la dirección C en los tres clientes: navegación adaptable, la silueta como selector, las tarjetas con la operación real, las celdas del ícono con «Colorear por», el detalle en una sola hoja, «En vivo», la banda del muelle con Descarga y Carga, la barra de la operación y el naranja de 1.5 s con datos reales.
- Antes de cerrar corrigió lo que mostraron las capturas: el título de la bahía, que se cortaba a 360 dp, y la rejilla bajo el pliegue a 360 × 640. Con menos de 560 dp de alto útil, la cabecera se va al desplazar (DESIGN.md 13.8).
- Suite 1242 (piso 1224), `analyze` en cero, censos con 1931 textos visibles y 0 en inglés, M3 251/7/3 y la auditoría igual.
- RNF-002 en tres pasos: Windows 1.84–2.19 s; la Web 0.30–0.48 s, y 1.28–1.60 s en la primera visita; el emulador 3.06–3.88 s. La RAM del plano no cambió (≈ 156 MB); la Lista se queda en ≈ 510 MB (RNF-001/007, pendiente).
- El tema en caché cierra la observación 1 de 10.19: se construye una vez por densidad, y un rebuild idéntico ya no anima.

**Yov revisó los commits:**
- `d1ce1db` trae 53 archivos, y ninguno de `domain/`, `data/`, `lib/main.dart`, `pubspec.*` ni los congelados.
- **Faltaban 216 archivos de evidencia del bloque de Timonel:** 147 png, 35 jpg, 28 json, 4 csv y 2 md, con las capturas de los tres clientes, la RAM y RNF-002. Están completos en disco y suben en un commit aparte, por carpeta: cada carpeta tiene exactamente los archivos del bloque, ni uno más.
- En los cuadros de RNF-002 en Android, el selector de archivos aparece a medias y no se lee el nombre de ningún archivo del corpus. Codex los revisa todos.

**Carlos decide:**
- Se retiran la barra de ocho acciones y su plegado (T-91), como pide DESIGN.md 8. Buscar va arriba; Nube y Parámetros, al pie del riel o en «Más»; lo demás, en «Más». Lo que pidió la prueba de campo del 5-oct queda cubierto: en el teléfono, las acciones ya no van junto al título. La preferencia de T-91 queda sin lector. Retirarla toca `domain/` y `data/`, así que va como tarea de limpieza después del rediseño.
- El chip del zoom sale de la rejilla, porque a 360 dp con letra 1.45 y 2.0 tapaba la última columna. Se corrige después de la aceptación, junto con lo que encuentre Codex.
- Se quedan como están: «re-estibas» partida con letra 2.0, «Estad.» en la barra inferior y «BUQUE MAN…» con elipsis en la banda del muelle (DESIGN.md 10).
- La leyenda en el panel lateral a 1920 y Atrás en Android quedan para la siguiente entrega.

Codex acepta la entrega 2 con GPT-6 Astra en xhigh. Después, en un chat nuevo de Timonel, van la corrección y la integración del paquete de íconos (10.19).

La siguiente decisión es la **10.21**.

### 10.21 · La entrega 2 no pasa: cuatro hallazgos · Timonel corrige en un chat nuevo (23-oct, 06:30)

**Codex revisó la copia limpia en `9522794`, contra `ccc8c2f`: NO PASA** (`docs/rediseno/fase3/entrega2/aceptacion-codex.md`).
- **H1 · Buscar queda fuera de la pantalla a 600 dp con letra 2.0.** La cabecera de la oficina pone en una sola fila el título, el estado, Descarga/Carga, Buscar y Nube. A 600 × 960 con letra 2.0, Buscar queda entre 624.9 y 672.9 dp y la fila se desborda 137 px; con 1.45, 31 px. No hay otra entrada a Buscar en «Más» (`_CabeceraDeOficina`, en `vessel_overview_page.dart`).
- **H2 · Una carga real no enciende su celda en naranja.** El proveedor registra el contenedor como recién movido, pero `LoadingCell` no recibe ese estado (`bay_plan_view.dart` y `loading_controls.dart`). La prueba entregada inyecta el proveedor y pasa por otra ruta, así que no detecta el fallo.
- **H3 · A 360 y 600 dp falta el anuncio accesible del movimiento.** La región en vivo solo existe dentro del panel lateral, que aparece desde 1200 dp.
- **H4 · En Android, RNF-002 termina antes de que se vea la rejilla.** Los cinco cuadros finales muestran el previo, los avisos, los controles, la silueta y la leyenda, pero ninguna celda. Las cotas están bien calculadas, pero no miden el hito, y tener que desplazar contaría como un paso más.
- **Pasa lo demás:**
  - 1242/1242 sin omitidas, y `analyze` en cero;
  - el tema en caché;
  - Windows, repetido en 1.929 s y 3 pasos;
  - la Web sin conexión (T-92);
  - las cuatro pruebas del almacén de T-91, idénticas;
  - las 182 imágenes, sin datos personales ni corpus;
  - la RAM y los censos coinciden.
- **Observación:** la auditoría trae un aviso nuevo de `IntrinsicHeight`, en el riel corto de las ventanas bajas. No hay críticos nuevos.

**Yov acepta el dictamen.** Los cuatro hallazgos son reales. Además, H4 muestra que en un teléfono de 360 × 640 el plano no se ve al abrirlo, y eso importa en el muelle. Timonel corrige en un chat nuevo, en Max:
- H1: la cabecera se reparte o se pliega según el ancho y la letra, y Buscar queda siempre al alcance. Se prueba en 600 dp exactos.
- H2: la celda de carga recibe el movimiento real, también en llenos y reservas asignadas. Una prueba lo sigue desde la bitácora hasta la celda. Se mantienen los 1.5 s, y la celda queda quieta con reducción de movimiento.
- H3: el movimiento se anuncia también sin panel lateral, solo con el rol.
- H4: a 360 × 640 la primera rejilla se ve sin desplazar, dentro de los tres pasos. Se repiten las cinco corridas de Android, con cuadros que muestren celdas.
- El aviso de `IntrinsicHeight` se resuelve sin `IntrinsicHeight`.
- El chip del zoom sale de la rejilla (10.20).

Después, Codex acepta solo la corrección, y Timonel integra el paquete de íconos (10.19) en el mismo chat. Mientras Codex revisa, Timonel avanza solo en la base del paquete (archivos nuevos y la línea de `pubspec.yaml`), sin tocar las pantallas.

La siguiente decisión es la **10.22**.

### 10.22 · La corrección de la entrega 2, aceptada · En Carga a 360 × 640, la primera fila puede quedar a un gesto (23-oct, 08:40)

**Codex volvió a revisar sobre `74802b6`, contra `52dd1b6`** (`docs/rediseno/fase3/entrega2/reaceptacion-codex.md`):
- H1 a H3 están corregidos.
  - Buscar queda al alcance a 360, 600 y 1920 dp, con letra 1.0, 1.45 y 2.0.
  - La carga real enciende su celda en naranja 1.5 s, también en llenos y en reservas con vacío asignado.
  - El movimiento se anuncia a 360 y 600 dp con el rol, y a 1920 no se anuncia dos veces.
- RNF-002 en Android queda acreditado: los cinco cuadros finales muestran celdas, en tres pasos. La primera corrida tras instalar tarda 4.91–4.98 s, y las demás 2.85–3.20 s.
- El riel ya no usa `IntrinsicHeight` y el chip del zoom quedó fuera de la rejilla.
- Suite 1260/1260 sin omitidas, `analyze` en cero y ningún aviso nuevo en la auditoría.
- **Lo único pendiente era de alcance.** 10.21 pedía la primera rejilla sin desplazar a 360 × 640, pero DESIGN.md 13.8 deja Carga «a un gesto»: según Timonel faltan 14 dp. Codex no reprodujo esos 14 dp en sus dos casos de Carga, y pidió acreditar el caso o una decisión de Carlos.
- Anota un cambio de comportamiento: el zoom se conserva al cambiar de bahía y vuelve a empezar al cambiar de viaje.

**Carlos acepta la excepción:** en Carga, en un teléfono de 640 dp de alto, la primera fila puede quedar a un deslizamiento. En el previo (la medición de RNF-002) y en Descarga se ve sin desplazar, y en el Honor (360 × 800) se ve todo. **Con eso queda aceptada la entrega 2 de la Fase 3.**

Timonel sigue en su chat con el paquete de íconos (partes B y C, 10.19), y después Codex lo acepta.

La siguiente decisión es la **10.23**.

### 10.23 · El paquete de íconos no pasa por la búsqueda · La Lista sigue la regla única · Los PNG se verifican por píxeles (23-oct, 11:35)

**Codex aceptó en la copia limpia sobre `ac18025`, contra `77f7d1b`: NO PASA** (`docs/rediseno/fase3/paquete/aceptacion-codex.md`).
- **H1 · En la búsqueda, los íconos pierden su significado accesible.** `_buildLeadingIcon` (`container_search_delegate.dart`) dibuja el ícono sin etiqueta ni descripción emergente. Cuatro contenedores que solo difieren en su condición (peligrosa, refrigerado, fuera de medida y vacío) tienen exactamente la misma etiqueta accesible.
- **O1 · La Lista no aplica la regla única.** `iconos_del_dominio.dart` y DESIGN.md 13.11 dicen que la Lista, la búsqueda y el detalle eligen el ícono con la misma prioridad: peligrosa, refrigerado, fuera de medida, vacío, tipo y tamaño. Pero la tarjeta de la Lista llama directamente a `iconoDeTipo` (`containers_list_view.dart`) y dibuja el del 20′ en los cuatro casos. Los chips de la carga especial sí siguen ahí.
- **Salvedad · `generar.py --verificar` da 80 de 84 en Windows.** La fuente, los SVG, los JSON y los códigos se reproducen byte a byte. Las tres imágenes PNG salen con los mismos píxeles, pero comprimidas de otra forma, y el LEEME cambia solo en las filas de sus huellas. Nube ya lo había advertido para otras versiones de las librerías.
- **Pasa lo demás:**
  - 1290/1290 sin omitidas y `analyze` en cero;
  - el alcance (170 archivos, solo la fuente en `pubspec.yaml`, `pubspec.lock` igual);
  - los 84 SHA-256 del paquete;
  - la regla del alto de las ilustraciones;
  - las insignias y los contrastes;
  - Windows y la Web, con la fuente visible en los dos;
  - T-92 sin conexión;
  - las capturas, sin datos personales ni corpus.

**Yov acepta el dictamen y resuelve:**
- H1: cada resultado de la búsqueda dice su condición al lector de pantalla, ya sea en la etiqueta del ícono o en el texto del resultado. Las pruebas leen el árbol de semántica en los cuatro casos.
- O1: la Lista aplica la regla única (`iconoDeContenedor`), como prometen el código y DESIGN.md 13.11, con una prueba de que Lista, búsqueda y detalle dibujan el mismo glifo.
- La salvedad del verificador no bloquea. Para los PNG del paquete vale la igualdad de píxeles, que Codex ya comprobó; los demás archivos se siguen verificando byte a byte.

Timonel corrige H1 y O1 en su chat, en Max, con un bloque aparte, y Codex vuelve a aceptar solo esa pieza.

La siguiente decisión es la **10.24**.

### 10.24 · La travesía del inicio: un buque cruza debajo de los dos bloques (23-oct, 11:40)

**Carlos pide** que en el espacio libre debajo de los dos bloques del inicio («Abre un plano de estiba» y «Recientes») haya una animación: un buque que navega de izquierda a derecha, se desvanece al llegar a la derecha y vuelve a aparecer por la izquierda.

**Yov la define** con lo que ya se tomó de las referencias (10.14): la ilustración de línea, el azul profundo y la silueta del buque como pieza central. Usa el vocabulario del paquete de Nube (10.19), sin dibujo nuevo:
- **Qué se ve:** el mar como en las ilustraciones (el agua y la línea de flotación de `sin_conexion`) y el buque de perfil de esa misma ilustración: casco, cinco contenedores, caseta y puente, sin la nube. Nada es naranja, porque el naranja es solo para lo que se acaba de mover.
- **La proa mira a la derecha**, porque el buque navega hacia allá. Es la única excepción a «proa a la izquierda», que sigue valiendo para todo lo que está quieto.
- **Dónde:** una banda a lo ancho, al pie del inicio, solo en el espacio que sobra debajo de los dos bloques. No empuja ni tapa nada. Si sobran menos de 120 dp, no se pinta (13.11, regla 4).
- **Cómo se mueve**, solo con `Transform` y opacidad:
  - El buque cruza a velocidad constante, en 14 a 40 s según el ancho.
  - Aparece en el primer 10 % del recorrido y se desvanece en el último 12 %. Después quedan 3 s de mar vacío.
  - Sube y baja 1.5 dp cada 3.2 s, y cabecea 0.8° cada 4.4 s. Detrás deja una estela corta.
  - Dos líneas de ola corren hacia la izquierda, a distinta velocidad.
- **Con reducción de movimiento**, el buque queda quieto a un tercio del ancho y las olas no corren.
- **Se detiene** cuando el inicio no se ve: cuando hay otra pantalla encima o la app está en segundo plano.
- **Es decorativa:** no tiene semántica, no recibe el foco y no responde al toque.

La hace Timonel en su chat, en Max, como parte D y en un bloque aparte, después de la corrección del paquete (10.23). Después la acepta Codex.

La siguiente decisión es la **10.25**.

### 10.25 · El paquete de íconos, aceptado (23-oct, 13:01)

**Codex revisó la corrección del paquete sobre `05dde52` y la aceptó** (`docs/rediseno/fase3/paquete/reaceptacion-codex.md`).
- **H1:** cada resultado de la búsqueda dice su condición, una sola vez, desde el árbol de semántica.
- **O1:** la Lista, la búsqueda y el detalle dibujan el mismo glifo y dicen el mismo nombre. La regla única es `CondicionDelContenedor`.
- **La insignia de la celda del plano:** Timonel encontró que la etiqueta de la celda no la decía, y Carlos pidió corregirlo dentro de la misma corrección. Ahora la celda dice su condición en las tres vistas de «Colorear por». «Vacío» se lee en las tres vistas, porque es lo que el contenedor es, y no solo un color.
- Suite 1297/1297 sin omitidas y `analyze` en cero.

**Con esto queda cerrado el paquete de íconos e ilustraciones (10.18, 10.19 y 10.23).** Timonel sigue con la travesía del inicio (10.24).

La siguiente decisión es la **10.26**.

### 10.26 · La travesía no pasa: el cruce mueve el layout y RNF-002 en Windows no quedó acreditado (23-oct, 14:00)

**Codex revisó la travesía sobre `f27de53`: NO PASA** (`docs/rediseno/fase3/travesia/aceptacion-codex.md`).
- **H1 · El cruce y el vaivén cambian `Positioned.left` y `top` en cada cuadro** (`bs_travesia.dart`). Solo el cabeceo y las olas usan `Transform`. Eso contradice «solo `Transform` y opacidad» (10.24 y DESIGN.md 13.11, regla 7). En un segundo, `left` avanzó 48 dp.
- **H2 · RNF-002 en Windows no quedó acreditado.** El detector de `tool/t114_primera_windows.py` busca primero el azul `#0D47A1`, y ese azul ya está en la ilustración del inicio, incluso de noche. Por eso pulsó el muelle del dibujo y no «Seleccionar archivo», y terminó con «Más de 120 s sin rejilla». Con el detector limitado al azul del botón, el clic acertó, pero la corrida volvió a quedarse sin el paso 3, por una causa que no se demostró. Codex no se lo atribuye a la animación: el problema del detector puede venir desde el paquete de íconos.
- **O1 · El conductor de T-99 espera a que el inicio se quede quieto.** `_asentar` (`tool/t99_conductor.dart`) espera mientras haya cuadros programados, hasta 20 s, y después sigue sin avisar. Con la travesía, el inicio nunca se queda quieto. Los scripts de capturas de Windows heredan esa espera.
- **Pasa lo demás:**
  - 1311/1311 sin omitidas y `analyze` en cero;
  - la pintura compartida no altera las seis ilustraciones;
  - el dibujo y los tiempos que pide 10.24;
  - la reducción de movimiento;
  - la travesía se detiene al abrir un plano y vuelve al regresar;
  - no tapa ni empuja nada;
  - los censos.
- **Rendimiento, medido en clientes reales durante 60 s:**
  - Windows: build p99 0.55 ms y raster p99 2.18 ms;
  - la Web: build p99 1.0 ms;
  - el buque no se repintó en todo ese tiempo.

**Yov acepta el dictamen.** Timonel corrige en su chat, en Max, en un bloque aparte:
- H1: el cruce y el vaivén van con `Transform.translate` sobre una caja fija. El buque sigue pintándose una sola vez, y su layout no cambia en cada cuadro.
- H2: los detectores de los instrumentos validan que lo que pulsan es el botón, y no un color que también aparece en un dibujo. Hay que encontrar la causa del segundo bloqueo y repetir RNF-002 en Windows con los tres pasos y la captura de la rejilla. Hay que revisar también los instrumentos de la Web y Android, por si tienen el mismo supuesto, y repetir lo que cambie.
- O1: los instrumentos que necesitan reposo piden reducción de movimiento, o esperan un estado concreto con un tiempo límite que avisa al vencer. Los que miden la animación usan una ventana de cuadros acotada.

Después, Codex vuelve a aceptar solo la corrección.

La siguiente decisión es la **10.27**.

### 10.27 · La travesía del inicio, aceptada (23-oct, 15:05)

**Codex volvió a revisar la corrección sobre `53838d7`: ACEPTADA con observaciones** (`docs/rediseno/fase3/travesia/reaceptacion-codex.md`).
- **H1:** la caja del buque quedó fija durante 3305 cuadros y el buque se pintó una sola vez. El cruce, el vaivén y el cabeceo van en el `Transform`.
- **H2:** el detector de Windows reconoce el botón por el tema, la forma y el rótulo, y ya no pulsa el muelle del dibujo. Timonel encontró la causa del bloqueo: el cursor de la repetición anterior quedaba sobre el botón, que aparecía apagado por el hover. RNF-002 en Windows está acreditado. Las cinco corridas de Timonel dieron entre 1.84 y 1.89 s, y las tres de Codex 1.979, 1.907 y 1.861 s, todas en tres pasos y sin reintentos.
- **O1:** el conductor de T-99 pide reducción de movimiento por omisión y avisa cuando vence la espera.
- Suite 1312/1312 sin omitidas y `analyze` en cero.
- **Observación:** el instrumento sigue contando tres pasos aunque haya reintentos. **Desde ahora, una corrida con reintentos no vale y se repite.** En la siguiente entrega de Timonel, el instrumento la marca él mismo como no válida.

**Con esto queda cerrada la travesía del inicio (10.24 y 10.26).**

La siguiente decisión es la **10.28**.

### 10.28 · La prueba piloto con COMAR va con el rediseño (23-oct, 15:07)

**Carlos decide que la prueba piloto con COMAR, el 25 o el 26-oct, se haga con la versión rediseñada.** `sprint-4` contiene todo `sprint-3` (la v3.0 desplegada) más el rediseño, y `origin/master` está en `063d2ae`, así que el paso a `master` es un avance directo.

Qué está aceptado:
- el inicio y la primera visualización (entrega 1);
- el plano por bahía, con la banda del muelle, la barra de la operación, «En vivo» y la navegación adaptable (entrega 2);
- el paquete de íconos e ilustraciones;
- la travesía.

Las demás pantallas funcionan con el tema nuevo, pero todavía no se rediseñaron.

**El plan hasta el piloto:**
1. **Timonel**, en un chat nuevo y en Max, arma la candidata del piloto. No agrega funciones: recorre el piloto en los tres clientes con datos sintéticos y corrige lo que bloquee o confunda. También hace que Atrás en Android funcione como dice DESIGN.md 8, revisa que las pantallas sin rediseñar no tengan nada roto, propone las versiones de Android, MSIX y la Web según la guía de despliegue del Sprint 3, y escribe la lista de comprobación del piloto.
2. **Codex** acepta la candidata.
3. **Carlos** pasa `sprint-4` a `master`, publica Android (prueba interna de Play), el MSIX de Windows y la Web, y hace un ensayo con el Honor y la laptop contra Firebase de verdad, con la lista de comprobación.
4. Si el ensayo falla en algo serio, el piloto se hace con la v3.0, que sigue instalada y probada.

La siguiente decisión es la **10.29**.

### 10.29 · La candidata del piloto no pasa: Atrás con avisos en cola y avisos que tapan el muelle (23-oct, 17:19)

**Codex revisó la candidata en `e78035d`, contra `25b8cf7`: NO PASA** (`docs/rediseno/fase3/candidata/aceptacion-codex.md`).
- **H1 · Atrás usa la cola de avisos como reloj** (`navegacion_del_viaje.dart`). El primer toque guarda el aviso de «toca otra vez para salir», aunque esté formado detrás de otro, y la ventana de 2 s depende de cuándo cierra ese aviso, no del tiempo desde el toque. La prueba: con un aviso de movimiento de 6 s en pantalla, Atrás, 3 s de espera y Atrás otra vez. En modo de prueba, Flutter falla (`_snackBars.first == controller`), dos veces de dos. En Release, por lo que dice el SDK, esa rama puede sacar del viaje con dos toques separados por más de 2 s y ocultar el aviso de movimiento con su «Deshacer».
- **H2 · Los avisos tapan los controles del muelle.**
  - El de 6 s tapa «Acciones», «OR / últimos dígitos» y el pie de la hoja de vacíos. Sale con cada registro, así que obliga a esperar antes del siguiente contenedor.
  - El de 4 s tapa «Confirmar e importar».
  - El conductor de Windows esperaba a que se fueran, por eso el recorrido automático no lo mostró.
- **Observación de la lista del piloto:** el regreso de la Web a la v3.0 (4.5) no llevaba `--project baystream-app`.
- **También:** el informe de Timonel cuenta 57 capturas de pantallas sin rediseñar, pero hay 54. Tres muestran el indicador de carga y una es de antes de corregir el contraste.
- **Pasa lo demás:**
  - 1329/1329 y `analyze` en cero;
  - el alcance de 158 archivos;
  - el núcleo del recorrido, repetido en Windows y en la Web;
  - el BAPLIE de salida, releído con 58 contenedores;
  - la Web de producción 3.1.0 (4), con Auth, T-92 y uso sin red;
  - la mezcla corregida de 4.1;
  - los censos y la auditoría, sin nada nuevo.

**Yov acepta el dictamen:**
- Corrige 4.5 en `docs/piloto/LISTA-PILOTO.md`: la Web vuelve con el bloque completo de 4.4, con la versión 3.0.0 (3), y con `--project baystream-app`.
- Timonel corrige esta noche, en su chat y en Max:
  - H1: la ventana de 2 s se cuenta desde el primer toque. El aviso de salir se ve aunque haya otro, y nunca se cierra un aviso que no sea el primero de la cola.
  - H2: los avisos salen fuera de la franja de operación y del pie de las hojas, y «Deshacer» sigue a mano durante su plazo.
  - Con pruebas de los casos combinados, y con el informe y las capturas al día.
- Después, Codex vuelve a aceptar el muelle, y el sábado se publica (10.28).

La siguiente decisión es la **10.30**.

### 10.30 · La corrección de la candidata, entregada; el aviso tapa las cifras de la franja y la advertencia de Atrás va arriba (23-oct, 18:52)

**Timonel corrigió H1 y H2 en un chat nuevo, en Extra** (el de la candidata llegó al 94 % del contexto; Extra cuida la semana de Fable). Lo cuenta la sección «Fase 3 · Candidata del piloto · Corrección tras la aceptación de Codex» de `docs/REDISENO-RESULTADOS.md`.
- **H1:** la ventana de Atrás es un `Timer` de 2 s desde el primer toque. La advertencia es una tarjeta propia, arriba y fuera de la cola de avisos: se ve con el aviso de movimiento delante, no cierra ningún aviso ajeno y «Deshacer» sigue. Hay cuatro pruebas nuevas con avisos de 4 y 6 s en cola, entre ellas el caso de Codex.
- **H2:** los avisos de la página del viaje flotan por encima de la fila de controles de la franja, sobre sus cifras, y nunca sobre la rejilla. La fila mide su alto y la página lo pone en el tema de `SnackBar`. En el listado de la agencia, «Descartar» y «Confirmar e importar» van al pie fijo. Hay cinco pruebas nuevas, con las fuentes reales.
- **El primer anclaje no sirvió.** Con el aviso sobre la franja entera, en el teléfono bajo tapaba la única fila de celdas y la segunda «Baja» cayó sobre «Deshacer». El emulador lo mostró y Timonel lo cambió; las capturas quedan en `correccion/emulador-intento-1/`.
- **Capturas:** las 54 se rehicieron y cambian cinco. Ninguna trae el indicador de carga, y el contraste da 55 de 57 (los dos falsos positivos de 9.5). Las 57 configuraciones incluyen las tres de «Nube y cuenta», que no se capturan.
- **Cifras:** suite 1338 (piso 1329), sin omitidas, y `analyze` en cero. El muelle se repitió en el emulador: 27 pasos sin fallos, en el cuarto intento (el primero se detuvo por el anclaje y dos por el instrumento; están anotados).
- **Yov revisó el bloque contra el disco:** 16 archivos cambiados y 43 nuevos, todos en el bloque. Nada en `domain/`, `data/`, `lib/main.dart`, los congelados, `pubspec.*` ni la lista del piloto.

**Carlos decide:**
- **Para el piloto, el aviso tapa las cifras de la franja durante su plazo** (4 o 6 s). Las celdas y los controles quedan libres, y el aviso dice qué pasó. No se reserva sitio fijo: le quitaría 56 dp a la rejilla en el teléfono bajo. Se revisa con lo que diga COMAR.
- **La advertencia de Atrás va arriba**, sobre la cabecera, porque abajo están la franja y los avisos.

**Lo que sigue:** Codex vuelve a aceptar solo esta corrección: H1; H2 en el teléfono bajo con la letra a 1.0, 1.45 y 2.0; los avisos de la oficina en Windows sin los `_sinAvisos()` del conductor; y las capturas. Si pasa, el sábado se publica (10.28).

La siguiente decisión es la **10.31**.

### 10.31 · La reaceptación no pasa: con la letra a 2.0 el aviso pisa tres celdas; Timonel corrige con Claude Opus 5.5 (23-oct, 20:14)

**Codex volvió a aceptar solo la corrección, en `9015662`: NO PASA** (`docs/rediseno/fase3/candidata/reaceptacion-codex.md`).
- **H2 sigue abierto con la letra a 2.0.** En el teléfono bajo (360 × 640), el aviso de 6 s con «Deshacer» mide 328 × 196 dp y va de y=296 a y=492. Las celdas del nivel 88 se ven hasta y=300, así que el aviso pisa 4 dp de tres celdas, en Descarga y en Carga. Con la letra a 1.0 y a 1.45 las celdas quedan libres. La fila de controles (y=500 a 548) queda libre y «Deshacer» responde en las seis configuraciones.
- La 10.30 deja tapar las cifras de la franja, no las celdas. Codex no extiende esa autorización a la rejilla.
- Las cinco pruebas de Timonel pasan, pero tienen una sola fila de celdas, que no llega a la zona del aviso. La de Codex usa planes sintéticos de 24 contenedores en seis niveles, desplaza el plano 350 dp y carga las fuentes reales: pasan 4 configuraciones y fallan 2.
- La medida vieja no deja un aviso visible mal puesto: el primer cuadro es invisible y desde el segundo vale la medida nueva.
- **H1 queda cerrado:** el reloj de 2 s, la advertencia arriba y los avisos en cola. Pasan las 13 + 5 pruebas y la reproducción anterior.
- **Tres observaciones P3, que no bloquean:**
  - **O1:** tras el primer Atrás, si se abre el zoom o el detalle de una celda y Atrás lo cierra, otro toque dentro de los mismos 2 s sale del viaje.
  - **O2:** el instrumento de Android ya no comprueba en positivo el plano ni la advertencia tras el primer Atrás. Lo suplen las capturas p23 y p24 y las pruebas de widget.
  - **O3:** en la oficina, el aviso cruza el espacio vacío del riel y filas del panel En vivo. No tapa la leyenda, celdas ni controles.
- **Codex rectifica la 10.29:** la hoja de vacíos va por encima del aviso y su «Cerrar» queda libre.
- **Pasa lo demás:** suite 1338 y `analyze` en cero; 27 pasos en el emulador; Windows a 1920 con 26 capturas y una auxiliar, sin los dos primeros `_sinAvisos()`; 54 capturas, cinco cambiadas y 49 idénticas. La Web queda para el ensayo del sábado.

**Yov acepta el dictamen.** **Carlos decide** que el siguiente Timonel trabaje en un chat nuevo con Claude Opus 5.5, porque Fable tarda más de una hora por encargo.

**Timonel corrige esta noche:**
- **H2:** ningún aviso pisa celdas ni controles en el teléfono, con la letra a 1.0, 1.45 y 2.0, en Descarga y en Carga, con varios niveles y el plano desplazado. Tiene que cumplirse por construcción, no con unos dp de margen que pasen justo con estas cifras. Las cifras de la franja se pueden tapar (10.30), el texto no se corta y «Deshacer» responde.
- La prueba de Codex entra en la suite, a 360 × 640 y a 412 × 915.
- **O1 y O2, si caben sin crecer:** Atrás que cierra otra cosa reinicia la ventana, y el instrumento vuelve a comprobar en positivo el plano y la advertencia.
- **O3 queda para COMAR.**
- Si la única salida cambia lo decidido en la 10.30 (reservar sitio, llevar el aviso arriba o bajar la letra del aviso), Timonel para y trae opciones.

**Lo que sigue:** Codex acepta solo esta segunda corrección: H2 con las tres letras y los dos teléfonos, O1 y O2 si entraron, la suite y `analyze`. Si pasa, el sábado se publica (10.28).

La siguiente decisión es la **10.32**.

### 10.32 · La segunda corrección, entregada: el aviso elige qué decir y no pasa del borde de arriba de la franja (23-oct, 21:36)

**Timonel corrigió en un chat nuevo, con Claude Opus 5.5 en Extra, en ≈ 1.3 h** (sección «Fase 3 · Candidata del piloto · Segunda corrección (letra 2.0)» de `docs/REDISENO-RESULTADOS.md`, 11.1 a 11.9).
- **La falla era mayor que la que midió Codex.** Con la regla de la 10.29, a 412 × 915 y en el Honor (360 × 800) el aviso ya pisaba celdas con la letra a 1.45. El aviso de T-61 (10 s) subía sobre la rejilla con cualquier letra. Con la letra a 2.0, las cifras dejan 117 dp a 412 × 915, y el aviso de una Baja no cabe ahí con ningún relleno.
- **H2, la regla nueva:**
  - la página mide la barra entera, además de su fila de controles, y le dice al aviso cuánto alto tiene;
  - todos los avisos de la página se hacen con `avisoDelViaje`: compactos, con «Deshacer» al lado y dos textos, el entero y uno corto que sigue diciendo qué pasó («Descargado · MNLU0000107»);
  - se muestra el primero que cabe; los errores y los avisos largos dicen lo esencial y llevan «Ver», que abre el texto entero;
  - si ni el corto cabe (letra mayor que 2.0 o menos de 360 dp, fuera de lo probado), se recorta a su lugar: el tope no se pasa nunca;
  - una prueba-guarda falla si aparece un `SnackBar(` hecho a mano en los cuatro archivos de la página.
- **La 10.30 queda intacta:** letra del sistema, sin sitio reservado y el aviso abajo.
- **O1:** abrir o cerrar otra cosa en medio (el zoom, el detalle, una hoja, un diálogo) cancela la ventana de Atrás. Dos toques seguidos en la raíz siguen saliendo.
- **O2:** tras cada Atrás, el instrumento exige en un mismo volcado, dentro de los 2 s, la advertencia, el plano y «Deshacer».
- **Cifras:** suite 1359 (piso 1338), sin omitidas ni reintentos, y `analyze` en cero. La matriz de 12 casos pasa con el aviso como lo hace la página. La prueba de Codex tal cual sigue fallando, porque pone un `SnackBar` hecho a mano.
- **Emulador:**
  - con la letra a 1.0, 27 pasos sin fallos, en el cuarto intento; los tres primeros los paró O2, porque un volcado de uiautomator tarda 3 s justo después de una Baja;
  - con la letra a 2.0, el instrumento se detiene en el paso 4 («No lo tengo», en «Parámetros del buque», no llega entero a la vista), así que no hay capturas del aviso a 2.0 en el emulador.
- **Queda anotado:**
  - a 360 dp con letra grande, el número del contenedor parte en dos líneas;
  - un aviso de otra página que sigue en pantalla al volver al plano no sabe su lugar;
  - el plano sin operación sigue sin tope arriba;
  - O3 sigue para COMAR.
- **Yov revisó el bloque contra el disco:** 12 archivos cambiados y 59 nuevos, 71 en total, todos en el bloque. Nada en `domain/`, `data/`, `lib/main.dart`, los congelados, `pubspec.*` ni la lista del piloto.

**Yov acepta el enfoque.** Los textos cortos y «Ver» caben en la 10.30: el aviso sigue diciendo qué pasó, y el porqué está a un toque.

**Lo que sigue:** Codex acepta solo esta segunda corrección:
- H2 a 360 × 640, 360 × 800 (el Honor) y 412 × 915, con la letra a 1.0, 1.45 y 2.0, en Descarga y en Carga, con los avisos de verdad;
- los anotados: el plano sin operación, los avisos de otras páginas y «No lo tengo» con la letra a 2.0;
- O1, O2 y el muelle en el emulador;
- la suite y `analyze`.

Si pasa, el sábado se publica (10.28).

La siguiente decisión es la **10.33**.

### 10.33 · La segunda reaceptación no pasa por los avisos hechos a mano; Yov los corrige (23-oct, 22:37)

**Codex volvió a aceptar `6b9d80e`: NO PASA** (`docs/rediseno/fase3/candidata/reaceptacion2-codex.md`).
- **Pasa lo que corrigió Timonel:** la matriz de 18 casos (360 × 640, 360 × 800 y 412 × 915; letra 1.0, 1.45 y 2.0; Descarga y Carga), los registros de verdad a 2.0, «Ver» y «Cerrar», O1 con un diálogo en medio, la suite 1359, `analyze` en cero, el emulador en 27 pasos y la oficina con el aviso compacto.
- **H2-A · P2:** quedaban nueve avisos hechos a mano en ocho archivos, fuera de la guarda de cuatro. A 360 × 640 con la letra a 2.0, el error de Comparar (que se llama desde el plano) y el de Parámetros (al volver) iban de y=128 a y=492 y tapaban nueve celdas.
- **H2-B · P2:** el registro de una tapa, al volver de «Tapas en la operación», pisaba 8 dp del resumen de encima de la barra.
- **Observaciones P3:**
  - T-61 en el plano sin operación tapa 18 celdas durante 10 s, una vez al reabrir;
  - O2 aceptaba un volcado fuera de plazo (prueba con el reloj simulado);
  - «No lo tengo» sí se alcanza a mano con la letra a 2.0: es del instrumento.

**Carlos pide que Yov lo corrija.** Yov lo hizo en su espacio, sobre `6b9d80e` y con el mismo Flutter 3.38.9, y dejó los archivos en la carpeta del rediseño. Git, como siempre, lo hace Carlos. El detalle está en la sección «Fase 3 · Candidata del piloto · Tercera corrección (Yov)» de `docs/REDISENO-RESULTADOS.md` (12.1 a 12.6).
- **Los nueve avisos pasan por `avisoDelViaje`**, con su texto corto: Comparar, Parámetros, Tapas en la operación, Perfiles, BAPLIE de salida, Listado de la agencia, Tapas de escotilla y Viajes recientes (dos). En su página dicen el texto entero; sobre el plano, el que cabe. Los textos, las duraciones y el «Deshacer» no cambian.
- **La guarda revisa todo `lib/`:** falla si aparece un `SnackBar(` hecho a mano fuera de la fábrica.
- **El aviso con fondo de error se lee:** texto y acción en `onError`, con 4,5:1 o más en los dos temas (la tinta y la marca no llegaban a 3:1).
- **O2:** el plazo manda también cuando el volcado ve los tres textos.
- **Con la propia prueba de Codex**, a 360 × 640 y letra 2.0: Comparar y Parámetros pasan de 128–492 a 392–492, y la tapa de 338–492 a 350–492, con la franja desde y=346. Pasa 4 de 4.
- **Pruebas:**
  - 12 nuevas en `test/t114_candidata_correccion3_test.dart`: las tres rutas en tres teléfonos con la letra a 2.0, el fondo de error en los dos temas y la guarda;
  - `analyze` en cero;
  - la suite completa en Linux da +1359 −7, y `6b9d80e` sin cambios da +1347 −7: las 12 de más son las nuevas, y las 7 que fallan en Linux son las mismas antes y después (dibujo, fuentes y rutas de Windows);
  - en Windows se esperan 1371 (1359 + 12).
- **Sin cambios:** `domain/`, `data/`, `lib/main.dart`, los congelados, `pubspec.*` y la lista del piloto.
- **Queda anotado:** T-61 en el plano sin operación (P3) y O3 para COMAR.

**Lo que sigue:** Carlos corre `analyze` y la suite en Windows y sube el bloque. Codex acepta solo esta tercera corrección. Si pasa, el sábado se publica (10.28).

La siguiente decisión es la **10.34**.

### 10.34 · La tercera reaceptación pasa: la candidata del piloto queda aceptada (23-oct, 23:07)

**Codex volvió a aceptar `cc24766`: PASA** (`docs/rediseno/fase3/candidata/reaceptacion3-codex.md`).
- **H2-A y H2-B, cerrados.** Con su propia prueba, no con la de Yov, las tres rutas pasan a 360 × 640, 360 × 800 y 412 × 915 con la letra a 2.0: Comparar desde el plano, Parámetros al volver y la tapa con «Deshacer», que anota la anulación en la bitácora. Ningún aviso pisa celdas, resumen ni controles, y el texto elegido sale entero. A 360 × 640, con la franja desde y=346, Comparar y Parámetros van de y=392 a 492, y la tapa, de 350 a 492.
- **Los demás avisos:** en todo `lib/` queda un solo `SnackBar(`, el de la fábrica. Los de las otras páginas caben al volver al plano: 36 de 36 medidas (doce textos en tres tamaños). Para dejarlos en pantalla, Codex usó una ruta auxiliar; no provocó cada fallo real, y lo dice.
- **El aviso con fondo de error se lee:** 4,96:1 en el tema claro y 4,79:1 en el oscuro.
- **O2:** con el reloj simulado, el sondeo acepta a 1,2 s y rechaza a 3,1 s. Sigue dependiendo de lo que tarda uiautomator, pero ahora un volcado tardío hace fallar la corrida en vez de pasarla.
- **Cifras:** la suite de Windows da 1371 aprobadas (1359 + 12), ninguna omitida, en una sola corrida, y `analyze` da cero. Las 7 que fallan en Linux pasan en Windows. **El piso sube a 1371.**
- **Emulador:** 27 pasos en una sola corrida, desde `pm clear`, a 360 × 640 y letra 1.0, con `-s emulator-5554` en cada llamada. O2 ve la advertencia y el plano a 1,2 s en los dos pasos de Atrás.
- **Dos tropiezos del arnés, antes de medir:** un generador de Codex paró en una aserción, y una compilación apuntó a un archivo sin `main`. Ninguno llegó a correr la suite ni el recorrido, así que no son reintentos (10.27).
- **Siguen como P3, fuera de esta corrección:** T-61 en el plano sin operación (10 s y 18 celdas, una vez al reabrir) y O3 en la oficina, para COMAR.

**Yov revisó contra el disco:**
- `cc24766` trae los 13 archivos de Yov tal como se entregaron;
- contra `6b9d80e` cambian 15 archivos (806 líneas más y 44 menos), y nada en `domain/`, `data/`, `lib/main.dart`, los congelados, `pubspec.*` ni la lista del piloto;
- la carpeta del rediseño es `cc24766` sin cambios, y la de Codex solo añade su informe: Codex no tocó el producto;
- **`cc24766` no está en GitHub:** `origin/sprint-4` sigue en `6b9d80e`. Se sube antes que nada.

**La candidata del piloto queda aceptada (10.28):** `sprint-4` hasta `cc24766`, con este registro encima.

**La lista del piloto, al día** (`docs/piloto/LISTA-PILOTO.md`):
- 1.5: «Confirmar e importar» va en el pie fijo de la página; ya no hay que esperar a que se apague el aviso;
- 2.3: el aviso de la descarga tapa las cifras de la franja, no las celdas, y con la letra grande dice su texto corto; la carga de paso es 2.5, no 2.4;
- 2.12: la advertencia de Atrás sale arriba y dura 2 s;
- 4.1: la mezcla se cierra con `git commit` y las dos líneas de autoría, como los demás commits;
- 5: la letra grande en los avisos y los dos P3, para no anotarlos como fallos nuevos.

**Lo que sigue, el sábado 24:**
- Carlos sube `cc24766` y el bloque de esta decisión.
- Después de la exposición, publica con la sección 4 de la lista: la mezcla, el MSIX 3.1.0.0, el AAB 3.1.0 (4) y la Web.
- Después, el ensayo, secciones 0 a 2. Si falla en algo serio, el piloto del 25 y el 26 se hace con la v3.0.

La siguiente decisión es la **10.35**.

### 10.35 · La candidata del piloto, publicada en los tres clientes (24-oct, 09:42)

**Carlos publicó la 3.1.0 con la sección 4 de la lista del piloto, de las 09:10 a las 09:40.** Yov revisó su terminal y la carpeta.
- **La mezcla:** `7488321` en `master`, con la etiqueta `v3.1`. Une `sprint-3` (`063d2ae`) y `sprint-4` (`38965b8`), y su contenido es idéntico al de `sprint-4`. El commit salió sin las dos líneas de autoría; no se reescribe, porque ya está publicado con su etiqueta.
- **Windows:** `BayStream_3.1.0.0.msix`, con la firma `Valid` de `CN=BayStream` y SHA-256 `E934097F552EC8166A566289535E40FD1DC821A00078DD9A01C07BD4AED69D95`. El MSIX 3.0.0.0 y su `.sha256` siguen en `build\t93`, para volver (4.5).
- **Android:** el AAB 3.1.0 (4), de 51,1 MB, en la prueba interna de Play. Yov propuso el nombre de la versión («4 (3.1.0) · Candidata del piloto») y las notas en español.
- **Web:** la compilación dice 3.1.0 y 4 en `version.json` y trae Firebase Auth. El verificador T-92 pasó con 57 archivos, los mismos que en la aceptación de Codex, y Hosting subió 56: no sube `.last_build_id`, porque `firebase.json` excluye los archivos ocultos. El aviso de `CupertinoIcons` es el conocido desde el Sprint 3 (T-102 y T-103); la app no usa esos íconos.
- **Las compilaciones no cambiaron ningún archivo del repositorio:** la carpeta queda en `master`, con los documentos de Carlos como estaban.
- **Corrección de la 10.34:** su título llevaba la hora UTC del reloj de Yov. Se escribió el 23-oct a las 23:07; quedan corregidos el título y la nota de 4.1 en la lista del piloto.

**Falta comprobar, al empezar el ensayo (0.1):** `version.json` en una ventana de incógnito, Windows con la 3.1.0.0 instalada y el Honor actualizado por el enlace de la prueba.

**Lo que sigue:**
- hoy a las 14:00, la exposición del curso, con la demo en `C:\Proyectos\baystream-pruebas`;
- el ensayo, secciones 0 a 2 de la lista; si falla en algo serio, el piloto se hace con la v3.0 (4.5);
- el piloto con COMAR, el 25 y el 26 (sección 3 de la lista);
- después de la exposición, `pruebas-curso` se mezcla en `sprint-4`, con la suite y `analyze` (10.12). La prueba de muestra de la clase (`test/muestra/`) está sin versionar en esa carpeta: se decide entonces si entra.

La siguiente decisión es la **10.36**.

### 10.36 · Carlos pide más espacio para el plano en la oficina y unas estadísticas de impacto (24-oct, 10:08)

**Carlos lo pidió hoy a las 09:59 y a las 10:01, viendo la 3.1.0 en Windows.** Son cinco tareas nuevas, para Windows y la Web salvo donde se dice:
- **T-117 · Más plano en la oficina:**
  - la parte de arriba (cabecera, selector, resumen, silueta y cifras) se pliega con un botón y se ajusta arrastrando su borde, y la app recuerda cómo la dejó cada usuario;
  - toda la columna central se desplaza, no solo la rejilla: al bajar, lo de arriba sube y el plano usa la pantalla;
  - «En vivo» se oculta y se muestra con un botón y, además, al pasar el mouse por el borde; lo del mouse se apaga en Parámetros;
  - con cualquier tamaño de ventana (maximizada, a media pantalla o arrastrada) nada se deforma ni se corta. Hoy, a 1920 con «En vivo» abierto, la leyenda de abajo no cabe y se corta a la derecha.
- **T-118 · El selector de modo y su resumen, compactos:** el selector de Carga, Descarga y Contenido se ve plano, también al abrirlo; se rediseña, y las líneas de resumen de debajo ocupan menos. En los tres clientes.
- **T-119 · El mouse y el touchpad:**
  - en la silueta del buque, la rueda del mouse avanza a la derecha y regresa a la izquierda, no solo el touchpad;
  - el touchpad acerca y aleja el plano con dos dedos; la rueda sigue moviendo arriba y abajo;
  - el plano muestra también una barra de desplazamiento horizontal abajo, que se arrastra con el mouse, cuando la bahía no cabe a lo ancho.
- **T-120 · Filtrar por destino en la Lista**, junto a «Filtrar por naviera»: cuántos contenedores van a cada puerto y cuáles son. En los tres clientes.
- **T-121 · Las estadísticas, rediseñadas por completo** con la dirección «Puente de mando» (10.14) y lo que se tomó de sus referencias: las cifras grandes en tarjetas (ShipX), el azul profundo y el anillo de avance (OceanView), la silueta del buque y los códigos de puerto en caja (Shipping Logistics Dashboard). Hoy usan violeta y naranja de adorno, que la dirección prohíbe. En los tres clientes.

**Lo que no cambia:**
- La 3.1.0 publicada es la del piloto (10.35) y no se toca.
- Estas tareas van en `sprint-4`, en la carpeta del rediseño, con las reglas de T-114: solo la capa de presentación, ninguna dependencia nueva, el piso de 1371 y `analyze` en cero, y Codex acepta cada entrega.
- Si guardar las preferencias de T-117 exige tocar `domain/` o `data/`, se propone y decide Carlos.

**Yov propone el orden, y lo confirma Carlos:**
1. Ya: Timonel hace el diagnóstico y la propuesta, sin código y sin correr Flutter, para no estorbar al ensayo ni al piloto. Para con «ALTO: Carlos elige».
2. Desde el 27-oct, después del piloto y con lo que diga COMAR, la implementación: T-117, T-118, T-119, T-120 y T-121.
3. Se publica como 3.2.0 antes de la presentación final (7 o 14-nov).

La siguiente decisión es la **10.37**.

### 10.37 · La fase 0 de T-117 a T-121, entregada y revisada: Carlos responde once preguntas (24-oct, 10:57)

**Timonel entregó el diagnóstico y la propuesta** (`docs/T117-T121-RESULTADOS.md`, Claude Opus 5.5 en Extra), sin código y sin correr Flutter.
- **El diagnóstico, con archivo y línea:**
  - lo de arriba ocupa del 40 al 63 % de la ventana, porque la columna central no se desplaza y la rejilla es lo único que cede. En la laptop de Carlos las tarjetas pasan a dos filas (262 dp contra los 161 de la silueta), aunque el código dice que nunca son más altas que ella;
  - la leyenda se corta porque su `Wrap` vive dentro de un desplazamiento horizontal, que en escritorio no tiene barra;
  - «En vivo» no se desplaza y se corta en ventanas de menos de unos 600 dp de alto;
  - la rueda no mueve nada horizontal, el zoom solo escucha dos dedos sobre la pantalla y no hay barra horizontal;
  - el selector de modo es un `DropdownButton` de Material 2 y está repetido en la cabecera;
  - las estadísticas nunca se rediseñaron: 27 `Colors.*`, texto a 9 dp y girado, y el naranja de la grúa como color del peso.
- **La propuesta:**
  - la columna central se desplaza entera. El puente (la silueta y las cifras) tiene tres alturas, que se eligen arrastrando su borde o con un botón. La franja de la bahía queda fija arriba y una franja de cifras fija abajo, donde viven los avisos como en el muelle: eso cierra O3;
  - el panel lateral se fija, se oculta o sale flotante por el borde;
  - un solo selector de modo, en segmentos o en menú, y el resumen en fichas de una línea;
  - la rueda en la silueta, el pellizco y Ctrl + rueda para el zoom, y una barra horizontal pegada abajo;
  - «Filtrar por destino», con la ficha de cada puerto y cuentas cruzadas con la naviera;
  - dos estadísticas: A, «El buque en corte», la que recomienda, y B, «Tablero de destinos». La rampa de azules está validada por script; la de `DESIGN.md` 5.5 no pasa en su paso claro.
- **Horas:** de 47 a 57, en tres entregas: T-117 con T-118, después T-121 y al final T-119 con T-120.

**Yov la revisó contra el código:**
- seis afirmaciones comprobadas en su archivo y línea: el comentario de las tarjetas, la cartela dentro del desplazamiento horizontal, los 27 `Colors.*`, «Filtrar por Naviera», el `DropdownButton` y el zoom de dos dedos;
- el árbol no cambió fuera del informe. Los cuatro archivos que `git diff --stat` marca (`test/t114_fase3_correccion_test.dart` y tres de `windows/flutter/`) solo difieren en el fin de línea y no entran en ningún bloque;
- **una diferencia con lo que pidió Carlos:** él quería ajustar el alto «a su gusto», y Timonel propone tres alturas (P1). Con la columna que se desplaza, el puente sale de la vista tanto como se quiera; las tres alturas evitan que la silueta y las tarjetas se recorten.

**Las once preguntas (sección 0.12), con lo que recomienda Yov:**
- P1, tres alturas; P2, sí al cambio mínimo en `domain/` y `data/` para guardar las preferencias, con sus pruebas; P3, el usuario del equipo;
- P4, Ctrl + rueda también con el mouse; P5, el panel flotante con el detalle; P6, lo del mouse encendido; P7, `web/index.html` solo si la prueba lo exige;
- P8, las estadísticas A; P9, la cifra protagonista a 48 dp;
- P10, cuentas cruzadas, y la Lista perezosa dentro de la tercera entrega, porque ataca la memoria de la Lista (RNF-001 y RNF-007: hoy sube de 190 a 510 MB, con un umbral de 200);
- P11, depende de la fecha de la presentación final.

**Lo que sigue:** Carlos responde, y la implementación arranca el 27-oct con la entrega 1.

La siguiente decisión es la **10.38**.

### 10.38 · Carlos acepta las recomendaciones de Yov para T-117 a T-121 (24-oct, 10:59)

**Carlos lo decidió a las 10:58:**
- **T-117:**
  - el puente tiene tres alturas (P1);
  - se autoriza el cambio mínimo en `domain/` y `data/` de la sección 0.5.7, con sus pruebas, para guardar las tres preferencias (P2). Es una excepción a la regla de T-114, solo para eso;
  - se guardan por equipo, no por cuenta (P3);
  - con el panel oculto, el detalle sale en el panel flotante (P5);
  - mostrar el panel al pasar el mouse viene encendido y se apaga en Parámetros (P6).
- **T-119:**
  - Ctrl + rueda acerca y aleja también con el mouse (P4);
  - si la prueba demuestra que en la Web el pellizco amplía la página, se autoriza tocar `web/index.html`, solo para el plano (P7).
- **T-121:** las estadísticas A, «El buque en corte» (P8), con la cifra protagonista a 48 dp, escrita antes en `DESIGN.md` (P9).
- **T-120:** cuentas cruzadas entre naviera y destino, y la Lista perezosa dentro de la tercera entrega, medida con T-99 (P10).
- **El orden (P11):**
  - entrega 1, T-117 con T-118; entrega 2, T-121; entrega 3, T-119 con T-120;
  - las entregas 1 y 2 van en la 3.2.0. La 3 entra también si la presentación final es el 14-nov; si es el 7, va en una 3.2.1;
  - falta la fecha de la presentación y saber si hay un segundo monitor para probar el arrastre entre pantallas.

**Lo que sigue:** el 27-oct, después del piloto, Timonel arranca la entrega 1 con Claude Opus 5.5. Codex acepta cada entrega antes de la siguiente.

La siguiente decisión es la **10.39**.

### 10.39 · La entrega 1 de T-117 y T-118 empieza hoy, con pausas (24-oct, 11:04)

**Carlos adelanta el arranque, del 27-oct a hoy.** El tiempo hasta la presentación final es corto (47 a 57 h de las tres entregas). Yov había propuesto el 27 solo para no estorbar la exposición, el ensayo y el piloto; con estas condiciones, no los estorba:
- **Timonel no corre Flutter sin la luz verde de Carlos.** No hay luz verde durante la exposición de hoy y el rato antes, ni durante el ensayo, ni en las horas del piloto del 25 y el 26. Mientras tanto escribe `DESIGN.md` y código; las pruebas esperan.
- **Antes de salir con la laptop**, Carlos pausa el chat de Timonel, para que no corra nada en clase ni en el muelle.
- **Nada se publica hasta después del piloto:** la 3.1.0 es la del piloto (10.35). Si el piloto exige arreglar la 3.1.0, se hace aparte, desde `master` y `v3.1`, no desde `sprint-4`.
- **Si COMAR pide algo que cambie esta entrega**, Carlos se lo dice a Timonel y Timonel ajusta.

La siguiente decisión es la **10.40**.

### 10.40 · La entrega 1 de T-117 y T-118, hecha y revisada; faltan RNF-002 y las capturas (24-oct, 15:00)

**Timonel la entregó a las 12:45, con Claude Opus 5.5 en Extra, en unas 1.6 h** (`docs/T117-T121-RESULTADOS.md`, sección «Entrega 1», y `DESIGN.md` 14).
- **T-117:**
  - la columna central se desplaza entera, y el panel del buque tiene tres alturas, con el borde que se arrastra, doble clic, teclado y lector de pantalla;
  - la franja de la bahía va arriba y la de cifras fija abajo, donde viven los avisos, que no salen de la columna: eso cierra O3;
  - el panel lateral va fijo, oculto o flotante, y «En vivo» ya no se corta;
  - las tres preferencias se guardan en el equipo.
- **T-118:** un solo selector de modo (`BsSelectorDeModo`), en segmentos o en menú según el ancho, y el resumen en fichas de una línea. «Colorear por» usa el mismo selector.
- **Cifras:**
  - suite 1627 (piso 1371, más 256), sin fallidas ni omitidas, en una sola corrida, y `analyze` en cero;
  - la matriz de 0.5.5 son 189 casos y pasa, y los avisos en la oficina, 22;
  - la matriz de 18 casos del teléfono y la guarda de `SnackBar(` siguen pasando.
- **La primera suite dio 78 fallos.** Cuatro eran del producto y se corrigieron en el código: un desborde de 44 dp en el teléfono, dos selectores a la vez a 600 dp, el aire negativo de los avisos en las transiciones y el título repetido sin geometría. Las medidas con las fuentes reales destaparon dos más: la franja de la bahía fijada tapaba la rejilla con la letra a 2.0 en ventanas bajas, y la franja de cifras crecía sin tope. Se reescribieron 15 archivos de pruebas, uno por uno en E1.7; ninguna prueba se borró ni se omitió.
- **Falta:** RNF-002 en Windows, las capturas y la ventana real, que piden compilar y abrir la app (unas 3 a 4 h con Flutter).

**Yov la revisó contra el disco:**
- el bloque de git tiene 44 rutas y coincide una a una con lo cambiado: 32 archivos cambiados, 11 nuevos y el informe. Fuera quedan los cuatro que solo cambian el fin de línea;
- `domain/` y `data/` suman 31 líneas, todas nuevas y solo para las preferencias, como autorizó la 10.38: el `enum UiPreference`, leer y guardar en el repositorio, sus dos `_guard` y la clave `ui.<nombre>` en la caja de ajustes;
- no cambian `lib/main.dart`, los congelados, `pubspec.*` ni la lista del piloto.

**Una decisión para Carlos.** Con el panel fijo, en Carga, la franja de la bahía ocupa dos líneas desde 1536 dp hacia abajo, y a la rejilla le quedan 372 dp a 1536 y 269 a 1366 (la fase 0 estimó 445 y 342). Yov recomienda dejarla en una línea con la letra a 1.0 sin esconder «Colorear por»: las cifras de la bahía bajan a la franja de cifras, que ya empieza por la bahía; si aun así no cabe, «OR / últimos dígitos» queda solo con su ícono y su descripción.

**La presentación final es el 7-nov** (Carlos, a las 11:05). La 3.2.0 lleva las entregas 1 y 2, y la 3 va en una 3.2.1 (10.38). Las metas: la entrega 1 aceptada el 29 o el 30-oct, la 2 hacia el 3-nov y la 3.2.0 publicada a más tardar el 4-nov.

**Lo que sigue:**
- Carlos sube el bloque de la entrega 1 tal como está: es un punto seguro, porque la suite pasa.
- Primero, el ensayo del piloto. Después, luz verde a Timonel para el ajuste de la franja, si Carlos lo aprueba, y para RNF-002, las capturas y la ventana real, con su `SEMÁFORO:`.
- Después, Codex acepta la entrega 1.
- La lista del piloto se actualiza al publicar la 3.2.0, no antes: el piloto es con la 3.1.0.

La siguiente decisión es la **10.41**.

### 10.41 · La entrega 1 de T-117 y T-118, completa y revisada: la franja de la bahía en una línea, RNF-002, las capturas y la ventana real; pasa a Codex (24-oct, 17:15)

**Carlos cambió el orden de 10.40:** Timonel siguió primero, con la luz verde para Flutter, y el ensayo y el piloto van después (lo confirmó a las 15:06). Timonel trabajó de ≈ 14:55 a 16:50, un comando de Flutter a la vez (`docs/T117-T121-RESULTADOS.md`, E1.1 a E1.13):
- **El ajuste de la franja (10.40):**
  - las cifras de la bahía abren ahora la franja de cifras: «Bahía 02: 20 contenedores, 244.7 t, tapas sin declarar; …»;
  - con el panel fijo y la letra a 1.0, la franja de la bahía va en una línea (56 dp) de 960 a 1920 dp, y la rejilla gana 52 dp a 1536 × 793 y a 1366 × 690;
  - si aun así no cabe, «OR / últimos dígitos» queda solo con su ícono y su descripción emergente;
  - en la tableta del muelle operando, que no tiene franja de cifras, las cifras siguen junto al título.
- **Lo que se paga:** a 800 × 600 con la letra a 1.0, la franja de cifras pasa a dos líneas (de 64 a 88 dp) y la rejilla pierde 24 dp. Es el tamaño más chico de la matriz, y nada se corta.
- **Cifras:** suite 1629 (piso 1371, más 258), sin fallidas ni omitidas, en una sola corrida, y `analyze` en cero. La matriz de 0.5.5 comprueba la línea única en seis casos, y hay dos pruebas nuevas.
- **RNF-002 en Windows:** 5 de 5 válidas, tres pasos, mediana 2.26 s (de 2.17 a 2.68 s), con su `SEMÁFORO:` al empezar y al terminar. La última medida era 1.87 s (`REDISENO-RESULTADOS.md` 8.3): la oficina arma más piezas y el diálogo de Windows tarda más. Sigue lejos de los 30 s.
  - El primer intento no contó: la ventana del banco nació detrás de la consola y el detector esperó 120 s. Timonel corrigió el instrumento (`al_frente`, en `tool/t114_primera_windows.py`), y el registro dice ahora si la ventana quedó al frente. La imagen final de ese intento no se guardó, porque mostraba la consola con los proyectos de Carlos.
- **Capturas con datos sintéticos:** 72 de Windows (1920 × 1080 y 1366 × 768, claro y oscuro, letra 1.0 y 2.0), sin textos cortados ni errores de Flutter, y 24 de la Web. El conductor de T-99 se amplió para tomar la Carga, el panel del buque compacto y plegado, y el panel lateral oculto y flotante.
- **La ventana real:** maximizar, Win + ← y →, y el borde a 1000, 700, 560 y 1280 dp: nada se corta. No hay segundo monitor, así que el arrastre entre pantallas queda sin probar.

**Yov la revisó contra el disco:**
- el árbol coincide con el bloque: 10 archivos cambiados y uno nuevo (`tool/t117_capturas_web.py`), más la evidencia: 129 archivos en `docs/t117/entrega1/`, ninguno ignorado;
- el código es chico, unas 130 líneas nuevas en cinco archivos de presentación, y hace lo que dice `DESIGN.md` en 14.7, 14.8 y 14.10. La tarde no toca `domain/`, `data/`, `pubspec.*`, `lib/main.dart`, los congelados ni la lista del piloto;
- la evidencia está limpia. Yov pasó las 119 imágenes por OCR y miró una por una las 23 que toman la pantalla o la ventana: solo se ve el banco con datos sintéticos (BUQUE MANUAL y el sintético de 977). No hay correos, ni «Nube y cuenta», ni nada del corpus;
- **dos cosas para la aceptación:**
  - a 700 dp, sin el panel fijo, la franja de la bahía envuelve y el botón del panel queda solo en la segunda línea (`ventana-real/06-borde-875px.png`). No se corta nada; Codex dice si es un defecto;
  - T-118 es para los tres clientes, y Timonel no abrió Android: lo del teléfono solo está en las pruebas de widgets a 360 dp. Codex lo mira en el emulador.

**Carlos decide (17:12):**
- **La evidencia no va a Git.** Se queda sin versionar en `docs/t117/entrega1/`, en la carpeta del rediseño, y el commit lleva solo los 11 archivos.
- **El mouse movido por script queda aceptado.** Para arrastrar el borde, la tarjeta de permiso del control del escritorio llevaba 33 minutos esperando, y Timonel movió el mouse real con un script (`mouse_event`). Carlos lo da por bueno: cuando la tarjeta no responde, un programador puede mover el mouse con un script, pero solo sobre la ventana del banco.

**Entregables del curso de hoy:** los paquetes de los incrementos 2 y 3 están en `docs/` de `proyecto-baystream`, sin versionar. La presentación del Incremento 3 faltaba, y la hizo Yov: 15 diapositivas con notas, con el diseño de la del Incremento 2.

**Lo que sigue:**
- Carlos sube dos bloques: el de Timonel, con los 11 archivos, y el de esta decisión.
- Codex acepta la entrega 1 en `baystream-qa-r4`, con HEAD separado en el commit de esta decisión, fuera de las horas del ensayo y del piloto. La meta no cambia: la entrega 1 aceptada el 29 o el 30-oct.
- El ensayo y el piloto, con la 3.1.0, siguen las secciones 0 a 3 de la lista del piloto.
- Carlos cree que la exposición del curso de SQA pasa a la próxima semana (14:57). La mezcla de `pruebas-curso` (10.35) espera a que pase.
- Con la entrega 1 aceptada, sigue la entrega 2: T-121, las estadísticas A.

La siguiente decisión es la **10.42**.

### 10.42 · La aceptación de la entrega 1 no pasa por dos P2; Timonel corrige (25-oct, 11:25)

**Codex la cerró hoy a las 11:13, sobre `f60d2a8`** (`docs/t117/entrega1/aceptacion-codex.md`, con su evidencia en `build/t117-entrega1-aceptacion/` de `baystream-qa-r4`):
- **H1 · P2 — «Cerrar el panel lateral» lo fija.** Con el panel oculto y el flotante abierto por una celda, el botón de la cabecera dice «Cerrar el panel lateral», pero fija el panel y guarda `visible`. Lo esperado es cerrar el flotante y dejar el panel oculto. La causa está en `vessel_overview_page.dart` (líneas 364 a 382): desde 1200 dp, el botón siempre ejecuta `mostrarPanel(!panelFijo)`. `DESIGN.md` 14.3 no previó ese caso.
- **H2 · P2 — Atrás no cierra el menú del modo en Android.** En el emulador, con el menú abierto, el primer Atrás deja el menú y muestra «Toca Atrás otra vez para volver al inicio»; el segundo saca del plano. El menú de «Acciones» sí se cierra. La causa: el menú de `BsSelectorDeModo` es un `MenuAnchor` que no se anota en `cerrablesDeAtrasProvider`.
  - En la matriz, Esc tampoco lo cerró, aunque `DESIGN.md` 14.6 lo pide. Por eso fallaron dos casos de 800 × 600 con la letra a 2.0, en Descarga: el menú abierto tapaba «Deshacer».
- **H3 · P3 — a 700 dp, el botón del puente queda solo en una segunda línea:** la franja mide 108 dp en vez de 56. Es la observación de Yov en 10.41.
- **A 800 × 600 se puede trabajar,** desplazando la columna o plegando el puente.
- **Lo demás pasa, con pruebas propias:**
  - la suite, 1629 aprobadas, sin fallidas ni omitidas, en una corrida, y `analyze` en cero en una copia limpia;
  - la matriz de 90 combinaciones;
  - en Windows, las tres preferencias sobreviven al reabrir, y la ventana real pasa (el borde, con el script que autorizó la 10.41);
  - la Web y, en el emulador, Android;
  - RNF-002, 5 de 5 válidas, con mediana de 2.80 s; Timonel midió 2.26 s. Varía con el estado del equipo y sigue lejos de los 30 s.
- **Dos salvedades de Codex, correctas:**
  - `analyze` en `qa-r4` da 33 incidencias, todas bajo `build/`: 32 en pruebas guardadas como evidencia de aceptaciones anteriores y una en su propio instrumento, que corrigió. El producto da cero en la copia limpia, con las mismas fuentes, y ese método vale para la reaceptación;
  - la lista del piloto sí difiere de `cc24766`, por 10.34 y 10.35, de antes de la entrega. La frase del prompt de Yov («no cambian contra la base») era inexacta: la entrega no la tocó.

**Yov lo revisó:**
- el informe coincide con la huella de su manifiesto, y las 224 huellas de la evidencia coinciden;
- el árbol de `qa-r4` está intacto: solo se agregó el informe;
- H1 y H2 están en el código como dice Codex, y sus capturas los muestran: el menú sigue abierto tras el primer Atrás, y el panel queda fijo tras «Cerrar».

**Lo que sigue:**
- Carlos mueve el informe a la carpeta del rediseño y lo sube con esta decisión. Tiene que ser antes de mover `qa-r4` otra vez: si el informe queda ahí sin versionar, el cambio de commit se detiene.
- Timonel corrige H1, H2 (con Esc) y H3 en la corrección 1 de la entrega 1, con una prueba que reproduce cada uno, y pone al día `DESIGN.md` 14.3, 14.6 y 14.8. Corre Flutter solo con la luz verde de Carlos, fuera del ensayo y del piloto (10.39).
- Codex reacepta lo corregido, con la suite y `analyze`, H2 en el emulador y los dos casos de 800 × 600 que fallaron.
- La meta sigue: la entrega 1 aceptada el 29 o el 30-oct.

La siguiente decisión es la **10.43**.

### 10.43 · La corrección 1 de la entrega 1, entregada y revisada: pasa a la reaceptación de Codex (25-oct, 12:25)

**Timonel la entregó a las 12:18, con la luz verde de Carlos para Flutter** (`docs/T117-T121-RESULTADOS.md`, «Corrección 1 de la entrega 1», C1.1 a C1.11):
- **H1:** con el panel oculto y el flotante abierto, el botón de la cabecera solo cierra el flotante, en cualquier ancho. El panel sigue oculto y la preferencia no cambia; para fijarlo está «Fijar».
- **H2:**
  - Esc no cerraba el menú porque el foco no entraba en él. Ahora, al abrirse, el foco pasa a la entrada elegida;
  - el menú se anota en `cerrablesDeAtrasProvider` desde el lado del viaje (`SelectorDelModo` y «Colorear por»): el primer Atrás lo cierra, el plano se queda y ese toque no cuenta como el primero del doble Atrás. `BsSelectorDeModo` sigue sin saber nada del viaje;
  - al cerrarse, el foco ya no vuelve al botón a la fuerza, porque en el emulador el botón quedaba sombreado tras Atrás. Según `DESIGN.md` 14.6, si el menú se abrió con el teclado, el foco vuelve solo.
- **H3:** hay una cuarta variante de una línea, con «Acciones» solo con su ícono. A 700 dp, en Contenido y Descarga, la franja va en una línea (56 dp; antes 108). Cuando envuelve, el botón del puente queda al final de la primera línea.
- **Lo que encontró la medida, ya corregido:**
  - con la letra a 2.0, en Carga, un desborde que ya existía y que la matriz de 0.5.5 no veía: 135 dp a 600 y 35 dp a 700;
  - uno de 0.08 dp de la variante nueva a 960 dp. `BsPrimeraQueCabe` mide ahora con la tolerancia de `RenderFlex` y no con medio dp.
- **Cifras:**
  - suite 1677 (piso 1629, más 48), sin fallidas ni omitidas, en una corrida con el código final, y `analyze` en cero. Antes hubo otra suite completa, también 1677, con la versión que devolvía el foco: no es un reintento, porque el código cambió entre las dos;
  - corridas contra `80ae18b`, 38 de las pruebas fallan antes del arreglo, y después pasan todas. Los dos casos de Codex (800 × 600, letra 2.0, Descarga) pasan;
  - en el emulador, H2 pasa en claro y en oscuro.
- **Queda anotado, fuera de 10.42:** a 700 dp en Carga la franja sigue en dos líneas, con el botón en la primera, y a 600 dp va en dos líneas en los tres modos.

**Yov la revisó contra el disco:**
- el árbol coincide con el bloque: 10 archivos cambiados y 2 nuevos (`test/t117_correccion1_test.dart` y `tool/t117_correccion1_android.py`). No cambian `domain/`, `data/`, `pubspec.*`, `lib/main.dart`, los congelados ni la lista del piloto;
- el código hace lo que dice el informe. El cambio en `test/t114_candidata_atras_test.dart` solo agrega una prueba y pone al día el comentario: ninguna prueba vieja se aflojó;
- el instrumento del emulador no corre con otro aparato que `emulator-5554`;
- las capturas del emulador muestran el menú abierto, el menú cerrado sin advertencia tras el primer Atrás y la advertencia con el segundo;
- **dos cosas para la reaceptación:**
  - el foco con el teclado, en Windows y en la Web: si el menú se abrió con el teclado, tras Esc el foco debe volver al botón del modo;
  - `BsPrimeraQueCabe` cambió de tolerancia, y lo usan la cabecera y la franja de la bahía: la matriz de Codex dice si alguna elección cambió.

**Lo que sigue:**
- Carlos sube el bloque de Timonel y el de esta decisión, y mueve `qa-r4` al commit de esta decisión.
- Codex reacepta H1, H2 (Atrás en el emulador y Esc con el teclado) y H3, con su matriz de 92 casos, la suite y `analyze`. RNF-002 no se repite: la corrección no toca la apertura de un plano.
- La meta sigue: la entrega 1 aceptada el 29 o el 30-oct.

La siguiente decisión es la **10.44**.

### 10.44 · La reaceptación de la entrega 1 no pasa por H4: «Acciones» sin nombre accesible en Windows; Timonel corrige (25-oct, 16:40)

**Codex la cerró hoy a las 16:32, sobre `916bf2b`** (`docs/t117/entrega1/reaceptacion-codex.md`, con su evidencia en `build/t117-entrega1-reaceptacion/` de `baystream-qa-r4`):
- **H1 pasa:** el botón cierra el flotante, el panel sigue oculto y la preferencia no cambia, también al cerrar y abrir la app en Windows. Sin flotante, el botón muestra y oculta el fijo, y «Fijar» lo fija.
- **H2 pasa:**
  - en el emulador, en claro y en oscuro, el primer Atrás cierra el menú sin advertencia y el siguiente es el primero del doble Atrás;
  - Esc cierra el menú en Windows y en la Web, abierto con el mouse y con el teclado;
  - abierto con el teclado, tras Esc el foco vuelve al botón del modo: Intro lo reabre y Tab sigue a «Buscar contenedor».
- **La geometría de H3 pasa:** a 700 dp, en Contenido y Descarga, la franja mide 56 dp; cuando envuelve, el botón queda al final de la primera línea. Lo comprobó también en Windows nativo, con el borde a 700 y a 600 dp.
- **H4 · P2 — «Acciones» solo con su ícono no tiene nombre accesible en Windows.** A 700 dp desaparece del árbol accesible, aunque la descripción emergente sí sale. La causa: `_PlanActions` (`loading_plan_controls.dart`) es un `PopupMenuButton` con un hijo propio, que no da nombre ni rol de botón; el motor de Windows toma el nombre de la etiqueta, no de la descripción. En la Web, Chrome sí lo anuncia como botón «Acciones».
- **O1 · P3 — a 800 × 600 con la letra a 2.0, en Contenido, la franja pasa de 126 a 178 dp** y la rejilla pierde 52 dp al abrir. Es el costo del nuevo reparto de la variante que envuelve. Se trabaja desplazando la columna o plegando el puente.
- **El cambio de tolerancia de `BsPrimeraQueCabe` no movió nada más:** solo cambia la elección a 960 × 1000 con la letra a 2.0, en Descarga, donde una variante se pasaba 0.08 dp. Ninguna elección de la cabecera cambia y no hay desbordes nuevos.
- **Cifras:**
  - la suite, 1677 aprobadas, sin fallidas ni omitidas, en una corrida;
  - `analyze` en cero en la copia limpia;
  - la matriz, 92 de 92: los dos casos de 800 × 600 que fallaron cierran el menú con Esc y «Deshacer» responde;
  - la prueba propia de H4, roja.

**Yov lo revisó:**
- el informe coincide con la huella de su manifiesto, y las 238 huellas de la evidencia coinciden. El árbol de `qa-r4` está intacto: solo se agregó el informe;
- H4 está en el código como dice Codex. El árbol accesible de Windows lo muestra: a 700 dp no hay «Acciones» entre «100 %» y «Plegar el panel del buque», y los demás botones de la oficina sí tienen nombre («Mostrar el panel lateral», «Bahía anterior»…);
- **Es más ancho de lo que dice el informe:** a 600 dp, con su rótulo, «Acciones» tampoco es un botón. Windows lo muestra como «texto Acciones. Acciones»: el nombre repetido, sin rol de botón. Viene de antes de T-117; con el ícono solo, el nombre desaparece del todo.

**Lo que sigue:**
- Carlos mueve el informe a la carpeta del rediseño y lo sube con esta decisión.
- Timonel corrige H4 en la corrección 2: «Acciones» como botón con su nombre, en las dos variantes y en los tres clientes, y busca el mismo patrón en lo que tocaron T-117 y T-118.
- **O1 queda anotado como P3 y no se toca ahora.** Arreglarlo cambia otra vez el reparto de la franja y arriesga otra vuelta de aceptación; se puede ver en la entrega 3.
- Codex reacepta solo H4, con la suite y `analyze`.
- La meta sigue: la entrega 1 aceptada el 29 o el 30-oct.

La siguiente decisión es la **10.45**.

### 10.45 · La corrección 2 de la entrega 1, entregada y revisada: «Acciones» ya es un botón con su nombre; pasa a la reaceptación (25-oct, 17:35)

**Timonel la entregó a las 17:27** (`docs/T117-T121-RESULTADOS.md`, «Corrección 2 de la entrega 1»):
- **H4:** «Acciones» es un botón con la etiqueta «Acciones», con el ícono y con el rótulo. Con solicitudes pendientes, el nombre lleva la cuenta («Acciones, 1 solicitud pendiente»). La descripción emergente sigue con el mouse, fuera de la semántica, para que el nombre no se repita.
  - La causa: en Windows, el nombre es la etiqueta más la descripción emergente, y un nodo de texto sin etiqueta se ignora.
- **El mismo patrón, una vez más:** el resumen de una línea del teléfono (`PlanSummaryLine`) era un `InkWell` sin rol de botón; ahora es un botón. No hay otro caso en lo que tocaron T-117 y T-118.
- **El árbol accesible de Windows**, en bancos propios abiertos con `explorer.exe`, antes y después:
  - a 700 dp, «Acciones» no aparecía, y ahora dice «botón Acciones»;
  - a 600 dp decía «texto Acciones. Acciones», y ahora «botón Acciones»;
  - a 560 dp, en el teléfono, igual que a 700.
  En MSAA sale como «botón de comando Acciones», y activado por UIA abre su menú. Nada más cambia en los árboles.
- **Cifras:** suite 1685 (piso 1677, más 8), sin fallidas ni omitidas, en una corrida, y `analyze` en cero. Las 8 pruebas nuevas fallan contra `41f458d` y pasan después.
- **Un tropiezo del instrumento:** al cerrar el menú, activó el «Cerrar» de la barra de título y cerró el banco. El instrumento solo actúa dentro de la ventana del proceso que se le da, así que no podía tocar otra ventana. Timonel repitió 600 y 560 dp.

**Yov la revisó contra el disco:**
- el árbol coincide con el bloque: 4 archivos cambiados y 2 nuevos (`test/t117_correccion2_test.dart` y `tool/t117_correccion2_windows.ps1`). No cambian `domain/`, `data/`, `pubspec.*`, `lib/main.dart`, los congelados ni la lista del piloto;
- el código hace lo que dice el informe: cambia solo la semántica, y las capturas de antes y de después son iguales;
- la comparación de los árboles de Windows coincide: solo cambian «Acciones» y el resumen del teléfono.

**Queda anotado, y no bloquea esta aceptación:**
- **La prueba de Codex que pide la descripción emergente dentro del nodo queda superada.** Con la descripción en la semántica, Windows repite el nombre. Para un botón de ícono se acepta esto: su etiqueta, el rol de botón, que se pueda tocar y la descripción emergente con el mouse.
- **O2 · P3 — los segmentos de `BsSelectorDeModo` repiten el nombre en Windows:** «botón Destino. Destino. El puerto de descarga…». Tienen nombre y rol, pero el lector de pantalla lo dice dos veces.
- **O3 · límite de Flutter:** las entradas de los menús de Flutter se leen como texto y no se activan desde UIA (Invoke); sí se activan con la acción por omisión de MSAA, la que usan los lectores de pantalla. Es del motor, no del producto.
- O1 y O2 se ven en la entrega 3, con lo demás de accesibilidad de la oficina.

**Lo que sigue:**
- Carlos sube el bloque de Timonel y el de esta decisión, y mueve `qa-r4` al commit de esta decisión.
- Codex reacepta solo H4 y el resumen del teléfono, con el árbol de Windows, la suite y `analyze`.
- La meta sigue: la entrega 1 aceptada el 29 o el 30-oct.

La siguiente decisión es la **10.46**.

### 10.46 · La entrega 1 de T-117 y T-118, aceptada; sigue la entrega 2, T-121 (25-oct, 18:10)

**Codex la aceptó hoy a las 17:56, en la segunda reaceptación, sobre `0949488`** (`docs/t117/entrega1/reaceptacion2-codex.md`, con su evidencia en `build/t117-entrega1-reaceptacion2/` de `baystream-qa-r4`):
- **H4 queda cerrado.** En UIA y en MSAA, «Acciones» es un botón con un solo nombre, con el ícono y con el rótulo, y con la cuenta del distintivo en singular y en plural. Invoke abre su menú. El resumen del teléfono también es un botón.
- Sus árboles de Windows, comparados con los de la reaceptación anterior, solo cambian en «Acciones».
- **Cifras:** la suite, 1685 de 1685 en una corrida, sin omitidas; sus pruebas propias, 9 de 9; `analyze` en cero en la copia limpia. No hay hallazgos nuevos.

**Yov lo revisó:** el informe coincide con la huella de su manifiesto, las 85 huellas de la evidencia coinciden, y el árbol de `qa-r4` está intacto.

**La entrega 1 queda aceptada, cuatro días antes de la meta del 29 o el 30-oct.** Pasó por tres rondas de Codex: la aceptación (H1, H2 y H3), la reaceptación (H4) y la segunda reaceptación, que pasa. **El piso de la suite sube a 1685.**

**Queda anotado para la entrega 3:** O1 y O2 (P3), y el arrastre entre dos monitores, que no se pudo probar. O3 es un límite de Flutter.

**Lo que sigue:**
- Carlos mueve el informe a la carpeta del rediseño y lo sube con esta decisión.
- **La entrega 2, T-121: las estadísticas A, «El buque en corte»** (10.37 y 10.38), según la sección 0.9 del informe de la fase 0:
  - Timonel escribe primero `DESIGN.md` (la cifra protagonista a 48 dp y la rampa nueva) y después el código;
  - lleva lo que dejó la entrega 1: cada control con su nombre en el árbol de Windows, y Esc y Atrás para lo que se abre sin ser una ruta;
  - tocar una bahía la abre en el plano. Tocar un puerto para ir a la Lista filtrada va con T-120, en la entrega 3;
  - corre Flutter solo con la luz verde de Carlos.
- Para el ensayo y el piloto con la 3.1.0 sigue la regla de 10.39: no hay Flutter en esas horas, y Carlos pausa a Timonel antes de salir con la laptop.
- Las metas: la entrega 2 hacia el 3-nov, la 3.2.0 publicada a más tardar el 4-nov y la presentación final el 7-nov. La lista del piloto se pone al día al publicar la 3.2.0 (E1.10).

La siguiente decisión es la **10.47**.

### 10.47 · El piloto va hoy en el ECO BORA, con la Web y el Honor; Timonel sigue toda la noche con luz verde (25-oct, 18:55)

**Carlos lo decidió a las 18:44:**
- **El piloto es hoy, en su jornada en el buque ECO BORA,** con un plano real de descarga y uno de carga:
  - la oficina, en la Web, desde su teléfono personal;
  - el muelle, en el Honor, con la app de la prueba interna de Play;
  - las dos con la 3.1.0. La laptop se queda en casa.
- Lo que encuentre (mejoras, cambios y arreglos) se lo pasa a Yov al volver, y Yov lo convierte en tareas.
- **Timonel sigue con la entrega 2 toda la noche, con Fable 5.1 en Ultracode y luz verde para todo lo que la entrega necesita:** Flutter cuantas veces haga falta, siempre un comando a la vez, y abrir y cerrar sus bancos, Chrome con perfil temporal y el emulador. Como la laptop no va al piloto, la regla de 10.39 no lo frena esta vez. Si una tarjeta de permiso no responde, aplica 10.41 o deja el paso anotado para mañana.
- **No cambian:**
  - Git solo de lectura;
  - nada de Firebase ni de publicaciones;
  - el Honor no se toca, porque está en el muelle; las apps instaladas, «PRUEBA T-105» y `baystream-demo17` tampoco;
  - solo datos sintéticos: nada del ECO BORA entra al repositorio ni a las capturas.

La siguiente decisión es la **10.48**.

### 10.48 · La entrega 2, T-121, entregada y revisada: «El buque en corte»; pasa a la aceptación de Codex (25-oct, 20:25)

**Timonel la entregó a las 20:13, con Fable 5.1 en Ultracode, en unas 2 h de reloj** (la fase 0 estimó de 11 a 13 h; `docs/T117-T121-RESULTADOS.md`, «Entrega 2 · T-121», y `DESIGN.md` 15). Corrió Flutter con la luz verde de Carlos (10.47):
- **La página:**
  - la silueta grande (`BsBuqueEnCorte`) con dos pilas por bahía, cubierta y bodega, cuyo alto dice los contenedores o el peso;
  - encima, «N contenedores a bordo» a 48 (`BsEscala.cifraProtagonista`) y la fila de cifras; debajo de cada bahía, su número, su cuenta y su peso, en el mismo eje;
  - cinco paneles: por puerto, llenos y vacíos, por tamaño, carga especial y por naviera;
  - «Ver como tabla», que se cierra con Esc y con Atrás. Tocar una bahía la abre en el plano.
- **La rampa nueva de 0.9.4** entra en `bs_paleta.dart` y sustituye la de `DESIGN.md` 5.5. Se volvió a validar con el script de la skill de dataviz.
- **Cinco componentes nuevos** en `lib/core/design/componentes/`, y las cifras en `estadisticas_del_viaje.dart`, en la capa de presentación. Sale `vessel_profile_view.dart` con su prueba: su casco era otro buque, y lo sustituye la protagonista.
- **Trece desviaciones de 0.9.5,** anotadas en `DESIGN.md` 15.11. Las más visibles:
  - el peso por bahía va como cifra en el pie, no como columna;
  - las pilas van en los dos colores de cubierta y bodega del ícono, con su leyenda;
  - la bahía mide 56 dp por la escala de la letra;
  - «Otros N» sale solo cuando sobran dos o más.
- **Antes de la luz verde,** cuatro revisores sin compilar, con un escéptico por hallazgo, encontraron cinco defectos, ya corregidos: el foco de Esc, la tinta de las bahías bajo la hoja, el selector y la tabla que partían palabras a 360 dp, el anillo con la letra a 2.0 y una prueba de T-97 que buscaba «Total Contenedores».
- **Cifras:**
  - suite 1773 (piso 1685, más 88 netas: 92 nuevas, menos las 3 de la vista borrada, de las que una pasa a T-121, y la referencia de píxeles de T-109), sin fallidas ni omitidas, en una corrida;
  - `analyze` en cero;
  - capturas con datos sintéticos, sin textos cortados ni errores: Windows 58 (el sintético de 977 en 72 bahías y el plano de llegada), la Web 24 y el emulador 24.

**Yov la revisó contra el disco:**
- el árbol coincide con el bloque: 13 archivos cambiados, 10 nuevos y 2 borrados, 25 rutas. `SPRINT-4.md` trae la 10.47 de Yov y no va en el bloque de Timonel. No cambian `domain/`, `data/`, `pubspec.*`, `lib/main.dart`, los congelados ni la lista del piloto;
- en las piezas nuevas no hay `Colors.*` ni naranja; la rampa de `bs_paleta.dart` es la validada, y la cifra protagonista mide 48;
- las pruebas que cambian se ajustan a la vista nueva sin aflojarse:
  - T-97 y T-107 buscan la protagonista en vez de «Total Contenedores»;
  - T-109 deja la referencia de píxeles de la vista vieja y ya no lee el corpus;
  - los censos de T-98c solo dejan de nombrar el archivo borrado;
  - no queda ninguna referencia a `vessel_profile_view.dart`;
- en las capturas, la página es coherente con «Puente de mando», en los dos temas y en los tres clientes;
- **tres cosas para la aceptación:**
  - con pocas bahías (el plano de llegada tiene nueve), la silueta ocupa menos de la mitad del panel, pegada a la izquierda, y la protagonista se ve chica. Con 72 bahías llena el panel y se desplaza;
  - la muestra de «Cubierta» en la leyenda, blanca y con borde, parece una casilla para marcar;
  - el selector «Contenedores / Peso» va solo con íconos cuando no caben los rótulos, y tiene que conservar su nombre en el árbol de Windows (la lección de H4).
- `formatearToneladas` escribe «8366.1 t», sin separador de miles, como en todo el producto; los wireframes de la fase 0 decían «7 419.5 t». Yov recomienda dejarlo así.

**Lo que sigue:**
- Al volver del piloto, Carlos sube el bloque de Timonel y el de 10.47 y 10.48, y mueve `qa-r4` al commit de esta decisión.
- Codex acepta la entrega 2.
- La meta: la entrega 2 aceptada hacia el 3-nov, y la 3.2.0 publicada a más tardar el 4-nov.

La siguiente decisión es la **10.49**.

### 10.49 · Piloto en el ECO BORA, hallazgo 1 (P1): el plano de llegada no deja elegir GTSTC como escala (25-oct, 22:25)

**Carlos lo encontró hoy a las 22:16, en el muelle, con la 3.1.0 en la Web de su teléfono (oficina).** Es el primer defecto del piloto, y lo detectó él mismo.

**Lo que pasó:**
- Abrió el plano de llegada real del ECO BORA. El archivo declara que el buque sale de HNPCR (`LOC+5`) rumbo a JMKWL (`LOC+61`), pero trae contenedores con descarga en GTSTC, el puerto donde opera Carlos.
- La app propuso HNPCR como escala, y quedó confirmada. Con HNPCR, la cuenta dice «0 se descargan»: el menú del modo no ofrece «Descarga», y un contenedor que baja en GTSTC no se puede marcar.
- En «Parámetros del buque» → «Puerto de esta escala», **GTSTC no aparece entre las opciones.** Solo están HNPCR, JMKWL, los puertos de carga (PAMIT, CRPMN, PAONX) y «Sin declarar».

**La causa, en el código de la 3.1.0 (`master`, `v3.1`):**
- `vessel_geometry_page.dart`, `_portOptions`: ofrece el puerto de salida, el siguiente, los puertos de carga de los contenedores y los de las celdas reservadas. **Los puertos de descarga no entran.**
- `vessel_voyage.dart`, `suggestPortOfCall`: la última escala confirmada solo se propone si es la de salida o la siguiente.
- `discharge_provider.dart`, `offersDischarge`: «Descarga» existe solo si algo baja en la escala elegida.
- Resultado: con un archivo cuyo `LOC+61` no es el puerto donde se opera, la descarga, que es la función principal del muelle, no se puede hacer. Es el mismo terreno de T-68 («la escala mal propuesta en planos de llegada»); aquel arreglo se apoyó en `LOC+61`, y este archivo lo trae distinto.

**Esta noche:** la descarga va en papel. Carlos prueba la carga con el `.edi` de carga, si declara GTSTC como salida, e informa cómo se comporta.

**La corrección que propone Yov (decide Carlos):**
- **Una 3.1.1 desde `master` y `v3.1`, no desde `sprint-4`, como dice 10.39:** los puertos de descarga de la carga entran en las opciones de la escala, con su cuenta («GTSTC (n)»). Si la última escala confirmada es uno de ellos, se propone esa.
- La prueba, con un BAPLIE sintético que salga de un puerto A rumbo a C con carga para B: B se puede elegir y «Descarga» aparece. Nada del ECO BORA entra al repositorio.
- El mismo arreglo pasa después a `sprint-4`, para la 3.2.0.

La siguiente decisión es la **10.50**.

### 10.50 · Piloto en el ECO BORA, hallazgos 2 y 3: el listado no entra en una operación publicada, y la fila «AGREGADOS» (25-oct, 22:45)

**Carlos lo encontró a las 22:39, en la Web de su teléfono (oficina).** Con el plan de carga ya funciona la escala GTSTC: la operación quedó publicada en la nube. Después quiso importar el listado de la agencia para ver los números de orden en el plano.

**Hallazgo 2 (P1) — el listado no entra en una operación publicada.**
- La página del listado lo leyó bien (las filas de cada agencia, los llenos y los vacíos, con la equivalencia 40HC → 45G1), pero no lo guarda: «La operación de esta escala ya está publicada y sus fuentes no cambian. Abre la fuente publicada desde «Nube y cuenta»».
- La causa: `operation_sources.dart`, `OperationSources.save`. Una operación publicada solo acepta la misma fuente que ya tiene, con el mismo texto. No acepta una fuente nueva, aunque falte, como el listado.
- En la lista del piloto, el listado entra antes de publicar (1.4 y 1.5, antes de 1.7). Pero en la operación real el listado llega tarde o cambia mientras se carga, como muestra el hallazgo 3. Sin el listado no salen los números de orden en el plano, y «Asignar vacío», que trabaja con los vacíos del listado, no tiene con qué.

**Hallazgo 3 (P2) — la fila «AGREGADOS».**
- La agencia agrega contenedores al final del Excel, debajo de una fila «AGREGADOS». El lector la marca como «1 fila sin entender» y pide corregir el Excel.
- Tiene que entenderla como un encabezado de sección. Falta revisar si las filas de debajo quedaron contadas en la última agencia.

**Esta noche:** se descarta el listado. La carga de llenos sigue por los últimos dígitos del contenedor, y los números de orden y los vacíos van con el listado impreso.

**La corrección que propone Yov para la 3.1.1 (decide Carlos), junto con el hallazgo 1:**
- La oficina puede agregar o reemplazar el listado de una operación publicada, y el muelle lo recibe. Los movimientos registrados no se pierden. Antes hay que revisar cómo viajan las fuentes por la nube y si las reglas publicadas lo permiten, porque las reglas no se tocan sin Carlos.
- El lector entiende «AGREGADOS» como encabezado de sección.
- Las pruebas, con un listado sintético que traiga esa fila. Nada del listado real entra al repositorio.

La siguiente decisión es la **10.51**.

### 10.51 · Piloto en el ECO BORA, hallazgo 4 (P1): sin listado no se registra ninguna carga (25-oct, 22:50)

**Carlos lo encontró a las 22:46, con la cuenta de oficina en la Web.** Al tocar una celda de carga, solo se abre el detalle («Pendiente», con su celda), y «OR / últimos dígitos» sale apagado.
- Que la oficina no registre cargas es el diseño: registra el muelle, y la oficina mira y aprueba cambios.
- **El defecto es otro:** en la 3.1.0, una carga solo se registra a través de su fila del listado. En `loading_controls.dart`, `onLoadingContainerTap`, sin fila la oficina ve el detalle y el muelle recibe «Este contenedor no tiene OR en el listado de la agencia: importa el listado actualizado». «OR / últimos dígitos» se apaga sin listado (`busquedaDeCarga`).
- Con el hallazgo 2, la operación publicada sin listado no admite **ninguna** carga, ni en el Honor ni en la oficina. Un lleno que viene en el plan de carga se tendría que poder cargar por su número de contenedor aunque no haya listado: el número de orden ayuda, pero no es la llave.

**Esta noche:** la carga va en papel. Para probar el flujo del muelle, Carlos puede abrir la Web en una pestaña de incógnito, sin cuenta, como muelle local: el plan de carga con GTSTC y el listado importado. Esas marcas no se sincronizan y se borran al cerrar la pestaña.

**Para la 3.1.1 (decide Carlos), con los hallazgos 1 a 3:** cargar un lleno del plan por su número de contenedor, sin listado. Para los vacíos, sigue haciendo falta el listado (hallazgo 2).

La siguiente decisión es la **10.52**.

### 10.52 · Piloto en el ECO BORA: la carga ya corre; hallazgo 5 (P2), el avance de la bahía 22 sube en la 21 (26-oct, 05:35)

**El camino que funcionó (25-oct, 23:11).** Carlos hizo una copia del plan de carga con otro número de viaje, para tener una operación nueva. En la Web (oficina), eligió GTSTC, importó el listado **antes** de publicar y después publicó; el Honor (muelle) se unió. Con eso:
- salen los números de orden, y «OR / últimos dígitos» funciona;
- se declararon las tapas («Sin tapa · bodega abierta»), y la nube queda al día;
- la carga avanza desde el Honor; a las 05:26 seguía en marcha.

Es la confirmación de los hallazgos 2 y 4: con el listado dentro antes de publicar, la carga funciona.

**Hallazgo 5 (P2) — el avance de la carga se dibuja en la bahía impar.**
- Cargando contenedores de 40 pies en la 22, la barra de avance de la silueta sube bajo la **21**, y la 22, que es la elegida, no muestra avance.
- La causa: `loading_operation.dart`, `displayBay`: una bahía par se cuenta con la impar anterior si esta existe en el plan (22 → 21), y el avance la rotula «21/22» (`operation_progress.dart`).
- En el buque es al revés, como dice Carlos: **la par es la bahía de referencia.** La 22 es la bahía de 40 pies, y la 21 y la 23 son sus dos mitades de 20 pies (lo mismo con 01, 02, 03 o con 17, 18, 19).
- Los movimientos se guardan bien, con su posición en la 22. Lo que está mal es dónde se cuenta y se dibuja el avance.

**La corrección que propone Yov (decide Carlos):** agrupar por la bahía par (21 y 23 → 22) en el avance y en la silueta, con su prueba. Toca `domain/`: en la 3.1.1 es un arreglo de un defecto, así que lo autoriza Carlos.

La siguiente decisión es la **10.53**.

### 10.53 · La aceptación de la entrega 2 no pasa por un P2: con pocas bahías, la silueta queda chica; Timonel corrige (26-oct, 09:40)

**Codex la cerró hoy a las 07:22, sobre `f324499`** (`docs/t121/entrega2/aceptacion-codex.md`, con su evidencia en `build/t121-entrega2-aceptacion/` de `baystream-qa-r4`):
- **H1 · P2 — con pocas bahías, la silueta no es la protagonista «en grande» de 0.9.5.** Con `T100_LLEGADA` (nueve bahías) a 1920, con la letra a 1.0, queda pegada a la izquierda y ocupa menos de la mitad del ancho del panel, en Contenedores y en Peso. Con 72 bahías sí llena el panel y se desplaza. La causa: `BsBuqueEnCorte` arma una fila de ancho intrínseco, con 56 dp por bahía por la escala de la letra, y no reparte el ancho que sobra. Es el primero de los tres puntos de Yov en 10.48.
- **O1 · P3 — la muestra de «Cubierta» parece una casilla para marcar:** blanca, cuadrada, de 12 dp y con borde. En el árbol accesible es texto, no un control. Es el segundo punto de 10.48.
- **Acepta las trece desviaciones de `DESIGN.md` 15.11,** una por una.
- **Lo demás pasa, con pruebas propias:**
  - la suite, 1773 aprobadas, sin fallidas ni omitidas, y `analyze` en cero en la copia limpia;
  - 66 pruebas propias y una matriz de 60 casos: cinco tamaños, dos letras, dos temas y tres juegos de datos;
  - las cifras cuadran con un conteo propio en los tres archivos sintéticos: el total, los llenos y vacíos, los puertos, las navieras, los tamaños y las bahías;
  - en Windows, con UIA y MSAA, «Contenedores» y «Peso» se dicen una vez y con rol de botón, también cuando van solo con íconos (el tercer punto de 10.48). La Web pasa 60 de 60 en Chrome, y Android, seis condiciones en el emulador;
  - la rampa pasa el script de la skill de dataviz en los cuatro fondos de 0.9.4, y la cifra protagonista mide 48.
- **Una salvedad, declarada por Codex:** antes de la corrida válida hubo dos intentos de suite sobre copias mal hechas. A la primera le faltaba `lib/core/design/`; a la segunda, sus manifiestos, y ya llevaba el rótulo del banco. No son reintentos del producto.

**Yov lo revisó:**
- el informe coincide con la huella de su manifiesto, y las 811 huellas de la evidencia coinciden. El árbol de `qa-r4` está intacto: solo se agregó el informe;
- los dos intentos son lo que dice Codex:
  - el primero se cortó al compilar;
  - el segundo falló solo en las pruebas que leen esos manifiestos (`t114_ilustraciones`) y el rótulo (`t88_privacy_policy`);
  - la corrida válida fue sobre una copia cotejada con el árbol, 1 879 archivos, donde solo difiere el registrador de plugins que genera `pub get`.
  
  Vale, y queda una lección: la copia se coteja antes de la primera corrida;
- la captura de la Web a 1920 lo muestra: la silueta de nueve bahías mide menos de 600 de los más de 1 400 px del panel, y a la derecha no hay nada. La muestra de «Cubierta» se ve como una casilla junto al selector.

**La pregunta de 10.52, respondida.** Codex usó un viaje sintético con dos contenedores de 20 pies en la 21, tres de 40 en la 22 y uno de 20 en la 23:
- Estadísticas cuenta cada número por separado: la 21 con 2, la 22 con 3 y la 23 con 1;
- el avance junta la 22 con la 21 («21/22», 5) y deja la 23 sola;
- ninguna de las dos sigue la regla de Carlos, que la bahía de referencia es la par.

Se ve también en `T100_LLEGADA`: Estadísticas dibuja nueve columnas, seis de ellas en cero (las impares vecinas de los de 40). El planificador ahí ve tres bahías: la 02, la 06 y la 10.

**Lo que sigue:**
- Carlos mueve el informe a la carpeta del rediseño y lo sube con esta decisión, antes de mover `qa-r4` otra vez.
- **Timonel corrige H1 y O1** en la corrección 1 de la entrega 2, con una prueba que reproduce cada uno, y pone al día `DESIGN.md` 15.4:
  - cuando las bahías caben, la silueta ocupa el ancho útil del panel: cada bahía crece hasta un tope escrito en 15.4, y si aun así sobra ancho, el casco va centrado;
  - no cambian la escala común de las pilas, el pie en el mismo eje, el desplazamiento cuando no caben ni la página en el teléfono;
  - corre Flutter con la luz verde de Carlos mientras la laptop no vaya al muelle, como en 10.47.
- **La regla de la bahía par no entra en esta corrección:** en Estadísticas, cada bahía sigue siendo su número. Yov propone una sola regla, con la par como referencia, para el avance (la página y la silueta del plano) y para Estadísticas:
  - se escribe una vez en el dominio, en la 3.1.1 (10.52);
  - cuando la 3.1.1 pase a `sprint-4`, Estadísticas la adopta en una tarea propia.
  
  Decide Carlos.
- Codex reacepta H1 y O1, con la suite y `analyze`.
- La meta sigue: la entrega 2 aceptada hacia el 3-nov, y la 3.2.0 a más tardar el 4-nov.

La siguiente decisión es la **10.54**.

### 10.54 · La corrección 1 de la entrega 2, entregada y revisada: con pocas bahías, la silueta llena el panel; pasa a la reaceptación de Codex (26-oct, 11:15)

**Timonel la entregó a las 11:05, con Opus 5.5** (`docs/T117-T121-RESULTADOS.md`, «Entrega 2 · corrección 1», y `DESIGN.md` 15.4):
- **H1:** cuando las bahías caben, se reparten el ancho útil del panel (`BsBuqueEnCorte.repartir`):
  - cada bahía crece hasta un tope de tres veces su mínimo: 168 dp con la letra a 1.0 y 336 a 2.0. Si aun así sobra ancho, el casco va centrado. Con ese tope, desde ocho bahías la silueta llena el panel de 1440;
  - con 600 dp o más de ancho, el alto de las zonas crece en la misma proporción, hasta 1.5 veces: de 72 a 108 dp;
  - no cambian las 72 bahías, el teléfono ni la letra a 2.0 cuando no caben: 56 dp por bahía, el alto base y el desplazamiento.
- **O1:** la muestra de la leyenda es una pila pequeña de tres niveles, de 10 × 17 dp y sin borde. En el árbol accesible sigue siendo texto.
- **Cifras:**
  - 10 pruebas nuevas en `test/t121_entrega2_c1_test.dart`. Contra una copia de `a5dfc9f`, con solo la regla del reparto añadida para que compile, fallan las 8 de H1 y O1, y pasan la regla y la de las 72 bahías;
  - la suite, 1783 de 1783 (antes 1773), sin fallidas ni omitidas, en una corrida, y `analyze` en cero;
  - 154 capturas con datos sintéticos, sin textos cortados ni errores de Flutter: Windows 58, la Web 48 y el emulador 48. En E2C1.6 el informe dice 146; son 154 (26 + 32 + 4 × 24).
- Tras la primera corrida en rojo, Timonel corrigió tres comprobaciones mal planteadas de su prueba: el redondeo de los anchos, las bahías del caso de tres y la medida de la muestra. Ninguna toca lo que miden H1 y O1; por eso el «antes» que cuenta es la corrida contra `a5dfc9f`.

**Yov la revisó contra el disco:**
- el árbol coincide con el bloque: 6 archivos cambiados y 1 nuevo, 7 rutas. No cambian `domain/`, `data/`, `pubspec.*`, `lib/main.dart`, los congelados ni la lista del piloto, y la regla de las bahías pares e impares no se tocó;
- el código hace lo que dice: un `LayoutBuilder` da el ancho del panel y `repartir` lo divide. Si las bahías caben, la silueta va en una caja del ancho del panel, centrada; si no, se desplaza como antes;
- las pruebas miden lo que importa:
  - con nueve bahías, a 1920 y a 1366, las bahías ocupan más del 90 % del panel, sin nada que desplazar, y la proa y la popa quedan a 40 dp o menos del borde;
  - con tres bahías, cada una mide su tope y el casco va centrado;
  - las 72 bahías se desplazan como antes;
- en las capturas, la silueta de nueve bahías va de borde a borde a 1920 y a 1366, en los dos temas. A 1366 con la letra a 2.0 no cabe y se desplaza, como dice la regla. El 977 y el teléfono se ven como antes. La leyenda ya no parece una casilla, y sin el borde la muestra de «Cubierta» se sigue viendo en el tema claro;
- **una cosa para la reaceptación:** en el plano de llegada queda una franja vacía arriba del casco. La cubierta lleva un solo nivel, y su zona reserva el mismo alto que la bodega, ahora de 108 dp. Es la escala común de 15.4, no un defecto; Codex dice si la protagonista cumple con «en grande».

**Lo que sigue:**
- Carlos sube el bloque de Timonel y esta decisión, y mueve `qa-r4` al commit de esta decisión.
- Codex reacepta H1 y O1 en los tres clientes, con la suite y `analyze`, y coteja su copia antes de la primera corrida (10.53). Corre Flutter con la luz verde de Carlos mientras la laptop no vaya al muelle (10.47).
- Siguen abiertas para Carlos dos decisiones de 10.53: la regla de la bahía par y la 3.1.1.
- La meta sigue: la entrega 2 aceptada hacia el 3-nov, y la 3.2.0 a más tardar el 4-nov.

La siguiente decisión es la **10.55**.

### 10.55 · La entrega 2 de T-121, aceptada: las estadísticas ya son «El buque en corte» (26-oct, 13:45)

**Codex la reaceptó a las 13:27, sobre `004ccaa`** (`docs/t121/entrega2/reaceptacion-codex.md`, con su evidencia en `build/t121-entrega2-reaceptacion/` de `baystream-qa-r4`):
- **H1 y O1 quedan cerrados:**
  - con nueve bahías, la silueta se reparte el panel a 1920 (148 dp por bahía) y a 1366 (137), sin nada que desplazar y con zonas de 108 dp;
  - con tres y con cuatro bahías, cada una mide su tope de 168 dp y el casco va centrado;
  - con 72 bahías y en el teléfono, todo sigue como antes;
  - la muestra de la leyenda se reconoce como pila y, en los tres clientes, sigue siendo texto.
- **El punto de 10.54:** la franja vacía arriba del casco se ve, y la protagonista cumple igual con «en grande». Esa reserva dice que la cubierta va casi vacía.
- **Cifras:**
  - la suite, 1783 de 1783, en una sola corrida, sobre una copia cotejada antes de correrla (la lección de 10.53), y `analyze` en cero;
  - su matriz, 80 de 80; Chrome, 60 de 60; Android, 6 de 6; Windows, con UIA y MSAA.
- **Tres tropiezos de su instrumento, declarados y resueltos:**
  - dos pruebas propias de O1 cerraban mal su manejador de semántica; repitió solo esas dos, no la suite;
  - una lectura sin UTF-8 en su recorrido de Android;
  - unas capturas con el puntero encima, que repuso.

**Yov lo revisó:** el informe coincide con la huella de su manifiesto, y las 930 huellas de la evidencia coinciden. El árbol de `qa-r4` está intacto: solo se agregó el informe. El resumen de la suite dice una sola ejecución, con 1783 éxitos y ninguna omitida.

**Con esto:**
- **la entrega 2 de T-117 a T-121 queda aceptada,** una semana antes de la meta del 3-nov. El piso de `sprint-4` sube a **1783**;
- lo que lleva la 3.2.0 ya está hecho: las entregas 1 y 2 (10.38). La entrega 3 va en una 3.2.1, porque la presentación final es el 7-nov. Son T-119 y T-120, con O1 y O2 de la entrega 1 y el arrastre entre dos monitores;
- **siguen abiertas para Carlos** la 3.1.1, con los hallazgos del piloto (10.49 a 10.52), y la regla de la bahía par (10.53).

**Yov propone hacer la 3.1.1 ahora, antes que la entrega 3.** Son defectos P1 de la primera operación real, y la 3.2.0 de la presentación tiene que llevarlos corregidos. La propuesta:
- Timonel trabaja desde `master` y `v3.1`, en la carpeta `proyecto-baystream`, y Codex la acepta;
- entran H1, H3, H4 y H5, con la regla de la par. Tocan `domain/`, y el sí de Carlos es la autorización (10.52);
- H2, el listado que entra en una operación ya publicada, toca cómo viajan las fuentes por la nube y quizá las reglas publicadas: Timonel lo diagnostica y lo propone, y decide Carlos;
- después, el arreglo pasa a `sprint-4`, y de ahí sale la 3.2.0.

**Lo que sigue:**
- Carlos mueve el informe a la carpeta del rediseño y lo sube con esta decisión.
- Carlos decide la 3.1.1 y la regla de la par. Con su sí, Yov escribe el prompt de Timonel.
- La meta sigue: la 3.2.0 publicada a más tardar el 4-nov. La lista del piloto se pone al día al publicarla (E1.10).

La siguiente decisión es la **10.56**.

### 10.56 · La 3.1.1 va (T-122), con dos hallazgos más del piloto: un vacío asignado que ninguna búsqueda encuentra y el arrastre en el teléfono (26-oct, 14:10)

**Carlos aprobó la propuesta de 10.55 a las 13:50:**
- **T-122 · La 3.1.1, con los hallazgos del piloto.** Timonel trabaja desde `master` y `v3.1`, en `proyecto-baystream`; es la excepción a «no cambies de carpeta». Codex la acepta. Entran H1, H3, H4, H5 y los dos hallazgos de abajo; H2 solo se diagnostica y se propone. Las versiones: la 3.1.1 con la compilación 5, y el MSIX 3.1.1.0.
- **La regla de la bahía par es la de Carlos:** la par es la bahía de referencia. Una impar se cuenta con la par vecina que la cubre (21 y 23 con 22), y el grupo se rotula con la par. Se escribe una sola vez en el dominio, en la 3.1.1. Estadísticas la adopta en `sprint-4` cuando la 3.1.1 pase allá.

**Hallazgo 6 (P1) — un vacío asignado a una celda reservada no aparece en ninguna búsqueda.** Carlos lo encontró hoy hacia las 11:17, en el Honor (muelle):
- El supervisor de la portuaria buscaba el OR 48 en su plano de papel y creyó que no se había cargado: lo había anotado en la bahía 26 y lo olvidó. Para ayudarlo, Carlos lo buscó en la app.
- El OR 48 es un vacío del listado que Carlos asignó a las 10:38 a la única celda reservada de la bahía 26. El plano lo muestra cargado, con su OR, y su detalle dice «Cargado», con su celda y su hora.
- Pero la búsqueda general, con el número completo, dice «Sin resultados». «OR / últimos dígitos» tampoco lo ofrece, ni por su OR ni por sus dígitos: con «48» salen dos llenos cuyo número termina en 48. Fue el único contenedor que no apareció.
- **La causa, en la 3.1.0:**
  - la búsqueda general (`container_search_delegate.dart`) solo recorre `voyage.containers`, el BAPLIE, donde la celda reservada no trae número de contenedor (`vessel_overview_page.dart`, línea 462);
  - `LoadingOperation.search` (`loading_operation.dart`, línea 81) solo da las filas del listado cuyo contenedor está numerado en el plan de carga (`numbered`); un vacío asignado a una reserva no lo está;
  - el vacío vive solo como `assignedContainer` en el estado de la operación. De ahí lo leen el plano, su detalle y el BAPLIE de salida (`departure_baplie_writer.dart`); las búsquedas no.
- Por eso fue el único: era el único vacío cargado en una celda reservada.
- **La corrección:** las dos búsquedas encuentran el vacío asignado como a los demás, la general por su número y la de carga por su OR y sus últimos dígitos, con su celda y «Ya cargado». Timonel revisa qué otras vistas que listan contenedores lo pierden.

**Hallazgo 7 (P2) — en el teléfono, el arrastre no llega al otro extremo de la bahía.**
- Al mantener presionado un contenedor, se levanta y sigue al dedo, pero el plano no se desplaza cuando el dedo llega al borde. La celda de destino, fuera de la vista, no se alcanza.
- **La causa:** `PlanDragCell` (`plan_drag_confirmation.dart`) es un `LongPressDraggable` dentro de los dos `SingleChildScrollView` de `PlanZoomViewport` (`bay_plan_view.dart`), y nada desplaza la vista durante el arrastre. Con dos dedos, el gesto se lo lleva el zoom.
- Mientras tanto, el cambio se pide con el formulario de «Pedir cambio».
- **La corrección:** durante el arrastre, el plano se desplaza solo, en los dos ejes, cuando el dedo o el mouse se acercan al borde, también con zoom. Al soltar, cuenta la celda que queda bajo el dedo.

**Lo que sigue:**
- Carlos sube esta decisión.
- Timonel hace T-122 con Flutter, mientras la laptop siga en casa (10.47). Codex la acepta.
- Carlos publica la 3.1.1 con la sección 4 de la lista del piloto cuando el ECO BORA termine, no durante la operación.
- Después, la 3.1.1 pasa a `sprint-4`, y de ahí sale la 3.2.0, a más tardar el 4-nov.

La siguiente decisión es la **10.57**.

### 10.57 · T-122, la 3.1.1, entregada y revisada: seis hallazgos corregidos y una corrección antes de Codex, por el BAPLIE de salida (26-oct, 16:45)

**Timonel la entregó a las 16:32** (`docs/T122-RESULTADOS.md`, en `master` sobre `7488321`):
- **H1:** los puertos de descarga entran en las opciones de la escala con su cuenta («GTSTC (7)»), y se proponen si fueron la última escala confirmada. «Descarga» aparece sola.
- **H3:** «AGREGADOS» es un encabezado de sección. Sus filas se cuentan en «AGREGADOS: n» y no en la última agencia, como pasaba en la 3.1.0.
- **H4:** en el muelle, un lleno del plan sin fila en el listado se carga por su número, tocando su celda o con «OR / últimos dígitos», que ya no se apaga sin listado. La oficina sigue sin registrar cargas, y los vacíos siguen necesitando el listado.
- **H5:** la regla de la par vive en `reference_bay.dart`. La impar va con la par vecina que está en el plano, no con la convención de 02, 06, 10…, porque A01 trae una 044. El avance y la silueta del plano ya suben bajo la 22.
- **H6:** el vacío asignado sale en «OR / últimos dígitos» («Ya cargado»), en la búsqueda general con su celda, y en la Lista. Las alertas, la comparación de viajes y las estadísticas leen el BAPLIE; quedan para `sprint-4`.
- **H7:** durante el arrastre, el plano se desplaza solo en los dos ejes cuando el dedo o el mouse se acercan al borde, también con zoom (`EdgeDraggingAutoScroller`), y al soltar cuenta la celda que queda bajo el dedo.
- **H2, solo diagnóstico** (sección 8): las reglas publicadas no dejan cambiar el manifiesto de las fuentes, y `join` rechazaría trozos nuevos. Hace falta tocar las reglas: el listado con revisión, `replaceSource` en la oficina y el muelle escuchando el documento de la operación. Los movimientos no se pierden. Decide Carlos.
- **La versión:** 3.1.1, compilación 5, y el MSIX 3.1.1.0. `pubspec.lock` no cambia.
- **Cifras:**
  - 25 pruebas nuevas: 14 de los hallazgos, 3 del arrastre y 8 del dominio. El informe dice 26 y 15 en dos lugares; son 25 y 14;
  - contra la 3.1.0, 16 de las 17 de los hallazgos y el arrastre fallan, y una ya pasaba (la impar sola);
  - la suite, 1396 de 1396 en una corrida (el piso de `master` es 1371), y `analyze` de `lib/` y `test/` en cero. El proyecto entero arrastra 13 avisos de copias viejas en `build/t112acc`, fuera de Git;
  - 80 capturas sintéticas en los tres clientes y los dos temas.

**Yov la revisó contra el disco:**
- el árbol coincide con el bloque: 30 rutas, 20 cambiadas y 10 nuevas. Los documentos de Carlos en `docs/` no se tocaron. No cambian `lib/main.dart`, las reglas, los congelados, la lista del piloto ni `pubspec.lock`. En lo cambiado no hay datos del piloto;
- las pruebas viejas que cambian de expectativa siguen la regla nueva, no se aflojan:
  - T-68 cambia su puerto ajeno: PAMIT ahora es puerto de descarga en su archivo;
  - T-76 y T-78 pasan a la par de referencia;
  - T-93 pide el MSIX 3.1.1.0;
- una carga sin OR sube a la nube: el borrador quita los campos vacíos, y las reglas publicadas aceptan `load_full` sin `order`;
- «AGREGADOS» como sección propia no cambia los grupos de los vacíos, que van por tipo, puerto y línea. Yov recomienda dejarlo así: es lo que dice el Excel;
- las capturas del teléfono muestran cada arreglo: las fichas de la escala, «AGREGADOS: 2», «sin OR en el listado», el avance bajo la 22, el vacío en la búsqueda general con su celda y el arrastre que llega al borde;
- **un defecto (P1) que abre H4:** el BAPLIE de salida (`departure_baplie_writer.dart`, líneas 64 a 71) exige la fila del listado de cada lleno cargado que no venía en el plano de llegada. Si falta, se detiene: «El contenedor cargado … no está en el listado». Con H4, un lleno cargado sin fila deja la operación sin BAPLIE de salida, y mientras H2 siga abierto, la oficina tampoco puede importar el listado después. El informe lo nombra en 8.3, pero ninguna prueba lo cubre;
- **una nota (P3):** la par se busca en el plano que se dibuja, el de carga. Si una bahía de 40 solo viene en el plano de llegada, sus mitades de 20 van en filas propias en el avance de la descarga (T-78). No es un error; se vuelve a ver con Estadísticas en `sprint-4`.

**Lo que sigue:**
- Carlos sube T-122 y esta decisión.
- Timonel hace la corrección 1 de T-122 en el mismo chat: el BAPLIE de salida con los llenos cargados sin fila, con los datos del plan de carga y una prueba roja antes.
- Después, Codex acepta T-122 con su corrección, y Carlos publica la 3.1.1 cuando termine la operación del buque.
- H2 espera la decisión de Carlos sobre las reglas; no va en la 3.1.1.

La siguiente decisión es la **10.58**.

### 10.58 · La corrección 1 de T-122, entregada y revisada: el BAPLIE de salida ya lleva los llenos sin fila; la 3.1.1 pasa a la aceptación de Codex (26-oct, 17:10)

**Timonel la entregó a las 16:58, sobre `d05bacf`** (`docs/T122-RESULTADOS.md`, sección «8bis»):
- **El arreglo:** un lleno cargado sin fila en el listado sale en la celda donde quedó, con el grupo de segmentos que le dio el plan de carga: `LOC+147` con la posición real y, tal cual, el peso, los puertos, la línea, la carga peligrosa y lo que el lector no modela. Así ya salía lo que sigue a bordo. Timonel no usó la fila armada desde el plan, porque exigiría un VGM que el plan muchas veces no trae y perdería segmentos: no se inventa nada.
- Con fila, todo sigue igual: los datos exactos salen del listado. Un vacío asignado sin fila sigue pidiendo el listado, ahora con su aviso propio: su tara y su tipo exactos solo están en la fila.
- La página dice «n llenos van con los datos del plan de carga porque no tienen fila en el listado: …».
- **Otras salidas:** ninguna exige la fila. Las exportaciones CSV, JSON y PDF y la comparación leen el viaje; la bitácora se exporta sin listado; el cierre no mira las fuentes; el avance, la validación de carga y la bandeja de cambios usan la fila solo si existe.
- **Cifras:**
  - 5 pruebas nuevas: antes del arreglo, 3 fallan con «no está en el listado»;
  - la suite, 1401 de 1401 en una corrida, y `analyze` de `lib/` y `test/` en cero;
  - la captura de la página, en la Web y en los dos temas.
- T-82 cambia de expectativa: el cargado ausente del listado sale con el plan, sin VGM inventado, y el vacío asignado sin fila sigue deteniéndose.
- Los BAPLIE sintéticos del banco llevan ahora el sobre EDIFACT completo, que la salida exige. Las capturas de T-122 se tomaron sin él y traen el aviso «faltan 4 segmentos»; no cambian el resultado.
- El informe corrige la cuenta de pruebas nuevas de T-122: 25, y 14 en el archivo de los hallazgos.

**Yov la revisó contra el disco:**
- el árbol coincide con el bloque: 8 rutas, 6 cambiadas y 2 nuevas. Lo demás de T-122 no cambia;
- el escritor hace lo que dice:
  - con fila, sale como antes;
  - sin fila, sale el grupo del plan con la posición real, y el contenedor queda en la lista de los sin fila;
  - sin grupo en el plan (un vacío asignado), se detiene con su aviso;
- la prueba de T-82 no se afloja: pide el peso del plan, que no haya VGM y la lista de los sin fila, y sigue exigiendo la detención para el vacío;
- la captura muestra la página con el aviso y «Guardar BAPLIE de salida» activo;
- **una nota (P3, de antes):** la página dice «1 contenedores a bordo en la salida». Se corrige en `sprint-4`.

**Lo que sigue:**
- Carlos sube la corrección y esta decisión, y mueve `qa-r4` al commit de la corrección en `master`.
- Codex acepta T-122 con su corrección, en los tres clientes y con datos sintéticos.
- Si pasa, Carlos publica la 3.1.1 con la sección 4 de la lista del piloto cuando termine la operación del buque.
- Después, la 3.1.1 pasa a `sprint-4`.

La siguiente decisión es la **10.59**.

### 10.59 · La aceptación de T-122 no pasa por un P2: un vacío con número en el plan se carga sin listado y con tara 0; Timonel corrige (26-oct, 18:10)

**Codex la cerró hoy a las 17:55, sobre `aa01c27`** (`docs/t122/aceptacion-codex.md`, con su evidencia en `build/t122-aceptacion/` de `baystream-qa-r4`):
- **A1 · P2 — un vacío con número en el plan de carga se carga sin listado:**
  - sin listado, «OR / últimos dígitos» ofrece un vacío que el plan de carga trae con su número, como «sin OR en el listado». El diálogo dice «Tara real: 0 kg» y deja confirmar, y queda cargado como `load_full`;
  - va contra 10.51 y el encargo de T-122: la excepción sin listado es solo para los llenos, y los vacíos siguen necesitando su fila;
  - la causa: `LoadingOperation.unlistedRows` no mira si el contenedor es lleno, y `ExportListRow.fromPlan` pone la tara en 0 cuando el plan no la trae.
- **Lo demás pasa, con pruebas propias:**
  - H1, H5 y H6;
  - H3, y Codex acepta contar «AGREGADOS» aparte de la última agencia;
  - H4 con los llenos: el movimiento sube sin la clave `order`, que las reglas publicadas aceptan. Pasa también la corrección 1: la salida conserva el grupo del plan y solo cambia `LOC+147`;
  - H7, con dedo y con mouse, con y sin zoom, en los tres clientes;
  - Codex acepta el P3 de 10.57: una bahía de 40 que solo viene en el plano de llegada no empareja las mitades del plan de carga.
- **Cifras:**
  - la suite, 1401 de 1401, en una sola corrida, sobre una copia cotejada antes de correrla;
  - `analyze` en cero en la copia limpia;
  - las compilaciones de Windows, la Web y Android salen bien, y el `version.json` de la Web dice 3.1.1 y 5;
  - una regresión de lo que usa el piloto, con datos sintéticos y sin nube, pasa: descargar, cargar, deshacer, asignar un vacío, pedir un cambio y generar la salida.
- **Dos observaciones (P3):**
  - O1: el diagnóstico de H2 tiene dos matices. `join` ignora los trozos de un tipo que el manifiesto no declara, y la frase de 8.3 de que el escritor exige la fila quedó vieja después de 8bis. El fondo del diagnóstico sigue siendo correcto;
  - O2: la Web del banco lanza un error al arrancar, que viene de leer el tamaño de un `RenderBox` todavía sin dibujar, en el recorrido del foco. La página se dibuja y todo funciona; falta saber si viene del producto o del panel del banco.

**Yov lo revisó:** el informe coincide con la huella de su manifiesto, y las 304 huellas de la evidencia coinciden. El árbol de `qa-r4` está intacto: solo se agregó el informe. A1 está en el código como dice Codex, y su captura de Windows lo muestra: «MNLU0000811 · sin OR en el listado», «Tara real: 0 kg» y «Confirmar carga» activo.

**Yov propone mantener la regla de 10.51:** sin listado, solo se cargan los llenos. Un vacío necesita su fila: de ahí sale su tara exacta, y la salida la necesita. Cargarlo con el peso del plan sería una regla nueva, y la decide Carlos. Lo que de verdad resuelve el listado que llega tarde es H2.

**Lo que sigue:**
- Carlos mueve el informe de Codex a `proyecto-baystream` y lo sube en `master`. Después sube esta decisión.
- Timonel hace la corrección 2 de T-122, en el mismo chat:
  - A1: sin listado, solo se cargan los contenedores que el plan declara llenos. Los vacíos con número y los que no traen estado necesitan su fila, en la búsqueda, en el toque de la celda y en el borrador;
  - O1: corrige 8.2 y 8.3 de su informe;
  - O2: averigua si el error viene del producto y si es nuevo de la 3.1.1. Solo si lo es, lo corrige.
- Codex reacepta A1, con la suite y `analyze`, y mira O2.
- La 3.1.1 se publica cuando pase y la operación del buque haya terminado.

La siguiente decisión es la **10.60**.

### 10.60 · La corrección 2 de T-122, entregada y revisada: sin listado solo se cargan los llenos; pasa a la reaceptación de Codex (26-oct, 18:55)

**Timonel la entregó a las 18:40, sobre `6086bb5`** (`docs/T122-RESULTADOS.md`, sección «8ter»):
- **A1:** la regla de 10.51 sigue. Sin fila en el listado, solo se cargan los contenedores que el plan declara llenos:
  - `unlistedRows` filtra los llenos;
  - `LoadingOperation.needsRow` da el motivo: «El vacío … espera el listado de la agencia: su fila trae la tara y el tipo exactos», o «… no declara lleno ni vacío en el plan»;
  - el borrador rechaza con ese motivo una fila sin OR que no sea de un lleno, aunque alguien la pase;
  - en el muelle, tocar ese vacío no abre «Confirmar carga» y avisa que espera el listado. «OR / últimos dígitos» no lo ofrece.
- **O1:** 8.2 y 8.3 del informe quedan corregidos como dijo Codex. La conclusión de H2 no cambia.
- **O2:** el error de la Web al arrancar es del panel del banco de T-122, no del producto: con nombres legibles, la pila lleva al `InkWell` de la pestaña «Banco T122», que el banco pone encima de la app. El banco de T-99, el producto sin ese panel, da cero errores al arrancar en `master` y en una copia limpia de la 3.1.0. No se toca.
- **Cifras:**
  - 3 pruebas nuevas, las 3 rojas antes del arreglo;
  - la suite, 1404 de 1404 en una corrida, y `analyze` de `lib/` y `test/` en cero;
  - 12 capturas sintéticas de la Web, en los dos temas: el vacío con número y el sin estado dan el aviso, y el lleno se carga.

**Yov la revisó contra el disco:**
- el árbol coincide con el bloque: 9 rutas, 6 cambiadas y 3 nuevas. El código hace lo que dice;
- **una cosa antes del commit:** `loading_controls.dart` quedó entero con fin de línea de Windows (CRLF), y el repositorio lo guarda con LF. El cambio real son 9 líneas, pero así el commit cambiaría las 1028. Carlos lo devuelve a LF con un comando antes de `git add`, y `git diff --stat` lo comprueba.

**Lo que sigue:**
- Carlos sube la corrección 2 y esta decisión, y mueve `qa-r4` al commit de la corrección.
- Codex reacepta A1 en los tres clientes, con la suite, `analyze` y la regresión, y comprueba O2 con su propio banco.
- Si pasa, Carlos publica la 3.1.1 cuando termine la operación del buque.

La siguiente decisión es la **10.61**.

### 10.61 · T-122 aceptada: la 3.1.1 queda lista para publicar (26-oct, 20:00)

**Codex la reaceptó a las 19:39, sobre `cf07a17`** (`docs/t122/reaceptacion-codex.md`, con su evidencia en `build/t122-reaceptacion/` de `baystream-qa-r4`):
- **A1, cerrado en los tres clientes:**
  - sin listado, ni el vacío con número ni el contenedor sin estado se ofrecen, y tocar su celda avisa que esperan el listado;
  - el borrador los rechaza aunque se le pase una fila que diga «lleno»;
  - el lleno sin fila se sigue cargando, sin la clave `order`, y su salida conserva el grupo del plan (corrección 1);
  - con el listado importado, el vacío se carga como antes, con su OR y su tara de 3900 kg.
- **O1, corregido:** 8.2 y 8.3 del informe de Timonel dicen lo que pasa en el código.
- **O2, aislado:** el banco de T-99 compilado con la 3.1.1 y con la 3.1.0 arranca sin errores. El error es del panel del banco de T-122, no del producto.
- **Cifras:**
  - la suite, 1404 de 1404, en una sola corrida, sobre una copia cotejada antes de correrla;
  - `analyze` en cero en la copia limpia;
  - siete pruebas propias, aprobadas en su primera corrida, y la regresión de la aceptación anterior.

**Yov lo revisó:** el informe coincide con la huella de su manifiesto, y las 198 huellas de la evidencia coinciden. El árbol de `qa-r4` está intacto: solo se agregó el informe. El resumen de la suite dice una sola ejecución, con 1404 éxitos y ninguna omitida.

**Una corrección a 10.60:** el commit no habría cambiado las 1028 líneas de `loading_controls.dart`. La carpeta de Codex lo muestra: sus archivos salen con CRLF y en el repositorio están con LF, así que el Git de Carlos convierte el fin de línea al sacar los archivos y al guardarlos. El paso de normalizar no hizo daño: `cf07a17` cambió 9 archivos, con 465 líneas añadidas y 41 quitadas.

**Con esto:**
- **T-122 queda aceptada.** La 3.1.1 es `master` con el informe de Codex encima, y se etiqueta `v3.1.1`.
- **Carlos la publica cuando termine la operación del buque**, con la sección 4 de la lista del piloto y la versión nueva:
  - Windows: el MSIX 3.1.1.0;
  - Android: el AAB 3.1.1 (5), en la prueba interna de Play;
  - la Web: la 3.1.1 (5), con `firebase deploy --only hosting --project baystream-app`.
- **Sigue abierto:**
  - H2, que necesita tocar las reglas: decide Carlos con la propuesta de la sección 8;
  - llevar la 3.1.1 a `sprint-4`, para la 3.2.0;
  - lo anotado para `sprint-4`: la regla de la par en Estadísticas, los vacíos asignados en las alertas, la comparación y las estadísticas, y «1 contenedores» en la salida.
- La meta sigue: la 3.2.0 publicada a más tardar el 4-nov, y la presentación final el 7-nov.

La siguiente decisión es la **10.62**.

### 10.62 · La 3.1.1, publicada en los tres clientes (26-oct, 20:15)

**Carlos la publicó y avisó a las 20:09**, con la sección 4 de la lista del piloto y la versión nueva. Yov revisó la carpeta:
- **Git:** `master` en `34d8838`, igual que `origin/master`, con la etiqueta `v3.1.1` («BayStream 3.1.1, los hallazgos del piloto (T-122)»).
- **Windows:** `BayStream_3.1.1.0.msix`, de 25,3 MB, con la identidad 3.1.1.0 de `CN=BayStream` y el SHA-256 `7617CC8889BCDD44C46964772B2DF48D50D0D8C2EA1E335E5F7E134CCE20D73E`, el mismo de su `.sha256`. El MSIX 3.1.0.0 sigue en `build\t93`, para volver.
- **Android:** el AAB de 51,1 MB, con `versionName` 3.1.1 (compilación 5), para la prueba interna de Play. El Honor se actualiza por el enlace de la prueba.
- **Web:** la compilación dice 3.1.1 y 5 en `version.json`, con 57 archivos, como la 3.1.0.

**Lo que sigue:**
- Llevar la 3.1.1 a `sprint-4`, para la 3.2.0. Carlos mezcla `master` en `sprint-4`; Timonel resuelve lo que choque con el rediseño, y Codex lo acepta.
- H2: decide Carlos, con la propuesta de la sección 8 de `docs/T122-RESULTADOS.md`.
- Lo anotado para `sprint-4` en 10.61.
- La 3.2.0 publicada a más tardar el 4-nov, con la lista del piloto al día, y la presentación final el 7-nov.

La siguiente decisión es la **10.63**.

### 10.63 · T-123: la 3.1.1 entra en `sprint-4` con una mezcla; Timonel resuelve dos conflictos (26-oct, 20:25)

**Carlos lo decidió a las 20:11:** la 3.1.1 pasa a `sprint-4` ya, para que la 3.2.0 de la presentación lleve los arreglos del piloto. Es **T-123**.

**Cómo:**
- Carlos mezcla `master` en `sprint-4` con `git merge --no-ff --no-commit master`, en la carpeta del rediseño. Así la historia queda unida y, cuando la 3.2.0 vuelva a `master`, la 3.1.1 ya estará adentro.
- Timonel resuelve los conflictos y adapta lo de T-122 al rediseño, con Flutter. No ejecuta git que escriba.
- Carlos cierra la mezcla con el commit, y Codex la acepta.

**Lo que Yov vio al simular la mezcla en una copia aparte**, fuera de las carpetas de Carlos:
- la base común es `38965b8`. Desde ahí, `master` cambió 40 archivos y `sprint-4`, 79; los dos tocaron cinco;
- **dos conflictos, de un trozo cada uno:**
  - `vessel_overview_page.dart`: una importación. Cada lado agregó la suya, y quedan las dos;
  - `loading_controls.dart`: el resumen del plan de carga y `busquedaDeCarga`. El rediseño lo hizo en fichas (14.7) y con la variante de solo icono (10.40); la 3.1.1 dejó «OR / últimos dígitos» disponible sin listado y agregó el aviso de que los vacíos esperan el listado. Se queda el diseño del rediseño, con el comportamiento de la 3.1.1;
- **tres archivos se mezclaron solos, pero los dos lados los tocaron:** `bay_plan_view.dart` (H6), `loading_plan_controls.dart` (H4) y `plan_drag_confirmation.dart` (H7). Hay que revisarlos por dentro. En el rediseño la columna central se desplaza entera (T-117), así que H7 se comprueba en esa columna, en el teléfono y en la oficina.

**Lo que no cambia:**
- el comportamiento de la 3.1.1, el aceptado en 10.61, y el rediseño aceptado en 10.46 y 10.55;
- lo de `domain/` y `data/` que entra es el de la 3.1.1, autorizado en 10.52 y 10.56. Nada más del dominio;
- la regla de la par en Estadísticas, y lo demás anotado en 10.61, van en la tarea siguiente, no en esta mezcla.

**Las cifras esperadas:** el piso de `sprint-4` es 1783, y la 3.1.1 trae 33 pruebas más. Se esperan unas 1816.

**Lo que sigue:**
- Carlos sube esta decisión y hace la mezcla.
- Timonel hace T-123 en un chat nuevo en la carpeta del rediseño, con Fable 5.1.
- Codex la acepta.
- Después: la regla de la par en Estadísticas y lo anotado en 10.61, y la 3.2.0 a más tardar el 4-nov.

La siguiente decisión es la **10.64**.

### 10.64 · T-123 entregada y revisada: la 3.1.1 ya está dentro del rediseño; pasa a la aceptación de Codex (26-oct, 21:35)

**Timonel la entregó a las 21:22** (`docs/T123-RESULTADOS.md`), con la mezcla abierta sobre `e4156ad` y `master` en `34d8838`:
- **Los dos conflictos:**
  - en `vessel_overview_page.dart` quedan las dos importaciones;
  - en `loading_controls.dart` se queda el diseño del rediseño (las fichas de 14.7 y la variante de solo icono de 10.40), con el comportamiento de H4: «OR / últimos dígitos» solo espera a que el plan esté leído, nunca al listado. El aviso de H4 pasa a una ficha de revisar en `resumen_del_modo.dart`: «Sin listado de agencia: los llenos se cargan por su número; los vacíos esperan el listado».
- **Lo que se mezcló solo, revisado por dentro:** H6 cayó bien en la rejilla del rediseño, y H4 en la tira del teléfono bajo. H7 encaja con la columna que se desplaza: en la oficina, el desplazable vertical más cercano a la celda es la columna entera, y es lo que se desplaza. Ningún otro choque.
- **Las pruebas:** las de T-122 pasan con un solo cambio. Las de pantalla montan el plano a 360 × 800, el teléfono del muelle, porque a 800 dp el plano suelto del rediseño se arma como oficina. Ninguna prueba del rediseño esperaba la regla vieja, y ninguna se afloja. Una prueba nueva, `t123_mezcla_test.dart`, con 5 casos: H4 en la oficina y en el teléfono, y H7 en la columna de la oficina, con dedo y con mouse.
- **Cifras:**
  - la suite, 1821 de 1821 en una corrida (1783, más 33 de la 3.1.1 y 5 de T-123), y `analyze` en cero;
  - 103 capturas sintéticas en los dos temas: la Web 40, Windows 23 por UIA, sin mouse, y el emulador 40.
- **Dos notas de Timonel:**
  - en el emulador, H7 necesitó tres corridas: en las dos primeras no se levantó la celda, y no aisló la causa;
  - con la 21 elegida, la ficha de la bahía dice «Bahía 22: 7 contenedores, 1 celda reservada, 57.7 t…; por cargar cub. 27». Las cifras son de la 21, y el rótulo y lo pendiente, del grupo de la 22. Lo deja para la tarea siguiente.

**Yov la revisó contra el disco**, comparando la carpeta con la misma mezcla hecha en una copia aparte:
- fuera de lo que la mezcla deja listo solo, cambian exactamente las 10 rutas del bloque: los dos conflictos, cuatro archivos ajustados y cuatro nuevos. No quedan marcas de conflicto, y `SPRINT-4.md` no se tocó;
- la resolución hace lo que dice: el plano y la Lista usan lo que va a bordo con los vacíos asignados, «OR / últimos dígitos» espera solo al plan, y los rótulos de las filas sin OR usan el número;
- el cambio de las pruebas de T-122 es solo el tamaño de la vista: siguen probando el muelle, y la oficina la prueba T-123;
- al cerrarse, el commit de la mezcla tiene que dar, contra `e4156ad`, 45 archivos con 4882 líneas añadidas y 166 quitadas;
- **la nota de la ficha es un P2 de presentación para antes de la 3.2.0:** el rótulo dice una bahía y las cifras son de otra. Va en la tarea siguiente, con la regla de la par en Estadísticas.

**Lo que sigue:**
- Carlos cierra la mezcla con el bloque de Timonel y sube esta decisión, y mueve `qa-r4` al commit de la mezcla.
- Codex acepta T-123: la 3.1.1 dentro del rediseño, en los tres clientes, sin romper las entregas 1 y 2. Mira también si H7 en el emulador falla por el instrumento o por el producto.
- Después, T-124: la regla de la par en Estadísticas y en la ficha de la bahía, y lo anotado en 10.61.

La siguiente decisión es la **10.65**.

### 10.65 · T-123 aceptada: la 3.1.1 ya vive en el rediseño; sigue T-124 y después la 3.2.0 (26-oct, 23:45)

**Codex la aceptó a las 23:29, sobre `b6a8d95`** (`docs/t123/aceptacion-codex.md`, con su evidencia en `build/t123-aceptacion/` de `baystream-qa-r4`):
- la 3.1.1 conserva en el rediseño H1, H3, H4 con sus dos correcciones, H5, H6 y H7, en los tres clientes, y el rediseño de las entregas 1 y 2 no se rompió: las fichas, la variante de solo icono y «Acciones» con su nombre en Windows;
- **H7 pasa**, con y sin zoom. Las dos corridas de Timonel en que la celda no se levantó son del instrumento (O1, P3): su conductor del emulador puede dejar un contacto activo y reutilizar su identificador, y con eso la celda ya no se levanta. Con el contacto liberado, el producto la levanta y suelta en la celda correcta;
- **la ficha de la bahía queda como P2 para T-124**, antes de la 3.2.0: con la 21 elegida dice «Bahía 22» con las cifras de la 21, y la 22 de verdad tiene 11 contenedores;
- O2 (P3): el error de arranque es del panel del banco de T-122, como ya se sabía;
- **cifras:** la suite, 1821 de 1821, en una sola corrida, sobre una copia cotejada; `analyze` en cero.

**Yov lo revisó:** el informe coincide con la huella de su manifiesto, y las 704 huellas de la evidencia coinciden. El árbol de `qa-r4` está intacto: solo se agregó el informe. El resumen de la suite dice una sola ejecución, con 1821 éxitos.

**Con esto:**
- **T-123 queda aceptada.** El piso de `sprint-4` sube a **1821**.
- **T-124 · La regla de la par en la presentación**, con Timonel:
  - P2: la ficha de la bahía dice lo de la bahía que se ve con su número, y lo del grupo con el rótulo de su par;
  - Estadísticas cuenta cada impar con la par que la cubre, con la regla de `reference_bay.dart`, como el avance (10.53 y 10.56);
  - P3: «1 contenedores» en la página del BAPLIE de salida;
  - O1: el conductor del arrastre del emulador suelta siempre el contacto;
  - solo una propuesta, sin código: si las alertas, la comparación de viajes y las estadísticas deben contar los vacíos asignados, como ya lo hacen la Lista y las búsquedas.
- **Después, T-125 · La 3.2.0:**
  - la versión 3.2.0, compilación 6, y el MSIX 3.2.0.0;
  - la lista del piloto al día (E1.10);
  - la mezcla de `sprint-4` en `master`, con la aceptación de Codex;
  - la publicación, a más tardar el 4-nov.
- La entrega 3 (T-119 y T-120) va en la 3.2.1 (10.38), y H2 espera la decisión de Carlos.

La siguiente decisión es la **10.66**.

### 10.66 · T-124 entregada y revisada: la regla de la par llega a la ficha de la bahía y a Estadísticas; pasa a la aceptación de Codex (27-oct, 01:00)

**Timonel la entregó sobre `2cce28f`, y Carlos la pasó a las 00:49** (`docs/T124-RESULTADOS.md`, con la evidencia en `build/t124/`, fuera de Git):
- **P2, la ficha de la bahía:** dice lo de la bahía que se ve con su número, y lo del grupo con el rótulo de su par. Con la 21 elegida: «Bahía 21: 7 contenedores, 1 celda reservada, 57.7 t, tapas sin declarar; grupo 22 (21, 22 y 23), por cargar cub. 27, bod. 0». Una bahía que no se cuenta con otra sigue como antes. El texto de cada caso, en la oficina y en el teléfono, en Carga y en Contenido, está en DESIGN 14.7.
- **Estadísticas con la regla de la par:** cada impar se cuenta con la par vecina que la cubre, con `referenceBay`, como el avance. La silueta y «Ver como tabla» llevan el número de la par, y tocar una columna abre esa bahía en el plano. `T100_LLEGADA` da tres bahías (02, 06 y 10), cada una en su tope y con el casco centrado; el sintético de 977, 24. DESIGN 15 está al día.
- **P3:** «1 contenedor a bordo en la salida».
- **O1:** el conductor del arrastre del emulador usa un contacto nuevo en cada gesto, lo suelta siempre y comprueba que la celda se levantó antes de llevarla al borde.
- **Cifras:**
  - la suite, 1832 de 1832 en una corrida: las 1821 más 11 de `t124_par_test.dart`, 9 rojas antes del arreglo y 2 de guarda. `analyze` en cero;
  - las 3 pruebas del conductor, rojas antes del arreglo;
  - 65 capturas sintéticas en los dos temas: la Web 24, Windows 17 por UIA y el emulador 24.
- **Siete pruebas de T-121 cambian de expectativa**, porque esperaban una columna por número de bahía. Las que medían el ancho y el desplazamiento usan ahora bahías pares sueltas, nueve y 72: con la regla nueva, la llegada son tres columnas y el 977, 24.

**Yov la revisó contra el disco:**
- contra `2cce28f` cambian exactamente las 15 rutas del bloque: 8 modificadas y 7 nuevas. No se tocaron `domain/`, `data/`, `lib/main.dart`, los congelados, `pubspec.*` ni `SPRINT-4.md`;
- lo que Timonel dejó fuera no tiene cambios de contenido: `test/t114_fase3_correccion_test.dart` y tres archivos de `windows/flutter/` son idénticos al commit, y `windows/flutter/CMakeLists.txt` solo difiere en los finales de línea. Se queda fuera;
- las pruebas de T-121 no se aflojaron: siguen comprobando que las bahías suman todo el viaje, y la de T-117 ahora pide la lista exacta (02 y 06), no solo que contenga las vecinas;
- el código hace lo que dice. Estadísticas agrupa con `referenceBay` sobre las bahías del viaje y de las posiciones, y «Bahías con carga» cuenta grupos. La lista del grupo en la ficha sale de las posiciones del plan de carga, que trae también lo que sigue a bordo y las reservas, así que coincide con el agrupamiento del avance.

**El punto 5, la propuesta de los vacíos asignados, lo decide Carlos:**
- Estadísticas: sí, en una tarea propia, con una ficha que diga cuántos vacíos asignados incluye;
- las alertas: no así, porque sumar solo los vacíos mezcla lo planificado con lo hecho. Si se quiere, que evalúen el estado completo de la salida, en una vista aparte;
- la comparación de viajes no cambia: la salida ya trae los vacíos asignados;
- **Yov recomienda dejarlo para después de la 3.2.0**, porque cambia las cifras mientras dura la operación.

**Lo que sigue:**
- Carlos sube el bloque de Timonel y esta decisión, y mueve `qa-r4` al commit de esta decisión.
- Codex acepta T-124 en los tres clientes, sin romper T-123 ni las entregas 1 y 2.
- Después, T-125: la 3.2.0, a más tardar el 4-nov.

La siguiente decisión es la **10.67**.

### 10.67 · T-124 aceptada con observaciones: la regla de la par llega a la 3.2.0; sigue T-125 (27-oct, 13:00)

**Codex la aceptó sobre `e3ce0fc`** (`docs/t124/aceptacion-codex.md`, con su evidencia en `build/t124-aceptacion/` de `baystream-qa-r4`):
- **P2, la ficha de la bahía, pasa** en Carga y en Contenido, en la oficina y en el teléfono. Con la 21, la 22 y la 23 elegidas, la ficha empieza por la bahía que se ve y nombra «grupo 22 (21, 22 y 23)». Las cifras de cada bahía son las suyas: la 21 tiene 7 contenedores, y la 22, 11.
- **La par sin carga propia también pasa:** en un caso sintético, con un 40 de paso en la 22 y carga en la 21 y la 23, el grupo nombra las tres bahías en las 12 escenas de release.
- **Estadísticas pasa:** `T100_LLEGADA` da tres columnas (02, 06 y 10), con 964 950 kg en total, y el sintético de 977, 24 columnas que siguen sumando 977. Codex calculó los grupos esperados por su cuenta, sin el formateador de la app.
- **P3 y O1 pasan:** «1 contenedor a bordo en la salida», y el plural con dos. El conductor nuevo suelta el contacto aunque el gesto falle, y en el emulador H7 levanta y suelta en la celda correcta.
- **Sin regresiones** en los tres clientes: H4, H6 y H7 de T-123, las fichas, la variante de solo icono y «Acciones» con su nombre en Windows. Las siete pruebas de T-121 no se aflojaron.
- **Cifras:** la suite, 1832 de 1832 en una sola corrida, sin omitidas; `analyze` en cero.

**O-124-1 (P3, de antes de T-124):** en la vista de la par, todas las celdas tomadas por veintes de las impares vecinas llevan la misma clave, `ValueKey('neighbor-twenty')`, en `bay_plan_view.dart`. Con dos de esas celdas en la misma fila del dibujo, Flutter avisa en debug de claves duplicadas. Viene de T-106 (Sprint 3) y también está en la 3.1.1 publicada. En release, la escena de Codex pasa sus 12 comprobaciones, pero eso no prueba todas las combinaciones.

**Yov lo revisó:** el informe coincide con la huella de su manifiesto, y las 675 huellas de la evidencia coinciden. El árbol de `qa-r4` está intacto: solo se agregó el informe. El resumen de la suite dice una sola ejecución, con 1832 éxitos y ninguna omitida.

**Con esto:**
- **T-124 queda aceptada.** El piso de `sprint-4` sube a **1832**.
- **Sigue T-125 · La 3.2.0** (10.65), a más tardar el 4-nov. Yov recomienda sumarle O-124-1: una clave distinta por celda, con una prueba roja antes. Decide Carlos.
- El punto 5 de T-124 (los vacíos asignados) sigue esperando la decisión de Carlos. Yov recomienda dejarlo para después de la 3.2.0.

La siguiente decisión es la **10.68**.

### 10.68 · Carlos decide: la 3.2.0 lleva los vacíos asignados en Estadísticas y O-124-1; T-125 va a Timonel (27-oct, 13:10)

**Carlos lo decidió a las 13:05:**
- **El punto 5 de T-124 entra en T-125, antes de publicar.** Estadísticas cuenta los vacíos asignados como la Lista y las búsquedas (`aboardContainersProvider`), con una ficha que dice cuántos incluye. Las alertas y la comparación de viajes no cambian, como propuso Timonel. Yov recomendaba dejarlo para después de la 3.2.0, porque mueve las cifras durante la operación.
- **O-124-1 entra en T-125:** una clave distinta por celda, con una prueba roja antes.

**T-125 · La 3.2.0**, con Timonel, en la carpeta del rediseño:
1. Estadísticas con los vacíos asignados: la fila «Estadísticas» de la sección 5 de `docs/T124-RESULTADOS.md`.
2. O-124-1.
3. La versión 3.2.0, compilación 6, y el MSIX 3.2.0.0.
4. La lista del piloto al día para la 3.2.0 (E1.10): la sección 4 con las versiones nuevas, la mezcla de `sprint-4` en `master` con la etiqueta `v3.2.0`, y la vuelta a la 3.1.1 en 4.5.

**Después:** Codex acepta la candidata en los tres clientes; Carlos mezcla en `master`, etiqueta y publica con la sección 4, a más tardar el 4-nov.

La siguiente decisión es la **10.69**.

### 10.69 · T-125 entregada y revisada: la candidata 3.2.0 pasa a la aceptación de Codex (27-oct, 19:50)

**Timonel la entregó sobre `9738be1`, y Carlos la pasó a las 19:44** (`docs/T125-RESULTADOS.md`, con la evidencia en `build/t125/`, fuera de Git):
- **Estadísticas cuenta los vacíos asignados** como la Lista. Las dos leen un provider nuevo, `assignedEmptiesProvider`, y `aboardContainersProvider` lo suma al archivo. Cada vacío asignado suma un contenedor, con su tara y su tipo, en su bahía de referencia, su puerto y su naviera.
- **La ficha y la fila:** debajo de la protagonista sale «Incluye: 1 vacío asignado a una celda reservada, que el archivo no trae» (con más de uno, «Incluye: N vacíos asignados a celdas reservadas, que el archivo no trae»), y la tabla gana la fila «Vacíos asignados». Sin vacíos asignados, la página es la de antes. Las alertas y la comparación de viajes no cambian, y `domain/` no se tocó. El texto está en DESIGN 15.13.
- **O-124-1:** la clave es `neighbor-twenty-<posición>`. La prueba con el caso de Codex fallaba antes del arreglo con «Duplicate keys found», en Contenido y en Carga.
- **La versión:** `3.2.0+6` y el MSIX `3.2.0.0`. `pubspec.lock` no cambia.
- **La lista del piloto (E1.10):**
  - el encabezado dice qué lleva la 3.2.0;
  - la sección 4 trae las versiones y la mezcla con `v3.2.0`;
  - en 4.5, la vuelta a la 3.1.1: en Android, con un AAB 3.1.2 de `versionCode` 7, porque Play no deja bajar;
  - los rótulos de las secciones 0 a 3 y 5 están cotejados con el código;
  - el paso nuevo 1.16 mira Estadísticas durante la carga.
- **Cifras:**
  - la suite, 1841 de 1841 en una corrida: las 1832, 8 de `t125_320_test.dart` y 1 de T-121. `analyze` en cero;
  - la candidata compila en release con 3.2.0 (6) en los tres clientes, sin la configuración privada;
  - 30 capturas sintéticas: la Web 12 y el emulador 18. De Windows, solo la compilación.

**Yov la revisó contra el disco:**
- contra `9738be1` cambian exactamente las 16 rutas del bloque: 12 modificadas y 4 nuevas. No cambian `pubspec.lock`, `domain/`, `data/`, `lib/main.dart`, los congelados ni `SPRINT-4.md`;
- lo que Timonel deja fuera ya estaba antes de la tarea: `test/t114_fase3_correccion_test.dart` y `windows/flutter/`, solo con finales de línea distintos, y los 129 archivos de evidencia de `docs/t117/entrega1/`, sin versionar;
- el código hace lo que dice, y es corto. El provider nuevo devuelve lo mismo que antes sumaba la Lista. Estadísticas recorre el archivo y los asignados, y `total` es `delArchivo` más `vaciosAsignados`. La clave del plano lleva la posición;
- las pruebas no se aflojaron. La de T-106 sigue pidiendo exactamente tres sombras en la 04, y ahora cada una con su clave y su rótulo. Las de «las cifras cuadran» de T-121 agregan `delArchivo` y `vaciosAsignados`, y un caso con dos vacíos asignados;
- la evidencia cuadra:
  - la última suite (1841, «All tests passed!») corrió después del último cambio de código;
  - los registros rojos dicen «Expected: '3' Actual: '2'» y «Duplicate keys found»;
  - `version.json` dice 3.2.0 y 6, el `.exe` dice 3.2.0+6 y el manifiesto del AAB dice `versionCode` 6 y `versionName` 3.2.0;
  - las huellas coinciden con `build/t125/11-huellas-candidata.txt`;
- **en la pantalla:** en la Web, con un vacío asignado, 26 a bordo y la ficha en singular; con dos, 27, la ficha en plural y la fila «Vacíos asignados» en la tabla. En el teléfono, la ficha cabe en dos líneas, en los dos temas;
- la sección 4 de la lista se puede seguir tal cual:
  - antes de mezclar comprueba la rama, `34d8838`, que `master` está dentro de `sprint-4` y la punta aceptada;
  - la Web se publica solo con `--only hosting --project baystream-app`;
  - la vuelta deja la carpeta en la etiqueta, sin commits.

**Lo que sigue:**
- Carlos sube el bloque de Timonel y esta decisión, y mueve `qa-r4` a la punta de `sprint-4`.
- Codex acepta T-125 y la candidata 3.2.0 en los tres clientes: los vacíos asignados en Estadísticas, O-124-1 y las versiones, sin romper T-124, T-123 ni las entregas 1 y 2.
- Después, Carlos mezcla en `master`, etiqueta `v3.2.0` y publica con la sección 4, a más tardar el 4-nov.

La siguiente decisión es la **10.70**.

### 10.70 · La Expo de pruebas del curso va con la 3.2.0: T-126 a Timonel, en su propia rama (27-oct, 21:00)

**La exposición del curso de Aseguramiento de la Calidad no se hizo el sábado 24: es el sábado 31-oct.** Carlos quiere hacerla mejor, y lo decidió poco antes de las 21:00:
- la app que se ve moverse es la 3.2.0 rediseñada, no la v3.0 de `baystream-pruebas`;
- Firebase en dos niveles: primero la prueba en memoria (`fake_cloud_firestore`) y después el emulador de Firestore con las reglas;
- Yov arma las diapositivas, con los videos de Blender de fondo.

**T-126 · La Expo de pruebas en la 3.2.0**, con Timonel:
- **Dónde:** `C:\Proyectos\baystream-expo`, en la rama `expo-pruebas`, que Carlos crea desde `sprint-4` con T-125 y estas decisiones. Es una excepción a «no cambies de carpeta», como T-122. Nada de esa rama entra en `sprint-4` ni en `master`: es material del curso.
- **1. Las 21 pruebas de T-116,** traídas de `pruebas-curso` a la 3.2.0 sin aflojarlas: `test/curso/` y `tool/cobertura_html.py`. `fake_cloud_firestore` 4.2.0 fija, con `equatable` 2.1.0, como en 10.12; si se mueve otro paquete, Timonel se detiene.
- **2. La prueba que se ve moverse:** con `integration_test`, abre la 3.2.0 completa en Windows, sin nube y con datos sintéticos, y la maneja sola, con pausas que se puedan seguir. Abre el plano, recorre bahías, busca un contenedor, registra descargas, deshace una y mira el avance y Estadísticas. Comprueba cada paso y termina en verde.
- **3. Rojo → verde:** una prueba que falla a propósito solo con un interruptor (`--dart-define`), sin editar archivos en vivo.
- **4. Firebase en dos niveles:** las 3 pruebas de RF-032 en memoria, y el emulador de Firestore con su consola y las baterías de reglas (69 y 25 casos), en un proyecto `demo-` que no existe en la nube.
- **5. Las cifras:** la suite completa, `analyze` y la cobertura con su reporte HTML, sobre la 3.2.0.
- **6. El guion de la demo:** los comandos en orden, cuánto tarda cada uno, qué se ve y qué hacer si algo falla; y capturas para las diapositivas.
- **Reglas:** no toca `lib/` ni `lib/main.dart`, ni Firebase de producción, y no se publica nada. Flutter solo con la luz verde de Carlos: Codex acepta T-125 en `qa-r4`, y en la máquina corre un Flutter a la vez.

**Las diapositivas las arma Yov en PowerPoint**, porque así los videos de Blender corren de fondo sin internet. El guion de 14 diapositivas del 22-oct se pone al día con la 3.2.0 y estas demos.

**El orden de la semana:**
- Codex acepta T-125.
- Timonel escribe T-126 desde ya y corre Flutter cuando Codex termine.
- Carlos ensaya la Expo el viernes y expone el sábado 31-oct.
- La 3.2.0 se publica igual, a más tardar el 4-nov.

La siguiente decisión es la **10.71**.

### 10.71 · T-125 aceptada con observaciones: la 3.2.0 queda lista para la sección 4 de la lista del piloto (28-oct, 03:10)

**Codex la aceptó a las 02:58, sobre `d41ad8c`** (`docs/t125/aceptacion-codex.md`, con su evidencia en `build/t125-aceptacion/` de `baystream-qa-r4`):
- **P1, Estadísticas con los vacíos asignados, pasa** en los tres clientes, en release. Con la entrada de T-122, a bordo pasa de 25 a 26 y a 27, y vuelve a 26 al deshacer la OR 12; la Lista y Estadísticas dicen lo mismo en cada paso. Codex calculó por su cuenta los pesos (380 000, 382 185, 386 085 y 383 900 kg) y los grupos 22 y 26, sin el formateador de la app. La ficha sale en singular y en plural, la fila «Vacíos asignados» dice 1, 2 y 1, y sin asignados no aparece ninguna de las dos. Las dos alertas y la comparación de viajes no cambian.
- **P2, O-124-1, pasa:** en su caso propio, las dos sombras de la 22 llevan cada una su clave (`neighbor-twenty-0220282` y `neighbor-twenty-0220482`), sin «Duplicate keys» en debug ni en release. La prueba de T-106 sigue pidiendo exactamente tres sombras en la 04.
- **P3, las versiones, pasa:** la Web dice 3.2.0 y 6, y T-92 aprueba sus 57 archivos; el `.exe` dice 3.2.0+6, y el manifiesto del AAB, `versionCode` 6 y `versionName` 3.2.0. Las tres se compilaron desde el `lib/main.dart` original, sin la configuración privada. `pubspec.*` no cambia.
- **P4, la lista del piloto, pasa:** Codex revisó la sección 4 comando por comando, sin ejecutarla, y no encontró nada que corregir. `master`, `origin/master` y `v3.1.1` siguen en `34d8838`, y `master` está dentro de `sprint-4`. Los cinco documentos de Carlos no están en lo que entra. Para volver atrás, Windows tiene el MSIX 3.1.1.0 con su huella, y Android pide un AAB 3.1.2 con `versionCode` 7.
- **Sin regresiones** en los tres clientes: T-124, `T100_LLEGADA` (964 950 kg), el sintético de 977 (24 columnas), H4, H6, H7 y las entregas 1 y 2.
- **Cifras:** la suite, 1841 de 1841 en una sola corrida, sin omitidas; `analyze` en cero; y 109 sondas propias más, aprobadas.

**Las dos observaciones son P3:**
- **O1:** el error de arranque del banco de la Web de T-122, el mismo de T-123 y T-124. Es del banco, no del producto.
- **O2:** el alcance de lo nativo. La matriz completa de anchos, temas y letra se corrió en widgets y en Chrome; Windows y Android aportan muestras y las secuencias completas. H7 en Windows lo hizo Carlos con la mano, porque la herramienta no sostiene la pulsación larga: soltó en el nivel 82, y el intercambio se canceló. En el emulador, `altoDp: 800` es una etiqueta vieja del conductor: la pantalla fue de 360 × 640 dp.

**Yov lo revisó:** el informe coincide con la huella de su manifiesto, y las 795 huellas de la evidencia coinciden. El árbol de `qa-r4` está intacto: los 1917 archivos de `d41ad8c` siguen iguales y solo se agregó el informe. El resumen de la suite dice una sola ejecución, con 1841 éxitos y ninguna omitida.

**Con esto:**
- **T-125 queda aceptada, y con ella la candidata 3.2.0.** El piso de `sprint-4` sube a **1841**.
- Carlos mueve el informe a la carpeta del rediseño y lo sube con esta decisión, antes de mover `qa-r4` otra vez.
- **La 3.2.0 se publica con la sección 4 de `docs/piloto/LISTA-PILOTO.md`**, a más tardar el 4-nov: primero la mezcla y la etiqueta `v3.2.0` desde `C:\Proyectos\proyecto-baystream` (4.1), y después Windows, Android y la Web (4.2 a 4.4). Las compilaciones son de Flutter, así que van cuando Timonel no esté corriendo T-126.
- O1 queda para una tarea del banco, después de la 3.2.0.

La siguiente decisión es la **10.72**.

### 10.72 · Una limpieza de disco borró evidencias de `%TEMP%` (28-oct, 03:10)

**Qué pasó.** Para hacer espacio para T-126, Yov le pasó a Carlos una limpieza de `%TEMP%`: borrar lo que tuviera más de 7 días. Carlos la corrió el 27-oct a las 22:41. Además de carpetas viejas, borró los archivos viejos de dentro de carpetas nuevas. Yov no revisó antes qué había ahí. `Remove-Item` no pasa por la papelera, así que no se recupera.

**Lo que se perdió:**
- **T-99, Fase B:** los 404 archivos originales de Timonel en `%TEMP%\t99-fase-b-33404a5\` (20,4 MB): `ram`, `ram-android`, `rendimiento-b`, `anchos-windows`, `anchos-web`, `reconstrucciones`, `capas`, `codigo`, `modulos` y `documentacion-resumen`. Solo quedó el zip del SDK de Firebase.
- **T-98, Fase B:** de `%TEMP%\t98-b-33404a5-20oct\`, lo anterior al 20-oct a las 22:41: `censos\`, `sintetico-tanda\` y el `.etl` original de `tanda\tls-01\`. Quedan el `t98-tls.pcapng` que salió de ese `.etl` y las rondas `sin-red-*` y `tls-02`, que no se tocaron.
- **T-100:** de `%TEMP%\t100-33404a5-20oct\`, los archivos de trabajo del 20-oct. El manual y sus 103 capturas están en el repo.
- Objetos viejos del `.git` de la copia limpia de la aceptación de T-113, que no eran evidencia.
- No se sabe si quedaban carpetas más viejas, del Sprint 3: si las había, se borraron enteras. La limpieza liberó 0,1 GB en total.

**Lo que no cambia:**
- Las cifras, los dictámenes y las aceptaciones de T-98, T-99 y T-100: están en el repo.
- La auditoría de Codex de T-99, en `%TEMP%\t99acc-33404a5-21oct\`: tiene la huella SHA-256 de cada uno de los 404 archivos (`evidencias-timonel-inventario.json`), las lecturas de RAM por corrida, los tiempos recalculados y su repetición de una fila de cada RNF, que también está en `build\t99acc` de `proyecto-baystream`.
- El producto, el repo, las pruebas y los archivos H5 no se tocaron.
- Varias rutas de `%TEMP%` que citan esos informes ya no existen o están incompletas; esta decisión dice por qué.

**Desde ahora:**
- en `%TEMP%` no se borra por fecha: solo lo que se revisó y se sabe qué es;
- Yov propone sacar de `%TEMP%` las evidencias que quedan a `C:\Proyectos\evidencia\`, fuera del repo y con los mismos nombres, cuando termine T-126. Decide Carlos.

La siguiente decisión es la **10.73**.

### 10.73 · T-126 entregada y revisada: la Expo de pruebas corre en la 3.2.0 (28-oct, 10:55)

**Timonel la entregó a las 10:40, sobre `d41ad8c`** (`docs/T126-RESULTADOS.md`, con la evidencia y las capturas en `build/expo/` de `baystream-expo`, fuera de Git):
- **Las 21 pruebas de T-116 corren en la 3.2.0 sin adaptarlas:** los tres archivos de `test/curso/` y `tool/cobertura_html.py` son byte por byte los de `pruebas-curso`. Con la de rojo → verde son 22 de 22.
- **Rojo → verde con un interruptor,** sin editar nada en vivo: con `EXPO_ROJO=true`, la prueba de CSQU305438 falla con «Expected: <4> Actual: <3>» y un motivo que dice que es a propósito; sin él, pasa.
- **La prueba que se ve moverse:** `integration_test/expo_recorrido_test.dart` abre la app del producto en Windows, sin nube y con `T100_LLEGADA.edi` (byte por byte el de `tool/t100_sintetico.dart`), y recorre 8 pasos con `expect`: abrir el plano, confirmar la escala, recorrer bahías, buscar y resaltar, dos descargas, deshacer una, el Avance y Estadísticas. Pasa a 1266 × 682, 1366 × 768 y 1536 × 794. Con `EXPO_PAUSA_MS=1200`, el recorrido tarda unos 50 s, más 20 a 30 de compilación.
- **Firebase en dos niveles:** las 3 de RF-032 con `fake_cloud_firestore`, y el emulador de Firestore con su consola, en el proyecto `demo-expo`: 69 de 69 y 25 de 25 con las reglas de `docs/T80-firestore.rules.propuesta`.
- **Cifras:** la suite, 1863 de 1863 en una corrida (las 1841 de T-125 y las 22 del curso), en 2 min 26 s; la cobertura de líneas, 90.79 %, con ISO 6346 al 100 %, la sincronización al 62.02 % y el buscador al 94.62 %; `analyze`, en cero en `lib/`, `test/`, `integration_test/` y `tool/`, salvo el banco de T-124.
- `fake_cloud_firestore` 4.2.0 entra fija en `dev_dependencies`. El lock suma 9 paquetes y sube `equatable` a 2.1.0, con los mismos bloques que `pruebas-curso` (10.12). `lib/` y `lib/main.dart` no cambian.
- El extra del emulador Android no se hizo.

**Dos hallazgos para el guion:**
- sin historial, el previo propone PAMIT, el puerto de salida, y la escala de llegada se cambia en los parámetros: con PAMIT, «0 se descargan»; con GTSTC, «30 se descargan». Es el mejor momento para la sala;
- la ventana se dibuja corrida si se cambia de tamaño ya visible (10.97 de `SPRINT-3.md`). `expo_ventana.dart` la fija antes del primer cuadro, y en la Expo no se toca la ventana mientras corre.

**O-126-1 (P3, de antes de T-126):** `tool/t124_main.dart` importa `build/t124/entradas/t124_entradas.dart`, que se genera fuera de Git a partir de un sintético que sale del corpus, y solo existe en la carpeta del rediseño. En una copia limpia de `sprint-4` (`qa-r4`, `baystream-expo`), `flutter analyze` completo da 3 errores en ese banco. Las aceptaciones miden `flutter analyze lib test`, que da cero. No toca la app, pero la mezcla lo lleva a `master`.

**Yov lo revisó contra el disco:**
- contra `d41ad8c` cambian exactamente las 13 rutas: 3 modificadas y 10 nuevas. `lib/`, `lib/main.dart` y las opciones de Firebase no cambian;
- los tres archivos del curso y `tool/cobertura_html.py` son iguales byte por byte a `pruebas-curso`. Los 10 bloques nuevos o cambiados del lock son iguales a los de `pruebas-curso`, y la sección `sdks` no cambia;
- los registros dicen lo que dice el informe: 22 de 22, el rojo con su motivo, el verde, 69 de 69 y 25 de 25, «+1863: All tests passed!», los 3 errores de `tool/t124_main.dart` y «No issues found!» sin ese banco, y «8 de 8 pasos comprobados», con pausa y sin ella. La cobertura, recalculada desde `coverage/lcov.info`, da 16 853 de 18 562 líneas: 90.79 %;
- el recorrido usa la sesión local y un almacén nuevo en `%TEMP%\expo`, y el emulador no arranca con un proyecto que no empiece con `demo-`.

**Con esto:**
- **T-126 queda terminada.** Carlos sube el bloque de Timonel en `expo-pruebas`, que no entra en `sprint-4` ni en `master`.
- **La compilación de Windows de `baystream-expo` (11 GB en `build\windows`) se queda hasta el sábado.**
- Yov pasa las cifras y las capturas a las diapositivas. Carlos ensaya el viernes, con el guion de la sección 7 del informe, y expone el sábado 31-oct.
- La punta de `sprint-4` que se mezcla en 4.1 de la lista del piloto es la de esta decisión: después de `d41ad8c` solo cambian `SPRINT-4.md` y el informe de Codex.
- O-126-1 va con O1 de T-125 a una tarea del banco, después de la 3.2.0. Yov propone que el banco lea sus entradas al correr, en vez de importar un archivo generado, para que `analyze` dé cero en una copia limpia.

La siguiente decisión es la **10.74**.

### 10.74 · La numeración va en 0.x hasta la 1.0.0 del examen final: la de hoy es la 0.4.0 (28-oct, 12:50)

**Carlos lo decidió a las 12:34, con la mezcla de 4.1 hecha y antes de compilar nada.** Un 3 dice que el producto ya está establecido, y todavía no lo está. La 1.0.0 queda para la prueba final con el ingeniero, o para más adelante si para entonces no está al 100 %; hasta ahí, todo es 0.x.

**Cómo se leen las versiones.** Lo ya publicado conserva su número en Git y en los paquetes, y los documentos lo leen con esta tabla:

| Antes | En 0.x |
|---|---|
| 3.0 (`v3.0`) | 0.3.0 |
| 3.1 (`v3.1`) | 0.3.1 |
| 3.1.1 (`v3.1.1`, la publicada el 26-oct, 10.62) | 0.3.2 |
| 3.2.0, la de hoy | **0.4.0** |
| la de la entrega 3 | 0.4.1 |
| la del examen final | 1.0.0 |

**Lo que cambia:**
- `pubspec.yaml`: `version: 0.4.0+6` y `msix_version: 0.4.0.0`. Son las dos únicas líneas del código con la versión: la app no la lee ni la muestra.
- **Android:** `versionName` 0.4.0 con el `versionCode` 6. Play solo exige que el código suba; el nombre puede bajar.
- **Windows:** 0.4.0.0 es menor que el 3.1.1.0 instalado, y Windows no instala una versión menor encima. **Una sola vez,** se desinstala la 3.1.1 antes de instalar la 0.4.0.0, con una copia de `%LOCALAPPDATA%\BayStream` antes (4.2 de la lista del piloto). Los datos no se pierden: la app los guarda en esa carpeta, fuera del paquete, y Yov comprobó que las carpetas del paquete (`LocalCache\Local` y `LocalCache\Roaming`) solo tienen la de Microsoft. Desde ahí, la 0.4.x se instala encima.
- **Web:** `version.json` dirá 0.4.0 y 6.
- **Git:** `master` quedó en `5fe823a` con la etiqueta `v3.2.0`, con la que no se publicó nada. Una segunda mezcla trae a `master` el commit de esta decisión; `v3.2.0` se borra, local y en `origin`, y se crea `v0.4.0`. `v3.0`, `v3.1` y `v3.1.1` se quedan.
- **`docs/piloto/LISTA-PILOTO.md`:** las secciones 0, 4 y 5 dicen 0.4.0; 4.1 cuenta la mezcla en dos pasos; 4.2 trae la desinstalación de una vez; y la vuelta de Android de 4.5 se llama 0.3.3, con el `versionCode` 7. Además, los bloques de 4.1, 4.2 y 4.4 van dentro de `& { … }`: según cómo se peguen, PowerShell puede correr cada línea por su cuenta, y un `throw` no detiene las que siguen. En 4.4, eso podía dejar pasar `firebase deploy` después de una comprobación fallida.

**Lo que no cambia:**
- El código de la candidata: entre `56c66c2` y el commit de esta decisión solo cambian las dos líneas del pubspec, la lista del piloto y este archivo. `pubspec.lock` no cambia.
- La aceptación de T-125 vale para la 0.4.0, porque es el mismo código: Codex no la repite. 4.2 a 4.4 comprueban el número en cada cliente.
- Lo ya escrito: 10.65 a 10.73 y los informes de T-123, T-125 y T-126 dicen 3.2.0, y se leen como 0.4.0. No se reescriben.
- La rama `expo-pruebas` sigue con `3.2.0+6` en su pubspec: no se publica, y la app no muestra el número. El deck de la Expo pasa a 0.4.0 en su borrador 3.

**Lo que sigue, en orden:**
1. Carlos cambia las dos líneas del pubspec y sube este bloque a `sprint-4`, con el comando que le pasa Yov.
2. La segunda mezcla y la etiqueta `v0.4.0`, con el bloque de 4.1.
3. Windows, Android y la Web, con 4.2 a 4.4.

La siguiente decisión es la **10.75**.

### 10.75 · La 0.4.0, publicada en los tres clientes, y lo que dejó el día (28-oct, 19:30)

**Carlos la publicó con la sección 4 de la lista del piloto:**
- **Windows:** `BayStream_0.4.0.0.msix`. Por dentro dice versión 0.4.0.0 y firmante `CN=BayStream`, con firma `Valid`, y su SHA-256 (`03AA5A42…71A17F7`) coincide con el `.sha256`. Un solo bloque compiló, verificó, copió los datos y solo entonces quitó la 3.1.1 e instaló la 0.4.0.0. La copia quedó en `C:\Proyectos\respaldo-almacen-20261028-1300`: 592 archivos del almacén (35 MB) y la carpeta del paquete, con 8 carpetas vacías y ningún archivo. Los datos nunca estuvieron dentro del paquete. La app abrió con los datos de siempre (Carlos).
- **Android:** el AAB 6 (0.4.0), firmado con la clave de subida, en la prueba interna como «0.4.0 · Rediseño». El Honor lo actualizó y dice 0.4.0.
- **Web:** la compilación 0.4.0+6. T-92 aprueba 57 archivos y Firebase publica 56: falta `.last_build_id`, que es oculto y Hosting no sube. El `version.json` publicado dice 0.4.0 y 6, y en incógnito la app abre la operación publicada.
- La compilación no tocó el repositorio: `pubspec.lock` y lo que Flutter regenera en `windows/flutter/` siguen iguales a `be532ab`.

**Play muestra un nombre temporal:**
- Hasta la primera revisión de Google, la tienda dice «gt.cmartinez.baystream (unreviewed)», con un ícono genérico. En el teléfono, la app se llama BayStream y lleva su ícono, porque los dos van en el AAB. La prueba interna no pasa por esa revisión.
- **Hoy quedó la ficha de Play Store en borrador:** el nombre, las dos descripciones, el ícono de 512 y el gráfico de 1024 × 500 de `design/icono/play/`, que se hicieron en T-88 y nunca se subieron.
- **La primera revisión va con la prueba cerrada, después de la Expo.** Necesita las dos decisiones de 10.49 (cómo entra el revisor y un archivo de muestra sintético), las declaraciones de `docs/T88-DECLARACIONES-PLAY.md` y dos capturas de teléfono con un plano sintético.

**Lo que Carlos encontró en la Web:**
- **O-040-1:** en la silueta del buque, el deslizamiento horizontal del touchpad hace que Chrome vuelva a la página anterior. Según reportes de otros desarrolladores, la línea de CSS habitual puede no bastar en Chrome de Windows.
- **O-040-2:** la rueda del mouse sobre la silueta no mueve las bahías. Es la primera línea de T-119, que está en la entrega 3 y todavía no se hace.
- **Mientras tanto:** en la oficina, la app de Windows, que no tiene el «atrás» del navegador; en la silueta, Mayús + rueda.

**Dos observaciones más, P3:**
- `test/t102_weight_display_test.dart` crea una carpeta `t102-synthetic-*` en `%TEMP%` en cada corrida y nunca la borra: van 86. Va a la tarea del banco, con O1 de T-125 y O-126-1.
- `build\t93` guarda un `BayStream_1.0.0.0.msix` del 15-oct (T-93). La compilación de la 1.0.0 lo sobrescribiría: ese día, se aparta antes.

**El deck de la Expo:**
- **El borrador 2 no abría en PowerPoint:** al repararlo, dejó en blanco las diapositivas de contenido.
- **La causa:** cuando una línea mezcla dos colores, pptxgenjs repite el formato del párrafo (`a:pPr`) antes de cada parte. Eran 117 errores de esquema en las diapositivas; LibreOffice los tolera y PowerPoint no.
- **La corrección:** `post.py` deja un solo formato por párrafo. Las copias que quita eran iguales a la primera, así que no cambia nada de lo que se ve.
- **El borrador 3 pasa el esquema de PresentationML sin errores en las diapositivas.** Queda uno en `presentation.xml`: el orden que escribe pptxgenjs, que PowerPoint lee bien.
- El borrador 3 dice 0.4.0 donde decía 3.2.0, con el video de la terminal grabado de nuevo. Carlos lo abrió en PowerPoint y se ve bien. Está en `C:\Proyectos\baystream-presentacion\expo\`, y su huella coincide.

**La mudanza de `%TEMP%`, hecha:**
- **75 de 75 entradas,** con 15.99 GB y 65 377 archivos, ya están en `C:\Proyectos\evidencia\`, con los mismos nombres. Se movieron por renombre en el mismo disco, sin copiar ni borrar. El manifiesto es `C:\Proyectos\evidencia\MANIFIESTO-28oct.csv`, y ahí están también el script y su lista.
- Son 45 entradas citadas por nombre en los documentos y 30 del proyecto sin cita exacta. Una ruta de `%TEMP%\<nombre>` en un informe se lee ahora como `C:\Proyectos\evidencia\<nombre>`.
- **No se movieron:** `expo`, que usa el recorrido de la Expo, y las 86 `t102-synthetic-*`. El script cuenta 86 porque su patrón no incluye `expo`.
- De los 173 nombres de `%TEMP%` que citan los documentos, 127 ya no estaban. La limpieza de 10.72 liberó solo 0.1 GB, así que la mayoría se había ido antes; no se puede saber cuáles se llevó.

La siguiente decisión es la **10.76**.

### 10.76 · Carlos decide la 0.4.1: T-119 y el listado en una operación publicada (H2) (28-oct, 19:30)

**Lo decidió a las 19:17:**
- **T-119 va en la 0.4.1,** con el diseño de la sección 0.7 de `docs/T117-T121-RESULTADOS.md` y las respuestas P4 y P7 de 10.38. Son cuatro cosas:
  - la rueda en la silueta, que arregla O-040-2;
  - el pellizco del touchpad y Ctrl + rueda para el zoom;
  - el punto bajo el puntero quieto al ampliar;
  - la barra horizontal.
- **El gesto del touchpad que regresa el navegador (O-040-1) queda para después.** T-119 no toca `web/index.html` por eso; solo por el pellizco, si la prueba lo exige (P7).
- **H2 también va en la 0.4.1, como T-127:** que publicar una operación sin el listado no la deje sin poder importarlo después. Yov propone el diseño de la sección 8.3 de `docs/T122-RESULTADOS.md`, tal cual:
  - los BAPLIE no cambian;
  - el listado se agrega o se reemplaza mientras la operación esté abierta, con un número de revisión;
  - el muelle lo recibe solo y avisa;
  - antes de confirmar, el cruce dice qué contenedores ya cargados no están en el listado nuevo y qué vacíos cambian de grupo.
  - Toca `domain/`, `data/` y las reglas. Las reglas nuevas las redacta Timonel y las prueba en el emulador: las 69, los 25 casos de abuso y los nuevos. Las publica Carlos desde la consola, antes que los clientes de la 0.4.1.
  - **Carlos confirma el diseño antes del prompt de T-127.**
- **T-120 queda para después,** con O1 y O2 de la entrega 1 y el arrastre entre dos monitores.

**El orden:**
1. T-119, con Timonel. Codex la acepta.
2. T-127, con Timonel, mientras Codex acepta T-119. Codex acepta T-127.
3. La candidata: `version: 0.4.1+7`, `msix_version: 0.4.1.0` y el AAB 7. Carlos publica las reglas y los tres clientes, a más tardar el 4-nov.

**Lo que no cambia:**
- `lib/`, `test/` y `pubspec.*` son de una tarea a la vez.
- Flutter corre de a un comando, con la luz verde de Carlos, y nunca durante el repaso técnico, el ensayo del viernes ni la Expo del sábado.

**Las demos de la Expo:** en vivo van la 3 (`integration_test`) y la 2 (el emulador). El emulador se arranca antes de empezar, con la consola abierta en Firestore → Requests, para no esperar sus 33 s en la sala. La demo 1 tarda unos 20 s: va en vivo si sobra tiempo, y si no se muestra con su diapositiva y el respaldo de la 20.

La siguiente decisión es la **10.77**.

### 10.77 · T-119 entregada y revisada: la rueda, el zoom y la barra; y una prueba que rompió 10.74 (29-oct, 00:45)

**Timonel la entregó a las 00:20, sobre `9ef19f0`.** Está en `docs/T119-RESULTADOS.md` y `DESIGN.md` 16, con la evidencia en `build/t119/`.
- **La rueda en la silueta:**
  - hacia abajo avanza a la popa y hacia arriba regresa, con 100 ms de animación, o sin ella si el sistema reduce el movimiento;
  - en un extremo, la rueda pasa a la columna;
  - un pestillo de 300 ms evita que la silueta se robe la rueda al bajar la página;
  - Mayús + rueda sigue siendo del desplazable.
- **El zoom:**
  - el pellizco del touchpad y Ctrl + rueda, también con el mouse (P4), amplían entre 75 y 300 %;
  - mientras dura el pellizco, nada se desplaza;
  - la celda bajo el puntero se queda quieta, también cuando la bahía pasa de caber centrada a no caber;
  - el chip sigue ampliando desde la esquina, y en el teléfono el zoom del touchpad también.
- **La barra horizontal:**
  - va abajo de la columna, encima de la franja de cifras, y solo aparece cuando la bahía no cabe;
  - se arrastra, un clic en la pista avanza una página y deja 14 dp de aire;
  - en la oficina, el desplazamiento horizontal de la rejilla va ahora por fuera del zoom.
- **La Web (P7):** no tocó `web/index.html`. Según el código del motor web de Flutter 3.38.9 (una lectura, no una medida), Ctrl + rueda llega como escala y el motor cancela el evento del navegador. Lo confirma Carlos en Chrome y Edge.
- **Siete diferencias con el diseño de 0.7.2,** explicadas en la sección 4 del informe y en `DESIGN.md` 16.6. Tres salieron de errores que destaparon sus propias pruebas.
- **Cifras:**
  - 11 pruebas nuevas, que fallan las 11 contra el código de antes, cada una en su comprobación;
  - la suite, 1852 en una corrida: 1851 en verde, ninguna omitida y una fallida;
  - `analyze`, en cero.

**La fallida la causó 10.74, no T-119:**
- `test/t93_msix_config_test.dart` fija `msix_version` en `3.2.0.0`, y la numeración nueva cambió el pubspec sin cambiar la prueba. Falla igual en `9ef19f0`.
- 10.74 dijo que no hacía falta repetir nada porque solo cambiaba el pubspec, y esa prueba lee el pubspec: fue un error de Yov.
- Lo publicado no cambia, porque es una prueba y no código de la app. Pero desde `7647741` la suite no cumplía el piso de 1841 sin fallas.
- **El arreglo:** que la prueba compruebe que `msix_version` es la versión del pubspec con `.0` al final, en vez de fijar un número. Así la 0.4.1 no la rompe. Lo hace Timonel, en un commit aparte.

**Yov lo revisó contra el disco:**
- cambian exactamente las 11 rutas del bloque: 7 modificadas y 4 nuevas. No cambian `domain/`, `data/`, `pubspec.*`, `lib/main.dart`, las opciones de Firebase ni `web/index.html`;
- los registros dicen lo que dice el informe:
  - `analyze` da «No issues found!» en los tres directorios;
  - la suite da «+1851 -1», con la única falla en `t93_msix_config_test.dart` («Expected: '3.2.0.0' · Actual: '0.4.0.0'»);
  - las pruebas nuevas contra el código de antes dan «-11»;
- el código hace lo que dice el informe:
  - la rueda se registra en el resolvedor solo cuando la silueta puede moverse en ese sentido;
  - el pestillo distingue el evento original del que toma la silueta;
  - el pellizco se apaga al terminar y al desmontarse el plano.

**Para la aceptación de Codex:**
- Con el desplazamiento horizontal de la oficina fuera del zoom, H7 (el arrastre que desplaza el plano al acercarse al borde, también con zoom) y la prueba de T-105 merecen una pasada a mano en Windows a 200 %.
- Un pellizco que no termina, por ejemplo si la ventana pierde el foco a la mitad, no debería dejar quieta la columna.

**Lo que sigue:**
1. Carlos sube el bloque de Timonel y el de esta decisión.
2. Timonel arregla la prueba de T-93 y corre la suite: 1852 de 1852.
3. Carlos hace la prueba de la sección 7 del informe: unos 10 minutos en Windows y 10 en Chrome y Edge, después del repaso técnico de la Expo.
4. Codex acepta T-119.
5. Con el ok de Carlos al diseño de 8.3, Yov escribe el prompt de T-127.

La siguiente decisión es la **10.78**.

### 10.78 · El arreglo de T-93, revisado; Carlos aprueba el diseño de T-127 y la pone en Fable 5.1 (29-oct, 01:00)

**El arreglo de la prueba de T-93 (10.77), revisado:**
- `test/t93_msix_config_test.dart` lee la línea `version: x.y.z+n` del pubspec y exige que `msix_version` sea `x.y.z.0`. Es lo único que cambió en ese archivo.
- La prueba da 5 de 5; la suite, 1852 de 1852 en una corrida, sin omitidas; y `analyze`, cero. La evidencia está en `build/t119/`.
- Timonel metió `git status` en un comando, por error. La regla de `.claude/settings.json` lo bloqueó y no corrió, y no quedó ningún `index.lock`.

**Carlos aprueba el diseño de T-127 (00:40).** H2 se hace con la sección 8.3 de `docs/T122-RESULTADOS.md`, tal cual:
- **Qué hace:**
  - los BAPLIE de una operación publicada no cambian;
  - el listado se agrega o se reemplaza mientras la operación esté abierta, con un número de revisión;
  - el muelle lo recibe solo y avisa;
  - antes de confirmar, el cruce dice qué contenedores ya cargados no están en el listado nuevo y qué vacíos cambian de grupo.
- **Autoriza** tocar `domain/`, `data/` y `presentation/` para eso, sin dependencias nuevas.
- **Las reglas nuevas** van en un archivo nuevo, `docs/T127-firestore.rules.propuesta`, que Timonel puede incluir en su bloque de Git. `docs/T80-firestore.rules.propuesta` sigue siendo lo publicado hasta que Carlos publique el archivo nuevo desde la consola, después de la aceptación de Codex y antes de los clientes de la 0.4.1. Lo publicado se coteja con el archivo, como en 10.108 de `SPRINT-3.md`.
- **Las baterías** de 69 reglas y 25 abusos tienen que pasar también contra las reglas nuevas, más los casos nuevos de T-127.
- **Compatibilidad:** un cliente 0.4.0 nunca daña una operación con revisión, y el informe dice qué le pasa. La regla de uso: la laptop y el Honor pasan a la 0.4.1 antes de usar la función.
- **El emulador** de T-127 usa un proyecto `demo-` y el puerto 8282, para no chocar con el de la Expo (8181 y 4000).

**Los modelos, desde ahora.** Carlos tiene el semanal de Fable en cero.
- **Fable 5.1** para lo que toca reglas, sincronización o `domain/`, y para los diagnósticos difíciles. T-127 va con Fable 5.1 en Max, en un chat nuevo.
- **Claude Opus 5.5** para lo de presentación y los arreglos chicos, en Extra o en Alto.
- **Codex** sigue con GPT-6.1 Sol, en high, para las aceptaciones.

**Lo que sigue:**
1. Carlos sube T-119, el arreglo de T-93 y esta decisión.
2. T-127 va a Timonel, con Fable 5.1, al despertar. Mientras no haya luz verde, lee, diseña y escribe código.
3. Flutter y el emulador corren con la luz verde de Carlos, y nunca durante el repaso técnico de la Expo, el ensayo del viernes ni la Expo del sábado.
4. Carlos prueba T-119 con su mouse y su touchpad, y después Codex la acepta.

La siguiente decisión es la **10.79**.

### 10.79 · T-127 entregada y revisada: el listado entra en una operación publicada; Yov propone cerrar la 0.4.1 con una sola aceptación (29-oct, 12:30)

**Timonel la entregó con Fable 5.1, sobre `cf7cf3f`.** Está en `docs/T127-RESULTADOS.md`, con la evidencia en `build/t127/`. Es el diseño de 8.3 de T-122, tal cual:
- **La oficina** agrega o reemplaza el listado en una operación publicada y abierta, con `replaceSource`: los trozos de la revisión nueva y el manifiesto van en un solo lote. Si la nube no acepta, nada local cambia. Antes de confirmar, el cruce dice cuántos cargados no están en el listado nuevo y cuántos vacíos asignados cambian de grupo.
- **El muelle** escucha el manifiesto, baja solo la revisión nueva, comprueba las huellas y avisa «Listado actualizado por la oficina: n filas». Sin red, sigue con el anterior hasta reconectar.
- **Lo demás:** los BAPLIE y los movimientos no cambian, y el estado se vuelve a derivar. `join` toma la última revisión, y lo ya publicado se sigue uniendo.
- **Las reglas** van en `docs/T127-firestore.rules.propuesta`: T-80 más las dos cláusulas, con huella `FC17842C…`. Las de T-80 siguen siendo las publicadas.
- **Compatibilidad (sección 4):**
  - un cliente 0.4.0 que se une a una operación revisada falla con `source_mismatch` y un mensaje claro, sin guardar nada;
  - uno que ya estaba unido sigue con el listado viejo, y sus movimientos se aceptan igual;
  - una oficina 0.4.0 no puede revisar.
  - Ninguno daña la operación.
- **Cifras:**
  - 19 pruebas nuevas en verde;
  - la suite, 1871 de 1871 en una corrida, sin omitidas: el piso sube de 1852 a 1871;
  - `analyze`, cero;
  - en el emulador (`demo-t127`, puerto 8282, sin internet): contra las reglas nuevas, 69 de 69, 25 de 25 y 31 de 31; contra las de T-80, 69, 25 y 27 de 31, porque caen justo los cuatro casos que la revisión permite.
- **Para Carlos:** la sección 7 dice cómo publicar las reglas desde la consola, cómo cotejarlas con `tool/t113_reglas.mjs` y el archivo nuevo como tercer argumento, y cómo volver atrás. La sección 8 trae una prueba de punta a punta de 14 pasos con la laptop y el Honor, con los sintéticos de T-100.

**Yov lo revisó contra el disco:**
- **El árbol:** cambian exactamente las 22 rutas del bloque, 14 modificadas y 8 nuevas. No cambian `pubspec.*`, `lib/main.dart`, las opciones de Firebase ni `docs/T80-firestore.rules.propuesta`.
- **Las reglas:** sin contar el fin de línea, el archivo nuevo difiere del de T-80 solo en el encabezado y en las dos cláusulas. En la segunda, `validSource` se parte en el trozo publicado, que es el texto de T-80, y el de revisión.
  - Revisar exige la oficina, la operación abierta y que solo cambie `sources.export_list`, sin poder quitarlo.
  - La revisión sube, o empieza en 1 si no había listado.
  - Cada trozo de revisión lleva la revisión, la huella y el número de trozos del manifiesto, con el tope de tamaño y el autor.
  - Los trozos siguen sin `update` ni `delete`.
- **La vuelta a la 0.4.0:** lo único nuevo que se guarda en el almacén local es el campo `revision` del listado, y la 0.4.0 lo ignora al leer. Si hubiera que volver a la 0.4.0, los datos locales se leen igual.
- **Los registros dicen lo que dice el informe:** «No issues found!» al empezar y al terminar, «+1871: All tests passed!» y las seis baterías con sus resultados.

**Dos observaciones, P3:**
- **O-127-1:** contra `cf7cf3f`, las 19 pruebas nuevas «fallan» porque no compilan: usan el contrato nuevo. No muestran qué comportamiento faltaba, como sí lo mostraron las de T-119. Lo cubre la aceptación, con la app real en el emulador.
- **O-127-2:** el lanzador de las baterías deja que el concentrador del emulador tome el puerto 4400, el mismo de la Expo. Nunca corre a la vez que el emulador de la Expo.

**Primero va la Expo.** El repaso técnico de los diez comandos del guion, en `baystream-expo`, sigue pendiente, y va antes que cualquier cosa de la 0.4.1. Mientras dura, y en el ensayo del viernes y la Expo del sábado, ningún agente corre Flutter ni el emulador.

**Yov propone cerrar la 0.4.1 con una sola aceptación de Codex, como la 3.2.0 en T-125.** 10.76 aceptaba T-119 y T-127 por separado, pero la de T-119 no empezó, y una sola sobre la candidata ahorra una corrida:
1. Carlos sube el bloque de T-127 y el de esta decisión.
2. Después del repaso, Carlos mueve `qa-r4` a la punta de `sprint-4` y hace ahí su prueba de T-119 (sección 7 de su informe).
3. **T-128, la candidata,** con Timonel en Opus 5.5: `version: 0.4.1+7` y `msix_version: 0.4.1.0`, con la suite y `analyze`. Yov pone al día la sección 4 de la lista del piloto: las reglas de T-127 antes que los clientes, la 0.4.1 encima de la 0.4.0 y la vuelta atrás.
4. **Codex acepta la 0.4.1 entera** en `qa-r4`:
   - T-119, con la prueba de Carlos y las dos pasadas de 10.77;
   - T-127, con sus baterías y una prueba de punta a punta en el emulador con la app real: la oficina, el muelle y un cliente 0.4.0 frente a una operación revisada;
   - la candidata, con la lista del piloto.
5. Con la aceptación, Carlos publica las reglas de T-127 y las coteja (sección 7). Después van los tres clientes, con la sección 4 de la lista, a más tardar el 4-nov, y al final la prueba de punta a punta de la sección 8, ya en la nube.

**Decide Carlos.**

La siguiente decisión es la **10.80**.

### 10.80 · Carlos probó T-119 a mano y pasa todo; Codex la repite en los navegadores; Carlos aprueba cerrar la 0.4.1 con una sola aceptación (29-oct, 16:30)

**La prueba de T-119 de Carlos** (sección 7 de `docs/T119-RESULTADOS.md`) fue la tarde del 29-oct, en `qa-r4` a `65db312`, con su mouse y su touchpad, en Windows, Chrome y Edge: «todo pasó».
- Compiló Windows y la Web con `tool/t100_main.dart`, sin Firebase, con el plano sintético de T-100 y un almacén aparte en `%TEMP%`. Nada tocó el almacén real.
- Al mover `qa-r4`, Git marcó tres archivos de `windows/flutter/` que Flutter regenera al compilar. Después de las dos compilaciones quedaron idénticos a los del repositorio.

**T-127 quedó en `cce3c4c`,** encima de `65db312` (10.79): Carlos subió primero el bloque de la decisión y después el de Timonel, con las 22 rutas que revisó Yov. La prueba de Carlos no llevaba T-127, pero T-127 no toca ningún archivo de T-119.

**Codex repite T-119 en Chrome y en Edge, con un conductor.** Es la parte Web de la aceptación de T-119, adelantada:
- los pasos 1 a 9 de la Web, con eventos sintéticos y con números, en `qa-r4` a `cce3c4c`;
- un instrumento calibrado en una página de control: donde no logre el efecto, el paso queda «no concluyente» y rige la prueba de Carlos;
- el rojo: el mismo conductor, contra la Web sin T-119, tiene que fallar en los pasos 1, 2, 3, 4 y 6;
- el informe en `docs/t119/navegadores-codex.md` y la evidencia en `build/t119-navegadores/`.

**Carlos aprueba la propuesta de 10.79 (16:22):** la 0.4.1 se cierra con una sola aceptación de Codex.
1. **T-128, la candidata,** con Timonel en Claude Opus 5.5, en Alto: `version: 0.4.1+7` y `msix_version: 0.4.1.0`, con la prueba de T-93, `analyze` y la suite.
2. **La lista del piloto, al día para la 0.4.1,** por Yov, en el mismo commit que esta decisión:
   - las reglas de T-127 antes que los clientes, en una sección 4.0 nueva;
   - la 0.4.1 encima de la 0.4.0 en Windows, sin desinstalar;
   - el listado en una operación publicada, en la oficina (1.17) y en el muelle (2.15);
   - la vuelta a la 0.4.0.
3. **Codex acepta la 0.4.1 entera** en `qa-r4`, sobre la punta con T-128:
   - T-119, con la prueba de Carlos, su conductor de los navegadores otra vez y las dos pasadas de 10.77;
   - T-127, con sus baterías y una prueba de punta a punta en el emulador con la app real, que incluye un cliente 0.4.0 frente a una operación revisada (O-127-1);
   - la candidata y la lista del piloto.
4. Con la aceptación, Carlos publica las reglas (4.0 de la lista) y los tres clientes, a más tardar el 4-nov, y hace la prueba de punta a punta de la sección 8 de T-127.

**Flutter va de a un comando y con la luz verde de Carlos.** La suite de T-128 nunca corre a la vez que el conductor de Codex, porque el pestillo de 300 ms se mide con tiempos. Y nada corre durante el repaso técnico de la Expo, que sigue pendiente, el ensayo del viernes ni la Expo del sábado.

La siguiente decisión es la **10.81**.

### 10.81 · La parte Web de T-119, aceptada por Codex; T-128 entregada y revisada; la aceptación de la 0.4.1 va a Codex (29-oct, 17:30)

**La parte Web de T-119, adelantada** (Codex, `docs/t119/navegadores-codex.md`, en `af87dd6`), sobre `cce3c4c`, con Chrome 156 y Edge 156:
- **Cumple en los dos navegadores:** la rueda en la silueta, el pestillo, los dos dedos y la barra. En el pestillo, los intervalos medidos quedaron a los dos lados de los 300 ms.
- **Ctrl + rueda amplía el plano** entre 75 y 300 %, con la celda quieta a menos de 0,43 dp. Queda no concluyente que el navegador no amplíe la página con Ctrl + rueda, y lo mismo los atajos Ctrl + «+» y «−»: el instrumento no logró ampliar ni la página de control. Ahí rige la prueba de Carlos (10.80).
- **El pellizco no amplía la página,** ni sobre el plano ni fuera de él. Ya era así antes de T-119: lo hace el motor de Flutter (sección 6 de T-119).
- **El rojo:** el mismo conductor, contra la Web sin T-119, falla en 1, 2, 3, 4 y 6, cada uno en su comprobación.
- **Yov lo revisó contra la evidencia:** la huella del informe y la del conductor coinciden con el manifiesto, y también 80 de sus 1139 archivos, tomados al azar. Los 624 originales siguen intactos, y la matriz final dice lo mismo que el informe.

**Tres observaciones, P3:**
- **O-119-1:** al pellizcar desde el 100 %, justo cuando la bahía deja de caber centrada, la celda se corre hasta 1,9 dp en Chrome y 1,4 en Edge. Ya desbordada, se corre 0,06, y con Ctrl + rueda en el mismo cruce, 0,43. La prueba de T-119 solo cubría el pellizco con la bahía ya desbordada.
  - **Yov propone aceptarla en la 0.4.1 y corregirla en T-120**, con una prueba que pellizque justo en ese cruce. Son unos 2 píxeles que la prueba de Carlos no vio, y corregirla ahora pediría otra entrega y otra aceptación antes del 4-nov.
  - Decide Carlos.
- **O-119-2:** el instrumento no logra el zoom del navegador ni con Ctrl + rueda ni con los atajos (arriba). No es del producto.
- **O-119-3:** las precauciones del instrumento. Entre ellas va una pista para O-040-1: al armar el conductor, la rueda horizontal que se pasaba del borde regresó la pestaña a la página anterior. Codex no lo da por reproducido.

**T-128, la candidata, entregada y revisada** (Timonel, en Claude Opus 5.5; `docs/T128-RESULTADOS.md`):
- `pubspec.yaml` cambia solo dos líneas: `version: 0.4.1+7` y `msix_version: 0.4.1.0`. `pubspec.lock` conserva su huella.
- La prueba de T-93 da 5 de 5; `analyze`, cero; y la suite, 1871 de 1871 en una corrida, sin omitidas. Corrió después de que Codex cerró sus navegadores.
- Fuera de `docs/`, nada más fija la versión: Gradle y el runner de Windows la toman del pubspec, y `version.json` lo genera la compilación.
- **Yov lo revisó contra el disco:** el diff del pubspec, la huella del lock y los tres registros.
- **O-128-1, P3:** `tool/t93_msix.ps1` trae `-Version '1.0.0.0'` por omisión, y eso manda sobre el pubspec.
  - Sin `-Version` sale un `BayStream_1.0.0.0.msix`, y una vez instalado, Windows ya no deja poner una 0.4.x encima.
  - La lista del piloto siempre pasa `-Version`, así que en la 0.4.1 no hace daño.
  - **Yov propone que el script lea `msix_version` del pubspec por omisión**, en la tarea del banco, después de la Expo. Decide Carlos.

**Lo que sigue:**
1. Carlos sube el bloque de T-128 y el de esta decisión, y mueve `qa-r4` a la punta.
2. Codex acepta la 0.4.1 entera (10.80, punto 3) en `docs/t128/aceptacion-codex.md`. Además de lo de 10.80, hace una prueba de punta a punta con la app real contra el emulador, la primera que escribe de verdad contra las reglas de T-127, y compila la candidata en los tres clientes.
3. El repaso técnico de la Expo, que sigue pendiente, va antes de la luz verde de esa aceptación. Mientras tanto, Codex solo lee y prepara.
4. Con la aceptación, la sección 4 de la lista: las reglas (4.0), la mezcla y los tres clientes, a más tardar el 4-nov, y después 0.7.

La siguiente decisión es la **10.82**.

### 10.82 · Carlos aprueba las dos propuestas de 10.81 (29-oct, 17:19)

- **O-119-1** queda como conocida en la 0.4.1 y va a T-120, con una prueba que pellizque justo cuando la bahía deja de caber centrada.
- **O-128-1** va a la tarea del banco, después de la Expo: `tool/t93_msix.ps1` leerá `msix_version` del pubspec cuando no se le pase `-Version`. Hasta entonces, la lista del piloto lo llama siempre con la versión.
- Esta decisión se sube junto con la revisión de la aceptación de la 0.4.1. Así la punta de `sprint-4` no se mueve mientras Codex acepta en `qa-r4`, porque su Paso 0 la fija en `c893687`.

La siguiente decisión es la **10.83**.

### 10.83 · Codex acepta la 0.4.1 con dos reservas (29-oct, 23:50)

**Codex aceptó la 0.4.1 con reservas** (`docs/t128/aceptacion-codex.md`), sobre `c893687`:
- **P1 · T-119:**
  - el código, cotejado; 11 de 11 pruebas en verde, y las 11 en rojo contra `83d7b85`, por comportamiento;
  - en Chrome y en Edge, lo mismo que en la parte Web adelantada (10.81);
  - en Windows a 200 %, el arrastre de T-105 y H7 cumple: Carlos lo hizo y el plano se desplazó hasta el borde.
- **P2 · T-127:**
  - 19 de 19 pruebas, y las seis baterías como se esperaba;
  - los 14 pasos de la sección 8 de T-127, con la app real contra el emulador. La oficina y el muelle fueron dos contextos de Chrome, el muelle a 360 × 800: no cubre el Honor ni Android, que van en 0.7;
  - la compatibilidad con la 0.4.0 en sus cinco casos, también la vuelta del almacén local.
- **P3 · T-128:** la candidata compila en los tres clientes, y cada uno dice 0.4.1 (7). El AAB lleva la firma de depuración: acredita la compilación, pero no es el que va a Play.
- **P4 · La lista del piloto:**
  - los rótulos que cita existen;
  - los ocho bloques de PowerShell pasan el analizador;
  - cuadran las huellas, la mezcla y el `.sha256`.
- **La suite:** 1871 de 1871 en una sola corrida, sobre una copia limpia, y `analyze` en cero. Las regresiones con el banco de T-100 cumplen en los tres clientes.

**El paso 6 necesitó una reserva.** `T100_CARGA.edi` no trae ninguna, porque sus diez vacíos llevan número.
- Con el visto bueno de Carlos, Codex usó una copia en la que el OR 16, que es un vacío, pierde su número: `EQD+CN+MNLU0000827+45R1++2+4` pasa a `EQD+CN++45R1++2+4`. Su celda, 010-01-04, queda como reserva.
- Lo mismo les pasa a 0.7 y 2.6 de la lista del piloto: Yov los corrige.

**Las dos reservas, P2:**
- **O-128-2:** después de revisar el listado, el primer «Cerrar operación» de la oficina cierra la operación en la nube, pero dice «No se encontró la operación para cerrarla en este dispositivo o en la nube…» y deja la copia local abierta.
  - Al volver a abrir «Nube y cuenta» y repetirlo, dice «Operación cerrada.» y la cierra también en el dispositivo.
  - No se pierde ningún movimiento, y la nube rechaza otra revisión de la operación cerrada.
  - `close` no cambió en T-127, y la causa no está aislada. Se vio con la oficina en Chrome.
- **O-128-4:** no se logró provocar a mano un pellizco que pierda el foco sin su evento final, porque los pellizcos de Carlos terminaron antes de perderlo. Es una prueba que falta, no un defecto visto.

**Dos más, P3:** O-128-3, un error al arrancar el banco Web en el navegador integrado, sin atribuir; y O-128-1, ya decidida en 10.82.

**Yov lo revisó contra la evidencia:**
- la huella del informe es la del manifiesto y la del bloque de Codex;
- 100 de los 1189 archivos del manifiesto, tomados al azar, coinciden;
- la suite registra 1871 pruebas aprobadas, sin fallas ni omitidas, y `analyze` dice «No issues found!».

**Yov propone; decide Carlos:**
1. Aceptar las dos reservas y publicar la 0.4.1 después de la Expo. El paso 1.15 de la lista dirá qué hacer si el cierre falla: la nube ya quedó cerrada, y basta repetirlo.
2. **T-129, después de la Expo:** Timonel diagnostica O-128-2 con una prueba roja, en Fable 5.1 porque toca la sincronización.
   - Si el arreglo es chico, entra antes de publicar, con una revisión corta de Codex.
   - Si no, va a la 0.4.2.
3. **O-128-4 va a T-120:** que el plano suelte el pellizco cuando pierda el foco, con su prueba.

La siguiente decisión es la **10.84**.

### 10.84 · Carlos acepta las reservas: la 0.4.1 se publica después de la Expo, y T-129 diagnostica el cierre (29-oct, 23:55)

**Carlos aprueba las tres propuestas de 10.83 (23:49):**
1. **La 0.4.1 se publica después de la Expo, con las dos reservas a la vista.** El paso 1.15 de la lista dice qué hacer si el cierre falla (O-128-2): la nube ya la cerró, y basta repetirlo desde «Nube y cuenta». La sección 5 anota O-128-2 y O-128-4, con lo que hay que hacer mientras tanto.
2. **T-129, después de la Expo:** Timonel diagnostica O-128-2 con una prueba roja, en Fable 5.1. Si el arreglo es chico, entra antes de publicar, con una revisión corta de Codex; si no, va a la 0.4.2.
3. **O-128-4 va a T-120.**

**La lista del piloto queda al día,** en el mismo commit que esta decisión:
- **«Datos»** trae dos copias para el ensayo:
  - `T100_LISTADO_v2.xlsx`, el listado sin la fila del OR 1;
  - `T100_CARGA_RESERVA.edi`, el plan de carga con la reserva del OR 16. Va con un bloque que la deriva de `T100_CARGA.edi` y comprueba las dos huellas. Yov comprobó que el cambio da, byte a byte, la copia de la aceptación de Codex.
  - Los sintéticos se generan en `%TEMP%\t100-ensayo`.
- **0.7:** la oficina abre `T100_CARGA_RESERVA.edi`, porque el paso 6 necesita una reserva. Si en el paso 13 el cierre falla, es O-128-2.
- **2.6:** en el ensayo, el vacío que se asigna es el OR 16, a la reserva 010-01-04.
- **1.15:** qué hacer si el cierre dice «No se encontró la operación…».
- **El encabezado y la sección 5:** la aceptación con sus dos reservas.

**Lo que sigue:**
1. Mañana, primero la Expo: el repaso técnico y el ensayo, sin agentes con Flutter.
2. Después de la Expo:
   - T-129;
   - con lo que salga, la publicación de la 0.4.1 con la sección 4 de la lista (primero las reglas, en 4.0);
   - y la prueba de 0.7, a más tardar el 4-nov.

La siguiente decisión es la **10.85**.

### 10.85 · La tercera prueba piloto, con un buque real: la descarga sale completa, la carga corre con un rodeo y el papel cuadra con la app (1 y 2-nov)

**El piloto (domingo 1-nov):** el MAGELLAN STAR, viaje 26043S, escala GTSTC, con la 0.4.0. La oficina, en la Web del iPhone de Carlos (tema oscuro); el muelle, en el Honor. Los archivos reales (el reporte de MACS3, el plan de carga y el listado de la agencia) no entran al repositorio: aquí van solo números de orden, posiciones, códigos y conteos. El registro hora por hora está en el proyecto de Yov (`BayStream_Piloto3_MAGELLAN_STAR_1nov.md`).
- **La descarga salió completa en la app.** H1 de la 3.1.1 (GTSTC como escala en un plano de llegada) quedó confirmado en una operación real.
- **La carga tropezó tres veces y después corrió:**
  - el plan abierto era el de otro viaje, el 26039S del 5-oct. El cruce con el listado lo avisó antes de cargar nada: 0 de 104 llenos;
  - la operación ya publicada no acepta un plan nuevo (`OperationSources.save`); la 0.4.1 abre esa puerta solo para el listado (T-127);
  - dos equivalencias guardadas en el iPhone desviaban el listado, «Puerto PAMIT → JMKCT» y «Línea CRL → COS», elegidas al importar en el plan equivocado.
- **El rodeo:** otra operación, con una copia del plan de carga que dice 26043X en `TDT` (`RFF+VON` sigue en 26043S), el listado importado antes de publicar y las dos equivalencias corregidas. Desde ahí, el Honor cargó con los números de orden.
- **Al 2-nov, las dos terminaron y siguen abiertas:** la 26043S (descarga) y la 26043X (carga). La 26039S no se usó.

**El cotejo del papel con la app (2-nov).** Carlos mandó seis hojas del plano impreso, anotadas en el muelle (bahías 01/02, 09/10, 11, 14, 18 y 22), y ocho capturas del Honor (bahías 01, 02, 03, 10, 14, 18, 26 y 30). Yov las cruzó con el plan de carga y el listado, con un script que solo lee. Las 145 cargas del plan salen en al menos una foto: 70 en las dos, 32 solo en el papel y 43 solo en la app.
- **Las seis hojas cuentan lo mismo que el plan:** 4, 37, 5, 12, 21 y 23 movimientos.
- **Donde están los dos no hay ninguna contradicción:**
  - 59 celdas iguales, con el OR a la vista;
  - el 17 y el 123 de la bahía 14 cambiaron de celda: el papel lo marca con una flecha, y la app los tiene donde quedaron;
  - 8 celdas de la bahía 10 dicen «Revisar» y no dejan ver el OR (hallazgo 7). Según el papel, son un intercambio de 4 por 4 entre líneas: el 142, el 148, el 138 y el 130 (CRLY) en reservas de ONE, y el 67, el 62, el 63 y el 69 (ONE) en reservas de CRLY. Es lo que el muelle anotó como «30 × 40' HC vacíos (Crowley + ONE)»: el mismo tipo y el mismo destino, PAMIT. Todas las reservas quedaron llenas;
  - en una celda se equivoca el papel y no la app. El papel tiene el OR 136 dos veces, en la 010-04-84 y en la 010-02-08, y el 135 en ninguna; la app tiene el 136 en la 010-04-84 y el 135 en la 010-02-08. Un OR no puede estar en dos celdas: un BAPLIE digitado desde el papel habría repetido un contenedor y dejado fuera otro.
- **En la 010-06-06, el papel tiene el 144 escrito sobre otro número:** se corrigió hasta coincidir con la app, que a las 19:25 del 1-nov ya lo tenía ahí.
- **Lo que sale en una sola foto también cuadra con el plan:** en el papel, las bahías 09, 11 y 22; en la app, la 03, la 26 y la 30.

**Los hallazgos:**
1. **P1 · El plan de carga no entra en una operación ya publicada.** En el buque, la descarga y la carga van a la vez, y el plan de carga llega o se corrige después de publicar. Va a **T-130**: que una operación publicada acepte el plan que le falta, con el mecanismo de T-127. Reemplazar un plan que ya tiene movimientos se decide en el diseño. Plazo de Carlos: antes del 7-nov.
2. **P2 · La lista del piloto cargaba el plano de llegada (1.8) después de publicar (1.7).** Se corrige en este mismo commit: los dos pasos cambian de lugar.
3. **P2 · Una equivalencia elegida en un plan equivocado contamina las importaciones siguientes,** porque lo guardado manda aunque los contenedores la contradigan. Sin la corrección, el BAPLIE de salida habría mandado 40 vacíos a JMKCT con la línea COS. Propuesta: no guardar lo elegido sin respaldo, o atarlo al buque y al viaje, y pedir confirmación cuando el plan dice otra cosa.
4. **P3 · Avisar cuando el viaje del listado no es el del plan.**
5. **Corregido · Un vacío en la reserva de otro grupo ya estaba previsto:** pide un motivo, lo deja cargar y lo marca «Revisar» (`ConflictKind.otherGroup`).
6. **P2 (era P3) · La oficina no tiene cómo dar por buena una desviación justificada.** Solo tiene «Deshacer carga» y «Corregir». El cotejo lo muestra: los 8 «Revisar» de la bahía 10 son correctos y se quedan marcados. Propuesta: «Aceptar con motivo», también para varios a la vez, o declarar antes de operar que los vacíos de dos líneas son intercambiables para el mismo tipo y destino.
7. **P2 · La marca tapa el número de orden.** Los 8 «Revisar» son justo las celdas que había que comparar con el papel. Propuesta de Carlos: el OR sigue siendo el texto grande y la marca va pequeña, con su icono, como segunda línea.
8. **P3 · En un teléfono, la oficina y el muelle se ven iguales.** Va a la 10.86.

**Para la tesis, lo que atrapó el cruce:** el plan de otro viaje (0 de 104); las dos equivalencias (3 llenos con datos distintos y 40 vacíos sin grupo); tres peligrosas con el número ONU distinto en el listado y en el plan (OR 79, 122 y 126: UN 2903 contra 2902); los cancelados del listado (OR 49 y 50, reemplazados por el 149 y el 150); y el OR repetido del papel.

**El cierre, como se lo explicó Yov a Carlos el 2-nov:**
- **El muelle:** «0 pendientes» en su modo y el punto verde «Al día» en cada teléfono. Si dice «Enviando», «Sin conexión» o «Revisar», «Nube y cuenta» → «Reintentar», con red. Avisa a la oficina que terminó. No cierra el plano ni borra nada, y guarda el impreso.
- **La oficina, en este orden, porque cerrar no se deshace:**
  1. confirma con el muelle que todos sus equipos están «Al día»;
  2. en «Avance», 0 pendientes; toca cada conflicto y lee su motivo;
  3. «Lista» → «Generar BAPLIE de salida»: lee el resumen, «Copiar cancelados» y «Guardar BAPLIE de salida»;
  4. «Comparar con otro BAPLIE…» con el archivo guardado. Con el plan de carga abierto, «Cargados» son los vacíos de las reservas, «Descargados» lo que el plan traía y no salió, en «Permanentes» aparecen los que cambiaron de celda, y «Reservas sin número» baja a 0 en el segundo;
  5. en la 26043X, antes de enviarlo, `TDT` vuelve a 26043S;
  6. manda a la línea el BAPLIE de salida y los cancelados;
  7. «Nube y cuenta» → «Cerrar operación». Si dice «No se encontró la operación…», es O-128-2: repetir.
- **Del resultado, la app exporta hoy dos cosas:** el BAPLIE de salida y la lista de cancelados. «Exportar PDF», «CSV» y «JSON» (en «Más») exportan el plan como llegó, sin los OR ni lo cargado.

**Yov propone; decide Carlos:**
1. Antes del 7-nov, solo T-130 y T-131 (10.86). El hallazgo 7, si alcanza el tiempo, en la misma versión; si no, después.
2. Después del 7-nov, hacia la 1.0.0:
   - el informe de cierre en PDF: el plano final por bahía con los OR, los movimientos por bahía, los cancelados, los conflictos con su motivo, las horas y la huella del BAPLIE de salida. Reemplaza las fotos del papel;
   - el cierre guiado: una lista en la oficina antes de «Cerrar operación», y un «Terminé» desde el muelle;
   - exportar los movimientos en CSV: OR, contenedor, celda, hora, quién y motivo;
   - «Aceptar con motivo» (hallazgo 6), y los hallazgos 3 y 4;
   - que las exportaciones del plan digan que son del plan («PDF del plan recibido»), para que nadie las confunda con el resultado.
3. Hoy, Carlos genera el BAPLIE de salida de la 26043X sin cerrar todavía, y Yov lo cruza con el plan, el listado y el papel. La 010-02-08 se verifica con el número del contenedor en el registro de la terminal.

La siguiente decisión es la **10.86**.

### 10.86 · El rol, a la vista: el distintivo B, «Filo de metal», va en T-131 (1-nov, 23:41)

**El hallazgo 8 de la 10.85:** en un teléfono, la oficina y el muelle se ven iguales. El aspecto lo decide el equipo (`bayStreamEsMuelle`), no el rol de la cuenta.
- **Carlos (23:09):** los permisos no cambian; el rol va en la cabecera como un distintivo con diseño, no como texto plano.
- **Yov publicó el lienzo «Distintivo de rol · BayStream»** (artefacto privado de Carlos: https://claude.ai/artifact/L9ajRePXVuWAuXcUPV1V9H), con dos variantes en el Honor, en la Web del iPhone y en la laptop: A, «Ficha», con la paleta actual, y B, «Filo de metal», con el cobre y el oro de la presentación del 7-nov, solo en el filo y en el ícono.
- **Carlos eligió B (23:41).** Es el primer cambio visual del rediseño que viene después y entra ya, en la versión que se presenta el 7-nov. Es la única pieza de la app con los metales antes de esa fecha: la decisión del 27-oct, que deja el 3D y el brillo para después de entregar, sigue para todo lo demás.

**La especificación:**

| | Muelle | Oficina |
|---|---|---|
| Fondo, de arriba abajo | #0B3E93 → #082F70 | #16305C → #0E2244 |
| Filo de 1.5 dp, a 135° | cobre: #F8D2B6 → #E0895A (55 %) → #9E5530 | oro: #FFF0C4 → #F2C46D (55 %) → #A87A2C |
| Ícono | `muelle` (U+E017) en #F4B48E | `oficina` (U+E023, nuevo) en #F2C46D |
| Rótulo | «Muelle» en #FFFFFF | «Oficina» en #F4F6FB |

- Los colores no cambian con el tema y van a `BsPaleta`.
- Es una píldora de `alturaChip` (40 en el muelle, 32 en la oficina) con zona táctil de 48 dp, el rótulo en IBM Plex Sans Condensed 600 y sin animación. La forma compacta es solo el ícono, en un círculo con el mismo relleno y el mismo filo.
- **El metal va solo en el filo y en el ícono, nunca de relleno:** así no se confunde con el naranja de «recién movido» ni con el ámbar de «Revisar». Es la única excepción a la escala de un solo tono y a «sin degradados».
- **El rol sale de `operatorProvider`:** con una cuenta autorizada, también la de la caché; sin cuenta o sin autorizar, no hay distintivo. Al tocarlo se abre «Nube y cuenta».
- **Dónde va:** en la banda del muelle, en la segunda fila, a la izquierda de Descarga / Carga; y en el título del viaje, junto al nombre del buque, que cubre la barra superior del teléfono y la cabecera de la oficina. En la laptop no va a la derecha, como en el lienzo: así es una sola regla.
- **Cómo cabe:** primero completo; si no, compacto; y solo después el nombre se encoge, como hoy.

**El orden:**
1. Nube dibuja el ícono `oficina` (U+E023): primero tres conceptos, Carlos elige y después el paquete v3, con los 35 glifos de antes sin cambios. Carlos lo guarda en `C:\Proyectos\baystream-iconos-paquete-v3.zip`.
2. T-131 va a Timonel, en un chat nuevo con Claude Opus 5.5 en Extra, cuando estén el v3 y `lib/` libre. Puede correr mientras T-130 está en su fase de diseño, que solo escribe en `docs/`; si el diseño de T-130 se aprueba antes, su código espera a que T-131 se entregue.
3. Propuesta: Codex acepta T-130 y T-131 juntas, en la candidata que se publica antes del 7-nov.

Los dos prompts están en el proyecto de Yov (`BayStream_Distintivo_de_rol_T131.md`).

La siguiente decisión es la **10.87**.

### 10.87 · La 26043X, cerrada: el BAPLIE de salida cuadra en contenido, y el cotejo encuentra cinco defectos del archivo (2-nov, 18:31)

**Carlos cerró la carga en la laptop, con la cuenta de oficina:**
- «Avance» y el Plano: «Carga 145 de 145», «Llenos 99 de 99», «Vacíos 46 de 46», 8 conflictos y 0 cancelados. El último movimiento fue una carga, el 2-nov a las 03:11.
- «Generar BAPLIE de salida»: «503 contenedores a bordo en la salida.», «Pendientes: 0 de carga y 0 de descarga.», «8 conflictos vigentes.» y «Cancelados vigentes (0)». Después, «Guardar BAPLIE de salida».
- «Cerrar operación»: «Operación cerrada.» al primer intento. O-128-2 no salió; aquí el listado no se revisó después de publicar, lo que sirve a T-129.

**El cotejo de Yov** cruzó el BAPLIE de salida con el plan de carga, el listado, el papel (102 celdas) y las capturas (113 celdas), con scripts que solo leen.
- **La sintaxis cuadra:**
  - UNT cuenta 4262 segmentos, y las referencias de UNH, UNT, UNB y UNZ coinciden;
  - hay 503 celdas y 503 contenedores, sin repetir;
  - ningún grupo queda sin tipo, POL, POD ni línea.
- **El contenido es correcto:**
  - los 358 que siguen a bordo salen idénticos al plan, byte a byte, salvo tres textos (defecto 2);
  - las 145 cargas, 99 llenos y 46 vacíos, salen cada una en su celda física, con el tipo, el destino, la línea y el peso del listado traducidos con las 15 equivalencias, sin una sola diferencia;
  - los 8 «Revisar» de la bahía 10 son los OR que decía el papel: un intercambio de 4 por 4 entre CRLY y ONE, con el que cada línea conserva sus espacios;
  - el 17 y el 123 salen donde quedaron;
  - el peso, 6868.7 t, es el del plan (6708.6 t) más la tara real de los 45 vacíos (157.4 t) más los VGM del listado (2.7 t).
- **El papel tenía un error que la salida confirma:** en la 010-02-08 va el 135, no el 136, que está en la 010-04-84. Se confirma con el registro de la terminal.
- **Del listado no cargaron cinco llenos:** el 49 y el 50 («REEMPLAZO - CANCEL»), y el 75, el 106 y el 150, que no tenían celda en el plan. Falta confirmar que el 75, el 106 y el 150 no subieron. La página del BAPLIE de salida no los menciona.

**Los defectos del archivo, todos del escritor:**
1. **P1 · Las peligrosas pierden datos.** Un lleno con fila en el listado sale armado solo con la fila (`_loaded`), y el DGS queda en clase y número ONU:
   - el 76 pierde el punto de inflamación y el grupo de embalaje;
   - el 79, el 122 y el 126 pierden el grupo de embalaje y la etiqueta, y su número ONU pasa del 2902 del plan al 2903 del listado sin aviso.
2. **P2 · La codificación.** El plan se lee como Latin-1 (`String.fromCharCodes`) y la salida se escribe en UTF-8 (`utf8.encode`), así que las tildes del FTX de tres contenedores de la bahía 26 salen dobles.
3. **P2 · Los pesos.** `weight()` escribe el número tal cual: 21 VGM salen con decimales, y 3 con restos de coma flotante («18837.129999999997»).
4. **P3 · LOC+13 repite el destino en las 145 cargas.** Sale del POT del listado, que es igual al POD en sus 150 filas, y el archivo dice trasbordo donde no lo hay.
5. **P1, latente · Los refrigerados llenos saldrían sin temperatura.** El mismo `_loaded` no escribe TMP: ni la del plan ni la que trae el listado («REEFER TEMP»). También perdería el LOC+83 y los FTX del plan. En este piloto no pasó, porque el único refrigerado que cargó fue un vacío, el OR 45; en una exportación con refrigerados llenos, la salida no llevaría sus temperaturas.

Aparte de los cinco, `TDT` dice 26043X por el rodeo, y eso lo resuelve T-130.

**La copia corregida y las evidencias:**
- Yov preparó una copia del BAPLIE de salida para enviar:
  - corrige el viaje, las tildes, los pesos al kilo, los DGS completos del plan y los LOC+13; lo demás queda igual;
  - lo que sigue a bordo queda idéntico al plan en sus 358 grupos;
  - en el 79, el 122 y el 126 deja el UN 2902 del plan hasta que la declaración de peligrosas diga cuál es.
- Las evidencias del piloto están en un zip que no va a ningún repositorio: las fuentes, los dos BAPLIE de salida, el informe y el CSV del cotejo, los scripts, y las 40 fotos y capturas, con su LEEME y sus huellas.

**Yov propone; decide Carlos:**
1. **T-132 · El BAPLIE de salida, fiel:**
   - cada carga con fila parte del grupo del plan, con los datos del listado encima;
   - si el listado y el plan no coinciden en una peligrosa, la página lo muestra y no elige sola;
   - la salida se escribe con los mismos bytes que se leyeron;
   - los pesos van al kilo, y LOC+13 solo si el POT no es el POD;
   - la página lista las filas del listado que no cargaron.
   - la temperatura de cada refrigerado lleno: la del plan, o la del listado si el plan no la trae.
   Es P1 por las peligrosas y por los refrigerados. Hasta que esté, un BAPLIE de salida con peligrosas o con refrigerados llenos se revisa a mano.
2. **Carlos confirma tres cosas:** si el 150, el 75 y el 106 subieron; el número ONU del 79, el 122 y el 126; y el contenedor de la 010-02-08.
3. **Cerrar la 26043S.** En la nube siguen abiertas también ECO BORA 26042SB y BUQUE PRUEBA T98.

La siguiente decisión es la **10.88**.

### 10.88 · El orden para empezar los cambios del piloto (2-nov, 18:50)

**Carlos pide los prompts para empezar todos los cambios de la tercera prueba piloto.** Yov los deja en este orden. En la carpeta del rediseño, `lib/`, `test/` y `pubspec.*` siguen siendo de una tarea a la vez.
1. **T-129, las corridas** (Timonel, el mismo chat, en Fable 5.1): las seis de la sección 6 de su informe. Con todo en verde, Carlos confirma su bloque de Git.
2. **La revisión corta de T-129** (Codex, en `baystream-qa-r4`), como manda la 10.84.
3. **El ícono `oficina`** (Nube), en paralelo con todo, porque no toca el repositorio.
4. **T-130, fase 1: el diseño** (Timonel, Fable 5.1). Puede ir en paralelo con los pasos 1 a 3, porque solo escribe en `docs/`. Carlos lo aprueba.
5. **T-131** (Timonel, Opus 5.5), cuando T-129 esté en commits y el paquete v3 de Nube esté en `C:\Proyectos\`.
6. **T-130, fase 2: el código**, cuando T-131 se entregue y Carlos haya aprobado el diseño.
7. **T-132 · El BAPLIE de salida, fiel** (Codex), en su propia carpeta y rama: `C:\Proyectos\baystream-t132`, rama `t132-salida`, desde `sprint-4`, si Carlos la abre. Así corre en paralelo y se mezcla después, como T-126. Si no, va después de T-130, en la carpeta del rediseño.
8. **Nace T-133 · La marca no tapa el número de orden** (el hallazgo 7; Timonel). Va después de T-131, si alcanza antes del 7-nov.

**El semáforo:** un comando de Flutter a la vez en la máquina, también con dos carpetas abiertas. Carlos da la luz verde.

**Lo que escribe Yov cuando lleguen los informes:** las aceptaciones de T-131, T-130, T-132 y T-133, y la candidata que se publica antes del 7-nov, con la 0.4.1 adentro.

Los prompts están en el proyecto de Yov (`BayStream_Prompts_Sprint4_3nov.md`).

La siguiente decisión es la **10.89**.

### 10.89 · T-129: el rojo y el verde salen; para que analyze dé cero, la nube falsa pasa a la capa de plataforma (2-nov, 21:26)

**Timonel corrió T-129 sobre `687d68d`.** Lo hizo en un chat nuevo con Opus 5.5, no en Fable 5.1 como decía la 10.88.
- **El rojo:** con el `close()` de `a52d203`, las pruebas 1 y 2 fallan por comportamiento («not_found: No se encontró la operación…») y las otras tres pasan.
- **El verde:** 5 de 5 con el arreglo.
- **`analyze` no da cero:** salen 4 avisos, todos en `test/support/t129_fake_firestore.dart` (`subtype_of_sealed_class` ×3 y `must_be_immutable`). La nube falsa implementa `DocumentReference`, `DocumentSnapshot` y `Query`, que `cloud_firestore` 6.8.0 marca `@sealed`, y la línea base no admite `// ignore:`.

**Carlos autoriza una dependencia de desarrollo: `cloud_firestore_platform_interface` 8.0.6.** Sirve para rehacer la nube falsa en la capa de plataforma, que sí está hecha para extenderse.
- Ya está en `pubspec.lock` como transitiva, así que no se baja nada nuevo.
- Cambia `pubspec.yaml`, en `dev_dependencies`, y en `pubspec.lock` esa entrada pasa a «direct dev».
- El arreglo y `lib/` no cambian.

Después van el rojo y el verde con la falsa nueva, la suite completa y `analyze` en cero. La revisión corta de Codex (10.88, paso 2) se hace sobre ese commit.

**Una corrección a la 10.87:** que la 26043X cerrara al primer intento no pone a prueba O-128-2. El fallo necesita que la oficina escuche el documento de la operación (T-129, 3.5), y esa escucha llegó con T-127, en la 0.4.1. Si la laptop tenía la 0.4.0, no la había. Carlos confirma qué versión tiene la laptop.

La siguiente decisión es la **10.90**.

### 10.90 · T-129 en commits, T-132 revisada e integrada, el diseño de T-130 aprobado con seis ajustes, el orden nuevo y el ícono `oficina` (2-nov, 22:25)

**T-129 está en `2d98f23`** (22:07). La nube falsa quedó en la capa de plataforma, con `cloud_firestore_platform_interface` 8.0.6 como dependencia de desarrollo (10.89):
- `pubspec.yaml` suma cuatro líneas en `dev_dependencies`, y en `pubspec.lock` cambia una sola, de `transitive` a `"direct dev"`;
- el rojo sale +3 −2 por comportamiento, el verde 5 de 5, la suite 1876 de 1876 sin omitidas y `analyze` en cero;
- la falsa monta la app de Firebase de prueba con `firebase_core`, sin otra dependencia.

Yov lo comprobó en el disco. Codex hace la revisión corta (10.88, paso 2) en `baystream-qa-r4`, sobre `2d98f23`.

**T-132 se entregó en `t132-salida`, sobre `687d68d`** (Codex, 21:51):
- Cubre los seis defectos de la 10.87:
  - los llenos parten del grupo del plan (DGS completo, TMP, LOC+83, FTX y RNG);
  - la oficina elige, contenedor por contenedor, cuando el plan y el listado no coinciden en la peligrosa o en la temperatura;
  - la salida conserva los bytes del plan y los pesos nuevos van al kilo;
  - LOC+13 sale solo si el POT difiere del POD;
  - la página lista y copia las filas que no cargaron.
- Trae 36 pruebas nuevas: la suite da 1907 de 1907 sin omitidas, `analyze` en cero y `pubspec.*` no cambia.
- Yov lo revisó en su carpeta: cambian los 12 archivos de su bloque y solo hay datos sintéticos.
- Una observación menor (P3), para la aceptación: su lista de UNOA deja fuera `! " % & * ; < >`, que la norma admite. Bloquea de más; no corrompe.

Carlos la integra en sprint-4 con una mezcla. El cotejo con los datos reales del piloto va en la aceptación de la candidata.

**Carlos aprueba el diseño de T-130** con las cinco decisiones de su 3.14 y seis ajustes de Yov:
1. **La búsqueda mira también las operaciones abiertas de la nube.** Hoy `find` solo mira el equipo, y desde un equipo que no se unió se puede publicar una segunda operación de la misma escala. Si la operación no está en el equipo, la banda lleva a «Unirse», y «Publicar operación» no publica una segunda del mismo buque, viaje y puerto.
2. **El diálogo dice cuándo se publicó la operación.** Con más de una abierta de ese buque en la escala, la app no elige.
3. **El eco antes que el acuse,** la lección de T-129: la oficina que agrega no se avisa a sí misma ni guarda dos veces. `replaceSource` de T-127 tiene el mismo hueco y se cierra igual.
4. **Las reglas:** las dos cláusulas y el ajuste al trozo publicado con `op.createdAt == request.time`, sin accesos de más, porque un lote tiene 20 y Firestore no promete el caché. La batería mide una publicación de cinco trozos y una adición de cuatro.
5. **El nombre del archivo de salida y la nota del viaje los hace T-130** (`OperationSource.voyage ?? operation.voyageNumber`), porque T-132 entra antes en sprint-4.
6. **El cortafuegos de la prueba de punta a punta** lo abre y lo cierra Carlos, solo en el perfil privado.

Reemplazar un BAPLIE queda primero en la lista de después del 7-nov: el plan de carga suele revisarse durante la escala. Timonel estima la fase 2 en unas 19 h. Si el 4-nov en la noche no va por la mitad, lo primero que espera es el viaje distinto, porque en el piloto los dos planos tenían el mismo.

**El orden cambia.** La fase 2 de T-130 no espera a T-131: empieza en `baystream-rediseno` con T-129 y T-132 en sprint-4, sobre una suite de 1912 y `analyze` en cero. T-131 va en su propia carpeta, `C:\Proyectos\baystream-t131` (rama `t131-distintivo`), y se cruza con T-130 solo en `vessel_overview_page.dart`, en funciones distintas. Un comando de Flutter a la vez en la máquina, y nunca dos suites completas a la vez.

**El ícono `oficina`: Carlos elige la propuesta (a)**, la pantalla con la rejilla del plano calada sobre su pie, que es la elección que le dejaba la 10.86. Yov también votó por la (a): es la que mejor se lee a 18 px, la más cercana al peso de `muelle` (92 frente a 75) y dice «el plano en pantalla». Nube entregó el paquete v3 (22:15) y Yov lo revisó:
- de 86 archivos, 73 son idénticos al v2 del repositorio, 12 cambian y 1 es nuevo (`svg/oficina.svg`), como dice su LEEME;
- en la fuente 1.2, los 35 glifos de antes conservan contorno, avance y código, `oficina` va en U+E023 y las métricas no cambian;
- el SVG es el de la propuesta (a), trazo a trazo, y el nombre de la fuente no trae datos personales.

Además del ícono, cambian cinco fuentes del generador (`generar.py`, `iconos.py`, `fuente.py`, `comprobar_skia.py` y la plantilla del LEEME), declaradas por Nube, para que `oficina` caiga en U+E023 sin mover los 35. T-131 copia los 13 archivos que el LEEME da por cambiados o nuevos. El paquete no se versiona desde la sesión de Nube: entra con T-131.

**Pendiente:** Carlos confirma la versión de BayStream de la laptop (10.89).

La siguiente decisión es la **10.91**.

### 10.91 · La revisión corta de T-129 no pasa por un P2: el plazo del cierre se reinicia (2-nov, 22:45)

**Codex revisó T-129 sobre `2d98f23` (`docs/t129/revision-codex.md`). El dictamen es NO PASA, por un P2.**
- **Lo que sale bien:** las cinco pruebas en verde; el rojo de `a52d203`, +3 −2 por comportamiento; la suite, 1876 de 1876 sin omitidas, y `analyze` en cero. El criterio que acepta la instantánea es correcto, y la falsa usa la capa de plataforma sin clases selladas.
- **El P2:** en `_afterOwnWrite`, `.timeout(_networkTimeout)` va antes de `firstWhere`, y `Stream.timeout` reinicia los 45 s con cada evento, también con los que el filtro descarta. Con instantáneas rechazadas cada 40 s, el cierre sigue esperando a los 160 s. Yov lo comprobó en el código.
- **La corrección:** filtrar antes del plazo (`where(…).timeout(…).first`), con pruebas de silencio y de eventos rechazados sostenidos que exigen el `timeout` a los 45 s y ninguna escucha abierta.
  - La hace el chat de T-129 en `baystream-rediseno`, sobre sprint-4 con T-132.
  - Va antes de que empiece la fase 2 de T-130, que toca el mismo archivo.
  - Codex la vuelve a revisar.
- **El caso del emulador** (O-128-2, la oficina en Chrome) no se corrió. Queda para la revisión de la corrección, si la máquina está libre, o para la aceptación de la candidata.
- **Para después del 7-nov:** `flutter analyze` lee los `.dart` de `build/`. Timonel vio 129 avisos falsos y Codex tuvo que analizar una copia preparada. Conviene excluir `build/` en `analysis_options.yaml`.

La siguiente decisión es la **10.92**.

### 10.92 · La corrección de T-129 y tres definiciones de T-131 (2-nov, 23:20)

**El P2 de T-129 quedó corregido** (10.91), sobre `733a8ab`:
- **El arreglo.** En `_afterOwnWrite`, el filtro va antes del plazo (`where(criterio).timeout(45 s).first`). Las instantáneas descartadas ya no reinician los 45 s, y la escucha se suelta al llegar la buena o al vencer el plazo. Yov lo comprobó en el código.
- **Las pruebas nuevas.** Son dos, con el reloj simulado: una en silencio y otra con rechazos a los 40, 80, 120 y 160 s. En las dos, `timeout` a los 46 s, ninguna escucha abierta y la copia local abierta.
- **La falsa** gana `holdEcho` y `emitRejected`, y las cinco pruebas de siempre no cambian. Carlos autorizó tocarla: el encargo pedía usar la falsa y a la vez no tocar ese archivo, una contradicción de Yov.
- **Las cifras.**
  - El rojo, contra el `lib/` de `2d98f23`: +6 −1, con la falla en la de rechazos sostenidos.
  - El verde, 7 de 7.
  - La suite, 1914 de 1914 sin omitidas, y `analyze` en cero.
  - `pubspec.*` no cambia.
- **El reloj simulado.** La cancelación de `Stream.timeout` termina en la zona raíz, que el reloj simulado no corre. Las pruebas le dan vueltas reales con `tester.runAsync` (6.4 del informe de T-129).

Codex la vuelve a revisar sobre la punta nueva. La fase 2 de T-130 empieza sobre 1914.

**T-131: tres definiciones de Carlos** (23:12 a 23:15):
1. **El distintivo va a la derecha del bloque nombre + viaje**, centrado en su alto, y no en la línea del nombre.
   - Con la zona táctil de 48 dp, el título pasaba de 38 a 65 dp: la barra del teléfono (56) lo recortaba y la cabecera de la oficina crecía de 64 a 81.
   - Así nada crece. Si el viaje es más largo que el nombre, el distintivo queda después del viaje.
2. **El contraste sobre la banda del muelle** (#0D47A1). Ahí el relleno no separa (1.2 a 1.8:1).
   - La prueba exige 3:1 al filo en su tono central (cobre 3.25, oro 5.30) y en el claro.
   - El extremo oscuro (cobre 1.56, oro 2.25) se informa sin exigirse: es la sombra del metal, y el distintivo se reconoce por su ícono (5.5:1) y su rótulo (9.9:1).
   - Corrige la especificación del distintivo (10.86), que daba el filo a 3:1 en toda la banda. En el papel claro y en la noche pasa entero.
3. **El reporte de `tool/rediseno_contraste.py`**, `docs/rediseno/fase2bis/contraste.md`, se regenera con los pares nuevos y va en el bloque por su ruta exacta. Carlos autorizó ese archivo de `docs/`, y solo cambia la sección del distintivo.

**Pendiente:** la versión de BayStream de la laptop (10.89).

La siguiente decisión es la **10.93**.

### 10.93 · T-129 pasa la segunda revisión de Codex y queda cerrada; T-130 arranca sobre 1914 (2-nov, 23:40)

**Codex volvió a revisar T-129 sobre `a18d2d3` (sección 9 de `docs/t129/revision-codex.md`). PASA:** el P2 queda cerrado y no hay hallazgos P1, P2 ni P3 nuevos.
- El cierre responde entre los 44 y los 46 s y cancela la escucha, también con rechazos sostenidos.
- Las 7 pruebas de T-129 y las 3 sondas de Codex salen en verde. La suite da 1914 de 1914 sin omitidas, y `analyze` en cero sobre la copia preparada con fuentes idénticos.
- El emulador quedó fuera; el caso de O-128-2 en Chrome pasa a la aceptación de la candidata.

T-129 entra en la candidata que se presenta el 7-nov (10.84).

**T-130 empezó su fase 2 (23:28).** Su base dio `analyze` en cero y la suite 1914 de 1914. Esa suite corrió a la vez que la ventana exclusiva de Codex, porque el «Listo» de Yov no le recordó pedir la luz verde; Codex repitió sus sondas y `analyze` en otra ventana. Desde ahora, cada programador pide la luz verde a Carlos antes de cada comando de Flutter. El orden de la luz verde es T-130 primero, porque es la tarea que más tiempo necesita para llegar al 7-nov, y después T-131.

La siguiente decisión es la **10.94**.

### 10.94 · T-130 entregada y revisada; dos definiciones más de T-131 (3-nov, 01:10)

**T-130 entregó la fase 2** (Timonel, Fable 5.1, 01:00), sobre `a18d2d3`:
- **Las pruebas.**
  - Las 37 nuevas (dominio 18, pantallas 10, adaptador 9) salen en verde. Contra `a18d2d3` no compilan (254 errores, por el contrato nuevo, como en T-127).
  - La suite da 1951 de 1951 sin omitidas, y `analyze` en cero antes y después.
- **Las reglas en el emulador.**
  - Contra las de T-130: T-80 69 de 69, T-113 25 de 25, T-127 31 de 31 y T-130 38 de 38.
  - Contra las de T-127: las tres de siempre dan lo mismo, y la de T-130 cae en 11, todas donde debe.
  - El emulador no informa el límite de accesos. La cuenta a mano da 3 accesos por trozo: 17 al publicar cinco trozos y 14 al agregar cuatro, bajo el límite de 20.
- **Los seis ajustes de la 10.90 están:**
  1. la búsqueda cruza la nube (5 s; si no responde, lo local) y la banda lleva a «Unirse»;
  2. «Publicar operación» se niega ante otra abierta del mismo buque, viaje y puerto;
  3. el diálogo dice cuándo se publicó la operación y, con varias abiertas, no elige;
  4. el registro de escrituras propias en vuelo, que vale también para `replaceSource` de T-127;
  5. el trozo publicado se ata con `op.createdAt == request.time`;
  6. el nombre del archivo de salida y su nota llevan el viaje del plan de carga.
- **Yov lo revisó.** Cambian exactamente los 27 archivos del bloque. `pubspec.*`, `lib/main.dart`, las reglas de T-80 y T-127 y el escritor de la salida no cambian. En `vessel_overview_page.dart` toca las importaciones, tres líneas de `build()` y `_askForGeometry`. La mezcla de tres vías con T-131 en ese archivo sale sin conflictos.
- **Para la publicación.** Carlos publica las reglas de T-130 desde la consola (sección 10 del informe; huella normalizada `8B903949…`), después de la aceptación de Codex y antes de los clientes de la 0.4.2. La prueba de punta a punta (la laptop y el Honor contra el emulador, 3.10) va en la aceptación.
- Los cambios de la lista del piloto (sección 11 del informe) los integra Yov.

**T-131: dos definiciones más de Carlos (00:15 y 00:39), y lo que Yov pidió antes del commit:**
1. **En la banda del muelle,** si ni el compacto deja enteros «Descarga» y «Carga» (360 dp con la letra a 2.0), va sin distintivo.
2. **En la cabecera, el alto manda.**
   - El selector de modo conserva sus rótulos y el distintivo cede primero: completo; si no, compacto; si no, el nombre encogido, solo si el alto no cambia; y si no, sin distintivo.
   - La cabecera mide lo mismo con distintivo y sin él. A 1366 con la letra a 2.0 va sin distintivo, en 92 dp; antes del ajuste pasaba a dos líneas (144 dp).
3. **La evidencia de `build/t131/` no va a Git,** como en T-129 y T-132. Además, uno de sus registros trae una ruta con el usuario de Windows.

Para la línea base de `analyze`, T-131 copió de `baystream-t132` la entrada generada de T-124 (`build/t124/entradas/t124_entradas.dart`, fuera de Git).

**Para después del 7-nov:**
- Que `tool/t124_main.dart` no dependa de un archivo fuera de Git: toda carpeta nueva da `analyze` con 3 errores, y ya van tres veces.
- Excluir `build/` del analizador (10.91).
- Dos observaciones anteriores a T-131, en el teléfono: la línea «Bahía 02, carga: nada pendiente» mide 21 dp y no pasa la pauta de toque, y el peso por pila «110.0+?» queda a 4.33:1.

La siguiente decisión es la **10.95**.

### 10.95 · T-131 y T-133 en sprint-4; la candidata 0.4.2 queda para el 3-nov; las pruebas de Android, con una tablet en el emulador (3-nov, 01:50)

**T-131 está en sprint-4.** Su rama entró con la mezcla `725a74e` (01:11), sin conflictos. La suite de T-131 dio 2012 de 2012 y `analyze` cero.

**T-133 está en `4b939f3`** (Timonel, Opus 5.5, 01:44):
- **Lo que cambia.** Con marca, `BsCelda` conserva el código como texto grande y pone la marca debajo, con su ícono y su rótulo. Si no caben, gana el código. El relleno, el borde y la etiqueta accesible no cambian.
- **El caso del piloto.** Las 8 reservas de la bahía 10 dicen ahora «OR 130 · Revisar», «OR 148 · Revisar»…
- **Las cifras.**
  - Antes de tocar nada, su paso 0 dio la suite 2051 de 2051 y `analyze` cero, lo que confirma la mezcla de T-131.
  - Al cerrar, la suite da 2097 de 2097: son 46 pruebas nuevas, y se ajustaron 9 que buscaban el rótulo y con la fuente cuadrada de las pruebas ya no cabe.
  - `analyze` en cero; `pubspec.*`, `domain/` y `data/` no cambian.
- **Definiciones de Carlos** (01:15 a 01:45):
  - la marca va a 11 en el muelle, el mínimo de `DESIGN.md` 4.2, y a 10 en la oficina;
  - «Cancelado» pasa a «Cancel.», como «Re‑est.» (10.28);
  - «Bajando» y «Subiendo», que duran 1.5 s, quedan solo con su ícono;
  - en Descarga, el texto grande es ahora el código (en la vista «Destino», el puerto, GTSTC o PAMIT) y el estado va debajo. Carlos lo acepta así.
- **Para la aceptación (RNF-002):** cada celda con marca mide su rótulo al dibujarse, solo en la bahía a la vista, y Timonel no midió ese costo. Se revisa en el Honor con una bahía llena de marcas.

**La candidata 0.4.2 queda para el 3-nov.** Trae T-129, T-130, T-131, T-132 y T-133.
- La aceptación de Codex incluye:
  - la suite y `analyze` en la punta;
  - la prueba de punta a punta de T-130, con la laptop de oficina y el Honor de muelle contra el emulador de Firebase;
  - T-132 con los datos reales del piloto, fuera del repositorio;
  - el cierre de T-129 (O-128-2) en el emulador;
  - el distintivo de T-131 y las marcas de T-133 en el Honor;
  - la prueba del pellizco y Ctrl + rueda de Carlos en el `.exe`, Chrome y Edge.
- Después, Carlos publica las reglas de T-130 desde la consola y, al final, los clientes de la 0.4.2.

**El pellizco del touchpad** (consulta de Carlos, 01:38) no falla: entró con T-119 en la línea de la 0.4.1, y la `v0.4.0` (`be532ab`) no lo trae. La laptop y la Web publicada siguen en la 0.4.0, y por eso ahí no funciona. Carlos ya lo había probado el 29-oct en `qa-r4`: «todo pasó».

**Las pruebas de Android, desde el 3-nov.** El teléfono es el Honor, conectado por depuración USB. Cuando haga falta un emulador de Android, es una tablet, no un teléfono.

Con el Honor por USB, la prueba de punta a punta de T-130 puede llegar al emulador de Firebase de la laptop con `adb reverse` (8383 y 9399). Así no hace falta abrir el cortafuegos ni escuchar en `0.0.0.0` (ajuste 6 de la 10.90).

**Pendiente:** Carlos confirma la versión de BayStream de la laptop (10.89). Todo apunta a la 0.4.0.

La siguiente decisión es la **10.96**.

### 10.96 · T-134 entregada y revisada; la lista del piloto pasa a la 0.4.2; la aceptación de Codex va sin el Honor (3-nov, 10:50)

**T-134 está entregada** (Timonel, Opus 5.5, sobre `a9bbc05`; `docs/T134-RESULTADOS.md`):
- `pubspec.yaml` cambia dos líneas, `version: 0.4.2+8` y `msix_version: 0.4.2.0`, y conserva el CRLF. `pubspec.lock` no cambia.
- La prueba de T-93 da 5 de 5, `analyze` cero y la suite 2097 de 2097, sin omitidas, en 2:14. Timonel no compiló los clientes: los compila Codex en la aceptación.
- **Yov lo revisó contra el disco:**
  - deshechas las dos líneas, `pubspec.yaml` es el de `a9bbc05`, y `pubspec.lock` es el mismo;
  - los otros 694 archivos con seguimiento de `lib/`, `test/`, `tool/`, `integration_test/`, `android/`, `windows/`, `web/` y la configuración coinciden con `a9bbc05`, sin contar el fin de línea; lo que sobra son archivos generados que Git ignora;
  - los registros de `build/t134/` dicen lo mismo que el informe.
- **El 8 y no el 7:** el 7 era de la 0.4.1, que no se subió a Play. Play solo exige que el número suba, y el último subido es el 6.
- **O-128-1 sigue:** `tool/t93_msix.ps1` arma la 1.0.0.0 si no se le pasa `-Version`. La lista lo llama con `-Version 0.4.2.0`.

**La lista del piloto pasa a la 0.4.2** (`docs/piloto/LISTA-PILOTO.md`, Yov):
- las reglas de T-130 en 0.1 y 4.0, con la huella `8B903949…`. El respaldo de 4.0 acepta las de T-80 o las de T-127 y dice cuáles eran: deberían ser las de T-80, porque las de T-127 iban con la 0.4.1;
- 1.18, 1.19 y 2.16 son nuevos, y 1.7 deja de ir solo antes de publicar (sección 11 de T-130);
- 1.13 y 1.14 traen la página de T-132 y el viaje del plan de carga; 1.15, el cierre de T-129; 1.6 y 2.2, el distintivo; 2.3, 2.5 y 2.7, las marcas de T-133;
- la sección 4 es la de la 0.4.2: el AAB 8, el MSIX 0.4.2.0 encima de la 0.4.0.0 o de la 0.4.1.0, y la Web 0.4.2 (8). Si hay que volver a la 0.4.0 en Android, va con el `versionCode` 9;
- la sección 5 trae la regla de uso de T-130 (3.8) y lo que no se midió: el costo de las marcas en el Honor (RNF-002).

**Dos cosas que Yov encontró al leer el código, para la lista:**
1. **0.7: cerrar las operaciones de pruebas y pilotos anteriores que siguen abiertas** (10.87, punto 3).
   - La búsqueda de T-130 es por buque y escala, de cualquier viaje (`OperationSources.lookup`). Con la 26043S abierta, al abrir el plan del próximo MAGELLAN STAR en GTSTC, la banda propondría agregarlo a la 26043S en vez de abrir una operación nueva.
   - Las que se conocen son MAGELLAN STAR 26043S, ECO BORA 26042SB y BUQUE PRUEBA T98. Una operación cerrada no se reabre: Carlos decide cuáles cierra.
2. **Cada corrida contra Firebase de verdad lleva un viaje propio.**
   - Un equipo que ya tiene una operación publicada de un buque, viaje y escala la vuelve a encontrar, aunque esté cerrada (`OperationSources.find`), y no abre otra: «La operación de esta escala ya está cerrada y sus BAPLIE no cambian…».
   - La lista de la 0.4.1 tenía ese choque: su 0.7 cerraba la M100, y el ensayo volvía a usar la M100 en los mismos equipos. En una escala real es lo correcto, así que no es un defecto.
   - Las copias de «Datos» cambian el viaje de `TDT`: P130 y P130N para 0.8, y E042 para el ensayo. Llevan sus huellas, y el listado sirve para cualquier viaje.

**0.8 es la prueba de punta a punta de T-130 contra Firebase de verdad,** con la laptop de oficina y el Honor de muelle: 11 pasos y una mirada a la consola, en lugar de la de T-127. T-127 queda en 1.17 y 2.15 del ensayo.

**Corrección a la 10.95: el Honor no recibe compilaciones locales.**
- Su app es la de Play (`gt.cmartinez.baystream`), firmada con la clave de la app que guarda Play.
- Una compilación local lleva otra firma con el mismo `applicationId`, y no se instala encima. Ante eso, `flutter run` desinstala sola la de Play («Uninstalling old version...») y se lleva el almacén del Honor.
- La regla de la sección 2 sigue: no se tocan las apps instaladas. Por eso, en la aceptación:
  - el muelle contra el emulador de Firebase va en una tablet del emulador de Android;
  - lo propio del teléfono (la banda con el distintivo, las marcas a 360 dp) se mira en la Web del banco a 360 × 800, como en T-128;
  - el Honor se desconecta del USB mientras dura la aceptación. Se prueba con la 0.4.2 de Play, en 0.8 y en el ensayo, con la vuelta de 4.5 si algo falla.
- Con `adb reverse`, el modo avión de la tablet no corta el camino al emulador, que va por adb. La caída de red se simula quitando el túnel, o con `T130_HOST=10.0.2.2`.

**La aceptación de Codex,** en `baystream-qa-r4`, con HEAD separado en el commit de esta decisión. Lo que entra:
1. la suite y `analyze` en una copia limpia;
2. T-130: sus pruebas, las ocho corridas de las baterías y la prueba de punta a punta de 3.10, con la oficina en Chrome y el muelle en la tablet. Su paso 12 es también el cierre de T-129 (O-128-2) con el motor siguiendo la operación;
3. T-132 con los datos reales del piloto, que Yov dejó en `%TEMP%\t134acc-piloto`, fuera de todo repositorio: la salida del escritor nuevo, contra la copia corregida a mano el 2-nov;
4. T-131 y T-133 en la Web a 360 × 800, en la oficina y en la tablet;
5. las compilaciones de los tres clientes de la candidata;
6. los diez bloques de PowerShell de la lista, con el analizador y sin correrlos;
7. el pellizco y Ctrl + rueda, que Carlos prueba a mano en el `.exe`, en Chrome y en Edge, con el namespace `r4`.

El informe es `docs/t134/aceptacion-codex.md`, como el de la 0.4.1.

**Después:** Yov anota en la lista lo que encuentre Codex. Carlos publica las reglas de T-130 desde la consola (4.0), mezcla (4.1) y publica los clientes (4.2 a 4.4). Al final hace 0.7, 0.8 y el ensayo.

La siguiente decisión es la **10.97**.

### 10.97 · Codex acepta la 0.4.2 con reservas; la lista, al día; falta decidir T-135 (3-nov, 13:15)

**Codex aceptó la candidata con reservas** (`docs/t134/aceptacion-codex.md`), sobre `15ef04b` (10.96):
- **Lo que pasa:**
  - la suite da 2097 de 2097 en una corrida, sin omitidas, y `analyze` cero, en una copia limpia de 809 archivos que siguió idéntica a HEAD;
  - las baterías: 69, 25, 31 y 38 contra las reglas de T-130, y la de T-130 cae en sus 11 contra las de T-127;
  - los tres clientes compilan y dicen 0.4.2 (8). El AAB lleva la firma de depuración: acredita la compilación, pero no es el que va a Play;
  - **T-132 con los datos reales del piloto:** 503 de 503 celdas, 358 de 358 grupos de paso byte a byte, 4 de 4 DGS completos, ningún peso con decimales, ningún LOC+13 con el POT igual al POD y UNT con 4117. Contra la copia corregida de Yov no hay ninguna diferencia en los grupos: la única es la de `TDT`, que Yov cambió a mano. La página pidió 3 decisiones, todas de peligrosas (UN 2902 contra 2903), y guardó una vez;
  - **T-130 y T-129:** los 15 pasos de 3.10 y las dos variantes contra el emulador, con la oficina y el muelle en Chrome. El cierre sale al primer intento, después de revisar el listado. Las cifras y los textos de 0.8 son los de la lista, con M100 en vez de P130;
  - **T-131 y T-133:** el distintivo dorado de la oficina a 1280 y a 1920 y, en la Web a 360, el compacto de cobre en la barra de arriba. En la tablet, las marcas con la densidad del muelle: 56 × 48 y el rótulo a 11;
  - los diez bloques de PowerShell pasan el analizador sintáctico (PSScriptAnalyzer no está instalado), y el bloque de «Datos» da sus cuatro «Listo»;
  - Carlos probó a mano el pellizco y Ctrl + rueda en el `.exe`, en Chrome y en Edge, con el namespace `r4`: pasan.
- **Las reservas** son de validación: no hay ningún P1 ni P2 del producto.
  - **O-134-1:** al preparar la prueba de Windows, el ayudante de Codex abrió la app instalada (0.4.0.0) en vez del `.exe` del banco. Codex la cerró sin tocar nada, pero no puede descartar que al abrirse leyera su almacén o la nube; es lo mismo que abrirla a mano. El bloque de 4.2 respalda el almacén antes de instalar. Codex no vuelve a usar ese ayudante: el `.exe` del banco lo abre Carlos desde el Explorador.
  - **O-134-2:** en la tablet, el banco no sincroniza. Primero le faltaba la app `[DEFAULT]` de Firebase, que Codex puso en una entrada privada; después, Android bloqueó el HTTP sin cifrar hacia el emulador («Cleartext HTTP traffic to 127.0.0.1 not permitted»). No se cambió `android/`, y la app publicada va por HTTPS. Android contra la nube se prueba por primera vez con el Honor, en 0.8. Para después del 7-nov: un banco de Android que llegue al emulador, con una configuración de red solo para depuración.
  - **O-134-3:** el punto 4 del encargo pedía la banda del muelle en la Web, pero la Web nunca tiene la densidad del muelle (`bayStreamEsMuelle` exige `!kIsWeb`). Yov lo corrigió: la banda queda para el Honor.
- **Dos P3:**
  - **O-134-4:** «Archivo "null" cargado correctamente», al confirmar un plano en previo desde «Parámetros» y no con la banda. Viene de la 10.32, y Carlos lo vio en los tres clientes. Codex confirmó la causa en el código: ese camino llama a `_askForGeometry` sin `fileName`.
  - **O-134-5:** con un corte de red simulado, el chip tardó más de medio minuto en pasar a «Sin conexión», y el plan agregado llegó solo, pero después de medio minuto de vuelta la red. No es una garantía de latencia: la lista espera un minuto antes de «Reintentar».

**Yov lo revisó contra la evidencia:**
- la huella del informe es la de `entrega-verificacion.json` (`3df4e2b4…`), con sus 39 capturas;
- la suite registra 2097 aprobadas, `analyze` dice «No issues found!», y los resúmenes seguros de T-132 dicen lo mismo que el informe;
- el informe no trae ningún número de contenedor;
- Yov miró cuatro capturas: el diálogo de T-130 con sus cifras y su viaje, el distintivo de la oficina a 1920, las marcas a 360 y la tablet con «Baja» y «Paso» debajo del código.

**La lista del piloto, al día** (`docs/piloto/LISTA-PILOTO.md`):
- el resultado de la aceptación, arriba;
- en 1.2, que el plano se confirma desde la banda;
- en 1.18, que sin el perfil del buque la operación se busca al confirmar los parámetros;
- las esperas de un minuto en 0.8, 2.13, 2.15 y 2.16, y O-134-2, O-134-4 y O-134-5 en la sección 5;
- **en 4.1, una comprobación nueva:** la mezcla se detiene si `sprint-4` trae código distinto del que aceptó Codex (`15ef04b`).

**El commit del informe de Codex** va desde `qa-r4`, con HEAD separado, como en la 0.4.1 y en las revisiones de T-129. Después, la carpeta del rediseño se pone al día con `git pull --ff-only` antes de su propio commit.

**Decide Carlos: T-135, el «null» (O-134-4).**
- **A:** T-135 antes de publicar. Es una línea y su prueba; Codex revisa el cambio corto, y la comprobación de 4.1 pasa al commit revisado.
- **B:** publicar la 0.4.2 como está, y T-135 después del 7-nov. En la presentación, el plano se confirma con la banda.

**Después:** las reglas de T-130 (4.0), la mezcla (4.1) y los clientes (4.2 a 4.4); al final, 0.7, 0.8 y el ensayo.

La siguiente decisión es la **10.98**.

### 10.98 · T-135 pasa la revisión corta de Codex; la 0.4.2 queda lista para publicar (3-nov, 13:55)

**T-135 corrige O-134-4** (Timonel, Opus 5.5; `fd39951`; `docs/T135-RESULTADOS.md`). Carlos eligió la opción A de la 10.97, corregirlo antes de publicar; Timonel ya había empezado.
- Con un plano en previo, `_askForGeometry` usa `fileName ?? notifier.loadedFileName` para «Archivo: …» y para el aviso final. En la edición no cambia nada, y el diálogo de T-130 queda igual.
- La prueba nueva, `test/t135_aviso_archivo_test.dart`, recorre los tres caminos: la banda, «Parámetros» en el riel de la oficina y «Parámetros» en «Más» del teléfono. Contra `15ef04b`, los dos de «Parámetros» fallan por comportamiento y la banda pasa.
- La suite da 2100 de 2100, sin omitidas, y `analyze` cero.
- **Yov lo revisó contra el disco:** solo cambian `vessel_overview_page.dart` (+5 −2) y la prueba, y los registros de `build/t135/` dicen lo mismo que el informe.

**Codex: PASA** (`docs/t135/revision-codex.md`, sobre `fd39951`):
- los 3 casos en verde; el rojo contra `15ef04b`, 1 verde y 2 rojos, por el texto que falta; la suite, 2100 de 2100 sin omitidas, y `analyze` cero, en una copia limpia de 810 archivos;
- Carlos lo confirmó a mano en Windows, Chrome y Edge, con el banco `r4` recompilado: «Archivo: T100_CARGA.edi» en la pantalla y «Archivo "T100_CARGA.edi" cargado correctamente» al confirmar. Abrió el `.exe` desde el Explorador, no con el ayudante (O-134-1);
- O-134-4 queda cerrado. La versión sigue siendo `0.4.2+8`: T-135 entra antes de publicar.

**La lista del piloto:**
- T-135 entra en «Qué es la 0.4.2»;
- 1.2 y la sección 5 ya no avisan del «null»: si vuelve a salir, es un fallo nuevo;
- **la comprobación de 4.1 apunta a `fd39951`,** el último código que revisó Codex: desde ahí, solo pueden cambiar documentos.

**Ahora publica Carlos,** con la sección 4 de la lista:
1. las reglas de T-130 desde la consola (4.0);
2. la mezcla a `master` y la etiqueta `v0.4.2` (4.1);
3. Windows, Android y la Web (4.2 a 4.4).

Después, 0.7, 0.8 y el ensayo.

La siguiente decisión es la **10.99**.

### 10.99 · Se publica la 0.4.2; T-136, el parche de seguridad de Firestore en Windows, es la candidata 1.0.0; Carlos pide un instalador con asistente (3-nov, 14:25)

**El aviso de Firebase** (correo del 3-nov, «[Act Now] Upgrade your Firebase SDKs for Firestore to apply an urgent security patch», proyecto `baystream-app`). Se filtraron las claves de unas CA intermedias de eMudhra, y con ellas se pueden falsificar certificados HTTPS. La guía de Firebase (`compromised-emudhra-intermediate-ca`, actualizada el 3-nov) da las versiones corregidas y dice que actualizar el sistema operativo o el servidor no arregla las compilaciones ya instaladas. Para BayStream:
- **Windows está afectado.** Firestore va por el SDK de C++, que trae sus propias raíces. Con `firebase_core` 4.13.0 el SDK es el 13.9.0, y así lo dicen los `version.h` de `build\windows\x64\extracted` en `proyecto-baystream`, `baystream-rediseno` y `baystream-qa-r4`. Lo llevan la 0.4.0.0 instalada y la 0.4.2.0 que se publica hoy. El arreglo es `cloud_firestore` 6.10.2 con `firebase_core` 4.15.2, que traen el SDK de C++ 13.13.1 (PR #18869 de FlutterFire, publicadas el 23-oct).
- **Android no:** Firestore y las cuentas van por el SDK nativo de Android, que la guía no da por afectado. **La Web tampoco:** el navegador valida con sus propios certificados.
- **Dart.** La guía pide además Flutter 3.47.8 (Dart 3.13.7) en Android, Windows y Linux, porque `dart:io` valida TLS con su propio BoringSSL. En BayStream, `lib/` usa `dart:io` solo para archivos. Yov revisó los 109 paquetes de `pubspec.lock`: fuera de las herramientas de pruebas, lo único que abre HTTPS desde Dart es la política de contraseñas de `firebase_auth`, que solo baja `validatePassword`, y BayStream no la llama. Subir de la 3.38.9 a la 3.47.8 son nueve versiones menores de Flutter: no entra antes del 7-nov (**O-136-1**, para después).
- **Las reglas y el servidor** no cambian.

**Carlos decidió (14:00):**
1. **La 0.4.2 se publica hoy como se aceptó** (10.98): las reglas de T-130 (4.0), la mezcla (4.1) y los tres clientes (4.2 a 4.4); después, 0.7, 0.8 y el ensayo. Mientras Windows lleve el SDK 13.9.0, en una red que no es de Carlos (un Wi-Fi público o el del puerto) los datos reales van por la Web, en Chrome o Edge, y no por el `.exe`. La sección 5 de la lista lo dice.
2. **T-136 queda autorizada como candidata 1.0.0** (la hace Timonel y la acepta Codex), con el cambio de dependencias. Yov lo comprobó en pub.dev:
   - `cloud_firestore: ^6.10.2` y `firebase_core: ^4.15.2`. Las dos piden Flutter 3.27 o posterior y Dart ^3.6.0, así que basta la Flutter de hoy (3.38.9);
   - la fija de desarrollo `cloud_firestore_platform_interface` pasa de 8.0.6 a **8.0.7**, la única versión posible: `cloud_firestore` 6.10.2 pide ^8.0.7, y la 8.0.8 y la 8.1.0 piden `firebase_core` 5;
   - `firebase_auth` se queda en 6.5.7, porque pide `firebase_core` ^4.13.0;
   - en `pubspec.lock` se esperan siete cambios, todos de FlutterFire: `cloud_firestore`, `firebase_core`, `cloud_firestore_platform_interface`, `cloud_firestore_web` (5.7.3), `firebase_core_platform_interface` (8.1.1), `firebase_core_web` (3.11.0 o 3.12.0) y `_flutterfire_internals` (1.3.77). Si cambia cualquier otro, la tarea se detiene;
   - la versión pasa a `1.0.0+9`, con `msix_version: 1.0.0.0`. Si la vuelta de Android de 4.5 llegara a gastar el 9, queda en `1.0.0+10`;
   - si Codex la acepta a más tardar el jueves 5, se publica la 1.0.0 y la demostración va con ella. Si no, la demostración va con la 0.4.2 y la 1.0.0 llega después (10.74).
3. **Carlos pide mejorar el instalador de Windows:** que sea bonito y diga qué instala y qué hay detrás, con lo que den Dart y Flutter. Hoy el MSIX abre el instalador de aplicaciones de Windows con un solo botón. Es **T-137**. La propuesta y lo que elija Carlos van en la 10.100.

**La trampa del SDK de C++** (la encontró Yov en el `windows/CMakeLists.txt` de `firebase_core`; entre la 4.13.0 y la 4.15.2 solo cambia la versión):
- al compilar Windows, CMake descarga `firebase_cpp_sdk_windows_<versión>.zip` en `build\windows\x64`, pero solo lo extrae si `build\windows\x64\extracted` **no existe**. Si existe, dice «Using cached extracted Firebase SDK» y enlaza lo que haya ahí;
- en las tres carpetas, ahí está el 13.9.0 (8,5 GB). Sin apartarlo, una 1.0.0 con `firebase_core` 4.15.2 seguiría enlazando el SDK afectado.

Por eso:
- T-136 aparta `extracted` antes de su primera compilación de Windows y comprueba en `version.h` que queda el 13.13.1;
- desde T-136, `tool/t93_msix.ps1` lo comprueba antes de empaquetar. Si el SDK extraído no es el que pide el `firebase_core` resuelto, lo aparta antes de compilar o, con `-SinCompilar`, se detiene;
- la aceptación de Codex lo comprueba en su copia, y la lista de la 1.0.0 (4.2), en `proyecto-baystream`;
- cada carpeta necesita unos 9,5 GB nuevos, entre el zip y lo extraído, y la laptop tiene 76 GB libres. Las carpetas apartadas con el 13.9.0 las borra Carlos después de publicar la 1.0.0.

**Lo que sigue:**
1. Carlos publica la 0.4.2 (4.0 a 4.4).
2. Timonel empieza T-136 cuando terminen las compilaciones de la 0.4.2. Hasta entonces, solo lee.
3. Codex acepta T-136.
4. Yov escribe la 10.100, con T-137, y prepara la lista de la 1.0.0.

La siguiente decisión es la **10.100**.

### 10.100 · T-137, el instalador de Windows con asistente: Inno Setup 7.1.1, armado con Dart y dibujado con Flutter (3-nov, 14:35)

**Carlos eligió (14:30) la propuesta de Yov.** Flutter no trae un motor para instaladores: su guía de Windows remite a la MSIX (el paquete `msix`) o a un instalador como Inno Setup o WiX. El motor del asistente es **Inno Setup 7.1.1**, la versión recomendada de jrsoftware.org (28-oct), y todo lo demás es Dart y Flutter. Un instalador hecho todo en Flutter tardaría semanas, porque habría que programar lo que Inno Setup ya hace (copiar, los accesos, el desinstalador, instalar encima, detectar la MSIX), y una app de Flutter no es un solo `.exe`. Para el 7-nov queda fuera.

**T-137 · El instalador de Windows con asistente** (lo hace Codex, lo revisa Timonel y Carlos lo recorre a mano):
- **Qué ve quien instala.** Hoy, el instalador de aplicaciones de Windows, con el logo y «Instalar». Con T-137, un asistente en español: bienvenida → «Qué se instala» → «Lo que hay detrás» → carpeta y accesos → instalar → «Abrir BayStream».
  - Sigue el tema claro u oscuro de Windows, con la paleta de BayStream.
  - No pide administrador, y aparece en Configuración → Aplicaciones con su ícono, su versión y su editor.
  - Instala en cualquier Windows 10 u 11 de 64 bits sin importar el certificado, que la MSIX sí pide en un equipo nuevo.
- **Lo que ponen Dart y Flutter:**
  - las imágenes del asistente las dibuja Flutter, con `BsPaleta` clara y oscura, IBM Plex, el ícono y la ilustración `inicio` (`DESIGN.md` 13), a los tamaños que pide Inno Setup para cada escala: la grande, de 202 × 386 a 534 × 1022, y la pequeña, de 58 × 58 a 159 × 159;
  - un programa de Dart, `tool/t137_instalador.dart`, arma el instalador. Lee la versión del `.exe`, las de `pubspec.lock`, la de Flutter y la del SDK de C++, y comprueba que el SDK enlazado es el que pide `firebase_core` (la trampa de la 10.99). Agrega junto al `.exe` el runtime de Visual C++ que pide la guía de Flutter, comprueba las DLL con `dumpbin` y deja el instalador con su huella y su manifiesto.
- **La app no cambia.** Se empaqueta la misma Release que firma la MSIX, y la MSIX sigue de respaldo. Mientras T-136 no esté, Codex empaqueta la Release de la 0.4.2 que Carlos compila hoy en `proyecto-baystream`, sin cambiarla.
- **La MSIX y el asistente no conviven.** Si la cuenta tiene la MSIX, el asistente se detiene antes de copiar nada y explica cómo quitarla. Los datos no corren riesgo: están fuera del paquete, en `%LOCALAPPDATA%\BayStream` (10.75), y el desinstalador no los toca. *Corregido en la 10.104: eso es cierto en la laptop de Carlos, no en una PC sin BayStream previo (10.37 de `SPRINT-3.md`).*
- **Dónde:** `C:\Proyectos\baystream-t137`, rama `t137-instalador` desde `sprint-4`, como T-132. Solo toca `windows/installer/`, `tool/t137_*`, `docs/T137-RESULTADOS.md` y `build/t137/`. No toca `lib/`, `test/`, `pubspec.*` ni `tool/t93_msix.ps1`, que son de T-136. Corre a la vez que T-136, con un comando de Flutter a la vez en la máquina.
- **Las pruebas.** Windows 11 Home no trae Sandbox, así que:
  - en la cuenta de Carlos solo se instala, en silencio, una variante de prueba (otro AppId, otro nombre y otra carpeta), sin abrir la app y con la huella del almacén real igual antes y después;
  - en la cuenta de Carlos, la variante de producción tiene que detenerse por la MSIX;
  - el recorrido a mano lo hace Carlos en una cuenta local de prueba de Windows, «BayStream Prueba», sin la MSIX y sin datos: en claro y en oscuro, abrir y desinstalar. Ahí la app abre con Firebase de verdad, pero nadie inicia sesión.
- **Antes de empezar,** Carlos instala Inno Setup 7.1.1 (`winget install --id JRSoftware.InnoSetup.7 -e`) y abre la carpeta de T-137. La cuenta de prueba la crea antes del recorrido a mano. El sitio de Inno Setup pide licencia a quien lo usa comercialmente, y un proyecto de graduación no lo es.
- **Los límites, declarados:**
  - sin un certificado comercial, el instalador no va firmado: si se descarga de internet, Windows avisa «Windows protegió su PC». Copiado a la laptop, no;
  - no hay un Windows limpio, sin el runtime de Visual C++, donde probarlo: lo cubre la comprobación de las DLL.

**Con la 1.0.0.** Si Timonel da por buena T-137 a más tardar el jueves 5, sale junto con la MSIX, de la misma Release. Si no, sale después, sin cambiar la versión de la app. El jueves, con el asistente a la vista, Carlos decide qué instalación lleva la laptop en la demostración. Yov recomienda el asistente si pasa: se quita la MSIX (los datos se quedan) y la MSIX 1.0.0 queda para volver.

La siguiente decisión es la **10.101**.

### 10.101 · T-136 crece: la Web sirve el SDK 12.19.0 y firebase_auth pasa a la 6.7.1; Carlos va por la 1.0.0 cuanto antes; T-138, «Volver al inicio» (3-nov, 16:35)

**Dos cosas que la 10.99 no previó.** Timonel se detuvo las dos veces, y Yov lo comprobó en los paquetes de pub.dev.
1. **El SDK de JavaScript que sirve la Web (T-92).** `web/vendor/firebase/12.17.0/` es la versión que pide `firebase_core_web` 3.10.0. La 3.11.0 pide la 12.18.0 y la 3.12.0, la 12.19.0, y `firebase_core` 4.15.2 exige la 3.11.0 o posterior. Con la copia vieja fallan tres pruebas de `test/t92_web_test.dart`. **Carlos autorizó la copia 12.19.0**, con el procedimiento del LEEME de T-92:
   - los tres módulos (`firebase-app.js`, `firebase-auth.js` y `firebase-firestore-pipelines.js`) se bajan de gstatic, y la huella original de cada uno tiene que ser igual a la del archivo del mismo nombre en el paquete de npm `firebase@12.19.0`. Con la 12.17.0, las huellas de npm son las de su `provenance.json`;
   - sale `web/vendor/firebase/12.17.0/`, para servir un solo SDK, y `tool/t129_evidencia.py` queda como evidencia de T-129;
   - la Web ya compiló como 1.0.0 (9): `build/web` solo trae la 12.19.0, y `t92_verify` pasa.
2. **`firebase_auth` 6.5.7 no compila en Android con `firebase_core` 4.15.2.** La 4.14.0 reescribió en Kotlin la parte de Android de `firebase_core` y movió `customAuthDomain`. La 6.5.7 lo sigue buscando donde estaba, aunque su pubspec acepte la 4.15.2. Desde la 6.6.0, `firebase_auth` ya está en Kotlin, y la 7.x pide `firebase_core` 5. **Carlos autorizó `firebase_auth` 6.7.1, fija:** la que FlutterFire publicó el 23-oct con la línea 4.15.x. Con ella cambian `firebase_auth_platform_interface` (9.0.7 o 9.1.0) y `firebase_auth_web` (6.2.7 o 6.3.0).

**Lo que eso significa: la 1.0.0 ya no cambia solo Windows.** Cambia el código nativo de Firebase en los tres clientes:
- en Android, el de `firebase_core` y el de las cuentas, reescritos en Kotlin;
- en Windows, el SDK de C++ 13.13.1 y el plugin de las cuentas;
- en la Web, el SDK 12.19.0.

Por eso:
- la aceptación de Codex prueba el inicio de sesión y la sincronización en Windows y en la Web, contra el emulador;
- el inicio de sesión de Android no se puede probar antes de Play, porque el banco del emulador no llega a Firebase (O-134-2). Su primera prueba es en el Honor, apenas suba el AAB;
- si Android falla ahí, Android vuelve a la 0.4.2 con el `versionCode` siguiente (4.5), y Windows y la Web se quedan en la 1.0.0.

**Carlos decidió (16:29) ir por la 1.0.0 cuanto antes, si puede ser antes del jueves.** Yov recomendaba hacer la demostración con la 0.4.2, que queda como la vuelta de los tres clientes (4.5).

**T-138 · «Volver al inicio»** (Carlos eligió la opción A, 15:53). Hoy se vuelve al inicio con «Más» → «Cerrar el plano», en los tres clientes, y en Android también con Atrás dos veces. No se borra nada, pero el camino está escondido, y el subtítulo «Limpia los datos cargados en este dispositivo» suena a borrar. T-138:
- en la oficina (Windows y Web), la marca de BayStream de arriba del riel es el botón «Volver al inicio», sin agregar nada al riel;
- en «Más», en los tres clientes, la entrada se llama «Volver al inicio», con un subtítulo que diga lo que de verdad hace;
- en el teléfono no hay un botón suelto, para que nadie lo toque sin querer en el muelle;
- con un previo, pregunta lo de siempre: «¿Descartar el plano sin confirmar?».

Lo hace Timonel después de T-136 y lo revisa Codex. Entra en la 1.0.0 si pasa a tiempo.

**El orden:**
1. Timonel termina T-136, Yov la revisa y Carlos hace el commit.
2. Codex acepta T-136 en `qa-r4`, con T-137 en pausa, mientras Timonel hace T-138.
3. Codex revisa T-138 y Timonel revisa T-137.
4. Yov prepara la lista de la 1.0.0, y Carlos publica: las reglas no cambian; la mezcla, con `v1.0.0`; el MSIX 1.0.0.0 y, si pasó, el asistente; el AAB y la Web. Después, una prueba corta con el Honor, con su propio viaje.

La siguiente decisión es la **10.102**.

### 10.102 · Codex acepta T-136 con reservas: la sesión nativa de Windows y de Android se prueba al publicar (3-nov, 17:40)

**Codex aceptó T-136 con reservas** (`docs/t136/aceptacion-codex.md`, sobre `5ab830b`).
- **Lo que pasa:**
  - entre `8ea84bd` y `5ab830b` cambian 20 rutas: `SPRINT-4.md`, el informe de T-136 y sus 18 archivos;
  - en `pubspec.lock` cambian los diez paquetes de FlutterFire de la 10.101, y ninguno más;
  - la suite da 2101 de 2101, sin omitidas, y `analyze lib test`, cero, en una copia limpia de 811 archivos que siguió idéntica a HEAD;
  - **Windows:** en `qa-r4`, `-Apartar` no movió nada mientras `.dart_tool` resolvía la 4.13.0, como debe; después de `flutter pub get`, apartó el 13.9.0. La compilación extrajo y enlazó el 13.13.1, `-Verificar` pasa y el `.exe` dice 1.0.0+9;
  - **Web:** `build/web` solo trae la 12.19.0, y sus módulos coinciden con npm y con lo que se sirve por HTTP. `t92_verify` pasa. En Chrome, contra el emulador, todo pasa: el arranque sin errores ni avisos de versiones, la sesión de oficina y la de muelle, un movimiento, el plan agregado (30 contenedores), el listado (30 filas, revisión 1) y el cierre al primer intento;
  - **Android:** el AAB release dice 1.0.0 (9), con la firma de depuración. El APK del banco arranca en la tablet sin caerse: `firebase_core` y las cuentas, ya en Kotlin, se registran bien.
- **Las reservas:**
  - **Windows:** el banco dibujó el inicio, pero la sesión contra el emulador dio «No se pudo iniciar sesión: el servicio de cuentas respondió con un error que BayStream no reconoce…», sin el código nativo, porque no había consola. La misma cuenta funciona en el emulador por REST. El banco de Windows nunca había iniciado sesión contra el emulador, tampoco con la 0.4.2: T-129 y T-130 lo probaron en Chrome. No se sabe si la falla es del banco o de la 1.0.0;
  - **Android:** O-134-2 otra vez: «Cleartext HTTP traffic to 127.0.0.1 not permitted».
- **La excepción a O-134-1.** Carlos estaba fuera de casa y autorizó a Codex a abrir el banco de Windows, solo en esta aceptación y con condiciones: la ruta exacta por `explorer.exe`, sin otra instancia abierta, la ruta y el proceso padre comprobados (Id 37176) y el cierre por Id. El ayudante no abrió nada más. El almacén real quedó idéntico: 592 archivos y la misma huella, leída fuera del paquete.

**Yov lo revisó contra la evidencia:** el resumen de la suite (2101, sin errores), `analyze`, la comparación del almacén real, el diagnóstico de la tablet y que el informe no trae números de contenedor.

**Al publicar la 1.0.0, la sesión nativa se prueba contra Firebase de verdad:**
- **Android sube primero.** Mientras Play procesa el AAB, se publica Windows. En el Honor se prueban la sesión de muelle, «Unirse» y un movimiento antes de seguir. Si falla, Android vuelve a la 0.4.2 (4.5);
- **Windows:** lo primero después de instalar el MSIX 1.0.0.0 es la sesión de oficina. Si falla, Windows vuelve a la 0.4.2.0 en minutos, con los datos intactos, porque están fuera del paquete (10.75);
- **la Web, ya probada, va al final.** Después, la prueba corta de punta a punta, con su propio viaje.

**Lo que sigue:** Codex vuelve a T-137; Timonel termina T-138 y Codex lo revisa; Yov prepara la publicación de la 1.0.0.

La siguiente decisión es la **10.103**.

### 10.103 · La 0.8 pasa con la 0.4.2; T-138 corrige su subtítulo y T-137 sus textos (3-nov, 20:00)

**La 0.8 pasó con la 0.4.2 contra Firebase de verdad.** Carlos (19:46): «el paso a paso salió como esperábamos, todo bien». Es la prueba de punta a punta de T-130 con la laptop de oficina y el Honor de muelle, en la operación de prueba BUQUE MANUAL · P130 · GTSTC, publicada a las 19:16. Sus capturas muestran:
- el paso 4, con dos descargas ya registradas desde el Honor («Descarga 2 de 30»);
- el paso 5: el diálogo «Agregar el plan de carga a la operación publicada», con los tres textos de la tabla, y el aviso «Plan de carga agregado a la operación publicada de GTSTC: 30 contenedores y 0 reservas. El muelle lo recibe solo.»;
- el paso 9: 30 filas en 2 agencias, 20 de 20 llenos cruzan con el plan, y la fila «TOTAL» bajo «1 fila sin entender», que es lo normal (1.4);
- el paso 10: las filas que no cargaron y el nombre `BayStream_BUQUE MANUAL_P130N_salida.edi`;
- el paso 11: «Operación cerrada.», «Fuentes: llegada · carga (viaje P130N) · listado r1» y «No hay operaciones abiertas.»

Con eso, 1.18 (agregar el plan después de publicar) queda para el piloto.

**Un texto para después del 7-nov:** con la operación cerrada, «Nube y cuenta» pone «Operación de la escala abierta» encima de «Publicada y cerrada». «Abierta» es la escala del plano en pantalla, pero se lee como si fuera la operación. No entra en la 1.0.0.

**T-138: Codex dijo NO PASA, y Timonel lo corrigió.**
- **Lo que no pasó** (`docs/t138/revision-codex.md`, `b153048`): el subtítulo «Lo pendiente sube al reabrirlo». Con el muelle en el inicio, el movimiento subió antes de reabrir el plano: la sincronización no se pausa. Timonel lo había leído en el código, no lo había medido.
- **Lo que pasó:** la marca, el hover, Tab y Enter, «Recientes», el previo y los subtítulos a 360, en Chrome.
- **La corrección:** con un plano confirmado o publicado, el subtítulo es «Sigue en Recientes; no se borra nada.» La prueba comprueba ese texto y el informe corrige su paso 0. Prueba 6 de 6, suite 2107 de 2107 y `analyze` cero.
- **Yov comparó** el árbol de `baystream-rediseno` con el de `qa-r4` sin contar los finales de línea: solo cambian esos tres archivos. Lo que llega de otros equipos con el plano cerrado no se midió, y ningún texto lo promete.
- Codex vuelve a mirar solo la corrección.
- `DESIGN.md` ya dice «Volver al inicio»: en la sección 8, la entrada de «Más», la pregunta del previo y un párrafo sobre T-138; en 13.7, la marca del riel de la oficina.

**T-137: Codex corrigió los textos del asistente** (`docs/T137-RESULTADOS.md`, «Revisión de textos previa al recorrido»).
- El arte dice «OFICINA Y MUELLE» y «Windows, Android y Web». «Tu carga, a la vista.» se queda. «Puente de mando» es el nombre interno de la dirección de diseño, y la app no lo muestra.
- La bienvenida: «BayStream lee el BAPLIE y muestra el plano de estiba, para la oficina y el muelle.»
- El recorrido normal habla de tú, con `[Messages]` del `.iss`; `Spanish.isl` no cambia.
- El arte y los dos instaladores se regeneraron. La aceptación automática nueva pasó, con el almacén real idéntico (592 archivos). El primer intento se detuvo porque BayStream 0.4.2 estaba abierta, como debía.
- Yov miró tres de las siete capturas nuevas: la bienvenida, «Lo que hay detrás» y la carpeta.
- **Falta:** el recorrido de Carlos en la cuenta «BayStream Prueba», en claro y en oscuro, y la revisión de Timonel, que empieza a la vez que la de Codex.

**La 1.0.0 no espera al asistente.** T-137 no toca la aplicación: son `tool/`, `windows/installer/` y su informe. Si pasa antes de publicar, entra a `sprint-4` y va en la mezcla. Si pasa después, entra como herramienta y empaqueta la misma 1.0.0. Mientras tanto, la laptop sigue con el MSIX.

**El orden:**
1. Codex revisa la corrección de T-138, y Timonel revisa T-137.
2. Carlos recorre el asistente en «BayStream Prueba».
3. Si T-137 pasa, Carlos hace su commit y T-137 entra a `sprint-4`.
4. Carlos publica la 1.0.0 (10.102), esta noche o mañana temprano.

La siguiente decisión es la **10.104**.

### 10.104 · T-138 pasa; T-137 no pasa por el aviso de la MSIX, Timonel lo corrige y se corrige la 10.100; la 1.0.0 se publica esta noche (3-nov, 20:55)

**T-138 pasa en la segunda revisión de Codex** (`docs/t138/revision-codex.md`, «Segunda revisión», sobre `32eac61` y `8e364a4`). El subtítulo dice «Sigue en Recientes; no se borra nada.», el previo no cambia y la prueba exige los dos textos. Prueba 6 de 6, suite 2107 de 2107 sin omitidas y `analyze` cero, en una copia limpia de 812 archivos idéntica a la punta. Sin Chrome ni clientes: el subtítulo nuevo es más corto que el que Codex miró a 360. Yov revisó la evidencia. **El código de la app de la 1.0.0 es el de `32eac61`.**

**T-137 no pasó la revisión de Timonel, por un solo hallazgo** (`docs/t137/revision-timonel.md`, H1, P1). Cuando el asistente se detiene por la MSIX, el aviso decía «Tus datos se quedan: están fuera del paquete», y mandaba desinstalarla.
- Es cierto en la laptop de Carlos, donde la carpeta existía antes de la MSIX. Timonel lo comprobó: el paquete no tiene `BayStream`.
- Es falso en una PC sin BayStream previo, como la de la oficina o la del piloto: ahí el almacén vive dentro del paquete y se borra al desinstalar (`SPRINT-3.md` 10.37).

**La frase venía de la 10.100, y el error es de Yov:** «Los datos no corren riesgo: están fuera del paquete». La 10.75 lo midió en la laptop, y Yov lo dio por general. **Queda corregida:** dónde guarda los datos la MSIX depende de si la carpeta existía antes, como dice la 10.37, y desinstalarla no los borra solo en un equipo como la laptop. Lo que la 10.100 dice de la laptop para el jueves sigue en pie.

**Codex se quedó sin tokens: Timonel corrigió H1, con la autorización de Carlos, y Yov revisó la corrección.** Carlos y Yov eligieron el texto. El aviso nuevo tiene cuatro párrafos:
- BayStream ya está instalado como paquete MSIX en esta cuenta, y el asistente no lo reemplaza;
- para saber dónde están los datos, se busca una carpeta `BayStream` en `%LOCALAPPDATA%\Packages`, dentro de la carpeta que empieza por `gt.cmartinez.baystream`, en `LocalCache` y en `Local`. Si está, los datos viven dentro del paquete y se borran con él: si se necesitan, se sigue con la MSIX. Si no está, viven en `%LOCALAPPDATA%\BayStream` y se quedan. Timonel mostró que mirar solo la carpeta de afuera falla en dos casos: si la MSIX corrió antes de que esa carpeta existiera, y en Windows 10 anterior a 1903;
- para cambiar al asistente, se abre cada operación publicada hasta que diga «Al día», porque con el plano cerrado nada lo dice, y después se desinstala la MSIX;
- el asistente no desinstala la MSIX ni copia archivos.

Con la misma regeneración, la confirmación de desinstalar pasa a «¿Seguro que quieres desinstalar %1? Tus datos en %LOCALAPPDATA%\BayStream se conservan.» (O-137-4).

**Lo que Yov revisó:**
- el `.iss` cambia solo en esos dos lugares;
- los dos instaladores llevan la misma carga de 32 archivos, con las mismas huellas, los mismos metadatos y los mismos AppId. Producción es `0e4b8b07…` y prueba, `a8952666…`;
- la aceptación automática pasó (`build/t137/aceptacion-04/`). La variante de prueba se instaló, se instaló encima y se desinstaló; producción se detuvo por la MSIX, con los cuatro párrafos en el registro; el almacén real quedó idéntico (592 archivos);
- Carlos abrió el asistente de producción en su cuenta: se detuvo con el aviso nuevo, completo y legible, sin instalar nada.

**Lo demás de la revisión de Timonel pasa:** los datos, la cuenta sin administrador, las dos variantes separadas, el bloqueo que se detiene si PowerShell falla, las versiones leídas de la compilación y el arte. Con una Release 1.0.0, el asistente dice 1.0.0.9, 6.10.2, 4.15.2 y 13.13.1. El armado de Timonel dio el mismo instalador que el de Codex.

**Las observaciones quedan para después del 7-nov**, salvo lo que se indica:
- **O-137-1:** el armado solo funciona desde `C:\Proyectos\baystream-t137`, porque la huella de las fuentes de texto del arte depende del fin de línea. Por eso **T-137 se queda en su rama** hasta arreglarlo, y la mezcla de la 1.0.0 lleva solo la app. El asistente de la 1.0.0 se arma desde esa carpeta, con los pasos de la revisión de Timonel;
- **O-137-2:** la trampa del SDK se comprueba en `extracted` y no en el `.exe`. Mientras tanto, al publicar se busca la cadena `Firebase C++` dentro del `.exe`; la publicación de la 1.0.0 ya lo hace;
- **O-137-3:** las DLL de Visual C++ salen de System32. Hoy son idénticas byte por byte a las de `VC\Redist`;
- **O-137-5:** en oscuro, los cuadros de texto no llevan el color de BayStream; lo decide Carlos en su recorrido;
- **O-137-6:** 36 MB de restos de compilación en la carga;
- **O-137-7:** el asistente dice 1.0.0.9, PowerShell corre sin límite de tiempo, y la Release de `proyecto-baystream` trae dos archivos viejos.

**Falta para aceptar T-137:** el recorrido de Carlos en «BayStream Prueba», en claro y en oscuro, con las cuatro comprobaciones que agregó Timonel. Después, el commit de T-137 y el de su revisión.

**Carlos decidió publicar la 1.0.0 esta noche** (20:40): «lleguemos hoy hasta donde podamos». Lo que no se termine queda para mañana temprano.

La siguiente decisión es la **10.105**.

### 10.105 · La 1.0.0, publicada en los tres clientes, con la sesión nativa probada y la prueba corta del viaje S100 (3-nov, 21:35)

**Carlos publicó la 1.0.0 esta noche**, en el orden de la 10.102:
- **La mezcla:** `master` en `eddc388`, «Sprint 4: la 1.0.0, mezcla de sprint-4 a master», con la etiqueta `v1.0.0`. La guardia comprobó que el código de la app es el que Codex revisó en `32eac61`. T-137 no entró (10.104).
- **Android, primero:** el AAB 1.0.0 (9), de 51.5 MB, firmado con la clave de subida, en la prueba interna de Play. Resolvió los paquetes de T-136: cloud_firestore 6.10.2, firebase_core 4.15.2, firebase_auth 6.7.1 y cloud_firestore_platform_interface 8.0.7. El Honor se actualizó a la 1.0.0 desde Play.
- **Windows:** el MSIX 1.0.0.0, instalado encima de la 0.4.2.0 (`BA01DED75EB1E0DA80B1B30D9CE9B8649167683994B583683398A889246E764B`, con la firma válida de la huella `60BEF8F4…`).
  - `tool/t93_msix.ps1` apartó el SDK 13.9.0 a `extracted-13.9.0`, la compilación extrajo el 13.13.1 y `-Verificar` pasó.
  - Antes de instalar, el bloque comprobó dentro del `.exe` `1.0.0+9` y `Firebase C++ 13.13.1` (O-137-2).
  - La copia del almacén está en `C:\Proyectos\respaldo-almacen-20261103-2103` (592 archivos).
  - El enlazador dio un aviso, LNK4078, por las secciones `.voltbl` de las bibliotecas precompiladas del SDK. El `.exe` funciona.
- **La sesión nativa, contra Firebase de verdad:** en Windows, «Cuenta autorizada», y después cerrar sesión y volver a entrar con la cuenta de oficina; en el Honor, la 1.0.0 con la sesión de muelle autorizada. Es lo que la aceptación de T-136 no pudo acreditar (10.102).
- **La Web:** la 1.0.0 (9), con `version.json` comprobado antes de publicar, solo el SDK web 12.19.0 y `t92_verify` aprobado. Se publicó a las 21:09, solo Hosting.

**La prueba corta pasó completa** (Carlos, 21:35). Usó la operación de prueba BUQUE MANUAL · S100 · GTSTC y las copias `S100_LLEGADA.edi` y `S100N_CARGA.edi`, que Yov sacó de las P130 cambiando el viaje en `TDT`, con sus huellas comprobadas. Pasaron todos los pasos:
- publicar la llegada;
- unirse y descargar desde el Honor;
- agregar el plan S100N y cargar desde el Honor;
- importar el listado;
- «Volver al inicio» desde la marca del riel y reabrir el plano desde «Recientes»;
- cerrar la operación al primer intento, y comprobar en la Web que ya no está abierta.

**Al abrir `S100_LLEGADA.edi`, el plano abrió confirmado sin pedir nada.** Es la regla de publicación directa (`DESIGN.md` 7.2): el perfil de BUQUE MANUAL estaba guardado y GTSTC era su última escala confirmada. El paso 1 de la prueba corta suponía un previo, y el de la 0.8 también. **Queda un texto para después del 7-nov:** con el plano confirmado, la cabecera dice «Publicado» antes de que se publique la operación en la nube.

**Para volver atrás, cliente por cliente:**
- Windows: el MSIX 0.4.2.0 (`D57F8E50…`), desinstalando antes la 1.0.0.0;
- Android: `v0.4.2` con el `versionCode` 10;
- la Web: `v0.4.2`, con 0.4.2 (8).

**Lo que sigue:**
- **T-137:** el asistente de la 1.0.0 se arma desde `C:\Proyectos\baystream-t137` (10.104), y el recorrido de Carlos en «BayStream Prueba» se hace con ese instalador. Después, sus commits. El jueves, Carlos decide qué instalación lleva la laptop en la demostración.
- **Después de la demostración:**
  - borrar los SDK 13.9.0 apartados y su `.zip` en las tres carpetas, y las carpetas de prueba de `%TEMP%`;
  - poner al día con la 1.0.0 la lista del piloto, que en 2.14 todavía dice «Cerrar el plano»;
  - las observaciones O-136-1, O-134-2 y O-137-1 a O-137-7.

La siguiente decisión es la **10.106**.

### 10.106 · T-137 aceptada, con el recorrido de Carlos en el asistente de la 1.0.0 (3-nov, 22:25)

**El asistente de la 1.0.0 se armó desde `C:\Proyectos\baystream-t137`**, contra la Release que firmó el MSIX (10.105), con los pasos de la revisión de Timonel:
- `BayStream_Setup_1.0.0.9.exe`, `ef8f2bbb5bcf0fdf935b8fb2fed819204961ce295a793a777aefa1cf59d0aadb`, con el AppId de producción, 32 archivos en la carga y «Origen verificado sin cambios»;
- el manifiesto dice 1.0.0.9, cloud_firestore 6.10.2, firebase_core 4.15.2, el SDK de C++ 13.13.1 pedido y extraído, Flutter 3.38.9, Dart 3.10.8 y Riverpod 3.1.0;
- está en `C:\Users\Public\BayStream-T137\1.0.0.9`.

Es el primer armado de producción contra `proyecto-baystream`, y salió a la primera.

**Carlos lo recorrió en la cuenta estándar «BayStream Prueba», en claro y en oscuro.** Las 30 capturas están en `build/t137/capturas/carlos/`, fuera de Git, y Yov las revisó todas:
- las seis páginas, con «OFICINA Y MUELLE», la bienvenida nueva, el trato de tú y las versiones de la 1.0.0 en «Lo que hay detrás»;
- sin MSIX en la cuenta, el asistente siguió: es la primera vez que corre ese camino;
- la carpeta del almacén, `…\AppData\Local\BayStream`, se rechaza con «Elige otra carpeta: la instalación debe quedar separada de %LOCALAPPDATA%\BayStream, donde viven tus datos.». También se rechaza después de que Windows pregunte si instalar en una carpeta que ya existe y se conteste que sí;
- la instalación es por usuario, en `…\AppData\Local\Programs\BayStream`, con el acceso en Inicio y el del escritorio;
- BayStream abrió desde el final del asistente, desde Inicio y desde el escritorio, con el almacén vacío de esa cuenta y sin iniciar sesión;
- en Aplicaciones dice «BayStream · 1.0.0.9 · Carlos Martínez · 94.5 MB»;
- la confirmación nueva de desinstalar se lee completa, y al final dice «Tus datos permanecen en %LOCALAPPDATA%\BayStream. El desinstalador no los borra.»;
- en oscuro, el cuadro gris de O-137-5 no le molesta a Carlos.

**Lo que mostró desinstalar con BayStream abierta (O-137-8, para después del 7-nov).** El desinstalador no detecta la app ni la cierra. Termina con «La desinstalación de BayStream terminó, aunque Windows no pudo quitar algunos archivos de la aplicación», y esos archivos se quedan en la carpeta de la aplicación: al reinstalar, Windows preguntó si instalar en una carpeta que ya existe. El aviso es veraz y los datos no se tocan. El arreglo es que el desinstalador pida cerrar BayStream antes de seguir; mientras tanto, se cierra BayStream antes de desinstalar.

**T-137 queda aceptada:** la entrega de Codex, la revisión de Timonel con la corrección de H1 (10.104), el recorrido de Carlos y la revisión de Yov. Sigue en su rama, `t137-instalador`, hasta que se arregle O-137-1 (10.104); después entra a `sprint-4` y a `master`.

**Lo que sigue:**
- el jueves, Carlos decide qué instalación lleva la laptop en la demostración: el MSIX 1.0.0.0 o el asistente 1.0.0.9. Si elige el asistente, antes quita la MSIX, porque en la laptop los datos se quedan (10.104), y lo primero después de instalar es la sesión de oficina;
- después de la demostración, las observaciones de la 10.104 y O-137-8.

### 10.107 · Los dos documentos del 7-nov, la sesión con usuarios de COMAR y T-139, el manual de la 1.0.0 (4-nov, 13:00)

**El tutor pide dos documentos impresos para la terna del sábado 7-nov** (Ing. Escobar, 2-nov):
- el 1, de investigación, en blanco y negro: el PG I corregido y lo de PG II, con el instrumento, la recolección y la tabulación, la prueba de hipótesis, las conclusiones y las recomendaciones;
- el 2, técnico, en color: la ERS, el Product Backlog y los Sprint Backlog, y el manual de usuario.

Los escribe Yov el jueves. El plan y las fuentes están en el documento del proyecto `BayStream_Documentos_finales_7nov.md`.

**La sesión con usuarios del 4-nov no se usa como evidencia de H2 y H6.** *Corregido el 4-nov a las 13:10: sus registros no son mediciones válidas, y se retiraron los resultados que se habían anotado aquí. Cómo se miden H2 y H6 se decide en la 10.108.*

**T-139 · El manual de usuario de la 1.0.0.** El de T-100 (`docs/MANUAL-USUARIO.md` y sus 103 capturas en `docs/manual/`) es de `sprint3-cierre-2`, de antes del rediseño. Para el documento 2 hace falta una edición de la 1.0.0, más corta y para imprimir en color. La hace Timonel, con estas reglas:
- usa los datos sintéticos de T-100 (BUQUE MANUAL, M100) y nada del corpus;
- la nube va contra el emulador de Firebase, como en T-130 y T-129, y nunca contra producción ni con `baystream-privado`;
- el teléfono, en el emulador de Android y no en el Honor;
- no toca `lib/`, `test/` ni `pubspec.*`: lo que encuentre queda como observación;
- las capturas de la instalación en Android y en la Web las toma Carlos en sus equipos. Las del asistente de Windows ya están en `build/t137/capturas/carlos/` (10.106).

La entrega, el miércoles en la noche:
- `docs/MANUAL-USUARIO-1.0.0.md`;
- las capturas, en `docs/manual-1.0.0/`;
- `docs/T139-RESULTADOS.md`.

Versionar esas rutas de `docs/` requiere la autorización de Carlos (`AGENTS.md`), por nombre exacto; va en el prompt de T-139.

### 10.108 · El título de los documentos; H2 y H6 van como escenario de referencia; T-140 mide H1 (4-nov, 13:30)

**El título** de los dos documentos es «Ecosistema multiplataforma para la planificación de estiba de buques portacontenedores en tiempo real». Sale «optimización», porque BayStream no planifica la estiba de forma automática (10.80 de `SPRINT-3.md`).

**H2 y H6 no se miden con usuarios antes del 7-nov** (Carlos). En el documento 1 van como un escenario de referencia, con una nota al inicio de la sección:
- dice que esos valores no proceden de la aplicación con participantes;
- dice que la medición con usuarios queda para la prueba de campo, sujeta al despliegue en muelle;
- en la prueba de hipótesis, los dos quedan pendientes de contraste.

El instrumento de la sesión va en blanco en los anexos.

**T-140 · El volcado del lector para H1** (Timonel, ≈ 0.3 h). Corre el lector de la 1.0.0 sobre los 10 archivos del corpus y guarda en `build/t140/` el CSV que exporta la app, uno por archivo. Yov compara cada contenedor, campo por campo, con una lectura independiente del `.edi` y da la precisión con su intervalo de Wilson, contra el umbral del 99.5 %. Del corpus no entra nada al repositorio: solo el script `tool/t140_volcado_test.dart`.

**H3, H4 y H5 van con sus datos reales:**
- H3, con el piloto 3 (10.85);
- H4, con el conteo de `m2-baseline` y el de T-99;
- H5, con las series del 14-ago y del 25-ago (10.10 de `SPRINT-1.md`).

### 10.109 · T-140 entregada: H1 medido con todo el corpus, 99.85 % (4-nov, 14:00)

**El volcado** (Timonel, `tool/t140_volcado_test.dart`, 1 de 1 en verde). Leyó los 10 archivos con el lector de la 1.0.0 y dejó en `build/t140/` un CSV por archivo y `resumen.json`:
- los contenedores son 977, 806, 369, 369, 979, 736, 717, 398, 405 y 405;
- A08 y A08v traen 55 celdas reservadas;
- A06 se leyó como la 1.5, con las reglas de la 2.x;
- las huellas de los `.edi` coinciden con las de la carpeta del corpus.

**El cotejo** (Yov). Cada contenedor se comparó campo por campo con una lectura independiente de su `.edi`, que no usa nada del código de BayStream. El script está en el proyecto, en `claude/herramientas/h1_cotejo.py`.

| Medida | Correctos | Precisión | IC 95 % (Wilson) |
|---|---|---|---|
| Los 9 campos del instrumento: matrícula, tipo ISO, estado, posición, peso, operador, peligrosa, refrigerado y sobredimensionado | 6152 de 6161 | **99.85 %** | 99.72 % a 99.92 % |
| Lo mismo, sin las dos variantes (8 operaciones) | 5381 de 5387 | 99.89 % | 99.76 % a 99.95 % |
| Los 9 campos más los puertos de carga y descarga (OE «a») | 5435 de 6161 | 88.22 % | 87.39 % a 89.00 % |

**H1 cumple el umbral del 99.5 %,** y también lo cumple el límite inferior del intervalo. Lo que falla está identificado:
- **Las peligrosas con dos DGS.** Hay 5 contenedores con dos mercancías peligrosas (A02, A03 y A07; 9 casos con las variantes). El lector guarda solo la última: marca la peligrosa bien, pero pierde la otra clase y su número ONU. Con «una de las declaradas», los 9 campos dan 100 %.
- **La 1.5 pierde los puertos.** En A06, los 717 contenedores salen sin puerto de carga ni de descarga: la 1.5 los declara en LOC+6 y LOC+12, y el lector los busca en LOC+9 y LOC+11. Sin A06, la medida con puertos da 99.83 %.
- **El destino final (LOC+83) no se extrae en ningún archivo.** La columna «Destino final» del CSV sale vacía. No es parte de H1.
- **Las matrículas con espacio de A06** (`BYSU 9672095`) se conservan tal cual vienen; el cotejo las compara sin el espacio.

Las cuatro van como observaciones para después del 7-nov. En el documento 1 van como limitaciones de H1.

La siguiente decisión es la **10.110**.

### 10.110 · T-139 aceptada; H2 y H6 quedan como en la 10.108 (4-nov, 16:30)

**T-139, aceptada** (Yov, 14:10; commit `36bdeda`). Son el manual de la 1.0.0 (`docs/MANUAL-USUARIO-1.0.0.md`), sus 43 capturas en `docs/manual-1.0.0/` y `docs/T139-RESULTADOS.md`. Antes del commit, Timonel hizo los cuatro retoques que pidió Yov:
- las figuras 1 a 3 se recortaron a la ventana del asistente, que traía detrás el Explorador;
- 3.3 distingue el «Publicado» del plano, confirmado en ese equipo, de la operación «Publicada» en la nube;
- 7.11 dice lo que ve el muelle después del cierre;
- el informe atribuye al prompt de T-139 la opción de recorrer el teléfono en la Web a 360 dp.

Faltan las figuras 5 y 6, la instalación en Android y en la Web. Las toma Carlos, con los nombres de archivo que ya fija el manual.

**Las observaciones de T-139:**
- O-139-1, el muelle que sigue en «Publicada» y «Al día» después del cierre: el manual ya lo explica, y el arreglo va después del 7-nov;
- O-139-2, O-139-3, O-139-6 y O-139-7: después del 7-nov, porque la 1.0.0 no cambia antes de la presentación;
- O-139-4 y O-139-5: no son defectos.

**H2 y H6 quedan como en la 10.108** (Carlos, 16:18). La sesión de la tarde, de 14:30 a 16:09, tampoco se usa como evidencia: sus registros no son mediciones válidas. Los dos van como escenario de referencia, con la nota neutra, y quedan pendientes de contraste con usuarios en la prueba de campo.

La siguiente decisión es la **10.111**.

### 10.111 · Los dos documentos del 7-nov, completos; T-141, las pruebas finales de seguridad de la 1.0.0 (4-nov, 20:15)

**Los dos documentos del 7-nov quedaron escritos a las 17:50** y el Documento 2 incorporó a las 19:05 el capítulo III, «Diseño del Sistema», con diez diagramas UML levantados del código de la 1.0.0 (casos de uso, clases del dominio, componentes, despliegue, secuencia de una escala, estados y actividad). Están en `docs/entrega-7nov/` (commit `63b5ac8`: el Documento 1, de investigación, 120 páginas, y el Documento 2, técnico, 184 páginas); las fuentes y los diagramas quedan en `docs/entrega-7nov/fuentes/`, fuera del repositorio. Los dos pasan `verificar_formato.py` con 0 fallas y 0 avisos. Antes de imprimir: la revisión independiente en Claude Code (Opus 5.5), las correcciones que salgan y los índices en Word.

**T-141, las pruebas finales de seguridad de la 1.0.0** (GLM, 4-nov, de 19:26 a 19:52; `docs/T141-SEGURIDAD-RESULTADOS.md` y los scripts `tool/t141_*`). Repite el método de T-113 sobre lo publicado (`eddc388`, `v1.0.0`):
- las reglas publicadas son idénticas a `docs/T130-firestore.rules.propuesta` (`8B903949…`; la copia fresca de la consola del 4-nov, 20:03, es igual byte a byte a la del 3-nov). Contra ese texto, en el emulador: 69 de 69 (T-80), 25 de 25 (T-113), 31 de 31 (T-127), 38 de 38 (T-130) y 18 de 18 casos de abuso nuevos sobre lo que T-130 abrió (`tool/t141_reglas_abuso.mjs`);
- 117 paquetes sin avisos vigentes en OSV y GitHub Advisory; SDK web 12.19.0 con la huella de `provenance.json`, BoM 34.19.0, C++ 13.13.1, Inno Setup 7.1.1;
- 520 confirmaciones y 3 557 objetos de la historia sin ningún secreto nuevo; T113-06 cerrado (`output/` ignorado);
- el APK de la 1.0.0 coincide con las declaraciones de Play (T-88); el MSIX verifica su firma; el instalador se instala por usuario sin administrador y va sin firma de código; la Web en vivo responde con TLS 1.3 y HSTS, sin las demás cabeceras (T113-04, confirmado en vivo);
- fuzzing del lector BAPLIE: 180 mutantes, 0 fallas, 112 rechazados con mensaje con causa y acción (`tool/t141_fuzz_baplie.dart`).

Ocho hallazgos, ninguno crítico ni alto. **Decisiones de Carlos:** T141-01, las cabeceras de seguridad del Hosting, con el parche escrito para `firebase.json`, va después del 7-nov; T141-06, la protección de enumeración de correos de Authentication, estaba activa en la consola (resuelto); T141-07 y T113-07, los contenedores del corpus anonimizado en documentos versionados, quedan aceptados con el argumento de la anonimización. Nada obliga a tocar la 1.0.0 antes de la presentación. Las pruebas se citan en el Documento 2, IV.F. T-141: 0.4 h.

### 10.112 · La revisión independiente, aplicada a los dos documentos con seis decisiones de Carlos (4-nov, noche)

**La revisión de Opus 5.5** (`docs/entrega-7nov/REVISION-INDEPENDIENTE.md`, 105 hallazgos: 53 del Doc 1 y 52 del Doc 2) se aplicó entera sobre las fuentes de los dos documentos, que se reconstruyeron, verificaron (`verificar_formato.py`: 0 fallas y 0 avisos en ambos) y renderizaron. Quedan en `docs/entrega-7nov/` con sus fuentes en `fuentes/`.

**Las seis decisiones de Carlos (20:33):**
1. **«Código abierto» sale** del objetivo general, la pregunta general, la introducción y la brecha. El repositorio es privado durante la evaluación y la publicación con licencia abierta queda prevista para después de la graduación; se declara como cambio frente a PG I (alcance 9 y tabla de cambios).
2. **Las cifras de agosto se declaran:** los entregables del 14 y 23-ago reportaron 12 participantes (−74.6 %, −83.3 %, SUS 86.25) y 98.9 % de precisión; eran un ejercicio de simulación para ensayar los instrumentos (la hoja los rotula sintéticos) y se retiran. Va en IV.F, en la limitación 3 y en la conclusión 7.
3. **Las tablas del escenario de referencia se quedan,** con su origen declarado (las preparó Codex el 3-nov con valores inventados, para ensayar el formato y el cálculo) y sin ninguna comparación con el umbral.
4. **Los buques van con alias** en el Doc 1: buque A (pilotos 1 y 3) y buque B (piloto 2), sin nombres ni números de viaje.
5. **Se conservan H1 a H6,** con la frase de correspondencia con los seis indicadores de la presentación (revisión del tutor del 17-oct).
6. **El umbral de H1 sigue en 99.5 %,** citando la indicación del catedrático del 2-nov.

**Lo demás que cambió en el Doc 1:** H1 con la causa real de las nueve discrepancias (el volcado exporta solo la última DGS; el lector conserva las dos), seis contenedores y no cinco, A07 en 99.497 %, cuatro limitaciones (más el espacio interno de las matrículas de A06) y la precisión por matrícula distinta (4 386; 99.86 %, IC 99.70–99.94); H3 con el denominador real (papel 102 celdas, 1 error de anotación; app 113 capturas del Honor, 0; 70 en ambos), los cinco defectos del escritor y el rodeo 26043X, las tres discrepancias de datos (no «errores de posición»), los cancelados 49 y 50 y los tres sin celda; H4 con los dos instrumentos declarados (`cloc` con plantillas; T-99 sin ellas) y la fila de la 3.0 en la misma base (65.9 %); H5 con la regla de decisión (mediana y P95 ≤ 3 s), C3 en diez ciclos, los crudos del 25-ago no tabulados y las condiciones de la medición; la nula general no se rechaza; H4 y H5 «cumplen el umbral» sin prueba inferencial; H2 cuasiexperimental; tabla de cambios frente al anteproyecto (Tabla 4); apartado nuevo IV.J, Limitaciones del Estudio (9); conclusión general y respuesta a las seis preguntas específicas; recomendaciones con criterio verificable; Gemini, GLM y Nube declarados en IV.H; versiones por indicador y la renumeración 0.x; línea base de H4 antes del 14-ago; Backlog del 23-ago; seis publicaciones; «prueba con usuarios en muelle» para lo pendiente; Bilican et al. y Van Twiller et al. con sus autores de Crossref; SMDG como Ship-planning Message Design Group y las guías 2.2.1 y 3.1.1 (verificado en smdg.org: la revisión decía 3.2 sobre D.21A y no se confirmó); sobreestiba frente a re-estiba; color por tabla fija de 15 puertos; orden de movimientos por hora del dispositivo, dispositivo y secuencia; exportaciones del plan frente al BAPLIE de salida; lo que revisa la carga antes de confirmar; Anexo E alineado con la ERS v2 (RF-001, 002, 009, 016, 021 y 033 redefinidos; RF-021 y 022 en OE2; RF-036 a 041 agregados); «Google LLC» y «Supabase, Inc.»; título real en las propiedades del archivo.

**En el Doc 2** (aplicado antes, 10.111 y esta misma noche): el recuento de requisitos (32 hechos, 12 redefinidos, 2 parciales, 1 no; 17 de 18 MUST), T-72 restaurado con las horas del tablero, T-141 en el Sprint 4, la fila de asistentes de apoyo, el MSIX con la confianza del certificado, la salida solo con plan, y el diagrama de despliegue (se había cortado por el lienzo: corregido).

**Pendiente de Carlos:** generar el índice en Word en los dos archivos finales antes de imprimir, y confirmar la fecha de la indicación del catedrático (2-nov) en II.D y en la Tabla 4 del Doc 1.

### 10.113 · El material impreso para la terna y las dos cuentas de demostración (5-nov, tarde)

**Lo que Carlos lleva impreso el 7-nov, además de los dos documentos** (todo en `docs/entrega-7nov/terna/` y `docs/entrega-7nov/`, hecho el 4 y el 5-nov):
- **la hoja de ruta para la terna** (una página, a color): la pregunta, los seis indicadores con umbral, resultado, dictamen y página, lo que cambió frente al anteproyecto y dónde está cada cosa; y **la ficha de preguntas probables** (dos páginas, de uso personal), con diez preguntas y sus respuestas. Las páginas citadas son las del índice que Word generó en los archivos finales, no las del render de LibreOffice: difieren en una página en cada documento (Doc 1: +1 desde la introducción; Doc 2: −1 en el manual);
- **las páginas a color** para imprimir aparte: `BayStream_Paginas_a_color.pdf` (64 páginas: las dos carátulas y las páginas 124 a 185 del Doc 2, apartados B a J del manual, cortadas del PDF que Word exportó) y el mismo contenido como Word (`BayStream_Paginas_a_color.docx`, construido desde el paquete del Doc 2, con la numeración 124–185 y la jerarquía del manual, no convertido desde el PDF);
- **la presentación**, borrador 7 (`C:\Proyectos\baystream-presentacion\`): la apertura dura 15 s con el sonido vuelto a sintetizar para esa duración (`apertura15_sonido.mp4`), las cifras siguen a los documentos finales (2 107 pruebas, 99.85 %, 123/145, 0.26–0.79 s, sin «código abierto», H2 y H6 pendientes) y la última lámina lleva seis de los diez diagramas UML rehechos;
- **el trifoliar** (carta apaisada, seis caras, con las marcas de doblez en 9.31 cm): producto y no ruta, con dibujos, un código QR a `baystream-app.web.app` y los tres pasos para abrir un BAPLIE en la Web. Fuente en `terna/fuente-trifoliar/`.

**Las dos cuentas de demostración.** Carlos decidió que la terna pueda entrar a BayStream Web si quiere, con dos cuentas que crea él en la consola (Authentication, correo y contraseña; la app no tiene registro) y autoriza en `authorized/{uid}` con `active: true`, `role` y `name`: `oficina-prueba@baystream-app.web.app` (`office`) y `muelle-prueba@baystream-app.web.app` (`dock`), con una misma contraseña que va impresa en la contraportada del trifoliar y en ningún archivo del repositorio. Valen hasta el 14-nov; ese día se desactivan en Authentication o con `active: false`, que la app respeta de inmediato. Como entran al proyecto real (una cuenta autorizada lista todas las operaciones abiertas, la de oficina publica y cierra, la de muelle registra movimientos en la que se une), antes del sábado Carlos cierra las operaciones reales del piloto que sigan abiertas y deja publicada una operación de demostración desde oficina-prueba. **La carpeta `terna/` no entra en Git:** es material de impresión y el trifoliar lleva la contraseña.

**Hecho el 5-nov, 19:10–19:30, desde el Chrome de Carlos:** él creó los dos usuarios en Authentication y Yov escribió los dos documentos de `authorized` (UID `c5pcMx54…` oficina, `ROTvVAGe…` muelle), comprobó que las 17 operaciones de la nube ya estaban cerradas (ninguna con `status: "open"`), verificó la sesión de oficina-prueba en la Web («Cuenta autorizada», «Operaciones abiertas en la nube») y publicó la operación de demostración: **BUQUE GOLF · VIAJE007A · GTSTC**, desde `CORPUS_A07.edi` (plano de llegada, 398 contenedores, 114 se descargan, perfil propuesto desde el archivo, sin límite por pila), documento `8f614ccb-9bc9-40b4-8464-d3eb70559b25`, `createdBy` = oficina-prueba. Queda pendiente probar «Unirse» con muelle-prueba desde un teléfono.

La siguiente decisión es la **10.114**.

### 10.114 · La presentación del 7-nov: las cuatro recomendaciones de la terna y lo que queda del sprint (10-nov, 18:25)

**El sábado 7-nov Carlos presentó BayStream ante la terna.** Según su relato, no hubo preguntas técnicas, y la terna dejó cuatro recomendaciones:
1. **Doble factor de autenticación.** Un ingeniero vio que se entra solo con correo y contraseña, y le pareció poca seguridad.
2. **Capacitar al personal del sector** para que aprenda a usar la app.
3. **Que la entienda quien no es del rubro.** El evaluador que no conoce de muelles dijo que la app está bien, pero que solo Carlos sabía a qué apartado entrar, por trabajar en el rubro, y que a algunos apartados se llega con muchos clics.
4. **La estabilidad del buque según los pesos,** con una simulación en 3D que muestre en tiempo real cómo queda el buque con los contenedores y sus toneladas: que esa limitación del proyecto se vuelva un alcance nuevo de BayStream.

**Lo que Yov verificó del doble factor (10-nov):**
- Firebase lo da con la mejora a *Firebase Authentication with Identity Platform*, con el segundo factor por SMS o por TOTP (una app autenticadora). La guía de Flutter pide el correo verificado y advierte que el SMS es inseguro; enviar SMS, además, solo se puede en el plan Blaze (`firebase.google.com/docs/auth/flutter/multi-factor` y `/docs/auth/limits`).
- **En Windows no hay:** la misma guía dice «Windows platform does not support multi-factor authentication». La oficina usa la app de Windows, así que Windows necesita otro camino.
- Con la mejora, el plan Spark admite hasta 3 000 usuarios activos por día: de sobra para BayStream.
- La API de FlutterFire trae el generador de TOTP; en qué plataformas funciona se comprueba en el diseño.

**Cómo se aplican (propuesta de Yov; decide Carlos):**
1. **Seguridad.** Hoy, T-142: las cabeceras de seguridad del Hosting (T141-01). Después, el doble factor por TOTP en la Web y en Android: el enrolamiento desde «Nube y cuenta» y reglas que exijan el segundo factor a la oficina. Para Windows hay dos caminos: que la oficina use la Web cuando trabaja con la nube, o un inicio de sesión por el navegador que devuelva un token propio (necesita Cloud Functions y el plan Blaze). Se diseña antes de tocar código, como T-130.
2. **Capacitación.** Un paquete por rol, para oficina y para muelle: el manual de la 1.0.0, una guía de una página por rol, videos cortos por tarea y una operación de práctica con datos sintéticos (BUQUE MANUAL). La sesión de capacitación en COMAR es también la ocasión de medir H2 y H6 con el instrumento del 4-nov, que siguen pendientes de contraste con usuarios (10.108).
3. **Usabilidad para quien no es del rubro.** Primero se mide: el mapa de clics de las tareas frecuentes de cada rol y una prueba con tres a cinco personas ajenas al puerto. Después se cambia: un inicio por rol con las acciones del día, los nombres del rubro explicados (OR, escala, reserva…), una ayuda «?» en cada pantalla y las acciones frecuentes fuera de «Más» y de «Acciones». Un ejemplo del mismo sábado: el mismo toque hace cosas distintas según el rol. En el muelle, tocar una celda reservada abre la elección del vacío; en la oficina abre «Mover» y «Cancelar embarque», y el vacío se asigna desde «Acciones» → «Asignar vacío». Va con RNF-002 (productivo en menos de 10 minutos sin capacitación, SUS ≥ 75), que quedó parcial.
4. **Estabilidad y 3D, un alcance nuevo, por fases:**
   - A, sin pedirle nada nuevo al buque: la vista 3D del buque con los contenedores coloreados por peso, que cambia en vivo con cada movimiento, y los indicadores de la carga: el peso a babor y a estribor, a proa y a popa, y el centro de gravedad vertical de la carga;
   - B, con el cuadernillo de estabilidad del buque en su perfil (el peso en rosca, las tablas hidrostáticas y los tanques): calados, asiento, escora y GM;
   - C, el cotejo con el computador de carga del buque en escalas reales.

   Todo va como una estimación para planificar, rotulada PROVISIONAL: el cálculo de estabilidad que vale es el del computador de carga aprobado del buque (IACS UR L5; OMI MSC.1/Circ.1229). La técnica del 3D, un dibujo propio sin dependencias o una biblioteca que necesita autorización, se decide con una prueba corta.

**Lo que queda del Sprint 4** (de las decisiones 10.105 a 10.113 y del alcance del sprint):
- **Git:** `sprint-4` en GitHub sigue en `820f66e` (10.111). Faltan los commits de 10.112 a 10.114 y los documentos finales de `docs/entrega-7nov/`.
- **El 14-nov:** desactivar las dos cuentas de demostración (10.113).
- **Seguridad:** T141-01 pasa a T-142; T141-03, el cifrado del almacén local, sigue pendiente de decisión.
- **Para una 1.0.1:**
  - la cabecera que dice «Publicado» antes de que se publique en la nube (10.105);
  - O-139-1 (el muelle sigue en «Publicada» y «Al día» después del cierre) y O-139-2, O-139-3, O-139-6 y O-139-7 (10.110);
  - O-136-1, O-134-2 y O-137-1 a O-137-8 (10.105 y 10.106); al arreglar O-137-1, T-137 entra a `sprint-4`;
  - las observaciones de H1: el volcado y el detalle con todas las DGS, el LOC+83, los puertos de la 1.5 y las matrículas con espacio (10.109 y 10.112).
- **Requisitos:** RF-018, la búsqueda por tipo de carga especial, el único que no se construyó; RF-005 (sobredimensión) y RF-035 (tercer rol), parciales; los RNF que no cumplen (001, 005, 007 y 008) y los parciales (002, 003 y 004).
- **Investigación:** H2 y H6 con usuarios, y la campaña de errores inyectados de H3.
- **T-87,** la BAPLIE 3.1, espera un archivo real. **T-114** no tiene su cierre formal: la auditoría de `flutter-ui` en cero y RNF-002 y RNF-003 vueltos a medir.
- **La limpieza de Carlos:** los SDK 13.9.0 apartados, las carpetas de prueba de `%TEMP%`, la lista del piloto (2.14) y, si quiere, devolver el almacén de Windows desde `BayStream_respaldo_*`.

**T-142 · Las cabeceras de seguridad del Hosting (T141-01).** Hoy, con Timonel. Solo cambia `firebase.json`: se publica la misma Web 1.0.0, sin compilar, con las cabeceras que faltan, probadas en el emulador de Hosting y, por Carlos, en un canal de vista previa antes de producción. El prompt está en el documento del proyecto `BayStream_Post_defensa_10nov.md`.

**Decide Carlos:** el orden de los cuatro frentes (Yov propone la seguridad primero, después la usabilidad junto con la capacitación, y la estabilidad como alcance aparte), si el doble factor entra en la siguiente versión y qué camino toma Windows.

La siguiente decisión es la **10.115**.

### 10.115 · T-142 revisada: las cabeceras pasan en el emulador y se publican desde `proyecto-baystream`, con la Web 1.0.0 que ya está en vivo (10-nov, 19:50)

**El paso 0 encontró dos compilaciones 1.0.0+9.** El `build/web` de `baystream-rediseno` (armado el 3-nov a las 16:38; `main.dart.js` `07c9111b…`) no es la Web publicada. La publicada es la de `C:\Proyectos\proyecto-baystream\build\web` (`master`, `eddc388`), armada a las 21:09, el minuto de la publicación (10.105). Timonel se detuvo, Yov lo comprobó desde el equipo (el `main.dart.js` en vivo es `98a83241…`) y Carlos eligió probar con una copia de la publicada. Publicar desde el rediseño habría puesto en producción otra compilación con el mismo número.

**Las huellas de la Web 1.0.0 publicada**, para cotejarlas antes de cualquier publicación:
- `version.json`: `2139F1018590344D4A16E8CFB0795B4EAFB271C6457EF22B8928524C028388D0`;
- `main.dart.js`: `98A83241F999FB23D89E21F1825B4879088972A0E3DB789504A6B649615CF91C`;
- `flutter_bootstrap.js`: `3FCD39CC2D3D9383BD2B6E0461F84AA0849340F692D43A6B63448FF0B8ABEC41`.

Propuesta de Yov para las próximas publicaciones (decide Carlos): cada publicación de la Web anota en su decisión las huellas de esos tres archivos, y cada compilación nueva lleva un número de compilación nuevo.

**T-142, entregada (Timonel, Opus 5.5) y revisada por Yov** (`docs/T142-RESULTADOS.md`, `tool/t142_*` y las evidencias en `build/t142/`). Solo cambia `firebase.json`, sin compilar:
- **La CSP:** `default-src 'self'`; `script-src 'self' 'wasm-unsafe-eval'`; `style-src 'self' 'unsafe-inline'`; `connect-src 'self'` con identitytoolkit, securetoken y firestore; `object-src 'none'`, `base-uri 'self'`, `form-action 'self'` y `frame-ancestors 'none'`. No hace falta `'unsafe-eval'` ni compilar con `--csp`, y cada concesión tiene probado qué se rompe sin ella.
- **Las demás:** `X-Content-Type-Options: nosniff` (antes se comprobaron en vivo los tipos que manda Hosting), `X-Frame-Options: DENY`, `Referrer-Policy: strict-origin-when-cross-origin` y `Permissions-Policy` con el micrófono y el portapapeles solo para el sitio y lo demás apagado. HSTS ya lo pone Firebase.
- **En el emulador de Hosting,** con la copia de la publicada y el proyecto `demo-t142`: 13 de 13 pasos sin sesión con 0 violaciones, 0 errores y ningún origen externo; la voz en `prompt` frente al `not-allowed` del control negativo; el service worker, en 4 de 4 casos; la carga, 1760 ms antes y 1734 ms después (mediana de 10).
- **Yov comprobó en el equipo** las huellas, el `firebase.json`, los resúmenes de `build/t142/` y que la contraseña de las cuentas de demostración no aparece en ningún archivo de la tarea.

**Lo que agrega la revisión:**
- **Los navegadores móviles y Safari.** En móviles, en Safari y en iOS, el SDK de Auth 12.19.0 prepara por adelantado el inicio de sesión con ventana emergente (`_shouldInitProactively`) y pide `https://apis.google.com/js/api.js`. La CSP lo bloquea y el SDK ignora el fallo (`try … catch`). BayStream no usa ese inicio de sesión: en el Honor y en el iPhone **se espera una línea `Refused to load the script 'https://apis.google.com/js/api.js…'`**, que no detiene la publicación si la sesión se inicia con normalidad. Por eso no se abre `script-src` a Google. Las pruebas de Timonel se hicieron con Chrome de escritorio, donde esa línea no sale.
- **Si algún día se inicia sesión con Google** (ventana emergente o redirección), hay que revisar `script-src`, `frame-src` y `X-Frame-Options`.
- **Si el canal falla,** `master` no se deshace con `reset --hard`: el cherry-pick se queda local, sin subir, y la corrección llega en un commit nuevo.
- **El SEMÁFORO de las 19:00 a las 19:03** no se anunció antes. Si nadie compilaba en ese rato, la medición vale.
- **Hallazgo de herramienta:** en Windows, el emulador de Hosting no aplica las cabeceras con `"source": "**"`, porque el patrón se vuelve `\**`. Para probarlas ahí se usa `"regex": ".*"`. En Hosting real no pasa.

**Lo que sigue (Carlos):**
1. El bloque de Git de esta decisión y de T-142, en `baystream-rediseno`.
2. En `proyecto-baystream`: el cherry-pick a `master`, las huellas, el canal `t142-cabeceras` con la lista de la sección 5 del informe (la laptop con oficina-prueba, el Honor con muelle-prueba y, si puede, el iPhone con Safari) y, si pasa, `firebase deploy --only hosting` y el push de `master`.
3. Después de publicar, Yov anota la publicación y las cabeceras en vivo en la 10.116.

La siguiente decisión es la **10.116**.

### 10.116 · T-142 publicada: la Web 1.0.0 en producción ya manda las cabeceras de seguridad, y T141-01 queda cerrado (10-nov, 20:15)

**El camino de la 10.115, completo** (Carlos):
1. En `baystream-rediseno`, `3b738e9` (10.115) y `df15047` (T-142), subidos a `sprint-4`.
2. En `proyecto-baystream`, `git cherry-pick -x df15047` → `8f2505e` en `master`, con los 8 archivos de T-142. Las huellas de `build/web` coincidieron con las de la Web publicada (10.115).
3. El canal `t142-cabeceras` (`baystream-app--t142-cabeceras-6srivuki.web.app`, vence el 17-nov). Yov comprobó desde el equipo las cinco cabeceras, un solo HSTS, el `main.dart.js` `98a83241…` y que producción seguía sin CSP.
4. La prueba de Carlos en el canal, en la laptop (Chrome en incógnito, con la consola abierta y «Conservar registro»): la sesión de oficina-prueba, «Operaciones abiertas en la nube», la operación BUQUE GOLF · VIAJE007A · GTSTC en Carga y la búsqueda por voz («Escuchando…», con el 8395 dictado). Con el filtro «Refused», la consola quedó vacía. Los dos avisos de «Issues» no son de T-142: `Intl.v8BreakIterator` obsoleto, del motor de Flutter (`main.dart.js`), y «Session History Item Has Been Marked Skippable», de Chrome, por la entrada de historial que agrega Flutter. Carlos: «funcionó todo».
5. Producción: `firebase deploy --only hosting` desde `proyecto-baystream` (10-nov, 20:09; 56 archivos) y `git push origin master` (`eddc388..8f2505e`).

**En vivo, comprobado por Carlos con `curl -sI` y por Yov desde el equipo:** `/` y `/privacidad.html` traen la CSP, `X-Content-Type-Options: nosniff`, `X-Frame-Options: DENY`, `Referrer-Policy: strict-origin-when-cross-origin` y `Permissions-Policy`, con un solo `Strict-Transport-Security`. El `main.dart.js` sigue siendo `98a83241…` y `version.json` dice 1.0.0+9: la Web publicada es la misma 1.0.0, y solo cambiaron las cabeceras.

**T141-01 (antes T113-04) queda cerrado.** Para volver atrás: en Hosting, el historial de versiones, la del 3-nov a las 21:09; o `git revert 8f2505e` en `master` y publicar desde `proyecto-baystream`.

**Las pruebas en el Honor y en el iPhone** no quedaron registradas. Si al usar la Web desde un teléfono aparece algo distinto de la línea de `apis.google.com` (10.115), se revisa.

**Lo que sigue:** el 14-nov, desactivar las cuentas de demostración (10.113), y las decisiones de Carlos de la 10.114: el orden de los cuatro frentes, el doble factor y el camino de Windows.

La siguiente decisión es la **10.117**.

### 10.117 · Carlos decide el orden después de la presentación: primero lo que faltó del proyecto, con el rediseño de oro; después usabilidad, estabilidad 3D, doble factor y capacitación (10-nov, 23:45)

**Las respuestas de Carlos a la 10.114:**
1. **Los documentos no se corrigen.** La terna dejó recomendaciones, no correcciones: los dos documentos quedan como se entregaron el 7-nov.
2. **El orden.** Antes de las recomendaciones va todo lo que faltó del proyecto, incluido el rediseño de oro. Después, los cuatro frentes de la terna, en este orden:
   1. la usabilidad para quien no es del rubro: el mapa de clics, el inicio por rol y las ayudas;
   2. la estabilidad y el 3D (las fases A, B y C de la 10.114);
   3. el doble factor;
   4. la capacitación, con la medición de H2 y H6.
3. **El doble factor, por ahora no.** Queda como riesgo aceptado: las cuentas las crea Carlos, no hay registro, los roles los exigen las reglas, la protección de enumeración está activa y la Web va con TLS, HSTS y, desde la 10.116, CSP. El camino de Windows se decide al llegar al tercer frente.
4. **Las correcciones chicas de la 1.0.0** salen con el primer bloque, en una sola versión para los tres clientes.

**El rediseño de oro** es lo que dejó pendiente la decisión del 27-oct: llevar a la app los metales de la presentación (el cobre y el oro sobre el cobalto) y el brillo de los videos de Blender. Hasta hoy, la única pieza con metal es el distintivo de rol (T-131, 10.86), con la regla de que el metal va en el filo y en el ícono, nunca de relleno.

**Lo que faltó, en el orden que propone Yov:**
- **Bloque 1 · Las deudas de la 1.0.0:**
  - T-143, los estados y los textos de la operación: O-139-7 («Publicado» antes de la nube, el texto de la 10.105), O-139-1, O-139-3, O-139-6 y O-139-2;
  - T-144, el lector y el volcado: todas las DGS en el volcado y en el detalle, el LOC+83, los puertos de la 1.5, las matrículas con espacio, el DIM de la sobredimensión (RF-005) y la validación de UN/LOCODE (RNF-008);
  - T-145, el instalador con asistente: O-137-1 a O-137-8. Con O-137-1 resuelto, T-137 entra a `sprint-4`. No toca `lib/`, así que puede ir en paralelo, en su carpeta.
- **Bloque 2 · Los requisitos que quedaron:** RF-018, la búsqueda por tipo de carga especial, y RF-035, el rol de administrador para autorizar y desactivar cuentas desde la app (toca las reglas de Firestore).
- **Bloque 3 · La calidad:** RNF-001 y RNF-007 (la memoria, el tablero, el teléfono y buques sintéticos de 5 000 a 10 000 contenedores), RNF-005 (las once violaciones de capas y la documentación), la campaña de errores inyectados de H3 y Flutter al día (O-136-1).
- **Bloque 4 · El rediseño de oro:**
  - el diseño corre desde ya en paralelo, sin tocar `lib/`: el lienzo de Yov y las piezas de Nube, y Carlos elige;
  - el código va por fases, como T-114, al final, sobre la base ya corregida;
  - con él se cierra T-114: la auditoría de `flutter-ui` en cero y RNF-002 y RNF-003 vueltos a medir;
  - el inicio se deja para el frente de usabilidad, que lo rehace por rol.
- **Al cerrar los cuatro bloques:** una versión para los tres clientes, con las huellas de la Web anotadas (10.115). Yov propone que con ella cierre el Sprint 4 y que los frentes de la terna abran el Sprint 5.
- **Fuera del orden:** T-87, la BAPLIE 3.1, sigue esperando un archivo real; T141-03, cifrar el almacén, se decide con el doble factor; el 14-nov se desactivan las cuentas de demostración.

**Yov decide O-139-6 y O-139-2,** que la 10.110 dejó para Yov:
- O-139-6: si el perfil guardado del buque ya resolvió el límite de apilamiento (con un valor o con «No lo tengo»), el diálogo lo trae resuelto y lo muestra, y el planificador lo puede cambiar. DESIGN.md 7.2 se actualiza.
- O-139-2: los textos de la tarjeta del viaje pasan a tipo oración («Peso total», «Lleno», «Vacío»). En las exportaciones no cambian.

**El prompt de T-143** (Timonel) está en el documento del proyecto `BayStream_Post_defensa_10nov.md`.

La siguiente decisión es la **10.118**.

### 10.118 · T-143 entregada y revisada; `analyze` vuelve a cero en todo el paquete; la excepción de «Confirmado» (11-nov, 01:35)

**El paso 0 de T-143 encontró `analyze` con 6 avisos de nivel info, todos en `tool/`:** uno en `tool/t140_volcado_test.dart` (T-140) y cinco `avoid_print` en `tool/t141_fuzz_baplie.dart` (T-141). Esas dos tareas no corrieron `analyze` porque no tocaban `lib/` ni `test/`, así que desde el 4-nov la punta no cumplía la regla dura de la sección 2. **Carlos (con Yov) los mandó corregir en un commit aparte,** antes del de T-143: el comentario pasó a un bloque de código y los `print` a `stdout.writeln`, con la misma salida. **Regla desde hoy:** toda tarea que toque código Dart, también en `tool/`, corre `flutter analyze` sobre todo el paquete antes de entregar.

**La propuesta de T-143, revisada por Yov y aprobada por Carlos** (11-nov, 00:10), con estos ajustes:
- la píldora dice «Confirmado»;
- «N/A» pasa a «Sin dato»;
- bloquear el registro en el muelle después del cierre no entra: queda como **O-143-1**, para el frente de usabilidad;
- la línea del límite dice «Del perfil guardado: …».

**El ALTO de Timonel (00:48).** «Confirmado» mide 128.4 px con la letra a 2.0, 18.9 más que «Publicado», y no cabía en la línea única de 92 dp que T-131 fijó para 1366 dp. Carlos (con Yov) aceptó las dos líneas solo en «Confirmado» y solo cuando no cabe, con cinco condiciones, todas cumplidas:
1. con «Publicada» y «Cerrada», la prueba de T-131 sigue exigiendo una línea de 92 dp;
2. con «Confirmado», dos líneas de 144 dp a 1366 con la letra a 2.0, sin nada cortado, y una sola línea a 1920 con la letra a 2.0;
3. al publicar, la cabecera vuelve a una línea y se conservan la bahía, el zoom y el desplazamiento de la rejilla;
4. la excepción queda escrita en `DESIGN.md` 14.8;
5. el censo de T-112 queda como **O-143-2**, para el bloque de calidad: en la punta ya se detenía con 143 cadenas sin decisión, de T-117 en adelante, y T-143 solo agrega las dos del aviso del cierre.

**T-143, entregada** (Timonel, Opus 5.5, 3.0 h; `docs/T143-RESULTADOS.md`):
- **La cabecera** dice «Sin confirmar», «Confirmado», «Publicada» o «Cerrada», con una sola regla para los tres clientes (`estadoDeLaOperacion`, en `formatters/operation_text.dart`), que también lee «Nube y cuenta».
- **El muelle se entera del cierre sin registrar nada.** La escucha del documento de la operación (`watchOperation`, antes `watchSources`) trae también `closedAt`, sin lecturas nuevas ni cambios de reglas. Sale un aviso una vez, que no aparece en el equipo que cerró, y «Nube y cuenta» pasa a «Publicada y cerrada». Sin red, el cambio llega solo al volver la red.
- **La cola después del cierre:** lo registrado antes entra. Lo de después dice «1 rechazado: la operación ya estaba cerrada», sin «Reintentar».
- **La silueta** dice «sin operación» solo cuando no la hay.
- **O-139-6 no se reproducía en la 1.0.0:** «No lo tengo» ya venía marcado. Solo cambian la línea «Del perfil guardado…» y `DESIGN.md` 7.2.
- **Los textos:** «Peso total», «Lleno», «Vacío» y «Sin dato». Ninguna exportación cambia.
- **Las validaciones:** `analyze` en cero; la suite, 2145 de 2145 sin omitidas (el piso era 2107, con 38 nuevas); las de T-131, 59 de 59. El cierre se probó contra el emulador `demo-t143` con dos teléfonos en la Web, y hay 35 capturas en `build/t143/`.

**Yov revisó** la escucha del documento, `_markClosed` en el motor, el aviso, la regla del estado, `DESIGN.md` (7.2, 11 y 14.8) y que el bloque de Git coincide con los archivos tocados desde el inicio de la fase 2, sin `// ignore:` ni datos de cuentas.

**Lo que sigue:**
- Carlos: los dos bloques de Git del informe, primero el de `tool/` y después el de T-143, y la carpeta de Codex en la punta.
- Codex: la aceptación de T-143, con Windows contra el emulador, que Timonel no pudo recorrer.
- Los pasos del manual que cambian (sección 7 del informe) los aplica Yov al armar la versión, en el manual de esa versión.
- El Honor, en la vuelta corta de esa versión.
- Sigue T-144, el lector y el volcado.

La siguiente decisión es la **10.119**.

### 10.119 · La aceptación de T-143 no pasa por un P2: el cierre se guarda tres veces; Timonel corrige (11-nov, 02:45)

**Codex (GPT-6.1 Sol), `docs/t143/aceptacion-codex.md`: NO PASA.**
- **Lo que pasa:**
  - `analyze` en cero en una copia aislada, y la suite en 2145 de 2145, sin omitidas: T-131 en 59 de 59 y T-143 en 31 de 31;
  - la vuelta que Timonel no pudo dar, Windows como oficina (Release r4, contra `demo-t143`) y dos muelles en la Web a 360 dp. El muelle con red cambió solo y avisó una vez. El muelle sin red, al volver la red, confirmó lo de antes del cierre y rechazó lo de después con «1 rechazado: la operación ya estaba cerrada», sin «Reintentar». Al reabrirla, la operación conservó el cierre, sin otro aviso;
  - la excepción de «Confirmado», con sus cinco condiciones, también en la Web;
  - las exportaciones, sin cambios.
- **T143-ACC-01 (P2).** Con el documento cerrado y dos rechazos que llegan a la vez, `_markClosed` guarda la operación cerrada **tres veces**, contra una exigida. Lo midió la sonda de Codex, dos veces, con Hive real y la nube falsa de T-79. Las llamadas se solapan antes de que termine la lectura local. En la sonda no se perdieron movimientos ni fuentes, pero queda abierta una carrera entre las escrituras del motor sobre la operación local: el cierre y el manifiesto de las fuentes.
- **T143-ACC-02 (P3).** Con BUQUE MANUAL · A143B, un viaje de cinco caracteres, a 1366 con la letra a 2.0, «Publicada» también va en dos líneas. Con el viaje de cuatro caracteres del caso de T-131, cabe en una. No es una regresión de T-143.
- **Del entorno de la aceptación.** `analyze` directo en la carpeta de aceptación dio 427 avisos: el instrumental viejo de `build/` y `tool/t124_main.dart`, que importa un archivo generado en `build/t124/`, ignorado por Git. En una copia limpia del repositorio, `analyze` no da cero sin ese archivo. Queda como **O-143-3**, para el bloque de calidad: que `tool/` no dependa de `build/`, y excluir `build/` del análisis.

**Lo que decide Yov:**
- **ACC-01 se corrige ahora.** El cierre se guarda una sola vez, con una sola persistencia en curso que comparten el documento y los rechazos. Las escrituras del motor sobre la operación local no se pisan con una copia vieja. La sonda de Codex pasa a ser una prueba permanente, más otra con un plan o un listado que llega a la vez que el cierre.
- **ACC-02:** `DESIGN.md` 14.8 describe la identidad de referencia de T-131. Con un nombre o un viaje más largos, la cabecera puede ir en dos líneas también publicada o cerrada, por la regla general, sin nada cortado. Se escribe en 14.8, sin más cobertura: la cabecera se rehace en el frente de usabilidad.

**Lo que sigue:** Carlos lleva el commit de la aceptación a `sprint-4` desde `baystream-qa-r4` y lo trae a `baystream-rediseno`; Timonel hace la corrección 1 en el chat de T-143; Yov la revisa y Codex la vuelve a aceptar.

La siguiente decisión es la **10.120**.

### 10.120 · La corrección 1 de T-143, revisada; la reaceptación no pasa por un P2 nuevo: un guardado fallido del cierre queda como hecho; Timonel corrige otra vez (11-nov, 03:10)

**La corrección 1** (Timonel, `b336117`; sección 13 de `docs/T143-RESULTADOS.md`). Solo cambia `sync_engine.dart`:
- el cierre se guarda una sola vez: el documento y los rechazos comparten una persistencia en curso (`_closing`);
- el cierre, el listado y el plan escriben la operación local en una sola cola del motor (`_enCola`), y cada uno relee la operación en su turno.

Lleva cuatro pruebas permanentes en `test/t143_cierre_una_vez_test.dart`, que fallaban contra `04cd717`. `DESIGN.md` 14.8 suma la frase de ACC-02. `analyze` en cero y la suite en 2149 de 2149. Yov la revisó contra `04cd717`: la lógica de antes se conserva caso por caso.

**La reaceptación de Codex: NO PASA** (sección 11 de `docs/t143/aceptacion-codex.md`).
- **Pasa:**
  - ACC-01, con su sonda original en 1 guardado y las cuatro pruebas rojas contra el motor anterior;
  - ACC-02;
  - `analyze` en cero y la suite en 2149 de 2149, en una sola corrida.
- **T143-ACC-03 (P2, nuevo).** `saveOperation` avisa los errores con un `Left`, no con una excepción. `_markClosed` no lo mira: memoriza la persistencia como hecha aunque haya fallado. Después, ni el rechazo siguiente, ni el documento (`!_closed`), ni `retry()` vuelven a guardar. El motor queda «Al día · operación cerrada» con la operación local abierta. Codex lo reprodujo con un fallo transitorio en el primer guardado: falla con la corrección 1 y pasa con el motor de `04cd717`, así que es una regresión de la corrección.

**Lo que decide Yov:** se corrige ahora. El motor distingue el cierre que conoce del cierre que guardó. Un guardado fallido no se memoriza: la persistencia se vuelve a intentar con el siguiente rechazo, con el documento y con `retry()`, sin perder la garantía de un solo guardado concurrente. La prueba del fallo transitorio pasa a ser permanente.

La siguiente decisión es la **10.121**.

### 10.121 · T-143 aceptada (11-nov, 03:30)

**La segunda reaceptación de Codex pasa** (sección «Reaceptación 2» de `docs/t143/aceptacion-codex.md`, sobre `235c7eb`):
- ACC-03 queda cerrado y ACC-01 sigue cerrado;
- las dos sondas de Codex y las diez pruebas permanentes pasan, y las seis de la corrección 2 fallan contra `b336117`;
- con una sonda propia, Codex comprobó además que el listado y el plan también se recuperan de un guardado fallido;
- `analyze` en cero y la suite en 2155 de 2155, en una sola corrida;
- sin hallazgos nuevos.

**T-143 queda aceptada**, en estos commits de `sprint-4`:
- `b6374bf`, `analyze` en cero (`tool/` de T-140 y T-141);
- `04cd717`, T-143;
- `b336117`, la corrección 1 (el cierre se guarda una vez);
- `235c7eb`, la corrección 2 (un guardado fallido se reintenta);
- y las tres aceptaciones de Codex en `docs/t143/aceptacion-codex.md`.

No se publica sola: sale con la versión del bloque 1 (10.117).

**Lo que dejó:**
- la regla de la 10.118: toda tarea que toque Dart corre `analyze`;
- O-143-1, bloquear el registro en el muelle después del cierre, para el frente de usabilidad;
- O-143-2, el censo de T-112, y O-143-3, `analyze` en una copia limpia depende de `build/t124/`, para el bloque de calidad;
- los pasos del manual que cambian (3.3, 4.1, 7.3, 7.7, 7.10 y 7.11), que se aplican al armar la versión.

**Sigue T-144,** el lector y el volcado, con Timonel en un chat nuevo. El prompt está en el documento del proyecto `BayStream_Post_defensa_10nov.md`.

### 10.122 · T-144 con Timonel y T-145 con Codex, a la vez; el tablero encuentra cuatro pendientes sin bloque (11-nov, 13:00)

**El tablero del Sprint 4 al 11-nov** (Yov, 03:33; su generador, `claude/herramientas/build_kanban_s4.py`, está en el proyecto de Yov): de las 32 tareas del sprint (T-114 a T-145) hay 27 terminadas. Faltan T-144 y T-145 (bloque 1), el cierre de T-114 (bloque 4), T-115 y T-120. Git, al día: en GitHub, `sprint-4` está en `f445d65` (10.121) y `master` en `8f2505e` (10.116).

**Lo que encontró al armarlo:**
- **Cuatro pendientes no tienen bloque en la 10.117:**
  - T-115, los colores de puerto que asigna la oficina (10.6, unas 3 h): no se construyó, y hoy el color sale de la tabla fija de 15 puertos y de un cálculo;
  - T-120, filtrar por destino en la Lista, que quedó para después con O-119-1, O-128-4, O1 y O2 de la entrega 1 y el arrastre entre dos monitores (10.76);
  - RNF-004, la seguridad de los datos, parcial (10.114);
  - O-134-2, un banco de Android que llegue al emulador (10.97).

  Yov propone: T-115 y T-120 al bloque 2, con RF-018 y RF-035; O-134-2 al bloque 3; y RNF-004 al frente del doble factor, con T141-03.
- **Los pies de las figuras 5 y 6 del manual** (`docs/MANUAL-USUARIO-1.0.0.md`) todavía dicen «Captura pendiente», aunque las dos capturas están en `docs/manual-1.0.0/` desde el 4-nov. Se corrigen con los pasos del manual de T-143, al armar la versión del bloque 1.

**T-144 empieza con Timonel,** con el prompt de la 10.121, sin cambios.

**T-145 va a la vez, con Codex,** en `C:\Proyectos\baystream-t137`, rama `t137-instalador`, como T-137 (10.100):
- **La rama, comprobada por Yov en GitHub:** está en `dae3259`, sobre `8ea84bd` (10.100), y frente a `sprint-4` solo agrega los 35 archivos de T-137 (`windows/installer/`, `tool/t137_*`, `docs/T137-RESULTADOS.md` y `docs/t137/`). De las 21 fuentes del arte, las 20 que también están en `sprint-4` tienen el mismo contenido en `8ea84bd` y en `f445d65`, y la otra, `tool/t137_arte_test.dart`, llega con la rama: al mezclar solo cambia el fin de línea, que es O-137-1.
- **Lo que hace** (10.104 y 10.106):
  - O-137-1: la huella de las fuentes de texto del arte, con `\r\n` normalizado a `\n`. Con eso, T-137 entra a `sprint-4`;
  - O-137-2: la versión del SDK de Firebase C++, leída dentro del `.exe`;
  - O-137-3: las DLL de Visual C++ desde `VC\Redist`, y System32 solo como último recurso, con aviso;
  - O-137-6: los 36.3 MB de `.lib` y `.exp`, fuera de la carga. Yov propone excluirlos con una lista cerrada; lo decide Carlos al aprobar la propuesta;
  - O-137-7: un límite de tiempo para PowerShell en el aviso de la MSIX y un aviso por los archivos viejos de la Release; el 1.0.0.9 no cambia;
  - O-137-8: el desinstalador pide cerrar BayStream si está abierta;
  - O-137-4 ya quedó en la 10.104, y O-137-5 no cambia (10.106).
- **Cómo convive con T-144:** no toca `lib/`, `test/` ni `pubspec.*`; empaqueta la Release 1.0.0 de `proyecto-baystream` sin compilar nada; va un comando de Flutter o de Dart a la vez en la máquina, con las líneas `SEMÁFORO:`; y en la cuenta de Carlos no abre BayStream ni ejecuta la variante de producción si ya no está la MSIX.
- **La acepta Timonel,** en una pausa de T-144 o al terminarla, y Carlos repite el recorrido corto en «BayStream Prueba». Después, Carlos mezcla `t137-instalador` en `sprint-4`, y el primer armado desde `baystream-rediseno` comprueba O-137-1 en la carpeta real.
- El prompt está en el documento del proyecto `BayStream_Post_defensa_10nov.md`.

**Decide Carlos:** dónde van los cuatro pendientes sin bloque.

### 10.123 · La propuesta de T-144, revisada: se aprueba con una condición, que la 1.0.0 siga leyendo lo que guarde la versión nueva (11-nov, 13:30)

**Timonel entregó la fase 1** (`docs/T144-RESULTADOS.md`, sobre `7b1c56e`), sin tocar `lib/`, `test/` ni `tool/`. Leyó las guías de SMDG de la 2.2.1 (06/2016) y de la 1.5 (05/1993).

**Lo que Yov comprobó:**
- **El corpus, con un conteo propio** fuera del repositorio, en los 10 archivos de T-140. Todo coincide con la propuesta:
  - las DGS dobles: A02 1, A03 3, A03v 3 y A07 2, es decir, seis contenedores y nueve casos;
  - A06: LOC+6 y LOC+12 en sus 717 contenedores, ningún LOC+9 ni LOC+11, y 717 matrículas con espacio, todas con el dígito de control correcto;
  - ningún DIM, 30 `XXVSL` en A01 y `*****` en el LOC+61 de A04 y de A06.

  Una sola corrección: el LOC+83 trae texto libre en **7** de los 8 archivos de la carpeta, no en 6 (solo A02 trae únicamente UN/LOCODE), y también en A07 y A08.
- **La guía 2.2.1:** los calificadores 9, 11, 83 y 97 (este con `XXOPT`), el número del contenedor como «one continuous string» y el DIM de 5 a 9, en CMT o INH.
- **El código:** `MovementDraft.validate()` exige `^C:[A-Z0-9]{1,17}$` (`movement.dart:315`) y `append` lo aplica antes de anexar. Las reglas publicadas (`8B903949…`) exigen la misma forma en `validDischarge`, `validLoadFull` y `validCancel`. Es cierto que hoy no puede existir un movimiento con una matrícula con espacio, y que en la 1.0.0 los contenedores de A06 no se pueden descargar ni cargar.
- **A07 y A08,** en el escritorio de Carlos, tienen las huellas de `build/t140/resumen.json`.

**Lo que decide Yov:**
1. **El CSV, aprobado:** « | » en «Clase IMDG» y «Número ONU», y «DGS declarados» al final. Con una sola declaración, o con ninguna, las dos celdas quedan como hoy, para que el volcado de un archivo sin DGS dobles sea idéntico al de T-140, salvo la columna nueva.
2. **`XX…`, aprobado sin aviso:** son códigos de convenio (la guía define `XXOPT`), no errores de escritura. Se muestran tal cual y no toman color de la tabla fija (DESIGN.md 5.3).
3. **Volver a la 1.0.0 no se acepta como riesgo.** No hace falta reinstalar a mano: volver a la versión anterior del Hosting es el camino de vuelta escrito en la 10.116, y la Web 1.0.0 leería el mismo almacén del navegador. `BaplieReadNotice.fromJson` lanza un error con un tipo que no conoce (`vessel_voyage.dart:592`), y `getAllVoyages` lee todos los viajes de una vez, así que un solo viaje con un aviso nuevo dejaría a la 1.0.0 sin «Recientes». Lo que se pide:
   - `readNotices` guarda solo los cuatro tipos de hoy, y los dos nuevos (UN/LOCODE y DIM) van en otra clave, que la 1.0.0 no lee;
   - desde esta versión, un tipo que no se conoce se salta, sin romper la lectura del viaje;
   - una prueba que fije las dos cosas.
4. **La etiqueta «IMO 3 +1» de la Lista, aprobada,** con dos condiciones: ningún texto cortado a 360 dp con letra 1.0, 1.45 y 2.0, y la etiqueta accesible con todas las clases.

**Lo demás de la propuesta se aprueba como está,** incluido lo que precisa del prompt: la matrícula pierde los espacios y pasa a mayúsculas, pero no se completa a 11 posiciones.

**Para la lista de la versión del bloque 1:** se publican los tres clientes juntos, y antes no queda abierta ninguna operación con una fuente 1.5 o con matrículas con espacio.

**El prompt de T-144 le llegó cortado a Timonel,** desde «fuera del…», en las reglas: le faltaron el final de las reglas y la sección 6, «Cómo entregas». Carlos se lo pasa con estas decisiones.

**Decide Carlos:** la aprobación de la propuesta, con las cuatro decisiones de arriba.

### 10.124 · T-144 entregada y revisada: H1 da 100 % con el volcado nuevo; pasa a la aceptación de Codex (11-nov, 23:10)

**Timonel entregó la fase 2** (`docs/T144-RESULTADOS.md`, sección 2), sin commits:
- `analyze` en cero en todo el paquete y la suite en 2202 de 2202 (2155 más 47), sin omitidas;
- el fuzzing de T-141, con 180 mutantes y 0 fallas;
- el volcado del corpus en `build/t144/h1/`, con las 10 huellas de T-140;
- las cuatro decisiones de la 10.123: el CSV con « | » y «DGS declarados», `XX…` sin aviso, los avisos nuevos en `extraReadNotices` con `tryFromJson`, y «IMO 3 +1» en la Lista;
- 5 archivos nuevos y 16 cambiados (`DESIGN.md`, 11 de `lib/` y 4 pruebas), más su informe. `pubspec.*` no cambia.

**Lo que Yov revisó:**
- **El árbol, archivo por archivo,** contra `886fbb0`, con las huellas sin el fin de línea: cambian exactamente los 16 del informe, y en `lib/`, `test/` y `tool/` solo hay 5 archivos nuevos, los de T-144. Ni `lib/main.dart`, ni los congelados, ni `pubspec.*`.
- **El código de lo delicado:**
  - la matrícula normalizada (`numeroDeContenedor`) en el lector, en `ContainerUnit.fromJson`, en las búsquedas y en las claves del escritor;
  - los avisos repartidos entre `readNotices` y `extraReadNotices`, y `tryFromJson`, que salta un tipo desconocido;
  - el CSV, que con una o ninguna DGS escribe lo de antes;
  - los calificadores 6 y 12, atados a la 1.5.
- **El volcado contra el de T-140:** solo cambian las celdas que dice el informe, más la columna nueva:
  - el destino final, en los 10 archivos;
  - la clase y el número ONU, en los 9 casos de DGS dobles;
  - en A06, la matrícula y los dos puertos de los 717 contenedores.
- **H1 otra vez,** con el mismo oráculo independiente de la 10.109 (`h1_cotejo.py`, adaptado a « | »). Las peligrosas se comparan completas y en orden, y «DGS declarados» coincide en todos:

| Medida (6161 contenedores) | T-140, 1.0.0 | T-144 |
|---|---|---|
| Los 9 campos del instrumento | 6152, 99.85 % | 6161, **100 %** (Wilson 95 %: 99.94 % a 100 %) |
| Los 9 campos y los puertos de carga y descarga | 5435, 88.22 % | 6161, **100 %** |
| Lo anterior y el destino final | — | 6161, **100 %** |

- **La lista de países:** los 249 códigos de `un_locode.dart` son exactamente los de ISO 3166-1 en iso-codes (pycountry 26.2.16), TW incluido. Lo que Timonel agregó de memoria queda confirmado.
- **`XX…`:** el color calculado es lo que pedía la 10.123, porque esos códigos están fuera de la tabla fija.
- **La hoja de detalle de la Lista,** con una fila por declaración, no estaba en la propuesta. Se acepta: es el mismo defecto de H1 en otra pantalla.

**Lo que falta es de la aceptación:** abrir los tres clientes. Timonel fijó lo que se ve con pruebas de widgets, sin capturas.

**La aceptación va a Codex,** en `C:\Proyectos\baystream-qa-r4`, sobre la punta de `sprint-4` con T-144, como la de T-143. Si Codex no empezó T-145, hace primero esta aceptación. El prompt está en el documento del proyecto `BayStream_T144_aceptacion_11nov.md`.

### 10.125 · La aceptación de T-144 no pasa por un P2: una búsqueda de solo espacios encuentra contenedores; Timonel corrige (11-nov, 23:25)

**Codex aceptó sobre `2d91c54`** (`docs/t144/aceptacion-codex.md`, en `qa-r4`):
- **El paso 0 pasa entero,** en una copia limpia de 838 archivos idéntica a la punta: `analyze` en cero, la suite en 2202 de 2202 sin omitidas, y el fuzzing de T-141 con 180 mutantes y 0 fallas.
- **T144-ACC-01 (P2).** Con su propia prueba, un BAPLIE sintético de un contenedor con puertos, «bysu 967» encuentra BYSU9672095, pero tres espacios dan 1 resultado en vez de 0. `container_search_delegate.dart:77` solo mira `query.isEmpty`. Con espacios, la consulta normalizada queda vacía, y aunque `matchesId` ya exige texto, los filtros del puerto de carga, del de descarga y de la naviera siguen con `contains('')`, que es verdadero para cualquier valor.
- Codex se detuvo al primer fallo, como pedía el encargo: los puntos 1 a 3 y 5 a 8 quedan para la reaceptación. Windows se reservó y se liberó; el Honor no estaba disponible.

**Yov lo comprobó en el código.** Además, `searchContainers` de `vessel_repository_impl.dart` devuelve todos los contenedores con una consulta vacía. Hoy nadie lo llama, pero T-144 lo tocó y se corrige igual. El criterio del punto 4 es de Yov; el informe de Timonel lo decía solo de la matrícula (2.2, punto 5).

**La corrección 1, con Timonel en el mismo chat:**
1. en el buscador, una consulta que queda vacía al quitarle los espacios se trata como vacía: el estado inicial, con sus sugerencias, y ningún contenedor;
2. `searchContainers` devuelve una lista vacía con una consulta vacía;
3. las pruebas: tres espacios, una tabulación y el espacio duro, en los dos lugares, y «bysu 967» sigue encontrando su contenedor;
4. una búsqueda del mismo patrón en lo que T-144 tocó; lo que aparezca fuera de T-144 se anota y no se cambia.

**Después,** Yov revisa la corrección y Codex repite la aceptación completa. El Honor, si Carlos lo reserva; si no, el emulador de Android, y el Honor pasa a la lista de la versión.

### 10.126 · La corrección 1 de T-144, revisada: una búsqueda vacía ya no encuentra nada; pasa a la reaceptación de Codex (11-nov, 23:35)

**Timonel corrigió T144-ACC-01** (`docs/T144-RESULTADOS.md`, «Corrección 1», sobre `28438f0`), sin commits:
- en el buscador, una consulta que queda vacía al quitarle los espacios, la tabulación o el espacio duro se trata como vacía: el estado inicial, con sus sugerencias, y ningún contenedor. Los filtros no cambian;
- `searchContainers` devuelve una lista vacía, sin leer los viajes;
- 11 pruebas nuevas, de las que 8 fallan sin la corrección: las de consulta vacía. `analyze` en cero y la suite en 2213 de 2213, sin omitidas;
- el mismo patrón no aparece en otro lugar de `lib/`;
- el informe corrige lo que decía en 2.2: antes de la corrección, con solo espacios, solo la matrícula dejaba de coincidir.

**Yov lo revisó contra `28438f0`:** cambian exactamente los cuatro archivos del informe, y en los dos de `lib/` el cambio es la condición que pedía la 10.125, nada más.

**O-144-1 (P3), sin cambio:** el buscador encuentra «BYSU 967», pero no lo resalta en el resultado, porque compara la consulta con espacios contra la matrícula sin ellos. No bloquea; se decide al armar la versión del bloque 1.

**La reaceptación va a Codex, en el mismo chat,** sobre la punta con la corrección: el paso 0 sin el fuzzing (el lector no cambió), T144-ACC-01 con su propia sonda y los siete puntos que quedaron pendientes. El Honor, si Carlos lo reserva; si no, el emulador de Android, y el Honor pasa a la lista de la versión.

### 10.127 · La reaceptación de T-144 no pasa por un P2: con letra 2.0, el título del detalle corta la matrícula; Timonel corrige otra vez (12-nov, 00:45; anotada el 15-nov)

**Codex repitió la aceptación sobre `e488802`** («Reaceptación» de `docs/t144/aceptacion-codex.md`, commit `191f4e3`):
- el paso 0 pasa: `analyze` en cero y la suite en 2213 de 2213, sin omitidas;
- **T144-ACC-01 queda cerrado:** con su sonda, tres espacios, una tabulación y el espacio duro dan cero resultados y el estado inicial, y «bysu 967» encuentra su contenedor;
- con un BAPLIE sintético propio de seis contenedores pasan, en la sonda funcional, las peligrosas (2, 3 y 1 DGS, en el detalle, la Lista y el CSV), el destino final y los avisos de UN/LOCODE, con `XXVSL` y los asteriscos sin aviso. Del DIM pasan las medidas en CMT e INH y sus avisos;
- **T144-ACC-02 (P2):** en el emulador de Android (Android 8, 360 dp), con letra 2.0, el título del detalle muestra «TSTU 1440…» en vez de «TSTU 144000 2». Con 1.0 y 1.45 no se corta nada, y la Lista pasa con las tres. Codex se detuvo ahí: quedan A06 con la operación local, el resto del DIM (la insignia, la línea de medidas y la salida), la lectura con la 1.0.0, Windows y Chrome. El Honor pasa a la lista de la versión.

**Lo que Yov comprobó:** el encabezado del detalle (el ícono, `BsNumeroDeContenedor` con `maxLines: 1` y elipsis, y la naviera a la derecha) es el de la 1.0.0, y T-144 no lo tocó. El defecto ya estaba, y sale ahora porque el punto 8 de la 10.124 pidió el detalle sin cortes con letra 2.0. Va contra RNF-003 y contra `DESIGN.md` («nada se corta»; el dato «envuelve si no cabe, nunca con elipsis»). `BsNumeroDeContenedor` solo se usa en ese título.

**Se corrige dentro de T-144,** porque el archivo ya es de T-144, el carril de `lib/` sigue siendo suyo y la versión del bloque 1 no debe salir con la matrícula cortada. La corrección 2, con Timonel en el mismo chat:
1. la matrícula del título nunca se corta ni lleva elipsis: si no cabe junto a la naviera, la naviera baja a la línea siguiente, y si tampoco cabe sola, envuelve por sus grupos;
2. con letra 1.0 y 1.45, donde hoy cabe, se ve igual que ahora;
3. las pruebas, a 360 y 600 dp con letra 1.0, 1.45 y 2.0, y la etiqueta accesible con la matrícula completa;
4. un barrido de otras matrículas con elipsis en la presentación: se anotan, y no se cambian si están fuera de T-144.

**Esta decisión se escribió tarde.** El 12-nov, Yov le dijo a Carlos que ya estaba anotada y le pasó su commit, pero no la había escrito en este archivo, así que ese commit no tuvo nada que subir. Se escribe el 15-nov con lo que se sabía el 12-nov, y con dónde quedó la corrección:
- Timonel cambió `bs_numero_de_contenedor.dart` (sin `maxLines` ni elipsis: envuelve) y `detalle_contenedor.dart` (la matrícula y la naviera en un `OverflowBar`, que las deja igual mientras quepan y baja la naviera si no) el 12-nov a las 00:36, y se detuvo en el barrido;
- faltan las pruebas, `analyze`, la suite, `DESIGN.md` si cambia lo que se ve, y la sección «Corrección 2» del informe. No hay nada en commits.

**Después,** Codex retoma la aceptación donde quedó: T144-ACC-02 con su banco de Android y los puntos pendientes.

### 10.128 · La corrección 2 de T-144, revisada: la matrícula del detalle ya no se corta; Codex retoma la aceptación (15-nov, 17:50)

**Timonel terminó la corrección 2** (`docs/T144-RESULTADOS.md`, «Corrección 2», sobre `4aa8102`), sin commits:
- `BsNumeroDeContenedor` pierde `maxLines: 1` y la elipsis, y envuelve por sus grupos sin partir ninguno. La regla va en el componente porque es del dato, no de una pantalla;
- en el título del detalle, la matrícula y la naviera van en un `OverflowBar`: si caben juntas se ven como antes, y si no, la naviera baja. Con Plex Mono, una matrícula de 11 posiciones y una naviera de seis letras, solo cambia a 360 dp con letra 2.0;
- 8 pruebas nuevas (`test/t144_titulo_sin_cortes_test.dart`), con las fuentes del producto: 360 y 600 dp con letra 1.0, 1.45 y 2.0, sin ningún párrafo cortado y con la etiqueta accesible completa, y la envoltura por grupos. Las 8 fallan contra el código anterior; las de 1.0 y 1.45, por `maxLines` y la clave nueva, no por un corte visible;
- el barrido no encontró otra matrícula con elipsis ni `maxLines` en la presentación. Los otros textos que se recortan (el código de la celda, el buque y el viaje de la banda, la línea de resumen de Carga y la naviera del PDF) no son de T-144 y no cambian;
- `analyze` en cero y la suite en 2221 de 2221, sin omitidas. `DESIGN.md` gana la sección 17.5.

**Yov lo revisó contra `4aa8102`:** cambian exactamente esos cinco archivos (los dos de `lib/`, la prueba nueva, `DESIGN.md` y el informe). Los de `lib/` son los cambios del 12-nov, sin nada más, y las pruebas cargan las fuentes del producto (`t117CargarFuentes`), así que miden lo mismo que la aceptación en Android.

**Codex retoma la aceptación** (la reaceptación 2) en `qa-r4`, sobre la punta con la corrección: el paso 0 sin el fuzzing, T144-ACC-02 con su banco de Android y los puntos que quedaron pendientes en la 10.127. El prompt está en el documento del proyecto `BayStream_T144_reaceptacion2_15nov.md`.

### 10.129 · Codex sale hasta nuevo aviso y entra GLM 5.3: la reaceptación 2 de T-144 pasa a GLM y T-145, a Timonel (15-nov, 17:52)

**Carlos lo decidió** (15-nov, 17:42): Capitán Codex no se usa hasta nuevo aviso. En su lugar entra **GLM 5.3**, en Max o en Flash. Los programadores quedan en dos: Timonel y GLM.

**Cómo queda el trabajo:**
- **GLM hace el papel de Codex.** Le aplica todo `AGENTS.md`: donde dice «Capitán Codex» o «Codex», se lee GLM, como Timonel ya lee «el programador de turno» en `CLAUDE.md`. Mientras el cambio sea hasta nuevo aviso, `AGENTS.md` y `CLAUDE.md` no se tocan, y cada prompt para GLM lo dice al empezar. Si el cambio se queda, Yov los pone al día.
- **La aceptación sigue cruzada:** lo que hace Timonel lo acepta GLM, y lo que hace GLM lo acepta Timonel.
- **El modo de GLM va al final de cada prompt,** como el modelo y el esfuerzo de Timonel: Max para propuestas, código y aceptaciones; Flash para lo corto y mecánico, como repetir un script o comprobar un archivo.
- **Las aceptaciones de GLM** van en `docs/<tarea>/aceptacion-glm.md`, junto a las de Codex, que no se tocan.

**La reaceptación 2 de T-144 va a GLM, en Max,** en `qa-r4`. Carlos ya corrió el bloque de la 10.128: en GitHub están `caefc45` y `1ac6b62`, y `qa-r4` está en `1ac6b62`. Con el bloque de esta decisión, `qa-r4` pasa a la punta. El encargo es el de la 10.128, con dos cosas más:
- la sonda funcional de Codex de la R1, otra vez, porque la corrección 2 tocó `lib/`;
- la matrícula ya no tiene `maxLines`, así que la detección del banco de Android (`didExceedMaxLines`) ya no puede marcarla: GLM comprueba además, en la captura y en el árbol de widgets, que sale entera y sin desbordes.

GLM parte del informe y de la evidencia de Codex (`docs/t144/aceptacion-codex.md` y `build/t144/aceptacion/`), y usa sus instrumentos solo después de leerlos.

**T-145 pasa a Timonel,** en `baystream-t137`, rama `t137-instalador`, con el encargo de la 10.122 sin cambios (O-137-1 a O-137-8). Nadie la había empezado: la rama sigue en `dae3259`, y en la carpeta no hay informe, evidencia ni archivos tocados desde el 10-nov. Las observaciones salen de la revisión de T-137 que hizo Timonel (10.104); que ahora las arregle no cruza la regla, porque T-145 la acepta GLM.

**Las dos van a la vez,** con las reglas de «Trabajo en paralelo» de `AGENTS.md`:
- T-145 no toca `lib/`, `test/` ni `pubspec.*`, y la reaceptación no cambia código;
- un comando de Flutter o de Dart a la vez en la máquina, con las líneas `SEMÁFORO:`; si coinciden, primero el `analyze` de Timonel, que es corto, y después la suite de GLM;
- **Windows, por turnos, a través de Carlos:** mientras Timonel instala, desinstala o toma la huella del almacén real, GLM no abre BayStream en Windows; y mientras GLM la tiene abierta, Timonel no toma huellas. El emulador y el Honor, con la luz verde de Carlos;
- si la reaceptación 2 no pasa, la corrección es de Timonel, en `baystream-rediseno`, y Carlos decide si pausa T-145 o si corrige al terminar la fase en curso.

**Los prompts,** el de GLM y el de Timonel, están en el documento del proyecto `BayStream_T144_reaceptacion2_15nov.md`. Reemplazan el prompt para Codex de la 10.128, que no se usó, y el de T-145 para Codex de la 10.122 (`BayStream_Post_defensa_10nov.md`).

### 10.130 · La propuesta de T-145, revisada: Carlos aprueba la opción A con `[InstallDelete]` y solo el aviso por los archivos viejos; una condición para O-137-8 (15-nov, 18:27)

**Timonel entregó la fase 1** (`docs/T145-RESULTADOS.md`, en `baystream-t137`, sobre `dae3259`), sin tocar código ni correr Flutter. El paso 0 pasa: la rama trae solo los 35 archivos de T-137, la Release es la `1.0.0+9` con una sola cadena «Firebase C++ 13.13.1», e ISCC es la 7.1.1. Faltan `pub get` y `analyze`, que esperan la luz verde de Carlos.

**Lo que Yov comprobó:**
- **Los tamaños, en la Release 1.0.0:** los cinco `.lib` y `.exp` suman 36 910 272 bytes, 36.9 MB. La cifra de la 10.122, 36.3 MB, estaba mal. La carga baja de 91 114 641 a 54 204 369 bytes, que es la resta exacta.
- **Los dos archivos viejos:** `NOTICES` y `AssetManifest.bin.json` son del 15-oct; `NOTICES.Z` y `AssetManifest.bin`, los que lee Windows según el código de Flutter que citó Timonel, son de la compilación del 4-nov.
- **La ayuda de Inno Setup,** en su versión en línea: `CloseApplications` habla solo del instalador, y `AppMutex` lo revisan el instalador y el desinstalador, pero pide que la app cree el mutex. Coincide con lo que leyó Timonel en la ayuda de la 7.1.1: O-137-8 va con código propio.
- **El criterio de O-137-1,** el mismo instalador desde las dos carpetas, se puede pedir: en la revisión de T-137, dos armados distintos ya dieron el mismo instalador, byte por byte (`b265d0af…`).
- **Las DLL de Visual C++:** Timonel encontró que Windows actualizó las de System32 a la 14.51.36247.0. Con el orden de la 10.122 (la Release, `VC\Redist` y System32 al final) vuelven las del 1.0.0.9, la 14.51.36231.0. La fase 2 lo muestra con las tres huellas en el manifiesto.

**Lo que decidió Carlos:**
1. O-137-6, la opción **A**: los cinco se quitan en el armador, con su lista en `tool/t137_instalador.dart`, y el `.iss` lleva cinco líneas de `[InstallDelete]`, con los nombres exactos y solo en `{app}`, para que instalar encima del 1.0.0.9 también los quite. Yov retira su opción B: con A, la carga, el manifiesto y lo que se instala son una sola lista.
2. O-137-7c: **solo el aviso**. La Release 1.0.0 publicada se sigue empaquetando tal cual. La versión del bloque 1 sale de una compilación limpia (`flutter clean` antes), y el aviso ya no debería aparecer.
3. Su laptop tiene la **MSIX 1.0.0.0**: la aceptación corre como en T-137, y producción tiene que detenerse por la MSIX.

**La condición de Yov para O-137-8:** las rutas se comparan contra la carpeta con su barra final. La carpeta de producción, `%LOCALAPPDATA%\Programs\BayStream`, es el comienzo de la de prueba, `%LOCALAPPDATA%\Programs\BayStream-Prueba-T137`: si se comparan como texto, el desinstalador de producción diría que BayStream está abierta cuando solo lo está la prueba. La aceptación lo prueba con el sustituto en una carpeta hermana que empieza igual (`…\BayStream-Prueba-T137-hermana\`): la desinstalación de la prueba sigue sin cuadro y el sustituto sigue vivo; después, el arnés lo cierra por su Id y borra esa carpeta.

**Sigue la fase 2,** con la luz verde de Carlos para `pub get` y `analyze` cuando no corra otro comando de Flutter (GLM está en la reaceptación 2 de T-144), y Windows en el turno de Timonel, sin GLM en la app.

### 10.131 · El `analyze` de T-145: en `baystream-t137` no puede dar cero en todo el paquete; se cuenta sobre todo el Dart versionado (15-nov, 21:48)

**Timonel se detuvo en el paso 0** (18:31; `build/t145/pub-get-01.log` y `build/t145/analyze-01.log`), como pedía el prompt. `pub get` pasa, con `pubspec.*` intactos, y el `analyze` de todo el paquete da 7 incidencias. Ninguna está en un archivo de T-137 ni de T-145:
- tres son O-126-1, que la 10.118 volvió a anotar como O-143-3: `tool/t124_main.dart` importa `build/t124/entradas/t124_entradas.dart`, la entrada generada de T-124, ignorada por Git, que solo existe en la carpeta del rediseño;
- cuatro están en `build/t137/`, la evidencia local de T-137: dos errores en copias viejas del generador del arte, que importan `../test/support/t117_oficina_support.dart`, y dos avisos en el `pubspec.yaml` del negativo del SDK, sin sus fuentes.

**Fue un error del prompt de Yov** (10.122 y 10.130): pidió `analyze` en cero en todo el paquete en una carpeta donde O-126-1 y la evidencia de `build/` lo impiden.

**Se aprueba la propuesta de Timonel,** que es más estricta que el alcance acotado de T-137:
- copia la entrada de T-124 desde `baystream-rediseno`, que solo lee, a `build/t124/entradas/t124_entradas.dart` de su carpeta, como hizo T-131 para su línea base (10.94). Queda fuera de Git y nunca se agrega;
- el cero se cuenta con `flutter analyze --no-pub lib test tool integration_test`, todo el Dart versionado, al empezar y al cerrar, sin `// ignore:`;
- al cerrar se corre también el de todo el paquete, y el informe declara sus incidencias: solo valen las cuatro de `build/t137/` y las de las copias de `build/t145/`. Ninguna puede estar en un archivo versionado;
- `build/t137/` no se toca: es la evidencia de T-137. O-126-1 se arregla en el bloque 3, con O-143-3.

### 10.132 · T-145 entregada y revisada: falta el recorrido de Carlos y la aceptación de GLM; el almacén de Windows no está donde se esperaba (15-nov, 22:45)

**Timonel entregó la fase 2** (`docs/T145-RESULTADOS.md`, secciones 8 a 17, sobre `dae3259`, sin commit), en 3 h; 4.5 h con la fase 1. Pasaron el arte (las 28 imágenes, con sus huellas de antes), los armados, la copia en CRLF, los negativos y la aceptación por `.bat` y `explorer.exe` (`build/t145/aceptacion-05/`, los ocho pasos). `analyze` del Dart versionado da cero, como pide la 10.131. El instalador de producción pesa 18 488 262 bytes (`e4e7304c…`), contra los 20 211 174 del 1.0.0.9 de T-137.

**Lo que Yov comprobó:**
- **Los archivos:** contra `dae3259`, cambian exactamente cinco (`baystream.iss`, el `manifiesto.json` del arte, `t137_instalador.dart`, `t137_arte_test.dart` y `t137_aceptacion.ps1`), y hay dos nuevos (`tool/t145_copia_crlf.dart` y el informe): las siete rutas del bloque de Git. `lib/`, `test/`, `pubspec.*` y `tool/t93_msix.ps1` no cambian.
- **O-137-8, en el código:** la carpeta se compara con su barra final (`AddBackslash`, la condición de la 10.130) y sin contar `unins*.exe`; los cuadros cancelan por omisión, así que en silencio cancelan; nada cierra la app. La aceptación lo probó con la carpeta hermana: no salió el cuadro.
- **O-137-6:** el armador se detiene si `[InstallDelete]` no es exactamente la lista de excluidos, solo en `{app}` y sin comodines.
- **O-137-7b:** el preprocesador impide el ensayo en producción, y al vencerse el límite solo se termina el PowerShell que lleva en su línea de comandos la ruta única de su resultado.
- **El arnés** solo cierra, por su Id, los procesos que él abrió, y solo borra la carpeta hermana si no tiene otros archivos.

**Una observación nueva, O-145-1 (P3), sin arreglo por ahora:** mientras espera la consulta de la MSIX, el asistente no atiende su ventana. Si la consulta se cuelga justo antes de instalar, Windows puede marcarlo «No responde» durante esos 30 segundos. Solo pasa cuando la consulta falla, y no se copia nada. Va a los límites del informe.

**Lo que tiene que aclarar Carlos:** visto desde fuera del paquete, `%LOCALAPPDATA%\BayStream` no existe, y el 3-nov tenía 592 archivos (10.104 y 10.105). Por eso la huella «igual antes y después» de esta aceptación no protegió nada: en esa ruta no había nada. La copia del 3-nov sigue en `C:\Proyectos\respaldo-almacen-20261103-2103`. Si la carpeta se movió o se borró después, la MSIX 1.0.0.0 guarda lo nuevo dentro de su paquete (`%LOCALAPPDATA%\Packages\gt.cmartinez.baystream_…\LocalCache\Local\BayStream`, 10.37 de `SPRINT-3.md`), y eso se borra al desinstalarla.

**Lo que sigue:**
1. El commit de T-145 en `baystream-t137`, con el bloque del informe.
2. El recorrido corto de Carlos en «BayStream Prueba» (sección 13 del informe), con capturas: anota si «BayStream está abierta» sale antes o después de la confirmación, y cómo se ve.
3. La aceptación de GLM, en `baystream-t137`, cuando termine la reaceptación 2 de T-144. Corre también `-Preparar` del arnés, que Timonel no pudo correr porque PowerShell estaba deshabilitado en su sesión. El prompt está en el documento del proyecto `BayStream_T145_aceptacion_15nov.md`.
4. Después, Carlos mezcla `t137-instalador` en `sprint-4`, y el primer armado desde `baystream-rediseno` comprueba O-137-1 en la carpeta real.

### 10.133 · T-144 aceptada: la reaceptación 2 de GLM pasa; O-144-2, el `analyze` en una copia limpia; Carlos pregunta por Antigravity (16-nov, 21:10)

**GLM terminó la reaceptación 2** (`docs/t144/aceptacion-glm.md`, en `qa-r4`, sobre `d32a6dd`): **PASA**, sin hallazgos nuevos. Fueron unas 5 h de trabajo, del 15-nov a las 17:55 al 16-nov a las 00:55, y más tiempo de reloj por los límites de sesión de su plan.
- El paso 0 pasa: una copia limpia de 839 archivos y la suite en 2221 de 2221, sin omitidas, en una sola corrida.
- **T144-ACC-02 queda cerrado:** en Android, a 360 dp y con letra 1.0, 1.45 y 2.0, la matrícula sale entera en el árbol, en la etiqueta accesible y en las capturas, y la naviera baja de línea solo con 2.0.
- La sonda funcional de la R1 vuelve a pasar sobre la punta nueva, y la de búsqueda da 4 de 4.
- A06 abre con 717 contenedores, los puertos de la 1.5 y GTPBR sin 0/0/0, y registra una carga y una descarga en el namespace `t144acc`, sin nube real.
- El DIM pasa completo: la insignia, la línea de medidas y el BAPLIE de salida, con el grupo idéntico byte por byte.
- La 1.0.0 lee los 4 viajes que guardó la versión nueva sin romperse, y abre el tour sin error.
- Windows y Chrome pasan, con la interfaz 100 % en español. El Honor queda en la lista de la versión (10.126).

**Yov comprobó en `qa-r4`** que ningún archivo versionado cambió: lo único nuevo para Git es el informe.

**O-144-2 (P3), nueva:** en la copia limpia de la punta, `analyze` da 3 avisos `info` (`use_build_context_synchronously`) en `test/t112_localization_test.dart`, líneas 49, 50 y 67; en una variante sale uno más, en `test/t121_estadisticas_test.dart`. En `baystream-rediseno` (Timonel, 15-nov) y en la copia de la R1 (Codex, 11-nov) no salían. Según la bisección de GLM, aparecen cuando la copia trae los dos archivos de `lib/` de la corrección 2, aunque los avisos están en pruebas de T-112 y T-121; GLM lo atribuye a un no determinismo del analizador. No toca T-144, y la suite pasa. **Propuesta de Yov:** al preparar la versión del bloque 1, Timonel ajusta esas dos pruebas para que la regla no se dispare, sin `// ignore:`, y la versión exige `analyze` en cero también en una copia limpia. Va con O-143-3. Decide Carlos.

**El bloque 1:** T-143 y T-144 aceptadas. Falta T-145: el recorrido de Carlos y la aceptación.

**Carlos pregunta por Antigravity** (16-nov, 21:00): lo tiene con varios modelos, y GLM tarda por los límites de su plan. **Propuesta de Yov:** Antigravity puede hacer el mismo trabajo, porque lee el `AGENTS.md` de la carpeta, edita, corre comandos y tiene su propio navegador. Se prueba primero con la aceptación de T-145, con Gemini 4 Carbon en alto, los permisos en «Default» y en «Deny» las escrituras de Git, `git status` y `firebase`. GLM sigue en Max para lo que pide juicio, y en Flash para lo corto y mecánico. Decide Carlos.

**La subida del informe de GLM** necesita un paso más, porque `sprint-4` avanzó con las 10.130 a 10.132: `qa-r4` pasa primero a la punta.

### 10.134 · Antigravity entra a prueba con la aceptación de T-145, con Claude Opus 4.6: Carbon no está en el plan de Carlos (16-nov, 21:25)

**Carlos decidió probar Antigravity** (16-nov, 21:21). Ya lo abrió en `baystream-t137`, rama `t137-instalador`, con los permisos en «Default».

**Los modelos de su cuenta, por su captura:** tiene Gemini 3.8 Flash, Claude Sonnet 4.6, Claude Opus 4.6 y GPT-OSS 120B. Gemini 4 Carbon, Argon e Hydrogen le salen «Unavailable». Esto corrige la 10.133, que proponía Carbon:
- según la tabla de modelos de Antigravity, **Carbon es solo de los planes AI Ultra y Enterprise**: el plan AI Pro no lo trae;
- Argon pide un plan AI Pro de pago, e Hydrogen, según su anuncio, se entrega primero a los planes Pro y Ultra de pago. Que los tres salgan sin acceso coincide con lo que reportan en el foro de Google los planes Pro de estudiante, de prueba o de promoción. Carlos revisa en Google One de qué tipo es el suyo;
- **Claude Opus 4.6, Claude Sonnet 4.6 y GPT-OSS 120B salen de Antigravity el 18-nov:** es el aviso «Notice» del selector.

**Cómo queda:**
- la aceptación de T-145 la hace Antigravity con **Claude Opus 4.6 (Thinking)**, el más capaz de su lista, hoy o mañana, antes del 18-nov. El prompt de la 10.133 no cambia;
- después del 18-nov, si su cuenta solo conserva Gemini 3.8 Flash, Antigravity queda para lo corto y mecánico, y GLM sigue como aceptador, en Max. Si le llegan Argon o Hydrogen, se vuelve a probar.

### 10.135 · La aceptación de T-145 con Antigravity: lo comprobable coincide; faltan los registros de los negativos y el recorrido de Carlos. El banco de la 1.0.0 de GLM dejó dos archivos en el almacén real (16-nov, 23:05)

**Antigravity entregó la aceptación** (`docs/t145/aceptacion-antigravity.md`, en `baystream-t137`, sobre `734f847`): PASA. Empezó hacia las 21:46 con Claude Opus 4.6 y terminó a las 22:56 con Gemini 3.8 Flash.

**Lo que Yov comprobó en la carpeta:**
- los tres instaladores que armó son idénticos a los de Timonel, por su huella: el de prueba (`5ef28b61…`), el de producción (`e4e7304c…`) y el del ensayo (`5e279822…`). El de prueba mide 18 486 858 bytes: el 18 486 844 del informe de Timonel era un error de escritura;
- el armado desde su copia en CRLF da el mismo instalador de prueba;
- la corrida de Windows (`build/t145/aceptacion-antigravity/aceptacion-01/`) trae los ocho pasos en `resultado.json` y las marcas esperadas en los registros: `T145_SIN_PROCESOS` con la carpeta hermana, `T145_DESINSTALAR_CANCELADO` en silencio, `T145_APP_CERRADA` después de Reintentar y `T145_MSIX_TERMINADA` en el ensayo. Corrió sin paquete (identidad 15700), lanzada desde la terminal de Antigravity, que no es una app empaquetada, y no con `explorer.exe`;
- `analyze` del Dart versionado da cero, y ningún archivo versionado cambió: lo único nuevo es su informe.

**Lo que falta para que el dictamen quede firme:**
- **los cuatro negativos no dejaron ningún registro** en la carpeta de evidencia. Tres ya los había acreditado Timonel; el cuarto, el de `[InstallDelete]`, solo consta en el informe. Antigravity los repite con su salida guardada. Yov leyó `_comprobarGuion`: el armador se detiene con ese mensaje;
- las horas del informe (2.0 h) no son las del reloj, y dice «Aceptador: Capitán Codex (Antigravity)»: se corrigen;
- el recorrido de Carlos en «BayStream Prueba».

**Cómo le fue a Antigravity, para decidir si se queda:**
- Claude Opus 4.6 gastó en unos 10 minutos el límite de 5 horas y la mitad del semanal: con el plan de Carlos no alcanza;
- con los permisos en «Default», `flutter analyze` se quedó colgado más de 30 minutos sin escribir nada, y con «Request Review» corre normal. Lo más probable es que el aislamiento de comandos no deje a Flutter escribir en su propia carpeta;
- Gemini 3.8 Flash hizo la aceptación en unos 16 minutos, siguiendo el guion.

**Propuesta de Yov:** Antigravity sirve para las aceptaciones con guion y huellas esperadas, siempre en «Request Review» y con la revisión de Yov contra la carpeta. Lo que pide juicio sigue con GLM en Max y con Timonel. Decide Carlos.

**El almacén real de Windows: de dónde salieron sus dos archivos.** El 15-nov a las 22:24, la aceptación de Timonel vio que `%LOCALAPPDATA%\BayStream` no existía (10.132). Hoy, la de Antigravity lo encontró con dos archivos: `vessel_store\baystream_session.hive`, de 0 bytes, y su `.lock`. Por el código y por las horas, los dejó **el banco de la 1.0.0 de GLM** (`banco_v100.dart`, el 15-nov entre las 23:52 y las 00:02): redirige el plano y la bitácora al namespace `t144acc`, pero no la sesión, y la 1.0.0, con Firebase inicializado, abre `baystream_session` en el almacén por omisión. El informe de GLM dice que el almacén real no se tocó, y no es exacto. Queda como **O-144-3, del instrumental**: no cambia el dictamen de T-144 ni es un defecto del producto. No se perdió nada, porque la carpeta no existía y los dos archivos están vacíos. **Regla para los bancos:** un banco de Windows redirige todos los almacenes, también el de la sesión, y su informe lo comprueba con la huella del almacén real antes y después.

**Lo que sigue:** Antigravity guarda los registros de los negativos y corrige su informe; Carlos hace su recorrido; después van el commit del informe y la mezcla de `t137-instalador` en `sprint-4`. Yov ya simuló la mezcla: entra sin conflictos, y las 20 fuentes del arte que están en `sprint-4` son iguales a las de la rama.

### 10.136 · T-145 aceptada y el instalador entra a `sprint-4`: el bloque 1 queda completo; nace T-146, la 1.0.1 (16-nov, 23:15)

**Antigravity completó su informe** (`2df2423`, en `t137-instalador`): repitió los cuatro negativos con sus registros en `build/t145/aceptacion-antigravity/negativos/` y corrigió las horas y su nombre. Yov comprobó los cuatro registros (salidas 1, 1, 64 y 1, sin carpeta de salida) y que los archivos versionados siguen idénticos a `734f847`. **T-145 queda aceptada.**

**El orden cambia: la mezcla no espera al recorrido de Carlos.** La rama solo trae el instalador, sus herramientas y sus informes (38 rutas, ninguna de `lib/`), pasó la aceptación de Timonel y la de Antigravity, y mezclarla no publica nada. **El recorrido en «BayStream Prueba» queda como condición para publicar la 1.0.1.** Si encuentra algo, se corrige en `sprint-4`.

**Carlos mezcla `t137-instalador` en `sprint-4`** con un commit de mezcla, como T-131 y T-132. Yov la simuló: entra sin conflictos.

**El bloque 1 queda con sus tres tareas aceptadas:** T-143 (10.121), T-144 (10.133) y T-145.

**Nace T-146 · La 1.0.1, la versión del bloque 1** (10.114 y 10.117), con Timonel, en `baystream-rediseno`, en dos fases, como T-144. Prepara la candidata; no publica. Lleva:
- la versión `1.0.1+10` y el MSIX `1.0.1.0`, sin cambiar `pubspec.lock`;
- O-144-2: las dos pruebas ajustadas para que `analyze` dé cero también en una copia limpia, sin `// ignore:`;
- O-144-1: el resaltado de la búsqueda con espacios. Yov propone arreglarlo aquí, y lo decide Carlos al aprobar la propuesta;
- el manual: los pasos que cambian con T-143 y con T-144, y los pies de las figuras 5 y 6;
- el instalador: el primer armado desde `baystream-rediseno`, que comprueba O-137-1 en la carpeta real, y el asistente de la 1.0.1. Si Windows se reparte con la MSIX, con el asistente o con los dos, lo propone Timonel y lo decide Carlos;
- lo que Yov necesita para la lista de publicación de la 1.0.1: los tres clientes juntos, ninguna operación abierta con una fuente 1.5 o con matrículas con espacio (10.123), una compilación limpia (10.130), el Honor (10.126) y la vuelta atrás a la 1.0.0.

Quién la acepta, GLM o Antigravity, lo decide Carlos cuando se entregue. El prompt está en el documento del proyecto `BayStream_T146_la_1.0.1_16nov.md`.

**Siguen pendientes de Carlos:** el recorrido de T-145; dónde van T-115, T-120, RNF-004 y O-134-2 (10.122); si Antigravity se queda como propone la 10.135; dónde viven sus datos de Windows (10.132), y desactivar las cuentas de demostración, que vencían el 14-nov (10.113).

### 10.137 · Las aceptaciones van con GLM 5.3 Flash, en Max; T-146 empezó (16-nov, 23:20)

**Carlos lo decidió** (16-nov, 23:19): las aceptaciones las hace **GLM 5.3 Flash, con el esfuerzo en Max**, porque rinde más dentro de los límites de sesión de su plan. Aclara la 10.129, que trataba «Max» y «Flash» como dos modos: son dos cosas distintas, el modelo (GLM 5.3 o GLM 5.3 Flash) y el esfuerzo (Max).

**Cómo queda:**
- las aceptaciones, con GLM 5.3 Flash en Max. Yov sigue comprobando cada dictamen contra la carpeta, como hizo con Antigravity (10.135), y cada punto pide su evidencia guardada;
- si una aceptación encuentra algo que pide investigar a fondo, esa parte sube a GLM 5.3, en Max;
- Yov propone que Antigravity quede de respaldo para las aceptaciones con guion, con Gemini 3.8 Flash y en «Request Review»;
- Timonel sigue con Claude Opus 5.5, en Alto.

**T-146 empezó:** Carlos corrió la mezcla del instalador (`2ac872b`, con la 10.136 en `d10a83a`) y le pasó el prompt a Timonel.

### 10.138 · T-146, fase 1: la propuesta de Timonel revisada, y lo que Yov propone en sus seis decisiones (17-nov, 00:45)

**Timonel entregó la fase 1** (`docs/T146-RESULTADOS.md`, sobre `1c40d39`) y se detuvo. Trae el paso 0, la propuesta y seis decisiones para Carlos.

**Lo que Yov comprobó en la carpeta:**
- ningún archivo versionado cambió frente a `1c40d39`: lo único nuevo para Git es el informe;
- el asistente de prueba armado desde `baystream-rediseno` da `5ef28b61…`: **O-137-1 queda comprobada en la carpeta real**;
- O-144-2: el oráculo de Timonel (copiar `test/` y `tool/` dentro de `lib/` de una copia) da las cuatro líneas de GLM antes del cambio y cero después. El prototipo solo mueve el uso del contexto a funciones síncronas: quedan las mismas ocho comprobaciones en t112 y las mismas dos en t121, y pasan 95 de 95;
- O-144-1: el filtro ya busca con `numeroDeContenedor(query)`, y el título se resalta con la consulta sin quitarle los espacios. El arreglo es una línea, y una consulta vacía no llega a los resultados (corrección 1 de T-144);
- la versión: fuera de las dos líneas de `pubspec.yaml` no hay otro número que cambiar, y la prueba de T-93 lee la versión de ahí;
- el manual: Yov buscó diez de los textos que cita la tabla y están en el código tal cual, entre ellos «Confirmado», «Publicada y cerrada», «N rechazados: la operación ya estaba cerrada» y, en el desinstalador, «BayStream está abierta»;
- la mezcla del instalador (`2ac872b`) solo trajo `windows/installer/`, `tool/` y `docs/`: Android, la Web y la MSIX no dependen de ella.

**O-146-1, la causa de O-144-2: lo que suma Yov.**
- **La regla no corre en las carpetas de pruebas, y es a propósito.** En el código del SDK de Dart (rama estable), `use_build_context_synchronously` solo se registra `if (!context.isInTestDirectory)`, y carpeta de pruebas es `test`, `integration_test`, `test_driver` o `testing`, directamente bajo la raíz del paquete. Coincide con lo que midió Timonel, y explica por qué su oráculo sirve: `lib/zz_oraculo/test/` no está bajo `<raíz>/test`.
- **Los registros de GLM descartan el SDK, el comando y el contenido.** El 15-nov, entre las 18:16 y las 18:35, con el mismo comando y con t112 y t121 idénticos byte por byte en sus tres copias, la copia de la R1 dio 0 avisos de la regla, la de la R2 dio 3 y la de la bisección, 4.
- Yov descartó en disco un `pubspec.yaml` anidado, `.dart_tool/build` y diferencias de `analysis_options.yaml` o de `package_config.json` entre las tres copias.
- **Hipótesis, sin comprobar:** esos avisos salieron de la caché del analizador, que comparten todos los analizadores de la cuenta. Otro servidor de análisis, el de un editor abierto sobre `baystream-qa-r4`, habría analizado esos archivos como archivos sueltos de la carpeta de fuera, donde no están bajo `<raíz>/test`, y `flutter analyze` habría reutilizado lo guardado. Timonel la prueba en 20 minutos, si le alcanza: analiza la copia de GLM tal cual y con una caché vacía. Si no se confirma, O-146-1 sigue abierta. El arreglo no depende de ella.

**Lo que Yov propone en las seis decisiones.** Decide Carlos: quedan tomadas cuando le pasa la aprobación a Timonel, y si cambia alguna, la siguiente decisión lo dice.
1. **La versión:** `1.0.1+10` y `msix_version: 1.0.1.0`.
2. **O-144-2:** el cambio de las dos pruebas, y `tool/t146_oraculo.dart`. Es una herramienta de T-146, para que quien acepte vea las cuatro líneas antes y cero después; no pasa a ser un criterio nuevo. El criterio sigue siendo `flutter analyze` en cero en todo el paquete.
3. **O-144-1:** se arregla aquí: una línea, seis pruebas, y el manual queda sin excepción.
4. **El manual:** un archivo nuevo, `docs/MANUAL-USUARIO-1.0.1.md`; el de la 1.0.0 no se toca (10.117). Timonel vuelve a tomar las cinco capturas (13, 23, 24, 28 y 41). Con tres condiciones: la portada no lleva fecha de publicación hasta que se publique; el pie de las figuras 1 a 4 dice que son del asistente 1.0.0.9, y lo que no se recorra en esta edición se marca. Carlos autoriza que el bloque de Git lleve el manual y sus capturas, por ruta exacta.
5. **Windows:** la opción C, la MSIX 1.0.1.0 y el asistente 1.0.1.10, de la misma Release. Nadie migra mientras la 10.132 siga abierta. **El recorrido de Carlos (10.136) se hace con el asistente 1.0.1.10 de producción, antes de repartirlo, y pasa a ser condición del asistente, no de toda la versión:** si encuentra algo, Android, la Web y la MSIX salen igual, y el asistente espera.
6. **La lista de publicación,** que escribe Yov:
   - **antes de `flutter clean` se aparta toda la carpeta `build\` de `proyecto-baystream`, no solo `build\t93`.** Timonel avisó que `flutter clean` borra las MSIX de la vuelta atrás. Yov miró la carpeta: tiene 91 entradas, y entre ellas 56 carpetas de evidencia de los Sprints 2 y 3 (`block2` a `block7b`, `t35` a `t122`, `recorrido-clientes`), la Web 1.0.0 y el `.zip` del SDK de C++ 13.13.1. Se renombra entera a `C:\Proyectos\baystream-publicaciones\`, que es instantáneo y no pierde nada, y las vueltas atrás apuntan ahí;
   - las huellas de hoy en `build\t93`: la 1.0.0.0, `BA01DED7…`, y la 0.4.2.0, `D57F8E50…`, iguales a las anotadas. El `BayStream_1.0.1.0.msix` viejo, del 14-oct, es `ABBCD33B…`, y se renombra al apartarlo;
   - **la vuelta de la MSIX sin desinstalar:** el parámetro existe. Según la documentación de Microsoft de `Add-AppxPackage`, `-ForceUpdateFromAnyVersion` fuerza que se instale una versión concreta del paquete aunque ya haya una mayor. La página no dice qué pasa con los datos: la copia de las dos carpetas va primero, y desinstalar y reinstalar queda de respaldo;
   - la vuelta del asistente es desinstalar, que conserva los datos (T-137 y T-145), e instalar el 1.0.0.9. Instalar la versión menor encima queda sin probar, y no hace falta.

**Quedan anotadas:** O-146-1 (P3), con lo de arriba, y O-146-2 (P3): `tool/t93_msix.ps1` trae `-Version 1.0.0.0` por omisión, y la lista pasa `-Version` siempre.

**Lo que sigue:** Carlos aprueba y Timonel hace la fase 2. La acepta GLM 5.3 Flash, en Max (10.137). Yov escribe la lista de publicación de la 1.0.1.

### 10.139 · Carlos aprobó la propuesta de T-146 y Timonel empezó la fase 2; el último `versionCode` de Play es el 9; GLM no corre en un editor (17-nov, 00:55)

**Carlos aprobó la propuesta** (17-nov, 00:49) con las seis decisiones de la 10.138, sin cambios, y le pasó la aprobación a Timonel. La punta es `c777c86` (la 10.138), sobre `15fe1b1` (el informe de la fase 1). Timonel ya empezó la fase 2.

**Play:** Carlos miró en Play Console que el último `versionCode` subido es el **9**. La versión queda en `1.0.1+10`.

**O-146-1: la hipótesis de la 10.138 pierde su fuente más probable.** Carlos mostró dónde corre GLM: en su app de escritorio, con `baystream-qa-r4` como proyecto, en «Full access» y con su propio navegador. No es un editor de tipo VS Code. Yov no sabe si esa app arranca por su cuenta un servidor de análisis de Dart. La sonda de Timonel decide igual, porque compara la copia de GLM con la caché de siempre y con una vacía, la haya llenado quien la haya llenado. Si no llega a hacerla o no confirma nada, O-146-1 sigue abierta, y el arreglo no depende de ella.

### 10.140 · El tablero al 17-nov: 29 de 33 tareas terminadas y T-146 en curso; al armarlo aparece la pista de dónde están los datos de Windows (17-nov, 01:15)

**Carlos pidió ver el tablero** (17-nov, 00:57). Yov lo puso al día y lo volvió a publicar en el mismo enlace; su generador, `claude/herramientas/build_kanban_s4.py`, sigue en el proyecto de Yov. El anterior era del 11-nov (10.122).

**Cómo está el sprint:**
- de las 33 tareas (T-114 a T-146) hay **29 terminadas**. Desde el 11-nov entraron T-144 y T-145, y el bloque 1 quedó completo el 16-nov;
- **en curso, una:** T-146, la 1.0.1, con Timonel, en la fase 2;
- **siguiente,** lo que falta para publicar la 1.0.1: la aceptación con GLM 5.3 Flash en Max, la lista de publicación y el recorrido de Carlos con el asistente 1.0.1.10;
- **por hacer,** sin cambios: los bloques 2, 3 y 4, T-87 en espera y los cuatro pendientes sin bloque (T-115, T-120, RNF-004 y O-134-2), que siguen esperando la decisión de Carlos (10.122);
- la suite está en 2221 pruebas y `analyze`, en cero.

**Lo que encontró al armarlo: dónde están, muy probablemente, los datos de Windows (10.132).** El tablero del 11-nov traía entre lo pendiente «devolver el almacén de Windows desde `BayStream_respaldo_*`» (10.114). Viene de la preparación de la presentación: `BayStream_almacen_limpio.bat`, que está en el escritorio desde el 6-nov, cierra la app y renombra `%LOCALAPPDATA%\BayStream` y la carpeta del paquete (`%LOCALAPPDATA%\Packages\gt.cmartinez.baystream_*\LocalCache\Local\BayStream`) a `BayStream_respaldo_<número>`. No borra nada. Yov leyó hoy el `.bat`.
- Si Carlos lo corrió antes del 7-nov, explica lo que vio la 10.132: el 15-nov, `%LOCALAPPDATA%\BayStream` no existía.
- **Lo de antes del 6-nov** (los 592 archivos del 3-nov y lo que siguió) estaría en `%LOCALAPPDATA%\BayStream_respaldo_<número>` y, si la había, en la carpeta hermana dentro del paquete.
- **Lo de después** (de la demostración del 7-nov en adelante) lo habría guardado la MSIX dentro de su paquete, porque la carpeta de fuera ya no existía (10.37 de `SPRINT-3.md`). **Eso es lo que se borra si se desinstala la MSIX.**
- **Falta que Carlos lo confirme** en el Explorador, en `%LOCALAPPDATA%`: Yov no ve esa carpeta desde su sesión. La lista de publicación de la 1.0.1 copia las dos carpetas vivas y anota también las `BayStream_respaldo_*`.

### 10.141 · T-146 entregada y revisada: la candidata 1.0.1 pasa a la aceptación de GLM 5.3 Flash; O-146-1 es la caché del analizador (17-nov, 01:25)

**Timonel entregó la fase 2** (`docs/T146-RESULTADOS.md`, secciones 6 a 9, sin commit), en unos 25 minutos; 45 con la fase 1. La suite da 2227 de 2227 en una sola corrida, sin omitidas, y `analyze` da cero en la carpeta y en una copia limpia. No compiló ninguna Release ni publicó.

**Lo que Yov comprobó contra la carpeta:**
- **los archivos:** frente a `f50368a` cambian exactamente seis y hay nueve nuevos, las 15 rutas del bloque de Git. `pubspec.lock`, `lib/main.dart`, los congelados, el manual de la 1.0.0, `tool/t93_msix.ps1` y `windows/installer/` no cambian;
- **el código:** `pubspec.yaml` cambia solo las dos líneas de la versión; el buscador, una línea y su comentario; t112 y t121 son idénticos al prototipo aprobado, por su huella; `DESIGN.md` suma una frase en 17.3. Ningún `// ignore:`;
- **las pruebas del resaltado:** son las seis de la propuesta, con el espacio duro de verdad en la cuarta. Contra el buscador de `1c40d39` fallan justo la 1, la 3 y la 4;
- **los registros:** la suite termina en `+2227: All tests passed!`, sin omitidas ni fallidas, y empezó después del último cambio de `lib/` y de `test/`. La copia limpia se analizó con los mismos siete archivos de la carpeta, por su huella;
- **el oráculo:** Yov leyó `tool/t146_oraculo.dart`. Se niega a una copia dentro del repositorio y a escribir fuera de `build/t146`, y borra lo que copió. Da las cuatro líneas de GLM en `1c40d39` y cero en la punta;
- **el manual:** las 46 figuras existen y van numeradas del 1 al 46; la portada no lleva fecha; las figuras 1 a 4 llevan su nota; 2.1 trae la opción C, y lo no recorrido está marcado. Los cambios son los de la tabla aprobada;
- **las seis figuras, una por una:** la 13, la 23 y la 24 dicen «Confirmado»; la 23, «Peso total» y «Lleno»; la 28, «Publicada»; la 41 y la 42, «Publicada y cerrada» y «Al día · operación cerrada». Solo traen datos de BUQUE MANUAL, y los registros del banco solo nombran `127.0.0.1`.

**O-146-1 queda explicada: es la caché del analizador.** En la copia de GLM, `flutter analyze --no-pub` sigue dando los 3 avisos; `dart analyze --cache` con una carpeta nueva da cero, y con la caché de siempre, otra vez 3. La copia de GLM no cambió. La regla no corre en las carpetas de pruebas (10.138), así que esos avisos estaban guardados. **Queda sin saber quién los guardó** (10.139). **Regla para las aceptaciones:** si `analyze` marca en una copia limpia algo que no marca en la carpeta de trabajo, se repite con `dart analyze --cache` en una carpeta nueva antes de investigar más, y se guardan los dos registros.

**Para la lista de publicación (6.5 del informe):** CMake solo baja el `.zip` del SDK de C++ si no está en `build\windows\x64\`, y no comprueba su huella. Copiarlo de vuelta ahorra la descarga de 920 MB; la extracción de 8.5 GB, no. Su huella de hoy es `061508de…` (963 835 368 bytes). `extracted` no se copia: es la trampa de la 10.99.

**Una observación nueva, O-146-3 (P3), del manual:** las figuras 41 y 42 salieron de un recorrido más corto que el de la 1.0.0 y dicen «Fuentes: llegada»; en el relato del manual, al cerrar, la operación ya tiene la carga y el listado. La 41 no hacía falta retomarla: esa pantalla no cambió, y la píldora «Cerrada» de la cabecera no sale en ninguna figura. No bloquea: Yov le suma una línea al pie de las dos cuando ponga la fecha de la portada, al publicar.

**Lo que no se hizo, y queda dicho en el informe:** el aviso del cierre en el muelle no quedó en figura y va marcado «(no recorrido en esta edición)», y el resaltado no se miró en un cliente: lo mira quien acepte.

**Lo que sigue:**
1. El commit de T-146, con el bloque del informe, y el de esta decisión.
2. `baystream-qa-r4` pasa a la punta. Yov comprobó que no tiene nada modificado ni nada sin seguir que choque.
3. **La aceptación, con GLM 5.3 Flash en Max** (10.137): la sección 7 del informe, más el resaltado a la vista en la Web del banco. En `baystream-qa-r4`, el cero de `analyze` se cuenta sobre el Dart versionado, como en la 10.131, porque su `build/` guarda las copias de las aceptaciones anteriores; el de todo el paquete se pide en la copia limpia. El prompt está en el documento del proyecto `BayStream_T146_aceptacion_17nov.md`.
4. La lista de publicación de la 1.0.1, que Yov cierra con el dictamen, porque lleva el commit aceptado.

En `%TEMP%\t146-cache-vacia-0108` queda la caché vacía de la sonda: la puede borrar Carlos.

### 10.142 · T-146 aceptada: GLM 5.3 Flash dice PASA y Yov lo comprobó contra la carpeta; la lista de publicación de la 1.0.1 (17-nov, 11:50)

**GLM 5.3 Flash, en Max, aceptó T-146** (`docs/t146/aceptacion-glm.md`, en `baystream-qa-r4`, sobre `268e731`): **PASA, sin hallazgos nuevos**, en 25 minutos de reloj (17-nov, de 08:49 a 09:14).

**Lo que Yov comprobó contra la carpeta:**
- `baystream-qa-r4` sigue idéntica a `268e731`: lo único nuevo para Git es el informe;
- la suite termina en `+2227: All tests passed!`, sin omitidas ni fallidas, en una copia limpia;
- `analyze` da «No issues found!» en la copia limpia, con todo el paquete, y en el Dart versionado de la carpeta (10.131). No hizo falta repetir con `dart analyze --cache`;
- el oráculo da las cuatro líneas en `1c40d39` (t112, 49:35, 50:47 y 67:7; t121, 574:14) y cero en la punta;
- las seis pruebas del resaltado, contra el buscador de `1c40d39`: pasan tres y fallan la 1, la 3 y la 4;
- las huellas de los siete archivos de código son las que Yov había tomado (10.141);
- las dos capturas del banco Web, vistas: con «mnlu 000010 7», `MNLU0000107` sale entero resaltado; con «ushou», se resalta el puerto en «POD: USHOU» y la matrícula no. La página solo habló con `127.0.0.1:5939`;
- el manual: las 46 rutas de imagen existen, la portada no lleva fecha y las seis figuras nuevas tienen las huellas del informe; el de la 1.0.0 no cambió;
- el asistente de prueba que armó es el mismo, `5ef28b61…`.

**T-146 queda aceptada, y la candidata 1.0.1 es `834af36`.**

**O-146-1 queda cerrada como explicada.** La aceptación guardó los procesos al empezar y al terminar, y no había ningún servidor de análisis de Dart. Sigue sin saberse quién guardó aquellos avisos en la caché; la regla de la 10.141 se queda.

**Dos notas del instrumental,** que no cambian el dictamen: el perfil de Chrome del banco traía guardada la operación M100, y el primer intento abrió esa en vez del previo; y dos clics cayeron bajo el pliegue de la página. **Regla para las aceptaciones con un banco Web:** el banco empieza con un perfil de navegador nuevo, y el informe lo dice.

**Una observación nueva, O-146-4 (P3), del manual.** La encontró Yov al escribir la lista: en 3.3 y en 3.6, el manual de la 1.0.1 todavía dice «abre publicado sin previo» y «en el plano publicado», y desde T-143 la cabecera de ese plano dice «Confirmado». No estaba en la tabla de cambios de la propuesta, y no lo vieron ni la revisión de Yov ni la aceptación. No bloquea: Yov cambia las dos frases al publicar, cuando ponga la fecha de la portada y la línea de O-146-3.

**La lista de publicación de la 1.0.1 está en `docs/piloto/PUBLICACION-1.0.1.md`.** Parte de 1.6 del informe de T-146, de la lista de la 0.4.2 y de la publicación de la 1.0.0 (10.102 y 10.105). Lo que Yov comprobó para escribirla:
- **la mezcla,** simulada sobre `8f2505e`: entra sin conflictos, con 164 archivos, y el árbol que queda es el de `sprint-4`. En `proyecto-baystream`, los cinco documentos modificados de Carlos no cambian con ella, y ninguno de sus 60 archivos sin seguimiento choca. La guardia compara el código con `268e731`;
- **lo que entra a las compilaciones:** entre `v1.0.0` y la punta no cambian `pubspec.lock`, `assets/`, `android/`, `web/` ni `windows/` (fuera de `windows/installer/`), y `pubspec.yaml` solo cambia las dos líneas de la versión;
- **`build\` se aparta entera** a `C:\Proyectos\baystream-publicaciones\build-hasta-1.0.0` (precisa la 10.138, que solo nombraba la carpeta de arriba), y después va `flutter clean`. Ahí quedan las MSIX de la vuelta atrás y una copia de la Web 1.0.0 publicada: sus tres huellas en disco son las de la 10.115;
- **el `.zip` del SDK de C++:** su huella, calculada hoy, sigue siendo `061508de…`. El bloque la comprueba antes de copiarlo de vuelta;
- **la carga del asistente serán 25 archivos, no 27.** El 27 de 1.5 del informe es la carga del 1.0.0.9 de producción, que lleva los dos archivos viejos. La Release de la 1.0.0 trae 29 archivos; sin los dos viejos quedan 27; menos los 5 excluidos, más las tres DLL de Visual C++, 25. Es una cuenta de Yov, sin medir: la lista no se detiene por ella. Se detiene por la versión, por el SDK dentro del `.exe`, por los cinco excluidos y por cualquier aviso del armado;
- **los datos de Windows:** un bloque que solo lee dice qué carpetas `BayStream*` hay fuera y dentro del paquete, con sus archivos y su último cambio. Es lo que faltaba de la 10.132. La copia de antes de instalar cubre las dos carpetas vivas;
- **el registro:** los bloques anotan las huellas, los tamaños y las horas en `build\t146\publicacion\registro.txt` de `baystream-rediseno`, fuera de Git, y Yov lo lee al final;
- **la prueba corta** usa el viaje S101. Las copias están en el escritorio de Carlos, en `BayStream_1.0.1_prueba_corta`: `S101_LLEGADA.edi` (`8762E850…`), `S101N_CARGA.edi` (`48747ABE…`) y `T100_LISTADO.xlsx` (`FEB12A90…`). Salen de los sintéticos de T-100 cambiando solo el viaje en `TDT`. Sus pasos 11 y 12, el aviso del cierre y el rechazo en el muelle, son los que el manual marca «(no recorrido en esta edición)»;
- **la vuelta de la MSIX** con `-ForceUpdateFromAnyVersion` va escrita y **sin probar**. Si no instala, no se desinstala nada sin Yov: desinstalar borra los datos que vivan dentro del paquete.

**Cómo se comprobaron los bloques de la lista.** Yov cotejó cada comando con su script (`tool/t93_msix.ps1`, `tool/t136_sdk_firebase.ps1`, `tool/t137_instalador.dart`, `tool/t92_verify.dart` y `tool/t113_reglas.mjs`), con el manifiesto del asistente 1.0.0.9 de producción, con el `.exe` y la Web de la 1.0.0 y con los textos del código de la punta. **No los corrió:** su sesión no tiene PowerShell. Revisó su estructura con una gramática de PowerShell, que no es el analizador de Windows. Si Carlos quiere una segunda comprobación, GLM los pasa por el analizador de PowerShell, sin ejecutarlos, antes de publicar.

**Lo que sigue:**
1. Carlos: el commit del informe de GLM, desde `baystream-qa-r4`, y el de esta decisión con la lista, en `baystream-rediseno`.
2. La publicación, con la lista. Lo primero es su bloque 0.6, que solo lee.
3. Yov anota la publicación en la decisión siguiente, pone la fecha en el manual y actualiza el tablero.

**Siguen pendientes de Carlos:** el recorrido del asistente, que ahora es la sección 7 de la lista; dónde van T-115, T-120, RNF-004 y O-134-2 (10.122); si Antigravity queda de respaldo (10.137), y desactivar las cuentas de demostración, que vencían el 14-nov (10.113).

### 10.143 · La lista de publicación, comprobada por GLM en el analizador de Windows sin ejecutarla: se puede usar (17-nov, 12:20)

**Carlos corrió el bloque de Git de la 10.142** (`b0d54bd`, el informe de GLM, y `07ac142`, la decisión con la lista) **y le pasó a GLM la comprobación opcional** (17-nov, 12:06). La evidencia está en `build/t146/glm/lista/` de `baystream-qa-r4`, fuera de Git; no hay informe versionado.

**Lo que hizo GLM 5.3 Flash:**
- sacó los 12 bloques de la lista a un `.ps1` cada uno y los pasó por el analizador de Windows PowerShell 5.1 (`Parser::ParseFile`), sin ejecutarlos: **cero errores de sintaxis en los 12**. En esa máquina no hay `pwsh` 7 ni `Invoke-ScriptAnalyzer`;
- hizo tres lecturas, que no cambian nada: `Add-AppxPackage` tiene `-ForceUpdateFromAnyVersion`; las líneas de 4.1 que miran el `.exe`, sobre la Release de la 1.0.0, dan 1.0.0.9, 1.0.0+9 y una sola `Firebase C++ 13.13.1`; las de 4.2 que leen el manifiesto, sobre el del asistente 1.0.0.9 de producción, dan producción, publicable, 5 excluidos, 27 archivos, 1 aviso y la huella del instalador igual a la del manifiesto;
- leyó los bloques buscando errores de lógica y no encontró nada que bloquee.

**Lo que Yov comprobó contra la carpeta:**
- los 12 `.ps1` son iguales, carácter por carácter, a los 12 bloques de la lista. Solo cambian el BOM, el fin de línea y la sangría de los dos que van dentro de una viñeta;
- `parsear.ps1` solo analiza, y `lecturas.ps1` usa las mismas líneas de los bloques y solo lee;
- `baystream-qa-r4` sigue idéntica a `b0d54bd`, y la lista y `SPRINT-4.md` de GitHub son los del disco.

**Con esto, lo que la 10.142 dejaba sin comprobar queda así:** la sintaxis de los 12 bloques pasó por el analizador de la máquina que los va a ejecutar, y las líneas nuevas de 4.1 y de 4.2 corrieron de verdad sobre el `.exe` y el manifiesto de la 1.0.0. **Sigue sin probarse** lo que solo se prueba publicando, y la vuelta de la MSIX: el parámetro existe en este Windows, pero nadie la ha corrido.

**Dos observaciones de GLM, P3, que no cambian la lista:**
- **O-146-5.** Las guardias con `$LASTEXITCODE` heredan el valor anterior si el ejecutable no existe, porque PowerShell no lo actualiza. Yov siguió cada caso. Todos los ejecutables de la lista se usaron ya desde la consola de Carlos en las publicaciones anteriores, y, si faltara uno, lo detiene la comprobación siguiente. El peor caso es `firebase`: 5.1 anotaría «Web publicada» sin haber publicado, y 5.2 se detiene porque `version.json` en vivo sigue en la 1.0.0. **Para la próxima lista:** cada bloque comprueba al empezar que sus herramientas están en el PATH.
- **O-146-6.** En 5.1, la guardia del destino de Hosting compara una ruta fija consigo misma y nunca falla. Viene tal cual del bloque de la 0.4.2 y de la 1.0.0. No estorba: el borrado que protege va sobre esa misma ruta fija.

**La lista queda como está** (`b1ffd052…`, la de `07ac142`) **y se puede usar.** Esta decisión no lleva commit propio: va con el de la publicación, para que 0.1 de la lista siga diciendo la verdad.

**Lo que sigue:** la publicación. Carlos empieza por 0.2 de la lista; 0.1 ya está.

### 10.144 · La 1.0.1, publicada en los tres clientes, con la prueba corta del viaje S101; el manual ya lleva su fecha (17-nov, 16:30)

**Carlos publicó la 1.0.1 esta tarde, con la lista** (`docs/piloto/PUBLICACION-1.0.1.md`, la de `07ac142`). Fue tramo por tramo: Yov revisó lo que dejó cada bloque antes de pasarle el siguiente. Las huellas, los tamaños y las horas están en `build\t146\publicacion\registro.txt` de `baystream-rediseno`, fuera de Git.
- **Antes de empezar:** el último `versionCode` de Play era el 9, y nadie tocó las reglas en la consola desde el 4-nov, así que el cotejo de 0.4 se saltó, como permite la lista. La única operación abierta era BUQUE GOLF · VIAJE007A · GTSTC, la de la presentación: viene de BAPLIE 2.2 y 2.0 y no trae matrículas con espacio (10.123). Se queda abierta.
- **La mezcla (14:28):** `master` en `37be8a5`, «Sprint 4: la 1.0.1, mezcla de sprint-4 a master», de `8f2505e` y `07ac142`, con la etiqueta anotada `v1.0.1`. Su árbol es el de `sprint-4`, y la guardia comprobó que el código es el de `268e731`, el que aceptó GLM.
- **`build\`, apartada (15:09)** en `C:\Proyectos\baystream-publicaciones\build-hasta-1.0.0`, con las MSIX 1.0.0.0 y 0.4.2.0 en sus huellas. Después, `flutter clean` y el `.zip` del SDK 13.13.1, de vuelta.
- **Android, primero (15:12):** el AAB 1.0.1 (10), de 54 026 115 bytes (`5045CAB5C73F7C7E0657D42AFABA0F0D1632FBDBF2D4FB0E5D0A444F35FBC595`), en la prueba interna de Play: «10 (1.0.1) · Disponible para testers internos», 17-nov, 15:17.
- **Windows, la Release y la MSIX (15:22):** la Release 1.0.1.10 (`1.0.1+10`), con Firebase C++ 13.13.1 pedido, extraído y dentro del `.exe`. `BayStream_1.0.1.0.msix`, de 26 724 772 bytes (`CBB75D003742F025DEE662CF7C1605AD474818B09C6AABDD63D2A2C541222DCE`), con la firma válida de la huella `60BEF8F4…`.
- **Windows, el asistente (15:40):** `BayStream_Setup_1.0.1.10.exe`, de 18 447 801 bytes (`D9174A1D9B95FDB194AEF99AFF39C5E051B9DC68F0B61B16D261F3B507B808AA`), de la misma Release. Su manifiesto dice producción, publicable, 24 archivos, 5 excluidos y ningún aviso; va sin firma de código, como el 1.0.0.9. Está en `C:\Users\Public\BayStream-1.0.1` y **no se reparte hasta que pase el recorrido** (sección 7 de la lista).
- **Windows, la laptop (15:43):** la copia de las dos carpetas vivas (2 y 14 archivos), en `C:\Proyectos\respaldo-almacen-20261117-1543`, y la MSIX 1.0.1.0, instalada encima de la 1.0.0.0. Al abrir, seguían ahí los cinco recientes, el perfil guardado y la sesión de oficina, con «Cuenta autorizada»; el plano de BUQUE GOLF abrió con «Publicada» y «Al día».
- **La Web, al final (15:46):** la 1.0.1 (10), con `t92_verify` aprobado (57 archivos), publicada solo a Hosting. En vivo, las cinco cabeceras de T-142 y un solo HSTS, en `/` y en `/privacidad.html`, y `version.json` dice 1.0.1 (10). En incógnito, la cuenta de oficina entra con «Cuenta autorizada». Sus huellas, anotadas antes de publicar (10.115):
  - `version.json`: `F845ED7F3906BD01A95F013616ADA4D122A7069663BB27F08099550FB837E410`;
  - `main.dart.js`: `812F236D9576BE2314AA8FB055C42FA8988FE6A73D2C852F1CB8AF996405BA58`;
  - `flutter_bootstrap.js`: `F7A8C04FCEF9B49D22A1A446F2AD947DFAE22D4395F7B3BF00CE50B2B131585A`.

**Lo que Yov comprobó desde el equipo,** entre las 16:17 y las 16:25:
- en GitHub, `master`, la etiqueta y el árbol;
- en `proyecto-baystream\build`, el AAB, la MSIX y el asistente tienen el tamaño y la huella del registro, y los dos `.sha256` coinciden. La Release tiene 26 archivos, y `build\web`, 57;
- **las tres huellas de la Web en vivo son las del registro,** y `version.json` dice 1.0.1 (10).

**La prueba corta pasó completa** (Carlos, 16:10), contra Firebase de verdad, con la operación de prueba BUQUE MANUAL · S101 · GTSTC. Los pasos 1 a 5, Yov los vio en las capturas de Carlos; del 6 al 13, Carlos dijo que todos salieron como dice la lista:
- «Confirmado» antes de la nube y «Publicada» después (T-143);
- unirse y descargar desde el Honor, agregar el plan S101N y cargar desde el Honor, e importar el listado;
- la búsqueda con espacios (T-146) y el detalle con la letra del teléfono al máximo que dan sus ajustes (T-144). El tamaño de letra no quedó anotado;
- «Volver al inicio» y reabrir desde «Recientes»;
- el cierre al primer intento, con «Cerrada» en la cabecera, y la S101 fuera de las abiertas en la Web;
- **en el Honor, el aviso del cierre y el rechazo de lo registrado después.** Es la primera vez que se ven en el teléfono de verdad: son los que el manual marca «(no recorrido en esta edición)». El aviso solo existe en la 1.0.1, así que el Honor ya la tenía.

**Dónde viven los datos de Windows de Carlos** (bloque 0.6, a las 14:12). Era lo pendiente de la 10.132 y la 10.140:
- **dentro del paquete de la MSIX,** en `%LOCALAPPDATA%\Packages\gt.cmartinez.baystream_bq33510ehc1x4\LocalCache\Local\BayStream`: 14 archivos, 1 138 950 bytes. **Es el almacén vivo desde el 7-nov.** A su lado hay 12 carpetas `BayStream_respaldo_<número>`, de 14 archivos cada una, del 6-nov a las 17:28 al 7-nov a las 13:25: los ensayos de `BayStream_almacen_limpio.bat`;
- **fuera,** `%LOCALAPPDATA%\BayStream_respaldo_11283`: 592 archivos, 39 608 863 bytes, con el último cambio el 6-nov a las 00:27. Es el almacén real hasta que se apartó para la presentación, y la app no lo usa desde entonces;
- **fuera,** `%LOCALAPPDATA%\BayStream`: 2 archivos, 18 bytes, del 16-nov a las 00:01, del banco de GLM (10.135). No estorbaron: con esa carpeta ahí, la MSIX siguió usando la del paquete.

**Actualizar la MSIX encima conserva esos datos; desinstalarla los borra,** con los 12 respaldos. Pasar la laptop al asistente sigue siendo un paso aparte, y ahora se sabe qué hay que copiar antes. Los viajes y los perfiles de antes del 6-nov no están en la app: están en `BayStream_respaldo_11283`. Traerlos de vuelta, si Carlos los quiere, también es un paso aparte.

**Lo que la lista decía y no era.** No detuvo nada:
- **la mezcla trajo 166 archivos,** no los 164 de la 10.142;
- **la Release limpia tiene 26 archivos, y la carga del asistente, 24,** no 25. La Release de la 1.0.0 arrastraba tres archivos viejos, no dos. El tercero es `native_assets.json`, en la raíz, y viajó en el asistente 1.0.0.9. La app trabaja sin él: la MSIX sale de esa misma Release. El registro dice «se esperan 25» porque el bloque lo traía escrito. **O-146-7 (P3):** el aviso de archivos viejos de `tool/t137_instalador.dart` solo mira `data/flutter_assets`. Con `build\` apartada y `flutter clean` en cada publicación (10.138), no se repite;
- **el paso 6 de la prueba corta** no dice que «Listado de la agencia» solo sale con el plan de carga abierto (T-73). Carlos había reabierto el plano de llegada; con «Abrir plan de carga», en «Nube y cuenta», salió.

**El manual de la 1.0.1 ya lleva su fecha** (`docs/MANUAL-USUARIO-1.0.1.md`, `c39f22fb…`). Yov hizo los tres cambios anunciados, y ninguno más:
- la portada dice «publicada el 17 de noviembre de 2026 en los tres clientes»;
- **O-146-3, cerrada:** los pies de las figuras 41 y 42 dicen que la captura es de un recorrido más corto, con solo el plano de llegada, y el de la 41, que la píldora «Cerrada» no sale en ninguna figura. La línea que cita, «Fuentes: llegada · carga · listado r1», es la de la figura 41 de la 1.0.0;
- **O-146-4, cerrada:** en 3.3, «abre confirmado sin previo», y en 3.6, «en el plano confirmado». El nombre de la regla, «La regla de publicación directa», se queda: es el de `DESIGN.md` 7.2.

Las 46 rutas de imagen siguen existiendo. La marca «(no recorrido en esta edición)» del aviso del cierre y del rechazo se queda, porque el recorrido del manual no los vio. Se puede quitar en la próxima edición, con lo que Carlos vio en el Honor.

**Para volver a la 1.0.0:** la sección 9 de la lista. Las MSIX 1.0.0.0 (`BA01DED7…`) y 0.4.2.0 (`D57F8E50…`) están en `build-hasta-1.0.0`. La vuelta de la MSIX sigue sin probar (10.143).

**Lo que sigue:**
1. Carlos: el recorrido del asistente en «BayStream Prueba», que ya empezó. Su resultado va en la 10.145, y con él se sabe si el asistente 1.0.1.10 se reparte.
2. Carlos: el commit de esta decisión, con la 10.143 y el manual, en `baystream-rediseno`.
3. Yov: el tablero.

**Siguen pendientes de Carlos:** dónde van T-115, T-120, RNF-004 y O-134-2 (10.122); si Antigravity queda de respaldo (10.137), y desactivar las cuentas de demostración, que vencían el 14-nov (10.113).

### 10.145 · El asistente 1.0.1.10 pasa su recorrido en «BayStream Prueba» y se puede repartir (17-nov, 21:10)

**Carlos hizo el recorrido de la sección 7 de la lista** en la cuenta estándar «BayStream Prueba», sin la MSIX, el 17-nov hacia las 20:52, y dijo que todos los pasos salieron como estaba previsto (20:56). Mandó siete fotos de la pantalla. Yov las revisó una por una y las guardó, con un índice, en `build\t146\publicacion\recorrido-asistente\` de `baystream-rediseno`, fuera de Git:
- **el 1.0.1.10, instalado encima del 1.0.0.9:** Aplicaciones dice «BayStream · 1.0.1.10 · Carlos Martínez · 17/11/2026»;
- **la carpeta de la aplicación,** `%LOCALAPPDATA%\Programs\BayStream`, con 9 elementos: ya no están `baystream.lib`, `baystream.exp` ni los tres `*_plugin.lib` que traía el 1.0.0.9 (O-137-6, de T-145);
- **BayStream abre** desde Inicio en esa cuenta, sin sesión y sin datos: «Todavía no hay viajes guardados en este dispositivo.» y «Perfiles guardados (0)»;
- **al desinstalar con BayStream abierta** sale «BayStream está abierta», con «Reintentar» y «Cancelar» (O-137-8, de T-145). **Sale antes de la confirmación,** por el orden de las fotos;
- **la confirmación** dice «¿Seguro que quieres desinstalar BayStream? Tus datos en %LOCALAPPDATA%\BayStream se conservan.» (O-137-4);
- **el final:** «BayStream se desinstaló correctamente. Tus datos permanecen en %LOCALAPPDATA%\BayStream. El desinstalador no los borra.» Es el mensaje de cuando el desinstalador quitó todo lo suyo, no el de «Windows no pudo quitar algunos archivos».

De lo que no tiene foto vale lo que dijo Carlos: las páginas del asistente, «Reintentar» con la app todavía abierta, la carpeta ya borrada y la instalación del final, que deja la cuenta en la 1.0.1.10.

**Con esto, el asistente 1.0.1.10 se puede repartir,** con su `.sha256` y su manifiesto: `BayStream_Setup_1.0.1.10.exe` (`D9174A1D…08AA`, 10.144), en `C:\Users\Public\BayStream-1.0.1` y en `build\t137\v1.0.1\` de `proyecto-baystream`. Era la condición del asistente, no de la versión (10.138). Va sin firma de código, así que SmartScreen puede avisar al descargarlo. **La 1.0.1 queda completa en los tres clientes,** y T-146, cerrada.

**Una observación nueva, O-146-8 (P3).** En la foto de la carpeta sigue `native_assets.json`, del 26-oct: es el archivo viejo que traía el 1.0.0.9 (O-146-7). El 1.0.1.10 ya no lo lleva, pero instalar encima no borra lo que la versión nueva dejó de traer: `[InstallDelete]` solo nombra los cinco archivos de T-145. Lo mismo tiene que pasar con `AssetManifest.bin.json` y `NOTICES`, en `data\flutter_assets`, que la foto no muestra. No hace daño:
- BayStream abrió con el archivo ahí;
- al desinstalar se va: Inno anota la instalación nueva en el mismo registro de desinstalación (`UninstallLogMode=append`, el valor por omisión, y el `.iss` no lo cambia), así que también quita lo que solo instaló la versión anterior. Carlos no reportó que quedara nada;
- solo le pasa a un equipo que ya tuviera el 1.0.0.9 del asistente.

**Para el próximo asistente:** sumar esos tres nombres a `[InstallDelete]`, o sacar esa lista de comparar el manifiesto anterior con la carga nueva.

**Lo que sigue:**
1. Carlos: un solo commit con las decisiones 10.143 a 10.145 y el manual. En GitHub, `sprint-4` sigue en `07ac142`.
2. La laptop de Carlos sigue con la MSIX 1.0.1.0. Pasarla al asistente es un paso aparte (10.144).
3. El bloque 2, RF-018 y RF-035, cuando Carlos decida dónde van T-115, T-120, RNF-004 y O-134-2 (10.122).

El tablero queda al día con esta decisión.

**Siguen pendientes de Carlos:** si Antigravity queda de respaldo (10.137), y desactivar las cuentas de demostración, que vencían el 14-nov (10.113).

### 10.146 · Carlos aprueba dónde van los cuatro pendientes sin bloque; el bloque 2 abre con T-120 (17-nov, 21:25)

**Carlos corrió el bloque de Git de la 10.145** (`9364d1c`, «Sprint 4: decisiones 10.143 a 10.145, la 1.0.1 publicada con su manual y el asistente recorrido», 21:04). Yov comprobó en GitHub que `SPRINT-4.md` y el manual son los del disco.

**Carlos aprobó toda la propuesta de la 10.122** (17-nov, 21:08):
- **T-120, filtrar por destino en la Lista, va al bloque 2, junto con RF-018,** la búsqueda por tipo de carga especial: son las mismas pantallas, la Lista y el buscador. Trae lo que se le había dejado: O-119-1 y O-128-4, del pellizco (10.82 y 10.83), y O1, O2 y el arrastre entre dos monitores, de la entrega 1 (10.46);
- **T-115, los colores de puerto que asigna la oficina, va al bloque 2, junto con RF-035,** el rol de administrador: los dos tocan `data/` y las reglas de Firestore (10.6), que así se diseñan y se publican una sola vez;
- **O-134-2, el banco de Android que llegue al emulador, va al bloque 3;**
- **RNF-004 va al frente del doble factor, con T141-03.** Lo que le falta es medir: instrumentar el tráfico para acreditar el «cero tráfico» y verificar en producción el registro de auditoría (H-06). Ese frente cambia la sesión y el almacén, así que se mide una sola vez, al final. Mientras tanto sigue declarado como limitación, como en los documentos del 7-nov.

**El bloque 2 queda en dos tareas, en este orden:**
1. **T-120, con RF-018.** No toca la nube.
2. **RF-035, con T-115.** El diseño de las reglas se aprueba antes de programar, como en T-130. Yov escribe su ficha, con su número de tarea, cuando T-120 esté aceptada.

**La ficha de T-120 · La Lista y el buscador: filtrar por destino y buscar por carga especial (RF-018).** La hace Timonel (Claude Opus 5.5, en Alto), en `baystream-rediseno`, y la acepta GLM 5.3 Flash, en Max (10.137). Va en dos fases, como T-146: la propuesta, que Yov revisa y Carlos aprueba, y el código.
- **«Filtrar por destino»,** con el diseño que Carlos aprobó el 24-oct (10.38; `docs/T117-T121-RESULTADOS.md`, 0.8): la ficha de cada puerto con su cuenta, las cuentas cruzadas con la naviera, «Sin destino» y «Quitar filtros», en los tres clientes. El código cambió desde entonces, y la propuesta lo pone al día;
- **desde Estadísticas,** tocar un puerto abre la Lista filtrada por ese destino (10.46);
- **RF-018:** el buscador entiende la carga especial. El criterio de la especificación es que «reefer», «imo» y «oog» filtren los resultados; hoy compara la matrícula, los dos puertos y la naviera;
- **la Lista perezosa (P10):** hoy construye todas sus tarjetas a la vez (`ListView` con `shrinkWrap`), que es el salto de 190 a 510 MB que midió T-99. Se mide antes y después con sus instrumentos. La medición formal de RNF-001 y RNF-007, con buques sintéticos, sigue en el bloque 3;
- **lo que traía:** O-119-1 y O-128-4, con sus pruebas; O1 y O2, P3; y el arrastre entre dos monitores, si Carlos tiene el segundo monitor;
- **no cambia la versión,** que sigue en `1.0.1+10`, ni compila ninguna Release. La versión del bloque 2 se decide al cerrarlo;
- el informe es `docs/T120-RESULTADOS.md`. El prompt está en el documento del proyecto `BayStream_Bloque2_T120_17nov.md`.

**El tablero queda al día:** ya no hay pendientes sin bloque.

**Lo que sigue:**
1. Carlos: el commit de esta decisión, y el prompt de T-120 a Timonel, en un chat nuevo.
2. Timonel: el paso 0 y la fase 1, la propuesta.
3. Yov revisa la propuesta y Carlos la aprueba.

**Siguen pendientes de Carlos:** si Antigravity queda de respaldo (10.137), y desactivar las cuentas de demostración, que vencían el 14-nov (10.113).

### 10.147 · T-120: la propuesta de Timonel, revisada; ocho decisiones para Carlos (17-nov, 21:55)

**Timonel entregó el paso 0 y la fase 1** (`docs/T120-RESULTADOS.md`, 651 líneas, sin commit), en unos 20 minutos. No tocó `lib/` ni `test/`.

**Lo que Yov comprobó contra la carpeta y GitHub:**
- Carlos corrió el bloque de la 10.146: `sprint-4` está en `899e4e3`, y su `SPRINT-4.md` es el del disco;
- frente a `899e4e3`, la carpeta solo tiene un archivo nuevo, el informe, y ningún archivo versionado cambió;
- `pubspec.lock` es el de la punta (`B035F52C…`), y el registro de `analyze` dice «No issues found!» (`build/t120/paso0/`);
- lo que el informe dice del código de hoy, en una muestra de unas veinticinco afirmaciones: las líneas de la Lista y de sus providers, el buscador, el `shrinkWrap`, `BsCajaDeCodigo`, las banderas de `ContainerUnit`, el dictado solo en el campo de OR, los instrumentos de memoria y los 510.5 MB de `REDISENO-RESULTADOS.md` 4.7, `_dejarQuieto` con su `jumpTo` y la descripción emergente de los segmentos. Todo coincide.

**La propuesta, en corto:**
- **dos entregas, cada una con su aceptación.** La 1, la Lista y el buscador (15.5 a 17 h): el filtro por destino con cuentas cruzadas, de Estadísticas a la Lista, RF-018 y la Lista perezosa con su medición. La 2, el plano y la oficina (8 h): O-119-1, O-128-4, O2 y los dos monitores, que Carlos sí tiene;
- **el filtro por destino** reusa `BsCajaDeCodigo`. En la oficina son dos filas alineadas que envuelven; en el teléfono, dos líneas y «Ver los n destinos», medido con una pieza nueva, `BsFichasEnLineas`. `domain/` y `data/` no cambian;
- **RF-018:** «reefer», «imo» y «oog», con sus equivalentes en español, como palabras enteras; además, la clase («imo 3») y el número ONU («un 1993»). El resto de la consulta se busca como hoy. Una línea arriba dice lo que se entendió, y cada resultado, por qué salió;
- **la Lista perezosa:** un `CustomScrollView` con `SliverList.builder`. La memoria se mide antes y después con `tool/t114_ram_windows.ps1`, el instrumento de los 510 MB, con 977 y 5 000 contenedores sintéticos, en bancos `r4` compilados en `%TEMP%`. No dictamina RNF-001 ni RNF-007;
- **O-119-1** va con una hipótesis (un `jumpTo` fuera del alcance arma un resorte) que una prueba roja tiene que confirmar antes de cambiar nada. Si no sale roja, Timonel se detiene.

**Lo que Yov le pide a la fase 2,** además de lo propuesto:
1. **el orden de los chips no cambia al elegir el otro filtro.** Se ordenan por el total del viaje; con las cuentas cruzadas solo cambian las cifras y se apagan los que quedan en cero. Si no, los chips saltan de lugar y «Ver los n» cambia lo que enseña;
2. **el chip elegido se distingue sin depender solo del color del relleno,** en claro y en oscuro, ya que va sin la palomita;
3. **`BsFichasEnLineas` entra como las demás piezas de la biblioteca** (T-114, fase 2): con su vista previa en `vistas_previas.dart`, su documentación y su prueba. La vista previa de `BsBarraDeMagnitud` enseña también la barra que se toca;
4. **la fuente de RF-018 no es el prompt:** el criterio y la historia están en `docs/entrega-7nov/fuentes/DOC2.md`, en la tabla «RF‑018», escrita con el guion que no parte la línea;
5. **la copia de «antes» con `git archive` vale:** solo lee y escribe fuera del repositorio. No está en la lista de permitidos de `.claude/settings.json`, así que Claude Code le pedirá permiso a Carlos.

**Una observación nueva, O-120-1 (P3).** La encontró Timonel (D8) y Yov la miró en el código: la hoja de detalle de la Lista (`_showContainerDetails`, en `containers_list_view.dart`) es la de antes del rediseño. Dice «N/A», «Puerto Carga», «MERCANCÍA PELIGROSA» y «CONTENEDOR REFRIGERADO», contra las reglas 3 y 4 de `DESIGN.md` 11; un refrigerado sin temperatura sale «N/A°C»; y no trae las medidas de la sobredimensión ni el destino final, que el detalle del plano sí trae desde T-144. Las declaraciones de peligrosas sí están completas.

**Decide Carlos** (sección 2 del informe). Yov coincide con Timonel en seis y propone otra cosa en dos:

| | Pregunta | Timonel | Yov |
|---|---|---|---|
| D1 | ¿Una fila «Carga especial» en la Lista, con los nombres de la tarjeta al día? | Sí (1.5 h) | Sí: la ronda de revisión se hace mejor en la Lista |
| D2 | ¿O1 aquí o con el frente de usabilidad? | Con el frente | Con el frente: aquí obliga a repetir la matriz de 90 combinaciones |
| D3 | ¿Las navieras de más a menos, como los destinos? | Sí | Sí, con el orden fijo del punto 1 |
| D4 | ¿Dos entregas, la Lista primero? | Sí | Sí |
| D5 | ¿Se mide también en el Honor? | Solo si Carlos lo reserva | No por ahora: el teléfono se mide en el bloque 3 |
| D6 | ¿«Sin destino» en la Lista y «Sin puerto» en Estadísticas? | Sí, cada uno en su pantalla | **Un solo nombre, «Sin destino», en las dos.** Ahora una barra lleva al chip, y es una sola constante |
| D7 | ¿Varias categorías son «cualquiera de ellas», y el resto se cumple además? | Sí | Sí: es la historia, «los reefer o IMDG» |
| D8 | ¿La hoja de detalle de la Lista se deja para el rediseño de oro? | Sí, dejarla | **Su rediseño, al bloque 4, como O-120-1. Aquí, solo dos renglones,** si se aprueba D1: las medidas del fuera de medida y la temperatura que falta, dicha con palabras, para que la ronda se pueda hacer desde la Lista |

**Lo que sigue:** Carlos sube el informe de Timonel y esta decisión, y responde las ocho preguntas. Con sus respuestas, Yov anota la aprobación y Timonel empieza la entrega 1.

### 10.148 · Carlos aprueba la propuesta de T-120 con las ocho respuestas; empieza la entrega 1 (17-nov, 22:00)

**Carlos corrió el bloque de la 10.147** (`9ec86b9`, el informe de Timonel, y `7ee5d9e`, la decisión). Yov comprobó en GitHub que el informe es el que revisó y que `SPRINT-4.md` es el del disco.

**Carlos aprobó la propuesta** (17-nov, 21:50), con las recomendaciones de Yov de la 10.147:
- **D1:** sí, la fila «Carga especial» en la Lista, con los nombres de la tarjeta al día («Peligrosa IMDG», «Refrigerado» y «Fuera de medida»);
- **D2:** O1 va con el frente de usabilidad. T-120 no lo toca;
- **D3:** sí, las navieras de más a menos, con el orden fijo por el total del viaje;
- **D4:** dos entregas, cada una con su aceptación. Primero, la Lista y el buscador;
- **D5:** no se mide en el Honor por ahora. El teléfono se mide en el bloque 3;
- **D6:** un solo nombre, «Sin destino», en la Lista y en Estadísticas, donde hoy dice «Sin puerto»;
- **D7:** sí, varias categorías son «cualquiera de ellas», y el resto de la consulta se cumple además;
- **D8:** el rediseño de la hoja de detalle de la Lista queda para el bloque 4, como O-120-1. En la entrega 1, esa hoja gana solo dos renglones: las medidas del fuera de medida, y «El archivo no trae temperatura» en vez de «N/A°C».

**También quedan aprobados los cinco puntos que Yov le pidió a la fase 2** (10.147): el orden fijo de los chips, el elegido que no depende solo del color, `BsFichasEnLineas` como pieza de la biblioteca, la fuente de RF-018 y la copia de «antes» con `git archive`.

**La entrega 1 de T-120, la Lista y el buscador, empieza con Timonel** (Claude Opus 5.5, en Alto, en el mismo chat de la propuesta):
- lleva 1.1 a 1.4 de la propuesta: el filtro por destino con cuentas cruzadas, la fila «Carga especial», de Estadísticas a la Lista, RF-018 y la Lista perezosa, con su medición de memoria antes y después;
- la medición ocupa la máquina unos 75 minutos, en su ventana de `SEMÁFORO:`. Mientras tanto, nadie más compila ni abre la app;
- la acepta GLM 5.3 Flash, en Max (10.137), con el prompt que escriba Yov al revisar la entrega. Timonel no empieza la entrega 2 hasta entonces;
- el mensaje de arranque está en el documento del proyecto `BayStream_Bloque2_T120_17nov.md`.

**La entrega 2, el plano y la oficina,** va después: O-119-1, O-128-4, O2 y los dos monitores, con unos 30 minutos de Carlos.

**Lo que sigue:**
1. Carlos: el commit de esta decisión, el mensaje a Timonel y la luz verde de cada ventana de Flutter.
2. Timonel: la entrega 1.
3. Yov revisa la entrega contra la carpeta y escribe el prompt de la aceptación.

**Siguen pendientes de Carlos:** si Antigravity queda de respaldo (10.137), y desactivar las cuentas de demostración, que vencían el 14-nov (10.113).

### 10.149 · T-120, entrega 1: revisada contra la carpeta; antes de la aceptación, una corrección corta (18-nov, 12:30)

**Timonel entregó la entrega 1, la Lista y el buscador** (17-nov, de 22:00 a 00:05; `docs/T120-RESULTADOS.md`, secciones 6 a 15, sin commit): los tres filtros con cuentas cruzadas, de Estadísticas a la Lista, RF-018 y la Lista perezosa, con 99 pruebas nuevas.

**Lo que Yov comprobó contra la carpeta, la evidencia y GitHub:**
- la punta de `sprint-4` es `732334d` (la 10.148) y `SPRINT-4.md` es el del disco;
- frente a `732334d`, la carpeta tiene 15 archivos cambiados y 12 nuevos, y son las 27 rutas del bloque de Timonel. No cambian `domain/`, `data/`, `pubspec.*`, `lib/main.dart`, los congelados, `web/`, `windows/` ni `tool/`, y no hay ningún `// ignore:`;
- **la suite:** 2326 de 2326 en una sola corrida, sin fallidas ni omitidas (`build/t120/e1/suite-4.txt`, de 23:59:36 a 00:01:30). El último cambio de `lib/` y `test/` es de las 23:59:21, así que corrió después. El piso sigue en 2227 hasta que se acepte;
- **`analyze`:** «No issues found!» en la carpeta (23:59:35) y en la copia limpia de las 23:55, con `flutter analyze` y con `dart analyze --cache` en una carpeta nueva (10.141). La copia tiene los 534 archivos Dart de la carpeta y difiere de ella en una sola línea, un comentario de `filtros_de_la_lista.dart`. Necesita copiada la entrada de T-124 (O-143-3);
- **las rojas:** contra `899e4e3`, de las 18 pruebas que compilan fallan 17 y pasa la guarda (`rojas-contra-899e4e3.txt`);
- **la memoria:** Yov recalculó las dos tablas del informe desde las lecturas (`ram-windows.csv`, 210 por serie) y coinciden todas las cifras. Al volver a la Lista, la mediana pasa de 512.1 a 151.8 MB con 977 contenedores y de 1 929.9 a 214.2 MB con 5 000; los demás pasos no cambian. Con 5 000, la app entera pasa de 200 MB desde que carga el archivo, antes y después. RNF-001 y RNF-007 se dictaminan en el bloque 3;
- **el defecto que Timonel encontró al mirar** (8.1 del informe): de noche, el chip elegido salía como una caja clara sin texto. Las dos capturas lo muestran antes y después, y su prueba falla contra el código anterior con 1.0:1;
- **lo aprobado en la 10.148 y los cinco puntos de la 10.147,** leídos en el código: el orden fijo por el total del viaje, el elegido con borde de 2 dp y negrita, `BsFichasEnLineas` con su vista previa, su documentación y su prueba, la barra que se toca en su vista previa, la fuente de RF-018 citada, «Sin destino» en las dos pantallas y los dos renglones de D8, sin más cambios en esa hoja.

**El informe es fiel a la carpeta.** La lectura del código y de las capturas encontró cuatro cosas que ni las pruebas ni las capturas vieron. Se corrigen antes de la aceptación, para que GLM no acepte algo que ya se sabe que cambia:

1. **R1 · De noche, el chip elegido de «Carga especial» pierde su ícono.** Es de la familia del defecto de 8.1. El ícono va dentro del rótulo del chip (`filtros_de_la_lista.dart:333`) y toma el color de los íconos de la app, la tinta (`bs_tema.dart:113`); de noche, el relleno del chip elegido también es la tinta (`:99` y `:187`). Su texto sí se lee. La prueba de contraste elige solo un destino, así que nunca midió una carga elegida. **Está leído en el código, no visto en pantalla:** lo confirma una prueba.
2. **R2 · En el buscador, dos motivos de un mismo resultado llevan la misma clave** (`container_search_delegate.dart:468` a `471`). Un refrigerado que además es peligroso, con «reefer imo», pone dos textos con la clave `busqueda-motivo` en la misma columna: Flutter lo rechaza en las pruebas y en depuración («Duplicate keys found»); en una Release no lanza nada. Ninguna prueba lo cubre: las del buscador usan contenedores con una sola carga.
3. **R3 · Los chips que no caben siguen recibiendo el foco del teclado.** `BsFichasEnLineas` no los pinta, no los deja tocar y los saca de la semántica, pero siguen en el árbol: con Tab, el foco puede caer en un chip que no se ve, e Intro lo activaría. Pasa con el teclado en una ventana angosta (Windows y la Web por debajo de 600 dp). **Es una hipótesis leída en el código:** se comprueba con una prueba y se corrige si sale roja.
4. **R4 · Lo que nadie ha visto en una pantalla.** El archivo del banco, `T99_SINTETICO_977.edi`, trae tres puertos, dos navieras, 50 refrigerados y 4 peligrosos. Con él no se pueden ver «Ver los n destinos» ni su hoja, «Sin destino», «Fuera de medida» (el chip, la tarjeta, el renglón de la hoja y la búsqueda «oog»), «Otros N puertos» ni un resultado con dos motivos. El corpus tampoco sirve: en los diez archivos de su carpeta ninguno trae `DIM`, todos los contenedores traen su puerto de descarga y ninguno tiene dos cargas especiales. Todo eso solo lo vieron las pruebas de widgets, y el informe le pide a quien acepte que mire con ese mismo archivo. Hace falta el buque de las pruebas (`t120Baplie`: nueve puertos, «Sin destino», cuatro navieras y las tres cargas) escrito a un archivo, y mirarlo.

**Dos propuestas de Yov, que decide Carlos.** Salen de mirar las capturas:
- **D9 · Desde Estadísticas, la Lista se abre en su título, no arriba.** Hoy se abre arriba, como proponía la fase 1, y a 360 × 800 lo que se ve es el resumen del viaje y los cinco botones: las filas de filtros, el título que dice «destino PAMIT» y las tarjetas quedan a más de una pantalla (`build/t120/e1/capturas/antes-de-la-correccion/360x800_lista.png`). A 1366 × 690, las filas de filtros quedan al pie y no se ve ninguna tarjeta. Yov propone que, al llegar desde una barra, el título («Contenedores (25), destino PAMIT», con «Quitar filtros») quede arriba de lo que se ve, con las tarjetas debajo. La entrada por el riel o por la barra no cambia;
- **D10 · Que el panel de puertos diga que se toca.** La barra de un puerto es un botón, pero a la vista nada lo dice: solo la descripción emergente, que en el teléfono pide mantener el dedo. El panel de bahías sí lo dice («Toca una bahía para abrirla en el plano»). Yov propone una línea igual en «Por puerto de descarga».

Carlos las decide al pasar el prompt de la corrección, y Yov anota su respuesta en la decisión siguiente.

**La corrección 1 de la entrega 1 va con Timonel,** en el mismo chat, sobre el commit de la entrega:
- R1, R2 y R3, cada una con una prueba que falle contra el código de la entrega;
- el buque de las pruebas escrito a un archivo de `%TEMP%` con un script `tool/t120_*.dart`, y sus capturas en el banco (R4);
- D9 y D10, si Carlos las aprueba;
- el comentario de `consulta_de_busqueda.dart:229`, que dice «refrigerados o peligrosos» donde el código y `DESIGN.md` dicen «peligrosos o refrigerados».

La evidencia va en `build/t120/e1c1/`. **GLM acepta la entrega 1 después de la corrección,** con el archivo nuevo.

**Observaciones que quedan anotadas:**
- **O-120-2 (P3), con el frente de usabilidad.** En el teléfono, la Lista abre con el resumen del viaje y los cinco botones; a 360 × 800 la primera fila de filtros asoma al pie y la primera tarjeta queda a más de una pantalla. Viene de antes; T-120 suma dos filas. Va con O1, al frente que rehace la cabecera. Quien acepte mide a cuántos dp queda la primera tarjeta con la letra a 1.0 y a 2.0;
- **O-120-3 (P3), con el bloque 4.** El buscador no entiende la clase con letra de compatibilidad: «imo 1.4» no encontraría un contenedor declarado «1.4S», y «imo 1.4s» no se reconoce. En el corpus la clase 1.4 viene sin letra (8 declaraciones, en `CORPUS_A03` y su variante), así que hoy no falla con ningún archivo real;
- **O-120-1 (10.147) suma tres cosas de la Lista:** la tarjeta del refrigerado sin `TMP` dice «?°C»; la temperatura se escribe de cuatro maneras (la tarjeta, la hoja de la Lista, el detalle del plano y el buscador); y el detalle del plano dice «Sin temperatura declarada» donde la hoja y el buscador dicen «El archivo no trae temperatura»;
- **«imo» sola ya no busca matrículas:** es la carga peligrosa, como pide RF-018. «imou» sigue buscando la matrícula, con su prueba;
- `carriersListProvider` se quedó sin uso en `lib/`. No se borra: sería refactorizar de paso;
- en el registro del conductor a 360 dp, el plano informa un texto que no cabe (la etiqueta de la bahía 01, de T-124). No es de la Lista: Timonel lo mira en la entrega 2, que va al plano.

**Lo que sigue:**
1. Carlos: el commit de la entrega 1 (las 27 rutas de Timonel) y el de esta decisión; después, el prompt de la corrección a Timonel, con su respuesta a D9 y D10.
2. Timonel: la corrección 1.
3. Yov revisa la corrección contra la carpeta y escribe el prompt de la aceptación para GLM 5.3 Flash, en Max.
4. La entrega 2 sigue esperando la aceptación de la 1.

**Siguen pendientes de Carlos:** si Antigravity queda de respaldo (10.137), y desactivar las cuentas de demostración, que vencían el 14-nov (10.113).

### 10.150 · T-120, entrega 1: la corrección 1, revisada; Carlos aprobó D9 y D10; va a la aceptación de GLM (18-nov, 14:00)

**Carlos corrió el bloque de la 10.149** (`02169fc`, la entrega 1 de Timonel con sus 27 rutas, y `d182649`, la decisión) **y pasó el prompt de la corrección con D9 y D10: quedan aprobadas.** Yov comprobó en GitHub que `SPRINT-4.md` es el del disco.

**Timonel entregó la corrección 1** (18-nov, de 12:27 a 13:05; `docs/T120-RESULTADOS.md`, C1.1 a C1.12, sin commit).

**Lo que Yov comprobó contra la carpeta, la evidencia y GitHub:**
- frente a `d182649`, la carpeta tiene 11 archivos cambiados y 5 nuevos, y son las 16 rutas del bloque de Timonel. No cambian `domain/`, `data/`, `pubspec.*`, `lib/main.dart`, los congelados, `web/` ni `windows/`, y no hay ningún `// ignore:`;
- **las tres lecturas de la 10.149 eran ciertas,** y cada una tiene su roja contra el código de la entrega (`build/t120/e1c1/rojas-contra-la-entrega.txt`, de las 12:27:52, antes del primer cambio de `lib/`): R1, el ícono del chip de carga elegido daba 1.0:1 de noche; R2, «Duplicate keys found»; R3, el foco caía en un chip oculto, en las dos pruebas;
- contra `02169fc`, de las 14 pruebas nuevas fallan 11 y pasan 3: R1 de día y las dos guardas (`rojas-contra-02169fc.txt`);
- **la suite:** 2340 de 2340 en una sola corrida, sin fallidas ni omitidas (`suite-2.txt`, de 12:52:11 a 12:54:02), después del último cambio de `lib/` y `test/` (12:51:43);
- **`analyze`:** «No issues found!» en la carpeta y en la copia limpia de las 12:54, que esta vez se hizo después del último cambio: sus 538 archivos Dart son idénticos a los de la carpeta. También con `dart analyze --cache` en una carpeta nueva (10.141);
- **el banco de las capturas finales** (`%TEMP%\t99-t120-c1\copia-final-2`, compilado a las 12:57) tiene `lib/`, `test/` y `tool/` idénticos a la carpeta. Su recorrido termina en «fin», con 94 capturas y sin textos que no caben ni errores de Flutter en el registro;
- **Yov miró 23 de las 94 capturas** y contó los segmentos de `T120_BUQUE_LISTA_977.edi` (124 100 bytes, `664de202…4a58`). Los nueve puertos y «Sin destino», las cuatro navieras, PAMIT cruzado con cada naviera (42, 28, 14 y 14), los refrigerados por naviera (41, 28, 14 y 14), «reefer imo» (130) y «oog» (19) son los que se ven en pantalla;
- **los cambios, leídos en el código:**
  - R1: el ícono toma el color del texto del chip, que el tema resuelve por estado. El tema no se tocó;
  - R2: cada motivo lleva su clave (`busqueda-motivo-0`, `-1`);
  - R3: `BsFichasEnLineas` envuelve en `ExcludeFocus` las fichas que no caben, en el cuadro siguiente a cada disposición que cambia lo que se ve. Su API no cambia;
  - D9: al llegar desde una barra, `Scrollable.ensureVisible` lleva el título arriba en el cuadro siguiente;
  - D10: «Toca un puerto para verlo en la Lista», debajo de las barras;
- **al mirar, Timonel encontró una cosa más:** la ayuda del campo del buscador, que él había alargado en la entrega, no cabía a 360 dp. Ahora dice «Matrícula, puerto o carga», y «Buscar» si no cabe (la letra a 2.0 en un teléfono). La encontró el registro de su conductor, y tiene su roja;
- **R4:** `tool/t120_buque.dart` escribe el buque de las pruebas en `%TEMP%` y lo verifica con el lector. El generador es uno solo: las pruebas lo toman de ahí. `tool/t120_conductor.dart`, `tool/t120_main.dart` y `tool/t120_capturas_windows.ps1` recorren el banco de Windows, y solo aceptan rutas y un almacén de `%TEMP%`.

**La corrección está bien hecha y la entrega 1 va a la aceptación.**

**Observaciones nuevas.** No detienen la aceptación: se deciden con su dictamen y van, si acaso, con la entrega 2:
- **O-120-4 (P3) · D9 pinta un cuadro con la Lista arriba antes de saltar al título.** Lo anotó Timonel: la Lista todavía no está dispuesta cuando se toca la barra. Quien acepte mira si ese parpadeo se ve en Windows y en la Web. Si se ve, la salida es no enseñar la Lista hasta que haya saltado;
- **O-120-5 (P3) · En el teléfono, la fila «Carga especial» esconde su tercer chip.** A 360 dp con la letra a 1.0 se ven dos cargas y «Ver las 3 cargas»: una hoja para llegar a un solo chip, «Fuera de medida» (`build/t120/e1c1/capturas/final/360x800_claro_letra1.0_2a_ver_los_n_destinos.png`). Yov propone que esa fila, que tiene tres chips como mucho, los enseñe siempre. Decide Carlos. Con ella va lo que anotó Timonel: «Ver los n» lleva el rótulo más chico que los chips;
- **O-120-1 suma dos cosas que anotó Timonel,** las dos de antes de T-120: con la letra a 2.0, la matrícula de un resultado del buscador se parte («TSTU00000 / 10»), porque ese título no usa `BsNumeroDeContenedor`; y la hoja de detalle de la Lista lleva dos asas de arrastre.

**La aceptación de la entrega 1 la hace GLM 5.3 Flash, en Max** (10.137), en `C:\Proyectos\baystream-qa-r4`, que hoy está en `b0d54bd` sin nada modificado. Su informe es `docs/t120/entrega1/aceptacion-glm.md`, y su evidencia, `build/t120/glm-e1/`. Lleva, en este orden:
1. la suite y `analyze` en una copia limpia de la punta;
2. las rojas: las de la corrección contra `02169fc` y las de la entrega contra `899e4e3`;
3. Windows: el buque generado por él, con la misma huella; el banco y las 94 capturas, repetidas y miradas; y el árbol accesible de los chips y de las barras;
4. la Web del banco, con un perfil nuevo de Chrome (10.142) y solo contra `127.0.0.1`;
5. dos archivos reales del corpus, `CORPUS_A01` y `CORPUS_A03`: las cuentas de los filtros y del buscador contra los segmentos, contados aparte;
6. la memoria: una corrida medida de cada banco con 977 contenedores;
7. lo que el programador no pensó, y tres mediciones, para O-120-2, O-120-4 y O-120-5.

Android queda como opcional: Atrás está en las pruebas, y el teléfono se mide en el bloque 3 (D5 de la 10.148).

**Lo que sigue:**
1. Carlos: el commit de la corrección (las 16 rutas de Timonel) y el de esta decisión; mover `baystream-qa-r4` a la punta; y el prompt a GLM.
2. GLM: la aceptación. Mientras tanto, Timonel no corre Flutter.
3. Yov comprueba el dictamen contra la carpeta.
4. La entrega 2 de T-120, el plano y la oficina, empieza con la entrega 1 aceptada.

**Siguen pendientes de Carlos:** si Antigravity queda de respaldo (10.137), y desactivar las cuentas de demostración, que vencían el 14-nov (10.113).

### 10.151 · La cuarta prueba piloto, cancelada: con 271 celdas reservadas, la hoja de los vacíos se traba; el caso A09 y T-147 (18 y 19-nov)

**El piloto (miércoles 18-nov, de 22:00 a 22:40):** una escala real en GTSTC, con la Web 1.0.1 (`37be8a5`) en el iPhone de Carlos, primero como Oficina y después como Muelle. Yov lo acompañó desde el chat, sin acceso a la computadora. Los archivos reales no entran al repositorio: aquí van solo posiciones, códigos y conteos, y el caso queda anonimizado como A09 (`docs/S4-CASO-A09.md`). El registro de esa noche está en el proyecto de Yov (`BayStream_Piloto4_18nov.md`).
- **El plan de carga** trae 709 posiciones; en la escala se cargan 408: 135 llenos y 273 vacíos. **El listado** trae 448 filas: 172 llenos y 276 vacíos.
- **La operación quedó publicada en unos 20 minutos, con dos rodeos de Yov:** una copia del plan con el número en blanco en las 271 celdas que traían «NO» (hallazgo 2), y las trece equivalencias dictadas, cuatro de ellas de puerto, sacadas de la columna POT (hallazgo 3). El cruce de la pantalla coincidió con el cálculo de Yov en todas sus cifras (4.4 del caso).
- **Al cargar el primer vacío, la app se trabó** unos 6 segundos por toque, y siguió trabada (hallazgo 1). El otro camino, «Acciones» → «Asignar vacío», pide primero el contenedor y después la celda: en el muelle es al revés, y atrasaba a Carlos.
- **A las 22:39 Carlos siguió la operación con el plano impreso. El piloto quedó cancelado.** La operación publicada de esa escala sigue abierta en la nube.

**Los hallazgos:**
1. **P1 · La hoja «Vacíos del listado» se traba al tocar una celda reservada.** Carlos: «un serio defecto». La causa está leída en el código y **no está medida:**
   - `_LoadingPickerState.build` (`loading_controls.dart:299-306`) llama a `candidateSlots` por cada vacío del listado;
   - `candidateSlots` y `slots` (`loading_operation.dart:288` y `:180`) leen `occupancy` dentro del recorrido de las celdas (`:197` y `:307`), y `OperationState.occupancy` (`operation.dart:585`) rehace el mapa completo en cada lectura. Además, `free.contains(slot)` (`:303`) compara con la igualdad de Equatable;
   - con 276 vacíos, 271 celdas y 709 piezas son unas 75 000 reconstrucciones del mapa dentro de `build`, y se repiten cada vez que la hoja se redibuja, por ejemplo al abrirse el teclado;
   - el caso más grande que se había probado, el A08, trae 56 vacíos y 55 reservas: unas 25 veces menos trabajo. **El corpus no tenía un caso de esta escala.**
2. **P1 · El plan trae «NO» donde no hay matrícula, y la app lo lee como 271 contenedores.** El lector solo arma una celda reservada cuando el número viene en blanco (`baplie_parser_service.dart:561-590`). En la operación, la clave `C:<matrícula>` (`operation.dart:310`) deja los 271 en una sola pieza, sin avisar. El archivo salió de CAPSTAN3, la herramienta de planificación de la línea.
3. **P2 · El listado se cruza por el POD, que es el destino final. El plan trae el puerto donde el contenedor baja del buque, que en el listado es el POT.** De los 137 contenedores que están en el plan con su matrícula, el POT coincide en los 137 y el POD en 28. El lector guarda el POT y no lo usa (`export_list_parser_service.dart:268`; `export_list_cross_checker.dart:268`). Por eso quedaron cuatro puertos pendientes, tres de ellos sin ninguna sugerencia. En el caso A08, POT y POD son iguales en las 176 filas.
   - **Queda en el iPhone de Carlos:** la importación guarda en el dispositivo toda equivalencia que no sea una identidad deducida (`tableOf`, `export_list_cross_checker.dart:341`; `export_list_providers.dart:295`), y lo guardado manda. Por esa regla quedaron 33 de puerto, 32 de ellas de «destino final → trasbordo», que solo valen para ese viaje. Falta mirarlo en el teléfono. Es el hallazgo 3 de la 10.85, que sigue abierto.
4. **P2 · El listado marca 40 filas canceladas, y la app las cuenta como carga.** La columna MARCHAMO trae «ROLEADO - CANCEL» (24), «YA EMBARCADO -CANCEL» (7), «CANCELADO» (7) y «REEMPLAZO - CANCEL» (2): 37 llenos y 3 vacíos. Son exactamente los 37 llenos «que no están en el plan» y los 3 vacíos que sobran en 45G1 · COTRB. Sin esas filas, el listado y el plan cuadran: 135 llenos y 273 vacíos. **Yov no lo vio esa noche:** le dijo a Carlos que preguntara por un plan V2, y la respuesta estaba en el listado.
5. **P3 · Tres filas del listado que el lector no reconoce:** «… COD. 00-000-001» (dice «COD.» y no «CODIGO»), «TRANSBORDOS» y «VACIOS». Salen como «3 filas sin entender», y 334 filas quedan sin agencia (`export_list_parser_service.dart:61` y `:206`).
6. **Observación · Un tipo del listado, varios códigos ISO en el plan.** El listado dice 40HC y el plan separa 45G1 y 45G0; pasa igual con 45HC, 40RF, 20OT, 40HF, 40ST y las cisternas. La equivalencia es de uno a uno: 16 celdas quedan como «otro grupo» y piden motivo. Toca lo mismo que el hallazgo 6 de la 10.85.
7. **Observación · Si el plan se corrige después de publicar,** la operación no lo acepta, y una vez cerrada tampoco deja abrir otra con el mismo buque, viaje y puerto (`OperationSources.save`). En el piloto no hizo falta, porque el plan corregido entró antes de publicar. Sigue abierto desde T-130 (10.85 y 10.90).

**El caso A09** ya está en la carpeta del corpus, fuera del repositorio: `CORPUS_A09.edi`, el plan con sus 271 «NO», y `LISTADO_A09.xlsx`, el listado con su estructura real. `docs/S4-CASO-A09.md` dice cómo se anonimizaron, qué traen, lo que hace la 1.0.1 con ellos y lo que deben dar con T-147. Yov comprobó que el par anonimizado da las mismas cuentas que el real y que reproduce la pantalla del piloto: las trece pendientes, el cruce y «Bahía 01 · 4 contenedores · 3 celdas reservadas · 116.0 t».

**Regla nueva para las aceptaciones:** lo que recorre las filas del listado contra las celdas del plan se acepta también con el caso A09, mirando la pantalla.

**Nace T-147 · Los defectos del piloto 4.** La hace Timonel (Claude Opus 5.5, en Alto) y la acepta GLM 5.3 Flash, en Max (10.137). Yov no programa: su sesión no compila ni corre Flutter, y quien revisa no es quien escribe.
- **Va en su propia carpeta y rama, desde lo publicado:** `C:\Proyectos\baystream-t147`, rama `t147-piloto4`, desde `v1.0.1` (`37be8a5`), como T-132 y T-137. Así la versión siguiente lleva solo el arreglo, y T-120 sigue su camino en `sprint-4`. Después de publicarla, `master` se mezcla en `sprint-4`: las 34 rutas que hoy separan a `sprint-4` de `master` son de T-120 y de los documentos, y ninguna es de las que toca T-147.
- **Entrega 1, la que se publica primero:** los hallazgos 1, 2, 3 y 5, sin fase de propuesta, con las reglas de abajo. Lleva la versión `1.0.2+11` y el MSIX `1.0.2.0`.
- **Entrega 2, con su propuesta antes:** el hallazgo 4, las equivalencias guardadas (hallazgo 3 de la 10.85) y el hallazgo 6. El 7 se evalúa ahí.
- El informe es `docs/T147-RESULTADOS.md`. El prompt está en el documento del proyecto `BayStream_T147_piloto4_19nov.md`.

**Las reglas de la entrega 1. Las propone Yov y quedan aprobadas cuando Carlos le pasa el prompt a Timonel:**
1. **La hoja de los vacíos (hallazgo 1).** No cambia lo que ofrece ni su orden: cambia lo que tarda. La ocupación se calcula una vez por estado, y la hoja abierta desde una celda decide una sola vez si esa celda admite un vacío, no una vez por fila. Timonel busca el mismo patrón en el resto de la carga y de la descarga. Se mide antes y después con el caso A09, y queda una prueba de escala que no dependa del reloj.
2. **«NO» es «sin número» (hallazgo 2).** Un grupo cuyo `EQD` trae «NO» se lee como si viniera en blanco: es una celda reservada, con su tipo, sus puertos, su línea y su peso. Vale también para cualquier otro texto que no tenga forma de matrícula y se repita en más de una celda. El lector lo avisa una sola vez, con la cuenta. Ningún otro archivo del corpus cambia su lectura.
3. **Una matrícula repetida se avisa (hallazgo 2).** Si el plan trae la misma matrícula, con forma de matrícula, en dos celdas, el lector lo dice. Lo que la operación hace con ellas no cambia en esta entrega: Timonel lo deja escrito.
4. **El cruce va por el POT (hallazgo 3).** Con la columna POT llena, el puerto de la fila es el POT; si viene vacía, el POD, como hoy. La pantalla enseña los dos cuando son distintos.
5. **Un código sin respaldo que el plan carga con ese mismo código se propone como identidad,** no como pendiente.
6. **Los separadores (hallazgo 5):** «COD.» vale como «CODIGO», y «TRANSBORDOS» y «VACIOS» son encabezados de sección, como «AGREGADOS».

**Lo que sigue:**
1. Carlos: los bloques de Git y la carpeta de T-147.
2. Carlos le pasa el prompt a Timonel, en un chat nuevo abierto en `baystream-t147`.
3. Yov revisa la entrega 1, GLM la acepta y Yov escribe la lista de publicación de la 1.0.2.
4. Carlos: cerrar la operación publicada del piloto. En el próximo listado, revisar en el iPhone las equivalencias de puerto que digan «Guardada en este dispositivo».

### 10.152 · T-120, entrega 1: la aceptación de GLM dice «no pasa» por un P2; Yov lo revisó y el hallazgo no se sostiene como está; GLM lo vuelve a medir (19-nov)

**GLM 5.3 Flash, en Max, terminó la aceptación** (`docs/t120/entrega1/aceptacion-glm.md`, en `baystream-qa-r4`, sobre `f29fa2a`; 18-nov, de 13:36 a 15:30). **Dictamen: no pasa, por un P2,** T120-ACC-01: desde la barra de «Sin destino» en Estadísticas, la Lista no se abre con su título arriba; queda a 483 dp, contra 74 dp con PAMIT.

**Lo que Yov comprobó contra la carpeta:**
- `baystream-qa-r4` y `baystream-rediseno` siguen idénticas a `f29fa2a`: 673 y 672 archivos de `lib/`, `test/`, `tool/` y la raíz, comparados sin saltos de línea, y ninguno distinto. Lo único nuevo para Git es el informe;
- la suite termina en `+2340: All tests passed!`, sin omitidas, y `analyze` da «No issues found!» en la copia limpia y en el Dart versionado;
- las rojas: `+3 -11` contra `02169fc` y `+1 -17` contra `899e4e3`;
- el recorrido del banco: 94 capturas y «fin», sin textos que no caben ni errores;
- la memoria: 505.5 MB antes y 159.0 MB después, una corrida por banco;
- **O-120-2 sí se midió a 360 × 800:** la primera tarjeta queda a unos 1 109 dp con la letra a 1.0 y a unos 2 021 dp con la letra a 2.0.

**T120-ACC-01 no se sostiene como está escrito.** Lo medido es cierto; las condiciones y la causa, no:
- **la sonda no corrió a 360 × 800.** `t120Pump` va sin `tamano`, y su valor por omisión es 1366 × 690 (`test/support/t120_lista_support.dart:42`). La de PAMIT, igual;
- **el salto es el mismo código para un puerto y para «Sin destino»** (`vessel_overview_page.dart:137-158`): `puerto ?? FiltrosDeLaLista.sinDestino`, y después `Scrollable.ensureVisible(titulo, alignment: 0)`;
- **lo que cambia es el largo de la lista.** Con PAMIT había 98 tarjetas; con «Sin destino», en el buque de pocos puertos, una. `ensureVisible` no desplaza más allá del final: con una tarjeta no hay con qué subir el título, y el título y la tarjeta ya están a la vista;
- es una lectura del código: **Yov no lo ejecutó.** Lo decide una medición. Con un «Sin destino» de muchos contenedores, el título tiene que quedar arriba, como con PAMIT. Con una lista corta, de «Sin destino» o de un puerto, el desplazamiento tiene que quedar en su tope y la última tarjeta, a la vista.

**Los dos «datos para O-120-1» no son del lector: son del conteo de GLM.** Su script corta los bloques en `EQD`, y el formato los abre en `LOC+147`. Así le atribuye cada `TMP` y cada `LOC+11` al contenedor anterior.
- Yov contó los dos archivos con los bloques bien cortados. `CORPUS_A01.edi`: 977 bloques, 50 con tipo ISO de refrigerado y 43 con `TMP`, que son 43 de esos 50; ningún bloque sin `LOC+11`; USHOU 907, USMSY 40 y XXVSL 30. `CORPUS_A03.edi`: 10 refrigerados y 1 `TMP`; GTPBR 267 y USHOU 102. **Es lo que da el producto.** Cortando en `EQD` salen los 92, los 11 y el «Sin destino» del informe.
- El lector aplica el `TMP` que llega antes del `EQD`: lo guarda y lo pone al crear el contenedor (`pendingTemperature`, en `baplie_parser_service.dart`). La variante «EQD, LOC+147, TMP» de la sonda no es un contenedor: es el final de uno y el principio del siguiente.
- **O-120-1 queda como estaba,** y no nace ningún hallazgo del lector.

**Lo que propone Yov; decide Carlos:**
1. **GLM vuelve a medir T120-ACC-01** con las tres sondas de arriba, a 1366 × 690 y a 360 × 800, corrige su conteo del corpus y agrega una sección de revisión a su informe, sin borrar lo anterior. Son unos 20 minutos. Mientras tanto no hay nada que corregir en el código.
2. Si la medición confirma la lectura, **T120-ACC-01 se retira y la entrega 1 queda aceptada con observaciones.** D9 se precisa en `DESIGN.md` 18.5 («arriba, o toda la lista a la vista cuando no hay más que desplazar»), y la prueba de la lista corta entra con la entrega 2.
3. Si no la confirma, el P2 se queda, y va la corrección de Timonel con su reaceptación.
4. **La entrega 2 de T-120 espera a T-147,** que va primero (10.151).

**Queda anotado, de la aceptación:** la Lista con una matrícula repetida no se llegó a construir en la sonda, y entra en la entrega 2 con su prueba. Android y la grabación del parpadeo de D9 (O-120-4) quedaron sin hacer.

**Lo que sigue:**
1. Carlos: el commit del informe de GLM, desde `baystream-qa-r4`, y el de las decisiones 10.151 y 10.152 con el caso A09, en `baystream-rediseno`.
2. Carlos le pasa a GLM el prompt de la revisión, cuando Flutter esté libre.
3. Yov lee la revisión contra la carpeta y anota el resultado.

**Siguen pendientes de Carlos:** cerrar la operación publicada del piloto (10.151); si Antigravity queda de respaldo (10.137), y desactivar las cuentas de demostración, que vencían el 14-nov (10.113).

### 10.153 · T-147, entrega 1: revisada contra la carpeta y sin correcciones; con la CPU frenada la hoja abre en 0.2 s donde tardaba 5.7; va a la aceptación de GLM (19 y 20-nov)

**Carlos corrió los bloques de la 10.151 y la 10.152** (`d51646f`, el informe de GLM; `60bfc8c`, las dos decisiones con el caso A09; y la carpeta `baystream-t147`, en la rama `t147-piloto4`, desde `37be8a5`) **y le pasó el prompt a Timonel: las seis reglas de la entrega 1 quedan aprobadas.**

**Timonel entregó la entrega 1** (19-nov, hasta las 20:30; `docs/T147-RESULTADOS.md`, sin commit). Es la candidata `1.0.2+11`, con el MSIX `1.0.2.0`.

**La causa de la 10.151 quedó medida.** Con un perfil de CPU de Chrome, `candidateSlots` por cada fila es el 99.7 % del armado de la hoja. Dentro, rehacer la ocupación es el 71 % y comparar las celdas campo por campo, el 20 %. Con solo guardar la ocupación habría quedado casi un tercio: hacían falta las dos partes de la regla 1.

**La medición, de soltar el dedo a la hoja dibujada.** Con el caso A09 a 360 × 800, tres corridas de cada una y el mismo instrumento antes y después:

| | Antes (`37be8a5`) | Después |
|---|---|---|
| Web · tocar la celda | 1.33 a 1.36 s | 34 a 37 ms |
| Web · al abrirse el teclado | 1.43 a 1.50 s | 145 a 148 ms |
| Web · una tecla | 140 a 152 ms | 20 a 23 ms |
| Web con la CPU frenada 4 veces · tocar la celda | 5.58 a 5.74 s | 160 a 198 ms |
| Web con la CPU frenada · al abrirse el teclado | 6.15 a 6.34 s | 698 a 735 ms |
| Web con la CPU frenada · una tecla | 601 a 614 ms | 98 a 128 ms |
| Windows · tocar la celda | 1.45 a 1.50 s | 18 a 51 ms |
| Windows · al abrirse el teclado | 1.49 a 1.53 s | 79 a 101 ms |
| Windows · una tecla | 162 a 343 ms | 47 a 71 ms |

Con la CPU frenada 4 veces, la 1.0.1 da lo que Carlos vio en el iPhone: unos 6 segundos. Es una aproximación. **No se midió en un teléfono,** y el teclado de la medición es simulado.

**Lo que Yov comprobó contra la carpeta y la evidencia** (`build/t147/e1/`). El 19-nov, sobre la copia limpia que dejó Timonel; el 20-nov, con la carpeta ya conectada:
- **la carpeta es `37be8a5` más las 30 rutas del bloque de Timonel:** 12 archivos cambiados (diez de `lib/`, las dos líneas de versión de `pubspec.yaml` y una prueba de T-132), 17 nuevos (cinco de `test/` y doce de `tool/`) y el informe. Yov comparó con la copia limpia los 2 003 archivos de `lib/`, `test/`, `tool/`, `docs/`, las plataformas y la raíz, sin contar los saltos de línea: ninguno distinto, y en la carpeta solo sobra el informe. `pubspec.lock`, `lib/main.dart` y los congelados no cambian, y no hay ningún `// ignore:`;
- **los cambios, leídos completos en el código:**
  - regla 1: `OperationState.occupancy` se calcula una vez por estado. `rowsFor` y `admitsEmpty` deciden una sola vez si la celda admite un vacío, y dan las mismas filas que el filtro por fila de la 1.0.1, porque esa condición no dependía de la fila. El orden no se tocó. La prueba de escala, con 300 vacíos y 300 reservas, cuenta lecturas y no mira el reloj;
  - reglas 2 y 3: «NO» es siempre «sin número»; otro texto sin forma de matrícula, solo si viene en más de una celda. Un solo aviso, con la cuenta. La matrícula repetida se avisa con sus celdas, y la lectura no cambia. Los dos avisos se guardan aparte: la 1.0.0 no los lee y la 1.0.1 salta el tipo que no conoce (`tryFromJson`);
  - regla 4: con POT, el puerto de la fila es el POT. El listado guardado conserva sus claves, y la 1.0.1 arma con él los mismos grupos;
  - reglas 5 y 6: la identidad propuesta dice de dónde sale y no se guarda en el dispositivo; «COD.», «TRANSBORDOS» y «VACIOS» se reconocen;
- **la suite:** `+2280: All tests passed!`, sin omitidas, en la carpeta y en la copia limpia: 2227 más 53 nuevas. **`analyze`:** «No issues found!» en las dos;
- **las rojas,** en una copia pura de `37be8a5`: `+19 -3`, `+3 -12` y `+6 -10`. Las 28 que pasan en los dos lados fijan lo que no debía cambiar;
- **las cifras del caso son las de 5.1 de `S4-CASO-A09.md`, todas** (`caso/despues-como-vino.json`): 438 contenedores y 271 celdas reservadas, con un aviso; 408 pendientes, 135 llenos y 273 vacíos; 448 filas y ninguna sin entender; ningún puerto pendiente, con COCTG, COTRB, JMKIN y COBAQ por identidad con respaldo; los nueve tipos pendientes; y el cruce de 4.4, con «datos distintos» en 17, los 17 por el tipo. Con el lector de la 1.0.1 y la copia en blanco salen las de 4.2 a 4.4;
- **la medición:** las 54 cifras de `medicion.json` son las de los registros de las 18 corridas, una por una. Todas tocan la misma celda, 018-10-88, a 360 × 800. `_medir`, `_cronometrar` y `_celdaReservada` son idénticos, carácter por carácter, en el conductor que midió «antes» y en el de la entrega. En las 21 corridas de la Web no hubo ninguna petición fuera de `127.0.0.1`;
- **el corpus:** la comparación de Timonel dice «igual» en los otros doce `.edi` y en `LISTADO_A08.xlsx`. Yov lo contó aparte en los segmentos: ninguno de los doce trae «NO», ni un texto sin forma de matrícula, ni una matrícula repetida. Las reglas 2 y 3 solo pueden tocar el A09;
- **las capturas:** 176, ocho recorridos de 22, en la Web y en Windows, a 360 × 800 y a 1366 × 690, de día y de noche. **Yov miró 15:** el aviso y su diálogo, el resumen del listado, las equivalencias, el cruce, la bahía 18 en Carga, la hoja desde una celda, «Asignar vacío» en su grupo y en otro grupo con su motivo, «Confirmar carga» con «POT JMKIN · POD BSNAS», y la carga al final. Dicen lo que dice el informe;
- **sin fugas:** ningún nombre, matrícula ni prefijo real del piloto en los 29 archivos ni en el informe;
- **Yov no ejecutó Flutter:** la suite, `analyze`, las rojas y la medición son las de Timonel, leídas en sus registros. Las repite GLM.

**La entrega está bien hecha y va a la aceptación, sin correcciones.**

**Los cuatro puntos que Timonel pidió mirar:**
1. **La prueba de T-132 que cambió a propósito: de acuerdo.** Con POT, el BAPLIE de salida lleva el POT en `LOC+11` y no escribe `LOC+13`. Lo fuerza la compatibilidad: la 1.0.1 arma los grupos con el `pod` de la fila guardada, y su escritor lee ese mismo `pod`. **Y es lo que dice el plan:** en el caso A09, el `LOC+11` del plan es el POT en los 137 contenedores que cruzan por matrícula, no hay ningún `LOC+13` y ninguno de los 408 grupos que cargan en GTSTC trae `LOC+83`. La regla vieja sigue viva para una fila guardada por la 1.0.1.
2. **Una reserva sin asignar no se escribe en el BAPLIE de salida: de acuerdo, y el encargo de Yov estaba mal.** Decía que salía con el número en blanco. El escritor salta la pieza que no tiene contenedor: lo que no subió no está a bordo. Quedó fijado con una prueba, con un plan que trae «NO».
3. **`DESIGN.md` no se editó, y está bien:** `sprint-4` ya lo cambió, y habría conflicto al mezclar. El texto está en la sección 9.3 del informe, como 17.6. **Lo pone Yov cuando `master` se mezcle en `sprint-4`.**
4. **O-147-1 no entra en la 1.0.2.** Es lo que queda al abrirse el teclado: 0.15 s, y 0.7 s con la CPU frenada.
   - No es de la hoja. Es redibujar el plano de debajo, y un tercio de ese trabajo es la huella del viaje entero (`hashCode` de `VesselVoyage`), que se calcula en cada `ref.watch(loadingOperationProvider(voyage))`: 1.7 ms por lectura con el caso.
   - Ya estaba en la 1.0.1, y crece con el tamaño del plan.
   - Arreglarlo toca una entidad que usa toda la app, y quita un tercio, no todo.
   - **Va primero en la entrega 2, con su propuesta y su medida.** Antes, Carlos lo prueba con la 1.0.2 en el iPhone: es la primera medida en un teléfono.

**Lo que la entrega deja anotado.** No detiene la aceptación; va a la propuesta de la entrega 2:
- **O-147-2 · La hoja ofrece vacíos que no caben.** Desde una celda de 40 pies ofrece también los de 20, como «Otro grupo: pide motivo», y después el diálogo no los deja registrar. Viene de la 1.0.1;
- **O-147-3 · El orden de la hoja no es el mismo en todos los clientes.** Dentro de un grupo, la Web va por OR y Windows no: el `sort` de la hoja no desempata. En las capturas de Windows se ve: OR 269, 284, 250, 251. Android usa la misma máquina virtual de Dart que Windows; no se comprobó. Viene de la 1.0.1;
- **O-147-4 · «448 filas en 5 agencias».** El resumen cuenta como agencias las secciones «TRANSBORDOS», «VACIOS» y «AGREGADOS», y las filas de una sección pierden el nombre de su agencia. Viene de T-122, y la regla 6 de Yov lo extendió;
- **O-147-5 · Un grupo «sin número» con la posición mal formada se pierde sin aviso,** igual que con el número en blanco;
- **O-147-6 · Textos que no caben a 360 dp en las celdas de carga** («L5G1 C…»). Yov vio otros dos al mirar las capturas, en «Asignar vacío»: «…puerto y línea.» toca el rótulo «Celda reservada», y el rótulo de «Motivo» pisa el borde de «Marchamo». El código de esas partes no cambió: los tres vienen de la 1.0.1, y van con el frente de usabilidad del teléfono;
- **la matrícula repetida:** hoy la operación deja las dos celdas en una sola pieza, la de la última celda. Timonel propone que un plan así no se pueda publicar sin corregir. Decide Carlos, con la entrega 2;
- **una pregunta para Carlos, que no bloquea:** el destino final del listado, el POD cuando es distinto del POT, no sale en ninguna parte del BAPLIE de salida. El plan tampoco lo trae para lo que carga aquí. ¿Hace falta? Sería `LOC+83`, y es trabajo nuevo.

**Para la lista de publicación de la 1.0.2** (9.1 y 9.2 del informe):
- **los tres clientes se publican juntos, y un plan con «NO» no se opera con versiones mezcladas.** La operación guarda el BAPLIE como vino y cada dispositivo lo lee con su versión: la 1.0.1 lee una pieza `C:NO` donde la 1.0.2 lee 271 reservas;
- un viaje guardado en «Recientes» por la 1.0.1 desde un plan con «NO» conserva sus 709 contenedores hasta que se vuelve a abrir el archivo;
- el manual cambia en siete secciones: 3.2, 5.2, 7.8, 7.9, 8.2, 10 y el glosario. Lo pone al día Yov, con la 1.0.2 publicada.

**`CLAUDE.md`, corregido.** Decía que `CORPUS_A07.edi`, `CORPUS_A08.edi` y `LISTADO_A08.xlsx` están en la carpeta del corpus. Están sueltos en el Escritorio de Carlos, como anotó la 10.123, y ahí los encontró Timonel. Ahora lo dice, y nombra el caso A09.

**La aceptación de la entrega 1 la hace GLM 5.3 Flash, en Max** (10.137), en `C:\Proyectos\baystream-qa-r4`, movida a la punta de `t147-piloto4`. Su informe es `docs/t147/entrega1/aceptacion-glm.md`, y su evidencia, `build/t147/glm-e1/`. Con el caso A09 y mirando la pantalla (10.151). Lleva, en este orden:
1. la suite y `analyze` en una copia limpia de la punta;
2. las rojas contra `37be8a5`: 3, 12 y 10;
3. las cifras del caso contra 5.1, con el lector del producto;
4. el corpus, antes y después, con las dos copias suyas;
5. la Web del banco, el teléfono primero: 360 × 800 de día y de noche, y 1366 × 690 de noche. Los 22 pasos de cada recorrido, repetidos y mirados;
6. la medición en la Web: «después», sin frenar y con la CPU frenada 4 veces; y «antes», con la CPU frenada. El criterio: con la CPU frenada, la hoja está dibujada en menos de medio segundo;
7. lo que nadie miró en pantalla: un plan sintético con una matrícula repetida, con su aviso y sus dos celdas en Carga;
8. lo que el programador no pensó: «NO» en una sola celda, otro texto repetido y un listado con el POT vacío en unas filas; que la 1.0.1 abre el listado del caso que guarda la 1.0.2 y arma los mismos 23 grupos; y el BAPLIE de salida del caso después de tres cargas.

Windows, con un recorrido y una medición, va si queda sesión. Android no entra en esta aceptación.

**Lo que sigue:**
1. Carlos: el commit de la entrega (las 30 rutas de Timonel), el del informe de GLM de T-120 (10.154) y el de estas dos decisiones; mover `baystream-qa-r4` a la punta de `t147-piloto4`; y el prompt a GLM.
2. GLM: la aceptación. Mientras tanto, Timonel no corre Flutter.
3. Yov comprueba el dictamen contra la carpeta y escribe la lista de publicación de la 1.0.2.
4. Carlos publica la 1.0.2. Después, `master` se mezcla en `sprint-4`, y Yov pone 17.6 en `DESIGN.md` y el manual al día.
5. La entrega 2 de T-147, con su propuesta antes: las filas canceladas, las equivalencias guardadas, un tipo con varios códigos ISO, O-147-1 a O-147-5 y la matrícula repetida. El hallazgo 7 de la 10.151 se evalúa ahí.

**Siguen pendientes de Carlos:** cerrar la operación publicada del piloto y revisar en el iPhone las equivalencias de puerto que digan «Guardada en este dispositivo» (10.151); decir si las cuatro notas de la columna MARCHAMO significan siempre que la fila no se carga en este buque, que hace falta para la entrega 2; si Antigravity queda de respaldo (10.137), y desactivar las cuentas de demostración, que vencían el 14-nov (10.113).

### 10.154 · T-120, entrega 1: GLM volvió a medir, T120-ACC-01 se retira y la entrega queda aceptada con observaciones (20-nov)

**GLM 5.3 Flash, en Max, hizo la revisión que pedía la 10.152** (20-nov, hasta las 08:58; la sección «Revisión del 19-nov» de `docs/t120/entrega1/aceptacion-glm.md`, en `baystream-qa-r4`, sin commit; evidencia en `build/t120/glm-e1/revision/`). **Su dictamen, dicho de nuevo: pasa, con observaciones.**

**T120-ACC-01 se retira.** Las tres sondas, cada una a 1366 × 690 y a 360 × 800, con la letra a 1.0 y el tamaño dicho en la sonda:

| Caso | Tamaño | El título queda a | `pixels` | `maxScrollExtent` |
|---|---|---:|---:|---:|
| A · «Sin destino» con 30 contenedores | 1366 × 690 | 74 dp | 712 | 4 276 |
| A | 360 × 800 | 56 dp | 972 | 7 564 |
| B · «Sin destino» con una tarjeta | 1366 × 690 | 483 dp | 247 | 247 |
| B | 360 × 800 | 366 dp | 662 | 662 |
| C · un puerto con dos tarjetas | 1366 × 690 | 346 dp | 384 | 384 |
| C | 360 × 800 | 66 dp | 962 | 962 |

- con una lista larga, «Sin destino» deja el título arriba, igual que un puerto;
- con una lista corta, de «Sin destino» o de un puerto, el desplazamiento queda en su tope: no hay más que subir, y el título y las tarjetas están a la vista. **Era la lectura de la 10.152.** El defecto era de la sonda de la aceptación: corrió a 1366 × 690 sin decirlo, y con una lista de una tarjeta.

**El conteo del corpus, corregido, coincide.** Con los bloques cortados en `LOC+147`: `CORPUS_A01.edi`, 977 bloques, 50 refrigerados, 43 con `TMP` y los 43 de tipo refrigerado, ningún bloque sin `LOC+11`; USHOU 907, USMSY 40 y XXVSL 30. `CORPUS_A03.edi`, 10 refrigerados y 1 `TMP`; GTPBR 267 y USHOU 102. **Se retiran los dos «datos para O-120-1».**

**Lo que Yov comprobó contra la carpeta:**
- las cifras de las dos tablas son las de los cuatro registros de `revision/`, una por una;
- la primera corrida de B falló, y el registro lo enseña: con diez puertos, «Sin destino» cae en «Otros N puertos» y no tiene barra. GLM la repitió con dos puertos;
- `baystream-qa-r4` sigue idéntica a `d51646f` en 1 890 archivos de `lib/`, `test/`, `tool/`, `docs/` y la raíz. Lo único cambiado es su informe: 120 líneas más, sin borrar ninguna.

**Una frase de la revisión no se sostiene: «la última tarjeta queda cortada unos 40 a 48 dp».** La sonda compara el borde de abajo de la tarjeta, medido desde arriba de la ventana, con el alto de la vista, y no con su borde de abajo: 674 − 626 = 48 y 704 − 664 = 40. Con el desplazamiento en su tope, el final de la lista coincide con el borde de la vista. **Es una lectura de Yov, no una medición:** la prueba de la lista corta, en la entrega 2, comprueba también que la última tarjeta se ve entera.

**Queda decidido, como decía el punto 2 de la 10.152:**
- **la entrega 1 de T-120 queda aceptada con observaciones;**
- con la entrega 2 van: D9 precisado en `DESIGN.md` 18.5 («arriba, o toda la lista a la vista cuando no hay más que desplazar»); la prueba de la lista corta; y la prueba de la Lista con una matrícula repetida, que la sonda tampoco llegó a construir esta vez (0 tarjetas, sin excepción). Desde la 10.153 el lector avisa esa matrícula;
- **siguen abiertas, con la entrega 2:** O-120-4, el parpadeo de D9, que nadie ha mirado en pantalla; y O-120-5, que en el teléfono la fila «Carga especial» enseñe siempre sus tres chips. La propone Yov y la decide Carlos al pasar el prompt de la entrega 2;
- **la entrega 2 de T-120 sigue esperando a T-147** (10.151). Yov propone este orden cuando la 1.0.2 esté publicada: primero la propuesta de la entrega 2 de T-147, que es lo que necesita el próximo piloto, y después la entrega 2 de T-120. Decide Carlos.

**Lo que sigue:**
1. Carlos: el commit del informe de GLM, desde `baystream-qa-r4`, antes de mover esa carpeta a T-147 (10.153).
2. La entrega 2 de T-120, en el orden que decida Carlos.

### 10.155 · T-147, entrega 1: GLM la acepta sin hallazgos nuevos y Yov lo comprobó contra su carpeta; la 1.0.2 va a publicación, con su lista (20-nov)

**Carlos corrió los cuatro bloques de la 10.153 y la 10.154** (`57497db`, la entrega de Timonel, en `t147-piloto4`; `8fbc560`, la revisión de GLM de T-120; `87fd712`, las dos decisiones y `CLAUDE.md`; y `baystream-qa-r4`, movida a la punta de `t147-piloto4`) **y le pasó el prompt a GLM, en un chat nuevo.**

**El dictamen de GLM 5.3 Flash, en Max: PASA, sin hallazgos nuevos** (20-nov; `docs/t147/entrega1/aceptacion-glm.md`, sin commit; evidencia en `build/t147/glm-e1/`, 234 archivos, fuera de Git). Sobre dos copias limpias, una de `57497db` y otra de `37be8a5`, repitió:
- la suite, `+2280: All tests passed!`, y `analyze`, «No issues found!», en la copia limpia y en el Dart versionado;
- las rojas contra `37be8a5`: `+19 -3`, `+3 -12` y `+6 -10`. La prueba de escala cuenta 15.1 millones de lecturas donde el tope es 24 000;
- las cifras del caso, todas las de 5.1 de `S4-CASO-A09.md`, y un conteo suyo de segmentos: 709 bloques, 271 con «NO», 408 que cargan en GTSTC y ningún `LOC+13`;
- el corpus: «igual» en los otros doce `.edi` y en `LISTADO_A08.xlsx`, y distinto solo en los dos archivos del caso;
- tres recorridos de 22 capturas en la Web del banco (360 × 800 de día y de noche, y 1366 × 690 de noche) y uno en Windows, de noche;
- la medición, con el instrumento de Timonel;
- la matrícula repetida en pantalla, con un plan sintético;
- sus sondas: cinco planes y cuatro listados sintéticos, el listado que guarda la 1.0.2 abierto por la 1.0.1 y el BAPLIE de salida del caso después de tres cargas.

**La medición, de soltar el dedo a la hoja dibujada.** El caso A09 a 360 × 800, la celda 018-10-88, tres corridas de cada una en la Web y una en Windows. Las cifras son las de los registros de cada corrida:

| | GLM (20-nov, a mediodía) | Timonel (19-nov, de noche) |
|---|---|---|
| Web · tocar la celda | 40 a 42 ms | 34 a 37 ms |
| Web · al abrirse el teclado | 181 a 197 ms | 145 a 148 ms |
| Web · una tecla | 25 a 28 ms | 20 a 23 ms |
| **Web con la CPU frenada 4 veces · tocar la celda** | **237 a 261 ms** | 160 a 198 ms |
| Web con la CPU frenada · al abrirse el teclado | 1.15 a 1.17 s | 698 a 735 ms |
| Web con la CPU frenada · una tecla | 161 a 167 ms | 98 a 128 ms |
| Antes (`37be8a5`), con la CPU frenada · tocar la celda | 10.28 a 10.65 s | 5.58 a 5.74 s |
| Antes, con la CPU frenada · al abrirse el teclado | 11.09 a 11.75 s | 6.15 a 6.34 s |
| Antes, con la CPU frenada · una tecla | 1.02 a 1.09 s | 601 a 614 ms |
| Windows · tocar la celda | 59 ms | 18 a 51 ms |
| Windows · al abrirse el teclado | 115 ms | 79 a 101 ms |
| Windows · una tecla | 67 ms | 47 a 71 ms |

**El criterio de la aceptación se cumple en las tres corridas:** con la CPU frenada 4 veces, la hoja está dibujada en menos de medio segundo. Es la misma laptop, el mismo Chrome (157.0.8103.79), la misma celda y el mismo instrumento. A mediodía corrió más lenta que la noche anterior: en las medias, entre 1.2 y 1.3 veces sin frenar, y entre 1.4 y 1.8 con la CPU frenada. Por eso el «antes» de GLM casi dobla al de Timonel. Entre antes y después, la hoja abre de 28 a 43 veces más rápido, según la sesión. **Sigue sin medirse en un teléfono:** es el paso 6 de la prueba corta.

**Lo que queda al abrirse el teclado (O-147-1)** midió 1.15 a 1.17 s con la CPU frenada en la sesión de GLM, contra 0.7 s en la de Timonel. En el teléfono puede notarse. Carlos lo mira en el paso 7 de la prueba corta, antes de la propuesta de la entrega 2.

**Lo que Yov comprobó contra la carpeta y la evidencia** (20-nov, de 16:40 a 17:15):
- **`baystream-qa-r4` es `57497db` más el informe:** los 2 127 archivos versionados que Yov comparó son iguales, y lo único nuevo para Git es `docs/t147/entrega1/aceptacion-glm.md`;
- **las dos copias limpias son los dos commits:** en `lib/`, `test/`, `tool/`, `integration_test/`, `assets/`, `web/`, `windows/runner/` y los dos `pubspec`, 718 archivos iguales a `57497db` y 701 iguales a `37be8a5`. Encima solo hay sondas de GLM y, en la de antes, lo que pedía el encargo: los cinco archivos de las rojas, `t147_corpus.dart` y las nueve herramientas de la evidencia de Timonel, iguales byte a byte. El banco de «antes» es el código de la 1.0.1 con el instrumento de Timonel;
- **los registros:** la suite termina en `+2280: All tests passed!`, a los 2 min 23 s; los dos `analyze`, sin incidencias; las tres rojas, con los nombres de las 25 pruebas que fallan;
- **las cifras del caso:** `caso/glm-despues-como-vino.json` es igual al de Timonel en todo, menos en 16 tiempos;
- **el conteo de segmentos y la comparación del corpus,** leídos en sus archivos. En el «antes», el cruce del listado da 271 del plan fuera del listado donde el de Timonel da 0: GLM cruzó contra el plan como vino, y la 1.0.1 cuenta ahí las 271 «NO»; con el plan como vino no puede dar 0, así que Timonel cruzó contra la copia en blanco. Las otras siete cifras del cruce y las tres huellas son las mismas;
- **la medición:** las nueve corridas de la Web y la de Windows, una por una. Todas a 360 × 800 y en la celda 018-10-88; en la Web, la hoja ofrece las mismas filas antes y después;
- **los recorridos:** los tres de la Web y el de Windows tienen 22 capturas, terminan en «fin» y no registran errores de Flutter. En la Web, 84 peticiones servidas y ninguna cortada. Los textos de cada paso son los del caso: de «Carga: 408 pendientes, 135 llenos, 273 vacíos» a 405, 134 y 271 después de las tres cargas, con «POT JMKIN · POD BSNAS» y «Posición planificada: 018-02-82» en el lleno;
- **las capturas:** Yov miró ocho. Las cuatro de la matrícula repetida, la hoja y «Asignar vacío» con su motivo a 360 × 800, la hoja de noche en Windows y la tarjeta del plan con una «NO» fuera de la escala;
- **las sondas:** los cinco archivos dicen lo que dice el informe. El lleno de la salida es el OR 1, que en el listado trae POT COCTG y POD SAJED;
- **sin fugas:** ningún nombre, matrícula ni prefijo real del piloto en el informe ni en los 14 archivos de evidencia que Yov revisó;
- **la limpieza:** en `%TEMP%` no queda ningún archivo del caso ni la copia en blanco, y la carpeta de los perfiles de Chrome está vacía;
- **Yov no ejecutó Flutter.**

**T-147, entrega 1, queda aceptada. La candidata 1.0.2 es `57497db`.**

**Cuatro cosas del informe de GLM que no son como dice.** Ninguna toca un criterio ni cambia el dictamen. GLM las corrige en su mismo chat, sin correr nada, antes del commit del informe:
1. **Tres cifras de la tabla de la medición.** Dice 40.1 · 40.1 · 42.0, 181.1 · 181.1 · 197.2 y 1145.8 · 1145.8 · 1167.3. Sus registros dicen 41.2 · 40.1 · 42.0, 183.2 · 181.1 · 197.2 y 1167.7 · 1145.8 · 1167.3: en las tres filas, la primera corrida quedó con el número de la segunda. La fila del criterio está bien.
2. **La matrícula repetida** (el punto 13 del encargo):
   - la matrícula repetida es `XJZU5616792`, no `XKLU3034357`: su plan sintético cambió la segunda por la primera;
   - el informe dice que la pieza única no se puede operar. La sonda no la tocó: buscó la matrícula que ya no existe en ese plan. En su captura, la celda 018-00-82 se ve como cualquier carga pendiente;
   - dice que «el peso repetido se cuenta una vez». La bahía sigue diciendo 9 contenedores y pesa 140.3 t, donde el plan trae 148.2 t. Cuadra con sumar dos veces el peso de la última celda (20.6 t) en lugar de 28.5 y 20.6; la fila 82 dice 51.3 t por lo mismo.
3. **Las horas no son las del reloj.** La tabla va de 11:55 a 14:35, en tramos redondos. Sus archivos dicen otra cosa: `analyze` a las 11:57, la suite a las 12:00, la medición de 12:16 a 12:26, Windows de 13:08 a 13:16 y el informe a las 13:17. De las 11:55 a las 13:18 va menos de hora y media, no las 2 h 40 min de la tabla.
4. **Lo que quedó en `%TEMP%`.** Dice que los bancos compilados y la entrada de T-124 siguen dentro de las copias limpias. Ninguna de las dos tiene ya carpeta `build`. Quedan, y no lo dice, cuatro archivos suyos en `%TEMP%\t147-glm\` y sus ocho sondas en `tool\` de las copias. Nada de eso es del caso.

**La matrícula repetida, como quedó vista** (va a la propuesta de la entrega 2, con la regla que propuso Timonel en la 10.153):
- la tarjeta del viaje avisa «Matrículas repetidas en EQD: 1 contenedor · revisa esas celdas con quien hizo el plan», y el diálogo nombra las dos celdas;
- en Carga, la primera celda queda vacía y no responde al tocarla. El resumen cuenta una carga donde el plan trae dos: 407 pendientes y 134 llenos;
- la línea de la bahía cuenta 9 contenedores y suma dos veces el peso de la última celda;
- **qué pasa al tocar la segunda celda no se miró.**

**La lista de publicación de la 1.0.2 es `docs/piloto/PUBLICACION-1.0.2.md`** (735 líneas, 13 bloques de PowerShell). Sale de la lista de la 1.0.1, que corrió completa el 17-nov (10.144). Lo que cambia:
- **se mezcla `t147-piloto4` en `master`,** no `sprint-4`, que trae T-120 a medias. Entran las 30 rutas de la entrega y el informe de GLM, sin conflictos posibles: la rama sale de `v1.0.1`. Yov comprobó que ninguna de esas rutas está cambiada ni existe sin seguimiento en `proyecto-baystream`;
- **las versiones:** Android `1.0.2` con el `versionCode` 11; la MSIX 1.0.2.0, encima de la 1.0.1.0; el asistente 1.0.2.11; la Web `1.0.2`, compilación 11;
- **la carpeta `build\` de la 1.0.1 se aparta entera** en `C:\Proyectos\baystream-publicaciones\build-1.0.1`, con su MSIX (`CBB75D00…`) y su Web, para volver;
- **antes de empezar se coteja la Web en vivo.** Yov lo hizo el 20-nov, hacia las 17:00: `version.json`, `main.dart.js` y `flutter_bootstrap.js` tienen las tres huellas de la 10.144;
- **los tres clientes salen el mismo día, y un plan con «NO» no se opera con versiones mezcladas** (10.153). La lista lo pone arriba, en lo que hay que mirar antes de empezar y en la vuelta atrás;
- **la prueba corta es el caso A09, contra Firebase de verdad:** la laptop publica BUQUE HOTEL · VIAJE009A · GTSTC e importa el listado; **el iPhone, que es donde se trabó el piloto, abre la hoja de los vacíos** y asigna uno; el Honor carga un lleno; la laptop cierra la operación. Carlos anota cuánto tarda la hoja y qué pasa al subir el teclado. Los dos archivos están en el escritorio, en `BayStream_1.0.2_prueba_corta`, copiados del corpus;
- **el asistente:** el guion es el de la 1.0.1, que ya pasó su recorrido (10.145). Basta con instalarlo encima del 1.0.1.10 y abrir;
- **al terminar, `master` se mezcla en `sprint-4`** (8.2). Las dos ramas no cambiaron ninguna ruta en común desde la 1.0.1. La suite con T-120 y T-147 juntos no se corrió: es el paso 0 del siguiente prompt de programación;
- las observaciones O-146-5 y O-146-6 de la lista anterior, atendidas: cada bloque comprueba sus herramientas al empezar, y el de la Web lee de `firebase.json` qué carpeta publica.

**Yov no puede ejecutar PowerShell.** Los 13 bloques pasaron por un analizador de gramática, que no marca nada nuevo frente a los de la 1.0.1. No es el analizador de PowerShell. GLM lo puede correr sin ejecutar nada, como en la 10.143: es opcional, y lo decide Carlos.

**Lo que sigue:**
1. GLM corrige su informe, en el mismo chat. Yov lo comprueba.
2. Carlos: el commit de esta decisión con la lista, en `sprint-4`, y el del informe de GLM, en `t147-piloto4`.
3. Carlos publica la 1.0.2 con la lista. Mientras compila, ningún agente corre Flutter.
4. Yov lee el registro y anota la publicación. Pone 17.6 en `DESIGN.md` y el manual al día.
5. La propuesta de la entrega 2 de T-147 (Timonel), con lo que Carlos anote en el iPhone y con la matrícula repetida como quedó descrita aquí. Después, la entrega 2 de T-120 (10.154).

**Siguen pendientes de Carlos:** cerrar la operación publicada del piloto, que ahora es el punto 0.5 de la lista; revisar en el iPhone las equivalencias que digan «Guardada en este dispositivo» (10.151); decir si las cuatro notas de la columna MARCHAMO significan siempre que la fila no se carga en este buque, y si el BAPLIE de salida tiene que llevar el destino final (10.153); O-120-5 (10.154); si Antigravity queda de respaldo (10.137), y desactivar las cuentas de demostración, que vencían el 14-nov (10.113).

### 10.156 · GLM corrigió su informe de la aceptación de T-147 y Yov lo comprobó; dos respuestas de Carlos para la entrega 2: las filas con nota de cancelación no se cargan, y el destino final sale en el BAPLIE de salida (20-nov)

**Carlos corrió el bloque de la 10.155** (`4833b69`) **y le pasó a GLM la corrección de su informe.** Mientras GLM corregía, respondió las dos preguntas de la 10.153 (17:22).

**GLM corrigió las cuatro cosas de la 10.155** (20-nov, 17:26; `docs/t147/entrega1/aceptacion-glm.md`, ahora de 616 líneas, con una sección 16, «Revisión del 20-nov», de once puntos). Yov comparó el informe con su versión anterior, línea por línea:
- **la tabla de la medición** dice lo que dicen los registros, en el orden de las corridas. Al releerlos, GLM corrigió además el orden de otras dos filas;
- **la matrícula repetida** es `XJZU5616792`. El informe dice ahora que la sonda tocó el hueco y no la pieza, y que qué pasa al tocar la pieza queda sin mirar. De la bahía dice lo que se ve, 140.3 t donde el plan trae 148.2 t, sin explicación;
- **las horas salen de sus archivos,** cada tramo con el archivo que lo respalda: de las 11:57 a las 13:17. Dice cuáles tramos no dejaron archivo;
- **lo que quedó en `%TEMP%`** es lo que hay: las dos copias limpias sin carpeta `build`, sus ocho sondas y cuatro archivos sueltos, nada del caso.

El dictamen, la tabla de los puntos y los hallazgos no cambiaron. En `baystream-qa-r4` sigue cambiando solo el informe; la evidencia no se tocó (234 archivos, ninguno modificado después de las 13:19), y el informe sigue sin fugas. **El informe va al commit.** Su SHA-256 es `a70d439daf6fc64622b424ed53cfefb26ba28f786f839fa89709e1bd3f469743`, y el bloque de Git lo comprueba antes de agregarlo.

**Las dos respuestas de Carlos no cambian la 1.0.2.** Son de la entrega 2 de T-147, que lleva su propuesta antes.

**1. Las cuatro notas de la columna MARCHAMO significan siempre que la fila no se carga en este buque.** En palabras de Carlos: «esos contenedores quedaron cancelados y no se cargarán». Son «ROLEADO - CANCEL», «YA EMBARCADO -CANCEL», «CANCELADO» y «REEMPLAZO - CANCEL». El hallazgo 4 de la 10.151 queda confirmado como defecto. Lo que Yov contó en el caso A09, y que sirve de oráculo para la entrega 2:
- son 40 filas: 24 «ROLEADO - CANCEL», 7 «YA EMBARCADO -CANCEL», 7 «CANCELADO» y 2 «REEMPLAZO - CANCEL». 37 son llenos y 3, vacíos;
- **los 37 llenos cancelados son exactamente los 37 «llenos del listado que no están en el plan»:** ninguno está en el plan, y los otros 135 están todos;
- los 3 vacíos cancelados son los OR 156, 168 y 182, de 40HC a COTRB. **Hoy la hoja de los vacíos los ofrece:** el recorrido de la entrega 1 asigna el OR 156;
- **sin las 40, el listado trae 135 llenos y 273 vacíos: los 408 movimientos que el plan carga en GTSTC, exactos.**

Lo que la propuesta de la entrega 2 tiene que decir: cómo se reconoce una fila cancelada, y qué se hace con una nota parecida que no sea una de las cuatro; dónde se ve, en el resumen del listado, en el cruce y en la hoja de los vacíos, que no la puede ofrecer; y qué pasa si una fila cancelada ya se cargó.

**2. El destino final del listado tiene que salir en el BAPLIE de salida.** En palabras de Carlos: «sí, hagamos que salga». Es trabajo nuevo. Lo que Yov comprobó para la propuesta:
- **el segmento es `LOC+83`.** El manual de BAPLIE 2.2.1 de SMDG (06/2016) lo define como lugar de entrega, para el destino final. Es la misma cita que ya lleva `BaplieConstants.locFinalDestination`, de T-144;
- **el plan del piloto ya lo usa así:** los 301 contenedores de paso traen `LOC+83`, y en 273 es distinto de su `LOC+11`. Por ejemplo, `LOC+11` JMKIN con `LOC+83` BSNAS. Ninguno de los 408 que cargan en GTSTC lo trae;
- **en el caso son 169 de las 408 filas que se cargan:** 109 llenos y 60 vacíos traen un POD distinto del POT;
- **la app ya lo lee y lo enseña:** el lector guarda `LOC+83` en `finalDestination`, y el detalle del contenedor lo muestra como «Destino final», desde la 1.0.1. Lo que falta es escribirlo: `departure_baplie_writer.dart` escribe `LOC+9`, `LOC+11` y, con una fila guardada por la 1.0.1, `LOC+13`, y nada más.

Lo que la propuesta tiene que decir: `LOC+83` con el POD del listado cuando es distinto del POT, y si vale igual para los vacíos; qué manda si el plan ya trae un `LOC+83` distinto del listado; qué ve la 1.0.1 de un viaje que guarde la versión nueva; y cómo cambia la prueba de fidelidad de T-132. `LOC+11` sigue siendo el POT (10.153).

**Con estas dos respuestas, la propuesta de la entrega 2 ya no espera nada más de Carlos,** fuera de lo que anote en el iPhone en la prueba corta de la 1.0.2 (10.155). Sigue pendiente O-120-5, que es de T-120 (10.154).

**La lista de publicación cambia en dos líneas:** el punto 0.1 y el mensaje de una guardia del bloque 1 nombran ahora esta decisión, que es la que trae el bloque de Git del informe.

**Lo que sigue:**
1. Carlos: dos commits. El informe de GLM, desde `baystream-qa-r4` a `t147-piloto4`; y esta decisión con la lista, en `sprint-4`.
2. Carlos publica la 1.0.2 con la lista. Mientras compila, ningún agente corre Flutter.
3. Yov lee el registro y anota la publicación. Pone 17.6 en `DESIGN.md` y el manual al día.
4. La propuesta de la entrega 2 de T-147 (Timonel), ya con estas dos respuestas. Después, la entrega 2 de T-120 (10.154).

### 10.157 · La 1.0.2, publicada en los tres clientes, con la prueba corta del caso A09: en el teléfono, la hoja de los vacíos ya no se traba; `DESIGN.md` 17.6 y el manual de la 1.0.2 (20-nov, 19:30)

**Carlos corrió los dos bloques de la 10.156** (`a3a506f`, el informe de GLM, en `t147-piloto4`; `79bda34`, la decisión con la lista, en `sprint-4`) **y publicó la 1.0.2 con la lista** (`docs/piloto/PUBLICACION-1.0.2.md`, la de `79bda34`). Yov le pasó los bloques en el chat, en su orden, y Carlos los corrió de seguido: del primero al de la Web en vivo, de las 17:57 a las 18:11. El registro tiene la línea final de cada bloque, una vez cada una. Las huellas, los tamaños y las horas están en `build\t147\publicacion\registro.txt` de `baystream-rediseno`, fuera de Git.
- **Antes de empezar (17:57):** la Web en vivo era la 1.0.1 (10) del 17-nov, con sus tres huellas (bloque 0.6). El cotejo de las reglas (0.4) se saltó, como permite la lista. Lo que se mira a mano (Play en el 10, la operación del piloto 4 cerrada y ninguna de BUQUE HOTEL abierta) va por lo que dijo Carlos: que hizo todos los pasos «al pie de la letra».
- **La mezcla (17:57):** `master` en `99995db`, «Sprint 4: la 1.0.2, mezcla de t147-piloto4 a master», de `37be8a5` y `a3a506f`, con la etiqueta anotada `v1.0.2`. Su árbol es el de `a3a506f`: el código de `57497db`, que es el que aceptó GLM, más su informe.
- **`build\`, apartada (17:58)** en `C:\Proyectos\baystream-publicaciones\build-1.0.1`, con la MSIX 1.0.1.0 en su huella. Después, `flutter clean` y el `.zip` del SDK 13.13.1, de vuelta.
- **Android (18:00):** el AAB 1.0.2 (11), de 54 057 871 bytes (`519EC879E700B4458DA39DEC873F572642C232F984E8384357B54729AAA67396`), para la prueba interna de Play. De Play no hay captura.
- **Windows, la Release y la MSIX (18:03):** la Release 1.0.2.11 (`1.0.2+11`), con Firebase C++ 13.13.1 dentro del `.exe`. `BayStream_1.0.2.0.msix`, de 26 739 084 bytes (`5BA7BBFCB685ACD3295FBDCFABA479A7AF27BDE05127B562A7AC34D0988383C0`).
- **Windows, el asistente (18:04):** `BayStream_Setup_1.0.2.11.exe`, de 18 453 739 bytes (`2907D2E647C5B611BB519F5015CCB2DA226A93EA28ACAC1FB78A320EB448D186`), de la misma Release. Su manifiesto dice producción, publicable, 24 archivos, 5 excluidos y ningún aviso; va sin firma de código, como los anteriores. Está en `C:\Users\Public\BayStream-1.0.2`.
- **Windows, la laptop (18:04):** la copia de las dos carpetas de datos, en `C:\Proyectos\respaldo-almacen-20261120-1804`, y la MSIX 1.0.2.0, instalada encima de la 1.0.1.0.
- **La Web, al final (18:06):** la 1.0.2 (11), con `t92_verify` aprobado, publicada solo a Hosting. En vivo (18:11), las cinco cabeceras y un solo HSTS, en `/` y en `/privacidad.html`, y `version.json` dice 1.0.2 (11). Sus huellas, anotadas antes de publicar:
  - `version.json`: `614EF4DFF451449DEF152728CA079C931F4E043D697E72F1DBC36C2972949A0F`;
  - `main.dart.js`: `C322B8AC24131B2C9C73A44BE0EED4CB799BD548823F69DBB1CB91B567AC205C`;
  - `flutter_bootstrap.js`: `CCF17E681EB5D306643FCEBB9AAA8ADDB8AE088118C25CC3516C77A2BB45CEB0`.
- **`sprint-4`, al día (18:48):** `9d6c199`, «Sprint 4: mezcla de master a sprint-4, con la 1.0.2», de `79bda34` y `99995db` (bloque 8.2). Trae 31 rutas: las 30 de la entrega y el informe de GLM. Desde ahí, `docs/T147-RESULTADOS.md` también está en `baystream-rediseno`.

**Lo que Yov comprobó desde el equipo,** entre las 18:54 y las 19:00:
- en GitHub: `master` en `99995db`, la etiqueta `v1.0.2` sobre ese commit, `sprint-4` en `9d6c199` y `t147-piloto4` en `a3a506f`. El árbol de `99995db` es el de `a3a506f`, que frente a `57497db` solo suma el informe de GLM;
- en `proyecto-baystream\build`, el AAB, la MSIX y el asistente tienen el tamaño y la huella del registro, y el `.sha256` del asistente coincide. Su manifiesto dice lo de arriba, con Firebase C++ 13.13.1 pedido, extraído y dentro del `.exe`. La Release tiene 26 archivos, y `build\web`, 57, como en la 1.0.1;
- **las tres huellas de la Web en vivo son las del registro,** y `version.json` dice 1.0.2 (11);
- `SPRINT-4.md` y la lista no cambiaron con la mezcla de `sprint-4`;
- **lo que Yov no puede ver desde aquí:** Play, `C:\Users\Public`, `baystream-publicaciones`, la copia de los datos y la BayStream instalada. De eso vale el registro y lo que dijo Carlos.

**La prueba corta pasó completa** (Carlos, 18:50), contra Firebase de verdad, con el caso A09: la operación BUQUE HOTEL · VIAJE009A · GTSTC, publicada desde la laptop con el plan como vino y el listado con sus nueve tipos; el iPhone, por la Web, abre la hoja de los vacíos y asigna uno; el Honor carga un lleno, y la laptop cierra. **No hay capturas:** vale lo que dijo Carlos, que hizo todos los pasos «al pie de la letra» y que «todo funcionó correctamente».
- **En el teléfono, la hoja de los vacíos ya no se traba.** Carlos: «ya no se traba tampoco al abrir para meter un vacío en un slot que escoja y ya no se queda tantos segundos esperando, lo hace en aprox. 0.36 s». Es la primera medida en un teléfono de verdad. En el piloto, con la 1.0.1, eran unos 6 segundos por toque (10.151).
- **No dijo en cuál de los dos teléfonos lo midió, ni con qué.** Cuadra con el banco: ahí, después del toque, la hoja termina de subir entre 375 y 436 ms, que es su animación (sección 4 del informe de Timonel).
- **Del teclado no dijo nada aparte.** El paso 7 pedía anotar si la pantalla se queda pegada al subir el teclado, que es O-147-1. Yov se lo pregunta. O-147-1 sigue como estaba, y va a la propuesta de la entrega 2.
- **Las nueve equivalencias de tipo que se eligieron tienen que haber quedado guardadas en la laptop,** por cómo guarda la app (hallazgo 3 de la 10.85). Yov no lo vio. En el próximo listado saldrían como «Guardada en este dispositivo», y lo guardado manda; el lápiz las corrige. Es un punto de la entrega 2.

**El asistente 1.0.2.11:** Carlos lo instaló en «BayStream Prueba», encima del 1.0.1.10, y dijo que salió correcto. **Se puede repartir,** con su `.sha256` y su manifiesto. O-146-8 sigue como estaba (10.145): `windows/installer/` no cambió en la 1.0.2, así que instalar encima no borra los tres archivos viejos de un equipo que tuvo el 1.0.0.9. No hace daño.

**La 1.0.2 queda completa en los tres clientes, y la entrega 1 de T-147, cerrada.** Lleva los hallazgos 1, 2, 3 y 5 del piloto 4 (10.151). Quedan para la entrega 2 el 4, las equivalencias guardadas y el 6; el 7 se evalúa ahí.

**De la lista, para la próxima:**
- los diez bloques que se usaron corrieron sin errores de sintaxis. Ninguno había pasado por el analizador de PowerShell (10.155). Los tres que no se usaron siguen sin correr nunca: el cotejo de las reglas (0.4) y los dos de la vuelta atrás;
- pegados de seguido, del primero al de la Web en vivo pasaron 14 minutos;
- ninguna cifra salió distinta de la esperada: 24 archivos en la carga del asistente, 26 en la Release y 57 en la Web.

**Entre versiones** sigue valiendo lo de la 10.153: un plan con «NO» no se opera con versiones mezcladas, y un viaje guardado en «Recientes» por la 1.0.1 desde un plan con «NO» conserva sus 709 contenedores hasta que se vuelve a abrir el archivo.

**`DESIGN.md` 17.6, puesto.** Es el texto de la sección 9.3 del informe de Timonel. Yov lo comprobó contra el código de `9d6c199`: los títulos de los dos avisos, sus líneas de resumen y las tres líneas del listado están tal cual (`voyage_summary_card.dart`, `baplie_parser_service.dart`, `export_list_import_page.dart` y `loading_controls.dart`). Yov sumó dos cosas, leídas en ese código: la frase de cada diálogo, y que el diálogo de la carga es uno solo con tres títulos, así que «POT … · POD …» sale también en «Corregir carga».

**El manual de la 1.0.2** es un archivo nuevo, `docs/MANUAL-USUARIO-1.0.2.md`. El de la 1.0.1 no se toca, como no se tocó el de la 1.0.0.
- **Cambian las siete secciones de 9.2 del informe:** 3.2, 5.2, 7.8, 7.9, 8.2, 10 y el glosario. Además, la portada, los números de versión de 2.1 y la lista final de lo no recorrido.
- **No lleva capturas nuevas.** Sus 46 figuras son las de la 1.0.0 y la 1.0.1. Con los datos del manual, lo que cambia en la 1.0.2 no sale en ninguna: sus planes no traen «NO» ni celdas reservadas, y su listado trae el mismo puerto en POT y en POD (`tool/t73_listado_sintetico.py`). Yov miró la figura 35: tres equivalencias, las tres con respaldo, y ninguna pendiente.
- **Lo nuevo va con los textos de la app, leídos en el código,** y marcado «(no recorrido en esta edición)».
- **En 7.9, el vacío se carga tocando la celda reservada,** que es el camino del muelle y el que se trabó en el piloto. El manual solo contaba «Acciones» → «Asignar vacío», que queda como el otro camino.
- **En 8.2 dice lo que hace la 1.0.2:** `LOC+11` lleva el POT, `LOC+13` ya no sale y el destino final del listado no se escribe. Cambia con la entrega 2 (10.156).

**Para volver a la 1.0.1:** la sección 9 de la lista. La carpeta `build\` de esa versión está entera en `build-1.0.1`, con su MSIX (`CBB75D00…`). La vuelta de la MSIX sigue sin probar (10.143).

**La entrega 2 de T-147. Lo propone Yov y queda aprobado cuando Carlos le pasa el prompt a Timonel:**
- **sigue en su carpeta y en su rama,** `C:\Proyectos\baystream-t147` y `t147-piloto4`, adelantada a `v1.0.2`. Así la versión siguiente lleva solo los arreglos del piloto, y T-120 sigue en `sprint-4` (10.151). La propuesta dice cuáles de sus archivos están entre las rutas que separan a `sprint-4` de `master` (38 hoy), para saber antes dónde puede haber conflicto al mezclar;
- **primero la propuesta, solo en `docs/`:** una parte nueva al final de `docs/T147-RESULTADOS.md`. Lleva O-147-1, las filas canceladas y el destino final en `LOC+83` (10.156), las equivalencias guardadas, un tipo con varios códigos ISO, la matrícula repetida, O-147-2 a O-147-5 y la evaluación del hallazgo 7. Dice si va en una entrega o en dos y con qué versión, y trae las decisiones que le tocan a Carlos, cada una con su recomendación;
- **el paso 0 corre lo que nadie ha corrido:** la suite y `analyze` con T-120 y T-147 juntos, en una copia limpia de `9d6c199`. Se esperan 2393 pruebas: las 2340 de `sprint-4` más las 53 de T-147. Si no sale así, Timonel lo informa y no corrige: es de `sprint-4`;
- la hace Timonel (Claude Opus 5.5, en Alto). El prompt está en el documento del proyecto `BayStream_Publicacion_1.0.2_20nov.md`.

**Lo que sigue:**
1. Carlos: el commit de esta decisión, con `DESIGN.md` y el manual, en `baystream-rediseno`.
2. Carlos: adelantar `baystream-t147` a `v1.0.2` y pasarle a Timonel el prompt de la propuesta, en un chat nuevo abierto en esa carpeta.
3. Timonel: el paso 0 y la propuesta. No toca código.
4. Yov revisa la propuesta contra el código y el caso, y le lleva a Carlos las decisiones.
5. Después, la entrega 2 de T-120 (10.154).

**Siguen pendientes de Carlos:** decir en cuál teléfono midió los 0.36 s y si la pantalla se queda pegada al subir el teclado; revisar en el iPhone las equivalencias que digan «Guardada en este dispositivo» (10.151); O-120-5 (10.154); si Antigravity queda de respaldo (10.137), y desactivar las cuentas de demostración, que vencían el 14-nov (10.113).

### 10.158 · Carlos: los 0.36 s son del iPhone, por la Web, y al subir el teclado la pantalla ya no se queda pegada; O-147-1 deja de ir primero en la entrega 2 (20-nov, 19:40)

**Carlos corrió los dos bloques de la 10.157** (hacia las 19:20): `sprint-4` está en `67692ee`, con la decisión, `DESIGN.md` 17.6 y el manual de la 1.0.2; y `baystream-t147` quedó adelantada a `99995db`, la `v1.0.2`, y subida. Yov lo comprobó en GitHub.

**Y respondió lo que faltaba de la prueba corta** (19:26): «En el iPhone desde web, y no se quedó ya pegada la pantalla».
- **Los 0.36 s de la hoja son del iPhone, por la Web:** el mismo teléfono y el mismo cliente donde se trabó el piloto 4 (10.151). Con qué lo midió no quedó dicho.
- **Al subir el teclado, la pantalla ya no se queda pegada.** Es el paso 7 de la prueba corta, con el caso A09: 438 contenedores, 271 celdas reservadas y 276 vacíos en el listado. Era lo que quedaba de O-147-1 a la vista: en el banco, 0.15 s, y de 0.7 a 1.2 s con la CPU frenada (10.153 y 10.155).
- **Lo que no se probó:** el teclado en el Honor, donde el paso 10 solo abre la hoja; y un plan más grande que el del caso. O-147-1 crece con el tamaño del plan, no con el listado.

**O-147-1 deja de ir primero en la entrega 2.** La 10.153 lo ponía primero, a la espera de esta prueba. En el teléfono del piloto, con un plan del tamaño del piloto, no se nota: ya no es lo que necesita el próximo piloto. Sigue en la propuesta, como P6, y Timonel dice ahí si hay un arreglo corto y sin riesgo para esta entrega o si conviene dejarlo para el frente de usabilidad del teléfono, con su medida en el Honor. Lo propone Yov; decide Carlos, con la propuesta.

**El prompt de la propuesta no se reescribe: se le suma una línea,** que Carlos le pasa a Timonel junto con el prompt, o en el mismo chat si ya se lo pasó. Dice lo de arriba y manda leer esta decisión. Está en el documento del proyecto `BayStream_Publicacion_1.0.2_20nov.md`.

**Lo que sigue:**
1. Carlos: el commit de esta decisión, en `baystream-rediseno`, y la línea a Timonel.
2. Timonel: el paso 0 y la propuesta de la entrega 2 de T-147 (10.157).
3. Yov revisa la propuesta y le lleva a Carlos las decisiones. Después, la entrega 2 de T-120 (10.154).

**Siguen pendientes de Carlos:** revisar en el iPhone las equivalencias que digan «Guardada en este dispositivo» (10.151); O-120-5 (10.154); si Antigravity queda de respaldo (10.137), y desactivar las cuentas de demostración, que vencían el 14-nov (10.113).

### 10.159 · T-147, entrega 2: la propuesta de Timonel, revisada; `sprint-4` da 2393 con T-120 y T-147 juntos; dieciséis decisiones para Carlos (20-nov, 21:20)

**Carlos corrió el bloque de la 10.158** (`461f8e3`, 19:30) **y le pasó a Timonel el prompt de la propuesta, con la línea de la 10.158.** Timonel entregó a las 20:48: la parte «Entrega 2 · Propuesta» de `docs/T147-RESULTADOS.md`, 761 líneas al final del informe, todavía sin commit, con la evidencia en `build/t147/e2/propuesta/`. No programó: es la fase 1.

**Lo que Yov comprobó contra la carpeta, el código y el caso:**
- **solo cambió el informe.** `lib/`, `test/`, `tool/`, `integration_test/` y `pubspec.*` de `baystream-t147` son los de `99995db` (673 archivos, comparados por su blob), y las 500 líneas de la entrega 1 siguen igual;
- **el paso 0.** La copia limpia es `9d6c199` (689 archivos de código, por su blob). `analyze` da «No issues found!», y la suite, `+2393: All tests passed!`, sin omitidas (20:09 a 20:11). **T-120 y T-147 conviven, y el piso de `sprint-4` es 2393;**
- **las cifras del caso, contadas aparte por Yov** desde los dos archivos anonimizados, sin el lector del producto. Coinciden todas:
  - las 40 canceladas: 24, 7, 7 y 2; 37 llenos y 3 vacíos; ninguna trae cifras, CONTENIDO no dice CANCEL en ninguna fila, y el plan no trae ninguna;
  - los tipos y los POT, con ellas y sin ellas. Sin ellas, lo que el listado carga por puerto es lo que el plan descarga: COTRB 213, JMKIN 123, COCTG 66 y COBAQ 6;
  - las 169 filas con el POD distinto del POT, 109 llenos y 60 vacíos (52 de JMKIN a CNTAO y 8 de COCTG a BRPNG), y los 36 POD del listado, todos con forma de UN/LOCODE;
  - los 301 `LOC+83` del plan: su lugar, detrás de `LOC+11` (198 antes de `LOC+76` y 103 antes de `RFF`); los dos que no tienen forma, «CO» y «JM»; y los 40 vacíos de paso que lo traen;
  - las 16 celdas sin dueño, código por código, y los llenos de cada tipo en el plan (20TK: 22K2 5, 22T1 3, 22T0 2 y 22T6 1; 40HC: 45G1 60 y 45G0 10; 20ST: 22G1 19 y 22G0 1);
  - los 14 grupos unidos: cuadran los 14;
- **la medida de O-147-1:** las 12 corridas de `medicion-o147-1.json` son las de la tabla. La copia del prototipo volvió a `99995db` (403 archivos de `lib/` y `test/`);
- **la matrícula repetida, en sus capturas.** Yov miró dos: la segunda celda abre «Confirmar carga», con «sin OR en el listado», y queda «Cargado»; la de al lado queda vacía;
- **una veintena de citas del código de `v1.0.2`,** todas ciertas. Entre ellas: lo guardado manda sobre los contenedores, el dispositivo guarda una sola tabla, `find` devuelve la operación cerrada, y la app pide «cierra la operación y publica una nueva», que hoy no se puede hacer;
- **el caso A08 no cambia con las canceladas:** su listado no trae ninguna nota con CANCEL;
- ninguno de los 24 archivos que propone tocar está entre las 39 rutas que separan a `sprint-4` de `v1.0.2`. Son 39 y no 38, por el manual de la 1.0.2;
- **el informe no trae nombres ni matrículas reales.**

**Lo que la propuesta enseña y no estaba anotado:**
- **las 16 celdas «de otro grupo» son exactamente lo que les sobra a siete grupos** (P4). Si un tipo del listado puede llenar más de un código del plan, los 23 grupos quedan en 14 y los 14 cuadran. Con las canceladas fuera, el cruce del caso sale limpio;
- **la importación del caso guarda 16 equivalencias en el dispositivo, no nueve:** los nueve tipos elegidos, seis deducidos y una línea. La 10.157 decía nueve;
- **O-147-2 es peor desde una celda de 20 pies:** la hoja ofrece 274 vacíos, y 250 no caben;
- **la matrícula repetida** (P5): la segunda celda se carga como cualquier lleno y la primera no responde nunca. Las 7.9 t que faltan en Carga salen de la proyección, que pone dos veces el contenedor de la última celda;
- **el hallazgo 7 son dos cosas.** Una es un callejón: cerrada una operación, no se puede publicar otra del mismo buque, viaje y puerto, y eso es justo lo que la app manda hacer cuando el plan cambia. La otra, corregir el plan de una operación abierta, es del tamaño de T-127 y toca las reglas de Firestore;
- **O-147-1 tiene un arreglo corto:** guardar la huella del viaje. Medido en el banco, el teclado baja de 153 a 81 ms, y de 679 a 391 ms con la CPU frenada.

**La propuesta, en corto.** Dos partes en la misma rama, cada una con su revisión y su aceptación, y la versión `1.0.3+12`:
- **2a, lo que necesita el próximo piloto** (8.5 h de Timonel): las filas canceladas (P1); «también llena», que deja a un tipo del listado llenar varios códigos del plan (P4); las equivalencias guardadas, que dejan de mandar sobre el plan (P3); el destino final en `LOC+83` (P2), y la hoja, que deja de ofrecer lo que no cabe y va por OR (O-147-2 y O-147-3);
- **2b, el resto** (7.5 h): la matrícula repetida (P5), abrir otra operación después de cerrar (P8 a), la huella del viaje (P6), las agencias y sus secciones (O-147-4) y el aviso de la celda sin número mal formada (O-147-5);
- `DESIGN.md` va en su informe, como 17.7, y lo pone Yov al mezclar;
- **nada de lo que guarda deja de abrirlo la 1.0.2.** Lo que no se opera con versiones mezcladas sigue siendo el plan con «NO» y, con P8 a), una operación publicada después de cerrar otra de la misma escala.

**Lo que no se comprobó,** y el informe lo dice: el orden de la hoja en Android, porque la app mínima no se instaló en los emuladores; lo guardado en el iPhone y en la laptop; P8, leído y no ejecutado; las reglas de P1 a P5, que están probadas como cuentas sobre el caso y no como código, y Windows, sin banco en esta fase.

**Lo que Yov propone distinto, o suma:**
1. **D2: con motivo, no bloqueado.** Timonel propone que el muelle no pueda registrar un lleno que el plan trae y el listado cancela, como pasa con lo que cancela la oficina. La diferencia es quién lo destraba. Una cancelación de la oficina la deshace la oficina en segundos; una del listado solo sale con un Excel corregido. Si el contenedor llega al gancho, el muelle tiene que poder registrar lo que subió. Yov propone que pida motivo y quede como conflicto para la oficina: es el mismo conflicto que la propuesta ya define para la fila que se cargó antes de la revisión.
2. **D16, nueva: el código ISO del vacío en el BAPLIE de salida.** Con «también llena», un vacío 40HC puede quedar en una celda que el plan reservó como 45G0. La propuesta lo escribe con el código principal de su tipo, 45G1, que es lo que pasa hoy. Yov propone que salga con el código de la celda cuando es uno de los declarados: es lo que la línea planificó para esa posición, y el listado no sabe más. En el caso son 16 celdas.
3. **Un código del plan, un solo tipo del listado.** La propuesta no dice qué pasa si dos tipos declaran el mismo código. Yov propone que no se pueda: los grupos dejarían de contarse bien.
4. **D1: qué palabras, solas, quieren decir que no se carga.** La regla de Timonel es prudente: sin CANCEL, la fila se carga y el resumen la avisa. Pero «ROLEADO» o «YA EMBARCADO», sin más, parecen decir lo mismo que con CANCEL. Lo sabe Carlos.
5. **P8 a) pesa más de lo que parece.** Mientras no salga, publicar y cerrar una operación con el archivo de verdad, como ensayo, impide operarla después. Y la prueba corta de la versión siguiente no puede repetir BUQUE HOTEL · VIAJE009A en la laptop, que ya la cerró: Yov prepara el caso con otro viaje, o P8 a) entra en la primera parte.
6. **D15 depende de la fecha del próximo piloto,** que Yov no sabe.

**Las decisiones.** De D1 a D15 son las de Timonel (E2-9.7 de su informe); D16 es de Yov.

| | La decisión | Timonel recomienda | Yov |
|---|---|---|---|
| D1 | Una nota en MARCHAMO que no dice CANCEL ni parece un marchamo | Se carga y se avisa | De acuerdo. Carlos dice si «ROLEADO» o «YA EMBARCADO», solos, también son «no se carga» |
| D2 | Un lleno que el plan trae y el listado cancela, en el muelle | No se registra | **Con motivo,** y queda como conflicto para la oficina |
| D3 | Reconocer la cancelación también en CONTENIDO | Sí | Sí |
| D4 | `LOC+83` también para los vacíos | Sí | Sí |
| D5 | Un POD sin forma de UN/LOCODE | No se escribe, y se avisa | Sí |
| D6 | El plan trae un `LOC+83` distinto del listado | Manda el listado, con un aviso | Sí |
| D7 | A qué se atan las equivalencias guardadas | Al dispositivo; solo tipos y líneas; nunca contra el plan | Sí |
| D8 | Las 33 de puerto del iPhone | Dejan de usarse y se quitan desde una tarjeta; no se borran solas | Sí |
| D9 | Un tipo con varios códigos | «También llena», declarado al importar | Sí, con un solo tipo por código |
| D10 | El respaldo repartido (40HC: 60 y 10) | Se propone sola, con el más frecuente como principal | Sí |
| D11 | La matrícula repetida | No entra a la nube; en el dispositivo solo, se opera con una banda | Sí |
| D12 | O-147-1 | La huella guardada, en la 2b | Sí |
| D13 | ¿«TRANSBORDOS» y «VACIOS» son de la agencia de arriba? | Cree que sí, y lo pregunta | Lo sabe Carlos |
| D14 | El hallazgo 7 | Abrir otra después de cerrar, en la 2b; corregir el plan de una operación abierta, en su tarea | Sí |
| D15 | Una versión o dos | Dos partes; una sola 1.0.3 si el piloto da tiempo, y 1.0.4 para la 2b si no | Sí. Falta la fecha del piloto |
| D16 | El código ISO, en la salida, de un vacío en una celda de otro código declarado | El principal de su tipo, como hoy | **El de la celda** |

**Lo que sigue:**
1. Carlos: dos commits. La propuesta, en `t147-piloto4`; esta decisión, en `sprint-4`.
2. Carlos responde las dieciséis.
3. Yov escribe la decisión con las respuestas y el mensaje de arranque de la parte 2a, para el mismo chat de Timonel.
4. Timonel programa la 2a, Yov la revisa y GLM la acepta. Después, la 2b.

**Siguen pendientes de Carlos:** revisar en el iPhone las equivalencias que digan «Guardada en este dispositivo» (10.151); O-120-5 (10.154); si Antigravity queda de respaldo (10.137), y desactivar las cuentas de demostración, que vencían el 14-nov (10.113). Las dos copias de `%TEMP%\t147-e2\`, de 2.9 GB, se pueden borrar cuando termine la entrega 2.

### 10.160 · T-147, entrega 2: las respuestas de Carlos; la propuesta queda aprobada con cuatro cambios y empieza la parte 2a (20-nov, 21:40)

**Carlos corrió los dos bloques de la 10.159** (21:09): `t147-piloto4` está en `adbbefd`, con la propuesta, y `sprint-4`, en `938971b`. **Y respondió las cinco decisiones que pedían un dato suyo** (21:11). Las otras once quedan como las recomendaron Timonel y Yov: D3 a D12 y D14.

**Las respuestas:**
- **D1: «ROLEADO» y «YA EMBARCADO», solas, también quieren decir que la fila no se carga.** En sus palabras: «también son no se carga». Cualquier otra nota sin cifras sigue como propone Timonel: la fila se carga y el resumen la avisa.
- **D2: con motivo.** Carlos dio por buena la recomendación de Yov. Un lleno que el plan trae y el listado cancela se puede registrar en el muelle, con su motivo, y le sale a la oficina como conflicto. No se bloquea.
- **D15: no hay fecha para el próximo piloto.** «Aún no sé, así que podemos pulir bien.» Las dos partes salen juntas, en una sola 1.0.3. El orden no cambia: primero la 2a y después la 2b, cada una con su revisión y su aceptación.
- **D16: lo dejó en manos de Yov** («como tú quieras»). Manda el código del plan; la regla está abajo.
- **D13: la pregunta no se entendió** («¿cómo así?»). Yov se la vuelve a hacer con el listado a la vista. Es de la parte 2b y no detiene la 2a.

**Los cuatro cambios a la propuesta:**
1. **La cancelación se reconoce por tres notas** (D1 y D3): la palabra CANCEL, con sus formas; «ROLEADO», y «YA EMBARCADO». Enteras, sin mirar mayúsculas ni tildes, en MARCHAMO o en CONTENIDO. Timonel escribe en su informe la expresión exacta, con el femenino y el plural.
2. **Una fila cancelada no se ofrece, pero se puede cargar con motivo** (D2).
   - El lleno que el plan trae y el listado cancela: al tocar su celda, el diálogo pide motivo y dice por qué.
   - El vacío cancelado: la hoja y «Asignar vacío» no lo ofrecen. Si se busca por su OR o su número, sale marcado y se puede asignar con motivo. Es la misma regla, que Yov extiende al vacío.
   - La carga queda como conflicto para la oficina: el mismo que la propuesta ya define para la fila que se cargó antes de la revisión que la cancela.
3. **En el BAPLIE de salida manda el código ISO del plan cuando el tipo del listado lo llena** (D16). Una carga sale con el código que el plan trae para esa pieza: el de su grupo, si es un lleno; el de su celda, si es un vacío asignado. Solo si ese código no es uno de los que su tipo llena sale el principal de su tipo, como hoy, y el cruce lo cuenta como dato distinto.
   - Hoy el escritor cambia siempre el código por el de la fila (`departure_baplie_writer.dart:434-436`), para llenos y vacíos. Con el caso, 17 llenos saldrían con un código distinto del que planificó la línea, y hasta 16 vacíos.
   - La pregunta era por los vacíos. Yov la extiende a los llenos, que es la misma razón con más fuerza: el plan trae el código de ese contenedor, con su matrícula.
   - Con el caso y sus códigos declarados, las 408 cargas tienen que salir con el código del plan. Esta vez la sonda las registra y lo cuenta.
4. **Un código del plan, un solo tipo del listado** (D9). Si dos tipos declaran el mismo código, la importación no sigue y la pantalla dice cuáles.

**La versión es `1.0.3+12`,** con las dos partes (D15). No se publica hasta que la 2b esté aceptada. Su prueba corta puede repetir el caso A09, porque abrir otra operación después de cerrar (P8 a) ya va adentro.

**La parte 2a,** en este orden: las filas canceladas (P1), «también llena» (P4), las equivalencias guardadas (P3), el destino final en `LOC+83` (P2) y la hoja (O-147-2 y O-147-3), con los cuatro cambios. La programa Timonel en el mismo chat de la propuesta, la revisa Yov y la acepta GLM (10.137). Lo que la propuesta dejó como cuenta, ahora se corre: las 408 cargas con sus 470 `LOC+83` y sus códigos, y los llenos con «también llena». El mensaje de arranque está en el documento del proyecto `BayStream_T147_e2_propuesta_20nov.md`.

**D13, vuelta a preguntar.** En el listado del caso, el Excel trae estos renglones de título, en este orden:

| Título | Filas debajo | Línea |
|---|---|---|
| «AGENCIA 1 S.A.» | 141 llenos | `LGH` |
| «TRANSBORDOS» | 6 llenos | `LGH` |
| «VACIOS» | 187 vacíos | `LGH` |
| «AGENCIA 2 S.A.» | 19 llenos y 34 vacíos | `LNJ` |
| «AGREGADOS» | 6 llenos y 55 vacíos | `LGH` |

Hoy la app cuenta los cinco títulos como agencias: «448 filas en 5 agencias». La pregunta es si los 6 de «TRANSBORDOS» y los 187 de «VACIOS» son de la primera agencia, la de arriba. Son de su misma línea. Si lo son, el resumen diría «2 agencias», la primera con 334 filas, y «AGREGADOS» seguiría contándose sola (10.50).

**Lo que sigue:**
1. Carlos: el commit de esta decisión, y el mensaje de arranque a Timonel, en el mismo chat de la propuesta.
2. Timonel: la parte 2a. Mientras programa, ningún otro agente corre Flutter.
3. Yov la revisa contra la carpeta y el caso; GLM la acepta.
4. La parte 2b, con D13 respondida. Después se publica la 1.0.3, y sigue la entrega 2 de T-120 (10.154).

**Siguen pendientes de Carlos:** responder D13; O-120-5 (10.154); si Antigravity queda de respaldo (10.137), y desactivar las cuentas de demostración, que vencían el 14-nov (10.113). Las equivalencias del iPhone se podrán ver y quitar con la 1.0.3 (D8).

### 10.161 · D13, respondida: «TRANSBORDOS» y «VACIOS» son de la agencia de arriba (20-nov, 21:45)

**Carlos respondió la pregunta que quedaba** (21:33), con el listado del caso a la vista (10.160): **sí,** los 6 de «TRANSBORDOS» y los 187 de «VACIOS» son de la primera agencia.
- **Una sección es de la agencia de arriba.** «TRANSBORDOS» y «VACIOS» dejan de contarse como agencias, y sus filas conservan el nombre de la suya. Es O-147-4, como lo propuso Timonel (E2-P7 de su informe), y va en la parte 2b.
- **Con el caso, el resumen dirá «448 filas en 2 agencias»:** la primera con 334 filas (141, más 6 de «TRANSBORDOS» y 187 de «VACIOS») y la segunda con 53. «AGREGADOS», con 61, se sigue contando sola (10.50).
- **No cambia nada de la parte 2a.** Carlos se lo pasa a Timonel en una línea, en el mismo chat.

**Con esto, las dieciséis decisiones de la 10.159 están respondidas,** y la entrega 2 no espera nada más de Carlos.

**Lo que sigue** es lo de la 10.160: el commit de las dos decisiones, el mensaje de arranque a Timonel y la parte 2a.

**Siguen pendientes de Carlos:** O-120-5 (10.154); si Antigravity queda de respaldo (10.137), y desactivar las cuentas de demostración, que vencían el 14-nov (10.113).

### 10.162 · T-147, entrega 2, parte 2a: revisada por Yov, sin correcciones; va a la aceptación de GLM, con dos observaciones para la 2b (21-nov, 00:20)

**Carlos corrió el bloque de las 10.160 y 10.161** (`4e44598`) **y le pasó a Timonel el mensaje de arranque.** Timonel leyó las decisiones 10.159 a 10.161, programó y validó la parte 2a entre las 21:42 y las 23:02, en una sola ventana de Flutter, y la entregó sin commit. No empezó la 2b.

**Lo que trae:** las filas canceladas (P1), «también llena» (P4), las equivalencias guardadas (P3), el destino final en `LOC+83` (P2) y la hoja (O-147-2 y O-147-3), con los cuatro cambios de la 10.160. Son 13 archivos de `lib/`, las dos líneas de la versión (`1.0.3+12` y `1.0.3.0`), 77 pruebas nuevas en cinco archivos, con su soporte y su accesorio, cuatro archivos de pruebas que ya existían, tres herramientas y la parte «Entrega 2 · Parte 2a» de `docs/T147-RESULTADOS.md`.

**Lo que Yov comprobó contra la carpeta y la evidencia** (`build/t147/e2a/`):
- **las rutas.** Contra `adbbefd`, por su blob, cambian 19 archivos y el informe, y hay 9 nuevos: son las 29 de su bloque y ninguna más. `pubspec.lock`, `lib/main.dart`, los dos congelados y los tres archivos que tenía que evitar no cambian. Ninguna de las 29 está entre las 39 rutas que separan a `sprint-4` de `v1.0.2`;
- **la suite y `analyze`, después del último cambio.** El último archivo es de las 22:30 y las corridas van de las 22:50 a las 22:55: `+2357: All tests passed!`, sin omitidas ni fallidas, y «No issues found!», en la carpeta y en la copia limpia. Los 28 archivos del manifiesto de la copia limpia tienen la huella que tienen hoy en la carpeta. **El piso de `t147-piloto4` sube de 2280 a 2357.** Al mezclar con `sprint-4` se esperan 2470, que son 2393 más 77; se comprueba entonces;
- **las rojas contra `v1.0.2`:** fallan 20, 11, 10, 11 y 8, y pasan 4, 3, 3, 5 y 2. Son 60 y 17;
- **las cifras del caso** (`caso-2a.json`): las de la 10.159, todas. Y lo que era cuenta ya está corrido:
  - 408 cargas registradas, 137 por su número y 271 vacíos asignados, sin ningún conflicto;
  - la salida, con 709 contenedores, **470 `LOC+83`** y ningún `LOC+13`;
  - **408 de 408 cargas con el código ISO del plan,** 16 de ellas vacíos en una celda de otro código de su tipo;
  - la herramienta compara el texto de la salida con el plan, no consigo misma;
- **la 1.0.2 abre lo que guarda la nueva.** El listado del caso, con sus 11 códigos declarados en la clave nueva `typeFamilies`, leído por el código de `v1.0.2`, da sus cifras de siempre: 135 de 172, 23 grupos, cuadran 7, y 17 con datos distintos;
- **el corpus:** los trece `.edi` y `LISTADO_A08.xlsx`, iguales. Yov leyó aparte ese listado: su columna MARCHAMO viene vacía y su CONTENIDO no trae ninguna de las tres notas;
- **la medición:** las 18 corridas de `medicion.json` son las de la tabla, y las horas de sus pasos dicen que la última serie se alternó de verdad. Con la CPU frenada, de tocar la celda a la hoja dibujada: 151 a 156 ms con la 1.0.2, y 153 a 159 ms con la 2a;
- **nombres y matrículas reales:** ninguno en las 29 rutas. El listado guardado de las pruebas es sintético;
- ningún `// ignore:` nuevo y ninguna dependencia nueva.

**El código, leído entero:** el diff de los trece archivos de `lib/`, unas 1 270 líneas nuevas. Los cuatro cambios están como se aprobaron:
1. **La cancelación** sale de una sola expresión, `ExportListRow.cancellationNote`: CANCEL con sus formas, «ROLEADO» y «YA EMBARCADO», con femenino y plural, enteras, sobre el texto en mayúsculas y sin tildes, en MARCHAMO y, si no está, en CONTENIDO. Se calcula de lo que la fila ya guarda: el listado no gana ninguna clave por esto.
2. **Una fila cancelada no se ofrece, pero se carga con motivo.** La búsqueda la deja fuera, salvo que se escriba su OR o el final de su matrícula. La revisión de la carga suma un aviso que pide motivo y no bloquea. El conflicto «cancelado en el listado» lo deriva cada equipo, igual si la carga fue antes de la revisión que la cancela.
3. **El código ISO de la salida** sale de un solo lugar, `OperationPlan.shippedType`: el del plan, si es del grupo del tipo de la fila; si no, el de la fila, como hasta la 1.0.2.
4. **Un código del plan, un solo tipo.** Mientras haya un choque, «Confirmar e importar» queda apagado y la pantalla dice cuáles son.

Además:
- lo declarado en «también llena» viaja dentro del listado, que sube a la nube como texto en trozos. Las reglas de Firestore (`docs/T130-firestore.rules.propuesta`) validan el nombre, la huella y el tamaño de cada fuente, no las claves del listado: **no hay que tocarlas;**
- los tres valores nuevos de enumeraciones (el conflicto, el aviso de la revisión y el origen «revisión anterior») no se guardan en ninguna parte: una 1.0.2 no se los encuentra;
- la hoja deja de ordenar por su cuenta. El orden lo da `rowsFor`: primero el grupo de la celda y después los demás, por OR.

**Las tres confirmaciones que pidió Timonel:**
1. **«Un código del plan, un solo tipo»: su lectura es la buena.** Lo que no puede pasar es que un código del plan caiga en dos grupos. Dos tipos del listado con el mismo código principal son un solo grupo y no chocan; chocan cuando un código lo reclaman dos principales distintos. Así, un listado que usa dos nombres para el mismo tipo se sigue pudiendo importar.
2. **«Guardada en este dispositivo» sale en el próximo viaje.** En una segunda importación de la misma operación manda la revisión anterior del listado, que es la fila 2 de la tabla que Carlos aprobó (E2-P3). Es lo correcto: lo que la oficina eligió para esta operación viaja con el listado y vale en todos los equipos.
3. **Las cuatro pruebas que ya existían.** Yov las leyó línea por línea, y ninguna se afloja:
   - las dos de T-132 ganan las esperas de `LOC+83` y la nota en «no cargaron», y no pierden ninguna;
   - las dos referencias de la hoja de la entrega 1 llevan el desempate por OR y el largo, que es justo lo que la 2a cambia a propósito;
   - la de T-73 fijaba que lo guardado mandaba, que es lo que el hallazgo 3 de la 10.85 pidió quitar.

**Lo que Yov miró en pantalla:** 31 de las 174 capturas, 23 del recorrido del teléfono de día y ocho de los otros cinco. Timonel había mirado cinco de las definitivas. Dicen lo que dice el informe:
- el resumen, con las 40 canceladas y sus cuatro cuentas;
- las tres propuestas repartidas, la tarjeta de las 11 celdas y el cruce con sus 14 grupos;
- la hoja por OR, sin cancelados y sin lo que no cabe, igual en la Web y en Windows;
- el OR 156 al buscarlo, con «Cancelado en el listado: pide motivo»;
- el vacío 40HC en la celda 45G0, sin motivo y «Cargado»;
- la revisión que cancela el OR 1 ya cargado, su celda en «Revisar», su línea en Conflictos y la salida con su aviso.

**Lo que nadie ha visto todavía en pantalla,** y va primero en la aceptación:
- **cargar una fila cancelada con su motivo.** El recorrido la busca y no la carga. Tampoco toca, antes de cargarlo, un lleno que el plan trae y el listado cancela. Las dos cosas están probadas como regla, no miradas;
- el «Destino final» en el detalle del contenedor; el mensaje de un código que dos tipos declaran; la nota sin reconocer, y quitar una equivalencia guardada;
- un teléfono de verdad. No se probó en el iPhone ni en el Honor: queda para la prueba corta de la 1.0.3.

**Dos observaciones nuevas.** No detienen la aceptación; van con la parte 2b:
- **O-147-7 · La tarjeta de las celdas sin dueño sale antes de tiempo, y es larga en el teléfono.**
  - Mientras quedan tipos pendientes, cuenta como «sin dueño» las celdas que esos tipos van a llenar. Con el caso dice 95 celdas en 12 códigos, diez con «Ningún tipo del listado se le parece.», hasta que la oficina elige los seis pendientes. Entonces quedan las 11 de verdad.
  - A 360 dp, con seis códigos, pasa de una pantalla: las tres fichas de cada código no caben en una línea. Lo dice Timonel.
  - Yov propone que salga cuando no quede ningún tipo pendiente, y con fichas más cortas.
- **O-147-8 · Tres textos que no cuadran:**
  - el resumen del listado dice «202 filas traen POT y POD distintos» y cuenta las canceladas; la salida dice 169, que son las que se cargan;
  - el avance dice «41 filas canceladas, que no se cargan» cuando una de ellas está a bordo y sale en Conflictos;
  - la página de la salida dice «1 conflictos vigentes». Este es de antes de la 2a.

**Lo que sigue:**
1. Carlos: dos commits, la parte 2a en `t147-piloto4` y esta decisión en `sprint-4`, y la carpeta `baystream-qa-r4` en la punta nueva.
2. GLM acepta la parte 2a, en un chat nuevo (10.137).
3. Con su dictamen, Yov escribe el arranque de la parte 2b, con D13 (10.161) y las observaciones.

**Siguen pendientes de Carlos:** O-120-5 (10.154); si Antigravity queda de respaldo (10.137), y desactivar las cuentas de demostración, que vencían el 14-nov (10.113). Las copias de `%TEMP%\t147-e2a\` (410 MB) y las de `%TEMP%\t147-e2\` (2.9 GB) se pueden borrar cuando termine la entrega 2.

### 10.163 · T-147, entrega 2, parte 2a: GLM la acepta sin hallazgos nuevos y Yov lo comprobó contra su carpeta; dos observaciones más, y empieza la parte 2b (21-nov, 08:30)

**Carlos corrió los tres bloques de la 10.162** (00:19): la parte 2a quedó en `t147-piloto4` (`1c2d86d`), la decisión en `sprint-4` (`2363d64`) y `baystream-qa-r4` en la punta nueva. **GLM aceptó la parte 2a en un chat nuevo: «PASA, sin hallazgos nuevos».** Su informe es `docs/t147/entrega2a/aceptacion-glm.md`, todavía sin commit. Su evidencia está en `build/t147/glm-e2a/` y va de las 00:23 a las 02:16, por la hora de sus archivos.

**Lo que Yov comprobó contra la carpeta y la evidencia:**
- **solo entra el informe.** `baystream-qa-r4` es `1c2d86d` en sus 2140 archivos, por su blob, y lo único nuevo sin ignorar es el informe. Sus dos copias limpias son lo que dice: la «después» es la punta, y la «antes», `v1.0.2` con las cinco pruebas nuevas, su soporte y su accesorio;
- **la suite y `analyze`:** `+2357: All tests passed!`, en una sola corrida de la copia limpia (00:27), sin omitidas ni fallidas; «No issues found!» en la copia y en la carpeta;
- **las rojas contra `v1.0.2`:** fallan 20, 11, 10, 11 y 8, y pasan 4, 3, 3, 5 y 2. Las 17 que pasan, sacadas de sus registros, son las que nombra el informe;
- **las cifras del caso:** su `C-otra.json` es, byte por byte, el `caso-2a.json` de Timonel, y lo generó su copia limpia a las 00:33. Su cuenta aparte es un programa de Python sobre el texto de la salida y sobre el Excel, leído sin el lector del producto. Yov lo leyó, y cuenta lo que dice:
  - 709 bloques en el plan y en la salida, 470 `LOC+83` y ningún `LOC+13`;
  - los 301 contenedores de paso, con su grupo igual byte por byte;
  - las 137 cargas con número y las 271 asignadas, con el código ISO del plan; las 271, en una celda reservada;
  - 169 cargas con `LOC+83` detrás de `LOC+11`, con el POD del Excel, y 239 sin él;
- **el corpus:** entre `antes.json` y `despues.json` cambian ocho valores, y los ocho son de `LISTADO_A09.xlsx`. Los trece `.edi` y `LISTADO_A08.xlsx`, iguales;
- **las sondas:** su salida dice lo que el informe. La expresión reconoce las doce notas y deja cinco sin reconocer; la 1.0.2 abre lo que guarda la punta y deriva su bitácora sin excepción; los cinco casos de la salida, y «también llena»;
- **los recorridos:** los nueve de la Web y el de Windows terminan en «fin», sin errores de Flutter, y los de la Web, sin peticiones cortadas. Los cuatro del `recorrido2a` traen 29 capturas y la hoja en el mismo orden. El conductor de GLM es el de Timonel con 433 líneas más, las de su escenario: del original no cambia ninguna;
- **la medición:** las seis corridas son las de su tabla, y sus horas dicen que se alternaron, de las 01:57 a las 02:01, con la CPU frenada, a 360 × 800. De tocar la celda a la hoja dibujada: 187 a 206 ms con la 1.0.2, y 197 a 210 ms con la 2a;
- **nombres y matrículas reales:** ninguno en el informe. Las matrículas van como «‹matrícula›»;
- **en `%TEMP%`** no quedó ninguna copia del caso ni ningún perfil de Chrome.

**Lo que Yov miró en pantalla:** 22 de las 31 capturas de los seis casos que nadie había visto (10.162), y seis de sus recorridos. Dicen lo que dice el informe:
- **el vacío cancelado** (OR 156) no sale en la hoja. Al buscarlo, sale con «Cancelado en el listado: pide motivo»; se carga con su motivo; la celda queda en «Revisar», con su línea en «Conflictos · 1», y la salida lo avisa. Al deshacer la carga, la hoja vuelve a ser la misma: la captura de antes y la de después son idénticas;
- **el lleno que el plan trae y el listado cancela** (OR 1): su celda dice «Revisar» antes de cargarse, y el diálogo pide motivo;
- **«Destino final»** en el detalle: SAJED en el lleno y BRPNG en el vacío;
- **el código que declaran dos tipos:** el mensaje al pie, con los dos tipos, y «Confirmar e importar» apagado;
- **la nota sin reconocer,** en rojo y con su OR;
- **lo guardado en el dispositivo:** la tarjeta con 16, «Quitar», 15, y «Y 1 de puerto, que ya no se usa.»

**Con esto queda visto lo que la 10.162 dejó sin mirar,** menos el teléfono de verdad, que es de la prueba corta de la 1.0.3.

**Lo que Yov suma al informe de GLM:**
- **O-147-9, nueva: en el teléfono, cuando la carga pide motivo, el campo del motivo no está a la vista.** Yov lo vio en dos capturas de GLM (`glm-a-03` y `glm-b-04`).
  - A 360 × 800, el diálogo enseña el aviso «Pide motivo…» y «Confirmar carga» apagado. Pero «Motivo (obligatorio)» queda debajo de «Hora», «Fecha» y «Marchamo», fuera de la pantalla: hay que desplazar el diálogo para encontrarlo. GLM leyó el rótulo en los controles, no en la imagen.
  - No nace con la 2a: es el orden del diálogo desde que una carga pide motivo (`loading_controls.dart:696-742`). Pero la 2a suma un caso en que el muelle lo va a necesitar.
  - Yov propone que, cuando la carga pide motivo, su campo vaya justo debajo del aviso que lo pide.
- **El teclado, en su medición.** El criterio era la hoja al tocar la celda, y se cumple. Pero dos de sus tres corridas «después» tardan más al abrirse el teclado: 899 y 916 ms, contra 786 a 795 ms de las tres «antes». La tercera «después» dio 770 ms. El informe trae los números y no los comenta. La serie alternada de Timonel no muestra diferencia: 648 a 667 ms contra 654 a 664. Con tres corridas no se puede decir más. Se mide en la 2b, que es donde cambia el teclado (P6).
- **La observación del lápiz** (5.3 de su informe), **precisada: O-147-10.**
  - Al cambiar con el lápiz el código principal de un tipo, los demás «también» se conservan (`export_list_cross_checker.dart:89-98`). El que se pierde es el código que deja de ser principal: sus celdas vuelven a la tarjeta de las celdas sin dueño. En la sonda de GLM no quedó ninguno porque el único declarado pasó a ser el principal.
  - Yov propone que el código que deja de ser principal se quede como «también» cuando el plan lo respalda. Es la regla de la 10.160: manda el plan.
- **Dos detalles.** Las dos capturas del código que declaran dos tipos son la misma imagen, la del pie: el aviso de arriba de las equivalencias no quedó capturado. Yov lo había leído en el código (10.162). Y en `%TEMP%` quedan, además de las tres carpetas que dice el informe, 16 archivos sueltos: los registros que ya copió a su evidencia y tres de compilación.

**La parte 2a queda aceptada.** El piso de `t147-piloto4` es 2357. No se publica sola: la 1.0.3 lleva las dos partes (10.160).

**La parte 2b,** que programa Timonel en el mismo chat:
- **lo aprobado** (10.160 y 10.161), en este orden: la matrícula repetida (P5); abrir otra operación después de cerrar una del mismo buque, viaje y puerto (P8 a); la huella del viaje (P6); las agencias y sus secciones (O-147-4), con D13, y el aviso de la celda sin matrícula mal formada (O-147-5);
- **P8 a), con una suma de Yov: también con el mismo archivo.** La regla de la propuesta abre una operación nueva cuando el archivo es otro. Con el mismo archivo se sigue cayendo en la cerrada, y eso deja sin salida a quien ensaya con el archivo de verdad y cierra, o cierra por error. También a la prueba corta de la 1.0.3: la laptop ya cerró BUQUE HOTEL · VIAJE009A con ese mismo plan, así que lo que dijo la 10.160 solo vale con esta suma. La cerrada se sigue viendo, con una acción a la vista para empezar una operación nueva con esos planos. Si no cabe, Timonel lo dice antes de programarla y Yov prepara el caso con otro viaje;
- **las observaciones:** O-147-7 y O-147-8 (10.162), O-147-9 y O-147-10. O-147-6 sigue fuera: va con el frente de usabilidad, y se lleva las líneas de resumen que GLM vio recortadas a 360 dp;
- **la medición,** en tres bancos (`v1.0.2`, la 2a y la 2b), alternados y con la CPU frenada: cuánto baja el teclado con la huella, y si la 2a lo dejó más lento;
- la versión no cambia: `1.0.3+12`.

El mensaje de arranque está en el documento del proyecto `BayStream_T147_e2b_arranque_21nov.md`.

**Lo que sigue:**
1. Carlos: tres bloques. El informe de GLM, a `t147-piloto4`; la carpeta de Timonel, a esa punta, y esta decisión, en `sprint-4`. Después, el mensaje de arranque a Timonel.
2. Timonel programa la 2b. Mientras tanto, ningún otro agente corre Flutter.
3. Yov la revisa contra la carpeta y el caso; GLM la acepta en un chat nuevo (10.137).
4. La lista de publicación de la 1.0.3, con las dos partes.

**Siguen pendientes de Carlos:** O-120-5 (10.154); si Antigravity queda de respaldo (10.137), y desactivar las cuentas de demostración, que vencían el 14-nov (10.113).

**El disco de la laptop está al 94 %,** con 65 GB libres. De T-147 hay unos 16 GB en `%TEMP%`:
- se pueden borrar ya las copias de GLM: las de esta aceptación (`t147-glm2a-*`, unos 11 GB) y las de la entrega 1 (`t147-glm`, 0.7 GB);
- cuando termine la entrega 2, las de Timonel: `t147-e2` (2.9 GB), `t147-e2a` y `t147` (0.4 GB cada una).

### 10.164 · T-147, entrega 2, parte 2b: Yov la revisó contra la carpeta y el código se sostiene; una comprobación no corrió la versión que dice, y con otro archivo la operación cerrada deja de verse sin aviso: corrección corta antes de la aceptación (21-nov, 12:10)

**Carlos corrió los tres bloques de la 10.163** (09:21): el informe de GLM quedó en `t147-piloto4` (`912daac`), la carpeta de Timonel en esa punta y la decisión en `sprint-4` (`5d25a46`). **Timonel entregó la parte 2b a las 11:23,** sin commit: 32 rutas sobre `912daac`, con su informe en `docs/T147-RESULTADOS.md` («Entrega 2 · Parte 2b», E2b-0 a E2b-17).

**P8 a), las tres decisiones de Timonel, que Carlos confirmó** («Sí, así quedan», 11:33): la operación nueva lleva los planos y no el listado, que se importa de nuevo; al empezarla, la cerrada deja de verse en ese equipo, y el diálogo lo dice antes; y se distingue de la cerrada por una fecha posterior al cierre, sin guardar nada nuevo.

**Lo que Yov comprobó contra la carpeta y la evidencia** (`build/t147/e2b/`):
- **las rutas:** son 32 por su blob contra `912daac`, 26 que cambian y 6 nuevas, y ninguna más. No cambian `pubspec.yaml`, `pubspec.lock`, `lib/main.dart`, los congelados, `firestore.rules`, `DESIGN.md` ni los tres archivos que Timonel evita. Ninguno de los 23 de `lib/` está entre los 14 de `lib/` que separan `sprint-4` de `v1.0.2`;
- **la suite y `analyze`:** `+2412: All tests passed!`, en una sola corrida, sin omitidas ni fallidas, en la carpeta (11:16) y en la copia limpia (11:19); «No issues found!» en las dos. Todo, después del último cambio de `lib/` (10:37). La copia limpia es `912daac` con los 31 archivos de código, iguales a los de la carpeta;
- **las rojas:** con el informe en JSON de cada corrida, fallan 10, 9, 1 y 6 de las 40 contra `v1.0.2`, y 12 de las 15 contra la punta de la 2a. Ninguna es de compilación;
- **el caso:** los 268 valores de `caso-2a.json` salen iguales en `caso-2b.json`, uno por uno. Los 23 nuevos son los del informe: 2 agencias, con 334 (141, 6 y 187) y 53, y 61 en «AGREGADOS»; 169 filas que se cargan con POT y POD distintos, y 33 canceladas; el lápiz, con los 14 grupos cuadrando;
- **el corpus:** los trece `.edi` y `LISTADO_A08.xlsx` leen igual que en la 2a y que en `v1.0.2`. `LISTADO_A09.xlsx` cambia solo en las agencias y en la huella de sus filas guardadas;
- **la medición:** las 30 corridas son las de su tabla, alternadas por la hora de sus carpetas, con la CPU frenada ÷ 4 y a 360 × 800. Medianas del teclado, con la 1.0.2, la 2a y la 2b: 664, 666 y 379 ms en la serie 1, y 999, 1005 y 498 ms en la serie 2. De tocar la celda a la hoja: 159, 158 y 134 ms, y 215, 211 y 168 ms. Una de las 30 no corrió lo que dice: va abajo;
- **los recorridos:** las ocho corridas terminan en «fin», sin errores de Flutter. Las seis de la Web usaron un perfil nuevo y cargaron el programa del banco final, que se compiló después del último cambio;
- **el código:** Yov leyó entero el cambio de `lib/` (833 líneas que entran y 89 que salen), las cinco pruebas nuevas y la que cambia. Ningún `// ignore:` y ninguna dependencia nueva. En `tool/` solo entran líneas: el instrumento de la medición no se tocó;
- **nombres y matrículas reales:** ninguno en las 32 rutas;
- **en `%TEMP%`** no quedó nada del caso ni ningún perfil de Chrome.

**Lo que Yov miró en pantalla:** 29 de las 81 capturas, entre ellas las diez de la nube. Dicen lo que dice el informe:
- **el listado:** «448 filas en 2 agencias», cada agencia con sus secciones y «AGREGADOS» aparte; «169 filas que se cargan traen POT y POD distintos (y 33 canceladas)». La tarjeta de las celdas sin dueño, con sus seis códigos y las tres fichas de cada uno en una línea, a 360 dp. El lápiz: 40HC queda en 45G0, con «También llena: 45G1»;
- **el motivo:** en los tres casos, el aviso, «Motivo (obligatorio)» y «Confirmar carga» se ven sin desplazar a 360 × 800, de día y de noche, y en Windows;
- **los textos:** el detalle de la celda, sin la frase que sobraba; el avance, con «40 no se cargan y 1 está a bordo»; la salida, con «1 conflicto vigente»;
- **la matrícula repetida:** la ficha en su línea, sobre el resumen; la bahía con 148.2 t; la primera celda responde «Matrícula repetida»; la segunda se carga como cualquier lleno, y la salida lo avisa con las dos celdas. En la Web y en Windows;
- **la nube, contra el emulador:** «Publicar operación» apagado, con su «No se publica: …»; la cerrada, con «Empezar una operación nueva» y su diálogo; la operación nueva, antes y después de publicarla; otro archivo, que entra como operación nueva, y «No se agrega: …», con su botón apagado.

**Lo que Timonel pidió mirar, y queda como está:**
- **las tres pruebas de la entrega 1 que cambian** (`test/t147_listado_test.dart`): afirmaban la regla que la 10.161 cambió. Ahora fijan la nueva, y ninguna se afloja en lo demás;
- **los dos textos que no son los de la propuesta:** «Celda reservada sin matrícula: «…»», que empieza así para que el resumen lo cuente como un caso también en la 1.0.2, y la ayuda del motivo, «Viaja con el movimiento.»;
- **el lápiz, con la salvedad que eligió Carlos:** el código anterior no se queda como «también» si otro tipo ya lo tiene de principal;
- **la ficha del plan repetido,** en una línea propia a 360 dp.

**Lo que Yov encontró, 1: «la 1.0.2 abre lo que guarda la 2b», en pantalla, no corrió la 1.0.2.**
- El banco de la Web lleva un *service worker*, que guarda el programa en el perfil de Chrome. Cuando se sirve otra compilación en el mismo puerto y con el mismo perfil, la primera carga corre la compilación guardada, que es la anterior, mientras Chrome instala la nueva por detrás.
- Así salió la comprobación de E2b-9. Se sirvió el banco de `v1.0.2` sobre el perfil que había preparado la 2b, pero la app arrancó antes de que el servidor entregara `main.dart.js`, y la consola empieza con «Loading from existing service worker.», con la versión del banco de la 2b (`entre-versiones/la-102-abre-lo-de-la-2b`: `servidor.log` y `consola.log`). **Lo que corrió fue la 2b.**
- Pasó igual en una corrida de la medición: la primera de la 2a en la serie 1, la de 985 ms. Corrió el programa de la 1.0.2 mientras se instalaba el de la 2a. El informe la explica como «el paso lento de la máquina», y no lo es.
- **Las otras 29 corridas corrieron lo que dicen,** y se ve en sus registros. En la serie 1, la primera corre el banco que preparó el perfil, y desde la tercera cada carga actualiza el programa antes de arrancar. En la serie 2, cada banco tiene su perfil.
- **Lo que se sostiene:**
  - el teclado baja a la mitad con la huella, y la hoja no quedó más lenta: las diez corridas de la 2b y las diez de la 1.0.2 valen;
  - la 2a no dejó el teclado más lento que la 1.0.2. Sin la corrida mal rotulada, su mediana de la serie 1 sigue en 666 ms, contra 664; en la serie 2, 1005 contra 999;
  - la comprobación «con el código» sí vale: el listado que guarda la 2b, leído con el código de `v1.0.2`, da los mismos 41 valores que daba con lo que guardaba la 2a.
- **Lo que queda sin ver:** la 1.0.2, de verdad, abriendo en pantalla un almacén que guardó la 2b.
- **La medición de GLM en la 2a** (10.163) compartió un solo perfil entre sus seis corridas y no guardó esos registros. Por la misma causa, una de las seis tuvo que correr el otro banco, y sin esos registros no se puede saber cuál. Sus dos corridas lentas de la 2a (899 y 916 ms) siguen sin explicación. Las corridas válidas de Timonel, que son más, no muestran diferencia, y la 1.0.3 sale con la huella.
- **Regla desde hoy:** cada compilación del banco, con su perfil nuevo. Una corrida de la Web vale si el `main.dart.js` que cargó la página es el de la carpeta que se sirve. `tool/t147_web.py` lo va a comprobar.

**Lo que Yov encontró, 2: con otro archivo, la operación cerrada deja de verse sin que nadie lo avise.**
- Con el botón «Empezar una operación nueva» hay un diálogo que lo dice. Es lo que Carlos confirmó.
- Hay otro camino. Con la operación cerrada, confirmar otro BAPLIE del mismo buque, viaje y puerto abre una operación nueva sin preguntar: es la regla de D14 (10.160). Desde ahí, ese equipo enseña la nueva, y la cerrada no se puede volver a ver en él: la app enseña una operación por escala, no tiene un selector y nada borra la nueva. Sus datos siguen guardados, en el equipo y en la nube.
- **El caso que preocupa:** la oficina cierra, guarda el BAPLIE de salida y lo abre en la misma laptop para revisarlo. Es otro archivo de la misma escala. Al confirmarlo, la operación cerrada, con su avance y su salida, deja de verse en la laptop. La 1.0.2 rechazaba ese archivo con un mensaje, sin cambiar nada.
- Yov lo leyó en el código, y no se corrió. La búsqueda del previo solo mira operaciones abiertas (`OperationSources.lookup`), y `OperationSources.save`, con la operación cerrada y otro BAPLIE, crea la nueva.
- Cuando Yov le dijo a Carlos «Sí, así quedan», miraba el botón. Esto no lo había visto.
- **Yov propone una sola puerta.** Con la operación cerrada, otro BAPLIE no abre nada: se rechaza, como ya se rechaza otro listado, y el mensaje manda a «Empezar una operación nueva», que avisa. Con la nueva empezada, ese archivo entra a ella por el camino de siempre. De paso, la nueva conserva el otro plano de la cerrada, que por este camino hoy no pasa. Cambia la regla de D14 en ese punto: **lo decide Carlos.**
- **O-147-11, nueva:** ver una operación cerrada después de empezar otra de la misma escala, con un selector en «Nube y cuenta». Es otra tarea, para después de la 1.0.3. Mientras tanto, lo dice el manual: antes de empezar otra, se guarda de la cerrada lo que haga falta.

**Detalles:**
- en el `recorrido2b`, las capturas `09-salida` y `10-salida-avisos` son la misma imagen en las cinco corridas;
- en «Asignar vacío», con dos avisos, el diálogo se desplaza para enseñar el motivo, y la cabecera con el OR queda fuera de la vista. El segundo aviso nombra el OR;
- «AGREGADOS» seguido de otra sección, sin filas en medio, contaría como agencia. En el caso no pasa;
- sigue O-147-6: «Reservas libres: primero las de su grupo.» se monta sobre el rótulo «Celda reservada». Lo anota Timonel.

**Lo que nadie ha visto en pantalla todavía,** y va primero en la aceptación:
- **el muelle frente a la operación nueva.** El recorrido del emulador fue solo como oficina. Falta, con las dos cuentas: el muelle ve la cerrada con su mensaje y sin botón, se une a la nueva, y su movimiento llega a ella;
- **la 1.0.2, de verdad,** con lo que guardó la 2b; y un muelle en la 1.0.2 frente a la operación nueva, que Timonel leyó en el código;
- **Descarga con la matrícula repetida:** solo tiene pruebas de widget;
- **la nube a 360 × 800** y de noche: el recorrido fue a 1920 × 1080 y de día;
- **el teléfono de verdad,** que es de la prueba corta de la 1.0.3.

**La parte 2b queda revisada y entra a `t147-piloto4` como la entregó Timonel.** El piso de la rama es 2412. Nada de lo programado se rehace: lo que falta es corregir una evidencia y, si Carlos lo aprueba, un ajuste.

**Antes de la aceptación, una corrección corta de Timonel,** en el mismo chat:
1. P8 a): otro archivo en una escala cerrada ya no abre una operación sola. **Solo si Carlos lo aprueba.** Si no, se queda como está y GLM lo mira como observación;
2. «la 1.0.2 abre lo que guarda la 2b», repetida con la 1.0.2 corriendo de verdad, y una nota en E2b-9 y en E2b-6 del informe que diga qué corrió;
3. `tool/t147_web.py` comprueba qué programa cargó la página, y la corrida falla si no es el de la carpeta que se sirve;
4. los detalles, si salen baratos.

El mensaje está en el documento del proyecto `BayStream_T147_e2b_revision_21nov.md`.

**Lo que sigue:**
1. Carlos: dos bloques. La parte 2b, a `t147-piloto4`, y esta decisión, en `sprint-4`. Después, el mensaje a Timonel, con el punto 1 o sin él.
2. Timonel corrige. Mientras tanto, ningún otro agente corre Flutter.
3. Yov revisa la corrección y prepara el prompt de GLM con esa punta.
4. GLM acepta la parte 2b en un chat nuevo (10.137).
5. La lista de publicación de la 1.0.3, con las dos partes.

**Siguen pendientes de Carlos:** O-120-5 (10.154); si Antigravity queda de respaldo (10.137), y desactivar las cuentas de demostración, que vencían el 14-nov (10.113).

**El disco de la laptop** está al 93 %, con 73 GB libres: las copias de GLM ya no están. Quedan las de Timonel, para cuando termine la entrega 2: `t147-e2` (2.9 GB), `t147-e2b` (0.8 GB), `t147-e2a` y `t147` (0.4 GB cada una), y `build\windows` de su carpeta (9.6 GB).

### 10.165 · T-147, entrega 2, parte 2b: la corrección de la 10.164, revisada por Yov; después de cerrar hay una sola puerta, con el botón siempre a mano, y el arnés ya dice qué programa corre; pasa a la aceptación de GLM (21-nov, 13:00)

**Carlos corrió los dos bloques de la 10.164** (12:13): la parte 2b quedó en `t147-piloto4` (`f71675c`) y la decisión en `sprint-4` (`ffc6d59`). **Y aprobó el ajuste de P8 a):** le pasó a Timonel el mensaje de la corrección entero, con su punto 1.

**Timonel encontró un hueco en la propuesta de Yov antes de programarla,** como se le pidió:
- el botón «Empezar una operación nueva» solo salía con el plano de la operación cerrada abierto. Quien abre la app y elige el archivo nuevo ve el rechazo, va a «Nube y cuenta» y lee «Abre un plano con su escala confirmada para ver su operación.», sin botón. Yov había dado por hecho que ahí se vería la cerrada, y no: sin la escala confirmada no hay operación a la vista;
- **Carlos eligió «Botón siempre a mano»,** con una precisión de Yov. Al final de «Nube y cuenta» va una lista de las operaciones cerradas de ese equipo que no tienen sucesora, la más reciente primero, cada una con su buque, viaje, puerto y fecha de cierre, y su botón. El muelle no la ve, y la cerrada que ya se ve arriba no sale dos veces.

**Timonel entregó la corrección a las 12:39,** sin commit: siete rutas y su informe, sobre `f71675c` (E2b-18 de `docs/T147-RESULTADOS.md`, con dos notas en E2b-6 y E2b-9).

**Lo que quedó:**
- **una sola puerta.** Con la operación cerrada, otro BAPLIE de la misma escala se rechaza y no guarda nada, igual que otro listado. El aviso dice: «La operación de esta escala ya está cerrada y sus BAPLIE no cambian: este archivo no se guardó. Para trabajar la escala otra vez, pulsa «Empezar una operación nueva» en «Nube y cuenta» y confirma este archivo de nuevo. En el muelle no se empieza: únete a la que publique la oficina, en «Operaciones abiertas en la nube».» Con la nueva empezada, el archivo entra a ella, que conserva el otro plano de la cerrada;
- **el botón, siempre a mano:** «Operaciones cerradas en este dispositivo», al final de «Nube y cuenta», como la eligió Carlos. Empezada desde ahí, dice «Operación nueva, en este dispositivo. Abre o confirma su plano para trabajar en ella.» No es el selector de O-147-11: no deja ver una cerrada después de empezar otra;
- **el arnés de la Web** (`tool/t147_web.py`) borra el *service worker* y su caché antes de cargar, sin tocar el almacén de la app. Anota en `navegador.json` la huella del `main.dart.js` que cargó la página y la del que se sirve, y la corrida falla si son distintas;
- **«la 1.0.2 abre lo que guarda la 2b»,** repetida, y ahora sí con la 1.0.2;
- **los dos detalles:** la segunda captura de la salida enseña «Avisos de la salida», y «AGREGADOS» seguido de otra sección ya no cuenta como agencia.

**Lo que Yov comprobó contra la carpeta y la evidencia** (`build/t147/e2b/correccion/`):
- **las rutas:** son 8 por su blob contra `f71675c`, y ninguna más. `pubspec.yaml`, `pubspec.lock` y los tres archivos que Timonel evita no cambian;
- **la suite y `analyze`:** `+2418: All tests passed!`, en una sola corrida, sin omitidas ni fallidas, en la carpeta (12:28) y en la copia limpia (12:31); «No issues found!» en las dos. Todo, después del último cambio (12:23). La copia limpia es `f71675c` con los siete archivos, iguales a los de la carpeta;
- **las rojas:** con el informe en JSON, fallan 7 de las 27 pruebas de los dos archivos contra `f71675c`, y son las que dice Timonel: las dos que cambian de regla, la de agregar, la de «AGREGADOS» y tres de la lista. Ninguna es de compilación;
- **el caso:** los 291 valores de `caso-2b.json` salen iguales;
- **el arnés:** Yov leyó el cambio. De sus cuatro corridas de prueba sobre un mismo perfil, tres cargan el programa que se sirve; la que conserva el *service worker* carga el de la otra compilación y sale con «ALTO»;
- **la 1.0.2, de verdad:** el `main.dart.js` que cargó la página es el del banco de `v1.0.2`, por su huella. Abrió lo que guardó la 2b corregida: Carga y la hoja desde 018-10-88, con los OR 250, 251, 252…, sin errores de Flutter. Y da la razón a la 10.164: sin frenar la CPU, el teclado tardó 147 ms con la 1.0.2 de verdad, y 80 ms en la corrida de la mañana, que era la 2b;
- **el código:** Yov leyó entero el cambio (123 líneas que entran y 31 que salen en `lib/`) y sus pruebas. Ningún `// ignore:` ni dependencia nueva;
- **en pantalla:** siete capturas. El rechazo, con su aviso entero; la lista de las cerradas, con su tarjeta y su botón; el diálogo; la operación nueva, antes de abrir su plano y con «Fuentes: llegada · carga»; la 1.0.2 con la hoja del listado guardado, y la salida con sus avisos;
- **nombres y matrículas reales:** ninguno. **En `%TEMP%`,** nada del caso ni perfiles de Chrome.

**La corrección queda revisada y entra a `t147-piloto4`.** El piso de la rama es 2418.

**Lo que Yov anota:**
- **O-147-12, nueva: el aviso del rechazo es largo y dura cuatro segundos.** Lo dijo Timonel. Son 58 palabras en el aviso del pie, que se va solo (`avisoDelViaje`, 4 s): no da tiempo de leerlas. En el teléfono puede quedarse en su texto corto, con «Ver». Y en el recorrido de Timonel, después del rechazo la app queda en el inicio: ahí, «confirma este archivo de nuevo» quiere decir abrirlo otra vez.
  - Yov propone que un aviso con texto largo dure diez segundos, como ya dura el de los parámetros conservados (T-61), y que el mensaje diga «ábrelo de nuevo».
  - No detiene la aceptación: va con lo que encuentre GLM, antes de publicar.
- **El BAPLIE de salida no se puede mirar en una escala cerrada** sin empezar otra operación. Es lo que hacía la 1.0.2. Mirar un archivo sin operarlo es de O-147-11.
- **Dos detalles.** Si el arnés no puede leer el cuerpo de la primera respuesta de `main.dart.js`, sigue con la siguiente, y tendría que fallar. Y `test/t147e2b_otra_operacion_test.dart` todavía dice que compila contra `v1.0.2`: desde la corrección llama a `startNew`, que la 1.0.2 no tiene. Sus rojas contra `v1.0.2` son las de la versión de `f71675c`, 9 de 11.

**La parte 2b pasa a la aceptación de GLM,** en un chat nuevo, sobre la punta corregida. Primero, lo que nadie ha visto en pantalla:
- **el muelle frente a la operación cerrada y a la nueva,** contra el emulador y con las dos cuentas;
- **la oficina que cierra y abre el BAPLIE de salida** en el mismo equipo;
- **Descarga con la matrícula repetida;**
- **la nube a 360 × 800,** con el aviso del rechazo a ese tamaño;
- un muelle en la 1.0.2 frente a la operación nueva, si queda sesión.

Y la medición, otra vez, con el arnés corregido: los tres bancos, cada uno con su perfil.

El prompt está en el documento del proyecto `BayStream_T147_e2b_aceptacion_21nov.md`.

**Lo que sigue:**
1. Carlos: tres bloques. La corrección, a `t147-piloto4`; `baystream-qa-r4`, a esa punta, y esta decisión, en `sprint-4`. Después, el prompt a GLM, en un chat nuevo.
2. GLM acepta. Mientras tanto, ningún otro agente corre Flutter.
3. Yov comprueba la aceptación contra su carpeta. Si hace falta, una corrección corta, con O-147-12.
4. La lista de publicación de la 1.0.3, con las dos partes.

**Siguen pendientes de Carlos:** O-120-5 (10.154); si Antigravity queda de respaldo (10.137), y desactivar las cuentas de demostración, que vencían el 14-nov (10.113).

### 10.166 · T-147, entrega 2, parte 2b: GLM la acepta sin hallazgos nuevos y Yov lo comprobó contra su carpeta; su medición se hizo sin el listado y su informe se corrige antes del commit; Carlos decide si la 1.0.3 sale con esta punta (21-nov, 18:40)

**Carlos corrió los tres bloques de la 10.165** (13:04): la corrección quedó en `t147-piloto4` (`528ea3b`), `baystream-qa-r4` en esa punta y la decisión en `sprint-4` (`2176280`). **GLM aceptó la parte 2b en un chat nuevo: «PASA, sin hallazgos nuevos».** Su informe es `docs/t147/entrega2b/aceptacion-glm.md`, todavía sin commit, y su evidencia está en `build/t147/glm-e2b/`. Trabajó de las 13:04 a las 15:14 y de las 17:54 a las 18:07, por la hora de sus archivos.

**Lo que Yov comprobó contra la carpeta y la evidencia:**
- **solo entra el informe.** `baystream-qa-r4` es `528ea3b` en sus 2147 archivos, por su blob, y lo único nuevo sin ignorar es el informe;
- **la suite y `analyze`:** `+2418: All tests passed!`, en una sola corrida de la copia limpia (13:11), sin omitidas ni fallidas; «No issues found!» en la copia y en la carpeta;
- **las rojas:** contra `v1.0.2` fallan 10 de 17, 1 de 2, 7 de 11 y 9 de 11; contra la punta de la 2a, 12 de 15, y la corrección, contra `f71675c`, 7 de 27. Ninguna es de compilación. Los 7 de 11 del listado, que nadie había corrido, son los que esperaba Yov;
- **las cifras del caso:** su JSON trae los 291 valores del de Timonel, uno por uno, y los 268 de su propio archivo de la 2a. Su cuenta aparte es un programa de Python sobre el Excel, leído sin el lector del producto. Yov lo leyó, y da 448 filas; 334 (141, 6 y 187), 53 y 61; y 202 con POT y POD distintos, 33 de ellas canceladas;
- **el corpus:** cambia solo `LISTADO_A09.xlsx`, de 5 «agencias» a 3 entradas;
- **los recorridos:** los cinco de Timonel y los dos de Descarga terminan en «fin», sin errores de Flutter ni peticiones cortadas, cada uno con un perfil nuevo y con el programa que se servía, por su huella. El conductor de GLM es el de la punta con 74 líneas más, las de su escenario: del original no cambia ninguna;
- **las sondas** de los puntos 18 y 19: su salida dice lo que el informe;
- **nombres y matrículas reales:** ninguno en el informe. **En `%TEMP%`** no queda ninguna copia de los archivos del caso; de los perfiles, abajo.

**Lo que Yov miró en pantalla:** 31 de las 44 capturas del emulador y 6 de los recorridos. Dicen lo que dice el informe:
- **el muelle, con la operación cerrada:** «Publicada y cerrada» y «Se sigue viendo, solo para mirar. Si la oficina publica otra operación de esta escala, únete a ella desde «Operaciones abiertas en la nube».», sin el botón y sin la lista de las cerradas;
- **el rechazo:** en el teléfono, el aviso sale entero, en siete líneas y sin «Ver»; en la laptop, en dos. La app queda en el inicio;
- **la oficina:** «Operaciones cerradas en este dispositivo», con la más reciente primero y sin repetir la que se ve arriba; el diálogo; la tarjeta, que desaparece al empezar, y la operación nueva, antes y después de publicarla;
- **el muelle, en la nueva:** se une, encuentra Carga sin nada registrado, con 408 pendientes, y su carga llega al avance de la oficina;
- **el BAPLIE de salida:** se rechaza con la operación cerrada, que sigue en «Recientes» con lo registrado. Con la operación nueva empezada, entra;
- **la matrícula repetida, a 360 × 800:** «Publicar operación» apagado y «No se publica: …» entero. A ese tamaño caben también la operación cerrada con su botón y el diálogo;
- **Descarga con la matrícula repetida:** la ficha en su línea; la primera celda responde «Matrícula repetida», y la otra se descarga.

**Con esto queda visto lo que la 10.165 pidió mirar,** menos un muelle en la 1.0.2 frente a la operación nueva.

**La medición de GLM no se hizo como dice su informe.**
- Su guion le pasó al arnés el número de la vuelta donde iba el perfil. Las quince corridas usaron cinco perfiles nuevos, `1` a `5`, cada uno compartido por los tres bancos de su vuelta. Los tres perfiles que preparó, con el listado importado, no se usaron.
- **Se midió sin el listado:** en las quince, la hoja abrió sin filas.
- **Lo que sí vale:** cada corrida cargó el programa que se servía, por su huella. El arnés corregido hizo su trabajo.
- Sus medianas, con la 1.0.2, la 2a y la 2b: el teclado, 910.5, 927.9 y 435.1 ms; de tocar la celda a la hoja, 163.5, 164.2 y 116.6 ms; una tecla, 89.5, 89.9 y 47.7 ms.
- **Lo que se sostiene:** el teclado baja a la mitad, ahora también sin el listado, y la 2a no lo dejó más lento. Con el listado, la medición sigue siendo la de Timonel (10.164): el teclado, 664 contra 379 ms y 999 contra 498; la hoja, 159 contra 134 y 215 contra 168.
- **No se repite.** Lo que falta medir es el teléfono, con el listado importado: va en la prueba corta de la 1.0.3.

**Otras seis cosas del informe que no son como dice.** Ninguna cambia el dictamen:
- el paso 11.d dice «con el plano de la cerrada abierto», y sus capturas son desde la tarjeta de la lista, con el inicio a la vista. El camino del plano abierto está en las capturas de Timonel (10.164);
- en Descarga dice que «Por bajar» queda en 0. En la imagen pasa de 2 a 1, con 1 bajado: leyó otro campo de su registro;
- «En tres líneas» dice 26 de 40 rojas contra la 1.0.2. Sus registros dan 27 de 41;
- la tabla de horas no sale del reloj. Pone la medición de 15:40 a 16:00, y fue de 15:02 a 15:14. Entre las 15:14 y las 17:54 no hay ningún archivo, y la sonda se escribió al volver. Fueron unas dos horas y media, no 4 h 25 min;
- dice que `%TEMP%` quedó sin perfiles. Quedan los 24 del arnés, en `%TEMP%\t147\perfiles` (1.0 GB). La carpeta `caso\` que nombra ya no está, y es lo correcto;
- el banco de Windows, que es el punto 24, no se corrió y el informe no lo nombra. Y el muelle en la 1.0.2 es el punto 23, no «H.23».

**El informe se corrige antes del commit,** como el de la entrega 1 (10.155): una revisión de texto, en el mismo chat de GLM, sin correr nada. El mensaje está en el documento del proyecto `BayStream_T147_e2b_aceptada_21nov.md`. Cuando llegue, Yov la comprueba y da el bloque del informe.

**Lo que no se hizo:**
- **las sondas de los puntos 20 a 22:** las secciones con hojas sintéticas, el lápiz y las versiones mezcladas. De eso queda lo de Timonel: sus pruebas, y la 1.0.2 abriendo lo que guarda la 2b (10.165);
- **un muelle en la 1.0.2 frente a la operación nueva.** Sigue leído en el código. Por eso, todos los equipos van en la 1.0.3 antes de empezar una operación nueva;
- **el banco de Windows.** La corrección no se ha corrido en Windows: la mira la prueba corta, en la laptop;
- **a 360 × 800:** «No se agrega: …», y la tarjeta de las operaciones cerradas, que ninguna captura de ese tamaño enseña;
- **la cuenta de los movimientos de la operación cerrada en la nube.** GLM reinició el emulador a media sesión y se perdió lo publicado. La de la nueva sí: un movimiento.

**Lo que Yov anota:**
- **O-147-12, con los datos de GLM.** El aviso del rechazo cabe entero en el teléfono y en la laptop: lo que falla es el tiempo. Son 58 palabras en cuatro segundos, y nadie las lee. En el muelle, además, la frase del medio no es para él. Pasa con cualquier aviso largo de la app, no solo con este.
- **O-147-13, nueva: con la operación cerrada, Carga todavía deja registrar.** El muelle lee «solo para mirar», registra una carga y ve «Carga registrada». La nube la rechaza después: «1 rechazado: la operación ya estaba cerrada».
  - Es la regla de T-143 (10.118) y viene desde la 1.0.1. Con el texto nuevo se nota más.
  - Yov propone que el equipo que ya sabe del cierre no registre, y lo diga. Va con O-147-11, después de la 1.0.3.
- **El BAPLIE de salida, abierto después de empezar la operación nueva, entra como su plan de carga:** «Fuentes: carga» y «Carga 1». Para mirar la salida de una escala cerrada no se empieza otra operación. Va al manual de la 1.0.3 y a O-147-11.
- **Un detalle de antes:** el diálogo «La carga excede el perfil guardado» lista las posiciones una por una, y con 664 es una pared de números. Es igual en `v1.0.2`. A GLM le salió por el perfil de un plan sintético de tres contenedores. Va al frente de usabilidad.

**La parte 2b queda aceptada.** El piso de `t147-piloto4` es 2418. Con la 2a (10.163), la entrega 2 de T-147 está completa.

**Lo que decide Carlos: la 1.0.3 sale con esta punta, o con O-147-12 corregida.**
- **Yov recomienda publicar esta punta.**
  - GLM no encontró nada.
  - El rechazo sale solo al abrir otro BAPLIE de una escala ya cerrada. La 1.0.2 también lo rechazaba, con un aviso de 23 palabras y los mismos cuatro segundos.
  - «Nube y cuenta» enseña la operación cerrada y su botón sin límite de tiempo, y el manual lo va a explicar.
  - O-147-12 va primero en el frente de usabilidad, como regla para todos los avisos largos.
- **La otra opción:** una corrección corta de Timonel antes de publicar, en la que el aviso dura más y dice «ábrelo de nuevo». Cuesta otra vuelta, de medio día: Timonel, la revisión de Yov y una aceptación corta de GLM.

**Lo que sigue:**
1. Carlos: el bloque de esta decisión, en `sprint-4`, y el mensaje de la revisión a GLM, en su mismo chat. Y le dice a Yov cuál de las dos opciones.
2. GLM corrige su informe. Yov lo comprueba y da los dos bloques que faltan: el informe, a `t147-piloto4`, y la carpeta de Timonel, a esa punta.
3. Si se publica esta punta: la lista de publicación de la 1.0.3, con las dos partes. Su prueba corta repite el caso A09 en la laptop con «Empezar una operación nueva», y mira el teclado en el teléfono con el listado importado.
4. Después de publicar: la decisión, `DESIGN.md` 17.7, el manual de la 1.0.3 y la mezcla a `sprint-4`. En la mezcla entran los dos detalles de la 10.165 y la regla del *service worker*, en `AGENTS.md`.

**Siguen pendientes de Carlos:** O-120-5 (10.154); si Antigravity queda de respaldo (10.137), y desactivar las cuentas de demostración, que vencían el 14-nov (10.113).

**El disco de la laptop** está al 93 %, con 68 GB libres. Cuando GLM termine su revisión se pueden borrar `%TEMP%\t147-glm2b` (1.1 GB) y `%TEMP%\t147\perfiles` (1.0 GB). Lo de Timonel, cuando termine la entrega 2: `t147-e2` (2.9 GB), `t147-e2b` (1.0 GB), `t147-e2a` y `t147\copias` (0.4 GB cada una), y `build\windows` de su carpeta (9.6 GB).

### 10.167 · T-147, entrega 2: el informe de GLM de la parte 2b, corregido y ya en `t147-piloto4`; la lista de publicación de la 1.0.3, con `528ea3b` de candidata (21-nov, 19:25)

**Carlos corrió el bloque de la 10.166** (18:53): la decisión quedó en `sprint-4` (`e1fcd76`). **Y le pasó a GLM el mensaje de la revisión.** De las dos opciones de la 10.166 todavía no ha dicho cuál: preguntó qué sigue después de publicar con esta punta. La lista queda escrita para esa opción, que es la que recomienda Yov, y Carlos decide al correr su bloque 1.

**GLM corrigió su informe a las 19:06,** en el mismo chat y sin correr nada: 626 líneas, 43 174 bytes.

**Lo que Yov comprobó:**
- **solo cambió el informe.** `baystream-qa-r4` siguió igual a `528ea3b` en sus 2147 archivos, por su blob;
- **los cambios, contra la versión anterior:** salen 73 líneas y entran 234, en 15 lugares, y todos son de los siete puntos pedidos. El dictamen, las cifras del caso y la evidencia no cambian;
- **los siete puntos dicen ahora lo de sus archivos:** la medición, como fue, sin el listado y con los perfiles por vuelta; el paso 11.d, por la tarjeta de la lista; «408 pendientes», en la captura que lo enseña; Descarga, con «Por bajar 1 · Bajado 1»; 27 de 41 rojas; las horas, de sus archivos, y lo que no se hizo, con el banco de Windows y la tarjeta de las cerradas a 360 × 800;
- **nombres y matrículas reales:** ninguno.

**Una corrección a la 10.166:** los perfiles de Chrome que quedan en `%TEMP%\t147\perfiles` son 25, no 24. Yov contó mal, y GLM lo dijo.

**Dos detalles de escritura del informe revisado, que quedan como están:** en la sección de la revisión, `%TEMP%` salió escrito `\TEMP@` en cuatro líneas; y el total de la tabla de horas, «2 h 35 min», queda diez minutos corto con sus propios tramos.

**Carlos corrió los dos bloques del informe** (19:12): quedó en `t147-piloto4` (`8602770`, sobre `528ea3b`), y la carpeta de Timonel, en esa punta. El commit trae solo el informe, y es el revisado.

**La lista de publicación de la 1.0.3** es `docs/piloto/PUBLICACION-1.0.3.md`: 759 líneas y 13 bloques de PowerShell. Sale de la de la 1.0.2 (10.155).
- **Lo que publica:** `528ea3b`, con las dos partes de la entrega 2. Android `1.0.3` (12), la MSIX 1.0.3.0, el asistente 1.0.3.12 y la Web `1.0.3` (12). La mezcla se detiene si `t147-piloto4` trae código posterior a `528ea3b`, o si le falta alguno de los dos informes de GLM.
- **La prueba corta, con el caso A09 contra Firebase de verdad,** en 14 pasos:
  - empieza por «Empezar una operación nueva», porque la laptop ya cerró esa escala el 20-nov;
  - mira el teclado en el iPhone y en el Honor con el listado importado, que la aceptación midió sin él. En el Honor no se ha mirado nunca;
  - busca un vacío cancelado, que no se ofrece;
  - termina con «Operaciones cerradas en este dispositivo» en la laptop: la corrección no ha corrido en Windows.
- **La regla entre versiones:** todos los equipos pasan a la 1.0.3 antes de empezar una operación nueva de una escala cerrada.
- **La vuelta atrás** es a la 1.0.2: `build\` se aparta entera en `build-1.0.2`, con su MSIX y su Web.

**Lo que Yov comprobó para la lista:**
- en la punta, `pubspec.yaml` dice `1.0.3+12` y `msix_version: 1.0.3.0`, y `pubspec.lock` no cambia;
- en `proyecto-baystream`, ninguna de las 50 rutas de la entrega 2 está cambiada ni existe sin seguimiento: la mezcla no tiene dónde chocar. `build\` tiene lo de la 1.0.2, con la MSIX en la huella de su registro, y quedan 67 GB libres;
- `sprint-4` (39 rutas desde la 1.0.2) y la entrega 2 (50) no comparten ninguna ruta;
- las tres huellas de la Web en vivo que coteja el bloque 0.6 son las del registro del 20-nov;
- los textos de la prueba corta salen de los registros de la aceptación y del código de la punta, no de memoria;
- los 13 bloques pasaron por el mismo analizador de gramática de la lista anterior, con los mismos siete avisos falsos. **Yov no puede ejecutar PowerShell,** y el bloque 0.4 y los dos de la vuelta atrás no han corrido nunca.

**Lo que Yov dejó preparado en el equipo:** en el escritorio, `BayStream_1.0.3_prueba_corta\`, con `CORPUS_A09.edi`, `LISTADO_A09.xlsx` y un `LEEME.txt` con los seis tipos por elegir. La copia de `SPRINT-4.md` de antes está en `%TEMP%\SPRINT-4.antes-10167.md`.

**Lo que sigue:**
1. Carlos: el bloque de esta decisión, con la lista, en `sprint-4`.
2. Carlos decide. Si publica, sigue la lista de 0 a 7, con los tres clientes el mismo día. Mientras compila, ningún agente corre Flutter.
3. Yov: el registro, la decisión de la publicación, `DESIGN.md` 17.7, el manual de la 1.0.3 y el tablero. Después, el bloque 8.2 de la lista mezcla `master` en `sprint-4`.
4. La entrega 2 de T-120, con O-120-5 decidida. Su paso 0 corre la suite con T-120 y la entrega 2 de T-147 juntos: se esperan 2531 pruebas.

**Siguen pendientes de Carlos:** O-120-5 (10.154); si Antigravity queda de respaldo (10.137), y desactivar las cuentas de demostración, que vencían el 14-nov (10.113).

**El disco de la laptop** está al 93 %, con 67 GB libres. GLM ya terminó: se pueden borrar `%TEMP%\t147-glm2b` (1.1 GB) y `%TEMP%\t147\perfiles` (1.0 GB). Lo de Timonel, cuando la 1.0.3 esté publicada.

### 10.168 · Carlos decide no publicar todavía la 1.0.3: primero se avanza más; la entrega 2 de T-147 entra a `sprint-4` y sigue la entrega 2 de T-120 (21-nov, 19:55)

**Carlos corrió el bloque de la 10.167** (19:44): la decisión y la lista quedaron en `sprint-4` (`8b20d99`). **Y decidió** (19:45): «Antes de publicar quiero que avancemos más, no que estemos publicando cosa por cosa; sigamos con lo que toque ahora».

**Lo que cambia:**
- **la 1.0.3 no se publica ahora.** `master` sigue en `v1.0.2`, y los tres clientes, en la 1.0.2;
- **la próxima versión lleva más que la entrega 2 de T-147,** y sale de `sprint-4`, no de `t147-piloto4`. Cambia lo que decía la 10.160, que la entrega 2 salía sola como 1.0.3;
- **la lista de la 10.167 queda escrita y no se usa como está.** Cuando se corte la versión, Yov la pone al día: la candidata, lo que trae y su prueba corta. Sus bloques y sus guardias sirven igual;
- **la entrega 2 de T-147 entra ya a `sprint-4`,** con una mezcla de `t147-piloto4`. Así, lo que sigue parte de ella.

**Lo que queda igual mientras lo publicado sea la 1.0.2:**
- un piloto con un buque de verdad correría con la 1.0.2: las 40 filas canceladas contarían como carga, una escala cerrada no se podría volver a trabajar, y un plan con una matrícula repetida se publicaría;
- sigue el aviso de la 10.159: no publicar y cerrar una operación con el archivo de verdad, como ensayo;
- **si sale una escala para el piloto antes de terminar lo que sigue, se publica lo aceptado hasta ese día.** La lista sirve con cambiar la candidata.

**La mezcla de `t147-piloto4` a `sprint-4`:**
- entran las 50 rutas de la entrega 2 y el informe de GLM de la 2b (`8602770`). `sprint-4` cambió 39 rutas desde la 1.0.2, y ninguna es común (10.167): no tiene dónde chocar;
- `pubspec.yaml` pasa a `1.0.3+12` en `sprint-4`;
- **la suite con T-120 y la entrega 2 de T-147 juntos no se ha corrido.** Se esperan 2531 pruebas: las 2393 de `sprint-4` más 77 de la 2a y 61 de la 2b. Es el paso 0 de la entrega 2 de T-120, antes de tocar nada.

**Con la mezcla, Yov pone la regla del *service worker* en `AGENTS.md`** («Implementación y verificación»): una corrida de la Web vale si el `main.dart.js` que cargó la página es el de la carpeta que se sirve (10.164). Va en el commit de esta decisión. **`DESIGN.md` 17.7,** con los textos de E2a-10.1, E2b-10.1 y E2b-18.8 del informe de Timonel, lo pone Yov en la vuelta siguiente: la entrega 2 de T-120 no toca esas pantallas.

**Sigue la entrega 2 de T-120, el plano y la oficina,** que esperaba a T-147 desde el 20-nov (10.154). La programa Timonel en un chat nuevo, en `C:\Proyectos\baystream-rediseno`:
- **lo aprobado** (10.148 y 10.154): el pellizco (O-119-1 y O-128-4), los segmentos del selector de modo en Windows (O2) y los dos monitores, con unos 30 minutos de Carlos; D9 precisada en `DESIGN.md` 18.5, con la prueba de la lista corta; la prueba de la Lista con una matrícula repetida, y O-120-4, el parpadeo de D9, que nadie ha mirado en pantalla;
- **O-120-5,** que en el teléfono la fila «Carga especial» enseñe siempre sus tres chips: la decide Carlos al pasar el prompt. Yov la recomienda;
- O-119-1 sigue con su condición: primero, una prueba que hoy falle. Si no sale roja, Timonel se detiene;
- la acepta GLM 5.3 Flash, en Max, en un chat nuevo (10.137).

El prompt está en el documento del proyecto `BayStream_T120_e2_arranque_21nov.md`.

**Yov propone el corte de la próxima versión,** y lo decide Carlos:
- **dentro:** la entrega 2 de T-147, ya aceptada; la entrega 2 de T-120; y una entrega 3 de T-147, corta, con lo que dejó la aceptación: el aviso largo y sus cuatro segundos (O-147-12), Carga que no registre en una operación que el equipo ya sabe cerrada (O-147-13) y los dos detalles de la 10.165. O-147-11, el selector de las operaciones cerradas, si Carlos lo quiere antes de publicar;
- **fuera, para la siguiente:** RF-035 con T-115, que toca las reglas de Firestore, y los bloques 3 y 4.

**Lo que sigue:**
1. Carlos: dos bloques, en `sprint-4`. Esta decisión con `AGENTS.md`, y la mezcla de `t147-piloto4`. Después, el prompt a Timonel, con su respuesta a O-120-5.
2. Timonel: el paso 0, con la suite de las dos tareas juntas, y la entrega 2 de T-120. Mientras tanto, ningún otro agente corre Flutter.
3. Yov: `DESIGN.md` 17.7; después, la revisión de la entrega contra la carpeta y el prompt de la aceptación.
4. La entrega 3 de T-147, si Carlos aprueba el corte, y la versión.

**Siguen pendientes de Carlos:** si Antigravity queda de respaldo (10.137), y desactivar las cuentas de demostración, que vencían el 14-nov (10.113).

**El disco de la laptop** está al 93 %, con 67 GB libres. Ya se pueden borrar `%TEMP%\t147-glm2b` (1.1 GB) y `%TEMP%\t147\perfiles` (1.0 GB), de GLM, y lo de Timonel de la entrega 2: `t147-e2` (2.9 GB), `t147-e2b` (1.0 GB), `t147-e2a` y `t147\copias` (0.4 GB cada una), y `build\windows` de `baystream-t147` (9.6 GB).

### 10.169 · T-120, entrega 2: entregada y revisada, coincide con la carpeta y pasa a la aceptación de GLM; la ayuda de los segmentos en Windows la decide Carlos, y los dos monitores quedan pendientes (22-nov, 00:10)

**Carlos corrió los dos bloques de la 10.168** (21-nov, 22:14 y 22:15): la decisión con `AGENTS.md` quedó en `5f850e9`, y la mezcla de `t147-piloto4`, en `261ee4b`. Le pasó el prompt a Timonel, y con él **aprobó O-120-5**.

**Timonel entregó la entrega 2 de T-120 a las 23:35,** sobre `261ee4b` y sin commit (`docs/T120-RESULTADOS.md`, «Entrega 2 · El plano y la oficina», E2.1 a E2.13). Carlos pasó su mensaje a las 23:40. Termina con una pregunta: «¿Cómo queda la ayuda de los segmentos en Windows?».

**El paso 0, lo que nadie había corrido:** en una copia limpia de `261ee4b`, con T-120 y la entrega 2 de T-147 juntas, `analyze` da cero y la suite, 2531 de 2531, sin omitidas (22:17 a 22:19). La mezcla no trajo nada.

**Lo que trae la entrega:**
- **O-119-1, el pellizco en el cruce de caber a no caber.** La prueba salió roja antes de cambiar nada, y con el touchpad: 0.562 dp en horizontal, un paso después del cruce, y 0.740 dp en vertical, con la columna al fondo. La hipótesis se confirmó en su mecanismo: un `jumpTo` fuera del alcance medido arma una simulación que devuelve el desplazamiento al tope viejo antes de que se mida el nuevo. El cambio (`plan_drag_confirmation.dart`): hasta el tope medido, `jumpTo`; el resto, `correctPixels`. Las cinco pruebas dan ahora 0.000 dp (0.081 en ráfagas), y las 11 de T-119 siguen pasando.
- **O-128-4, el pellizco y el foco.** `PlanZoomViewport` escucha el ciclo de vida y, al pasar a `inactive`, `hidden` o `paused`, suelta el pellizco del touchpad, la columna congelada y los contactos de la pantalla. Un gesto nuevo del touchpad cierra el que quedó abierto.
- **O2, los segmentos del selector de modo.** En el árbol de Windows cada segmento dice su nombre una vez: «botón Destino», donde decía «botón Destino. Destino. El puerto de descarga de cada contenedor». **Windows no expone la pista** (`hint`), que es donde la propuesta ponía la ayuda (1.6.1): la ayuda ya no se oye ahí. Lo decide Carlos, abajo.
- **O-120-4, el cuadro con la Lista arriba.** Se veía en Windows y en la Web. Ahora, al llegar desde una barra de Estadísticas, la Lista se dispone sin pintarse hasta que salta a su título.
- **O-120-5:** en el teléfono, «Carga especial» enseña sus tres chips, sin «Ver las 3 cargas».
- **D9, precisada en `DESIGN.md` 18.5,** con ocho pruebas de la lista corta y dos de la Lista con una matrícula repetida. Las diez pasan también contra `261ee4b`: fijan lo que ya estaba bien. La última tarjeta se ve entera, como leyó Yov en la 10.154.
- **Cifras:** 27 pruebas nuevas, de las que 13 fallan contra `261ee4b`; la suite, 2558 de 2558, sin omitidas, y `analyze` en cero, en la carpeta y en una copia limpia. `pubspec.*` no cambia.

**Lo que Yov comprobó contra la carpeta y la evidencia:**
- **el árbol:** contra `261ee4b` cambian 7 archivos y hay 11 nuevos, los 18 de su bloque. No cambian `pubspec.*`, `lib/main.dart`, los congelados, `domain/`, `data/` ni los archivos de T-147, y no hay ningún `// ignore:`;
- **los registros:** el paso 0 (`analyze`, de 22:17:05 a 22:17:23, y la suite, hasta las 22:19:48); `analyze` y la suite de la carpeta (23:25:52 a 23:28:08), y los de la copia limpia (23:28:34 a 23:30:54). El último cambio de código es de las 23:22:56, antes de todos ellos. El manifiesto de la copia limpia coincide con la carpeta en las 17 rutas, por su huella;
- **las rojas,** cada una en su comprobación y ninguna de compilación: 5 de 8 del pellizco (dos de O-119-1 y las tres de O-128-4), 4 de 4 del selector y 4 de 15 de la Lista (las dos de O-120-5 y dos de las tres de O-120-4);
- **el código:** los cuatro archivos de `lib/` hacen lo que dice el informe, y nada más. Nadie escucha con `addListener` los desplazamientos del plano, y `_dejarQuieto` solo corre cuando la escala cambió;
- **O2 en Windows:** los dos árboles, de 500 líneas, difieren en 10: los cinco segmentos, en UIA y en MSAA. En los dos, la ayuda de UIA y la descripción y la ayuda de MSAA vienen vacías;
- **O-128-4 en la app:** en Windows, en el banco de la punta el pellizco sigue abierto después de perder el foco y la rueda no mueve la columna (37.2 → 37.2); en el de la entrega se suelta y la mueve (37.2 → 137.2). En la Web se suelta igual; ahí la punta no se corrió;
- **la Web:** en las siete corridas, el `main.dart.js` que cargó la página es el de la carpeta que se sirve, y cada una fue con su perfil. El `lib/` del banco es el de la carpeta, salvo un comentario;
- **la pantalla:** Yov abrió las cuatro hojas de cuadros de O-120-4 y 9 de las 165 capturas. Antes, entre Estadísticas y el título sale un cuadro con el resumen del viaje, los botones y los filtros; después no sale, ni en Windows ni en la Web. A 360 × 800, las tres cargas van una por renglón, de día con la letra a 1.0 y de noche a 2.0. La lista corta de VELAG, a 360, y la de «Sin destino», a 1366 de noche, enseñan el título y sus dos tarjetas enteras. Con la matrícula repetida, el aviso «Matrículas repetidas en EQD: 1 contenedor · revisa esas celdas con quien hizo el plan» está arriba, en el resumen;
- **nombres y matrículas reales:** ninguno en las 18 rutas.

**Lo que la revisión deja anotado, y no detiene la aceptación:**
- **O-119-1 quedó corregido en las pruebas, no visto en la app.** En el banco, con eventos sintéticos, la punta y la entrega dan las mismas cifras (0.52, 0.28 y 0.50 dp): el instrumento no las distingue. Y los 1.9 dp que midió Codex en Chrome (10.81) no se reprodujeron: el pellizco de la Web ya daba 0.000 en las pruebas. Lo dice un pellizco de verdad, con la mano de Carlos: el escenario `mano` del banco;
- **`correctPixels`:** la documentación del SDK lo reserva para corregir durante la disposición. Aquí se usa justo antes del cuadro que vuelve a medir, y las pruebas lo fijan cuadro por cuadro. Se mira otra vez cuando cambie la versión de Flutter;
- **O-120-4 cambia un cuadro con la Lista arriba por un cuadro con la columna vacía.** En la grabación de Windows ocupa dos cuadros, con el conductor capturando por dentro; sin esa captura no se midió. En ese cuadro la Lista tampoco está en el árbol accesible: lo dice el código, y nadie lo ha medido;
- **la descripción emergente de los segmentos** sale ahora sobre el icono y sobre el rótulo, no sobre todo el segmento. Su prueba comprueba que está, no que salga al pasar el mouse, y no hay captura. En la Web no se midió qué recibe el lector;
- **`test/t120_filtros_matriz_test.dart`** cambia por O-120-5: en el teléfono esperaba tres filas en dos líneas y ahora, dos. De sus seis casos rojos contra la punta no quedó registro;
- **O-120-5 hace más alta la fila** con la letra a 1.0: tres renglones en vez de dos, unos 56 dp, según Timonel. Suma a O-120-2. Con las tres cargas en cero ocupa lo mismo;
- **Android no se tocó ni se miró.** Y la corrida `windows/punta-foco`, que no terminó, no está en el informe;
- **`DESIGN.md`:** además de 18.5 y de lo que decía 1.11 (14.6, 16.2 y 16.3), Timonel puso al día 18.3, que es de T-120 y describe la fila que O-120-5 cambia. Se acepta. 14.9 espera a los monitores;
- **las horas,** por los archivos: de las 22:16 a las 23:35.

**O-120-6 (nueva, P3) · La tarjeta de una matrícula repetida no lo dice.** Con un plan que trae una matrícula en dos celdas, la Lista enseña dos tarjetas, una por celda, cada una con su naviera y su posición. El título cuenta las celdas («Contenedores (12)»), y el aviso del lector está arriba, en el resumen. Ninguna tarjeta dice que su matrícula está repetida, y las dos llevan la misma clave; la lista es perezosa y se reconstruye bien, y la prueba lo fija. La anotó Timonel, que no lo toma como defecto: la Lista enseña lo que trae el archivo, y el plano marca las dos celdas desde T-147. Va con O-120-1, al bloque 4.

**La ayuda de los segmentos en Windows: decide Carlos.**
- **Lo que pasa:** la ayuda de cada modo («El puerto de descarga de cada contenedor», «Toca un contenedor o busca su OR para cargarlo») iba en la descripción emergente, y Windows la pegaba al nombre: por eso el nombre se oía dos veces, y por eso mismo se oía la ayuda. La propuesta la pasó a la pista, contando con que Windows la diera como descripción. No la da. Hoy, en Windows, la ayuda queda solo en la descripción emergente, con el mouse.
- **Opción 1, la que recomienda Yov:** en Windows, la ayuda va una vez detrás del nombre: «Destino. El puerto de descarga de cada contenedor». Lo aprobado en la 10.148 era quitar la repetición, no la ayuda. Son cinco textos, y son lo que le dice a quien usa el lector qué enseña o qué hace cada modo. La 1.0.2, la publicada, sí los dice. Con «Acciones» (10.45) no se perdía nada: su descripción solo repetía el nombre. Es un cambio chico, y va en la corrección de esta entrega.
- **Opción 2:** se queda como está, igual que «Acciones». Con el lector de Windows, la ayuda no se oye.
- En las dos, lo medido es el árbol accesible, no un lector de pantalla hablando.

**Los dos monitores siguen pendientes:** Carlos no pudo en esa sesión. `tool/t120_monitores.ps1` está listo. Yov lo leyó: solo abre el banco que se le da; exige que el banco, su almacén y el caso estén en `%TEMP%`, y escribe dentro de `build\t120\e2`. Falta compilar el banco en depuración, que ocupa unos 9 GB, y unos 30 minutos de Carlos, con Timonel en su mismo chat. En esa sesión cabe también el pellizco de verdad, en Windows y en Chrome.

**Lo que sigue:**
1. Carlos: dos bloques en `sprint-4`, la entrega de Timonel (18 rutas) y esta decisión; y uno en `baystream-qa-r4`, que pasa a la punta de `sprint-4`.
2. GLM 5.3 Flash, en Max, en un chat nuevo: la aceptación, sobre esa punta (10.137). No espera a O2 ni a los monitores. El prompt está en el documento del proyecto `BayStream_T120_e2_revision_22nov.md`.
3. Después, una sola corrección de la entrega 2, con Timonel en su mismo chat: lo que encuentre GLM, la ayuda en Windows si Carlos elige la opción 1, y los dos monitores, con Carlos. Mientras GLM acepta, Timonel no toca la carpeta.
4. La entrega 3 de T-147, si Carlos aprueba el corte de la 10.168, y la versión.

**`DESIGN.md` 17.7 sigue pendiente de Yov** (10.168). El archivo va en la entrega de Timonel, con su huella en el bloque: Yov lo edita cuando ese commit esté hecho.

**Siguen pendientes de Carlos:** la ayuda de los segmentos en Windows; el corte de la próxima versión (10.168); los 30 minutos de los monitores; si Antigravity queda de respaldo (10.137), y desactivar las cuentas de demostración, que vencían el 14-nov (10.113).

**El disco de la laptop** está al 94 %, con 62 GB libres. `%TEMP%\t120-e2\`, de 13 GB, se queda hasta los monitores. Lo de T-147 que listaba la 10.168, unos 16 GB, ya se puede borrar.

### 10.170 · T-120, entrega 2: aceptada por GLM, con un hallazgo nuevo (T120-E2-01, P3) que entra a la corrección; `DESIGN.md` 17.7, puesto (22-nov, 12:40)

**Carlos corrió los tres bloques de la 10.169** (22-nov, 09:56): la entrega 2 de T-120 quedó en `sprint-4` (`7ace4b4`); la decisión, en `fcc8302`, y `baystream-qa-r4`, en esa punta. De la ayuda de los segmentos en Windows y del corte de la versión todavía no ha dicho nada.

**GLM aceptó la entrega 2 de T-120** el 22-nov, de las 10:00 a las 11:28, en un chat nuevo (`docs/t120/entrega2/aceptacion-glm.md`, con su evidencia en `build/t120/glm-e2/` de `baystream-qa-r4`: 157 MB en 1072 archivos). **Su dictamen: PASA, con un hallazgo nuevo, T120-E2-01 (P3), que no detiene.**

**Lo que GLM corrió y vio:**
- la punta `fcc8302`, con las 18 rutas de la entrega en `7ace4b4`;
- `analyze` en cero, en una copia limpia y en la carpeta, y la suite, 2558 de 2558 en una corrida, sin omitidas;
- las 13 rojas contra `261ee4b`, cada una en su comprobación. Y las seis del teléfono de `test/t120_filtros_matriz_test.dart`, de las que no había registro: esperan dos renglones, y la punta de antes da tres;
- cinco corridas en Windows y cinco en la Web, todas terminadas, sin errores ni textos que no caben. En la Web, cada una con el programa de la carpeta que se sirve;
- O-120-5, D9 y la matrícula repetida, de día y de noche;
- **O-120-4: ningún cuadro enseña la Lista arriba.** En la grabación de Windows, dos de los cuatro toques dejan uno y dos cuadros con la columna vacía, y en los otros dos la grabación tiene huecos. En la de Chrome sale un cuadro vacío en tres de los cuatro toques;
- **O-128-4, con una pérdida de foco de verdad:** el pellizco se suelta y la rueda vuelve a mover la columna, en Windows y en la Web;
- **O2:** los cinco segmentos, una vez, en UIA y en MSAA. Contra la punta de antes cambian los 10 renglones de esos segmentos y nada más, y la ayuda viene vacía;
- **las sondas:** O-119-1 da 0.000 dp en pasos de 0.5 % y de 3 %, alejando desde el 300 %, en los topes, con la rejilla en su extremo y con la letra a 2.0. El ciclo de vida no lanza nada; la Lista nunca se queda sin pintar; y a 320 dp, y con la letra a 1.45, la fila de carga no se desborda;
- **O-120-2, con la misma sonda en los dos lados:** la primera tarjeta queda 56.0 dp más abajo con la letra a 1.0 (de 1053.0 a 1109.0) y 66.6 con la letra a 2.0 (de 1964.6 a 2031.2). Es el renglón de O-120-5.

**T120-E2-01 (P3) · Dos tarjetas con la misma clave rompen el rearme de la Lista.** Con una matrícula en tres celdas, el filtro de su naviera deja a la vista dos tarjetas de esa matrícula. Al soltarlo, la lista perezosa lanza una aserción del framework (`indexOf(child) > index`) y, detrás, otras dos. En release la aserción no corre, pero el orden de las tarjetas queda inconsistente. **Yov leyó la causa en el código:** `ContainersSliverList` le da a cada tarjeta la clave de su matrícula y la busca por ella (`findChildIndexCallback`); con una matrícula repetida, dos tarjetas comparten clave. Es la otra mitad de O-120-6, y la prueba de Timonel solo cubría el filtro que deja una de las dos. La salida es que la clave lleve la celda. **Entra a la corrección.**

**Lo que Yov comprobó de la aceptación:**
- `baystream-qa-r4` sigue igual a `fcc8302` en sus 2182 archivos, y lo único nuevo es el informe;
- los registros dicen lo que el informe: la suite, `analyze`, las rojas (5 de 8, 4 de 4, 4 de 15 y 6 de 17) y las diez corridas, con sus capturas (30, 8, 12, 8 y 1) y su «fin»;
- **en la Web corrió el mismo programa que probó Timonel:** el `main.dart.js` que compiló GLM tiene la huella del de Timonel. Sus perfiles de Chrome ya no están, y los de Timonel siguen;
- el árbol de Windows de GLM es igual, línea por línea, al de la entrega de Timonel, y difiere del de la punta en 10;
- Yov abrió dos hojas de cuadros y una captura: el toque 3 de Windows, con sus dos cuadros vacíos; el toque 1 de la Web, con uno, y la lista corta de VELAG a 1366. Dicen lo del informe;
- las horas salen de sus archivos: de las 10:00:09 a las 11:28.

**Cinco cosas del informe que no son como dice.** El dictamen y las cifras no cambian, y quedan anotadas aquí:
- **la sonda corrió diez veces, y el informe cita la sexta** (`e/sonda-salida-6.txt`). En esa fallan tres pruebas: dos por errores de la propia sonda y la del hallazgo. La última, con las 20 en verde y las mismas cifras, es `e/sonda-salida-10.txt`;
- **«un dedo vuelve a desplazar la rejilla» no lo comprobó nadie.** En el teléfono, después de perder el foco con dos dedos puestos, la sonda de GLM movió la rejilla 0.0 dp. GLM lo atribuye a su instrumento, y es lo probable: manda el arrastre en un solo paso. Pero la prueba de Timonel que lleva esa frase en el nombre tampoco arrastra: solo comprueba que la rejilla vuelve a ser desplazable. Va a la corrección;
- **las hojas de cuadros de Windows no están en la evidencia.** El informe remite a `d/cuadros-web/`, que tiene las de la Web; las de Windows están en `%TEMP%\t120-glm2\cuadros-o1204\`. La grabación, `ventana.mkv`, sí está;
- de MSAA, GLM midió la ayuda, no la descripción. La descripción la midió Timonel;
- de la lista corta dice que el título queda «arriba». La captura lo enseña a media vista, con toda la lista a la vista, que es lo que pide D9.

**Lo que GLM no hizo, y lo dice:** el banco sin la captura por dentro, a 60 cuadros; la descripción emergente con el mouse y el árbol de accesibilidad de Chrome, y Android. Eran opcionales. Sigue sin medirse qué recibe el lector en la Web, y dónde sale la descripción emergente.

**Una incidencia de la máquina:** la primera compilación del banco de GLM falló, porque el SDK de C++ de Firebase quedó extraído a medias. GLM completó la extracción dentro de su copia, desde el zip ya descargado, y la segunda compiló. Ese SDK ocupa 8.5 GB extraído, en cada banco nuevo.

**La entrega 2 de T-120 queda aceptada, con observaciones.** El piso de `sprint-4` es **2558**.

**`DESIGN.md` 17.7, puesto.** Estaba pendiente desde la 10.168: lo que cambia en pantalla con la entrega 2 de T-147, en sus dos partes, con los textos de E2a-10.1, E2b-10.1 y E2b-18.8 del informe de Timonel. Yov cotejó contra el código de la punta cada texto entre comillas, y coinciden. Dos ajustes: la tercera ficha de la tarjeta de las celdas sin dueño es «No», como quedó en la 2b, y no «No: piden motivo»; y se suma lo que lee el muelle con la operación cerrada. Va en el commit de esta decisión.

**Sigue la corrección 1 de la entrega 2 de T-120,** con Timonel, en su mismo chat:
- **A · T120-E2-01:** la clave de la tarjeta, con su celda, y las pruebas con la matrícula en dos y en tres celdas;
- **B · la ayuda de los segmentos en Windows,** una vez, detrás del nombre: la opción 1 de la 10.169. **La decide Carlos al pasar el prompt:** si no la quiere, borra ese punto;
- **C · los dos monitores y el pellizco de verdad,** con unos 30 minutos de Carlos. Si no puede en esa sesión, Timonel entrega lo demás;
- **D · lo que dejaron las dos revisiones:** que la prueba de los dos contactos arrastre de verdad; qué recibe el lector en la Web; dónde sale la descripción emergente, con el mouse, y cuántos cuadros dura la columna vacía de O-120-4 sin la captura por dentro.

El prompt está en el documento del proyecto `BayStream_T120_e2_aceptada_22nov.md`. La corrección la acepta GLM, en un chat nuevo. Después, la entrega 3 de T-147, si Carlos aprueba el corte, y la versión.

**Los bloques:** uno en `baystream-qa-r4`, con el informe de GLM, que sube a `sprint-4`; y uno en `baystream-rediseno`, que trae ese commit y sube esta decisión con `DESIGN.md`.

**Siguen pendientes de Carlos:** la ayuda de los segmentos en Windows, al pasar el prompt; el corte de la próxima versión (10.168); los 30 minutos de los monitores; si Antigravity queda de respaldo (10.137), y desactivar las cuentas de demostración, que vencían el 14-nov (10.113).

**El disco de la laptop** está al 96 %, con 46 GB libres: la aceptación se llevó 16 GB. Ya se pueden borrar:
- `%TEMP%\t120-glm2\`, de GLM, de 12 GB;
- lo de T-147 que listaba la 10.168, unos 16 GB;
- lo de la entrega 1 de T-120: `%TEMP%\t120-ram\`, de 3.3 GB, y sus copias (`t120-antes`, `t120-glm-*`, `t120-limpia-*`, `t120-e1c1-*` y `t120-cache-*`), cerca de 1.6 GB entre todas.

`%TEMP%\t120-e2\`, de 13 GB, se queda hasta los monitores, que piden unos 9 GB más. Mejor borrar desde el Explorador: esas carpetas traen enlaces al caché de paquetes, y el Explorador borra el enlace, no lo enlazado.

### 10.171 · T-120, corrección 1 de la entrega 2: entregada y revisada, coincide con la carpeta y pasa a la aceptación de GLM; el arrastre de una celda al perder el foco queda por comprobar (O-120-7) (22-nov, 15:10)

**Carlos corrió los dos bloques de la 10.170** (22-nov, 12:37): el informe de GLM quedó en `b1d7dae`, y la decisión con `DESIGN.md` 17.7, en `1a7b03b`. Le pasó el prompt a Timonel con el punto B, y con eso **aprobó la ayuda de los segmentos en Windows,** la opción 1 de la 10.169. Del corte de la versión todavía no ha dicho nada.

**D1 fue un hallazgo, a media corrección** (13:51). Timonel hizo que la prueba de los dos contactos arrastrara de verdad, en seis pasos, y el producto no se movió: después de dos contactos que nunca se levantan y una pérdida de foco, un dedo nuevo desplazaba la rejilla 0.0 dp. Lo dijo antes de corregirlo, como pedía el prompt. Yov recomendó corregirlo ahí mismo, con un tope de 30 minutos y una pista: cancelar esos contactos también en Flutter. Carlos eligió eso. **En la 10.170, Yov dio por probable que ese 0.0 fuera del instrumento de GLM. No lo era: el producto no se movía.**

**Timonel terminó la corrección a las 14:40,** sobre `1a7b03b` y sin commit (`docs/T120-RESULTADOS.md`, «Corrección 1 de la entrega 2», C2.1 a C2.12). Carlos pasó su mensaje a las 14:48.

**Lo que trae:**
- **A · T120-E2-01, la clave de la tarjeta.** La prueba salió roja antes de cambiar nada con la matrícula en tres celdas, que es el caso de GLM, y **también con dos,** que es lo que traería un plan de verdad. Ahora la clave de cada tarjeta lleva su celda (`tarjeta-TSTU0000003-0020382`), y la Lista la busca por ella. Lo que se ve no cambia. La prueba va en su propio archivo: contra el código de antes deja el árbol roto, y hacía fallar a las que venían después.
- **B · la ayuda de los segmentos en Windows.** En la app de Windows, el nombre de cada segmento lleva su ayuda una vez, detrás: «botón Destino. El puerto de descarga de cada contenedor». En las demás plataformas, también en la Web, la ayuda sigue como pista.
- **D1 · un dedo vuelve a desplazar la rejilla.** Los contactos que siguen puestos al perder el foco se cancelan también en Flutter (`cancelPointer`, como hace el `Navigator` al cambiar de ruta). Con eso, el dedo nuevo mueve la rejilla 60 dp, igual que cuando el sistema cancela los contactos. El cambio tomó dos minutos, de las 14:05 a las 14:07. **Cambia el arrastre de una celda:** si la ventana pierde el foco a medio arrastre, ese arrastre ya no sigue. Va abajo, en O-120-7.
- **D2 · lo que recibe el lector en la Web.** En el árbol de accesibilidad de Chrome, cada segmento es un `radio`, con su nombre una vez y la ayuda como descripción. En la Web la pista sí llega, y por eso ahí no cambia nada.
- **D3 · la descripción emergente, con el mouse.** Sale sobre el icono y sobre el rótulo. Sobre el borde del segmento no sale. No se cambió.
- **D4 · O-120-4, sin la captura por dentro.** La columna vacía dura dos cuadros de 60, unos 33 ms, en tres de los seis toques, y hasta tres en los otros, donde la grabación pierde cuadros. El código esperaba uno.
- **C · los dos monitores y el pellizco de verdad siguen pendientes.** Carlos no pudo en esa sesión.
- **Cifras:** la suite, 2563 de 2563 (2558 + 5), sin omitidas, y `analyze` en cero, en la carpeta y en una copia limpia. Contra `1a7b03b` fallan 8 de las 32 pruebas de los cuatro archivos. `pubspec.*` no cambia. El piso de `sprint-4` sigue en 2558 hasta que GLM acepte.

**Lo que Yov comprobó contra la carpeta y la evidencia:**
- **el árbol:** contra `1a7b03b` cambian 13 archivos y hay uno nuevo, los 14 de su bloque. De `DESIGN.md` cambian 14.6 y 18.4; 17.7 está intacta. No cambian `pubspec.*`, `lib/main.dart`, los congelados ni los archivos de T-147, y no hay ningún `// ignore:`. Las dos sondas temporales ya no están;
- **los registros:** `analyze` y la suite de la carpeta (14:28:50 a 14:31:09), y los de la copia limpia (14:31:39 a 14:34:12). El último cambio de código es de las 14:22:05, antes de todos ellos. El manifiesto de la copia limpia coincide con la carpeta en sus 13 rutas, por su huella;
- **las rojas,** cada una en su comprobación y ninguna de compilación: las tres de Windows del selector, las dos de T120-E2-01, las dos de la matrícula repetida y la de los dos contactos. Con dos celdas sale la misma aserción del framework que con tres;
- **el código:** los tres archivos de `lib/` hacen lo que dice el informe, y nada más. En el repositorio, nadie más buscaba la clave vieja. La sonda de GLM, que está fuera, sí: busca `tarjeta-TSTU0000001`, y ya no la encuentra;
- **B en Windows:** el árbol de la corrección y el de la entrega 2, de 500 líneas, difieren en 10: los cinco segmentos, en UIA y en MSAA;
- **la Web:** en las dos corridas, el `main.dart.js` que cargó la página es el de la carpeta que se sirve, y cada una fue con su perfil nuevo. El `lib/` del banco es el de la carpeta. En el árbol de Chrome están los cinco segmentos, con el nombre y la descripción que dice el informe;
- **D1:** antes del cambio, la sonda da 0.0 dp en la rejilla con dos contactos viejos, y 0.0 en la columna con uno solo. Después da 60 en sus ocho casos. Las 59 pruebas vecinas, las de T-119, las del pellizco y las del arrastre, siguen en verde;
- **la pantalla:** Yov abrió seis imágenes. Con el filtro de LNB, en Windows a 1366 de día y en la Web a 360 de noche, se lee «Contenedores (4), naviera LNB», con las dos tarjetas de TSTU0000003 seguidas, en Fila 03 y en Fila 04. Al soltarlo, «Contenedores (13)», en su orden. En la hoja del mouse, la descripción sale sobre el icono y sobre el rótulo, y en los tres bordes que enseña, no. En la del toque 1, los cuadros 48 y 49 traen la columna vacía, y el 50, el título;
- **las claves, en los pasos del conductor:** en Windows y en la Web, de día y de noche y en los dos tamaños, las tarjetas van en su orden, cada una con su celda, y sin errores de Flutter;
- **nombres y matrículas reales:** ninguno en las 14 rutas;
- **las horas,** por los archivos: de la primera roja, a las 13:41, al informe, a las 14:36.

**O-120-7 (nueva, P3, por comprobar) · Un arrastre de celda cancelado puede tomarse como soltado.**
- **Lo que dice el informe:** si la ventana pierde el foco a medio arrastre de una celda, el arrastre se cancela, y al soltar no sale nada ni se registra nada.
- **Lo que Yov leyó, sin correrlo,** en el código de Flutter y en el del plano: Flutter avisa del final de un arrastre igual cuando se cancela que cuando se suelta (`onDragEnd`), y el plano no los distingue (`_PlanDragSource._soltar`, de T-122): toma como destino la celda que quedó bajo el puntero. Si es así, al perder el foco con el puntero sobre otra celda saldría en ese momento la hoja que confirma el movimiento, o el aviso de que no se puede, sin que nadie haya soltado.
- **Lo que no pasa:** nada se guarda sin pulsar «Confirmar».
- No sería nuevo del todo: es lo que ya haría cuando el sistema cancela un contacto. La corrección lo extiende a perder el foco.
- La salida de la sonda con la que Timonel lo miró no quedó en la evidencia, y ninguna prueba de la suite fija este caso.
- **Lo mide GLM en la aceptación,** con el puntero sobre otra celda, sobre la de origen y fuera de las celdas. Si se confirma, la salida es que un arrastre cancelado no proponga nada, con su prueba. Iría en la sesión de los monitores.

**Lo que la revisión deja anotado, y no detiene la aceptación:**
- **cancelar todos los contactos es lo prudente.** Cancelar solo cuando hay dos dejaría como estaba el caso de un contacto viejo, que no dejaba mover la columna;
- **la clave nueva se repite si un archivo trae la misma matrícula dos veces en la misma celda.** El lector guarda los dos contenedores. Nadie lo ha probado: lo prueba GLM. Si falla, la clave lleva el identificador del contenedor, que es único;
- **lo medido es el árbol accesible,** en Windows y en Chrome, no un lector de pantalla hablando;
- **en `columna-vacia.json`, los campos que terminan en `_ms` traen marcas de cuadro,** de un sesentavo de segundo, no milisegundos. El informe las lee bien;
- **el informe dice que las salidas de las dos sondas quedaron en la evidencia.** Está la del dedo; la del arrastre, no;
- **O-120-4 queda como está:** dos cuadros con la columna vacía donde salía uno con la Lista arriba.

**Lo que sigue:**
1. Carlos: dos bloques en `sprint-4`, la corrección de Timonel (14 rutas) y esta decisión; y uno en `baystream-qa-r4`, que pasa a la punta.
2. GLM 5.3 Flash, en Max, en un chat nuevo: la aceptación de la corrección. El prompt está en el documento del proyecto `BayStream_T120_e2c1_revision_22nov.md`. GLM pone al día su banco de `%TEMP%\t120-glm2\`, sin extraer otra vez el SDK de Firebase.
3. Con Timonel, en su mismo chat, cuando Carlos tenga los 30 minutos: los dos monitores y el pellizco de verdad. En esa sesión entra lo que confirme GLM. Mientras GLM acepta, Timonel no toca la carpeta.
4. La entrega 3 de T-147, si Carlos aprueba el corte de la 10.168, y la versión.

**Siguen pendientes de Carlos:** el corte de la próxima versión (10.168); los 30 minutos de los monitores; si Antigravity queda de respaldo (10.137), y desactivar las cuentas de demostración, que vencían el 14-nov (10.113).

**El disco de la laptop** sigue al 96 %, con 44 GB libres. De lo que listaba la 10.170 no se ha borrado nada. **`%TEMP%\t120-glm2\` ahora se queda** hasta que GLM acepte la corrección: ahí está su banco. Lo demás de esa lista se puede borrar, desde el Explorador: lo de T-147, unos 16 GB, y lo de la entrega 1 de T-120, cerca de 5 GB. De `%TEMP%\t120-e2\`, de 13 GB, se quedan `banco\` y `caso\` para los monitores; lo demás se borra cuando GLM acepte.

### 10.172 · T-120, corrección 1 de la entrega 2: aceptada por GLM, con O-120-7 confirmada y dos hallazgos nuevos (T120-E2-02 y T120-E2-03, P3); sigue la corrección 2 (22-nov, 17:25)

**Carlos corrió los tres bloques de la 10.171** (22-nov, 15:21): la corrección 1 de Timonel quedó en `sprint-4` (`07d8236`); la decisión, en `ed1255e`, y `baystream-qa-r4`, en esa punta. Le pasó el prompt a GLM.

**GLM aceptó la corrección 1** el 22-nov, de las 15:26 a las 16:22, en un chat nuevo (`docs/t120/entrega2/aceptacion-glm-c1.md`, con su evidencia en `build/t120/glm-e2c1/` de `baystream-qa-r4`: 8.5 MB en 120 archivos). Carlos pasó su mensaje a las 17:04. **Su dictamen: PASA, con dos hallazgos nuevos, los dos P3 y los dos de antes de la corrección. Y O-120-7 queda confirmada.**

**O-120-7, confirmada: un arrastre de celda cancelado se toma como soltado.** GLM lo midió con una sonda sobre el arnés de T-105, con el dedo y con el mouse, en la punta y contra `1a7b03b`: 16 escenarios en cada lado.
- **En la punta,** al perder el foco con el puntero sobre una celda válida sale en ese momento la hoja que confirma el movimiento, sin que nadie suelte. Sobre una celda que no lo admite, o sobre la de origen, sale el aviso. Fuera de las celdas no sale nada.
- **Contra `1a7b03b`,** al perder el foco el arrastre seguía, y la hoja o el aviso salían al soltar. Con la cancelación del sistema ya salían al momento: eso viene de T-122, y la corrección lo extendió a perder el foco.
- **En ningún caso se registró nada** sin pulsar «Confirmar», y un arrastre nuevo de la misma celda termina en su hoja.

Es lo que Yov había leído en la 10.171. El informe de Timonel decía que al soltar no salía nada: es cierto, porque la hoja o el aviso ya habían salido antes, al perder el foco.

**Lo que GLM corrió y vio, además:**
- la punta `ed1255e`, con las 14 rutas de la corrección en `07d8236`;
- `analyze` en cero, en una copia limpia, y la suite, 2563 de 2563 en una corrida, sin omitidas;
- las 8 rojas contra `1a7b03b`, cada una en su comprobación: las dos de las claves, con la aserción de T120-E2-01; las tres de Windows del selector; las dos de la matrícula repetida, y la de los dos contactos, con 0.0 dp;
- **D1:** después de dos contactos sin levantar, o de uno, y del ciclo de vida entero, un dedo nuevo mueve la rejilla y la columna 60 dp. El «up» de los contactos viejos no lanza nada, la rueda mueve la columna y un clic abre el detalle de una celda;
- **la clave de la tarjeta:** con la matrícula en dos celdas de navieras distintas, y en cuatro celdas, hay una clave por tarjeta y la Lista se rearma sin errores;
- **B en las demás plataformas:** en iOS, macOS y Linux la ayuda va como pista, igual que en Android;
- **Windows:** tres corridas terminadas, sin errores de Flutter, con 20, 1 y 8 capturas. El árbol accesible cambia en 10 líneas contra el de la mañana, las de los cinco segmentos, y nada más;
- **la Web:** tres corridas, con el programa de la carpeta que se sirve. En el árbol de Chrome, los cinco segmentos son `radio`, con la ayuda como descripción. La descripción emergente sale sobre el icono y sobre el rótulo, y sobre el borde no.

**T120-E2-02 (P3) · Después de dos contactos y de perder el foco, un pellizco del touchpad no amplía.**
- **Lo medido:** con dos contactos sin levantar y el ciclo de vida entero, un pellizco del touchpad deja la escala en 1.000. La rueda sí mueve la columna.
- **No lo trajo la corrección:** contra `1a7b03b` falla igual, y además fallaba con un solo contacto, que la corrección arregló.
- **La causa no está leída.** Con los mismos dos contactos cancelados directo, sin el ciclo de vida, el pellizco amplía: lo que lo deja así es el camino de perder el foco, no la cancelación.
- Es una sonda de widgets, con eventos sintéticos y un solo paso de pellizco. En un equipo pide una pantalla táctil y un touchpad a la vez, y dos contactos que no se levanten: es raro.
- **Va a la corrección,** primero con su prueba roja y su causa.

**T120-E2-03 (P3) · Elegir en el buscador una matrícula repetida rompe el armado del Plano.**
- **Lo medido:** con una matrícula en dos celdas del mismo nivel de una bahía, el buscador da dos resultados. Al elegir uno, el Plano lanza «Duplicate keys found». Contra `1a7b03b` pasa igual.
- **La causa, leída por Yov en el código:** el buscador resalta por matrícula, y cada celda resaltada va dentro de un `_RevealPosition` con la clave de la matrícula (`bay_plan_view.dart`). Las celdas de un nivel son hijas de una misma fila, así que dos resaltadas comparten clave. Es la familia de T120-E2-01, en el Plano.
- El plan de prueba de la matrícula repetida de T-147 tiene esa forma: 018-01-82 y 018-00-82.
- En release la aserción no corre, y nadie ha mirado qué se ve ahí.
- **Va a la corrección:** la clave, por contenedor.

**Lo que Yov comprobó de la aceptación:**
- `baystream-qa-r4` es igual a `ed1255e` en sus 2184 archivos, y lo único nuevo es el informe;
- los registros dicen lo que el informe: `analyze`, la suite, las rojas (2 de 2, 3 de 7, 2 de 15 y 1 de 8), las tres corridas de Windows y las tres de la Web;
- **la sonda de O-120-7,** leída: manda los eventos crudos, comprueba que el arrastre empezó, y mira la hoja, el aviso y la bitácora del arnés antes y después de soltar. Sus dos salidas dicen lo que dicen las tablas del informe;
- **en la Web corrió el mismo programa que probó Timonel:** el `main.dart.js` que compiló GLM tiene su misma huella;
- el árbol de Windows de GLM es igual, línea por línea, al de la corrección de Timonel;
- el banco de GLM quedó con el `lib/` y el `tool/` de la punta, y sus perfiles de Chrome ya no están;
- Yov abrió tres imágenes de GLM: la Lista con el filtro de LNB en Windows, de noche, y dos del mouse sobre el selector, en la Web. Dicen lo del informe;
- las horas salen de sus archivos: de las 15:26 a las 16:22, y el informe, a las 16:26.

**Tres cosas del informe que no son como dice.** El dictamen no cambia:
- **«con la misma matrícula dos veces en la misma celda, la Lista enseña una tarjeta».** La sonda cuenta las tarjetas por su texto, y dos tarjetas iguales le cuentan como una. La Lista recibe los dos contenedores del lector, con la misma clave. Y el archivo de esa sonda trae solo esos dos, así que el filtro no mueve ninguna tarjeta, que es lo que rompía en T120-E2-01. **Ese caso sigue sin probar,** y va a la corrección;
- **de T120-E2-02 dice que pasa «lo mismo con el ciclo corto».** La sonda define ese ciclo y no lo usa: ninguna salida lo dice;
- **de T120-E2-03 dice que es una fila con la clave de la matrícula, y que los dos resultados llevan a lo mismo.** La evidencia trae solo la primera línea de cada error, y el segundo resultado se midió después de volver a montar la página, con errores de ese remonte. La causa es la que leyó Yov, arriba.

Y en su mensaje, no en el informe, GLM dice que la salida de T120-E2-02 es la de O-120-7. No lo es: son dos cosas distintas.

**Lo que GLM no hizo, y lo dice:** los dos monitores y el pellizco de verdad, que no eran suyos; Android, y un lector de pantalla hablando.

**La corrección 1 de la entrega 2 de T-120 queda aceptada, con observaciones.** El piso de `sprint-4` sube a **2563**.

**Sigue la corrección 2 de la entrega 2,** con Timonel, en su mismo chat. **La aprueba Carlos al pasar el prompt:**
- **A · O-120-7:** un arrastre de celda cancelado no propone nada, ni la hoja ni el aviso, lo cancele el sistema o el plano al perder el foco. Con su prueba, que hoy no existe;
- **B · las claves, por contenedor:** la del Plano (T120-E2-03) y, si la prueba de la misma celda falla, la de la tarjeta de la Lista;
- **C · T120-E2-02:** primero la prueba roja y la causa. Se corrige si es chico; si no, Timonel lo dice antes de tocar nada;
- **D · los dos monitores y el pellizco de verdad,** con unos 30 minutos de Carlos. Si no puede en esa sesión, Timonel entrega lo demás.

No entra que cada resultado del buscador resalte solo su celda: hoy resalta la matrícula, en todas sus celdas. Va con O-120-6, al bloque 4.

El prompt está en el documento del proyecto `BayStream_T120_e2c1_aceptada_22nov.md`. La corrección 2 la acepta GLM, en un chat nuevo. Después, la entrega 3 de T-147, si Carlos aprueba el corte, y la versión.

**Los bloques:** uno en `baystream-qa-r4`, con el informe de GLM, que sube a `sprint-4`; y uno en `baystream-rediseno`, que trae ese commit y sube esta decisión.

**Siguen pendientes de Carlos:** el corte de la próxima versión (10.168); los 30 minutos de los monitores; si Antigravity queda de respaldo (10.137), y desactivar las cuentas de demostración, que vencían el 14-nov (10.113).

**El disco de la laptop** sigue al 96 %, con 43 GB libres. `%TEMP%\t120-glm2\`, de 12 GB, se queda hasta que GLM acepte la corrección 2. Ya se puede borrar, desde el Explorador: de `%TEMP%\t120-e2\`, todo menos `banco\` y `caso\`; lo de T-147, unos 16 GB, y lo de la entrega 1 de T-120, cerca de 5 GB.

### 10.173 · T-120, corrección 2 de la entrega 2: entregada y revisada, coincide con la carpeta y pasa a la aceptación de GLM; T120-E2-02 queda como observación con su causa, y sale O-120-8 (22-nov, 20:35)

**Carlos corrió los dos bloques de la 10.172** (22-nov, 17:40): el informe de GLM quedó en `6aaefa9`, y la decisión, en `f828860`. Le pasó el prompt a Timonel, y con eso **aprobó la corrección 2.** Del corte de la versión todavía no ha dicho nada.

**La consulta de C, a media corrección** (18:37). Timonel leyó la causa de T120-E2-02 dentro de su tope y preguntó antes de tocar nada, como pedía el prompt. Dio tres salidas: un arreglo chico (que al perder el foco se cancelen todos los contactos de la ventana, con una ruta global de punteros), el arreglo de fondo, o dejarlo como observación. Carlos le pasó la pregunta a Yov desde el teléfono, con la laptop sin enlazar: Yov respondió con lo que tenía a mano, sin leer la carpeta, y no escribió nada en este archivo. **Recomendó dejarlo como observación,** con su causa, sus pruebas y una nota del arreglo de fondo, y Carlos eligió eso. Las razones:
- el arreglo chico cierra solo una esquina rara, la de dos dedos puestos y perder el foco, y mete un efecto en toda la ventana, también en los teléfonos del muelle, sin medirlo;
- el de fondo cambia el gesto táctil del plano, y eso pide una pantalla táctil de verdad.

**Timonel terminó la corrección a las 19:58,** sobre `f828860` y sin commit (`docs/T120-RESULTADOS.md`, «Corrección 2 de la entrega 2», E2c2.1 a E2c2.12). Carlos pasó su mensaje a las 20:05.

**Lo que trae:**
- **A · O-120-7, corregida.** Un arrastre de celda cancelado ya no propone nada: ni la hoja ni el aviso, lo cancele el sistema o el plano al perder el foco. La celda que se arrastra va dentro de un `Listener`, que ve la cancelación antes que el arrastre; si el contacto se canceló, el plano no busca destino. `wasAccepted` no servía: también es falso con la regla de T-122. Soltar de verdad no cambia. La prueba nueva tiene 12 casos: el dedo y el mouse; sobre una celda válida, una que no lo admite y la de origen; y la cancelación del sistema y la pérdida de foco.
- **B1 · T120-E2-03, corregida.** La clave de la celda resaltada es ahora de la celda y la matrícula (`revelar-0020382-TSTU0000003`). Con cualquiera de los dos resultados del buscador, el Plano se arma sin errores, en su bahía, con las dos celdas resaltadas, porque el buscador resalta por matrícula. Ninguna otra clave del Plano se puede repetir entre celdas hermanas.
- **B2 · la misma matrícula dos veces en la misma celda sí rompía la Lista,** igual que T120-E2-01. La clave de la tarjeta lleva ahora también el identificador del contenedor, que el lector da a cada uno (`tarjeta-<matrícula>-<celda>-<id>`). La Lista enseña 13 tarjetas, contadas por elemento, y dice «Contenedores (13)»; con el filtro de LNB, «Contenedores (4), naviera LNB».
- **C · T120-E2-02, sin tocar el código.** Queda como observación, con su causa, y de la misma causa sale O-120-8. Van abajo.
- **D · los dos monitores y el pellizco de verdad siguen pendientes.** Carlos no pudo en esa sesión.
- **Cifras:** la suite, 2586 de 2586 (2563 + 23), sin omitidas, y `analyze` en cero, en la carpeta y en una copia limpia. Contra `f828860` fallan 19 de las 48 pruebas de los seis archivos. `pubspec.*` no cambia. El piso de `sprint-4` sigue en 2563 hasta que GLM acepte.

**T120-E2-02 (P3), la causa. No está en el ciclo de vida.**
- En la oficina, el plano va dentro de la columna que se desplaza. Al 100 % la bahía cabe a lo ancho y la rejilla no se desplaza, así que a un dedo que cae en una celda vacía solo lo quiere un arrastre: el de la columna. Flutter se lo da en cuanto el dedo se apoya.
- Mientras la columna arrastra, tapa todo lo que lleva dentro, y el plano con ello. El segundo dedo ya no le llega al plano, y un pellizco del touchpad tampoco.
- Al perder el foco, el plano cancela el contacto que conoce, el primero. El segundo sigue puesto en la columna, que se queda arrastrando y tapando el plano hasta que ese contacto termine.
- Con un solo contacto, el plano lo conoce y lo cancela: es lo que arregló la corrección 1. Y cancelando los dos directo, como hizo GLM, se suelta también el de la columna.
- **La 10.172 decía que lo que lo dejaba así era el camino de perder el foco. No era eso:** el plano nunca vio el segundo contacto.
- **Es del producto, no de la sonda:** pasa con el ciclo corto y con el entero, con cuatro pasos de pellizco, con medio segundo entre el ciclo y el gesto, y en un segundo gesto.
- **Lo que no se sabe:** si Windows, después de un Alt + Tab con dos dedos puestos, manda el final del segundo contacto. Si lo manda, la columna se suelta sola.

**O-120-8 (nueva, P3 por ahora) · En la oficina, al 100 %, el pellizco de dos dedos de una pantalla táctil no amplía si empieza en una celda vacía.**
- **Lo medido,** en pruebas de widgets: a 1366 × 690, dos dedos que se separan de 40 a 160 dp sobre una celda vacía dejan la escala en 1.000. Con la escala en 2, la rejilla también se desplaza, el plano ve los dos dedos y amplía hasta el tope, 3.000. En el teléfono, a 360 × 800 y a 412 × 915, amplía hasta el tope.
- **No lo trajo T-120:** viene de la oficina de T-117. Por lectura, la 1.0.2 publicada lo tiene: en `master`, el plano y la columna están armados igual. Ahí no está medido.
- **A quién le toca: no es solo una laptop táctil.** La app arma la oficina desde 600 dp de ancho, sin mirar el alto, y en Android no fija la orientación. Así que, por lectura, le toca también a una tableta y a un teléfono acostado. Ni este archivo ni `DESIGN.md` dicen nada del teléfono acostado: en el rediseño no lo ha mirado nadie.
- **Lo que no está medido:** el pellizco que empieza sobre un contenedor; una bahía que quepa entera en el teléfono; el teléfono acostado, y nada de esto en una pantalla táctil de verdad. Lo que se puede medir en pruebas de widgets lo mide GLM en la aceptación.
- **Lo que sigue sirviendo:** el control del zoom de la barra y el pellizco del touchpad.
- **Las pruebas que fijan los dos defectos lo dicen en su nombre:** «DEFECTO CONOCIDO, sin corregir». Cuando se arregle, cambian.
- **El arreglo de fondo va en su propia entrega.** La nota de Timonel queda en su informe (E2c2.3): que el plano vea todos sus contactos aunque la columna los tape; que con dos dedos sobre el plano la columna se detenga, y que al perder el foco el plano los cancele todos. Se mide con una pantalla táctil de verdad.

**Lo que Yov comprobó contra la carpeta y la evidencia:**
- **el árbol:** contra `f828860` cambian 12 archivos y hay 3 nuevos, los 15 de su bloque. De `DESIGN.md` cambian 16.2 y 18.4; 17.7 y 14.9 están intactas. No cambian `pubspec.*`, `lib/main.dart`, los congelados ni los archivos de T-147, y no hay ningún `// ignore:`. Las sondas temporales ya no están en `test/`: sus fuentes y sus salidas quedaron en la evidencia;
- **los registros:** `analyze` y la suite de la carpeta (19:51 a 19:53), y los de la copia limpia (19:54 a 19:57). El último cambio de `lib/` es de las 19:36, y el de las herramientas, de las 19:43. El manifiesto de la copia limpia coincide con la carpeta en sus 14 rutas, por su huella;
- **las rojas,** cada una en su comprobación y ninguna de compilación: las 12 del arrastre, con la hoja o con el aviso; las 2 del Plano, con «Duplicate keys found»; la de la misma celda, con la aserción de T120-E2-01 al quitar el filtro, y 4 de la Lista, porque la clave cambió de texto. Las 16 del pellizco pasan también contra la punta, porque C no cambia código;
- **el código:** los tres archivos de `lib/` hacen lo que dice el informe, y nada más;
- **A, en el código de Flutter:** un evento pasa por los `Listener` del camino antes de llegar a los reconocedores. La marca de cancelado se queda puesta hasta el siguiente «up» sobre esa celda, y un arrastre que se suelta de verdad entrega su «up» antes de proponer: no le estorba;
- **B1, las demás claves:** con una operación de carga, cada celda va dentro de su `PlanDragCell`, con la clave de su celda, y la descarga pendiente solo sale ahí. La única clave por matrícula que quedaba entre hermanas era la que cambió;
- **B2:** la Lista arma la clave y la busca con la misma función. El lector da un identificador a cada contenedor, y los vacíos asignados llevan el suyo. En el repositorio nadie más busca el texto de la clave: el conductor la busca por su comienzo;
- **C, las sondas:** después del primer contacto, la columna pasa a arrastrar y a ignorar los punteros, y el camino de un toque sobre el plano baja de 88 entradas a 55, sin el `Listener` del plano. Coincide con el código de Flutter, que Yov leyó: una arena con un solo miembro se resuelve al cerrarse, y un desplazable que arrastra tapa su contenido;
- **el banco:** las cuatro corridas, dos en Windows y dos en la Web, terminan en «fin», sin errores de Flutter. En las cuatro, el buscador da dos resultados, el Plano queda en la bahía 2 y las dos celdas quedan resaltadas, a 1366 × 690 y a 360 × 800. En la Web, el `main.dart.js` que cargó la página es el de la carpeta que se sirve, distinto antes y después, y cada corrida fue con su perfil nuevo. El `lib/` del banco es el de la carpeta, en sus 212 archivos;
- **la pantalla:** las 16 capturas son cuatro imágenes distintas, una por plataforma y tamaño: antes y después, y con uno y otro resultado, son iguales byte a byte. Yov abrió las cuatro. En las de 1366, el nivel 82 de la bahía 02 trae sus nueve celdas en orden, con las de las filas 03 y 07 marcadas con el borde de resaltado. En las de 360, la rejilla está corrida a estribor, con las dos marcadas a la vista. No hay ninguna pantalla de error;
- **nombres y matrículas reales:** ninguno en las 15 rutas;
- **las horas,** por los archivos: de la primera roja, a las 17:50, al informe, a las 20:03.

**Lo que la revisión deja anotado, y no detiene la aceptación:**
- **en release, el banco enseña lo mismo antes y después del cambio de B1.** Lo que prueba la corrección es la prueba de widgets, que corre con las aserciones;
- **B2 no se miró en pantalla en esta corrección.** No estaba pedido. GLM corre en el banco el escenario de la matrícula repetida, con la clave nueva;
- **el informe pone el modo Orden entre los que no tienen operación de carga.** Con puerto de escala sí la tiene, y ahí sus celdas van dentro de `PlanDragCell`. La conclusión no cambia;
- **la sonda de claves de GLM vuelve a quedar vieja:** busca el texto entero de la clave, que ahora termina en el identificador;
- **`banco\` y `limpia\`, de `%TEMP%\t120-e2\`, comparten el SDK de Firebase por enlaces,** según el informe. Cada una mide unos 10 GB, y las dos juntas, poco más: borrar `limpia\` libera poco mientras `banco\` siga.

**Lo que decide Carlos: cuándo va el arreglo de fondo de O-120-8.** La recomendación de Yov:
- va en su propia entrega, con Timonel, después de que GLM acepte esta corrección, y en la misma sesión que los monitores y el pellizco de verdad;
- **no detiene la versión, salvo que le pegue al muelle.** Eso lo dicen dos cosas: lo que mida GLM con el teléfono acostado, y una prueba de un minuto de Carlos en un teléfono de verdad, con la app publicada o con la Web: acostarlo, abrir un plano al 100 % y separar dos dedos empezando en una celda vacía;
- **falta saber con qué pantalla táctil se mide.** Para el banco sirve una laptop o un monitor táctil con Windows: los agentes no instalan nada en el Honor. Yov se lo pregunta a Carlos.

**Lo que sigue:**
1. Carlos: dos bloques en `sprint-4`, la corrección de Timonel (15 rutas) y esta decisión; y uno en `baystream-qa-r4`, que pasa a la punta.
2. GLM 5.3 Flash, en Max, en un chat nuevo: la aceptación de la corrección 2. El prompt está en el documento del proyecto `BayStream_T120_e2c2_revision_22nov.md`. GLM pone al día su banco de `%TEMP%\t120-glm2\`. Mientras acepta, Timonel no toca la carpeta.
3. Con Timonel, cuando Carlos tenga el tiempo y diga cuándo: el arreglo de fondo de O-120-8, con los dos monitores y el pellizco de verdad.
4. La entrega 3 de T-147, si Carlos aprueba el corte de la 10.168, y la versión.

**Siguen pendientes de Carlos:** el corte de la próxima versión (10.168); los 30 minutos de los monitores; si Antigravity queda de respaldo (10.137), y desactivar las cuentas de demostración, que vencían el 14-nov (10.113).

**El disco de la laptop** sigue al 96 %, con 42 GB libres. `%TEMP%\t120-glm2\`, de 12 GB, se queda hasta que GLM acepte la corrección 2. De `%TEMP%\t120-e2\`, de unos 14 GB, se quedan `banco\` y `caso\`; lo demás, unos 3 GB según el informe, se borra cuando GLM acepte. Ya se puede borrar, desde el Explorador: lo de T-147, unos 16 GB, y lo de la entrega 1 de T-120, cerca de 5 GB.

### 10.174 · La 1.0.3, publicada y probada en los tres clientes; relevo de coordinación a Gemini + GLM y arranque de la aceptación de la corrección 2 de T-120 (29-nov a 1-dic)

**Carlos publicó la 1.0.3 el 29-nov** desde `C:\Proyectos\proyecto-baystream`, con `docs/piloto/PUBLICACION-1.0.3.md` (`528ea3b`, entrega 2 completa de T-147 aceptada por GLM en `8602770`):
- **Git:** `master` en `0a843d2` con la etiqueta `v1.0.3`, y mezclada de vuelta en `sprint-4` el 1-dic (`91a9f42`, sin conflictos). La carpeta `build\` de la 1.0.2 quedó apartada en `C:\Proyectos\baystream-publicaciones\build-1.0.2`, con su MSIX y su Web.
- **Android:** AAB `1.0.3` (`versionCode` 12), `54 214 064` bytes, SHA-256 `5A4DC7A4FB29E1C1422725AC93514BFDF0ABE226060A4F8AA48172726BAEC645`, subido a la prueba interna de Play y probado en Android sin complicaciones.
- **Windows:** Release `1.0.3.12 (1.0.3+12)` con Firebase C++ `13.13.1`.
  - MSIX `1.0.3.0`: `26 789 334` bytes, SHA-256 `F1F6941B1412F81671856973AED401751D3569D3230CB6ADAF2C2596F4D8BF98`, instalada encima de la `1.0.2.0` previo respaldo en `C:\Proyectos\respaldo-almacen-20261129-1234`.
  - Asistente `1.0.3.12`: `18 495 545` bytes, SHA-256 `CE3F2D512C0A874C2B98F97B469BEDF60CD9AE991A3DB909BD22B15A6AD5DCDF` (24 archivos, 5 excluidos, 0 avisos), copiado a `C:\Users\Public\BayStream-1.0.3`. Queda pendiente de confirmar su paso por «BayStream Prueba» antes de repartirse.
- **Web (Hosting):** `1.0.3` (`12`), publicada el 29-nov a las 12:37:11 con `--only hosting --project baystream-app`, cinco cabeceras de seguridad y un solo HSTS. Huellas en vivo cotejadas contra el registro: `version.json` `D47BAE48F47B17D7671AC3DF5BF291158B8B3AA8CD03910D8BFB58DB5BF2163D`, `main.dart.js` `8C0DC24AE15EA7888A2F0BF755CB178DC595E9952215116DA5BE41116E23D2B4`, `flutter_bootstrap.js` `C29FD47C4117F0E93182BF3CD51E9F2084A9510407E97DE92A27664A6C51619A`.
- **Prueba corta:** completada sin complicaciones en los tres clientes.
- **Reglas de Firestore:** sin cambios (siguen las de T-130).
- **Siguiente versión desde `sprint-4`:** pasará a **`1.0.4+13`** (`msix_version: 1.0.4.0`), ya que `1.0.3+12` salió desde `t147-piloto4`.

**Piloto 5 (22-nov, con la 1.0.2):** Carlos no lo concluyó porque al buscar vacíos la hoja seguía demorando en el teléfono (el ajuste del teclado de la parte 2b recién entró con la 1.0.3). Queda anotado como hallazgo leído en código a verificar o corregir después: cuando la oficina amplía el perfil del buque al agregar un plan de carga (por ejemplo un nivel nuevo, como el 90 en bahía 30), esa ampliación no viaja con el plan al muelle.

**Relevo de trabajo:** a partir de aquí, la coordinación, auditoría, decisiones y redacción de prompts se llevan con Gemini en el papel de Yov, y las tareas de implementación y aceptación se delegan a **GLM** (5.4 / 5.4 Flash en ZCode).

**Lo que sigue:**
1. GLM 5.4 Flash (esfuerzo alto) en `C:\Proyectos\baystream-qa-r4` acepta la corrección 2 de la entrega 2 de T-120 (`52ec877`, 10.173).
2. Con esa aceptación en verde, Carlos decide el corte de la `1.0.4+13`: si entra solo T-120 (más los dos monitores y el pellizco real si hay ventana) o también una entrega 3 corta de T-147 (O-147-12, O-147-13 y la ampliación de perfil del piloto 5).

### 10.175 · T-120, corrección 2 de la entrega 2: aceptada por GLM (PASA); piso 2586, dos observaciones P3 nuevas y alcance de O-120-8 medido (1-dic)

**GLM (identificado como `GLM-5.4` en ZCode) aceptó la corrección 2 el 23-nov** sobre `58c677f` (`52ec877`), con dictamen **PASA** (`docs/t120/entrega2/aceptacion-glm-c2.md`, evidencia en `build/t120/glm-e2c2/` de `baystream-qa-r4`). El informe había quedado sin commitear en `baystream-qa-r4` y se integró hoy a `sprint-4` tras verificar sus registros clave:
- **Validaciones:** `flutter analyze --no-pub` en cero en copia limpia; suite **2586 de 2586** en una sola corrida sin omitidas; **19 de 48** pruebas rojas contra `f828860`; `pubspec.yaml` y `pubspec.lock` intactos.
- **A · O-120-7, cerrada:** los 16 escenarios de la sonda original (dedo y mouse; cancelación por sistema y por foco) salen limpios sin hoja, sin aviso y con 0 registros; soltar de verdad sigue intacto (6 de 6) y las 120 pruebas vecinas en verde. En 10 casos adicionales para romper la marca de cancelado, no se rompió.
- **B1 y B2, cerradas:** 16 casos del Plano sin `Duplicate keys found` en Contenido, Orden, Carga y Descarga (3 celdas, 2 niveles, 2 bahías y seguidos); en la Lista, 2 y 3 tarjetas idénticas contadas por elemento sin errores al filtrar y soltar. En Windows y en la Web (`main.dart.js` `155e65b7…`, idéntico al de Timonel), `buscador` y `capturas` terminan en «fin» sin errores.
- **C · Causa y alcance de O-120-8:** confirmada (`DragScrollActivity` en la columna sobre celda vacía). Medido en pruebas de widgets: en el teléfono vertical (`360×800`, también con bahía chica de un contenedor) amplía a `3.000`; en **teléfono acostado (`915×412`) y tableta (`1280×800`)**, donde se arma el layout de oficina (ancho ≥ 600 dp), el pellizco que empieza en celda vacía deja la escala en `1.000`. Empezando sobre un contenedor amplía a `3.000` en todos los tamaños.
- **Dos observaciones P3 nuevas (de antes de esta corrección):**
  - **T120-E2-04:** en teléfono acostado (`800×360`, Android), el layout de oficina se arma sin errores pero al montar muestra 0 celdas (la silueta y la barra ocupan los 232 dp de alto).
  - **T120-E2-05:** con un arrastre en curso, un segundo contacto que baja y sube sobre la celda de origen abre su detalle y corta el arrastre (0 registros).
- **Notas de la sesión:** GLM reportó que su consola corrió como `GLM-5.4`, ejecutó `flutter --version` antes del primer `SEMÁFORO:` y avanzó por ventanas al no recibir respuesta inicial del semáforo (sin conflicto, con los demás agentes detenidos). **D** (dos monitores y pellizco real `mano`) sigue pendiente de Carlos.

**Con esto queda aceptada la entrega 2 de T-120 (con sus dos correcciones).** El piso de `sprint-4` sube a **2586**.

**Lo que sigue:** Carlos decide el alcance de la **`1.0.4+13`** antes de enviar el siguiente encargo de programación a GLM 5.4 (entrega 3 corta de T-147 con el hallazgo del piloto 5, arreglo de fondo de O-120-8, o publicar T-120 tal cual).

### 10.176 · T-147, entrega 3 + hallazgo del piloto 5: propuesta revisada y aprobada (D1–D4); arranca la fase 2 con GLM 5.4 (1-dic)

**GLM 5.4 entregó la fase 1** (`docs/T147-ENTREGA3-RESULTADOS.md`, sobre `967b5d3`, sin tocar código ni reglas). Se comprobó el árbol (`git diff --stat --ignore-cr-at-eol` sin cambios en `lib/`, `test/` ni `tool/`) y el diagnóstico contra el código y `docs/T130-firestore.rules.propuesta` (`validPlanAddition()` solo permite modificar `sources`).

**Carlos aprueba D1 a D4 con cuatro precisiones:**
- **D1 · Piloto 5 (Opción A):** `VesselGeometry.expandToCover` en `domain/` para ampliar la rejilla efectiva al proyectar un plan de carga adjunto (`bay_plan_view.dart`) y al abrir la fuente publicada (`openOperationSource` en `cloud_page.dart`), sin tocar reglas de Firestore y compatible con `1.0.3`. **Guardia:** conservar `stackWeightLimitKg`, tomas refrigeradas, tapas de escotilla y anclas declaradas, sin sobrescribir `declaredByUser` ni desactivar la detección de «El perfil guardado no cubre esta carga» en el previo normal de oficina.
- **D2 · O-147-13 y O-143-1:** helper único `isOperationClosed(operation, syncStatus)` en `operation_text.dart` para bloquear registros y «Deshacer» en los seis puntos (`discharge_controls`, `loading_controls`, `hatch_operation_controls`, `office_plan_controls`, `change_requests_page`, `plan_drag_confirmation`) mostrando aviso de solo consulta, dejando intactos detalle, avance, estadísticas, búsqueda y BAPLIE de salida. **Guardia:** blindar también el callback de «Deshacer» en avisos visibles, preservar intacto el flujo offline de T-143 (registro antes de conocer el cierre → rechazo en nube) y declarar cualquier ajuste de pruebas existentes sin aflojar el caso offline.
- **D3 · O-147-12:** sustituir el `SnackBar` de 4 s por un `AlertDialog` diferenciado por rol (oficina vs muelle) con botón directo «Ir a Nube y cuenta», más duración automática de `10 s` en `avisoDelViaje` para textos largos (`> 120` caracteres) sin `duracion` explícita. **Guardia:** identificar el rechazo por campo/código estructurado en `ValidationFailure` (conservando `OperationSources.closedMessage` para tests unitarios de T-147 2b) y confirmar que no se rompen la guarda de `SnackBar(` ni las pruebas de temporizadores de `t114_candidata_*`.
- **D4 · Detalles de la 10.165 y alcance:** entran `tool/t147_web.py` (`programa_cargado` solo lee la primera respuesta) y la actualización del comentario en `test/t147e2b_otra_operacion_test.dart`. `O-147-11` queda fuera de alcance. **`pubspec.yaml` y `pubspec.lock` no cambian en esta entrega** (la subida a `1.0.4+13` se hace en el paso de candidata).

**Lo que sigue:** GLM 5.4 (esfuerzo alto) implementa la fase 2 en `C:\Proyectos\baystream-rediseno` sobre el commit de esta decisión (piso 2586). Después: revisión de Yov y aceptación independiente en `C:\Proyectos\baystream-qa-r4`.

### 10.177 · T-147, entrega 3 + hallazgo del piloto 5: entregada y revisada (1323cdc); pasa a aceptación independiente de GLM (1-dic)

**GLM 5.4 entregó la fase 2** (`1323cdc`, sobre 14334fb, docs/T147-ENTREGA3-RESULTADOS.md) con 20 rutas exactas (19 modificadas y 	est/t147e3_piloto5_y_cierre_test.dart nueva). Se revisó el árbol, el diff completo de las piezas críticas y el cumplimiento de las cuatro guardias de la 10.176:
- **D1 · Piloto 5:** VesselGeometry.expandToCover conserva stackWeightLimitKg y anclas declaradas; BayPlanView amplía solo la proyección en vista (loading != null) y cloud_page.dart amplía en openOperationSource antes de confirmGeometry, sin tocar reglas de Firestore ni alterar el previo normal de oficina.
- **D2 · O-147-13 y O-143-1:** isOperationClosed(operation, syncStatus) en operation_text.dart, bloqueo en los seis controles y guarda en ppendMovement (que protege también «Deshacer» en avisos visibles). Flujo offline de T-143 preservado; ninguna prueba existente modificada.
- **D3 · O-147-12:** código estructurado OperationSources.closedOperationCode en ValidationFailure, mostrarDialogoOperacionCerrada diferenciado por rol con acceso directo a «Nube y cuenta», y duración automática de 10 s en visoDelViaje para textos mayores a 120 caracteres. Cero SnackBar( fuera de visoDelViaje.
- **D4 · Detalles de 10.165 y DESIGN.md:** 	ool/t147_web.py solo inspecciona espuestas[0], comentario de 	est/t147e2b_otra_operacion_test.dart actualizado y subsección 17.8 agregada en DESIGN.md. pubspec.yaml y pubspec.lock intactos; cero // ignore:.
- **Cifras declaradas por la entrega:** 15 pruebas nuevas (+2601: All tests passed!, lutter analyze --no-pub en cero en carpeta y copia limpia; 2 rojas contra 14334fb de las que compilan sin símbolos nuevos; 8 capturas PNG en uild/t147/e3/capturas/). Nota de auditoría: uild/t147/e3/ no conservó los .txt de suite/analyze/rojas, así que la aceptación independiente los genera y archiva en uild/t147/glm-e3/.

**Lo que sigue:** aceptación independiente con **GLM 5.4 Flash (esfuerzo alto)** en C:\Proyectos\baystream-qa-r4, poniendo foco adicional en: (a) centerRowOnDeck/centerRowInHold nulos vs falsos en expandToCover y la vista de bahía 30 nivel 90 en Carga, Orden y Contenido; (b) bloqueo de los 6 puntos + «Deshacer» + flujo offline de T-143; y (c) compatibilidad de 	ool/t147_conductor.dart y pruebas de T-147 2b con el nuevo AlertDialog. El piso de sprint-4 sigue en 2586 hasta cerrar la aceptación.

### 10.178 · T-147, entrega 3 + hallazgo del piloto 5: aceptada por GLM (PASA, 4 observaciones P3); piso 2601 (2-dic)

**GLM (`GLM-5.4` en ZCode) aceptó la entrega 3** (`1323cdc`, sobre `14334fb`, punta `acc7be6`) entre las 23:33 del 1-dic y las 00:18 del 2-dic, con dictamen **PASA** (`docs/t147/entrega3/aceptacion-glm.md`, evidencia en `build/t147/glm-e3/` de `baystream-qa-r4`):
- **Alcance y validaciones en copia limpia:** 20 rutas exactas, 6 archivos restringidos/congelados con SHA-256 idéntico, cero `// ignore:` nuevos; `flutter analyze --no-pub` en cero (`No issues found!`) y suite **2601 de 2601** en una sola corrida, sin omitidas ni fallidas.
- **Rojas contra `14334fb`:** 3 de 5 pruebas verbatim compilables fallan por comportamiento, y 9 de 9 en sonda independiente (las mismas 9 en verde en HEAD). Vecinas de D3 (`t114_candidata_correccion2/3` y `t147e2b`): 46 de 46 intactas.
- **D1 · Piloto 5:** `expandToCover` cubre fila `00` con `centerRow == null` (sin promover a declarado) y con `false` (activando solo la zona observada). Nivel `90` en bahía `30` visible sin aviso en **Carga** y en **Orden** (en Contenido no se proyecta, esperado porque muestra el viaje abierto). `openOperationSource` conserva `stackWeightLimitKg`, `reeferSlots` y `hatchCovers`, y el previo normal de oficina sigue detectando `fueraDelPerfil`.
- **D2 · O-147-13 y O-143-1:** los 6 puntos bloquean con `SyncStatus.closed`, dejando intactos detalle, avance, estadísticas, búsqueda, BAPLIE de salida y el flujo offline de T-143.
- **D3 · O-147-12:** textos diferenciados por rol, «Ir a Nube y cuenta» navega a `CloudPage`, regla de `10 s` en textos `> 120` caracteres verificada; `tool/t147_conductor.dart` no esperaba `SnackBar` donde ahora sale el `AlertDialog`.
- **D4 · 10.165:** `programa_cargado` en Python pasa 5 de 5 (falso positivo de `14334fb` reproducido; en HEAD devuelve `None`/`False`). 8 capturas PNG con fuentes reales revisadas sin recortes ni desbordes.
- **Cuatro observaciones P3 (ninguna escribe datos en el flujo normal ni bloquea publicación):**
  - **T147-E3-01:** «Deshacer» en un `SnackBar` visible escribe la anulación si `SyncStatus.closed` llega antes de que el cierre se persista en la bitácora (caso de fallo de disco de T-143 c2).
  - **T147-E3-02:** `lastErrorWasClosedOperation` queda pegajoso tras un retorno temprano de `confirmGeometry`.
  - **T147-E3-03:** con buques homónimos (`resolveIdentity`), el rechazo por escala cerrada sale como `SnackBar` de `10 s` en vez del `AlertDialog`.
  - **T147-E3-04:** «Deshacer conflicto» en tapas no se deshabilita visualmente (aunque al tocarlo no escribe).
- **Alcance no probado en esta aceptación:** emulador/Firebase, bancos reales de Windows/Web/Android, MSIX y corpus real (solo datos sintéticos `TSTU…`).

**Con esto quedan aceptados tanto T-120 completo como T-147 entrega 3.** El piso de `sprint-4` sube a **2601**.

**Lo que sigue:** Carlos decide si los 4 P3 entran en una corrección corta antes de la candidata **`1.0.4+13`**, o pasan al backlog para sacar la **`1.0.4+13`** de inmediato (con T-120 + T-147 entrega 3).

### 10.179 · T-148, candidata `1.0.4+13` y lista de publicación: revisada y lista para publicar desde `sprint-4` (2-dic)

**Carlos eligió ir directo a la candidata `1.0.4+13`** (dejando en backlog las 4 observaciones P3 de `10.178`: T147-E3-01 a T147-E3-04). **GLM 5.4 Flash entregó T-148** (`f6ccefb`, sobre `f3135bf`, `docs/T148-RESULTADOS.md`) tocando exactamente 3 rutas:
- `pubspec.yaml`: solo `version: 1.0.4+13` y `msix_version: 1.0.4.0` (`pubspec.lock` intacto, SHA-256 `B035F52C…962BCBD`).
- `docs/piloto/PUBLICACION-1.0.4.md`: lista completa de publicación desde `origin/sprint-4` (último código aceptado `1323cdc`) hacia `master` (`0a843d2`, `v1.0.3`), con las huellas verificadas de la `1.0.3`, la vuelta atrás en `build-1.0.3`, la prueba corta actualizada para T-120 + T-147 entrega 3 y sus bloques PowerShell validados por el parser real de PowerShell sin errores de sintaxis.
- **Validaciones auditadas (`build/t148/`):** `test/t93_msix_config_test.dart` en verde (`+6`), `flutter analyze --no-pub` en cero (`No issues found!`), suite completa **`+2601: All tests passed!`** sin omitidas ni fallidas, y cero choques con los `.docx`/`.pdf` de `proyecto-baystream`.
- **Qué lleva la `1.0.4+13`:** todo **T-120** (filtros por naviera, destino y carga especial con cuentas cruzadas, salto desde Estadísticas, buscador RF-018 `reefer`/`imo`/`oog`, Lista perezosa de 512 a 152 MB, pellizco al perder el foco, segmentos de Windows y claves por contenedor) **+** **T-147 Entrega 3 + Piloto 5** (ampliación efectiva de perfil en proyección y apertura en muelle sin bucle, bloqueo solo consulta en operaciones cerradas, diálogo legible diferenciado por rol, regla de `10 s` en avisos largos y los dos detalles de `10.165`). Reglas de Firestore sin cambios (T-130).

**Lo que sigue:** Carlos publica la **`1.0.4`** en las tres plataformas desde `C:\Proyectos\proyecto-baystream` siguiendo `docs/piloto/PUBLICACION-1.0.4.md` (bloques `0.6` a `5.2`), corre la prueba corta y el asistente, y pasa `build\t148\publicacion-1.0.4\registro.txt` para el cotejo en vivo y la decisión `10.180`.

### 10.180 · La 1.0.4, publicada en los tres clientes con cotejo en vivo 3/3 (2-dic, 18:08)

**Carlos publicó la 1.0.4 (`1.0.4+13`)** desde `C:\Proyectos\proyecto-baystream`, con `docs/piloto/PUBLICACION-1.0.4.md` (T-120 completo + T-147 Entrega 3 + hallazgo del Piloto 5, último código aceptado `1323cdc`):
- **Git:** `master` en `4090b81` con la etiqueta `v1.0.4`, y mezclada de vuelta en `sprint-4` (`a45d267`, sin conflictos). La carpeta `build\` de la `1.0.3` quedó apartada en `C:\Proyectos\baystream-publicaciones\build-1.0.3`, con su MSIX (`F1F6941B…`) y su Web para vuelta atrás.
- **Android:** AAB `1.0.4` (`versionCode` 13), `54 338 128` bytes, SHA-256 `E2B5B898D0F5839E989F2FC38FF7D3F93612AC521B951EB6A0A3EC814923A638`, publicado en Prueba interna de Play Console a las 18:05 («Disponible para testers internos»).
- **Windows:** Release `1.0.4.13 (1.0.4+13)` con Firebase C++ `13.13.1`.
  - MSIX `1.0.4.0`: `26 831 595` bytes, SHA-256 `53F971758E536C4F409E434D81AF3D3A1A0465702FCF8FA5080F47C851EB0632`, firma `Valid` (`CN=BayStream`), instalada encima de la `1.0.3.0` previo respaldo en `C:\Proyectos\respaldo-almacen-20261202-1807` (2 carpetas).
  - Asistente `1.0.4.13`: `18 521 812` bytes, SHA-256 `08F13C0076536856ED6142BAF92A740DD4AD06E4DCF5FFB374DD57A12F5C336F` (24 archivos, 5 excluidos, 0 avisos), copiado a `C:\Users\Public\BayStream-1.0.4`. Pendiente de confirmar su paso por «BayStream Prueba» antes de repartirse.
- **Web (Hosting):** `1.0.4` (`13`), publicada a las 18:08:41 con `--only hosting --project baystream-app`, `t92_verify` aprobado (57 archivos) y 5 cabeceras + 1 HSTS en `/` y `/privacidad.html`. Cotejo en vivo 3 de 3 exacto: `version.json` `C8256C8AB6946B87EBB38494DA6065D65F24B9CD4383C3B94D9FB7E8E25C4310`, `main.dart.js` `DFB036E1396E61A41A2E4A7C4DAFDFA785DF29BE4221A323DC1919ABD01E4DB8`, `flutter_bootstrap.js` `73B402CA199D0BDEEF3F61E95ACFCB3C8876AB5EEC9C5DFE591B99971EC33E72`.
- **Reglas de Firestore:** sin cambios (siguen las de T-130).
- **Siguiente versión desde `sprint-4`:** pasará a **`1.0.5+14`** (`msix_version: 1.0.5.0`) cuando se abra la siguiente candidata.

**Lo que sigue:** verificación rápida en equipos (Windows `1.0.4.0`, iPhone Safari `version.json`, Honor desde Play y asistente en «BayStream Prueba») y decisión de Carlos sobre la próxima tarea para GLM.

### 10.181 · Bloque 2 (T-115 y T-149 / RF-035): propuesta unificada revisada y aprobada (D1–D7); arranca la entrega 1 con GLM 5.4 (2-dic)

**GLM 5.4 entregó la fase 1** (`bd90f16`, sobre `e505528`, `docs/T115-T149-RESULTADOS.md`, sin tocar código, pruebas ni reglas). Se comprobó el árbol limpio y el hallazgo clave de compatibilidad en `firebase_session_repository.dart:136–138`: un valor `role: 'admin'` bloquearía la cuenta en clientes `1.0.4` ya publicados.

**Carlos aprueba D1 a D7 (todas en Opción A) con cinco guardias:**
- **D1 y D2 · Modelo y permisos del administrador:** `role: 'office'` + `admin: true` en `authorized/{uid}` (presentado en UI como 3 roles: *Muelle*, *Oficina*, *Administrador*). El administrador opera también como Oficina y gestiona cuentas; `operations/**` y las 5 baterías de reglas existentes (`181/181`) quedan intactas, con compatibilidad total y rollback seguro hacia `1.0.4`.
- **D3 y D4 · Distintivo y pantalla:** mantiene el distintivo Oro «Oficina» en cabecera (sin tocar `BayStreamIconos.ttf` v3 ni `t131_*`), dice «Oficina · Administrador» en «Nube y cuenta», y abre la subpágina dedicada `AccountAdminPage` desde «Administrar cuentas».
- **D5 · T-115 (colores de puerto):** documento `config/port_colors` (ranuras `15..23`, lectura para autorizados, escritura solo desde oficina, caché en Hive `_settings` y caché de tema por `(muelle, firmaCanonica)` en `app.dart`), validando `^[A-Z]{2}[A-Z0-9]{3}$` con ISO 3166-1 en cliente, sin `XX…`, sin los 15 puertos fijos ni duplicados.
- **D6 · Revocación en vivo:** al pasar `authorized` de `true` a `false` en una sesión abierta, cancela listeners de sincronización, T-115 y administración, y muestra una sola vez el aviso vía `avisoDelViaje` (nunca al arrancar ya desautorizado y sin `SnackBar(` manual).
- **D7 · Dos entregas en fase 2:**
  1. **Entrega 1:** reglas unificadas (`docs/T149-firestore.rules.propuesta`) probadas en emulador local (`181` casos existentes + `~40` nuevos) + **T-115** completo.
  2. **Entrega 2:** **T-149 / RF-035** (`Operator.isAdmin`, `AccountAdminPage`, revocación en vivo).
- **Guardias de implementación:** (a) prueba automatizada de paridad exacta de los 15 puertos fijos entre `PortColorAssignments`, `tablaFijaDePuertos` y `docs/T149-firestore.rules.propuesta`; (b) respaldo síncrono seguro a `PortColorAssignments.empty` en `BayStreamApp` sin romper `t114_tema_cache_test.dart`; (c) `runTransaction` contemplando `!snap.exists` en la primera escritura de `config/port_colors` y verificando `snap.exists` en `updateAccount` de T-149; (d) cero `SnackBar(` fuera de `avisoDelViaje`; (e) las reglas unificadas no se publican en Firebase Console hasta aceptar ambas entregas antes de la `1.0.5+14`, y `pubspec.*` no cambia hasta el paso de candidata.

**Lo que sigue:** GLM 5.4 (esfuerzo alto) implementa la **Entrega 1 (reglas unificadas + emulador + T-115)** en `C:\Proyectos\baystream-rediseno` (piso `2601`). Después: auditoría y aceptación independiente en `C:\Proyectos\baystream-qa-r4`, y luego Entrega 2 (T-149 / RF-035).

### 10.182 · Bloque 2, entrega 1 (reglas unificadas T-149 + T-115 colores de puerto): entregada y revisada (`723a4de`); pasa a aceptación independiente de GLM (2-dic)

**GLM 5.4 entregó la entrega 1 de fase 2** (`723a4de`, sobre `8c483d2`, `docs/T115-T149-RESULTADOS.md`) con 20 rutas exactas (9 nuevas y 11 modificadas). Se revisó el alcance, la huella y el diff completo de las reglas, `app.dart`, `un_locode.dart` y los registros en `build/t115/e1/`:
- **Reglas unificadas (`docs/T149-firestore.rules.propuesta`):** SHA-256 normalizado (LF) `4BBCBD282F43D4AA92F6156CE019CC17967E3C5E75A7CC471B7933EB93FD44A3` (`29 406` bytes). Cero cambios en `operations/**` ni en el catch-all respecto a T-130; agrega `isAdmin()`, `authorized/{uid}` (6 campos estrictos, sin PII, sin `delete`, invariante anti-bloqueo) y `config/port_colors` (ranuras `'15'..'23'`, sin `XX…`, sin los 15 puertos fijos y unicidad por `toSet().size()`).
- **Baterías de emulador (`tool/t149_baterias.ps1`, `demo-t149`, puerto `8284`):** 6 de 6 en verde (`234/234`: T-80 `69/69`, T-113 `25/25`, T-127 `31/31`, T-130 `38/38`, T-141 `18/18` y T-149 `53/53`, con `emulador-error.log` en 0 bytes), más prueba roja de `t149_reglas.mjs` contra `T-130` (`39/53`: fallan exactamente los 14 positivos nuevos).
- **T-115 completo:** `validarPuertoAsignable` en `un_locode.dart`, `PortColorAssignments`, caché local en Hive `_settings`, `FirestorePortColorsRepository` con `runTransaction` (`!snap.exists`, concurrencia, soporte offline y cancelación al desautorizar), caché de tema por `(muelle, firmaCanonica)` en `app.dart` con respaldo síncrono seguro, `PortColorsSection` en `ParametersPage` y actualización de `DESIGN.md` 5.3.
- **Validaciones declaradas y comprobadas en `build/t115/e1/`:** cero `// ignore:`, `pubspec.yaml`/`pubspec.lock`/`docs/T130-firestore.rules.propuesta` intactos; `flutter analyze --no-pub` en cero y suite **`+2617: All tests passed!`** (`2601 + 16`) tanto en la carpeta como en copia limpia en `%TEMP%`, con `t114_tema_cache_test.dart` y `t114_candidata_correccion2/3` intactas y 8 capturas PNG revisadas.

**Lo que sigue:** aceptación independiente con **GLM 5.4 Flash (esfuerzo alto)** en `C:\Proyectos\baystream-qa-r4` (re-ejecución limpia de las 6 baterías del emulador, copia limpia `analyze` + `2617/2617`, sondas sobre `FirestorePortColorsRepository`, propagación viva al tema en Plano/Leyenda/Lista/Estadísticas y verificación visual). El piso de `sprint-4` sigue en `2601` hasta cerrar la aceptación; las reglas unificadas siguen sin publicarse en Firebase Console hasta completar también la Entrega 2 (T-149 / RF-035).

### 10.183 · Bloque 2, entrega 1 (reglas unificadas T-149 + T-115 colores de puerto): aceptada por GLM (PASA, 3 observaciones P3); piso 2617 y arranca la entrega 2 (2-dic)

**GLM (`GLM-5.3-Flash` en ZCode) aceptó la entrega 1** (`723a4de`, sobre `8c483d2`, punta `31fd334`) el 2-dic entre las 20:28 y las 21:11 (-0600), con dictamen **PASA** (`docs/t115/entrega1/aceptacion-glm.md`, evidencia en `build/t115/glm-e1/` de `baystream-qa-r4`):
- **Alcance y reglas:** 20 rutas exactas (9 nuevas, 11 modificadas); protegidos y congelados H5 con SHA-256 intactos; `docs/T149-firestore.rules.propuesta` con huella LF `4BBCBD282F43D4AA92F6156CE019CC17967E3C5E75A7CC471B7933EB93FD44A3` y 0 líneas cambiadas en `operations/**` ni en el catch-all; cero `// ignore:` nuevos y cero `SnackBar(` manuales (`port_colors_section.dart:95` pasa por `avisoDelViaje`).
- **Emulador local (`demo-t149`, puerto `8286`):** **234 de 234** en las 6 baterías oficiales (`t80` 69, `t113` 25, `t127` 31, `t130` 38, `t141` 18, `t149` 53; `emulador-error.log` en 0 bytes), rojo confirmado contra `T-130` (`39/53`: los 14 positivos nuevos en 403), y **54 de 54** en sonda independiente de bordes de seguridad sin huecos (`dock+admin`, `updateMask` parcial, batch de auto-degradación, los 15 puertos fijos, duplicados no adyacentes, `XXOPT`, `*****` y subcolecciones).
- **Copia limpia de HEAD y sondas:** `flutter analyze --no-pub` en cero (`No issues found!`), suite completa **`+2617: All tests passed!`** en una sola corrida sin omitidas ni fallidas, pruebas intactas de T-114 (`+32`), rojo contra `8c483d2` confirmado (`MXVER` caía en FNV-1a ranura 21), sonda profunda independiente **21 de 21** (repositorio con Hive real, propagación viva claro/oscuro con `identical` y 0 `AnimatedTheme`, paridad de 15 puertos y 12 combinaciones `meetsGuideline`) y **7 de 7** capturas PNG con IBM Plex real sin recortes ni desbordes (incluido `360×800` a `2.0`).
- **Tres observaciones P3 menores (no bloqueantes):** normalización defensiva de llaves directas en `app.dart:85,106`, comportamiento preexistente de `DropdownButtonFormField` bajo fuente Ahem sin IBM Plex, y conteo en comentarios de `tool/t149_reglas.mjs:212,265`.
- **Nota de despliegue:** `docs/T149-firestore.rules.propuesta` sigue sin publicarse en Firebase Console hasta aceptar también la entrega 2 antes de la candidata `1.0.5+14`.

**El piso de `sprint-4` sube a 2617.**

**Lo que sigue:** GLM 5.4 (esfuerzo alto) implementa la **Entrega 2 de Fase 2 (T-149 / RF-035 · Rol de administrador y gestión de cuentas)** en `C:\Proyectos\baystream-rediseno`, bajo las decisiones D1–D7 y guardias de `10.181`.

### 10.184 · Bloque 2, entrega 2 (T-149 / RF-035 · rol de administrador y gestión de cuentas): entregada y revisada (`8256c6e`); pasa a aceptación independiente de GLM (4-dic)

**GLM 5.4 entregó la entrega 2 de fase 2** (`8256c6e`, sobre `1c5d925`, `docs/T115-T149-RESULTADOS.md`) con 16 rutas exactas (7 nuevas y 9 modificadas). Se revisó el alcance, el diff de sesión/UI, `aviso_de_la_desactivacion.dart`, `firestore_account_admin_repository.dart`, los hallazgos del apartado 4 y los registros en `build/t149/e2/`:
- **D1 y D2 (`Operator.isAdmin`):** `role: 'office'` + `admin: true` en `authorized/{uid}`, aserciones y degradación automática en `copyWith`, compatibilidad hacia atrás con cachés de `1.0.4` (`isAdmin == false`), sin alterar `OperatorRole` ni `MovementAuthor`.
- **Dominio y datos (guardia c de `10.181`):** `AuthorizedAccount`, `AccountAdminRepository` y `FirestoreAccountAdminRepository` con transacciones de `45 s` (`!snap.exists` al autorizar, `snap.exists` al actualizar), escribiendo los 6 campos exactos de `docs/T149-firestore.rules.propuesta` (normalizando cuentas legacy de 3 campos, sin PII), bloqueo de auto-desactivación/auto-degradación en cliente y escucha por mirón con cancelación inmediata al perder `authorized` o `isAdmin`.
- **D3, D4 y D6 (`CloudPage`, `AccountAdminPage`, `AvisoDeLaDesactivacion` y `DESIGN.md` 13.14):** etiqueta «Oficina · Administrador» y botón «Administrar cuentas» (`48 dp`, sin tocar T-131 ni `BayStreamIconos.ttf`); pantalla completa con filtros, conteo, protecciones en «Tu cuenta», confirmación reforzada con ≤ 2 admins y nota de Spark; aviso único en caliente al desactivarse la cuenta vía `avisoDelViaje` (`10 s`, cero `SnackBar(` manuales).
- **Validaciones declaradas y comprobadas en `build/t149/e2/`:** `pubspec.*`, reglas (`T-130` y `T-149`) y pruebas protegidas intactas; cero `// ignore:` nuevos; `flutter analyze --no-pub` en cero y suite **`+2665: All tests passed!`** (`2617 + 48`, 0 omitidas, 0 fallidas) en carpeta y en copia limpia; accesibilidad (`meetsGuideline`, 4 pautas × 12 combinaciones) y 19 capturas PNG revisadas. Dos defectos internos (carrera en `watchAccounts` y «Reintentar» inalcanzable) y 7 íconos de contorno contra `DESIGN.md` 13.11 fueron corregidos antes de entregar.
- **No ejecutado en la entrega (queda a cargo de la aceptación):** prueba de punta a punta de dos equipos contra el emulador local de Firestore con `docs/T149-firestore.rules.propuesta`.

**Lo que sigue:** aceptación independiente con **GLM 5.4 Flash (esfuerzo alto)** en `C:\Proyectos\baystream-qa-r4`, incluyendo copia limpia (`analyze` + `2665/2665`), sondas de bordes del repositorio/UI/D6 y la prueba contra el emulador local (`demo-t149` con `docs/T149-firestore.rules.propuesta`) verificando paridad de escritura de `documentFor` y el escenario de dos equipos (A desactiva a B en vivo). El piso de `sprint-4` sigue en `2617` hasta cerrar la aceptación; las reglas unificadas siguen sin publicarse en producción hasta después de aceptar esta entrega.

### 10.185 · Bloque 2, entrega 2 (T-149 / RF-035 · rol de administrador y gestión de cuentas): aceptada por GLM (PASA, 3 observaciones P3); piso 2665 y Bloque 2 completo (4-dic)

**GLM (`GLM-5.3-Flash` en ZCode) aceptó la entrega 2** (`8256c6e`, sobre `1c5d925`, punta `7675a0a`) el 4-dic entre las 15:24 y las 15:56 (-0600), con dictamen **PASA** (`docs/t149/entrega2/aceptacion-glm.md`, evidencia en `build/t149/glm-e2/` de `baystream-qa-r4`):
- **Alcance y guardias:** 16 rutas exactas (7 nuevas, 9 modificadas); `pubspec.*`, `lib/main.dart`, congelados H5, `firestore.rules`, propuestas `T-130`/`T-149` y las 9 pruebas protegidas (`+174` corridas juntas) con SHA-256 intactos; cero `// ignore:` nuevos y los 4 `showSnackBar(` nuevos pasan por `avisoDelViaje`.
- **Copia limpia de HEAD:** `flutter analyze --no-pub` en cero (`No issues found!`) y suite completa **`+2665: All tests passed!`** (`2617 + 48`, 0 omitidas, 0 fallidas) en una sola corrida.
- **Emulador local (`demo-t149`, puerto `8287`, `docs/T149-firestore.rules.propuesta`) — prueba de dos equipos:** **31 de 31** con `emulador-error.log` en 0 bytes: paridad exacta campo a campo de los 6 campos de `documentFor` (crear, actualizar y normalizar cuenta legacy de 3 campos); A admin autoriza a B oficina y C segundo admin; al desactivar a B, su primera lectura ve `active: false` (`23 ms`) con HTTP 403 en `config/port_colors`, su operación y movimientos (conservando lectura de su propio documento); reactivación restaura todo; anti-bloqueo en 3 ejes y sin escalada. *(Nota de instrumento: el emulador REST no soporta `:listen`; la reacción en vivo del cliente queda cubierta en las pruebas Dart sobre el fake T-129.)*
- **Rojas y sondas independientes:** rojo contra `1c5d925` confirmado (`toJson` sin `isAdmin` y `CloudPage` sin `admin-accounts-button`, verde en HEAD); sonda profunda independiente **+23** (carrera de `watchAccounts`, error y reintento, cancelación en vivo, `!snap.exists`/`snap.exists`, normalización legacy, guardias propias, `dispose()`, `fromJson` de `1.0.4`, `dock+admin` sin privilegio, UI completa y aviso D6 una sola vez); 18 capturas PNG con fuentes reales del producto sin recortes ni desbordes (incluida letra `2.0`).
- **Supuestos y 3 observaciones P3 (sin P1 ni P2):** los 5 supuestos del apartado 4 fueron revisados sin hallazgos P1/P2; quedan 3 observaciones P3 (aviso D6 + pantalla bloqueada simultáneos al perder autorización dentro de `AccountAdminPage`, límite ya declarado del propio UID e higiene de `SEMÁFORO:` en la entrega).

**Con esto queda cerrado y aceptado el Bloque 2 completo (reglas unificadas T-149 + T-115 colores de puerto + T-149 / RF-035 administración de cuentas).** El piso de `sprint-4` sube a **2665**.

**Lo que sigue:** Carlos decide si pasamos directo a publicar `docs/T149-firestore.rules.propuesta` en Firebase Console (con bootstrap único de `admin: true` en su UID) y abrir la candidata **`1.0.5+14`**, o si sumamos otra tarea a `sprint-4` antes de publicar.

### 10.186 · T-150 (B1 · deuda técnica de herramientas y cierre de observaciones P3): entregada y revisada (`a0c7baf`); pasa a aceptación independiente de GLM (4-dic)

**Carlos eligió B1 (T-150)** antes de abrir la candidata `1.0.5+14`. **GLM 5.4 entregó T-150** (`a0c7baf`, sobre `c0b0ad2`, `docs/T150-RESULTADOS.md`) con 16 rutas exactas (13 modificadas y 3 nuevas). Se revisó el diff completo de herramientas, `analysis_options.yaml`, `lib/` y la evidencia en `build/t150/`:
- **O-143-3 y `analysis_options.yaml`:** excluye `"build/**"` sin relajar lints; `tool/t124_main.dart` deja de importar de `build/` (expone `bancoT124`) y `tool/t124_entradas.py` genera también `build/t124/t124_main.dart` como objetivo de compilación. Una copia limpia armada solo con `git archive` (sin copiar `build/t124/`) ya analiza en cero y pasa la suite completa.
- **O-128-1 (`tool/t93_msix.ps1` + `tool/t93_version.ps1`):** `-Version` pasa a ser opcional y lee `msix_version` de `pubspec.yaml` con validación de formato (`X.Y.Z.W` y cuarto dígito `0`), conservando el parámetro explícito. *(Nota para la futura `PUBLICACION-1.0.5.md`: actualizar la mención anterior a `1.0.0.0`.)*
- **Cierre de las 4 P3 de T-147 E3 (`10.178`):** (01) `appendMovement`/`annulMovement` consultan `SyncStatus.closed` vía `ProviderContainer?` (sin despertar proveedores) y `loading_controls.dart` valida el cierre al iniciar `save()`; (02) `_lastErrorWasClosedOperation` se reinicia al entrar en `confirmGeometry`; (03) `resolveIdentity` propaga `closedOperation` al diálogo por rol; (04) «Deshacer conflicto» queda deshabilitado con la operación cerrada.
- **Cierre de las 2 P3 de `10.183` + higiene `t102`:** `_llavesCanonicas` normaliza llaves en `lib/core/app.dart` antes de la firma y de la mezcla sin romper `identical`; `tool/t149_reglas.mjs` corrige los comentarios de conteo (`23` y `30`); `test/t102_weight_display_test.dart` borra su directorio temporal en `%TEMP%` al terminar (había dejado 65 carpetas huérfanas).
- **Validaciones declaradas y comprobadas en `build/t150/`:** `pubspec.*`, `lib/main.dart`, congelados H5, reglas de Firestore y `DESIGN.md` intactos; cero `// ignore:` y cero `SnackBar(` manuales nuevos; parser AST de PowerShell en `0` errores y `node --check` en `0`; 17 pruebas nuevas (`test/t150_deuda_y_p3_test.dart`, `+0 -17` contra `c0b0ad2` y `+17` después); `flutter analyze --no-pub` en cero y suite **`+2682: All tests passed!`** (`2665 + 17`, 0 omitidas) en carpeta y en copia limpia **sin `build/t124/`**.

**Lo que sigue:** aceptación independiente rápida con **GLM 5.4 Flash (esfuerzo alto)** en `C:\Proyectos\baystream-qa-r4` (verificando copia limpia sin `build/t124/`, parser PS y pruebas funcionales de `Get-MsixVersionDelPubspec`, `node --check`, rojas contra `c0b0ad2`, `t102` sin huérfanos en `%TEMP%` y suite completa `+2682`). El piso de `sprint-4` sigue en `2665` hasta cerrar la aceptación.

### 10.187 · T-150 (B1 · deuda técnica de herramientas y cierre de observaciones P3): aceptada por GLM (PASA, 0 hallazgos); piso 2682 (4-dic)

**GLM (`GLM-5.3-Flash` en ZCode) aceptó T-150** (`a0c7baf`, sobre `c0b0ad2`, punta `714f437`) el 4-dic entre las 17:54 y las 18:09 (-0600), con dictamen **PASA** y **0 hallazgos P1, P2 ni P3 nuevos** (`docs/t150/aceptacion-glm.md`, evidencia de 12 archivos en `build/t150/glm/` de `baystream-qa-r4`):
- **Alcance y protegidos:** 16 rutas exactas (13 modificadas, 3 nuevas); 9 protegidos (`pubspec.*`, `lib/main.dart`, congelados H5, reglas y `DESIGN.md`) con SHA-256 idéntico a `c0b0ad2`; cero `// ignore:` nuevos y cero `SnackBar(` manuales nuevos.
- **Prueba de fuego de O-143-3:** copia limpia en `%TEMP%` armada únicamente con `git -c core.autocrlf=false archive HEAD` (**sin `build/t124/`**): `flutter analyze --no-pub` en **`No issues found!`** (`24.3 s`) y suite completa **`+2682: All tests passed!`** (`2665 + 17`, 0 fallidas, 0 omitidas) en una sola corrida, sin que apareciera `build/t124/`. `analysis_options.yaml` solo añadió `"build/**"` al `exclude` sin relajar lints y ningún archivo de `tool/` importa de `build/`.
- **Scripts (`O-128-1` y `t149_reglas.mjs`):** parser AST real de PowerShell 5.1 con `0` errores (`775` y `128` tokens); `Get-MsixVersionDelPubspec` probado funcionalmente **5 de 5** (`1.0.4.0` real, `2.3.4.0` con comentario y 3 errores claros); `node --check` en `0` y diff de `tool/t149_reglas.mjs` limitado a los dos comentarios de conteo.
- **Rojas y bordes:** en copia limpia de `c0b0ad2` sin `build/t124/`, `analyze` falla con exactamente los 3 errores de `tool/t124_main.dart`; las 17 pruebas de la entrega dan `+0 -17` contra la base pura sin errores de compilación y `+17` en HEAD; sonda independiente de GLM **+3** verificando el borde «no despierta proveedores» en `appendMovement`/`annulMovement` (`SyncStatus.closed` bloquea sin escribir cuando está vivo y no despierta proveedores cuando faltan); `test/t102_weight_display_test.dart` corre sin dejar carpetas nuevas en `%TEMP%` (`382 → 382`). *(Las 65 carpetas `t102-synthetic-*` previas siguen en `%TEMP%` hasta limpieza manual.)*

**El piso de `sprint-4` sube a 2682.**

**Lo que sigue:** Carlos decide si pasamos ya a publicar `docs/T149-firestore.rules.propuesta` en Firebase Console (con bootstrap único de `admin: true` en su UID) y preparar la candidata **`1.0.5+14`** (llevando T-115 + T-149 / RF-035 + T-150 y actualizando en `PUBLICACION-1.0.5.md` la nota sobre `-Version` en `t93_msix.ps1`), o si sumamos antes el arreglo de **`O-120-8`**.

### 10.188 · T-151 (O-120-8 y T120-E2-02 · pellizco táctil en oficina): fase 1 revisada y aprobada (D1–D8); arranca la fase 2 con GLM 5.4 (4-dic)

**GLM 5.4 entregó la fase 1** (`5be4132`, sobre `0f63467`, `docs/T151-RESULTADOS.md`, sin tocar código ni diseño). Confirmó con archivo y línea que el Plano usa `PlanZoomViewport` con un `Listener` crudo fuera de la arena por debajo del `Scrollable` de `_columnaDeOficina`: sobre una celda vacía el `VerticalDragGestureRecognizer` queda solo, arranca `DragScrollActivity` sin mover el dedo y su `IgnorePointer` corta el acierto del segundo contacto (explicando tanto `O-120-8` como el estado trabado de `T120-E2-02`).

**Carlos aprueba D1–D8 con cuatro guardias:**
- **D1 y D6 · Alternativa y alcance:** **A2** (`Listener` por encima de `_columnaDeOficina` que reenvía al plano los contactos nacidos sobre su caja, y congela la columna con `NeverScrollableScrollPhysics` al haber ≥ 2 contactos), cerrando juntos `O-120-8` y `T120-E2-02` sin tocar el camino del teléfono ni crear `ScrollPhysics` propio. Ruta global (`B`) queda solo de reserva.
- **D2, D3, D4 y D7:** nuevo proveedor `contactosDelPlanoProvider` en `plano_providers.dart` (dejando intacto `pellizcoDelPlanoProvider`); las tres pruebas «DEFECTO CONOCIDO» (`R1` y `R9`) se actualizan en su sitio en `test/t120_pellizco_test.dart`; el programador actualiza `DESIGN.md` en `16.2` y `14.1`; se acepta que el dedo restante tras un pellizco no desplace la columna hasta levantarse (igual que en teléfono).
- **D5 y D8 · Momento y validación táctil real:** T-151 entra **antes** de la candidata `1.0.5+14`. La fase 2 se cierra con pruebas de widgets deterministas (sin crear `tool/t151_mano.dart` ni conectar el Honor por USB a GLM para proteger la `1.0.4` instalada); Carlos hará la verificación táctil real con su mano en el Honor acostado (`915×412`) al actualizar a la `1.0.5 (14)` desde Play Console (Prueba interna).
- **Guardias de implementación:** (a) cero congelamientos permanentes (`contactosDelPlanoProvider` vuelve a `0` al soltar/cancelar el último contacto, en `_soltarTodo()`, en `dispose()` y al cruzar el umbral de `600 dp` en medio de un gesto); (b) cero doble conteo de punteros en oficina (el `Listener` interno de `PlanZoomViewport` solo conserva señales y touchpad); (c) límite estricto a la caja del plano (`RenderBox` montado y con tamaño, sin interferir con silueta, diálogos ni arrastre); (d) probar primero `R1–R10` contra `0f63467` y reclasificar con honestidad como no-regresión cualquier caso deducido que ya salga verde en la base.

**Lo que sigue:** GLM 5.4 (esfuerzo alto) implementa la **Fase 2 de T-151** en `C:\Proyectos\baystream-rediseno` (piso `2682`). Después: auditoría, aceptación independiente en `C:\Proyectos\baystream-qa-r4`, publicación de `docs/T149-firestore.rules.propuesta` y candidata **`1.0.5+14`**.

### 10.189 · T-151 (O-120-8 y T120-E2-02 · pellizco táctil en oficina): fase 2 entregada y revisada (`c8320eb`); pasa a aceptación independiente de GLM (5-dic)

**GLM 5.4 entregó la fase 2 de T-151** (`c8320eb`, sobre `241845f`, `docs/T151-RESULTADOS.md`) con 8 rutas exactas (6 modificadas y 2 nuevas). Se revisó el diff completo de `lib/`, `DESIGN.md` y la evidencia en `build/t151/`:
- **Implementación A2 (3 archivos en `lib/`):** `contactosDelPlanoProvider` en `plano_providers.dart` (con `soltarAlTerminarElArbol()` diferido a microtarea con guarda `ref.mounted`), `ContactosDelPlano` y receptor externo en `PlanZoomViewport` (`plan_drag_confirmation.dart`), y `Listener` `contactos-sobre-la-columna` encima del `Scrollable` de `_columnaDeOficina` (`bay_plan_view.dart`) congelando la columna con `NeverScrollableScrollPhysics` cuando `pellizcoDelPlanoProvider || contactosDelPlanoProvider >= 2`.
- **Guardias de `10.188` comprobadas en código:** (a) el conteo vuelve a `0` al soltar el último contacto, en `_soltarTodo()`, en `dispose()` y al cruzar los `600 dp`; (b) el `Listener` interno deja en `null` los 4 eventos de puntero cuando recibe desde la columna (cero doble conteo) y el teléfono (`< 600 dp`) no cambia; (c) `dentro()` exige `RenderBox` montado y con tamaño, ignorando contactos fuera de la caja del plano; (d) las diez rojas (`R1–R10`, incluidas las deducidas `R4–R8` y `R10`) cayeron en `0f63467` (`+34 -21`) y pasan en verde.
- **`DESIGN.md` y protegidos:** actualizados únicamente `14.1` y `16.2`; `pubspec.*`, `lib/main.dart`, congelados H5 y reglas de Firestore intactos; cero `// ignore:` y cero `SnackBar(` manuales nuevos. *(Anotado sin tocar para seguimiento posterior: `_pellizco?.terminar()` en `dispose()` y precisión de `DESIGN.md` 16.1.)*
- **Validaciones declaradas y comprobadas en `build/t151/`:** `flutter analyze --no-pub` en **`No issues found!`** y suite completa **`+2722: All tests passed!`** (`2682 + 40`, 0 omitidas) en carpeta y en copia limpia **sin `build/`**, más 57 archivos vecinos en `+1029`. La validación táctil real queda para la mano de Carlos en el Honor acostado al actualizar a `1.0.5 (14)`.

**Lo que sigue:** aceptación independiente con **GLM 5.4 Flash (esfuerzo alto)** en `C:\Proyectos\baystream-qa-r4` (copia limpia sin `build/` en `+2722`, rojas contra `0f63467` y sondas independientes de bordes de gestos y ciclo de vida). El piso de `sprint-4` sigue en `2682` hasta cerrar la aceptación.

### 10.190 · T-151 (O-120-8 y T120-E2-02 · pellizco táctil en oficina): aceptada por GLM (PASA, 3 P3 informativos); piso 2722 y listo para reglas T-149 + candidata `1.0.5+14` (5-dic)

**GLM (`GLM-5.3-Flash` en ZCode) aceptó T-151 fase 2** (`c8320eb`, sobre `241845f`, punta `cbdcf3b`) el 5-dic entre las 14:54 y las 15:18 (-0600), con dictamen **PASA** (`docs/t151/aceptacion-glm.md`, evidencia en `build/t151/glm/` de `baystream-qa-r4`):
- **Alcance y protegidos:** 8 rutas exactas (6 modificadas, 2 nuevas); 10 protegidos (`pubspec.*`, `lib/main.dart`, congelados H5, `firestore.rules`, propuestas `T-130`/`T-149`, `vessel_overview_page.dart`, `bs_celda.dart`) con SHA-256 idéntico a `241845f`; cero `// ignore:` y cero `SnackBar(` nuevos; `DESIGN.md` tocado solo en `14.1` y `16.2`.
- **Copia limpia de HEAD (sin `build/`):** `flutter analyze --no-pub` en **`No issues found!`** y suite completa **`+2722: All tests passed!`** (`2682 + 40`, 0 omitidas, 0 fallidas) en una sola corrida.
- **Rojas contra `0f63467` y pruebas actualizadas:** `+34 -21`, confirmando que las diez `R1–R10` caen por la causa real de `O-120-8` / `T120-E2-02` (escala `1.000`, `R9` «sin pellizco», `R10` con 0 contactos) y pasan en verde en `HEAD`; `R1` y `R9` en `test/t120_pellizco_test.dart` se endurecieron sin debilitar touchpad, rueda ni teléfono.
- **Sondas independientes (16 de 16 en verde):** pellizco diagonal con componente vertical (`3.000`, columna quieta al dp, dedo nuevo desplaza después), pérdida de foco con ciclo completo (`hidden`, conteo `0`, touchpad `1.200`, panel flotante abre), cruce `1280→360→1280` a mitad de pellizco sin excepción de Riverpod, guarda `ref.mounted` probada por ambos lados (contenedor cerrado antes de la microtarea), silueta/cabecera excluidas, panel flotante y diálogo bloquean el paso al plano, teléfono (`360×800` y `360×640`) en `3.000` con espía en 0 construcciones/escrituras del proveedor nuevo, y gestos vecinos intactos.
- **Tres P3 informativos (sin P1 ni P2):** encabezado de `DESIGN.md` 16 (fuera del permiso D4), `didUpdateWidget` sin cancelación cruda (ruta inexistente en el producto) y `_pellizco?.terminar()` en `dispose()` (preexistente de T-119). **Pendiente de campo:** verificación táctil real con la mano de Carlos en el Honor acostado al actualizar a la `1.0.5 (14)`.

**El piso de `sprint-4` sube a 2722.** Con Bloque 2 (T-115 + T-149 / RF-035), T-150 y T-151 aceptados, queda el camino despejado para publicar `docs/T149-firestore.rules.propuesta` en Firebase Console (con `admin: true` en el UID de Carlos) y abrir la candidata **`1.0.5+14`**.

### 10.191 · Reglas unificadas T-149 publicadas en producción y candidata `1.0.5+14` lista para distribución (`97127bd`) (6-dic)

**Prerrequisito de producción cumplido hoy (6-dic) en `baystream-app`:**
- **Reglas publicadas y cotejadas:** Carlos publicó `docs/T149-firestore.rules.propuesta` en Firebase Console (`baystream-app`, 13:37) y cotejó lo publicado contra el archivo versionado por SHA-256 (LF y normalizado): **`4BBCBD282F43D4AA92F6156CE019CC17967E3C5E75A7CC471B7933EB93FD44A3`** (coincidencia exacta; compatible con la `1.0.4` en vivo).
- **Bootstrap único de administrador:** agregado el campo booleano `admin: true` al documento `authorized/{uid}` de oficina de Carlos (`role: "office"`, `active: true`).

**Candidata `1.0.5+14` entregada por GLM y revisada (`97127bd`, sobre `dac9070`, piso `2722`):**
- **Alcance exacto (2 rutas):** `pubspec.yaml` (`version: 1.0.5+14`, `msix_version: 1.0.5.0`; `pubspec.lock` intacto) y `docs/piloto/PUBLICACION-1.0.5.md`. Sin cambios de código posteriores a `c8320eb`.
- **Lista de publicación (`docs/piloto/PUBLICACION-1.0.5.md`):** incluye paso `0.4` con reglas unificadas T-149 (`4BBCBD28…`) y bootstrap `admin: true`, guardia de mezcla desde `c8320eb` exigiendo los 4 informes de GLM (`t115/entrega1`, `t149/entrega2`, `t150`, `t151`), nota de `-Version` en `tool/t93_msix.ps1` corregida por `O-128-1` (`1.0.5.0` desde `pubspec.yaml`), y prueba corta con T-115, T-149 / RF-035 y la validación táctil pendiente de T-151 en el Honor acostado (`915×412`).
- **Validaciones comprobadas en `build/candidata-1.0.5/`:** `Get-MsixVersionDelPubspec` = **`1.0.5.0`**, 13 bloques PowerShell de la lista con `0` errores de sintaxis AST, `flutter analyze --no-pub` en **`No issues found!`**, suite completa **`+2722: All tests passed!`** (0 omitidas) y `test/t93_msix_config_test.dart` en `+6` tanto en carpeta como en copia limpia sin `build/`.

**Lo que sigue:** ejecutar `docs/piloto/PUBLICACION-1.0.5.md` desde la mezcla a `master` (paso `0.4` ya completado) para compilar y publicar el mismo día **Android (`1.0.5 (14)` en Play Console · Prueba interna)**, **Windows (MSIX `1.0.5.0` + Asistente)** y **Web (`Firebase Hosting`)**, y cerrar con la prueba corta en laptop, iPhone y Honor (incluido el pellizco táctil en horizontal `915×412` de T-151).

### 10.192 · Publicación de la `1.0.5 (14)` cerrada el 6-dic: reglas T-149, Android, Windows (MSIX + asistente), Web y prueba corta en los tres equipos

**Publicación ejecutada según `docs/piloto/PUBLICACION-1.0.5.md`** (registro completo en `C:\Proyectos\baystream-rediseno\build\publicacion-1.0.5\registro.txt`, fuera de Git; piso de pruebas `2722`):
- **Reglas unificadas T-149 y bootstrap (`baystream-app`, 13:37):** publicadas desde `docs/T149-firestore.rules.propuesta` y cotejadas por SHA-256 (LF y normalizado): `4BBCBD282F43D4AA92F6156CE019CC17967E3C5E75A7CC471B7933EB93FD44A3`. Campo booleano `admin: true` activo en el documento `authorized/{uid}` de oficina de Carlos (`Carlos Oficina`).
- **Prechequeo, mezcla y resguardo (14:11–14:12):** Web en vivo confirmada en `1.0.4 (13)` (3 huellas); `origin/sprint-4` (`c9433b7`) mezclada a `master` en **`f668b87`** con etiqueta **`v1.0.5`**; `build\` de `1.0.4` apartado en `C:\Proyectos\baystream-publicaciones\build-1.0.4` (con `BayStream_1.0.4.0.msix` en su huella `53F97175…`), `flutter clean` y `.zip` del SDK Firebase C++ `13.13.1` copiado.
- **Android (`1.0.5 (14)`, 14:15–14:17):** AAB de `54,569,127` bytes, SHA-256 `D509948725CA386B4B653B9CDACF38549C62528F19954A22BEBF9D4B62084BD0`, subido y disponible en **Play Console · Prueba interna**.
- **Windows · Release `1.0.5.14`, MSIX `1.0.5.0` y Asistente `1.0.5.14` (14:21–14:22):** Release con Firebase C++ `13.13.1`; MSIX `26,919,861` bytes, SHA-256 `956B565E9E3994D29507FAA77FFFF03A30FC03F6A66BC03B998BB564178C6B39` (`Valid | CN=BayStream`), instalada sobre `1.0.4.0` en la laptop tras respaldo en `C:\Proyectos\respaldo-almacen-20261206-1422` (2 carpetas); asistente `BayStream_Setup_1.0.5.14.exe` de `18,579,718` bytes, SHA-256 `7CCAC480636457791DC92FA504DD0D8B9F9D73FA2F9E8D0926B3A52E4F878014` (24 archivos en carga, 5 excluidos, sin avisos), copiado a `C:\Users\Public\BayStream-1.0.5`.
- **Web · Hosting (`1.0.5 (14)`, 14:26–14:27 y cotejo final 14:52):** `t92_verify` correcto (`57` archivos, `38,327,121` bytes); publicada en `https://baystream-app.web.app` con las 5 cabeceras de seguridad y 1 HSTS en `/` y `/privacidad.html`; `version.json` en vivo `1.0.5 (14)` y comprobada en Chrome incógnito («Oficina · Administrador» y «Cuenta autorizada»). Cotejo final `8.1` (14:52:43) coincide byte a byte con `build\web`:
  - `version.json`: `3FAB8CD5CD785DB3F858FEDB97E72A82DCE05A39B11B6D48BBA7915C448FECE2`
  - `main.dart.js`: `F95F6375458F11D1BD437DF07F42DDD671A97758B34816BFF44B2FD81CD54B71`
  - `flutter_bootstrap.js`: `7BD41C3F8C09BDAF15B37102E0EC29D008C7E9E9237649414397DA7A9B6419E3`
- **Prueba corta (sección 6, 9 pasos) y asistente (sección 7):** todos los pasos pasaron en laptop (`1.0.5.0`), iPhone (Web `1.0.5`) y Honor (Play `1.0.5`): colores de puerto con repintado en vivo y solo lectura en muelle (**T-115**), «Oficina · Administrador» y «Administrar cuentas» con protecciones en «Tu cuenta» (**T-149 / RF-035**), **validación táctil real en el Honor acostado (`915×412`)** cerrando el pendiente de campo de `10.188` y `10.190` (**T-151**), y regresión de operación publicada/cerrada (`A09`). El asistente `1.0.5.14` pasó en la cuenta estándar «BayStream Prueba» y queda aprobado para reparto junto con su `.sha256` y manifiesto.
- **Ramas al día (`8.2`):** `master` (`v1.0.5`, `f668b87`) mezclada de vuelta a `sprint-4` en `91a031a`.

**Lo que queda en disco sin borrar:** `C:\Proyectos\baystream-publicaciones\build-1.0.4` (rollback de MSIX y Web `1.0.4`), `C:\Proyectos\respaldo-almacen-20261206-1422` y el paquete repartible del asistente en `C:\Users\Public\BayStream-1.0.5`.

La siguiente decisión es la **10.193**.
### 10.193 · Apertura de Bloque 3 · Calidad (T-152, T-153 y T-154); arranca T-152 Fase 1 con GLM (6-dic)

**Con 1.0.5 (14) publicada y Bloques 1 y 2 cerrados (10.192), Carlos abre el Bloque 3 · Calidad** en tres cortes secuenciales para aislar riesgos de arquitectura, rendimiento y actualización de SDK:
1. **T-152 · Arquitectura, censos y red de depuración Android:**
   - **RNF-005:** corregir las violaciones de capas medidas por 	ool/t99_capas.dart y elevar la documentación medida por 	ool/t99_documentacion.dart;
   - **O-143-2:** poner al día el censo de cadenas de 	ool/t112_censos.py (rezagado desde T-117);
   - **O-134-2:** habilitar red local *cleartext* exclusivamente en ndroid/app/src/debug/ para que el banco de pruebas en emulador Android alcance el emulador de Firebase sin afectar compilaciones Release.
2. **T-153 · Rendimiento y escala (RNF-001 y RNF-007):** optimización de memoria (Lista, tablero y teléfono) y mediciones con buques sintéticos de 5 000 a 10 000 contenedores.
3. **T-154 · Plataforma (O-136-1):** actualización de Flutter (parche BoringSSL/TLS desde 3.38.9) con validación completa en los tres clientes.

**Lo que sigue:** GLM ejecuta la **Fase 1 de T-152** (diagnóstico y propuesta en docs/T152-RESULTADOS.md, sin tocar código) sobre la base c6f0ea (piso 2722).

La siguiente decisión es la **10.194**.
### 10.194 · T-152 Fase 1 revisada y aprobada (D1–D17 en (a)); arranca la Fase 2 con GLM (6-dic)

**GLM entregó la Fase 1 de T-152** ($cFase1, sobre eef07c3, docs/T152-RESULTADOS.md, 0 cambios en código). Línea base comprobada:
- **RNF-005 · Capas:** 15 violaciones (todas de presentation/ → data/ en 9 archivos; las 4 nuevas provienen de T-115 y T-149) por cableado de proveedores dentro de presentation/providers.
- **RNF-005 · Documentación:** 70.39 % (922 miembros públicos, 273 sin documentar).
- **O-143-2 · Censo T-112:** 662 cadenas sin decisión, 27 de 36 claves por línea vencidas (24 cadenas mal decididas en silencio) y caída por UnicodeEncodeError sin -X utf8.
- **O-134-2 · Android debug:** configuración de seguridad de red en ndroid/app/src/debug/ (10.0.2.2 y 127.0.0.1) ensayada en copia con profile y elease idénticos byte a byte.

**Carlos aprueba D1–D17 todas en (a):**
- **Capas (D1–D4):** módulo lib/features/vessel/di/composicion.dart con alcance mínimo (sin tocar pruebas existentes), prueba de guarda 	est/t152_capas_guard_test.dart + regla di en 	ool/t99_capas.dart (	est/t99_instrumentos_test.dart), y lib/c3_reconciliation_screen.dart declarada como excepción congelada.
- **Documentación (D5–D7):** documentar 207 miembros públicos de domain/ y data/ (55 archivos, meta ≥ 92.84 %), mantener congeladas las dos pantallas de H5, y fijar la regla de proceso de medir documentación en cada aceptación que toque lib/.
- **Censo (D8–D12):** anclaje por texto, fallo ante claves muertas, salida UTF-8 nativa (sin -X utf8), alta de S20 «Administrar cuentas», exclusión declarada de los 2 bordes de redimensionado, «reefer» etiquetado como término de búsqueda admitido, e inventario completo de mensajes desde T-117.
- **Android (D13–D15):** 
etwork_security_config.xml solo en ndroid/app/src/debug/ (10.0.2.2 y 127.0.0.1), uso con --dart-define=T79_HOST=10.0.2.2, y prueba de campo en el emulador ejecutada por Carlos con la guía de GLM (GLM no toca dispositivos ni emulador).
- **Orden y entrega (D16–D17):** ejecución estricta **Capas → Documentación → Censo → Android**, entrando todo T-152 en una sola candidata posterior a 1.0.5 (14).

**Lo que sigue:** GLM implementa la **Fase 2 de T-152** en C:\Proyectos\baystream-rediseno (piso 2722). Después: revisión de sustancia de comentarios, prueba de campo de Carlos en emulador Android y aceptación independiente en C:\Proyectos\baystream-qa-r4.

La siguiente decisión es la **10.195**.
### 10.195 · T-152 Fase 2 revisada y guardada ($headActual); se aprueba Fase 2 bis para cerrar los 23 mensajes del censo en c 0 (7-dic)

**GLM entregó la Fase 2 de T-152** en los cuatro pasos de D16(a) (docs/T152-RESULTADOS.md, secciones 6–14), guardada en 5 commits en sprint-4 hasta $headActual:
- **Capas:** 15 → 0 violaciones (lib/features/vessel/di/composicion.dart, VoyageExportFormat en dominio, regla di en 	ool/t99_capas.dart y prueba de guarda 	est/t152_capas_guard_test.dart sin tocar pruebas existentes).
- **Documentación:** 70.39 % → 92.84 % (922 miembros, 66 sin documentar; domain/ y data/ al 100 %). Muestra de comentarios /// auditada por Yov con sustancia real (contratos, invariantes y compatibilidad).
- **Censo T-112:** corre sin -X utf8,   cadenas sin decisión,   claves muertas (anclas por texto), idioma (a) 100 % y Material 3 limpio (  colores fijos,   controles sin pantalla). Mensajes: 303 de 326 (92.9 %, c 1 solo por 23 mensajes nuevos desde T-117).
- **Android debug:** 
etwork_security_config.xml solo en ndroid/app/src/debug/ (10.0.2.2 y 127.0.0.1), verificado en los tres APK con apt2 (profile y elease limpios).
- **Validaciones:**   protegidos modificados,   // ignore: ni SnackBar( nuevos, lutter analyze --no-pub en **No issues found!** y suite en **+2724: All tests passed!** (  omitidas).

**Carlos aprueba la Fase 2 bis de T-152 (sección 10.5):**
1. Reescribir los **15 mensajes del grupo A** con el texto propuesto (causa y acción explícitas) y actualizar las pruebas afectadas.
2. Declarar los **8 mensajes de los grupos B y C** (acción en otra parte de la misma pantalla o avisos de estado sin acción propia) en 	ool/t112_mensajes.py / 	ool/t112_censos.py para cerrar el censo con **c 0**.

**Lo que sigue:** GLM ejecuta **T-152 Fase 2 bis** en C:\Proyectos\baystream-rediseno. Al cerrar en verde: commit, prueba corta de Carlos en el emulador Android (sección 11.4) y aceptación independiente en C:\Proyectos\baystream-qa-r4.

La siguiente decisión es la **10.196**.
### 10.196 · T-152 Fase 2 bis entregada y revisada ($cCodigo); censo T-112 en c 0 y pase a aceptación independiente en aystream-qa-r4 (7-dic)

**GLM cerró la Fase 2 bis de T-152** ($cCodigo, docs/T152-RESULTADOS.md secciones 17–25) con 17 rutas exactas (11 en lib/, 3 en 	est/, 2 en 	ool/ y el informe):
- **Censo T-112 en verde (c 0 sin -X utf8):** 326 de 326 mensajes cubiertos (318 con causa y acción explícitas —97.5 %— y 8 declarados con clase y motivo en el código),   cadenas sin decisión,   claves muertas, idioma (a) 100 % y Material 3 limpio (  colores fijos,   controles sin pantalla).
- **Redacción y pruebas:** 15 mensajes del grupo A reescritos según 10.5 (en M276 la regla queda expresada como acción; en M309 el singular concuerda con «que lo incluye») y 4 aserciones actualizadas en 3 pruebas sin perder fuerza.
- **Validaciones:** dart tool/t99_capas.dart en   violaciones (225 archivos), lutter analyze --no-pub en **No issues found!**, suite en **+2724: All tests passed!** (  omitidas),   // ignore: ni SnackBar( nuevos, y protegidos intactos.

**Lo que sigue:** aceptación independiente de **T-152 completa** (Fase 2 + Fase 2 bis) con GLM en un chat nuevo en C:\Proyectos\baystream-qa-r4, más la prueba corta de Carlos en el emulador Android (sección 11.4 del informe). El piso de sprint-4 sigue en 2722 hasta cerrar la aceptación.

La siguiente decisión es la **10.197**.
### 10.197 · T-152 aceptada por GLM (PASA, 2 P3 informativos); piso sube a 2724 y queda listo el pase a T-153 (8-dic)

**GLM completó la aceptación independiente de T-152** sobre 38d04db en C:\Proyectos\baystream-qa-r4 ($cAcc, docs/t152/aceptacion-glm.md), con dictamen **PASA** (  P1,   P2, 2 P3 informativos):
- **Alcance y protegidos (c6f0ea..38d04db):** 7/7 archivos protegidos con SHA-256 idéntico (pubspec.yaml, pubspec.lock, lib/main.dart, lib/latency_test_screen.dart, lib/c3_reconciliation_screen.dart, nalysis_options.yaml, docs/T149-firestore.rules.propuesta);   // ignore: y   SnackBar( nuevos en lib/.
- **Copia limpia de HEAD (git archive, sin uild/):** lutter analyze --no-pub en **No issues found!** y suite completa **+2724: All tests passed!** (  fallidas,   omitidas) en una sola corrida.
- **RNF-005 · Capas y documentación:** 	ool/t99_capas.dart en **  violaciones** (225 archivos) con ambas pruebas negativas (presentation → data y di → presentation) bloqueadas por 	est/t152_capas_guard_test.dart; 	ool/t99_documentacion.dart en **92.84 %** (  pendientes en domain/, data/ y di/, y 15/15 comentarios /// muestreados con sustancia técnica).
- **O-143-2 · Censo T-112:** c 0 sin -X utf8,   cadenas sin decisión,   claves muertas (248 vivas), idioma (a) 100 %, Material 3 limpio y mensajes 326/326 (318 con causa/acción + 8 declarados).
- **O-134-2 · Android debug:** manifiestos y recursos mezclados por Gradle confirman que solo debug hereda 
etworkSecurityConfig (10.0.2.2 y 127.0.0.1); profile y elease quedan limpios (	argetSdk=36).
- **Dos P3 informativos (no bloqueantes):** validar (antes / 'lib').is_dir() al inicio de 	ool/t112_censos.py y mantener en observación los 16 controles con color_por_variable_sin_resolver en M3. **Pendiente de campo (D15):** prueba corta de Carlos en el emulador Android (sección 11.4 de docs/T152-RESULTADOS.md).

**T-152 queda cerrada y el piso de sprint-4 sube a 2724.** Sigue el Corte 2 de Bloque 3: **T-153 · Rendimiento y escala (RNF-001 y RNF-007)**.

La siguiente decisión es la **10.198**.
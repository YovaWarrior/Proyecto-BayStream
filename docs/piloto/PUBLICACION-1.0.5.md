# Publicación de la 1.0.5 · Lista de comprobación

La sigue Carlos, que es quien mezcla, compila y publica. Se redactó el 6-dic con las
aceptaciones del Bloque 2 (entrega 1 de T-115 + reglas unificadas, GLM, PASA con 3 P3;
10.183; entrega 2 de T-149 / RF-035, GLM, PASA con 3 P3; 10.185), de T-150 (GLM, PASA con
0 hallazgos; 10.187) y de T-151 (GLM, PASA con 3 P3 informativos; 10.190) ya integradas en
`sprint-4`. Todo se hace desde **`C:\Proyectos\proyecto-baystream`**, en `master`, como la
1.0.1, la 1.0.2, la 1.0.3 y la 1.0.4.

**Lo que se publica.** La candidata sale de **`origin/sprint-4`** (no de una rama de piloto). El
último commit de código aceptado es `c8320eb` («Sprint 4: T-151 fase 2, arreglo de fondo del
pellizco táctil en la oficina (O-120-8 y T120-E2-02)»). Encima de `c8320eb` solo pueden venir
`pubspec.yaml` (subida a `1.0.5+14`) y documentos bajo `docs/` o raíz: la mezcla lo comprueba (1).

| Cliente | Versión | Sobre qué |
|---|---|---|
| Android (AAB, prueba interna de Play) | `1.0.5`, `versionCode` **14** | El último subido es el 13 (2-dic) |
| Windows, MSIX | **1.0.5.0** | Encima de la 1.0.4.0, sin desinstalar |
| Windows, asistente | **1.0.5.14** | Encima del 1.0.4.13 (o del 1.0.3.12 si aún no se pasó la 1.0.4 ahí), o en una PC nueva. Sale de la misma Release que la MSIX |
| Web (Hosting) | `1.0.5`, compilación **14** | `version.json` lo deja visible. Es la que usa el iPhone |

`pubspec.yaml` dice `version: 1.0.5+14` y `msix_version: 1.0.5.0`, y los comandos lo repiten.
`pubspec.lock` no cambia respecto a la 1.0.4.

**Lo que trae** (10.181 a 10.190):
- **T-115 · Colores de puerto de la oficina:** en Parámetros se asignan hasta 9 puertos propios
  (ranuras `15` a `23`) con su UN/LOCODE —la app rechaza los `XX…`, los países que no existen en
  ISO 3166-1 y los duplicados—; quedan en caché local (Hive) y en `config/port_colors` de la
  nube, y repintan en vivo Plano, Leyenda, Lista y Estadísticas en los equipos de oficina. En
  el muelle la sección llega de solo lectura.
- **T-149 / RF-035 · Rol de administrador:** el administrador es una cuenta de oficina activa
  con `admin: true` en `authorized/{uid}` (la 1.0.4 ignora ese campo: compatible hacia atrás y
  con vuelta atrás segura). Dice «Oficina · Administrador» en «Nube y cuenta», abre la pantalla
  «Administrar cuentas» para autorizar, degradar o desactivar cuentas —con protecciones en «Tu
  cuenta» y confirmación reforzada cuando quedan 2 administradores o menos—, y quien esté usando
  la app cuando su cuenta se desactiva recibe un solo aviso en caliente y queda en solo consulta.
- **T-150 · Deuda técnica y cierres:** una copia limpia armada solo con `git archive` ya analiza
  y pasa la suite completa sin `build/t124/` (O-143-3); en `tool/t93_msix.ps1` el `-Version`
  pasa a opcional y, si falta, se lee `msix_version` del `pubspec.yaml` (O-128-1); cierra las 4
  observaciones P3 de T-147 entrega 3 (T147-E3-01 a 04) y las 2 P3 de la entrega 1 de T-115; y
  la prueba de pesos deja de dejar carpetas huérfanas en `%TEMP%`.
- **T-151 · Pellizco táctil en oficina:** en teléfono acostado y tableta (layout de oficina,
  ancho de 600 dp o más) el pellizco ya amplía el plano aunque empiece sobre una celda vacía,
  y la columna no queda trabada tras perder el foco: al soltar, un dedo vuelve a desplazar la
  lista (O-120-8 y T120-E2-02). El teléfono en vertical no cambia.

**El orden:** las reglas unificadas con su bootstrap (0.4, antes que ningún cliente), la mezcla
(1), apartar `build` y limpiar (2), Android (3), Windows (4), la Web (5), la prueba corta en la
laptop, el iPhone y el Honor (6) y el asistente (7). **Los tres clientes salen el mismo día.**

**La regla entre versiones:**
- la 1.0.5 **sí cambia las reglas de Firestore** (de las de T-130 a las unificadas de T-149),
  pero sin tocar `operations/**` ni el catch-all: son compatibles con los clientes 1.0.4 y el
  rollback de clientes no exige revertir reglas (10.181);
- lo nuevo es aditivo: el campo `admin` en `authorized/{uid}` (la 1.0.4 lo ignora) y el
  documento `config/port_colors` (que la 1.0.4 no lee);
- T-115 y T-149 escriben desde el cliente con transacciones: no modifican documentos existentes
  de operaciones en la nube.

**Lo que cambia frente a la lista de la 1.0.4:**
- las reglas de Firestore cambian: antes de tocar los clientes se publican las unificadas de
  T-149 en la consola, con el bootstrap único de `admin: true` en la cuenta de oficina de Carlos
  y el cotejo con `tool/t113_reglas.mjs` (0.4);
- la mezcla exige los cuatro informes de aceptación de GLM (Bloque 2 entrega 1, Bloque 2
  entrega 2, T-150 y T-151);
- la carpeta `build\` de la 1.0.4 se aparta entera en `build-1.0.4`: ahí quedan su MSIX y su Web,
  para volver (9);
- antes de empezar se coteja que la Web en vivo sigue siendo la 1.0.4 del 2-dic a las 18:08 (0.6);
- la prueba corta (6) incorpora los colores de puerto con repintado en vivo y su solo lectura en
  muelle, «Administrar cuentas» y el pellizco táctil en el Honor acostado;
- el registro es un archivo nuevo, `build\publicacion-1.0.5\registro.txt`.

**Cómo se usan los bloques.** Cada bloque va dentro de `& { … }` y se pega entero. Se detiene en
la primera comprobación que falle, con una línea que empieza con «Parar:» (en la Web, «No
publicar:») y dice qué pasó. Si un bloque se detiene, no se sigue con el siguiente: esa línea se
le pasa a Yov. Mientras corren 2, 3, 4 y 5, ningún agente corre Flutter ni Dart en la laptop
(`AGENTS.md`, «Trabajo en paralelo», 3).

**Validación de sintaxis.** Todos los bloques PowerShell de este documento fueron validados con
el analizador real de PowerShell (`[System.Management.Automation.Language.Parser]::ParseInput`)
con 0 errores de sintaxis.

**El registro.** Los bloques anotan las huellas, los tamaños y las horas en
`C:\Proyectos\baystream-rediseno\build\publicacion-1.0.5\registro.txt`, fuera de Git. Yov lo lee
al final desde el equipo: no hace falta copiarle nada, salvo lo que se detenga.

---

## 0. Antes de empezar

| # | Qué | Lo que se tiene que ver |
|---|---|---|
| 0.1 | El commit de la candidata (`pubspec.yaml` en `1.0.5+14` y esta lista) ya está subido a `origin/sprint-4` | En `baystream-rediseno`, `git log --oneline -1` muestra el commit de la candidata. El bloque 1 comprueba los cuatro informes y la guardia de código |
| 0.2 | Ningún agente trabaja: todos los agentes cerrados o en espera | Nadie corre Flutter ni Dart |
| 0.3 | Play Console: el último `versionCode` subido sigue siendo el **13** | Si alguien subió el 14, parar: la versión pasa a `1.0.5+15` y vuelve a revisión |
| 0.4 | Las reglas unificadas de T-149 publicadas en la consola, con el bootstrap de `admin: true`, y cotejadas (0.4) | «Lo publicado son las reglas unificadas de T-149 (4BBCBD28…)» |
| 0.5 | Con la cuenta de oficina, «Operaciones abiertas en la nube»: mirar cuáles hay | Ninguna de BUQUE HOTEL: la prueba corta publica la suya |
| 0.6 | La Web en vivo sigue siendo la 1.0.4 del 2-dic a las 18:08 (bloque 0.6; solo lee) | «La Web en vivo es la 1.0.4 (13) del 2-dic: las tres huellas coinciden» |
| 0.7 | En la laptop, BayStream cerrada. El iPhone y el Honor, con batería y con red | |

### 0.4 · Las reglas unificadas de T-149 y el bootstrap del administrador (desde `C:\Proyectos\baystream-rediseno`)

**Van antes que cualquier cliente.** Los clientes 1.0.4 siguen funcionando con las reglas
nuevas (10.181), pero «Administrar cuentas» y los colores de puerto de la 1.0.5 no trabajan sin
ellas. Se hace una sola vez, y el orden dentro de este paso importa: primero las reglas, luego
el bootstrap, y al final el cotejo.

1. En la consola (`https://console.firebase.google.com` → **baystream-app** → **Firestore
   Database** → pestaña **Reglas**), abrir el editor. El contenido vigente son las reglas de
   T-130 publicadas el 4-nov: no hace falta guardarlas, quedan en el historial de la consola.
2. Copiar el contenido completo de `docs/T149-firestore.rules.propuesta` (29 406 bytes; huella
   SHA-256 LF `4BBCBD282F43D4AA92F6156CE019CC17967E3C5E75A7CC471B7933EB93FD44A3`, comprobada el
   6-dic contra el archivo del repositorio). Pegarlo en el editor, en lugar de lo que haya, y
   pulsar **Publicar**. No se toca nada más de la consola.
3. **El bootstrap único del administrador.** En **Firestore Database** → colección `authorized`,
   abrir el documento cuyo identificador es el **uid de la cuenta de oficina de Carlos** y
   agregar el campo booleano **`admin` = `true`**. Los demás campos (`name`, `role`, `active`,
   `updatedAt`, `updatedBy`) no se tocan, y no se edita el documento de ninguna otra cuenta
   desde la consola. Es la única escritura manual de todo el paso: el alta del resto de
   administradores se hace desde la app, con esta cuenta. Si el documento ya trae
   `admin: true`, no se repite.
4. En la consola, volver a la pestaña **Reglas**, seleccionar todo el texto del editor
   (Ctrl + A), copiarlo (Ctrl + C) y guardarlo en un archivo nuevo,
   `C:\Proyectos\baystream-rediseno\build\publicacion-1.0.5\reglas-publicadas.txt` (VS Code,
   «Guardar como», UTF-8). Si la carpeta no existe todavía, se crea.
5. El bloque del cotejo:

```powershell
& {
Set-Location -LiteralPath C:\Proyectos\baystream-rediseno
if (-not (Get-Command node -ErrorAction SilentlyContinue)) { throw 'Parar: no esta node en el PATH de esta terminal' }
if (-not (Test-Path -LiteralPath build\publicacion-1.0.5\reglas-publicadas.txt)) { throw 'Parar: falta build\publicacion-1.0.5\reglas-publicadas.txt; guardar primero la copia de la consola' }
node tool/t113_reglas.mjs build/publicacion-1.0.5/reglas-publicadas.txt build/publicacion-1.0.5/cotejo-reglas docs/T149-firestore.rules.propuesta | Out-Null
if ($LASTEXITCODE -ne 0) { throw 'Parar: lo publicado no son las reglas unificadas de T-149; no subir clientes y avisar' }
'Lo publicado son las reglas unificadas de T-149 (4BBCBD28...): se puede seguir'
}
```

El detalle queda en `build\publicacion-1.0.5\cotejo-reglas\reglas-cotejo.json`, con la huella
normalizada `4BBCBD282F43D4AA92F6156CE019CC17967E3C5E75A7CC471B7933EB93FD44A3`. Si el cotejo
falla, no se sube ningún cliente: la línea de «Parar:» se le pasa a Yov.

### 0.6 · La Web en vivo es la 1.0.4 (solo lee)

```powershell
& {
$registro = 'C:\Proyectos\baystream-rediseno\build\publicacion-1.0.5\registro.txt'
New-Item -ItemType Directory -Force -Path (Split-Path -Parent $registro) | Out-Null
function Anotar([string]$texto) { $linea = "$(Get-Date -Format 'yyyy-MM-dd HH:mm:ss')  $texto"; Add-Content -LiteralPath $registro -Value $linea -Encoding UTF8; $linea }
if (-not (Get-Command curl.exe -ErrorAction SilentlyContinue)) { throw 'Parar: no esta curl.exe en el PATH de esta terminal' }
$esperadas = [ordered]@{
  'version.json' = 'C8256C8AB6946B87EBB38494DA6065D65F24B9CD4383C3B94D9FB7E8E25C4310'
  'main.dart.js' = 'DFB036E1396E61A41A2E4A7C4DAFDFA785DF29BE4221A323DC1919ABD01E4DB8'
  'flutter_bootstrap.js' = '73B402CA199D0BDEEF3F61E95ACFCB3C8876AB5EEC9C5DFE591B99971EC33E72'
}
$carpeta = Join-Path $env:TEMP "baystream-web-en-vivo-$(Get-Date -Format 'yyyyMMdd-HHmmss')"
New-Item -ItemType Directory -Force -Path $carpeta | Out-Null
foreach ($archivo in $esperadas.Keys) {
  $copia = Join-Path $carpeta $archivo
  curl.exe -s -f -o $copia "https://baystream-app.web.app/$archivo"
  if ($LASTEXITCODE -ne 0) { throw "Parar: no se pudo bajar $archivo de la Web en vivo; revisar la red y repetir" }
  $huella = (Get-FileHash -LiteralPath $copia -Algorithm SHA256).Hash
  if ($huella -ne $esperadas[$archivo]) { throw "Parar: en vivo, $archivo no es el de la 1.0.4 del 2-dic (sale $huella). No publicar y avisar" }
}
Anotar '0.6 La Web en vivo es la 1.0.4 (13) del 2-dic: las tres huellas coinciden'
}
```

Baja `version.json`, `main.dart.js` y `flutter_bootstrap.js` a una carpeta de `%TEMP%` y compara
sus huellas con las que anotó el cotejo en vivo de la publicación del 2-dic a las 18:08 (10.180).
No cambia nada. Si no coinciden, alguien publicó otra cosa: no se sigue.

---

## 1. La mezcla (desde `C:\Proyectos\proyecto-baystream`)

`master` está en `4090b81`, con la etiqueta `v1.0.4`. Esta versión sale de **`origin/sprint-4`**
(que ya trae la mezcla de `v1.0.4`), así que la mezcla no choca con los documentos
`.docx`/`.pdf` modificados de Carlos en `docs/`. **Si Git marca un conflicto, o dice que la
mezcla sobrescribiría cambios locales, parar y avisar antes de resolver nada.**

```powershell
& {
$registro = 'C:\Proyectos\baystream-rediseno\build\publicacion-1.0.5\registro.txt'
New-Item -ItemType Directory -Force -Path (Split-Path -Parent $registro) | Out-Null
function Anotar([string]$texto) { $linea = "$(Get-Date -Format 'yyyy-MM-dd HH:mm:ss')  $texto"; Add-Content -LiteralPath $registro -Value $linea -Encoding UTF8; $linea }
if (-not (Get-Command git -ErrorAction SilentlyContinue)) { throw 'Parar: no esta git en el PATH de esta terminal' }
Set-Location -LiteralPath C:\Proyectos\proyecto-baystream
if ((git branch --show-current) -ne 'master') { throw 'Parar: la carpeta no esta en master' }
if ((git rev-parse HEAD) -notlike '4090b81*') { throw 'Parar: master no esta en 4090b81 (v1.0.4)' }
git fetch origin
if ($LASTEXITCODE -ne 0) { throw 'Parar: git fetch fallo; revisar la red' }
git merge-base --is-ancestor c8320eb origin/sprint-4
if ($LASTEXITCODE -ne 0) { throw 'Parar: en GitHub, sprint-4 no contiene c8320eb, el ultimo commit de codigo aceptado; avisar' }
foreach ($informe in 'docs/t115/entrega1/aceptacion-glm.md', 'docs/t149/entrega2/aceptacion-glm.md', 'docs/t150/aceptacion-glm.md', 'docs/t151/aceptacion-glm.md') {
  git cat-file -e "origin/sprint-4:$informe"
  if ($LASTEXITCODE -ne 0) { throw "Parar: en GitHub, sprint-4 todavia no trae $informe; avisar" }
}
if (-not (git show origin/sprint-4:pubspec.yaml | Select-String -Pattern '^version: 1\.0\.5\+14' -Quiet)) { throw 'Parar: sprint-4 no trae version: 1.0.5+14 en pubspec.yaml' }
if (-not (git show origin/sprint-4:pubspec.yaml | Select-String -Pattern 'msix_version: 1\.0\.5\.0' -Quiet)) { throw 'Parar: sprint-4 no trae msix_version: 1.0.5.0 en pubspec.yaml' }
git diff --quiet c8320eb origin/sprint-4 -- lib test integration_test tool android windows web assets pubspec.lock firebase.json
if ($LASTEXITCODE -ne 0) { throw 'Parar: sprint-4 trae cambios de codigo posteriores a c8320eb que GLM no acepto; avisar' }
git merge --no-ff --no-commit origin/sprint-4
if ($LASTEXITCODE -ne 0) { throw 'Parar: la mezcla no salio limpia; no resolver nada y avisar' }
git commit -m "Sprint 4: la 1.0.5, mezcla de sprint-4 a master"
if ($LASTEXITCODE -ne 0) { throw 'Parar: el commit de la mezcla no salio' }
git tag -a v1.0.5 -m "BayStream 1.0.5, colores de puerto de la oficina (T-115), rol de administrador y gestion de cuentas (T-149/RF-035), deuda tecnica de herramientas (T-150) y pellizco tactil en oficina (T-151) (Sprint 4)"
if ($LASTEXITCODE -ne 0) { throw 'Parar: la etiqueta v1.0.5 no salio; avisar antes de subir nada' }
git push origin master
if ($LASTEXITCODE -ne 0) { throw 'Parar: master no subio; revisar la red y repetir solo los dos git push' }
git push origin v1.0.5
if ($LASTEXITCODE -ne 0) { throw 'Parar: la etiqueta no subio; repetir solo git push origin v1.0.5' }
Anotar "1 Mezcla: master en $(git rev-parse --short HEAD), con la etiqueta v1.0.5"
git log --oneline -1
}
```

Las comprobaciones del principio detienen el bloque si la carpeta no está en `master`, si
`master` no está en `4090b81`, si en GitHub `sprint-4` no contiene `c8320eb`, si falta alguno de
los cuatro informes de aceptación de GLM, si `pubspec.yaml` no dice `1.0.5+14` y `1.0.5.0`, o si
hay cambios de código posteriores a `c8320eb`: desde `c8320eb` solo pueden cambiar
`pubspec.yaml` y `docs/`. La mezcla se detiene antes del commit («stopped before committing as
requested»): es lo esperado, y el `git commit` la cierra. La última línea tiene que mostrar
«Sprint 4: la 1.0.5, mezcla de sprint-4 a master». `v1.0.4` sigue en Git para volver (9).

---

## 2. Apartar `build` y limpiar (desde esa carpeta, ya en `v1.0.5`)

`flutter clean` borra toda la carpeta `build\`, y ahí vive lo que se publicó el 2-dic: la MSIX
1.0.4.0, el asistente 1.0.4.13, la Web 1.0.4 y el `.zip` del SDK de C++ de Firebase. Por eso la
carpeta entera se renombra a `C:\Proyectos\baystream-publicaciones\build-1.0.4`, que es
instantáneo y no pierde nada, y después se limpia. Queda al lado de `build-hasta-1.0.0`,
`build-1.0.1`, `build-1.0.2` y `build-1.0.3`, que no se tocan. Ningún editor ni otra terminal
tiene abierta esa carpeta.

```powershell
& {
$registro = 'C:\Proyectos\baystream-rediseno\build\publicacion-1.0.5\registro.txt'
New-Item -ItemType Directory -Force -Path (Split-Path -Parent $registro) | Out-Null
function Anotar([string]$texto) { $linea = "$(Get-Date -Format 'yyyy-MM-dd HH:mm:ss')  $texto"; Add-Content -LiteralPath $registro -Value $linea -Encoding UTF8; $linea }
foreach ($herramienta in 'git', 'flutter') { if (-not (Get-Command $herramienta -ErrorAction SilentlyContinue)) { throw "Parar: no esta $herramienta en el PATH de esta terminal" } }
Set-Location -LiteralPath C:\Proyectos\proyecto-baystream
if (Get-Process -Name baystream -ErrorAction SilentlyContinue) { throw 'Parar: cierra BayStream antes de seguir' }
if ((git describe --tags --exact-match HEAD 2>$null) -ne 'v1.0.5') { throw 'Parar: la carpeta no esta en v1.0.5; primero la mezcla (1)' }
if ($env:FIREBASE_CPP_SDK_DIR) { throw 'Parar: la variable FIREBASE_CPP_SDK_DIR tiene valor y CMake usaria ese SDK; avisar' }
if ((Get-PSDrive -Name C).Free -lt 20000000000) { throw 'Parar: quedan menos de 20 GB libres en C:' }
$publicaciones = 'C:\Proyectos\baystream-publicaciones'
$apartado = Join-Path $publicaciones 'build-1.0.4'
if (Test-Path -LiteralPath $apartado) {
  if (Test-Path -LiteralPath build) { throw 'Parar: este bloque ya corrio: hay un build apartado y otro nuevo. No se repite; seguir con Android (3)' }
  "build ya estaba apartado en $apartado. Sigo con las comprobaciones"
} else {
  if (-not (Test-Path -LiteralPath build)) { throw 'Parar: no hay carpeta build que apartar; avisar' }
  New-Item -ItemType Directory -Force -Path $publicaciones | Out-Null
  try { [IO.Directory]::Move('C:\Proyectos\proyecto-baystream\build', $apartado) } catch { throw "Parar: no se pudo apartar build ($($_.Exception.Message)). No se movio nada: cerrar lo que la tenga abierta (el Explorador, un editor, otra terminal) y repetir" }
}
$msix = Join-Path $apartado 't93\BayStream_1.0.4.0.msix'
if (-not (Test-Path -LiteralPath $msix)) { throw "Parar: falta $msix, la MSIX de la vuelta atras" }
if ((Get-FileHash -LiteralPath $msix -Algorithm SHA256).Hash -ne '53F971758E536C4F409E434D81AF3D3A1A0465702FCF8FA5080F47C851EB0632') { throw 'Parar: el BayStream_1.0.4.0.msix apartado no tiene la huella anotada; avisar' }
$zip = Join-Path $apartado 'windows\x64\firebase_cpp_sdk_windows_13.13.1.zip'
$huellaZip = '061508DE65535EF11E47DD7D0F1DE5780AED58D19865B71504F70F66FD3F9954'
if (-not (Test-Path -LiteralPath $zip)) { throw "Parar: falta $zip; avisar" }
if ((Get-FileHash -LiteralPath $zip -Algorithm SHA256).Hash -ne $huellaZip) { throw 'Parar: el .zip del SDK de C++ no tiene la huella anotada; no se copia. Avisar' }
flutter clean
if ($LASTEXITCODE -ne 0) { throw 'Parar: flutter clean fallo' }
New-Item -ItemType Directory -Force -Path build\windows\x64 | Out-Null
Copy-Item -LiteralPath $zip -Destination build\windows\x64
if ((Get-FileHash -LiteralPath build\windows\x64\firebase_cpp_sdk_windows_13.13.1.zip -Algorithm SHA256).Hash -ne $huellaZip) { throw 'Parar: la copia del .zip no salio igual; borrarla y avisar' }
Anotar "2 build apartado en $apartado, con la MSIX 1.0.4.0 en su huella; flutter clean; el .zip del SDK 13.13.1, copiado"
}
```

Lo que deja:
- `C:\Proyectos\baystream-publicaciones\build-1.0.4\`: el `build\` de la 1.0.4, entero. En su
  `t93\` está `BayStream_1.0.4.0.msix` (`53F97175…`), para volver (9), y en su `web\`, la Web
  1.0.4 publicada;
- un `build\` nuevo, solo con el `.zip` del SDK de C++ 13.13.1 (`061508DE…`). Con él, la
  compilación de Windows no baja los 920 MB otra vez; los extrae, que son 8.5 GB. `extracted` no
  se copia nunca: es la trampa de la 10.99.

---

## 3. Android, primero (prueba interna de Play)

Va primero porque Play tarda en procesar el paquete; mientras tanto se hace Windows.

```powershell
& {
$registro = 'C:\Proyectos\baystream-rediseno\build\publicacion-1.0.5\registro.txt'
New-Item -ItemType Directory -Force -Path (Split-Path -Parent $registro) | Out-Null
function Anotar([string]$texto) { $linea = "$(Get-Date -Format 'yyyy-MM-dd HH:mm:ss')  $texto"; Add-Content -LiteralPath $registro -Value $linea -Encoding UTF8; $linea }
foreach ($herramienta in 'git', 'flutter') { if (-not (Get-Command $herramienta -ErrorAction SilentlyContinue)) { throw "Parar: no esta $herramienta en el PATH de esta terminal" } }
Set-Location -LiteralPath C:\Proyectos\proyecto-baystream
if ((git describe --tags --exact-match HEAD 2>$null) -ne 'v1.0.5') { throw 'Parar: la carpeta no esta en v1.0.5' }
if (-not (Test-Path -LiteralPath android\key.properties)) { throw 'Parar: falta android\key.properties; el AAB saldria con la firma de depuracion' }
flutter build appbundle --release --build-name=1.0.5 --build-number=14 --dart-define-from-file=C:\Proyectos\baystream-privado\firebase-prod.json
if ($LASTEXITCODE -ne 0) { throw 'Parar: el AAB no salio; no subir nada' }
$aab = 'C:\Proyectos\proyecto-baystream\build\app\outputs\bundle\release\app-release.aab'
if (-not (Test-Path -LiteralPath $aab)) { throw "Parar: no esta $aab" }
$bytes = (Get-Item -LiteralPath $aab).Length
$huella = (Get-FileHash -LiteralPath $aab -Algorithm SHA256).Hash
Anotar "3 AAB 1.0.5 (14): $bytes bytes, SHA-256 $huella"
}
```

Sin `--no-pub` (10.86). Firma con la clave de subida de `android\key.properties` (T-49), que
está en esa carpeta y fuera de Git; el bloque solo comprueba que el archivo existe. Después:

1. Play Console → BayStream → **Prueba interna** → crear una versión → subir
   `build\app\outputs\bundle\release\app-release.aab`. Play tiene que decir **14 (1.0.5)**.
   Producción queda fuera.
2. Las novedades de la versión:

   ```
   BayStream 1.0.5
   - Colores propios por puerto en la oficina: se asignan en Parámetros y repintan el Plano, la Leyenda, la Lista y las Estadísticas.
   - Nuevo rol de administrador: «Administrar cuentas» desde «Nube y cuenta» para autorizar, degradar o desactivar cuentas.
   - Si tu cuenta se desactiva mientras usas la app, lo ves en el momento y la app queda en solo consulta.
   - En teléfono acostado y tableta, el pellizco ya amplía el plano aunque empiece sobre una celda vacía.
   ```

3. Guardar, revisar e iniciar el lanzamiento en la prueba interna. Play volverá a avisar que
   deja fuera los equipos sin micrófono: el Honor lo tiene.
4. Seguir con Windows. El Honor se actualiza en 6. **Al Honor nunca se le manda una compilación
   local:** ni `flutter run`, ni `flutter install`, ni `adb install` (10.96).

---

## 4. Windows

Una sola compilación Release, y de ella salen los dos paquetes: la MSIX 1.0.5.0 (4.1) y el
asistente 1.0.5.14 (4.2). La laptop de Carlos tiene la MSIX 1.0.4.0 y se actualiza con la MSIX
(4.3).

### 4.1 La Release y la MSIX

```powershell
& {
$registro = 'C:\Proyectos\baystream-rediseno\build\publicacion-1.0.5\registro.txt'
New-Item -ItemType Directory -Force -Path (Split-Path -Parent $registro) | Out-Null
function Anotar([string]$texto) { $linea = "$(Get-Date -Format 'yyyy-MM-dd HH:mm:ss')  $texto"; Add-Content -LiteralPath $registro -Value $linea -Encoding UTF8; $linea }
foreach ($herramienta in 'git', 'flutter', 'dart') { if (-not (Get-Command $herramienta -ErrorAction SilentlyContinue)) { throw "Parar: no esta $herramienta en el PATH de esta terminal" } }
Set-Location -LiteralPath C:\Proyectos\proyecto-baystream
if ((git describe --tags --exact-match HEAD 2>$null) -ne 'v1.0.5') { throw 'Parar: la carpeta no esta en v1.0.5' }
if ($env:FIREBASE_CPP_SDK_DIR) { throw 'Parar: la variable FIREBASE_CPP_SDK_DIR tiene valor y CMake usaria ese SDK; avisar' }
$h = @(Get-ChildItem Cert:\CurrentUser\My | Where-Object Subject -eq 'CN=BayStream')
if ($h.Count -ne 1) { throw "Parar: hay $($h.Count) certificados CN=BayStream y tiene que haber 1" }
powershell -NoProfile -ExecutionPolicy Bypass -File tool\t93_msix.ps1 -Huella $h[0].Thumbprint -Version 1.0.5.0
if ($LASTEXITCODE -ne 0) { throw 'Parar: el MSIX no salio o no paso la verificacion; no se instalo nada' }
$exe = 'C:\Proyectos\proyecto-baystream\build\windows\x64\runner\Release\baystream.exe'
$v = [Diagnostics.FileVersionInfo]::GetVersionInfo($exe)
$numero = '{0}.{1}.{2}.{3}' -f $v.FileMajorPart, $v.FileMinorPart, $v.FileBuildPart, $v.FilePrivatePart
if ($numero -ne '1.0.5.14' -or $v.ProductVersion -ne '1.0.5+14') { throw "Parar: el .exe dice $numero y $($v.ProductVersion), y tiene que decir 1.0.5.14 y 1.0.5+14" }
$texto = [Text.Encoding]::GetEncoding(28591).GetString([IO.File]::ReadAllBytes($exe))
$sdk = @([regex]::Matches($texto, 'Firebase C\+\+ (\d+\.\d+\.\d+)') | ForEach-Object { $_.Groups[1].Value } | Sort-Object -Unique)
if ($sdk.Count -ne 1 -or $sdk[0] -ne '13.13.1') { throw "Parar: el .exe enlaza Firebase C++ '$($sdk -join ', ')' y tiene que ser solo el 13.13.1 (10.99)" }
$msix = 'C:\Proyectos\proyecto-baystream\build\t93\BayStream_1.0.5.0.msix'
$bytes = (Get-Item -LiteralPath $msix).Length
$huella = (Get-FileHash -LiteralPath $msix -Algorithm SHA256).Hash
Anotar "4.1 Release 1.0.5.14 (1.0.5+14) con Firebase C++ 13.13.1. MSIX 1.0.5.0: $bytes bytes, SHA-256 $huella"
}
```

El script de T-93 corre `flutter pub get`, comprueba el SDK de C++ («no hay extracted. La
compilacion extrae el 13.13.1.»), compila Release con la configuración privada (`-Opciones`
apunta a `C:\Proyectos\baystream-privado\firebase-prod.json` por omisión, sin abrirla) y
termina verificando la firma `Valid`, la huella del certificado y el `.sha256`.
**`-Version` puede omitirse desde T-150 (O-128-1):** si falta, el script lee `msix_version` de
`pubspec.yaml` con `Get-MsixVersionDelPubspec` —aquí saldría `1.0.5.0`— y ya no cae en `1.0.0.0`
como en la 1.0.2, la 1.0.3 y la 1.0.4. En este bloque va explícito, para que la versión del
paquete no dependa del `pubspec.yaml`. Después, el bloque mira dentro del `.exe`: la versión
`1.0.5.14` y `1.0.5+14`, y una sola `Firebase C++ 13.13.1` (O-137-2). Queda
`build\t93\BayStream_1.0.5.0.msix` con su `.sha256`.

### 4.2 El asistente 1.0.5.14, de la misma Release

Sin compilar otra vez. Si se detiene, dice por qué, y la MSIX no depende de él.

```powershell
& {
$registro = 'C:\Proyectos\baystream-rediseno\build\publicacion-1.0.5\registro.txt'
New-Item -ItemType Directory -Force -Path (Split-Path -Parent $registro) | Out-Null
function Anotar([string]$texto) { $linea = "$(Get-Date -Format 'yyyy-MM-dd HH:mm:ss')  $texto"; Add-Content -LiteralPath $registro -Value $linea -Encoding UTF8; $linea }
foreach ($herramienta in 'git', 'dart') { if (-not (Get-Command $herramienta -ErrorAction SilentlyContinue)) { throw "Parar: no esta $herramienta en el PATH de esta terminal" } }
Set-Location -LiteralPath C:\Proyectos\proyecto-baystream
if ((git describe --tags --exact-match HEAD 2>$null) -ne 'v1.0.5') { throw 'Parar: la carpeta no esta en v1.0.5' }
dart run tool/t137_instalador.dart --origen C:\Proyectos\proyecto-baystream --variante produccion --salida build/t137/v1.0.5
if ($LASTEXITCODE -ne 0) { throw 'Parar: el asistente no se armo. La MSIX no depende de el: avisar con el mensaje y seguir con 4.3' }
$base = 'C:\Proyectos\proyecto-baystream\build\t137\v1.0.5\BayStream_Setup_1.0.5.14'
$partes = '.exe', '.exe.sha256', '.manifiesto.json', '.inno-manifiesto.txt'
foreach ($parte in $partes) { if (-not (Test-Path -LiteralPath ($base + $parte))) { throw "Parar: falta ${base}${parte}" } }
$m = Get-Content -LiteralPath ($base + '.manifiesto.json') -Raw -Encoding UTF8 | ConvertFrom-Json
if ($m.variante -ne 'produccion' -or $m.publicable -ne $true) { throw 'Parar: el manifiesto no es de produccion' }
if ($m.version -ne '1.0.5.14') { throw "Parar: el manifiesto dice la version $($m.version)" }
if ($m.metadatos.firebaseCppExe -ne '13.13.1') { throw "Parar: el manifiesto dice Firebase C++ $($m.metadatos.firebaseCppExe) dentro del .exe" }
$excluidos = @($m.excluidos).Count
if ($excluidos -ne 5) { throw "Parar: hay $excluidos excluidos y tienen que ser 5" }
$avisos = @($m.avisos)
if ($avisos.Count -ne 0) { throw "Parar: el armado dejo avisos y no se reparte: $($avisos -join ' / ')" }
$huella = (Get-FileHash -LiteralPath ($base + '.exe') -Algorithm SHA256).Hash
if ($huella -ne ([string]$m.instalador.sha256).ToUpperInvariant()) { throw 'Parar: el instalador no coincide con su manifiesto' }
$destino = 'C:\Users\Public\BayStream-1.0.5'
New-Item -ItemType Directory -Force -Path $destino | Out-Null
foreach ($parte in $partes) { Copy-Item -LiteralPath ($base + $parte) -Destination $destino -Force }
if ((Get-FileHash -LiteralPath (Join-Path $destino 'BayStream_Setup_1.0.5.14.exe') -Algorithm SHA256).Hash -ne $huella) { throw 'Parar: la copia en Public no salio igual' }
$bytes = (Get-Item -LiteralPath ($base + '.exe')).Length
$carga = @($m.archivos).Count
Anotar "4.2 Asistente 1.0.5.14: $bytes bytes, SHA-256 $huella. Carga de $carga archivos (se esperan 24), 5 excluidos, sin avisos. Copiado a $destino"
}
```

El asistente queda en `C:\Users\Public\BayStream-1.0.5\`, con su `.sha256` y sus dos
manifiestos. **No se reparte hasta que pase 7.**

### 4.3 La copia de los datos y la MSIX en la laptop

Con BayStream cerrada. Verifica el paquete, copia las dos carpetas de datos y solo entonces
instala; si algo falla antes, no toca nada.

```powershell
& {
$registro = 'C:\Proyectos\baystream-rediseno\build\publicacion-1.0.5\registro.txt'
New-Item -ItemType Directory -Force -Path (Split-Path -Parent $registro) | Out-Null
function Anotar([string]$texto) { $linea = "$(Get-Date -Format 'yyyy-MM-dd HH:mm:ss')  $texto"; Add-Content -LiteralPath $registro -Value $linea -Encoding UTF8; $linea }
if (-not (Get-Command robocopy -ErrorAction SilentlyContinue)) { throw 'Parar: no esta robocopy en el PATH de esta terminal' }
Set-Location -LiteralPath C:\Proyectos\proyecto-baystream
if (Get-Process -Name baystream -ErrorAction SilentlyContinue) { throw 'Parar: cierra BayStream antes de seguir' }
$h = @(Get-ChildItem Cert:\CurrentUser\My | Where-Object Subject -eq 'CN=BayStream')
if ($h.Count -ne 1) { throw "Parar: hay $($h.Count) certificados CN=BayStream y tiene que haber 1" }
$msix = 'C:\Proyectos\proyecto-baystream\build\t93\BayStream_1.0.5.0.msix'
powershell -NoProfile -ExecutionPolicy Bypass -File tool\t93_msix.ps1 -Huella $h[0].Thumbprint -Verificar $msix
if ($LASTEXITCODE -ne 0) { throw 'Parar: la MSIX 1.0.5.0 no pasa la verificacion; no se instalo nada' }
$app = @(Get-AppxPackage | Where-Object Name -like '*baystream*')
if ($app.Count -ne 1) { throw "Parar: hay $($app.Count) paquetes de BayStream instalados y tiene que haber 1" }
$instalada = [version]$app[0].Version
if ($instalada -ne [version]'1.0.4.0') { throw "Parar: la instalada es la $instalada y no la 1.0.4.0; avisar" }
$respaldo = "C:\Proyectos\respaldo-almacen-$(Get-Date -Format yyyyMMdd-HHmm)"
$copiadas = 0
$fuera = Join-Path $env:LOCALAPPDATA 'BayStream'
if (Test-Path -LiteralPath $fuera) {
  robocopy $fuera "$respaldo\fuera\BayStream" /E /R:1 /W:1 /NFL /NDL /NJH
  if ($LASTEXITCODE -ge 8) { throw 'Parar: la copia del almacen de fuera fallo; no se instalo nada' }
  $copiadas++
}
$dentro = Join-Path $env:LOCALAPPDATA "Packages\$($app[0].PackageFamilyName)\LocalCache\Local\BayStream"
if (Test-Path -LiteralPath $dentro) {
  robocopy $dentro "$respaldo\paquete\BayStream" /E /R:1 /W:1 /NFL /NDL /NJH
  if ($LASTEXITCODE -ge 8) { throw 'Parar: la copia del almacen del paquete fallo; no se instalo nada' }
  $copiadas++
}
if ($copiadas -eq 0) { throw 'Parar: no hay almacen de BayStream ni fuera ni dentro del paquete; avisar antes de instalar' }
Anotar "4.3 Copia de los datos en $respaldo ($copiadas carpetas). Se instala la 1.0.5.0 encima de la $instalada"
try { Add-AppxPackage -Path $msix -ErrorAction Stop } catch { throw "Parar: no se instalo la 1.0.5.0 ($_); la $instalada sigue instalada" }
$ahora = @(Get-AppxPackage | Where-Object Name -like '*baystream*')
Anotar "4.3 Instalada: $($ahora[0].Name) $($ahora[0].Version)"
}
```

La última línea tiene que mostrar la 1.0.5.0. La copia queda en
`C:\Proyectos\respaldo-almacen-<fecha>\`, con `fuera\` y `paquete\`.

### 4.4 La sesión de oficina

Abrir BayStream desde Inicio:
- Configuración → Aplicaciones dice **BayStream 1.0.5.0**;
- la app abre con los datos de siempre: los mismos viajes en «Recientes en este dispositivo» y
  los mismos perfiles;
- «Nube y cuenta» dice el nombre, **«Oficina · Administrador»** (si falta el distintivo de
  administrador, parar: falta el bootstrap de 0.4) y **«Cuenta autorizada»**, sin volver a
  iniciar sesión.

Si pide iniciar sesión, se inicia y se anota. Si faltan viajes o perfiles, parar y avisar: la
copia de 4.3 los tiene.

---

## 5. La Web, al final (Hosting)

### 5.1 Compilar, comprobar y publicar

```powershell
& {
$registro = 'C:\Proyectos\baystream-rediseno\build\publicacion-1.0.5\registro.txt'
New-Item -ItemType Directory -Force -Path (Split-Path -Parent $registro) | Out-Null
function Anotar([string]$texto) { $linea = "$(Get-Date -Format 'yyyy-MM-dd HH:mm:ss')  $texto"; Add-Content -LiteralPath $registro -Value $linea -Encoding UTF8; $linea }
foreach ($herramienta in 'git', 'flutter', 'dart', 'firebase') { if (-not (Get-Command $herramienta -ErrorAction SilentlyContinue)) { throw "Parar: no esta $herramienta en el PATH de esta terminal" } }
Set-Location -LiteralPath C:\Proyectos\proyecto-baystream
if ((git describe --tags --exact-match HEAD 2>$null) -ne 'v1.0.5') { throw 'No publicar: la carpeta no esta en v1.0.5' }
$publico = (Get-Content -LiteralPath firebase.json -Raw | ConvertFrom-Json).hosting.public
if ($publico -ne 'build/web') { throw "No publicar: firebase.json publica '$publico' y tiene que ser build/web" }
$destino = 'C:\Proyectos\proyecto-baystream\build\web'
if (Test-Path -LiteralPath $destino) { Remove-Item -LiteralPath $destino -Recurse -Force }
flutter build web --release --output=build/web --build-name=1.0.5 --build-number=14 --dart-define-from-file=C:\Proyectos\baystream-privado\firebase-prod.json
if ($LASTEXITCODE -ne 0) { throw 'No publicar: build fallido' }
if (-not (Select-String -LiteralPath build\web\main.dart.js -Pattern 'flutter-fire-auth' -SimpleMatch -Quiet)) { throw 'No publicar: la Web salio sin Firebase Auth' }
$ver = Get-Content -LiteralPath build\web\version.json -Raw | ConvertFrom-Json
if ($ver.version -ne '1.0.5' -or [string]$ver.build_number -ne '14') { throw "No publicar: version.json dice $($ver.version) ($($ver.build_number))" }
$sdkWeb = @(Get-ChildItem -LiteralPath build\web\vendor\firebase -Directory | ForEach-Object { $_.Name })
if ($sdkWeb.Count -ne 1 -or $sdkWeb[0] -ne '12.19.0') { throw "No publicar: en vendor\firebase hay '$($sdkWeb -join ', ')' y tiene que estar solo la 12.19.0" }
dart run tool/t92_verify.dart build/web
if ($LASTEXITCODE -ne 0) { throw 'No publicar: verificacion fallida' }
foreach ($archivo in 'version.json', 'main.dart.js', 'flutter_bootstrap.js') {
  $huella = (Get-FileHash -LiteralPath (Join-Path $destino $archivo) -Algorithm SHA256).Hash
  Anotar "5.1 Web 1.0.5 (14), antes de publicar: $archivo $huella"
}
firebase deploy --only hosting --project baystream-app
if ($LASTEXITCODE -ne 0) { throw 'Parar: firebase deploy fallo; la Web publicada sigue siendo la de antes. Avisar' }
Anotar '5.1 Web publicada con firebase deploy --only hosting --project baystream-app'
}
```

**Nunca `firebase deploy` a secas.** El bloque comprueba que `firebase.json` publica
`build/web`, `version.json`, que solo vaya el SDK web 12.19.0 (T-92) y `t92_verify`, y anota las
tres huellas antes de publicar (10.115).

### 5.2 En vivo

```powershell
& {
$registro = 'C:\Proyectos\baystream-rediseno\build\publicacion-1.0.5\registro.txt'
New-Item -ItemType Directory -Force -Path (Split-Path -Parent $registro) | Out-Null
function Anotar([string]$texto) { $linea = "$(Get-Date -Format 'yyyy-MM-dd HH:mm:ss')  $texto"; Add-Content -LiteralPath $registro -Value $linea -Encoding UTF8; $linea }
if (-not (Get-Command curl.exe -ErrorAction SilentlyContinue)) { throw 'Parar: no esta curl.exe en el PATH de esta terminal' }
foreach ($url in 'https://baystream-app.web.app/', 'https://baystream-app.web.app/privacidad.html') {
  $cabeceras = @(curl.exe -sI $url)
  foreach ($nombre in 'content-security-policy', 'x-content-type-options', 'x-frame-options', 'referrer-policy', 'permissions-policy') {
    if (-not ($cabeceras | Select-String -Pattern "^${nombre}:" -Quiet)) { throw "Parar: falta la cabecera $nombre en $url" }
  }
  $hsts = @($cabeceras | Select-String -Pattern '^strict-transport-security:').Count
  if ($hsts -ne 1) { throw "Parar: Strict-Transport-Security sale $hsts veces en $url" }
  Anotar "5.2 En vivo, las cinco cabeceras y un solo HSTS en $url"
}
$vivo = (curl.exe -s https://baystream-app.web.app/version.json) -join '' | ConvertFrom-Json
if ($vivo.version -ne '1.0.5' -or [string]$vivo.build_number -ne '14') { throw "Parar: en vivo, version.json dice $($vivo.version) ($($vivo.build_number))" }
Anotar "5.2 En vivo, version.json dice $($vivo.version) ($($vivo.build_number))"
}
```

Después, en una ventana de incógnito de Chrome, `https://baystream-app.web.app`: iniciar sesión
con la cuenta de oficina y ver «Cuenta autorizada» y «Oficina · Administrador». Quien ya visitó
el sitio puede ver una vez la versión anterior por el *service worker*: recargar.

---

## 6. El iPhone, el Honor y la prueba corta

**El iPhone** usa la Web. En Safari, `https://baystream-app.web.app/version.json` tiene que
decir `"version":"1.0.5","build_number":"14"`; si dice 1.0.4, recargar la app, o cerrarla y
abrirla, hasta que cambie. La sesión sigue iniciada.

**El Honor.** Actualizar por el enlace de la prueba interna, o en Play Store → BayStream →
«Actualizar». En Ajustes → Aplicaciones → BayStream, la versión es la **1.0.5**. La sesión de
muelle sigue iniciada, con «Cuenta autorizada».

**La prueba corta, contra Firebase de verdad, con el caso A09** (`CORPUS_A09.edi` y
`LISTADO_A09.xlsx`, BUQUE HOTEL · VIAJE009A · GTSTC). La laptop va con la MSIX 1.0.5.0 y la
sesión de oficina; el iPhone, con la Web 1.0.5; el Honor, con la 1.0.5 de Play. **Los tres ya en
la 1.0.5 antes de empezar.** Lo nuevo de esta versión son los pasos 1 a 7; el 8 y el 9 son la
regresión de la operación cerrada que ya pasó en la 1.0.4.

| Paso | Dónde | Qué hacer | Lo que se tiene que ver |
|---|---|---|---|
| 1 | Laptop | Parámetros → «Colores de puerto»: asignar la ranura 15 con un UN/LOCODE válido que no esté en la tabla fija de 15 (T-115) | La app acepta el código; los `XX…`, los países que no existen y los duplicados los rechaza con aviso |
| 2 | Laptop | Cambiar ese puerto a otra ranura y abrir Plano, Leyenda, Lista y Estadísticas | Las celdas del puerto y la leyenda repintan en vivo con el color de la ranura, sin recargar nada |
| 3 | Laptop | Liberar la ranura y volver a mirar las cuatro vistas | Vuelven los colores de la tabla fija, también en vivo |
| 4 | Honor | Con la sesión de muelle, abrir Parámetros | La sección de colores llega de solo lectura en el muelle: se ve, no se edita |
| 5 | Laptop | «Nube y cuenta» (T-149 / RF-035) | Dice «Oficina · Administrador» y muestra el botón «Administrar cuentas» |
| 6 | Laptop | Entrar a «Administrar cuentas»: listado, filtros y conteo; revisar las protecciones de «Tu cuenta» | El listado carga; «Tu cuenta» no se deja desactivar ni degradar a sí misma; **no se toca ninguna cuenta real operativa: solo mirar** |
| 7 | Honor acostado (`915×412`) | Abrir un plano al `100 %`, separar dos dedos empezando sobre una celda vacía, soltar y desplazar de nuevo con un dedo (T-151) | Amplía con fluidez hasta el máximo; al soltar, el dedo vuelve a desplazar la columna; la columna no queda trabada |
| 8 | Laptop | «Nube y cuenta» → «Empezar una operación nueva» → «Empezar» → «Publicar operación» y, al final, «Cerrar operación» → confirmar | «Operación publicada.» y «Operación cerrada.»; la cabecera pasa por «Publicada» y «Cerrada»; en el iPhone y en el Honor llega el aviso de cierre |
| 9 | iPhone o Honor | Con la operación ya cerrada, tocar una celda en Carga o Descarga | Bloqueo de solo consulta: no registra y muestra el aviso de solo consulta (detalle, avance, estadísticas y búsqueda siguen funcionando) |

**Si falla:** anotar el paso, el dispositivo y el texto exacto, y avisar a Yov antes de seguir.
El paso 7 es la validación táctil real que quedó pendiente en las decisiones `10.188` y
`10.190`: es la primera vez que la hace una mano sobre la app publicada.

---

## 7. El asistente, en «BayStream Prueba»

Es la condición del asistente, no de toda la versión (10.138, decisión 5). En la cuenta estándar
«BayStream Prueba», sin la MSIX:

1. Configuración → Aplicaciones dice «BayStream · 1.0.4.13» (o «BayStream · 1.0.3.12» si aún no
   se pasó la 1.0.4 ahí).
2. Abrir `C:\Users\Public\BayStream-1.0.5\BayStream_Setup_1.0.5.14.exe` e instalarlo
   **encima**. «Qué se instala» dice 1.0.5.14. Si Windows pregunta si instalar en una carpeta que
   ya existe, sí.
3. Aplicaciones dice «BayStream · 1.0.5.14».
4. Abrir BayStream desde Inicio: abre, sin sesión.

Si pasa, el asistente se puede repartir con su `.sha256` y su manifiesto. Si no, se anota qué
salió y el asistente no se reparte; Android, la Web y la MSIX no dependen de él.

---

## 8. Al terminar

### 8.1 Lo que hace Yov

Carlos le dice a Yov que está publicada y cuenta lo que no salió como dice la lista. Yov:
1. lee el registro y coteja la Web en vivo con sus tres huellas;
2. anota la publicación en la decisión siguiente de `SPRINT-4.md`: las reglas de T-149 y su
   cotejo, el AAB, las huellas de la MSIX, del asistente y de la Web, las horas y la prueba corta;
3. pone el tablero al día.

Lo que se queda en el disco: `C:\Proyectos\baystream-publicaciones\` (`build-hasta-1.0.0`,
`build-1.0.1`, `build-1.0.2`, `build-1.0.3` y `build-1.0.4`, con las MSIX de la vuelta atrás) y
la copia de los datos de 4.3. No se borran.

### 8.2 `sprint-4` al día (desde `C:\Proyectos\baystream-rediseno`)

Con la 1.0.5 publicada, `master` (`v1.0.5`) se mezcla de vuelta en `sprint-4` para que el
siguiente trabajo parta de la etiqueta publicada.

```powershell
& {
if (-not (Get-Command git -ErrorAction SilentlyContinue)) { throw 'Parar: no esta git en el PATH de esta terminal' }
Set-Location -LiteralPath C:\Proyectos\baystream-rediseno
if ((git branch --show-current) -ne 'sprint-4') { throw 'Parar: la carpeta no esta en sprint-4' }
git fetch origin
if ($LASTEXITCODE -ne 0) { throw 'Parar: git fetch fallo; revisar la red' }
git pull --ff-only origin sprint-4
if ($LASTEXITCODE -ne 0) { throw 'Parar: sprint-4 no se pudo poner al dia con GitHub; avisar' }
if ((git describe --tags --exact-match origin/master 2>$null) -ne 'v1.0.5') { throw 'Parar: en GitHub, master no esta en v1.0.5' }
git merge --no-ff --no-commit origin/master
if ($LASTEXITCODE -ne 0) { throw 'Parar: la mezcla no salio limpia; no resolver nada y avisar' }
git commit -m "Sprint 4: mezcla de master a sprint-4, con la 1.0.5"
if ($LASTEXITCODE -ne 0) { throw 'Parar: el commit de la mezcla no salio' }
git push origin sprint-4
if ($LASTEXITCODE -ne 0) { throw 'Parar: sprint-4 no subio; repetir solo git push origin sprint-4' }
git log --oneline -1
}
```

La última línea tiene que mostrar «Sprint 4: mezcla de master a sprint-4, con la 1.0.5».

---

## 9. Volver a la 1.0.4

Cliente por cliente, solo en el que falle, y siempre desde `C:\Proyectos\proyecto-baystream`.
La 1.0.4 es `v1.0.4` (`4090b81`). **Las reglas de T-149 no se revierten:** son compatibles con
los clientes de la 1.0.4 (10.181); si algo apuntara a las reglas, avisar a Yov antes de tocar la
consola.

- **Android.** Play no deja bajar de versión, así que se sube el código de la 1.0.4 con un
  número mayor: con `git checkout v1.0.4`,

  ```powershell
  flutter build appbundle --release --build-name=1.0.4 --build-number=15 --dart-define-from-file=C:\Proyectos\baystream-privado\firebase-prod.json
  ```

  y ese AAB, a la prueba interna. Después, `git checkout master`. Desde ahí, la siguiente
  versión de Android lleva el `versionCode` 16 o más.
- **Windows, la MSIX.** La 1.0.4.0 es menor que la 1.0.5.0. El bloque copia primero las dos
  carpetas de datos y después instala la 1.0.4.0 encima, sin desinstalar, con
  `-ForceUpdateFromAnyVersion`:

  ```powershell
  & {
  $registro = 'C:\Proyectos\baystream-rediseno\build\publicacion-1.0.5\registro.txt'
  New-Item -ItemType Directory -Force -Path (Split-Path -Parent $registro) | Out-Null
  function Anotar([string]$texto) { $linea = "$(Get-Date -Format 'yyyy-MM-dd HH:mm:ss')  $texto"; Add-Content -LiteralPath $registro -Value $linea -Encoding UTF8; $linea }
  if (-not (Get-Command robocopy -ErrorAction SilentlyContinue)) { throw 'Parar: no esta robocopy en el PATH de esta terminal' }
  if (Get-Process -Name baystream -ErrorAction SilentlyContinue) { throw 'Parar: cierra BayStream antes de seguir' }
  $msix = 'C:\Proyectos\baystream-publicaciones\build-1.0.4\t93\BayStream_1.0.4.0.msix'
  if (-not (Test-Path -LiteralPath $msix)) { throw "Parar: falta $msix" }
  if ((Get-FileHash -LiteralPath $msix -Algorithm SHA256).Hash -ne '53F971758E536C4F409E434D81AF3D3A1A0465702FCF8FA5080F47C851EB0632') { throw 'Parar: la MSIX 1.0.4.0 no tiene la huella anotada' }
  if (-not (Get-Command Add-AppxPackage).Parameters.ContainsKey('ForceUpdateFromAnyVersion')) { throw 'Parar: este Windows no tiene -ForceUpdateFromAnyVersion; no se cambio nada. Avisar' }
  $app = @(Get-AppxPackage | Where-Object Name -like '*baystream*')
  if ($app.Count -ne 1) { throw "Parar: hay $($app.Count) paquetes de BayStream instalados y tiene que haber 1" }
  $instalada = [version]$app[0].Version
  $respaldo = "C:\Proyectos\respaldo-almacen-$(Get-Date -Format yyyyMMdd-HHmm)"
  $copiadas = 0
  $fuera = Join-Path $env:LOCALAPPDATA 'BayStream'
  if (Test-Path -LiteralPath $fuera) {
    robocopy $fuera "$respaldo\fuera\BayStream" /E /R:1 /W:1 /NFL /NDL /NJH
    if ($LASTEXITCODE -ge 8) { throw 'Parar: la copia del almacen de fuera fallo; no se cambio nada' }
    $copiadas++
  }
  $dentro = Join-Path $env:LOCALAPPDATA "Packages\$($app[0].PackageFamilyName)\LocalCache\Local\BayStream"
  if (Test-Path -LiteralPath $dentro) {
    robocopy $dentro "$respaldo\paquete\BayStream" /E /R:1 /W:1 /NFL /NDL /NJH
    if ($LASTEXITCODE -ge 8) { throw 'Parar: la copia del almacen del paquete fallo; no se cambio nada' }
    $copiadas++
  }
  if ($copiadas -eq 0) { throw 'Parar: no hay almacen de BayStream ni fuera ni dentro del paquete; avisar' }
  Anotar "9 Vuelta de la MSIX: copia de los datos en $respaldo ($copiadas carpetas). Se instala la 1.0.4.0 encima de la $instalada"
  try { Add-AppxPackage -Path $msix -ForceUpdateFromAnyVersion -ErrorAction Stop } catch { throw "Parar: no se instalo la 1.0.4.0 ($_); la $instalada sigue instalada. No desinstalar: avisar" }
  $ahora = @(Get-AppxPackage | Where-Object Name -like '*baystream*')
  Anotar "9 Vuelta de la MSIX, instalada: $($ahora[0].Name) $($ahora[0].Version)"
  }
  ```

  Si ese bloque no instala, **no se desinstala la MSIX por cuenta propia:** desinstalar borra
  los datos que viven dentro del paquete (10.144). Se hace con Yov, con la copia a la vista.
  Para volver después a la 1.0.5.0, se instala encima, como en 4.3.
- **Windows, el asistente.** Desinstalar, que conserva los datos, e instalar el 1.0.4.13:
  `C:\Users\Public\BayStream-1.0.4\BayStream_Setup_1.0.4.13.exe`
  (`08F13C0076536856ED6142BAF92A740DD4AD06E4DCF5FFB374DD57A12F5C336F`).
- **La Web.** En la consola de Firebase, Hosting → el historial de versiones → **la del 2-dic,
  18:08**, que es la 1.0.4, y la opción de volver a esa versión (*Rollback*). Hay además una
  copia de esa Web en `C:\Proyectos\baystream-publicaciones\build-1.0.4\web\`.
- `git checkout v1.0.4` deja la carpeta en la etiqueta, sin rama («detached HEAD»): es lo
  esperado. No se hace ningún commit ahí.

---

## Lo que esta lista no cubre

- **Pasar la laptop de la MSIX al asistente.** Sigue como un paso aparte, con su propia copia y
  su propia prueba (10.144).
- **Producción en Play.** Android sigue en la prueba interna.
- **Otras PC con la MSIX.** Reciben `BayStream_1.0.5.0.msix` y su `.sha256`, y la instalan
  encima; quien no tiene el certificado importado usa el asistente.
- **Las tres observaciones P3 informativas de T-151 (10.190) y las P3 pendientes anotadas en
  `SPRINT-4.md`.** Ninguna bloquea la publicación.

# Publicación de la 1.0.4 · Lista de comprobación (T-148)

La sigue Carlos, que es quien mezcla, compila y publica. Se redactó el 2-dic con las
aceptaciones de la entrega 2 de T-120 (GLM, PASA en entrega 2, corrección 1 y corrección 2;
10.175) y de la entrega 3 de T-147 (GLM, PASA con 4 observaciones P3; 10.178) ya integradas en
`sprint-4`. Todo se hace desde **`C:\Proyectos\proyecto-baystream`**, en `master`, como la
1.0.1, la 1.0.2 y la 1.0.3.

**Lo que se publica.** La candidata sale de **`origin/sprint-4`** (no de `t147-piloto4`). El
último commit de código aceptado es `1323cdc` («Sprint 4: T-147 entrega 3, piloto 5, O-147-13,
O-147-12 y detalles de 10.165»). Lleva T-120 completo (filtros cruzados de la Lista, buscador
de carga especial, salto desde Estadísticas y lista perezosa) más T-147 entrega 3 (ampliación de
perfil del piloto 5, bloqueo de solo consulta en operación cerrada y diálogo legible por rol).
Encima de `1323cdc` solo pueden venir `pubspec.yaml` (subida a `1.0.4+13`) y documentos bajo
`docs/` o raíz: la mezcla lo comprueba (1).

| Cliente | Versión | Sobre qué |
|---|---|---|
| Android (AAB, prueba interna de Play) | `1.0.4`, `versionCode` **13** | El último subido es el 12 (29-nov) |
| Windows, MSIX | **1.0.4.0** | Encima de la 1.0.3.0, sin desinstalar |
| Windows, asistente | **1.0.4.13** | Encima del 1.0.3.12 (o del 1.0.2.11 si aún no se pasó la 1.0.3 ahí), o en una PC nueva. Sale de la misma Release que la MSIX |
| Web (Hosting) | `1.0.4`, compilación **13** | `version.json` lo deja visible. Es la que usa el iPhone |

`pubspec.yaml` dice `version: 1.0.4+13` y `msix_version: 1.0.4.0`, y los comandos lo repiten.
`pubspec.lock` no cambia respecto a la 1.0.3.

**Lo que trae** (10.175 a 10.178):
- **T-120:** filtros cruzados en la Lista por naviera, puerto de destino y carga especial;
  buscador con términos `reefer`, `imo` y `oog`; salto directo desde Estadísticas a la Lista
  filtrada; y Lista más liviana (carga perezosa).
- **T-147 Entrega 3:** ampliación automática del perfil efectivo del buque en Carga/Orden y al
  abrir la fuente publicada en el muelle sin bucle ni cambio de reglas; bloqueo de solo consulta
  en los seis controles al trabajar sobre una operación cerrada; y diálogo «Operación ya
  cerrada» diferenciado por rol (oficina vs muelle) con acceso directo «Ir a Nube y cuenta».

**El orden:** la mezcla (1), apartar `build` y limpiar (2), Android (3), Windows (4), la Web (5),
la prueba corta en la laptop, el iPhone y el Honor (6) y el asistente (7). **Los tres clientes
salen el mismo día.**

**La regla entre versiones:**
- la 1.0.4 no cambia el esquema de Firestore ni las reglas de T-130: es compatible con la 1.0.3;
- la ampliación de perfil del piloto 5 se calcula al proyectar/abrir en cliente, sin modificar
  documentos existentes en la nube.

**Lo que cambia frente a la lista de la 1.0.3:**
- la mezcla entra desde **`origin/sprint-4`** (en lugar de `origin/t147-piloto4`) y exige los
  cuatro informes de aceptación de GLM (los tres de T-120 entrega 2 y el de T-147 entrega 3);
- la carpeta `build\` de la 1.0.3 se aparta entera en `build-1.0.3`: ahí quedan su MSIX y su Web,
  para volver (9);
- antes de empezar se coteja que la Web en vivo sigue siendo la 1.0.3 del 29-nov a las 12:37
  (0.6);
- la prueba corta (6) incorpora los filtros cruzados de la Lista, el salto desde Estadísticas, la
  búsqueda `reefer`/`imo`/`oog`, el bloqueo de solo consulta al tocar una celda con operación
  cerrada y el diálogo «Operación ya cerrada» con «Ir a Nube y cuenta»;
- el registro es un archivo nuevo, `build\t148\publicacion-1.0.4\registro.txt`;
- las reglas de Firestore no cambian: siguen las de T-130.

**Cómo se usan los bloques.** Cada bloque va dentro de `& { … }` y se pega entero. Se detiene en
la primera comprobación que falle, con una línea que empieza con «Parar:» (en la Web, «No
publicar:») y dice qué pasó. Si un bloque se detiene, no se sigue con el siguiente: esa línea se
le pasa a Yov. Mientras corren 2, 3, 4 y 5, ningún agente corre Flutter ni Dart en la laptop
(`AGENTS.md`, «Trabajo en paralelo», 3).

**Validación de sintaxis.** Todos los bloques PowerShell de este documento fueron validados con
el analizador real de PowerShell (`[System.Management.Automation.Language.Parser]::ParseInput`)
con 0 errores de sintaxis.

**El registro.** Los bloques anotan las huellas, los tamaños y las horas en
`C:\Proyectos\baystream-rediseno\build\t148\publicacion-1.0.4\registro.txt`, fuera de Git. Yov
lo lee al final desde el equipo: no hace falta copiarle nada, salvo lo que se detenga.

---

## 0. Antes de empezar

| # | Qué | Lo que se tiene que ver |
|---|---|---|
| 0.1 | El commit de T-148 (`pubspec.yaml` en `1.0.4+13` y esta lista) ya está subido a `origin/sprint-4` | En `baystream-rediseno`, `git log --oneline -1` muestra el commit de T-148. El bloque 1 comprueba los cuatro informes y la guardia de código |
| 0.2 | Ningún agente trabaja: todos los agentes cerrados o en espera | Nadie corre Flutter ni Dart |
| 0.3 | Play Console: el último `versionCode` subido sigue siendo el **12** | Si alguien subió el 13, parar: la versión pasa a `1.0.4+14` y vuelve a revisión |
| 0.4 | Las reglas publicadas siguen siendo las de T-130 (bloque 0.4). Si nadie las tocó en la consola desde el 4-nov, se puede saltar | «Lo publicado son las reglas de T-130» |
| 0.5 | Con la cuenta de oficina, «Operaciones abiertas en la nube»: mirar cuáles hay | Ninguna de BUQUE HOTEL: la prueba corta publica la suya |
| 0.6 | La Web en vivo sigue siendo la 1.0.3 del 29-nov a las 12:37 (bloque 0.6; solo lee) | «La Web en vivo es la 1.0.3 (12) del 29-nov: las tres huellas coinciden» |
| 0.7 | En la laptop, BayStream cerrada. El iPhone y el Honor, con batería y con red | |

### 0.4 · El cotejo de las reglas (desde `C:\Proyectos\baystream-rediseno`)

1. En Chrome, `https://console.firebase.google.com` → **baystream-app** → **Firestore
   Database** → pestaña **Reglas**. En el editor, Ctrl + A y Ctrl + C. No se cambia nada.
2. Pegarlo en un archivo nuevo,
   `C:\Proyectos\baystream-rediseno\build\t148\publicacion-1.0.4\reglas-publicadas.txt` (VS Code,
   «Guardar como», UTF-8). Si la carpeta no existe todavía, se crea.
3. El bloque:

```powershell
& {
Set-Location -LiteralPath C:\Proyectos\baystream-rediseno
if (-not (Get-Command node -ErrorAction SilentlyContinue)) { throw 'Parar: no esta node en el PATH de esta terminal' }
if (-not (Test-Path -LiteralPath build\t148\publicacion-1.0.4\reglas-publicadas.txt)) { throw 'Parar: falta build\t148\publicacion-1.0.4\reglas-publicadas.txt; guardar primero la copia de la consola' }
node tool/t113_reglas.mjs build/t148/publicacion-1.0.4/reglas-publicadas.txt build/t148/publicacion-1.0.4/cotejo-reglas docs/T130-firestore.rules.propuesta | Out-Null
if ($LASTEXITCODE -ne 0) { throw 'Parar: lo publicado no son las reglas de T-130; no publicar nada y avisar' }
'Lo publicado son las reglas de T-130 (8B903949...): se puede seguir'
}
```

El detalle queda en `build\t148\publicacion-1.0.4\cotejo-reglas\reglas-cotejo.json`, con la
huella normalizada `8B9039496CCCDA9FBC1412CC1F8610B3183D58FB4BA779EFB0C0C7D920EEFF71`.

### 0.6 · La Web en vivo es la 1.0.3 (solo lee)

```powershell
& {
$registro = 'C:\Proyectos\baystream-rediseno\build\t148\publicacion-1.0.4\registro.txt'
New-Item -ItemType Directory -Force -Path (Split-Path -Parent $registro) | Out-Null
function Anotar([string]$texto) { $linea = "$(Get-Date -Format 'yyyy-MM-dd HH:mm:ss')  $texto"; Add-Content -LiteralPath $registro -Value $linea -Encoding UTF8; $linea }
if (-not (Get-Command curl.exe -ErrorAction SilentlyContinue)) { throw 'Parar: no esta curl.exe en el PATH de esta terminal' }
$esperadas = [ordered]@{
  'version.json' = 'D47BAE48F47B17D7671AC3DF5BF291158B8B3AA8CD03910D8BFB58DB5BF2163D'
  'main.dart.js' = '8C0DC24AE15EA7888A2F0BF755CB178DC595E9952215116DA5BE41116E23D2B4'
  'flutter_bootstrap.js' = 'C29FD47C4117F0E93182BF3CD51E9F2084A9510407E97DE92A27664A6C51619A'
}
$carpeta = Join-Path $env:TEMP "baystream-web-en-vivo-$(Get-Date -Format 'yyyyMMdd-HHmmss')"
New-Item -ItemType Directory -Force -Path $carpeta | Out-Null
foreach ($archivo in $esperadas.Keys) {
  $copia = Join-Path $carpeta $archivo
  curl.exe -s -f -o $copia "https://baystream-app.web.app/$archivo"
  if ($LASTEXITCODE -ne 0) { throw "Parar: no se pudo bajar $archivo de la Web en vivo; revisar la red y repetir" }
  $huella = (Get-FileHash -LiteralPath $copia -Algorithm SHA256).Hash
  if ($huella -ne $esperadas[$archivo]) { throw "Parar: en vivo, $archivo no es el de la 1.0.3 del 29-nov (sale $huella). No publicar y avisar" }
}
Anotar '0.6 La Web en vivo es la 1.0.3 (12) del 29-nov: las tres huellas coinciden'
}
```

Baja `version.json`, `main.dart.js` y `flutter_bootstrap.js` a una carpeta de `%TEMP%` y compara
sus huellas con las que anotó la publicación del 29-nov a las 12:37 (10.174). No cambia nada. Si
no coinciden, alguien publicó otra cosa: no se sigue.

---

## 1. La mezcla (desde `C:\Proyectos\proyecto-baystream`)

`master` está en `0a843d2`, con la etiqueta `v1.0.3`. Esta versión sale de **`origin/sprint-4`**
(que ya trae la mezcla de `v1.0.3` en `91a9f42`), así que la mezcla no choca con los documentos
`.docx`/`.pdf` modificados de Carlos en `docs/`. **Si Git marca un conflicto, o dice que la
mezcla sobrescribiría cambios locales, parar y avisar antes de resolver nada.**

```powershell
& {
$registro = 'C:\Proyectos\baystream-rediseno\build\t148\publicacion-1.0.4\registro.txt'
New-Item -ItemType Directory -Force -Path (Split-Path -Parent $registro) | Out-Null
function Anotar([string]$texto) { $linea = "$(Get-Date -Format 'yyyy-MM-dd HH:mm:ss')  $texto"; Add-Content -LiteralPath $registro -Value $linea -Encoding UTF8; $linea }
if (-not (Get-Command git -ErrorAction SilentlyContinue)) { throw 'Parar: no esta git en el PATH de esta terminal' }
Set-Location -LiteralPath C:\Proyectos\proyecto-baystream
if ((git branch --show-current) -ne 'master') { throw 'Parar: la carpeta no esta en master' }
if ((git rev-parse HEAD) -notlike '0a843d2*') { throw 'Parar: master no esta en 0a843d2 (v1.0.3)' }
git fetch origin
if ($LASTEXITCODE -ne 0) { throw 'Parar: git fetch fallo; revisar la red' }
git merge-base --is-ancestor 1323cdc origin/sprint-4
if ($LASTEXITCODE -ne 0) { throw 'Parar: en GitHub, sprint-4 no contiene 1323cdc, el ultimo commit de codigo aceptado; avisar' }
foreach ($informe in 'docs/t120/entrega2/aceptacion-glm.md', 'docs/t120/entrega2/aceptacion-glm-c1.md', 'docs/t120/entrega2/aceptacion-glm-c2.md', 'docs/t147/entrega3/aceptacion-glm.md') {
  git cat-file -e "origin/sprint-4:$informe"
  if ($LASTEXITCODE -ne 0) { throw "Parar: en GitHub, sprint-4 todavia no trae $informe; avisar" }
}
if (-not (git show origin/sprint-4:pubspec.yaml | Select-String -Pattern '^version: 1\.0\.4\+13' -Quiet)) { throw 'Parar: sprint-4 no trae version: 1.0.4+13 en pubspec.yaml' }
if (-not (git show origin/sprint-4:pubspec.yaml | Select-String -Pattern 'msix_version: 1\.0\.4\.0' -Quiet)) { throw 'Parar: sprint-4 no trae msix_version: 1.0.4.0 en pubspec.yaml' }
git diff --quiet 1323cdc origin/sprint-4 -- lib test integration_test tool android windows web assets pubspec.lock firebase.json
if ($LASTEXITCODE -ne 0) { throw 'Parar: sprint-4 trae cambios de codigo posteriores a 1323cdc que GLM no acepto; avisar' }
git merge --no-ff --no-commit origin/sprint-4
if ($LASTEXITCODE -ne 0) { throw 'Parar: la mezcla no salio limpia; no resolver nada y avisar' }
git commit -m "Sprint 4: la 1.0.4, mezcla de sprint-4 a master"
if ($LASTEXITCODE -ne 0) { throw 'Parar: el commit de la mezcla no salio' }
git tag -a v1.0.4 -m "BayStream 1.0.4, T-120 completo y T-147 entrega 3: filtros y buscador de la Lista, salto desde Estadisticas, ampliacion de perfil del piloto 5 y bloqueo de solo consulta en operacion cerrada (Sprint 4)"
if ($LASTEXITCODE -ne 0) { throw 'Parar: la etiqueta v1.0.4 no salio; avisar antes de subir nada' }
git push origin master
if ($LASTEXITCODE -ne 0) { throw 'Parar: master no subio; revisar la red y repetir solo los dos git push' }
git push origin v1.0.4
if ($LASTEXITCODE -ne 0) { throw 'Parar: la etiqueta no subio; repetir solo git push origin v1.0.4' }
Anotar "1 Mezcla: master en $(git rev-parse --short HEAD), con la etiqueta v1.0.4"
git log --oneline -1
}
```

Las comprobaciones del principio detienen el bloque si la carpeta no está en `master`, si
`master` no está en `0a843d2`, si en GitHub `sprint-4` no contiene `1323cdc`, si falta alguno de
los cuatro informes de aceptación de GLM, si `pubspec.yaml` no dice `1.0.4+13` y `1.0.4.0`, o si
hay cambios de código posteriores a `1323cdc`: desde `1323cdc` solo pueden cambiar `pubspec.yaml`
y `docs/`. La mezcla se detiene antes del commit («stopped before committing as requested»): es
lo esperado, y el `git commit` la cierra. La última línea tiene que mostrar «Sprint 4: la 1.0.4,
mezcla de sprint-4 a master». `v1.0.3` sigue en Git para volver (9).

---

## 2. Apartar `build` y limpiar (desde esa carpeta, ya en `v1.0.4`)

`flutter clean` borra toda la carpeta `build\`, y ahí vive lo que se publicó el 29-nov: la MSIX
1.0.3.0, el asistente 1.0.3.12, la Web 1.0.3 y el `.zip` del SDK de C++ de Firebase. Por eso la
carpeta entera se renombra a `C:\Proyectos\baystream-publicaciones\build-1.0.3`, que es
instantáneo y no pierde nada, y después se limpia. Queda al lado de `build-hasta-1.0.0`,
`build-1.0.1` y `build-1.0.2`, que no se tocan. Ningún editor ni otra terminal tiene abierta esa
carpeta.

```powershell
& {
$registro = 'C:\Proyectos\baystream-rediseno\build\t148\publicacion-1.0.4\registro.txt'
New-Item -ItemType Directory -Force -Path (Split-Path -Parent $registro) | Out-Null
function Anotar([string]$texto) { $linea = "$(Get-Date -Format 'yyyy-MM-dd HH:mm:ss')  $texto"; Add-Content -LiteralPath $registro -Value $linea -Encoding UTF8; $linea }
foreach ($herramienta in 'git', 'flutter') { if (-not (Get-Command $herramienta -ErrorAction SilentlyContinue)) { throw "Parar: no esta $herramienta en el PATH de esta terminal" } }
Set-Location -LiteralPath C:\Proyectos\proyecto-baystream
if (Get-Process -Name baystream -ErrorAction SilentlyContinue) { throw 'Parar: cierra BayStream antes de seguir' }
if ((git describe --tags --exact-match HEAD 2>$null) -ne 'v1.0.4') { throw 'Parar: la carpeta no esta en v1.0.4; primero la mezcla (1)' }
if ($env:FIREBASE_CPP_SDK_DIR) { throw 'Parar: la variable FIREBASE_CPP_SDK_DIR tiene valor y CMake usaria ese SDK; avisar' }
if ((Get-PSDrive -Name C).Free -lt 20000000000) { throw 'Parar: quedan menos de 20 GB libres en C:' }
$publicaciones = 'C:\Proyectos\baystream-publicaciones'
$apartado = Join-Path $publicaciones 'build-1.0.3'
if (Test-Path -LiteralPath $apartado) {
  if (Test-Path -LiteralPath build) { throw 'Parar: este bloque ya corrio: hay un build apartado y otro nuevo. No se repite; seguir con Android (3)' }
  "build ya estaba apartado en $apartado. Sigo con las comprobaciones"
} else {
  if (-not (Test-Path -LiteralPath build)) { throw 'Parar: no hay carpeta build que apartar; avisar' }
  New-Item -ItemType Directory -Force -Path $publicaciones | Out-Null
  try { [IO.Directory]::Move('C:\Proyectos\proyecto-baystream\build', $apartado) } catch { throw "Parar: no se pudo apartar build ($($_.Exception.Message)). No se movio nada: cerrar lo que la tenga abierta (el Explorador, un editor, otra terminal) y repetir" }
}
$msix = Join-Path $apartado 't93\BayStream_1.0.3.0.msix'
if (-not (Test-Path -LiteralPath $msix)) { throw "Parar: falta $msix, la MSIX de la vuelta atras" }
if ((Get-FileHash -LiteralPath $msix -Algorithm SHA256).Hash -ne 'F1F6941B1412F81671856973AED401751D3569D3230CB6ADAF2C2596F4D8BF98') { throw 'Parar: el BayStream_1.0.3.0.msix apartado no tiene la huella anotada; avisar' }
$zip = Join-Path $apartado 'windows\x64\firebase_cpp_sdk_windows_13.13.1.zip'
$huellaZip = '061508DE65535EF11E47DD7D0F1DE5780AED58D19865B71504F70F66FD3F9954'
if (-not (Test-Path -LiteralPath $zip)) { throw "Parar: falta $zip; avisar" }
if ((Get-FileHash -LiteralPath $zip -Algorithm SHA256).Hash -ne $huellaZip) { throw 'Parar: el .zip del SDK de C++ no tiene la huella anotada; no se copia. Avisar' }
flutter clean
if ($LASTEXITCODE -ne 0) { throw 'Parar: flutter clean fallo' }
New-Item -ItemType Directory -Force -Path build\windows\x64 | Out-Null
Copy-Item -LiteralPath $zip -Destination build\windows\x64
if ((Get-FileHash -LiteralPath build\windows\x64\firebase_cpp_sdk_windows_13.13.1.zip -Algorithm SHA256).Hash -ne $huellaZip) { throw 'Parar: la copia del .zip no salio igual; borrarla y avisar' }
Anotar "2 build apartado en $apartado, con la MSIX 1.0.3.0 en su huella; flutter clean; el .zip del SDK 13.13.1, copiado"
}
```

Lo que deja:
- `C:\Proyectos\baystream-publicaciones\build-1.0.3\`: el `build\` de la 1.0.3, entero. En su
  `t93\` está `BayStream_1.0.3.0.msix` (`F1F6941B…`), para volver (9), y en su `web\`, la Web
  1.0.3 publicada;
- un `build\` nuevo, solo con el `.zip` del SDK de C++ 13.13.1 (`061508DE…`). Con él, la
  compilación de Windows no baja los 920 MB otra vez; los extrae, que son 8.5 GB. `extracted` no
  se copia nunca: es la trampa de la 10.99.

---

## 3. Android, primero (prueba interna de Play)

Va primero porque Play tarda en procesar el paquete; mientras tanto se hace Windows.

```powershell
& {
$registro = 'C:\Proyectos\baystream-rediseno\build\t148\publicacion-1.0.4\registro.txt'
New-Item -ItemType Directory -Force -Path (Split-Path -Parent $registro) | Out-Null
function Anotar([string]$texto) { $linea = "$(Get-Date -Format 'yyyy-MM-dd HH:mm:ss')  $texto"; Add-Content -LiteralPath $registro -Value $linea -Encoding UTF8; $linea }
foreach ($herramienta in 'git', 'flutter') { if (-not (Get-Command $herramienta -ErrorAction SilentlyContinue)) { throw "Parar: no esta $herramienta en el PATH de esta terminal" } }
Set-Location -LiteralPath C:\Proyectos\proyecto-baystream
if ((git describe --tags --exact-match HEAD 2>$null) -ne 'v1.0.4') { throw 'Parar: la carpeta no esta en v1.0.4' }
if (-not (Test-Path -LiteralPath android\key.properties)) { throw 'Parar: falta android\key.properties; el AAB saldria con la firma de depuracion' }
flutter build appbundle --release --build-name=1.0.4 --build-number=13 --dart-define-from-file=C:\Proyectos\baystream-privado\firebase-prod.json
if ($LASTEXITCODE -ne 0) { throw 'Parar: el AAB no salio; no subir nada' }
$aab = 'C:\Proyectos\proyecto-baystream\build\app\outputs\bundle\release\app-release.aab'
if (-not (Test-Path -LiteralPath $aab)) { throw "Parar: no esta $aab" }
$bytes = (Get-Item -LiteralPath $aab).Length
$huella = (Get-FileHash -LiteralPath $aab -Algorithm SHA256).Hash
Anotar "3 AAB 1.0.4 (13): $bytes bytes, SHA-256 $huella"
}
```

Sin `--no-pub` (10.86). Firma con la clave de subida de `android\key.properties` (T-49), que
está en esa carpeta y fuera de Git; el bloque solo comprueba que el archivo existe. Después:

1. Play Console → BayStream → **Prueba interna** → crear una versión → subir
   `build\app\outputs\bundle\release\app-release.aab`. Play tiene que decir **13 (1.0.4)**.
   Producción queda fuera.
2. Las novedades de la versión:

   ```
   BayStream 1.0.4
   - Filtros cruzados en la Lista por naviera, puerto de destino y carga especial.
   - Buscador con términos reefer, imo y oog, y salto directo desde Estadísticas a la Lista.
   - Lista de contenedores más liviana al desplazarse.
   - El perfil del buque se amplía al abrir planes de carga en Carga/Orden y en el muelle sin bucle.
   - Las operaciones cerradas quedan en modo de solo consulta al tocar celdas o controles.
   - Diálogo legible por rol al rechazar un cambio sobre una operación ya cerrada, con acceso directo a Nube y cuenta.
   ```
3. Guardar, revisar e iniciar el lanzamiento en la prueba interna. Play volverá a avisar que
   deja fuera los equipos sin micrófono: el Honor lo tiene.
4. Seguir con Windows. El Honor se actualiza en 6. **Al Honor nunca se le manda una compilación
   local:** ni `flutter run`, ni `flutter install`, ni `adb install` (10.96).

---

## 4. Windows

Una sola compilación Release, y de ella salen los dos paquetes: la MSIX 1.0.4.0 (4.1) y el
asistente 1.0.4.13 (4.2). La laptop de Carlos tiene la MSIX 1.0.3.0 y se actualiza con la MSIX
(4.3).

### 4.1 La Release y la MSIX

```powershell
& {
$registro = 'C:\Proyectos\baystream-rediseno\build\t148\publicacion-1.0.4\registro.txt'
New-Item -ItemType Directory -Force -Path (Split-Path -Parent $registro) | Out-Null
function Anotar([string]$texto) { $linea = "$(Get-Date -Format 'yyyy-MM-dd HH:mm:ss')  $texto"; Add-Content -LiteralPath $registro -Value $linea -Encoding UTF8; $linea }
foreach ($herramienta in 'git', 'flutter', 'dart') { if (-not (Get-Command $herramienta -ErrorAction SilentlyContinue)) { throw "Parar: no esta $herramienta en el PATH de esta terminal" } }
Set-Location -LiteralPath C:\Proyectos\proyecto-baystream
if ((git describe --tags --exact-match HEAD 2>$null) -ne 'v1.0.4') { throw 'Parar: la carpeta no esta en v1.0.4' }
if ($env:FIREBASE_CPP_SDK_DIR) { throw 'Parar: la variable FIREBASE_CPP_SDK_DIR tiene valor y CMake usaria ese SDK; avisar' }
$h = @(Get-ChildItem Cert:\CurrentUser\My | Where-Object Subject -eq 'CN=BayStream')
if ($h.Count -ne 1) { throw "Parar: hay $($h.Count) certificados CN=BayStream y tiene que haber 1" }
powershell -NoProfile -ExecutionPolicy Bypass -File tool\t93_msix.ps1 -Huella $h[0].Thumbprint -Version 1.0.4.0
if ($LASTEXITCODE -ne 0) { throw 'Parar: el MSIX no salio o no paso la verificacion; no se instalo nada' }
$exe = 'C:\Proyectos\proyecto-baystream\build\windows\x64\runner\Release\baystream.exe'
$v = [Diagnostics.FileVersionInfo]::GetVersionInfo($exe)
$numero = '{0}.{1}.{2}.{3}' -f $v.FileMajorPart, $v.FileMinorPart, $v.FileBuildPart, $v.FilePrivatePart
if ($numero -ne '1.0.4.13' -or $v.ProductVersion -ne '1.0.4+13') { throw "Parar: el .exe dice $numero y $($v.ProductVersion), y tiene que decir 1.0.4.13 y 1.0.4+13" }
$texto = [Text.Encoding]::GetEncoding(28591).GetString([IO.File]::ReadAllBytes($exe))
$sdk = @([regex]::Matches($texto, 'Firebase C\+\+ (\d+\.\d+\.\d+)') | ForEach-Object { $_.Groups[1].Value } | Sort-Object -Unique)
if ($sdk.Count -ne 1 -or $sdk[0] -ne '13.13.1') { throw "Parar: el .exe enlaza Firebase C++ '$($sdk -join ', ')' y tiene que ser solo el 13.13.1 (10.99)" }
$msix = 'C:\Proyectos\proyecto-baystream\build\t93\BayStream_1.0.4.0.msix'
$bytes = (Get-Item -LiteralPath $msix).Length
$huella = (Get-FileHash -LiteralPath $msix -Algorithm SHA256).Hash
Anotar "4.1 Release 1.0.4.13 (1.0.4+13) con Firebase C++ 13.13.1. MSIX 1.0.4.0: $bytes bytes, SHA-256 $huella"
}
```

El script de T-93 corre `flutter pub get`, comprueba el SDK de C++ («no hay extracted. La
compilacion extrae el 13.13.1.»), compila Release con la configuración privada (`-Opciones`
apunta a `C:\Proyectos\baystream-privado\firebase-prod.json` por omisión, sin abrirla) y
termina verificando la firma `Valid`, la huella del certificado y el `.sha256`.
**`-Version` va siempre:** el valor por omisión del script sigue siendo `1.0.0.0` (O-146-2).
Después, el bloque mira dentro del `.exe`: la versión `1.0.4.13` y `1.0.4+13`, y una sola
`Firebase C++ 13.13.1` (O-137-2). Queda `build\t93\BayStream_1.0.4.0.msix` con su `.sha256`.

### 4.2 El asistente 1.0.4.13, de la misma Release

Sin compilar otra vez. Si se detiene, dice por qué, y la MSIX no depende de él.

```powershell
& {
$registro = 'C:\Proyectos\baystream-rediseno\build\t148\publicacion-1.0.4\registro.txt'
New-Item -ItemType Directory -Force -Path (Split-Path -Parent $registro) | Out-Null
function Anotar([string]$texto) { $linea = "$(Get-Date -Format 'yyyy-MM-dd HH:mm:ss')  $texto"; Add-Content -LiteralPath $registro -Value $linea -Encoding UTF8; $linea }
foreach ($herramienta in 'git', 'dart') { if (-not (Get-Command $herramienta -ErrorAction SilentlyContinue)) { throw "Parar: no esta $herramienta en el PATH de esta terminal" } }
Set-Location -LiteralPath C:\Proyectos\proyecto-baystream
if ((git describe --tags --exact-match HEAD 2>$null) -ne 'v1.0.4') { throw 'Parar: la carpeta no esta en v1.0.4' }
dart run tool/t137_instalador.dart --origen C:\Proyectos\proyecto-baystream --variante produccion --salida build/t137/v1.0.4
if ($LASTEXITCODE -ne 0) { throw 'Parar: el asistente no se armo. La MSIX no depende de el: avisar con el mensaje y seguir con 4.3' }
$base = 'C:\Proyectos\proyecto-baystream\build\t137\v1.0.4\BayStream_Setup_1.0.4.13'
$partes = '.exe', '.exe.sha256', '.manifiesto.json', '.inno-manifiesto.txt'
foreach ($parte in $partes) { if (-not (Test-Path -LiteralPath ($base + $parte))) { throw "Parar: falta ${base}${parte}" } }
$m = Get-Content -LiteralPath ($base + '.manifiesto.json') -Raw -Encoding UTF8 | ConvertFrom-Json
if ($m.variante -ne 'produccion' -or $m.publicable -ne $true) { throw 'Parar: el manifiesto no es de produccion' }
if ($m.version -ne '1.0.4.13') { throw "Parar: el manifiesto dice la version $($m.version)" }
if ($m.metadatos.firebaseCppExe -ne '13.13.1') { throw "Parar: el manifiesto dice Firebase C++ $($m.metadatos.firebaseCppExe) dentro del .exe" }
$excluidos = @($m.excluidos).Count
if ($excluidos -ne 5) { throw "Parar: hay $excluidos excluidos y tienen que ser 5" }
$avisos = @($m.avisos)
if ($avisos.Count -ne 0) { throw "Parar: el armado dejo avisos y no se reparte: $($avisos -join ' / ')" }
$huella = (Get-FileHash -LiteralPath ($base + '.exe') -Algorithm SHA256).Hash
if ($huella -ne ([string]$m.instalador.sha256).ToUpperInvariant()) { throw 'Parar: el instalador no coincide con su manifiesto' }
$destino = 'C:\Users\Public\BayStream-1.0.4'
New-Item -ItemType Directory -Force -Path $destino | Out-Null
foreach ($parte in $partes) { Copy-Item -LiteralPath ($base + $parte) -Destination $destino -Force }
if ((Get-FileHash -LiteralPath (Join-Path $destino 'BayStream_Setup_1.0.4.13.exe') -Algorithm SHA256).Hash -ne $huella) { throw 'Parar: la copia en Public no salio igual' }
$bytes = (Get-Item -LiteralPath ($base + '.exe')).Length
$carga = @($m.archivos).Count
Anotar "4.2 Asistente 1.0.4.13: $bytes bytes, SHA-256 $huella. Carga de $carga archivos (se esperan 24), 5 excluidos, sin avisos. Copiado a $destino"
}
```

El asistente queda en `C:\Users\Public\BayStream-1.0.4\`, con su `.sha256` y sus dos
manifiestos. **No se reparte hasta que pase 7.**

### 4.3 La copia de los datos y la MSIX en la laptop

Con BayStream cerrada. Verifica el paquete, copia las dos carpetas de datos y solo entonces
instala; si algo falla antes, no toca nada.

```powershell
& {
$registro = 'C:\Proyectos\baystream-rediseno\build\t148\publicacion-1.0.4\registro.txt'
New-Item -ItemType Directory -Force -Path (Split-Path -Parent $registro) | Out-Null
function Anotar([string]$texto) { $linea = "$(Get-Date -Format 'yyyy-MM-dd HH:mm:ss')  $texto"; Add-Content -LiteralPath $registro -Value $linea -Encoding UTF8; $linea }
if (-not (Get-Command robocopy -ErrorAction SilentlyContinue)) { throw 'Parar: no esta robocopy en el PATH de esta terminal' }
Set-Location -LiteralPath C:\Proyectos\proyecto-baystream
if (Get-Process -Name baystream -ErrorAction SilentlyContinue) { throw 'Parar: cierra BayStream antes de seguir' }
$h = @(Get-ChildItem Cert:\CurrentUser\My | Where-Object Subject -eq 'CN=BayStream')
if ($h.Count -ne 1) { throw "Parar: hay $($h.Count) certificados CN=BayStream y tiene que haber 1" }
$msix = 'C:\Proyectos\proyecto-baystream\build\t93\BayStream_1.0.4.0.msix'
powershell -NoProfile -ExecutionPolicy Bypass -File tool\t93_msix.ps1 -Huella $h[0].Thumbprint -Verificar $msix
if ($LASTEXITCODE -ne 0) { throw 'Parar: la MSIX 1.0.4.0 no pasa la verificacion; no se instalo nada' }
$app = @(Get-AppxPackage | Where-Object Name -like '*baystream*')
if ($app.Count -ne 1) { throw "Parar: hay $($app.Count) paquetes de BayStream instalados y tiene que haber 1" }
$instalada = [version]$app[0].Version
if ($instalada -ne [version]'1.0.3.0') { throw "Parar: la instalada es la $instalada y no la 1.0.3.0; avisar" }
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
Anotar "4.3 Copia de los datos en $respaldo ($copiadas carpetas). Se instala la 1.0.4.0 encima de la $instalada"
try { Add-AppxPackage -Path $msix -ErrorAction Stop } catch { throw "Parar: no se instalo la 1.0.4.0 ($_); la $instalada sigue instalada" }
$ahora = @(Get-AppxPackage | Where-Object Name -like '*baystream*')
Anotar "4.3 Instalada: $($ahora[0].Name) $($ahora[0].Version)"
}
```

La última línea tiene que mostrar la 1.0.4.0. La copia queda en
`C:\Proyectos\respaldo-almacen-<fecha>\`, con `fuera\` y `paquete\`.

### 4.4 La sesión de oficina

Abrir BayStream desde Inicio:
- Configuración → Aplicaciones dice **BayStream 1.0.4.0**;
- la app abre con los datos de siempre: los mismos viajes en «Recientes en este dispositivo» y
  los mismos perfiles;
- «Nube y cuenta» dice el nombre, «Oficina» y **«Cuenta autorizada»**, sin volver a iniciar
  sesión.

Si pide iniciar sesión, se inicia y se anota. Si faltan viajes o perfiles, parar y avisar: la
copia de 4.3 los tiene.

---

## 5. La Web, al final (Hosting)

### 5.1 Compilar, comprobar y publicar

```powershell
& {
$registro = 'C:\Proyectos\baystream-rediseno\build\t148\publicacion-1.0.4\registro.txt'
New-Item -ItemType Directory -Force -Path (Split-Path -Parent $registro) | Out-Null
function Anotar([string]$texto) { $linea = "$(Get-Date -Format 'yyyy-MM-dd HH:mm:ss')  $texto"; Add-Content -LiteralPath $registro -Value $linea -Encoding UTF8; $linea }
foreach ($herramienta in 'git', 'flutter', 'dart', 'firebase') { if (-not (Get-Command $herramienta -ErrorAction SilentlyContinue)) { throw "Parar: no esta $herramienta en el PATH de esta terminal" } }
Set-Location -LiteralPath C:\Proyectos\proyecto-baystream
if ((git describe --tags --exact-match HEAD 2>$null) -ne 'v1.0.4') { throw 'No publicar: la carpeta no esta en v1.0.4' }
$publico = (Get-Content -LiteralPath firebase.json -Raw | ConvertFrom-Json).hosting.public
if ($publico -ne 'build/web') { throw "No publicar: firebase.json publica '$publico' y tiene que ser build/web" }
$destino = 'C:\Proyectos\proyecto-baystream\build\web'
if (Test-Path -LiteralPath $destino) { Remove-Item -LiteralPath $destino -Recurse -Force }
flutter build web --release --output=build/web --build-name=1.0.4 --build-number=13 --dart-define-from-file=C:\Proyectos\baystream-privado\firebase-prod.json
if ($LASTEXITCODE -ne 0) { throw 'No publicar: build fallido' }
if (-not (Select-String -LiteralPath build\web\main.dart.js -Pattern 'flutter-fire-auth' -SimpleMatch -Quiet)) { throw 'No publicar: la Web salio sin Firebase Auth' }
$ver = Get-Content -LiteralPath build\web\version.json -Raw | ConvertFrom-Json
if ($ver.version -ne '1.0.4' -or [string]$ver.build_number -ne '13') { throw "No publicar: version.json dice $($ver.version) ($($ver.build_number))" }
$sdkWeb = @(Get-ChildItem -LiteralPath build\web\vendor\firebase -Directory | ForEach-Object { $_.Name })
if ($sdkWeb.Count -ne 1 -or $sdkWeb[0] -ne '12.19.0') { throw "No publicar: en vendor\firebase hay '$($sdkWeb -join ', ')' y tiene que estar solo la 12.19.0" }
dart run tool/t92_verify.dart build/web
if ($LASTEXITCODE -ne 0) { throw 'No publicar: verificacion fallida' }
foreach ($archivo in 'version.json', 'main.dart.js', 'flutter_bootstrap.js') {
  $huella = (Get-FileHash -LiteralPath (Join-Path $destino $archivo) -Algorithm SHA256).Hash
  Anotar "5.1 Web 1.0.4 (13), antes de publicar: $archivo $huella"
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
$registro = 'C:\Proyectos\baystream-rediseno\build\t148\publicacion-1.0.4\registro.txt'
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
if ($vivo.version -ne '1.0.4' -or [string]$vivo.build_number -ne '13') { throw "Parar: en vivo, version.json dice $($vivo.version) ($($vivo.build_number))" }
Anotar "5.2 En vivo, version.json dice $($vivo.version) ($($vivo.build_number))"
}
```

Después, en una ventana de incógnito de Chrome, `https://baystream-app.web.app`: iniciar sesión
con la cuenta de oficina y ver «Cuenta autorizada». Quien ya visitó el sitio puede ver una vez
la versión anterior por el *service worker*: recargar.

---

## 6. El iPhone, el Honor y la prueba corta

**El iPhone** usa la Web. En Safari, `https://baystream-app.web.app/version.json` tiene que
decir `"version":"1.0.4","build_number":"13"`; si dice 1.0.3, recargar la app, o cerrarla y
abrirla, hasta que cambie. La sesión sigue iniciada.

**El Honor.** Actualizar por el enlace de la prueba interna, o en Play Store → BayStream →
«Actualizar». En Ajustes → Aplicaciones → BayStream, la versión es la **1.0.4**. La sesión de
muelle sigue iniciada, con «Cuenta autorizada».

**La prueba corta, contra Firebase de verdad, con el caso A09** (`CORPUS_A09.edi` y
`LISTADO_A09.xlsx`, BUQUE HOTEL · VIAJE009A · GTSTC). La laptop va con la MSIX 1.0.4.0 y la
sesión de oficina; el iPhone, con la Web 1.0.4; el Honor, con la 1.0.4 de Play. **Los tres ya en
la 1.0.4 antes de empezar.**

| Paso | Dónde | Qué hacer | Lo que se tiene que ver |
|---|---|---|---|
| 1 | Laptop | Abrir BUQUE HOTEL · VIAJE009A (cerrada) → tocar una celda en Carga o Descarga | Bloqueo de solo consulta: no registra ni modifica nada, y muestra el aviso de operación cerrada |
| 2 | Laptop | Con esa operación cerrada abierta, intentar abrir otro BAPLIE de esa misma escala | Sale el diálogo **«Operación ya cerrada»** con el texto de oficina y el botón **«Ir a Nube y cuenta»**; al pulsarlo, navega a «Nube y cuenta» |
| 3 | Laptop | En «Nube y cuenta» → «Empezar una operación nueva» → «Empezar» → «Publicar operación» | «Operación publicada.»; la cabecera pasa a «Publicada» |
| 4 | Laptop | Ir a **Estadísticas** → tocar una barra de naviera, puerto de destino o carga especial | Salta directo a la **Lista** con ese filtro ya aplicado y las cuentas coherentes |
| 5 | Laptop | En la **Lista**, combinar filtros (naviera + destino + carga especial) y limpiar | Las cuentas se actualizan al cruzar filtros y la Lista se desplaza fluida |
| 6 | Laptop | Abrir el **Buscador** y probar `reefer`, `imo` y `oog` | Devuelve únicamente los contenedores de cada tipo de carga especial (o 0 si el plano no trae de ese tipo) |
| 7 | iPhone y Honor | «Nube y cuenta» → «Operaciones abiertas en la nube» → «Unirse» a BUQUE HOTEL → abrir su plano → «Carga» | Abre el plano en Carga sin bucle ni aviso de perfil faltante; comprobar el buscador (`reefer`/`imo`/`oog`) y la Lista en teléfono |
| 8 | Laptop | «Nube y cuenta» → «Cerrar operación» → confirmar | «Operación cerrada.»; la cabecera pasa a «Cerrada». En el iPhone y en el Honor llega el aviso de cierre |
| 9 | iPhone o Honor | Con la operación ya cerrada, tocar una celda en Carga o Descarga | Bloqueo de solo consulta: no registra y muestra el aviso de solo consulta (detalle, avance, estadísticas y búsqueda siguen funcionando) |

**Si falla:** anotar el paso, el dispositivo y el texto exacto, y avisar a Yov antes de seguir.

---

## 7. El asistente, en «BayStream Prueba»

Es la condición del asistente, no de toda la versión (10.138, decisión 5). En la cuenta estándar
«BayStream Prueba», sin la MSIX:

1. Configuración → Aplicaciones dice «BayStream · 1.0.3.12» (o «BayStream · 1.0.2.11» si aún no
   se pasó la 1.0.3 ahí).
2. Abrir `C:\Users\Public\BayStream-1.0.4\BayStream_Setup_1.0.4.13.exe` e instalarlo
   **encima**. «Qué se instala» dice 1.0.4.13. Si Windows pregunta si instalar en una carpeta que
   ya existe, sí.
3. Aplicaciones dice «BayStream · 1.0.4.13».
4. Abrir BayStream desde Inicio: abre, sin sesión.

Si pasa, el asistente se puede repartir con su `.sha256` y su manifiesto. Si no, se anota qué
salió y el asistente no se reparte; Android, la Web y la MSIX no dependen de él.

---

## 8. Al terminar

### 8.1 Lo que hace Yov

Carlos le dice a Yov que está publicada y cuenta lo que no salió como dice la lista. Yov:
1. lee el registro y coteja la Web en vivo con sus tres huellas;
2. anota la publicación en la decisión siguiente de `SPRINT-4.md`: el AAB, las huellas de la
   MSIX, del asistente y de la Web, las horas y la prueba corta;
3. pone el tablero al día.

Lo que se queda en el disco: `C:\Proyectos\baystream-publicaciones\` (`build-hasta-1.0.0`,
`build-1.0.1`, `build-1.0.2` y `build-1.0.3`, con las MSIX de la vuelta atrás) y la copia de los
datos de 4.3. No se borran.

### 8.2 `sprint-4` al día (desde `C:\Proyectos\baystream-rediseno`)

Con la 1.0.4 publicada, `master` (`v1.0.4`) se mezcla de vuelta en `sprint-4` para que el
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
if ((git describe --tags --exact-match origin/master 2>$null) -ne 'v1.0.4') { throw 'Parar: en GitHub, master no esta en v1.0.4' }
git merge --no-ff --no-commit origin/master
if ($LASTEXITCODE -ne 0) { throw 'Parar: la mezcla no salio limpia; no resolver nada y avisar' }
git commit -m "Sprint 4: mezcla de master a sprint-4, con la 1.0.4"
if ($LASTEXITCODE -ne 0) { throw 'Parar: el commit de la mezcla no salio' }
git push origin sprint-4
if ($LASTEXITCODE -ne 0) { throw 'Parar: sprint-4 no subio; repetir solo git push origin sprint-4' }
git log --oneline -1
}
```

La última línea tiene que mostrar «Sprint 4: mezcla de master a sprint-4, con la 1.0.4».

---

## 9. Volver a la 1.0.3

Cliente por cliente, solo en el que falle, y siempre desde `C:\Proyectos\proyecto-baystream`.
La 1.0.3 es `v1.0.3` (`0a843d2`).

- **Android.** Play no deja bajar de versión, así que se sube el código de la 1.0.3 con un
  número mayor: con `git checkout v1.0.3`,

  ```powershell
  flutter build appbundle --release --build-name=1.0.3 --build-number=14 --dart-define-from-file=C:\Proyectos\baystream-privado\firebase-prod.json
  ```

  y ese AAB, a la prueba interna. Después, `git checkout master`. Desde ahí, la siguiente
  versión de Android lleva el `versionCode` 15 o más.
- **Windows, la MSIX.** La 1.0.3.0 es menor que la 1.0.4.0. El bloque copia primero las dos
  carpetas de datos y después instala la 1.0.3.0 encima, sin desinstalar, con
  `-ForceUpdateFromAnyVersion`:

  ```powershell
  & {
  $registro = 'C:\Proyectos\baystream-rediseno\build\t148\publicacion-1.0.4\registro.txt'
  New-Item -ItemType Directory -Force -Path (Split-Path -Parent $registro) | Out-Null
  function Anotar([string]$texto) { $linea = "$(Get-Date -Format 'yyyy-MM-dd HH:mm:ss')  $texto"; Add-Content -LiteralPath $registro -Value $linea -Encoding UTF8; $linea }
  if (-not (Get-Command robocopy -ErrorAction SilentlyContinue)) { throw 'Parar: no esta robocopy en el PATH de esta terminal' }
  if (Get-Process -Name baystream -ErrorAction SilentlyContinue) { throw 'Parar: cierra BayStream antes de seguir' }
  $msix = 'C:\Proyectos\baystream-publicaciones\build-1.0.3\t93\BayStream_1.0.3.0.msix'
  if (-not (Test-Path -LiteralPath $msix)) { throw "Parar: falta $msix" }
  if ((Get-FileHash -LiteralPath $msix -Algorithm SHA256).Hash -ne 'F1F6941B1412F81671856973AED401751D3569D3230CB6ADAF2C2596F4D8BF98') { throw 'Parar: la MSIX 1.0.3.0 no tiene la huella anotada' }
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
  Anotar "9 Vuelta de la MSIX: copia de los datos en $respaldo ($copiadas carpetas). Se instala la 1.0.3.0 encima de la $instalada"
  try { Add-AppxPackage -Path $msix -ForceUpdateFromAnyVersion -ErrorAction Stop } catch { throw "Parar: no se instalo la 1.0.3.0 ($_); la $instalada sigue instalada. No desinstalar: avisar" }
  $ahora = @(Get-AppxPackage | Where-Object Name -like '*baystream*')
  Anotar "9 Vuelta de la MSIX, instalada: $($ahora[0].Name) $($ahora[0].Version)"
  }
  ```

  Si ese bloque no instala, **no se desinstala la MSIX por cuenta propia:** desinstalar borra
  los datos que viven dentro del paquete (10.144). Se hace con Yov, con la copia a la vista.
  Para volver después a la 1.0.4.0, se instala encima, como en 4.3.
- **Windows, el asistente.** Desinstalar, que conserva los datos, e instalar el 1.0.3.12:
  `C:\Users\Public\BayStream-1.0.3\BayStream_Setup_1.0.3.12.exe`
  (`CE3F2D512C0A874C2B98F97B469BEDF60CD9AE991A3DB909BD22B15A6AD5DCDF`).
- **La Web.** En la consola de Firebase, Hosting → el historial de versiones → **la del 29-nov,
  12:37**, que es la 1.0.3, y la opción de volver a esa versión (*Rollback*). Hay además una
  copia de esa Web en `C:\Proyectos\baystream-publicaciones\build-1.0.3\web\`.
- `git checkout v1.0.3` deja la carpeta en la etiqueta, sin rama («detached HEAD»): es lo
  esperado. No se hace ningún commit ahí.

---

## Lo que esta lista no cubre

- **Pasar la laptop de la MSIX al asistente.** Sigue como un paso aparte, con su propia copia y
  su propia prueba (10.144).
- **Producción en Play.** Android sigue en la prueba interna.
- **Otras PC con la MSIX.** Reciben `BayStream_1.0.4.0.msix` y su `.sha256`, y la instalan
  encima; quien no tiene el certificado importado usa el asistente.
- **Las cuatro observaciones P3 de T-147 entrega 3 (T147-E3-01 a 04) y las de T-120.** Quedan
  anotadas en `SPRINT-4.md` para iteraciones posteriores; ninguna bloquea la publicación.

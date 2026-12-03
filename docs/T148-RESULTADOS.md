# T-148 · Candidata `1.0.4+13` y lista de publicación — Resultados

Fecha: 2026-12-02  
Rama: `sprint-4` (`C:\Proyectos\baystream-rediseno`)

## Paso 0 · Estado inicial y verificaciones

- **`<BASE>`:** `f3135bf` (`Sprint 4: decision 10.178, entrega 3 de T-147 aceptada por GLM; piso 2601 y 4 observaciones P3`).
- **Último commit de código aceptado:** `1323cdc` (`Sprint 4: T-147 entrega 3, piloto 5, O-147-13, O-147-12 y detalles de 10.165`).
- **SHA-256 de `pubspec.lock` (antes y después):**
  `b035f52ca15ce01e51574810660a7a97c8789e483546d7caf7ae5aec0962bcbd` (sin cambios).
- **Verificación de rutas `origin/master..HEAD`:** 79 rutas (raíz `AGENTS.md`, `CLAUDE.md`, `DESIGN.md`, `SPRINT-4.md`; solo archivos `.md` bajo `docs/`; más `lib/`, `test/` y `tool/`). Ninguna ruta es `.docx` ni `.pdf`, por lo que no hay choque con los documentos modificados de Carlos en `docs/`.

## Cambio en `pubspec.yaml`

Solo dos líneas modificadas (conservando fin de línea original; `pubspec.lock` sin cambios):

```diff
--- a/pubspec.yaml
+++ b/pubspec.yaml
@@ -1,7 +1,7 @@
 name: baystream
 description: Aplicación de gestión de carga marítima - Parser BAPLIE 2.2.1
 publish_to: 'none'
-version: 1.0.3+12
+version: 1.0.4+13
@@ -125,7 +125,7 @@ msix_config:
   identity_name: gt.cmartinez.baystream
   # Exactamente el sujeto del certificado autofirmado de Carlos.
   publisher: CN=BayStream
-  msix_version: 1.0.3.0
+  msix_version: 1.0.4.0
```

## Validaciones ejecutadas

Evidencia archivada fuera de Git en `build/t148/`:

| Validación | Resultado | Evidencia |
|---|---|---|
| Parser real de PowerShell sobre `docs/piloto/PUBLICACION-1.0.4.md` | **13/13 bloques OK (0 errores de sintaxis)** | `build/t148/ps-parser.txt` |
| `flutter test --no-pub test/t93_msix_config_test.dart` | **`+6: All tests passed!`** | `build/t148/t93-test.txt` |
| `flutter analyze --no-pub` | **`No issues found! (ran in 43.3s)`** | `build/t148/analyze.txt` |
| `flutter test --no-pub` (suite completa, una sola corrida) | **`+2601: All tests passed!`** (sin omitidas ni fallidas, 02:04) | `build/t148/suite.txt` |
| SHA-256 de `pubspec.lock` al finalizar | `b035f52ca15ce01e51574810660a7a97c8789e483546d7caf7ae5aec0962bcbd` (idéntico) | Verificado en terminal |

## Archivos tocados en el repositorio (3 exactos)

1. `pubspec.yaml` (modificado — solo `version` y `msix_version`)
2. `docs/piloto/PUBLICACION-1.0.4.md` (nuevo)
3. `docs/T148-RESULTADOS.md` (nuevo)

## Bloque de Git para Carlos

```powershell
Set-Location -LiteralPath C:\Proyectos\baystream-rediseno
git add pubspec.yaml
git add docs/piloto/PUBLICACION-1.0.4.md
git add docs/T148-RESULTADOS.md
git commit -m "Sprint 4: T-148 candidata 1.0.4+13 y lista de publicacion"
git push
```

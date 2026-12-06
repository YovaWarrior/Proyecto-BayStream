# T-149 / T-115 · Las 6 baterías de reglas contra docs/T149-firestore.rules.propuesta
# más la prueba roja de tool/t149_reglas.mjs contra docs/T130-firestore.rules.propuesta,
# y el SHA-256 normalizado de la propuesta nueva.
#
# Levanta el emulador local de Firestore en proyecto demo-t149 (puerto aislado 8284),
# corre las 6 baterías (T-80: 69, T-113: 25, T-127: 31, T-130: 38, T-141: 18, T-149: 53)
# más la prueba roja, guarda los logs en build\t115\e1\reglas\ y cierra el emulador.
#
# Uso:
#   powershell -File tool/t149_baterias.ps1 [-Proyecto demo-t149] [-Puerto 8284]

param(
  [string]$Proyecto = 'demo-t149',
  [int]$Puerto = 8284,
  [string]$Salida = 'build\t115\e1\reglas',
  [string]$Reglas = 'docs\T149-firestore.rules.propuesta',
  [string]$ReglasAnteriores = 'docs\T130-firestore.rules.propuesta'
)

if (-not $Proyecto.StartsWith('demo-')) {
  Write-Error 'Solo un proyecto demo- del emulador.'
  exit 2
}
[Console]::OutputEncoding = [System.Text.Encoding]::UTF8
$OutputEncoding = [System.Text.Encoding]::UTF8
$raiz = Split-Path -Parent $PSScriptRoot
Set-Location -LiteralPath $raiz
New-Item -ItemType Directory -Force $Salida | Out-Null

foreach ($archivo in @($Reglas, $ReglasAnteriores)) {
  if (-not (Test-Path -LiteralPath $archivo)) {
    Write-Error "No existe ${archivo}."
    exit 2
  }
}

$ocupado = Get-NetTCPConnection -LocalPort $Puerto -State Listen -ErrorAction SilentlyContinue
if ($ocupado) {
  Write-Error "El puerto $Puerto ya esta en escucha (proceso $($ocupado[0].OwningProcess)): no se arranca el emulador."
  exit 4
}

# Huella SHA-256 (cruda, LF y normalizada, igual que tool/t113_reglas.mjs).
$huellaJson = & node -e @"
const { createHash } = require('node:crypto');
const { readFileSync } = require('node:fs');
const sha = (d) => createHash('sha256').update(d).digest('hex').toUpperCase();
const lf = (b) => b.toString('utf8').replace(/^\uFEFF/, '').replace(/\r\n?/g, '\n');
const norm = (b) => lf(b).split('\n').map((l) => l.replace(/[ \t\u00A0]+$/,'')).join('\n').replace(/\n+$/,'\n');
const buf = readFileSync(process.argv[1]);
console.log(JSON.stringify({
  file: process.argv[1],
  bytes: buf.length,
  lines: lf(buf).split('\n').length,
  raw: sha(buf),
  lf: sha(lf(buf)),
  normalized: sha(norm(buf)),
}, null, 2));
"@ $Reglas
$huellaJson | Set-Content -LiteralPath (Join-Path $Salida 't149-reglas-huella.json') -Encoding utf8
Write-Output "Huella de ${Reglas}:"
Write-Output $huellaJson

$emulador = Start-Process -FilePath 'powershell' -PassThru -WindowStyle Hidden `
  -ArgumentList '-NoProfile', '-File', (Join-Path $PSScriptRoot 't113_emulador.ps1'), '-Proyecto', $Proyecto, '-Puerto', $Puerto `
  -RedirectStandardOutput (Join-Path $Salida 'emulador-salida.log') `
  -RedirectStandardError (Join-Path $Salida 'emulador-error.log')
Write-Output "Emulador: proceso $($emulador.Id), proyecto $Proyecto, puerto $Puerto"

$listo = $false
for ($i = 0; $i -lt 90 -and -not $listo; $i++) {
  Start-Sleep -Seconds 2
  try {
    $cliente = New-Object Net.Sockets.TcpClient
    $cliente.Connect('127.0.0.1', $Puerto)
    $cliente.Close()
    $listo = $true
  } catch {
    if ($emulador.HasExited) { break }
  }
}

$resultados = @()
try {
  if (-not $listo) {
    Write-Error "El emulador no escucho en el puerto $Puerto (ver $Salida\emulador-*.log)."
    exit 3
  }
  $corridas = @(
    @{ nombre = 'reglas-t80';  comando = @('tool/t80_reglas.mjs', $Puerto, $Proyecto, $Reglas); esperadoExit = 0; esperado = '69 de 69' },
    @{ nombre = 'reglas-t113'; comando = @('tool/t113_reglas_abuso.mjs', $Puerto, $Proyecto, $Reglas); esperadoExit = 0; esperado = '25 de 25' },
    @{ nombre = 'reglas-t127'; comando = @('tool/t127_reglas_revision.mjs', $Puerto, $Proyecto, $Reglas); esperadoExit = 0; esperado = '31 de 31' },
    @{ nombre = 'reglas-t130'; comando = @('tool/t130_reglas_plan.mjs', $Puerto, $Proyecto, $Reglas); esperadoExit = 0; esperado = '38 de 38' },
    @{ nombre = 'reglas-t141'; comando = @('tool/t141_reglas_abuso.mjs', $Puerto, $Proyecto, $Reglas); esperadoExit = 0; esperado = '18 de 18' },
    @{ nombre = 'reglas-t149'; comando = @('tool/t149_reglas.mjs', $Puerto, $Proyecto, $Reglas); esperadoExit = 0; esperado = 'todos en verde' },
    @{ nombre = 'reglas-t149-rojo-contra-t130'; comando = @('tool/t149_reglas.mjs', $Puerto, $Proyecto, $ReglasAnteriores); esperadoExit = 1; esperado = 'fallo esperado (rojo)' }
  )
  foreach ($c in $corridas) {
    $registro = Join-Path $Salida "$($c.nombre).log"
    $argumentos = $c.comando
    Write-Output "--- $($c.nombre): node $($argumentos -join ' ')"
    $lineas = @(& node @argumentos 2>&1 | ForEach-Object { "$_" })
    $codigo = $LASTEXITCODE
    $lineas | Set-Content -LiteralPath $registro -Encoding utf8
    $lineas | Select-Object -Last 2
    $ok = ($codigo -eq $c.esperadoExit)
    $resultados += [pscustomobject]@{
      bateria = $c.nombre
      salida = $codigo
      esperadoExit = $c.esperadoExit
      esperado = $c.esperado
      ok = $ok
    }
  }
} finally {
  if (-not $emulador.HasExited) {
    & taskkill /T /F /PID $emulador.Id | Out-Null
  }
  $escuchando = Get-NetTCPConnection -LocalPort $Puerto -State Listen -ErrorAction SilentlyContinue |
    Select-Object -ExpandProperty OwningProcess -Unique
  foreach ($proceso in $escuchando) {
    if ($proceso -and $proceso -ne 0) { Stop-Process -Id $proceso -Force -ErrorAction SilentlyContinue }
  }
  Write-Output 'Emulador cerrado.'
}

$resultados | Format-Table -AutoSize | Out-String | Write-Output
$resultados | ConvertTo-Json | Set-Content -LiteralPath (Join-Path $Salida 'baterias-resumen.json') -Encoding utf8
$fallidas = @($resultados | Where-Object { -not $_.ok })
if ($fallidas.Count -gt 0) { exit 1 }
exit 0

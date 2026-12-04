# T-150 - La version del paquete MSIX cuando tool/t93_msix.ps1 no recibe
# -Version (O-128-1; decision 10.82): se lee msix_version del pubspec.yaml.
# Antes el script traia '1.0.0.0' por omision y eso mandaba sobre el pubspec.
#
# Solo define la funcion. Lo carga tool/t93_msix.ps1 con dot-sourcing:
#
#   . (Join-Path $PSScriptRoot 't93_version.ps1')
#   $Version = Get-MsixVersionDelPubspec -Ruta (Join-Path $repo 'pubspec.yaml')
#
# No compila ni empaqueta nada. Si la linea falta o no tiene la forma
# X.Y.Z.W, falla con un mensaje que dice cual de las dos cosas paso.
function Get-MsixVersionDelPubspec {
  param(
    [Parameter(Mandatory)][string]$Ruta
  )
  if (-not (Test-Path -LiteralPath $Ruta -PathType Leaf)) {
    throw "No existe el pubspec.yaml donde se lee msix_version: $Ruta. Pase -Version X.Y.Z.W."
  }
  $texto = Get-Content -LiteralPath $Ruta -Raw -Encoding UTF8
  # Va dentro de msix_config:, con sangria; se ignora un comentario al final.
  $linea = [regex]::Match($texto, '(?m)^[ \t]*msix_version:[ \t]*([^\s#]+)[ \t]*(?:#.*)?\r?$')
  if (-not $linea.Success) {
    throw 'pubspec.yaml no trae la linea msix_version. Corrija el pubspec o pase -Version X.Y.Z.W.'
  }
  $version = $linea.Groups[1].Value
  if ($version -notmatch '^\d+\.\d+\.\d+\.\d+$') {
    throw "msix_version del pubspec.yaml no tiene la forma X.Y.Z.W (cuatro numeros): '$version'. Corrija el pubspec o pase -Version X.Y.Z.W."
  }
  return $version
}

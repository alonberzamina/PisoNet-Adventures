param([Parameter(Mandatory=$true)][string]$Target)
Set-StrictMode -Version 2.0
$ErrorActionPreference='Stop'

$root=[IO.Path]::GetFullPath($Target)
$lib=Join-Path $root 'tools\dula_protection\DULA_GUARD_LIB.ps1'
if(!(Test-Path -LiteralPath $lib)){
  throw "Missing guard library: $lib"
}

. $lib
Assert-DulaBaseline $root
exit 0

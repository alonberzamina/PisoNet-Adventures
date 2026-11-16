param(
  [Parameter(Mandatory=$true)][string]$Target,
  [switch]$FullSuite
)

Set-StrictMode -Version 2.0
$ErrorActionPreference='Stop'

$root=[IO.Path]::GetFullPath($Target)
$verify=Join-Path $root 'tools\dula_protection\VERIFY_DULA_BASELINE.ps1'

& powershell.exe -NoProfile -ExecutionPolicy Bypass -File $verify -Target $root
if($LASTEXITCODE-ne 0){
  throw "Dula baseline verification failed with exit code $LASTEXITCODE"
}

Push-Location $root
try{
  $tests=@(
    'test/court15_m4_settings_panel_test.dart',
    'test/court15_m4_1_settings_non_pause_test.dart'
  )

  foreach($t in $tests){
    $abs=Join-Path $root $t
    if(Test-Path -LiteralPath $abs){
      Write-Host ''
      Write-Host "RUN: flutter test $t"
      & flutter test $t
      if($LASTEXITCODE-ne 0){
        throw "Dula sentinel failed: $t"
      }
    }
  }

  if($FullSuite){
    Write-Host ''
    Write-Host 'RUN: flutter test'
    & flutter test
    if($LASTEXITCODE-ne 0){
      throw 'Full Flutter suite failed.'
    }
  }
}finally{
  Pop-Location
}

Write-Host ''
Write-Host 'DULA SENTINELS PASSED.' -ForegroundColor Green
exit 0

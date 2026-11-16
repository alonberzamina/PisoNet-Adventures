Set-StrictMode -Version 2.0
$ErrorActionPreference='Stop'

function Get-DulaGuardManifestPath([string]$Target){
  Join-Path ([IO.Path]::GetFullPath($Target)) 'tools\dula_protection\DULA_BASELINE_SHA256.tsv'
}

function Get-DulaGuardEntries([string]$Target){
  $root=[IO.Path]::GetFullPath($Target)
  $manifest=Get-DulaGuardManifestPath $root
  if(!(Test-Path -LiteralPath $manifest)){
    throw "Dula protection manifest missing: $manifest"
  }

  $lines=@([IO.File]::ReadAllLines($manifest))
  if($lines.Count -lt 2 -or $lines[0] -ne "sha256`tpath"){
    throw "Invalid Dula protection manifest: $manifest"
  }

  # Plain PowerShell array only. Avoid generic List[object] because Windows
  # PowerShell 5.1 can throw "Argument types do not match" while enumerating it.
  $rows=@()
  for($i=1;$i-lt$lines.Count;$i++){
    if([string]::IsNullOrWhiteSpace($lines[$i])){continue}
    $parts=@($lines[$i].Split("`t"))
    if($parts.Count-ne 2){
      throw "Invalid manifest line $($i+1)"
    }
    $rows += [pscustomobject]@{
      Hash=[string]$parts[0]
      Path=[string]$parts[1]
    }
  }
  return $rows
}

function Get-DulaProtectedSnapshot([string]$Target){
  $root=[IO.Path]::GetFullPath($Target)
  $entries=@(Get-DulaGuardEntries $root)
  $snap=@{}
  foreach($e in $entries){
    $relative=[string]$e.Path
    $p=Join-Path $root ($relative.Replace('/','\'))
    if(!(Test-Path -LiteralPath $p)){
      $snap[$relative]='<missing>'
    }else{
      $snap[$relative]=(Get-FileHash -LiteralPath $p -Algorithm SHA256).Hash.ToLowerInvariant()
    }
  }
  return $snap
}

function Assert-DulaBaseline([string]$Target){
  $root=[IO.Path]::GetFullPath($Target)
  $entries=@(Get-DulaGuardEntries $root)
  $fail=@()

  foreach($e in $entries){
    $relative=[string]$e.Path
    $expected=([string]$e.Hash).ToLowerInvariant()
    $p=Join-Path $root ($relative.Replace('/','\'))

    if(!(Test-Path -LiteralPath $p)){
      $fail += "MISSING`t$relative"
      continue
    }

    $actual=(Get-FileHash -LiteralPath $p -Algorithm SHA256).Hash.ToLowerInvariant()
    if($actual-ne$expected){
      $fail += "CHANGED`t$relative"
    }
  }

  if($fail.Count-gt 0){
    Write-Host 'DULA PROTECTION FAILURE:' -ForegroundColor Red
    foreach($x in $fail){
      Write-Host "  $x" -ForegroundColor Red
    }
    throw 'Protected Dula baseline mismatch. STOP.'
  }

  Write-Host "DULA BASELINE OK: $($entries.Count) protected files match." -ForegroundColor Green
}

function Assert-DulaSnapshotUnchanged([string]$Target,[hashtable]$Before){
  $after=Get-DulaProtectedSnapshot $Target
  $changed=@()

  foreach($key in @($Before.Keys | Sort-Object)){
    if(!$after.ContainsKey($key) -or $after[$key]-ne$Before[$key]){
      $changed += $key
    }
  }
  foreach($key in @($after.Keys | Sort-Object)){
    if(!$Before.ContainsKey($key)){
      $changed += $key
    }
  }

  $changed=@($changed | Sort-Object -Unique)
  if($changed.Count-gt 0){
    Write-Host 'DULA PROTECTION FAILURE: protected state changed during patch.' -ForegroundColor Red
    foreach($x in $changed){
      Write-Host "  $x" -ForegroundColor Red
    }
    throw 'Suroy patch changed protected Dula state. STOP.'
  }

  Write-Host 'DULA PATCH-SCOPE OK: protected state unchanged.' -ForegroundColor Green
}

function Assert-NoProtectedTargetPath([string]$Target,[string[]]$Paths){
  $root=[IO.Path]::GetFullPath($Target).TrimEnd('\')
  $entries=@(Get-DulaGuardEntries $root)
  $protected=@{}

  foreach($e in $entries){
    $protected[([string]$e.Path).ToLowerInvariant()]=$true
  }

  foreach($candidate in @($Paths)){
    $full=[IO.Path]::GetFullPath($candidate)
    if(!$full.StartsWith($root,[StringComparison]::OrdinalIgnoreCase)){
      throw "Patch target outside project root: $full"
    }

    $rel=$full.Substring($root.Length).TrimStart('\').Replace('\','/').ToLowerInvariant()

    if($rel.StartsWith('lib/features/dula/')){
      throw "DULA PROTECTION FAILURE: Suroy patch targets Dula path: $rel"
    }
    if($protected.ContainsKey($rel)){
      throw "DULA PROTECTION FAILURE: Suroy patch targets protected file: $rel"
    }
  }
}

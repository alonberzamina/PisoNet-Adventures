$ErrorActionPreference="Stop"
Write-Host "PisoNet Adventures - B2.32.1 Court Scale Cap Revert"
flutter create .
if ($LASTEXITCODE -ne 0){exit $LASTEXITCODE}
flutter pub get
if ($LASTEXITCODE -ne 0){exit $LASTEXITCODE}
flutter analyze --no-fatal-infos
if ($LASTEXITCODE -ne 0){Write-Error "Analyze failed.";exit $LASTEXITCODE}
flutter test
if ($LASTEXITCODE -ne 0){Write-Error "Tests failed.";exit $LASTEXITCODE}
Write-Host ""
Write-Host "B2.32.1 SETUP PASSED."
Write-Host "Run: flutter run"

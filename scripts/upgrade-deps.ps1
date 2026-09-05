Param(
  [switch]$RunGradleWrapper
)

Write-Host "Upgrading Flutter/Dart dependencies..."
if (Get-Command flutter -ErrorAction SilentlyContinue) {
  Push-Location app
  flutter pub upgrade
  dart pub upgrade --major-versions
  Pop-Location
} else {
  Write-Warning "flutter not found on PATH. Install Flutter and re-run this script inside PowerShell."
}

Write-Host "Upgrading Node dependencies..."
if (Get-Command npm -ErrorAction SilentlyContinue) {
  Push-Location server
  npm install
  npm update
  npm audit fix --force
  Pop-Location
} else {
  Write-Warning "npm not found on PATH. Install Node.js and re-run this script."
}

if ($RunGradleWrapper) {
  Write-Host "Updating Gradle wrapper (app/android)..."
  Push-Location app/android
  if (Test-Path gradlew.bat) {
    & .\gradlew.bat wrapper --gradle-version 8.3 --distribution-type all
  } elseif (Get-Command gradle -ErrorAction SilentlyContinue) {
    gradle wrapper --gradle-version 8.3 --distribution-type all
  } else {
    Write-Warning "gradle/gradlew not found. Skipping gradle wrapper update."
  }
  Pop-Location
}

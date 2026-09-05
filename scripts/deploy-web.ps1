Param(
  [string]$WebBuildPath = "app/build/web",
  [string]$ServerPublic = "server/public"
)

if (-Not (Test-Path $WebBuildPath)) {
  Write-Error "Web build not found at $WebBuildPath. Run 'flutter build web' in the app folder first."
  exit 1
}

if (Test-Path $ServerPublic) {
  Remove-Item -Recurse -Force $ServerPublic
}

Copy-Item -Recurse -Force -Path $WebBuildPath -Destination $ServerPublic
Write-Host "Copied $WebBuildPath -> $ServerPublic"

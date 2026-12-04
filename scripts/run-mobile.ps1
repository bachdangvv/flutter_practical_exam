param(
    [string]$Device = 'chrome',
    [string]$ApiBaseUrl = '',
    [int]$WebPort = 8090
)

$ErrorActionPreference = 'Stop'
$projectRoot = Split-Path -Parent $PSScriptRoot
$flutterCommand = Get-Command flutter -ErrorAction SilentlyContinue
$localFlutter = Join-Path $projectRoot '.tools/flutter/bin/flutter.bat'
if ($flutterCommand) {
    $flutterExecutable = $flutterCommand.Source
} elseif (Test-Path $localFlutter) {
    $flutterExecutable = $localFlutter
    $env:PUB_CACHE = Join-Path $projectRoot '.tools/pub-cache'
} else {
    throw 'Install Flutter and add flutter/bin to PATH.'
}
$env:GRADLE_USER_HOME = Join-Path $projectRoot '.tools/gradle'
$flutterArguments = @('run', '-d', $Device)
if ($ApiBaseUrl) { $flutterArguments += "--dart-define=API_BASE_URL=$ApiBaseUrl" }
if ($Device -in @('chrome', 'edge', 'web-server')) { $flutterArguments += "--web-port=$WebPort" }
Push-Location (Join-Path $projectRoot 'mobile')
try {
    & $flutterExecutable @flutterArguments
    $runExitCode = $LASTEXITCODE
} finally {
    Pop-Location
}
exit $runExitCode

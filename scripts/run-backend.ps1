param([int]$Port = 8080)

$ErrorActionPreference = 'Stop'
$projectRoot = Split-Path -Parent $PSScriptRoot
if (-not $env:JAVA_HOME) {
    $javaCommand = Get-Command java -ErrorAction SilentlyContinue
    if ($javaCommand) {
        $env:JAVA_HOME = Split-Path -Parent (Split-Path -Parent $javaCommand.Source)
    } elseif (Test-Path 'C:/Program Files/Android/Android Studio/jbr/bin/java.exe') {
        $env:JAVA_HOME = 'C:/Program Files/Android/Android Studio/jbr'
    } else {
        throw 'Install JDK 17+ and set JAVA_HOME before running the backend.'
    }
}
$env:MAVEN_USER_HOME = Join-Path $projectRoot '.tools/maven'
$repository = Join-Path $projectRoot '.tools/m2'
Push-Location (Join-Path $projectRoot 'backend')
try {
    & ./mvnw.cmd "-Dmaven.repo.local=$repository" -B -ntp spring-boot:run "-Dspring-boot.run.arguments=--server.port=$Port"
    $runExitCode = $LASTEXITCODE
} finally {
    Pop-Location
}
exit $runExitCode

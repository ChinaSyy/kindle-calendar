$ErrorActionPreference = "Stop"

$repo = Split-Path -Parent $PSScriptRoot
$docker = "C:\Program Files\Docker\Docker\resources\bin\docker.exe"
$dockerCli = "C:\Program Files\Docker\Docker\DockerCli.exe"
$dockerDesktop = "C:\Program Files\Docker\Docker\Docker Desktop.exe"
$logDir = Join-Path $repo "data"
$logPath = Join-Path $logDir "windows-docker-start.log"
$env:DOCKER_CONFIG = Join-Path $repo ".docker-config"

New-Item -ItemType Directory -Force -Path $logDir, $env:DOCKER_CONFIG | Out-Null
Set-Location $repo

function Test-DockerReady {
    $savedPreference = $ErrorActionPreference
    try {
        $ErrorActionPreference = "SilentlyContinue"
        & $docker info *> $null
        return ($LASTEXITCODE -eq 0)
    }
    finally {
        $ErrorActionPreference = $savedPreference
    }
}

$ready = $false
if (-not (Test-DockerReady)) {
    Write-Host "Docker engine is not responding. Restarting Docker Desktop safely..."
    $savedPreference = $ErrorActionPreference
    try {
        $ErrorActionPreference = "SilentlyContinue"
        & $dockerCli -Shutdown *> $null
    }
    finally {
        $ErrorActionPreference = $savedPreference
    }
    Start-Sleep -Seconds 5
    Start-Process -FilePath $dockerDesktop -WindowStyle Hidden
}

Write-Host "Waiting for Docker Desktop engine..."
for ($attempt = 1; $attempt -le 24; $attempt++) {
    if (Test-DockerReady) {
        $ready = $true
        break
    }

    Write-Host "Docker engine is not ready yet ($attempt/24). Retrying in 5 seconds..."
    Start-Sleep -Seconds 5
}

if (-not $ready) {
    throw "Docker Desktop engine did not become ready within 2 minutes. Open Docker Desktop and wait for Engine running, then run this file again."
}

Set-Content -Path $logPath -Value ""
$stdoutPath = Join-Path $logDir "windows-docker-stdout.log"
$stderrPath = Join-Path $logDir "windows-docker-stderr.log"

function Invoke-DockerLogged {
    param([string[]]$DockerArguments)

    Remove-Item -LiteralPath $stdoutPath, $stderrPath -Force -ErrorAction SilentlyContinue
    $process = Start-Process -FilePath $docker -ArgumentList $DockerArguments `
        -Wait -PassThru -NoNewWindow `
        -RedirectStandardOutput $stdoutPath -RedirectStandardError $stderrPath
    foreach ($path in @($stdoutPath, $stderrPath)) {
        if (Test-Path -LiteralPath $path) {
            Get-Content -LiteralPath $path | Tee-Object -FilePath $logPath -Append | Out-Host
        }
    }
    return $process.ExitCode
}

$composeStarted = $false
for ($attempt = 1; $attempt -le 3; $attempt++) {
    $composeExitCode = Invoke-DockerLogged @("compose", "up", "-d", "--build")

    if ($composeExitCode -eq 0) {
        $composeStarted = $true
        break
    }

    if ($attempt -lt 3) {
        Write-Host "Docker Compose failed (attempt $attempt/3). Retrying in 10 seconds..."
        Start-Sleep -Seconds 10
    }
}

if (-not $composeStarted) {
    throw "docker compose failed after 3 attempts. See $logPath"
}

$composePsExitCode = Invoke-DockerLogged @("compose", "ps")

if ($composePsExitCode -ne 0) {
    throw "docker compose ps failed with exit code $composePsExitCode"
}

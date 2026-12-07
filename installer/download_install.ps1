param(
    [Parameter(Mandatory = $true)]
    [string]$InstallDir
)

$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'

$releaseUrl = 'https://github.com/dfd150130-cloud/KarasAI/releases/latest/download/KarasAI_Windows.zip'
$tempRoot = Join-Path $env:TEMP ('KarasAI-Setup-' + [Guid]::NewGuid().ToString('N'))
$zipPath = Join-Path $tempRoot 'KarasAI_Windows.zip'

try {
    New-Item -ItemType Directory -Path $tempRoot -Force | Out-Null
    New-Item -ItemType Directory -Path $InstallDir -Force | Out-Null

    Write-Output 'Скачиваю KarasAI из GitHub Releases...'
    Invoke-WebRequest -Uri $releaseUrl -OutFile $zipPath -UseBasicParsing -TimeoutSec 600

    if (-not (Test-Path -LiteralPath $zipPath) -or (Get-Item -LiteralPath $zipPath).Length -lt 1024) {
        throw 'Архив не найден или слишком мал. Проверь, опубликован ли GitHub Release с файлом KarasAI_Windows.zip.'
    }

    Write-Output 'Распаковываю приложение...'
    Expand-Archive -LiteralPath $zipPath -DestinationPath $InstallDir -Force

    $exe = Join-Path $InstallDir 'KarasAI.exe'
    if (-not (Test-Path -LiteralPath $exe)) {
        $nestedExe = Get-ChildItem -LiteralPath $InstallDir -Filter 'KarasAI.exe' -File -Recurse |
            Select-Object -First 1

        if ($null -eq $nestedExe) {
            throw 'В архиве не найден KarasAI.exe. ZIP должен содержать полную папку сборки PyInstaller.'
        }

        $nestedDir = $nestedExe.DirectoryName
        Get-ChildItem -LiteralPath $nestedDir -Force | ForEach-Object {
            Move-Item -LiteralPath $_.FullName -Destination $InstallDir -Force
        }
        if ($nestedDir -ne $InstallDir -and (Test-Path -LiteralPath $nestedDir)) {
            Remove-Item -LiteralPath $nestedDir -Force -ErrorAction SilentlyContinue
        }
    }

    if (-not (Test-Path -LiteralPath $exe)) {
        throw 'После распаковки KarasAI.exe не найден.'
    }

    Write-Output 'KarasAI установлен.'
    exit 0
}
catch {
    Write-Error $_.Exception.Message
    exit 1
}
finally {
    if (Test-Path -LiteralPath $tempRoot) {
        Remove-Item -LiteralPath $tempRoot -Recurse -Force -ErrorAction SilentlyContinue
    }
}

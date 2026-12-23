param([switch]$SinNavegador)
$ErrorActionPreference = 'Stop'
Set-Location -LiteralPath (Split-Path -Parent $PSScriptRoot)
$base = 'http://127.0.0.1:8000'
$php = (Get-Command php.exe).Source
$adb = (Get-Command adb.exe -ErrorAction SilentlyContinue).Source
if (!$adb) {
    foreach ($sdk in @($env:ANDROID_HOME, $env:ANDROID_SDK_ROOT, "$env:LOCALAPPDATA\Android\Sdk")) {
        if ($sdk -and (Test-Path "$sdk\platform-tools\adb.exe")) {
            $adb = "$sdk\platform-tools\adb.exe"
            break
        }
    }
}
if (!(Test-Path 'build/web/index.html')) {
    & flutter.bat build web --no-wasm-dry-run
    if ($LASTEXITCODE -ne 0) { throw 'No se pudo compilar Flutter Web.' }
}
function Test-LocalSunat {
    try {
        $reply = Invoke-WebRequest "$base/ping.php" -UseBasicParsing -TimeoutSec 2
        return ($reply.Headers['X-Sunat-Local'] -eq '1' -and ($reply.Content | ConvertFrom-Json).ok)
    } catch { return $false }
}
. "$PSScriptRoot\usb.ps1"
$server = $null
try {
    if (!(Test-LocalSunat)) {
        $server = Start-Process -FilePath $php -ArgumentList '-d','display_errors=0','-S','127.0.0.1:8000','-t','build/web','tool/local_router.php' -WindowStyle Hidden -PassThru
        for ($i=0; $i -lt 15; $i++) {
            Start-Sleep -Milliseconds 200
            if ($server.HasExited) { throw 'Puerto 8000 ocupado o error al iniciar PHP.' }
            if (Test-LocalSunat) { break }
        }
        if (!(Test-LocalSunat)) { throw 'No responde el servidor local.' }
    }
    Write-Host "Chrome: $base/"
    Write-Host "Servidor: $base/send_invoice.php"
    Write-Host 'Deja abierta esta ventana. Para finalizar pulsa Ctrl+C.'
    if (!$SinNavegador) {
        $chrome = @("$env:ProgramFiles\Google\Chrome\Application\chrome.exe", "${env:ProgramFiles(x86)}\Google\Chrome\Application\chrome.exe", "$env:LOCALAPPDATA\Google\Chrome\Application\chrome.exe") | Where-Object { Test-Path $_ } | Select-Object -First 1
        if ($chrome) { Start-Process -FilePath $chrome -ArgumentList "$base/" } else { Start-Process "$base/" }
    }
    $previous = ''
    while (!$server -or !$server.HasExited) {
        $current = Connect-SunatUsb $adb
        if ($previous -ne $current) { Write-Host $current; $previous = $current }
        Start-Sleep -Seconds 4
    }
    throw 'El servidor PHP se detuvo.'
} finally {
    if ($server -and !$server.HasExited) { $server.Kill() }
}

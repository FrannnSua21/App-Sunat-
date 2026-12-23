function Connect-SunatUsb {
    param([string]$adb)
    # Windows PowerShell 5 writes native stderr to the error stream.
    $ErrorActionPreference = 'Continue'
    if (!$adb) { return 'Android SDK no encontrado. Chrome sigue disponible.' }
    $state = & $adb -d get-state 2>$null
    if ($LASTEXITCODE -ne 0 -or $state -ne 'device') {
        return 'Esperando Android por USB. Conecta un solo telefono y autoriza la depuracion.'
    }
    $rules = & $adb -d reverse --list 2>$null
    if ($LASTEXITCODE -ne 0) { return 'No se pudo consultar el enlace USB.' }
    if (!($rules -match '\s+tcp:8000\s+tcp:8000\s*$')) {
        & $adb -d reverse --no-rebind tcp:8000 tcp:8000 2>$null | Out-Null
        if ($LASTEXITCODE -ne 0) { return 'No se pudo enlazar el puerto 8000 de Android. Reintentando...' }
    }
    return 'Android conectado por USB.'
}

$ErrorActionPreference = 'Stop'
. "$PSScriptRoot\..\tool\usb.ps1"

$script:connected = $false
$script:rule = ''
$script:count = 0
function Invoke-TestAdb {
    $global:LASTEXITCODE = 0
    switch ($args -join ' ') {
        '-d get-state' {
            if ($script:connected) { 'device' } else { $global:LASTEXITCODE = 1 }
        }
        '-d reverse --list' { $script:rule }
        '-d reverse --no-rebind tcp:8000 tcp:8000' {
            $script:count++
            $script:rule = 'UsbFfs tcp:8000 tcp:8000'
        }
        default { throw "Unexpected arguments: $args" }
    }
}
if ((Connect-SunatUsb Invoke-TestAdb) -notlike 'Esperando*') { throw 'Disconnected' }
$script:connected = $true
foreach ($attempt in 1..2) {
    if ((Connect-SunatUsb Invoke-TestAdb) -notlike 'Android conectado*') { throw 'Connection failed' }
}
if ($script:count -ne 1) { throw 'Duplicate rule' }
$script:rule = ''
Connect-SunatUsb Invoke-TestAdb
if ($script:count -ne 2) { throw 'Reconnect failed' }
'USB simulation OK'

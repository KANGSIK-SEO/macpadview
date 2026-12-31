#Requires -Version 5.1
[CmdletBinding()]
param(
    
    [switch]$PrepareOnly
)
$ErrorActionPreference='Stop'
if ($env:OS -ne 'Windows_NT' -or ![Environment]::Is64BitOperatingSystem) { throw 'PadView requires 64-bit Windows.' }
$zipHash='3255f2662d2ae9eaa41069bd0e39bf13f501249ca9145158383274d154895059'
$exeHash='25273513290f539cda91a39873a8a9b2673d9f987cac1c2eb2270b5a496d75fc'
$uri='https://github.com/1st0Groom/PadView/releases/download/v0.1.0/PadView-0.1.0-Windows-x64.zip'
$base=Join-Path $env:LOCALAPPDATA 'PadView\releases'
$target=Join-Path $base '0.1.0'
$exe=Join-Path $target 'PadView.exe'
function Test-PadViewHash([string]$File,[string]$Expected) {
    return ((Test-Path -LiteralPath $File -PathType Leaf) -and ((Get-FileHash -LiteralPath $File -Algorithm SHA256).Hash -eq $Expected))
}
function Test-PadViewReady {
    try {
        $reply = Invoke-RestMethod -Uri 'http://127.0.0.1:18792/health' -Headers @{'X-PadView'='1'} -TimeoutSec 2
        return ($reply.app -eq 'PadView' -and $reply.ready -eq $true)
    } catch { return $false }
}
if (!$PrepareOnly -and (Test-PadViewReady)) { Write-Output "PadView ready http://127.0.0.1:18792/"; return }
if (!(Test-Path -LiteralPath $target)) {
    [IO.Directory]::CreateDirectory($base) | Out-Null
    $work=Join-Path $base ([Guid]::NewGuid().ToString('N'))
    [IO.Directory]::CreateDirectory($work) | Out-Null
    $ProgressPreference="SilentlyContinue"
    $zip=Join-Path $work 'PadView.zip'
    Invoke-WebRequest -Uri $uri -OutFile $zip -UseBasicParsing -TimeoutSec 180
    if (!(Test-PadViewHash $zip $zipHash)) { throw 'Release SHA-256 mismatch. Nothing was executed.' }
    Expand-Archive -LiteralPath $zip -DestinationPath (Join-Path $work 'unpack')
    $app=Join-Path $work 'unpack\PadView'
    if (!(Test-PadViewHash (Join-Path $app 'PadView.exe') $exeHash)) { throw 'Executable SHA-256 mismatch.' }

    [IO.Directory]::Move($app,$target)
    [IO.File]::Delete($zip)
    [IO.Directory]::Delete((Join-Path $work 'unpack'))
    [IO.Directory]::Delete($work)
}
if (!(Test-PadViewHash $exe $exeHash)) { throw 'Existing executable differs from the release. No changes made.' }
if ($PrepareOnly) { Write-Output "PadView download verified"; return }
if (!(Test-PadViewReady)) {
    if (Get-NetTCPConnection -LocalPort 18792,7000 -State Listen -ErrorAction SilentlyContinue) {
        throw 'Port 18792 or 7000 is in use. Check for another receiver.'
    }
    $process = Start-Process -FilePath $exe -WorkingDirectory $target -WindowStyle Hidden -PassThru
    for ($i=0; $i -lt 30; $i++) {
        Start-Sleep -Milliseconds 400
        if (Test-PadViewReady) { break }
        if ($process.HasExited -and $process.ExitCode -ne 0) { break }
    }
    if (!(Test-PadViewReady)) { throw 'PadView did not start. Check the LAN, Windows prompts and ports.' }
}
Write-Output 'PadView ready http://127.0.0.1:18792/'

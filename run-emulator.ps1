param([string]$HdcPath, [string]$Target)
$ErrorActionPreference = 'Stop'
if (!$HdcPath) {
    $cmd = Get-Command hdc.exe -ErrorAction SilentlyContinue
    $paths = @("$env:ProgramFiles\Huawei\DevEco Studio\sdk\default\openharmony\toolchains\hdc.exe",
        'D:\DevEco Studio\sdk\default\openharmony\toolchains\hdc.exe')
    if ($cmd) { $HdcPath = $cmd.Source }
    else { $HdcPath = $paths | Where-Object { Test-Path -LiteralPath $_ } | Select-Object -First 1 }
}
if (!$HdcPath -or !(Test-Path -LiteralPath $HdcPath)) { throw 'HDC not found. Set -HdcPath to the executable in your DevEco SDK.' }
$built = Join-Path $PSScriptRoot 'entry\build\default\outputs\default\entry-default-unsigned.hap'
$bundled = Join-Path $PSScriptRoot '..\build-artifact\entry-default-unsigned.hap'
$hap = @($built, $bundled) | Where-Object { Test-Path -LiteralPath $_ } | Select-Object -First 1
if (!$hap) { throw 'Build the entry HAP or extract the complete project ZIP first.' }
$lines = @(& $HdcPath list targets -v)
$connected = @($lines | ForEach-Object { if ($_ -match '^\s*(\S+)\s+\S+\s+Connected\b') { $Matches[1] } })
if ($Target -and $Target -notin $connected) { throw 'Selected device is not connected.' }
$candidates = @($connected | Where-Object { !$Target -or $_ -eq $Target } | Where-Object {
    $key = $_
    $model = ((& $HdcPath -t $key shell param get const.product.model) -join ' ')
    $model -match '(?i)emulator'
})
if ($candidates.Count -eq 0) { throw 'Start an API 17+ phone emulator in DevEco Device Manager and wait for its desktop.' }
if ($candidates.Count -gt 1) { throw ('Multiple emulators. Run with -Target ' + ($candidates -join ' or ')) }
$device = $candidates[0]
$api = @(& $HdcPath -t $device shell param get const.ohos.apiversion) | Where-Object { $_.Trim() -match '^\d+$' } | Select-Object -Last 1
if (!$api -or [int]($api.Trim()) -lt 17) { throw 'This project needs a phone emulator with API 17 or above.' }
$installed = @(& $HdcPath -t $device install -r (Resolve-Path -LiteralPath $hap).Path)
if (!(($installed -join ' ') -match '(?i)install bundle successfully|install success')) { throw ($installed -join ' ') }
$started = @(& $HdcPath -t $device shell aa start -a EntryAbility -b com.fieldnotes.clockescape -m entry)
if (!(($started -join ' ') -match '(?i)start ability successfully')) { throw ($started -join ' ') }
Write-Output ('Clocktower Escape is open on ' + $device + '.')

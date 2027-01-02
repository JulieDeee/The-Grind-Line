# Renders the 12 Standard app icons (the 11 P12.2 icons Julie approved on 2026-12-18, and Business; the vectors are
# standard-icons.js, copied from the approved mock-ups) to 512 x 512 PNGs with transparent corners,
# in assets\Icon Packs\sliced\Standard\Standard_<App>.png, the same names as the 13 packs.
# Uses Microsoft Edge in headless mode (installed with Windows). Run from anywhere:
#   powershell -ExecutionPolicy Bypass -File tools\iconpacks\Render-StandardIcons.ps1
$ErrorActionPreference = 'Stop'
$root = Resolve-Path (Join-Path $PSScriptRoot '..\..')
$out = Join-Path $root 'assets\Icon Packs\sliced\Standard'
New-Item -ItemType Directory -Force $out | Out-Null
$edge = @("${env:ProgramFiles(x86)}\Microsoft\Edge\Application\msedge.exe", "$env:ProgramFiles\Microsoft\Edge\Application\msedge.exe") | Where-Object { Test-Path $_ } | Select-Object -First 1
if (-not $edge) { throw 'Microsoft Edge was not found' }
$edgeProfile = Join-Path $env:TEMP 'grindline-icon-render'
$page = (Join-Path $PSScriptRoot 'standard-icon.html').Replace('\', '/')
$apps = 'GrindLine', 'Wallet', 'Maps', 'Contacts', 'Shopping', 'Inventory', 'Home', 'Community', 'Messages', 'Garage', 'Skills', 'Business'
foreach ($app in $apps) {
    $png = Join-Path $out "Standard_$app.png"
    if (Test-Path $png) { Remove-Item $png }
    $ErrorActionPreference = 'Continue'
    & $edge "--user-data-dir=$edgeProfile" --headless=new --disable-gpu --hide-scrollbars --force-device-scale-factor=1 --default-background-color=00000000 --virtual-time-budget=2000 '--window-size=512,512' "--screenshot=$png" "file:///$page#$app" 2>$null | Out-Null
    $ErrorActionPreference = 'Stop'
    for ($i = 0; $i -lt 50 -and -not (Test-Path $png); $i++) { Start-Sleep -Milliseconds 100 }
    if (-not (Test-Path $png)) { throw "no picture for $app" }
    Add-Type -AssemblyName System.Drawing
    $img = [System.Drawing.Image]::FromFile($png)
    "{0,-10} {1}x{2} {3} bytes" -f $app, $img.Width, $img.Height, (Get-Item $png).Length
    $img.Dispose()
}

Add-Type -AssemblyName System.Drawing
$root = Join-Path $PSScriptRoot "..\assets\placeholders"
New-Item -ItemType Directory -Force -Path $root | Out-Null

function New-Bitmap([int]$w, [int]$h) {
    $bmp = New-Object System.Drawing.Bitmap $w, $h, ([System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
    $g = [System.Drawing.Graphics]::FromImage($bmp)
    $g.Clear([System.Drawing.Color]::FromArgb(0, 0, 0, 0))
    $g.Dispose()
    return $bmp
}
function Set-Px($bmp, [int]$x, [int]$y, [string]$hex) {
    if ($x -lt 0 -or $y -lt 0 -or $x -ge $bmp.Width -or $y -ge $bmp.Height) { return }
    $bmp.SetPixel($x, $y, ([System.Drawing.ColorTranslator]::FromHtml($hex)))
}
function Fill($bmp, [int]$x, [int]$y, [int]$w, [int]$h, [string]$hex) {
    for ($yy = 0; $yy -lt $h; $yy++) {
        for ($xx = 0; $xx -lt $w; $xx++) { Set-Px $bmp ($x + $xx) ($y + $yy) $hex }
    }
}
function Save-Bmp($bmp, [string]$name) {
    $bmp.Save((Join-Path $root $name), [System.Drawing.Imaging.ImageFormat]::Png)
    $bmp.Dispose()
}

$pauj = New-Bitmap 24 32
Fill $pauj 7 1 11 6 "#2a1a10"
Fill $pauj 8 5 9 7 "#e0b07a"
Fill $pauj 14 8 2 2 "#1a100c"
Fill $pauj 6 12 12 9 "#d39a62"
Fill $pauj 5 18 14 5 "#6b3a24"
Fill $pauj 7 23 4 7 "#d39a62"
Fill $pauj 13 23 4 7 "#c4845a"
Fill $pauj 6 29 6 3 "#2a1a10"
Fill $pauj 13 29 6 3 "#2a1a10"
Fill $pauj 2 13 4 8 "#c4845a"
Fill $pauj 18 12 4 7 "#e0b07a"
Fill $pauj 20 10 4 3 "#8a5a32"
Save-Bmp $pauj "pauj.png"

$dino = New-Bitmap 72 40
Fill $dino 8 10 40 18 "#6d7a45"
Fill $dino 40 4 26 18 "#7d8a50"
Fill $dino 58 10 12 8 "#5c6838"
Fill $dino 62 12 6 3 "#f2efe4"
Fill $dino 64 13 2 2 "#1a100c"
Fill $dino 18 26 6 12 "#5c6838"
Fill $dino 34 26 6 12 "#5c6838"
Fill $dino 0 16 12 6 "#6d7a45"
Fill $dino 46 8 8 3 "#3e4a28"
Save-Bmp $dino "dino.png"

$snake = New-Bitmap 28 16
Fill $snake 2 8 22 6 "#3f7a38"
Fill $snake 16 3 10 8 "#4f9a44"
Fill $snake 22 5 2 2 "#f2e27a"
Fill $snake 25 7 3 2 "#c4453a"
Fill $snake 4 6 8 3 "#2d5a28"
Save-Bmp $snake "snake.png"

$bat = New-Bitmap 18 12
Fill $bat 7 4 5 6 "#3a2a28"
Fill $bat 0 3 7 3 "#5a4038"
Fill $bat 12 3 6 3 "#5a4038"
Fill $bat 8 5 2 2 "#e07a68"
Save-Bmp $bat "bat.png"

$plant = New-Bitmap 22 28
Fill $plant 9 14 4 14 "#2f6b32"
Fill $plant 3 4 16 12 "#3f8a3a"
Fill $plant 5 7 12 6 "#1a100c"
Fill $plant 6 8 2 3 "#f2efe4"
Fill $plant 12 8 2 3 "#f2efe4"
Save-Bmp $plant "plant.png"

$boss = New-Bitmap 56 48
Fill $boss 8 16 40 28 "#3d6b34"
Fill $boss 14 8 28 16 "#4f8a40"
Fill $boss 18 14 20 10 "#1a100c"
Fill $boss 22 16 4 5 "#f2efe4"
Fill $boss 32 16 4 5 "#f2efe4"
Fill $boss 24 28 8 8 "#c45a3a"
Fill $boss 0 22 10 6 "#2f5428"
Fill $boss 46 22 10 6 "#2f5428"
Save-Bmp $boss "maneater.png"

$club = New-Bitmap 18 6
Fill $club 0 2 12 2 "#8a5a32"
Fill $club 11 0 7 6 "#6b4424"
Save-Bmp $club "club.png"

$arrow = New-Bitmap 14 4
Fill $arrow 0 1 10 2 "#d9cbb4"
Fill $arrow 10 0 4 4 "#c8c2b4"
Save-Bmp $arrow "arrow.png"

$rock = New-Bitmap 22 22
Fill $rock 2 4 18 16 "#8a8478"
Fill $rock 4 2 14 4 "#a39c90"
Fill $rock 6 10 4 3 "#6e685e"
Save-Bmp $rock "rock.png"

$head = New-Bitmap 14 16
Fill $head 2 2 10 10 "#d8c7a2"
Fill $head 4 5 2 2 "#1a100c"
Fill $head 8 5 2 2 "#1a100c"
Fill $head 5 9 4 2 "#1a100c"
Fill $head 3 12 8 3 "#c45a28"
Save-Bmp $head "head.png"

$pickup = New-Bitmap 12 12
Fill $pickup 1 5 10 2 "#d9cbb4"
Fill $pickup 8 3 4 6 "#c8c2b4"
Save-Bmp $pickup "arrows.png"

Write-Output "PLACEHOLDERS_OK"

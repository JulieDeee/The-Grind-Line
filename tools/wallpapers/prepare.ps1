# Prepares phone wallpapers for Roblox (2026-12-18; Config/Wallpapers, docs/gameplay/WALLPAPER_PROMPTS.md).
#
# For each picture it writes two JPEGs, cropped to the middle 9:16 if the picture is another shape:
#   wallpapers/upload/<name>.jpg         576 x 1024, the full picture (Roblox's limit is 1024 a side)
#   wallpapers/upload/thumbs/<name>.jpg  216 x 384, the thumbnail the Wallpapers grid shows
# Then `lune run tools/wallpapers/serve` serves wallpapers/upload on http://localhost:34999 so Studio
# can upload them (Studio MCP upload_image).
#
# Run from the project folder in Windows PowerShell:
#   & tools/wallpapers/prepare.ps1                       # every picture in wallpapers/new
#   & tools/wallpapers/prepare.ps1 -Source wallpapers/F11_BlueHour.png
#   & tools/wallpapers/prepare.ps1 -Source wallpapers/upload -ThumbsOnly   # thumbnails of the uploaded set
# Existing outputs are kept unless -Force is given. The name is the file name without its extension
# (keep the F/C/R/N number prefix the other wallpapers use, e.g. N01_SummerLake.png).

param(
	[string]$Source = "wallpapers/new",
	[string]$Out = "wallpapers/upload",
	[switch]$ThumbsOnly,
	[switch]$Force
)

$ErrorActionPreference = "Stop"
Add-Type -AssemblyName System.Drawing

$root = Resolve-Path (Join-Path $PSScriptRoot "../..")
function Get-FullPath([string]$p) {
	if ([System.IO.Path]::IsPathRooted($p)) { return $p }
	return (Join-Path $root $p)
}

$FULL_W = 576; $FULL_H = 1024
$THUMB_W = 216; $THUMB_H = 384

$jpeg = [System.Drawing.Imaging.ImageCodecInfo]::GetImageEncoders() | Where-Object { $_.MimeType -eq "image/jpeg" }

function Save-Picture($img, [int]$w, [int]$h, [string]$path, [long]$quality) {
	# the middle of the picture at 9:16
	$want = $w / $h
	if ($img.Width / $img.Height -gt $want) {
		$cropH = $img.Height; $cropW = [int][math]::Round($img.Height * $want)
	} else {
		$cropW = $img.Width; $cropH = [int][math]::Round($img.Width / $want)
	}
	$x = [int][math]::Floor(($img.Width - $cropW) / 2)
	$y = [int][math]::Floor(($img.Height - $cropH) / 2)

	$bmp = New-Object System.Drawing.Bitmap($w, $h)
	$g = [System.Drawing.Graphics]::FromImage($bmp)
	$g.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
	$g.PixelOffsetMode = [System.Drawing.Drawing2D.PixelOffsetMode]::HighQuality
	$g.CompositingQuality = [System.Drawing.Drawing2D.CompositingQuality]::HighQuality
	$g.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::HighQuality
	$attr = New-Object System.Drawing.Imaging.ImageAttributes
	$attr.SetWrapMode([System.Drawing.Drawing2D.WrapMode]::TileFlipXY) # no dark fringe at the edges
	$g.DrawImage($img, (New-Object System.Drawing.Rectangle(0, 0, $w, $h)), $x, $y, $cropW, $cropH, [System.Drawing.GraphicsUnit]::Pixel, $attr)
	$g.Dispose()

	$params = New-Object System.Drawing.Imaging.EncoderParameters(1)
	$params.Param[0] = New-Object System.Drawing.Imaging.EncoderParameter([System.Drawing.Imaging.Encoder]::Quality, $quality)
	$bmp.Save($path, $jpeg, $params)
	$bmp.Dispose()
}

$src = Get-FullPath $Source
$outDir = Get-FullPath $Out
$thumbDir = Join-Path $outDir "thumbs"
New-Item -ItemType Directory -Force $outDir | Out-Null
New-Item -ItemType Directory -Force $thumbDir | Out-Null

if (Test-Path $src -PathType Leaf) {
	$files = @(Get-Item $src)
} elseif (Test-Path $src -PathType Container) {
	$files = @(Get-ChildItem $src -File | Where-Object { $_.Extension -match "^\.(png|jpe?g)$" } | Sort-Object Name)
} else {
	throw "No picture or folder at $src"
}

$made = 0
foreach ($f in $files) {
	$name = [System.IO.Path]::GetFileNameWithoutExtension($f.Name)
	if ($name -notmatch "^[A-Za-z0-9_\-]+$") {
		Write-Warning "$($f.Name): use letters, digits, - and _ only in the file name (skipped)"
		continue
	}
	$img = [System.Drawing.Image]::FromFile($f.FullName)
	try {
		$notes = @()
		if ($img.Height -le $img.Width) { $notes += "not portrait: the middle 9:16 is used" }
		elseif ([math]::Abs($img.Width / $img.Height - 9 / 16) -gt 0.01) { $notes += "not 9:16: the middle 9:16 is used" }
		if ($img.Height -lt $FULL_H) { $notes += "smaller than 1024 tall: it will look soft" }

		$full = Join-Path $outDir "$name.jpg"
		$thumb = Join-Path $thumbDir "$name.jpg"
		if (-not $ThumbsOnly -and ($Force -or -not (Test-Path $full))) {
			Save-Picture $img $FULL_W $FULL_H $full 90
		}
		if ($Force -or -not (Test-Path $thumb)) {
			Save-Picture $img $THUMB_W $THUMB_H $thumb 85
		}
		$made++
		$line = "{0}  ({1} x {2})" -f $name, $img.Width, $img.Height
		if ($notes.Count -gt 0) { $line += "  NOTE: " + ($notes -join "; ") }
		Write-Output $line
	} finally {
		$img.Dispose()
	}
}
Write-Output "$made picture(s) ready in $outDir (thumbnails in $thumbDir)"

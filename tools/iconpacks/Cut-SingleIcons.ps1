# Cuts Julie's single app icons (one 1024 x 1024 picture per pack, the tile on a checkerboard) into 512 x 512 pictures
# like the sheets' ones (Department 12, 2026-12-31). The tile is found from the picture itself, and the crop is a square
# inside its drawn rim, because the phone rounds every icon itself (29%).
#
# Usage (Windows PowerShell 5.1):
#   & tools\iconpacks\Cut-SingleIcons.ps1 -Source "assets\Icon Packs\sliced" -App Business -Out <folder> [-Preview <png>]
# Reads only; the pictures it is given are never changed. They and the results stay out of git.

param(
	[Parameter(Mandatory = $true)][string]$Source,
	[Parameter(Mandatory = $true)][string]$App,
	[Parameter(Mandatory = $true)][string]$Out,
	[string]$Preview = "",
	[string]$Compare = "Messages",
	[int]$Size = 512,
	[double]$Inset = 0.07
)

$code = @'
using System;
using System.Drawing;
using System.Drawing.Drawing2D;
using System.Drawing.Imaging;
using System.IO;
using System.Runtime.InteropServices;

public static class IconCutter {
	static byte[] px; static int W, H, S; static int low, high;

	// The checkerboard (or a plain ground): gray, and between the darkest and lightest of the four corners.
	static bool Ground(int x, int y) {
		int i = y * S + x * 4; int r = px[i + 2], g = px[i + 1], b = px[i];
		int max = Math.Max(r, Math.Max(g, b)), min = Math.Min(r, Math.Min(g, b));
		return max - min <= 12 && min >= low - 6 && max <= high + 6;
	}

	// Where the tile starts along one side: the first of 6 lines in a row that are mostly not ground (middle half only,
	// where the rounded corners don't reach).
	static int Edge(bool column, bool fromEnd) {
		int len = column ? W : H, across = column ? H : W; int run = 0;
		for (int k = 0; k < len; k++) {
			int at = fromEnd ? len - 1 - k : k; int n = 0, all = 0;
			for (int j = across / 4; j < across * 3 / 4; j += 2) { all++; if (!(column ? Ground(at, j) : Ground(j, at))) n++; }
			run = n > all * 0.6 ? run + 1 : 0;
			if (run == 6) return fromEnd ? at + 5 : at - 5;
		}
		return -1;
	}

	public static string Cut(string src, string dst, int size, double inset) {
		using (var raw = new Bitmap(src))
		using (var bmp = raw.Clone(new Rectangle(0, 0, raw.Width, raw.Height), PixelFormat.Format32bppArgb)) {
			W = bmp.Width; H = bmp.Height;
			var data = bmp.LockBits(new Rectangle(0, 0, W, H), ImageLockMode.ReadOnly, PixelFormat.Format32bppArgb);
			S = data.Stride; px = new byte[S * H]; Marshal.Copy(data.Scan0, px, 0, px.Length); bmp.UnlockBits(data);
			low = 255; high = 0;
			foreach (var c in new[] { new[] { 2, 2 }, new[] { W - 34, 2 }, new[] { 2, H - 34 }, new[] { W - 34, H - 34 } })
				for (int y = c[1]; y < c[1] + 32; y++) for (int x = c[0]; x < c[0] + 32; x++) {
					int i = y * S + x * 4; low = Math.Min(low, px[i + 1]); high = Math.Max(high, px[i + 1]);
				}
			int x0 = Edge(true, false), x1 = Edge(true, true), y0 = Edge(false, false), y1 = Edge(false, true);
			if (x0 < 0 || x1 < 0 || y0 < 0 || y1 < 0) return "NO TILE FOUND " + x0 + " " + x1 + " " + y0 + " " + y1;
			int w = x1 - x0 + 1, h = y1 - y0 + 1; int tile = Math.Min(w, h); int side = tile - 2 * (int)Math.Round(inset * tile);
			var crop = new Rectangle((x0 + x1) / 2 - side / 2, (y0 + y1) / 2 - side / 2, side, side);
			// What the phone shows of the crop (corners rounded at 29%): no ground may be left in it.
			int left = 0; double rad = side * 0.29;
			for (int y = 0; y < side; y++) for (int x = 0; x < side; x++) {
				double dx = Math.Max(rad - x, x - (side - 1 - rad)), dy = Math.Max(rad - y, y - (side - 1 - rad));
				if (dx > 0 && dy > 0 && dx * dx + dy * dy > rad * rad) continue;
				if (dx > 0 && dy > 0 && dx * dx + dy * dy > (rad - 14) * (rad - 14) && Ground(crop.X + x, crop.Y + y)) left++;
			}
			using (var dstb = new Bitmap(size, size, PixelFormat.Format32bppArgb))
			using (var gr = Graphics.FromImage(dstb))
			using (var ia = new ImageAttributes()) {
				gr.InterpolationMode = InterpolationMode.HighQualityBicubic; gr.PixelOffsetMode = PixelOffsetMode.HighQuality;
				gr.CompositingQuality = CompositingQuality.HighQuality; ia.SetWrapMode(WrapMode.TileFlipXY);
				gr.DrawImage(bmp, new Rectangle(0, 0, size, size), crop.X, crop.Y, crop.Width, crop.Height, GraphicsUnit.Pixel, ia);
				dstb.Save(dst, ImageFormat.Png);
			}
			return "tile " + w + " x " + h + " at " + x0 + "," + y0 + ", ground " + low + "-" + high + ", crop " + side + ", ground left in the corners: " + left + (Math.Abs(w - h) > 16 ? "  CHECK" : "");
		}
	}

	// Each new icon beside another of its pack, both as the phone draws them, on green so that anything left shows.
	public static void Show(string[] a, string[] b, string outPng) {
		int cell = 150, gap = 12, per = 6; int rows = (a.Length + per - 1) / per;
		using (var sheet = new Bitmap(per * (cell * 2 + gap * 2) + gap, rows * (cell + gap) + gap, PixelFormat.Format32bppArgb))
		using (var gr = Graphics.FromImage(sheet)) {
			gr.Clear(Color.FromArgb(0, 255, 0)); gr.SmoothingMode = SmoothingMode.AntiAlias; gr.InterpolationMode = InterpolationMode.HighQualityBicubic;
			for (int k = 0; k < a.Length; k++) for (int s = 0; s < 2; s++) {
				var file = s == 0 ? a[k] : b[k]; if (!File.Exists(file)) continue;
				int x = gap + (k % per) * (cell * 2 + gap * 2) + s * (cell + 4), y = gap + (k / per) * (cell + gap); float rad = cell * 0.29f;
				using (var img = new Bitmap(file)) using (var path = new GraphicsPath()) {
					path.AddArc(x, y, rad * 2, rad * 2, 180, 90); path.AddArc(x + cell - rad * 2, y, rad * 2, rad * 2, 270, 90);
					path.AddArc(x + cell - rad * 2, y + cell - rad * 2, rad * 2, rad * 2, 0, 90); path.AddArc(x, y + cell - rad * 2, rad * 2, rad * 2, 90, 90);
					path.CloseFigure(); gr.SetClip(path); gr.DrawImage(img, x, y, cell, cell); gr.ResetClip();
				}
			}
			sheet.Save(outPng, ImageFormat.Png);
		}
	}
}
'@
Add-Type -TypeDefinition $code -ReferencedAssemblies System.Drawing

$root = (Resolve-Path $Source).Path
New-Item -ItemType Directory -Force $Out | Out-Null
$to = (Resolve-Path $Out).Path
$new = @(); $old = @()
$files = @(Get-ChildItem -Path $root -Directory | ForEach-Object { Get-ChildItem -Path $_.FullName -Filter "*_$App.png" -File })
$loose = Join-Path $root "metallic_$App.png"
if (Test-Path $loose) { $files += Get-Item $loose }
foreach ($f in $files) {
	$pack = if ($f.Directory.FullName -eq $root) { "Standard" } else { $f.Directory.Name }
	$dst = Join-Path $to "${pack}_$App.png"
	Write-Output ("{0,-17} {1}" -f $pack, [IconCutter]::Cut($f.FullName, $dst, $Size, $Inset))
	$new += $dst; $old += Join-Path $root "$pack\${pack}_$Compare.png"
}
if ($Preview -ne "") { [IconCutter]::Show($new, $old, $Preview) }

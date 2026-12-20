# Slices Julie's icon-pack sheets into one 512 x 512 PNG per app (Department 12, 2026-12-20).
#
# Each sheet is a 4 x 3 grid of rounded tiles, in this order:
#   row 1: Grind Line, Wallet, Maps, Contacts
#   row 2: Shopping, Garage, Inventory, Community
#   row 3: Skills, Settings (the gear: no app yet), Home, Messages
# The tiles are found from the sheet itself (they aren't on an even grid). Each one is cropped to a
# square inside its drawn rounded corners and rim, because the phone rounds every icon itself.
#
# Usage (Windows PowerShell 5.1):
#   powershell -ExecutionPolicy Bypass -File tools\iconpacks\Slice-IconPacks.ps1 `
#     -Source "assets\Icon Packs" -Out "assets\Icon Packs\sliced" [-Preview <png>]
# The sheets and the sliced icons stay out of git, like wallpapers/.

param(
	[Parameter(Mandatory = $true)][string]$Source,
	[Parameter(Mandatory = $true)][string]$Out,
	[string]$Preview = "",
	[int]$Size = 512,
	[double]$Inset = 0.07
)

$code = @'
using System;
using System.Collections.Generic;
using System.Drawing;
using System.Drawing.Drawing2D;
using System.Drawing.Imaging;
using System.IO;
using System.Runtime.InteropServices;

public static class IconSlicer {
	static byte[] px; static int W, H, S; static int[] bg = new int[3]; static int T;

	static int Diff(int x, int y) {
		int i = y * S + x * 4;
		return Math.Max(Math.Abs(px[i + 2] - bg[0]), Math.Max(Math.Abs(px[i + 1] - bg[1]), Math.Abs(px[i] - bg[2])));
	}

	// The tiles along one axis: the gaps between them are the emptiest lines near each expected
	// gap; inside each span, the tile is where the lines are at least 55% as full as its fullest.
	static List<int[]> Tiles(double[] frac, int count) {
		int len = frac.Length; var sm = new double[len];
		for (int i = 0; i < len; i++) { double s = 0; int n = 0; for (int j = Math.Max(0, i - 3); j <= Math.Min(len - 1, i + 3); j++) { s += frac[j]; n++; } sm[i] = s / n; }
		var cuts = new List<int> { 0 };
		for (int k = 1; k < count; k++) {
			int mid = len * k / count, best = mid;
			for (int i = mid - 90; i <= mid + 90; i++) if (sm[i] < sm[best]) best = i;
			cuts.Add(best);
		}
		cuts.Add(len - 1);
		var tiles = new List<int[]>();
		for (int k = 0; k < count; k++) {
			double max = 0; for (int i = cuts[k]; i <= cuts[k + 1]; i++) max = Math.Max(max, sm[i]);
			int a = cuts[k], b = cuts[k + 1];
			while (a < b && sm[a] < 0.55 * max) a++;
			while (b > a && sm[b] < 0.55 * max) b--;
			tiles.Add(new[] { a, b });
		}
		return tiles;
	}

	public static Rectangle[] Crops;

	public static string Slice(string src, string outDir, string pack, string[] apps, int size, double inset) {
		using (var raw = new Bitmap(src))
		using (var bmp = raw.Clone(new Rectangle(0, 0, raw.Width, raw.Height), PixelFormat.Format32bppArgb)) {
			W = bmp.Width; H = bmp.Height;
			var data = bmp.LockBits(new Rectangle(0, 0, W, H), ImageLockMode.ReadOnly, PixelFormat.Format32bppArgb);
			S = data.Stride; px = new byte[S * H]; Marshal.Copy(data.Scan0, px, 0, px.Length); bmp.UnlockBits(data);

			// The sheet's background: the average of its four corners.
			long r = 0, g = 0, b = 0, n = 0;
			foreach (var c in new[] { new[] { 2, 2 }, new[] { W - 18, 2 }, new[] { 2, H - 18 }, new[] { W - 18, H - 18 } })
				for (int y = c[1]; y < c[1] + 16; y++) for (int x = c[0]; x < c[0] + 16; x++) {
					int i = y * S + x * 4; r += px[i + 2]; g += px[i + 1]; b += px[i]; n++;
				}
			bg[0] = (int)(r / n); bg[1] = (int)(g / n); bg[2] = (int)(b / n);
			int lum = (bg[0] * 3 + bg[1] * 6 + bg[2]) / 10;
			T = lum < 60 ? 14 : 24;

			var colFrac = new double[W]; var rowFrac = new double[H];
			for (int y = 0; y < H; y++) for (int x = 0; x < W; x++) if (Diff(x, y) > T) { colFrac[x]++; rowFrac[y]++; }
			for (int x = 0; x < W; x++) colFrac[x] /= H;
			for (int y = 0; y < H; y++) rowFrac[y] /= W;
			var cols = Tiles(colFrac, 4); var rows = Tiles(rowFrac, 3);

			// One tile size for the sheet: the median of the 7 measured sides (one shadowed or pale
			// side can't skew it); each tile is centred on its own column and row.
			var sides = new List<int>();
			foreach (var c in cols) sides.Add(c[1] - c[0] + 1);
			foreach (var rr0 in rows) sides.Add(rr0[1] - rr0[0] + 1);
			sides.Sort(); int tileSide = sides[sides.Count / 2];

			Directory.CreateDirectory(outDir);
			var report = pack + ": background " + bg[0] + "," + bg[1] + "," + bg[2] + ", threshold " + T + ", tile " + tileSide
				+ " (columns " + string.Join(" ", cols.ConvertAll(c => c[0] + "-" + c[1]).ToArray())
				+ "; rows " + string.Join(" ", rows.ConvertAll(c => c[0] + "-" + c[1]).ToArray()) + ")\n";
			Crops = new Rectangle[12];
			for (int k = 0; k < 12; k++) {
				var cr = cols[k % 4]; var rr = rows[k / 4];
				int bw = cr[1] - cr[0] + 1, bh = rr[1] - rr[0] + 1;
				if (Math.Abs(bw - tileSide) > 24 || Math.Abs(bh - tileSide) > 24) report += "  CHECK " + apps[k] + ": its column or row is " + bw + " x " + bh + "\n";
				int side0 = tileSide; int d = (int)Math.Round(inset * side0); int side = side0 - 2 * d;
				// A column or row longer than the tile has a drop shadow after it (the light comes from
				// the top left): measure from its start instead of its middle.
				int cx = bw > tileSide + 6 ? cr[0] + tileSide / 2 : (cr[0] + cr[1]) / 2;
				int cy = bh > tileSide + 6 ? rr[0] + tileSide / 2 : (rr[0] + rr[1]) / 2;
				int bx0 = cx - side0 / 2, by0 = cy - side0 / 2;
				var crop = new Rectangle(cx - side / 2, cy - side / 2, side, side);
				Crops[k] = crop;
				using (var dst = new Bitmap(size, size, PixelFormat.Format32bppArgb))
				using (var gr = Graphics.FromImage(dst))
				using (var ia = new ImageAttributes()) {
					gr.InterpolationMode = InterpolationMode.HighQualityBicubic;
					gr.PixelOffsetMode = PixelOffsetMode.HighQuality;
					gr.CompositingQuality = CompositingQuality.HighQuality;
					ia.SetWrapMode(WrapMode.TileFlipXY);
					gr.DrawImage(bmp, new Rectangle(0, 0, size, size), crop.X, crop.Y, crop.Width, crop.Height, GraphicsUnit.Pixel, ia);
					dst.Save(Path.Combine(outDir, pack + "_" + apps[k] + ".png"), ImageFormat.Png);
				}
			}
			return report;
		}
	}

	// One row per pack, the icons drawn the way the phone draws them (corners rounded at 29%).
	public static void Preview(string[] packDirs, string[] packs, string[] apps, string outPng) {
		int cell = 96, gap = 10;
		int w = apps.Length * (cell + gap) + gap, h = packs.Length * (cell + gap) + gap;
		using (var sheet = new Bitmap(w, h, PixelFormat.Format32bppArgb))
		using (var gr = Graphics.FromImage(sheet)) {
			gr.Clear(Color.FromArgb(40, 44, 52));
			gr.SmoothingMode = SmoothingMode.AntiAlias; gr.InterpolationMode = InterpolationMode.HighQualityBicubic;
			for (int p = 0; p < packs.Length; p++) for (int a = 0; a < apps.Length; a++) {
				var file = Path.Combine(packDirs[p], packs[p] + "_" + apps[a] + ".png");
				if (!File.Exists(file)) continue;
				int x = gap + a * (cell + gap), y = gap + p * (cell + gap); float rad = cell * 0.29f;
				using (var img = new Bitmap(file))
				using (var path = new GraphicsPath()) {
					path.AddArc(x, y, rad * 2, rad * 2, 180, 90); path.AddArc(x + cell - rad * 2, y, rad * 2, rad * 2, 270, 90);
					path.AddArc(x + cell - rad * 2, y + cell - rad * 2, rad * 2, rad * 2, 0, 90); path.AddArc(x, y + cell - rad * 2, rad * 2, rad * 2, 90, 90);
					path.CloseFigure();
					gr.SetClip(path); gr.DrawImage(img, x, y, cell, cell); gr.ResetClip();
				}
			}
			sheet.Save(outPng, ImageFormat.Png);
		}
	}
}
'@
Add-Type -TypeDefinition $code -ReferencedAssemblies System.Drawing

$apps = @("GrindLine", "Wallet", "Maps", "Contacts", "Shopping", "Garage", "Inventory", "Community", "Skills", "Settings", "Home", "Messages")
# Sheet file names (as Julie saved them) -> the pack's id.
$names = @{
	"sugarpop" = "SugarPop"; "retroremix" = "RetroRemix"; "wildterrain" = "WildTerrain"
	"coastalescape" = "CoastalEscape"; "botanicalbliss" = "BotanicalBliss"; "streetedition" = "StreetEdition"
	"pixeloverdrive" = "PixelOverdrive"; "turbox" = "TurboX"; "neonnights" = "NeonNights"
	"cosmicdreams" = "CosmicDreams"; "midnightcarbon" = "MidnightCarbon"
	"champagnesociety" = "ChampagneSociety"; "royalprestige" = "RoyalPrestige"
	# the second set of 10 (Julie, 2026-12-20); "monlightclub" is the Moonlight Club sheet's file name
	"holowave" = "HoloWave"; "comicrush" = "ComicRush"; "emeraldempire" = "EmeraldEmpire"
	"arcticfrost" = "ArcticFrost"; "matchamood" = "MatchaMood"; "heavyduty" = "HeavyDuty"
	"heritageclub" = "HeritageClub"; "sunsetboulevard" = "SunsetBoulevard"; "monlightclub" = "MoonlightClub"
	"blueprint" = "Blueprint"
}
$src = (Resolve-Path $Source).Path
New-Item -ItemType Directory -Force $Out | Out-Null
$outRoot = (Resolve-Path $Out).Path
$packs = @(); $dirs = @()
foreach ($f in Get-ChildItem -Path $src -Filter *.png -File | Sort-Object Name) {
	$key = ($f.BaseName -split "_")[0].ToLower()
	if (-not $names.ContainsKey($key)) { Write-Output "SKIPPED (unknown pack): $($f.Name)"; continue }
	$pack = $names[$key]
	$dir = Join-Path $outRoot $pack
	Write-Output ([IconSlicer]::Slice($f.FullName, $dir, $pack, $apps, $Size, $Inset))
	$packs += $pack; $dirs += $dir
}
if ($Preview -ne "") { [IconSlicer]::Preview($dirs, $packs, $apps, $Preview); Write-Output "preview: $Preview" }

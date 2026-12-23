# Makes the phone's medal pictures from Julie's (2026-12-23), without changing hers.
#
#   assets\Medals\<achievement id>.png         Julie's picture (docs/gameplay/MEDAL_PROMPTS.md)
#   assets\Medals\ready\<achievement id>.png   written here: the medal alone, see-through around it,
#                                              centred, 512 px (Roblox shows a medal far smaller)
#   assets\Medals\locked\<achievement id>.png  written here: the same in soft greys, for a medal not
#                                              yet earned
#
# Most of her pictures have a grey and white checkerboard painted in where the background should be
# see-through. It's cut away from the edges inward, and inside the ribbon's loops. A picture that is
# already see-through is only centred and resized.
#
# The phone draws the lock on top (src/client/Controllers/Medal.luau), so the grey copy has none.
# Nothing is uploaded: Julie chooses the final pictures first. The assets\Medals folder stays out of git.
#
# Options: -Source <folder>, -Only <names>, -Force (remake pictures that already exist).

param(
	[string]$Source = "",
	[string[]]$Only = @(),
	[switch]$Force
)

$ErrorActionPreference = "Stop"
$project = (Resolve-Path (Join-Path $PSScriptRoot "..\..")).Path
if ($Source -eq "") { $Source = Join-Path $project "assets\Medals" }
if (-not (Test-Path $Source)) {
	Write-Output "No medals folder ($Source)."
	exit 0
}
$ready = Join-Path $Source "ready"
$locked = Join-Path $Source "locked"
New-Item -ItemType Directory -Force $ready, $locked | Out-Null

# The achievement ids, read from the config (the one list of saved ids).
$config = Get-Content -Raw (Join-Path $project "src\shared\Config\Achievements.luau")
$ids = @{}
foreach ($m in [regex]::Matches($config, '(?m)^\s*id = "([A-Za-z0-9]+)",\s*$')) { $ids[$m.Groups[1].Value] = $true }

Add-Type -AssemblyName System.Drawing
if (-not ("MedalPicture" -as [type])) {
Add-Type -ReferencedAssemblies System.Drawing -TypeDefinition @"
using System;
using System.Collections.Generic;
using System.Drawing;
using System.Drawing.Drawing2D;
using System.Drawing.Imaging;
using System.Runtime.InteropServices;

public static class MedalPicture {
	const int OUT = 512;
	const double FILL = 0.97; // the medal's height (or width, if it's wider) in the finished square

	static byte[] Read(Bitmap b) {
		var d = b.LockBits(new Rectangle(0, 0, b.Width, b.Height), ImageLockMode.ReadOnly, PixelFormat.Format32bppArgb);
		var px = new byte[d.Stride * b.Height];
		Marshal.Copy(d.Scan0, px, 0, px.Length);
		b.UnlockBits(d);
		return px;
	}
	static void Write(Bitmap b, byte[] px) {
		var d = b.LockBits(new Rectangle(0, 0, b.Width, b.Height), ImageLockMode.WriteOnly, PixelFormat.Format32bppArgb);
		Marshal.Copy(px, 0, d.Scan0, px.Length);
		b.UnlockBits(d);
	}
	// The size of the checkerboard's squares, from where the tone changes along one edge of the
	// picture (0 if something is in the way there).
	static double Square(byte[] px, int w, int h, bool across, int at, int split) {
		int n = across ? w : h, first = -1, prev = -1, changes = 0, widest = 0;
		bool last = false;
		for (int t = 0; t < n; t++) {
			bool white = px[(across ? at * w + t : t * w + at) * 4 + 1] > split;
			if (t > 0 && white != last) {
				if (first < 0) first = t; else { changes++; widest = Math.Max(widest, t - prev); }
				prev = t;
			}
			last = white;
		}
		if (changes < 20) return 0;
		double mean = (prev - first) / (double)changes;
		return widest > mean * 2 ? 0 : mean;
	}
	// A colour the checkerboard has: light, and hardly any colour in it.
	static bool Pale(byte[] px, int p) {
		int i = p * 4, mx = Math.Max(px[i], Math.Max(px[i + 1], px[i + 2])), mn = Math.Min(px[i], Math.Min(px[i + 1], px[i + 2]));
		return mn >= 172 && mx - mn <= 12;
	}

	// (some pictures have one faint pixel left in the last corner)
	public static bool SeeThrough(Bitmap b) {
		return b.GetPixel(0, 0).A <= 40 && b.GetPixel(b.Width - 1, 0).A <= 40
			&& b.GetPixel(0, b.Height - 1).A <= 40 && b.GetPixel(b.Width - 1, b.Height - 1).A <= 40;
	}

	// The thin strips above the ribbon and below the medal, where there's too little checkerboard to
	// follow: from the picture's edge inward, one of its two flat tones goes until something else starts.
	static void Ends(byte[] px, bool[] gone, int w, int h, int tone, int two) {
		for (int side = 0; side < 2; side++) for (int x = 0; x < w; x++) {
			int last = -1;
			for (int t = 0; t < two * 2; t++) {
				int p = (side == 0 ? t : h - 1 - t) * w + x, v = px[p * 4 + 1];
				if (gone[p] || (Pale(px, p) && (v >= 246 || Math.Abs(v - tone) <= 7))) last = t;
				else if (!Pale(px, p) || t - last > 3) break;
			}
			for (int t = 0; t <= last; t++) gone[(side == 0 ? t : h - 1 - t) * w + x] = true;
		}
	}
	// The ribbon's top is a straight line: a white stripe that lost its first pixels gets them back.
	static void RibbonTop(bool[] gone, int w, int h, int two) {
		var tops = new List<int>();
		var top = new int[w];
		for (int x = 0; x < w; x++) {
			top[x] = -1;
			for (int y = 0; y < h / 8; y++) if (!gone[y * w + x]) { top[x] = y; tops.Add(y); break; }
		}
		if (tops.Count == 0) return;
		tops.Sort();
		int line = tops[tops.Count / 2], first = -1, end = -1;
		for (int x = 0; x < w; x++) if (top[x] >= 0 && top[x] <= line + 1) { if (first < 0) first = x; end = x; }
		for (int x = first; x <= end; x++) for (int y = 0; y < line + two * 2; y++) gone[y * w + x] = y < line;
	}

	// What's left should be one medal, the same on both sides: loose specks go, and a bite out of one
	// side that the other side doesn't have is put back.
	static void Tidy(bool[] gone, int w, int h) {
		int left, right;
		OnePiece(gone, w, h, out left, out right);
		var was = (bool[])gone.Clone();
		var bite = new bool[w * h];
		int slack = w / 400, deep = w / 340;
		for (int y = 0; y < h; y++) for (int x = left; x <= right; x++) {
			if (!was[y * w + x]) continue;
			int m = left + right - x;
			bool alsoThere = false;
			for (int ny = Math.Max(0, y - slack); ny <= Math.Min(h - 1, y + slack) && !alsoThere; ny++)
				for (int nx = Math.Max(0, m - slack); nx <= Math.Min(w - 1, m + slack); nx++)
					if (was[ny * w + nx]) { alsoThere = true; break; }
			bite[y * w + x] = !alsoThere;
		}
		// only where the difference is a real bite, not a sliver (no drawing is perfectly even)
		for (int y = deep; y < h - deep; y++) for (int x = Math.Max(deep, left); x <= Math.Min(right, w - 1 - deep); x++) {
			if (!bite[y * w + x]) continue;
			bool all = true;
			for (int ny = y - deep; ny <= y + deep && all; ny++) for (int nx = x - deep; nx <= x + deep; nx++)
				if (!bite[ny * w + nx] && was[ny * w + nx]) { all = false; break; }
			if (all) for (int ny = y - deep; ny <= y + deep; ny++) for (int nx = x - deep; nx <= x + deep; nx++) gone[ny * w + nx] = false;
		}
	}
	// Keeps the biggest piece only, and says how far left and right it reaches.
	static void OnePiece(bool[] gone, int w, int h, out int left, out int right) {
		var group = new int[w * h];
		var stack = new Stack<int>();
		int groups = 0, biggest = 0, most = 0;
		for (int s = 0; s < w * h; s++) {
			if (gone[s] || group[s] != 0) continue;
			groups++; int size = 0;
			stack.Push(s);
			while (stack.Count > 0) {
				int p = stack.Pop();
				if (gone[p] || group[p] != 0) continue;
				group[p] = groups; size++;
				int x = p % w, y = p / w;
				if (x > 0) stack.Push(p - 1);
				if (x < w - 1) stack.Push(p + 1);
				if (y > 0) stack.Push(p - w);
				if (y < h - 1) stack.Push(p + w);
			}
			if (size > most) { most = size; biggest = groups; }
		}
		left = w; right = -1;
		for (int p = 0; p < w * h; p++) {
			if (group[p] != biggest) { gone[p] = true; continue; }
			left = Math.Min(left, p % w); right = Math.Max(right, p % w);
		}
	}

	// A round medal's disc is a plain oval, so its true outline is worked out from its edge (chips and
	// stray dots don't count) and used: whole inside it, clear outside it. Around the loop at the top
	// the cut stays as it was, without loose specks. Anything that isn't an oval is left alone.
	static bool Round(bool[] gone, int w, int h) {
		var xs = new List<double>(); var ys = new List<double>();
		for (int y = (int)(h * 0.46); y < h * 0.96; y++) {
			int a = -1, b = -1;
			for (int x = 0; x < w; x++) if (!gone[y * w + x]) { if (a < 0) a = x; b = x; }
			if (a < 0) continue;
			xs.Add(a / (double)w); ys.Add(y / (double)w); xs.Add((b + 1) / (double)w); ys.Add(y / (double)w);
		}
		for (int x = (int)(w * 0.25); x < w * 0.75; x++) for (int y = h - 1; y > h / 2; y--)
			if (!gone[y * w + x]) { xs.Add(x / (double)w); ys.Add((y + 1) / (double)w); break; }
		if (xs.Count < 200) return false;
		double cx = 0, cy = 0, rx = 0, ry = 0;
		var use = new bool[xs.Count];
		for (int i = 0; i < use.Length; i++) use[i] = true;
		double middle = 1;
		for (int turn = 0; turn < 8; turn++) {
			// least squares: A x2 + B y2 + C x + D y = 1
			var m = new double[4, 5];
			for (int i = 0; i < use.Length; i++) {
				if (!use[i]) continue;
				double[] v = { xs[i] * xs[i], ys[i] * ys[i], xs[i], ys[i], 1 };
				for (int r = 0; r < 4; r++) for (int c = 0; c < 5; c++) m[r, c] += v[r] * v[c];
			}
			for (int c = 0; c < 4; c++) {
				int best = c;
				for (int r = c + 1; r < 4; r++) if (Math.Abs(m[r, c]) > Math.Abs(m[best, c])) best = r;
				for (int k = 0; k < 5; k++) { double t = m[c, k]; m[c, k] = m[best, k]; m[best, k] = t; }
				if (Math.Abs(m[c, c]) < 1e-12) return false;
				for (int r = 0; r < 4; r++) if (r != c) { double f = m[r, c] / m[c, c]; for (int k = c; k < 5; k++) m[r, k] -= f * m[c, k]; }
			}
			double A = m[0, 4] / m[0, 0], B = m[1, 4] / m[1, 1], C = m[2, 4] / m[2, 2], D = m[3, 4] / m[3, 3];
			cx = -C / (2 * A); cy = -D / (2 * B);
			double size = 1 + A * cx * cx + B * cy * cy;
			if (size / A <= 0 || size / B <= 0) return false;
			rx = Math.Sqrt(size / A); ry = Math.Sqrt(size / B);
			var off = new List<double>();
			var each = new double[use.Length];
			for (int i = 0; i < use.Length; i++) {
				double ex = (xs[i] - cx) / rx, ey = (ys[i] - cy) / ry;
				each[i] = Math.Abs(Math.Sqrt(ex * ex + ey * ey) - 1);
				off.Add(each[i]);
			}
			off.Sort();
			middle = off[off.Count / 2];
			double keep = Math.Max(0.004, middle * 3);
			for (int i = 0; i < use.Length; i++) use[i] = each[i] <= keep;
		}
		if (middle > 0.004 || Math.Abs(rx / ry - 1) > 0.08) return false;
		cx *= w; cy *= w; rx *= w; ry *= w;
		rx += 0.5; ry += 0.5;
		var was = (bool[])gone.Clone();
		int k0 = Math.Max(2, w / 340);
		for (int y = 0; y < h; y++) for (int x = 0; x < w; x++) {
			double ex = (x + 0.5 - cx) / rx, ey = (y + 0.5 - cy) / ry;
			if (ex * ex + ey * ey <= 1) { gone[y * w + x] = false; continue; }
			// beside and below the disc: clear. Above it: the loop and the ribbon
			if (y > cy - ry * 0.72 || (y > cy - ry * 0.98 && Math.Abs(ex) > 0.42)) { gone[y * w + x] = true; continue; }
			if (was[y * w + x] || y < cy - ry * 1.35) continue;
			// a loose speck there: no solid square of the medal covers it
			bool held = false;
			for (int oy = -k0; oy <= k0 && !held; oy += k0) for (int ox = -k0; ox <= k0 && !held; ox += k0) {
				bool all = true;
				for (int ny = y + oy - k0; ny <= y + oy + k0 && all; ny++) for (int nx = x + ox - k0; nx <= x + ox + k0; nx++) {
					if (nx < 0 || ny < 0 || nx >= w || ny >= h) { all = false; break; }
					double qx = (nx + 0.5 - cx) / rx, qy = (ny + 0.5 - cy) / ry;
					if (was[ny * w + nx] && qx * qx + qy * qy > 1) { all = false; break; }
				}
				held = all;
			}
			if (!held) gone[y * w + x] = true;
		}
		return true;
	}
	// The ribbon is coloured to its edges: a pale line left down either side goes. Stops at the loop,
	// which sticks out past the ribbon.
	static void RibbonSides(byte[] px, bool[] gone, int w, int h) {
		for (int side = 0; side < 2; side++) {
			int step = side == 0 ? 1 : -1, before = -1;
			for (int y = 0; y < h * 0.33; y++) {
				int x = side == 0 ? 0 : w - 1;
				while (x >= 0 && x < w && gone[y * w + x]) x += step;
				if (x < 0 || x >= w) continue;
				if (y > h * 0.14 && before >= 0 && (before - x) * step > w / 120) break;
				for (int t = 0; t < w / 40; t++, x += step) {
					int i = (y * w + x) * 4;
					int mx = Math.Max(px[i], Math.Max(px[i + 1], px[i + 2])), mn = Math.Min(px[i], Math.Min(px[i + 1], px[i + 2]));
					if (gone[y * w + x] || (mn >= 96 && mx - mn <= 60)) gone[y * w + x] = true; else break;
				}
				before = x;
			}
		}
	}

	// Cuts the checkerboard away. Colour alone can't tell it from polished silver, so its pattern is
	// followed: from the two sides inward, a pale pixel is background when it repeats the background
	// already found two squares away, or one square across and one down. Metal doesn't. Returns how
	// many pixels of closed gaps (the ribbon's loops) went too, or -1 if there's no checkerboard.
	static int Cut(byte[] px, int w, int h) {
		var count = new int[256];
		for (int y = 0; y < h; y++) for (int x = 1; x < 6; x++) { int v = px[(y * w + x) * 4 + 1]; if (v < 235) count[v]++; }
		int tone = 0; for (int v = 1; v < 256; v++) if (count[v] > count[tone]) tone = v;
		if (tone < 150) return -1;
		int split = (tone + 255) / 2, close = (255 - tone) / 4;
		double side = Square(px, w, h, false, 4, split);
		if (side == 0) side = Square(px, w, h, false, w - 5, split);
		if (side == 0) return -1;
		int one = (int)Math.Round(side), two = (int)Math.Round(side * 2);
		int[] ax = { two, -two, 0, 0, one, one, -one, -one }, ay = { 0, 0, two, -two, one, -one, one, -one };
		var gone = new bool[w * h];
		var waiting = new Queue<int>();
		for (int y = 0; y < h; y++) for (int x = 0; x < two + 2; x++) {
			int p = y * w + x, q = y * w + w - 1 - x;
			if (Pale(px, p)) { gone[p] = true; waiting.Enqueue(p); }
			if (Pale(px, q)) { gone[q] = true; waiting.Enqueue(q); }
		}
		while (waiting.Count > 0) {
			int from = waiting.Dequeue(), fx = from % w, fy = from / w;
			for (int e = 0; e < 4; e++) {
				int x = fx + (e == 0 ? 1 : e == 1 ? -1 : 0), y = fy + (e == 2 ? 1 : e == 3 ? -1 : 0);
				if (x < 0 || y < 0 || x >= w || y >= h) continue;
				int p = y * w + x;
				if (gone[p] || !Pale(px, p)) continue;
				int same = 0, asked = 0, v = px[p * 4 + 1];
				for (int k = 0; k < 8; k++) {
					int sx = x + ax[k], sy = y + ay[k];
					if (sx < 1 || sy < 1 || sx >= w - 1 || sy >= h - 1 || !gone[sy * w + sx]) continue;
					asked++;
					// (a square isn't a whole number of pixels, so the place beside counts too)
					int q = sy * w + sx, best = 999;
					foreach (int near1 in new[] { q, q - 1, q + 1, q - w, q + w })
						best = Math.Min(best, Math.Abs(px[near1 * 4 + 1] - v));
					if (best <= close) same++;
				}
				// (above the ribbon and below the medal there's only a thin strip, with one place to ask)
				bool strip = (y < two || y >= h - two) && asked == 1 && same == 1;
				if (strip || (same >= 2 && same * 3 >= asked * 2)) { gone[p] = true; waiting.Enqueue(p); }
			}
		}
		Ends(px, gone, w, h, tone, two);
		Tidy(gone, w, h);
		RibbonTop(gone, w, h, two);
		// the gaps in the ribbon's loops: closed pale patches with the same alternating squares
		int closed = 0;
		var seen = (bool[])gone.Clone();
		var stack = new Stack<int>();
		var inPart = new int[w * h];
		for (int s = 0; s < w * h; s++) {
			if (seen[s] || !Pale(px, s)) continue;
			var part = new List<int>();
			double my = 0; int white = 0;
			stack.Push(s);
			while (stack.Count > 0) {
				int p = stack.Pop();
				if (seen[p] || !Pale(px, p)) continue;
				seen[p] = true; part.Add(p); inPart[p] = s + 1;
				int x = p % w, y = p / w;
				my += y; if (px[p * 4 + 1] > split) white++;
				if (x > 0) stack.Push(p - 1);
				if (x < w - 1) stack.Push(p + 1);
				if (y > 0) stack.Push(p - w);
				if (y < h - 1) stack.Push(p + w);
			}
			my /= part.Count * (double)h;
			if (part.Count < w * h / 8000 || my < 0.18 || my > 0.42) continue;
			int pairs = 0, turned = 0;
			foreach (int p in part) if (p % w + one < w && inPart[p + one] == s + 1) {
				pairs++;
				if ((px[p * 4 + 1] > split) != (px[(p + one) * 4 + 1] > split)) turned++;
			}
			if (white > part.Count * 0.25 && white < part.Count * 0.75 && turned > pairs * 0.7) {
				foreach (int p in part) gone[p] = true;
				closed += part.Count;
			}
		}
		// up to the medal's edge: light, colourless pixels within a few of the background go too
		int reach = Math.Max(2, (int)Math.Round(w / 400.0));
		for (int pass = 0; pass < reach; pass++) {
			var add = new List<int>();
			for (int y = 1; y < h - 1; y++) for (int x = 1; x < w - 1; x++) {
				int p = y * w + x, i = p * 4;
				if (gone[p] || !(gone[p - 1] || gone[p + 1] || gone[p - w] || gone[p + w])) continue;
				int mx = Math.Max(px[i], Math.Max(px[i + 1], px[i + 2])), mn = Math.Min(px[i], Math.Min(px[i + 1], px[i + 2]));
				if (mn >= tone - 16 && mx - mn <= 14) add.Add(p);
			}
			foreach (int p in add) gone[p] = true;
		}
		RibbonSides(px, gone, w, h);
		Round(gone, w, h);
		// the medal's outermost pixels are mixed with the checkerboard: the first goes, the second fades
		var near = new byte[w * h];
		for (int y = 0; y < h; y++) for (int x = 0; x < w; x++) {
			int p = y * w + x;
			if (gone[p]) continue;
			for (int dy = -2; dy <= 2; dy++) for (int dx = -2; dx <= 2; dx++) {
				int nx = x + dx, ny = y + dy;
				if (nx < 0 || ny < 0 || nx >= w || ny >= h || !gone[ny * w + nx]) continue;
				int ring = Math.Max(Math.Abs(dx), Math.Abs(dy));
				byte v = (byte)(ring == 1 ? 2 : 1);
				if (v > near[p]) near[p] = v;
			}
		}
		for (int p = 0; p < w * h; p++) if (near[p] == 2) gone[p] = true;
		int l0, r0; OnePiece(gone, w, h, out l0, out r0);
		for (int p = 0; p < w * h; p++) {
			if (gone[p]) px[p * 4 + 3] = 0;
			else if (near[p] == 1) px[p * 4 + 3] = (byte)(px[p * 4 + 3] / 2);
		}
		return closed;
	}

	// The medal alone, centred in a see-through square. The note says what was done.
	public static Bitmap Ready(Bitmap src, out string note) {
		int w = src.Width, h = src.Height;
		var px = Read(src);
		if (SeeThrough(src)) note = "already see-through";
		else {
			int closed = Cut(px, w, h);
			note = closed < 0 ? "NO checkerboard found: background left as it is"
				: "background cut away" + (closed > 0 ? " (and " + closed + " px in the loops)" : "");
		}
		int x0 = w, y0 = h, x1 = -1, y1 = -1;
		for (int y = 0; y < h; y++) for (int x = 0; x < w; x++) if (px[(y * w + x) * 4 + 3] > 40) {
			if (x < x0) x0 = x; if (x > x1) x1 = x; if (y < y0) y0 = y; if (y > y1) y1 = y;
		}
		var cut = new Bitmap(w, h, PixelFormat.Format32bppArgb);
		Write(cut, px);
		double bw = x1 - x0 + 1, bh = y1 - y0 + 1, k = OUT * FILL / Math.Max(bw, bh);
		var o = new Bitmap(OUT, OUT, PixelFormat.Format32bppArgb);
		using (var g = Graphics.FromImage(o)) {
			g.InterpolationMode = InterpolationMode.HighQualityBicubic;
			g.PixelOffsetMode = PixelOffsetMode.HighQuality;
			g.CompositingMode = CompositingMode.SourceCopy;
			g.DrawImage(cut, new RectangleF((float)((OUT - bw * k) / 2), (float)((OUT - bh * k) / 2), (float)(bw * k), (float)(bh * k)),
				new RectangleF(x0, y0, (float)bw, (float)bh), GraphicsUnit.Pixel);
		}
		cut.Dispose();
		return o;
	}

	// Soft greys: brightness kept as shading, squeezed into a light range so the copy reads as
	// "not yet" beside the full-colour medals. The outline stays the same.
	public static Bitmap Grey(Bitmap src) {
		var px = Read(src);
		for (int i = 0; i < px.Length; i += 4) {
			double lum = 0.114 * px[i] + 0.587 * px[i + 1] + 0.299 * px[i + 2];
			byte v = (byte)Math.Round(150 + lum * 0.38);
			px[i] = (byte)Math.Min(255, v + 4); // a touch cool, like the drawn locked medal
			px[i + 1] = v;
			px[i + 2] = (byte)Math.Max(0, v - 3);
		}
		var o = new Bitmap(src.Width, src.Height, PixelFormat.Format32bppArgb);
		Write(o, px);
		return o;
	}
}
"@
}

$png = [System.Drawing.Imaging.ImageFormat]::Png
$made = 0; $kept = 0
$files = Get-ChildItem -Path $Source -Filter *.png -File | Sort-Object Name
if ($Only.Count -gt 0) { $files = $files | Where-Object { $Only -contains $_.BaseName } }
foreach ($f in $files) {
	$notes = @()
	if (-not $ids.ContainsKey($f.BaseName)) { $notes += "no achievement has this id yet" }
	$target = Join-Path $ready $f.Name
	$grey = Join-Path $locked $f.Name
	if (-not $Force -and (Test-Path $target) -and (Test-Path $grey)) {
		$kept++
		continue
	}
	$img = [System.Drawing.Bitmap]::FromFile($f.FullName)
	try {
		if ($img.Width -ne $img.Height) { $notes += "not square ($($img.Width) x $($img.Height))" }
		if ([Math]::Min($img.Width, $img.Height) -lt 512) { $notes += "small ($($img.Width) px; 1024 is best)" }
		$note = ""
		$medal = [MedalPicture]::Ready($img, [ref]$note)
		$copy = [MedalPicture]::Grey($medal)
		$medal.Save($target, $png)
		$copy.Save($grey, $png)
		$medal.Dispose(); $copy.Dispose()
		$made++
		Write-Output ("{0}: {1}" -f $f.BaseName, ((@($note) + $notes) -join "; "))
	} finally {
		$img.Dispose()
	}
}

$missing = @($ids.Keys | Where-Object { -not (Test-Path (Join-Path $Source "$_.png")) } | Sort-Object)
Write-Output ("{0} made, {1} already there." -f $made, $kept)
if ($missing.Count -gt 0) {
	Write-Output ("No picture yet (these keep the drawn medal): {0}" -f ($missing -join ", "))
}

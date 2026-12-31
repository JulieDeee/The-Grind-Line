// Draws the parts that academy-rooms.luau writes (scene): a small path tracer, so the rooms' light, floors and
// clear ways can be judged before Studio. Planning only (how to run it: the head of academy-rooms.luau).
using System; using System.Collections; using System.Collections.Generic; using System.Drawing; using System.Drawing.Drawing2D; using System.Drawing.Imaging; using System.Drawing.Text;
using System.IO; using System.Threading.Tasks; using System.Web.Script.Serialization;

public class Prim {
  public int Kind; // 0 box, 1 wedge, 2 cylinder along its X, 3 ball
  public double[] C, R, U, B, H, Col, Lo, Hi; public string Mat, Name; public double T, Glow; public double[] Pic; public int PW, PH, Face = -1;
}
public struct Hit { public double T; public Prim P; public double Nx, Ny, Nz, Lx, Ly, Lz; }

public static class Rooms {
  static List<Prim> all; static Prim[] ps; static int[] left, right, from, count; static double[][] lo, hi; static int nodes;
  static List<Prim> lamps; public static double SpotY = -1; static double[][] spots = new double[0][]; static double[][] golds = new double[0][];
  static double D(object o) { return Convert.ToDouble(o); }
  static double[] A(object o) { var l = (IList)o; var r = new double[l.Count]; for (int i = 0; i < r.Length; i++) r[i] = D(l[i]); return r; }

  static Prim Make(int kind, double[] c, double[] r, double[] u, double[] b, double[] s, double[] col, string mat, string name, double t) {
    var p = new Prim { Kind = kind, C = c, R = r, U = u, B = b, H = new[] { s[0] / 2, s[1] / 2, s[2] / 2 }, Col = new[] { Lin(col[0]), Lin(col[1]), Lin(col[2]) }, Mat = mat, Name = name, T = t };
    if (kind == 2) { p.H[1] = p.H[2] = Math.Min(p.H[1], p.H[2]); } if (kind == 3) { double m = Math.Min(p.H[0], Math.Min(p.H[1], p.H[2])); p.H = new[] { m, m, m }; }
    p.Lo = new double[3]; p.Hi = new double[3];
    for (int i = 0; i < 3; i++) { double h = Math.Abs(r[i]) * p.H[0] + Math.Abs(u[i]) * p.H[1] + Math.Abs(b[i]) * p.H[2] + 1e-4; p.Lo[i] = c[i] - h; p.Hi[i] = c[i] + h; }
    return p; }
  static double Lin(double c) { return c <= 0.04045 ? c / 12.92 : Math.Pow((c + 0.055) / 1.055, 2.4); }
  static double Srgb(double c) { c = Math.Max(0, Math.Min(1, c)); return c <= 0.0031308 ? c * 12.92 : 1.055 * Math.Pow(c, 1 / 2.4) - 0.055; }
  public static void Box(double x0, double y0, double z0, double x1, double y1, double z1, double r, double g, double b, string mat, string name) {
    all.Add(Make(0, new[] { (x0 + x1) / 2, (y0 + y1) / 2, (z0 + z1) / 2 }, new[] { 1.0, 0, 0 }, new[] { 0, 1.0, 0 }, new[] { 0, 0, 1.0 }, new[] { x1 - x0, y1 - y0, z1 - z0 }, new[] { r / 255, g / 255, b / 255 }, mat, name, 0)); }
  // a rod or limb between two points
  public static void Limb(double[] a, double[] b, double w, double[] rgb) {
    var d = new[] { b[0] - a[0], b[1] - a[1], b[2] - a[2] }; double l = Math.Sqrt(d[0] * d[0] + d[1] * d[1] + d[2] * d[2]); for (int i = 0; i < 3; i++) d[i] /= l;
    var up = Math.Abs(d[1]) < 0.9 ? new[] { 0, 1.0, 0 } : new[] { 1.0, 0, 0 }; var r = N(X(up, d)); var u = X(d, r);
    all.Add(Make(2, new[] { (a[0] + b[0]) / 2, (a[1] + b[1]) / 2, (a[2] + b[2]) / 2 }, d, r, u, new[] { l, w, w }, new[] { rgb[0] / 255, rgb[1] / 255, rgb[2] / 255 }, "SmoothPlastic", "Player", 0)); }
  public static void Ball(double x, double y, double z, double d, double[] rgb) { all.Add(Make(3, new[] { x, y, z }, new[] { 1.0, 0, 0 }, new[] { 0, 1.0, 0 }, new[] { 0, 0, 1.0 }, new[] { d, d, d }, new[] { rgb[0] / 255, rgb[1] / 255, rgb[2] / 255 }, "SmoothPlastic", "Player", 0)); }
  static double[] X(double[] a, double[] b) { return new[] { a[1] * b[2] - a[2] * b[1], a[2] * b[0] - a[0] * b[2], a[0] * b[1] - a[1] * b[0] }; }
  static double[] N(double[] a) { double l = Math.Sqrt(a[0] * a[0] + a[1] * a[1] + a[2] * a[2]); return new[] { a[0] / l, a[1] / l, a[2] / l }; }

  // An ordinary player, 5.3 tall, sweeping: for scale. `turn`: the way they face, in degrees from north toward east.
  public static void Player(double x, double y, double z, double turn) {
    double t = turn * Math.PI / 180; Func<double, double, double, double[]> P = (r, u, f) => new[] { x + r * Math.Cos(t) + f * Math.Sin(t), y + u, z + r * Math.Sin(t) - f * Math.Cos(t) };
    var skin = new[] { 176.0, 124, 92 }; var shirt = new[] { 24.0, 128, 92 }; var trousers = new[] { 52.0, 60, 84 }; var shoe = new[] { 240.0, 240, 240 }; var hair = new[] { 50.0, 34, 26 };
    foreach (double s in new[] { -1.0, 1 }) { Limb(P(0.32 * s, 2.5, 0), P(0.36 * s, 0.35, s * 0.35), 0.62, trousers); Limb(P(0.36 * s, 0.2, s * 0.35 - 0.2), P(0.36 * s, 0.2, s * 0.35 + 0.45), 0.4, shoe); }
    Limb(P(0, 2.3, 0), P(0, 4.0, 0.12), 1.15, shirt); Ball(P(0, 4.8, 0.2)[0], P(0, 4.8, 0.2)[1], P(0, 4.8, 0.2)[2], 1.05, skin); var h = P(0, 4.98, 0.08); Ball(h[0], h[1], h[2], 1.08, hair);
    Limb(P(-0.6, 3.7, 0.1), P(-0.2, 2.9, 1.0), 0.36, shirt); Limb(P(0.6, 3.7, 0.1), P(0.1, 3.5, 0.85), 0.36, shirt);
    Limb(P(0.02, 4.2, 0.6), P(0, 0.35, 2.7), 0.13, new[] { 196.0, 150, 96 }); Limb(P(-1.0, 0.22, 2.75), P(1.0, 0.22, 2.75), 0.42, new[] { 40.0, 44, 50 }); }

  public static void Load(string file, double yTop, double yLow) {
    var js = new JavaScriptSerializer { MaxJsonLength = int.MaxValue }; all = new List<Prim>();
    foreach (Dictionary<string, object> o in (IList)js.DeserializeObject(File.ReadAllText(file))) {
      var c = A(o["c"]); var s = A(o["s"]); string shape = (string)o["shape"], mat = (string)o["material"], name = (string)o["name"];
      if (c[1] - Math.Min(s[1], 40) / 2 > yTop && Math.Abs(((double[])A(o["u"]))[1]) > 0.9) continue;
      if (c[1] > yTop + 6 || c[1] < yLow) continue;
      // (a wall is cut off level at the cut)
      if (Math.Abs(A(o["u"])[1]) > 0.99 && !(bool)o["wedge"] && shape == "Block" && (string)o["face"] == "") { double b0 = Math.Max(c[1] - s[1] / 2, yLow), b1 = Math.Min(c[1] + s[1] / 2, yTop); if (b1 <= b0) continue; c[1] = (b0 + b1) / 2; s[1] = b1 - b0; }
      int kind = (bool)o["wedge"] ? 1 : shape == "Cylinder" ? 2 : shape == "Ball" ? 3 : 0; double t = D(o["t"]);
      var p = Make(kind, c, A(o["r"]), A(o["u"]), A(o["b"]), s, A(o["col"]), mat, name, t);
      if (mat == "Neon") p.Glow = name == "SimScreen" ? 0.9 : name == "VendingGlass" ? 0.8 : 3.2;
      string face = (string)o["face"]; if (face != "") Paint(p, face, D(o["pps"]), (IList)o["texts"], s);
      if (p.T >= 1 && p.Pic == null) continue; all.Add(p); }
  }
  static void Paint(Prim p, string face, double pps, IList texts, double[] s) {
    p.Face = face == "Right" ? 0 : face == "Left" ? 1 : face == "Top" ? 2 : face == "Bottom" ? 3 : face == "Back" ? 4 : 5;
    double w = p.Face < 2 ? s[2] : p.Face < 4 ? s[2] : s[0], h = p.Face < 2 ? s[1] : p.Face < 4 ? s[0] : s[1]; if (p.Face == 2 || p.Face == 3) return;
    double k = 60 / pps * (w < 4 ? 1.6 : 1); double sw = w * pps, sh = h * pps; int W = (int)(sw * k), H = (int)(sh * k); if (W < 2 || H < 2) return;
    using (var bmp = new Bitmap(W, H, PixelFormat.Format32bppArgb)) { using (var g = Graphics.FromImage(bmp)) { g.SmoothingMode = SmoothingMode.AntiAlias; g.TextRenderingHint = TextRenderingHint.AntiAliasGridFit; g.Clear(Color.FromArgb(0, 0, 0, 0));
      foreach (Dictionary<string, object> t in texts) { float x = (float)((D(t["xs"]) * sw + D(t["xo"])) * k), y = (float)((D(t["ys"]) * sh + D(t["yo"])) * k), tw = (float)((D(t["ws"]) * sw + D(t["wo"])) * k), th = (float)((D(t["hs"]) * sh + D(t["ho"])) * k);
        var br = new SolidBrush(Color.FromArgb(255, (int)(D(t["r"]) * 255), (int)(D(t["g"]) * 255), (int)(D(t["b"]) * 255))); string str = (string)t["text"];
        if (str == "") { if ((bool)t["round"]) g.FillEllipse(br, x, y, tw, th); else g.FillRectangle(br, x, y, tw, th); if (!(bool)t["round"]) { } }
        else { float size = (bool)t["scaled"] ? th * 0.8f : (float)(D(t["size"]) * k); var fmt = new StringFormat { LineAlignment = StringAlignment.Center, Alignment = (bool)t["left"] ? StringAlignment.Near : StringAlignment.Center };
          if ((bool)t["scaled"]) { fmt.FormatFlags = StringFormatFlags.NoWrap; for (;;) { using (var f = new Font("Bahnschrift", size, FontStyle.Bold, GraphicsUnit.Pixel)) { if (g.MeasureString(str, f, 9999, fmt).Width <= tw * 1.02 || size < 4) break; } size *= 0.95f; } }
          else size *= 0.86f;
          using (var f = new Font("Bahnschrift", size, FontStyle.Bold, GraphicsUnit.Pixel)) g.DrawString(str, f, br, new RectangleF(x - tw * 0.02f, y - th * 0.2f, tw * 1.04f, th * 1.4f), fmt); } } }
      p.PW = W; p.PH = H; p.Pic = new double[W * H * 4]; for (int y = 0; y < H; y++) for (int x = 0; x < W; x++) { var c = bmp.GetPixel(x, y); int i = (y * W + x) * 4; p.Pic[i] = Lin(c.R / 255.0); p.Pic[i + 1] = Lin(c.G / 255.0); p.Pic[i + 2] = Lin(c.B / 255.0); p.Pic[i + 3] = c.A / 255.0; } }
  }

  // ---- the tree
  static void Build() {
    Box(-900, -1, -1100, -500, -0.02, -600, 104, 148, 78, "Grass", "Outside"); ps = all.ToArray(); int n = ps.Length; left = new int[2 * n]; right = new int[2 * n]; from = new int[2 * n]; count = new int[2 * n]; lo = new double[2 * n][]; hi = new double[2 * n][]; nodes = 0; Split(0, n);
    lamps = new List<Prim>(); foreach (var p in ps) if (p.Glow > 3) lamps.Add(p); }
  static int Split(int a, int b) { int me = nodes++; lo[me] = new[] { 1e9, 1e9, 1e9 }; hi[me] = new[] { -1e9, -1e9, -1e9 };
    for (int i = a; i < b; i++) for (int k = 0; k < 3; k++) { lo[me][k] = Math.Min(lo[me][k], ps[i].Lo[k]); hi[me][k] = Math.Max(hi[me][k], ps[i].Hi[k]); }
    if (b - a <= 3) { from[me] = a; count[me] = b - a; return me; }
    int ax = 0; double best = -1; for (int k = 0; k < 3; k++) { double l = 1e9, h = -1e9; for (int i = a; i < b; i++) { double c = ps[i].Lo[k] + ps[i].Hi[k]; l = Math.Min(l, c); h = Math.Max(h, c); } if (h - l > best) { best = h - l; ax = k; } }
    Array.Sort(ps, a, b - a, Comparer<Prim>.Create((p, q) => (p.Lo[ax] + p.Hi[ax]).CompareTo(q.Lo[ax] + q.Hi[ax]))); int m = (a + b) / 2; count[me] = 0; left[me] = Split(a, m); right[me] = Split(m, b); return me; }

  static bool Inter(Prim p, double ox, double oy, double oz, double dx, double dy, double dz, double max, ref Hit h) {
    double px = ox - p.C[0], py = oy - p.C[1], pz = oz - p.C[2]; double[] R = p.R, U = p.U, B = p.B, H = p.H;
    double x = px * R[0] + py * R[1] + pz * R[2], y = px * U[0] + py * U[1] + pz * U[2], z = px * B[0] + py * B[1] + pz * B[2];
    double a = dx * R[0] + dy * R[1] + dz * R[2], b = dx * U[0] + dy * U[1] + dz * U[2], c = dx * B[0] + dy * B[1] + dz * B[2];
    double t0 = -1e18, t1 = 1e18, nx = 0, ny = 0, nz = 0, mx = 0, my = 0, mz = 0; const double E = 1e-12;
    if (p.Kind == 3) { double bb = x * a + y * b + z * c, cc = x * x + y * y + z * z - H[0] * H[0], q = bb * bb - cc; if (q < 0) return false; q = Math.Sqrt(q); double t = -bb - q; if (t < 1e-4) return false; if (t >= max) return false; nx = (x + a * t) / H[0]; ny = (y + b * t) / H[0]; nz = (z + c * t) / H[0]; t0 = t; }
    else {
      for (int k = 0; k < 3; k++) { if (p.Kind == 2 && k > 0) break; double o = k == 0 ? x : k == 1 ? y : z, d = k == 0 ? a : k == 1 ? b : c; if (Math.Abs(d) < E) { if (Math.Abs(o) > H[k]) return false; continue; }
        double u = (-H[k] - o) / d, v = (H[k] - o) / d, s = -1; if (u > v) { double w = u; u = v; v = w; s = 1; } if (u > t0) { t0 = u; nx = k == 0 ? s : 0; ny = k == 1 ? s : 0; nz = k == 2 ? s : 0; } if (v < t1) { t1 = v; mx = k == 0 ? -s : 0; my = k == 1 ? -s : 0; mz = k == 2 ? -s : 0; } }
      if (p.Kind == 2) { double r = H[1], qa = b * b + c * c, qb = y * b + z * c, qc = y * y + z * z - r * r; if (qa < E) { if (qc > 0) return false; } else { double q = qb * qb - qa * qc; if (q < 0) return false; q = Math.Sqrt(q); double u = (-qb - q) / qa, v = (-qb + q) / qa; if (u > t0) { t0 = u; nx = 0; ny = (y + b * u) / r; nz = (z + c * u) / r; } if (v < t1) t1 = v; } }
      if (p.Kind == 1) { double ly = 1 / H[1], lz = -1 / H[2], l = Math.Sqrt(ly * ly + lz * lz); ly /= l; lz /= l; double o = y * ly + z * lz, d = b * ly + c * lz; if (Math.Abs(d) < E) { if (o > 0) return false; } else { double t = -o / d; if (d < 0) { if (t > t0) { t0 = t; nx = 0; ny = ly; nz = lz; } } else if (t < t1) t1 = t; } }
      if (t0 > t1 || t0 < 1e-4 || t0 >= max) return false; }
    h.T = t0; h.P = p; h.Lx = x + a * t0; h.Ly = y + b * t0; h.Lz = z + c * t0; h.Nx = nx * R[0] + ny * U[0] + nz * B[0]; h.Ny = nx * R[1] + ny * U[1] + nz * B[1]; h.Nz = nx * R[2] + ny * U[2] + nz * B[2]; return true; }

  static bool Trace(double ox, double oy, double oz, double dx, double dy, double dz, double max, ref Hit h, int[] st, bool shadow) {
    double ix = 1 / dx, iy = 1 / dy, iz = 1 / dz; int n = 0; st[n++] = 0; bool hit = false;
    while (n > 0) { int q = st[--n]; double[] l = lo[q], g = hi[q]; double a = (l[0] - ox) * ix, b = (g[0] - ox) * ix, t0 = Math.Min(a, b), t1 = Math.Max(a, b); a = (l[1] - oy) * iy; b = (g[1] - oy) * iy; t0 = Math.Max(t0, Math.Min(a, b)); t1 = Math.Min(t1, Math.Max(a, b)); a = (l[2] - oz) * iz; b = (g[2] - oz) * iz; t0 = Math.Max(t0, Math.Min(a, b)); t1 = Math.Min(t1, Math.Max(a, b));
      if (t1 < Math.Max(t0, 0) || t0 > max) continue;
      if (count[q] > 0) { for (int i = from[q]; i < from[q] + count[q]; i++) { var p = ps[i]; if (shadow && (p.T > 0.2 || p.Glow > 0)) continue; if (Inter(p, ox, oy, oz, dx, dy, dz, max, ref h)) { max = h.T; hit = true; if (shadow) return true; } } }
      else { st[n++] = left[q]; st[n++] = right[q]; } }
    return hit; }

  static double Hash(int x, int y) { uint h = (uint)(x * 374761393 + y * 668265263); h = (h ^ (h >> 13)) * 1274126177; return ((h ^ (h >> 16)) & 0xffff) / 65535.0; }
  static double Noise(double x, double y) { int a = (int)Math.Floor(x), b = (int)Math.Floor(y); double u = x - a, v = y - b; u = u * u * (3 - 2 * u); v = v * v * (3 - 2 * v); return (Hash(a, b) * (1 - u) + Hash(a + 1, b) * u) * (1 - v) + (Hash(a, b + 1) * (1 - u) + Hash(a + 1, b + 1) * u) * v; }

  // the colour of a hit; a: how much of it is there (glass lets most through)
  static void Colour(ref Hit h, double x, double y, double z, double[] o) {
    var p = h.P; double r = p.Col[0], g = p.Col[1], b = p.Col[2], a = 1 - p.T, k = 1;
    if (p.Mat == "WoodPlanks" && h.Ny > 0.9) { double w = 1.0, row = Math.Floor(z / w), off = Hash((int)row, 7) * 9; double q = z / w - row, along = (x + off) / 8.5, c = along - Math.Floor(along); int id = (int)Math.Floor(along);
      k = 0.86 + 0.26 * Hash(id * 31 + (int)row, 5) + 0.12 * (Noise(x * 0.7 + id * 13, z * 7) - 0.5) + 0.08 * (Noise(x * 3, z * 24) - 0.5); if (q < 0.035 || q > 0.965 || c < 0.005) k *= 0.6; }
    else if (p.Mat == "Wood") k = 0.93 + 0.16 * (Noise(x * 1.2 + z * 1.2, (z - x) * 5) - 0.5) + 0.03;
    else if (p.Mat == "Fabric") k = 0.42 + 0.36 * Noise(x * 9, z * 9); // (as it reads in Studio: far darker than its colour)
    else if (p.Mat == "Slate") k = 0.86 + 0.22 * Noise(x * 2.6, z * 2.6) - 0.1 * Noise(x * 9, z * 9);
    else if (p.Name == "Vinyl" && h.Ny > 0.9) { k = 0.95 + 0.1 * (Noise(x * 14, z * 14) - 0.5) + 0.05 * Noise(x * 1.1, z * 1.1); double sx = x / 6 - Math.Floor(x / 6), sz = z / 6 - Math.Floor(z / 6); if (sx < 0.006 || sz < 0.006) k *= 0.86; }
    r *= k; g *= k; b *= k;
    if (h.Ny > 0.9 && Math.Abs(y - SpotY) < 0.12) { double d = 0; foreach (var s in spots) { double u = x - s[0], v = z - s[1], q = (u * u + v * v) / (s[2] * s[2]); if (q < 1) { double e = (1 - q) * (0.35 + 0.95 * Noise(x * 2.2 + s[0], z * 2.2 + s[1])) * (0.6 + 0.6 * Noise(x * 11, z * 11)); d = 1 - (1 - d) * (1 - Math.Min(0.8, e)); } }
      r = r * (1 - d) + Lin(70 / 255.0) * d; g = g * (1 - d) + Lin(66 / 255.0) * d; b = b * (1 - d) + Lin(62 / 255.0) * d;
      foreach (var s in golds) { double u = x - s[0], v = z - s[1], q = Math.Sqrt(u * u + v * v); if (q < s[2]) { r = 0.91; g = 0.48; b = 0.047; } } }
    if (p.Pic != null) { double u = 0, v = (p.H[1] - h.Ly) / (2 * p.H[1]); bool on = false;
      if (p.Face == 0 && h.Lx > p.H[0] - 1e-3) { u = (p.H[2] - h.Lz) / (2 * p.H[2]); on = true; } if (p.Face == 1 && h.Lx < -p.H[0] + 1e-3) { u = (h.Lz + p.H[2]) / (2 * p.H[2]); on = true; }
      if (p.Face == 4 && h.Lz > p.H[2] - 1e-3) { u = (h.Lx + p.H[0]) / (2 * p.H[0]); on = true; } if (p.Face == 5 && h.Lz < -p.H[2] + 1e-3) { u = (p.H[0] - h.Lx) / (2 * p.H[0]); on = true; }
      if (on) { int i = (Math.Min(p.PH - 1, Math.Max(0, (int)(v * p.PH))) * p.PW + Math.Min(p.PW - 1, Math.Max(0, (int)(u * p.PW)))) * 4; double q = p.Pic[i + 3]; r = r * (1 - q) + p.Pic[i] * q; g = g * (1 - q) + p.Pic[i + 1] * q; b = b * (1 - q) + p.Pic[i + 2] * q; } }
    o[0] = r; o[1] = g; o[2] = b; o[3] = a; }

  static void Sky(double dy, double[] o) { double t = Math.Max(0, Math.Min(1, dy * 1.6 + 0.15)); o[0] = 1.25 - 0.75 * t; o[1] = 1.35 - 0.5 * t; o[2] = 1.45 - 0.1 * t; }

  // first: the first matt surface met (its colour, the way it faces, where it is); sum: the light that reaches it, or shines by itself
  static void Path(double ox, double oy, double oz, double dx, double dy, double dz, Random rnd, int[] st, double[] col, double[] sum, double[] first, bool open) {
    first[0] = -1; double tr = 1, tg = 1, tb = 1; sum[0] = sum[1] = sum[2] = 0; bool direct = true; int bounces = 0;
    for (int step = 0; step < 14; step++) { var h = new Hit(); if (!Trace(ox, oy, oz, dx, dy, dz, 1e9, ref h, st, false)) { if (direct && open) { col[0] = col[1] = col[2] = 0.93; } else if (open) { col[0] = 0.62; col[1] = 0.6; col[2] = 0.57; } else Sky(dy, col); sum[0] += tr * col[0]; sum[1] += tg * col[1]; sum[2] += tb * col[2]; return; }
      double x = ox + dx * h.T, y = oy + dy * h.T, z = oz + dz * h.T; Colour(ref h, x, y, z, col);
      if (h.P.Glow > 0) { double g = h.P.Glow; if (g > 3) { if (direct) { sum[0] += tr * 1.15; sum[1] += tg * 1.12; sum[2] += tb * 1.02; } } else { sum[0] += tr * col[0] * g; sum[1] += tg * col[1] * g; sum[2] += tb * col[2] * g; } return; }
      if (col[3] < 1) { ox = x + dx * 1e-3; oy = y + dy * 1e-3; oz = z + dz * 1e-3; if (h.P.Mat == "Glass") { tr *= 0.9; tg *= 0.95; tb *= 0.97; } continue; }
      if (h.P.Name == "Outside") { if (open) { sum[0] += tr * 0.72; sum[1] += tg * 0.72; sum[2] += tb * 0.71; return; } sum[0] += tr * 0.34; sum[1] += tg * 0.5; sum[2] += tb * 0.26; return; }
      double nx = h.Nx, ny = h.Ny, nz = h.Nz; ox = x + nx * 2e-3; oy = y + ny * 2e-3; oz = z + nz * 2e-3;
      if (direct) { first[0] = col[0] * tr; first[1] = col[1] * tg; first[2] = col[2] * tb; first[3] = nx; first[4] = ny; first[5] = nz; first[6] = x; first[7] = y; first[8] = z; tr = tg = tb = 1; } else { tr *= col[0]; tg *= col[1]; tb *= col[2]; } direct = false;
      // the ceiling's panels: one at random
      if (lamps.Count > 0) { var p = lamps[rnd.Next(lamps.Count)]; double lx = p.C[0] + (rnd.NextDouble() * 2 - 1) * p.H[0] - ox, ly = p.Lo[1] - 0.01 - oy, lz = p.C[2] + (rnd.NextDouble() * 2 - 1) * p.H[2] - oz, d2 = lx * lx + ly * ly + lz * lz, d = Math.Sqrt(d2); lx /= d; ly /= d; lz /= d; double c1 = lx * nx + ly * ny + lz * nz;
        if (c1 > 0 && ly > 0) { var s = new Hit(); if (!Trace(ox, oy, oz, lx, ly, lz, d - 0.02, ref s, st, true)) { double e = 6.0 * c1 * ly * (4 * p.H[0] * p.H[2]) / (d2 + 1) * lamps.Count / Math.PI; sum[0] += tr * e; sum[1] += tg * e * 0.975; sum[2] += tb * e * 0.92; } } }
      // Roblox's own even light
      sum[0] += tr * 0.13; sum[1] += tg * 0.13; sum[2] += tb * 0.135;
      if (++bounces > 2) return;
      double u1 = rnd.NextDouble(), ph = rnd.NextDouble() * 2 * Math.PI, sr = Math.Sqrt(u1), sz = Math.Sqrt(1 - u1); double ax = Math.Abs(nx) > 0.6 ? 0 : 1, ay = ax == 1 ? 0 : 1; double bx = ay * nz, by = -ax * nz, bz = ax * ny - ay * nx, bl = Math.Sqrt(bx * bx + by * by + bz * bz); bx /= bl; by /= bl; bz /= bl; double cx = ny * bz - nz * by, cy = nz * bx - nx * bz, cz = nx * by - ny * bx;
      double ca = Math.Cos(ph) * sr, sa = Math.Sin(ph) * sr; dx = bx * ca + cx * sa + nx * sz; dy = by * ca + cy * sa + ny * sz; dz = bz * ca + cz * sa + nz * sz; } }

  public static void Marks(double y, double[][] dust, double[][] gold) { SpotY = y; spots = dust; golds = gold; }
  static double[] Nums(string t) { var a = t.Split(new[] { ',', ' ' }, StringSplitOptions.RemoveEmptyEntries); var r = new double[a.Length]; for (int i = 0; i < r.Length; i++) r[i] = double.Parse(a[i], System.Globalization.CultureInfo.InvariantCulture); return r; }
  static double[][] Sets(string t, int n) { var a = Nums(t); var r = new double[a.Length / n][]; for (int i = 0; i < r.Length; i++) { r[i] = new double[n]; Array.Copy(a, i * n, r[i], 0, n); } return r; }
  // One picture per line of the file: scene | out | eye x y z | at x y z | field of view | wide high | samples | cut above, cut below | players (x y z turn ...) | marks' height | dust (x z r ...) | gold (x z r ...)
  public static void Main(string[] args) {
    foreach (var line in File.ReadAllLines(args[0])) { if (line.Trim() == "" || line[0] == '#') continue; var f = line.Split('|'); var cut = Nums(f[7]); var size = Nums(f[5]); var began = DateTime.Now;
      Load(f[0].Trim(), cut[0], cut[1]); foreach (var m in Sets(f[8], 4)) Player(m[0], m[1], m[2], m[3]); if (f[9].Trim() != "") Marks(Nums(f[9])[0], Sets(f[10], 3), Sets(f[11], 3)); else Marks(-1, new double[0][], new double[0][]);
      Shot(f[1].Trim(), Nums(f[2]), Nums(f[3]), Nums(f[4])[0], (int)size[0], (int)size[1], (int)Nums(f[6])[0], cut[0] < 14 || (cut[0] > 15 && cut[0] < 29)); Console.WriteLine(f[1].Trim() + " " + (int)(DateTime.Now - began).TotalSeconds + " s"); } }
  // evens the light out over a surface (never across an edge), so few samples do
  static double[] Smooth(double[] lit, double[] g, int W, int H, int step, double[] eye) { var o = new double[lit.Length]; double[] kern = { 0.375, 0.25, 0.0625 };
    Parallel.For(0, H, y => { for (int x = 0; x < W; x++) { int q = y * W + x, i7 = q * 7, i3 = q * 3; if (g[i7 + 6] == 0) continue; double far = Math.Sqrt(Math.Pow(g[i7 + 3] - eye[0], 2) + Math.Pow(g[i7 + 4] - eye[1], 2) + Math.Pow(g[i7 + 5] - eye[2], 2)); double sw = 0, a = 0, b = 0, c = 0;
      for (int v = -2; v <= 2; v++) for (int u = -2; u <= 2; u++) { int xx = x + u * step, yy = y + v * step; if (xx < 0 || yy < 0 || xx >= W || yy >= H) continue; int r = yy * W + xx, j7 = r * 7, j3 = r * 3; if (g[j7 + 6] == 0) continue;
        double dn = g[i7] * g[j7] + g[i7 + 1] * g[j7 + 1] + g[i7 + 2] * g[j7 + 2]; if (dn < 0.86 * g[i7] * g[i7] + 0.86 * g[i7 + 1] * g[i7 + 1] + 0.86 * g[i7 + 2] * g[i7 + 2] && r != q) continue; double off = Math.Abs((g[j7 + 3] - g[i7 + 3]) * g[i7] + (g[j7 + 4] - g[i7 + 4]) * g[i7 + 1] + (g[j7 + 5] - g[i7 + 5]) * g[i7 + 2]); if (off > 0.06 + far * 0.004 && r != q) continue;
        double l0 = lit[i3 + 1], l1 = lit[j3 + 1], w = kern[Math.Abs(u)] * kern[Math.Abs(v)] * Math.Exp(-Math.Abs(l0 - l1) / (0.75 / step + 0.05) / (l0 + 0.15)); sw += w; a += w * lit[j3]; b += w * lit[j3 + 1]; c += w * lit[j3 + 2]; }
      o[i3] = a / sw; o[i3 + 1] = b / sw; o[i3 + 2] = c / sw; } }); return o; }
  static double Film(double v) { v *= 1.2; return v < 0.7 ? v : 0.7 + 0.3 * (1 - Math.Exp(-(v - 0.7) / 0.3)); }
  public static void Shot(string file, double[] eye, double[] at, double fov, int W, int H, int spp, bool open) {
    Build(); var f = N(new[] { at[0] - eye[0], at[1] - eye[1], at[2] - eye[2] }); var r = N(X(f, Math.Abs(f[1]) > 0.98 ? new[] { 0, 0, -1.0 } : new[] { 0, 1.0, 0 })); var u = X(r, f); double k = Math.Tan(fov * Math.PI / 360); var px = new byte[W * H * 4]; var own = new double[W * H * 3]; var alb = new double[W * H * 3]; var lit = new double[W * H * 3]; var g = new double[W * H * 7];
    Parallel.For(0, H, y => { var rnd = new Random(y * 7919 + 13); var st = new int[128]; var col = new double[4]; var sum = new double[3]; var fst = new double[9];
      for (int x = 0; x < W; x++) { int q = y * W + x, i3 = q * 3, i7 = q * 7; double n = 0; for (int s = 0; s < spp; s++) { double sx = ((x + rnd.NextDouble()) / W * 2 - 1) * k * W / H, sy = (1 - (y + rnd.NextDouble()) / H * 2) * k; double dx = f[0] + r[0] * sx + u[0] * sy, dy = f[1] + r[1] * sx + u[1] * sy, dz = f[2] + r[2] * sx + u[2] * sy, l = Math.Sqrt(dx * dx + dy * dy + dz * dz); Path(eye[0], eye[1], eye[2], dx / l, dy / l, dz / l, rnd, st, col, sum, fst, open);
        if (fst[0] < 0) { for (int j = 0; j < 3; j++) own[i3 + j] += Math.Min(3, sum[j]) / spp; } else { n++; for (int j = 0; j < 3; j++) { alb[i3 + j] += fst[j] / spp; lit[i3 + j] += Math.Min(6, sum[j]); } for (int j = 0; j < 6; j++) g[i7 + j] += fst[3 + j]; } }
        if (n > 0) { for (int j = 0; j < 3; j++) lit[i3 + j] /= n; for (int j = 0; j < 6; j++) g[i7 + j] /= n; } g[i7 + 6] = n; } });
    for (int pass = 0; pass < 5; pass++) lit = Smooth(lit, g, W, H, 1 << pass, eye);
    Parallel.For(0, H, y => { for (int x = 0; x < W; x++) { int i3 = (y * W + x) * 3; double a = own[i3] + alb[i3] * lit[i3], b = own[i3 + 1] + alb[i3 + 1] * lit[i3 + 1], c = own[i3 + 2] + alb[i3 + 2] * lit[i3 + 2];
        int i = (y * W + x) * 4; px[i] = (byte)(Srgb(Film(c)) * 255 + 0.5); px[i + 1] = (byte)(Srgb(Film(b)) * 255 + 0.5); px[i + 2] = (byte)(Srgb(Film(a)) * 255 + 0.5); px[i + 3] = 255; } });
    using (var bmp = new Bitmap(W, H, PixelFormat.Format32bppArgb)) { var d = bmp.LockBits(new Rectangle(0, 0, W, H), ImageLockMode.WriteOnly, PixelFormat.Format32bppArgb); System.Runtime.InteropServices.Marshal.Copy(px, 0, d.Scan0, px.Length); bmp.UnlockBits(d); bmp.Save(file, ImageFormat.Png); } }
}

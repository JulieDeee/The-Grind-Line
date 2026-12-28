// The two row boats' meshes and pictures (NEXT_RIDES_PROPOSAL.md section 2: Julie's A, the varnished lake boat, and
// B, the painted club boat). Run by make.ps1, which says how. One hull and one oar, with a picture for each boat.
// In studs, in the boat's own frame: the middle on the water at 0, 0, 0, the bow to -Z. The fit (the bench, the
// oarlocks, the oars' lengths) is Config/Boats' FIT.
using System; using System.Collections.Generic; using System.Drawing; using System.Drawing.Drawing2D; using System.Drawing.Imaging;

public static class Wood {
  public const int S = 1024;
  public const int Strakes = 6;
  public static Reg Plank(int i) { return new Reg(0, i * 64, 1024, 60); } // 0 the lowest
  public static Reg Lip = new Reg(0, 384, 1024, 16), Inner = new Reg(0, 408, 1024, 120), Rail = new Reg(0, 536, 1024, 40), Floor = new Reg(0, 584, 1024, 160),
    Bench = new Reg(0, 752, 512, 96), Stern = new Reg(520, 752, 320, 144), Rib = new Reg(848, 752, 168, 48), Bronze = new Reg(848, 808, 80, 40), Leather = new Reg(936, 808, 80, 40),
    Shaft = new Reg(0, 904, 512, 48), Blade = new Reg(520, 904, 256, 112), Grip = new Reg(784, 904, 112, 48), SternIn = new Reg(0, 960, 320, 60), Stem = new Reg(328, 960, 184, 60);

  static double H(int x, int y, int s) { uint h = (uint)(x * 374761393 + y * 668265263 + s * 1274126177); h = (h ^ (h >> 13)) * 1274126177; return ((h ^ (h >> 16)) & 0xffff) / 65535.0; }
  static double Noise(double x, double y, int s) { int a = (int)Math.Floor(x), b = (int)Math.Floor(y); double u = x - a, v = y - b; u = u * u * (3 - 2 * u); v = v * v * (3 - 2 * v);
    return (H(a, b, s) * (1 - u) + H(a + 1, b, s) * u) * (1 - v) + (H(a, b + 1, s) * (1 - u) + H(a + 1, b + 1, s) * u) * v; }
  static void Put(Tex t, int x, int y, double[] c, double k) { int i = (y * S + x) * 4; for (int j = 0; j < 3; j++) t.P[i + j] = (byte)Math.Max(0, Math.Min(255, c[j] * k)); t.P[i + 3] = 255; }
  static double[] Mix(double[] a, double[] b, double k) { return new[] { a[0] + (b[0] - a[0]) * k, a[1] + (b[1] - a[1]) * k, a[2] + (b[2] - a[2]) * k }; }

  // Grain along the length: long soft bands, fine dark lines, and `shade(u, v)` over it.
  static void Grain(Tex t, Reg r, double[] dark, double[] light, int seed, Func<double, double, double> shade) {
    for (int y = 0; y < r.H; y++) for (int x = 0; x < r.W; x++) {
      double wave = 5 * Noise(x / 150.0, y / 40.0, seed + 5), n = Noise(x / 190.0, (y + wave) / 7.0, seed) * 0.62 + Noise(x / 60.0, (y + wave) / 2.6, seed + 1) * 0.38;
      double line = Math.Pow(Noise(x / 110.0, (y + wave) / 1.5, seed + 2), 5) * 0.26;
      Put(t, (int)r.X + x, (int)r.Y + y, Mix(dark, light, n), (1 - line) * shade(x / r.W, y / r.H)); } }
  // Paint: flat, a very little worn
  static void Coat(Tex t, Reg r, Func<double, double, double[]> c, int seed, Func<double, double, double> shade) {
    for (int y = 0; y < r.H; y++) for (int x = 0; x < r.W; x++) Put(t, (int)r.X + x, (int)r.Y + y, c(x / r.W, y / r.H), (0.965 + 0.035 * Noise(x / 40.0, y / 5.0, seed)) * shade(x / r.W, y / r.H)); }

  // The strakes' own shading: dark right under the plank above, and a line of light on the lower edge.
  static double Under(double v) { return v > 0.8 ? 1 - (v - 0.8) * 3.1 : v < 0.09 ? 1.14 : 1; }
  static double Boards(double v, int n, double gap) { double q = v * n - Math.Floor(v * n); return q < gap || q > 1 - gap ? 0.36 : 1; }

  public static Tex Paint(bool club) {
    var t = new Tex { W = S, H = S, P = new byte[S * S * 4] };
    double[] deep = { 118, 66, 28 }, honey = { 190, 119, 58 }, brown = { 84, 46, 22 }, chestnut = { 128, 74, 38 }, ash = { 206, 164, 104 }, pale = { 232, 197, 140 };
    double[] white = { 242, 242, 236 }, green = { 27, 62, 47 }, tan = { 214, 192, 150 }, buff = { 196, 171, 126 };
    for (int i = 0; i < Strakes; i++) { int k = i; double tone = new[] { 0.98, 1.06, 0.9, 1.04, 0.93, 1.05 }[i];
      if (club) Coat(t, Plank(i), (u, v) => k == Strakes - 1 && v > 0.1 && v < 0.42 ? green : white, 20 + i, (u, v) => Under(v));
      else Grain(t, Plank(i), deep, honey, 40 + i * 7, (u, v) => tone * Under(v)); }
    double[] railA = club ? green : brown, railB = club ? new double[] { 33, 72, 55 } : chestnut;
    if (club) { Coat(t, Rail, (u, v) => green, 3, (u, v) => 1); Coat(t, Bench, (u, v) => green, 4, (u, v) => 1); Coat(t, Stern, (u, v) => v > 0.83 && v < 0.89 ? green : white, 5, (u, v) => Boards(v, 4, 0.02) < 1 ? 0.8 : 1);
      Coat(t, Stem, (u, v) => green, 6, (u, v) => 1); Coat(t, Lip, (u, v) => new double[] { 150, 152, 146 }, 7, (u, v) => 1); Coat(t, Rib, (u, v) => buff, 8, (u, v) => 1); Coat(t, SternIn, (u, v) => tan, 9, (u, v) => 0.75 + 0.25 * v); }
    else { Grain(t, Rail, brown, chestnut, 101, (u, v) => 1); Grain(t, Bench, brown, chestnut, 102, (u, v) => 1.06); Grain(t, Stern, deep, honey, 103, (u, v) => Boards(v, 4, 0.02) < 1 ? 0.5 : 0.96);
      Grain(t, Stem, brown, chestnut, 104, (u, v) => 1); Coat(t, Lip, (u, v) => new double[] { 62, 34, 16 }, 7, (u, v) => 1); Grain(t, Rib, deep, honey, 105, (u, v) => 0.86); Grain(t, SternIn, deep, honey, 106, (u, v) => 0.7 + 0.3 * v); }
    // inside: the planks' lines, darker toward the floor
    Func<double, double, double> inside = (u, v) => (0.66 + 0.34 * Math.Sqrt(v)) * (Boards(v, 4, 0.02) < 1 ? 0.72 : 1);
    if (club) Coat(t, Inner, (u, v) => tan, 12, inside); else Grain(t, Inner, new double[] { 142, 86, 42 }, new double[] { 203, 138, 76 }, 107, inside);
    // the floorboards: seven, with dark gaps; a little shade along the sides
    Func<double, double, double> floor = (u, v) => Boards(v, 7, 0.035) * (0.95 + 0.08 * H((int)(v * 7), 1, 4)) * (0.8 + 0.2 * Math.Min(1, 6 * Math.Min(v, 1 - v)));
    if (club) Grain(t, Floor, new double[] { 190, 160, 112 }, new double[] { 219, 192, 146 }, 108, floor); else Grain(t, Floor, new double[] { 150, 95, 48 }, new double[] { 205, 145, 84 }, 109, floor);
    Coat(t, Bronze, (u, v) => new double[] { 176, 138, 74 }, 13, (u, v) => 1); Coat(t, Leather, (u, v) => new double[] { 92, 56, 34 }, 14, (u, v) => 1);
    Grain(t, Shaft, ash, pale, 110, (u, v) => club ? 1.04 : 1); Grain(t, Grip, new double[] { 178, 134, 82 }, new double[] { 205, 164, 108 }, 111, (u, v) => 1);
    if (club) Coat(t, Blade, (u, v) => u < 0.1 ? pale : green, 15, (u, v) => Math.Abs(v - 0.5) < 0.03 ? 1.12 : 1); else Grain(t, Blade, ash, pale, 112, (u, v) => Math.Abs(v - 0.5) < 0.03 ? 1.05 : 0.98);
    return t;
  }
  // How shiny (varnish and paint; the floor and the handles aren't), and the bronze, at a quarter of the size.
  public static void Finish(string rough, string metal) {
    using (var a = new Bitmap(256, 256, PixelFormat.Format24bppRgb)) using (var b = new Bitmap(256, 256, PixelFormat.Format24bppRgb)) using (var g = Graphics.FromImage(a)) using (var h = Graphics.FromImage(b)) {
      g.Clear(Color.FromArgb(82, 82, 82)); h.Clear(Color.Black);
      Action<Reg, int, int> set = (q, ro, me) => { var s = new RectangleF((float)q.X / 4, (float)q.Y / 4, (float)q.W / 4, (float)q.H / 4); using (var x = new SolidBrush(Color.FromArgb(ro, ro, ro))) g.FillRectangle(x, s); using (var x = new SolidBrush(Color.FromArgb(me, me, me))) h.FillRectangle(x, s); };
      set(Floor, 165, 0); set(Inner, 120, 0); set(Rib, 120, 0); set(Lip, 200, 0); set(Leather, 190, 0); set(Grip, 170, 0); set(Bronze, 90, 200); set(Bench, 100, 0); a.Save(rough, ImageFormat.Png); b.Save(metal, ImageFormat.Png); } }
}

public static class Boat {
  public const double L = 12.3, Floor = 0.22, Skin = 0.1;
  // the lines, bow (0) to stern (1): half the width and the height at the rail, and the bottom
  static double[] W = { 0, 0.05, 0.08, 0.66, 0.18, 1.2, 0.3, 1.67, 0.42, 1.95, 0.57, 2.1, 0.7, 2.06, 0.85, 1.8, 1, 1.38 };
  static double[] R = { 0, 1.7, 0.1, 1.48, 0.25, 1.24, 0.42, 1.08, 0.58, 1.02, 0.78, 1.08, 1, 1.28 };
  static double[] K = { 0, 0.08, 0.06, -0.18, 0.2, -0.36, 0.6, -0.4, 1, -0.16 };
  static double At(double[] a, double s) { int n = a.Length / 2, i = 0; while (i < n - 2 && s > a[i * 2 + 2]) i++;
    Func<int, double> d = k => k == 0 ? (a[3] - a[1]) / (a[2] - a[0]) : k == n - 1 ? (a[k * 2 + 1] - a[k * 2 - 1]) / (a[k * 2] - a[k * 2 - 2]) : (a[k * 2 + 3] - a[k * 2 - 1]) / (a[k * 2 + 2] - a[k * 2 - 2]);
    double h = a[i * 2 + 2] - a[i * 2], t = (s - a[i * 2]) / h, t2 = t * t, t3 = t2 * t;
    return (2 * t3 - 3 * t2 + 1) * a[i * 2 + 1] + (t3 - 2 * t2 + t) * h * d(i) + (3 * t2 - 2 * t3) * a[i * 2 + 3] + (t3 - t2) * h * d(i + 1); }
  // how far up the side (0 the bottom, 1 the rail) and where along
  static double Rise(double t, double s) { double a = 1.36, round = (1 - Math.Cos(a * t)) / (1 - Math.Cos(a)), bow = Math.Pow(1 - s, 5); return round * (1 - bow) + Math.Pow(t, 1.15) * bow; }
  static double Out(double t, double s) { double a = 1.36, round = Math.Sin(a * t) / Math.Sin(a), bow = Math.Pow(1 - s, 5); return round * (1 - bow) + t * bow; }
  public static double Z(double s) { return (s - 0.5) * L; }
  public static double Along(double z) { return z / L + 0.5; }
  // a place on the right-hand side, `skin` inside it
  public static double[] P(double t, double s, double skin) { double h = Rise(t, s), k = At(K, s) + skin, top = At(R, s);
    double z = Z(s) + 1.15 * (1 - h) * (1 - h) * Math.Pow(1 - s, 9) - 0.3 * (1 - h) * Math.Pow(s, 14);
    return new[] { Math.Max(0, At(W, s) * Out(t, s) - skin * Math.Min(1, t * 3)), k + (top - k) * h, z }; }
  static double Side(double y, double s) { double a = 0, b = 1; for (int i = 0; i < 30; i++) { double m = (a + b) / 2; if (P(m, s, Skin)[1] < y) a = m; else b = m; } return P(a, s, Skin)[0]; }
  static double Up(double y, double s) { double a = 0, b = 1; for (int i = 0; i < 30; i++) { double m = (a + b) / 2; if (P(m, s, Skin)[1] < y) a = m; else b = m; } return a; }

  static double[] V3(double x, double y, double z) { return new[] { x, y, z }; }
  static double[] Flip(double[] p, int s) { return new[] { p[0] * s, p[1], p[2] }; }
  // A skin over rows of points, facing the way `face` says; u along the rows' order, v across it.
  static void Skinned(Bld b, double[][][] g, Reg r, double[] v, Func<double[], double[]> face) {
    int n = g.Length, m = g[0].Length; var id = new int[n, m];
    for (int i = 0; i < n; i++) for (int j = 0; j < m; j++) {
      var du = Bld.Ad(g[Math.Min(n - 1, i + 1)][j], g[Math.Max(0, i - 1)][j], -1); var dv = Bld.Ad(g[i][Math.Min(m - 1, j + 1)], g[i][Math.Max(0, j - 1)], -1);
      var w = Bld.Nm(Bld.Cr(du, dv)); var f = face(g[i][j]); if (Bld.Dot(w, w) < 0.5) w = Bld.Nm(f); if (Bld.Dot(w, f) < 0) w = Bld.Ad(new double[3], w, -1);
      id[i, j] = b.Vert(g[i][j], w, r, (double)i / (n - 1), v[j]); }
    for (int i = 0; i < n - 1; i++) for (int j = 0; j < m - 1; j++) { b.Tri(id[i, j], id[i + 1, j], id[i + 1, j + 1]); b.Tri(id[i, j], id[i + 1, j + 1], id[i, j + 1]); } }
  // A bar along `line`, its cross-section (out, up pairs, in order round it) carried by `side` and up; closed ends.
  static void Bar(Bld b, double[][] line, double[][] side, double[] sec, Reg r) {
    int n = line.Length, m = sec.Length / 2; var ring = new double[n][][]; for (int i = 0; i < n; i++) { ring[i] = new double[m][]; for (int k = 0; k < m; k++) { ring[i][k] = Bld.Ad(line[i], side[i], sec[k * 2]); ring[i][k][1] += sec[k * 2 + 1]; } }
    for (int k = 0; k < m; k++) { int q = (k + 1) % m; double ox = (sec[k * 2 + 1] - sec[q * 2 + 1]), oy = -(sec[k * 2] - sec[q * 2]); double mx = (sec[k * 2] + sec[q * 2]) / 2, my = (sec[k * 2 + 1] + sec[q * 2 + 1]) / 2; double cx = 0, cy = 0; for (int j = 0; j < m; j++) { cx += sec[j * 2] / m; cy += sec[j * 2 + 1] / m; } if (ox * (mx - cx) + oy * (my - cy) < 0) { ox = -ox; oy = -oy; }
      var a = new int[n, 2]; for (int i = 0; i < n; i++) { var w = Bld.Ad(new double[3], side[i], ox); w[1] += oy; w = Bld.Nm(w); a[i, 0] = b.Vert(ring[i][k], w, r, (double)i / (n - 1), (double)k / m); a[i, 1] = b.Vert(ring[i][q], w, r, (double)i / (n - 1), (k + 1.0) / m); }
      for (int i = 0; i < n - 1; i++) { b.Tri(a[i, 0], a[i + 1, 0], a[i + 1, 1]); b.Tri(a[i, 0], a[i + 1, 1], a[i, 1]); } }
    foreach (int e in new[] { 0, n - 1 }) { var w = Bld.Nm(Bld.Ad(line[e], line[e == 0 ? 1 : n - 2], -1)); int o = b.Vert(ring[e][0], w, r, 0.5, 0.5), last = -1; for (int k = 1; k < m; k++) { int q = b.Vert(ring[e][k], w, r, 0.5, 0.6); if (last >= 0) b.Tri(o, last, q); last = q; } } }
  static double[] Soft(double x0, double x1, double y0, double y1, double c) { return new[] { x0 + c, y0, x1 - c, y0, x1, y0 + c, x1, y1 - c, x1 - c, y1, x0 + c, y1, x0, y1 - c, x0, y0 + c }; }
  // the way out from the boat at the rail, seen from above
  static double[] Outward(double s) { var a = P(1, Math.Max(0, s - 0.01), 0); var c = P(1, Math.Min(1, s + 0.01), 0); return Bld.Nm(V3(c[2] - a[2], 0, a[0] - c[0])); }
  // A board from side to side, between z0 and z1
  static void Thwart(Bld b, double z0, double z1, double top, double thick) {
    double y0 = top - thick, c = 0.035; var q = new[] { z0 + c, y0, z1 - c, y0, z1, y0 + c, z1, top - c, z1 - c, top, z0 + c, top, z0, top - c, z0, y0 + c }; int m = 8;
    for (int k = 0; k < m; k++) { int o = (k + 1) % m; double az = q[k * 2], ay = q[k * 2 + 1], bz = q[o * 2], by = q[o * 2 + 1]; var w = Bld.Nm(V3(0, -(bz - az), by - ay)); if (w[1] * ((ay + by) / 2 - (y0 + top) / 2) + w[2] * ((az + bz) / 2 - (z0 + z1) / 2) < 0) w = V3(0, -w[1], -w[2]);
      double xa = Side(ay, Along(az)) + 0.04, xb = Side(by, Along(bz)) + 0.04; double va = (az - z0) / (z1 - z0), vb = (bz - z0) / (z1 - z0);
      int p0 = b.Vert(V3(-xa, ay, az), w, Wood.Bench, 0, va), p1 = b.Vert(V3(xa, ay, az), w, Wood.Bench, 1, va), p2 = b.Vert(V3(xb, by, bz), w, Wood.Bench, 1, vb), p3 = b.Vert(V3(-xb, by, bz), w, Wood.Bench, 0, vb); b.Tri(p0, p1, p2); b.Tri(p0, p2, p3); } }

  static double[] Stations(double a, double z, int n) { var o = new double[n + 1]; for (int i = 0; i <= n; i++) { double q = (double)i / n; o[i] = a + (z - a) * (0.35 * q * q + 0.65 * q); } return o; } // closer together at the bow

  public static Mesh Hull(Tex t) {
    var b = new Bld(); int N = 30, S = Wood.Strakes; var st = Stations(0, 1, N);
    foreach (int e in new[] { -1, 1 }) { int side = e;
      for (int i = 0; i < S; i++) { double t0 = (double)i / S, t1 = (i + 1.0) / S; var g = new double[N + 1][][]; var lip = new double[N + 1][][];
        for (int k = 0; k <= N; k++) { double s = st[k], lap = i == 0 ? 0 : 0.062 * Math.Min(1, s / 0.05) * (s > 0.985 ? 0.5 : 1);
          var lo = P(t0, s, 0); var hi = P(t1, s, 0); var a = Bld.Ad(hi, lo, -1); var w = Bld.Nm(V3(a[1], -a[0], 0)); var o = Bld.Ad(lo, w, lap);
          g[k] = new[] { Flip(o, e), Flip(Bld.Ad(o, Bld.Ad(hi, o, -1), 0.5), e), Flip(hi, e) }; lip[k] = new[] { Flip(lo, e), Flip(o, e) }; }
        Skinned(b, g, Wood.Plank(i), new[] { 0.0, 0.5, 1.0 }, p => V3(side, -0.35, -0.05));
        if (i > 0) Skinned(b, lip, Wood.Lip, new[] { 0.0, 1.0 }, p => V3(0, -1, 0)); }
      // inside, from under the floorboards to the rail
      var ins = new double[N][][]; var ss = Stations(0.004, 0.988, N - 1); for (int k = 0; k < N; k++) { double from = Up(Floor - 0.06, ss[k]); ins[k] = new double[6][]; for (int j = 0; j < 6; j++) ins[k][j] = Flip(P(from + (1 - from) * j / 5, ss[k], Skin), e); }
      Skinned(b, ins, Wood.Inner, new[] { 0, 0.2, 0.4, 0.6, 0.8, 1.0 }, p => V3(-side, 0.4, 0));
      // the ribs, and the long strip the benches sit on
      for (double z = -4.6; z < 5.7; z += 0.92) { double s = Along(z), from = Up(Floor - 0.04, s); var c = new double[7][]; for (int j = 0; j < 7; j++) c[j] = Flip(P(from + (0.985 - from) * j / 6, s, Skin + 0.015), e); b.Tube(c, 0.05, 0.05, 6, Wood.Rib, V3(0, 0, 1), 1, false); }
      var run = new double[15][]; for (int j = 0; j < 15; j++) { double s = 0.14 + 0.83 * j / 14; run[j] = V3(e * (Side(0.55, s) - 0.02), 0.55, P(Up(0.55, s), s, Skin)[2]); } b.Tube(run, 0.055, 0.055, 6, Wood.Rail, V3(0, 1, 0), 1.3, true);
      // the rail
      var line = new double[N + 1][]; var way = new double[N + 1][]; for (int k = 0; k <= N; k++) { line[k] = Flip(P(1, st[k], 0), e); way[k] = Flip(Outward(st[k]), e); }
      Bar(b, line, way, Soft(-0.17, 0.1, -0.09, 0.07, 0.03), Wood.Rail);
      // the oarlocks: a block on the rail, its plate, and the horned fork the oar lies in
      double lx = 2.12 * e, ly = 1.2, lz = 0.95;
      b.Box(V3(e * 2.05, 1.11, lz), 0.24, 0.07, 0.62, Wood.Rail); b.Box(V3(e * 2.07, 1.15, lz), 0.17, 0.02, 0.3, Wood.Bronze);
      b.Tube(new[] { V3(e * 2.09, 1.08, lz), V3(e * 2.11, ly - 0.075, lz) }, 0.04, 0.04, 8, Wood.Bronze, V3(1, 0, 0), 1, true);
      b.Tube(Bld.Curve(new[] { V3(lx, ly + 0.15, lz - 0.14), V3(lx, ly + 0.02, lz - 0.105), V3(lx, ly - 0.085, lz), V3(lx, ly + 0.02, lz + 0.105), V3(lx, ly + 0.15, lz + 0.14) }, 4), 0.027, 0.027, 7, Wood.Bronze, V3(1, 0, 0), 1, true);
    }
    // the stern board, both faces, and its rail
    var outer = new double[10][][]; var inner = new double[10][][]; var lv = new double[7]; for (int i = 0; i < 7; i++) lv[i] = i / 6.0;
    for (int i = 0; i < 10; i++) { outer[i] = new double[7][]; inner[i] = new double[7][]; double q = i / 4.5 - 1; double from = Up(Floor - 0.06, 0.988); for (int j = 0; j < 7; j++) { var p = P(j / 6.0, 1, 0); outer[i][j] = V3((p[0] + 0.03) * q, p[1], p[2]); p = P(from + (1 - from) * j / 6, 0.988, Skin); inner[i][j] = V3(p[0] * q, p[1], p[2]); } }
    Skinned(b, outer, Wood.Stern, lv, p => V3(0, 0, 1)); Skinned(b, inner, Wood.SternIn, lv, p => V3(0, 0, -1));
    foreach (int e in new[] { -1, 1 }) { var edge = new double[9][]; for (int j = 0; j < 9; j++) { edge[j] = Flip(P(j / 8.0, 1, 0), e); edge[j][0] += e * 0.012; edge[j][2] -= 0.012; } b.Tube(edge, 0.042, 0.042, 7, Wood.Plank(2), V3(0, 0, 1), 1, true); }
    var c1 = P(1, 1, 0); Bar(b, new[] { V3(-c1[0] - 0.09, c1[1], c1[2]), V3(0, c1[1] + 0.02, c1[2]), V3(c1[0] + 0.09, c1[1], c1[2]) }, new[] { V3(0, 0, 1), V3(0, 0, 1), V3(0, 0, 1) }, Soft(-0.19, 0.08, -0.09, 0.075, 0.03), Wood.Rail);
    // the stem, up the bow; and the three-cornered piece behind it
    var stem = new double[13][]; for (int j = 0; j < 9; j++) { double q = 1.0 - j / 8.0; var p = P(q, 0, 0); stem[j] = V3(0, p[1] + (j == 0 ? 0.16 : 0), p[2] - 0.05); } for (int j = 9; j < 13; j++) { var p = P(0, new[] { 0.012, 0.03, 0.06, 0.1 }[j - 9], 0); stem[j] = V3(0, p[1] - 0.02, p[2]); } b.Tube(stem, 0.115, 0.1, 8, Wood.Stem, V3(1, 0, 0), 1.15, true);
    var hook = new double[6][][]; for (int k = 0; k < 6; k++) { double s = 0.004 + 0.075 * k / 5; var p = P(1, s, 0); double x = Math.Max(0.02, p[0] - 0.02 - (k == 5 ? 0.12 : 0)); double back = k == 5 ? 0.0 : 0; hook[k] = new[] { V3(-x, p[1] + 0.02, p[2]), V3(0, p[1] + 0.05, p[2] - back), V3(x, p[1] + 0.02, p[2]) }; } Skinned(b, hook, Wood.Stem, new[] { 0, 0.5, 1.0 }, p => V3(0, 1, 0));
    // the floorboards (over the water, however far it heels), the benches, and the bar the feet push on
    var fl = new double[24][][]; for (int k = 0; k < 24; k++) { double s = 0.05 + 0.937 * k / 23, x = Side(Floor, s) + 0.02; double z = P(Up(Floor, s), s, Skin)[2]; fl[k] = new double[9][]; for (int j = 0; j < 9; j++) fl[k][j] = V3(x * (j / 4.0 - 1), Floor, z); }
    var fv = new double[9]; for (int j = 0; j < 9; j++) fv[j] = j / 8.0; Skinned(b, fl, Wood.Floor, fv, p => V3(0, 1, 0));
    Thwart(b, -1.27, -0.23, 0.72, 0.13); Thwart(b, -4.35, -3.4, 0.74, 0.12); Thwart(b, 4.0, 5.75, 0.76, 0.12);
    foreach (double z in new[] { -0.75, -3.87 }) b.Tube(new[] { V3(0, Floor, z), V3(0, 0.62, z) }, 0.09, 0.075, 8, Wood.Rib, V3(1, 0, 0), 1, false); // their posts
    double fx = Side(0.4, Along(1.72)) + 0.03; b.Tube(new[] { V3(-fx, 0.42, 1.72), V3(fx, 0.42, 1.72) }, 0.1, 0.1, 8, Wood.Rail, V3(0, 1, 0), 0.6, false);
    return Done(b, "Hull", t);
  }

  // The right-hand oar, straight out, about its oarlock (at 0, 0, 0 here). The left one is the same, turned round.
  public static Mesh Oar(Tex t) {
    var b = new Bld(); var up = V3(0, 1, 0);
    b.Tube(new[] { V3(-1.75, 0, 0), V3(-1.72, 0, 0), V3(-1.22, 0, 0), V3(-1.18, 0, 0) }, 0.052, 0.056, 10, Wood.Grip, up, 1, true);
    b.Tube(new[] { V3(-1.2, 0, 0), V3(-0.4, 0, 0), V3(2.45, 0, 0) }, 0.078, 0.056, 10, Wood.Shaft, up, 1, true);
    b.Tube(new[] { V3(-0.26, 0, 0), V3(0.24, 0, 0) }, 0.088, 0.086, 10, Wood.Leather, up, 1, true); b.Tube(new[] { V3(-0.31, 0, 0), V3(-0.25, 0, 0) }, 0.115, 0.115, 12, Wood.Leather, up, 1, true);
    // the blade: upright, thin, widest near its end; the shaft runs out along it as a ridge
    double[] bx = { 2.2, 2.36, 2.55, 2.8, 3.1, 3.32, 3.42, 3.45 }, bh = { 0.056, 0.1, 0.17, 0.215, 0.24, 0.245, 0.225, 0.19 }, bt = { 0.054, 0.05, 0.042, 0.036, 0.03, 0.025, 0.02, 0.012 };
    foreach (int e in new[] { -1, 1 }) { int side = e; var g = new double[8][][]; for (int i = 0; i < 8; i++) { double h = bh[i], w = bt[i]; g[i] = new[] { V3(bx[i], -h, 0), V3(bx[i], -h * 0.93, e * w * 0.45), V3(bx[i], -h * 0.3, e * w * 0.7), V3(bx[i], 0, e * w * 1.25), V3(bx[i], h * 0.3, e * w * 0.7), V3(bx[i], h * 0.93, e * w * 0.45), V3(bx[i], h, 0) }; } Skinned(b, g, Wood.Blade, new[] { 0, 0.04, 0.35, 0.5, 0.65, 0.96, 1.0 }, p => V3(0, p[1] * 0.2, side)); }
    b.Box(V3(3.45, 0, 0), 0.012, 0.38, 0.014, Wood.Blade);
    return Done(b, "Oar", t);
  }
  static Mesh Done(Bld b, string name, Tex t) { var m = b.Done(name, t); m.Tint = false; return m; }

  // For the pictures only ----------------------------------------------------------------------------------------
  // The oar in its place: swung (the handle toward the stern, +), and dipped so that the blade goes down.
  public static Mesh Set(Mesh oar, int side, double swing, double dip, double feather) { var m = oar.Copy(); m.T = oar.T;
    Func<double[], double[]> turn = p => { double x = p[0], y = p[1], z = p[2]; double c = Math.Cos(feather), s = Math.Sin(feather), y1 = y * c - z * s, z1 = y * s + z * c; y = y1; z = z1; c = Math.Cos(dip); s = Math.Sin(dip); double x1 = x * c + y * s; y1 = -x * s + y * c; x = x1; y = y1; c = Math.Cos(swing); s = Math.Sin(swing); x1 = x * c + z * s; z1 = -x * s + z * c; x = x1; z = z1; return V3(x, y, z); };
    for (int i = 0; i < m.V.Length; i += 3) { var p = turn(V3(m.V[i], m.V[i + 1], m.V[i + 2])); var n = turn(V3(m.N[i], m.N[i + 1], m.N[i + 2])); m.V[i] = side * p[0] + 2.12 * side; m.V[i + 1] = p[1] + 1.2; m.V[i + 2] = p[2] + 0.95; m.N[i] = n[0] * side; m.N[i + 1] = n[1]; m.N[i + 2] = n[2]; }
    if (side < 0) for (int i = 0; i < m.I.Length; i += 3) { int q = m.I[i + 1]; m.I[i + 1] = m.I[i + 2]; m.I[i + 2] = q; } return m; }
  static Tex Flat(int r, int g, int b) { var t = new Tex { W = 1, H = 1, P = new byte[] { (byte)r, (byte)g, (byte)b, 255 } }; return t; }
  public static Mesh Water() { var b = new Bld(); int n = 61; var g = new double[n][][]; var v = new double[n]; for (int i = 0; i < n; i++) { v[i] = i / (n - 1.0); g[i] = new double[n][]; for (int j = 0; j < n; j++) g[i][j] = V3((i - 30) * 4, 0, (j - 30) * 4); } Skinned(b, g, Wood.Lip, v, p => V3(0, 1, 0)); return Done(b, "Water", Flat(70, 116, 104)); }
  // A figure of a player's size on the bench, facing the stern, a hand on each oar.
  public static Mesh[] Rower(double swing, double dip) { Bld skin = new Bld(), shirt = new Bld(), trousers = new Bld(), hair = new Bld(); var x = V3(1, 0, 0);
    double lean = Math.Sin(swing) * 0.5; // (forward, to the stern, as the handles go that way)
    var hip = V3(0, 1.02, -0.78); var neck = V3(0, 2.6, -0.95 + lean);
    var chest = V3(0, 2.3, -0.92 + lean * 0.95); shirt.Tube(new[] { V3(0, 0.78, -0.78), hip, V3(0, 1.8, -0.85 + lean * 0.5), chest }, 0.56, 0.74, 16, Wood.Lip, x, 0.62, true); shirt.Tube(new[] { chest, V3(0, 2.48, -0.94 + lean) }, 0.74, 0.5, 16, Wood.Lip, x, 0.62, false); shirt.Tube(new[] { V3(0, 2.48, -0.94 + lean), neck }, 0.5, 0.2, 16, Wood.Lip, x, 0.62, true);
    skin.Tube(new[] { neck, V3(0, 2.85, -0.95 + lean) }, 0.2, 0.2, 10, Wood.Lip, x, 1, false);
    Func<double, double, double[]> up = (y, z) => V3(0, y, -0.93 + z + lean);
    skin.Tube(new[] { up(2.76, 0), up(2.92, 0) }, 0.28, 0.42, 16, Wood.Lip, x, 1, true); skin.Tube(new[] { up(2.92, 0), up(3.4, 0) }, 0.42, 0.42, 16, Wood.Lip, x, 1, false); skin.Tube(new[] { up(3.4, 0), up(3.56, 0) }, 0.42, 0.3, 16, Wood.Lip, x, 1, true);
    hair.Tube(new[] { up(3.0, -0.09), up(3.42, -0.06) }, 0.42, 0.46, 16, Wood.Lip, x, 1, true); hair.Tube(new[] { up(3.42, -0.06), up(3.58, -0.05) }, 0.46, 0.38, 16, Wood.Lip, x, 1, true); hair.Tube(new[] { up(3.58, -0.05), up(3.68, -0.05) }, 0.38, 0.2, 16, Wood.Lip, x, 1, true);
    foreach (int e in new[] { -1, 1 }) { double r = 1.45; var hand = V3(e * (2.12 - r * Math.Cos(dip) * Math.Cos(swing)), 1.2 + r * Math.Sin(dip), 0.95 + r * Math.Cos(dip) * Math.Sin(swing)); var sh = V3(e * 0.52, 2.2, -0.9 + lean); var el = V3(e * 1.05, (sh[1] + hand[1]) / 2 - 0.22, (sh[2] + hand[2]) / 2 - 0.1);
      shirt.Tube(new[] { sh, Bld.Ad(sh, Bld.Ad(el, sh, -1), 0.6) }, 0.24, 0.21, 10, Wood.Lip, x, 1, true); skin.Tube(new[] { sh, el, hand }, 0.18, 0.14, 10, Wood.Lip, x, 1, true); skin.Tube(new[] { Bld.Ad(hand, V3(0, 0, -1), 0.13), Bld.Ad(hand, V3(0, 0, 1), 0.1) }, 0.13, 0.12, 8, Wood.Lip, x, 1, true);
      trousers.Tube(Bld.Curve(new[] { V3(e * 0.32, 0.98, -0.72), V3(e * 0.5, 1.5, 0.5), V3(e * 0.42, 0.5, 1.28) }, 4), 0.3, 0.2, 10, Wood.Lip, x, 1, true); hair.Box(V3(e * 0.42, 0.42, 1.42), 0.34, 0.3, 0.7, Wood.Lip); }
    return new[] { Done(skin, "Skin", Flat(178, 122, 86)), Done(shirt, "Shirt", Flat(196, 84, 62)), Done(trousers, "Trousers", Flat(58, 66, 84)), Done(hair, "Hair", Flat(40, 30, 28)) }; }
}

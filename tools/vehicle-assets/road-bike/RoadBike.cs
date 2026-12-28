// The Road Bike's meshes and pictures (NEXT_RIDES_PROPOSAL.md section 1, Julie's B, the club road
// bike). Run by make.ps1, which says how. Lengths are in studs at the bike's full size; `S(a, y, x)`
// is a point a along from the rear hub's end (forward), y up from the ground, x to the rider's right.
using System; using System.Collections.Generic; using System.Drawing; using System.Drawing.Drawing2D; using System.Drawing.Imaging;

public class Reg { public double X, Y, W, H; public Reg(double x, double y, double w, double h) { X = x; Y = y; W = w; H = h; } }

public static class Atlas {
  public const int Size = 1024;
  public static Reg Down = new Reg(0, 0, 1024, 256), Paint = new Reg(0, 264, 248, 112), White = new Reg(256, 264, 248, 112),
    Tape = new Reg(512, 264, 248, 112), Saddle = new Reg(768, 264, 248, 112), Rim = new Reg(0, 384, 1024, 64), Tyre = new Reg(0, 456, 1024, 48),
    Silver = new Reg(0, 512, 120, 120), Dark = new Reg(128, 512, 120, 120), Chain = new Reg(256, 512, 504, 56), Lens = new Reg(768, 512, 120, 120), Red = new Reg(896, 512, 120, 120),
    Top = new Reg(0, 640, 1024, 96), Seat = new Reg(0, 744, 1024, 96), Head = new Reg(0, 848, 512, 168), Ring = new Reg(520, 848, 168, 168);

  static Color A(int a, int r, int g, int b) { return Color.FromArgb(a, r, g, b); }
  static void Fill(Graphics g, Reg r, Color c) { using (var b = new SolidBrush(c)) g.FillRectangle(b, (float)r.X, (float)r.Y, (float)r.W, (float)r.H); }

  static GraphicsPath Word(string text, float w, float h) {
    var p = new GraphicsPath(); p.AddString(text, new FontFamily("Segoe UI"), (int)FontStyle.Bold, 100, new PointF(0, 0), StringFormat.GenericTypographic);
    var b = p.GetBounds(); var m = new Matrix(); m.Translate(-w / 2, -h / 2); m.Scale(w / b.Width, h / b.Height); m.Translate(-b.X, -b.Y); p.Transform(m); return p;
  }
  // White letters with a dark edge, so they read on every paint, white too.
  static void Letters(Graphics g, string text, float cx, float cy, float w, float h, bool flipX, bool flipY) {
    using (var p = Word(text, w, h)) { var m = new Matrix(); m.Translate(cx, cy); m.Scale(flipX ? -1 : 1, flipY ? -1 : 1); p.Transform(m);
      using (var pen = new Pen(A(255, 24, 26, 29), 9)) { pen.LineJoin = LineJoin.Round; g.DrawPath(pen, p); }
      using (var b = new SolidBrush(A(255, 246, 247, 248))) g.FillPath(b, p); }
  }

  // Two layers: `trim` (what keeps its own colour) over plain paint. Compose works out the mask.
  public static Tex Colour() {
    var trim = new Bitmap(Size, Size, PixelFormat.Format32bppArgb);
    using (var g = Graphics.FromImage(trim)) {
      g.SmoothingMode = SmoothingMode.AntiAlias; g.Clear(A(0, 0, 0, 0));
      var white = A(255, 240, 242, 243); var ink = A(255, 30, 32, 35);
      Fill(g, White, white); Fill(g, Saddle, A(255, 34, 35, 38)); Fill(g, Silver, A(255, 186, 191, 196)); Fill(g, Dark, A(255, 52, 55, 60));
      Fill(g, Lens, A(255, 250, 244, 214)); Fill(g, Red, A(255, 200, 34, 30)); Fill(g, Tyre, A(255, 31, 31, 33)); Fill(g, Rim, A(255, 176, 181, 186));
      Fill(g, Tape, A(255, 38, 39, 42));
      using (var pen = new Pen(A(255, 24, 25, 27), 5)) { g.SetClip(new RectangleF(512, 264, 248, 112)); for (int i = -6; i < 24; i++) g.DrawLine(pen, 512 + i * 15, 264, 512 + i * 15 + 40, 376); g.ResetClip(); }
      Fill(g, Chain, A(255, 70, 73, 78)); for (int i = 0; i < 42; i++) { using (var b = new SolidBrush(i % 2 == 0 ? A(255, 148, 152, 157) : A(255, 38, 40, 43))) g.FillEllipse(b, 256 + i * 12, 520, 10, 40); }
      // the rims: silver, the braking edges brighter, a short dark label twice round, so a turning
      // wheel is seen to turn
      Fill(g, new Reg(0, 384, 1024, 14), A(255, 205, 209, 213)); Fill(g, new Reg(0, 434, 1024, 14), A(255, 205, 209, 213));
      foreach (int x in new[] { 200, 712 }) { Fill(g, new Reg(x, 400, 92, 32), ink); Fill(g, new Reg(x + 100, 400, 9, 32), ink); }
      // the tyre's darker tread down its middle
      Fill(g, new Reg(0, 472, 1024, 16), A(255, 24, 24, 26));
      // the chainring's face: dark, a silver edge
      Fill(g, Ring, A(255, 56, 59, 64)); Fill(g, new Reg(520, 848, 168, 34), A(255, 170, 175, 180));
      // the down tube: the shop's name on both sides (the right side's rows run upward), white ends
      Letters(g, "SPOKE & PEDAL", 512, 64, 600, 50, false, true); Letters(g, "SPOKE & PEDAL", 512, 192, 600, 50, true, false);
      Fill(g, new Reg(910, 0, 22, 256), white); Fill(g, new Reg(944, 0, 8, 256), white);
      Fill(g, new Reg(86, 0, 22, 256), white); Fill(g, new Reg(66, 0, 8, 256), white);
      // the top tube and the seat tube: a band each
      Fill(g, new Reg(120, 640, 30, 96), white); Fill(g, new Reg(162, 640, 10, 96), white);
      Fill(g, new Reg(560, 744, 150, 96), white); Fill(g, new Reg(728, 744, 14, 96), white); Fill(g, new Reg(528, 744, 14, 96), white);
    }
    return Front.Compose(trim, Color.FromArgb(250, 250, 250));
  }

  // How rough and how metal each part is, at a quarter of the size.
  public static void Finish(string rough, string metal) {
    var R = new Bitmap(256, 256, PixelFormat.Format24bppRgb); var M = new Bitmap(256, 256, PixelFormat.Format24bppRgb);
    using (var r = Graphics.FromImage(R)) using (var m = Graphics.FromImage(M)) {
      r.Clear(Color.FromArgb(70, 70, 70)); m.Clear(Color.Black);
      Action<Reg, int, int> set = (q, ro, me) => { var s = new Reg(q.X / 4, q.Y / 4, q.W / 4, q.H / 4); Fill(r, s, Color.FromArgb(ro, ro, ro)); Fill(m, s, Color.FromArgb(me, me, me)); };
      set(Tape, 215, 0); set(Saddle, 150, 0); set(Tyre, 230, 0); set(Rim, 90, 190); set(Silver, 75, 235); set(Dark, 105, 170); set(Chain, 110, 200); set(Ring, 95, 200); set(Lens, 30, 0); set(Red, 50, 0);
    }
    R.Save(rough, ImageFormat.Png); M.Save(metal, ImageFormat.Png);
  }
}

public class Bld { // builds one mesh
  List<double> V = new List<double>(), N = new List<double>(), U = new List<double>(); List<int> I = new List<int>();
  public static double[] Ad(double[] a, double[] b, double k) { return new[] { a[0] + b[0] * k, a[1] + b[1] * k, a[2] + b[2] * k }; }
  public static double Dot(double[] a, double[] b) { return a[0] * b[0] + a[1] * b[1] + a[2] * b[2]; }
  public static double[] Cr(double[] a, double[] b) { return new[] { a[1] * b[2] - a[2] * b[1], a[2] * b[0] - a[0] * b[2], a[0] * b[1] - a[1] * b[0] }; }
  public static double[] Nm(double[] a) { double l = Math.Sqrt(Dot(a, a)); return l < 1e-12 ? a : new[] { a[0] / l, a[1] / l, a[2] / l }; }
  public int Vert(double[] p, double[] n, Reg g, double u, double v) { V.AddRange(p); N.AddRange(n); U.Add((g.X + 3 + u * (g.W - 6)) / Atlas.Size); U.Add((g.Y + 3 + v * (g.H - 6)) / Atlas.Size); return V.Count / 3 - 1; }
  double[] P(int i) { return new[] { V[i * 3], V[i * 3 + 1], V[i * 3 + 2] }; }
  public void Tri(int a, int b, int c) { // facing the way its corners' normals do
    var pa = P(a); var n = Cr(Ad(P(b), pa, -1), Ad(P(c), pa, -1)); if (Dot(n, n) < 1e-16) return;
    var s = new[] { N[a * 3] + N[b * 3] + N[c * 3], N[a * 3 + 1] + N[b * 3 + 1] + N[c * 3 + 1], N[a * 3 + 2] + N[b * 3 + 2] + N[c * 3 + 2] };
    I.Add(a); if (Dot(n, s) >= 0) { I.Add(b); I.Add(c); } else { I.Add(c); I.Add(b); } }

  public static double[][] Curve(double[][] p, int per) { // a smooth line through the points
    var o = new List<double[]>(); for (int i = 0; i < p.Length - 1; i++) { var a = p[Math.Max(0, i - 1)]; var b = p[i]; var c = p[i + 1]; var d = p[Math.Min(p.Length - 1, i + 2)];
      for (int k = 0; k < per; k++) { double t = (double)k / per, t2 = t * t, t3 = t2 * t; var q = new double[3]; for (int j = 0; j < 3; j++) q[j] = 0.5 * (2 * b[j] + (c[j] - a[j]) * t + (2 * a[j] - 5 * b[j] + 4 * c[j] - d[j]) * t2 + (3 * b[j] - a[j] - 3 * c[j] + d[j]) * t3); o.Add(q); } }
    o.Add(p[p.Length - 1]); return o.ToArray(); }

  // A round tube along `p`, `r0` to `r1` thick. Round it, v runs from the seam (away from `up`'s
  // turn) past `side` (0.25), over (0.5) and past the other side (0.75). `flat` squashes it sideways.
  public void Tube(double[][] p, double r0, double r1, int sides, Reg g, double[] side, double flat, bool caps) {
    int n = p.Length; var len = new double[n]; for (int i = 1; i < n; i++) { var d = Ad(p[i], p[i - 1], -1); len[i] = len[i - 1] + Math.Sqrt(Dot(d, d)); }
    var s = side; int first = V.Count / 3;
    for (int i = 0; i < n; i++) { var t = Nm(Ad(p[Math.Min(n - 1, i + 1)], p[Math.Max(0, i - 1)], -1)); s = Nm(Ad(s, t, -Dot(s, t))); var up = Cr(s, t); double f = len[i] / len[n - 1], r = r0 + (r1 - r0) * f;
      for (int k = 0; k <= sides; k++) { double v = (double)k / sides, a = 2 * Math.PI * (v - 0.25); double c = Math.Cos(a), e = Math.Sin(a); var q = Ad(Ad(p[i], s, c * r * flat), up, e * r); Vert(q, Nm(Ad(Ad(new double[3], s, c / flat), up, e)), g, f, v); }
      if (caps && (i == 0 || i == n - 1)) { var nn = Ad(new double[3], t, i == 0 ? -1 : 1); int m = Vert(p[i], nn, g, f, 0.5); int prev = -1; for (int k = 0; k <= sides; k++) { double a = 2 * Math.PI * ((double)k / sides - 0.25); int q = Vert(Ad(Ad(p[i], s, Math.Cos(a) * r * flat), up, Math.Sin(a) * r), nn, g, f, 0.5); if (k > 0) Tri(m, prev, q); prev = q; } }
    }
    // (the caps' corners were added after their ring: find each ring again)
    int at = first; var ring = new int[n]; for (int i = 0; i < n; i++) { ring[i] = at; at += sides + 1; if (caps && (i == 0 || i == n - 1)) at += sides + 2; }
    for (int i = 0; i < n - 1; i++) for (int k = 0; k < sides; k++) { int a = ring[i] + k, b = ring[i] + k + 1, c = ring[i + 1] + k, d = ring[i + 1] + k + 1; Tri(a, b, d); Tri(a, d, c); }
  }

  // Turned round the crosswise axis through `c`: `prof` is x, radius pairs.
  public void Lathe(double[] c, double[] prof, int segs, Reg g, double crease) {
    int n = prof.Length / 2; var len = new double[n]; for (int i = 1; i < n; i++) len[i] = len[i - 1] + Math.Sqrt(Math.Pow(prof[i * 2] - prof[i * 2 - 2], 2) + Math.Pow(prof[i * 2 + 1] - prof[i * 2 - 1], 2));
    var sn = new double[n][]; for (int i = 0; i < n - 1; i++) { double dx = prof[i * 2 + 2] - prof[i * 2], dr = prof[i * 2 + 3] - prof[i * 2 + 1], l = Math.Sqrt(dx * dx + dr * dr); sn[i] = new[] { -dr / l, dx / l }; }
    for (int i = 0; i < n - 1; i++) { double[] a = sn[i], b = sn[i]; if (i > 0 && sn[i - 1][0] * a[0] + sn[i - 1][1] * a[1] > crease) a = new[] { a[0] + sn[i - 1][0], a[1] + sn[i - 1][1] }; if (i < n - 2 && sn[i + 1][0] * b[0] + sn[i + 1][1] * b[1] > crease) b = new[] { b[0] + sn[i + 1][0], b[1] + sn[i + 1][1] };
      int first = V.Count / 3; for (int k = 0; k <= segs; k++) { double w = 2 * Math.PI * k / segs, cy = Math.Cos(w), cz = Math.Sin(w); for (int e = 0; e < 2; e++) { int j = i + e; var q = e == 0 ? a : b; Vert(new[] { c[0] + prof[j * 2], c[1] + prof[j * 2 + 1] * cy, c[2] + prof[j * 2 + 1] * cz }, Nm(new[] { q[0], q[1] * cy, q[1] * cz }), g, (double)k / segs, len[j] / len[n - 1]); } }
      for (int k = 0; k < segs; k++) { int o = first + k * 2; Tri(o, o + 1, o + 3); Tri(o, o + 3, o + 2); } }
  }

  // A small lamp from `a` to `z`: a flared body and a flat lens at its end.
  public void Lathe2(double[] a, double[] z, Reg body, Reg lens, double r0, double r1) {
    Tube(new[] { a, z }, r0, r1, 12, body, new double[] { 1, 0, 0 }, 1, true); var d = Nm(Ad(z, a, -1)); Tube(new[] { z, Ad(z, d, 0.012) }, r1 * 0.86, r1 * 0.8, 12, lens, new double[] { 1, 0, 0 }, 1, true); }

  // A smooth skin over rings of the same number of points, closed at both ends.
  public void Loft(double[][][] rings, Reg g) {
    int n = rings.Length, m = rings[0].Length; var id = new int[n, m]; var mid = new double[n][]; for (int i = 0; i < n; i++) { mid[i] = new double[3]; foreach (var q in rings[i]) mid[i] = Ad(mid[i], q, 1.0 / m); }
    for (int i = 0; i < n; i++) for (int k = 0; k < m; k++) { var du = Ad(rings[i][(k + 1) % m], rings[i][(k + m - 1) % m], -1); var dv = Ad(rings[Math.Min(n - 1, i + 1)][k], rings[Math.Max(0, i - 1)][k], -1); var nn = Nm(Cr(du, dv)); if (Dot(nn, Ad(rings[i][k], mid[i], -1)) < 0) nn = Ad(new double[3], nn, -1); id[i, k] = Vert(rings[i][k], nn, g, (double)i / (n - 1), (double)k / m); }
    for (int i = 0; i < n - 1; i++) for (int k = 0; k < m; k++) { int q = (k + 1) % m; Tri(id[i, k], id[i, q], id[i + 1, q]); Tri(id[i, k], id[i + 1, q], id[i + 1, k]); }
    foreach (int i in new[] { 0, n - 1 }) { var nn = Nm(Ad(mid[i], mid[i == 0 ? 1 : n - 2], -1)); int c = Vert(mid[i], nn, g, 0.5, 0.5); var e = new int[m]; for (int k = 0; k < m; k++) e[k] = Vert(rings[i][k], nn, g, 0.5, 0.5); for (int k = 0; k < m; k++) Tri(c, e[k], e[(k + 1) % m]); }
  }

  public void Box(double[] c, double sx, double sy, double sz, Reg g) {
    for (int ax = 0; ax < 3; ax++) for (int s = -1; s <= 1; s += 2) { var n = new double[3]; n[ax] = s; var h = new[] { sx / 2, sy / 2, sz / 2 }; int b = (ax + 1) % 3, d = (ax + 2) % 3; var q = new int[4]; for (int k = 0; k < 4; k++) { var p = (double[])c.Clone(); p[ax] += s * h[ax]; p[b] += (k == 0 || k == 3 ? -1 : 1) * h[b]; p[d] += (k < 2 ? -1 : 1) * h[d]; q[k] = Vert(p, n, g, k == 0 || k == 3 ? 0.2 : 0.8, k < 2 ? 0.2 : 0.8); } Tri(q[0], q[1], q[2]); Tri(q[0], q[2], q[3]); } }

  public Mesh Done(string name, Tex t) { return new Mesh { Name = name, V = V.ToArray(), N = N.ToArray(), U = U.ToArray(), I = I.ToArray(), T = t, Tint = true }; }
}

public static class Bike {
  public const double R = 1.15, Rear = -0.04, Fork = 3.18, Mid = 1.57; // the wheels' radius, the hubs, the bike's middle
  static double[] S(double a, double y, double x) { return new[] { x, y, Mid - a }; }
  static double[][] L(params double[][] p) { return p; }
  static double[] X = { 1, 0, 0 }, Up = { 0, 1, 0 };
  // the frame's corners: cranks, the seat tube's top, the head tube's top and foot, the saddle
  static double Ca = 1.32, Cy = 0.95, Ta = 0.92, Ty = 2.6, Ha = 2.62, Hy = 2.82, Ba = 2.765, By = 2.4;

  static double[][] Straight(double[] a, double[] b, int n) { var o = new double[n + 1][]; for (int i = 0; i <= n; i++) o[i] = Bld.Ad(a, Bld.Ad(b, a, -1), (double)i / n); return o; }

  // a point `r` out from a hub, `lean` along (as a sine) toward the front
  static double[] Rim(double hub, double lean, double r, double x) { return S(hub + lean * r, R + Math.Sqrt(1 - lean * lean) * r, x); }

  public static Mesh Frame(Tex t) {
    var b = new Bld();
    b.Tube(L(S(Ca, Cy, 0), S(Ba - 0.02, By + 0.03, 0)), 0.105, 0.105, 14, Atlas.Down, X, 0.92, false);
    b.Tube(L(S(Ta + 0.03, Ty - 0.13, 0), S(Ha + 0.02, Hy - 0.1, 0)), 0.07, 0.078, 12, Atlas.Top, X, 1, false);
    b.Tube(L(S(Ca, Cy, 0), S(Ta, Ty, 0)), 0.075, 0.075, 12, Atlas.Seat, X, 1, true);
    b.Tube(L(S(Ha, Hy, 0), S(Ba, By, 0)), 0.095, 0.1, 16, Atlas.Head, X, 1, true);
    b.Lathe(S(Ca, Cy, 0), new[] { -0.13, 0, -0.13, 0.115, 0.13, 0.115, 0.13, 0 }, 16, Atlas.Paint, 0.7); // the shell the cranks turn in
    foreach (int s in new[] { -1, 1 }) {
      b.Tube(Bld.Curve(L(S(Rear, R, s * 0.185), S(0.5, R - 0.075, s * 0.165), S(1.05, R - 0.155, s * 0.115), S(Ca - 0.03, Cy + 0.01, s * 0.075)), 2), 0.034, 0.05, 8, Atlas.White, X, 0.8, true); // chain stays
      b.Tube(Bld.Curve(L(S(Rear, R, s * 0.185), S(0.42, 1.88, s * 0.13), S(Ta - 0.03, Ty - 0.09, s * 0.055)), 3), 0.034, 0.036, 8, Atlas.White, X, 1, true); // seat stays
      b.Tube(Bld.Curve(L(S(Ba + 0.03, By - 0.075, s * 0.085), S(Ba + 0.115, By - 0.33, s * 0.125), S(3.03, 1.6, s * 0.13), S(Fork, R, s * 0.13)), 3), 0.066, 0.036, 8, Atlas.White, X, 0.62, true); // fork
      b.Lathe(S(Rear, R, s * 0.2), new[] { -0.03, 0, -0.03, 0.055, 0.03, 0.055, 0.03, 0 }, 10, Atlas.Silver, 0.7);
      b.Lathe(S(Fork, R, s * 0.145), new[] { -0.03, 0, -0.03, 0.05, 0.03, 0.05, 0.03, 0 }, 10, Atlas.Silver, 0.7);
      // the rack points: two small bosses on the seat stays, two on the fork
      b.Lathe(S(0.42, 1.88, s * 0.165), new[] { -0.02, 0, -0.02, 0.024, 0.02, 0.024, 0.02, 0 }, 8, Atlas.Silver, 0.7);
      b.Lathe(S(2.985, 1.75, s * 0.165), new[] { -0.02, 0, -0.02, 0.024, 0.02, 0.024, 0.02, 0 }, 8, Atlas.Silver, 0.7);
      // brakes, front and rear
      b.Tube(Bld.Curve(L(Rim(Fork, -0.235, 1.262, 0), Rim(Fork, -0.23, 1.235, s * 0.085), Rim(Fork, -0.225, 1.13, s * 0.09), Rim(Fork, -0.22, 1.04, s * 0.062)), 2), 0.03, 0.026, 6, Atlas.Dark, Up, 1, true);
      b.Tube(Bld.Curve(L(Rim(Rear, 0.49, 1.262, 0), Rim(Rear, 0.485, 1.235, s * 0.085), Rim(Rear, 0.48, 1.13, s * 0.09), Rim(Rear, 0.475, 1.04, s * 0.062)), 2), 0.03, 0.026, 6, Atlas.Dark, Up, 1, true);
      // half the drop bars, taped from the bend on
      b.Tube(L(S(2.96, 3.08, 0), S(2.96, 3.08, s * 0.38)), 0.042, 0.038, 10, Atlas.Dark, Up, 1, false);
      b.Tube(Bld.Curve(L(S(2.96, 3.08, s * 0.36), S(2.96, 3.08, s * 0.56), S(3.05, 3.08, s * 0.67), S(3.22, 3.075, s * 0.7), S(3.38, 2.98, s * 0.7), S(3.42, 2.82, s * 0.7), S(3.35, 2.67, s * 0.7), S(3.2, 2.6, s * 0.7), S(3.02, 2.58, s * 0.7)), 3), 0.047, 0.047, 10, Atlas.Tape, Up, 1, true);
      // the brake hoods and levers
      b.Tube(Bld.Curve(L(S(3.2, 3.09, s * 0.7), S(3.36, 3.12, s * 0.7), S(3.47, 3.17, s * 0.7), S(3.5, 3.24, s * 0.7)), 2), 0.055, 0.04, 8, Atlas.Tape, X, 0.85, true);
      b.Tube(Bld.Curve(L(S(3.46, 3.14, s * 0.7), S(3.54, 3.0, s * 0.705), S(3.53, 2.82, s * 0.715), S(3.47, 2.68, s * 0.72)), 2), 0.028, 0.018, 6, Atlas.Silver, X, 1.3, true);
    }
    b.Tube(L(S(Ba + 0.045, By - 0.1, -0.1), S(Ba + 0.045, By - 0.1, 0.1)), 0.075, 0.075, 10, Atlas.White, Up, 1, true); // the fork's crown
    b.Tube(L(Rim(Rear, 0.525, 1.245, -0.1), Rim(Rear, 0.525, 1.245, 0.1)), 0.032, 0.032, 6, Atlas.White, Up, 1, false); // the stays' bridge
    b.Tube(L(S(Ha + 0.01, Hy - 0.02, 0), S(Ha - 0.05, Hy + 0.15, 0)), 0.08, 0.07, 12, Atlas.Dark, X, 1, true); // spacers
    b.Tube(L(S(Ha - 0.05, Hy + 0.1, 0), S(2.97, 3.08, 0)), 0.06, 0.055, 10, Atlas.Dark, X, 0.9, true); // stem
    b.Tube(L(S(Ta + 0.01, Ty - 0.05, 0), S(0.8, 3.06, 0)), 0.052, 0.052, 10, Atlas.Dark, X, 1, false); // seat post
    b.Lathe(S(Ta, Ty - 0.02, 0), new[] { -0.095, 0, -0.095, 0.045, 0.095, 0.045, 0.095, 0 }, 8, Atlas.Silver, 0.7);
    // the saddle: rings from its tail to its nose (along, half width, top)
    var sd = new double[][] { new[] { 0.3, 0.13, 3.2 }, new[] { 0.34, 0.24, 3.225 }, new[] { 0.45, 0.285, 3.225 }, new[] { 0.6, 0.26, 3.21 }, new[] { 0.78, 0.17, 3.195 }, new[] { 0.98, 0.1, 3.195 }, new[] { 1.2, 0.075, 3.195 }, new[] { 1.34, 0.062, 3.185 }, new[] { 1.38, 0.035, 3.165 } };
    var rings = new double[sd.Length][][]; for (int i = 0; i < sd.Length; i++) { rings[i] = new double[14][]; double hh = i == 0 || i == sd.Length - 1 ? 0.035 : 0.06; for (int k = 0; k < 14; k++) { double a = 2 * Math.PI * k / 14, c = Math.Cos(a), e = Math.Sin(a); double dip = 0.02 * (1 - Math.Min(1, Math.Abs(c) * 1.6)); rings[i][k] = S(sd[i][0], sd[i][2] - hh + hh * Math.Sign(e) * Math.Pow(Math.Abs(e), 0.75) - (e > 0 ? dip : 0) - 0.05 * c * c, sd[i][1] * Math.Sign(c) * Math.Pow(Math.Abs(c), 0.8)); } }
    b.Loft(rings, Atlas.Saddle);
    foreach (int s in new[] { -1, 1 }) b.Tube(Bld.Curve(L(S(0.45, 3.12, s * 0.09), S(0.6, 3.07, s * 0.055), S(0.95, 3.07, s * 0.045), S(1.18, 3.12, s * 0.02)), 2), 0.016, 0.016, 5, Atlas.Silver, X, 1, false); // its rails
    // the rear sprockets, the chain and the rear changer (right side)
    b.Lathe(S(Rear, R, 0), new[] { 0.075, 0.05, 0.075, 0.2, 0.09, 0.2, 0.092, 0.165, 0.105, 0.165, 0.107, 0.13, 0.12, 0.13, 0.122, 0.1, 0.135, 0.1, 0.137, 0.05 }, 20, Atlas.Silver, 0.95);
    double cx = 0.115;
    b.Tube(L(S(Rear, R + 0.13, cx), S(Ca, Cy + 0.262, 0.15)), 0.02, 0.02, 4, Atlas.Chain, X, 0.8, false);
    b.Tube(Bld.Curve(L(S(Rear + 0.02, R - 0.13, cx + 0.01), S(0.1, 0.86, cx + 0.02), S(0.02, 0.66, cx + 0.03), S(0.12, 0.6, cx + 0.03), S(0.24, 0.63, cx + 0.03), S(Ca, Cy - 0.262, 0.15)), 2), 0.02, 0.02, 4, Atlas.Chain, X, 0.8, false);
    b.Tube(Bld.Curve(L(S(Rear + 0.03, R - 0.05, 0.215), S(0.06, 1.0, 0.24), S(0.1, 0.88, 0.2)), 2), 0.035, 0.04, 7, Atlas.Dark, X, 1, true);
    b.Tube(L(S(0.1, 0.87, cx + 0.06), S(0.11, 0.62, cx + 0.06)), 0.03, 0.03, 6, Atlas.Silver, X, 0.5, true);
    foreach (var w in new[] { S(0.1, 0.86, cx + 0.03), S(0.11, 0.63, cx + 0.03) }) b.Lathe(w, new[] { -0.018, 0, -0.018, 0.055, 0.018, 0.055, 0.018, 0 }, 10, Atlas.Dark, 0.7);
    // the front lamp, and the red reflector on the seat post
    b.Lathe2(S(Ba + 0.1, By + 0.24, 0), S(Ba + 0.29, By + 0.27, 0), Atlas.Dark, Atlas.Lens, 0.06, 0.085);
    b.Lathe2(S(0.83, 2.8, 0), S(0.74, 2.79, 0), Atlas.Dark, Atlas.Red, 0.05, 0.065);
    return b.Done("Frame", t);
  }

  // One wheel, for both ends: the tyre, a deep rim, 24 spokes and the hub.
  public static Mesh Wheel(Tex t) {
    var b = new Bld(); var c = S(Fork, R, 0); var ty = new double[9 * 2]; for (int i = 0; i < 9; i++) { double a = Math.PI * 2 * i / 8 + Math.PI / 2; ty[i * 2] = -0.052 * Math.Cos(a); ty[i * 2 + 1] = 1.098 - 0.052 * Math.Sin(a); }
    b.Lathe(c, ty, 48, Atlas.Tyre, 0.2);
    b.Lathe(c, new[] { -0.036, 1.075, -0.042, 1.03, -0.032, 0.95, 0, 0.915, 0.032, 0.95, 0.042, 1.03, 0.036, 1.075 }, 48, Atlas.Rim, 0.6);
    b.Lathe(c, new[] { -0.09, 0, -0.09, 0.045, -0.075, 0.085, -0.06, 0.045, 0.06, 0.045, 0.075, 0.085, 0.09, 0.045, 0.09, 0 }, 12, Atlas.Silver, 0.8);
    for (int i = 0; i < 24; i++) { double a = 2 * Math.PI * (i + 0.5) / 24, h = a + (i % 4 < 2 ? 0.5 : -0.5); int s = i % 2 == 0 ? 1 : -1; b.Tube(L(new[] { s * 0.072, c[1] + 0.07 * Math.Cos(h), c[2] + 0.07 * Math.Sin(h) }, new[] { 0, c[1] + 0.93 * Math.Cos(a), c[2] + 0.93 * Math.Sin(a) }), 0.011, 0.011, 4, Atlas.Silver, X, 1, false); }
    return b.Done("Wheel", t);
  }

  // The chainrings, both arms (the right one forward) and the pedals, turning about their middle.
  public static Mesh Cranks(Tex t) {
    var b = new Bld(); double arm = 0.52;
    b.Lathe(S(Ca, Cy, 0.15), new[] { -0.012, 0.205, -0.012, 0.275, 0.012, 0.275, 0.012, 0.205, -0.012, 0.205 }, 32, Atlas.Ring, 0.7);
    b.Lathe(S(Ca, Cy, 0.125), new[] { -0.01, 0.16, -0.01, 0.215, 0.01, 0.215, 0.01, 0.16, -0.01, 0.16 }, 24, Atlas.Ring, 0.7);
    for (int i = 0; i < 5; i++) { double a = 2 * Math.PI * i / 5 + 0.6; b.Tube(L(S(Ca, Cy, 0.165), S(Ca + 0.225 * Math.Cos(a), Cy + 0.225 * Math.Sin(a), 0.15)), 0.036, 0.024, 6, Atlas.Dark, X, 0.5, true); }
    foreach (int s in new[] { -1, 1 }) {
      b.Lathe(S(Ca, Cy, s * 0.185), new[] { -0.055, 0, -0.055, 0.075, 0.045, 0.07, 0.045, 0 }, 14, Atlas.Dark, 0.7);
      b.Tube(L(S(Ca, Cy, s * 0.2), S(Ca + s * arm, Cy, s * 0.235)), 0.06, 0.045, 8, Atlas.Dark, X, 0.6, true);
      b.Lathe(S(Ca + s * arm, Cy, s * 0.4), new[] { -0.17, 0, -0.17, 0.028, 0.17, 0.028, 0.17, 0 }, 8, Atlas.Silver, 0.7);
      foreach (int e in new[] { -1, 1 }) b.Box(S(Ca + s * arm + e * 0.085, Cy, s * 0.42), 0.28, 0.05, 0.03, Atlas.Dark);
      foreach (double x in new[] { 0.29, 0.42, 0.55 }) b.Box(S(Ca + s * arm, Cy, s * x), 0.025, 0.045, 0.17, Atlas.Dark);
    }
    return b.Done("Cranks", t);
  }

  // The front rack, shown only with the basket on it: a tray over the wheel and two struts to the hub.
  public static double TrayY = 2.47, TrayA = 3.6;
  public static Mesh Rack(Tex t) {
    var b = new Bld(); double y = TrayY - 0.025, a0 = TrayA - 0.42, a1 = TrayA + 0.42;
    foreach (int s in new[] { -1, 1 }) {
      b.Tube(Bld.Curve(L(S(Fork, R + 0.02, s * 0.175), S(3.3, 1.7, s * 0.2), S(TrayA - 0.02, y, s * 0.3)), 3), 0.022, 0.022, 6, Atlas.Dark, X, 1, false);
      b.Tube(L(S(a0, y, s * 0.3), S(a1, y, s * 0.3)), 0.022, 0.022, 6, Atlas.Dark, X, 1, true);
      b.Tube(L(S(a0 + 0.02, y, s * 0.12), S(Ba + 0.1, By - 0.02, s * 0.06)), 0.02, 0.02, 6, Atlas.Dark, X, 1, false);
    }
    for (int i = 0; i < 4; i++) { double a = a0 + (a1 - a0) * i / 3; b.Tube(L(S(a, y, -0.3), S(a, y, 0.3)), 0.02, 0.02, 6, Atlas.Dark, Up, 1, false); }
    return b.Done("FrontRack", t);
  }
}

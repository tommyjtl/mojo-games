"""Harbor Bend. Generate the blockout and the finished street elevations."""

from std.math import sin, cos
from block import (
    District,
    F,
    Point,
    PI,
    forward,
    lane,
    MARQUEE_X,
    MARQUEE_Z,
    MARQUEE_WIDTH,
    MARQUEE_DEPTH,
    MARQUEE_BASE,
)
from canvas import V, at, mix, Canvas
from light import Sunlight, projected, sky


@fieldwise_init
struct Panel(ImplicitlyCopyable):
    var a: V
    var b: V
    var c: V
    var d: V
    var color: UInt32


struct Scene:
    var panels: List[Panel]
    var large: Bool
    var detailed: Bool
    var sun: Sunlight

    def quad(mut self, a: V, b: V, c: V, d: V, color: UInt32):
        var pigment = color
        if self.detailed:
            match Int(color):
                case 0x736675:
                    pigment = 0x87796C
                case 0xCB9D8C:
                    pigment = 0xCCB697
                case 0xE9BE9C:
                    pigment = 0xD7BE9F
                case 0xF6CA9B:
                    pigment = 0xDCC8A8
                case 0xCE9F90:
                    pigment = 0xB09E8A
                case 0xFFC076:
                    pigment = 0xFEC354
                case 0xC38BA0:
                    pigment = 0x897AA6
                case 0x337585:
                    pigment = 0x305267
                case 0x285675:
                    pigment = 0x263E55
                case 0x625271:
                    pigment = 0x427183
                case _:
                    pass
        self.panels.append(Panel(a, b, c, d, pigment))

    def strip(mut self, a: Point, b: Point, low: F, high: F, color: UInt32):
        self.quad(at(a, low), at(b, low), at(b, high), at(a, high), color)

    def flat(
        mut self, a: Point, b: Point, edge: Point, height: F, color: UInt32
    ):
        self.quad(
            at(a, height),
            at(b, height),
            at(b + edge, height),
            at(a + edge, height),
            color,
        )

    def road(mut self, o: Point, f: Point, length: F, outside: F):
        var r = f.right()
        var end = o + f * length
        self.flat(o - r * 3.25, end - r * 3.25, r * 6.5, -0.115, 0x736675)
        for sign in [-1, 1]:
            var d = r * F(sign)
            var shift = d * 3.25
            var inset = F(-3.5) if F(sign) == outside else F(3.5)
            var start = o + f * inset
            var finish = end - f * inset
            self.quad(
                at(start + shift, -0.115),
                at(finish + shift, -0.115),
                at(finish + d * 3.5, 0),
                at(start + d * 3.5, 0),
                0xCB9D8C,
            )
            self.flat(
                start + d * 3.5, finish + d * 3.5, d * 0.22, 0.005, 0xFFE3B7
            )
            for i in range(6, Int(length) - 5, 3):
                var p = o + f * F(i) + d * 3.73
                self.flat(p, p + d * 2.95, f * 0.035, 0.003, 0xCE9F90)
            for i in range(9, Int(length) - 8, 6):
                var p = o + f * F(i) + d * 3
                self.flat(p, p + f * 2.3, d * 0.075, -0.107, 0xF6CCA3)
        for i in range(9, Int(length) - 8, 5):
            var p = o + f * F(i)
            self.flat(p, p + f * 2.4, r * 0.13, -0.107, 0xFFC076)
        for dist in [5, Int(length) - 5]:
            for i in range(-4, 5):
                var p = o + f * (F(dist) - 0.9) + r * (F(i) * 0.64 - 0.195)
                self.flat(p, p + f * 1.8, r * 0.39, -0.105, 0xFFE5C6)

    def elevations(mut self, city: District):
        for k in range(len(city.solids)):
            var body = city.solids[k]
            var h = body.height
            for j in range(body.start, body.stop):
                var wall = city.walls[j]
                var a = wall.a
                var b = wall.b
                var n = wall.normal
                var size = (b - a).length()
                var dir = (b - a).unit()
                var sun = max(F(0), n.dot(Point(-0.85, 0.52)))
                var base = mix(body.color, 0x534C86, 0.49 * (1 - sun))
                if self.detailed:
                    base = mix(
                        body.color,
                        0x614A75,
                        0.31 * (1 - max(F(0), n.dot(Point(-0.90, -0.43)))),
                    )
                self.strip(a, b, -1.02, h, base)
                var corner = city.walls[body.start].a
                self.quad(
                    at(corner, h), at(a, h), at(b, h), at(corner, h), body.color
                )
                if size < 0.24:
                    continue
                if h < 1:
                    self.flat(a, b, n * 0.09, h + 0.01, 0xFFDFB7)
                    self.strip(
                        a + n * 0.09, b + n * 0.09, h - 0.16, h + 0.01, 0xFFDFB7
                    )
                    continue
                if self.detailed and (
                    k == 2 or (a.x >= 286 and a.z >= 191 and h == 4)
                ):
                    continue
                var arcade = abs(n.x + n.z) < 0.02 and size > 14
                var trim = UInt32(0xF56548) if k != 2 else UInt32(0xFFD269)
                if self.detailed:
                    var trims = [
                        UInt32(0xED6350),
                        UInt32(0x349795),
                        UInt32(0xE6A735),
                        UInt32(0xBC5679),
                    ]
                    trim = trims[(k + 1) % 4] if not arcade else UInt32(
                        0xE77B29
                    )
                    self.flat(a, b, n * 0.34, h, 0xFFE6BB)
                    self.strip(
                        a + n * 0.34, b + n * 0.34, h - 0.25, h, 0xFFE4BD
                    )
                    self.flat(a, b, n * 0.24, 3.24, trim)
                    self.strip(a + n * 0.24, b + n * 0.24, 3.16, 3.24, trim)
                self.strip(a + n * 0.024, b + n * 0.024, 0, 0.41, 0x46415C)
                self.strip(a + n * 0.025, b + n * 0.025, h - 0.4, h, 0xFFE2BC)
                self.strip(
                    a + n * 0.032, b + n * 0.032, h - 0.59, h - 0.4, trim
                )
                var bays = max(1, Int(size / 5))
                var delta = (b - a) * (1 / F(bays))
                for i in range(bays):
                    var x = a + delta * F(i)
                    var p = x + delta * 0.085 + n * 0.045
                    var q = x + delta * 0.915 + n * 0.045
                    var glass = UInt32(0x285675) if i % 3 else UInt32(0x337585)
                    self.strip(p, q, 0.32, 3.03, 0x27314B)
                    self.strip(p + n * 0.018, q + n * 0.018, 0.6, 2.51, glass)
                    var m = p + delta * 0.195 + n * 0.03
                    self.strip(m, m + dir * 0.09, 0.33, 2.64, 0x272D49)
                    if self.detailed:
                        self.bay(x, delta, n, h, k, i, trim)
                    if self.detailed and arcade:
                        self.stall(x, delta, n, i + k)
                    if h > 6 and not self.detailed:
                        self.strip(p, q, 4.62, 6.33, 0x625271)
                        self.strip(
                            p + n * 0.03, q + n * 0.03, 4.47, 4.7, 0xFFE1BF
                        )
                    if (
                        arcade
                        or k == 2
                        or k == 3
                        or (
                            i % 4 < 2
                            and size > 14
                            and (not self.detailed or k % 3 == 1)
                        )
                    ):
                        var depth = F(1.02) if arcade else F(1.54)
                        var width = delta * (1.0 / 6)
                        for s in range(6):
                            var start = x + width * F(s)
                            var tip = start + n * depth
                            var cloth = trim if s % 2 == 0 else UInt32(0xFFDC9F)
                            self.quad(
                                at(start, 4.02),
                                at(start + width, 4.02),
                                at(tip + width, 3.72),
                                at(tip, 3.72),
                                cloth,
                            )
                            self.strip(tip, tip + width, 3.48, 3.72, cloth)
                        self.flat(x, x + delta, n * depth, 3.47, 0x9D4956)
                        if not self.detailed:
                            self.flat(
                                x,
                                x + delta,
                                n * (depth + 0.22),
                                0.009,
                                0x9C7780,
                            )
        if self.detailed:
            self.landmarks()
            return
        # Twin fins rise above the cinema on the northwest plaza.
        for i in range(2):
            var z = 12 + F(i) * 1.3
            var a = Point(15.1, z)
            var b = Point(11, z)
            var top = 11.2 - F(i) * 1.6
            self.strip(a, b, 4.25, top, 0xF25146)
            self.strip(a, a + Point(0, 0.56), 4.25, top, 0xFFD66B)
            self.strip(
                a + Point(0, 0.56), b + Point(0, 0.56), 4.25, top, 0xFF9766
            )
            self.flat(a, b, Point(0, 0.56), top, 0xFFEBAB)

    def palm(mut self, p: Point, h: F, seed: F):
        var up = Point(sin(seed), cos(seed)) * 0.56
        for i in range(6):
            var a = forward(F(i) * PI / 3)
            var b = forward(F(i + 1) * PI / 3)
            self.quad(
                at(p + a * 0.24, -1),
                at(p + b * 0.24, -1),
                at(p + up + b * 0.13, h),
                at(p + up + a * 0.13, h),
                mix(0x493652, 0xAE6550, 0.42 + 0.38 * a.x),
            )
        if self.detailed:
            self.fronds(p + up, h, seed)
            return
        for i in range(10):
            var d = forward(F(i) * PI * 0.764 + seed)
            var peak = 1.8 - F(i) * 0.15
            var root = at(p + up, h)
            var end = at(p + up + d * (2.25 + F(i) * 0.109), h + peak - 1.41)
            var mid = at(p + up + d * 1.61, h + peak)
            var edge = at(d.right() * 0.52, -0.36)
            self.quad(root, mid, end, mid + edge, 0x235660)
            self.quad(
                root,
                mid,
                end,
                mid - V(edge.x, -edge.y, edge.z),
                UInt32(0x398675) if i % 2 else UInt32(0x30666B),
            )

    def __init__(out self, city: District):
        self.panels = []
        self.large = city.phase >= 3
        self.detailed = city.phase >= 4
        self.sun = Sunlight(self.detailed)
        # Water and distant headlands beyond the perimeter.
        self.flat(
            Point(-550, -550), Point(550, -550), Point(0, 1100), -1, 0x62BFC4
        )
        var island = Point(150, 90) if city.phase >= 3 else Point(50, 45)
        var radius = F(390) if city.phase >= 3 else F(258)
        for i in range(96):
            var d = forward(F(i) * PI / 48)
            var a = island + d * radius
            var b = island + forward(F(i + 1) * PI / 48) * radius
            var h = 7 + 9 * sin(F(i) * 0.58905) + 5 * cos(F(i) * 1.63625)
            var h2 = (
                7 + 9 * sin(F(i + 1) * 0.58905) + 5 * cos(F(i + 1) * 1.63625)
            )
            self.quad(at(a, -2), at(a, h), at(b, h2), at(b, -2), 0xC38BA0)
        for i in range(32):
            var x = -19 - F(i) * 2
            var z = 45 + 26 * sin(F(i) * 5.6)
            self.flat(
                Point(x, z),
                Point(x, z + 2 + 5 * cos(x)),
                Point(0.36, 0),
                -0.98,
                0xFFE6BD,
            )
        if city.phase >= 3:
            self.avenue()
        else:
            for i in range(8):
                var o = F(i) * 13
                self.palm(Point(o, -8.2), 8 + 2 * sin(o), o)
                self.palm(Point(100 - o, 98.4), 7 + 2 * cos(o), o + 3)
                self.palm(Point(-8.2, o), 8 + cos(o), o + 5)
                self.palm(Point(108.2, 90 - o), 9 + sin(o), o + 1)
            self.flat(
                Point(3.5, 3.5), Point(96.5, 3.5), Point(0, 83), 0, 0xE9BE9C
            )
            for t in [0, 1]:
                var x = F(t) * 100
                var z = F(t) * 90
                var sign = F(2 * t - 1)
                self.road(Point(0, z), Point(1, 0), 100, sign)
                self.road(Point(x, 0), Point(0, 1), 90, -sign)
                self.flat(
                    Point(-7, z + 3.5 * sign),
                    Point(107, z + 3.5 * sign),
                    Point(0, sign * 3.5),
                    0,
                    0xF6CA9B,
                )
                self.flat(
                    Point(x + 3.5 * sign, -7),
                    Point(x + 3.5 * sign, 97),
                    Point(sign * 3.5, 0),
                    0,
                    0xF6CA9B,
                )
                for x0 in [0, 100]:
                    self.flat(
                        Point(F(x0) - 3.5, z - 3.5),
                        Point(F(x0) + 3.5, z - 3.5),
                        Point(0, 7),
                        -0.115,
                        0x736675,
                    )
        # The central strip of paving breaks at both mouths.
        self.flat(
            lane(23, -2.25),
            lane(106, -2.25),
            lane(0, 4.5) - lane(0, 0),
            0.004,
            0xD49D86,
        )
        for i in range(24, 106, 3):
            self.flat(
                lane(F(i), -2.25),
                lane(F(i), 2.25),
                Point(0.04, 0.04),
                0.007,
                0xAE7777,
            )
        self.flat(
            lane(54, -8),
            lane(71, -8),
            lane(0, 16) - lane(0, 0),
            0.005,
            0xFFCE97,
        )
        self.elevations(city)
        if self.detailed:
            for face in self.panels:
                var a = projected(face.a)
                var b = projected(face.b)
                var p = projected(face.c)
                var d = projected(face.d)
                self.sun.cast(a, b, p)
                self.sun.cast(p, d, a)
            return
        # Profile of a low evening sun, above the water to the west.
        var center = V(-222, 34, -11)
        for i in range(32):
            var a = forward(F(i) * PI / 16)
            var b = forward(F(i + 1) * PI / 16)
            self.quad(
                center,
                center + V(0, a.x * 17, a.z * 17),
                center + V(0, b.x * 17, b.z * 17),
                center,
                0xFFFFC1,
            )

    def draw(self, mut c: Canvas):
        if self.detailed:
            sky(c)
        for face in self.panels:
            var a = c.view(face.a)
            var b = c.view(face.b)
            var d = c.view(face.d)
            var p = c.view(face.c)
            var far = max(max(a.z, b.z), max(d.z, p.z))
            if (
                far <= 0
                or min(min(a.x, b.x), min(d.x, p.x)) > far
                or max(max(a.x, b.x), max(d.x, p.x)) < -far
            ):
                continue
            var color = mix(
                face.color,
                0xF7B49C,
                ((a.z + b.z + p.z + d.z - 52) * 0.0015).clamp(0, 0.69),
            )
            if face.color == 0xFFFFC1 or (
                self.large and face.color == 0x62BFC4
            ):
                color = face.color
            if self.detailed:
                var tint = face.color
                if tint == 0x62BFC4:
                    color = 0x339FAF
                else:
                    color = mix(
                        tint,
                        0xF4D2B1,
                        ((a.z + b.z + p.z + d.z - 40) * 0.0017).clamp(0, 0.82),
                    )
            c.face(a, b, p, color)
            c.face(p, d, a, color)

    def avenue(mut self):
        # Every segment ends on the same intersection slab as its neighbours.
        for row in range(3):
            var z = 90 * F(row)
            for col in range(4):
                var x = 100 * F(col)
                self.flat(
                    Point(x - 3.5, z - 3.5),
                    Point(x + 3.5, z - 3.5),
                    Point(0, 7),
                    -0.115,
                    0x736675,
                )
                if col < 3:
                    self.road(Point(x, z), Point(1, 0), 100, F(row - 1))
                if row < 2:
                    var outside = F(1) if col == 0 else (
                        F(-1) if col == 3 else F(0)
                    )
                    self.road(Point(x, z), Point(0, 1), 90, outside)
                    if col < 3:
                        self.flat(
                            Point(x + 3.5, z + 3.5),
                            Point(x + 96.5, z + 3.5),
                            Point(0, 83),
                            0,
                            0xE9BE9C,
                        )
        self.flat(Point(-7, -7), Point(309, -7), Point(0, 3.5), 0, 0xF6CA9B)
        self.flat(
            Point(-7, 183.5), Point(309, 183.5), Point(0, 15.5), 0, 0xF6CA9B
        )
        self.flat(Point(-7, -3.5), Point(-7, 183.5), Point(3.5, 0), 0, 0xF6CA9B)
        self.flat(
            Point(303.5, -3.5), Point(303.5, 183.5), Point(5.5, 0), 0, 0xF6CA9B
        )
        for i in range(20):
            var j = F(i) * 15.4
            self.palm(Point(j, -8.4), 8 + sin(j), j)
            if i < 17:
                self.palm(Point(j, 200.5), 7 + 2 * cos(j), j + 2)
            if i < 13:
                self.palm(Point(-8.2, j), 9 + cos(j), j + 3)
                self.palm(Point(310.1, j), 9 + sin(j), j + 1)
        # Tennis courts. The low coping has a matching collision footprint.
        for j in [0, 1]:
            var x = 212 + F(j) * 40
            self.flat(
                Point(x, 15), Point(x + 35, 15), Point(0, 60), 0.05, 0x459888
            )
            for side in [0, 1]:
                var p = x + 4 + 26 * F(side)
                self.flat(
                    Point(p, 20), Point(p, 70), Point(0.26, 0), 0.067, 0xFFE9C1
                )
                var z = 20 + 50 * F(side)
                self.flat(
                    Point(x + 4, z),
                    Point(x + 30, z),
                    Point(0, 0.26),
                    0.067,
                    0xFFE9C1,
                )
            self.strip(Point(x + 3, 45), Point(x + 31, 45), 0, 1, 0x275665)
            self.strip(Point(x + 3, 45), Point(x + 31, 45), 1, 1.13, 0xFFF3C8)
        # A raised water tank is visible from both north and south approaches.
        var center = Point(149, 136)
        for j in range(16):
            var a = forward(F(j) * PI / 8)
            var b = forward(F(j + 1) * PI / 8)
            var p = center + a * 7
            var q = center + b * 7
            var paint = UInt32(0x36738C) if a.x > 0 else UInt32(0x61AAB5)
            self.strip(p, q, 6.7, 11.7, paint)
            self.strip(p, q, 12.8, 14.4, paint)
            self.strip(p, q, 11.7, 12.8, 0xFFE8C6)
            self.quad(
                at(p, 14.4),
                at(q, 14.4),
                at(center, 16.3),
                at(center, 16.3),
                0x934559,
            )
            if j % 2 == 0:
                self.strip(p, p + (q - p) * 0.28, 0, 6.8, 0x514762)
        # Ferry shade sail. The booth, market canopy and cinema fins have
        # intentionally different outlines.
        self.quad(
            V(285, 4, 189),
            V(298, 6, 189),
            V(292, 4.2, 198),
            V(292, 4.2, 198),
            0xFF6636,
        )
        for p in [Point(285, 189), Point(298, 189), Point(292, 198)]:
            var h = F(6.1) if p.x == 298 else F(4.3)
            self.strip(p, p + Point(0.16, 0), 0, h, 0x49465D)
            self.strip(p, p + Point(0, 0.16), 0, h, 0x504A66)
        for j in range(68):
            var p = Point(313 + 18 * sin(F(j) * 0.9) + 23, F(j) * 2.8)
            self.flat(
                p, p + Point(0.19, 0), Point(0, 2.8 + sin(p.z)), -0.98, 0xFFE4BF
            )
        for j in range(3):
            var x = 262 + F(j) * 9
            self.flat(
                Point(x, 183.7),
                Point(x, 188.5),
                Point(0.12, 0),
                0.012,
                0xFFFBDA,
            )
        for j in range(2):
            var x = F(93 + j * 7)
            self.flat(
                Point(x, 96), Point(x, 109), Point(0.15, 0), 0.012, 0xFFF3C2
            )

    def bay(
        mut self,
        a: Point,
        d: Point,
        n: Point,
        h: F,
        k: Int,
        i: Int,
        trim: UInt32,
    ):
        # Group shop doors, shade bands and balcony piers into larger masses.
        var p = a + d * 0.085 + n * 0.077
        var q = p + d * 0.83
        self.strip(p, q, 2.12, 2.21, 0x95B9A6)
        self.strip(p + d * 0.53, p + d * 0.553, 0.48, 2.55, 0x283546)
        self.strip(p + d * 0.03, p + d * 0.155, 1.27, 1.36, 0xEBCC85)
        if (k + i) % 3 == 0:
            self.strip(p + d * 0.59, p + d * 0.76, 1.21, 1.93, 0xF8C578)
            self.strip(
                p + d * 0.59 + n * 0.01,
                p + d * 0.76 + n * 0.01,
                1.36,
                1.55,
                trim,
            )
        var pale = UInt32(0xFFEBCA)
        var floor = F(4.04)
        while floor < h - 1.1:
            var start = a + d * 0.129 + n * 0.04
            var end = a + d * 0.87 + n * 0.04
            var top = min(h - 0.63, floor + 1.44)
            var shade = UInt32(0x387283) if i % 3 else UInt32(0x385B74)
            self.strip(start, end, floor, top, shade)
            self.strip(
                start + d * 0.353 + n * 0.02,
                start + d * 0.379 + n * 0.02,
                floor,
                top,
                pale,
            )
            self.strip(
                start + n * 0.01, end + n * 0.01, top - 0.22, top, 0x314767
            )
            self.flat(start, end, n * 0.39, top, trim)
            self.strip(start + n * 0.39, end + n * 0.39, top - 0.10, top, trim)
            if i % 4 < 2 and k % 3 != 0:
                var lip = a + n * 0.63
                self.flat(a, a + d, n * 0.63, floor - 0.12, pale)
                self.strip(lip, lip + d, floor - 0.29, floor - 0.10, 0xCDAD98)
                for bar in range(2):
                    var y = floor + F(bar) * 0.24
                    self.strip(lip, lip + d, y, y + 0.067, pale)
                for bar in range(4):
                    var post = lip + d * (F(bar) * 0.25)
                    self.strip(
                        post, post + d * 0.017, floor - 0.24, floor + 0.24, pale
                    )
            floor += 2.45
        if i % 4 == 1 and h > 5:
            self.strip(
                a + n * 0.12, a + n * 0.12 + d * 0.099, 3.25, h + 0.38, trim
            )
            self.strip(
                a + n * 0.14, a + n * 0.14 + d * 0.035, 3.25, h + 0.38, pale
            )

    def fronds(mut self, p: Point, h: F, seed: F):
        # Angular creases and irregular tips keep palms readable at street scale.
        for j in range(14):
            var f = forward(F(j) * 2.40 + seed)
            var arch = 2.35 - F(j) * 0.167
            var length = 2.24 + F(j) * 0.111
            var ridge = at(p, h)
            for band in range(1, 5):
                var t = F(band) * 0.25
                var y = h + t * arch + sin(t * PI) * 1.06 - 1.47 * t * t
                var end = at(p + f * (t * length), y)
                var wid = 0.59 * (1 - t) + 0.14
                for s in [-1, 1]:
                    var outer = ridge + at(
                        f.right() * (F(s) * wid) + f * 0.14, -0.29
                    )
                    var tip = end + at(
                        f.right() * (F(s) * wid * 0.7) + f * 0.33, -0.35
                    )
                    var green = UInt32(0x196050) if s == 1 else UInt32(0x548348)
                    if j > 9:
                        green = 0x214C4B
                    self.quad(ridge, end, tip, outer, green)
                ridge = end

    def slab(
        mut self, x: F, z: F, width: F, depth: F, y: F, top: F, paint: UInt32
    ):
        var a = Point(x, z)
        var b = Point(x + width, z)
        var d = Point(0, depth)
        self.strip(a, b, y, top, paint)
        self.strip(a + d, b + d, y, top, mix(paint, 0x3A284B, 0.24))
        self.strip(a, a + d, y, top, paint)
        self.strip(b, b + d, y, top, mix(paint, 0x38234A, 0.17))
        self.flat(a, b, d, top, mix(paint, 0xFFE9B9, 0.25))
        if y > 0.3:
            self.flat(a, b, d, y, mix(paint, 0x43243E, 0.37))

    def stall(mut self, a: Point, d: Point, n: Point, index: Int):
        # Painted shutters and shallow shelves stay behind the collision margin.
        var start = a + d * 0.38 + n * 0.12
        var end = start + d * 0.50
        if index % 3 == 0:
            self.strip(start, end, 0.08, 2.48, 0x446773)
            for j in range(8):
                var h = 0.27 + F(j) * 0.27
                self.strip(
                    start + n * 0.015, end + n * 0.015, h, h + 0.023, 0x233D54
                )
            return
        var ink = UInt32(0xF2AE55) if index % 2 == 0 else UInt32(0xD45848)
        self.strip(start, end, 0, 0.87, 0x985543)
        self.flat(start, end, n * 0.157, 0.88, 0xE9B573)
        self.strip(start + n * 0.16, end + n * 0.16, 0.64, 0.89, ink)
        for j in range(8):
            var x = start + d * (F(j) * 0.06) + n * 0.10
            var h = 1.08 + 0.13 * sin(F(j) * 3.8)
            self.strip(
                x, x + d * 0.048, 0.88, h, ink if j % 3 else UInt32(0x88A750)
            )
        self.strip(start, end, 2.23, 2.48, ink)

    def landmarks(mut self):
        var ivory = UInt32(0xFFE7B5)
        var teal = UInt32(0x136665)
        var plum = UInt32(0x402343)
        var rose = UInt32(0xEB4871)
        for center in [Point(205, 180), Point(95, 90)]:
            for sign in [F(-1), F(1)]:
                var q = center + Point(sign * 1.40, -sign * 1.76)
                self.slab(
                    q.x - 0.065,
                    min(q.z, q.z - sign * 2.48),
                    0.13,
                    2.48,
                    4.80,
                    4.94,
                    0x373544,
                )
                self.slab(
                    q.x - 0.105, q.z - 0.243, 0.21, 0.486, 3.845, 4.82, 0x28273B
                )
        # Ferry booth, ticket counter and dock clock.
        self.slab(285.93, 190.93, 10.14, 5.14, 0, 0.74, teal)
        self.slab(285.92, 190.92, 10.16, 5.16, 0.75, 0.88, ivory)
        self.strip(
            Point(286.25, 190.95), Point(295.76, 190.95), 0.88, 2.62, 0x173652
        )
        for j in range(5):
            var x = 286.32 + F(j) * 2.31
            self.slab(x, 190.75, 0.19, 0.23, 0.82, 2.86, ivory)
        self.slab(285.8, 190.70, 10.4, 0.31, 0.95, 1.05, 0xF39D47)
        self.slab(285.8, 190.70, 10.4, 0.31, 2.56, 2.71, ivory)
        self.slab(285.75, 190.67, 10.5, 0.37, 2.71, 3.75, teal)
        self.slab(285.72, 190.58, 10.56, 5.66, 3.73, 3.95, ivory)
        for k in range(4):
            var x = 287.0 + F(k) * 2.3
            self.strip(
                Point(x, 190.9), Point(x + 1.32, 190.9), 2.20, 2.46, 0x71C4BA
            )
        for j in range(16):
            var x = 286.03 + F(j) * 0.62
            self.strip(
                Point(x, 190.71), Point(x + 0.46, 190.71), 0.18, 0.76, 0x298686
            )
        self.slab(285.82, 190.62, 10.43, 0.09, 2.68, 2.78, 0xFFDC87)
        self.slab(285.77, 190.57, 10.47, 0.10, 3.58, 3.63, 0xFF854E)
        # Cinema. A stepped parapet, staggered fins and two faces of the sign.
        self.slab(6.85, 6.85, 8.3, 13.30, 0.08, 0.68, plum)
        self.slab(6.85, 6.85, 8.3, 13.30, 6.85, 7.4, ivory)
        self.slab(7.5, 7.5, 7, 12, 7.4, 8.18, rose)
        self.slab(8.1, 8.15, 5.8, 10.8, 8.18, 8.77, ivory)
        for i in range(2):
            var z = 11.03 + F(i) * 1.75
            var h = 14.42 - F(i) * 1.78
            self.slab(9.4, z, 6.03, 0.85, 4.19, h, rose)
            self.slab(15.42, z + 0.162, 0.08, 0.49, 4.15, h - 0.12, ivory)
            self.slab(9.41, z - 0.02, 6.1, 0.97, h - 0.19, h, ivory)
        for j in range(3):
            var y = 4.38 + F(j) * 0.38
            self.slab(6.97, 6.82, 8.2, 13.4, y, y + 0.14, plum)
        self.slab(15.01, 7.34, 0.08, 12.32, 0.64, 3.09, 0x482046)
        for j in range(6):
            var z = 7.58 + F(j) * 2
            self.strip(
                Point(15.10, z), Point(15.10, z + 1.65), 0.71, 2.75, 0x28516A
            )
            self.strip(
                Point(15.13, z), Point(15.13, z + 1.65), 2.11, 2.19, ivory
            )
        self.slab(15.08, 11.1, 0.16, 2.8, 0.05, 1.08, rose)
        self.slab(15.08, 11.04, 0.32, 2.92, 0.95, 1.09, ivory)
        self.slab(6.67, 6.37, 10.23, 13.9, 3.34, 4.25, plum)
        for y in [MARQUEE_BASE, F(4.22)]:
            self.slab(
                MARQUEE_X,
                MARQUEE_Z,
                MARQUEE_WIDTH,
                MARQUEE_DEPTH,
                y,
                y + 0.13,
                rose,
            )
        # Street trees set inside the existing garden edges and clear of
        # the pilot's line through the two entries to the market.
        for j in range(6):
            self.palm(
                Point(210.47 + F(j % 2) * 79, 20 + F(j // 2) * 24),
                7.3 + sin(F(j)),
                F(j),
            )
        self.slab(15.11, 11.45, 0.44, 3.75, 5.74, 6.86, 0x552549)
        self.slab(15.13, 11.44, 0.45, 3.76, 6.81, 6.93, 0xFFCC86)
        self.flat(
            Point(-6, 191.6), Point(251, 191.6), Point(0, 2.61), 0.012, 0x579F92
        )
        for z in [F(191.65), F(194.10)]:
            self.flat(
                Point(-6, z), Point(251, z), Point(0, 0.092), 0.017, 0xF5E1AB
            )
        for i in range(10):
            var x = 12 + 24 * F(i)
            self.palm(Point(x + 1.25, 196.4), 7.4 + sin(x), x)
            self.slab(x, 195.67, 7, 1.33, 0.33, 0.68, 0x396B56)
            for j in range(7):
                self.slab(
                    x + F(j),
                    195.83,
                    0.98,
                    1.03,
                    0.67,
                    0.91 + 0.17 * sin(x + F(j)),
                    0x56894F,
                )
        for i in range(18):
            var x = F(i) * 16.5 + 5
            var h = 8 + 10 * abs(sin(x))
            self.slab(x - 3, -83, 23, 14, -1.25, 1.08, 0xC8978C)
            self.slab(x, -81, 13, 8, 0, h, 0xB495A0)
            self.slab(x + 1, -80, 9, 5, h, h + 2, 0x927E9A)
        # Market entry canopies bridge the passage above both bollard pairs.
        for u in [F(23), F(106)]:
            for i in range(10):
                var side = F(i) * 0.45 - 2.25
                var paint = UInt32(0xEC663A) if i % 2 == 0 else ivory
                self.flat(
                    lane(u - 0.87, side),
                    lane(u - 0.87, side + 0.45),
                    lane(u + 0.87, 0) - lane(u - 0.87, 0),
                    4.80,
                    paint,
                )
            for sign in [-1, 1]:
                var q = u + F(sign) * 0.88
                self.strip(lane(q, -2.25), lane(q, 2.25), 4.08, 4.81, teal)

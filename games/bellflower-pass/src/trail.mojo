"""Metres east, up, south. The path sculpts a sampled mountain once at load."""

from std.math import cos, floor, sin, sqrt
from std.memory import MutPointer
from std.origin import MutUntrackedOrigin

comptime F = Float32
comptime PITCH = F(0.68)
comptime UP = F(0.733212)
comptime DIRT = 0
comptime GRASS = 1
comptime STONE = 2
comptime WET = 3
comptime COLS = 512
comptime ROWS = 384
comptime LAST = 42
comptime SUB = 12


@fieldwise_init
struct V(ImplicitlyCopyable):
    var x: F
    var y: F
    var z: F

    def __add__(self, p: Self) -> Self:
        return V(self.x + p.x, self.y + p.y, self.z + p.z)

    def __sub__(self, p: Self) -> Self:
        return V(self.x - p.x, self.y - p.y, self.z - p.z)

    def __mul__(self, a: F) -> Self:
        return V(self.x * a, self.y * a, self.z * a)

    def dot(self, p: Self) -> F:
        return self.x * p.x + self.y * p.y + self.z * p.z

    def length(self) -> F:
        return sqrt(self.dot(self))

    def unit(self) -> Self:
        return self * (1 / max(F(0.0001), self.length()))

    def flat(self) -> Self:
        return V(self.x, 0, self.z)


def knot(i: Int) -> V:
    var points = [
        V(-144, 14, -30),
        V(-127, 12, -30),
        V(-112, 10, -33),
        V(-97, 9, -32),
        V(-83, 7, -27),
        V(-72, 5, -15),
        V(-60, 4, -5),
        V(-44, 3, 0),
        V(-24, 1.4, 0),
        V(-10, 0.35, 0),
        V(0, 0, 0),
        V(10, -0.35, -1),
        V(18, -1, 0),
        V(23, -1.9, 5),
        V(22, -2.8, 11),
        V(17, -3.65, 15),
        V(8, -4.4, 15),
        V(-5, -4.85, 15),
        V(-24, -6, 15),
        V(-35, -7, 16),
        V(-45, -8.5, 23),
        V(-54, -9, 25),
        V(-63, -10.5, 20),
        V(-70, -11, 19),
        V(-80, -12, 25),
        V(-101, -12.2, 25),
        V(-111, -13.2, 22),
        V(-120, -14, 23),
        V(-128, -15, 30),
        V(-140, -16, 34),
        V(-146, -17, 41),
        V(-144, -18, 49),
        V(-133, -19, 55),
        V(-118, -20, 55),
        V(-102, -21.5, 54),
        V(-90, -22, 59),
        V(-80, -23, 68),
        V(-66, -24.4, 70),
        V(-48, -26, 70),
        V(-34, -27.5, 70),
        V(-19, -29, 75),
        V(-6, -30, 77),
        V(9, -31, 77),
    ]
    return points[max(0, min(i, LAST))]


def gate(section: Int) -> V:
    match section:
        case 0:
            return knot(0)
        case 1:
            return knot(8)
        case 2:
            return knot(18)
        case 3:
            return knot(33)
        case _:
            return knot(LAST)


def spline(k: Int) -> V:
    var i = k // SUB
    var t = F(k % SUB) / SUB
    var a = knot(i - 1)
    var b = knot(i)
    var c = knot(i + 1)
    var d = knot(i + 2)
    var s = (c - a) * 0.5
    var e = (d - b) * 0.5
    return (
        b + (s + ((c - b) * 3 - s * 2 - e + ((b - c) * 2 + s + e) * t) * t) * t
    )


def ramp(x: F, a: F, b: F) -> F:
    var t = ((x - a) / (b - a)).clamp(0, 1)
    return t * t * (3 - 2 * t)


def noise(i: Int, j: Int) -> F:
    var h = UInt32(i) * 0x7FEB352D + UInt32(j) * 0x9E3779B9 + 7331
    h = (h ^ (h >> 16)) * 0x846CA68B
    return F((h ^ (h >> 16)) & 65535) / 65535


def ford(z: F) -> F:
    return -72 + sin((z - 70) * 0.31) * 1.65 + (z - 70) * 0.23


def crease(z: F) -> F:
    return -1.6 + z * 0.79


@fieldwise_init
struct Sample(ImplicitlyCopyable):
    var h: F
    var dist: F
    var along: F
    var stone: F
    var wear: F
    var shadow: F
    var color: UInt32


comptime Grid = MutPointer[Sample, MutUntrackedOrigin]


@fieldwise_init
struct Hill(ImplicitlyCopyable):
    var grid: Grid

    def at(self, x: Int, z: Int) -> Sample:
        # SAFETY: SDL supplies COLS x ROWS cells. Clamp the outer rim.
        return self.grid[
            unsafe_offset=max(0, min(z, ROWS - 1)) * COLS
            + max(0, min(x, COLS - 1))
        ]

    def near(self, x: F, z: F) -> Sample:
        return self.at(Int(x * 2 + 384.5), Int(z * 2 + 128.5))

    def height(self, x: F, z: F) -> F:
        var u = x * 2 + 384
        var w = z * 2 + 128
        var a = Int(floor(u))
        var b = Int(floor(w))
        u -= F(a)
        w -= F(b)
        var p = self.at(a, b).h
        var q = self.at(a + 1, b + 1).h
        if u > w:
            return p * (1 - u) + q * w + self.at(a + 1, b).h * (u - w)
        return p * (1 - w) + q * u + self.at(a, b + 1).h * (w - u)

    def normal(self, x: F, z: F) -> V:
        return V(
            self.height(x - 0.4, z) - self.height(x + 0.4, z),
            0.8,
            self.height(x, z - 0.4) - self.height(x, z + 0.4),
        ).unit()

    def surface(self, x: F, z: F) -> Int:
        var a = self.near(x, z)
        if z > 59 and abs(x - ford(z)) < 1.9:
            return WET
        if a.stone > 0.48:
            return STONE
        if a.wear > 0.46:
            return DIRT
        return GRASS

    def bake(self):
        var path = Array[V, LAST * SUB + 1](uninitialized=True)
        for k in range(LAST * SUB + 1):
            path[k] = spline(k)
        for j in range(ROWS):
            var z = F(j - 128) * 0.5
            for i in range(COLS):
                var x = F(i - 384) * 0.5
                var best: F = 1e6
                var pick = 0
                for k in range(LAST * SUB + 1):
                    var p = path[k]
                    var d = (x - p.x) * (x - p.x) + (z - p.z) * (z - p.z)
                    if d < best:
                        pick = k
                        best = d
                var a = path[max(0, min(LAST * SUB, pick - 1))]
                var b = path[max(0, min(LAST * SUB, pick + 1))]
                var v = (b - a).flat()
                var t = ((V(x, 0, z) - a).dot(v) / v.dot(v)).clamp(0, 1)
                var p = a + (b - a) * t
                var dist = (p - V(x, p.y, z)).length()
                var along = (F(pick) - 1 + 2 * t) / SUB
                var n = noise(i, j) - 0.5
                var hummock = sin(x * 0.72 + z * 0.38) * cos(z * 0.5)
                var rim = (
                    5.4
                    + 0.7 * sin(x * 0.31 + z * 0.23)
                    + hummock * 0.35
                    + n * 0.44
                )
                rim += (1 - ramp(along, 2.8, 6.8)) * (2.5 + 0.8 * sin(x * 0.2))
                var width = 1.56 + hummock * 0.22 + n * 0.25
                if along < 8:
                    width += 0.38
                if along > 18 and along < 33:
                    width -= 0.24
                var wear = 1 - ramp(dist, width - 0.72, width + 0.54)
                var stone = ramp(dist, rim - 0.85, rim + 0.06)
                var flank = ramp(dist, 1.8, rim)
                var h = p.y + flank * (0.22 + hummock * 0.25 + n * 0.12)
                # The far side rises behind the traverse. Other edges drop
                # into scree. A stepped valley separates successive shelves.
                var back = (z < p.z and along < 8.5) or (
                    z < p.z and along > 33 and z > 38
                )
                var cliff = ramp(dist, rim - 0.45, rim + 2.8)
                var relief = 7 + sin(x * 0.45 + z * 0.21) * 1.6 + 1.3 * n
                h += cliff * relief * (F(0.86) if back else F(-1.45))
                if dist > 8 and not back:
                    h -= ramp(dist, 8, 12) * 5
                if x > -12 and x < 13 and z > 0 and z < 15:
                    # A narrow nose of rock projects from the upper shelf.
                    var dx = abs(x - crease(z))
                    var slab = ramp(z, 1, 3) * (1 - ramp(dx, 1.62, 2.72))
                    var toe = (
                        -0.12 - max(F(0), z - 2) * 0.235 - 9 * ramp(z, 6.5, 8.3)
                    )
                    if z < 9:
                        h += (toe - h) * slab
                        stone = max(stone, slab * ramp(z, 2.5, 3.35))
                        wear = max(
                            wear,
                            0.38
                            * (1 - ramp(dx, 0.22, 1.2))
                            * ramp(z, 0, 1.5)
                            * (1 - ramp(z, 3, 4)),
                        )
                    if z >= 8.5:
                        var landing = (1 - ramp(abs(x - 6), 2.42, 4.5)) * ramp(
                            z, 8.5, 9.45
                        )
                        h += (
                            (-4.55 - (z - 11) * 0.025 - h)
                            * landing
                            * (1 - ramp(z, 12, 14))
                        )
                        stone *= 1 - landing
                if z > 60 and x > -88 and x < -55:
                    var water = 1 - ramp(abs(x - ford(z)), 1.15, 1.95)
                    h -= 0.115 * water
                if z > 63 and z < 77 and abs(x + 47) < 5:
                    h += 1.24 * ramp(x, -52, -46) * (1 - ramp(x, -47, -44))
                # SAFETY: loops cover exactly the platform allocation.
                self.grid[unsafe_offset=j * COLS + i] = Sample(
                    h, dist, along, stone, wear, 0, 0
                )


@fieldwise_init
struct Prop(ImplicitlyCopyable):
    var p: V
    var size: F
    var kind: Int


def prop(hill: Hill, i: Int, j: Int) -> Prop:
    var x = F(i) * 2 + noise(i, j) * 1.78
    var z = F(j) * 2 + noise(j + 82, i) * 1.78
    var a = hill.near(x, z)
    var p = V(x, hill.height(x, z), z)
    var seed = noise(i + 455, j)
    if x > 4 and x < 12 and z > 69 and z < 76:
        return Prop(p, 0, 0)
    var grove = a.along > 18.2 and a.along < 33.6
    var slab = x > -6 and x < 11 and z > -2 and z < 15
    if not slab and a.dist > 2.65 and a.dist < 5.12 and a.stone < 0.42:
        if seed < (F(0.58) if grove else F(0.105)) and (
            z < 58 or abs(x - ford(z)) > 1.95
        ):
            return Prop(
                p,
                (3.0 + noise(i, j - 49) * 4.5)
                * (F(1.14) if grove else F(0.84)),
                1,
            )
        if seed > 0.84:
            return Prop(p, 0.32 + noise(i - 7, j) * 1.14, 2)
    if a.dist > 10.8 and seed < 0.18 and hill.normal(x, z).y > 0.36:
        return Prop(p, 2.8 + seed * 8, 3)
    return Prop(p, 0, 0)


def obstacle(hill: Hill, p: V) -> Bool:
    if abs(p.x + 119) < 1.22 and abs(p.z + 35.3) < 0.47:
        return True
    if abs(p.x - 7.1) < 2.25 and abs(p.z - 73.7) < 1.45:
        return True
    var x = Int(floor(p.x * 0.5))
    var z = Int(floor(p.z * 0.5))
    for i in range(x - 1, x + 2):
        for j in range(z - 1, z + 2):
            var obj = prop(hill, i, j)
            var rad = F(0.35) if obj.kind == 1 else obj.size * 0.78 + 0.12
            if (
                (obj.kind == 1 or obj.kind == 2)
                and (obj.p - p).flat().length() < rad
                and p.y < obj.p.y + obj.size
            ):
                return True
    return False

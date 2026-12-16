"""Harbor Bend in metres. X east, Z south, positive yaw looks clockwise."""

from std.math import cos, sin, sqrt

comptime F = Float32
comptime PI = F(3.14159265359)
comptime DIAG = F(0.70710678118)
comptime RADIUS = F(0.46)


@fieldwise_init
struct Point(ImplicitlyCopyable):
    var x: F
    var z: F

    def __add__(self, b: Self) -> Self:
        return Self(self.x + b.x, self.z + b.z)

    def __sub__(self, b: Self) -> Self:
        return Self(self.x - b.x, self.z - b.z)

    def __mul__(self, t: F) -> Self:
        return Self(self.x * t, self.z * t)

    def dot(self, b: Self) -> F:
        return self.x * b.x + self.z * b.z

    def right(self) -> Self:
        return Self(-self.z, self.x)

    def length(self) -> F:
        return sqrt(self.dot(self))

    def unit(self) -> Self:
        return self * (1 / max(F(0.00001), self.length()))


def forward(yaw: F) -> Point:
    return Point(F(sin(Float64(yaw))), -F(cos(Float64(yaw))))


def lane(u: F, side: F) -> Point:
    return Point(5 + (u + side) * DIAG, (u - side) * DIAG)


def ground(p: Point, large: Bool = False) -> F:
    if large:
        var dx = min(
            min(abs(p.x), abs(p.x - 100)), min(abs(p.x - 200), abs(p.x - 300))
        )
        var dz = min(min(abs(p.z), abs(p.z - 90)), abs(p.z - 180))
        var edge = max(
            min(dx, dz), max(max(-p.x, p.x - 300), max(-p.z, p.z - 180))
        )
        return ((edge - 3.5) * 0.46).clamp(-0.115, 0)
    var d = min(min(abs(p.x), abs(p.x - 100)), min(abs(p.z), abs(p.z - 90)))
    d = max(d, max(max(-p.x, p.x - 100), max(-p.z, p.z - 90)))
    return ((d - 3.5) * 0.46).clamp(-0.115, 0)


# Outer edges of the projecting cinema fascia, in world metres.
comptime MARQUEE_X = F(6.54)
comptime MARQUEE_Z = F(6.30)
comptime MARQUEE_WIDTH = F(10.49)
comptime MARQUEE_DEPTH = F(14.05)
comptime MARQUEE_BASE = F(3.26)


def under_marquee(eye: Point, height: F) -> F:
    # Ease down before reaching the lip. A horizontal wall cast alone
    # misses this roof because there is walkable pavement beneath it.
    var dx = max(MARQUEE_X - eye.x, eye.x - (MARQUEE_X + MARQUEE_WIDTH))
    var dz = max(MARQUEE_Z - eye.z, eye.z - (MARQUEE_Z + MARQUEE_DEPTH))
    var gap = max(dx, dz)
    var ceiling = MARQUEE_BASE - 0.26
    if gap >= 2.8 or height <= ceiling:
        return height
    var t = max(F(0), (gap - 0.4) / 2.4)
    return ceiling + (height - ceiling) * (t * t * (3 - 2 * t))


@fieldwise_init
struct Wall(ImplicitlyCopyable):
    var a: Point
    var b: Point
    var normal: Point
    var trim: F

    def nearest(self, p: Point) -> Point:
        var edge = self.b - self.a
        return self.a + edge * (
            ((p - self.a).dot(edge) / edge.dot(edge)).clamp(0, 1)
        )

    def clearance(self, p: Point) -> F:
        return (p - self.a).dot(self.normal)


@fieldwise_init
struct Solid(ImplicitlyCopyable):
    var start: Int
    var stop: Int
    var height: F
    var color: UInt32


struct District:
    var phase: Int
    var walls: List[Wall]
    var solids: List[Solid]

    def add(
        mut self, points: List[Point], height: F, color: UInt32, trim: F = 0
    ):
        var start = len(self.walls)
        for i in range(len(points)):
            var a = points[i]
            var b = points[(i + 1) % len(points)]
            self.walls.append(Wall(a, b, (a - b).right().unit(), trim))
        self.solids.append(Solid(start, len(self.walls), height, color))

    def box(mut self, x: F, z: F, w: F, d: F, h: F, color: UInt32, trim: F = 0):
        self.add(
            [
                Point(x, z),
                Point(x + w, z),
                Point(x + w, z + d),
                Point(x, z + d),
            ],
            h,
            color,
            trim,
        )

    def __init__(out self, phase: Int = 1):
        self.phase = phase
        self.walls = []
        self.solids = []
        # Two chamfered blocks flank a diagonal arcade. Clockwise footprints
        # supply both the visible elevations and collision half-planes.
        self.add(
            [Point(30.56, 7), Point(74.37, 7), lane(54, 2.25), lane(23, 2.25)],
            6.8,
            0xFFD098,
        )
        self.add(
            [
                lane(23, -2.25),
                lane(54, -2.25),
                Point(7, 74.37),
                Point(7, 25.56),
            ],
            5.4,
            0xFFE3B5,
        )
        self.box(7, 7, 8, 13, 7.4, 0xF78668)
        self.box(87, 69, 6, 11.2, 4.8, 0x80CFC0)
        # A small recessed court interrupts the long sightline.
        self.add(
            [
                Point(74.37, 7),
                Point(93, 7),
                Point(93, 12.41),
                lane(71, 8),
                lane(54, 8),
            ],
            4.6,
            0x82CEBF,
        )
        self.add(
            [
                lane(54, -8),
                lane(71, -8),
                Point(22.41, 83),
                Point(7, 83),
                Point(7, 74.37),
            ],
            7.8,
            0xF79071,
        )
        self.add(
            [
                Point(93, 12.41),
                Point(93, 61.91),
                lane(106, 2.25),
                lane(71, 2.25),
            ],
            8.4,
            0xFFD098,
        )
        self.add(
            [
                lane(71, -2.25),
                lane(106, -2.25),
                Point(72.91, 83),
                Point(22.41, 83),
            ],
            5.4,
            0xFFE3B5,
        )
        if phase >= 3:
            # Courtyard apartments and two courts on the north side.
            for col in range(2):
                for row in range(2):
                    self.box(
                        108 + F(col) * 49,
                        8 + F(row) * 45,
                        35,
                        29,
                        8 + F(col * 3 + row * 2),
                        UInt32(0xFFAD87) if row == 0 else UInt32(0x96D0C2),
                    )
            for x in [210, 289]:
                self.box(F(x), 12, 1, 66, 0.78, 0x52836C)
            for z in [12, 77]:
                self.box(211, F(z), 78, 1, 0.78, 0x52836C)
            # Workshops, service court, reservoir plinth, ferry terraces.
            self.box(9, 99, 62, 20, 5.2, 0xDEA060)
            self.box(9, 119, 19, 52, 6.9, 0xB66954)
            self.box(47, 140, 42, 31, 5.3, 0xC66751)
            self.box(109, 99, 81, 19, 5.1, 0x91ACCA)
            self.box(141, 128, 16, 16, 6.8, 0x5B839B)
            self.box(120, 154, 72, 16, 5.1, 0xFFAC79)
            self.box(208, 99, 52, 30, 7.8, 0xFFB785)
            self.box(271, 99, 21, 32, 10.2, 0x96CAC5)
            self.box(218, 144, 28, 26, 8.1, 0xFF9679)
            self.box(261, 144, 31, 26, 6.8, 0xFFE098)
            # The counter, ticket window and sign project up to 46 cm from
            # the structural wall. Keep the eye and the actor outside both.
            self.box(
                286, 191, 10, 5, 4.0, 0x6EBEBD, F(0.46) if phase >= 4 else F(0)
            )
            for pole in [Point(285, 189), Point(298, 189), Point(292, 198)]:
                self.box(
                    pole.x,
                    pole.z,
                    0.16,
                    0.16,
                    F(6.1) if pole.x == 298 else F(4.3),
                    0x49465D,
                )
            if phase >= 4:
                for i in range(10):
                    self.box(12 + 24 * F(i), 195.7, 7, 1.28, 0.65, 0x428251)
                for center in [Point(205, 180), Point(95, 90)]:
                    for sign in [F(-1), F(1)]:
                        var signal = center + Point(sign * 1.40, -sign * 4.18)
                        self.box(
                            signal.x - 0.085,
                            signal.z - 0.085,
                            0.17,
                            0.17,
                            4.94,
                            0x373544,
                        )
            # Paired short bollards leave a pedestrian gap at each mouth.
            for u in [22, 107]:
                for side in [-1, 1]:
                    var p = lane(F(u), F(side) * 1.03)
                    self.box(p.x - 0.16, p.z - 0.16, 0.32, 0.32, 0.85, 0xF89135)
            self.box(-8, -8, 318, 1, 0.87, 0xE7B589)
            self.box(-8, 199, 318, 1, 0.87, 0xE7B589)
            self.box(-8, -7, 1, 206, 0.87, 0xE7B589)
            self.box(309, -7, 1, 206, 0.87, 0xE7B589)
            return
        # Seawall crest defines the playable perimeter.
        self.box(-8, -8, 116, 1, 0.87, 0xE7B589)
        self.box(-8, 97, 116, 1, 0.87, 0xE7B589)
        self.box(-8, -7, 1, 104, 0.87, 0xE7B589)
        self.box(107, -7, 1, 104, 0.87, 0xE7B589)

    def slide(self, var p: Point, radius: F = RADIUS) -> Point:
        # One step is at most 4 cm. The closest point on a finite edge
        # gives a round corner and leaves the tangential component intact.
        for _ in range(2):
            for w in self.walls:
                var gap = w.clearance(p)
                var clearance = radius + w.trim
                if gap < 0 or gap >= clearance:
                    continue
                var delta = p - w.nearest(p)
                var d2 = delta.dot(delta)
                if d2 < clearance * clearance:
                    p = p + delta * (clearance / sqrt(max(d2, F(1e-10))) - 1)
        return p

    def reach(self, origin: Point, ray: Point, limit: F, padding: F) -> F:
        var result = limit
        for b in self.solids:
            var enter = F(0)
            var leave = result
            for i in range(b.start, b.stop):
                var wall = self.walls[i]
                var gap = wall.clearance(origin) - padding - wall.trim
                var slope = -wall.normal.dot(ray)
                if slope > 0.00001:
                    enter = max(enter, gap / slope)
                elif slope < -0.00001:
                    leave = min(leave, gap / slope)
                elif gap > 0:
                    leave = -1
                if enter > leave:
                    break
            if enter <= leave:
                result = enter
        return result

"""Articulated, inked mesh. Positions are in metres around the deck center."""

from std.math import cos, sin, sqrt
from canvas import Canvas, V, WIDTH, HEIGHT, mix
from run import Run, SAFE, surface, LIP, GAP_END
from wash import WHITE

comptime BLACK = UInt32(0x0C0914)
comptime DENIM = UInt32(0x37304F)
comptime LIME = UInt32(0xE6FA28)
comptime VERMILION = UInt32(0xFF391B)
comptime CREAM = UInt32(0xFFF1C9)
comptime AQUA = UInt32(0x58FFDB)
comptime TURN = Float32(6.2831853)


def add(a: V, b: V) -> V:
    return V(a.x + b.x, a.y + b.y, a.z + b.z)


def scale(a: V, f: Float32) -> V:
    return V(a.x * f, a.y * f, a.z * f)


def along(a: V, b: V, t: Float32) -> V:
    return add(scale(a, 1 - t), scale(b, t))


def cross(a: V, b: V) -> V:
    return V(
        a.y * b.z - a.z * b.y, a.z * b.x - a.x * b.z, a.x * b.y - a.y * b.x
    )


def normalized(a: V) -> V:
    return scale(a, 1 / sqrt(a.x * a.x + a.y * a.y + a.z * a.z + 0.000001))


def cel(n: V, color: UInt32) -> UInt32:
    var light = 0.74 * n.x + 0.54 * n.y - 0.29 * n.z
    if light > 0.75:
        return mix(color, 0xFFE9AD, 0.20)
    if light > 0.03:
        return color
    if light > -0.4:
        return mix(color, 0x27102C, 0.44)
    return mix(color, 0x10091C, 0.77)


@fieldwise_init
struct Mesh(ImplicitlyCopyable):
    var center: V
    var co: Float32
    var si: Float32
    var tilt: Float32
    var shadow: Bool
    var floor: Float32
    var cast_z: Float32

    def rotate(self, p: V) -> V:
        return V(
            p.x * self.co + p.z * self.si,
            p.y + p.z * self.tilt,
            p.z * self.co - p.x * self.si,
        )

    def vertex(self, c: Canvas, p: V) -> V:
        # The chase camera keeps all mesh vertices beyond the near plane.
        # A separate depth range identifies it for the contour pass.
        var world = add(self.center, self.rotate(p))
        if self.shadow:
            var drop = max(Float32(0), world.y - self.floor)
            var altitude = max(Float32(0), self.center.y - self.floor)
            var dz = (
                world.z - self.center.z + drop * 0.25 + altitude * self.cast_z
            )
            var y = self.floor + 0.089 - dz * 0.085
            if (
                self.center.x > 0
                and self.center.z < LIP
                and self.center.z >= LIP - 20
            ):
                y += dz * 0.065
            return c.view(
                V(
                    world.x - drop * 0.84 + altitude * 0.56,
                    y,
                    self.center.z + dz,
                )
            ).project()
        var q = c.view(world).project()
        q.z += 4
        return q

    def patch(self, c: Canvas, a: V, b: V, d: V, e: V, color: UInt32):
        var u = self.vertex(c, a)
        var v = self.vertex(c, d)
        var shade = UInt32(0x21182F) if self.shadow else color
        c.raster(u, self.vertex(c, b), v, shade)
        c.raster(u, v, self.vertex(c, e), shade)

    def sleeve(
        self, c: Canvas, a: V, b: V, lo: Float32, hi: Float32, color: UInt32
    ):
        var axis = normalized(add(b, scale(a, -1)))
        var side = V(1, 0, 0) if abs(axis.x) < 0.8 else V(0, 0, 1)
        var v = normalized(cross(axis, side))
        var u = cross(v, axis)
        self.band(
            c,
            a,
            b,
            scale(u, lo),
            scale(v, lo),
            scale(u, hi),
            scale(v, hi),
            color,
        )

    def ring(
        self,
        c: Canvas,
        a: V,
        b: V,
        w: Float32,
        d: Float32,
        x: Float32,
        z: Float32,
        color: UInt32,
    ):
        self.band(
            c, a, b, V(w, 0, 0), V(0, 0, d), V(x, 0, 0), V(0, 0, z), color
        )

    def band(
        self, c: Canvas, a: V, b: V, u: V, v: V, s: V, t: V, color: UInt32
    ):
        var near = self.vertex(c, add(a, u))
        var far = self.vertex(c, add(b, s))
        for i in range(1, 11):
            var rad = TURN * Float32(i) * 0.1
            var ca = cos(rad)
            var sa = sin(rad)
            var lower = add(scale(u, ca), scale(v, sa))
            var upper = add(scale(s, ca), scale(t, sa))
            var p = self.vertex(c, add(a, lower))
            var q = self.vertex(c, add(b, upper))
            var normal = normalized(add(lower, upper))
            var tone = UInt32(0x21182F) if self.shadow else cel(
                self.rotate(normal), color
            )
            c.raster(near, far, q, tone)
            c.raster(near, q, p, tone)
            near = p
            far = q

    def joint(
        self, c: Canvas, a: V, w: Float32, h: Float32, d: Float32, color: UInt32
    ):
        var lo = add(a, V(0, -h * 0.58, 0))
        var hi = add(a, V(0, h * 0.58, 0))
        self.ring(c, add(a, V(0, -h, 0)), lo, 0, 0, w * 0.87, d * 0.87, color)
        self.ring(c, lo, hi, w, d, w, d, color)
        self.ring(c, hi, add(a, V(0, h, 0)), w, d, 0, 0, color)

    def board(self, c: Canvas):
        for s in range(-1, 2, 2):
            var side = Float32(s)
            var z = 0.36 * side
            self.sleeve(
                c,
                V(-0.145, 0.042, z),
                V(0.145, 0.042, z),
                0.019,
                0.019,
                0xA8ACBE,
            )
            for k in range(-1, 2, 2):
                var x = Float32(k) * 0.118
                var rim = V(x + 0.031 * Float32(k), 0.045, z)
                self.sleeve(
                    c,
                    V(x - 0.026 * Float32(k), 0.045, z),
                    rim,
                    0.047,
                    0.047,
                    CREAM,
                )
                self.sleeve(
                    c,
                    rim,
                    add(rim, V(0.008 * Float32(k), 0, 0)),
                    0.044,
                    0.014,
                    VERMILION,
                )
            for j in range(3):
                var y = 0.076 + Float32(j) * 0.012
                var col = VERMILION if j == 0 else CREAM if j == 1 else BLACK
                self.patch(
                    c,
                    V(side * 0.151, y, -0.43),
                    V(side * 0.151, y + 0.014, -0.43),
                    V(side * 0.151, y + 0.014, 0.43),
                    V(side * 0.151, y, 0.43),
                    col,
                )
            self.patch(
                c,
                V(-0.15, 0.11, 0.42 * side),
                V(0.15, 0.11, 0.42 * side),
                V(0.11, 0.168, 0.56 * side),
                V(-0.11, 0.168, 0.56 * side),
                0x302A40,
            )
            self.patch(
                c,
                V(-0.11, 0.168, 0.56 * side),
                V(0.11, 0.168, 0.56 * side),
                V(0.11, 0.132, 0.56 * side),
                V(-0.11, 0.132, 0.56 * side),
                AQUA,
            )
        self.patch(
            c,
            V(-0.15, 0.11, -0.43),
            V(0.15, 0.11, -0.43),
            V(0.15, 0.11, 0.43),
            V(-0.15, 0.11, 0.43),
            0x20192B,
        )
        self.patch(
            c,
            V(-0.15, 0.076, -0.43),
            V(0.15, 0.076, -0.43),
            V(0.15, 0.076, 0.43),
            V(-0.15, 0.076, 0.43),
            VERMILION,
        )

    def leg(self, c: Canvas, hip: V, knee: V, side: Float32):
        var foot = V(-0.014, 0.21, side * 0.315)
        var shoe = add(foot, V(0.034, -0.065, 0))
        var toe = add(shoe, V(0.015, 0.026, 0))
        self.ring(
            c, add(shoe, V(0, -0.03, 0)), shoe, 0.186, 0.09, 0.19, 0.095, CREAM
        )
        self.ring(c, shoe, toe, 0.19, 0.095, 0.185, 0.093, 0xC43227)
        self.ring(
            c, toe, add(foot, V(0, 0.083, 0)), 0.18, 0.092, 0.105, 0.086, WHITE
        )
        self.sleeve(
            c,
            add(foot, V(-0.024, 0, 0)),
            add(foot, V(0.01, 0.119, 0)),
            0.091,
            0.103,
            BLACK,
        )
        for i in range(3):
            var x = 0.05 + Float32(i) * 0.035
            self.sleeve(
                c,
                add(foot, V(x, 0.084 - x * 0.6, -0.058)),
                add(foot, V(x, 0.084 - x * 0.6, 0.06)),
                0.009,
                0.009,
                BLACK,
            )
        var cuff = along(foot, knee, 0.22)
        self.sleeve(c, foot, cuff, 0.095, 0.129, DENIM)
        self.sleeve(c, cuff, along(foot, knee, 0.32), 0.14, 0.137, 0x6B6484)
        self.sleeve(c, along(foot, knee, 0.32), knee, 0.142, 0.164, 0x211D33)
        self.joint(c, knee, 0.169, 0.16, 0.155, DENIM)
        self.sleeve(c, knee, hip, 0.154, 0.194, DENIM)
        var cargo = add(along(knee, hip, 0.49), V(0, 0.025, side * 0.127))
        self.joint(c, cargo, 0.143, 0.114, 0.067, 0x4C4660)
        self.sleeve(
            c,
            add(cargo, V(-0.103, 0.026, side * 0.06)),
            add(cargo, V(0.101, 0.026, side * 0.06)),
            0.017,
            0.017,
            BLACK,
        )
        self.sleeve(
            c,
            add(cargo, V(-0.085, 0.048, side * 0.066)),
            add(cargo, V(-0.026, 0.048, side * 0.066)),
            0.012,
            0.012,
            LIME,
        )

    def arm(self, c: Canvas, shoulder: V, elbow: V, wrist: V):
        self.joint(c, shoulder, 0.114, 0.115, 0.113, BLACK)
        self.sleeve(
            c, shoulder, along(shoulder, elbow, 0.7), 0.122, 0.103, LIME
        )
        self.sleeve(c, along(shoulder, elbow, 0.69), elbow, 0.109, 0.1, BLACK)
        self.sleeve(
            c,
            along(shoulder, elbow, 0.76),
            along(shoulder, elbow, 0.83),
            0.111,
            0.109,
            CREAM,
        )
        self.joint(c, elbow, 0.1, 0.102, 0.10, BLACK)
        self.sleeve(c, elbow, wrist, 0.092, 0.058, 0xA84C38)
        self.sleeve(c, along(elbow, wrist, 0.69), wrist, 0.082, 0.073, BLACK)
        self.sleeve(
            c,
            along(elbow, wrist, 0.76),
            along(elbow, wrist, 0.83),
            0.084,
            0.084,
            AQUA,
        )
        var dir = normalized(add(wrist, scale(elbow, -1)))
        var palm = add(wrist, scale(dir, 0.078))
        self.joint(c, palm, 0.063, 0.083, 0.056, CREAM)
        for i in range(4):
            var base = add(palm, V(0.023 * Float32(i) - 0.035, 0, -0.025))
            self.sleeve(
                c,
                base,
                add(
                    add(base, scale(dir, 0.102)),
                    V(0.011 * Float32(i), -0.024, 0),
                ),
                0.017,
                0.009,
                WHITE,
            )

    def helmet(self, c: Canvas, h: V):
        self.joint(
            c, add(h, V(0.03, -0.055, 0.024)), 0.132, 0.153, 0.143, 0x9B493C
        )
        self.joint(c, add(h, V(0, -0.032, -0.035)), 0.155, 0.145, 0.151, BLACK)
        var brim = add(h, V(0.0, 0.011, 0))
        var top = add(h, V(-0.012, 0.117, 0))
        self.ring(
            c, add(h, V(0, -0.026, 0)), brim, 0.17, 0.177, 0.179, 0.184, BLACK
        )
        self.ring(c, brim, top, 0.179, 0.184, 0.144, 0.151, VERMILION)
        self.ring(
            c,
            top,
            add(h, V(-0.027, 0.165, 0)),
            0.144,
            0.151,
            0.074,
            0.085,
            0xFF6430,
        )
        self.ring(
            c,
            add(h, V(-0.027, 0.165, 0)),
            add(h, V(-0.027, 0.17, 0)),
            0.074,
            0.085,
            0,
            0,
            0xF98043,
        )
        for i in range(3):
            var a = add(h, V(-0.08 + 0.047 * Float32(i), 0.041, -0.17))
            self.sleeve(
                c, a, add(a, V(0.019, 0.041, 0.015)), 0.013, 0.012, BLACK
            )
        self.joint(
            c, add(h, V(0.142, -0.035, -0.044)), 0.042, 0.076, 0.056, BLACK
        )
        self.joint(
            c, add(h, V(0.158, -0.032, -0.058)), 0.028, 0.048, 0.04, AQUA
        )
        self.patch(
            c,
            add(h, V(0.145, 0.018, 0.11)),
            add(h, V(-0.061, 0.018, 0.151)),
            add(h, V(0.015, -0.002, 0.246)),
            add(h, V(0.19, -0.004, 0.19)),
            BLACK,
        )

    def jacket(self, c: Canvas, hip: V, chest: V):
        self.joint(c, hip, 0.203, 0.141, 0.22, BLACK)
        var hem = add(hip, V(0, 0.039, 0))
        var middle = along(hem, chest, 0.55)
        self.ring(c, hip, hem, 0.239, 0.226, 0.25, 0.236, VERMILION)
        self.ring(c, hem, middle, 0.265, 0.24, 0.205, 0.175, LIME)
        self.ring(c, middle, chest, 0.205, 0.175, 0.262, 0.19, BLACK)
        self.ring(
            c, chest, add(chest, V(0, 0.08, 0)), 0.262, 0.19, 0.115, 0.104, LIME
        )
        var a = add(middle, V(-0.038, 0, -0.158))
        var b = add(chest, V(-0.04, -0.011, -0.126))
        var bottom = add(hem, V(-0.025, 0.02, -0.19))
        self.ring(c, bottom, a, 0.136, 0.089, 0.18, 0.104, 0x201934)
        self.ring(c, a, b, 0.18, 0.104, 0.167, 0.112, 0x294652)
        self.ring(
            c, b, add(b, V(0, 0.046, 0)), 0.167, 0.112, 0.088, 0.071, 0x46777A
        )
        # A bright patch follows the bag as the spine bends.
        var u = add(a, V(-0.015, 0, -0.113))
        self.patch(
            c,
            add(u, V(-0.018, 0.13, 0)),
            add(u, V(0.109, 0.13, 0)),
            add(u, V(0.017, -0.005, -0.01)),
            add(u, V(-0.105, -0.005, -0.01)),
            CREAM,
        )
        self.patch(
            c,
            add(u, V(-0.01, 0.018, 0)),
            add(u, V(0.078, 0.018, 0)),
            add(u, V(-0.061, -0.122, -0.02)),
            add(u, V(-0.036, -0.029, -0.01)),
            LIME,
        )


def contour(c: Canvas):
    # SAFETY: the 2-pixel border covers all neighbor reads. Depth 4+
    # belongs to the rider. Only color is written during this pass.
    for y in range(2, HEIGHT - 2):
        for block in range(0, WIDTH, 16):
            var base = y * WIDTH + block
            if c.depth.unsafe_load[width=16](base).reduce_max() < 4:
                continue
            for x in range(max(2, block), min(block + 16, WIDTH - 2)):
                var i = y * WIDTH + x
                var q = c.depth[unsafe_offset=i]
                if q < 4:
                    continue
                var m = min(
                    min(
                        c.depth[unsafe_offset=i - 1],
                        c.depth[unsafe_offset=i + 1],
                    ),
                    min(
                        c.depth[unsafe_offset=i - WIDTH],
                        c.depth[unsafe_offset=i + WIDTH],
                    ),
                )
                if m < 4 or q - m > 0.038:
                    c.buffer[unsafe_offset=i] = 0x090611
                elif (
                    c.depth[unsafe_offset=i + 2 * WIDTH] < 4
                    or c.depth[unsafe_offset=i - 2] < 4
                ):
                    c.buffer[unsafe_offset=i] = 0x11091D


def flight_pose(r: Run) -> Float32:
    if not r.air:
        return 0
    if not r.gap_flight():
        # Use one continuous height curve on both sides of the apex.
        # Low ollies turn the deck less than the ramp grab.
        var clearance = (r.height - surface(r.z, r.x)).clamp(0, 1)
        return clearance * (1.13 - 0.4 * clearance)
    var lift = min(Float32(r.air) / 40, (r.height * 0.53).clamp(0, 1))
    return lift * lift * (3 - 2 * lift)


def compression(r: Run) -> Float32:
    var duck = (Float32(r.charge) / 28).clamp(0, 1)
    if r.gap_flight():
        # Preserve the long ramp grab and its scored landing.
        duck = max(Float32(0), 1 - Float32(r.air) / 16)
        if r.lift < 0:
            duck = max(Float32(0), 0.5 - r.height)
    elif r.air:
        # Unfold from the actual release pose, even on a short tap.
        var extension = (Float32(r.air - 1) / 16).clamp(0, 1)
        duck = min(Float32(1), Float32(r.pop_hold) / 28) * (1 - extension)
        if r.lift < 0:
            var remaining = (r.height - surface(r.z, r.x)) / -r.lift
            duck = max(duck, (1 - remaining * 10).clamp(0, 1) * 0.35)
    if r.recovering():
        # Carry knee movement across an immediate second release.
        # Anticipate the floor, absorb the load, then ease upright.
        var age = Float32(r.ticks - r.touchdown)
        var peak = (r.contact_speed * 0.21).clamp(0.52, 1)
        var settle = ((age - 6) / 30).clamp(0, 1)
        var bend = 0.35 + (peak - 0.35) * min(Float32(1), age / 6)
        duck = max(duck, bend * (1 - settle * settle * (3 - 2 * settle)))
    elif r.landing and r.grade != SAFE:
        duck = max(duck, 1 - Float32(r.ticks - r.landing) / 38)
    if r.braking:
        duck = max(duck, Float32(0.44))
    return duck


def skate(c: Canvas, r: Run, shadow: Bool):
    var fly = flight_pose(r)
    var grind = Float32(1) if r.rail == 1 else Float32(0)
    var lean = (r.lateral / 6.8).clamp(-1, 1)
    if r.rail == 1:
        lean = r.balance
    var angle = (
        0.36 + lean * 0.38 + fly * (0.89 - r.lift * 0.066) + grind * 0.90
    )
    var pitch = fly * (0.25 + r.lift * 0.031) + (
        0.065 if r.x > 0 and r.z >= 340 and r.z < 360 else Float32(-0.085)
    ) * (1 - fly)
    var ground = surface(r.z, r.x)
    if r.z >= LIP and r.z < GAP_END and r.x > 0:
        ground = -0.24
    # Keep the ordinary ollie shadow under the wheels instead of projecting
    # it ahead into the board. Tall ramp jumps still cast toward the catch.
    var cast_z = Float32(-0.50) if r.air and not r.gap_flight() else Float32(
        0.46
    )
    var mesh = Mesh(
        V(r.x, r.height, r.z),
        cos(angle),
        sin(angle),
        pitch,
        shadow,
        ground,
        cast_z,
    )
    var duck = compression(r)
    var wave = sin(Float32(r.ticks) * 0.061)
    var hip = V(
        -0.131 + lean * 0.115 - duck * 0.105,
        0.86 - duck * 0.199 + wave * 0.016 - fly * 0.103,
        -0.103,
    )
    var chest = add(
        hip,
        V(
            0.176 + lean * 0.172 + duck * 0.175,
            0.40 - duck * 0.159 - fly * 0.072,
            0.151 + duck * 0.128,
        ),
    )
    var head = add(chest, V(0.101 + duck * 0.046, 0.199 - duck * 0.052, 0.086))
    mesh.board(c)
    for s in range(-1, 2, 2):
        var side = Float32(s)
        var knee = V(
            0.205 + 0.07 * side + duck * 0.058 + lean * 0.089,
            0.58 - duck * 0.018 + fly * 0.107,
            side * (0.386 + duck * 0.04) - 0.079,
        )
        mesh.leg(c, add(hip, V(0, 0, side * 0.102)), knee, side)
    mesh.jacket(c, hip, chest)
    mesh.helmet(c, head)
    var reach = max(fly, grind)
    var elbow = add(
        chest, V(-0.412 - reach * 0.22, -0.101 + reach * 0.29, -0.117)
    )
    var wrist = add(
        elbow,
        V(-0.19 - reach * 0.233, -0.151 + reach * 0.414 + wave * 0.037, -0.187),
    )
    mesh.arm(c, add(chest, V(-0.181, -0.014, -0.059)), elbow, wrist)
    var hand = V(
        0.532 + duck * 0.068 + lean * 0.239,
        0.531 - duck * 0.226 + wave * 0.031,
        0.004,
    )
    hand = along(hand, V(0.251, 0.18, 0.11), fly)
    hand = along(hand, add(chest, V(0.913, 0.08, 0.08)), grind)
    var fore = along(
        add(chest, V(0.357, -0.286, 0.052)),
        add(hand, V(0.109, 0.365, 0.018)),
        fly,
    )
    fore = along(fore, add(chest, V(0.56, -0.064, 0)), grind)
    mesh.arm(c, add(chest, V(0.19, -0.019, 0.017)), fore, hand)
    # Two free ends of a wind-whipped scarf.
    for k in range(2):
        var a = add(chest, V(-0.069, 0.106, -0.105))
        for i in range(6):
            var b = add(
                a,
                V(
                    -0.063,
                    0.012
                    + 0.037 * sin(0.115 * Float32(r.ticks) - Float32(i + k)),
                    -0.094 + Float32(k) * 0.024,
                ),
            )
            mesh.patch(
                c,
                a,
                add(a, V(0, 0.059, 0)),
                add(b, V(0, 0.052, 0)),
                b,
                VERMILION if k == 0 else LIME,
            )
            a = b


def rider(c: Canvas, r: Run):
    skate(c, r, True)
    skate(c, r, False)
    contour(c)

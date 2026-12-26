"""A small signed-distance sculpting kit. Numpy only, runs in Blender's Python.

Charlie is modelled as an ecorche: bones and muscle groups are swept, flattened
masses that are blended together, then the skin is extracted in one piece. The
right half is sculpted and mirrored. Coordinates are (x, f, h): sideways,
forward from the middle of the body, and height above the ground.
"""
import numpy as np

FAR = 9.


def curve(keys, steps=5):
    """Catmull-Rom through rows of any width (positions, radii, normals...)."""
    keys = np.asarray(keys, dtype=float)
    out = []
    n = len(keys)
    for i in range(n - 1):
        a, b, c, d = (keys[j] for j in (max(0, i - 1), i, i + 1, min(n - 1, i + 2)))
        for k in range(steps):
            t = k / steps
            out.append(b + .5 * t * ((c - a) + t * ((2 * a - 5 * b + 4 * c - d) + t * (3 * b - a - 3 * c + d))))
    out.append(keys[-1])
    return np.array(out)


def rot(pitch=0., yaw=0., roll=0.):
    """Pitch tips the nose up, yaw turns it toward +x, roll leans toward +x."""
    cp, sp, cy, sy, cr, sr = np.cos(pitch), np.sin(pitch), np.cos(yaw), np.sin(yaw), np.cos(roll), np.sin(roll)
    P = np.array([[1, 0, 0], [0, cp, -sp], [0, sp, cp]])
    Y = np.array([[cy, sy, 0], [-sy, cy, 0], [0, 0, 1]])
    L = np.array([[cr, 0, sr], [0, 1, 0], [-sr, 0, cr]])
    return Y @ P @ L


class Frame:
    """Sculpt in local coordinates, e.g. the head about its own center."""
    def __init__(self, origin=(0, 0, 0), basis=None, scale=1.):
        self.o = np.asarray(origin, float)
        self.b = np.eye(3) if basis is None else np.asarray(basis, float)
        self.s = scale

    def p(self, v):
        return self.o + self.b @ (np.asarray(v, float) * self.s)

    def d(self, v):
        v = self.b @ np.asarray(v, float)
        return v / np.linalg.norm(v)


WORLD = Frame()


class Clay:
    """A block of distance samples. Each stroke only touches its own bounds."""
    def __init__(self, lo, hi, voxel):
        self.lo = np.asarray(lo, float)
        self.voxel = voxel
        self.n = np.ceil((np.asarray(hi) - self.lo) / voxel).astype(int) + 1
        self.axes = [(self.lo[i] + voxel * np.arange(self.n[i])).astype('f') for i in range(3)]
        # Rounding |x| at the midline keeps the spine and sternum free of a crease.
        self.axes[0] = np.sqrt(self.axes[0] ** 2 + (.9 * voxel) ** 2).astype('f')
        self.a = np.full(self.n, FAR, dtype='f')

    def like(self):
        c = object.__new__(Clay)
        c.__dict__.update(self.__dict__)
        c.a = np.full(self.n, FAR, dtype='f')
        return c

    def window(self, lo, hi):
        i = np.clip(np.floor((np.asarray(lo) - self.lo) / self.voxel).astype(int), 0, self.n)
        j = np.clip(np.ceil((np.asarray(hi) - self.lo) / self.voxel).astype(int) + 1, 0, self.n)
        if np.any(j <= i):
            return None, None
        s = tuple(slice(a, b) for a, b in zip(i, j))
        x, f, h = (self.axes[k][s[k]] for k in range(3))
        return s, (x[:, None, None], f[None, :, None], h[None, None, :])

    # --- blending -----------------------------------------------------
    def _blend(self, s, d, k, mode):
        a = self.a[s]
        if mode == 'add':
            if k > 0:
                h = np.maximum(k - np.abs(a - d), 0.) / k
                self.a[s] = np.minimum(a, d) - h * h * h * k * (1. / 6.)
            else:
                self.a[s] = np.minimum(a, d)
        elif mode == 'cut':
            d = -d
            h = np.maximum(k - np.abs(a - d), 0.) / max(k, 1e-6)
            self.a[s] = np.maximum(a, d) + h * h * h * k * (1. / 6.)

    def join(self, other, k):
        h = np.maximum(k - np.abs(self.a - other.a), 0.) / k
        self.a = np.minimum(self.a, other.a) - h * h * h * k * (1. / 6.)

    # --- strokes ------------------------------------------------------
    def muscle(self, keys, k=.04, flat=None, frame=WORLD, mode='add', steps=5):
        """Sweep through rows of (x, f, h, wide) or (x, f, h, wide, thick).

        `flat` is the direction in which `thick` is measured, so a scapula
        or a thigh can be a slab lying against the ribs and not a sausage.
        """
        keys = np.asarray(keys, float)
        if keys.shape[1] == 4:
            keys = np.concatenate([keys, keys[:, 3:]], axis=1)
        path = curve(keys, steps) if len(keys) > 2 else keys
        P = np.array([frame.p(v) for v in path[:, :3]])
        W = np.maximum(path[:, 3:] * frame.s, .0015)
        r = W.max()
        pad = r + k + 3 * self.voxel
        s, g = self.window(P.min(0) - pad, P.max(0) + pad)
        if s is None:
            return
        nrm = None if flat is None else frame.d(flat).astype('f')
        best = None
        for a, b, wa, wb in zip(P, P[1:], W, W[1:]):
            ab = b - a
            L = float(ab @ ab)
            q = [g[i] - np.float32(a[i]) for i in range(3)]
            t = np.clip((q[0] * ab[0] + q[1] * ab[1] + q[2] * ab[2]) / L, 0., 1.).astype('f')
            q = [q[i] - t * np.float32(ab[i]) for i in range(3)]
            w = wa[0] + t * (wb[0] - wa[0])
            m2 = q[0] * q[0] + q[1] * q[1] + q[2] * q[2]
            if nrm is None:
                d = np.sqrt(m2) - w
            else:
                c = wa[1] + t * (wb[1] - wa[1])
                u = q[0] * nrm[0] + q[1] * nrm[1] + q[2] * nrm[2]
                rho = np.sqrt((u / c) ** 2 + np.maximum(m2 - u * u, 0.) / (w * w))
                m = np.sqrt(m2)
                d = np.where(rho > 1e-4, m - m / np.maximum(rho, 1e-4), -np.minimum(w, c))
            best = d if best is None else np.minimum(best, d)
        self._blend(s, best.astype('f'), k, mode)

    def mass(self, center, radii, k=.04, basis=None, frame=WORLD, mode='add', power=2.):
        """A squared-off ellipsoid. Power above 2 gives planes and corners."""
        c = frame.p(center)
        R = frame.b @ (np.eye(3) if basis is None else basis)
        r = np.asarray(radii, float) * frame.s
        ext = np.abs(R) @ r * (1.12 if power > 2 else 1.) + k + 3 * self.voxel
        s, g = self.window(c - ext, c + ext)
        if s is None:
            return
        q = [g[i] - np.float32(c[i]) for i in range(3)]
        u = [(q[0] * R[0, i] + q[1] * R[1, i] + q[2] * R[2, i]) / r[i] for i in range(3)]
        rho = sum(np.abs(v) ** power for v in u) ** (1. / power)
        m = np.sqrt(q[0] ** 2 + q[1] ** 2 + q[2] ** 2)
        d = np.where(rho > 1e-4, m - m / np.maximum(rho, 1e-4), -r.min())
        self._blend(s, d.astype('f'), k, mode)

    def barrel(self, stations, k=.04, upper=2., lower=2., steps=8):
        """The trunk. Rows of (f, half width, top, bottom, height of the widest rib).

        Top and bottom are the drawn side silhouette, so the back line, the
        deep brisket and the tucked flank are edited directly.
        """
        rows = curve(stations, steps)
        order = np.argsort(rows[:, 0])
        rows = rows[order]
        w = rows[:, 1].max()
        s, g = self.window((-.1, rows[0, 0] - .1, rows[:, 3].min() - k - .05), (w + k + .05, rows[-1, 0] + .1, rows[:, 2].max() + k + .05))
        f = np.clip(g[1][0, :, 0], rows[0, 0], rows[-1, 0])
        W, T, B, C = (np.interp(f, rows[:, 0], rows[:, i])[None, :, None].astype('f') for i in (1, 2, 3, 4))
        over = np.abs(g[1] - np.clip(g[1], rows[0, 0], rows[-1, 0]))
        x, h = g[0] / W, g[2] - C
        up = h > 0
        v = np.where(up, h / np.maximum(T - C, .01), -h / np.maximum(C - B, .01))
        n = np.where(up, upper, lower)
        rho = (np.abs(x) ** n + v ** n) ** (1. / n)
        m = np.sqrt(g[0] ** 2 + h ** 2)
        d = np.where(rho > 1e-4, m - m / np.maximum(rho, 1e-4), -np.minimum(W, .2))
        d = np.where(over > 0, np.sqrt(np.maximum(d, 0) ** 2 + over ** 2), d)
        self._blend(s, np.broadcast_to(d, self.a[s].shape).astype('f'), k, 'add')

    def floor(self, height, k=.02):
        """Press the soles flat."""
        d = np.float32(height) - self.axes[2][None, None, :]
        h = np.maximum(k - np.abs(self.a - d), 0.) / k
        self.a = np.maximum(self.a, d) + h * h * h * k * (1. / 6.)

    def soften(self, rounds=1):
        """Light Laplacian in the volume, used between modelling stages."""
        for _ in range(rounds):
            a = np.pad(self.a, 1, mode='edge')
            self.a = (.4 * self.a + .1 * (a[2:, 1:-1, 1:-1] + a[:-2, 1:-1, 1:-1] + a[1:-1, 2:, 1:-1]
                      + a[1:-1, :-2, 1:-1] + a[1:-1, 1:-1, 2:] + a[1:-1, 1:-1, :-2])).astype('f')

    # --- reading the surface --------------------------------------------
    def sample(self, pts, field=None):
        """Trilinear lookup for normals, curvature and paint."""
        a = self.a if field is None else field
        p = np.asarray(pts, float).copy()
        p[:, 0] = np.abs(p[:, 0])
        q = np.clip((p - self.lo) / self.voxel, 0, self.n - 1.001)
        i = q.astype(int)
        t = (q - i).astype('f')
        out = 0.
        for c in range(8):
            o = np.array([c >> 2 & 1, c >> 1 & 1, c & 1])
            w = np.prod(np.where(o, t, 1. - t), axis=1)
            j = i + o
            out = out + w * a[j[:, 0], j[:, 1], j[:, 2]]
        return out

    def normals(self, pts, e=None):
        e = e or self.voxel * 1.6
        g = np.empty((len(pts), 3))
        for i in range(3):
            o = np.zeros(3)
            o[i] = e
            g[:, i] = self._signed(pts + o) - self._signed(pts - o)
        return g / np.maximum(np.linalg.norm(g, axis=1, keepdims=True), 1e-9)

    def _signed(self, pts):
        return self.sample(pts)

    def cavity(self, pts, normals, reach):
        """Positive in creases, negative on ridges. Paints form into black fur."""
        off = np.array([[1, 0, 0], [-1, 0, 0], [0, 1, 0], [0, -1, 0], [0, 0, 1], [0, 0, -1]]) * reach
        return -(sum(self.sample(pts + o) for o in off) / 6. - self.sample(pts)) / reach

    def skin(self):
        """Extract the mirrored surface as vertices and quads."""
        import openvdb
        half = self.a
        first = int(round(-self.lo[0] / self.voxel))
        full = np.concatenate([half[:first:-1], half[first:]], axis=0)
        grid = openvdb.FloatGrid(FAR)
        grid.copyFromArray(full, tolerance=0.)
        pts, quads = grid.convertToQuads(0.)
        pts = pts.astype(float) * self.voxel
        pts[:, 0] -= (half.shape[0] - 1 - first) * self.voxel
        pts[:, 1] += self.lo[1]
        pts[:, 2] += self.lo[2]
        return pts, quads

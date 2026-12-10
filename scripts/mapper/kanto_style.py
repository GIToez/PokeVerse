"""Kanto's look for generated land: its roads, dirt patches and rocky cliff feet.

Kanto (hand made, the standard the other regions follow) has wide dirt roads, 6 to 8 tiles, mostly
straight between their turns, with ragged edges where the grass bites in; dirt patches scattered
round them and through the wilderness; and stones and rubble along the foot of its cliffs. Johto's
first build drew narrow, smooth, even paths instead (see docs/sinnoh-unova.md). These masks are
shared by build_sinnoh.py and edit_johto_roads.py, which brings Johto's roads into line.
"""
import numpy as np

import build_johto as J

ROAD_HALF = (3.0, 4.2)      # a road's half-width range, tiles (Kanto's roads are 6 to 8 wide)
ROAD_RAGGED = 1.1           # how far the edge wanders in and out, tiles
ROAD_WOBBLE, ROAD_STEP = 3, 26  # straighter legs than Johto's paths (wobble 7 to 10, step 12)
PATCH_NEAR = (2.5, 16)      # dirt patches: from this far to this far off a road
PATCH_SHARE = (0.22, 0.33)  # noise cut-offs for patches near a road and out in the wilderness
CLIFF_STONES = 0.22         # chance of a stone on open grass at the foot of a cliff


def road_path(pts, seed):
    """A route's centre line through its points: long, nearly straight legs."""
    return J.smooth_path(pts, np.random.default_rng(seed), ROAD_WOBBLE, ROAD_STEP)


def road_mask(f, dist, salt=0):
    """Tiles within a Kanto-wide, ragged road of a centre line `dist` tiles away."""
    half = ROAD_HALF[0] + (J.Field(211 + salt, (f.x0, f.y0, f.x1, f.y1)).noise(60) + 0.5) * (ROAD_HALF[1] - ROAD_HALF[0])
    ragged = J.Field(223 + salt, (f.x0, f.y0, f.x1, f.y1)).noise(3) * 2 * ROAD_RAGGED
    return dist < half + ragged


def widen(f, road, salt=0):
    """An existing narrow road (a mask) grown to Kanto's width with ragged edges."""
    d = J.distance(~road)
    grow = (ROAD_HALF[0] - 1.6) + (J.Field(211 + salt, (f.x0, f.y0, f.x1, f.y1)).noise(60) + 0.5) * (ROAD_HALF[1] - ROAD_HALF[0])
    ragged = J.Field(223 + salt, (f.x0, f.y0, f.x1, f.y1)).noise(3) * 2 * ROAD_RAGGED
    return road | (d < grow + ragged)


def patches(f, road_d, salt=0):
    """Dirt patches: blobs round the roads and, fewer, through the wilderness."""
    pf = J.Field(227 + salt, (f.x0, f.y0, f.x1, f.y1))
    n = pf.noise(6) + pf.noise(2.5) * 0.25
    near = (road_d > PATCH_NEAR[0]) & (road_d < PATCH_NEAR[1]) & (n > PATCH_SHARE[0])
    wild = (road_d >= PATCH_NEAR[1]) & (n > PATCH_SHARE[1]) & (pf.noise(40) > 0)
    return J.keep_parts(near | wild, 6)

// Karigar Forge XDA homing keycap: XDA-style 1u cap for MX-style switches,
// with an optional homing bar for the F and J keys. Parametric.
//
// Axes: X across the key, Y front (-) to back (+), Z up.
// Print upright (dish up). No supports needed if your printer bridges ~14 mm.

/* [What to make] */
// Raised bar on top for F and J. Turn off for a plain cap.
homing = true;
// bar or dot
homing_style = "bar"; // [bar, dot]

/* [Match your other caps: measure one of them] */
// Bottom edge, square (XDA 1u is about 18 mm)
base_w   = 18.0;
// Top face, square (measured 14.22 on the white PBT caps)
top_w    = 14.22;
// Total height at the corners of the top face (measured 9.51 on the white PBT caps)
height   = 9.51;
// Corner radius at the bottom and top
r_base   = 1.0;
r_top    = 2.5;
// Depth of the scooped top at its centre (measured 9.51 at the edge, 9.22 at the centre)
dish_depth = 0.29;
// Side profile curve. Positive: sides flare out at the bottom (like the white XDA caps).
// 0: straight sloped sides. Negative: sides bulge out and round over at the top.
side_curve = -0.85; // [-1:0.05:1]

/* [Homing bar or dot] */
// Bar length (X) and width (Y)
bar_len  = 5.0;
bar_w    = 1.0;
// How far it stands above the dish surface
bump_h   = 0.5;
// Dot diameter (dot style)
dot_d    = 1.6;
// Distance from the centre toward the front edge (where your fingertip lands)
bump_front = 3.5;

/* [Stem fit: tune after a test print] */
// Cherry spec: cross 4.1 mm across, arms 1.17 mm wide
cross_len   = 4.1;
cross_arm   = 1.17;
// Extra room in the cross. Raise if the cap is too tight, lower if it falls off.
stem_slop   = 0.15;
// Stem outer diameter
stem_d      = 5.5;
// How far the stem bottom sits above the bottom edge of the cap. Keep 0 so the stem starts on the bed and needs no support.
stem_raise  = 0;

/* [Strength] */
// Side wall thickness
wall      = 1.5;
// Roof thickness under the deepest point of the dish
roof      = 1.2;
// Slope of the inside ceiling, degrees from flat. 45 or more prints without supports.
ceiling_angle = 45; // [35:5:60]

$fn = 64;

// ---------------------------------------------------------------- derived
// sphere that cuts the dish: depth dish_depth across the top face's half-diagonal
half_diag = top_w / 2 * sqrt(2);
dish_r    = (half_diag * half_diag + dish_depth * dish_depth) / (2 * dish_depth);
dish_cz   = height + dish_r - dish_depth;     // sphere centre height
function dish_z(x, y) = dish_cz - sqrt(dish_r * dish_r - x * x - y * y);

// ---------------------------------------------------------------- helpers
module rsquare(w, r) {
    offset(r) square(w - 2 * r, center = true);
}

// straight taper: the inside cavity
module body(bw, tw, h, rb, rt) {
    hull() {
        linear_extrude(0.01) rsquare(bw, rb);
        translate([0, 0, h - 0.01]) linear_extrude(0.01) rsquare(tw, rt);
    }
}

// curved taper: the outside. Width follows a blend of a straight line and a
// quarter ellipse; corner radius grows with it. Built as hulls between
// neighbouring slices so a concave (flared) side keeps its curve.
steps = 24;
c_abs = abs(side_curve);
function shrink(t) = side_curve >= 0
    ? (1 - c_abs) * t + c_abs * sqrt(1 - (1 - t) * (1 - t))   // flared skirt
    : (1 - c_abs) * t + c_abs * (1 - sqrt(1 - t * t));       // bulging sides
module slice(bw, tw, h, rb, rt, i) {
    t = i / steps;
    s = shrink(t);
    translate([0, 0, t * (h - 0.01)])
        linear_extrude(0.01) rsquare(bw - (bw - tw) * s, rb + (rt - rb) * s);
}
module curved_body(bw, tw, h, rb, rt) {
    for (i = [0 : steps - 1]) hull() {
        slice(bw, tw, h, rb, rt, i);
        slice(bw, tw, h, rb, rt, i + 1);
    }
}

// ---------------------------------------------------------------- parts
module shell() {
    difference() {
        curved_body(base_w, top_w, height, r_base, r_top);
        // scooped top
        translate([0, 0, dish_cz]) sphere(r = dish_r, $fn = 160);
        cavity();
    }
}

// Hollow inside: straight-tapered walls up to z_low, then a sloped ceiling that
// narrows to the stem, so no part of the roof is a flat overhang.
inner_h  = height - dish_depth - roof;
ib_w     = base_w - 2 * wall;                       // inside width at the bottom
it_w     = top_w - 2 * wall;                        // inside width at inner_h (straight taper)
function iw(z) = ib_w - (ib_w - it_w) * z / inner_h;
// solve for z_low so the slope along the corner diagonal is ceiling_angle
kd       = sqrt(2) * tan(ceiling_angle);
z_low    = max(0.5, (inner_h - kd * (ib_w / 2 - stem_d / 2))
                    / (1 - kd * (ib_w - it_w) / (2 * inner_h)));
ri_b     = max(0.3, r_base - wall / 2);
ri_t     = max(0.3, r_top - wall / 2);
module cavity() {
    w_low = iw(z_low);
    r_low = ri_b + (ri_t - ri_b) * z_low / inner_h;
    translate([0, 0, -0.01]) body(ib_w, w_low, z_low + 0.01, ri_b, r_low);
    hull() {
        translate([0, 0, z_low]) linear_extrude(0.01) rsquare(w_low, r_low);
        translate([0, 0, inner_h - 0.01]) linear_extrude(0.01) rsquare(stem_d, 0.3);
    }
}

// the MX cross socket: two centred slots, open at the bottom
module cross_cut() {
    h = 2 * height;
    translate([0, 0, stem_raise - 0.01 + h / 2]) {
        cube([cross_len + stem_slop, cross_arm + stem_slop, h], center = true);
        cube([cross_arm + stem_slop, cross_len + stem_slop, h], center = true);
    }
}

module stem_post() {
    inner_h = height - dish_depth - roof;
    difference() {
        translate([0, 0, stem_raise]) cylinder(d = stem_d, h = inner_h - stem_raise + 0.01);
        cross_cut();
    }
}

module bump() {
    y0 = -bump_front;
    // sits on the dish, sinks 0.3 mm in so it fuses with the top
    if (homing_style == "bar") {
        hull() for (sx = [-1, 1]) {
            x = sx * (bar_len - bar_w) / 2;
            translate([x, y0, dish_z(x, y0) - 0.3]) cylinder(d = bar_w, h = bump_h + 0.3, $fn = 24);
            translate([x, y0, dish_z(x, y0) + bump_h - bar_w / 4]) sphere(d = bar_w / 2, $fn = 24);
        }
    } else {
        translate([0, y0, dish_z(0, y0) - 0.3]) cylinder(d = dot_d, h = bump_h + 0.3 - dot_d / 4, $fn = 32);
        translate([0, y0, dish_z(0, y0) + bump_h - dot_d / 4]) scale([1, 1, 0.5]) sphere(d = dot_d, $fn = 32);
    }
}

module keycap() {
    union() {
        shell();
        stem_post();
        if (homing) bump();
    }
}

keycap();

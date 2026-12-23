// mecha_lamp.scad: articulated mecha desk lamp for Bambu LED Lamp Kit 001 (MH001).
// Version 0.6.0 (Semantic Versioning 2.0.0). Untested in print.
// Needs OpenSCAD_scifi and OpenSCAD_threads (in ../../libraries), and BOSL2 on the library path.
//
// Export one part:  openscad -D 'part="rail"' -o rail.stl mecha_lamp.scad
// Every part is modelled in its print orientation. No supports.

include <../../libraries/OpenSCAD_scifi/scifi.scad>
include <BOSL2/std.scad>   // threads need BOSL2 on the library path
use <../../libraries/OpenSCAD_threads/threads.scad>

part = "assembly"; // [assembly, base, base_lid, clamp, clamp_pad, turret, wall_mount, link, link_short, adapter, yoke, head, disc, panel, panel_marks, panel_short, panel_short_marks, badge, badge_marks, knob, shade_lens, shade_gem, shade_cone, shade_lantern, shade_louvre, shade_comb, shade_comb_body, shade_comb_stripes, shade_comb_filter, screw_cap, cap_test]

/* [LED kit: MEASURE YOURS, these are not official] */
puck_d     = 59.4;  // puck diameter
puck_h     = 8;     // puck thickness (sources say 8 or 18)
puck_holes = 28;    // screw hole spacing
cable_d    = 4;     // cable diameter (guess)

/* [Assembly view only] */
mount = "desk";     // [desk, clamp, wall_vertical, wall_horizontal]
shade = "lens";     // [none, lens, gem, cone, lantern, louvre, comb]
yaw = 0;
shoulder = 65;      // first link, degrees above horizontal (wall_horizontal: swing)
elbow = 10;         // second link
tilt = 0;           // head tilt, positive = face forward

/* [Hidden] */
$fn = 64;
E = 0.01;
ARM_L    = 160;   // link, pivot to pivot
SHORT_L  = 90;
EYE_R    = 17;
ARM_H    = 2 * EYE_R * cos(22.5);  // link height, flat on the bed
FORK_D   = 26;    // fork pivot to the bottom of the slot
TONGUE_L = 24;    // tongue pivot to the link body
WEB      = 6;
BODY_W   = 22;
ADAPT_L  = FORK_D + WEB + TONGUE_L;
WALL_T   = 6;
WALL_OFF = 30;    // wall plate face to pivot
SPIGOT_OD = 68;   // shade ring
SPIGOT_ID = 64.8;
SPIGOT_H = 4;
RAIL_T   = 7;
TONGUE_T = 16;
GAP      = 2;     // rail to tongue, filled by a meshed disc pair
INNER    = TONGUE_T + 2 * GAP;
M5_D     = 5.4;
M5_AF    = 8.2;   // M5 head and nut pocket
M5_H     = 4.4;
NYLOC_H  = 5.4;
HEX_AF   = 24;    // disc key
HEX_D    = 2.5;   // disc pocket depth
TEETH    = 36;    // 10 degree steps
TOOTH_H  = 1;

BASE_AF  = 150;
BASE_H   = 24;
FOOT_D   = 50;
FOOT_H   = 12;
TUR_PIV  = 22;    // pivot height above the foot
YOKE_T   = 5;
YOKE_PIV = 34;
HEAD_FWD = 18;  // head centre forward of the tilt pivot, clears the upper arm
    // pivot height above the yoke plate underside
HEAD_AF  = 76;
HEAD_BACK = 5;
HEAD_H   = HEAD_BACK + puck_h;

module hexprism(af, h) cylinder(d = af / cos(30), h = h, $fn = 6);
module octa(af, h, c = 0) {  // octagon prism, top edge chamfer c
    d = af / cos(22.5);
    rotate(22.5) {
        cylinder(d = d, h = h - c + E, $fn = 8);
        if (c > 0) translate([0, 0, h - c]) cylinder(d1 = d, d2 = d - 2 * c, h = c, $fn = 8);
    }
}
// disc pocket in a face at z = 0, going into +z, plus the bolt hole
module disc_pocket() translate([0, 0, -E]) hexprism(HEX_AF + 0.3, HEX_D + E);

// ---- shared mecha details ---------------------------------------------------------
ACCENT_Z = 6;   // base: change filament here for the colour block
// cut: row of n slanted slots on a surface at z = 0, going down d
module slant_slots(n = 5, len = 10, w = 2, pitch = 4.4, d = 1.2, lean = 35)
    for (i = [0:n-1]) translate([(i - (n-1)/2) * pitch, 0, -d])
        linear_extrude(d + 1) polygon([[-w/2, -len/2], [w/2, -len/2],
            [w/2 + len * tan(lean), len/2], [-w/2 + len * tan(lean), len/2]]);
// place children on a vertical side face of an octagon: a = face angle, r = inradius
module side_face(a, r, z) rotate(a) translate([r, 0, z]) rotate([90, 0, 90]) children();

// unit number badge for the front of the base, flush insert
BADGE = [46, 12];
module badge() linear_extrude(PANEL_T) sf_chamfer_rect(BADGE, 3);
module badge_marks() translate([0, 0, PANEL_T - E]) linear_extrude(MARK) {
    translate([-19, -3.5]) text("0-1", size = 7, font = "Liberation Sans:style=Bold");
    for (i = [0:3]) translate([4 + i*4, -3.5]) polygon([[0, 0], [2, 0], [6, 7], [4, 7]]);
}

// ---- toothed disc: prints flat, teeth up. 12 needed ------------------------------
// Conical (Hirth style) teeth: flanks are planes through the axis point, so two discs mate flat.
module crown(ri = 7, ro = 11.8, h = TOOTH_H) {
    n = 2 * TEETH;
    pts = concat(
        [for (i = [0:n-1], r = [ri, ro]) [r * cos(i * 180 / TEETH), r * sin(i * 180 / TEETH), h/2 + (i % 2 == 1 ? 1 : -1) * h/2 * r / ro]],
        [for (i = [0:n-1], r = [ri, ro]) [r * cos(i * 180 / TEETH), r * sin(i * 180 / TEETH), -0.2]]);
    function t(i, o) = 2 * (i % n) + o;      // top vertex
    function b(i, o) = 2 * n + t(i, o);      // bottom vertex
    faces = [for (i = [0:n-1]) each [
        [t(i,0), t(i+1,0), t(i+1,1)], [t(i,0), t(i+1,1), t(i,1)],          // top
        [b(i,0), b(i,1), b(i+1,1)], [b(i,0), b(i+1,1), b(i+1,0)],          // bottom
        [t(i,1), t(i+1,1), b(i+1,1), b(i,1)],                              // outer
        [t(i+1,0), t(i,0), b(i,0), b(i+1,0)]]];                            // inner
    polyhedron(pts, faces, convexity = 10);
}
module disc() difference() {
    union() {
        hexprism(HEX_AF, HEX_D);
        translate([0, 0, HEX_D - E]) cylinder(d = HEX_AF - 0.2, h = 0.5 + E);
        translate([0, 0, HEX_D + 0.5]) crown();
    }
    translate([0, 0, -E]) cylinder(d = M5_D, h = 10);
}

// ---- hand knob with captive M5 nut. 3 needed --------------------------------------
module knob(h = 12) difference() {
    union() {
        cylinder(d = 22, h = h - 1);
        translate([0, 0, h - 1]) cylinder(d1 = 22, d2 = 20, h = 1);
        for (a = [0:45:315]) rotate(a) translate([10, -2, 0]) cube([3, 4, h - 1.5]);
    }
    translate([0, 0, -E]) hexprism(M5_AF, M5_H);
    translate([0, 0, -E]) cylinder(d = M5_D, h = h - 1.5);
    translate([0, 0, h]) sf_groove_cut([-6, 0], [6, 0], w = 2, d = 0.8);
}

// ---- universal link: fork (female) at x = 0, tongue (male) at x = L ----------------
// Pivot axis at x = 0 is Y. twist = 90 turns the far pivot to Z (orientation switch).
// Every mount and link ends in the tongue, every link and the head yoke starts with the fork.
module eye(t) rotate([90, 0, 0]) rotate(22.5) cylinder(r = EYE_R, h = t, center = true, $fn = 8);
module xbox(x0, x1, w) translate([x0, -w/2, -ARM_H/2]) cube([x1 - x0, w, ARM_H]);

// tongue with its pivot at the origin, reaching back `len` to whatever carries it
module tongue(len) difference() {
    hull() { eye(TONGUE_T); xbox(-len, -len + 1, TONGUE_T); }
    rotate([90, 0, 0]) cylinder(d = M5_D, h = 40, center = true);
    for (m = [0, 1]) mirror([0, m, 0]) translate([0, TONGUE_T/2, 0]) rotate([90, 0, 0]) disc_pocket();
}
module link(L = ARM_L, twist = 0) {
    assert(L >= ADAPT_L, "link too short");
    body = L - TONGUE_L - FORK_D - WEB;
    difference() {
        union() {
            for (m = [0, 1]) mirror([0, m, 0]) hull() {
                translate([0, INNER/2 + RAIL_T/2, 0]) eye(RAIL_T);
                translate([FORK_D, INNER/2, -ARM_H/2]) cube([WEB, RAIL_T, ARM_H]);
            }
            xbox(FORK_D, FORK_D + WEB, INNER + 2*RAIL_T);
            if (body > 0) xbox(FORK_D + WEB - E, L - TONGUE_L + E, BODY_W);
        }
        rotate([90, 0, 0]) cylinder(d = M5_D, h = 60, center = true);
        for (m = [0, 1]) mirror([0, m, 0]) translate([0, INNER/2, 0]) rotate([-90, 0, 0]) disc_pocket();
        translate([0, INNER/2 + RAIL_T - 4, 0]) rotate([-90, 0, 0]) hexprism(M5_AF, 6);   // bolt head, +Y
        // side panels, bolts and seams
        if (body > 40) for (m = [0, 1]) mirror([0, m, 0]) translate([0, BODY_W/2, 0]) rotate([90, 0, 0]) {
            translate([FORK_D + WEB + body/2, 0, -E])
                linear_extrude(1.6 + E) sf_chamfer_rect([body - 14, ARM_H - 12], 4);
        }
        // vent slots on the fork cheeks
        for (m = [0, 1]) mirror([0, m, 0]) for (x = [15, 19.5])
            translate([x, INNER/2 + RAIL_T - 0.8, -8]) cube([2, 1, 16]);
        // cable channel along the top, lips hold the cable
        if (body > 0) translate([FORK_D - E, 0, ARM_H/2 - cable_d/2 - 0.8]) {
            rotate([0, 90, 0]) cylinder(d = cable_d + 0.6, h = L - TONGUE_L - FORK_D + 2*E);
            translate([0, -(cable_d - 0.3)/2, 0]) cube([L - TONGUE_L - FORK_D + 2*E, cable_d - 0.3, cable_d]);
        }
    }
    translate([L, 0, 0]) rotate([twist, 0, 0]) tongue(TONGUE_L + E);
}
module adapter() link(ADAPT_L, 90);

// ---- side panel inserts: glue into the link pockets, 2 per link ------------------
// Plate is flush with the link face, markings stand MARK proud. Print flat and change
// filament at z = PANEL_T, or export plate and marks separately for the AMS.
PANEL_T = 1.6;
MARK = 0.6;
function panel_w(L) = L - TONGUE_L - FORK_D - WEB - 14 - 0.4;
PANEL_H = ARM_H - 12 - 0.4;
module panel_marks(L = ARM_L) {
    w = panel_w(L);
    translate([0, 0, PANEL_T - E]) {
        if (w >= 60) for (x = [-1, 1]) translate([x * (w/2 - 5), 0, 0]) sf_slotted_screw(d = 5, h = MARK, slot = 1);
        if (w >= 60) {
            linear_extrude(MARK) {
                translate([-w/2 + 11, -1]) text("LMP-01", size = 7, font = "Liberation Sans:style=Bold");
                translate([-w/2 + 11, -6.5]) text("ADJUSTABLE ARM", size = 3.4, font = "Liberation Sans:style=Bold");
                translate([w/2 - 19, 2.2]) sf_stripes_2d([18, 7], stripe = 2.4, angle = 45, c = 0);
                for (i = [0:6]) translate([w/2 - 28 + i*2.4, -7.2]) square([i % 3 == 0 ? 1.4 : 0.8, 4]);
            }
        } else linear_extrude(MARK) sf_stripes_2d([w - 6, 9], stripe = 2.4, angle = 45, c = 0);
    }
}
module panel(L = ARM_L) linear_extrude(PANEL_T) sf_chamfer_rect([panel_w(L), PANEL_H], 3.9);
module panel_pair_at(L) for (a = [0, 180]) translate([FORK_D + WEB + (L - TONGUE_L - FORK_D - WEB)/2, 0, 0])
    rotate([90, 0, a]) translate([0, 0, BODY_W/2 - PANEL_T]) {
        color("dimgray") panel(L);
        color("orange") panel_marks(L);
    }

// ---- screw covers: threaded collar round a screw, chunky bolt head screws on --------
CAP_D = 16; CAP_P = 2;      // printed thread
CAP_AF = 21; CAP_H = 8;
COLLAR_H = 5;
CAP_BORE = 10.4;            // screw head and screwdriver pass through
module screw_collar() difference() {
    thread_rod("iso", d = CAP_D, pitch = CAP_P, l = COLLAR_H, bevel2 = true);
    translate([0, 0, -1]) cylinder(d = CAP_BORE, h = COLLAR_H + 2);
}
// prints head face on the bed, thread hole up
module screw_cap() difference() {
    intersection() {
        hexprism(CAP_AF, CAP_H);
        cylinder(d1 = CAP_AF, d2 = CAP_AF + 2*CAP_H, h = CAP_H);   // 45 degree chamfer on the face
    }
    translate([0, 0, CAP_H - COLLAR_H - 0.6])
        thread_hole("iso", d = CAP_D, pitch = CAP_P, h = COLLAR_H + 0.6);
    translate([0, 0, -E]) hexprism(8, 1.2);          // false socket
}
module cap_test() { sf_block([24, 24, 3]); translate([0, 0, 3 - E]) screw_collar(); }
WALL_W = 80; WALL_HOLE = 26;
WALL_SCREWS = [for (x = [-1, 1], y = [-1, 1]) [x * WALL_HOLE, y * WALL_HOLE]];

// ---- wall plate: same tongue. Turn the plate 90 degrees on the wall to choose ------
// the swing plane (vertical arm, or horizontal arm plus one adapter before the head).
module wall_mount() difference() {
    union() {
        linear_extrude(WALL_T) sf_chamfer_rect([WALL_W, WALL_W], 10);
        for (p = WALL_SCREWS) translate([p.x, p.y, WALL_T - E]) screw_collar();
        translate([0, 0, WALL_T + WALL_OFF]) rotate([0, -90, 0]) tongue(WALL_OFF + E);
    }
    for (p = WALL_SCREWS) translate([p.x, p.y, -E]) {
        cylinder(d = 4.5, h = WALL_T + 1);
        translate([0, 0, WALL_T - 2.5]) cylinder(d1 = 4.5, d2 = 9.5, h = 2.5 + 2*E);
    }
    translate([0, 0, WALL_T]) for (m = [0, 1]) mirror([0, m, 0])
        sf_groove_path_cut([[-16, 18], [-9, 25], [9, 25], [16, 18]], w = 1.6, d = 1.2);
}

// ---- shades: print in translucent PETG, exit face on the bed, spigot up ------------
module spigot(z) translate([0, 0, z - E]) difference() {
    union() {
        cylinder(d = SPIGOT_OD, h = SPIGOT_H);
        translate([0, 0, SPIGOT_H - 2]) cylinder(d1 = SPIGOT_OD, d2 = SPIGOT_OD + 0.6, h = 0.6);
        translate([0, 0, SPIGOT_H - 1.4]) cylinder(d1 = SPIGOT_OD + 0.6, d2 = SPIGOT_OD - 0.4, h = 1.4);
    }
    translate([0, 0, -1]) cylinder(d = SPIGOT_ID, h = SPIGOT_H + 3);
    for (a = [0:90:270]) rotate(a) translate([30, -1, 0.6]) cube([8, 2, SPIGOT_H + 2]);
}
// octagonal shell from af0 (bed) to af1 at height h, with a 45 degree lip in to the spigot
module shell(af0, af1, h, wall, floor_t = 0) {
    k = 1 / cos(22.5);
    lip = max((af1 - 2*wall - SPIGOT_ID) / 2, 0.1);
    function af(z) = af0 + (af1 - af0) * z / h;
    difference() {
        rotate(22.5) cylinder(d1 = af0 * k, d2 = af1 * k, h = h, $fn = 8);
        hull() {
            translate([0, 0, floor_t > 0 ? floor_t : -E]) rotate(22.5)
                cylinder(d = (af(floor_t) - 2*wall) * k, h = E, $fn = 8);
            translate([0, 0, h - lip]) rotate(22.5) cylinder(d = (af(h - lip) - 2*wall) * k, h = E, $fn = 8);
            translate([0, 0, h]) cylinder(d = SPIGOT_ID, h = E);
        }
    }
}
module shade_lens()  { octa(74, 1.6); spigot(1.6); }                       // flat diffuser
module shade_gem() {                                                        // faceted dome
    shell(44, 74, 15, 1.2, 1.2); translate([0, 0, 15 - E]) spigot_land(74); spigot(17);
}
module shade_cone()  { shell(116, 74, 45, 1.2); spigot(45); }               // open task cone
module shade_lantern() {                                                    // glowing side panels
    h = 36;
    difference() {
        shell(78, 78, h, 2.4, 1.2);
        for (a = [0:45:315]) rotate(a) for (z = [4, 20])      // thin the walls to 0.8 windows
            translate([78/2 - 0.8 - 3, -11, z]) cube([3, 22, 12]);   // cut from inside
    }
    spigot(h);
}
module shade_louvre() {                                                     // anti glare honeycomb
    h = 18; cell = 9; web = 0.8;
    difference() {
        octa(74, h);
        intersection() {
            translate([0, 0, -1]) cylinder(d = SPIGOT_ID - 2, h = h + 2);
            for (i = [-5:5], j = [-5:5]) translate([i * cell * cos(30), (j + (i % 2 == 0 ? 0 : 0.5)) * cell, -1])
                hexprism(cell - web, h + 2);
        }
    }
    spigot(h);
}
module spigot_land(af) difference() {          // solid rim the spigot stands on
    octa(af, 2);
    translate([0, 0, -1]) cylinder(d = SPIGOT_ID, h = 4);
}
// ---- comb: round mouth cone with honeycomb filter, three colours -------------------
// body, stripes and filter share one origin: load the three STLs as one object.
COMB_H = 45; COMB_D = 116; COMB_WALL = 1.2;
COMB_STRIPES = 8; COMB_TWIST = 40; COMB_DUTY = 0.4;   // stripe share of the wall
FILTER_H = 8; FILTER_CELL = 9; FILTER_WEB = 0.8;
module oct2d(af) rotate(22.5) circle(d = af / cos(22.5), $fn = 8);
module slab(z) translate([0, 0, z]) linear_extrude(E) children();
module comb_outer() hull() { slab(0) circle(d = COMB_D); slab(COMB_H - E) oct2d(74); }
module comb_cavity() {
    lip = (74 - 2*COMB_WALL - SPIGOT_ID) / 2;
    hull() {
        slab(-E) circle(d = COMB_D - 2*COMB_WALL);
        slab(COMB_H - lip) oct2d(74 - 2*COMB_WALL + (COMB_D - 74) * lip / COMB_H);
        slab(COMB_H) circle(d = SPIGOT_ID);
    }
}
module comb_shell() difference() { comb_outer(); comb_cavity(); }
module comb_wedges() linear_extrude(COMB_H, twist = COMB_TWIST, slices = 60)
    for (i = [0:COMB_STRIPES-1]) rotate(i * 360 / COMB_STRIPES)
        polygon(concat([[0, 0]], [for (k = [0:6]) let(a = k * COMB_DUTY * 360 / COMB_STRIPES / 6) 90 * [cos(a), sin(a)]]));
module comb_stripes() intersection() { comb_shell(); comb_wedges(); }
module comb_body() {
    difference() { comb_shell(); comb_wedges(); }
    spigot(COMB_H);
}
module comb_grid() difference() {
    cylinder(d = COMB_D, h = FILTER_H);
    for (i = [-8:8], j = [-8:8]) translate([i * FILTER_CELL * cos(30),
        (j + (i % 2 == 0 ? 0 : 0.5)) * FILTER_CELL, -1]) hexprism(FILTER_CELL - FILTER_WEB, FILTER_H + 2);
}
module comb_filter() intersection() { comb_cavity(); comb_grid(); }
// one-colour version: the grid runs into the wall so the union is clean
module shade_comb() {
    comb_shell();
    spigot(COMB_H);
    intersection() { comb_outer(); comb_grid(); }
}

function shade_h(n) = n == "comb" ? COMB_H : n == "lens" ? 1.6 : n == "gem" ? 17 : n == "cone" ? 45 : n == "lantern" ? 36 : 18;
module shade_part(n) {
    if (n == "lens") shade_lens();
    if (n == "gem") shade_gem();
    if (n == "cone") shade_cone();
    if (n == "lantern") shade_lantern();
    if (n == "louvre") shade_louvre();
    if (n == "comb") {
        color("dimgray") comb_body();
        color("orange", 0.85) comb_stripes();
        color("dimgray") comb_filter();
    }
}

// ---- turret: rotates on the base, tongue for the shoulder -------------------------
module turret() difference() {
    union() {
        octa_foot();
        hull() {
            translate([-19, -TONGUE_T/2, FOOT_H - E]) cube([38, TONGUE_T, 1]);
            translate([0, TONGUE_T/2, FOOT_H + TUR_PIV]) rotate([90, 0, 0]) cylinder(r = EYE_R, h = TONGUE_T, $fn = 8);
        }
    }
    translate([0, 0, FOOT_H + TUR_PIV]) {
        rotate([90, 0, 0]) cylinder(d = M5_D, h = 40, center = true);
        for (m = [0, 1]) mirror([0, m, 0]) translate([0, -TONGUE_T/2, 0]) rotate([-90, 0, 0]) rotate(30) disc_pocket();
    }
    // yaw bolt and side-loaded M5 nyloc nut (nyloc holds the bolt, so yawing does not unscrew it)
    translate([0, 0, -E]) cylinder(d = M5_D, h = FOOT_H + 1);
    translate([0, 0, 4]) { hexprism(M5_AF, NYLOC_H); translate([0, -M5_AF/2, 0]) cube([FOOT_D, M5_AF, NYLOC_H]); }
}
module octa_foot() intersection() {
    cylinder(d = FOOT_D, h = FOOT_H);
    cylinder(d1 = FOOT_D + 2*FOOT_H - 4, d2 = FOOT_D - 4, h = FOOT_H);
}

// ---- weighted base: print top face up, cavity takes ballast (nuts, washers) -------
LID_AF = BASE_AF - 8;
LID_T = 2.4;
LID_SCREWS = [for (a = [45, 135, 225, 315]) 60 * [cos(a), sin(a)]];
module base() difference() {
    union() {
        difference() {
            octa(BASE_AF, BASE_H, 4);
            translate([0, 0, -E]) octa(BASE_AF - 14, BASE_H - 4);
            translate([0, 0, -E]) octa(LID_AF + 0.4, LID_T + 0.2);
        }
        translate([0, 0, LID_T + 0.2]) cylinder(d = 20, h = BASE_H - LID_T - 0.2 - E);       // yaw boss
        for (p = LID_SCREWS) translate([p.x, p.y, LID_T + 0.2]) cylinder(d = 9, h = BASE_H - LID_T - 1);
    }
    // yaw: spigot seat, bolt, round counterbore for the head and a washer
    translate([0, 0, BASE_H - 1.5]) cylinder(d = FOOT_D + 0.4, h = 3);
    translate([0, 0, -E]) cylinder(d = M5_D, h = BASE_H + 1);
    translate([0, 0, -E]) cylinder(d = 11, h = BASE_H - 5.5);
    for (p = LID_SCREWS) translate([p.x, p.y, -E]) cylinder(d = 2.6, h = 14);
    // colour block line, slot rows on the diagonals, badge pocket on the front
    translate([0, 0, ACCENT_Z]) difference() {
        octa(BASE_AF + 1, 1);
        translate([0, 0, -1]) octa(BASE_AF - 1.6, 3);
    }
    for (a = [45, 135, 225, 315]) side_face(a, BASE_AF/2, 13.5) slant_slots(n = 7, len = 8);
    for (a = [90, 270]) side_face(a, BASE_AF/2, 13.5) slant_slots(n = 3, len = 8, pitch = 6);
    side_face(0, BASE_AF/2 - PANEL_T, 13.5) linear_extrude(PANEL_T + 1) sf_chamfer_rect(BADGE + [0.4, 0.4], 3.1);
    translate([0, 0, BASE_H]) {
        for (m = [0, 1]) mirror([m, 0, 0])
            sf_groove_path_cut([[34, -40], [50, -24], [50, 24], [34, 40]], w = 1.6, d = 1.2);
        sf_groove_cut([-22, -48], [22, -48], w = 1.6, d = 1.2);
        for (i = [-3:3]) translate([i*7, 50, 0]) rotate(-30) cube([2.6, 14, 2.4], center = true);
        for (a = [0:45:315]) rotate(a + 22.5) translate([70, 0, 0]) sf_flush_rivet_cut(d = 4, depth = 0.8);
    }
}
module base_lid() difference() {
    octa(LID_AF, LID_T);
    for (p = LID_SCREWS) translate([p.x, p.y, -E]) {
        cylinder(d = 3.4, h = 5);
        cylinder(d1 = 6.4, d2 = 3.4, h = 1.5);
    }
    translate([0, 0, -E]) cylinder(d = 12, h = 5);
}

// ---- desk clamp (instead of base): print on its side ------------------------------
CL_W = 50; CL_GAP = 45; CL_JAW = 55; CL_TOP = 14; CL_BOT = 16; CL_SPINE = 18;
module clamp() {
    // side profile in X (depth) and Y (height); turret sits on top, centred on x = 0
    H = CL_TOP + CL_GAP + CL_BOT;
    difference() {
        translate([0, 0, -CL_W/2]) linear_extrude(CL_W)
            polygon([[-26, H - 8], [-18, H], [28, H], [28, H - CL_TOP], [-28 + CL_SPINE, H - CL_TOP],
                     [-28 + CL_SPINE, CL_BOT], [28, CL_BOT], [28, 8], [20, 0], [-36, 0], [-44, 8],
                     [-44, H - 18], [-28, H - 8]]);
        // yaw bolt M5, head and washer in a counterbore under the top jaw
        translate([0, H + 1, 0]) rotate([90, 0, 0]) cylinder(d = M5_D, h = CL_TOP + 2);
        translate([0, H - CL_TOP + 5.5, 0]) rotate([90, 0, 0]) cylinder(d = 11, h = 7);
        // M8 clamp screw with captive nut
        translate([10, -1, 0]) rotate([-90, 0, 0]) cylinder(d = 8.6, h = CL_BOT + 2);
        translate([10, CL_BOT - 7, 0]) rotate([-90, 0, 0]) hexprism(13.3, 8);
        // spine panel
        for (y = [28, 40, 52]) translate([-44, y, 0]) rotate([0, 0, 45]) cube([3, 3, CL_W - 14], center = true);
        translate([-27, 46, CL_W/2]) rotate(90) slant_slots(n = 5, len = 14, w = 2.4, pitch = 5);
        translate([-27, 22, CL_W/2 - 1]) rotate(90) linear_extrude(2)
            text("0-1", size = 9, halign = "center", valign = "center", font = "Liberation Sans:style=Bold");
    }
}
module clamp_pad() difference() {
    octa(30, 6, 1);
    translate([0, 0, 2]) cylinder(d = 9, h = 6);
}

// ---- head yoke: two ears for the upper arm, screws to the head --------------------
module yoke() difference() {
    union() {
        sf_block([34, INNER + 2*RAIL_T, YOKE_T]);
        for (m = [0, 1]) mirror([0, m, 0]) hull() {
            translate([-17, INNER/2, 0]) cube([34, RAIL_T, YOKE_T]);
            translate([-HEAD_FWD, INNER/2 + RAIL_T, YOKE_PIV]) rotate([90, 0, 0]) cylinder(r = EYE_R, h = RAIL_T, $fn = 8);
        }
    }
    translate([-HEAD_FWD, 0, YOKE_PIV]) {
        rotate([90, 0, 0]) cylinder(d = M5_D, h = 60, center = true);
        for (m = [0, 1]) mirror([0, m, 0]) translate([0, INNER/2, 0]) rotate([-90, 0, 0]) rotate(30) disc_pocket();
        translate([0, INNER/2 + RAIL_T - 4, 0]) rotate([-90, 0, 0]) rotate(30) hexprism(M5_AF, 6); // bolt head
    }
    for (x = [-11, 11]) translate([x, 0, -E]) cylinder(d = 2.6, h = YOKE_T + 1);
}

// ---- head: flat back on the bed, puck pocket up (faces down in use) ---------------
module head() difference() {
    octa(HEAD_AF, HEAD_H + 1, 2);
    translate([0, 0, HEAD_BACK]) cylinder(d = puck_d + 0.6, h = puck_h + 2);
    // yoke screws, heads hidden under the puck
    for (x = [-11, 11]) translate([x, 0, -E]) {
        cylinder(d = 3.4, h = HEAD_BACK + 1);
        translate([0, 0, HEAD_BACK - 2]) cylinder(d = 6.2, h = 3);
    }
    for (y = [-puck_holes/2, puck_holes/2]) translate([0, y, 1]) cylinder(d = 2.5, h = HEAD_BACK);
    // shade groove in the face
    translate([0, 0, HEAD_H + 1 - SPIGOT_H - 0.5]) difference() {
        cylinder(d = SPIGOT_OD + 0.3, h = SPIGOT_H + 2);
        translate([0, 0, -1]) cylinder(d = SPIGOT_ID - 0.3, h = SPIGOT_H + 4);
    }
    // cable exit, toward the arm
    translate([-HEAD_AF/2 - 1, -(cable_d + 1.2)/2, HEAD_BACK]) cube([HEAD_AF/2, cable_d + 1.2, 30]);
    // vents and side panel lines
    for (i = [-2:2]) translate([24, i*6, -E]) hull() for (x = [-3, 3]) translate([x, 0, 0]) cylinder(d = 2.6, h = HEAD_BACK + 1);
    for (a = [0, 45, 135, 225, 315]) rotate(a) translate([HEAD_AF/2, 0, HEAD_H/2])
        cube([2, 18, 1.6], center = true);
    for (a = [90, 270]) side_face(a, HEAD_AF/2, HEAD_H/2) slant_slots(n = 4, len = 7, pitch = 4, d = 1);
}

// ---- assembly ---------------------------------------------------------------------
module joint_discs() for (m = [0, 1]) mirror([0, m, 0]) color("orange") {
    translate([0, TONGUE_T/2 - HEX_D, 0]) rotate([-90, 0, 0]) disc();
    translate([0, INNER/2 + HEX_D, 0]) rotate([90, 0, 0]) rotate(5) disc();
}
module knob_at() color("orange") translate([0, -INNER/2 - RAIL_T, 0]) rotate([90, 0, 0]) knob();
module joint() { joint_discs(); knob_at(); }

module head_assembly() translate([HEAD_FWD, 0, -YOKE_PIV]) {
    color("dimgray") yoke();
    rotate([180, 0, 0]) {
        color("silver") head();
        color("lightyellow") translate([0, 0, HEAD_BACK]) cylinder(d = puck_d, h = puck_h);
        if (shade != "none")
            translate([0, 0, HEAD_H + 1 + shade_h(shade)]) mirror([0, 0, 1]) shade_part(shade);
    }
}
// Chain from the first pivot. sw = true: links swing flat, adapter levels the head.
module chain(sw = false) {
    joint();
    rotate([0, -shoulder, 0]) {
        color("silver") link();
        panel_pair_at(ARM_L);
        translate([ARM_L, 0, 0]) {
            joint();
            rotate([0, shoulder - elbow, 0]) {
                color("lightgray") link();
                panel_pair_at(ARM_L);
                translate([ARM_L, 0, 0]) {
                    joint();
                    rotate([0, elbow, 0])
                        if (sw) {
                            color("dimgray") adapter();
                            translate([ADAPT_L, 0, 0]) rotate([-90, 0, 0]) { joint(); rotate([0, -tilt, 0]) head_assembly(); }
                        } else rotate([0, -tilt, 0]) head_assembly();
                }
            }
        }
    }
}
module assembly() {
    if (mount == "desk" || mount == "clamp") {
        seat = mount == "clamp" ? CL_TOP + CL_GAP + CL_BOT : BASE_H - 1.5;
        if (mount == "clamp") color("gray") rotate([90, 0, 0]) clamp();
        else {
            color("orange") intersection() { base(); translate([-100, -100, 0]) cube([200, 200, ACCENT_Z]); }
            color("gray") difference() { base(); translate([-100, -100, -1]) cube([200, 200, ACCENT_Z + 1]); }
            side_face(0, BASE_AF/2 - PANEL_T, 13.5) { color("dimgray") badge(); color("orange") badge_marks(); }
        }
        translate([0, 0, seat]) rotate(yaw) {
            color("silver") turret();
            translate([0, 0, FOOT_H + TUR_PIV]) chain();
        }
    } else {
        flat = mount == "wall_horizontal";
        rotate([flat ? 90 : 0, 0, 0]) {
            translate([-WALL_OFF - WALL_T, 0, 0]) rotate([0, 90, 0]) {
                color("gray") wall_mount();
                for (p = WALL_SCREWS) color("orange") translate([p.x, p.y, WALL_T + CAP_H]) rotate([180, 0, 0]) screw_cap();
            }
            chain(flat);
        }
        %translate([-WALL_OFF - WALL_T - 4, -150, -150]) cube([4, 300, 300]);
    }
}

if (part == "assembly") assembly();
else if (part == "base") base();
else if (part == "base_lid") base_lid();
else if (part == "clamp") clamp();
else if (part == "clamp_pad") clamp_pad();
else if (part == "turret") turret();
else if (part == "wall_mount") wall_mount();
else if (part == "link") translate([0, 0, ARM_H/2]) link();
else if (part == "link_short") translate([0, 0, ARM_H/2]) link(SHORT_L);
else if (part == "adapter") translate([0, 0, ADAPT_L + EYE_R * cos(22.5)]) rotate([0, 90, 0]) adapter();
else if (part == "yoke") yoke();
else if (part == "head") head();
else if (part == "disc") disc();
else if (part == "badge") badge();
else if (part == "badge_marks") badge_marks();
else if (part == "panel") panel();
else if (part == "panel_marks") panel_marks();
else if (part == "panel_short") panel(SHORT_L);
else if (part == "panel_short_marks") panel_marks(SHORT_L);
else if (part == "knob") knob();
else if (part == "shade_comb") shade_comb();
else if (part == "shade_comb_body") comb_body();
else if (part == "shade_comb_stripes") comb_stripes();
else if (part == "shade_comb_filter") comb_filter();
else if (part == "screw_cap") screw_cap();
else if (part == "cap_test") cap_test();
else shade_part(part == "shade_lens" ? "lens" : part == "shade_gem" ? "gem" : part == "shade_cone" ? "cone"
    : part == "shade_lantern" ? "lantern" : part == "shade_louvre" ? "louvre" : "");

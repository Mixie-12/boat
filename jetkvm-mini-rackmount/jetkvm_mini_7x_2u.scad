// =====================================================================
//  19" 2U rack tray for 7x JetKVM Mini, screens visible from the front
//  3D-printable, parametric
// ---------------------------------------------------------------------
//  * Each Mini sits in a V-cradle, tilted back by `tilt` (45 deg). The
//    screen faces up and forward through a window in the front panel,
//    the same way it reads on a desk with the cables facing away.
//  * The ports face up and back. Cables bend only 45 deg onto a raised
//    rear cable deck with one lane per bay, two strap anchors per lane,
//    and the bay number at the rear edge.
//  * Snap-in retention: a ledge on the cradle lip holds the front edge,
//    two flex hooks hold the port end, and a 1.2 mm recess stops sliding.
//    Gravity keeps the device seated in the V.
//  * No overhang is steeper than 45 deg and the deck bridges are at most
//    27 mm, so it prints without supports.
//  * Splits into 3 parts (left / center / right). Each fits a 220x220 mm
//    bed. They bolt together with 14x M3x8 + M3 nuts.
//
//  Device size from JetKVM's published spec. Port and button layout from
//  reviews. Print part="fit_test" first.
//
//  Units: mm.  Origin = front-bottom-left corner of the front panel.
//  +X to the right (seen from the front), +Y toward the rear, +Z up.
//
//  Export:  openscad -D 'part="left"' -o left.stl jetkvm_mini_7x_2u.scad
//           (part = left | center | right | fit_test | assembly)
// =====================================================================

/* [What to render] */
part = "assembly"; // [assembly, left, center, right, fit_test]
show_devices = true; // ghost JetKVMs, plugs and cables in the assembly view

/* [JetKVM Mini (public spec: 42 x 42 x 23 mm)] */
dev_w = 42;    // across the rack
dev_d = 42;    // display edge to port edge
dev_h = 23;    // thickness
fit   = 0.3;   // clearance per side

/* [Viewing angle] */
// Screen tilt from horizontal (0 = facing up, 90 = facing straight forward).
// 45 is the most that fits 2U with cables and keeps every overhang printable.
tilt = 45; // [30:5:45]

/* [Front panel] */
win_w  = 40;   // window per bay
win_z0 = 22;
win_z1 = 75;

/* [Rack (EIA-310)] */
bays         = 7;
pitch        = 60;
panel_w      = 482.6;
panel_h      = 88.1;    // 2U = 88.9, panel is made slightly shorter
panel_t      = 4;
hole_spacing = 465.1;
hole_z       = [5.925, 37.675, 50.375, 82.125]; // 2U holes minus the 0.425 gap
slot_d       = 6.6;
slot_len     = 10;

/* [Structure] */
floor_t     = 3;
wall_t      = 4;      // outer side walls
div_t       = 3;      // lane dividers
div_low     = 12;     // divider top (absolute Z) beside the cradles
ramp_t      = 4;      // cradle ramp (under the device)
lip_t       = 3;      // cradle lip (in front of the device)
recess      = 1.2;    // locating recess in the ramp
deck_z      = 60;     // top of the rear cable deck
deck_t      = 3;
deck_len    = 80;     // deck length front to rear
div_h       = 14;     // divider height above the deck
rib_t       = 1.6;    // rib under the middle of each lane (keeps deck bridges short)
split_after = [2, 5];
joint_t     = 4;      // thickness of each half of a bolted joint wall
plug_v_min  = 1.5;    // lowest plug edge above the device's bottom face

/* [Retention] */
hook_w         = 8;
hook_t0        = 2.0;
hook_t1        = 1.6;
hook_gap       = 1.5;
hook_pit       = 3;
nub            = 1.5;
nub_flat       = 0.8;
hook_from_rear = 7;
ledge          = 1.5;
gusset_t       = 2.5;

/* [Cable management] */
strap_w   = 13;
strap_h   = 3;
anchor_du = [22, 55]; // strap anchors, measured from the deck's front edge

/* [Labels] */
label_w     = 46;
label_h     = 12.4;
label_depth = 0.6;
num_size    = 7;
font        = "Liberation Sans:style=Bold";

/* [Fasteners (joints)] */
bolt_d     = 3.4;
head_d     = 6.4;
head_depth = 2.5;
nut_af     = 5.7;
nut_depth  = 2.6;

/* [Hidden] */
$fn = 40;
eps = 0.01;

// ---------------------------------------------------------------------
// Derived values
// ---------------------------------------------------------------------
bay0 = (panel_w - bays * pitch) / 2;
function bay_cx(i)  = bay0 + pitch * (i + 0.5);
function bound_x(k) = bay0 + pitch * k;

body_x0 = bay0 - wall_t / 2;
body_x1 = panel_w - body_x0;

pocket_w = dev_w + 2 * fit;
pocket_l = dev_d + 2 * fit;

// Bay-local frame: x = across, u (local Y) = along the ramp toward the
// ports, v (local Z) = out of the ramp, measured from the device's bottom face.
ramp_v0   = recess - ramp_t;
ramp_u1   = pocket_l + 2;
ramp_half = pocket_w / 2 + hook_t0 + hook_gap + 1;
nub_v0    = dev_h + 0.2;
nub_top   = nub_v0 + nub_flat + 1.3 * nub;
lip_top   = nub_v0 + 0.6 + ledge * 1.2;
hook_u    = pocket_l - hook_from_rear;

// Place the cradle so its lowest corner is sunk 0.6 mm into the floor and its lip clears the panel
z_p = floor_t - 0.6 + lip_t * sin(tilt) - ramp_v0 * cos(tilt);
y_p = panel_t + 1.5 + lip_t * cos(tilt) + lip_top * sin(tilt);
function wy(u, v) = y_p + u * cos(tilt) - v * sin(tilt);
function wz(u, v) = z_p + u * sin(tilt) + v * cos(tilt);

// Ramp underside, front and rear ends (world Y/Z)
ramp_a = [wy(-lip_t, ramp_v0),  wz(-lip_t, ramp_v0)];
ramp_b = [wy(ramp_u1, ramp_v0), wz(ramp_u1, ramp_v0)];
function under_z(y) = ramp_a[1] + (y - ramp_a[0]) * tan(tilt);   // ramp underside height
gus_y0 = ramp_a[0] + 1;
gus_y1 = ramp_b[0] - 2;

// The deck starts where even the lowest plug clears it by 3 mm
deck_y0 = y_p + (deck_z + 3 - z_p - plug_v_min / cos(tilt)) / tan(tilt);
depth   = deck_y0 + deck_len;

cuts = concat([0], [for (k = split_after) bound_x(k)], [panel_w]);

// Bolts per joint, as [y, z]
joint_bolts = [
  [panel_t + 3.5, 12],
  [panel_t + 3.5, 46],
  [panel_t + 3.5, 80],
  [ramp_b[0] + 8, 8],
  [deck_y0 + 20, 30],
  [depth - 12,   30],
  [deck_y0 + 45, deck_z + 7]
];

// ---------------------------------------------------------------------
// Helpers
// ---------------------------------------------------------------------
module xz_extrude(y0, t) translate([0, y0 + t, 0]) rotate([90, 0, 0]) linear_extrude(t) children();
module yz_extrude(x0, t) translate([x0, 0, 0]) rotate([90, 0, 90]) linear_extrude(t) children();
module to_world() translate([0, y_p, z_p]) rotate([tilt, 0, 0]) children();

// ---------------------------------------------------------------------
// Cradle (one per bay), modelled in the bay-local frame
// ---------------------------------------------------------------------
module hook_2d()
  polygon([
    [-hook_t0, recess - hook_pit - 0.5],
    [0,        recess - hook_pit - 0.5],
    [0,        nub_v0],
    [nub,      nub_v0],
    [nub,      nub_v0 + nub_flat],
    [0,        nub_top],
    [-hook_t1, nub_top]
  ]);

module cradle_local() {
  difference() {
    union() {
      translate([-ramp_half, -lip_t, ramp_v0]) cube([2 * ramp_half, ramp_u1 + lip_t, ramp_t]);   // ramp
      translate([-ramp_half, -lip_t, ramp_v0]) cube([2 * ramp_half, lip_t, lip_top - ramp_v0]);  // lip
    }
    // locating recess
    translate([-pocket_w / 2, 0, 0]) cube([pocket_w, pocket_l, recess + 1]);
    // vents
    for (dx = [-13.5, -4.5, 4.5, 13.5])
      translate([dx - 1.5, 8, ramp_v0 - 1]) cube([3, pocket_l - 16, ramp_t + 2]);
    // window in the lip (front edge of the device, airflow)
    translate([-(dev_w / 2 - 2), -lip_t - 1, 2]) cube([dev_w - 4, lip_t + 2, dev_h - 4]);
    // pits so the hooks flex from deeper down
    for (m = [0, 1]) mirror([m, 0, 0])
      translate([-pocket_w / 2 - hook_t0 - hook_gap, hook_u - hook_w / 2 - 1, recess - hook_pit])
        cube([hook_t0 + hook_gap + 1, hook_w + 2, hook_pit + 1]);
  }
  // ledge over the device's front top edge
  yz_extrude(-(pocket_w / 2 - 3), pocket_w - 6)
    polygon([[-eps, nub_v0], [ledge, nub_v0], [ledge, nub_v0 + 0.6], [-eps, nub_v0 + 0.6 + ledge * 1.2]]);
  // snap hooks at the port end
  for (m = [0, 1]) mirror([m, 0, 0])
    translate([-pocket_w / 2, 0, 0]) xz_extrude(hook_u - hook_w / 2, hook_w) hook_2d();
}

module cradle(i) {
  translate([bay_cx(i), 0, 0]) to_world() cradle_local();
  // gussets under both side edges of the ramp
  for (s = [-1, 1])
    yz_extrude(bay_cx(i) + s * (ramp_half - gusset_t / 2) - gusset_t / 2, gusset_t)
      polygon([[gus_y0, 0], [gus_y1, 0], [gus_y1, under_z(gus_y1) + 1], [gus_y0, under_z(gus_y0) + 1]]);   // top 1 mm into the ramp
}

// ---------------------------------------------------------------------
// Frame
// ---------------------------------------------------------------------
module front_panel()
  xz_extrude(0, panel_t) offset(r = 2) offset(delta = -2) square([panel_w, panel_h]);

module floor_plate()
  translate([body_x0, 0, 0]) cube([body_x1 - body_x0, depth, floor_t]);

// Wall profile: low beside the cradles, rising through the plug zone to the deck
function wall_profile(front_h, front_y) = concat(
  [[0, 0]],
  front_y > 0 ? [[0, front_h], [front_y, front_h], [front_y, div_low]] : [[0, div_low]],
  [[ramp_b[0] + 2, div_low], [deck_y0 + 4, deck_z + div_h], [depth - 2, deck_z + div_h], [depth - 2, 0]]
);

module rib(xc, t, front_h = div_low, front_y = 0)
  yz_extrude(xc - t / 2, t) polygon(wall_profile(front_h, front_y));

module side_wall(x0)
  yz_extrude(x0, wall_t) polygon([
    [0, 0], [0, panel_h], [panel_t + 10, panel_h],
    [deck_y0 + 4, deck_z + div_h], [depth - 2, deck_z + div_h], [depth - 2, 0]
  ]);

module deck()
  hull() {
    translate([body_x0, deck_y0, deck_z - deck_t]) cube([body_x1 - body_x0, depth - deck_y0 - deck_t / 2, deck_t]);
    translate([body_x0, depth - deck_t / 2, deck_z - deck_t / 2]) rotate([0, 90, 0])
      cylinder(d = deck_t, h = body_x1 - body_x0);
  }

module lane_rib(i)   // under the deck, mid-lane
  translate([bay_cx(i) - rib_t / 2, deck_y0, 0]) cube([rib_t, depth - deck_y0 - 2, deck_z - deck_t + eps]);

module strap_anchor(xc, yc, z0) {
  L  = 12;
  wy_ = strap_w + 4;
  h  = strap_h + 2;
  difference() {
    yz_extrude(xc - L / 2, L)
      polygon([[yc - wy_ / 2 - 2, z0 - eps], [yc + wy_ / 2 + 2, z0 - eps],
               [yc + wy_ / 2, z0 + h], [yc - wy_ / 2, z0 + h]]);
    translate([xc - L / 2 - 1, yc - strap_w / 2, z0 - 2 * eps]) cube([L + 2, strap_w, strap_h + 2 * eps]);
  }
}

// ---------------------------------------------------------------------
// Cut-outs
// ---------------------------------------------------------------------
module window_2d(grow = 0) {
  c  = 8;
  w  = win_w / 2 + grow;
  z0 = win_z0 - grow;
  z1 = win_z1 + grow;
  polygon([[-w, z0], [w, z0], [w, z1 - c], [w - c, z1], [-w + c, z1], [-w, z1 - c]]);
}

module window_cut(i)
  translate([bay_cx(i), 0, 0]) hull() {
    xz_extrude(-eps, eps)              window_2d(1);
    xz_extrude(1, panel_t - 1 + eps)   window_2d(0);
  }

module label_cut(i)
  translate([bay_cx(i) - label_w / 2, -eps, 5]) cube([label_w, label_depth + eps, label_h]);

module bay_number_cut(i)
  translate([bay_cx(i), 0, (win_z1 + panel_h) / 2])
    xz_extrude(-eps, 0.8 + eps)
      text(str(i + 1), size = num_size, font = font, halign = "center", valign = "center");

module rear_number_cut(i)
  translate([bay_cx(i), depth - 10, deck_z - 0.6])
    linear_extrude(1) rotate(180)
      text(str(i + 1), size = 7, font = font, halign = "center", valign = "center");

module ear_slots()
  for (sx = [(panel_w - hole_spacing) / 2, panel_w - (panel_w - hole_spacing) / 2], z = hole_z)
    translate([sx, 0, z]) xz_extrude(-eps, panel_t + 2 * eps)
      hull() for (dx = [-1, 1]) translate([dx * (slot_len - slot_d) / 2, 0]) circle(d = slot_d);

module floor_cuts() {
  // under the deck: one opening per half-lane, which also gives access to the joint bolts
  for (i = [0 : bays - 1], s = [-1, 1]) {
    x_in  = bay_cx(i) + s * (rib_t / 2 + 4);
    x_out = bay_cx(i) + s * (pitch / 2 - 6);
    translate([min(x_in, x_out), deck_y0 + 6, -eps]) cube([abs(x_out - x_in), depth - deck_y0 - 14, floor_t + 2 * eps]);
  }
  // plug zone vents
  for (i = [0 : bays - 1], dx = [-15, -5, 5, 15])
    translate([bay_cx(i) + dx - 2, ramp_b[0] + 6, -eps]) cube([4, deck_y0 - ramp_b[0] - 10, floor_t + 2 * eps]);
}

module joint_cuts(k) {
  xc = bound_x(k);
  for (p = joint_bolts) {
    translate([xc - joint_t - eps, p[0], p[1]]) rotate([0, 90, 0]) cylinder(d = bolt_d, h = 2 * joint_t + 2 * eps);
    translate([xc - joint_t - eps, p[0], p[1]]) rotate([0, 90, 0]) cylinder(d = head_d, h = head_depth + eps);
    translate([xc + joint_t - nut_depth, p[0], p[1]]) rotate([0, 90, 0])
      cylinder(d = nut_af / cos(30), h = nut_depth + eps, $fn = 6);
  }
}

// ---------------------------------------------------------------------
// The complete tray
// ---------------------------------------------------------------------
module tray() {
  union() {
    difference() {
      union() {
        front_panel();
        floor_plate();
        deck();
        side_wall(body_x0);
        side_wall(body_x1 - wall_t);
        for (k = [1 : bays - 1])
          if (len(search(k, split_after)) == 0) rib(bound_x(k), div_t);
        for (k = split_after) rib(bound_x(k), 2 * joint_t, panel_h, panel_t + 7);
        for (i = [0 : bays - 1]) lane_rib(i);
      }
      ear_slots();
      floor_cuts();
      for (i = [0 : bays - 1]) {
        window_cut(i);
        label_cut(i);
        bay_number_cut(i);
        rear_number_cut(i);
      }
      for (k = split_after) joint_cuts(k);
    }
    for (i = [0 : bays - 1]) {
      cradle(i);
      for (du = anchor_du) strap_anchor(bay_cx(i), deck_y0 + du, deck_z);
    }
  }
}

module slice(x0, x1, y1 = depth + 1)
  intersection() {
    tray();
    translate([x0, -1, -1]) cube([x1 - x0, y1 + 1, panel_h + 2]);
  }

// ---------------------------------------------------------------------
// Ghost devices, plugs and cables for the assembly view (not exported)
// ---------------------------------------------------------------------
module cable(pts, d)
  for (s = [0 : len(pts) - 2])
    hull() for (p = [pts[s], pts[s + 1]]) translate(p) sphere(d = d, $fn = 12);

// Illustration only: the real port order on the Mini's port edge may differ.
module ghost_device(i) {
  cx = bay_cx(i);
  ue = fit + dev_d;   // port face
  translate([cx, 0, 0]) to_world() {
    color("DimGray") translate([-dev_w / 2, fit, 0]) cube([dev_w, dev_d, dev_h]);
    color("DeepSkyBlue") translate([-14, 6, dev_h - 0.2]) cube([28, 28, 0.4]);   // screen
  }
  // [x, plug w, plug h, plug v0, plug length, cable d, bundle x, color]
  plugs = [
    [-13, 14, 12,  2,   30, 6.0, -9.5, "RoyalBlue"],  // Ethernet
    [  3, 15,  8,  3,   38, 7.5, -2.5, "Black"],      // HDMI
    [ 16,  8, 6.5, 2,   28, 4.0,  3.5, "Silver"],     // USB-C to target
    [ 16,  8, 6.5, 11,  28, 4.0,  7.5, "Red"]         // USB-C EXT (power)
  ];
  for (p = plugs) {
    vc = p[3] + p[2] / 2;
    ul = ue + p[4];
    zb = deck_z + strap_h + 2 + p[5] / 2;
    color(p[7]) translate([cx, 0, 0]) to_world()
      translate([p[0] - p[1] / 2, ue, p[3]]) cube([p[1], p[4], p[2]]);
    color(p[7]) cable([
      [cx + p[0], wy(ul - 2, vc), wz(ul - 2, vc)],
      [cx + p[0], wy(ul + 8, vc), wz(ul + 8, vc)],
      [cx + (p[0] + p[6]) / 2, deck_y0 + 6, zb + 2],
      [cx + p[6], deck_y0 + 16, zb],
      [cx + p[6], depth - 2, zb],
      [cx + p[6], depth + 30, zb - 30]
    ], p[5]);
  }
  for (du = anchor_du)
    color("LimeGreen") translate([0, deck_y0 + du - 6, 0]) xz_extrude(0, 12)
      difference() {
        translate([cx - 13.5, deck_z + 0.2]) square([27, 14.5]);
        translate([cx - 12,   deck_z + 1.4]) square([24, 12.1]);
      }
}

// ---------------------------------------------------------------------
// Part selector
// ---------------------------------------------------------------------
if (part == "left")        slice(cuts[0] - 1, cuts[1]);
else if (part == "center") slice(cuts[1], cuts[2]);
else if (part == "right")  slice(cuts[2], cuts[3] + 1);
else if (part == "none") { }
else if (part == "fit_test")
  slice(bay_cx(3) - pitch / 2, bay_cx(3) + pitch / 2, ramp_b[0] + 4);
else {
  color("SteelBlue") tray();
  if (show_devices) for (i = [0 : bays - 1]) ghost_device(i);
}

// =====================================================================
//  19" 1U rack tray for 7x JetKVM Mini  —  3D-printable, parametric
// ---------------------------------------------------------------------
//  * 7 snap-in bays. Each device lies display-up with its port edge to
//    the rear. A ledge on the front panel holds the front edge, and two
//    flex hooks hold the rear edge. A 1.2 mm floor recess stops it sliding.
//  * Front: window onto each device's front edge, recess for a 12 mm
//    label tape (hostname), and a bay number.
//  * Rear: one cable lane per bay, separated by dividers, with two
//    tunnel anchors for 12 mm hook-and-loop straps or zip ties, a rounded
//    bend edge, and a bay number on the floor for identifying cables.
//  * Splits into 3 parts (left / center / right). Each fits a 220x220 mm
//    bed. They bolt together with 12x M3x8 + M3 nuts.
//
//  Units: mm.  Origin = front-bottom-left corner of the front panel.
//  +X to the right (seen from the front), +Y toward the rear, +Z up.
//
//  Device size from JetKVM's published spec. Port and button layout from
//  reviews. Print part="fit_test" first.
//
//  Export:  openscad -D 'part="left"'   -o left.stl   jetkvm_mini_7x_1u.scad
//           (part = left | center | right | fit_test | assembly)
// =====================================================================

/* [What to render] */
part = "assembly"; // [assembly, left, center, right, fit_test]
show_devices = true; // ghost JetKVMs + plugs in the assembly view

/* [JetKVM Mini (public spec: 42 x 42 x 23 mm)] */
dev_w = 42;    // across the rack (X)
dev_d = 42;    // front-to-back (Y)
dev_h = 23;    // height (Z)
fit   = 0.3;   // clearance per side around the device

/* [Rack (EIA-310)] */
bays         = 7;
pitch        = 60;     // bay-to-bay spacing
panel_w      = 482.6;  // 19"
panel_h      = 43.6;   // 1U = 44.45, panel is made slightly shorter
panel_t      = 4;
hole_spacing = 465.1;  // rack-hole centers, left to right
hole_z       = [5.925, 37.675]; // 1U holes at 6.35 / 38.1, minus the 0.425 gap
slot_d       = 6.6;    // fits M6, 10-32 and 12-24 rack screws
slot_len     = 10;
body_w       = 442;    // tray width behind the panel (rails are 450 apart)
depth        = 160;    // overall depth, front face to rear edge

/* [Structure] */
floor_t      = 4;
recess       = 1.2;    // depth of the device pocket in the floor
wall_t       = 4;      // outer side walls
side_rear_h  = 24;     // outer side wall height at the rear
div_t        = 3;      // lane dividers
div_low      = 8;      // divider height beside the device (keeps side buttons reachable)
div_high     = 18;     // divider height in the cable lanes
split_after  = [2, 5]; // the panel is cut after bay 2 and after bay 5
joint_t      = 5;      // thickness of each half of a bolted joint wall

/* [Retention] */
hook_w         = 8;
hook_t0        = 2.0;  // hook thickness at the root
hook_t1        = 1.6;  // hook thickness at the top
hook_gap       = 1.5;  // free space for the hook to flex outward
hook_pit       = 3;    // hook root is sunk into the floor (longer = gentler flex)
nub            = 1.5;  // how far the hook reaches over the device's top edge
nub_flat       = 0.8;
hook_from_rear = 7;    // hook center, measured from the rear end of the pocket
ledge          = 1.5;  // front ledge reaching over the device's top edge

/* [Cable management] */
strap_w  = 13;         // tunnel for a 12 mm strap or a zip tie
strap_h  = 3;
anchor_y = [100, 135]; // positions of the strap anchors (Y)

/* [Labels] */
label_w     = 46;      // recess for 12 mm label tape
label_h     = 12.4;
label_depth = 0.6;
num_size    = 6;
font        = "Liberation Sans:style=Bold";

/* [Fasteners (joints)] */
bolt_d     = 3.4;
head_d     = 6.4;
head_depth = 2.5;
nut_af     = 5.7;      // M3 nut 5.5 across flats + clearance
nut_depth  = 2.6;

/* [Hidden] */
$fn = 40;
eps = 0.01;

// ---------------------------------------------------------------------
// Derived values
// ---------------------------------------------------------------------
bay0      = (panel_w - bays * pitch) / 2;
function bay_cx(i)  = bay0 + pitch * (i + 0.5);
function bound_x(k) = bay0 + pitch * k;

pocket_w  = dev_w + 2 * fit;
pocket_y0 = panel_t;
pocket_y1 = panel_t + dev_d + 2 * fit;
dev_z0    = floor_t - recess;
dev_z1    = dev_z0 + dev_h;

body_x0   = (panel_w - body_w) / 2;
body_x1   = body_x0 + body_w;

win_w     = dev_w - 4;
win_z0    = dev_z0 + 2;
win_z1    = dev_z1 - 2;

nub_z0    = dev_z1 + 0.2;
nub_top   = nub_z0 + nub_flat + 1.3 * nub;
hook_y    = pocket_y1 - hook_from_rear;

lane_lo_end   = pocket_y1 + 6;   // dividers start rising here ...
lane_hi_start = pocket_y1 + 22;  // ... and are at full height from here

cuts = concat([0], [for (k = split_after) bound_x(k)], [panel_w]);

// Bolts per joint, as [y, z]
joint_bolts = [
  [panel_t + 3.5, 10],
  [panel_t + 3.5, 36],
  [25,  floor_t + 4.5],
  [75,  12],
  [112, 12],
  [150, 12]
];

// ---------------------------------------------------------------------
// Helpers
// ---------------------------------------------------------------------
// Draw a 2D shape in the X/Z plane (2D x -> X, 2D y -> Z) and extrude it along +Y.
module xz_extrude(y0, t) translate([0, y0 + t, 0]) rotate([90, 0, 0]) linear_extrude(t) children();
// Draw a 2D shape in the Y/Z plane (2D x -> Y, 2D y -> Z) and extrude it along +X.
module yz_extrude(x0, t) translate([x0, 0, 0]) rotate([90, 0, 90]) linear_extrude(t) children();

// ---------------------------------------------------------------------
// Solid parts
// ---------------------------------------------------------------------
module front_panel()
  xz_extrude(0, panel_t) offset(r = 2) offset(delta = -2) square([panel_w, panel_h]);

module floor_plate()
  hull() {
    translate([body_x0, 0, 0]) cube([body_w, depth - floor_t / 2, floor_t]);
    translate([body_x0, depth - floor_t / 2, floor_t / 2])
      rotate([0, 90, 0]) cylinder(d = floor_t, h = body_w);   // rounded rear edge for cable bends
  }

module side_wall(x0)
  hull() {
    translate([x0, 0, 0])         cube([wall_t, panel_t + 10, panel_h]);
    translate([x0, depth - 6, 0]) cube([wall_t, 6, side_rear_h]);
  }

// Lane divider / joint wall: low beside the devices, high in the cable lanes
module rib(xc, t, low_h, front_full = false)
  translate([xc - t / 2, 0, 0]) {
    cube([t, lane_lo_end, floor_t + low_h]);
    hull() {
      translate([0, lane_lo_end - 1, 0]) cube([t, 1, floor_t + low_h]);
      translate([0, lane_hi_start, 0])   cube([t, depth - 2 - lane_hi_start, floor_t + div_high]);
    }
    if (front_full) cube([t, panel_t + 7, panel_h]);   // stiffens the panel joint
  }

module hook_2d()   // X = into the pocket from its edge, Y = Z
  polygon([
    [-hook_t0, floor_t - hook_pit],
    [0,        floor_t - hook_pit],
    [0,        nub_z0],
    [nub,      nub_z0],
    [nub,      nub_z0 + nub_flat],
    [0,        nub_top],
    [-hook_t1, nub_top]
  ]);

module hooks(i)
  for (m = [0, 1])
    translate([bay_cx(i), 0, 0]) mirror([m, 0, 0])
      translate([-pocket_w / 2, 0, 0]) xz_extrude(hook_y - hook_w / 2, hook_w) hook_2d();

module front_ledge(i)
  yz_extrude(bay_cx(i) - (pocket_w / 2 - 3), pocket_w - 6)
    polygon([
      [panel_t - eps,  nub_z0],
      [panel_t + ledge, nub_z0],
      [panel_t + ledge, nub_z0 + 0.6],
      [panel_t - eps,  nub_z0 + 0.6 + ledge * 1.2]
    ]);

module strap_anchor(xc, yc) {
  L  = 12;
  wy = strap_w + 4;
  h  = strap_h + 2;
  difference() {
    yz_extrude(xc - L / 2, L)
      polygon([
        [yc - wy / 2 - 2, floor_t - eps],
        [yc + wy / 2 + 2, floor_t - eps],
        [yc + wy / 2,     floor_t + h],
        [yc - wy / 2,     floor_t + h]
      ]);
    translate([xc - L / 2 - 1, yc - strap_w / 2, floor_t - 2 * eps])
      cube([L + 2, strap_w, strap_h + 2 * eps]);
  }
}

// ---------------------------------------------------------------------
// Cut-outs
// ---------------------------------------------------------------------
module window_2d(grow = 0) {
  c  = 4;                       // corner chamfers keep the top bridge short
  w  = win_w / 2 + grow;
  z0 = win_z0 - grow;
  z1 = win_z1 + grow;
  polygon([[-w, z0], [w, z0], [w, z1 - c], [w - c, z1], [-w + c, z1], [-w, z1 - c]]);
}

module window_cut(i)
  translate([bay_cx(i), 0, 0]) hull() {
    xz_extrude(-eps, eps)        window_2d(1);   // 1 mm bevel on the front face
    xz_extrude(1, panel_t - 1 + eps) window_2d(0);
  }

module label_cut(i)
  translate([bay_cx(i) - label_w / 2, -eps, panel_h - 3.4 - label_h])
    cube([label_w, label_depth + eps, label_h]);

module bay_number_cut(i)
  translate([bay_cx(i) - (win_w / 2 + 6), 0, (win_z0 + win_z1) / 2])
    xz_extrude(-eps, 0.8 + eps)
      text(str(i + 1), size = num_size, font = font, halign = "center", valign = "center");

module rear_number_cut(i)   // reads correctly when you stand behind the rack
  translate([bay_cx(i), depth - 10, floor_t - 0.6])
    linear_extrude(1) rotate(180)
      text(str(i + 1), size = 7, font = font, halign = "center", valign = "center");

module ear_slots()
  for (sx = [(panel_w - hole_spacing) / 2, panel_w - (panel_w - hole_spacing) / 2], z = hole_z)
    translate([sx, 0, z]) xz_extrude(-eps, panel_t + 2 * eps)
      hull() for (dx = [-1, 1]) translate([dx * (slot_len - slot_d) / 2, 0]) circle(d = slot_d);

module pocket_cut(i) {
  // locating recess
  translate([bay_cx(i) - pocket_w / 2, pocket_y0, dev_z0])
    cube([pocket_w, pocket_y1 - pocket_y0, recess + 1]);
  // ventilation slots
  for (dx = [-13.5, -4.5, 4.5, 13.5])
    translate([bay_cx(i) + dx - 1.5, pocket_y0 + 8, -eps])
      cube([3, dev_d - 16, floor_t + 1]);
  // sunk pits so the hooks flex from deeper down
  for (m = [0, 1])
    translate([bay_cx(i), 0, 0]) mirror([m, 0, 0])
      translate([-pocket_w / 2 - hook_t0 - hook_gap, hook_y - hook_w / 2 - 1, floor_t - hook_pit])
        cube([hook_t0 + hook_gap + 1, hook_w + 2, hook_pit + 1]);
}

module joint_cuts(k) {
  xc = bound_x(k);
  for (p = joint_bolts) {
    translate([xc - joint_t - eps, p[0], p[1]]) rotate([0, 90, 0])
      cylinder(d = bolt_d, h = 2 * joint_t + 2 * eps);
    // socket head counterbore (left part)
    translate([xc - joint_t - eps, p[0], p[1]]) rotate([0, 90, 0])
      cylinder(d = head_d, h = head_depth + eps);
    // hex nut trap, point up so it prints without support (right part)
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
        side_wall(body_x0);
        side_wall(body_x1 - wall_t);
        for (k = [1 : bays - 1])
          if (len(search(k, split_after)) == 0) rib(bound_x(k), div_t, div_low);
        for (k = split_after) rib(bound_x(k), 2 * joint_t, 9, true);
      }
      ear_slots();
      for (i = [0 : bays - 1]) {
        window_cut(i);
        label_cut(i);
        bay_number_cut(i);
        rear_number_cut(i);
        pocket_cut(i);
      }
      for (k = split_after) joint_cuts(k);
    }
    for (i = [0 : bays - 1]) {
      hooks(i);
      front_ledge(i);
      for (y = anchor_y) strap_anchor(bay_cx(i), y);
    }
  }
}

module slice(x0, x1, y1 = depth + 1)
  intersection() {
    tray();
    translate([x0, -1, -1]) cube([x1 - x0, y1 + 1, panel_h + 2]);
  }

// ---------------------------------------------------------------------
// Ghost devices for the assembly view (not exported)
// ---------------------------------------------------------------------
module cable(pts, d)
  for (s = [0 : len(pts) - 2])
    hull() for (p = [pts[s], pts[s + 1]]) translate(p) sphere(d = d, $fn = 12);

// Illustration only: the real port order on the Mini's rear edge may differ.
module ghost_device(i) {
  cx = bay_cx(i);
  y0 = pocket_y0 + fit;
  ye = y0 + dev_d;            // rear face of the device
  color("DimGray", 0.9) translate([cx - dev_w / 2, y0, dev_z0]) cube([dev_w, dev_d, dev_h]);
  color("Black") translate([cx - 14, y0 + 6, dev_z1 - 0.2]) cube([28, 28, 0.4]);   // display
  // [x, plug w, plug h, plug z, plug length, cable d, bundle x, color]
  plugs = [
    [-13,  14,  12, dev_z0 + 4,  30, 6.0, -9.5, "RoyalBlue"],  // Ethernet
    [  3,  15,   8, dev_z0 + 5,  38, 7.5, -2.5, "Black"],      // HDMI
    [ 16,   8, 6.5, dev_z0 + 3,  28, 4.0,  3.5, "Silver"],     // USB-C to target
    [ 16,   8, 6.5, dev_z0 + 12, 28, 4.0,  7.5, "Red"]         // USB-C EXT (power)
  ];
  for (p = plugs) {
    zc = p[3] + p[2] / 2;
    zb = floor_t + strap_h + 2 + p[5] / 2;     // resting on the strap anchors
    color(p[7]) translate([cx + p[0] - p[1] / 2, ye, p[3]]) cube([p[1], p[4], p[2]]);
    color(p[7]) cable([
      [cx + p[0],  ye + p[4] - 2,     zc],
      [cx + p[6],  anchor_y[0] - 14,  zb],
      [cx + p[6],  depth - 2,         zb],
      [cx + p[6],  depth + 30,        zb - 30]
    ], p[5]);
  }
  // hook-and-loop straps through the anchors, around each bundle
  for (y = anchor_y)
    color("LimeGreen") translate([0, y - 6, 0]) xz_extrude(0, 12)
      difference() {
        translate([cx - 13.5, floor_t + 0.2]) square([27, 14.5]);
        translate([cx - 12,   floor_t + 1.4]) square([24, 12.1]);
      }
}

// ---------------------------------------------------------------------
// Part selector
// ---------------------------------------------------------------------
if (part == "left")        slice(cuts[0] - 1, cuts[1]);
else if (part == "center") slice(cuts[1], cuts[2]);
else if (part == "right")  slice(cuts[2], cuts[3] + 1);
else if (part == "fit_test")
  slice(bay_cx(3) - pitch / 2, bay_cx(3) + pitch / 2, pocket_y1 + 14);
else {
  color("SteelBlue") tray();
  if (show_devices) for (i = [0 : bays - 1]) ghost_device(i);
}

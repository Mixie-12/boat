# 19" 1U rack mount for 7x JetKVM Mini

A 3D-printable 1U tray that holds **seven JetKVM Mini** units with every bay's cables routed and strapped. The OpenSCAD source is parametric. Ready-to-print STLs are in [`stl/`](stl/).

![Front, with ghost devices and cables](images/assembly_front.png)
![Rear cable lanes](images/assembly_rear.png)

## What you get

| | |
|---|---|
| Size | 482.6 mm (19") wide, 43.6 mm tall (1U), 160 mm deep behind the rack rail |
| Bays | 7, on a 60 mm pitch. Each device lies display-up with its port edge facing the rear |
| Retention | Tool-free snap-in. A front ledge holds the front edge, two flex hooks hold the rear edge, and a 1.2 mm floor recess stops sliding |
| Front | Per bay: a window onto the device's front edge, a recess for **12 mm label tape** (hostname), and a bay number |
| Cabling | One cable lane per bay, separated by dividers. Each lane has **two strap anchors** (tunnels for 12 mm hook-and-loop straps or zip ties), a rounded rear edge for the bend, and the bay number molded into the floor so you can tell cables apart from behind the rack |
| Cooling | Vent slots under every device. The top is open |
| Printing | 3 parts (left / center / right). The largest is **180 × 160 × 43.6 mm**, so it fits any bed of 200 × 200 mm or more. No supports needed |
| Joining | 12× M3 bolts + nuts, through bolted joint walls between the parts |

![Empty bay: front ledge, rear snap hooks, recess and vents](images/detail_bay_empty.png)

## Files

| File | What it is |
|---|---|
| `jetkvm_mini_7x_1u.scad` | Parametric source (OpenSCAD 2021.01 or newer) |
| `stl/fit_test.stl` | **Print this first.** One bay, about 20 cm³. Use it to check the fit before printing the full set |
| `stl/left.stl` | Ears + bays 1–2 |
| `stl/center.stl` | Bays 3–5 |
| `stl/right.stl` | Bays 6–7 + ear |
| `images/` | Renders |

## Bill of materials

| Qty | Item |
|---|---|
| 1 each | `left`, `center`, `right` (printed) |
| 12 | M3×8 socket head screws (DIN 912). M3×10 also works but sticks out 2.5 mm into the lane |
| 12 | M3 hex nuts (DIN 934) |
| 4 | Rack screws + cage nuts (M6, 10-32 or 12-24; the slots are 6.6 × 10 mm) |
| 14 | Hook-and-loop cable straps, 12 mm wide, about 150–200 mm long (2 per bay) |
| 7 | Patch cables (Ethernet), plus the HDMI and USB-C cables for each target |

## Printing

* **Material:** PETG or ASA. The snap hooks flex about 1.2 mm, and rack enclosures run warm. PLA will work but softens at around 55 °C, and its hooks are more likely to crack.
* **Orientation:** as exported, floor on the bed. The front panel prints as a vertical wall.
* **Settings:** 0.2 mm layers, 4 perimeters, 20–25 % infill, no supports. Use a brim if your material tends to warp (ASA).
* **Material use (estimate, not from a slicer):** about 440 cm³ solid volume, roughly 400–450 g PETG for all three parts.
* Every overhang is self-supporting: the window tops have chamfered corners, the nut traps print point-up, and the anchor roofs bridge 13 mm.

## Assembly

1. **Fit test.** Print `fit_test.stl` and snap a JetKVM Mini in (step 5). It should sit in the recess with no rattle, and both rear hooks should click over its top edge. If it doesn't fit, adjust `fit`, `nub` or the `dev_*` values in the `.scad` and regenerate.
2. **Nuts.** Press an M3 nut into each hex trap. The traps are on the **center** part's left joint wall and the **right** part's joint wall.
3. **Join.** Stand all three parts face-down on a flat table so the front faces line up, then fit 6 bolts per joint. Insert each bolt from the counterbored side, which faces bay 2 or bay 5. Tighten until snug; don't crush the plastic.
4. **Rack.** Mount the tray with 4 rack screws. Loaded with devices and cables it's roughly 1 kg, so the front ears alone are enough in a 2- or 4-post rack.
5. **Insert a JetKVM Mini.** Display up, ports to the rear. Tilt the rear up, slide the front edge under the ledge behind the front panel, then press the rear down until both hooks click.
   **To remove it,** push the two rear hooks outward (fingernail or a small flat screwdriver) and lift the rear.
6. **Label.** Stick a 12 mm label tape with the hostname into the recess above each window.

## Cabling

![Rear lanes with straps](images/detail_rear_lanes.png)

Each bay has its own lane, as wide as the bay. Per bay:

| Port on the Mini | Goes to |
|---|---|
| Ethernet (RJ45) | Your switch |
| HDMI in | Video output of the target machine |
| USB-C (host, monitor icon) | USB port of the target machine (keyboard, mouse, virtual media) |
| USB-C EXT (lightning icon) | Optional 5 V power (see below) |

1. Plug the cables in **before** strapping. There's about 43 mm from the device's rear face to the first anchor, so straight plugs with overmolds up to about 40 mm long fit. Right-angle plugs aren't needed.
2. Run the cables straight back in the bay's lane. Thread one strap through each of the two tunnel anchors and wrap it around the bundle. Leave about 1 cm of slack between plug and first anchor so the ports never carry strain.
3. The cables leave over the rounded rear edge. The bay number molded into the floor there reads correctly from behind the rack. Mark the far end of each cable with the same number.
4. Strapped bundles sit about 15 mm above the floor, well inside the 1U envelope, so equipment directly above isn't touched.

**Power.** The Mini draws 5 V at up to 500 mA, so all seven together need at most 17.5 W. Reviews say many hosts can power it through the host USB-C port alone, which means one cable fewer. Otherwise feed the EXT port from a multi-port USB charger of at least 30 W, routed through the same lane.

## Customizing

Open the `.scad` in OpenSCAD and use the Customizer, or pass `-D name=value` on the command line. The most useful parameters:

| Parameter | Default | Meaning |
|---|---|---|
| `dev_w`, `dev_d`, `dev_h` | 42, 42, 23 | Device size |
| `fit` | 0.3 | Clearance per side |
| `nub` | 1.5 | How far the hooks reach over the device's top edge |
| `hook_from_rear` | 7 | Hook position. Move it if a side button sits there |
| `bays`, `pitch` | 7, 60 | Number of bays and their spacing |
| `depth` | 160 | Tray depth |
| `anchor_y` | [100, 135] | Strap anchor positions |
| `split_after` | [2, 5] | Where the parts are cut. Keep each part narrower than your bed |

Regenerate the STLs:

```sh
for p in fit_test left center right; do
  openscad -D "part=\"$p\"" -o stl/$p.stl jetkvm_mini_7x_1u.scad
done
```

## Design notes and assumptions

* **Device geometry.** The model uses JetKVM's published size, **42 × 42 × 23 mm**. It also follows reviews and the docs, which put the Ethernet, HDMI and both USB-C ports on one edge and the 240×240 display on the large face. I couldn't download JetKVM's official STEP model while building this, so print the fit test first. If you have the STEP file, compare it against `dev_*`.
* **The display faces up, so it isn't visible when the tray is racked.** This can't be avoided in 1U. The display face is 42 mm across, and a 1U slot is only 44.45 mm tall, which leaves no room for the floor and walls if the device stood upright.
* **Buttons and front edge.** The dividers beside each device are only 8 mm tall, and the hooks occupy just the rear 11 mm of each side. That keeps side buttons reachable. The front window exposes most of the device's front edge.
* The Mini W (Wi-Fi model) has the same rear layout minus the RJ45 port. It should fit the same bays, but its dimensions weren't confirmed separately, so use the fit test.

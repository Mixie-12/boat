# 19" 2U rack mount for 7x JetKVM Mini, screens visible

A 3D-printable 2U tray that holds **seven JetKVM Mini** units with **every screen visible from the front**, and with each bay's cables routed and strapped. The OpenSCAD source is parametric. Ready-to-print STLs are in [`stl/`](stl/).

![Front](images/front.png)
![Screens through the front windows](images/front_closeup.png)

## Why 2U and tilted

The Mini's screen covers its 42 × 42 mm face, and the ports sit on an edge next to that face. Facing the screen straight forward would point the ports into the unit above, and a 1U slot is only 44.45 mm tall. So each Mini sits in a V-shaped cradle **tilted back 45°**:

* the screen faces up and forward through a 40 × 53 mm window in the front panel. You can read it from straight ahead and when looking down at the rack. It's the same as on a desk with the cables facing away from you.
* the ports face up and back, so the cables only bend 45° to lie on a raised rear cable deck.
* gravity holds each Mini in its V. The snap hooks only stop it being pulled out.

![Side cutaway](images/side_cutaway.png)

## What you get

| | |
|---|---|
| Size | 482.6 mm (19") wide, 88.1 mm tall (2U), 160 mm deep behind the rack rail |
| Bays | 7 on a 60 mm pitch, each with a front window, a 12 mm label-tape recess (hostname) and a bay number |
| Retention | Tool-free snap-in. A ledge on the cradle lip holds the screen edge, two flex hooks hold the port end, and a 1.2 mm recess stops sliding |
| Cabling | A raised cable deck at 60 mm, one lane per bay separated by dividers. Each lane has **two strap anchors** (tunnels for 12 mm hook-and-loop straps or zip ties), and the bay number is molded into the rear edge |
| Cooling | Vent slots under every device, open top, open cradle sides |
| Printing | 3 parts (left / center / right). The largest is **180 × 160 × 88 mm**, so it fits any bed of 220 × 220 mm or more. No supports: every overhang is 45° or less and the deck bridges are at most 27 mm |
| Joining | 14× M3 bolts + nuts, through bolted joint walls between the parts |

![Rear: cable deck and lanes](images/rear.png)

## Files

| File | What it is |
|---|---|
| `jetkvm_mini_7x_2u.scad` | Parametric source (OpenSCAD 2021.01 or newer) |
| `stl/fit_test.stl` | **Print this first.** One bay: front panel section and cradle, about 45 g |
| `stl/left.stl` | Ears + bays 1–2 |
| `stl/center.stl` | Bays 3–5 |
| `stl/right.stl` | Bays 6–7 + ear |
| `images/` | Renders. The devices, plugs and cables are drawn in for illustration only |

## Bill of materials

| Qty | Item |
|---|---|
| 1 each | `left`, `center`, `right` (printed) |
| 14 | M3×8 socket head screws (DIN 912) |
| 14 | M3 hex nuts (DIN 934) |
| 4 | Rack screws + cage nuts (M6, 10-32 or 12-24). Each ear has 4 slots, 6.6 × 10 mm, so you can use 8 |
| 14 | Hook-and-loop cable straps, 12 mm wide, about 150–200 mm long (2 per bay) |

## Printing

* **Material:** PETG or ASA. The hooks flex about 1.2 mm, and racks run warm. PLA softens at around 55 °C.
* **Orientation:** as exported, floor on the bed.
* **Settings:** 0.2 mm layers, 4 perimeters, 15–20 % infill, no supports. Use a brim for ASA.
* **Material use (estimate from the solid volume, not from a slicer):** about 760 cm³ solid, roughly 0.8–0.9 kg PETG for all three parts.

## Assembly

1. **Fit test.** Print `fit_test.stl` and snap a Mini in (step 5). It should drop into the V with no rattle, and both hooks should click over the top edge at the port end. If it doesn't fit, adjust `fit`, `nub` or the `dev_*` values in the `.scad` and regenerate.
2. **Nuts.** Press an M3 nut into each hex trap. The traps are on the **center** part's left joint wall and the **right** part's joint wall.
3. **Join.** Stand the three parts face-down on a flat table so the fronts line up, then fit 7 bolts per joint. Insert each bolt from the counterbored side, which faces bay 2 or bay 5. Reach the two bolts under the deck through the openings in the floor.
4. **Rack.** Mount with at least 4 rack screws. With devices and cables it's roughly 1.5 kg.
5. **Insert a JetKVM Mini** from above, screen facing you and ports up and back. Drop the screen edge (opposite the ports) into the bottom of the V, under the ledge on the lip. Then press the port end down onto the ramp until both hooks click.
   **To remove it,** push the two hooks outward and tip the port end up. Devices go in and out from above, so you need space above the tray or have to slide it out of the rack.
6. **Label.** Stick a 12 mm label tape with the hostname into the recess below each window.

## Cabling

| Port on the Mini | Goes to |
|---|---|
| Ethernet (RJ45) | Your switch |
| HDMI in | Video output of the target machine |
| USB-C (host, monitor icon) | USB port of the target machine |
| USB-C EXT (lightning icon) | Optional 5 V power (see below) |

1. Plug in while the tray is accessible. You plug in downward at 45°, which pushes the Mini deeper into its cradle. Straight plugs up to about 40 mm long fit under the 2U ceiling.
2. Let each cable curve back onto the deck in its own lane. Thread one strap through each of the two anchors and wrap it around the bundle. Leave a little slack between plug and first anchor so the ports never carry strain.
3. The cables leave the rear of the deck at about 65 mm height. The bay number molded into the rear edge reads correctly from behind the rack. Mark the far end of each cable with it.

**Power.** The Mini draws 5 V at up to 500 mA, so all seven together need at most 17.5 W. Reviews say many hosts can power it through the host USB-C port alone. Otherwise feed the EXT port from a multi-port USB charger of at least 30 W, routed through the same lane.

## Customizing

Open the `.scad` in OpenSCAD and use the Customizer, or pass `-D name=value`. The most useful parameters:

| Parameter | Default | Meaning |
|---|---|---|
| `tilt` | 45 | Screen angle from horizontal. 45 is the most that fits 2U with cables and keeps every overhang printable. Lower values make cabling easier but show the screen at a flatter angle |
| `dev_w`, `dev_d`, `dev_h` | 42, 42, 23 | Device size |
| `fit` | 0.3 | Clearance per side |
| `nub` | 1.5 | How far the hooks reach over the device's top edge |
| `win_w`, `win_z0`, `win_z1` | 40, 22, 75 | Front window per bay |
| `deck_z` | 60 | Height of the cable deck |
| `bays`, `pitch` | 7, 60 | Number of bays and their spacing |
| `split_after` | [2, 5] | Where the parts are cut. Keep each part narrower than your bed |

Regenerate the STLs:

```sh
for p in fit_test left center right; do
  openscad -D "part=\"$p\"" -o stl/$p.stl jetkvm_mini_7x_2u.scad
done
```

![Fit test from behind: cradle, hooks and lip](images/fit_test_rear.png)

## Design notes and assumptions

* **Device geometry.** The model uses JetKVM's published size, **42 × 42 × 23 mm**. It also follows reviews and the docs, which put the Ethernet, HDMI and both USB-C ports on one edge and the 240×240 screen on the large face. I couldn't download JetKVM's official STEP model while building this, so print the fit test first.
* **Screen orientation.** The cradle holds the Mini as it would sit on a desk with its cables facing away from you. I couldn't confirm which way the UI is drawn relative to the ports, so check that the screen reads upright with the fit test.
* **Side buttons stay reachable.** The device's sides are open apart from the hooks at the port end.
* The Mini W (Wi-Fi model) has the same port layout minus the RJ45 port. It should fit the same bays, but its dimensions weren't confirmed separately, so use the fit test.

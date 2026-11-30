// Nusfjord Big Box insert: deck tray (print 1, plus the label inlay), and
// an optional lid. The tray sits across the deck end of the box
// (layout.scad), and the player boards and rulebook rest on its rim.
//
// Optional lid: it drops into a recess at the top of the tray, flush with
// the rim, so the boards still lie flat on it. It rests on the tops of the
// dividers. The lid is a honeycomb, after the patterned lids of the
// Boardgame Insert Toolkit, with a solid panel in the middle that carries
// the traced Nusfjord logo as a flush inlay in a second filament. To lift
// the lid, push it up from below through the finger dip at either end.
// Without the lid, the tray works as before.
//
// Each deck stands on its long edge in its own slot. The slot floors are
// raised so the card tops sit just under the rim. A U-shaped finger dip
// crosses every slot at the middle of the card length.
//
// The deck names are a flush inlay on the slot floors, printed in a second
// filament: load the tray and labels STLs together as one object with
// two parts in Bambu Studio.
//
// Sized for sleeved cards (Gamegenic Prime Mini European sleeves). The
// slots fill the full width: the space left after the minimum end walls is
// shared among the slots in proportion to their width.
//
//   part = "tray" | "labels" | "assembly" | "lid" | "lid_logo" | "with_lid"
//   "lid" and "lid_logo" come out in print position: top face down, so the
//   logo is the first layers. Load them together as one object with two
//   parts, like the tray and labels.

part    = "assembly";

/* [Footprint, from layout.scad] */
tray_l  = 78;        // along the card length (box length)
tray_w  = 216;       // across the box width
tray_h  = 52.3;      // up to the elder boards, level with the medium boards

/* [Cards, from MEASUREMENTS.md] */
bare_t    = 15 / 45;           // measured: 45 cards = 15 mm
sleeve_add_t = 0.2;            // Gamegenic Prime, two layers of 100 micron film
card_w    = 46;                // sleeve height, standing
card_l    = 71;                // sleeve length
card_t    = bare_t + sleeve_add_t;
card_clear = 1.0;              // at each short edge of the cards
slot_play = 1.5;               // added to each deck thickness
headroom  = 0.6;               // card tops below the lid

/* [Decks, in card number order] */
deck_names  = ["Herring", "Mackerel", "Codfish", "Plaice",
               "Salmon",  "Trout",    "Besøkende", "Elders"];
deck_counts = [44, 44, 44, 44, 44, 44, 45, 25];

/* [Walls] */
div_t     = 1.6;
end_wall  = 2.5;               // walls at the two ends of the row of slots,
                               // as thick as the card-end walls
bottom_chamfer = 0.4;
corner_r  = 3;

/* [Finger dip] */
dip_w     = 36;
dip_depth_frac = 0.5;          // of the card height, from the card tops
fillet_r  = 4;

/* [Labels] */
label_font  = "Luminari";
label_size  = 8;
label_bold  = 0.3;
inlay_depth = 0.4;

/* [Optional lid] */
lid_t     = 2.0;     // lid thickness
lid_recess = lid_t + 0.05;   // recess depth: the lid sits just under the rim,
                     // so the boards rest on the rim. Not exactly lid_t: then
                     // the recess floor meets a corner of the finger dip
                     // curve and leaves non-manifold edges
lid_rim   = 1.2;     // wall around the lid recess
lid_clear = 0.25;    // gap around the lid in the recess
lid_frame = 3;       // solid border around the honeycomb
top_bevel = 0.3;     // 45 deg bevel on the top edge, printed on the plate
hex_r     = 2.5;     // honeycomb hole: half the distance across the flats
hex_web   = 1.2;     // bars between the holes, 3 lines of a 0.4 mm nozzle
logo_svg  = "logo/nusfjord_logo.svg";
logo_aspect = 281.26 / 1491.48;   // height / width of the traced logo
logo_w    = 140;     // logo length, along the lid
logo_pad  = 4;       // solid panel around the logo
logo_depth = 0.4;    // logo inlay depth
// Snap bumps, after the detents of the Boardgame Insert Toolkit: short
// rounded ridges on the two long walls of the recess catch in grooves in
// the lid edges. The thin rim flexes out as the lid passes the ridges.
snap_r    = 0.8;     // ridge radius
snap_out  = 0.5;     // how far a ridge stands out from the recess wall
snap_len  = 10;      // ridge length, along the wall
snap_clear = 0.1;    // gap around a ridge in its groove, when closed
snap_at   = [0.25, 0.75];   // ridge positions, as a share of the tray width

$fn = 48;

// ---------- derived ----------
n        = len(deck_counts);
slot_l   = card_l + 2 * card_clear;
end_x    = (tray_l - slot_l) / 2;                  // wall at each card end
// minimum slot: the deck plus play
function base_w(i) = deck_counts[i] * card_t + slot_play;
function sum_base(i) = i <= 0 ? 0 : base_w(i - 1) + sum_base(i - 1);
// widen every slot by the same factor, so the row fills the tray
room     = tray_w - 2 * end_wall - (n - 1) * div_t;
grow     = room / sum_base(n);
function slot_w(i) = base_w(i) * grow;
function sum_w(i) = i <= 0 ? 0 : slot_w(i - 1) + sum_w(i - 1);
function slot_y(i) = end_wall + sum_w(i) + i * div_t;
card_top = tray_h - lid_recess - headroom;              // under the lid
floor_z  = card_top - card_w;                      // raised slot floor
dip_bottom = card_top - card_w * dip_depth_frac;

echo(str("Deck tray: ", tray_l, " x ", tray_w, " x ", tray_h, " mm, slots widened by ",
         (grow - 1) * 100, " %"));
for (i = [0 : n - 1])
    echo(str("  ", deck_names[i], ": ", slot_l, " x ", slot_w(i), " mm slot, play ",
             slot_w(i) - deck_counts[i] * card_t, " mm"));
echo(str("Card-end walls: ", end_x, " mm, raised floor: ", floor_z, " mm"));

// ---------- helpers ----------
module rounded_rect(s, r) {
    translate([r, r]) offset(r = r) square([s[0] - 2 * r, s[1] - 2 * r]);
}

module block(s) {
    hull() {
        translate([bottom_chamfer, bottom_chamfer, 0])
            linear_extrude(0.01)
                rounded_rect([s[0] - 2 * bottom_chamfer, s[1] - 2 * bottom_chamfer],
                             corner_r - bottom_chamfer);
        translate([0, 0, bottom_chamfer])
            linear_extrude(s[2] - bottom_chamfer)
                rounded_rect([s[0], s[1]], corner_r);
    }
}

// U dip in the XZ plane, centered on the card length, cut across all of Y
module finger_dip() {
    cx = tray_l / 2;
    translate([0, tray_w + 1, 0]) rotate([90, 0, 0])
        linear_extrude(tray_w + 2)
            offset(r = -fillet_r) offset(delta = fillet_r)
                union() {
                    hull() {
                        translate([cx, dip_bottom + dip_w / 2]) circle(d = dip_w);
                        translate([cx - dip_w / 2, tray_h + 5]) square([dip_w, 1]);
                    }
                    translate([-10, tray_h]) square([tray_l + 20, 20]);
                }
}

// one deck name, thickened so a 0.4 mm nozzle prints every stroke
module label_shape(i) {
    $fn = 12;
    offset(r = label_bold)
        text(deck_names[i], size = min(label_size, slot_w(i) - 3),
             halign = "center", valign = "center", font = label_font);
}

// label inlay, flush with the slot floors; extra > 0 cuts a clean pocket
module labels(extra = 0) {
    for (i = [0 : n - 1])
        translate([tray_l / 2, slot_y(i) + slot_w(i) / 2, floor_z - inlay_depth])
            linear_extrude(inlay_depth + extra) label_shape(i);
}

// ---------- tray ----------
module tray() {
    difference() {
        block([tray_l, tray_w, tray_h]);
        // deck slots
        for (i = [0 : n - 1])
            translate([end_x, slot_y(i), floor_z])
                cube([slot_l, slot_w(i), tray_h]);
        finger_dip();
        labels(0.01);
        // lid recess. It also lowers the dividers, so the lid rests on them.
        translate([lid_rim, lid_rim, tray_h - lid_recess])
            linear_extrude(lid_recess + 1)
                rounded_rect([tray_l - 2 * lid_rim, tray_w - 2 * lid_rim], corner_r - lid_rim);
    }
    snaps();
}

// ---------- snap bumps ----------
// a short ridge with round ends, lying along y, centered on the origin
module snap_ridge(r) {
    hull()
        for (y = [-1, 1] * (snap_len / 2 - snap_r))
            translate([0, y, 0]) sphere(r = r, $fn = 24);
}

// ridge centers in tray coordinates: x on each long wall, the height of
// the middle of the closed lid
snap_x  = lid_rim + snap_out - snap_r;
snap_z  = tray_h - lid_recess + lid_t / 2;
snap_centers = [for (f = snap_at, x = [snap_x, tray_l - snap_x]) [x, tray_w * f, snap_z]];

module snaps() {
    for (c = snap_centers) translate(c) snap_ridge(snap_r);
}

// ---------- optional lid ----------
// built in its place in use: bottom at z = 0, top at z = lid_t
lid_in   = lid_rim + lid_clear;
lid_size = [tray_l - 2 * lid_in, tray_w - 2 * lid_in];
lid_cr   = corner_r - lid_in;
logo_h   = logo_w * logo_aspect;
panel    = [logo_h + 2 * logo_pad, logo_w + 2 * logo_pad];   // logo along y
panel_0  = (lid_size - panel) / 2;
hex_p    = 2 * hex_r + hex_web;                    // hole to hole
hex_R    = hex_r / cos(30);                        // center to a point

echo(str("Lid: ", lid_size[0], " x ", lid_size[1], " x ", lid_t, " mm, logo ",
         logo_w, " x ", logo_h, " mm, panel ", panel[0], " x ", panel[1], " mm"));

// a hole is kept only when all of it lies in the honeycomb area, with at
// least one web of material to the frame and to the logo panel. A hole
// reaches hex_R across the lid and hex_r along it.
function hole_ok(c) =
    c[0] - hex_R >= lid_frame && c[0] + hex_R <= lid_size[0] - lid_frame &&
    c[1] - hex_r >= lid_frame && c[1] + hex_r <= lid_size[1] - lid_frame &&
    (c[0] + hex_R <= panel_0[0] - hex_web || c[0] - hex_R >= panel_0[0] + panel[0] + hex_web ||
     c[1] + hex_r <= panel_0[1] - hex_web || c[1] - hex_r >= panel_0[1] + panel[1] + hex_web);

// centers on a grid centered on the lid. Rows run along the lid (y); every
// other row shifts by half a step, the same on both sides of the center.
hex_centers = [for (j = [-12 : 12], i = [-25 : 25])
                   let (c = [lid_size[0] / 2 + j * hex_p * sqrt(3) / 2,
                             lid_size[1] / 2 + (i + (abs(j) % 2) / 2) * hex_p])
                   if (hole_ok(c)) c];
echo(str("Lid honeycomb: ", len(hex_centers), " holes"));

module lid_outline(i = 0) {
    translate([i, i]) rounded_rect(lid_size - [2 * i, 2 * i], lid_cr - i);
}

module logo_shape() {
    translate(lid_size / 2) rotate(90)
        resize([logo_w, 0], auto = true) import(logo_svg, center = true);
}

module lid() {
    difference() {
        hull() {
            linear_extrude(lid_t - top_bevel) lid_outline();
            linear_extrude(lid_t) lid_outline(top_bevel);
        }
        for (c = hex_centers)
            translate([c[0], c[1], -1]) cylinder(r = hex_R, h = lid_t + 2, $fn = 6);
        translate([0, 0, lid_t - logo_depth]) linear_extrude(1) logo_shape();
        // grooves for the snap ridges
        for (c = snap_centers)
            translate([c[0] - lid_in, c[1] - lid_in, lid_t / 2])
                snap_ridge(snap_r + snap_clear);
    }
}

echo(str("Snaps: ", len(snap_centers), " ridges, lid passes them by flexing ",
         snap_out - lid_clear, " mm, groove depth in the lid edge ",
         snap_x + snap_r + snap_clear - lid_in, " mm"));

module lid_logo() {
    translate([0, 0, lid_t - logo_depth]) linear_extrude(logo_depth) logo_shape();
}

// print position: turned over, top face on the plate
module print_pos() { translate([0, lid_size[1], lid_t]) rotate([180, 0, 0]) children(); }

// ---------- output ----------
// uniquely named parts, for assembly.scad
module deck_tray_part()  { tray(); }
module deck_labels_part() { labels(); }
module deck_lid_part()  { lid(); }        // in use position

if (part == "tray") tray();
else if (part == "labels") labels();
else if (part == "lid") print_pos() lid();
else if (part == "lid_logo") print_pos() lid_logo();
else if (part == "with_lid") {
    color("burlywood") tray();
    color("white") labels();
    translate([lid_in, lid_in, tray_h - lid_recess + 0.01]) {
        color("burlywood") lid();
        color("white") lid_logo();
    }
}
else {
    color("burlywood") tray();
    color("white") labels();
}

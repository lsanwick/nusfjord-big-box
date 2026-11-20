// Nusfjord Big Box insert: deck tray (print 1, plus the label inlay).
// Lidless. The tray sits across the deck end of the box (layout.scad), and
// the player boards and rulebook rest on its rim and hold the decks in.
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
//   part = "tray" | "labels" | "assembly"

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
headroom  = 0.6;               // card tops below the rim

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
floor_z  = tray_h - headroom - card_w;             // raised slot floor
dip_bottom = tray_h - headroom - card_w * dip_depth_frac;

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
    }
}

// ---------- output ----------
// uniquely named parts, for assembly.scad
module deck_tray_part()  { tray(); }
module deck_labels_part() { labels(); }

if (part == "tray") tray();
else if (part == "labels") labels();
else {
    color("burlywood") tray();
    color("white") labels();
}

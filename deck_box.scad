// Nusfjord Big Box organizer: card deck tray with sliding lid.
// Each deck stands on its long edge in its own slot, one row of slots.
// A U-shaped finger cutout runs across the tray through every divider,
// so you pinch a deck by its faces and pull it straight up.
// The lid slides out over a long edge, in dovetail grooves in the short
// walls. The finger cutout splits each groove into two sections.
//
// Render one part at a time:
//   part = "tray" | "labels" | "lid" | "assembly" | "section"
// "labels" is the deck name inlay. Print it as a second part of the tray
// object in a contrasting filament.

part = "assembly";
lid_open = 25;
label_i = 0;     // part = "label2d" only: which deck label to output   // assembly view only: how far the lid is slid out (mm)

/* [Cards] */
sleeved         = true;  // false = bare cards
bare_w          = 44;    // Mini Euro card width = standing height (mm)
bare_l          = 68;    // Mini Euro card length = lies along X (mm)
bare_t          = 15 / 45;  // measured: 45 unsleeved cards = 15 mm
// Gamegenic Prime Mini European: 46 x 71 mm, 100 micron film.
// Two layers of film add about 0.2 mm to each card.
sleeve_w        = 46;
sleeve_l        = 71;
sleeve_add_t    = 0.2;
card_w = sleeved ? sleeve_w : bare_w;
card_l = sleeved ? sleeve_l : bare_l;
card_t = sleeved ? bare_t + sleeve_add_t : bare_t;
card_clear      = 1.0;   // gap at each short edge of the cards
slot_clear      = 0.75;  // gap at each face of the deck
headroom        = 0.6;   // gap between card tops and lid

/* [Decks] */
deck_names  = ["Herring", "Mackerel", "Codfish", "Plaice",
               "Salmon",  "Trout",    "Besøkende", "Elders"];
// 44 cards per building deck. Besøkende also has 1 reference card.
deck_counts = [44, 44, 44, 44, 44, 44, 45, 25];

/* [Walls] */
floor_t         = 1.2;
div_t           = 1.6;   // dividers between slots
wall_skin       = 1.6;   // solid wall behind the deepest point of a groove
end_t           = 2.4;   // long walls (X ends)

/* [Rounding] */
outer_r         = 3;     // vertical outer corners
bottom_r        = 1;     // bottom outer edges
slot_r          = 1.5;   // vertical corners of each slot
fillet_r        = 4;     // where the finger cutout meets a top edge

/* [Finger cutout] */
grip_w          = 36;    // width of the U along the card length
grip_depth      = 0.5;   // U bottom, as fraction of card height

/* [Lid] */
// The lid edges have a 45 deg bevel on top (dovetail). They slide under
// a matching 45 deg overhang in each short wall, so the lid cannot lift.
lid_t           = 2.0;
lid_groove      = 3.0;   // how far the lid's bottom edge enters the wall
lid_clear       = 0.25;  // vertical clearance, above and below the lid
dovetail_gap    = 0.35;  // horizontal gap along the 45 deg faces
lid_lip         = 0;     // wall above the groove; 0 = lid sits flush
                         // (the 45 deg dovetail alone holds the lid down)
lid_r           = 2;     // lid corner radius
grip_groove_d   = 0.6;   // depth of the finger grip grooves in the lid
// Detent, after the Boardgame Insert Toolkit's sliding lid: a ridge on top
// of the entry wall drops into a groove under the lid when it closes.
// The ridge's inner face is vertical, so pulling the lid outward cannot
// ride over it. To open, lift the lid's open edge slightly and slide.
detent          = true;
detent_h        = 0.6;   // ridge height; must stay below the lid's free
                         // play (2 x lid_clear + dovetail_gap = 0.85 mm)
detent_tol      = 0.2;   // clearance around the ridge in the lid groove
detent_lock_deg = 90;    // lock face of the lid groove: 90 = positive lock,
                         // lower values let a hard pull cam the lid out

/* [Labels] */
label_depth     = 0.6;   // lid logo depth when engraved (logo_inlay = false)
// The lid prints upside down, so its top face sits on the build plate.
// With logo_inlay, the logo is a separate flush part in a second filament,
// two layers deep, and gets the same plate finish as the rest of the top.
logo_inlay      = true;
logo_inlay_depth = 0.4;
label_size      = 8;     // deck name text height (capped by slot width)
label_bold      = 0.3;   // thickens every stroke by 2 x this (mm), so the
                         // font's hairlines print with a 0.4 mm nozzle
label_font      = "Luminari";   // ships with macOS
inlay_depth     = 0.4;   // deck name inlay depth (two 0.2 mm layers)
title           = "NUSFJORD";
// To use a font file, put it in fonts/ and add a line such as
//   use <fonts/Norse-Bold.otf>
// then set title_font to the font's family name, for example "Norse:style=Bold".
title_font      = "Liberation Sans:style=Bold";
title_size      = 12;
// "logo" engraves the traced cover lettering from logo_svg
// (made by tools/trace_logo.py from the cover image),
// "text" engraves the title string in title_font.
title_mode      = "logo";
logo_width      = sleeved ? 140 : 110;   // logo length along the lid (mm)
logo_svg        = "logo/nusfjord_logo.svg";

$fn = 48;

// ---------- derived ----------
n       = len(deck_counts);
function slot_w(i)  = deck_counts[i] * card_t + 2 * slot_clear;
function sum_to(i)  = i <= 0 ? 0 : slot_w(i - 1) + div_t + sum_to(i - 1);

groove_h    = lid_t + 2 * lid_clear;
groove_dep  = lid_groove + lid_clear + dovetail_gap;   // at groove bottom
side_t      = groove_dep + wall_skin;   // short walls (Y ends)

slot_l  = card_l + 2 * card_clear;
inner_x = slot_l;
inner_y = sum_to(n) - div_t;
outer_x = inner_x + 2 * end_t;
outer_y = inner_y + 2 * side_t;

wells_top   = floor_t + card_w + headroom;    // card tops + headroom
groove_z0   = wells_top;
outer_z     = groove_z0 + groove_h + lid_lip;
grip_z0     = floor_t + card_w * grip_depth;

lid_x = outer_x - end_t - lid_clear;          // stops at groove end
lid_y = inner_y + 2 * lid_groove;

function slot_y(i) = side_t + sum_to(i);

for (i = [0 : n - 1])
    echo(str(deck_names[i], " slot: ", slot_l, " x ", slot_w(i), " mm"));
echo(str("Tray: ", outer_x, " x ", outer_y, " x ", outer_z, " mm"));
echo(str("Lid:  ", lid_x, " x ", lid_y, " x ", lid_t, " mm"));

// ---------- helpers ----------
module rounded_rect(size, r) {
    rr = min(r, size[0] / 2 - 0.01, size[1] / 2 - 0.01);
    translate([rr, rr]) offset(r = rr)
        square([size[0] - 2 * rr, size[1] - 2 * rr]);
}

module rounded_prism(size, r) {
    linear_extrude(size[2]) rounded_rect([size[0], size[1]], r);
}

// outer shell: rounded vertical corners and rounded bottom edges
module shell() {
    hull() {
        for (x = [outer_r, outer_x - outer_r], y = [outer_r, outer_y - outer_r]) {
            translate([x, y, bottom_r])
                rotate_extrude() translate([outer_r - bottom_r, 0])
                    circle(r = bottom_r);
            translate([x, y, bottom_r]) cylinder(r = outer_r, h = outer_z - bottom_r);
        }
    }
}

// ---------- tray ----------
module tray() {
    difference() {
        shell();

        // card slots with rounded corners
        for (i = [0 : n - 1])
            translate([end_t, slot_y(i), floor_t])
                rounded_prism([slot_l, slot_w(i), outer_z], slot_r);

        // open space above the cards, under the lid
        translate([end_t, side_t, wells_top])
            rounded_prism([inner_x, inner_y, outer_z], slot_r);

        // dovetail lid grooves in the short walls (no supports needed).
        // The grooves start at x = end_t, so the lid stops there.
        translate([end_t, side_t + inner_y, groove_z0])
            dovetail_groove(outer_x);
        translate([end_t, side_t, groove_z0])
            mirror([0, 1, 0]) dovetail_groove(outer_x);

        // right long wall cut down so the lid slides in and out
        translate([outer_x - end_t - 0.01, side_t - groove_dep, groove_z0])
            cube([end_t + 0.02, inner_y + 2 * groove_dep, outer_z]);

        // finger cutout: through both short walls (fillet at wall top)
        translate([0, -0.01, 0])
            grip_cut(outer_z, outer_y + 0.02);
        // and through the dividers (fillet at divider top)
        translate([0, side_t, 0])
            grip_cut(wells_top, inner_y);

        // pockets for the deck name inlay, cut into the slot floors
        deck_labels(0.01);
    }
    if (detent) entry_ridge();
}

// Detent ridge on top of the entry wall (the lowered right long wall).
// Profile in XZ: vertical face on the inside, ramp down to the outside.
ridge_x0 = outer_x - end_t + detent_tol;   // inner, vertical face
ridge_x1 = outer_x - detent_tol;           // outer foot of the ramp
module entry_ridge() {
    y0 = side_t + detent_tol;
    len = inner_y - 2 * detent_tol;
    translate([0, y0 + len, groove_z0 - 0.01])
        rotate([90, 0, 0]) linear_extrude(len)
            polygon([[ridge_x0, 0], [ridge_x1, 0], [ridge_x0, detent_h + 0.01]]);
}

// Deck name inlay: flush with the slot floor. With extra > 0 it also
// pokes slightly above the floor, so it cuts a clean pocket in the tray.
module deck_labels(extra = 0) {
    for (i = [0 : n - 1])
        translate([end_t + slot_l / 2, slot_y(i) + slot_w(i) / 2,
                   floor_t - inlay_depth])
            linear_extrude(inlay_depth + extra)
                label_shape(i);
}

// One deck name, made printable by thickening every stroke. Thickening
// only adds material, so it never splits a letter into islands.
module label_shape(i) {
    $fn = 12;   // smooth enough at label size, keeps the STL small
    offset(r = label_bold)
        text(deck_names[i],
             size = min(label_size, slot_w(i) - 3),
             halign = "center", valign = "center",
             font = label_font);
}

// Dovetail groove along X, for the far short wall (mirror for the near one).
// Profile in YZ: y = 0 at the inner wall face, +y goes into the wall.
// The back face slopes 45 deg inward going up, matching the lid bevel,
// so the wall overhangs the lid edge and holds it down.
module dovetail_groove(len) {
    d = groove_dep;
    h = groove_h;
    // extends 1 mm above the groove so the cut stays clean when lid_lip = 0
    pts = [[-0.01, 0], [d, 0], [d - h, h], [d - h, h + 1], [-0.01, h + 1]];
    rotate([90, 0, 90]) linear_extrude(len) polygon(pts);
}

// U-shaped cutout in the XZ plane, centered on the card length,
// with rounded fillets where it meets a top edge at height top_z.
module grip_cut(top_z, len) {
    cx = outer_x / 2;
    translate([0, len, 0]) rotate([90, 0, 0])
        linear_extrude(len)
            offset(r = -fillet_r) offset(delta = fillet_r)
                union() {
                    hull() {
                        translate([cx, grip_z0 + grip_w / 2])
                            circle(d = grip_w);
                        translate([cx - grip_w / 2, outer_z + 10])
                            square([grip_w, 1]);
                    }
                    // wide band above the top edge, so the fillets form
                    translate([-10, top_z]) square([outer_x + 20, 20]);
                }
}

// ---------- lid ----------
// Groove under the lid that drops over the entry wall ridge when closed.
// Lid coordinates: x = 0 at the stop end, y = 0 at the near groove edge.
module detent_groove() {
    lx = end_t + lid_clear;              // lid's x offset when closed
    gd = detent_h + detent_tol;          // groove depth
    x_lock = ridge_x0 - lx - detent_tol; // lock face, at the groove top
    lean = gd / tan(detent_lock_deg);    // 0 when the lock face is vertical
    // ramp side follows the ridge slope, offset outward by detent_tol
    x_ramp = x_lock + gd * (ridge_x1 - ridge_x0) / detent_h + detent_tol;
    y0 = side_t + detent_tol - (side_t - lid_groove) - detent_tol;
    len = inner_y;
    translate([0, y0 + len, 0])
        rotate([90, 0, 0]) linear_extrude(len)
            polygon([[x_lock - lean, -0.01], [x_ramp, -0.01], [x_lock, gd]]);
}

logo_cut_d = logo_inlay ? logo_inlay_depth : label_depth;

// The lid title as a flat shape, placed on the lid in lid coordinates.
module title_2d() {
    translate([lid_x / 2, lid_y / 2])
        rotate(90)
            if (title_mode == "logo")
                resize([logo_width, 0], auto = true)
                    import(logo_svg, center = true);
            else
                text(title, size = title_size, halign = "center",
                     valign = "center", font = title_font);
}

// Flush logo inlay: fills the logo pocket exactly.
module lid_logo() {
    translate([0, 0, lid_t - logo_inlay_depth])
        linear_extrude(logo_inlay_depth) title_2d();
}

// Turns a lid part upside down for printing: top face on the build plate.
module print_flipped() {
    translate([0, lid_y, lid_t]) rotate([180, 0, 0]) children();
}

module lid() {
    difference() {
        // 45 deg bevel on top of the two edges that ride in the grooves
        hull() {
            linear_extrude(0.01)
                rounded_rect([lid_x, lid_y], lid_r);
            translate([0, lid_t, lid_t - 0.01]) linear_extrude(0.01)
                rounded_rect([lid_x, lid_y - 2 * lid_t], lid_r);
        }
        // logo: a pocket for the flush inlay, or a plain engraving
        translate([0, 0, lid_t - logo_cut_d])
            linear_extrude(logo_cut_d + 0.01) title_2d();
        // grip grooves cut into the top, along the edge it slides out of.
        // Recessed, so nothing sticks up above the lid.
        for (i = [0 : 3])
            translate([lid_x - 16 + i * 3, lid_y / 2 - 30, lid_t - grip_groove_d])
                hull() for (y = [0, 60])
                    translate([0.6, y, 0])
                        cylinder(d = 1.2, h = grip_groove_d + 0.01, $fn = 16);
        if (detent) detent_groove();
    }
}

// ---------- output ----------
if (part == "tray") tray();
else if (part == "labels") deck_labels();
else if (part == "label2d") label_shape(label_i);   // debug: one label, flat
else if (part == "lid") print_flipped() lid();            // print orientation
else if (part == "lid_logo") print_flipped() lid_logo();  // same orientation
else if (part == "detent_section") {
    // thin slice through the detent ridge, lid closed, to check the catch
    intersection() {
        union() {
            color("burlywood") tray();
            color("steelblue")
                translate([end_t + lid_clear, side_t - lid_groove,
                           groove_z0 + lid_clear])
                    lid();
        }
        translate([-1, outer_y / 2, -1])
            cube([outer_x + 2, 0.5, outer_z + 2]);
    }
}
else if (part == "section") {
    // thin slice through the tray with the lid seated, to check the fit
    intersection() {
        union() {
            color("burlywood") tray();
            color("steelblue")
                translate([end_t + lid_clear, side_t - lid_groove,
                           groove_z0 + lid_clear])
                    lid();
        }
        // slice beside the finger cutout, where the grooves are whole
        translate([end_t + 8, -1, -1]) cube([1, outer_y + 2, outer_z + 2]);
    }
}
else {
    color("burlywood") tray();
    color("white") deck_labels();
    translate([end_t + lid_clear + lid_open, side_t - lid_groove,
               groove_z0 + lid_clear]) {
        color("steelblue", 0.85) lid();
        if (logo_inlay) color("white") lid_logo();
    }
}

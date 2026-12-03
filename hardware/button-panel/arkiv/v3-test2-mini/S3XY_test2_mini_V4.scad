// ============================================================
//  S3XY testmodell V4: TVÅ knappar bredvid varandra + ESP32-C3 Super Mini inbyggd
//  Bottens switchhållare, stopp och skruvhål är tagna exakt från
//  Johans S3XY_test_bottom_V3.stl (mätt ur STL:en). Allt i mm.
//  part = "top" | "bottom" | "assembly"
//  (G) = gissning, verifiera.
// ============================================================

part = "assembly";

/* [Grundmått (som V1/V3)] */
height  = 11;          // monterad höjd
base_t  = 2.0;         // bottenplatta (V3)
wall    = 1.8;
roof    = 1.2;         // tak = fjädertunga (V1)
corner_r = 2;
slit    = 0.65;
button_w = 24;  button_l = 12;
centers = [-23, 23];   // knappcentrum, samma delning som hela panelen (46)
screws  = [-46, 0, 46];

/* [Djup] */
y_front = -10;         // framkant som V3
y_back  = 13;          // V3 hade +10. +3 mm behövs för minins 18 mm bredd (G)

/* [V3-switchhållare (mätt ur STL)] */
sw_base_z   = 3.8;     // switchens underkant (stödklossens topp)
sw_h        = 5.0;
retainer_top = 6.3;
stop_top    = 9.35;    // överslagsstopp vid tungans fria kant
cb_d = 4.2; cb_depth = 0.95; clear_d = 2.3; pilot_d = 1.7;

/* [Trycktapp i ovandelen] */
act_gap = 0.1;         // luft tapp–switch i vila. Måste vara litet: V3-stoppen
                       // tar emot efter ~0,39 mm slag vid tappen. (G)
act_r   = 1.5;
act_y   = -3;          // switchens centrum i Y (V3)

/* [ESP32-C3 Super Mini] */
pcb_l = 22.5;  pcb_w = 18;  pcb_t = 1.0;   // (G) tjocklek
pcb_under = 1.5;       // luft under kortet för lödpunkter
usb_comp_h = 3.2;      // USB-C-uttagets höjd över kortet (G)
pcb_clear = 0.3;
mini_x0 = 51.5;        // kortets antennände
usb_w = 9.4;  usb_h = 3.8;  plug_w = 12.5;  plug_h = 6.5;  wall_at_usb = 0.8;

$fn = 40;

// ---------- härlett ----------
x_left  = -50;
x_right = mini_x0 + pcb_l + wall;          // kortets USB-ände ligger mot gavelns insida
W = x_right - x_left;
D = y_back - y_front;
pcb_y = (y_front + y_back)/2;              // kortets centrumlinje
pcb_z = base_t + pcb_under;                // kortets undersida
usb_cz = pcb_z + pcb_t + usb_comp_h/2;
roof_under = height - roof;
act_bot = sw_base_z + sw_h + act_gap;

echo(str("Testmodell V4: ", W, " x ", D, " x ", height, " mm"));
echo(str("Tapp: ", roof_under - act_bot, " mm lång. Slag vid tapp innan stopp: ",
         (roof_under - stop_top) * (6 - act_y) / (6 + 4.5), " mm"));

module rr(x0, y0, x1, y1, r) { translate([x0, y0]) offset(r) offset(-r) square([x1 - x0, y1 - y0]); }
module slab(x0, y0, x1, y1, r, z, h) { translate([0, 0, z]) linear_extrude(h) rr(x0, y0, x1, y1, r); }

// ================= OVANDEL =================
module top() {
    difference() {
        union() {
            difference() {
                slab(x_left, y_front, x_right, y_back, corner_r, base_t, height - base_t);
                slab(x_left + wall, y_front + wall, x_right - wall, y_back - wall, 0.6, base_t - 0.1, height - roof - base_t + 0.1);
            }
            for (x = screws) translate([x, 0, base_t]) cylinder(h = height - base_t, r = 3);
            // trycktapp under tungans mitt (samma XY som V3:s switch)
            for (x = centers) translate([x, act_y, act_bot]) cylinder(h = roof_under - act_bot + 0.01, r = act_r);
            // tryckklackar som håller ned kortet vid antennänden
            for (y = [pcb_y - pcb_w/2 + 0.2, pcb_y + pcb_w/2 - 1.7])
                translate([mini_x0 + 0.2, y, pcb_z + pcb_t + 0.1]) cube([1.5, 1.5, roof_under - (pcb_z + pcb_t + 0.1) + 0.01]);
        }
        // U-slits, gångjärn längs bakkanten (y = +6), som V1
        for (x = centers) {
            for (s = [-1, 1]) translate([x + s*(button_w/2 + slit/2), 0, 9.6]) cube([slit, button_l + slit, 3], center = true);
            translate([x, -button_l/2, 9.6]) cube([button_w + 2*slit, slit, 3], center = true);
            for (s = [-1, 1]) translate([x + s*(button_w/2 + slit/2), button_l/2, 9.5]) cylinder(h = 2, r = 0.65);
        }
        for (x = screws) translate([x, 0, base_t - 0.2]) cylinder(h = 6.3, d = pilot_d);
        // USB-C i gaveln
        translate([x_right - wall - 1, pcb_y, usb_cz]) rotate([0, 90, 0])
            linear_extrude(wall + 2) offset(usb_h/2 - 0.01) offset(-(usb_h/2 - 0.01)) square([usb_h, usb_w], center = true);
        translate([x_right - wall + wall_at_usb, pcb_y, usb_cz]) rotate([0, 90, 0])
            linear_extrude(wall) offset(2) offset(-2) square([plug_h, plug_w], center = true);
    }
}

// ================= BOTTEN =================
// En switchhållare exakt som i V3 (koordinater relativt knappens X)
module v3_switch_holder(x) {
    translate([x, 0, 0]) {
        translate([-2.2, -5.9, base_t - 0.01]) cube([4.4, 5.8, sw_base_z - base_t + 0.01]);            // stödkloss
        for (yy = [[-7.35, -5.74], [-0.26, 1.35]])
            translate([-4.35, yy[0], base_t - 0.01]) cube([8.7, yy[1] - yy[0], retainer_top - base_t + 0.01]); // fram/bak
        for (s = [-1, 1]) translate([s > 0 ? 3.15 : -4.35, -4.54, base_t - 0.01])
            cube([1.2, 3.08, retainer_top - base_t + 0.01]);                                           // sidostöd
        for (s = [-1, 1]) translate([s*8, -4.5, base_t - 0.01]) cylinder(h = stop_top - base_t + 0.01, r = 1.25); // stopp
    }
}

module bottom() {
    difference() {
        union() {
            slab(x_left, y_front, x_right, y_back, corner_r, 0, base_t);
            for (x = centers) v3_switch_holder(x);
            // kortstöd under kortändarna (mitt på, fritt från stiftraderna)
            for (x = [mini_x0, mini_x0 + pcb_l - 1.5])
                translate([x, pcb_y - 5, base_t - 0.01]) cube([1.5, 10, pcb_under + 0.01]);
            // (kortet styrs i Y av ovandelens väggar: 0,4 mm spel per sida)
            // anslag vid antennänden
            translate([mini_x0 - pcb_clear - 1.2, pcb_y + 2, base_t - 0.01]) cube([1.2, 5, pcb_under + pcb_t + 0.8]);
        }
        for (x = screws) {
            translate([x, 0, -0.1]) cylinder(h = base_t + 0.2, d = clear_d);
            translate([x, 0, -0.1]) cylinder(h = cb_depth + 0.1, d = cb_d);
        }
    }
}

if (part == "top") translate([0, 0, height]) rotate([180, 0, 0]) top();
else if (part == "bottom") bottom();
else {
    color("#333") top();
    color("#999") bottom();
}

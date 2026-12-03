// ============================================================
//  ESP32-C3 Super Mini – kapsling V2 (dold i mittkonsolen)
//  45 x 28 x 14 mm, M2-skruvat lock, klämbygel för kabelstrumpan.
//  part = "box" | "lid" | "clamp" | "all" | "assembly"
//  (G) = gissning, verifiera mot ditt kort.
// ============================================================

part = "all";

/* [Yttermått] */
L = 45;  Wd = 28;  H = 14;     // inkl. lock
wall = 1.8;  floor_t = 1.6;  lid_t = 1.6;
corner_r = 3;

/* [Kort] */
pcb_l = 22.5;  pcb_w = 18;  pcb_t = 1.0;   // (G) tjocklek
under_clear = 2.0;      // luft för lödpunkter under kortet
comp_h = 3.4;           // USB-C-uttagets höjd (G)
pcb_clear = 0.3;

/* [USB-C] */
usb_w = 9.4;  usb_h = 3.8;  usb_z_off = 0;
plug_w = 12.5;  plug_h = 6.5;  wall_at_usb = 0.8;

/* [Kabel] */
exit_w = 6;  exit_h = 4;      // kabelutgång 4 x 6
sleeve_d = 3.0;
clamp_w = 12;                 // klämbygelns bredd (10–14)
clamp_len = 6;  clamp_t = 2.2;
clamp_squeeze = 0.5;          // hur mycket strumpan kläms

/* [Skruvar M2] */
screw_pilot = 1.6;  screw_clear = 2.3;  screw_head = 4.0;
boss_d = 5;

$fn = 40;

box_h = H - lid_t;
inner_l = L - 2*wall;  inner_w = Wd - 2*wall;
pcb_z = floor_t + under_clear;
usb_cz = pcb_z + pcb_t + comp_h/2 + usb_z_off;
pcb_y0 = Wd/2 - pcb_w/2;
pcb_x0 = wall + 0.15;
// kabeln kommer in i änden mitt emot USB, i golvhöjd
exit_z = floor_t;
clamp_x = L - wall - 4 - clamp_len;   // klämbygelns position
clamp_boss_h = sleeve_d - clamp_squeeze;
// främre tornparet sitter precis bakom kortet (kortet är för brett för hörntorn vid USB-änden)
bx_front = pcb_x0 + pcb_l + pcb_clear + 1.2 + boss_d/2 + 0.3;
by_side  = wall + boss_d/2 - 0.6;
bx_back  = L - wall - boss_d/2 + 0.6;
boss_pos = [[bx_front, by_side], [bx_back, by_side], [bx_front, Wd - by_side], [bx_back, Wd - by_side]];

echo(str("Kapsling: ", L, " x ", Wd, " x ", H, " mm; antennzon fri: ",
         L - wall - (pcb_x0 + pcb_l) - clamp_len - 4, " mm mellan kort och klämma"));

module rrect(w, d, h, r) { linear_extrude(h) offset(r) offset(-r) square([w, d]); }
module rslot(w, h, d) {
    rotate([0,90,0]) linear_extrude(d) offset(min(h,w)/2 - 0.01) offset(-(min(h,w)/2 - 0.01))
        square([h, w], center = true);
}

module box() {
    difference() {
        union() {
            difference() {
                rrect(L, Wd, box_h, corner_r);
                translate([wall, wall, floor_t]) rrect(inner_l, inner_w, box_h, max(corner_r - wall, 0.5));
            }
            for (p = boss_pos) translate([p[0], p[1], 0]) cylinder(d = boss_d, h = box_h);
            // stödklossar under kortets kortändar (inga lödpunkter där)
            for (x = [pcb_x0, pcb_x0 + pcb_l - 1.8])
                translate([x, pcb_y0 + 4, floor_t - 0.01]) cube([1.8, pcb_w - 8, under_clear + 0.01]);
            // styrkanter längs kortets långsidor (håller kortet i Y)
            for (y = [pcb_y0 - pcb_clear - 1.2, pcb_y0 + pcb_w + pcb_clear])
                translate([pcb_x0 + 3, y, floor_t - 0.01]) cube([pcb_l - 6, 1.2, under_clear + pcb_t + 0.8]);
            // anslag vid kortets bakre ände (håller kortet mot USB-väggen)
            translate([pcb_x0 + pcb_l + pcb_clear, Wd/2 - 3, floor_t - 0.01]) cube([1.2, 6, under_clear + pcb_t + 0.8]);
            // torn för klämbygeln
            for (s = [-1, 1]) translate([clamp_x + clamp_len/2, Wd/2 + s*(clamp_w/2 - 2.2), floor_t - 0.01])
                cylinder(d = 4.2, h = clamp_boss_h + 0.01);
        }
        for (p = boss_pos) translate([p[0], p[1], floor_t]) cylinder(d = screw_pilot, h = box_h);
        for (s = [-1, 1]) translate([clamp_x + clamp_len/2, Wd/2 + s*(clamp_w/2 - 2.2), floor_t - 0.5])
            cylinder(d = screw_pilot, h = clamp_boss_h + 1);
        // USB-C
        translate([-1, Wd/2, usb_cz]) rslot(usb_w, usb_h, wall + 2);
        translate([-1, Wd/2, usb_cz]) rslot(plug_w, plug_h, 1 + wall - wall_at_usb);
        // kabelutgång 6 x 4 i golvnivå
        translate([L - wall - 1, Wd/2 - exit_w/2, exit_z]) cube([wall + 2, exit_w, exit_h]);
        // ventilation/åtkomst: inga, kortet nås via USB och skruvat lock
    }
}

module lid() {
    difference() {
        union() {
            rrect(L, Wd, lid_t, corner_r);
            // styrkant
            difference() {
                translate([wall + 0.2, wall + 0.2, lid_t - 0.01]) rrect(inner_l - 0.4, inner_w - 0.4, 1.5, max(corner_r - wall, 0.5));
                translate([wall + 1.4, wall + 1.4, 0]) cube([inner_l - 2.8, inner_w - 2.8, 5]);
                for (p = boss_pos) translate([p[0], p[1], 0]) cylinder(d = boss_d + 0.8, h = 5);
                translate([0, Wd/2 - plug_w/2, 0]) cube([wall + 2, plug_w, 5]);
            }
            // tryckklackar som håller ned kortet (vid kortänden mot antennen, utanför stiftraderna)
            top_gap = box_h - (pcb_z + pcb_t);
            for (y = [pcb_y0 + 0.3, pcb_y0 + pcb_w - 1.8])
                translate([pcb_x0 + pcb_l - 2.0, Wd - y - 1.5, lid_t - 0.01]) cube([1.6, 1.5, top_gap - 0.15]);
        }
        for (p = boss_pos) translate([p[0], Wd - p[1], -0.01]) {
            cylinder(d = screw_clear, h = lid_t + 1);
            cylinder(d1 = screw_head, d2 = screw_clear - 0.01, h = (screw_head - screw_clear)/2);
        }
    }
}

module clamp() {
    difference() {
        translate([0, -clamp_w/2, 0]) cube([clamp_len, clamp_w, clamp_t]);
        for (s = [-1, 1]) translate([clamp_len/2, s*(clamp_w/2 - 2.2), -1]) cylinder(d = screw_clear, h = clamp_t + 2);
        // grunt spår som centrerar strumpan
        translate([-1, 0, -sleeve_d/2 + 0.6]) rotate([0, 90, 0]) cylinder(d = sleeve_d, h = clamp_len + 2);
    }
}

if (part == "box") box();
else if (part == "lid") lid();
else if (part == "clamp") clamp();
else if (part == "all") { box(); translate([0, Wd + 8, 0]) lid(); translate([L + 10, 10, 0]) clamp(); }
else {
    color("#333") box();
    color("green") translate([pcb_x0, pcb_y0, pcb_z]) cube([pcb_l, pcb_w, pcb_t]);
    color("#666") translate([clamp_x, Wd/2, floor_t + clamp_boss_h]) clamp();
}

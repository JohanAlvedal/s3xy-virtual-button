// ============================================================
//  Elektroniklåda för ESP32-C3 Super Mini
//  USB-C i ena änden, kabel till knapppanelen i andra.
//  Parametrisk v1. (G) = gissning, mät ditt kort!
// ============================================================

/* [Vad ska ritas] */
part = "all";            // "box" | "lid" | "all" | "assembly"

/* [Kort] */
pcb_l   = 22.6;          // längd (G: 22.52 enligt databladsritning)
pcb_w   = 18.0;          // bredd
pcb_t   = 1.0;           // tjocklek (G)
under_clear = 2.0;       // luft under kortet för lödpunkter
comp_h  = 3.4;           // högsta komponent ovanpå (USB-C-uttaget) (G)
pcb_clear = 0.3;         // spel runt kortet
wire_space = 6;          // utrymme för kablar vid kabeländen

/* [USB-C] */
usb_w   = 9.4;           // hål för kontaktens metallhylsa
usb_h   = 3.8;
usb_z_off = 0;           // justera om uttaget sitter högre/lägre
plug_w  = 12.5;          // urtag utvändigt för kontaktens plastdel (G)
plug_h  = 6.5;
wall_at_usb = 0.8;       // kvarvarande väggtjocklek vid USB

/* [Låda] */
wall    = 1.6;
floor_t = 1.4;
lid_t   = 1.4;
lip_h   = 2.0;
fit_clear = 0.15;
corner_r = 2;

/* [Kabel] */
cable_d = 5.0;           // kabelstrumpa (G)

$fn = 40;

inner_l = pcb_l + pcb_clear + wire_space;
inner_w = pcb_w + 2*pcb_clear;
inner_h = under_clear + pcb_t + comp_h + 1.6;   // extra höjd så USB-urtaget inte bryter överkanten
L = inner_l + 2*wall;
Wd = inner_w + 2*wall;
H = floor_t + inner_h;
pcb_z = floor_t + under_clear;            // undersida kort
usb_cz = pcb_z + pcb_t + comp_h/2 + usb_z_off;

echo(str("Låda yttermått: ", L, " x ", Wd, " x ", H + lid_t, " mm"));

module rrect(w, d, h, r) { linear_extrude(h) offset(r) offset(-r) square([w, d]); }
module rslot(w, h, d) {   // rundad rektangel i YZ, djup d längs X
    rotate([0,90,0]) linear_extrude(d) offset(min(h,w)/2 - 0.01) offset(-(min(h,w)/2 - 0.01))
        square([h, w], center=true);
}

module box() {
    difference() {
        union() {
            difference() {
                rrect(L, Wd, H, corner_r);
                translate([wall, wall, floor_t]) rrect(inner_l, inner_w, H, max(corner_r-wall,0.5));
            }
            // stödklossar i hörnen under kortet (USB-änden = x vid wall)
            for (x = [wall, wall + pcb_l + pcb_clear - 2], y = [wall, wall + inner_w - 2])
                translate([x, y, floor_t - 0.01]) cube([2, 2, under_clear + 0.01]);
        }
        // USB-C
        translate([-1, Wd/2, usb_cz]) rslot(usb_w, usb_h, wall + 2);
        translate([-1, Wd/2, usb_cz]) rslot(plug_w, plug_h, 1 + wall - wall_at_usb);
        // kabelhål
        translate([L - wall - 1, Wd/2, pcb_z + 1]) rotate([0,90,0]) cylinder(d=cable_d, h=wall + 2);
        // dragavlastning: två spår för litet buntband i botten
        for (s=[-1,1]) translate([L - wall - 4.5, Wd/2 + s*(cable_d/2 + 1.2) - 0.9, -1])
            cube([3, 1.8, floor_t + 2]);
    }
}

module lid() {
    union() {
        rrect(L, Wd, lid_t, corner_r);
        difference() {
            translate([wall + fit_clear, wall + fit_clear, lid_t - 0.01])
                rrect(inner_l - 2*fit_clear, inner_w - 2*fit_clear, lip_h, max(corner_r-wall,0.5));
            translate([wall + fit_clear + 1.2, wall + fit_clear + 1.2, lid_t - 1])
                cube([inner_l - 2*fit_clear - 2.4, inner_w - 2*fit_clear - 2.4, lip_h + 2]);
            // urtag i styrkant vid USB och kabel
            translate([0, Wd/2 - plug_w/2, 0]) cube([wall + 2, plug_w, lid_t + lip_h + 1]);
            translate([L - wall - 2, Wd/2 - cable_d/2 - 0.5, 0]) cube([wall + 2, cable_d + 1, lid_t + lip_h + 1]);
        }
        // tryckklackar som håller ned kortet (vid kortänden mot kabelsidan)
        top_gap = H - (pcb_z + pcb_t);   // avstånd från kortets ovansida till lockets undersida
        for (y = [wall + pcb_clear + 0.3, wall + inner_w - pcb_clear - 1.8])
            translate([wall + pcb_l + pcb_clear - 2.2, y, lid_t - 0.01])
                cube([1.8, 1.5, top_gap - 0.1]);
    }
}

module lid_print() { lid(); }

if (part == "box") box();
else if (part == "lid") lid_print();
else if (part == "all") { box(); translate([0, Wd + 8, 0]) lid_print(); }
else if (part == "assembly") {
    color("dimgray") box();
    color("silver", 0.6) translate([0, Wd, H + lid_t]) rotate([180,0,0]) lid();
    color("green") translate([wall + 0.15, wall + pcb_clear, pcb_z]) cube([pcb_l, pcb_w, pcb_t]);
}

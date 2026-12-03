// ============================================================
//  S3XY Slim Panel V2  –  Tesla Model Y Juniper, mittkonsol
//  Ovandel med 4 integrerade bladfjäder-knappar + skruvat bottenlock.
//  Alla mått i mm och preliminära. (G) = gissning, verifiera.
//
//  part = "top" | "bottom" | "test_top" | "test_bottom" | "assembly" | "test_assembly"
//  Testmodellen är ett utsnitt med EN knapp, samma geometri och toleranser.
// ============================================================

part = "assembly";

/* [Yttermått] */
panel_w   = 203.5;       // total bredd inkl. ändflikar (som originalet)
body_w    = 192;         // själva panelkroppen (som V1 i repot)
tab_h     = 3;           // ändflikarnas höjd ovanför lockets överkant (V1: 3)
tab_r     = 1.5;
panel_d   = 20;          // djup
panel_h   = 11;          // monterad höjd inkl. lock
corner_r  = 3;           // hörnradie i plan
top_fillet = 1.5;        // rundning av överkant (fabriksutseende)
wall      = 1.6;
top_t     = 2.0;         // ovandelens tjocklek (knappytan)

/* [Knappar] */
n_buttons = 4;
btn_w     = 24;          // knappyta i X
btn_d     = 12;          // knappyta i Y
btn_pitch = 46;          // c/c (G)
slit_w    = 0.65;        // slits runt knappen
spring_t  = 1.2;         // fjädrande tjocklek i gångjärnet
hinge_len = 5;           // fjäderzonens längd (längre = mjukare) (G)
hinge_side = -1;         // -1 = gångjärn på vänster kortsida, 1 = höger
relief_d  = 1.3;         // rundade slitsändar mot sprickbildning
groove_r  = 1.0;         // rundade kanter i fjäderspåret

/* [Microswitch 6x6x5] */
sw_pocket   = 6.35;      // invändig ficka
sw_body_h   = 3.5;       // kroppens höjd (G)
sw_total_h  = 5.0;
sw_act_d    = 3.5;       // trycktappens diameter (G)
sw_travel   = 0.25;      // switchens slag (G)
sw_base_z   = 0.8;       // switchens underkant över lockets undersida
press_gap   = 0.3;       // luft tapp–switch i viloläge
overtravel  = 0.15;      // extra tryck innan mekaniskt stopp
holder_wall = 1.2;
ledge_t     = 0.7;       // stoppkant ovanför switchkroppen
crush_rib   = 0.15;      // små friktionsribbor i fickan

/* [Bottenlock] */
lid_t     = 1.8;
lip_h     = 1.5;
fit_clear = 0.2;
chan_w    = 3.0;         // kabelkanal på undersidan
chan_d    = 0.8;
chan_y    = 5.0;         // kanalens centrum från framkant

/* [Skruvar M2] */
screw_pilot = 1.6;       // M2 självgängande i plast
screw_clear = 2.3;
screw_head  = 4.0;
boss_d      = 5.5;

/* [Kabelstrumpa] */
sleeve_d   = 3.0;
cable_exit_x = -1;       // -1 = vänster ände, 1 = höger ände (G)

$fn = 40;

// ---------- härledda värden ----------
is_test = (part == "test_top" || part == "test_bottom" || part == "test_assembly");
NB  = is_test ? 1 : n_buttons;
W   = is_test ? btn_pitch + 12 : body_w;
tab_len = is_test ? 0 : (panel_w - body_w)/2;   // 5.75 mm per ände
D   = panel_d;
shell_h = panel_h - lid_t;
cap_bot = panel_h - top_t;                      // knappens undersida (z)
sw_top  = sw_base_z + sw_total_h;
holder_top = sw_base_z + sw_body_h + ledge_t;   // switchhållarens överkant
plunger_contact = sw_top + press_gap;           // tryckytans z i vila
stop_z  = holder_top + press_gap + sw_travel + overtravel;  // stoppringens underkant
// tryckytan ligger i en urtagning i stoppringen
recess  = plunger_contact - stop_z;
// stoppringens slag måste vara större än luft + switchslag:
echo(str("Panel: ", W + 2*tab_len, " (kropp ", W, ") x ", D, " x ", panel_h, " mm  | knappslag till stopp: ",
         cap_bot - (cap_bot - (stop_z - holder_top)), " mm"));
assert(stop_z < cap_bot - 0.5, "För lågt – öka panel_h");

function bx(i) = W/2 + (i - (NB-1)/2) * btn_pitch;
screws_full = [-89, -46, 0, 46, 89];                   // som V1 i repot
function screw_x(k) = is_test ? W/2 + (k - NB/2) * btn_pitch : W/2 + screws_full[k];
by = D/2;

module rrect2(w, d, r) { offset(r) offset(-r) square([w, d]); }

// ytterform med rundad överkant
module outer_body(h) {
    steps = 6;
    hull() {
        linear_extrude(h - top_fillet) rrect2(W, D, corner_r);
        for (s = [1:steps]) {
            a = 90 * s / steps;
            dz = top_fillet * sin(a);
            inset = top_fillet * (1 - cos(a));
            translate([inset, inset, h - top_fillet + dz - 0.01])
                linear_extrude(0.01) rrect2(W - 2*inset, D - 2*inset, max(corner_r - inset, 0.2));
        }
    }
}

// ================= OVANDEL =================
module top_part() {
    z0 = lid_t;
    difference() {
        union() {
            difference() {
                translate([0,0,z0]) outer_body(shell_h);
                translate([wall, wall, z0 - 1])
                    linear_extrude(shell_h - top_t + 1) rrect2(W - 2*wall, D - 2*wall, max(corner_r - wall, 0.5));
            }
            for (k = [0:NB]) translate([screw_x(k), by, z0])
                cylinder(d = boss_d, h = shell_h - 0.5);
            // väggstöd till skruvtornen (tornen sitter mitt i djupet)
            for (k = [0:NB]) translate([screw_x(k) - 0.8, wall - 0.1, z0 + 1])
                cube([1.6, D - 2*wall + 0.2, shell_h - 1.5]);
            for (i = [0:NB-1]) plunger(bx(i));
            // ändflikar för infästning i konsolen (förenklade, som V1)
            if (tab_len > 0) for (x0 = [-tab_len, W - wall])
                translate([x0, 0, z0]) linear_extrude(tab_h) rrect2(tab_len + wall, D, tab_r);
        }
        for (k = [0:NB]) translate([screw_x(k), by, z0 - 1])
            cylinder(d = screw_pilot, h = shell_h - top_t + 0.6);
        for (i = [0:NB-1]) flex_cut(bx(i));
        sleeve_notch();
    }
}

// tryckklack: stoppring (d 7.5) med urtagning, tryckyta i mitten
module plunger(x) {
    translate([x, by, 0]) difference() {
        translate([0,0,stop_z]) cylinder(d = 7.5, h = cap_bot - stop_z + 0.01);
        translate([0,0,stop_z - 1]) cylinder(d = sw_act_d + 1.0, h = 1 + recess);
    }
}

module flex_cut(x) {
    s = hinge_side;
    hx = s * (btn_w/2);                 // gångjärnskanten
    translate([x, by, cap_bot - 1]) {
        hh = top_t + 2;
        // fri kortsida
        translate([-s*(btn_w/2) - (s>0 ? slit_w : 0) + (s>0 ? 0 : 0), 0, 0])
            translate([s>0 ? -btn_w/2 - slit_w : btn_w/2, -btn_d/2 - slit_w, 0])
                cube([slit_w, btn_d + 2*slit_w, hh]);
        // långsidor, förlängda förbi gångjärnet med hinge_len
        for (sy = [-1, 1]) {
            y0 = sy > 0 ? btn_d/2 : -btn_d/2 - slit_w;
            x0 = s > 0 ? -btn_w/2 - slit_w : -btn_w/2 - hinge_len;
            translate([x0, y0, 0]) cube([btn_w + slit_w + hinge_len, slit_w, hh]);
            // rundad slitsände (avlastningshål)
            translate([s * (btn_w/2 + hinge_len), y0 + slit_w/2, 0]) cylinder(d = relief_d, h = hh);
        }
    }
    // fjäderzon: tunnas underifrån till spring_t, med rundade kanter
    gx0 = x + (s > 0 ? btn_w/2 : -btn_w/2 - hinge_len);
    hull() for (dx = [groove_r, hinge_len - groove_r])
        translate([gx0 + dx, by - btn_d/2, cap_bot - 1])
            rotate([-90,0,0]) cylinder(r = groove_r, h = btn_d, $fn = 24);
    translate([gx0 + groove_r, by - btn_d/2, cap_bot - 1])
        cube([hinge_len - 2*groove_r, btn_d, 1 + top_t - spring_t]);
    hull() for (dx = [groove_r, hinge_len - groove_r])
        translate([gx0 + dx, by - btn_d/2, cap_bot + (top_t - spring_t) - groove_r])
            rotate([-90,0,0]) cylinder(r = groove_r, h = btn_d, $fn = 24);
}

// urtag i bakväggen för kabelstrumpan
function sleeve_x() = cable_exit_x < 0 ? screw_x(0) + 5.5 : screw_x(NB) - 5.5;
function sdir() = cable_exit_x < 0 ? 1 : -1;
relief_y = [14.0, 10.0, 14.0];   // sicksack-pinnarnas Y-läge (G)
module sleeve_notch() {
    translate([sleeve_x(), D - wall - 1, lid_t - 1]) {
        translate([-sleeve_d/2 - 0.2, 0, 0]) cube([sleeve_d + 0.4, wall + 2, 1 + sleeve_d/2 + 0.2]);
        translate([0, 0, 1 + sleeve_d/2 + 0.2]) rotate([-90,0,0]) cylinder(d = sleeve_d + 0.4, h = wall + 2);
    }
}

// ================= BOTTENLOCK =================
module bottom_part() {
    difference() {
        union() {
            linear_extrude(lid_t) rrect2(W, D, corner_r);
            // styrkant
            difference() {
                translate([wall + fit_clear, wall + fit_clear, lid_t - 0.01])
                    linear_extrude(lip_h) rrect2(W - 2*(wall+fit_clear), D - 2*(wall+fit_clear), max(corner_r - wall, 0.5));
                translate([wall + fit_clear + 1.2, wall + fit_clear + 1.2, 0])
                    cube([W - 2*(wall + fit_clear + 1.2), D - 2*(wall + fit_clear + 1.2), lid_t + lip_h + 1]);
                for (k = [0:NB]) translate([screw_x(k) - 1.0, 0, 0]) cube([2.0, D, lid_t + lip_h + 1]);
                translate([sleeve_x() - 3, D - wall - 3, 0]) cube([6, 4, lid_t + lip_h + 1]);
            }
            for (i = [0:NB-1]) switch_holder(bx(i));
            strain_relief();
        }
        // skruvhål med försänkning underifrån
        for (k = [0:NB]) translate([screw_x(k), by, -0.01]) {
            cylinder(d = screw_clear, h = lid_t + 1);
            cylinder(d1 = screw_head, d2 = screw_clear - 0.01, h = (screw_head - screw_clear)/2);
        }
        for (i = [0:NB-1]) switch_cut(bx(i));
        // kabelkanal på undersidan
        cx0 = min(sleeve_x(), bx(0)) - 3;
        cx1 = max(sleeve_x(), bx(NB-1)) + 3;
        translate([cx0, chan_y - chan_w/2, -0.01]) cube([cx1 - cx0, chan_w, chan_d]);
        // genomföring för ledarna ner till kanalen (efter dragavlastningen)
        translate([sleeve_x() + sdir()*11.5 - 1.5, chan_y - 1.5, -1]) cube([3, 2.0, lid_t + 2]);
    }
}

module switch_holder(x) {
    o = sw_pocket + 2*holder_wall;
    translate([x, by, 0]) difference() {
        translate([-o/2, -o/2, lid_t - 0.01]) cube([o, o, holder_top - lid_t + 0.01]);
        // ficka
        translate([-sw_pocket/2, -sw_pocket/2, 0]) cube([sw_pocket, sw_pocket, holder_top - ledge_t]);
        // hål för switchens trycktapp
        translate([0, 0, 0]) cylinder(d = sw_act_d + 0.6, h = holder_top + 1);
        // spår för benen (X-sidorna)
        for (sx = [-1, 1]) translate([sx * (o/2) - 1.5, -o/2 + 1.6, 0])
            cube([3, o - 3.2, sw_base_z + 1.2]);
    }
    // friktionsribbor på Y-sidorna
    for (sy = [-1, 1]) translate([x - 1.5, by + sy*(sw_pocket/2) - (sy > 0 ? crush_rib : 0), sw_base_z + 0.6])
        cube([3, crush_rib, holder_top - ledge_t - sw_base_z - 0.6]);
}

module switch_cut(x) {
    translate([x, by, 0]) {
        translate([-sw_pocket/2, -sw_pocket/2, -0.01]) cube([sw_pocket, sw_pocket, lid_t + 0.1]);
        // genomföring för benen (X-sidorna)
        for (sx = [-1, 1], sy = [-1, 1])
            translate([sx > 0 ? sw_pocket/2 - 0.1 : -sw_pocket/2 - 1.1, sy*2.25 - 0.6, -0.01])
                cube([1.2, 1.2, lid_t + 0.1]);
        // urtag underifrån för utböjda ben + lödning
        translate([-5.5, -3.75, -0.01]) cube([11, 7.5, sw_base_z]);
        // anslutning till kabelkanalen
        translate([-1.5, chan_y - by - chan_w/2, -0.01]) cube([3, by - chan_y + chan_w/2 - 3, chan_d]);
    }
}

// sicksack-pinnar som kabelstrumpan flätas runt
module strain_relief() {
    for (j = [0:2])
        translate([sleeve_x() + sdir()*(3 + j*3.0), relief_y[j], lid_t - 0.01])
            cylinder(d = 2.0, h = 3.5);
}

// ================= VAL =================
module top_print() { translate([tab_len, D, panel_h]) rotate([180, 0, 0]) top_part(); }

if (part == "top" || part == "test_top") top_print();
else if (part == "bottom" || part == "test_bottom") bottom_part();
else {
    color("#333") top_part();
    color("#999") bottom_part();
}

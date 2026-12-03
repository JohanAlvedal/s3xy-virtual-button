// ============================================================
//  S3XY knapppanel – 4 flexknappar + skruvat bottenlock
//  Parametrisk v1. Alla mått i mm.
//  (G) = gissning, mät/justera innan utskrift.
// ============================================================

/* [Vad ska ritas] */
part = "all";            // "shell" | "lid" | "all" | "assembly"

/* [Knapplayout] */
btn_cols   = 4;          // knappar per rad (G: 4 i rad)
btn_rows   = 1;          // rader (2 + cols=2 ger 2x2)
btn_size   = 15;         // knapplattans sida (G)
btn_pitch  = 22;         // c/c mellan knappar (G)
edge       = 10;         // från ytterkant till knapplatta (plats för skruvtorn)
engrave_numbers = true;  // gravera 1–4 på knapparna
engrave_depth   = 0.6;

/* [Hölje] */
top_t      = 2.0;        // tjocklek på ovansidan
wall       = 2.0;        // väggtjocklek
height     = 13;         // total höjd skal (exkl. lock)
corner_r   = 3;          // rundning av hörn (i plan)

/* [Flexknapp] */
slot_w     = 1.0;        // spalt runt knappen (>= 2x munstycke)
hinge_len  = 4;          // hur långt sidospalterna går förbi knappen (längre = mjukare)
hinge_t    = 1.2;        // tunnad gångjärnstjocklek
plunger_d  = 4;          // tapp som trycker på mikrobrytaren
press_gap  = 0.3;        // luft mellan tapp och brytare i viloläge

/* [Mikrobrytare 6x6x5] */
sw_body    = 6.0;
sw_height  = 5.0;        // inkl. knapp (G: 5 mm-varianten)
sw_pocket_clear = 0.2;
sw_pocket_depth = 1.0;
sw_leg_pitch_x  = 6.5;   // benavstånd (standard 6.5 x 4.5)
sw_leg_pitch_y  = 4.5;

/* [Bottenlock] */
lid_t      = 2.5;
lip_h      = 2.0;        // styrkant som går upp innanför väggen
fit_clear  = 0.2;        // spel mellan styrkant och vägg

/* [Skruvar] */
screw_hole   = 2.5;      // borrhål i torn: 2.5 = M3 självgängande, 4.0 = M3 insats
screw_clear  = 3.4;      // genomgående hål i lock
screw_head_d = 6.0;      // försänkning
boss_r       = 3.5;

/* [Kabel] */
cable_d    = 6.0;        // kabelstrumpa (G)
cable_side = "back";     // "back" | "left" | "right"

$fn = 48;

// ---------- härledda mått ----------
W = (btn_cols-1)*btn_pitch + btn_size + 2*edge;
D = (btn_rows-1)*btn_pitch + btn_size + 2*edge;
lid_top  = lid_t;
sw_top   = lid_top - sw_pocket_depth + sw_height;
cap_bot  = lid_top + height - top_t;           // undersida knapplatta (z)
plunger_len = cap_bot - (sw_top + press_gap);

echo(str("Panel yttermått: ", W, " x ", D, " x ", height + lid_t, " mm"));
echo(str("Tapplängd: ", plunger_len, " mm"));
assert(plunger_len > 1, "Höljet är för lågt för brytaren – öka height");

function btn_pos(i, j) = [edge + btn_size/2 + i*btn_pitch,
                          edge + btn_size/2 + j*btn_pitch];
bi = wall + boss_r - 0.6;   // tornen går in i väggen (undviker tangerande ytor)
boss_pos = [[bi, bi], [W-bi, bi],
            [bi, D-bi], [W-bi, D-bi]];

module rrect(w, d, h, r) {
    linear_extrude(h) offset(r) offset(-r) square([w, d]);
}

// ---------- skal ----------
module shell() {
    z0 = lid_top;
    difference() {
        union() {
            difference() {
                translate([0,0,z0]) rrect(W, D, height, corner_r);
                translate([wall, wall, z0-1])
                    rrect(W-2*wall, D-2*wall, height-top_t+1, max(corner_r-wall, 0.5));
            }
            // skruvtorn
            for (p = boss_pos) translate([p[0], p[1], z0])
                cylinder(r=boss_r, h=height);
            // tappar under knapparna
            for (i=[0:btn_cols-1], j=[0:btn_rows-1]) {
                p = btn_pos(i,j);
                translate([p[0], p[1], cap_bot - plunger_len])
                    cylinder(d=plunger_d, h=plunger_len + 0.01);
            }
        }
        // skruvhål
        for (p = boss_pos) translate([p[0], p[1], z0-1])
            cylinder(d=screw_hole, h=height - top_t + 0.5);
        // flexknappar
        for (i=[0:btn_cols-1], j=[0:btn_rows-1]) flex_cut(btn_pos(i,j), i + j*btn_cols + 1);
        // kabelurtag (U-spår från underkant, låses av locket)
        cable_cut();
    }
}

// U-format spår runt knappen; gångjärnet ligger mot +Y (bakkant)
module flex_cut(p, n) {
    s = btn_size;
    ztop = lid_top + height;
    translate([p[0], p[1], 0]) {
        // framkant
        translate([-s/2 - slot_w, -s/2 - slot_w, cap_bot - 1])
            cube([s + 2*slot_w, slot_w, top_t + 2]);
        // sidor (förlängda förbi knappen = gångjärnslängd)
        for (sx = [-1, 1])
            translate([sx > 0 ? s/2 : -s/2 - slot_w, -s/2 - slot_w, cap_bot - 1])
                cube([slot_w, s + slot_w + hinge_len, top_t + 2]);
        // tunnat gångjärn underifrån
        translate([-s/2, s/2, cap_bot - 1])
            cube([s, hinge_len, 1 + (top_t - hinge_t)]);
        // gravyr
        if (engrave_numbers)
            translate([0, -1, ztop - engrave_depth])
                linear_extrude(engrave_depth + 0.1)
                    text(str(n), size = s*0.45, halign="center", valign="center",
                         font="Liberation Sans:style=Bold");
    }
}

module cable_cut() {
    h = cable_d;
    if (cable_side == "back")
        translate([W/2 - cable_d/2, D - wall - 1, lid_top - 1]) cable_u(h);
    else if (cable_side == "left")
        translate([-1, D/2 + cable_d/2, lid_top - 1]) rotate([0,0,-90]) cable_u(h);
    else
        translate([W + 1, D/2 - cable_d/2, lid_top - 1]) rotate([0,0,90]) cable_u(h);
}
module cable_u(h) {
    cube([cable_d, wall + 2, 1 + h - cable_d/2]);
    translate([cable_d/2, 0, 1 + h - cable_d/2]) rotate([-90,0,0])
        cylinder(d=cable_d, h=wall + 2);
}

// ---------- lock ----------
module lid() {
    difference() {
        union() {
            rrect(W, D, lid_t, corner_r);
            // styrkant
            difference() {
                translate([wall + fit_clear, wall + fit_clear, lid_t - 0.01])
                    rrect(W - 2*(wall+fit_clear), D - 2*(wall+fit_clear), lip_h,
                          max(corner_r - wall, 0.5));
                translate([wall + fit_clear + 1.6, wall + fit_clear + 1.6, lid_t - 1])
                    cube([W - 2*(wall+fit_clear+1.6), D - 2*(wall+fit_clear+1.6), lip_h + 2]);
                for (p = boss_pos) translate([p[0], p[1], 0])
                    cylinder(r=boss_r + 0.4, h=lid_t + lip_h + 1);
                // öppning i styrkanten för kabeln
                translate([0,0,0]) cable_lip_gap();
            }
        }
        // skruvhål + försänkning (undersidan)
        for (p = boss_pos) translate([p[0], p[1], -1]) {
            cylinder(d=screw_clear, h=lid_t + 2);
            cylinder(d1=screw_head_d + 2, d2=screw_clear, h=1 + (screw_head_d - screw_clear)/2 + 1);
        }
        // fickor för mikrobrytare
        for (i=[0:btn_cols-1], j=[0:btn_rows-1]) {
            p = btn_pos(i,j);
            translate([p[0], p[1], lid_t - sw_pocket_depth]) {
                pk = sw_body + 2*sw_pocket_clear;
                translate([-pk/2, -pk/2, 0]) cube([pk, pk, 2]);
                // spår för ben som böjs ut åt sidorna (X)
                for (sx=[-1,1], sy=[-1,1])
                    translate([sx*(pk/2 + 1.25) - 1.25 , sy*sw_leg_pitch_y/2 - 0.7, 0])
                        cube([2.5, 1.4, 2]);
            }
        }
    }
}
module cable_lip_gap() {
    g = cable_d + 1;
    if (cable_side == "back")
        translate([W/2 - g/2, D - wall - 4, 0]) cube([g, 5, lid_t + lip_h + 1]);
    else if (cable_side == "left")
        translate([wall - 1, D/2 - g/2, 0]) cube([5, g, lid_t + lip_h + 1]);
    else
        translate([W - wall - 4, D/2 - g/2, 0]) cube([5, g, lid_t + lip_h + 1]);
}

// ---------- utskriftsläge ----------
// Skalet skrivs ut med ovansidan mot byggplattan (snygg yta, flexer i XY-led).
module shell_print() { translate([0, D, lid_top + height]) rotate([180,0,0]) shell(); }

if (part == "shell") shell_print();
else if (part == "lid") lid();
else if (part == "all") { shell_print(); translate([0, D + 10, 0]) lid(); }
else if (part == "assembly") {
    color("dimgray") shell();
    color("silver") lid();
}

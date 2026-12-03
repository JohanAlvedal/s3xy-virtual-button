// S3XY slim panel V2, mm.  Utgår från hardware/button-panel/S3XY_panel_V1.scad.
// Integrerade bladfjäderknappar i ovandelen (locket). ALLT monteras i bottendelen:
// 6x6x5-brytare, ESP32-C3 Super Mini i mitten och kablage. Ovandelen snäpps på och skruvas.
//
// part: "top" | "bottom" | "assembly"  (använder n_buttons och tabs nedan)
//       "test_top" | "test_bottom" | "test_assembly" = 2 knappar + C3, utan flikar
// Antal knappar är en parameter: 2, 3, 4 ... Panelen växer 46 mm per knapp.
//
// (MÄT) = brytarmått som inte är uppmätta än. Typiska värden för 6x6x5 THT tactile switch.
part = "assembly";
$fn = 40;

/* [Spec – fasta mått] */
n_buttons = 4;         // 4 ger 192 mm kropp / 203,5 mm med flikar (spec)
tabs_on   = true;      // monteringsflikar i ändarna (5,75 mm per sida)
pitch     = 46;        // c/c mellan knappar
end_margin = 27;       // yttersta knappcentrum till kroppens ände (ger 192 vid 4 knappar)
c3_inside = true;      // ESP32-C3 Super Mini i mitten (Johans val 2026-12-01)
depth   = c3_inside ? 28 : 20;   // 28 mm krävs för C3 (22,9 mm) med USB ut på långsidan
height  = 11;          // monterad höjd
wall    = 1.8;
base_t  = 2.0;         // bottenlock
roof    = 1.2;         // fjädertjocklek (hela taket)
slit    = 0.65;
button_w = 24;  button_l = 12;

/* [Brytare 6x6x5 (MÄT)] */
sw_body    = 6.0;      // kroppens bredd/djup
sw_body_h  = 3.25;     // uppmätt 2026-12-01: kroppens höjd utan tapp
sw_h       = 4.54;     // uppmätt: total höjd inkl. tapp (intryckt 4.29)
sw_plunger_d = 3.5;    // (MÄT) tappens diameter
sw_travel  = 0.25;     // uppmätt: 4.54 - 4.29
sw_leg_x   = 6.5;      // (MÄT) benavstånd över kroppen (benen sitter på X-sidorna)
sw_leg_y   = 4.5;      // (MÄT) benavstånd längs sidan
sw_leg_len = 3.5;      // (MÄT) benlängd under kroppen
pocket     = 6.35;     // invändig ficka (spec)

/* [Montering i lock] */
/* [Knappstil] */
button_style = "caps"; // "caps" = lösa kåpor C2 (prototyp 2026-12-03), "flex" = integrerade bladfjädrar
labels   = ["S", "3", "X", "Y"];
cap_w    = 28;         // kåpans bredd (X) utan sneda ändar
cap_d    = 18;         // kåpans djup (Y)
cap_slant = 6;         // snedskurna ändar, spetsiga ytterkåpor (som Center Console)
cap_clear = 0.3;       // spel mellan kåpa och hål i ovandelen
flange   = 1.2;        // flänsens utstick under taket (håller kvar kåpan)
flange_t = 1.0;        // flänsens tjocklek
cap_above = 3.5;       // kåpans höjd över panelens ovansida (raka sidan + fas)
cap_dome  = 0.8;       // välvning
engrave   = 0.8;       // försänkta tecken (4 lager à 0,2)
label_size = 10;
label_font = "Liberation Sans:style=Bold";   // välj ett typsnitt som finns på din dator, t.ex. "Arial:style=Bold"
groove_w  = 11;        // urtag under kåpan för brytarens snäppväggar
groove_h  = 1.5;

caps = button_style == "caps";
sw_y       = caps ? 0 : -3;   // brytarens/tappens Y (kåpor: mitt i djupet, V1: -3)
sw_rot     = 90;       // brytaren vriden 90°: benen pekar fram/bak mot kabelkanalen (Johan 2026-12-01). 0 = som V1
act_gap    = 0.15;     // luft tapp–brytare i vila (minska till 0.05 om den inte klickar)
overtravel = 0.15;     // extra slag efter klick innan stoppet tar
// brytarens underkant: kåpans undersida trycker direkt på brytaren (kåpor), annars som V1
sw_base_z  = caps ? (height - roof - flange_t) - act_gap - sw_h : 3.8;
snap_lip   = 0.5;      // låsklackens överhäng över kroppens kant
retainer_t = 1.2;      // snäppväggens tjocklek (fjädrar vid montering)

/* [Skruvar M2] */
pilot_d = 1.7;  clear_d = 2.3;  cb_d = 4.2;  cb_depth = 1.1;  boss_r = 3;

/* [ESP32-C3 Super Mini (MÄT)] */
pcb_l = 22.9;          // uppmätt 2026-12-03: kortets djup (utan USB), USB-änden mot bakväggen
pcb_w = 18.2;          // uppmätt 2026-12-03
usb_protrude = 1.8;    // uppmätt: USB-C sticker ut förbi kortkanten (går in i väggens hål)
pcb_t = 1.0;           // (MÄT)
pcb_under = 1.5;       // lödutrymme under kortet
usb_comp_h = 3.2;      // (MÄT) USB-C-uttagets höjd över kortet
pcb_clear = 0.3;       // spel runt kortet i X
usb_notch = true;      // öppet spår under USB-hålet så ovandelen kan sänkas över kontakten
usb_w = 9.4;  usb_h = 3.8;  plug_w = 12.5;  plug_h = 6.5;  wall_at_usb = 0.8;

/* [Kabel] */
sleeve_d   = 3.0;      // flätad strumpa (bara utan C3 inuti)
chan_w     = 2.5;  chan_d = 0.8;  chan_y = 5;   // kabelkanal i lockets ovansida
fit = 0.2;             // spel mellan lock och vägg

/* [Snäpplås (kombineras med skruvarna)] */
hook_h   = 4.5;        // krokens höjd över locket (längre = fjädrar utan att spricka)
hook_t   = 1.4;        // tjocklek (fjädrar inåt vid montering)
hook_w   = 8.0;
hook_bump = 0.75;      // utstick (0,55 mm överlapp mot väggen + spelet)
recess_d = 0.9;        // urtag i väggen

/* [Överslagsstopp] */
stop_top_w  = 3.0;     // stoppklossens topp (X och Y)
stop_foot_w = 5.0;     // bred fot för styvhet
stop_foot_h = 2.0;

// ---------- härlett: layout ----------
is_test = (part == "test_top" || part == "test_bottom" || part == "test_assembly" || part == "test_caps");
NB   = is_test ? 2 : n_buttons;
tabs = is_test ? false : tabs_on;
nl   = floor(NB/2);                 // knappar till vänster om C3
// råpositioner: C3 i x=0, knapparna på var sin sida med normal delning
raw  = c3_inside ? concat([for (i = [0:nl-1]) -pitch/2 - (nl-1-i)*pitch],
                          [for (i = [0:NB-nl-1]) pitch/2 + i*pitch])
                 : [for (i = [0:NB-1]) (i - (NB-1)/2)*pitch];
shift = -(raw[0] + raw[NB-1])/2;    // centrera kroppen
centers = [for (x = raw) x + shift];
c3_x = shift;                       // C3:ans X (0 vid jämnt antal knappar)
W    = (centers[NB-1] - centers[0]) + 2*end_margin;
total_width = W + (tabs ? 11.5 : 0);
// skruvar [x, y]: ändar + mellan knappar (ej över C3) + två torn bakom C3:ans sidor
mids = [for (i = [0:NB-2]) if (!(c3_inside && i == nl-1)) (centers[i] + centers[i+1])/2];
end_screw = caps ? 4.5 : 7;          // kåpornas fläns kräver att ändskruvarna flyttas utåt
screws = concat([[-W/2 + end_screw, 0], [W/2 - end_screw, 0]], [for (x = mids) [x, 0]],
                (c3_inside && !caps) ? [[c3_x - 12.5, 9.2], [c3_x + 12.5, 9.2]] : []);
cx = W/2 - 12;                      // kabelutgång (bara utan C3 inuti)
roof_under = height - roof;                 // 9.8
pcb_y1  = depth/2 - wall;                   // (C3 ligger i x = c3_x)                   // USB-änden mot bakväggens insida
pcb_y0  = pcb_y1 - pcb_l;                   // antennänden
echo(str("C3: kort ", pcb_w, " x ", pcb_l, " mm, USB-uttagets front ", usb_protrude - wall,
         " mm från ytterväggen (0 = jäms), fritt fram till framväggens insida ", pcb_y0 - (-depth/2 + wall), " mm"));
assert(pcb_y0 - 0.8 > -depth/2 + wall, "Kortet får inte plats – öka depth");
pcb_z   = base_t + pcb_under;
usb_cz  = pcb_z + pcb_t + usb_comp_h/2;
sw_top  = sw_base_z + sw_h;                 // 8.8
act_bot = sw_top + act_gap;
hinge_y = button_l/2;                       // tungan sitter fast längs bakkanten
stop_y  = caps ? 0 : -4.5;                  // stopp (kåpor: under kåpan, V1: nära tungans fria kant)
cap_under = roof_under - flange_t;          // kåpans undersida i vila
// stoppet ligger längre från gångjärnet än tappen -> skala med hävarmen
stop_gap = caps ? act_gap + sw_travel + overtravel
                : (act_gap + sw_travel + overtravel) * (hinge_y - stop_y) / (hinge_y - sw_y);
stop_top = (caps ? cap_under : roof_under) - stop_gap;

echo(str("Panel V2: ", NB, " knappar, ", total_width, " (kropp ", W, ") x ", depth, " x ", height, " | ", len(screws), " skruvar",
         caps ? " | kåpor C2" : str(" | tapp ", roof_under - act_bot, " mm"), " | stopptopp z=", stop_top,
         " | knappslag vid tapp innan stopp ", act_gap + sw_travel + overtravel, " mm"));
assert(caps || act_bot < roof_under - 0.3, "Tappen blir för kort – sänk sw_base_z");

module rr(w, d, r) { hull() for (x = [-w/2 + r, w/2 - r]) for (y = [-d/2 + r, d/2 - r]) translate([x, y]) circle(r); }
module plate(w, d, r, z, h) { translate([0, 0, z]) linear_extrude(h) rr(w, d, r); }

// ================= KÅPOR (C2) =================
// parallellogram med sneda ändar, ytterkåporna spetsiga (‹ ›) som Center Console
// Vänstra halvan: '‹' på yttersta kåpan, '/' på övriga. Högra halvan speglas (› och \\), som originalet.
module keyshape_l(outer, w, d) {
    sl = cap_slant;
    polygon(outer
        ? [[-w/2, d/2], [-w/2 - sl/2, 0], [-w/2, -d/2], [w/2 - sl/2, -d/2], [w/2 + sl/2, d/2]]
        : [[-w/2 + sl/2, d/2], [-w/2 - sl/2, -d/2], [w/2 - sl/2, -d/2], [w/2 + sl/2, d/2]]);
}
module keyshape(i, w = cap_w, d = cap_d) {
    mid = c3_inside ? c3_x : 0;
    if (centers[i] > mid) mirror([1, 0]) keyshape_l(i == NB - 1, w, d);
    else keyshape_l(i == 0, w, d);
}
// En kåpa i utskriftsläge: undersidan (flänsen) på plattan, toppen uppåt. Inga överhäng.
module cap(i) {
    straight = flange_t + roof + 0.6 + 0.5;    // rak del genom taket + slag
    top_z = flange_t + roof + cap_above;
    difference() {
        union() {
            linear_extrude(flange_t) offset(flange) keyshape(i);
            hull() {
                linear_extrude(straight) keyshape(i);
                translate([0, 0, top_z - 0.01]) linear_extrude(0.01) offset(-1.0) keyshape(i);
                translate([0, 0, top_z + cap_dome - 0.01]) scale([1, 0.45, 1]) cylinder(r = cap_w/2 - 1, h = 0.01, $fn = 64);
            }
        }
        // försänkt tecken (läses framifrån)
        translate([0, 0, top_z - engrave]) linear_extrude(cap_dome + engrave + 1)
            text(labels[i % len(labels)], size = label_size, halign = "center", valign = "center",
                 font = label_font);
        // urtag för brytarens snäppväggar; mitten (Ø3) lämnas och trycker på brytaren
        translate([0, sw_y, -0.01]) difference() {
            translate([-groove_w/2, -groove_w/2, 0]) cube([groove_w, groove_w, groove_h]);
            cylinder(d = 3.0, h = groove_h + 0.1);
        }
    }
}
module caps_print() { for (i = [0:NB-1]) translate([(i - (NB-1)/2) * (cap_w + cap_slant + 2*flange + 4), 0, 0]) cap(i); }
module caps_assembled() { for (i = [0:NB-1]) translate([centers[i], 0, cap_under]) cap(i); }

// ================= OVANDEL =================
module top() {
    difference() {
        union() {
            difference() {
                plate(W, depth, 2, base_t, height - base_t);
                plate(W - 2*wall, depth - 2*wall, 0.6, base_t - 0.1, height - roof - base_t + 0.1);
            }
            // monteringsflikar (som V1, förenklade)
            if (tabs) for (s = [-1, 1]) translate([s*(W/2 + 2), 0, base_t]) linear_extrude(3) rr(7.5, depth, 1.5);
            for (p = screws) translate([p[0], p[1], base_t]) cylinder(h = height - base_t, r = boss_r);
            // tryckklackar som håller ned C3-kortet vid antennänden
            if (c3_inside) for (s = [-1, 1])
                translate([c3_x + (s > 0 ? pcb_w/2 - 1.7 : -pcb_w/2 + 0.2), pcb_y0 + 0.3, pcb_z + pcb_t + 0.1])
                    cube([1.5, 1.5, roof_under - (pcb_z + pcb_t + 0.1) + 0.01]);
            // trycktapp mitt över brytaren
            if (!caps) for (x = centers) translate([x, sw_y, act_bot]) cylinder(h = roof_under - act_bot + 0.01, d = 3.0);
        }
        // hål för kåporna (kåpan fyller hålet, flänsen ligger under taket)
        if (caps) for (i = [0:NB-1]) translate([centers[i], 0, roof_under - 0.5]) linear_extrude(roof + 1)
            offset(cap_clear) keyshape(i);
        if (!caps) for (x = centers) {
            // U-slits, öppen på tre sidor, gångjärn längs bakkanten (y = +6)
            for (s = [-1, 1]) translate([x + s*(button_w/2 + slit/2), 0, 9.6]) cube([slit, button_l + slit, 3], center = true);
            translate([x, -button_l/2, 9.6]) cube([button_w + 2*slit, slit, 3], center = true);
            // rundade slitsändar vid gångjärnet
            for (s = [-1, 1]) translate([x + s*(button_w/2 + slit/2), button_l/2, 9.5]) cylinder(h = 2, r = 0.65);
        }
        for (p = screws) translate([p[0], p[1], base_t - 0.2]) cylinder(h = 6.5, d = pilot_d);
        // USB-C genom bakväggen
        if (c3_inside) {
            translate([c3_x, depth/2 - wall - 1, usb_cz]) rotate([-90, 0, 0])
                linear_extrude(wall + 2) offset(usb_h/2 - 0.01) offset(-(usb_h/2 - 0.01)) square([usb_w, usb_h], center = true);
            usb_recess();
            // spår nedåt under USB-hålet: ovandelen kan sänkas rakt ned över den utstickande
            // kontakten när kortet redan ligger på plats i bottendelen. Fylls av en klack på bottendelen.
            if (usb_notch) translate([c3_x - usb_w/2, depth/2 - wall - 1, base_t - 0.1])
                cube([usb_w, wall + 2, usb_cz - (base_t - 0.1)]);
        }
        for (h = hooks) at_hook(h) recess_local();
        // kabelutgång i bakväggen, öppen nedåt (låses av locket)
        if (!c3_inside) translate([cx, depth/2 - wall/2, base_t - 0.1]) {
            translate([-(sleeve_d + 0.4)/2, -wall, 0]) cube([sleeve_d + 0.4, 2*wall, sleeve_d/2 + 0.6]);
            translate([0, -wall, sleeve_d/2 + 0.6]) rotate([-90, 0, 0]) cylinder(d = sleeve_d + 0.4, h = 2*wall);
        }
    }
}

// ================= BOTTENLOCK =================
module switch_holder(x) {
    translate([x, sw_y, 0]) {
        p = pocket/2;                  // 3.175
        body_top = sw_base_z + sw_body_h;
        rotate([0, 0, sw_rot]) {
        // stödplatta under kroppens mitt (benen fria i hörnen)
        translate([-2.2, -1.8, base_t - 0.01]) cube([4.4, 3.6, sw_base_z - base_t + 0.01]);
        // snäppväggar på Y-sidorna (inga ben där) med låsklack över kroppens kant
        for (s = [-1, 1]) {
            y0 = s > 0 ? p : -p - retainer_t;
            translate([-4.0, y0, base_t - 0.01]) cube([8.0, retainer_t, body_top + 0.6 - base_t + 0.01]);
            // låsklack: plan undersida vid kroppens ovankant, 45° infasning uppåt
            translate([0, s*p, body_top]) hull() {
                translate([-3.0, s > 0 ? -snap_lip : 0, 0]) cube([6.0, snap_lip, 0.01]);
                translate([-3.0, s > 0 ? 0 : -0.01, snap_lip]) cube([6.0, 0.01, 0.01]);
            }
        }
        // styrklackar på X-sidorna, mellan benen
        for (s = [-1, 1]) translate([s > 0 ? p : -p - 1.0, -1.3, base_t - 0.01])
            cube([1.0, 2.6, sw_base_z + 2.5 - base_t]);
        }
        // överslagsstopp nära tungans fria kant
        for (s = [-1, 1]) translate([s*8, stop_y - sw_y, base_t - 0.01]) stop_block();
    }
}

// kraftigt stopp: 3x3 mm kloss med 5x5 mm fot (ersätter V1:s Ø2,5-pinnar)
module stop_block() {
    h = stop_top - base_t + 0.01;
    hull() {
        translate([-stop_foot_w/2, -stop_foot_w/2, 0]) cube([stop_foot_w, stop_foot_w, 0.01]);
        translate([-stop_top_w/2, -stop_top_w/2, stop_foot_h]) cube([stop_top_w, stop_top_w, 0.01]);
    }
    translate([-stop_top_w/2, -stop_top_w/2, 0]) cube([stop_top_w, stop_top_w, h]);
}

// ---------- snäpplås ----------
// Krok i lokala koordinater: tungan står i +Z från locket, ytterytan vid y=0, kroken pekar mot +Y (väggen).
module hook_local() {
    translate([-hook_w/2, -hook_t, 0]) cube([hook_w, hook_t, hook_h]);
    rotate([90, 0, 90]) translate([0, 0, -hook_w/2]) linear_extrude(hook_w)
        polygon([[-0.01, hook_h - 1.3], [hook_bump, hook_h - 1.3], [hook_bump, hook_h - 0.9], [-0.01, hook_h]]);
}
module recess_local() {
    translate([-(hook_w + 0.6)/2, -0.01, hook_h - 1.4]) cube([hook_w + 0.6, recess_d + 0.01, 1.7]);
}
// Krokar [x, y, vinkel]: bak vid varje knapp, fram vid skruvarna mellan knapparna och i ändarna,
// samt en på varje gavel.
yb = depth/2 - wall - fit;  xe = W/2 - wall - fit;
hooks = concat([for (x = centers) [x, yb, 0]],
               [for (x = mids) [x, -yb, 180]],
               (c3_inside && caps) ? [[c3_x - 12, -yb, 180], [c3_x + 12, -yb, 180]] : [],
               caps ? [] : [[screws[0][0], -yb, 180], [screws[1][0], -yb, 180]],
               [[xe, -7, -90], [-xe, -7, 90]]);
module at_hook(h) { translate([h[0], h[1], base_t]) rotate([0, 0, h[2]]) children(); }

// C3-vagga i bottendelen: klossar under kortändarna, styrningar längs sidorna, anslag fram
module usb_recess() {
    translate([c3_x, depth/2 - wall + wall_at_usb, usb_cz]) rotate([-90, 0, 0])
        linear_extrude(wall) offset(2) offset(-2) square([plug_w, plug_h], center = true);
}
// fyller spåret under USB-hålet (sitter på bottendelen, går upp i ovandelens bakvägg)
module usb_filler() {
    difference() {
        translate([c3_x - usb_w/2 + 0.15, depth/2 - wall, base_t - 0.01])
            cube([usb_w - 0.3, wall, (usb_cz - usb_h/2) - base_t + 0.01]);
        usb_recess();
    }
}
module c3_cradle() { translate([c3_x, 0, 0]) {
    for (y = [pcb_y0, pcb_y1 - 1.5]) translate([-5, y, base_t - 0.01]) cube([10, 1.5, pcb_under + 0.01]);
    for (s = [-1, 1]) translate([s > 0 ? pcb_w/2 + pcb_clear : -pcb_w/2 - pcb_clear - 1.0, -4, base_t - 0.01])
        cube([1.0, 8, pcb_under + pcb_t + 0.8]);
    translate([-4, pcb_y0 - 0.15 - 0.6, base_t - 0.01]) cube([8, 0.6, pcb_under + pcb_t + 0.8]);   // anslag fram, 0,15 mm spel
} }

module bottom() {
    difference() {
        union() {
            plate(W, depth, 2, 0, base_t);
            for (x = centers) switch_holder(x);
            for (h = hooks) at_hook(h) hook_local();
            // dragavlastning: strumpan flätas sicksack runt tre pinnar
            if (!c3_inside) for (j = [0:2]) translate([cx - 3.5 - j*3.5, j % 2 == 0 ? 6.4 : 3.6, base_t - 0.01]) cylinder(h = 4, r = 1);
            if (c3_inside) c3_cradle();
            if (c3_inside && usb_notch) usb_filler();
        }
        for (p = screws) translate([p[0], p[1], 0]) {
            translate([0, 0, -0.1]) cylinder(h = base_t + 0.2, d = clear_d);
            translate([0, 0, -0.1]) cylinder(h = cb_depth + 0.1, d = cb_d);
        }
        // benslitsar genom locket (benen kan sticka igenom eller kortas)
        for (x = centers, sx = [-1, 1], sy = [-1, 1])
            translate([x, sw_y, 0]) rotate([0, 0, sw_rot])
                translate([sx*sw_leg_x/2 - 0.7, sy*sw_leg_y/2 - 0.65, -0.1]) cube([1.4, 1.3, base_t + 0.2]);
        // kabelkanal längs bakre delen
        cx1 = c3_inside ? W/2 - 4 : cx - 14;   // kanal längs hela bakre delen
        translate([-W/2 + 4, chan_y - chan_w/2, base_t - chan_d]) cube([cx1 - (-W/2 + 4), chan_w, 1]);
    }
}

// Ovandel skrivs ut med knappytan nedåt, locket med undersidan nedåt.
if (part == "top" || part == "test_top") translate([0, 0, height]) rotate([180, 0, 0]) top();
else if (part == "bottom" || part == "test_bottom") bottom();
else if (part == "caps" || part == "test_caps") caps_print();
else if (part == "bottom_preview") { color("#999") bottom(); if (c3_inside) color("green") translate([c3_x - pcb_w/2, pcb_y0, pcb_z]) cube([pcb_w, pcb_l, pcb_t]); }
else { color("#333") top(); color("#999") bottom(); if (caps) color("#555") caps_assembled(); }

// Designkoncept för S3XY-panelen – bara för bilder, inte för utskrift.
style = "A";   // A: integrerade flexknappar, upphöjda tecken
               // B: lösa knappkåpor, snedskurna som originalet, upphöjda tecken
               // C: lösa kåpor med välvd topp, infällda tecken + upphöjd kant/punkt
$fn = 48;
W = 192; D = 28; H = 11; tab = 5.75;
labels = ["S", "3", "X", "Y"];
xs = [-69, -23, 23, 69];
slant = 6;           // snedställning på knapparnas kortsidor (som originalets chevroner)

module body(h) {
    hull() for (x = [-W/2 + 3, W/2 - 3], y = [-D/2 + 3, D/2 - 3]) translate([x, y, 0]) {
        cylinder(r = 3, h = h - 1.2);
        translate([0, 0, h - 1.2]) cylinder(r1 = 3, r2 = 1.8, h = 1.2);
    }
    for (s = [-1, 1]) translate([s*(W/2 + tab/2 - 1), 0, 2]) cube([tab + 2, D, 3], center = true);
}
// parallellogram/chevron-form: i = index, ytterknapparna får '<' och '>' som originalet
module keyshape(i, w, d) {
    sl = slant;
    left  = i == 0 ? "chev" : "slant";
    right = i == 3 ? "chev" : "slant";
    polygon([
        [-w/2 + (left == "chev" ? 0 : sl/2), d/2], [-w/2 - (left == "chev" ? sl/2 : sl/2), 0], [-w/2 + (left == "chev" ? 0 : -sl/2), -d/2],
        [ w/2 + (right == "chev" ? 0 : sl/2), -d/2], [ w/2 + (right == "chev" ? sl/2 : sl/2), 0], [ w/2 + (right == "chev" ? 0 : -sl/2), d/2]
    ]);
}
module label(i, h, size = 11) {
    linear_extrude(h) text(labels[i], size = size, halign = "center", valign = "center", font = "Liberation Sans:style=Bold");
}

if (style == "A") {
    color("#2b2b2b") difference() {
        body(H);
        for (i = [0:3]) translate([xs[i], 0, H - 2]) linear_extrude(3)
            difference() { offset(0.65) keyshape(i, 36, 18); keyshape(i, 36, 18); translate([-30, 8.9]) square([60, 2]); }
    }
    color("#d8d8d8") for (i = [0:3]) translate([xs[i], -0.5, H - 0.01]) label(i, 0.8);
}
if (style == "B" || style == "C" || style == "C2") {
    color("#2b2b2b") difference() {
        body(H - 1);
        for (i = [0:3]) translate([xs[i], 0, H - 3]) linear_extrude(4) offset(0.5) keyshape(i, 38, 20);
    }
    for (i = [0:3]) translate([xs[i], 0, H - 3]) {
        if (style == "B") {
            color("#3a3a3a") hull() {
                linear_extrude(0.1) keyshape(i, 38, 20);
                translate([0, 0, 4.4]) linear_extrude(0.1) offset(-1.2) keyshape(i, 38, 20);
            }
            color("#d8d8d8") translate([0, -0.5, 4.49]) label(i, 0.9);
        } else if (style == "C2") {
            // C2: välvd topp, tecknen bara försänkta 0,8 mm (4 lager), ingen ram.
            // Skrivs ut med toppen uppåt: välvningen och fasningen ger inga överhäng.
            difference() {
                color("#3a3a3a") hull() {
                    linear_extrude(0.1) keyshape(i, 38, 20);
                    translate([0, 0, 3.6]) linear_extrude(0.1) offset(-0.8) keyshape(i, 38, 20);
                    translate([0, 0, 4.6]) scale([1, 0.5, 1]) cylinder(r = 13, h = 0.1);
                }
                color("#d8d8d8") translate([0, -0.5, 3.8]) label(i, 2, 11);
            }
        } else {
            color("#3a3a3a") difference() {
                hull() {
                    linear_extrude(0.1) keyshape(i, 38, 20);
                    translate([0, 0, 3.6]) linear_extrude(0.1) offset(-0.8) keyshape(i, 38, 20);
                    translate([0, 0, 4.6]) scale([1, 0.5, 1]) cylinder(r = 13, h = 0.1);
                }
                translate([0, -0.5, 3.6]) label(i, 2, 10);
            }
            // upphöjd kant runt tecknet + taktil punkt på '3' (som F/J på tangentbord)
            color("#d8d8d8") translate([0, -0.5, 3.4]) linear_extrude(2.0) difference() {
                offset(0.6) text(labels[i], size = 10, halign = "center", valign = "center", font = "Liberation Sans:style=Bold");
                text(labels[i], size = 10, halign = "center", valign = "center", font = "Liberation Sans:style=Bold");
            }
        }
    }
}

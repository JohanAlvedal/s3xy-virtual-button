// S3XY slim panel V1, mm. Reference envelope from uploaded 3MF.
// Simplified mounting tabs; check fit before use. No original mesh required.
part = "top"; // [top,bottom,assembly]
$fn=40;
width=192; depth=20; height=11; wall=1.8;
roof=1.2; slit=0.65; button_w=24; button_l=12;
centers=[-69,-23,23,69]; screws=[-89,-46,0,46,89];
switch_w=6.35; switch_h=5; switch_base=3.8;
module rr(w,d,r){hull() for(x=[-w/2+r,w/2-r]) for(y=[-d/2+r,d/2-r]) translate([x,y]) circle(r);}
module plate(w,d,r,z,h){translate([0,0,z]) linear_extrude(h) rr(w,d,r);}
module top(){
 difference(){
  union(){
   difference(){
    plate(width,depth,2,2,height-2);
    plate(width-2*wall,depth-2*wall,0.6,1.9,height-roof-1.9);
   }
   // Reference-width end tabs (simplified, not exact original attachment).
   for(s=[-1,1]) translate([s*98.0,0,2]) linear_extrude(3) rr(7.5,depth,1.5);
   for(x=screws) translate([x,0,2]) cylinder(h=height-2,r=3);
   // Small actuator under the free end of each spring tongue.
   for(x=centers) translate([x,-3,9.25]) cylinder(h=.7,r=1.5);
  }
  for(x=centers){
   // U-shaped slit, attached along rear edge y=+6.
   for(s=[-1,1]) translate([x+s*(button_w/2+slit/2),0,9.6]) cube([slit,button_l+slit,3],center=true);
   translate([x,-button_l/2,9.6]) cube([button_w+2*slit,slit,3],center=true);
   // Rounded relief at hinge ends.
   for(s=[-1,1]) translate([x+s*(button_w/2+slit/2),button_l/2,9.5]) cylinder(h=2,r=.65);
  }
  for(x=screws) translate([x,0,1.8]) cylinder(h=6.3,d=1.7);
  // Cable exit at rear, open to bottom.
  translate([82,9,3.5]) cube([5,5,4],center=true);
 }
}
module bottom(){
 difference(){
  union(){
   plate(width-0.35,depth-0.35,1.8,0,2);
   for(x=centers){
    // Support rails with central pin/wire clearance. Switch sits at z=3.8.
    for(s=[-1,1]) translate([x+s*2.2,-3,2.9]) cube([1.4,5.8,1.8],center=true);
    // Side retainers, open at front/back for soldered leads.
    for(s=[-1,1]) translate([x+s*(switch_w/2+.65),-3,4.0]) cube([1.3,6.4,4],center=true);
    // Overtravel stops near the tongue's free edge.
    for(s=[-1,1]) translate([x+s*8,-4.5,2]) cylinder(h=6.95,r=1.25);
   }
  }
  for(x=screws){translate([x,0,-.1]) cylinder(h=2.2,d=2.3); translate([x,0,-.1]) cylinder(h=1.1,d=4.2);}
 }
}
// Print top face down, bottom with outside face down.
if(part=="top") translate([0,0,height]) rotate([180,0,0]) top();
if(part=="bottom") bottom();
if(part=="assembly"){top();color("gray") bottom();}

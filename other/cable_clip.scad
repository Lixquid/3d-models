// Creates a cable clip to keep cables together. Twist a cable into a loop, then
// put one half into side of the clip, and the other half in the other side.
//
// Width 15mm, Height 40mm, Depth 15mm, Opening 5mm
//     Good for short cables (~1m), roughly 4mm in diameter

use <../_util.scad>;

// The horizontal width of the clip
Clip_Width = 15;
// The total height of the clip (including both loops)
Clip_Height = 40;
// The depth (number of layers printed) of the clip
Clip_Depth = 20;
// The amount of space to leave to insert cables between the end of the loop and the centre of the clip
Clip_Opening = 5;

/* [Advanced] */
// The thickness of the clip's loops
Clip_Thickness = 2;
// The radius of the corners / inner corners of the loop
Clip_Radius = 5;
// The amount to bulge out in the middle of the clip opening to stop cables accidentally sliding out
Clip_Opening_Guard = 2;

module _(){}

W = Clip_Width;
H = Clip_Height;
T = Clip_Thickness;
R = Clip_Radius;

linear_extrude(Clip_Depth) {

    // Central divider
    divider_width = W - R * 2 - T / 2 * 2;
    square([divider_width, T], center=true);

    rotate_duplicate(180) {
        // Central curve
        translate([-divider_width / 2, R]) {
            rotate(180) {
                difference() {
                    arc(R + T / 2, 90);
                    arc(R - T / 2, 90);
                }
            }
        }

        // From central divider wall
        translate([-W / 2 + T / 2, H / 4 - T * 0.25]) {
            square([T, H / 2 - R * 2 - T / 2], center=true);
        }

        // Top wall rounding
        mirror_duplicate([0, 1]) {
            translate([-W / 2 + T / 2 + R, H / 2 - T / 2 - R]) {
                rotate(90) {
                    difference() {
                        arc(R + T / 2, 90);
                        arc(R - T / 2, 90);
                    }
                }
            }
        }

        // Top wall
        translate([0, H / 2 - T / 2]) {
            square([divider_width, T], center=true);
        }

        // Descending free wall
        free_wall_height = H / 2 - R - T / 2 - Clip_Opening;
        translate([W / 2 - T / 2, Clip_Opening + free_wall_height / 2]) {
            square([T, free_wall_height], center=true);
        }
    }
}

rotate_duplicate(180, [0, 0, 1])
    translate([W / 2, Clip_Opening, Clip_Depth / 2]) {
        rotate([90, 0, 270])
            linear_extrude(T) {
                $fn = 32;
                circle_segment(Clip_Depth / 2, Clip_Opening_Guard);
            }
    }

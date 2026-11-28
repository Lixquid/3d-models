// Creates a cable clip to keep cables together. Twist a cable into a loop, then
// put one half into side of the clip, and the other half in the other side.
//
// Width 15mm, Height 40mm, Depth 15mm, Opening 5mm
//     Good for short cables (~1m), roughly 4mm in diameter

use <../_util.scad>;

// The horizontal width of the clip
CLIP_WIDTH = 15;
// The total height of the clip (including both loops)
CLIP_HEIGHT = 40;
// The depth (number of layers printed) of the clip
CLIP_DEPTH = 20;
// The amount of space to leave to insert cables between the end of the loop and the centre of the clip
CLIP_OPENING = 5;

/* [Advanced] */
// The thickness of the clip's loops
CLIP_THICKNESS = 2;
// The radius of the corners / inner corners of the loop
CLIP_RADIUS = 5;
// The amount to bulge out in the middle of the clip opening to stop cables accidentally sliding out
CLIP_OPENGUARD = 2;

module _(){}

W = CLIP_WIDTH;
H = CLIP_HEIGHT;
T = CLIP_THICKNESS;
R = CLIP_RADIUS;

linear_extrude(CLIP_DEPTH) {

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
        free_wall_height = H / 2 - R - T / 2 - CLIP_OPENING;
        translate([W / 2 - T / 2, CLIP_OPENING + free_wall_height / 2]) {
            square([T, free_wall_height], center=true);
        }
    }
}

rotate_duplicate(180, [0, 0, 1])
    translate([W / 2, CLIP_OPENING, CLIP_DEPTH / 2]) {
        rotate([90, 0, 270])
            linear_extrude(T) {
                $fn = 32;
                circle_segment(CLIP_DEPTH / 2, CLIP_OPENGUARD);
            }
    }

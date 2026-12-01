/* @customizer {
    "metadata": {
        "title": "Skadis Hook",
        "author": "Lixquid",
        "license": "CC BY-NC-SA 4.0",
        "description": "A hook that fits in an IKEA Skadis Pegboard, for other 3D printed objects to hang off.\n\nIt's kept as a separate object to avoid needing to print nasty overhangs."
    }
} */

use <../_util.scad>;

// Utilities

// Creates an opening for a Skadis hook.
// - tolerance (Number): The amount of extra space to put around the hook's dimensions.
module hook_anchor(tolerance = 0.1) {
    assert(is_num(tolerance), "tolerance must be a number");

    t = tolerance;
    t2 = tolerance * 2;

    // Add tolerance to Z to account for triple bottom tolerance
    translate([-5, 0, -23 + t2]) {
        rotate([90, 0, 0]) {
            translate([0, 0, -t - 2.5]) {
                linear_extrude(5 + t2) {
                    polygon(
                        [
                            // There's 5× tolerance at the bottom as the
                            // hook tends to stretch in that direction
                            [0, -t * 5],
                            [0, 46 + t],
                            [5, 41 + t],
                            [5, -t * 5],
                        ]
                    );
                }
                translate([2.5, 32.5 - 1 / 2, 7.5]) {
                    cube([5, 5 + 1 + t2, 5 + t2], center=true);
                }
            }
        }
    }
}

// Creates a line of Skadis Hook Anchors, spaced to fit in a Skadis pegboard.
// - count (Number): The number of hook anchors to create.
// - tolerance (Number): The amount of extra space to put around the hook's dimensions.
module hook_anchor_series(count, tolerance = 0.1) {
    spaced_duplicate(count, [00, 40, 0]) { hook_anchor(tolerance); }
}

// Actual Hook //

linear_extrude(5) {
    union() {
        polygon(
            [
                [0, 5],
                [0, 46],
                [5, 41],
                [15.5, 41],
                [15.5, 31],
                [10.5, 31],
                [10.5, 36],
                [5, 36],
                [5, 5],
                [11, 5],
                [11, 0],
                [5, 0],
            ]
        );
        intersection() {
            translate([5, 5])
                circle(r=5, $fn=32);
            square([10, 10], center=true);
        }
    }
}
linear_extrude(10) {
    translate([3.75, 32.5])
        square([2.5, 5], center=true);
    translate([2.5, 33.75])
        square([5, 2.5], center=true);
    translate([2.5, 32.5])
        circle(2.5, $fn=32);
}

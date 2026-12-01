// Creates a 2D square with the corners rounded by the given radius.
// - size (Number or [Number, Number]): The size of the square.
// - radius (Number): The radius of the corners.
module rounded_square(size, radius) {
    size = is_num(size) ? [size, size] : size;
    assert(is_list(size) && len(size) == 2, "size must be a number or a 2-element vector");
    assert(is_num(radius), "radius must be a number");
    assert(radius * 2 <= min(size.x, size.y), "radius * 2 must not exceed the smallest dimension of size");

    offset(r=radius) {
        square([size.x - radius * 2, size.y - radius * 2], center=true);
    }
}

// Duplicates the given children along the given axis.
// - axis (Vector): The axis to mirror along.
module mirror_duplicate(axis) {
    assert(is_list(axis), "axis must be a vector");
    children();
    mirror(axis) { children(); }
}

// Creates a second copy of the given children, rotated by the given angle around the given axis.
// - angle (Number): The amount to rotate the duplicate by, in degrees.
// - axis (Vector or undef): The axis to rotate around. Defaults to the Z axis.
module rotate_duplicate(angle, axis = undef) {
    assert(is_num(angle), "angle must be a number");
    assert(is_list(axis) || is_undef(axis), "axis must be a vector or undef");
    children();
    rotate(angle, axis) { children(); }
}

// Duplicates the given children the given number of times, evenly spaced along the given spacing vector.
// - count (Number): The number of copies to make.
// - spacing (Vector[3]): The distance between adjacent copies along each axis.
module spaced_duplicate(count, spacing) {
    assert(is_num(count), "count must be a number");
    assert(count >= 0, "count must not be negative");
    assert(is_list(spacing) && len(spacing) == 3, "spacing must be a 3-element vector");

    for (i = [0:count - 1]) {
        translate((i - (count - 1) / 2) * spacing) {
            children();
        }
    }
}

// Creates a 2D partially filled circle (arc).
// - radius (Number): The radius of the arc.
// - angle (Number): The angle of the arc in degrees.
module arc(radius, angle) {
    assert(is_num(radius), "radius must be a number");
    assert(is_num(angle), "angle must be a number");

    if (angle <= 0) {
        // Nothing to draw.
    } else if (angle >= 360) {
        circle(r=radius);
    } else {
        // Default to one segment per 5 degrees, like circle()'s default $fa.
        fn = $fn > 0 ? $fn : max(1, ceil(angle / 5));
        polygon(
            [
                [0, 0], // Center point
                for (i = [0:fn]) [
                    radius * cos(i * angle / fn),
                    radius * sin(i * angle / fn),
                ],
            ]
        );
    }
}

// Creates a 3D cube with the edges rounded by the given radius.
// - size (Vector[3]): The size of the cube.
// - radius (Number): The radius of the rounded edges.
module rounded_cube(size, radius) {
    assert(is_list(size) && len(size) == 3, "size must be a 3-element vector");
    assert(is_num(radius), "radius must be a number");
    assert(radius * 2 <= min(size.x, size.y, size.z), "radius * 2 must not exceed the smallest dimension of size");

    // Inner cubes
    r2 = radius * 2;
    cube([size.x - r2, size.y - r2, size.z], center=true);
    cube([size.x - r2, size.y, size.z - r2], center=true);
    cube([size.x, size.y - r2, size.z - r2], center=true);

    // Y-axis cylinders
    mirror_duplicate([1, 0, 0]) {
        mirror_duplicate([0, 1, 0]) {
            translate([size.x / 2 - radius, size.y / 2 - radius, 0]) {
                cylinder(r=radius, h=size.z - r2, center=true);
            }
        }
    }

    // X-axis cylinders
    mirror_duplicate([1, 0, 0]) {
        mirror_duplicate([0, 0, 1]) {
            translate([size.x / 2 - radius, 0, size.z / 2 - radius]) {
                rotate([90, 0, 0]) {
                    cylinder(r=radius, h=size.y - radius * 2, center=true);
                }
            }
        }
    }

    // Z-axis cylinders
    mirror_duplicate([0, 1, 0]) {
        mirror_duplicate([0, 0, 1]) {
            translate([0, size.y / 2 - radius, size.z / 2 - radius]) {
                rotate([0, 90, 0]) {
                    cylinder(r=radius, h=size.x - radius * 2, center=true);
                }
            }
        }
    }

    // Corner spheres
    mirror_duplicate([1, 0, 0]) {
        mirror_duplicate([0, 1, 0]) {
            mirror_duplicate([0, 0, 1]) {
                translate([size.x / 2 - radius, size.y / 2 - radius, size.z / 2 - radius]) {
                    sphere(r=radius);
                }
            }
        }
    }
}

// Creates a 3D torus (donut shape).
// - radius (Number): The distance from the center of the tube to the center of the torus.
// - tube_radius (Number): The radius of the tube.
module torus(radius, tube_radius, $tubeFn = $fn) {
    assert(is_num(radius), "radius must be a number");
    assert(is_num(tube_radius), "tube_radius must be a number");
    assert(tube_radius < radius, "tube_radius must be smaller than radius");

    rotate_extrude(angle=360)
        translate([radius, 0, 0])
            circle(r=tube_radius, $fn=$tubeFn);
}

// Creates a 2D segment of a circle between [0, -h] and [0, h], with distention of d, facing right.
// - h (Number): The vertical distance of the segment's terminators from the origin.
// - d (Number): The horizontal distance of the segment's apex from the origin.
module circle_segment(h, d) {
    // Centre of the circle, on the x axis.
    c = (d * d - h * h) / (2 * d);
    // Radius of the circle through [0,-h], [d,0], [0,h].
    r = (d * d + h * h) / (2 * d);
    // Half-angle of the arc, as seen from the circle's centre.
    a = atan2(h, -c);

    // Polygon points: fn+1 points walking the arc from
    // -half_angle to +half_angle (t = 0 passes through [d,0]).
    polygon(
        [
            for (i = [0:$fn]) let (t = -a + 2 * a * i / $fn) [c + r * cos(t), r * sin(t)],
        ]
    );
}

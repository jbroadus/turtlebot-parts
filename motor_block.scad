// Outer block size (x, y, z)
block_size_small = [48, 35, 44.15];
// For wider and deeper screw spacing
block_size_large = [60, 65, 44.15];

// distance from the bottom of the block to the bottom of the motor.
bottom = 3;
// distance from the outer face to the front of the motor.
outer = 3;

// Top and bottom screw holes or inserts
insert_diam = 3.8; // m4, slightly undersized for threading
insert_depth = 6;

// Coords are x,y where 0,0 is center back.
inserts_narrow = [[-12, -6], [-18, -12], [12, -6], [18, -12]];
// wider and deeper
inserts_wide = [[-24, -6], [-24, -40], [24, -6], [24, -40]];


// From product the diagram
// https://dfimg.dfrobot.com/enshop/image/data/FIT0185/FIT0185_Dimension.PNG

// Motor shell radius plus a little bit of wiggle room.
motor_r = 37 / 2 + .1;
// Motor mount holes (m3)
motor_screw_hole_r = 3 / 2;
// Hole placement from center of motor
motor_screw_hole_pos_r = 31 / 2;
motor_screw_hole_count = 6;
motor_screw_hole_rot = 30;
// Motor shaft hole plus a little bit of wiggle room.
shaft_hole_r = 6.1;
shaft_pos_r = 7;

// Add a bit when using difference to avoid zero thickness shell artifacts.
a_bit = .1;


// Adapted from: https://en.wikibooks.org/wiki/OpenSCAD_User_Manual/undersized_circular_objects
module cylinder_outer(h,r,fn) {
   fudge = 1/cos(180/fn);
   cylinder(h=h,r=r*fudge,$fn=fn);
}


// Single screw/insert hole
module insert(p, r) {
    translate([0,0,-a_bit]) {
        translate(p) {
            rotate(r) {
                cylinder(h=insert_depth+a_bit, d=insert_diam, $fn=20);
            }
        }
    }
}

// Set of screw/insert holdes for one side
module insert_set(inserts) {
    for (i = inserts) {
        insert(i, [0,0,0]);
    }
}

// All (top and bottom) screw/insert holes
module screw_inserts(inserts, block_size) {
    translate([block_size[0]/2, block_size[1], 0]) {
        insert_set(inserts);
        translate([0, 0, block_size[2]]) {
            rotate([0, 180, 0]) {
                insert_set(inserts);
            }
        }
    }
}

// Hole for motor access (used for screws and shaft)
module motor_access_hole(a, mr, r) {
    rotate([0,a,0]) {
        translate([0,-a_bit,mr]) {
            rotate([-90,0,0]) {
                cylinder_outer(h=outer+a_bit*2, r=r, fn=20);
            }
        }
    }
}

// All screw mount holes
module motor_screw_holes() {
    step = 360 / motor_screw_hole_count;
    for(i = [0 : motor_screw_hole_count]) {
        motor_access_hole(i * step + motor_screw_hole_rot, motor_screw_hole_pos_r, motor_screw_hole_r);
    }
}

// Motor shaft hole
module shaft_hole() {
    motor_access_hole(180, shaft_pos_r, shaft_hole_r);
}

// Motor shell
module motor_shell(depth) {
    translate([0, outer, 0]) {
        rotate([-90,0,0]) {
            cylinder_outer(h=(depth - outer) + a_bit, r=motor_r, fn=40);
        }
    }
}

// Motor cutout
module motor(block_size) {
    cx = block_size[0]/2;
    cz = motor_r+bottom;
    translate([cx, 0, cz]) {
        motor_shell(block_size[1]);
        motor_screw_holes();
        shaft_hole();
    }
}

// Outer block
module block(block_size, inserts) {
    difference() {
        cube(block_size);
        screw_inserts(inserts, block_size);
    }
}

module body_small() {
    difference() {
        block(block_size_small, inserts_narrow);
        motor(block_size_small);
    }
}

module body_large() {
    difference() {
        block(block_size_large, inserts_wide);
        motor(block_size_large);
    }
}


body_small();

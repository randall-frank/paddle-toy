//
// Version history:
//     30 Dec 2026 1.0.0  - Initial release
//
// Permission is hereby granted, free of charge, to any person 
// obtaining a copy of this software and associated documentation 
// files (the “Software”), to deal in the Software without restriction, 
// including without limitation the rights to use, copy, modify, 
// merge, publish, distribute, sublicense, and/or sell copies of 
// the Software, and to permit persons to whom the Software is 
// furnished to do so, subject to the following conditions:
//
// The above copyright notice and this permission notice shall 
// be included in all copies or substantial portions of the Software.
//
// THE SOFTWARE IS PROVIDED “AS IS”, WITHOUT WARRANTY OF ANY 
// KIND, EXPRESS OR IMPLIED, INCLUDING BUT NOT LIMITED TO THE 
// WARRANTIES OF MERCHANTABILITY, FITNESS FOR A PARTICULAR PURPOSE 
// AND NONINFRINGEMENT. IN NO EVENT SHALL THE AUTHORS OR COPYRIGHT 
// HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER LIABILITY, 
// WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING 
// FROM, OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR 
// OTHER DEALINGS IN THE SOFTWARE.
//

// Quality of tessellation
quality = 200; // [10:200]

/* [Common] */
// Include component models
include_components = 1; // [0:Off, 1:On]
// General EPS (mm)
eps = 0.2; // Insets used for looser fits
// Wall thicknesses (mm)
wall_thick = 2.0;
// Chip thickness
chip_thick = 1.6;
// Button hole diameter
btn_hole_dia = 7.95;
// M3 screw clean hole diameter (mm)
m3_hole_dia = 3.4;
// M3 screw thread hole diameter (mm)
m3_thread_dia = 2.9;
// Magnet gap
magnet_gap = 0.93;  // Gap: bottom of magnet to hall effect chip top
// Display axel for magnet verification
magnet_check = 0;  // [0:Off, 1:On]

/* [Holding box] */
// width (mm)
box_width = 50;
// length (mm)
box_length = 90;
// depth (mm)
box_depth = 20;
// dial offset
dial_fraction = 1.9;


/* [MCU] */
// CPU width
cpu_width = 18.5;
// CPU length
cpu_length = 37.5;
// Thick
cpu_thick = 1.58;
// USB width
usb_width = 11;
// USB thick
usb_thick = 7;

/* [AS5600]*/
// AS5600 width
as_width = 22.9;
// AS5600 length
as_length = 23.33;
// Holes
as_hole_dia = 3.63;
// PCB Thick
as_pcb_thick = 1.58;
// Magnet diameter
as_mag_dia = 3.93;
// Magnet thickness
as_mag_thick = 1.93;

/* [Core] */
// Core diameter
core_dia = 16.0;
// Core top height
core_top_height = 12.0;
// Bearing diameter
bearing_dia = 11.5;
// Bearing thickness
bearing_thick = 4;
// Axel diameter (loose)
axel_dia = 5.2;
// Axel diameter (tight)
axel_dia_tight = 5.19;
// Cap thickness
cap_thick = 2.0;


/* [Hidden] */
$fn = quality;

// Use this to calibrate the M3 and axel holes for a specific printer
module test_block() {
    difference() {
        cube([40,8,5],center=false);
        union() {
            translate([3,4,-1]) cylinder(h=12, d=2.7);
            translate([7,4,-1]) cylinder(h=12, d=2.9);
            translate([11,4,-1]) cylinder(h=12, d=3.1);
            translate([15,4,-1]) cylinder(h=12, d=3.3);
            translate([21,4,-1]) cylinder(h=12, d=5.13);
            translate([28,4,-1]) cylinder(h=12, d=5.15);
            translate([35,4,-1]) cylinder(h=12, d=5.2);  
        }
    }
}


module dial() {
    import("dial.stl");
}

module roundedcube(size = [1, 1, 1], center = false, radius = 0.5, apply_to = "all") {
	// If single value, convert to [x, y, z] vector
	size = (size[0] == undef) ? [size, size, size] : size;

	translate_min = radius;
	translate_xmax = size[0] - radius;
	translate_ymax = size[1] - radius;
	translate_zmax = size[2] - radius;

	diameter = radius * 2;

	module build_point(type = "sphere", rotate = [0, 0, 0]) {
		if (type == "sphere") {
			sphere(r = radius);
		} else if (type == "cylinder") {
			rotate(a = rotate)
			cylinder(h = diameter, r = radius, center = true);
		}
	}

	obj_translate = (center == false) ?
		[0, 0, 0] : [
			-(size[0] / 2),
			-(size[1] / 2),
			-(size[2] / 2)
		];

	translate(v = obj_translate) {
		hull() {
			for (translate_x = [translate_min, translate_xmax]) {
				x_at = (translate_x == translate_min) ? "min" : "max";
				for (translate_y = [translate_min, translate_ymax]) {
					y_at = (translate_y == translate_min) ? "min" : "max";
					for (translate_z = [translate_min, translate_zmax]) {
						z_at = (translate_z == translate_min) ? "min" : "max";

						translate(v = [translate_x, translate_y, translate_z])
						if (
							(apply_to == "all") ||
							(apply_to == "xmin" && x_at == "min") || (apply_to == "xmax" && x_at == "max") ||
							(apply_to == "ymin" && y_at == "min") || (apply_to == "ymax" && y_at == "max") ||
							(apply_to == "zmin" && z_at == "min") || (apply_to == "zmax" && z_at == "max")
						) {
							build_point("sphere");
						} else {
							rotate = 
								(apply_to == "xmin" || apply_to == "xmax" || apply_to == "x") ? [0, 90, 0] : (
								(apply_to == "ymin" || apply_to == "ymax" || apply_to == "y") ? [90, 90, 0] :
								[0, 0, 0]
							);
							build_point("cylinder", rotate);
						}
					}
				}
			}
		}
	}
}

module pie(t, r0, r1, a0, a1) {
    difference() {
        rotate_extrude(angle=a1-a0,start=a0) {
            square([r1,t]);
        }
        translate([0,0,-eps]) cylinder(h=t+eps*2, r=r0);
    }
}

stub_height = box_depth-wall_thick;
stub_size = 5;

module screw_stub(holes=false) {
    if (holes) {
        translate([stub_size/2,stub_size/2,0])
        union() {
            // hole for the screw 
            translate([0,0,stub_height]) {
                cylinder(h=wall_thick, d=m3_hole_dia);
            }
            // inset for the screw head
            translate([0,0,stub_height+wall_thick-1]){
                cylinder(h=wall_thick, d=m3_thread_dia*2);
            }
        }
    } else {
        difference() {
            cube([stub_size,stub_size,stub_height], center=false);
            translate([stub_size/2,stub_size/2,stub_height*0.5+eps]){            
                // screw threads in fixed block
                cylinder(h=stub_height*0.5, d=m3_thread_dia);
            }
        }
    }
}

module screw_stubs(holes=false) {
    h = box_depth - stub_height - wall_thick;
    translate([wall_thick,
               10,h]) screw_stub(holes);
    translate([box_width-wall_thick-stub_size,
               10,h]) screw_stub(holes);
    translate([wall_thick,
               box_length-25,h]) screw_stub(holes);
    translate([box_width-wall_thick-stub_size,
               box_length-25,h]) screw_stub(holes);
}

module as5600_holes(depth, dia, off) {
    translate([off, off, 0])
        cylinder(h=depth, d=dia);
    translate([as_width-off, off, 0])
        cylinder(h=depth, d=dia);
    translate([off, as_length-off, 0])
        cylinder(h=depth, d=dia);
    translate([as_width-off, as_length-off, 0])
        cylinder(h=depth, d=dia);
}

module as5600() {
translate([0,3.3,0]) {
    off = 1.75 + as_hole_dia*0.5;
    difference() {
        union() {
            color("#ffffff") cube([as_width, as_length, as_pcb_thick], center=false);
            translate([as_width/2, as_length/2, as_pcb_thick])
                color("#000000") cube([5, 5, chip_thick+chip_thick], center=true);
        }
        translate([0, 0, -eps*0.5])
            as5600_holes(as_pcb_thick+eps, as_hole_dia, off);
    }
}
}

module as5600_cradle() {
translate([0,3.3,0]){
    gap = 2 + eps;
    off = 1.75 + as_hole_dia*0.5;
    difference() {
        difference() {
            translate([-1, -1, 0]) {
                cube([as_width+gap, as_length+gap, as_pcb_thick+2], center=false);
            }
            union() {
                translate([0, 0, 2]) {
                    cube([as_width, as_length, as_pcb_thick+2*gap], center=false);
                }
                translate([as_width*0.3, 0, 0]) {
                    cube([as_width*0.4, as_length, as_pcb_thick+2*gap], center=false);
                }
            }
        }
        as5600_holes(4, m3_thread_dia, off);
    }
}
}

module mcu_micro_pro() {
    color("#00cc00") cube([cpu_width, cpu_length, cpu_thick], center=false);
    translate([cpu_width/2, cpu_length/2 - 3, as_pcb_thick]) {
       rotate(a=45,[0,0,1]) {
          color("#000000") cube([7, 7, chip_thick+chip_thick], center=true);
       }
    }
}

module mcu_micro_pro_cradle() {
    gap = 2 + eps;
    difference() {
        translate([-1, -1, 0]) { 
            cube([cpu_width+gap, cpu_length+gap, cpu_thick+2], center=false);
        }
        union() {
            translate([0, 0, 2]) {
                cube([cpu_width, cpu_length, cpu_thick+2*gap], center=false);
            }
            translate([0, 0, 0]) {
                cube([4, cpu_length, cpu_thick+2*gap], center=false);
            }
            translate([cpu_width-4, 0, 0]) {
                cube([4, cpu_length, cpu_thick+2*gap], center=false);
            }
        }
    }
}

module cap_holes(depth, dia, top) {
    if (top) {
        translate([bearing_dia*0.5+1, 14.5, 0])
            cylinder(h=depth, d=dia);
        translate([-bearing_dia*0.5-1, 14.5, 0])
            cylinder(h=depth, d=dia);
    } else {
        translate([bearing_dia*0.5+1, -14.5, 0])
            cylinder(h=depth, d=dia);
        translate([-bearing_dia*0.5-1, -14.5, 0])
            cylinder(h=depth, d=dia);
    }
}

module caps(block=0) {
    difference() {
        cap(block);
        translate([0, 0, -eps*0.5]) {
            cap_holes(cap_thick+eps, m3_hole_dia,1);
        }
    }
}

module cap(block=0) {
    color("#edbd5f") {
        if (block) {
            union() {
                pie(cap_thick, core_dia*0.5+eps, 20, 55, 125);
                translate([0,0,cap_thick-eps]){
                    pie(wall_thick*3, core_dia*0.5+eps, 12, 55, 125);
                }
            }
        } else {
            pie(cap_thick, core_dia*0.5, 15, 180, 360);
        }
    }
}

// Note: Axel length is 25mm (4+2+4) -> 7.5 into top and bottom
axel_inset = 7.5;

module core_top() {
    // 12mm hex (D = 1.1547*F)
    d = 1.1547 * 12;
    difference() {
        union() {
            cylinder(h=core_top_height, d=core_dia-eps);
            translate([0,0,core_top_height-eps]) {
                cylinder(d=d-eps, h=5, $fn=6);
            }
        }
        union() {
            translate([0,0,-0.5*eps]) cylinder(h=axel_inset+eps, d=axel_dia_tight);
            translate([0,0,core_top_height-1]) cylinder(h=6+eps, d=m3_thread_dia);
        }
    }

    
}


module button_holes() {
    // Pushbutton holes
    translate([wall_thick*1.5,box_length-btn_hole_dia*1.5, box_depth*0.5])
        rotate(-90,[0,1,0]) 
            cylinder(h=wall_thick*2, d=btn_hole_dia);
    translate([box_width+0.5*wall_thick, box_length-btn_hole_dia*1.5, box_depth*0.5])
        rotate(-90,[0,1,0]) 
            cylinder(h=wall_thick*2, d=btn_hole_dia);
}


module core_bot() {
    // Compute for magnet clearance
    // Note: final +2 is from base lift
    // box_depth = 2*wall_thick+as_pcb_thick+chip_thick+magnet_gap+h+2
    h = box_depth - (2*wall_thick+as_pcb_thick+chip_thick+magnet_gap+2);  
    difference() {
        union() {
            cylinder(h=h, d=core_dia-eps);
            // Rotation cog
            translate([0,0,h-wall_thick*2-1]) {
                pie(wall_thick*2, core_dia*0.5-2*eps, (bearing_dia+10)*0.5, 65, 115);
            }
        }
        union() {
            // Axel hole
            translate([0,0,h-5]) cylinder(h=axel_inset+eps, d=axel_dia_tight);
            // Magnet hole
            cylinder(h=as_mag_thick, d=as_mag_dia+eps);
            // Magnet removal slot
            translate([-0.75,as_mag_dia*0.5,0]) {
                cube([1.5,as_mag_dia*0.75,as_mag_thick]);
            }
        }
    }
}

module top() {
    translate([0,0,-box_depth+wall_thick]) 
    //rotate(a=180,[0,1,0])
    intersection() {
        base();
        translate([-5, -5, box_depth-wall_thick+eps]) {
            cube([box_width+10, box_length+10, box_depth], center=false);
        }
    }
}

module bot() {
    intersection() {
        base();
        translate([-5, -5, -wall_thick]) {
            cube([box_width+10, box_length+10, box_depth], center=false);
        }
    }
}

module base() {
    dial_off = box_length-dial_fraction*as_length;
    off = 1.75 + as_hole_dia*0.5;
    rounds = "xmax,xmin,ymax,ymin";
    difference() {
        color("#edbd5f") {
            roundedcube([box_width, box_length, box_depth], radius=5, 
                      apply_to=rounds, center=false);
            // axel through hole
            translate([(box_width)*0.5, dial_off+15, box_depth-wall_thick]) {
                pie(bearing_thick*2+wall_thick, (axel_dia+eps)*0.5, 15, 0, 360);
            }
            // Inner box
            translate([(box_width-20)*0.5,dial_off-5,box_depth+1.8]) {
                roundedcube([20, 10, 1], radius=1.5, 
                      apply_to=rounds, center=false);
            }
        }
        //cube([box_width, box_length, box_depth], center=false);
        union() {
            translate([wall_thick, wall_thick, wall_thick+eps]) {
                roundedcube([box_width-2*wall_thick, 
                             box_length-2*wall_thick, 
                             box_depth-wall_thick*2], radius=5, 
                             apply_to=rounds, center=false);
                //cube([box_width-2*wall_thick, 
                //      box_length-2*wall_thick, 
                //      box_depth-wall_thick], center=false);
            }
            button_holes();
            // USB hole
            translate([(box_width-usb_width)*0.5, -eps, wall_thick+cpu_thick]) 
                cube([usb_width,wall_thick+2*eps,usb_thick],center=false);
                    translate([0, 0, -eps*0.5])
            // as5600 mounting holes
            translate([(box_width-as_width)*0.5,dial_off,0.5]) {
                as5600_holes(wall_thick*2, m3_thread_dia, off);
            }
            // Axel and bearing holes
            translate([(box_width)*0.5, dial_off+15, box_depth-wall_thick]) {
                cylinder(bearing_thick*5, d=axel_dia+eps);
            }
            translate([(box_width)*0.5, dial_off+15, box_depth-wall_thick]) {
                cylinder(bearing_thick, d=bearing_dia-eps);
            }
            translate([(box_width)*0.5, dial_off+15, box_depth+bearing_thick]) {
                cylinder(bearing_thick, d=bearing_dia-eps);
            }
            // holes for top screws
            screw_stubs(1);
            translate([(box_width)*0.5,dial_off+15,box_depth-wall_thick]) {
                cap_holes(wall_thick*1.5, m3_thread_dia,0);
            }
        }
    }
    // holes for stubs
    screw_stubs(0);
    translate([(box_width-as_width)*0.5,dial_off, wall_thick-eps]) {
        color("#edbd5f") as5600_cradle();
    }
    translate([(box_width-cpu_width)*0.5, wall_thick, wall_thick-eps]) {
        color("#edbd5f") mcu_micro_pro_cradle();
    }
    if (magnet_check) {
        // magnet check
        translate([(box_width)*0.5, dial_off+15, wall_thick]) {
                cylinder(40, d=axel_dia+eps);
        }
    }
}


union() {
    dial_off = box_length-dial_fraction*as_length;
    translate([-100,0,0]) base();
    top();
    translate([-40,-40,0]) color("#fc9003") dial();
    // translate([20,-60,0]) caps(0);
    translate([20,-50,0]) color("#fc9003") caps(1);
    translate([60,-60,0]) color("#fc9003") core_top();
    translate([60,-20,0]) color("#fc9003") core_bot();
    translate([100,0,0]) {
        bot();
        if (include_components) {
            translate([(box_width-cpu_width)*0.5, wall_thick, wall_thick+2]) 
                mcu_micro_pro();
            translate([(box_width-as_width)*0.5, dial_off, wall_thick+2])
                as5600();
        }
    }
}

translate([0,-20,0]) test_block();

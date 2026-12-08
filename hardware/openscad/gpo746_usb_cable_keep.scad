// ============================================================================
// GPO 746 Rear Grommet Strain-Relief & USB Type-C Breakout Keep (OpenSCAD)
// Fits the rear line-cord entry slot of a British GPO 746 telephone baseplate.
// Captures a USB cable or holds the USB Type-C 6-pin 2.54mm breakout PCB
// securely so pulling the power cable never stresses internal solder joints.
// ============================================================================

$fn = 48;

// --- Parametric Dimensions (mm) ---
// GPO 746 rear cord slot dimensions
slot_width        = 14.5;  // Width of chassis entry slot
slot_height       = 10.5;  // Height of chassis entry slot
chassis_wall      = 2.2;   // Thickness of rear case wall

// Internal strain-relief block & USB-C 6-pin breakout pocket
block_length      = 28.0;
block_width       = 22.0;
block_height      = 13.0;

// Cable channel (for round braided/PVC USB cable, ~4.0-4.5mm dia)
cable_dia         = 4.4;

// USB Type-C 6-pin 2.54mm breakout board pocket (approx 15.5mm x 12.5mm)
use_usbc_breakout = true;
pcb_width         = 15.8;
pcb_length        = 13.0;
pcb_thickness     = 1.6;

module rear_grommet_plug() {
    // External flange + neck that keys into the GPO 746 rear cord notch
    union() {
        // Outer flange (sits outside rear case notch)
        translate([-2.0, -(slot_width + 4.0)/2, 0])
            cube([2.0, slot_width + 4.0, slot_height + 2.0]);
        // Neck passing through rear case wall
        translate([0, -slot_width/2, 0])
            cube([chassis_wall + 0.4, slot_width, slot_height]);
    }
}

module cable_keep_base() {
    difference() {
        union() {
            rear_grommet_plug();
            // Main internal anchor block
            translate([chassis_wall, -block_width/2, 0])
                cube([block_length, block_width, block_height]);
        }

        if (use_usbc_breakout) {
            // USB-C port opening through rear grommet (9.2mm x 3.4mm)
            translate([-2.5, -4.6, 3.2])
                cube([chassis_wall + 6.0, 9.2, 3.5]);

            // Pocket for USB Type-C 6-pin 2.54mm breakout board
            translate([chassis_wall + 2.0, -pcb_width/2, 2.4])
                cube([pcb_length, pcb_width, block_height]);

            // Wire exit channel for VBUS / GND leads inside chassis
            translate([chassis_wall + 2.0 + pcb_length - 0.5, -5.0, 3.0])
                cube([block_length, 10.0, block_height]);
        } else {
            // S-bend labyrinth strain relief for captive USB cable
            translate([-2.5, 0, block_height/2])
                rotate([0, 90, 0])
                cylinder(h = chassis_wall + 7.0, d = cable_dia);

            // Offset S-bend channel
            translate([chassis_wall + 4.0, -3.5, 3.0])
                cube([6.0, 7.0, block_height]);
            translate([chassis_wall + 9.0, -3.5, 3.0])
                cube([6.0, 11.0, block_height]);
            translate([chassis_wall + 14.0, 0, block_height/2])
                rotate([0, 90, 0])
                cylinder(h = block_length, d = cable_dia);
        }

        // Two M2.5 / M3 lid clamp screw holes
        for (sy = [-block_width/2 + 2.6, block_width/2 - 2.6]) {
            translate([chassis_wall + block_length/2, sy, 3.0])
                cylinder(h = block_height, d = 2.4);
        }
    }
}

module cable_keep_lid() {
    lid_thick = 2.4;
    difference() {
        cube([block_length, block_width, lid_thick]);
        for (sy = [2.6, block_width - 2.6]) {
            translate([block_length/2, sy, -0.1])
                cylinder(h = lid_thick + 0.2, d = 3.2);
        }
    }
}

// Render base and clamping lid side-by-side for single-plate printing
cable_keep_base();
translate([chassis_wall, block_width/2 + 4.0, 0])
    cable_keep_lid();

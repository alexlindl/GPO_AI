// ============================================================================
// GPO 746 Internal Electronics Mounting Sled (OpenSCAD)
// Holds:
//   - ESP32-S3-DevKitC-1 (N16R8)
//   - TB6612FNG Dual H-Bridge Ringer Driver
//   - Mini 3.7V-12V DC Step-Up Boost Converter
//   - External I2S DAC/Amp & Mic Preamp Modules
// Designed to mount inside the GPO 746 metal baseplate (M3 standoffs or VHB pad)
// ============================================================================

$fn = 48;

// --- Parametric Dimensions (mm) ---
sled_length      = 112.0;
sled_width       = 68.0;
base_thickness   = 2.4;
wall_height      = 6.0;
wall_thickness   = 1.8;
clearance        = 0.35; // Print tolerance per side

// Board footprints (mm)
esp_len          = 63.5;
esp_wid          = 25.8;

tb_len           = 21.0;
tb_wid           = 21.0;

boost_len        = 22.5;
boost_wid        = 11.5;

audio_len        = 34.0;
audio_wid        = 24.0;

// Mounting ears (for optional M3 screws to baseplate)
add_mounting_ears = true;
ear_hole_dia      = 3.4;

module board_pocket(x, y, len, wid, clip_height = 5.5) {
    translate([x, y, base_thickness]) {
        // Raised perimeter retention cradle
        difference() {
            cube([len + 2*wall_thickness + 2*clearance,
                  wid + 2*wall_thickness + 2*clearance,
                  clip_height]);
            translate([wall_thickness, wall_thickness, -0.1])
                cube([len + 2*clearance,
                      wid + 2*clearance,
                      clip_height + 0.2]);
            // Wire routing slots on ends
            translate([(len + 2*wall_thickness + 2*clearance)/2 - 5, -0.2, 1.2])
                cube([10, wid + 2*wall_thickness + 2*clearance + 0.4, clip_height]);
            translate([-0.2, (wid + 2*wall_thickness + 2*clearance)/2 - 4, 1.2])
                cube([len + 2*wall_thickness + 2*clearance + 0.4, 8, clip_height]);
        }
        // Corner snap-retention nibs
        for (dx = [wall_thickness, len + wall_thickness + 2*clearance]) {
            for (dy = [wall_thickness + 3, wid + wall_thickness + 2*clearance - 3]) {
                translate([dx, dy, clip_height - 1.0])
                    sphere(r = 0.65);
            }
        }
    }
}

module mounting_ear(x, y) {
    translate([x, y, 0])
    difference() {
        hull() {
            cylinder(h = base_thickness + 1.0, d = 10);
            translate([0, -5, 0]) cube([10, 10, base_thickness + 1.0], center = true);
        }
        translate([0, 0, -0.1])
            cylinder(h = base_thickness + 1.5, d = ear_hole_dia);
    }
}

module gpo746_sled() {
    difference() {
        union() {
            // Main base plate
            cube([sled_length, sled_width, base_thickness]);

            // Low outer stiffening rim
            difference() {
                cube([sled_length, sled_width, 4.0]);
                translate([wall_thickness, wall_thickness, -0.1])
                    cube([sled_length - 2*wall_thickness,
                          sled_width - 2*wall_thickness,
                          4.2]);
            }

            // 1. ESP32-S3-DevKitC-1 Pocket (front-left)
            board_pocket(4.0, 4.0, esp_len, esp_wid, 6.2);

            // 2. External I2S Amp + Mic Preamp Bay (front-right)
            board_pocket(72.0, 4.0, audio_len, audio_wid, 5.5);

            // 3. TB6612FNG Ringer H-Bridge Pocket (rear-left)
            board_pocket(4.0, 38.0, tb_len, tb_wid, 5.5);

            // 4. Mini 12V Boost Converter Pocket (rear-center)
            board_pocket(32.0, 42.0, boost_len, boost_wid, 5.0);

            // 5. Cable tie-down bridge posts (rear-right, near 12V VM capacitor)
            for (px = [64, 82, 100]) {
                translate([px, 46, base_thickness])
                difference() {
                    cube([6, 14, 5.5]);
                    translate([-0.1, 3.5, 1.5])
                        cube([6.2, 7.0, 2.5]);
                }
            }

            // Optional M3 mounting ears
            if (add_mounting_ears) {
                mounting_ear(-5, 12);
                mounting_ear(-5, sled_width - 12);
                mounting_ear(sled_length + 5, 12);
                mounting_ear(sled_length + 5, sled_width - 12);
            }
        }

        // Weight-saving & airflow cutouts under main boards
        translate([14, 10, -0.1])
            cube([44, 14, base_thickness + 0.2]);
        translate([78, 10, -0.1])
            cube([22, 12, base_thickness + 0.2]);
    }
}

gpo746_sled();

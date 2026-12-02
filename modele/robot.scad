// SZKIC: prosty robot (wymiary w mm)
// Zmieniaj liczby i odswiez (F5)
include <kolory.scad>

tulow     = [50, 30, 60];  // szer, gleb, wys tulowia
glowa     = [36, 30, 30];  // szer, gleb, wys glowy
szyja_h   = 8;
noga_d    = 14;            // srednica nogi
noga_h    = 45;
stopa     = [20, 30, 8];
reka_d    = 10;
reka_h    = 50;
kat_rak   = 15;            // odchylenie rak od tulowia [stopnie]
oko_d     = 8;
antena_h  = 15;

$fn = 40;

z_tulow = stopa[2] + noga_h;
z_glowa = z_tulow + tulow[2] + szyja_h;

k("steelblue") {
    // stopy + nogi
    for (s = [-1, 1]) {
        x = s * tulow[0] / 4;
        translate([x - stopa[0]/2, -stopa[1]/2 - 4, 0]) cube(stopa);
        translate([x, 0, stopa[2]]) cylinder(d = noga_d, h = noga_h);
    }

    // tulow (zaokraglony)
    translate([0, 0, z_tulow + tulow[2]/2])
        minkowski() {
            cube([tulow[0]-6, tulow[1]-6, tulow[2]-6], center = true);
            sphere(r = 3);
        }

    // rece (barki + ramiona + dlonie)
    for (s = [-1, 1]) {
        translate([s * (tulow[0]/2 + reka_d/2), 0, z_tulow + tulow[2] - 6]) {
            sphere(d = reka_d + 4);
            rotate([0, 180 - s * kat_rak, 0]) {
                cylinder(d = reka_d, h = reka_h);
                translate([0, 0, reka_h]) sphere(d = reka_d + 4);
            }
        }
    }

    // szyja
    translate([0, 0, z_tulow + tulow[2]]) cylinder(d = 12, h = szyja_h);

    // glowa z ustami
    difference() {
        translate([0, 0, z_glowa + glowa[2]/2])
            minkowski() {
                cube([glowa[0]-4, glowa[1]-4, glowa[2]-4], center = true);
                sphere(r = 2);
            }
        translate([-8, -glowa[1]/2 - 1, z_glowa + 6]) cube([16, 3, 3]);
    }

    // antena (pret)
    translate([0, 0, z_glowa + glowa[2]]) cylinder(d = 3, h = antena_h);
}

// panel na piersi
k("orange")
    translate([0, -tulow[1]/2, z_tulow + tulow[2]*0.6])
        rotate([90, 0, 0]) cylinder(d = 16, h = 2);

// oczy
k("cyan")
    for (s = [-1, 1])
        translate([s * 8, -glowa[1]/2, z_glowa + glowa[2]*0.62])
            rotate([90, 0, 0]) cylinder(d = oko_d, h = 2);

// kulka anteny
k("red")
    translate([0, 0, z_glowa + glowa[2] + antena_h]) sphere(d = 7);

// DEMO: stojak na telefon z otworem na kabel
// Zmieniaj liczby ponizej i odswiez (F5 w OpenSCAD)

szer      = 70;   // szerokosc stojaka [mm]
gleb      = 80;   // glebokosc podstawy
grub      = 5;    // grubosc scianek
wys_opar  = 90;   // wysokosc oparcia
kat       = 70;   // kat oparcia [stopnie]
wys_rantu = 12;   // rant trzymajacy telefon
kabel_d   = 12;   // srednica otworu na kabel

include <kolory.scad>
$fn = 48;

k("seagreen") difference() {
    union() {
        // podstawa
        cube([szer, gleb, grub]);
        // oparcie (pochylone)
        translate([0, gleb - 40, 0])
            rotate([-(90 - kat), 0, 0])
                cube([szer, grub, wys_opar]);
        // rant z przodu
        translate([0, 8, 0])
            cube([szer, grub, wys_rantu]);
    }
    // przyciecie wszystkiego ponizej stolu
    translate([-1, -1, -50]) cube([szer + 2, gleb + 50, 50]);
    // otwor na kabel w rancie
    translate([szer / 2, 0, grub + kabel_d / 2])
        rotate([-90, 0, 0])
            cylinder(d = kabel_d, h = 30);
}

// SZKIC: dwukolowe autko zwiadowcze z kamera (ESP32-CAM) – wymiary w mm
// Os X = os kol, przod = -Y. Obudowa bez pokrywy (dach obok), zeby widac bylo srodek.
// Czesci z "druk" = drukowane; reszta = kupne (elektronika, kable) – tylko do sprawdzenia miejsca.
include <kolory.scad>

// ---------- druk
luz      = 0.2;    // luz montazowy na strone (wciskane / wsuwane elementy)
// ---------- obudowa
ob_szer  = 68;  ob_gleb = 52;  ob_wys = 44;
ob_z     = 12;     // przeswit
scianka  = 2;
podl     = ob_z + scianka;          // gora podlogi (14)
wn_x     = ob_szer/2 - scianka;     // wnetrze: +-32
wn_y     = ob_gleb/2 - scianka;     // wnetrze: +-24
gora     = ob_z + ob_wys;           // gorna krawedz (56)
// ---------- kola
kolo_r   = 38;  kolo_szer = 14;  kolo_odst = 2;
os_z     = kolo_r;                  // wysokosc osi (38)
// ---------- N20 (24 x 12 x 10, walek D 3 mm, sciecie 2.5, dl. 9.5)
n20_prz  = 9.3;  n20_sil = 15;  n20_y = 12;  n20_z = 10;
walek_d  = 3;  walek_plask = 2.5;  walek_dl = 9.5;
// ---------- elektronika (wymiary katalogowe)
esp      = [27, 40.5, 4.5];         // ESP32-CAM AI-Thinker
cam_y    = -wn_y + 5;               // przednia strona plytki ESP (modul kamery 5 mm przed nia)
obj_z    = 47;                      // wysokosc obiektywu
aku      = [40, 30, 5];             // LiPo 1S 503040 (~600 mAh)
tp       = [25, 19, 1.6];           // TP4056 z ochrona, micro USB
drv      = [18, 16, 1.6];           // modul DRV8833 (zmierz swoj!)
mt       = [36, 17, 6];             // MT3608 (plytka + cewka)
// ---------- dach
dach_tryb = 1;     // 0 = bez, 1 = obok autka, 2 = zalozony
dach_grub = 2.5;  antena_h = 35;  antena_xy = [-14, 18];
sruba_x  = wn_x - 4;  sruba_y = wn_y - 4;   // slupki M2.5 w rogach
ogon_dl  = 34;

$fn = 40;

module rbox(w, d, h, r = 6) {
    hull() for (x = [-1, 1], y = [-1, 1])
        translate([x * (w/2 - r), y * (d/2 - r), 0]) cylinder(r = r, h = h);
}
module walek_D(d, plask, h) {   // walek / otwor w ksztalcie D, os wzdluz +X
    rotate([0, 90, 0]) intersection() {
        cylinder(d = d, h = h);
        translate([-d/2, -d/2 + (d - plask), 0]) cube([d, plask, h]);
    }
}

// ================= OBUDOWA (druk: skorupa + slupki + uchwyty silnikow) =================
k("dimgray", "Obudowa", "druk") difference() {
    union() {
        difference() {
            translate([0, 0, ob_z]) rbox(ob_szer, ob_gleb, ob_wys);
            translate([0, 0, podl]) rbox(2*wn_x, 2*wn_y, ob_wys, 4);
        }
        for (x = [-1, 1], y = [-1, 1])                       // slupki na sruby dachu
            translate([x * sruba_x, y * sruba_y, podl]) cylinder(d = 8, h = gora - podl);
        translate([-15, cam_y - 2.2, podl]) cube([30, 1.6 + 4.4, 3]);   // listwa z rowkiem na ESP32-CAM
        for (s = [-1, 1]) mirror([s < 0 ? 1 : 0, 0, 0])       // uchwyty silnikow (tunel)
            translate([wn_x - n20_prz - 1, -n20_y/2 - 2, podl]) cube([n20_prz + 1, n20_y + 4, os_z + n20_z/2 + 2 - podl]);
    }
    for (x = [-1, 1], y = [-1, 1]) translate([x * sruba_x, y * sruba_y, podl + 2]) cylinder(d = 2.2, h = 100);
    translate([-esp[0]/2 - luz, cam_y - luz, podl - 0.01]) cube([esp[0] + 2*luz, 1.6 + 2*luz, 4]);  // rowek na plytke ESP
    for (s = [-1, 1]) mirror([s < 0 ? 1 : 0, 0, 0]) {
        translate([wn_x - n20_prz - 2, -n20_y/2 - luz, os_z - n20_z/2 - luz])   // tunel na przekladnie
            cube([n20_prz + 2 + 0.01, n20_y + 2*luz, n20_z + 2*luz]);
        translate([wn_x - 1, 0, os_z]) rotate([0, 90, 0]) cylinder(d = 5, h = scianka + 2);  // otwor na walek
    }
    translate([0, -ob_gleb/2 - 1, obj_z]) rotate([-90, 0, 0]) cylinder(d = 8 + 2*luz, h = scianka + 2);  // obiektyw
    translate([-15, wn_y - 1, podl + 5.5]) cube([11, scianka + 2, 5.5]);     // gniazdo USB ladowarki
    translate([-5, wn_y - 1, 45.5]) cube([7, scianka + 2, 2.5]);             // dzwignia wlacznika
}

// ================= KOLA (druk: opona TPU + felga PLA) =================
module kolo() {   // os wzdluz +X, od x=0 do kolo_szer
    k("darkslategray", "Opona", "druk") difference() {
        union() {
            rotate([0, 90, 0]) cylinder(r = kolo_r - 3, h = kolo_szer);
            for (i = [0:15]) rotate([i * 22.5, 0, 0])
                translate([(i % 2) * 7, -2.5, kolo_r - 4]) cube([7, 5, 4]);
        }
        translate([kolo_szer - 3, 0, 0]) rotate([0, 90, 0]) cylinder(r = kolo_r - 9, h = 4);  // gniazdo felgi
        translate([-1, 0, 0]) walek_D(walek_d + luz, walek_plask + luz/2, 20);                 // otwor D na walek
    }
    k("darkorange", "Felga", "druk") difference() {
        union() {
            translate([kolo_szer - 3, 0, 0]) rotate([0, 90, 0]) cylinder(r = 13, h = 3);
            for (a = [0:60:359]) rotate([a, 0, 0])
                translate([kolo_szer - 3, -2, 0]) cube([3, 4, kolo_r - 9 - luz]);
        }
        translate([kolo_szer - 4, 0, 0]) walek_D(walek_d + luz, walek_plask + luz/2, 6);
    }
}
for (s = [-1, 1]) mirror([s < 0 ? 1 : 0, 0, 0])
    translate([ob_szer/2 + kolo_odst, 0, os_z]) kolo();

// ================= SILNIKI N20 (kupne) =================
for (s = [-1, 1]) mirror([s < 0 ? 1 : 0, 0, 0]) {
    k("goldenrod", "Przekladnia N20") translate([wn_x - n20_prz, -n20_y/2, os_z - n20_z/2]) cube([n20_prz, n20_y, n20_z]);
    k("silver", "Silnik N20 + walek D") {
        translate([wn_x - n20_prz - n20_sil, -n20_y/2, os_z - n20_z/2]) cube([n20_sil, n20_y, n20_z]);
        translate([wn_x, 0, os_z]) walek_D(walek_d, walek_plask, walek_dl);
    }
    k("copper", "Styki silnika") for (y = [-3.5, 2.5])
        translate([wn_x - n20_prz - n20_sil - 1.2, y, os_z - 1]) cube([1.2, 1, 2]);
}

// ================= ESP32-CAM (kupne) =================
k("darkgreen", "ESP32-CAM") translate([-esp[0]/2, cam_y, podl]) cube([esp[0], 1.6, esp[1]]);   // stoi w rowku listwy
k("silver", "Ekran ESP32") translate([-9, cam_y + 1.6, podl + 8]) cube([18, esp[2] - 1.6, 25]);
k("black", "Piny ESP32 (przyciete)") for (x = [-1, 1])
    translate([x * 11.4 - 1.25, cam_y + 1.6, podl + 3]) cube([2.5, 5, 20.3]);
k("black", "Kamera OV2640") {
    translate([-4.25, cam_y - 5, obj_z - 4.25]) cube([8.5, 4, 8.5]);
    translate([0, cam_y - 1, obj_z]) rotate([90, 0, 0]) cylinder(d = 7, h = 5.5);
}
k("white", "Dioda LED") translate([8, cam_y - 1, obj_z + 3]) cube([3, 1, 3]);

// ================= ZASILANIE (kupne) =================
k("royalblue", "Akumulator LiPo 503040") translate([-aku[0]/2, wn_y - aku[1], podl]) cube(aku);
k("steelblue", "Ladowarka TP4056") translate([-21.4, wn_y - luz - tp[1], podl + aku[2]]) cube(tp);
k("silver", "Gniazdo micro USB") translate([-13.5, wn_y - 4, podl + aku[2] + tp[2]]) cube([8, 5.5, 3]);
// DRV8833 obrocony o 90 st. (16 x 18), bo obok TP4056 jest tylko 43.4 mm miedzy uchwytami silnikow
k("purple", "DRV8833 sterownik silnikow") translate([4.2, wn_y - luz - drv[0], podl + aku[2]]) cube([drv[1], drv[0], drv[2]]);
k("black", "Uklad DRV8833") translate([10, wn_y - 12, podl + aku[2] + drv[2]]) cube([5, 4.4, 1]);
mt_z = podl + 10;
k("darkblue", "Przetwornica 5V MT3608") translate([-mt[0]/2, wn_y - 1.6, mt_z]) cube([mt[0], 1.6, mt[1]]);
k("black", "Cewka") translate([-4, wn_y - mt[2], mt_z + 5]) cube([7, mt[2] - 1.6, 7]);
k("dodgerblue", "Potencjometr") translate([8, wn_y - 4.6, mt_z + 3]) cube([7, 3, 4]);
k("black", "Wlacznik SS12D00") {
    translate([-5.8, wn_y - 3.6, 44.5]) cube([8.6, 3.6, 3.5]);
    translate([-2.5, wn_y, 45.75]) cube([2, 4, 1.5]);        // dzwignia przez sciane
}

// ================= KABLE (kupne, uproszczone) =================
module kabel(pkt, d = 1.2) {
    for (i = [0 : len(pkt) - 2]) hull() { translate(pkt[i]) sphere(d = d, $fn = 8); translate(pkt[i + 1]) sphere(d = d, $fn = 8); }
}
k("red", "Kabel +") {
    kabel([[-20, 8, podl + 7.5], [-10, 4, 28], [-10, wn_y - 3, mt_z + 9]]);                  // TP4056 -> MT3608
    kabel([[14, wn_y - 3, mt_z + 9], [4, 2, 30], [-6, cam_y + 7, 30], [-11.4, cam_y + 7, 33]]); // 5V -> ESP32
    for (s = [-1, 1]) kabel([[s * 5, wn_y - 9, podl + 8], [s * 5, 0, 28], [s * 5.5, 2.5, os_z]]); // DRV -> silnik
}
k("black", "Kabel -") {
    kabel([[-18, 8, podl + 7.5], [-8, 4, 26], [-8, wn_y - 3, mt_z + 7]]);
    kabel([[12, wn_y - 3, mt_z + 7], [2, 2, 28], [-8, cam_y + 7, 28], [11.4, cam_y + 7, 33]]);
    for (s = [-1, 1]) kabel([[s * 4, wn_y - 9, podl + 8], [s * 4, 0, 26], [s * 5.5, -3.5, os_z]]);
}
k("yellow", "Sygnal GPIO") for (i = [0:3])
    kabel([[6 + i * 2, wn_y - 17, podl + 7], [6 + i * 2, -4, 24], [-11.4, cam_y + 7, 20 + i * 2]], 0.8);

// ================= PRZOD (druk) =================
k("black", "Zderzak", "druk") translate([-30, -ob_gleb/2 - 2, ob_z]) cube([60, 2, 6]);
k("darkorange", "Oslona obiektywu", "druk") translate([0, -ob_gleb/2, obj_z]) rotate([90, 0, 0])
    difference() { cylinder(d = 15, h = 1.5); translate([0, 0, -1]) cylinder(d = 9, h = 4); }

// ================= OGON (druk, wklejany w tyl obudowy) =================
k("dimgray", "Ogon", "druk") {
    translate([-8, ob_gleb/2, podl]) cube([16, 3, 12]);                    // stopka
    hull() {
        translate([0, ob_gleb/2 + 3, podl + 6]) sphere(d = 5);
        translate([0, ob_gleb/2 + ogon_dl, 4]) sphere(d = 5);
    }
    translate([0, ob_gleb/2 + ogon_dl, 4]) sphere(d = 8);
}

// ================= DACH (druk) =================
module dach() {
    k("dimgray", "Dach", "druk") difference() {
        union() {
            rbox(ob_szer, ob_gleb, dach_grub);
            translate([-15, -ob_gleb/2 - 5, 0]) cube([30, 6, dach_grub]);          // daszek nad kamera
            for (x = [-24, 24]) translate([x - 1.5, -12, dach_grub]) cube([3, 26, 1.5]); // zebra
        }
        for (x = [-1, 1], y = [-1, 1]) translate([x * sruba_x, y * sruba_y, -1]) {
            cylinder(d = 2.8, h = 10);
            translate([0, 0, dach_grub - 1]) cylinder(d = 5.5, h = 2);           // leb sruby
        }
        for (i = [-3:3]) translate([i * 5 - 1, 6, -1]) cube([2, 10, 10]);       // wentylacja nad MT3608
        translate([antena_xy[0], antena_xy[1], -1]) cylinder(d = 6.5, h = 10);   // gniazdo SMA anteny
    }
    k("darkorange", "Napis", "druk") translate([0, -8, dach_grub])
        linear_extrude(1) text("ZW-1", size = 7, halign = "center", valign = "center", font = "Liberation Sans:style=Bold");
    k("black", "Antena") translate([antena_xy[0], antena_xy[1], dach_grub]) {
        cylinder(d = 8, h = 3);
        rotate([-10, 0, 0]) cylinder(d = 2.5, h = antena_h);
    }
}
if (dach_tryb == 1) translate([ob_szer + kolo_szer * 2 + 45, 0, 0]) dach();
if (dach_tryb == 2) translate([0, 0, gora]) dach();

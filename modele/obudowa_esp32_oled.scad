// SZKIC: Obudowa na ESP32 z wyswietlaczem OLED 0.96 i przyciskiem tact switch (wymiary w mm)
// Podstawa miesci ESP32 DevKit na slupkach wsporczych z kolkami centrujacymi, z oknem na USB.
// Pokrywa posiada okno i slupki z podparciem pod OLED 0.96, gniazdo na przycisk tact switch oraz 4 sruby M2.5.
// Czesci "druk" = drukowane (Podstawa, Pokrywa); reszta = kupna elektronika.
include <kolory.scad>

// ================= PARAMETRY =================
luz            = 0.2;     // luz montazowy na strone
pokrywa_tryb   = 1;       // 0 = bez pokrywy, 1 = pokrywa obok (do podgladu wnetrza/druku), 2 = zalozona

// Obudowa zewnetrzna
ob_x           = 42.0;    // szerokosc zewnetrzna
ob_y           = 68.0;    // dlugosc zewnetrzna
ob_z_dol       = 14.0;    // wysokosc podstawy
ob_z_gora      = 10.0;    // wysokosc pokrywy
sc             = 2.0;     // grubosc scianki
r_rog          = 3.0;     // zaokraglenie naroznikow

// Sruby narozne M2.5
sruba_x        = ob_x/2 - 5.0;  // rozstaw X: +-16.0 mm
sruba_y        = ob_y/2 - 5.0;  // rozstaw Y: +-29.0 mm
sruba_d_zewn   = 7.0;     // srednica zewnetrzna slupkow naroznych
sruba_d_otw    = 2.2;     // otwor pod gwint M2.5 w podstawie
sruba_d_przel  = 2.8;     // otwor przelotowy w pokrywie
sruba_d_leb    = 5.2;     // pod leb sruby w pokrywie
sruba_leb_h    = 2.5;     // glebokosc zaglebienia pod leb sruby

// ESP32 NodeMCU / DevKit v1 (30 pin)
esp_x          = 28.5;
esp_y          = 52.0;
esp_z          = 1.6;
esp_podl_z     = sc + 3.0; // podparcie plytki (3 mm wolnej przestrzeni na piny pod spodem)
esp_otw_x      = esp_x/2 - 2.5; // 11.75 mm
esp_otw_y      = esp_y/2 - 2.5; // 23.5 mm
esp_pin_len    = 38.0;    // dlugosc zlaczy goldpin (15 pinow)
usb_x          = 8.0;
usb_y          = 6.0;
usb_z          = 3.5;

// Wyswietlacz OLED 0.96 cala I2C (SSD1306)
oled_pos_x     = 0.0;
oled_pos_y     = -5.0;    // przesuniecie OLED ku przodowi obudowy
oled_x         = 27.0;
oled_y         = 27.0;
oled_z         = 1.6;
oled_ekran_x   = 24.5;
oled_ekran_y   = 14.0;
oled_ekran_z   = 1.4;
oled_otw_rast  = 22.0;    // rozstaw otworow montazowych 22x22 mm
oled_otw_d     = 2.0;
oled_slup_h    = 1.5;     // wysokosc slupkow OLED od spodu dachu

// Przycisk Tact Switch 6x6 mm
tact_pos_x     = 0.0;
tact_pos_y     = 18.0;    // umieszczony w gornej czesci pokrywy
tact_x         = 6.0;
tact_y         = 6.0;
tact_z         = 3.5;     // wysokosc korpusu mikrostyku
tact_guzik_d   = 3.5;     // srednica wystajacego guzika
tact_guzik_h   = 4.0;     // wysokosc guzika ponad korpus
tact_otw_d     = 4.2;     // otwor w pokrywie (luz 0.35 mm na strone)

$fn = 40;

// Pomocniczy prostopadloscian z zaokraglonymi rogami
module rbox(w, d, h, r = 3) {
    hull() for (x = [-1, 1], y = [-1, 1])
        translate([x * (w/2 - r), y * (d/2 - r), 0])
            cylinder(r = r, h = h);
}

// ================= PODSTAWA (druk) =================
k("dimgray", "Podstawa", "druk") difference() {
    union() {
        // 1. Skorupa (scianka zewnetrzna minus wnetrze)
        difference() {
            rbox(ob_x, ob_y, ob_z_dol, r_rog);
            translate([0, 0, sc])
                rbox(ob_x - 2*sc, ob_y - 2*sc, ob_z_dol + 1, max(1, r_rog - sc));
        }
        
        // 2. 4 slupki narozne na sruby M2.5 (lacza dno z krawedzia ob_z_dol)
        for (x = [-1, 1], y = [-1, 1])
            translate([x * sruba_x, y * sruba_y, sc])
                cylinder(d = sruba_d_zewn, h = ob_z_dol - sc);
        
        // 3. Slupki podpierajace plytke ESP32 w 4 rogach (z kolkami centrujacymi w otworach PCB)
        for (x = [-1, 1], y = [-1, 1]) {
            translate([x * esp_otw_x, y * esp_otw_y, sc])
                cylinder(d = 5.0, h = esp_podl_z - sc);
            translate([x * esp_otw_x, y * esp_otw_y, esp_podl_z])
                cylinder(d = 2.2, h = 1.4); // bolec centrujacy
        }
        
        // 4. Centralny wspornik podpierajacy srodek plytki ESP32
        translate([-6.0, -4.0, sc])
            cube([12.0, 8.0, esp_podl_z - sc]);
            
        // 5. Prowadnice boczne ustalajace ESP32
        for (x = [-1, 1]) {
            x_pos = x * (esp_x/2 + luz);
            translate([x > 0 ? x_pos : x_pos - 1.5, -7.0, sc])
                cube([1.5, 14.0, (esp_podl_z - sc) + esp_z + 1.2]);
        }
    }
    
    // Otwory w difference:
    // Otwory na sruby M2.5 pod samogwintowanie w slupkach naroznych
    for (x = [-1, 1], y = [-1, 1])
        translate([x * sruba_x, y * sruba_y, ob_z_dol - 8.0])
            cylinder(d = sruba_d_otw, h = 9.0);
            
    // Wyciecie na port USB (z przodu: y = -ob_y/2)
    translate([-6.0, -ob_y/2 - 1.0, esp_podl_z - 0.5])
        cube([12.0, sc + 2.0, ob_z_dol - esp_podl_z + 1.5]);
        
    // Szczeliny wentylacyjne na dnie
    for (i = [-3:3])
        translate([-8.0, i * 5.0 - 1.0, -1.0])
            cube([16.0, 2.0, sc + 2.0]);
}

// ================= ESP32 KUPNE =================
module esp32_modul() {
    // Płytka laminatu z otworami montażowymi
    k("darkgreen", "Plytka ESP32")
        difference() {
            translate([-esp_x/2, -esp_y/2, esp_podl_z])
                cube([esp_x, esp_y, esp_z]);
            for (x = [-1, 1], y = [-1, 1])
                translate([x * esp_otw_x, y * esp_otw_y, esp_podl_z - 0.5])
                    cylinder(d = 2.8, h = esp_z + 1.0);
        }
            
    // Metalowa puszka ekranujaca ESP-WROOM-32
    k("silver", "Ekran ESP-WROOM-32")
        translate([-9.0, 5.0, esp_podl_z + esp_z])
            cube([18.0, 16.0, 3.0]);
            
    // Gniazdo Micro USB / USB-C
    k("silver", "Gniazdo USB")
        translate([-usb_x/2, -esp_y/2 - 1.5, esp_podl_z + esp_z])
            cube([usb_x, usb_y, usb_z]);
            
    // Zlacza goldpin
    k("black", "Listwy goldpin") {
        for (x = [-1, 1]) {
            // piny dolne (przelotowe)
            translate([x * (esp_x/2 - 1.25) - 1.25, -esp_pin_len/2, sc + 0.5])
                cube([2.5, esp_pin_len, esp_podl_z - sc - 0.5]);
            // plastik listwy gornej
            translate([x * (esp_x/2 - 1.25) - 1.25, -esp_pin_len/2, esp_podl_z + esp_z])
                cube([2.5, esp_pin_len, 2.5]);
        }
    }
    
    // Przyciski EN i BOOT na plytce
    k("gold", "Przyciski EN BOOT") {
        translate([-usb_x/2 - 3.5, -esp_y/2 + 1.5, esp_podl_z + esp_z])
            cube([2.5, 3.5, 1.5]);
        translate([usb_x/2 + 1.0, -esp_y/2 + 1.5, esp_podl_z + esp_z])
            cube([2.5, 3.5, 1.5]);
    }
}
esp32_modul();

// ================= POKRYWA (druk + OLED + Tact Switch) =================
module czesc_pokrywa() {
    dach_z = ob_z_gora - sc; // wewnetrzna plaszczyzna dachu (8.0 mm)
    oled_pcb_top_z = dach_z - oled_slup_h; // 6.5 mm
    oled_z_pos = oled_pcb_top_z - oled_z;   // 4.9 mm
    
    // Pokrywa drukowana
    k("steelblue", "Pokrywa", "druk") difference() {
        union() {
            // 1. Skorupa pokrywy (scianka zewnetrzna minus wnetrze)
            difference() {
                rbox(ob_x, ob_y, ob_z_gora, r_rog);
                translate([0, 0, -1])
                    rbox(ob_x - 2*sc, ob_y - 2*sc, dach_z + 1, max(1, r_rog - sc));
            }
            
            // 2. 4 pelne slupki narozne dociskajace do podstawy
            for (x = [-1, 1], y = [-1, 1])
                translate([x * sruba_x, y * sruba_y, 0])
                    cylinder(d = sruba_d_zewn, h = ob_z_gora);
            
            // 3. Slupki montazowe OLED (od dachu w dol)
            for (x = [-1, 1], y = [-1, 1])
                translate([oled_pos_x + x * (oled_otw_rast/2), oled_pos_y + y * (oled_otw_rast/2), oled_pcb_top_z])
                    cylinder(d = 4.5, h = oled_slup_h);
                    
            // Wypustki ustalajace polozenie plytki OLED po bokach (na zewnatrz plytki 27 mm)
            for (x = [-1, 1]) {
                x_g = oled_pos_x + x * (oled_x/2 + luz);
                translate([x > 0 ? x_g : x_g - 1.2, oled_pos_y - 5.0, oled_z_pos])
                    cube([1.2, 10.0, oled_slup_h + oled_z]);
            }
            
            // 4. Kieszen montazowa na korpus przycisku tact switch
            translate([tact_pos_x, tact_pos_y, dach_z - tact_z]) {
                translate([-(tact_x/2 + 1.2), -(tact_y/2 + 1.2), 0])
                    cube([tact_x + 2.4, tact_y + 2.4, tact_z]);
            }
            // Zabki podpierajace korpus przycisku od spodu
            for (y_tab = [-1, 1])
                translate([tact_pos_x - 2.0, tact_pos_y + y_tab * (tact_y/2 + luz) - (y_tab > 0 ? 0.8 : 0), dach_z - tact_z - 1.0])
                    cube([4.0, 0.8, 1.0]);
        }
            
        // Okienko na ekran OLED (przelotowe od poziomu PCB przez caly dach)
        translate([oled_pos_x - oled_ekran_x/2 - luz, oled_pos_y - oled_ekran_y/2 - luz, oled_pcb_top_z - 0.2])
            cube([oled_ekran_x + 2*luz, oled_ekran_y + 2*luz, ob_z_gora - oled_pcb_top_z + 1.0]);
                
        // Otworki w slupkach OLED pod wkreciki M2 (1.8 mm)
        for (x = [-1, 1], y = [-1, 1])
            translate([oled_pos_x + x * (oled_otw_rast/2), oled_pos_y + y * (oled_otw_rast/2), oled_pcb_top_z - 0.5])
                cylinder(d = 1.8, h = oled_slup_h + 1.5);
                
        // Wnetrze kieszeni na korpus tact switcha (z zachowaniem luzu)
        translate([tact_pos_x - (tact_x/2 + luz), tact_pos_y - (tact_y/2 + luz), dach_z - tact_z - 0.05])
            cube([tact_x + 2*luz, tact_y + 2*luz, tact_z + 0.1]);
            
        // Wyciecia na nozki / luty mikrostyku po bokach
        for (x_n = [-1, 1])
            translate([tact_pos_x + (x_n > 0 ? tact_x/2 : -(tact_x/2 + 2.0)), tact_pos_y - 2.5, dach_z - tact_z - 0.05])
                cube([2.0, 5.0, 1.2]);
            
        // Otwor w dachu pokrywy na guzik przycisku tact switch
        translate([tact_pos_x, tact_pos_y, dach_z - 0.5])
            cylinder(d = tact_otw_d, h = sc + 2.0);
                
        // 4 otwory na sruby M2.5 mocujace pokrywe do podstawy
        for (x = [-1, 1], y = [-1, 1]) {
            // Otwor przelotowy M2.5
            translate([x * sruba_x, y * sruba_y, -1])
                cylinder(d = sruba_d_przel, h = ob_z_gora + 2);
            // Zaglebienie na leb sruby od gory
            translate([x * sruba_x, y * sruba_y, ob_z_gora - sruba_leb_h])
                cylinder(d = sruba_d_leb, h = sruba_leb_h + 1.0);
        }
    }
    
    // ================= KUPNY MODUL OLED 0.96 =================
    k("midnightblue", "Plytka OLED 0.96")
        difference() {
            translate([oled_pos_x - oled_x/2, oled_pos_y - oled_y/2, oled_z_pos])
                cube([oled_x, oled_y, oled_z]);
            for (x = [-1, 1], y = [-1, 1])
                translate([oled_pos_x + x * (oled_otw_rast/2), oled_pos_y + y * (oled_otw_rast/2), oled_z_pos - 1])
                    cylinder(d = oled_otw_d, h = oled_z + 2);
        }
        
    k("black", "Szybka OLED")
        translate([oled_pos_x - oled_ekran_x/2, oled_pos_y - oled_ekran_y/2, oled_pcb_top_z])
            cube([oled_ekran_x, oled_ekran_y, oled_ekran_z]);
            
    k("deepskyblue", "Ekran OLED aktywny")
        translate([oled_pos_x - (oled_ekran_x - 3.0)/2, oled_pos_y - (oled_ekran_y - 3.0)/2, oled_pcb_top_z + oled_ekran_z - 0.1])
            cube([oled_ekran_x - 3.0, oled_ekran_y - 3.0, 0.2]);
            
    k("goldenrod", "Piny I2C OLED")
        translate([oled_pos_x - 4.0, oled_pos_y + oled_y/2 - 2.5, oled_z_pos - 3.0])
            cube([8.0, 2.0, 3.0]);
            
    // ================= KUPNY PRZYCISK TACT SWITCH =================
    k("black", "Korpus przycisku")
        translate([tact_pos_x - tact_x/2, tact_pos_y - tact_y/2, dach_z - tact_z])
            cube([tact_x, tact_y, tact_z]);
            
    k("silver", "Blaszka przycisku")
        translate([tact_pos_x - (tact_x - 0.4)/2, tact_pos_y - (tact_y - 0.4)/2, dach_z - 0.3])
            cube([tact_x - 0.4, tact_y - 0.4, 0.3]);
            
    k("red", "Guzik przycisku")
        translate([tact_pos_x, tact_pos_y, dach_z])
            cylinder(d = tact_guzik_d, h = tact_guzik_h);
            
    k("silver", "Nozki przycisku")
        for (x_n = [-1, 1], y_n = [-1, 1])
            translate([tact_pos_x + x_n * (tact_x/2 + 0.4) - 0.4, tact_pos_y + y_n * 1.8 - 0.4, dach_z - tact_z])
                cube([0.8, 0.8, 0.4]);
}

// Ulozenie pokrywy
pokrywa_offset_x = ob_x + 16.0;

if (pokrywa_tryb == 1) {
    translate([pokrywa_offset_x, 0, 0])
        czesc_pokrywa();
}

if (pokrywa_tryb == 2) {
    translate([0, 0, ob_z_dol])
        czesc_pokrywa();
}

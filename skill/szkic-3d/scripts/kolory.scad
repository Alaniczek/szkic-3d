// Biblioteka kolorow i nazw czesci. Uzycie w modelu:
//   include <kolory.scad>
//   k("steelblue") cube(10);                       // czesc w kolorze
//   k("darkgreen", "ESP32-CAM") cube(10);          // kupna czesc z nazwa (klik w podgladzie 3D)
//   k("dimgray", "Obudowa", "druk") cube(10);      // czesc DRUKOWANA (eksport do druku, druk.ps1)
// KOLOR="*" -> wszystko (OpenSCAD); KOLOR="<nazwa lub kolor>" -> tylko ta grupa (eksport)
// PRZEKROJ=true -> kazda czesc przycieta do y >= PRZEKROJ_Y (widok w przekroju, podglad.ps1)
KOLOR = "*";
PRZEKROJ = false;
PRZEKROJ_Y = 0;
module k(c, n = "", d = "") {
    id = n == "" ? c : n;
    if (KOLOR == "*" || KOLOR == id) color(c)
        if (PRZEKROJ) difference() { children(); translate([-300, PRZEKROJ_Y - 600, -300]) cube(600); }
        else children();
}

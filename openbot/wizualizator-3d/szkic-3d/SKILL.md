---
name: szkic-3d
description: Tworzy i poprawia szkice 3D (gadzety, roboty, obudowy, czesci) z opisu lub zdjec jako parametryczny model OpenSCAD, pokazuje je w obracalnym podgladzie 3D w przegladarce (klik = wymiary czesci) i przygotowuje pliki STL tylko z czesci do druku, ze sprawdzeniem kolizji i montazu. Uzyj, gdy uzytkownik prosi o szkic/model/wizualizacje 3D albo zmiane istniejacego modelu.
example-prompt: Zrob mi szkic 3D obudowy na ESP32 z wyswietlaczem OLED 0.96 cala i przyciskiem, do druku 3D.
---

# Szkic 3D (OpenSCAD -> podglad 3D -> druk)

Odpowiadaj po polsku, krotko. Wymaga: OpenSCAD (`C:\Program Files\OpenSCAD\openscad.exe`), Python, PowerShell.

## Skrypty
Skrypty sa w folderze `scripts` tego skilla. Ustal sciezke na poczatku pracy:
```
$S = @(".claude\skills\szkic-3d\scripts", ".agents\skills\szkic-3d\scripts", "$env:USERPROFILE\.claude\skills\szkic-3d\scripts") | Where-Object { Test-Path $_ } | Select-Object -First 1 | Resolve-Path
```
Uruchamiaj je ZAWSZE z katalogu projektu (wyniki laduja w `podglady\` biezacego katalogu).
Domyslny katalog projektow: `$env:USERPROFILE\Desktop\Zizualizacja AI` (chyba ze uzytkownik poda inny).

0. Nowy projekt: w jego katalogu `& "$S\init.ps1"` (tworzy `modele\`, `podglady\`, `modele\kolory.scad`; niczego nie nadpisuje). Brak OpenSCAD -> zapytaj i zainstaluj: `winget install --id OpenSCAD.OpenSCAD -e`.

## Malo tokenow
- Model = krotki plik `.scad`; nigdy nie wklejaj geometrii/STL do czatu.
- Poprawki przez edycje kilku linii (zmienne na gorze pliku), nie przepisuj calosci.
- Do kontroli czytaj JEDEN maly PNG, dopiero po zakonczeniu renderu.

## Konwencja modelu (`modele\<nazwa>.scad`)
```
// SZKIC: <co to jest> (wymiary w mm)
include <kolory.scad>
luz = 0.2;                 // luz montazowy na strone
aku = [40, 30, 5];         // LiPo 503040 (wymiar z dokumentacji)
$fn = 40;
k("dimgray", "Obudowa", "druk") { ... }   // czesc DRUKOWANA
k("darkgreen", "ESP32") cube(...);        // czesc kupna (tylko do sprawdzenia miejsca)
```
- KAZDA czesc w `k("<kolor CSS>")`, `k("<kolor>", "<Nazwa>")` lub `k("<kolor>", "<Nazwa>", "druk")` – literaly w cudzyslowach, nazwy ASCII. Nie uzywaj `color()`.
- Jedna grupa "druk" = jeden wydruk (np. skorupa + slupki + uchwyty razem).
- Os Z = gora, model stoi na z=0. Zmienne po polsku bez ogonkow.

## Kontrola jakosci (ZAWSZE, przed pokazaniem modelu)
1. Lista wymagan: wypisz KAZDA rzecz z prosby (np. "ESP32, OLED 0.96, przycisk, USB") i sprawdz, ze kazda jest w modelu (czesc kupna + otwor/mocowanie w obudowie). Brak = model niegotowy.
2. Obejrzyj `_izo.png` ORAZ `_przekroj.png` (przekroj na y=0; inne miejsce: `-przekroj_y 15`). Na przekroju sprawdz: slupki na sruby istnieja, kazda plytka/bateria/silnik ma podparcie lub uchwyt, otwory trafiaja w porty.
3. Typowy blad: `difference() { union() { skorupa; slupki; podporki; } wnetrze; }` – wyciecie wnetrza USUWA slupki i podporki. Poprawnie:
   `union() { difference() { skorupa; wnetrze; } slupki; podporki; }`, a potem (w zewnetrznym difference) tylko otwory.
4. Wyglad: kupne czesci z rozpoznawalnymi detalami (zlacza, piny, chip, ekran, obiektyw), wyrazne rozne kolory, zaokraglone krawedzie obudowy; pokrywa obok lub rozstrzelona, zeby bylo widac srodek.
5. Dopiero gdy 1-4 sa OK: widok3d + druk.ps1. W odpowiedzi wypisz liste wymagan z odhaczeniem.

## Druk i montaz (zawsze, gdy cos bedzie drukowane)
- Wymiary kupnych czesci bierz z dokumentacji (wyszukaj "<modul> dimensions mm" / datasheet), nie zgaduj; gdy zaleza od sprzedawcy – napisz "zmierz swoj".
- Luzy 0.2 mm na strone dla wsuwanych elementow; otwor pod wkret samogwintujacy M2.5 = 2.2 mm, przelotowy 2.8 mm.
- Kazda kupna czesc musi byc czyms trzymana (rowek, tunel, slupek albo tasma – napisz). Sprawdz kolejnosc skladania, dostep do USB/wlacznika, dlugosc walka vs piasta.
- Przed oddaniem: `& "$S\druk.ps1" modele\<nazwa>.scad [-stol 220x220x250]` -> STL tylko czesci "druk" w `podglady\druk_<nazwa>\`, wymiary, stol, kolizje. Napraw wszystkie kolizje i uruchom ponownie, az bedzie "brak kolizji". Trwa 1-3 min.
- W odpowiedzi: werdykt montazu (co trzyma czesci, kolejnosc, orientacja druku/podpory, material), czego automat nie sprawdzil.

## Workflow
1. Napisz/edytuj model.
2. Kontrola: `& "$S\podglad.ps1" modele\<nazwa>.scad` -> `podglady\<nazwa>_{izo,przod,bok,gora,przekroj}.png`; przeczytaj `_izo` i `_przekroj` (oraz `_przod`/`_bok` przy katach) i przejdz "Kontrole jakosci". Popraw bledy zanim pokazesz.
3. Podglad 3D: `& "$S\widok3d.ps1" modele\<nazwa>.scad` -> `podglady\<nazwa>.html`.
   ZAWSZE pokaz go uzytkownikowi w OpenBot, w karcie wbudowanej przegladarki obok rozmowy:
   a) `& "$S\udostepnij.ps1" podglady\<nazwa>.html` -> wypisuje `ADRES: http://127.0.0.1:<port>/<nazwa>.html` (lokalny serwer w tle, tylko ten komputer).
   b) Otworz ten ADRES narzedziem `openbot_browser.open` (url = ADRES). Gdy nie masz go na liscie narzedzi: `openbot.tool_call` z `{"name":"openbot_browser.open","arguments":{"url":"<ADRES>"}}`.
   c) Po zmianie modelu: widok3d.ps1, potem odswiez te sama karte (lub otworz ADRES ponownie) – nie otwieraj wielu kart tego samego modelu.
   d) Tylko gdy openbot_browser.open odmowi (np. adres lokalny zablokowany): `& "$S\pokaz.ps1" podglady\<nazwa>.html` (okno Edge przy prawej krawedzi ekranu) i powiedz uzytkownikowi, ze karta w OpenBot nie zadzialala.
   Nie uzywaj openbot.html_render do modelu 3D (za duzy, a ramka nie ma dostepu do lokalnego serwera). Nie publikuj modelu na openbot.site bez wyraznej zgody (hosting jest publiczny). Potrzebny internet (three.js z CDN).
   Sterowanie (napisz krotko uzytkownikowi): LPM obrot, PPM przesun, kolko zoom, WASD/strzalki ruch, Q/E dol/gora, Shift szybciej, klik w czesc = wymiary, 2x klik w czesc = przybliz, 2x klik w tlo = caly model; pasek: widoki 3D/Przod/Bok/Gora/Caly, Przekroj (suwak, os X/Y/Z), Rozstrzel (suwak), Miarka (2 punkty = odleglosc); lista "Czesci" (podswietla, reszta przezroczysta, "tylko do druku"); przycisk "STL do druku".
4. Druk: krok z sekcji "Druk i montaz". Otwarcie w OpenSCAD: `& "$S\podglad.ps1" modele\<nazwa>.scad -otworz`.
5. Na koniec krotko: co zrobione, zalozenia, gdzie pliki.

## Pulapki
- `rotate([0, a, 0])` obraca os Z w strone +X dla dodatniego a – sprawdzaj na `_przod`/`_bok`.
- `minkowski()` jest wolne. Nie wywoluj openscad przez `& $exe ... 2>$null` (PS 5.1 po cichu gubi plik) – skrypty uzywaja `Start-Process -Wait` i wypisuja `OK:`/`BLAD:`/`HTML:`; sukces zglaszaj dopiero po `OK:`/`HTML:`.
- Edytujac `widok3d.ps1` trzymaj w nim tylko ASCII; po edycji: `python -I "$S\napraw_ascii.py" "$S\widok3d.ps1"`.

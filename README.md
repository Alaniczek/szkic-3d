# szkic-3d — szkice 3D z opisu, prosto do druku

Narzędzie dla agentów AI (Claude Code, OpenBot), które zamienia opis pomysłu albo zdjęcie
w **parametryczny model 3D** (OpenSCAD), pokazuje go w **interaktywnym podglądzie 3D**
i przygotowuje **pliki STL tylko z części do druku**, ze sprawdzeniem kolizji i montażu.

Zbudowane tak, żeby zużywać mało tokenów: model to krótki plik `.scad` (zwykle < 200 linii),
a poprawki to zmiana kilku liczb na górze pliku.

| Dron zwiadowczy z ESP32-CAM | Przekrój (kontrola wnętrza) | Robot |
|---|---|---|
| ![autko](docs/autko_zwiad.png) | ![przekroj](docs/autko_zwiad_przekroj.png) | ![robot](docs/robot.png) |

## Co potrafi

- **Model z opisu** – każda część ma kolor i nazwę: `k("darkgreen", "ESP32-CAM")`, części drukowane mają znacznik: `k("dimgray", "Obudowa", "druk")`.
- **Podgląd 3D w przeglądarce** (three.js):
  - obracanie, przesuwanie i zoom myszką; ruch klawiszami WASD i strzałkami, Q/E w dół i w górę,
  - klik w część pokazuje jej wymiary, a dwuklik do niej przybliża,
  - widoki 3D, Przód, Bok, Góra,
  - **przekrój** z suwakiem i wyborem osi X/Y/Z, **rozstrzelenie** części, **miarka** (odległość między dwoma punktami),
  - lista części z prześwietlaniem reszty i trybem „tylko do druku”,
  - przycisk „STL do druku”.
- **Kontrola jakości** – widoki PNG oraz przekrój, na którym od razu widać, czy elementy wewnątrz (np. słupki na śruby) w ogóle istnieją.
- **Druk** (`druk.ps1`):
  - eksport tylko części drukowanych, bez kabli i elektroniki,
  - sprawdzenie, czy części mieszczą się na stole drukarki,
  - wykrywanie kolizji części drukowanych z elektroniką i między sobą (liczy objętość przecięcia, więc samo stykanie się części nie jest zgłaszane).

## Wymagania

- Windows, PowerShell 5.1+
- [OpenSCAD](https://openscad.org) (`winget install --id OpenSCAD.OpenSCAD -e`)
- Python 3 (do kontroli druku i lokalnego serwera podglądu)
- Przeglądarka z dostępem do internetu (three.js ładuje się z CDN)

## Instalacja jako skill Claude Code

Skopiuj folder `skill/szkic-3d` do `%USERPROFILE%\.claude\skills\`:

```powershell
Copy-Item skill\szkic-3d "$env:USERPROFILE\.claude\skills\" -Recurse
```

Potem w dowolnym projekcie napisz np. „zrób szkic 3D obudowy na ESP32 z wyświetlaczem OLED” albo wpisz `/szkic-3d`.

## Ręczne użycie skryptów

```powershell
$S = "$env:USERPROFILE\.claude\skills\szkic-3d\scripts"
& "$S\init.ps1"                                  # przygotowuje projekt (modele\, podglady\, kolory.scad)
& "$S\podglad.ps1"   modele\robot.scad            # PNG: izo, przod, bok, gora, przekroj
& "$S\widok3d.ps1"   modele\robot.scad            # podglady\robot.html - interaktywny podglad 3D
& "$S\pokaz.ps1"     podglady\robot.html          # okno podgladu przy prawej krawedzi ekranu
& "$S\udostepnij.ps1" podglady\robot.html         # adres http://127.0.0.1:<port>/robot.html
& "$S\druk.ps1"      modele\autko_zwiad.scad      # STL czesci do druku + kontrola kolizji
```

## OpenBot

Folder `openbot/wizualizator-3d` zawiera gotowego agenta „Wizualizator 3D”:

1. Utwórz w OpenBot nowego agenta i wklej treść `AGENTS.md` jako jego instrukcje.
2. Skopiuj folder `szkic-3d` do folderu `Shared` serwera OpenBot i napisz do agenta: „Skopiuj `Shared\wizualizator-3d\szkic-3d` do swojego workspace i zarejestruj go jako skill (create_skill)”.

Agent otwiera podgląd 3D w karcie wbudowanej przeglądarki OpenBot (`udostepnij.ps1` + `openbot_browser.open`).

## Struktura

```
skill/szkic-3d/          skill Claude Code (SKILL.md + scripts/)
openbot/wizualizator-3d/ agent i skill w wersji dla OpenBot
modele/                  przykladowe modele (.scad) + kolory.scad
docs/                    zrzuty ekranu do README
```

Modele to szkice koncepcyjne. Przed drukiem zmierz swoje moduły, bo wymiary płytek różnią się w zależności od sprzedawcy.

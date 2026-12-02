@echo off
rem Przeciagnij plik .scad na ten plik, zeby otworzyc go w OpenSCAD (obracanie mysza).
rem Uruchomiony bez pliku otwiera robota.
if "%~1"=="" (
  start "" "C:\Program Files\OpenSCAD\openscad.exe" "%~dp0modele\robot.scad"
) else (
  start "" "C:\Program Files\OpenSCAD\openscad.exe" "%~1"
)

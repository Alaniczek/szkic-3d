# Podglad modeli OpenSCAD
# Uzycie:  .\podglad.ps1 modele\nazwa.scad          -> renderuje PNG (izo, przod, gora, bok, przekroj)
#          .\podglad.ps1 modele\nazwa.scad -przekroj_y 20 -> przekroj w innym miejscu
#          .\podglad.ps1 modele\nazwa.scad -stl     -> dodatkowo eksport STL (do druku 3D)
#          .\podglad.ps1 modele\nazwa.scad -otworz  -> otwiera model w OpenSCAD (obracanie mysza)
param(
    [Parameter(Mandatory = $true)][string]$Plik,
    [switch]$stl,
    [switch]$otworz,
    [double]$przekroj_y = 0     # plaszczyzna przekroju (y); widok _przekroj.png
)

$exe = "C:\Program Files\OpenSCAD\openscad.exe"
if (-not (Test-Path $exe)) { Write-Error "Nie znaleziono OpenSCAD: $exe"; exit 1 }
if (-not (Test-Path $Plik)) { Write-Error "Brak pliku: $Plik"; exit 1 }

$nazwa = [IO.Path]::GetFileNameWithoutExtension($Plik)
$wyj = Join-Path (Get-Location).Path "podglady"   # podglady w biezacym projekcie
New-Item -ItemType Directory -Force $wyj | Out-Null

if ($otworz) { Start-Process $exe -ArgumentList "`"$Plik`""; exit 0 }

# widoki: nazwa -> kamera (obrot x,y,z), auto-dopasowanie
$widoki = @{
    "izo"   = "0,0,0,60,0,35,0"
    "przod" = "0,0,0,90,0,0,0"
    "gora"  = "0,0,0,0,0,0,0"
    "bok"   = "0,0,0,90,0,90,0"
}

$Plik = (Resolve-Path $Plik).Path
$log = Join-Path $env:TEMP "podglad_err.txt"

# Uruchamia openscad (Start-Process - "&" w PS 5.1 potrafi po cichu zawiesc) i sprawdza wynik
function Uruchom([string]$cel, [string]$opcje) {
    if (Test-Path $cel) { Remove-Item $cel }
    Start-Process $exe -ArgumentList "-o `"$cel`" $opcje `"$Plik`"" -Wait -NoNewWindow -RedirectStandardError $log
    if (Test-Path $cel) { Write-Host "OK:  $cel" }
    else { Write-Host "BLAD: $cel"; Get-Content $log -Tail 5 }
}

foreach ($w in $widoki.Keys) {
    Uruchom (Join-Path $wyj "${nazwa}_$w.png") "--camera=$($widoki[$w]) --viewall --autocenter --imgsize=800,600 --colorscheme=Tomorrow"
}

# przekroj: model przeciety na y = $przekroj_y (zostaje tyl), widok izo -> widac wnetrze (slupki, uchwyty, czy elektronika ma podparcie)
$kol = Join-Path (Split-Path $Plik) "kolory.scad"
$nowa = Join-Path $PSScriptRoot "kolory.scad"
if ((Test-Path $kol) -and (Test-Path $nowa) -and -not (Select-String -Path $kol -Pattern "PRZEKROJ" -Quiet)) {
    Copy-Item $nowa $kol -Force; Write-Host "zaktualizowano modele\kolory.scad (obsluga przekroju)"
}
Uruchom (Join-Path $wyj "${nazwa}_przekroj.png") "--render -D PRZEKROJ=true -D PRZEKROJ_Y=$przekroj_y --camera=0,0,0,60,0,35,0 --viewall --autocenter --imgsize=800,600 --colorscheme=Tomorrow"

if ($stl) { Uruchom (Join-Path $wyj "$nazwa.stl") "" }

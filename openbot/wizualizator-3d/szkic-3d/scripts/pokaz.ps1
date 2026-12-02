# Otwiera podglad 3D w osobnym oknie (Edge/Chrome w trybie aplikacji, bez paskow) przyklejonym do boku ekranu
# Uzycie: & pokaz.ps1 podglady\nazwa.html [-strona prawa|lewa] [-szerokosc 0.4]
param([Parameter(Mandatory = $true)][string]$Plik, [string]$strona = "prawa", [double]$szerokosc = 0.42)

$Plik = (Resolve-Path $Plik).Path
$url = ([Uri]$Plik).AbsoluteUri
Add-Type -AssemblyName System.Windows.Forms
$ekran = [System.Windows.Forms.Screen]::PrimaryScreen.WorkingArea
$w = [int]($ekran.Width * $szerokosc); $h = $ekran.Height
$x = if ($strona -eq "lewa") { $ekran.Left } else { $ekran.Right - $w }

$przegl = @(
    "${env:ProgramFiles(x86)}\Microsoft\Edge\Application\msedge.exe",
    "$env:ProgramFiles\Microsoft\Edge\Application\msedge.exe",
    "$env:ProgramFiles\Google\Chrome\Application\chrome.exe",
    "$env:LOCALAPPDATA\Google\Chrome\Application\chrome.exe"
) | Where-Object { Test-Path $_ } | Select-Object -First 1

if ($przegl) {
    # osobny profil = okno zawsze otwiera sie z podanym rozmiarem i pozycja, nie miesza sie z kartami uzytkownika
    $profil = Join-Path $env:LOCALAPPDATA "szkic3d-podglad"
    Start-Process $przegl -ArgumentList "--app=`"$url`"", "--window-size=$w,$h", "--window-position=$x,$($ekran.Top)", "--user-data-dir=`"$profil`"", "--no-first-run"
    Write-Host "OK: podglad otwarty z boku ($strona, $w x $h): $Plik"
} else {
    Start-Process $Plik
    Write-Host "OK: brak Edge/Chrome - otwarto w domyslnej przegladarce: $Plik"
}

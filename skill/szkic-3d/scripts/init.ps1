# Przygotowuje biezacy projekt do szkicow 3D (bezpieczne do ponownego uruchomienia - niczego nie nadpisuje)
$proj = (Get-Location).Path
$skr  = $PSScriptRoot

New-Item -ItemType Directory -Force (Join-Path $proj "modele"), (Join-Path $proj "podglady") | Out-Null

$kol = Join-Path $proj "modele\kolory.scad"
if (-not (Test-Path $kol)) { Copy-Item (Join-Path $skr "kolory.scad") $kol; Write-Host "dodano: modele\kolory.scad" }

$lj = Join-Path $proj ".claude\launch.json"
if (-not (Test-Path $lj)) {
    New-Item -ItemType Directory -Force (Join-Path $proj ".claude") | Out-Null
    $json = @'
{
  "version": "0.0.1",
  "configurations": [
    {
      "name": "podglad-3d",
      "runtimeExecutable": "python",
      "runtimeArgs": ["-m", "http.server", "8765", "--bind", "127.0.0.1", "--directory", "podglady"],
      "port": 8765
    }
  ]
}
'@
    [IO.File]::WriteAllText($lj, $json, (New-Object Text.UTF8Encoding $false))
    Write-Host "dodano: .claude\launch.json"
} elseif (-not (Select-String -Path $lj -Pattern '"podglad-3d"' -Quiet)) {
    Write-Host "UWAGA: .claude\launch.json istnieje bez wpisu podglad-3d - dopisz go recznie (Edit)"
}

$bat = Join-Path $proj "Otworz model.bat"
if (-not (Test-Path $bat)) {
    $tresc = "@echo off`r`nrem Przeciagnij plik .scad na ten plik, zeby otworzyc go w OpenSCAD.`r`nif `"%~1`"==`"`" (start `"`" `"%~dp0modele`") else (start `"`" `"C:\Program Files\OpenSCAD\openscad.exe`" `"%~1`")`r`n"
    [IO.File]::WriteAllText($bat, $tresc)
    Write-Host "dodano: Otworz model.bat"
}

if (-not (Test-Path "C:\Program Files\OpenSCAD\openscad.exe")) { Write-Host "BRAK OpenSCAD - zainstaluj: winget install --id OpenSCAD.OpenSCAD -e" }
if (-not (Get-Command python -ErrorAction SilentlyContinue)) { Write-Host "BRAK python - podglad w panelu wymaga python (http.server)" }
Write-Host "gotowe: $proj"

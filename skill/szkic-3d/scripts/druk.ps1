# Przygotowanie do druku 3D + kontrola montazu
# Uzycie: & druk.ps1 modele\nazwa.scad [-fn 64] [-stol 220x220x250]
# - eksportuje TYLKO czesci oznaczone k("kolor", "Nazwa", "druk") -> podglady\druk_<nazwa>\*.stl
# - sprawdza: wymiary czesci, czy mieszcza sie na stole, kolizje czesci drukowanych z innymi czesciami
param([Parameter(Mandatory = $true)][string]$Plik, [int]$fn = 64, [string]$stol = "220x220x250")

$exe = "C:\Program Files\OpenSCAD\openscad.exe"
$Plik = (Resolve-Path $Plik).Path
$nazwa = [IO.Path]::GetFileNameWithoutExtension($Plik)
$wyj = Join-Path (Get-Location).Path "podglady\druk_$nazwa"
$tmp = Join-Path $env:TEMP "druk_$nazwa"
New-Item -ItemType Directory -Force $wyj, $tmp | Out-Null
Get-ChildItem $tmp -Filter *.stl | Remove-Item

$src = Get-Content $Plik -Raw
$grupy = [ordered]@{}
foreach ($m in [regex]::Matches($src, 'k\(\s*"([^"]+)"\s*(?:,\s*"([^"]*)"\s*(?:,\s*"(druk)"\s*)?)?\)')) {
    $n = $m.Groups[2].Value; $id = if ($n) { $n } else { $m.Groups[1].Value }
    if (-not $grupy.Contains($id)) { $grupy[$id] = [bool]$m.Groups[3].Value }
}
if (-not ($grupy.Values -contains $true)) { Write-Host "BLAD: brak czesci oznaczonych `"druk`" w modelu"; exit 1 }

$manifest = @()
foreach ($id in $grupy.Keys) {
    $druk = $grupy[$id]
    $plikStl = Join-Path $tmp "$($id -replace '[^\w]', '_').stl"
    $f = if ($druk) { $fn } else { 24 }
    $args = "-o `"$plikStl`" -D `"KOLOR=\`"$id\`"`" -D `$fn=$f `"$Plik`""
    Start-Process $exe -ArgumentList $args -Wait -NoNewWindow -RedirectStandardError "$tmp\err.txt"
    if (-not (Test-Path $plikStl)) { Write-Host "BLAD eksportu: $id"; Get-Content "$tmp\err.txt" -Tail 3; continue }
    if ($druk) { Copy-Item $plikStl (Join-Path $wyj "$($nazwa)_$($id -replace '[^\w]', '_').stl") -Force }
    $manifest += @{ id = $id; plik = $plikStl; druk = $druk }
}
$mf = Join-Path $tmp "manifest.json"
[IO.File]::WriteAllText($mf, (ConvertTo-Json @($manifest) -Depth 3), (New-Object Text.UTF8Encoding $false))

python -I (Join-Path $PSScriptRoot "druk_sprawdz.py") $mf $stol $exe
Write-Host "Pliki do druku: $wyj"

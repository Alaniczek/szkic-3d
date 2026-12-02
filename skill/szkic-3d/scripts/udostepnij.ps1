# Udostepnia podglad 3D przez lokalny serwer (tylko 127.0.0.1, serwer.py) i wypisuje adres.
# Uzycie: & udostepnij.ps1 podglady\nazwa.html      (najpierw widok3d.ps1)
# Wypisuje:  ADRES: http://127.0.0.1:<port>/<nazwa>.html
#   OpenBot:     openbot_browser.open z tym adresem -> karta wbudowanej przegladarki obok rozmowy
#   Claude Code: navigate panelu przegladarki na ten adres
# Serwer dziala w tle (ukryte okno) i serwuje caly folder podglady\ tego projektu.
param([Parameter(Mandatory = $true)][string]$Plik)

$Plik = (Resolve-Path $Plik).Path
$dir = Split-Path $Plik
$plik = Split-Path $Plik -Leaf

function Odpowiada([int]$port, [string]$sciezka) {
    try { return (Invoke-WebRequest "http://127.0.0.1:$port/$sciezka" -Method Head -UseBasicParsing -TimeoutSec 2).StatusCode } catch {
        if ($_.Exception.Response) { return [int]$_.Exception.Response.StatusCode } else { return 0 }
    }
}

# 1) serwer, ktory juz serwuje ten folder  2) wolny port -> nowy serwer
$port = $null
foreach ($p in 8765..8775) {
    $kod = Odpowiada $p $plik
    if ($kod -eq 200) { $port = $p; break }
    if ($kod -eq 0) {
        Start-Process python -ArgumentList "-I", "`"$(Join-Path $PSScriptRoot 'serwer.py')`"", "$p", "`"$dir`"" -WindowStyle Hidden
        foreach ($i in 1..20) { Start-Sleep -Milliseconds 250; if ((Odpowiada $p $plik) -eq 200) { $port = $p; break } }
        if ($port) { break }
    }
}
if (-not $port) { Write-Host "BLAD: nie udalo sie uruchomic serwera (porty 8765-8775)"; exit 1 }
Write-Host "ADRES: http://127.0.0.1:$port/$plik"

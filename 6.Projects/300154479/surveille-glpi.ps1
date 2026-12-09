# Surveillance de GLPI depuis mon portable : alerte Windows dès qu'une erreur apparaît
# Lancer : powershell -ExecutionPolicy Bypass -File surveille-glpi.ps1
param([string]$Url = "http://10.7.236.222:8080/", [int]$Pause = 10, [int]$Fois = 0)  # Fois = 0 : sans fin

$Host.UI.RawUI.WindowTitle = "Surveillance GLPI"
Add-Type -AssemblyName System.Windows.Forms, System.Drawing
$icone = New-Object System.Windows.Forms.NotifyIcon
$icone.Icon = [System.Drawing.SystemIcons]::Warning
$icone.Visible = $true
$etatPrecedent = ""

Write-Host "Surveillance de $Url toutes les $Pause s (Ctrl+C pour arrêter)"
$n = 0
while ($Fois -eq 0 -or $n -lt $Fois) {
    $n++
    $heure = Get-Date -Format "HH:mm:ss"
    # curl.exe (inclus dans Windows) : code HTTP + contenu de la page
    $fichier = Join-Path $env:TEMP "glpi-page.html"
    $code  = [int](curl.exe -s -o $fichier -w "%{http_code}" --max-time 8 $Url)
    $corps = if (Test-Path $fichier) { Get-Content $fichier -Raw } else { "" }

    if     ($code -eq 0)   { $etat = "Serveur injoignable : Nginx arrêté ou VM éteinte" }
    elseif ($code -eq 502) { $etat = "502 Bad Gateway : PHP-FPM ne répond plus" }
    elseif ($code -ge 500 -and $corps -match "SQL server|base de donn") { $etat = "Erreur base de données ($code) : vérifier MariaDB" }
    elseif ($code -ge 400) { $etat = "Erreur HTTP $code" }
    else                   { $etat = "OK" }

    if ($etat -eq "OK") { Write-Host "[$heure] OK - HTTP $code" -ForegroundColor Green }
    else                { Write-Host "[$heure] ALERTE - $etat" -ForegroundColor Red }

    if ($etat -ne $etatPrecedent) {
        if ($etat -ne "OK") {
            [console]::Beep(1000, 400)
            $icone.ShowBalloonTip(8000, "GLPI en panne", $etat, "Error")
        } elseif ($etatPrecedent -ne "") {
            $icone.ShowBalloonTip(5000, "GLPI rétabli", "Le site répond de nouveau (HTTP $code)", "Info")
        }
        $etatPrecedent = $etat
    }
    if ($Fois -eq 0 -or $n -lt $Fois) { Start-Sleep -Seconds $Pause }
}
$icone.Visible = $false
$icone.Dispose()

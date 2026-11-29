# --------------------------------------
# Validation INF1084 - Service SSH
# --------------------------------------

# Forcer UTF-8
[Console]::OutputEncoding = [System.Text.Encoding]::UTF8
$PSDefaultParameterValues['Set-Content:Encoding'] = 'utf8'

# Pass parameter to students.ps1
. ../.scripts/students.ps1

# --------------------------------------
# VALIDATION
# --------------------------------------

# Importer les fonctions
. ../.scripts/functions.ps1
. ../.scripts/commons.ps1

# Importer les fonctions du lab
. .scripts/functions.ps1

if (-not $WINDOWS_SERVERS) {

    Write-Host `
        "La variable `$WINDOWS_SERVERS n'a pas été trouvée." `
        -ForegroundColor Red

    exit
}

if (-not $SERVERS) {

    Write-Host `
        "La variable `$SERVERS n'a pas été trouvée." `
        -ForegroundColor Red

    exit
}

# --------------------------------------
# README
# --------------------------------------

$timestamp = Get-Date -Format "dd-MM-yyyy HH:mm"

$md = @()

$md += "# Precision au $timestamp"
$md += ""

$md += "| Table des matieres | Description |"
$md += "|--------------------|-------------|"
$md += "| :a: #a-presence | Verification SSH |"

$md += ""
$md += "## Legende"
$md += ""

$md += "| Symbole | Signification |"
$md += "|----------|-------------|"
$md += "| :white_check_mark: | Service SSH actif |"
$md += "| :x: | Service SSH inactif |"
$md += "| :no_entry: | Connexion SSH impossible |"

$md += ""
$md += "## :a: Presence"
$md += ""

$md += "| # | Boreal :id: | :link: VM |  :link: PVE | VM :id: | :lock: SSH |"
$md += "|---|-------------|-----------|------------|----------|------------|"

# --------------------------------------
# Validation
# --------------------------------------

$StudentsPerPVE = 8

$SuccessCount = 0
$Counter = 1

for ($PveIndex = 0; $PveIndex -lt $WINDOWS_SERVERS.Count; $PveIndex++) {

    $PveHost = $WINDOWS_SERVERS[$PveIndex]

    Write-Host ""
    Write-Host "Analyse du groupe associé à $PveHost ..." `
        -ForegroundColor Cyan

    $StartIndex = $PveIndex * $StudentsPerPVE

    $EndIndex = [Math]::Min(
        $StartIndex + $StudentsPerPVE - 1,
        $STUDENTS.Count - 1
    )

    for ($i = $StartIndex; $i -le $EndIndex; $i++) {

        $parts = $STUDENTS[$i] -split '\|'

        $StudentID = $parts[0]
        $GitHubID  = $parts[1]
        $AvatarID  = $parts[2]

        $url = Get-GitHubAvatarLink `
            -GitHubID $GitHubID `
            -AvatarID $AvatarID

        #
        # Format SERVERS:
        # 10.7.236.196|ayoub|101
        #

        $server_parts = $SERVERS[$i] -split '\|'

        $VmIP   = $server_parts[0]
        $VmUser = $server_parts[1]
        $VmId   = $server_parts[2]

        $PveUrl = "https://$($PveHost):8006"

        Write-Host ""
        Write-Host `
            "Verification SSH sur $VmUser@$VmIP ..." `
            -ForegroundColor Yellow

        try {

            $SSHStatus = ssh `
                -i ~/.ssh/b300098957@ramena `
                -o ConnectTimeout=10 `
                -o BatchMode=yes `
                "$VmUser@$VmIP" `
                "systemctl is-active ssh 2>/dev/null"

            if ($LASTEXITCODE -eq 255) {
                throw "Connexion SSH impossible"
            }

            $SSHStatus = $SSHStatus.Trim()

            if ($SSHStatus -eq "active") {

                $Status = ":white_check_mark:"

                $SuccessCount++

                Write-Host `
                    "Étudiant $StudentID : SSH actif" `
                    -ForegroundColor Green
            }
            else {

                $Status = ":x:"

                Write-Host `
                    "Étudiant $StudentID : SSH inactif" `
                    -ForegroundColor Red
            }

        }
        catch {

            $Status = ":no_entry:"

            Write-Host `
                "Étudiant $StudentID : SSH inaccessible" `
                -ForegroundColor Red

        }

        $md += "| $Counter | [$StudentID](../$StudentID/README.md) :point_right: $url | $VmUser@$VmIP | [$PveHost]($PveUrl) | $VmId | $Status |"

        $Counter++
    }
}

# --------------------------------------
# Résumé
# --------------------------------------

$TotalStudents = $Counter - 1
$md += Write-Summary -SuccessCount $SuccessCount -TotalCount $TotalStudents


# --------------------------------------
# Export
# --------------------------------------

$OutputFile = ".scripts/Check.md"

$md | Out-File `
    -FilePath $OutputFile `
    -Encoding utf8

Write-Host ""
Write-Host `
    "README.md généré avec succès !" `
    -ForegroundColor Green

Write-Host `
    "$SuccessCount / $TotalStudents étudiants ont SSH actif." `
    -ForegroundColor Green

Write-Host `
    "Fichier : $OutputFile" `
    -ForegroundColor Yellow
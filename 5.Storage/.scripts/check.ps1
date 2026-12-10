# --------------------------------------
# Validation INF1085 - Stockage NVMe
# --------------------------------------

[Console]::OutputEncoding = [System.Text.Encoding]::UTF8
$PSDefaultParameterValues['Set-Content:Encoding'] = 'utf8'

. ../.scripts/students.ps1

# --------------------------------------
# VALIDATION
# --------------------------------------

. ../.scripts/functions.ps1
. ../.scripts/commons.ps1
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
$md += "| :a: #a-presence | Verification du stockage NVMe |"

$md += ""
$md += "## Legende"
$md += ""

$md += "| Symbole | Signification |"
$md += "|----------|-------------|"
$md += "| :bullettrain_side: | VM stockée sur nvme-storage |"
$md += "| :x: | VM absente du stockage NVMe |"
$md += "| :no_entry: | SSH impossible vers le PVE |"

$md += ""
$md += "## :a: Presence"
$md += ""

$md += "| # | Boreal :id: | :link: PVE | VM :id: | :floppy_disk: NVMe |"
$md += "|---|-------------|------------|---------|--------------------|"

# --------------------------------------
# Validation
# --------------------------------------

$StudentsPerPVE = 9

$SuccessCount = 0
$Counter = 1

for ($PveIndex = 0; $PveIndex -lt $WINDOWS_SERVERS.Count; $PveIndex++) {

    $PveHost = $WINDOWS_SERVERS[$PveIndex]

    Write-Host ""
    Write-Host "Analyse du serveur PVE $PveHost..." `
        -ForegroundColor Cyan

    try {

        $Command = @(
            "for vm in `$(qm list | sed 1d | awk '{print `$1}'); do"
            "    qm config `$vm | grep -q nvme-storage && echo `$vm"
            "done"
        ) -join "`n"

        $Output = ssh `
            -i ~/.ssh/b300098957@ramena `
            -o ConnectTimeout=10 `
            -o BatchMode=yes `
            "root@$PveHost" `
            $Command

        if ($LASTEXITCODE -eq 255) {
            throw "Connexion SSH impossible"
        }

        $NVMeVMs = @{}

        foreach ($VmId in ($Output -split '\s+')) {

            $VmId = $VmId.Trim()

            if (-not [string]::IsNullOrWhiteSpace($VmId)) {

                $NVMeVMs[$VmId] = $true

                Write-Host `
                    "VM $VmId utilise nvme-storage sur $PveHost" `
                    -ForegroundColor Green
            }
        }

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

            $server_parts = $SERVERS[$i] -split '\|'

            $VmIP   = $server_parts[0]
            $VmUser = $server_parts[1]
            $VmId   = $server_parts[2]

            $PveUrl = "https://$($PveHost):8006"

            if (
                $VmId -ne "0" -and
                $NVMeVMs.ContainsKey($VmId)
            ) {

                $Status = ":bullettrain_side:"

                $SuccessCount++

                Write-Host `
                    "Étudiant $StudentID : VM $VmId utilise nvme-storage" `
                    -ForegroundColor Green
            }
            else {

                $Status = ":x:"

                Write-Host `
                    "Étudiant $StudentID : VM $VmId n'utilise pas nvme-storage" `
                    -ForegroundColor Red
            }

            $md += "| $Counter | [$StudentID](../$StudentID/README.md) :point_right: $url | [$PveHost]($PveUrl) | $VmId | $Status |"

            $Counter++
        }
    }
    catch {

        Write-Host `
            "Erreur sur $PveHost : $($_.Exception.Message)" `
            -ForegroundColor Red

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

            $md += "| $Counter | [$StudentID](../$StudentID/README.md) :point_right: $url | - | - | :no_entry: |"

            $Counter++
        }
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
Write-Host "README.md généré avec succès !" `
    -ForegroundColor Green

Write-Host `
    "$SuccessCount / $TotalStudents VM utilisent nvme-storage." `
    -ForegroundColor Green

Write-Host `
    "Fichier : $OutputFile" `
    -ForegroundColor Yellow
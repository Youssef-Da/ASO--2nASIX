param(
    [string]$fitxer    = ".\grups_exercici.csv",
    [string]$ruta      = "DC=musiccloud,DC=local",
    [string]$scope     = "Global",
    [string]$categoria = "Security",
    [string]$log       = ".\registre.log"
)

function Escriure-Log {
    param([string]$nivell, [string]$missatge)
    $data = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
    Add-Content -Path $log -Value "$data [$nivell] $missatge"
}

function Comprovar-Ruta {
    try {
        Get-ADObject -Identity $ruta -ErrorAction Stop | Out-Null
        return $true
    }
    catch {
        Escriure-Log "ERR" "La ruta especificada no existeix: $ruta"
        return $false
    }
}

function Crear-Grup {
    param([string]$nom, [string]$rutaOU, [string]$pare)

    try {
        Get-ADObject -Identity $rutaOU -ErrorAction Stop | Out-Null
    }
    catch {
        Escriure-Log "ERR" "La ruta '$rutaOU' no existeix, no es crea el grup '$nom'"
        return
    }

    $existeix = $false
    try {
        Get-ADGroup -Identity $nom -ErrorAction Stop | Out-Null
        $existeix = $true
    }
    catch {
        $existeix = $false
    }

    if ($existeix) {
        Escriure-Log "AVIS" "El grup '$nom' ja existeix, no es torna a crear"
        return
    }

    New-ADGroup -Name $nom -Path $rutaOU -GroupScope $scope -GroupCategory $categoria -ErrorAction Stop
    Escriure-Log "LOG" "S'ha creat el grup '$nom' a la ruta '$rutaOU'"

    if ($pare) {
        try {
            Add-ADGroupMember -Identity $pare -Members $nom -ErrorAction Stop
            Escriure-Log "LOG" "S'ha afegit el grup '$nom' dins del grup '$pare'"
        }
        catch {
            Escriure-Log "ERR" "El grup pare '$pare' no existeix, no s'afegeix el grup '$nom'"
        }
    }
}

Escriure-Log "LOG" "Inici de l'execució del script"

if (-not (Comprovar-Ruta)) {
    exit
}

if (-not (Test-Path $fitxer)) {
    Escriure-Log "ERR" "No s'ha trobat el fitxer '$fitxer'"
    exit
}

$Grups = Import-Csv $fitxer

foreach ($grup in $Grups) {
    $rutaCompleta = "$($grup.Ruta),$ruta"
    Crear-Grup -nom $grup.Nom -rutaOU $rutaCompleta -pare $grup.GrupPare
}

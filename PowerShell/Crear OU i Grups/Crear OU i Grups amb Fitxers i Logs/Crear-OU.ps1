# Passar OU i Grups a fitxers, que es pugui triar la ruta però que n'hi hagi una una per defecte. A més, que comprovi que el fitxer existeix.
param(
    [string]$fitxer = ".\ou_exercici.csv",
    [string]$ruta   = "DC=musiccloud,DC=local",
    [string]$log = ".\registre.log"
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
function Crear-OU {
    param([string]$nom, [string]$rutaOU)

    if ($rutaOU) {
        $rutaCompleta = "$rutaOU,$ruta"
        try {
            Get-ADObject -Identity $rutaCompleta -ErrorAction Stop | Out-Null
        }
        catch {
            Escriure-Log "ERR" "La ruta '$rutaCompleta' no existeix, no es crea l'OU '$nom'"
            return
        }
    }
    else {
        $rutaCompleta = $ruta
    }

    $existeix = $false
    try {
        Get-ADOrganizationalUnit -Identity "OU=$nom,$rutaCompleta" -ErrorAction Stop | Out-Null
        $existeix = $true
    }
    catch {
        $existeix = $false
    }

    if ($existeix) {
        Escriure-Log "AVIS" "L'OU '$nom' ja existeix a la ruta '$rutaCompleta'"
        return
    }

    try {
        New-ADOrganizationalUnit -Name $nom -Path $rutaCompleta -ErrorAction Stop
        Escriure-Log "LOG" "S'ha creat l'OU '$nom' a la ruta '$rutaCompleta'"
        }
    catch {
        Escriure-Log "ERR" "No s'ha pogut crear l'OU '$nom'"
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

$OUs = Import-Csv $fitxer

foreach ($ou in $OUs) {
    Crear-OU -nom $ou.Nom -rutaOU $ou.Ruta
} 

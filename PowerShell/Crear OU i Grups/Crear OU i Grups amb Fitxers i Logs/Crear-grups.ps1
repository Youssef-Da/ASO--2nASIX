param(
    [Parameter(Mandatory=$true)]
    [string]$fitxer = ".\grups_exercici.csv",
    [Parameter(Mandatory=$true)]
    [string]$ruta   = ".\registre.log"
)
function Comprovar-Ruta {
    try {
        Get-ADObject -Identity $ruta -ErrorAction Stop | Out-Null
        return $true
    }
    catch {
        return $false
    }
}
function Crear-Grup {
    param([string]$nom)

    try {
        Get-ADGroup -Identity $nom -ErrorAction Stop | Out-Null
    }
    catch {
        New-ADGroup -Name $nom -Path $ruta -GroupScope $scope -GroupCategory $categoria -ErrorAction Stop
    }

    if ($pare) {
        Add-ADGroupMember -Identity $pare -Members $nom -ErrorAction Stop
    }
}

if (-not (Comprovar-Ruta)) {
    exit
}

if (-not (Test-Path $fitxer)) {
    exit
}

$Grups = Import-Csv $fitxer

foreach ($grup in $Grups) {
    $rutaCompleta = "$($grup.Ruta)$ruta"
    Crear-Grup -nom $grup.Nom -rutaOU $rutaCompleta -pare $grup.GrupPare
}

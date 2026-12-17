param(
    [string]$fitxer    = ".\usuaris_exercici.csv",
    [string]$ruta      = "DC=musiccloud,DC=local",
    [string]$log       = ".\registre_usuaris.log"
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

function Escriure-Log {
    param([string]$nivell, [string]$missatge)
    $data = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
    Add-Content -Path $log -Value "$data [$nivell] $missatge"
}

function Crear-Usuaris {
    param([string]$nom, [string]$cognoms, [string]$usuari, [string]$rutaOU, [string]$grup, [string]$AltresGrups, [securestring]$contrasenya)

    try {
        Get-ADObject -Identity $rutaOU -ErrorAction Stop | Out-Null
    }
    catch {
        Escriure-Log "ERR" "La ruta '$rutaOU' no existeix, no es crea l'usuari '$usuari'"
        return
    }

    try {
        Get-ADUser -Identity $usuari -ErrorAction Stop | Out-Null
        Escriure-Log "AVIS" "L'usuari '$usuari' ja existeix, no es torna a crear"
        return
    }
    catch {
    }

    try {
        New-ADUser `
            -Name "$nom $cognoms" `
            -GivenName $nom `
            -Surname $cognoms `
            -SamAccountName $usuari `
            -UserPrincipalName "$usuari@musiccloud.local" `
            -Path $rutaOU `
            -AccountPassword $contrasenya `
            -ChangePasswordAtLogon $true `
            -Enabled $true `
            -ErrorAction Stop

        Escriure-Log "LOG" "S'ha creat l'usuari '$usuari' a la ruta '$rutaOU'"
    }
    catch {
        Escriure-Log "ERR" "No s'ha pogut crear l'usuari '$usuari': $($_.Exception.Message)"
        return
    }

    if ($grup) {
        try {
            Add-ADGroupMember -Identity $grup -Members $usuari -ErrorAction Stop
            Escriure-Log "LOG" "S'ha afegit l'usuari '$usuari' al grup '$grup'"
        }
        catch {
            Escriure-Log "ERR" "No s'ha pogut afegir l'usuari '$usuari' al grup '$grup': $($_.Exception.Message)"
        }
    }
    if ($AltresGrups) {
        try {
            Add-ADGroupMember -Identity $AltresGrups -Members $usuari -ErrorAction Stop
            Escriure-Log "LOG" "S'ha afegit l'usuari '$usuari' al grup '$AltresGrups'"
        }
        catch {
            Escriure-Log "ERR" "No s'ha pogut afegir l'usuari '$usuari' al grup '$AltresGrups': $($_.Exception.Message)"
        }
    }
}

if (-not (Comprovar-Ruta)) {
    Escriure-Log "ERR" "La ruta '$ruta' no existeix, es cancel·la l'execució"
    exit
}

if (-not (Test-Path $fitxer)) {
    Escriure-Log "ERR" "El fitxer '$fitxer' no existeix, es cancel·la l'execució"
    exit
}

$contrasenya = Read-Host -AsSecureString "Contrasenya inicial"
$Usuaris = Import-Csv $fitxer -Delimiter ";"

foreach ($u in $Usuaris) {
    $rutaCompleta = "$($u.Ruta),$ruta"
    Crear-Usuaris -nom $u.Nom -cognoms $u.Cognoms -usuari $u.Usuari -rutaOU $rutaCompleta -grup $u.Grup -AltresGrups $u.AltresGrups -contrasenya $contrasenya
}

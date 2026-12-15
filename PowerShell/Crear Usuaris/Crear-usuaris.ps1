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

function Crear-Usuaris {
    param([string]$nom, [string]$cognoms, [string]$usuari, [string]$rutaOU, [string]$grup, [string]$grupExtra, [securestring]$contrasenya)

    try {
        New-ADUser
            
            -Name "$nom $cognoms" 
            -GivenName $nom 
            -Surname $cognoms 
            -SamAccountName $usuari 
            -UserPrincipalName "$usuari@musiccloud.local" 
            -Path $rutaOU 
            -AccountPassword $contrasenya 
            -ChangePasswordAtLogon $true 
            -Enabled $true

        Add-ADGroupMember -Identity $grup -Members $usuari
}

catch {
    return
}
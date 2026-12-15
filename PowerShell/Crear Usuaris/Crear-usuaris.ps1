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
    param([string]$nom, [string]$rutaOU)
    try{
        New-ADUser
            -Name
            -GivenName
            -Surname
            -SamAccountName
            -UserPrincipalName
            -Path $ruta
            -AccountPassword
            -AsSecureString
            -ChangePasswordAtLogon $true
            -Enable $true
        Add-ADGroupMember -Identity $grup -Members 
    }
    catch {
        return
    }
}
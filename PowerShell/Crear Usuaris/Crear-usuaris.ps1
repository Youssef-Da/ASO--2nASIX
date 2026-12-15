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

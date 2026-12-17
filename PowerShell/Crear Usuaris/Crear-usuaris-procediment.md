# Procediment per crear l'script Crear-usuaris.ps1

L'objectiu de l'script és crear usuaris, així que la comanda principal és `New-ADUser`. Abans d'escriure l'script, l'he provat directament a la consola del servidor per crear un usuari:

## 1. Comanda principal

```powershell
New-ADUser -Name "Dídac Gassó" -GivenName "Dídac" -Surname "Gassó" -SamAccountName "dgasso" -UserPrincipalName "dgasso@musiccloud.local" -Path "OU=Administracio,OU=Usuaris,DC=musiccloud,DC=local" -AccountPassword (Read-Host -AsSecureString "Contrasenya") -ChangePasswordAtLogon $true -Enabled $true
```

- -Name: el nom complet de l'usuari.
- -GivenName i -Surname: el nom i els cognoms.
- -SamAccountName: el nom d'inici de sessió.
- -UserPrincipalName: el nom d'inici de sessió amb el domini.
- -Path: l'OU on es crearà l'usuari.
- -AccountPassword: la contrasenya inicial, que es demana sense mostrar-la a la pantalla.
- -ChangePasswordAtLogon: obliga a canviar la contrasenya el primer cop que entra.
- -Enabled: activa el compte.

Per comprovar que s'ha creat correctament

```powershell
Get-ADUser -Identity "dgasso"
```

L'usuari també ha de pertànyer al grup del seu departament. Per això necessito una segona comanda

```powershell
Add-ADGroupMember -Identity "GRP_Administracio" -Members "dgasso"
```

Per comprovar-ho

```powershell
Get-ADGroupMember -Identity "GRP_Administracio"
```

## 2. Parts variables i parts fixes

Parts que canvien de les comandes principals, miro quines parts canvien cada vegada que vull crear un usuari diferent i quines es mantenen sempre igual.

```powershell
New-ADUser -Name "Dídac Gassó" -GivenName "Dídac" -Surname "Gassó" -SamAccountName "dgasso" -UserPrincipalName "dgasso@musiccloud.local" -Path "OU=Administracio,OU=Usuaris,DC=musiccloud,DC=local" -AccountPassword (Read-Host -AsSecureString "Contrasenya") -ChangePasswordAtLogon $true -Enabled $true
Add-ADGroupMember -Identity "GRP_Administracio" -Members "dgasso"
```

| Part de la comanda | Tipus | Per què |
|---|---|---|
| New-ADUser | Fixa | És sempre la mateixa comanda, només creem usuaris |
| -Name | Variable | És el nom i els cognoms de cada usuari|
| -GivenName | Variable | Cada usuari té un nom diferent |
| -Surname | Variable | Cada usuari té uns cognoms diferents |
| -SamAccountName | Variable | Cada usuari té el seu nom d'inici de sessió |
| -UserPrincipalName | Variable | Canvia amb l'usuari, però el domini @musiccloud.local sempre és el mateix, així que l'script el forma amb Usuari |
| -Path | Variable | Cada usuari va a l'OU del seu departament |
| -AccountPassword | Variable | La contrasenya es demana en executar l'script i no es guarda enlloc, així que és un paràmetre de l'script |
| -ChangePasswordAtLogon | Fixa | Tots els usuaris han de canviar la contrasenya el primer cop que entren |
| -Enabled | Fixa | Tots els comptes s'activen en crear-los |
| Add-ADGroupMember | Fixa | És sempre la mateixa comanda per posar un usuari dins d'un grup |
| -Identity | Variable | El grup canvia segons el departament de l'usuari |
| -Members | Variable | És el mateix SamAccountName de l'usuari que s'acaba de crear |

## 3. Fitxer de dades d'entrada

Agafo les parts variables de l'apartat 2 com el nom, els cognoms, l'usuari, la ruta i el grup i les poso com a columnes d'un fitxer CSV.

```csv
Nom;Cognoms;Usuari;Ruta;Grup;AltresGrups
Dídac;Gassó;dgasso;OU=Administracio,OU=Usuaris;GRP_Administracio
Pere;Espinalt;pespinalt;OU=Externs,OU=Usuaris;
```

- Nom i Cognoms: -Name, -GivenName i -Surname.
- Usuari: Serveix per -SamAccountName i -UserPrincipalName.
- Ruta: l'OU de l'usuari sense el domini, que l'script afegeix.
- Grup: El grup del departament. Els externs no en tenen, així que el deixo buit.
- AltresGrups: un segon grup, només per als administradors (GRP_Administradors). Als altres usuaris el deixo buit.


## 4. Situacions no normals

Quines situacions poden fer que l'script falli?

| Situació | Exemple |
|---|---|
| La ruta del fitxer CSV no és vàlida | El fitxer usuaris_exercici.csv no existeix o el nom està mal escrit |
| La ruta de l'OU d'un usuari no és valida | OU=NoExisteix,OU=Usuaris |
| L'usuari ja existeix | Tornar a executar l'script amb les mateixes dades |
| El grup de l'usuari no existeix | Grup apunta a un grup que no s'ha creat |
| La contrasenya no compleix la politica del domini | Una contrasenya massa curta|



## 5. Què farà el programa en cada situació d'error

| Situació | Què fa l'script |
|---|---|
| La ruta del fitxer CSV no és vàlida | Escriu l'error al log i cancel·la l'execució, perquè sense dades no pot crear cap usuari |
| La ruta de l'OU d'un usuari no és vàlida | Escriu l'error al log, no crea aquest usuari i continua amb la següent fila |
| L'usuari ja existeix | Escriu un avís al log, no el torna a crear i continua amb la següent fila |
| El grup de l'usuari no existeix | Escriu l'error al log, crea l'usuari igualment però no l'afegeix a aquest grup, i continua |
| La contrasenya no compleix la política del domini | Escriu l'error al log, no afegeix l'usuari a cap grup i continua amb la següent fila |


## 6. Que funcioni el cas en què tot va bé

El fitxer CSV, la ruta del domini i el fitxer de log amb un valor per defecte

```powershell
param(
    [string]$fitxer    = ".\usuaris_exercici.csv",
    [string]$ruta      = "DC=musiccloud,DC=local",
    [string]$log       = ".\registre_usuaris.log"
)
```

Funció Crear-Usuaris: rep les dades d'una fila, crea l'usuari i l'afegeix als seus grups. Si Grup o AltresGrups estan buits, se'ls salta

```powershell
function Crear-Usuaris {
    param([string]$nom, [string]$cognoms, [string]$usuari, [string]$rutaOU, [string]$grup, [string]$AltresGrups, [securestring]$contrasenya)

    New-ADUser `
        -Name "$nom $cognoms" `
        -GivenName $nom `
        -Surname $cognoms `
        -SamAccountName $usuari `
        -UserPrincipalName "$usuari@musiccloud.local" `
        -Path $rutaOU `
        -AccountPassword $contrasenya `
        -ChangePasswordAtLogon $true `
        -Enabled $true

    if ($grup) {
        Add-ADGroupMember -Identity $grup -Members $usuari
    }
    if ($AltresGrups) {
        Add-ADGroupMember -Identity $AltresGrups -Members $usuari
    }
}
```

Bucle: Demano la contrasenya una sola vegada, llegeixo el CSV i crido la funció per cada fila. A la ruta de la fila li afegeixo la del domini

```powershell
$contrasenya = Read-Host -AsSecureString "Contrasenya inicial"
$Usuaris = Import-Csv $fitxer -Delimiter ";"

foreach ($u in $Usuaris) {
    $rutaCompleta = "$($u.Ruta),$ruta"
    Crear-Usuaris -nom $u.Nom -cognoms $u.Cognoms -usuari $u.Usuari -rutaOU $rutaCompleta -grup $u.Grup -AltresGrups $u.AltresGrups -contrasenya $contrasenya
}
```

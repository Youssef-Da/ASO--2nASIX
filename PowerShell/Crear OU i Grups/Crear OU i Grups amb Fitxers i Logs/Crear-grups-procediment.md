# Procediment per crear l'script Crear-grups.ps1

En aquest document explico els passos que he seguit per construir l'script `Crear-grups.ps1`, que crea els grups de seguretat de MusicCloud a partir d'un fitxer CSV i els afegeix dins del seu grup pare.

## 1. Comanda principal

L'objectiu de l'script és crear grups, així que la comanda principal és New-ADGroup. Abans d'escriure l'script, l'he provat directament a la consola del servidor per crear un grup:

```powershell
New-ADGroup -Name "GRP_Direccio" -Path "OU=Grups,DC=musiccloud,DC=local" -GroupScope Global -GroupCategory Security
```

- -Name: el nom del grup que volem crear.
- -Path: l'OU on es crearà el grup.
- -GroupScope: l'àmbit del grup Global, DomainLocal o Universal.
- -GroupCategory: el tipus de grup Security o Distribution. 

Per comprovar que s'ha creat correctament:

```powershell
Get-ADGroup -Identity "GRP_Direccio"
```

Alguns grups han d'anar dins d'un altre per exemple GRP_CapAdministracio dins de GRP_Administracio. Per això necessito una segona comanda:

```powershell
Add-ADGroupMember -Identity "GRP_Administracio" -Members "GRP_CapAdministracio"
```

- -Identity: el grup pare, que és el que rep el membre.
- -Members: el grup que s'afegeix dins del pare.

Per comprovar-ho:

```powershell
Get-ADGroupMember -Identity "GRP_Administracio"
```

## 2. Parts variables i parts fixes

Un cop tinc les comandes principals, miro quines parts canvien cada vegada que vull crear un grup diferent i quines es mantenen sempre igual.

```powershell
New-ADGroup -Name "GRP_Direccio" -Path "OU=Grups,DC=musiccloud,DC=local" -GroupScope Global -GroupCategory Security
Add-ADGroupMember -Identity "GRP_Administracio" -Members "GRP_CapAdministracio"
```

| Part de la comanda | Tipus | Per què |
|---|---|---|
| New-ADGroup | Fixa | És sempre la mateixa comanda, només creem grups |
| -Name | Variable | Cada grup té un nom diferent GRP_Direccio, GRP_Informatica... |
| -Path | Variable | Cada grup pot anar en una OU diferent |
| -GroupScope | Variable | L'àmbit pot canviar, així que és un paràmetre de l'script amb valor per defecte Global |
| -GroupCategory | Variable | El tipus pot canviar, així que és un paràmetre de l'script amb valor per defecte Security |
| Add-ADGroupMember | Fixa | És sempre la mateixa comanda per posar un grup dins d'un altre |
| -Identity | Variable | El grup pare canvia segons el grup i alguns grups no en tenen |
| -Members | Variable | És el mateix nom del grup que s'acaba de crear |



## 3. Fitxer de dades d'entrada

Agafo les parts variables de l'apartat 2 com el nom del grup, la seva ruta i el seu grup pare i les poso com a columnes d'un fitxer CSV.

```csv
Nom,Ruta,GrupPare
GRP_Administracio,OU=Grups,
GRP_CapAdministracio,OU=Grups,GRP_Administracio
```


## 4. Situacions no normals

Quines situacions poden fer que l'script falli?

| Situació | Exemple |
|---|---|
| La ruta del fitxer CSV no és vàlida | El fitxer grups_exercici.csv no existeix o el nom està mal escrit |
| La ruta de l'OU d'un grup no és vàlida | OU=NoExisteix |
| El grup ja existeix | Tornar a executar l'script amb les mateixes dades |
| El grup pare no existeix | GrupPare apunta a un grup que no s'ha creat |

## 5. Què farà el programa en cada situació d'error

Tots els errors queden apuntats al fitxer de log, amb la categoria ERR per als errors i AVIS per als avisos.

| Situació | Què fa l'script |
|---|---|
| La ruta del fitxer CSV no és vàlida | Escriu l'error al log i cancel·la l'execució, perquè sense dades no pot crear cap grup |
| La ruta de l'OU d'un grup no és vàlida | Escriu l'error al log, no crea aquest grup i continua amb la següent fila |
| El grup ja existeix | Escriu un avís al log, no el torna a crear i continua amb la següent fila |
| El grup pare no existeix | Escriu l'error al log, crea el grup igualment però no l'afegeix al pare, i continua amb la següent fila |


### Comprovació de les situacions d'error

Abans d'escriure l'script, he comprovat al servidor que PowerShell detecta cada situació de l'apartat 4.

**1. La ruta del fitxer CSV no és vàlida**

```powershell
Test-Path .\noexisteix.csv
```

![Prova del fitxer CSV que no existeix](./Imatges%20Crear-grups/prova-csv.png)

- Esperat: False, per poder aturar l'script abans de llegir el fitxer.
- Obtingut: False


**2. La ruta de l'OU d'un grup no és vàlida**

```powershell
Get-ADObject -Identity "OU=NoExisteix,DC=musiccloud,DC=local"
```

![Prova de l'OU que no existeix](./Imatges%20Crear-grups/prova-ou.png)

- Esperat: un error, perquè l'OU no existeix.
- Obtingut: ADIdentityNotFoundException. Això és el que haurà de capturar el try/catch de l'script.

**3. El grup ja existeix**

```powershell
Get-ADGroup -Identity GRP_Prova | Select-Object Name,DistinguishedName
```

![Prova del grup que ja existeix](./Imatges%20Crear-grups/prova-grup-existeix.png)

- Esperat: que trobi el grup, així l'script sabrà que no l'ha de tornar a crear.
- Obtingut: troba el grup dins de `OU=Grups`.


**4. El grup pare no existeix**

```powershell
Get-ADGroup -Identity GRP_NoExisteix
```

![Prova del grup pare que no existeix](./Imatges%20Crear-grups/prova-pare-no-existeix.png)

- Esperat: un error, perquè el grup no existeix.
- Obtingut: ADIdentityNotFoundException, igual que amb l'OU.

**Grup pare que sí que existeix**

Per comprovar el cas normal, afegeixo GRP_ProvaFill dins de GRP_Prova i miro els membres

```powershell
Add-ADGroupMember -Identity GRP_Prova -Members GRP_ProvaFill
Get-ADGroupMember -Identity GRP_Prova | Select-Object Name,objectClass
```

![Prova del grup pare que existeix](./Imatges%20Crear-grups/prova-pare-existeix.png)

- Esperat: que GRP_ProvaFill surti com a membre de GRP_Prova.
- Obtingut: surt GRP_ProvaFill de tipus group.

## 6. Fase 2: arreglar l'script error per error

Els errors de l'script que tenia i com els he arreglat:

### Versió 1. Que funcioni el cas en què tot va bé

Paràmetres: $ruta valia `.\registre.log`, però l'script la feia servir com a ruta d'Active Directory, i Mandatory impedia fer servir els valors per defecte. Ho he separat en paràmetres amb valor per defecte, i he afegit $scope, $categoria i $log, que no existien:

```powershell
param(
    [string]$fitxer    = ".\grups_exercici.csv",
    [string]$ruta      = "DC=musiccloud,DC=local",
    [string]$scope     = "Global",
    [string]$categoria = "Security",
    [string]$log       = ".\registre.log"
)
```

Log: Afegeixo la mateixa funció Escriure-Log que a `Crear-OU.ps1`, que escriu la data, la categoria LOG, ERR o AVIS i el missatge:

```powershell
function Escriure-Log {
    param([string]$nivell, [string]$missatge)
    $data = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
    Add-Content -Path $log -Value "$data [$nivell] $missatge"
}
```

Funció `Crear-Grup`: Es cridava amb -rutaOU i -pare, però només tenia el paràmetre -nom. Ara els té tots tres, i crea el grup a la ruta de la fila:

```powershell
function Crear-Grup {
    param([string]$nom, [string]$rutaOU, [string]$pare)

    try {
        Get-ADGroup -Identity $nom -ErrorAction Stop | Out-Null
    }
    catch {
        New-ADGroup -Name $nom -Path $rutaOU -GroupScope $scope -GroupCategory $categoria -ErrorAction Stop
        Escriure-Log "LOG" "S'ha creat el grup '$nom' a la ruta '$rutaOU'"
    }

    if ($pare) {
        Add-ADGroupMember -Identity $pare -Members $nom -ErrorAction Stop
        Escriure-Log "LOG" "S'ha afegit el grup '$nom' dins del grup '$pare'"
    }
}
```

Ruta de cada fila: Abans faltava la coma entre la ruta de la fila i la del domini. Ara la ruta completa es munta així

```powershell
$rutaCompleta = "$($grup.Ruta),$ruta"
Crear-Grup -nom $grup.Nom -rutaOU $rutaCompleta -pare $grup.GrupPare
```
Per exemple, la fila GRP_Direccio,OU=Grups, es crea a OU=Grups,DC=musiccloud,DC=local.


**Prova de la versió 1**

Executo l'script al servidor amb el CSV complet i un log nou, perquè no es barregi amb altres proves:

```powershell
./Crear-grups.ps1 -fitxer ./grups_exercici.csv -ruta "DC=musiccloud,DC=local" -log ./registre-v1-grups.log
```

Primer miro el log:

```powershell
Get-Content ./registre-v1-grups.log
```

![Log de la versió 1](./Imatges%20Crear-grups/versio1-log.png)

Després comprovo que els grups existeixen i que cada grup pare té el seu membre:

```powershell
Get-ADGroup -SearchBase "OU=Grups,DC=musiccloud,DC=local" -Filter * | Sort-Object Name | ForEach-Object { "{0} -> membres: {1}" -f $_.Name, ((Get-ADGroupMember $_ | ForEach-Object Name) -join ", ") }
```

![Grups creats a la versió 1](./Imatges%20Crear-grups/versio1-grups-creats.png)

- Esperat: els 10 grups creats a OU=Grups, i els 4 grups dins del seu grup pare.
- Obtingut: S'han creat els 10 grups. GRP_Administracio, GRP_SuportTecnic, GRP_ProduccioMusical i GRP_Informatica tenen com a membre el seu grup, i la resta no en tenen. Al log hi ha una línia d'inici i una de creació per cada grup.

### Arreglo 2. Ruta de l'OU no vàlida a una fila

L'error: si la OU d'una fila no existeix, New-ADGroup falla i l'script s'atura, sense log.

Al principi de Crear-Grup comprovo que la ruta existeix. Si no, escric l'error, no creo el grup i el return passa a la fila següent:

```powershell
try {
    Get-ADObject -Identity $rutaOU -ErrorAction Stop | Out-Null
}
catch {
    Escriure-Log "ERR" "La ruta '$rutaOU' no existeix, no es crea el grup '$nom'"
    return
}
```

**Prova de l'arreglo 2**

Faig un CSV amb una fila amb una OU que no existeix i una altra de bona, i miro el log:

```powershell
Set-Content ./prova-arreglo2.csv "Nom,Ruta,GrupPare","GRP_ProvaOU,OU=NoExisteix,","GRP_Prova,OU=Grups,"
./Crear-grups.ps1 -fitxer ./prova-arreglo2.csv -log ./registre-arreglo2-grups.log
Get-Content ./registre-arreglo2-grups.log
```

![Log de l'arreglo 2](./Imatges%20Crear-grups/arreglo2-log.png)

- Esperat: error a la fila de l'OU que no existeix, sense crear el grup, i la fila següent es crea amb normalitat.
- Obtingut: Al log surt `[ERR]` per GRP_ProvaOU i l'script continua i crea GRP_Prova.


### Arreglo 3. El grup ja existeix

L'error: si el grup ja existeix no s'avisava al log, i s'intentava afegir igualment al grup pare.

Ara si existeix, escric un avís, no el torno a crear i `return` passa a la fila següent:

```powershell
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
```

**Prova de l'arreglo 3**

Els 10 grups ja existeixen, així que executo l'script amb el CSV complet i miro el log:

```powershell
./Crear-grups.ps1 -log ./registre-arreglo3-grups.log
Get-Content ./registre-arreglo3-grups.log
```

![Log de l'arreglo 3](./Imatges%20Crear-grups/arreglo3-log.png)

- Esperat: un avís per cada grup, sense tornar a crear cap.
- Obtingut: 10 línies `[AVIS]`, una per grup, i cap `[LOG]` de creació.


### Arreglo 4. El grup pare no existeix

L'error: si el grup pare no existeix, Add-ADGroupMember dona una excepció que no es controla i l'script s'atura.

Ara ho poso dins d'un try/catch. El grup ja s'ha creat abans, així que només es registra l'error i es continua amb la fila:

```powershell
if ($pare) {
    try {
        Add-ADGroupMember -Identity $pare -Members $nom -ErrorAction Stop
        Escriure-Log "LOG" "S'ha afegit el grup '$nom' dins del grup '$pare'"
    }
    catch {
        Escriure-Log "ERR" "El grup pare '$pare' no existeix, no s'afegeix el grup '$nom'"
    }
}
```

**Prova de l'arreglo 4**

Faig un CSV amb un grup que té un grup pare que no existeix

```powershell
Set-Content ./prova-arreglo4-grups.csv "Nom,Ruta,GrupPare","GRP_Prova,OU=Grups,GRP_NoExisteix"
./Crear-grups.ps1 -fitxer ./prova-arreglo4-grups.csv -log ./registre-arreglo4-grups.log
Get-Content ./registre-arreglo4-grups.log
```

![Log de l'arreglo 4](./Imatges%20Crear-grups/arreglo4-log.png)

- Esperat: Que el grup es creï i que surti un error perquè el pare no existeix, sense aturar l'script.
- Obtingut: Al log surt `[LOG]` de la creació de GRP_Prova i `[ERR]` perquè GRP_NoExisteix no existeix.

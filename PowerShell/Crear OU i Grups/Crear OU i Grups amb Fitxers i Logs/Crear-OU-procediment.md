# Procediment per crear l'script Crear-OU.ps1

En aquest document explico els passos que he seguit per construir l'script `Crear-OU.ps1`, que crea les unitats organitzatives de MusicCloud a partir d'un fitxer CSV.

## 1. Comanda principal

L'objectiu de l'script és crear OUs, així que la comanda principal és `New-ADOrganizationalUnit`. Abans d'escriure l'script, l'he provat directament a la consola del servidor per crear una OU:

```powershell
New-ADOrganizationalUnit -Name "Usuaris" -Path "OU=MusicCloud,DC=musiccloud,DC=local"
```

- `-Name` → el nom de l'OU que volem crear.
- `-Path` → la ruta (Distinguished Name) on es crearà l'OU.

Per comprovar que s'ha creat correctament:

```powershell
Get-ADOrganizationalUnit -Identity "OU=Usuaris,OU=MusicCloud,DC=musiccloud,DC=local"
```

## 2. Parts variables i parts fixes

Un cop tinc la comanda principal, miro quines parts canvien cada vegada que vull crear una OU diferent i quines es mantenen sempre igual.

```powershell
New-ADOrganizationalUnit -Name "Usuaris" -Path "OU=MusicCloud,DC=musiccloud,DC=local"
```

| Part de la comanda | Tipus | Per què |
|---|---|---|
| `New-ADOrganizationalUnit` | Fixa | És sempre la mateixa comanda, només creem OUs |
| `-Name` | Variable | Cada OU té un nom diferent (Usuaris, Grups, Direccio...) |
| `-Path` | Variable | Cada OU pot anar en un lloc diferent del domini |

Les parts variables són les que hauré de llegir des del fitxer de dades, així no cal modificar l'script cada vegada que vull crear una OU nova.

## 3. Fitxer de dades d'entrada

Agafo les parts variables de l'apartat 2 `-Name` i `-Path` i les poso com a columnes d'un fitxer CSV.

## 4. Situacions no normals

A part del cas en què tot va bé, he pensat quines situacions poden fer que l'script falli.

| Situació | Exemple |
|---|---|
| La ruta del fitxer CSV no és vàlida | El fitxer ou_exercici.csv no existeix o el nom està mal escrit |
| La ruta del path de l'OU no és vàlida | OU=NoExisteix |
| L'OU ja existeix | Tornar a executar l'script amb les mateixes dades |

## 5. Què farà el programa en cada situació d'error

Per cada situació de l'apartat 4 he decidit com ha de reaccionar l'script. Tots els errors queden apuntats al fitxer de log.

| Situació | Què fa l'script |
|---|---|
| La ruta del fitxer CSV no és vàlida | Escriu l'error al log i cancel·la l'execució, perquè sense dades no pot crear cap OU |
| La ruta del path de l'OU no és vàlida | Escriu l'error al log, no crea aquesta OU i continua amb la següent fila |
| L'OU ja existeix | Escriu un avís al log, no la torna a crear i continua amb la següent fila |

Només el primer error atura l'script. Els altres dos afecten només una fila, així que la resta d'OUs del fitxer es poden crear igualment.

### Comprovació de les situacions d'error

He provat cada situació amb l'script actual al servidor.

**Prova 1. El fitxer CSV no existeix**

```powershell
./Crear-OU.ps1 -fitxer ./noexisteix.csv -ruta "DC=musiccloud,DC=local" -log ./registre.log
```

![Prova 1](./Imatges%20Crear-OU/prova1-fitxer-no-existeix.png)

- Esperat: escriure l'error al log i cancel·lar.
- Obtingut: l'script es cancel·la i no crea cap OU, però al log només surt ERR i es perd el missatge. Passa perquè Escriure-Log només té un paràmetre i la crido amb dos "ERR" i el missatge.

**Prova 2. La ruta del path no és vàlida**

```powershell
./Crear-OU.ps1 -fitxer ./ou_exercici.csv -ruta "OU=NoExisteix,DC=musiccloud,DC=local" -log ./registre.log
```

![Prova 2](./Imatges%20Crear-OU/prova2-ruta-no-valida.png)

- Esperat: escriure l'error al log, saltar aquesta fila i continuar amb la següent.
- Obtingut: el missatge del log és correcte, però l'script es cancel·la sencer. Passa perquè ara la ruta és un paràmetre únic per a tot l'script, no una columna de cada fila del CSV.

**Prova 3. L'OU ja existeix**

```powershell
New-ADOrganizationalUnit -Name Proves -Path "DC=musiccloud,DC=local"
./Crear-OU.ps1 -fitxer ./ou_exercici.csv -ruta "OU=Proves,DC=musiccloud,DC=local" -log ./registre.log
```

![Prova 3](./Imatges%20Crear-OU/prova3-ou-ja-existeix.png)

![OUs creades](./Imatges%20Crear-OU/prova3-ous-creades.png)

- Esperat: escriure un avís al log, no tornar-la a crear i continuar.
- Obtingut: detecta que l'OU ja existeix, però tot i així intenta crear-la i surt un ERR al log. Passa perquè la variable $existeix no es posa mai a $true. A més, totes les OUs s'han creat directament a Proves, i els departaments d'Equips s'han detectat com a repetits. Passa perquè l'script no fa servir la columna Ruta del CSV.

**Conclusió:** l'script actual no compleix el que he decidit a l'apartat 5. Aquests resultats són el punt de partida per a la Fase 2, on el tornaré a fer per versions.



## 6. Fase 2: arreglar l'script error per error

Com que l'script ja estava fet, no el torno a escriure des de zero. El vaig arreglant a poc a poc sobre el mateix fitxer, i cada arreglo correspon a un dels errors de les proves de la fase 1. Primer faig que funcioni el cas en què tot va bé i després afegeixo el control de cada error, un per un.

### Arreglo 1. Fer servir la columna Ruta del CSV

L'error: tot es creava a la ruta del paràmetre -ruta i la columna `Ruta` del CSV s'ignorava.

Ara `Crear-OU` rep també la ruta de la fila i construeix la ruta completa:

```powershell
function Crear-OU {
    param([string]$nom, [string]$rutaOU)

    if ($rutaOU) {
        $rutaCompleta = "$rutaOU,$ruta"
    }
    else {
        $rutaCompleta = $ruta
    }
```

- Si la fila té `Ruta` per exemple OU=Usuaris, l'OU es crea dins d'aquesta OU: OU=Usuaris,DC=musiccloud,DC=local.
- Si la fila no té `Ruta`, l'OU es crea directament a la ruta del paràmetre `-ruta`.

I al bucle principal passo la columna de cada fila:

```powershell
Crear-OU -nom $ou.Nom -rutaOU $ou.Ruta
```

**Prova de l'arreglo 1**

Executo l'script amb el CSV complet al servidor, amb un log nou perquè no es barregi amb el de les proves anteriors

```powershell
./Crear-OU.ps1 -fitxer ./ou_exercici.csv -ruta "DC=musiccloud,DC=local" -log ./registre-v1.log
```

Primer miro el log:

```powershell
Get-Content ./registre-v1.log
```

![Log de l'arreglo 1](./Imatges%20Crear-OU/arreglo1-log.png)

Després comprovo que les OUs existeixen als llocs que indica el CSV.

```powershell
Get-ADOrganizationalUnit -Filter * | Where-Object { $_.DistinguishedName -notlike "*Proves*" -and $_.Name -ne "Domain Controllers" } | Sort-Object DistinguishedName | ForEach-Object { $_.DistinguishedName }
```

![OUs creades a l'arreglo 1](./Imatges%20Crear-OU/arreglo1-ous-creades.png)

- Esperat: les 5 OUs principals a l'arrel del domini i les 11 restants dins d'Usuaris i Equips, segons la columna `Ruta`.
- Obtingut: s'han creat les 16 OUs i cada una és al seu lloc. Direccio, Administracio, SuportTecnic, ProduccioMusical i Informatica surten dues vegades, una dins d'Usuaris i una dins d'Equips, i ja no es detecten com a repetides perquè la ruta és diferent. Al log hi ha una línia de creació per cada OU i cap error.

### Arreglo 2. Missatge i nivell al log

L'error a la prova 1 el log només mostrava l'ERR i es perdia el missatge. Escriure-Log només tenia un paràmetre, i quan la cridava amb dos "ERR" i el missatge, el segon no s'escrivia.

Ara la funció rep dos paràmetres, el nivell i el missatge, i el nivell es posa entre claudàtors a cada línia del log:

```powershell
function Escriure-Log {
    param([string]$nivell, [string]$missatge)
    $data = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
    Add-Content -Path $log -Value "$data [$nivell] $missatge"
}
```

Faig servir tres nivells:

| Nivell | Quan |
|---|---|
| `LOG` | Tot va bé, inici de l'script i cada OU creada |
| `ERR` | Error, el fitxer CSV no existeix, la ruta no és vàlida o no s'ha pogut crear l'OU |
| `AVIS` | Avís, l'OU ja existeix |

Sempre poso el nivell davant del missatge:

```powershell
Escriure-Log "ERR" "No s'ha trobat el fitxer '$fitxer'"
```
**Prova de l'arreglo 2**

Repeteixo la prova 1 amb un fitxer CSV que no existeix i un log nou, i després miro el log:

```powershell
./Crear-OU.ps1 -fitxer ./noexisteix.csv -ruta "DC=musiccloud,DC=local" -log ./registre-arreglo2.log
Get-Content ./registre-arreglo2.log
```

![Log de l'arreglo 2](./Imatges%20Crear-OU/arreglo2-log.png)

- Esperat: Escriure l'error al log amb la categoria i el missatge sencer, i cancel·lar.
- Obtingut: L'script es cancel·la i al log surt `[ERR] No s'ha trobat el fitxer './noexisteix.csv'`. Ara el missatge ja no es perd.


### Arreglo 3. L'OU ja existeix

L'error a la prova 3 l'script detectava que l'OU ja existia i escrivia l'avís, però després la intentava crear igualment i sortia un ERR al log. La variable $existeix començava a $false i no es posava mai a $true, i l'avís s'escrivia dins del try, abans de saber què fer.

Ara, si `Get-ADOrganizationalUnit` troba l'OU, poso $existeix a $true. Si no la troba, salta al catch i es queda a false:

```powershell
$existeix = $false
try {
    Get-ADOrganizationalUnit -Identity "OU=$nom,$rutaCompleta" -ErrorAction Stop | Out-Null
    $existeix = $true
}
catch {
    $existeix = $false
}
```

L'avís només s'escriu una vegada, al if que surt de la funció amb return sense intentar crear l'OU:

```powershell
if ($existeix) {
    Escriure-Log "AVIS" "L'OU '$nom' ja existeix a la ruta '$rutaCompleta'"
    return
}
```

**Prova de l'arreglo 3**

Les 16 OUs ja existeixen al domini de la prova de l'arreglo 1. Torno a executar l'script amb el CSV complet i un log nou, i després miro el log:

```powershell
./Crear-OU.ps1 -fitxer ./ou_exercici.csv -ruta "DC=musiccloud,DC=local" -log ./registre-arreglo3.log
Get-Content ./registre-arreglo3.log
```

![Log de l'arreglo 3](./Imatges%20Crear-OU/arreglo3-log.png)

- Esperat: Escriure un avís al log per cada OU, no tornar-la a crear i continuar amb la següent.
- Obtingut: Al log hi ha un `[AVIS]` per cadascuna de les OUs i cap `[ERR]`. Ja no intenta crear les OUs que existeixen, i Direccio, Administracio, SuportTecnic, ProduccioMusical i Informatica es comproven a les dues rutes, Usuaris i Equips.


### Arreglo 4. Ruta no vàlida a una fila i paràmetres per defecte

L'error a la prova 2 si la ruta no existia, l'script es cancel·lava sencer. A més, fitxer i ruta eren Mandatory, i així els valors per defecte no servien mai.

Ara, si la fila té `Ruta`, comprovo que existeix abans de crear l'OU. Si no existeix, escric l'error, salto aquesta fila i continuo amb la següent:

```powershell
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
```

I trec `[Parameter(Mandatory=$true)]` dels paràmetres, perquè agafin els valors per defecte quan no els poso:

```powershell
param(
    [string]$fitxer = ".\ou_exercici.csv",
    [string]$ruta   = "DC=musiccloud,DC=local",
    [string]$log = ".\registre.log"
)
```

Si el paràmetre -ruta no existeix, l'script continua cancel·lant-se, perquè afecta totes les files.


**Prova de l'arreglo 4**

Faig un CSV amb una fila amb una ruta que no existeix i una altra bona, i executo l'script sense -ruta perquè agafi la de per defecte:

```powershell
Set-Content ./prova-arreglo4.csv "Nom,Ruta","Musica,OU=NoExisteix","Usuaris,"
./Crear-OU.ps1 -fitxer ./prova-arreglo4.csv -log ./registre-arreglo4.log
Get-Content ./registre-arreglo4.log
```

![Log de l'arreglo 4 i 5](./Imatges%20Crear-OU/arreglo4-log.png)


- Esperat: Escriure l'error de la fila amb la ruta dolenta, saltar-la i continuar amb la següent, fent servir la ruta per defecte.
- Obtingut: Al log surt `[ERR]` per l'OU i l'script continua amb Usuaris, que surt com a `[AVIS]` perquè ja existeix. Sense posar `-ruta` ha fet servir `DC=musiccloud,DC=local`.

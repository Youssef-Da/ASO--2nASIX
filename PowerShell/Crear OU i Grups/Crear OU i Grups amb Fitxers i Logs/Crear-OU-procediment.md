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

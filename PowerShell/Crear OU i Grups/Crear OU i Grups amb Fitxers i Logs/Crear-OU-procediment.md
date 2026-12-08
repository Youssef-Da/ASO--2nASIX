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

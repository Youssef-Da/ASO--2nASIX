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

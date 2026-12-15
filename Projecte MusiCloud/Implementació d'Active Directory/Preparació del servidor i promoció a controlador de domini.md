# Pràctica

## Objectiu

Preparar el servidor `SRV-AD-01` i promocionar-lo com a primer controlador de domini del domini `musiccloud.local`.
## Escenari

L’empresa **MusicCloud** vol iniciar la implantació d’Active Directory Domain Services.

El servidor Windows Server que s’utilitzarà com a controlador de domini serà:
```text
SRV-AD-01
```
El domini que es crearà serà:
```text
musiccloud.local
```
Aquest servidor també proporcionarà el servei DNS del domini.
## Tasques

### Part 1. Configuració inicial del servidor

Configureu el servidor perquè compleixi els requisits següents:

| Element           | Valor              |
| ----------------- | ------------------ |
| Nom del servidor  | `SRV-AD-01`        |
| Adreça IP         | fixa               |
| DNS preferit      | el mateix servidor |
| Connexió de xarxa | operativa          |
| Zona horària      | correcta           |
| Hora del sistema  | correcta           |
La configuració IP concreta dependrà de la xarxa del laboratori. Anoteu els valors utilitzats.

Completeu la taula següent:

| Paràmetre        | Valor configurat |
| ---------------- | ---------------- |
| Adreça IP        |   192.168.1.23    |
| Màscara          |  255.255.255.0   |
| Porta d’enllaç   |   192.168.1.1    |
| DNS preferit     |   192.168.1.2    |
| Nom del servidor |       SRV-AD-01  |

Comandes utilitzades per instal·lar el servidor
```
Rename-Computer -NewName "SRV-AD-01" -Restart

New-NetIPAddress -InterfaceAlias "Ethernet" -IPAddress 192.168.1.23-PrefixLength 24 -DefaultGateway 192.168.1.1

Set-DnsClientServerAddress -InterfaceAlias "Ethernet" -ServerAddresses 192.168.1.2

Set-TimeZone -Id "Romance Standard Time"
Get-Date
```
### Part 2. Instal·lació del rol AD DS

Localitzeu i utilitzeu el procediment adequat per instal·lar el rol AD DS i promocionar el servidor a controlador de domini. Documenteu breument les comandes o passos utilitzats.

Instal·lació de l'AD:

Comandes:
```
Get-WindowsFeature AD-Domain-Services
```
```
Install-WindowsFeature AD-Domain-Services -IncludeManagementTools
```
![Install Domain Service](.\install-DS.png)


### Part 3. Promoció a controlador de domini
Promocioneu el servidor a controlador de domini amb les opcions següents:

| Opció                                  | Valor              |
| -------------------------------------- | ------------------ |
| Tipus d’implantació                    | Crear un nou bosc  |
| Nom del domini arrel                   | `musiccloud.local` |
| Servidor DNS                           | Sí                 |
| Catàleg global                         | Sí                 |
| Nom NetBIOS                            | `MUSICCLOUD`       |
| Controlador de domini de només lectura | No                 |
| Reinici final                          | Sí                 |
Definiu una contrasenya segura per al mode de restauració de serveis de directori.

Promoció de controladors:

Primer es fa una prova de requisits previs per comprova que es compleixen les condicions:

```
Test-ADDSForestInstallation -DomainName 'musiccloud.local' -DomainNetbiosName 'MUSICCLOUD' -InstallDns:$true
```

Després fem la promoció:

```
Install-ADDSForest -DomainName "musiccloud.local" -DomainNetbiosName "MUSICCLOUD" -InstallDns:$true
```

### Part 4. Verificació

![alt text](.\image-1.png)

![alt text](.\image-2.png)

![alt text](.\image-3.png)


Després del reinici, comproveu:

1. Que el servidor s’anomena `SRV-AD-01`.
    
2. Que el domini `musiccloud.local` existeix.
    
3. Que el servidor és controlador de domini.
    
4. Que el servei DNS està instal·lat.
    
5. Que el DNS resol correctament el domini.
    
    
Completeu la taula següent. Adjunta la comanda que has utilitzat per a cada una de les comprovacions.

| Comprovació                          | Resultat |
| ------------------------------------ | -------- |
| Nom del servidor                     | SRV-AD-01|
| IP fixa configurada                  |     X     |
| AD DS instal·lat                     |     X     |
| Domini creat                         | DNSRoot: musiccloud.local i NetBIOSName: MUSICCLOUD        |
| DNS instal·lat                       |      X   |
| Resolució de `musiccloud.local`      | Retorna l'adreça IP del servidor|
| Eines d’Active Directory disponibles | Mòdul ActiveDirectory disponible  |

## Preguntes

Responeu breument:

1. Per què `SRV-AD-01` necessita una IP fixa?

>Perquè és el controlador de domini i el servidor DNS, els clients i els altres servidors el localitzen per la seva IP. Si l'adreça canviés, els clients perdrien el domini i els registres DNS quedarien incorrectes.
    
2. Per què és necessari DNS en un domini Active Directory?

> Perquè Active Directory fa servir DNS per localitzar els controladors de domini i els serveis del domini. Sense DNS, els clients no poden unir-se al domini, autenticar-se ni trobar el controlador de domini.
    
3. Quina diferència hi ha entre instal·lar AD DS i promocionar el servidor a controlador de domini?

>Instal·lar AD DS només afegeix al servidor els fitxers i les eines del rol, però el servidor continua sent un servidor normal. La promoció és el pas que el configura realment com a controlador de domini, crea el bosc i el domini, la base de dades d'Active Directory, i configura el DNS.
    
4. Quin és el nom del domini creat?

>musiccloud.local
    
5. Quin és el nom NetBIOS del domini?

>MUSICCLOUD
    
6. Per què no és recomanable que els clients del domini utilitzin un DNS extern com a DNS principal?

>Perquè un DNS extern no coneix els registres interns del domini musiccloud.local ni els registres SRV dels controladors, de manera que els clients no podrien trobar el controlador de domini ni iniciar sessió. Els clients han d'usar el DNS del controlador de domini, i només aquest servidor ha de sortir a internet mitjançant un reenviador.


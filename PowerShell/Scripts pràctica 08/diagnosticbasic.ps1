# PROCESSOS
Write-Host "===== PROCESSOS ====="
$processos = Get-Process | Sort-Object CPU -Descending | Select-Object -First 5 Name, Id, CPU
$processos | Format-Table

# SERVEIS
Write-Host "===== SERVEIS ====="
$serveis = Get-Service
$serveisEnExecucio = $serveis | Where-Object { $_.Status -eq "Running" }
$serveisNoExecutats = $serveis | Where-Object { $_.Status -ne "Running" }

Write-Host "Total de serveis: $($serveis.Count)"
Write-Host "Serveis en execucio: $($serveisEnExecucio.Count)"
Write-Host "Serveis no executats: $($serveisNoExecutats.Count)"

# FITXERS
Write-Host "===== FITXERS ====="
$fitxers = Get-ChildItem -File | Sort-Object Length -Descending | Select-Object -First 3 Name, Length
$fitxers | Format-Table

# RESUM
Write-Host "===== RESUM ====="
Write-Host "Processos analitzats: $($processos.Count)"
Write-Host "Serveis analitzats: $($serveis.Count)"
Write-Host "Fitxers analitzats: $($fitxers.Count)"
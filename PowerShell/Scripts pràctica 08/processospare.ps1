foreach ($proces in Get-Process) {
    $nom = $proces.Name
    $id = $proces.Id
    $threads = $proces.Threads

    Write-Host ""
    Write-Host "=========================== $nom ($id) ============================"
    Write-Host ""
    Write-Host "Total threads: $($threads.Count)"
    Write-Host ""

    foreach ($thread in $threads) {
        $idThread = $thread.Id
        $tempsCPU = $thread.TotalProcessorTime
        Write-Host "ID: $idThread CPU TIME: $tempsCPU"
    }
}
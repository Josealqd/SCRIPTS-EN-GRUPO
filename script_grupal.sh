# Jose Almeida Parte 1

#Parte 2: Cayetano Córdova
function Start-ProgressBar {
    [CmdletBinding()]
    param (
        [Parameter(Mandatory = $true)]
        $Title,
        
        [Parameter(Mandatory = $true)]
        [int]$Timer
    )
    
    for ($i = 1; $i -le $Timer; $i++) {
        Start-Sleep -Seconds 1
        $percentComplete = ($i / $Timer) * 100
        Write-Progress -Activity $Title -Status "$i seconds elapsed" -PercentComplete $percentComplete
    }
} 
Start-ProgressBar -Title "Test timeout" -Timer 30
#Despues de terminar el script, y correr el código, en el terminal se ve el timer de 1 a 30 segundos, con un "Test timeout" antes.
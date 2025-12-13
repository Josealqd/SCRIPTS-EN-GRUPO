# Jose Almeida Parte 1
PRIMER SCRIPT: INSTALAR POWERSHELL EN CODESPACE
sudo apt-get update
sudo apt-get install -y wget apt-transport-https software-properties-common
source /etc/os-release
wget -q https://packages.microsoft.com/config/ubuntu/$VERSION_ID/packages-microsoft-prod.deb
sudo dpkg -i packages-microsoft-prod.deb
rm packages-microsoft-prod.deb
sudo apt-get update
sudo apt-get install -y powershell
pwsh
SEGUNDO SCRIPT: CREAR BARRA DE PROGRESO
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

#Parte 4: Cristoher Quisilema
TERCER SCRIPT: SISTEMA DE LOGs DE EVENTOS DEL SISTEMA
function New-FolderCreation {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory = $true)]
        [string]$foldername
    )

    # Create absolute path for the folder relative to current location
    $logpath = Join-Path -Path (Get-Location).Path -ChildPath $foldername
    if (-not (Test-Path -Path $logpath)) {
        New-Item -Path $logpath -ItemType Directory -Force | Out-Null
    }

    return $logpath
}

function Write-Log {
    [CmdletBinding()]
    param(
        # Create parameter set
        [Parameter(Mandatory = $true, ParameterSetName = 'Create')]
        [Alias('Names')]
        [object]$Name,                    

        [Parameter(Mandatory = $true, ParameterSetName = 'Create')]
        [string]$Ext,

        [Parameter(Mandatory = $true, ParameterSetName = 'Create')]
        [string]$folder,

        [Parameter(ParameterSetName = 'Create', Position = 0)]
        [switch]$Create,

        # Message parameter set
        [Parameter(Mandatory = $true, ParameterSetName = 'Message')]
        [string]$message,

        [Parameter(Mandatory = $true, ParameterSetName = 'Message')]
        [string]$path,

        [Parameter(Mandatory = $false, ParameterSetName = 'Message')]
        [ValidateSet('Information','Warning','Error')]
        [string]$Severity = 'Information',

        [Parameter(ParameterSetName = 'Message', Position = 0)]
        [switch]$MSG
    )

    switch ($PsCmdlet.ParameterSetName) {
        "Create" {
            $created = @()

            
            $namesArray = @()
            if ($null -ne $Name) {
                if ($Name -is [System.Array]) { $namesArray = $Name }
                else { $namesArray = @($Name) }
            }

           
            $date1 = (Get-Date -Format "yyyy-MM-dd")
            $time  = (Get-Date -Format "HH-mm-ss")

            
            $folderPath = New-FolderCreation -foldername $folder

            foreach ($n in $namesArray) {
                
                $baseName = [string]$n

                
                $fileName = "${baseName}_${date1}_${time}.$Ext"

                
                $fullPath = Join-Path -Path $folderPath -ChildPath $fileName

                
                try {
                    
                    New-Item -Path $fullPath -ItemType File -Force -ErrorAction Stop | Out-Null

                    $created += $fullPath
                }
                catch {
                    Write-Warning "Failed to create file '$fullPath' - $_"
                }
            }

            return $created
        }

        "Message" {
            $parent = Split-Path -Path $path -Parent
            if ($parent -and -not (Test-Path -Path $parent)) {
                New-Item -Path $parent -ItemType Directory -Force | Out-Null
            }

            $date = Get-Date
            $concatmessage = "|$date| |$message| |$Severity|"

            switch ($Severity) {
                "Information" { Write-Host $concatmessage -ForegroundColor Green }
                "Warning"     { Write-Host $concatmessage -ForegroundColor Yellow }
                "Error"       { Write-Host $concatmessage -ForegroundColor Red }
            }
            Add-Content -Path $path -Value $concatmessage -Force

            return $path
        }

        default {
            throw "Unknown parameter set: $($PsCmdlet.ParameterSetName)"
        }
    }
}
$logPaths = Write-Log -Name "Name-Log" -folder "logs" -Ext "log" -Create
$logPaths

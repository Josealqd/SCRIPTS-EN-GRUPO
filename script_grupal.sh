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
#Parte 3: Franciso Muela
TERCER SCRIPT: INTERFAZ GRAFICA DE USUARIO [DEBE SER EJECUTADO EN UNA MÁQUINA WINDOWS, NO EN CODESPACE, PERO LOS COMENTARIOS DEL CÓDIGO EXPLICADOS DEBEN SER SUBIDOS A GITHUB]
Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing

$form = New-Object System.Windows.Forms.Form
$form.Text = "Input Form"
$form.Size = New-Object System.Drawing.Size(500,250)
$form.StartPosition = "CenterScreen"


$textLabel1 = New-Object System.Windows.Forms.Label
$textLabel1.Text = "Input 1:"
$textLabel1.Left = 20
$textLabel1.Top = 20
$textLabel1.Width = 120

$textLabel2 = New-Object System.Windows.Forms.Label
$textLabel2.Text = "Input 2:"
$textLabel2.Left = 20
$textLabel2.Top = 60
$textLabel2.Width = 120

$textLabel3 = New-Object System.Windows.Forms.Label
$textLabel3.Text = "Input 3:"
$textLabel3.Left = 20
$textLabel3.Top = 100
$textLabel3.Width = 120


$textBox1 = New-Object System.Windows.Forms.TextBox
$textBox1.Left = 150
$textBox1.Top = 20
$textBox1.Width = 200


$textBox2 = New-Object System.Windows.Forms.TextBox
$textBox2.Left = 150
$textBox2.Top = 60
$textBox2.Width = 200


$textBox3 = New-Object System.Windows.Forms.TextBox
$textBox3.Left = 150
$textBox3.Top = 100
$textBox3.Width = 200


$defaultValue = ""
$textBox1.Text = $defaultValue
$textBox2.Text = $defaultValue
$textBox3.Text = $defaultValue


$button = New-Object System.Windows.Forms.Button
$button.Left = 360
$button.Top = 140
$button.Width = 100
$button.Text = "OK"


$button.Add_Click({
    $form.Tag = @{
        Box1 = $textBox1.Text
        Box2 = $textBox2.Text
        Box3 = $textBox3.Text
    }
    $form.Close()
})


$form.Controls.Add($button)
$form.Controls.Add($textLabel1)
$form.Controls.Add($textLabel2)
$form.Controls.Add($textLabel3)
$form.Controls.Add($textBox1)
$form.Controls.Add($textBox2)
$form.Controls.Add($textBox3)


$form.ShowDialog() | Out-Null


return $form.Tag.Box1, $form.Tag.Box2, $form.Tag.Box3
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

<#
.SYNOPSIS
Quick health check for Windows computers.

.DESCRIPTION
For each computer, reports the Windows version, last restart, free space on C:,
whether Microsoft Defender real-time protection is on, how old the Defender
signatures are, and the date of the most recent installed update.
It only reads information; it does not change anything.

Checking other computers needs PowerShell remoting (WinRM) turned on for them.

.EXAMPLE
.\Get-EndpointHealth.ps1
.\Get-EndpointHealth.ps1 -ComputerName PC01, PC02 | Export-Csv .\health.csv -NoTypeInformation
#>
param(
    [string[]]$ComputerName = $env:COMPUTERNAME
)

$check = {
    $os = Get-CimInstance Win32_OperatingSystem
    $disk = Get-CimInstance Win32_LogicalDisk -Filter "DeviceID='C:'"
    $defender = Get-MpComputerStatus
    $lastUpdate = Get-HotFix | Sort-Object InstalledOn -Descending | Select-Object -First 1

    [pscustomobject]@{
        Computer         = $env:COMPUTERNAME
        OS               = $os.Caption
        LastRestart      = $os.LastBootUpTime
        FreeDiskGB       = [math]::Round($disk.FreeSpace / 1GB, 1)
        DefenderOn       = $defender.RealTimeProtectionEnabled
        SignatureAgeDays = $defender.AntivirusSignatureAge
        LastUpdate       = $lastUpdate.InstalledOn
    }
}

foreach ($computer in $ComputerName) {
    try {
        if ($computer -eq $env:COMPUTERNAME) {
            & $check
        }
        else {
            Invoke-Command -ComputerName $computer -ScriptBlock $check -ErrorAction Stop
        }
    }
    catch {
        Write-Warning "${computer}: $($_.Exception.Message)"
    }
}

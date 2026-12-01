<#
.SYNOPSIS
Finds enabled Active Directory accounts that haven't signed in recently.

.DESCRIPTION
Lists every enabled user whose last sign-in is older than -Days (90 by default)
or who has never signed in, and saves the list to a CSV for review. It only
reads from AD; it does not change any accounts.

Note: LastLogonDate is replicated between domain controllers only every 9 to 14
days, so treat the dates as approximate.

.EXAMPLE
.\Get-StaleAccounts.ps1 -Days 60 -ExportPath .\stale.csv
#>
param(
    [int]$Days = 90,
    [string]$ExportPath = ".\stale-accounts.csv"
)

Import-Module ActiveDirectory

$cutoff = (Get-Date).AddDays(-$Days)

$stale = Get-ADUser -Filter "Enabled -eq 'True'" -Properties LastLogonDate, Department |
    Where-Object { -not $_.LastLogonDate -or $_.LastLogonDate -lt $cutoff } |
    Select-Object SamAccountName, Name, Department, LastLogonDate |
    Sort-Object LastLogonDate

$stale | Export-Csv -Path $ExportPath -NoTypeInformation

Write-Output "$(@($stale).Count) stale account(s) found. Report saved to $ExportPath"

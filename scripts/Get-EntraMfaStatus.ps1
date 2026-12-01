<#
.SYNOPSIS
Reports which Microsoft Entra ID users have MFA methods registered.

.DESCRIPTION
Connects to Microsoft Graph, looks up each user's registered sign-in methods,
and marks whether they have anything besides a password (authenticator app,
phone, FIDO2 key such as a YubiKey, and so on). Saves the result to a CSV.
It only reads data; it does not change any users.

Needs the Microsoft.Graph PowerShell module:
    Install-Module Microsoft.Graph -Scope CurrentUser
A free Entra ID tenant (for example, from the Microsoft 365 Developer Program)
works for testing.

.EXAMPLE
.\Get-EntraMfaStatus.ps1 -ExportPath .\mfa-status.csv
#>
param(
    [string]$ExportPath = ".\mfa-status.csv"
)

Connect-MgGraph -Scopes "User.Read.All", "UserAuthenticationMethod.Read.All" -NoWelcome

$users = Get-MgUser -All -Property Id, UserPrincipalName, AccountEnabled

$report = foreach ($u in $users) {
    $methods = Get-MgUserAuthenticationMethod -UserId $u.Id
    $types = $methods | ForEach-Object {
        $_.AdditionalProperties['@odata.type'] -replace '#microsoft.graph.', ''
    }
    $mfaMethods = $types | Where-Object { $_ -ne 'passwordAuthenticationMethod' }

    [pscustomobject]@{
        UserPrincipalName = $u.UserPrincipalName
        Enabled           = $u.AccountEnabled
        MfaRegistered     = [bool]$mfaMethods
        Methods           = ($types -join ', ')
    }
}

$report | Export-Csv -Path $ExportPath -NoTypeInformation
$missing = @($report | Where-Object { -not $_.MfaRegistered }).Count
Write-Output "$missing user(s) without MFA. Report saved to $ExportPath"

Disconnect-MgGraph | Out-Null

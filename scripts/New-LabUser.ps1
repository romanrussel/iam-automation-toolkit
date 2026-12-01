<#
.SYNOPSIS
Onboarding: creates Active Directory users from a CSV file.

.DESCRIPTION
Reads a CSV with the columns FirstName, LastName, Department, Title and Groups
(group names separated by semicolons). For each row it builds a username in the
form first.last, skips anyone who already exists, creates the account in the OU
you choose, makes the user change the password at first sign-in, and adds the
account to its groups.

Run it with -WhatIf first to see what it would do without changing anything.

.EXAMPLE
.\New-LabUser.ps1 -CsvPath ..\sample\new-users.csv -OU "OU=Staff,DC=lab,DC=local" -WhatIf
#>
[CmdletBinding(SupportsShouldProcess)]
param(
    [Parameter(Mandatory)]
    [string]$CsvPath,

    [Parameter(Mandatory)]
    [string]$OU,

    [string]$UpnSuffix = "lab.local"
)

Import-Module ActiveDirectory

$users = Import-Csv -Path $CsvPath

foreach ($u in $users) {
    $sam = ("{0}.{1}" -f $u.FirstName, $u.LastName).ToLower()

    if (Get-ADUser -Filter "SamAccountName -eq '$sam'") {
        Write-Warning "$sam already exists, skipping."
        continue
    }

    if (-not $PSCmdlet.ShouldProcess($sam, "Create AD user")) {
        continue
    }

    $password = Read-Host -AsSecureString "Temporary password for $sam"

    $params = @{
        Name                  = "$($u.FirstName) $($u.LastName)"
        GivenName             = $u.FirstName
        Surname               = $u.LastName
        SamAccountName        = $sam
        UserPrincipalName     = "$sam@$UpnSuffix"
        Department            = $u.Department
        Title                 = $u.Title
        Path                  = $OU
        AccountPassword       = $password
        ChangePasswordAtLogon = $true
        Enabled               = $true
    }
    New-ADUser @params

    if ($u.Groups) {
        foreach ($group in ($u.Groups -split ';')) {
            Add-ADGroupMember -Identity $group.Trim() -Members $sam
        }
    }

    Write-Output "Created $sam"
}

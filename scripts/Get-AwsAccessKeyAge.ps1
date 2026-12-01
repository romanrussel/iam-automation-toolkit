<#
.SYNOPSIS
Audits AWS IAM access keys: how old they are and when they were last used.

.DESCRIPTION
Lists every IAM user's access keys with their age, status and last-used date,
and flags keys older than -MaxAgeDays (90 by default) for rotation. It only
reads from AWS; it does not change any keys.

Needs the AWS Tools for PowerShell IAM module and a saved credential profile
with read access to IAM:
    Install-Module AWS.Tools.IdentityManagement -Scope CurrentUser
    Set-AWSCredential -AccessKey <key> -SecretKey <secret> -StoreAs lab-audit
Use a free-tier lab account, never a production account.

.EXAMPLE
.\Get-AwsAccessKeyAge.ps1 -ProfileName lab-audit | Format-Table
#>
param(
    [int]$MaxAgeDays = 90,
    [string]$ProfileName = "default"
)

Import-Module AWS.Tools.IdentityManagement
Set-AWSCredential -ProfileName $ProfileName

foreach ($user in Get-IAMUserList) {
    foreach ($key in Get-IAMAccessKey -UserName $user.UserName) {
        $lastUsed = (Get-IAMAccessKeyLastUsed -AccessKeyId $key.AccessKeyId).AccessKeyLastUsed.LastUsedDate
        $ageDays = ((Get-Date) - $key.CreateDate).Days

        [pscustomobject]@{
            UserName      = $user.UserName
            AccessKeyId   = $key.AccessKeyId
            Status        = $key.Status
            AgeDays       = $ageDays
            LastUsed      = $lastUsed
            NeedsRotation = $ageDays -gt $MaxAgeDays
        }
    }
}

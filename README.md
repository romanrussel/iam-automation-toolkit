# IAM Automation Toolkit

PowerShell scripts for common identity and access tasks: onboarding and offboarding users in Active Directory, finding stale accounts, checking MFA registration in Microsoft Entra ID, checking endpoint health, and auditing AWS IAM access keys.

**Status: lab project in progress.** I'm testing each script in my home lab and will update the table below as I go. Don't run these against a production environment.

| Script | What it does | Changes anything? | Tested in lab |
| --- | --- | --- | --- |
| `scripts/New-LabUser.ps1` | Creates AD users from a CSV and adds them to groups | Yes (supports `-WhatIf`) | Not yet |
| `scripts/Disable-LabUser.ps1` | Offboards a user: saves and removes groups, disables, moves to Disabled OU | Yes (supports `-WhatIf`) | Not yet |
| `scripts/Get-StaleAccounts.ps1` | Lists enabled AD accounts with no recent sign-in | No | Not yet |
| `scripts/Get-EntraMfaStatus.ps1` | Reports which Entra ID users have MFA methods registered | No | Not yet |
| `scripts/Get-EndpointHealth.ps1` | Checks OS, last restart, disk space, Defender and last update | No | Not yet |
| `scripts/Get-AwsAccessKeyAge.ps1` | Flags AWS IAM access keys older than 90 days | No | Not yet |

Also included:

- `docs/joiner-mover-leaver-checklist.md`: the access steps for new hires, role changes and departures
- `sample/new-users.csv`: example input for the onboarding script

## Lab setup

- Windows Server (evaluation) in Hyper-V, promoted to a domain controller for `lab.local`
- A Windows client joined to the domain
- A free Microsoft Entra ID tenant for the MFA report
- A free-tier AWS account for the access key audit

## Running the scripts

Run PowerShell as an administrator on the domain controller or a machine with RSAT installed. Try the scripts that change things with `-WhatIf` first:

```powershell
.\scripts\New-LabUser.ps1 -CsvPath .\sample\new-users.csv -OU "OU=Staff,DC=lab,DC=local" -WhatIf
```

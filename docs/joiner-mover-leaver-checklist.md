# Joiner, mover, leaver checklist

A simple checklist for handling access when people start, change roles, or leave.

## Joiner (new hire)

- [ ] HR request received with name, start date, department, title and manager
- [ ] Account created in Active Directory (`scripts/New-LabUser.ps1`)
- [ ] Added only to the groups the role needs
- [ ] Temporary password set, change required at first sign-in
- [ ] MFA enrolled (YubiKey issued or authenticator app set up)
- [ ] VPN or remote access granted only if the role needs it
- [ ] Device assigned and enrolled in Intune
- [ ] Manager confirms access works on day one

## Mover (role or department change)

- [ ] Change request received from HR or the manager
- [ ] Current group memberships saved before any change
- [ ] Groups for the old role removed
- [ ] Groups for the new role added
- [ ] Department, title and manager updated in AD
- [ ] New manager confirms the access is right

## Leaver (departure)

- [ ] HR notice received with last day
- [ ] Account disabled at end of last day (`scripts/Disable-LabUser.ps1`)
- [ ] Group memberships saved, then removed
- [ ] MFA tokens collected and revoked
- [ ] VPN and remote access removed
- [ ] Device collected and wiped
- [ ] Account moved to the Disabled OU and kept for the retention period before deletion

## Regular review

- [ ] Monthly: run `scripts/Get-StaleAccounts.ps1` and follow up on accounts with no recent sign-in
- [ ] Monthly: run `scripts/Get-EntraMfaStatus.ps1` and follow up on users without MFA
- [ ] Quarterly: run `scripts/Get-AwsAccessKeyAge.ps1` and rotate keys older than 90 days

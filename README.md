# Enterprise Active Directory Security Lab

A small Active Directory lab I built in VirtualBox to practice identity management and basic security monitoring from a blue team angle. I set up a domain, organized users and groups, automated user creation with PowerShell, applied some Group Policy, and then looked at what those actions look like in the Windows Security log.

All names, accounts and data in this repo are test data from an isolated lab.

## Environment

| Component | Details |
|-----------|---------|
| Hypervisor | VirtualBox |
| Domain Controller | Windows Server 2022 Standard (Evaluation), 2 GB RAM, `192.168.50.1` |
| Client | Windows client joined to the domain, `192.168.50.10` |
| Domain | `Test.Lab` |
| Network | VirtualBox Internal Network (`CompanyLab`), isolated from my home network |

## What I did

**Domain structure.** The domain has a `Company` OU with three child OUs: `HR`, `IT` and `Finance`. Each department has a global security group (`GG-HR`, `GG-IT`, `GG-Finance`) and users are placed in their department group. I used groups instead of per-user permissions so access can be managed by department.

**User creation script.** `PowerShell/Create-Users.ps1` reads `NewUsers.csv`, creates each user in the right OU with `New-ADUser`, and adds them to the matching group. The password is asked at runtime and is not stored in the script. Users must change it at first logon. The script is kept separate from the data, so adding an employee means adding a row to the CSV.

**Group Policy.** The lab already had a GPO called `Finance GP Policy` linked to the Finance OU from an earlier test. I reviewed it with `Get-GPRegistryValue`: it sets `NoDesktop` and `ForceStartMenuLogOff` for users. I also changed the domain password policy to a minimum length of 10 with complexity enabled, and an account lockout after 5 failed attempts for 15 minutes.

**Auditing.** I enabled auditing for User Account Management, Logon and Security Group Management with `auditpol`, so account events are written to the Security log.

## Security monitoring

### Event 4720: user account created

After running the script, the log showed 4720 events. In the one for `Layla.Nasser`, the Subject is `TEST\Administrator` and the target account is `Layla.Nasser`. In a real environment, an account being created by an unexpected user or at an odd time is worth investigating.

- `Screenshots/16-Event-4720-General.PNG`
- `Screenshots/17-Event-4720-Details-Friendly.PNG`
- `Screenshots/18-Event-4720-Details-Target.PNG`

### Event 4740: account locked out

I entered a wrong password repeatedly for `Bob.Musa` from the client until the lockout policy triggered. Event 4740 records the locked account and the `Caller Computer Name` (the machine the attempts came from). The Subject is the domain controller itself, since it enforces the lockout. Details and analysis: [Event-ID-4740.md](Security-Monitoring/Event-ID-4740.md).

![Account locked out](Screenshots/20-Account-Locked.PNG)

## Repo layout

```
PowerShell/            Create-Users.ps1, NewUsers.csv
Security-Monitoring/   Event-ID-4740.md
Screenshots/           numbered screenshots of each step
```

## Limitations and notes

- The DC kept its auto-generated hostname (`WIN-OJDDORKG395`). I tried renaming it earlier but it was not applied, and I left it since renaming a DC after promotion is more work.
- Parts of the lab (the domain name, some OUs, the Finance GPO) came from an earlier practice setup, so I reviewed them before building on top.
- The 4625 (failed logon) event in `19-Failed-Logon-Events.PNG` is from an older test, not from the Bob.Musa lockout.
- Single DC, no redundancy, no SIEM. Logs were read locally with Event Viewer and `Get-WinEvent`.

## Next steps

- Document Event 4625 and 4732 (group membership changes) the same way as 4740.
- Add a File Server with NTFS permissions based on the department groups.
- Write a small Python script to parse exported events and flag repeated failed logons.
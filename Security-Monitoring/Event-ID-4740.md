# Event ID 4740: User Account Locked Out

## Scenario
The account lockout policy (5 failed attempts, 15-minute lockout) was tested by entering a wrong password repeatedly for `Bob.Musa` (IT) from a domain-joined client.

## Key Fields
| Field | Value | Meaning |
|-------|-------|---------|
| Subject → Account Name | DC machine account | The DC that enforced the lockout (expected) |
| Account That Was Locked Out | Bob.Musa | The targeted account |
| Caller Computer Name | PC | The machine the failed attempts came from |

## What a SOC Analyst Checks
1. Is the locked-out account privileged or a service account?
2. Is the Caller Computer expected for this user?
3. Is the same source locking multiple accounts (password spraying)?
4. Related events: 4625 (failed logon on the client), 4771/4776 (failed authentication on the DC), 4767 (account unlocked).

## Evidence
- `Screenshots/19-Failed-Logon-Events.PNG`: Event 4740 for Bob.Musa (Caller Computer: PC).
- `Screenshots/20-Account-Locked.PNG`: Lockout message on the client logon screen.
- `Screenshots/13-Password-Policy-After.PNG`: Lockout policy (threshold 5, duration 15 min).
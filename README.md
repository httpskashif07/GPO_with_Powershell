# GPO with PowerShell

PowerShell script that creates and manages a Group Policy Object (GPO) on Windows Server. Lab 10 for SYST16023 MS PowerShell Scripting at Sheridan College.

## What the script does

- Shows the registry drives with `Get-PSDrive` (PowerShell treats the registry like a filesystem)
- Creates a GPO named **NoCMDAccess** with `New-GPO`
- Links it to the **Department-HR** OU with `New-GPLink` (creates the OU if it does not exist)
- Disables Command Prompt with `Set-GPRegistryValue` (`DisableCMD = 1` under `HKCU\Software\Policies\Microsoft\Windows\System`)
- Security filtering with `Set-GPPermission`: removes Apply from **Authenticated Users** (keeps Read) and gives Apply to the **CustSrv** group
- Verifies the permissions with `Get-GPPermission`

## Files

| File | Description |
|---|---|
| `Manage-GPO.ps1` | The script |
| `KashifSharma_GPO_Lab-10.docx` | Lab report |
| `Screenshots/` | Screenshots of the script running on the server |

## How to run

Run on a domain controller (or a server with the GroupPolicy and ActiveDirectory modules) in an elevated PowerShell session. Change `$oupath` and the domain parts (`DC=...`) to match your domain first.

```powershell
Unblock-File -Path .\Manage-GPO.ps1
.\Manage-GPO.ps1
```

## Result

| Trustee | Permission |
|---|---|
| CustSrv | GpoApply |
| Authenticated Users | GpoRead |
| Domain Admins / Enterprise Admins / SYSTEM | GpoEditDeleteModifySecurity |

## Screenshots

![Connect to server](Screenshots/1%20Connect%20to%20Server.png)
![Run script](Screenshots/2%20Run%20Script.png)
![GPO link and DisableCMD](Screenshots/3%20GPO%20Link%20and%20DisableCMD.png)
![GPO permissions](Screenshots/4%20GPO%20Permissions.png)
![Get-GPO and link](Screenshots/5%20Get-GPO%20and%20Link.png)
![CustSrv group](Screenshots/6%20CustSrv%20Group.png)

## Author

Kashif Sharma

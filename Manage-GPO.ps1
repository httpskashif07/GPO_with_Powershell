<#
.SYNOPSIS
    Lab 10 - Managing GPOs using PowerShell.
.DESCRIPTION
    This script creates a GPO named NoCMDAccess, links it to the Department-HR OU and disables Command Prompt.
    It removes Apply permission from Authenticated Users so the policy only applies to the CustSrv group.
.NOTES
    Author: Kashif Sharma
    Course: SYST16023 MS Powershell scripting
    Created: 2026-11-29
    Version: 1.0
#>

#Parameters
$gpoName = "NoCMDAccess"
$oupath  = "OU=Department-HR,DC=Kashif,DC=powershell,DC=com"

#Execution Code

# PowerShell treats the registry like a filesystem
Get-PSDrive

# Create the Department-HR OU if it does not exist
if (-not (Get-ADOrganizationalUnit -Filter "Name -eq 'Department-HR'")) {
    New-ADOrganizationalUnit -Name "Department-HR" -Path "DC=Kashif,DC=powershell,DC=com"
}

# Create a new GPO
New-GPO -Name $gpoName -Comment "Security Settings for Computers"

# Link the GPO to the HR OU
New-GPLink -Name $gpoName -Target $oupath -LinkEnabled Yes -Enforced No

# Disable Command Prompt
Set-GPRegistryValue `
    -Name $gpoName `
    -Key "HKCU\Software\Policies\Microsoft\Windows\System" `
    -ValueName "DisableCMD" `
    -Type DWord `
    -Value 1

# Verify the registry setting
Get-GPRegistryValue -Name $gpoName -Key "HKCU\Software\Policies\Microsoft\Windows\System" -ValueName "DisableCMD"

# Remove Apply GPO from Authenticated Users (keep Read so the GPO can still be processed)
Set-GPPermission `
    -Name $gpoName `
    -TargetName "Authenticated Users" `
    -TargetType Group `
    -PermissionLevel GpoRead `
    -Replace

# Create the CustSrv group if it does not exist
if (-not (Get-ADGroup -Filter "Name -eq 'CustSrv'")) {
    New-ADGroup `
        -Name "CustSrv" `
        -SamAccountName "CustSrv" `
        -GroupScope Global `
        -GroupCategory Security `
        -Path "CN=Users,DC=Kashif,DC=powershell,DC=com"
}

# Allow CustSrv group to apply the policy
Set-GPPermission `
    -Name $gpoName `
    -TargetName "CustSrv" `
    -TargetType Group `
    -PermissionLevel GpoApply

# Verify permissions
Get-GPPermission -Name $gpoName -All |
Select-Object @{
    Name='Trustee';Expression={$_.Trustee.Name}
}, Permission

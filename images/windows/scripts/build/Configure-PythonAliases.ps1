################################################################################
##  File:  Configure-PythonAliases.ps1
##  Desc:  Delete the Microsoft Store aliases for Python when a user signs in
################################################################################

# Windows can hang when several processes start these aliases at once (actions/runner-images#15598).
# It creates them at the first sign-in on each machine, so a task has to delete them after that.
$aliases = @(
    "C:\Users\*\AppData\Local\Microsoft\WindowsApps\python.exe"
    "C:\Users\*\AppData\Local\Microsoft\WindowsApps\python3.exe"
)
$deleteCommand = "Remove-Item -Path '$($aliases -join "', '")' -Force -ErrorAction SilentlyContinue"

# Windows logs this event when it has added an app for a new user
$appAddedEventId = 821
# App Installer creates the aliases. Its name contains the version, so run this script after the Windows updates
$appInstaller = (Get-AppxProvisionedPackage -Online | Where-Object DisplayName -eq "Microsoft.DesktopAppInstaller").PackageName
$eventQuery = @"
<QueryList>
  <Query>
    <Select Path="Microsoft-Windows-AppXDeploymentServer/Operational">
      *[System[EventID=$appAddedEventId] and EventData[Data[@Name="MainPackageFullName"]="$appInstaller"]]
    </Select>
  </Query>
</QueryList>
"@

# New-ScheduledTaskTrigger doesn't support event triggers
$triggerClass = Get-CimClass -Namespace "root/Microsoft/Windows/TaskScheduler" -ClassName "MSFT_TaskEventTrigger"
$trigger = New-CimInstance -CimClass $triggerClass -ClientOnly -Property @{ Enabled = $true; Subscription = $eventQuery }
$action = New-ScheduledTaskAction -Execute "powershell.exe" -Argument "-NoProfile -Command `"$deleteCommand`""
$principal = New-ScheduledTaskPrincipal -UserId "SYSTEM"

Write-Host "Add a task that deletes the Python aliases"
Register-ScheduledTask -TaskPath "\RunnerImages\" -TaskName "Delete Python aliases" -Trigger $trigger -Action $action -Principal $principal | Out-Null

Invoke-PesterTests -TestFile "WindowsFeatures" -TestName "PythonAliases"

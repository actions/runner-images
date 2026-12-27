################################################################################
##  File:  Configure-AppExecutionAliases.ps1
##  Desc:  Remove the Microsoft Store aliases for Python when a user signs in
################################################################################

# App Installer adds python.exe and python3.exe to %LOCALAPPDATA%\Microsoft\WindowsApps.
# They only open the Microsoft Store, and Windows can hang when several processes start
# them at the same time: https://github.com/actions/runner-images/issues/15598
#
# The files are created when Windows registers App Installer at the first logon of a user,
# so they don't exist yet while the image is generated. This task removes them right after
# the registration.

# The name contains the version, so this script has to run after the Windows updates
$packageName = (Get-AppxProvisionedPackage -Online | Where-Object DisplayName -eq "Microsoft.DesktopAppInstaller").PackageName
$query = @"
<QueryList>
  <Query>
    <Select Path="Microsoft-Windows-AppXDeploymentServer/Operational">
      *[System[EventID=821] and EventData[Data[@Name="MainPackageFullName"]="$packageName"]]
    </Select>
  </Query>
</QueryList>
"@
$triggerClass = Get-CimClass -Namespace "root/Microsoft/Windows/TaskScheduler" -ClassName "MSFT_TaskEventTrigger"
$aliases = '"%u\AppData\Local\Microsoft\WindowsApps\python.exe" "%u\AppData\Local\Microsoft\WindowsApps\python3.exe"'

$task = @{
    TaskPath  = "\RunnerImages\"
    TaskName  = "Remove Python aliases"
    Trigger   = New-CimInstance -CimClass $triggerClass -ClientOnly -Property @{ Enabled = $true; Subscription = $query }
    Action    = New-ScheduledTaskAction -Execute "cmd.exe" -Argument "/c for /d %u in (C:\Users\*) do del $aliases"
    Principal = New-ScheduledTaskPrincipal -UserId "SYSTEM"
}
Write-Host "Add a task that removes the Python aliases when a user signs in"
Register-ScheduledTask @task | Out-Null

Invoke-PesterTests -TestFile "WindowsFeatures" -TestName "AppExecutionAliases"

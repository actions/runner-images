$browsers = @{
    chrome = @{
        Name="Google Chrome";
        File="chrome.exe"
    };
    edge = @{
        Name="Microsoft Edge";
        File="msedge.exe"
    };
    firefox = @{
        Name="Mozilla Firefox";
        File="firefox.exe"
    }
}

$webDrivers = @{
    chrome = @{
        Name="Chrome Driver";
        Path="C:\SeleniumWebDrivers\ChromeDriver"
    };
    edge = @{
        Name="Microsoft Edge Driver";
        Path="C:\SeleniumWebDrivers\EdgeDriver"
    };
    firefox = @{
        Name="Gecko Driver";
        Path="C:\SeleniumWebDrivers\GeckoDriver"
    };
    iexplorer = @{
        Name="IE Driver";
        Path="C:\SeleniumWebDrivers\IEDriver"
    }
}

function Build-BrowserSection {
    param(
        [scriptblock] $IsEnabled
    )
    $nodes = @()
    if (& $IsEnabled "chrome") {
        $nodes += Get-BrowserVersion -Browser "chrome"
        $nodes += Get-SeleniumWebDriverVersion -Driver "chrome"
    }
    if (& $IsEnabled "edgeDriver") {
        $nodes += Get-BrowserVersion -Browser "edge"
        $nodes += Get-SeleniumWebDriverVersion -Driver "edge"
    }
    if (& $IsEnabled "firefox") {
        $nodes += Get-BrowserVersion -Browser "firefox"
        $nodes += Get-SeleniumWebDriverVersion -Driver "firefox"
    }
    if (& $IsEnabled "ieWebDriver") {
        $nodes += Get-SeleniumWebDriverVersion -Driver "iexplorer"
    }
    if (& $IsEnabled "selenium") {
        $nodes += Get-SeleniumVersion
    }
    return $nodes
}

function Get-BrowserVersion {
    param(
        [string] $Browser
    )
    $browserName = $browsers.$Browser.Name
    $browserFile = $browsers.$Browser.File
    $registryKey = "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\App Paths\$browserFile"
    $browserVersion = (Get-Item (Get-ItemProperty $registryKey)."(Default)").VersionInfo.FileVersion
    return [ToolVersionNode]::new($browserName, $browserVersion)
}

function Get-SeleniumWebDriverVersion {
    param(
        [string] $Driver
    )
    $driverName = $webDrivers.$Driver.Name
    $driverPath = $webDrivers.$Driver.Path
    $versionFileName = "versioninfo.txt";
    $webDriverVersion = Get-Content -Path "$driverPath\$versionFileName"
    return [ToolVersionNode]::new($driverName, $webDriverVersion)
}

function Get-SeleniumVersion {
    $seleniumBinaryName = "selenium-server"
    $fullSeleniumVersion = (Get-ChildItem "C:\selenium\${seleniumBinaryName}-*").Name -replace "${seleniumBinaryName}-"
    return [ToolVersionNode]::new("Selenium server", $fullSeleniumVersion)
}

function Build-BrowserWebdriversEnvironmentTable {
    return @(
        @{
            "Name" = "CHROMEWEBDRIVER"
            "Value" = $env:CHROMEWEBDRIVER
        },
        @{
            "Name" = "EDGEWEBDRIVER"
            "Value" = $env:EDGEWEBDRIVER
        },
        @{
            "Name" = "GECKOWEBDRIVER"
            "Value" = $env:GECKOWEBDRIVER
        },
        @{
            "Name" = "SELENIUM_JAR_PATH"
            "Value" = $env:SELENIUM_JAR_PATH
        }
    ) | ForEach-Object {
        [PSCustomObject] @{
            "Name" = $_.Name
            "Value" = $_.Value
        }
    }
}

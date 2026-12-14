$ErrorActionPreference = 'Stop'

# Azure user data is base64 encoded. Fetch it from IMDS, decode it, save it locally and run it.
$uri = 'http://169.254.169.254/metadata/instance/compute/userData?api-version=2021-01-01&format=text'
$encoded = Invoke-RestMethod -Headers @{ Metadata = 'True' } -Method GET -Uri $uri
$contents = [System.Text.Encoding]::UTF8.GetString([Convert]::FromBase64String($encoded))

$path = 'C:\Windows\Temp\userdata.ps1'
Set-Content -Path $path -Value $contents
. $path

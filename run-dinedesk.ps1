$ErrorActionPreference = 'Stop'

try {
    Start-Service -Name 'MySQL80'
} catch {
    $service = Get-Service -Name 'MySQL80' -ErrorAction SilentlyContinue
    if ($null -eq $service -or $service.Status -ne 'Running') {
        throw 'Could not start MySQL80. Open PowerShell as Administrator and run this script again.'
    }
}

$securePassword = Read-Host 'Enter the MySQL root password' -AsSecureString
$passwordPointer = [Runtime.InteropServices.Marshal]::SecureStringToBSTR($securePassword)

try {
    $env:DB_PASSWORD = [Runtime.InteropServices.Marshal]::PtrToStringBSTR($passwordPointer)
    Set-Location $PSScriptRoot
    mvn spring-boot:run
} finally {
    Remove-Item Env:DB_PASSWORD -ErrorAction SilentlyContinue
    [Runtime.InteropServices.Marshal]::ZeroFreeBSTR($passwordPointer)
    $securePassword.Dispose()
}

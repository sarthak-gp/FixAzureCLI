# 1. Define the new permanent path
$NewExtensionPath = "C:\AzureCLI\extensions"
$OldExtensionPath = "$env:USERPROFILE\.azure\cliextensions"

Write-Host "--- Starting Azure CLI Path Optimization ---" -ForegroundColor Cyan

# 2. Force close any lingering Python/Azure processes to release file locks
Write-Host "Stopping any active Azure CLI processes..."
Get-Process python, az -ErrorAction SilentlyContinue | Stop-Process -Force

# 3. Cleanup: Delete existing extensions at the default system path
if (Test-Path $OldExtensionPath) {
    Write-Host "Cleaning up old extension path: $OldExtensionPath" -ForegroundColor Yellow
    Remove-Item -Path $OldExtensionPath -Recurse -Force -ErrorAction SilentlyContinue
}

# 4. Create the new permanent directory
if (!(Test-Path $NewExtensionPath)) {
    Write-Host "Creating new extension directory at $NewExtensionPath"
    New-Item -ItemType Directory -Force -Path $NewExtensionPath
}

# 5. Set the Environment Variable at the User level (Persistent)
Write-Host "Setting AZURE_EXTENSION_DIR environment variable..." -ForegroundColor Green
[Environment]::SetEnvironmentVariable("AZURE_EXTENSION_DIR", $NewExtensionPath, "User")

# 6. Update the current session so we don't have to restart the terminal
$env:AZURE_EXTENSION_DIR = $NewExtensionPath

# 7. Reinstall the DevOps extension to the new path
Write-Host "Installing Azure DevOps extension to the new location..."
az extension add --name azure-devops

# 8. Disable Dynamic Install to prevent future background locking issues
Write-Host "Disabling dynamic installation for stability..."
az config set extension.use_dynamic_install=no
az config set auto-upgrade.enable=no

Write-Host "--- Setup Complete! Please restart your IDE/Terminal ---" -ForegroundColor Cyan
param([string]$Distro = 'Ubuntu', [switch]$Launch, [int]$Port = 8890)
$ErrorActionPreference = 'Stop'
$raw = (& wsl.exe --list --verbose | Out-String) -replace '\x00', ''
if ($LASTEXITCODE -ne 0) {
    throw 'WSL is not ready. See the WSL installation steps in README.md.'
}
$raw.Trim() | Write-Host
$escaped = [regex]::Escape($Distro)
if ($raw -notmatch "(?m)^\s*\*?\s*$escaped\s+\S+\s+2\s*$") {
    throw "Select an installed WSL2 Ubuntu distribution via -Distro, or follow README.md to install or convert Ubuntu."
}
$linuxPath = ((& wsl.exe -d $Distro --exec wslpath -u "$PSScriptRoot" | Out-String) -replace '\x00', '').Trim()
if ($LASTEXITCODE -ne 0 -or !$linuxPath.StartsWith('/')) {
    throw 'Could not map the project folder into Ubuntu. Complete Ubuntu first launch and retry.'
}
if ($Launch) {
    & wsl.exe -d $Distro --exec bash "$linuxPath/Start-Jupyter.sh" "$Port"
    if ($LASTEXITCODE -ne 0) { throw 'SageMath Jupyter could not start.' }
    return
}
& wsl.exe -d $Distro --exec bash "$linuxPath/Setup-Ubuntu.sh"
if ($LASTEXITCODE -ne 0) { throw 'Ubuntu setup failed. See terminal output.' }
& wsl.exe -d $Distro --exec bash "$linuxPath/Verify-Notebooks.sh"
if ($LASTEXITCODE -ne 0) { throw 'Notebook verification failed. Check the latest results folder.' }
Write-Host 'Launch Jupyter by running this script again with -Launch.'

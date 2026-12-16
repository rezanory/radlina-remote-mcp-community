[CmdletBinding()]
param(
    [string]$InstallRoot = (Join-Path $env:USERPROFILE 'radlina-remote-mcp-community'),
    [switch]$SkipTailscale
)

$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
$RepoUrl = 'https://github.com/rezanory/radlina-remote-mcp-community.git'
$NodeVersion = '24.20.0'
$WorkDir = Join-Path $env:TEMP ('radlina-community-install-' + [guid]::NewGuid().ToString('N'))
$LogPath = Join-Path $env:USERPROFILE 'radlina-community-install.log'
$script:Results = [System.Collections.Generic.List[object]]::new()

function Add-Result([string]$Name, [string]$Status, [string]$Detail) {
    $script:Results.Add([pscustomobject]@{ Stage = $Name; Status = $Status; Detail = $Detail })
    Write-Host ("[{0}] {1}: {2}" -f $Status, $Name, $Detail)
}

function Refresh-Path {
    $machine = [Environment]::GetEnvironmentVariable('Path', 'Machine')
    $user = [Environment]::GetEnvironmentVariable('Path', 'User')
    $env:Path = "$machine;$user"
}

function Invoke-WingetInstall([string]$PackageId) {
    $winget = Get-Command winget.exe -ErrorAction SilentlyContinue
    if (-not $winget) { throw 'winget is not available. Install/update Microsoft App Installer, then rerun this script.' }
    & $winget.Source install --id $PackageId --exact --silent --accept-package-agreements --accept-source-agreements
    if ($LASTEXITCODE -ne 0) { throw "winget failed for $PackageId (exit $LASTEXITCODE)." }
    Refresh-Path
}

function Get-NodePortable {
    $arch = if ($env:PROCESSOR_ARCHITECTURE -eq 'ARM64') { 'arm64' } else { 'x64' }
    $archiveName = "node-v$NodeVersion-win-$arch.zip"
    $base = "https://nodejs.org/dist/v$NodeVersion"
    New-Item -ItemType Directory -Force -Path $WorkDir | Out-Null
    Invoke-WebRequest -Uri "$base/SHASUMS256.txt" -OutFile (Join-Path $WorkDir 'SHASUMS256.txt')
    Invoke-WebRequest -Uri "$base/$archiveName" -OutFile (Join-Path $WorkDir $archiveName)
    $line = Get-Content (Join-Path $WorkDir 'SHASUMS256.txt') | Where-Object { $_ -match "\s+$([regex]::Escape($archiveName))$" } | Select-Object -First 1
    if (-not $line) { throw "Official checksum entry not found for $archiveName." }
    $expected = ($line -split '\s+')[0].ToLowerInvariant()
    $actual = (Get-FileHash (Join-Path $WorkDir $archiveName) -Algorithm SHA256).Hash.ToLowerInvariant()
    if ($actual -ne $expected) { throw 'Node.js archive SHA-256 verification failed.' }

    $toolsDir = Join-Path $env:LOCALAPPDATA 'RadlinaCommunity\tools'
    $nodeDir = Join-Path $toolsDir "node-v$NodeVersion-win-$arch"
    if (-not (Test-Path (Join-Path $nodeDir 'node.exe'))) {
        New-Item -ItemType Directory -Force -Path $toolsDir | Out-Null
        Expand-Archive -Path (Join-Path $WorkDir $archiveName) -DestinationPath $toolsDir -Force
    }
    $env:Path = "$nodeDir;$env:Path"
    $npm = Join-Path $nodeDir 'npm.cmd'
    if (-not (Test-Path $npm)) { throw "npm.cmd was not found in verified Node.js archive: $nodeDir" }
    $nodeOutput = & (Join-Path $nodeDir 'node.exe') --version
    if ($LASTEXITCODE -ne 0 -or $nodeOutput -notmatch '^v24\.') { throw "Unexpected Node.js version: $nodeOutput" }
    return @{ NodeDir = $nodeDir; Npm = $npm; Node = (Join-Path $nodeDir 'node.exe') }
}

function Ensure-Repository {
    if (Test-Path $InstallRoot) {
        if (-not (Test-Path (Join-Path $InstallRoot '.git'))) {
            throw "Install folder already exists and is not this Git repository. Nothing was overwritten: $InstallRoot"
        }
        $remote = (& git -C $InstallRoot remote get-url origin 2>$null)
        if ($remote -ne $RepoUrl) { throw "Existing folder has a different origin ($remote). Nothing was changed." }
        $dirty = (& git -C $InstallRoot status --porcelain)
        if ($dirty) { throw 'Existing Community checkout has local changes. Commit or back it up before updating; installer stopped.' }
        & git -C $InstallRoot pull --ff-only
        if ($LASTEXITCODE -ne 0) { throw 'Could not fast-forward the existing Community checkout.' }
        return 'Reused clean Community checkout and fast-forwarded it.'
    }
    New-Item -ItemType Directory -Force -Path (Split-Path -Parent $InstallRoot) | Out-Null
    & git clone --depth 1 $RepoUrl $InstallRoot
    if ($LASTEXITCODE -ne 0) { throw 'Git clone failed.' }
    return 'Cloned the public Community repository.'
}

try {
    Start-Transcript -Path $LogPath -Append | Out-Null
    Write-Host 'Radlina Remote MCP Community - Windows one-run installer'
    Write-Host 'This installer does not change Radlina Full, enable public ingress, or approve ChatGPT OAuth.'
    if ([Environment]::OSVersion.Platform -ne [PlatformID]::Win32NT) { throw 'This installer supports Windows only.' }

    $arch = $env:PROCESSOR_ARCHITECTURE
    if ($arch -notin @('AMD64', 'ARM64')) { throw "Unsupported Windows architecture: $arch" }
    Add-Result 'Platform' 'PASS' "Windows $arch"

    if (-not (Get-Command winget.exe -ErrorAction SilentlyContinue)) {
        throw 'Microsoft winget is required for Git, ripgrep and Tailscale installation. Install/update App Installer from Microsoft Store and rerun.'
    }

    if (-not (Get-Command git.exe -ErrorAction SilentlyContinue)) {
        Invoke-WingetInstall 'Git.Git'
        if (-not (Get-Command git.exe -ErrorAction SilentlyContinue)) { throw 'Git installation completed but git.exe is not on PATH. Open a new PowerShell and rerun.' }
    }
    Add-Result 'Git' 'PASS' (& git --version)

    if (-not (Get-Command rg.exe -ErrorAction SilentlyContinue)) {
        Invoke-WingetInstall 'BurntSushi.ripgrep.MSVC'
    }
    $rgCommand = Get-Command rg.exe -ErrorAction SilentlyContinue
    if (-not $rgCommand) { throw 'ripgrep installation did not provide rg.exe on PATH.' }
    $RgPath = $rgCommand.Source
    Add-Result 'ripgrep' 'PASS' (& $RgPath --version | Select-Object -First 1)

    if (-not $SkipTailscale) {
        $tailscale = Get-Command tailscale.exe -ErrorAction SilentlyContinue
        if (-not $tailscale) {
            Invoke-WingetInstall 'Tailscale.Tailscale'
            $tailscale = Get-Command tailscale.exe -ErrorAction SilentlyContinue
        }
        $tailscalePaths = @()
        if ($tailscale) { $tailscalePaths += $tailscale.Source }
        $tailscalePaths += (Join-Path $env:ProgramFiles 'Tailscale IPN\tailscale.exe')
        $tailscalePaths += (Join-Path $env:ProgramFiles 'Tailscale\tailscale.exe')
        $tailscaleExe = $tailscalePaths | Where-Object { Test-Path -LiteralPath $_ -PathType Leaf } | Select-Object -First 1
        if ($tailscaleExe) {
            Add-Result 'Tailscale Windows' 'PASS' "Client installed at $tailscaleExe. Sign-in/device approval remains a user action."
        } else {
            Add-Result 'Tailscale Windows' 'BLOCKED' 'Installer ran, but tailscale.exe was not found in known install paths or PATH. Verify installation in Windows, then rerun.'
        }
    } else {
        Add-Result 'Tailscale Windows' 'SKIPPED' 'Skipped by -SkipTailscale.'
    }

    $nodeInfo = Get-NodePortable
    Add-Result 'Node.js' 'PASS' (& $nodeInfo.Node --version)

    $repoDetail = Ensure-Repository
    Add-Result 'Source' 'PASS' $repoDetail
    Push-Location $InstallRoot
    try {
        & $nodeInfo.Npm ci --ignore-scripts
        if ($LASTEXITCODE -ne 0) { throw "npm ci failed (exit $LASTEXITCODE)." }
        Add-Result 'Dependencies' 'PASS' 'npm ci --ignore-scripts'

        & $nodeInfo.Npm run build
        if ($LASTEXITCODE -ne 0) { throw "Build failed (exit $LASTEXITCODE)." }
        Add-Result 'Build' 'PASS' 'TypeScript build completed.'

        & $nodeInfo.Npm run typecheck
        if ($LASTEXITCODE -ne 0) { throw "Typecheck failed (exit $LASTEXITCODE)." }
        Add-Result 'Typecheck' 'PASS' 'TypeScript no-emit check completed.'

        $env:COMMUNITY_RIPGREP = $RgPath
        & $nodeInfo.Npm test
        if ($LASTEXITCODE -ne 0) { throw "Test suite failed (exit $LASTEXITCODE)." }
        Add-Result 'Tests' 'PASS' 'Vitest suite completed.'

        $configPath = Join-Path $InstallRoot 'config\local.json'
        if (Test-Path $configPath) {
            Add-Result 'Local config' 'PRESERVED' 'Existing config/local.json was not overwritten. Inspect it before using this installation.'
        } else {
            & $nodeInfo.Npm run setup -- $RgPath 17337
            if ($LASTEXITCODE -ne 0) { throw "Local setup failed (exit $LASTEXITCODE)." }
            Add-Result 'Local config' 'PASS' 'Created loopback-only config; no public ingress or executable permission enabled.'
        }
    }
    finally { Pop-Location }

    Add-Result 'ChatGPT Radlina plugin' 'BLOCKED' 'Custom MCP plugin creation requires a verified remote HTTPS MCP route and OAuth; this Community alpha route is not yet verified.'
    Add-Result 'Tailscale sign-in' 'ACTION REQUIRED' 'Open Tailscale and sign in/approve this device yourself. Do not enable Funnel.'
    Write-Host ''
    Write-Host 'INSTALLATION SUMMARY'
    $script:Results | Format-Table -AutoSize
    Write-Host "Repository: $InstallRoot"
    Write-Host "Log: $LogPath"
    Write-Host ('Next: cd "' + $InstallRoot + '"; npm start')
    Write-Host 'The local server is loopback-only. A successful local install does NOT mean ChatGPT can reach it.'
}
catch {
    Add-Result 'Installer' 'FAILED' $_.Exception.Message
    Write-Host "Stopped safely. Review log: $LogPath"
    exit 1
}
finally {
    try { Stop-Transcript | Out-Null } catch {}
    if (Test-Path $WorkDir) { Remove-Item -LiteralPath $WorkDir -Recurse -Force -ErrorAction SilentlyContinue }
}

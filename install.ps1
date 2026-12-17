# Pan CLI + Pan Test installer for Windows 10 / 11. Run it again to update. No administrator rights needed.
#   irm https://raw.githubusercontent.com/n46-labs/pan-scripts/main/install.ps1 | iex
# Options:
#   & ([scriptblock]::Create((irm <url>))) -Check
#   -Check (report only)  -Ai claude,codex,grok  -NoPython  -NoBrowser  -NoSkills
# Written for Windows PowerShell 5.1. ASCII only: PowerShell 5.1 reads a file without a BOM in the system code page.
param(
    [switch]$Check,
    [string[]]$Ai = @(),
    [switch]$NoPython,
    [switch]$NoBrowser,
    [switch]$NoSkills
)

# PowerShell 5.1 starts with TLS 1.0, which nodejs.org and GitHub refuse.
[Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12

# npm, pan and node print UTF-8; PowerShell reads it in the old DOS code page and shows broken characters. Put back at the end.
$panEncoding = $null
try { $panEncoding = [Console]::OutputEncoding; [Console]::OutputEncoding = New-Object System.Text.UTF8Encoding $false } catch { $panEncoding = $null }

# Its own scope: "irm | iex" must not change the caller's variables, and "exit" would close their window.
$panOk = & {
param($Check, $Ai, $NoPython, $NoBrowser, $NoSkills)
$ErrorActionPreference = 'Continue'
# The progress bar makes downloads many times slower in PowerShell 5.1.
$ProgressPreference = 'SilentlyContinue'

$nodeMajor = 24
$pythonVersion = '3.13.12'
$installerMinutes = 8
$registry = 'https://registry.npmjs.org'
$cli = '@pan-stack/cli'
$test = '@pan-stack/test'
$panDir = if ($env:PAN_HOME) { $env:PAN_HOME } else { Join-Path $env:USERPROFILE '.pan' }
$nodeDir = Join-Path $panDir 'node'
$script:failed = $false
$script:pathAdded = $false

function Step([string]$Text) { Write-Host ''; Write-Host $Text -ForegroundColor Cyan }
function Ok([string]$Text) { Write-Host '  [ok] ' -ForegroundColor Green -NoNewline; Write-Host $Text }
function Warn([string]$Text) { Write-Host '  [!]  ' -ForegroundColor Yellow -NoNewline; Write-Host $Text }
function Fail([string]$Text) { Write-Host '  [x]  ' -ForegroundColor Red -NoNewline; Write-Host $Text; $script:failed = $true }

# A program's path. npm and pan also exist as .ps1 files, which the default execution policy blocks: take .cmd / .exe.
function Find-Program([string]$Name) {
    Get-Command $Name -CommandType Application -ErrorAction SilentlyContinue | Select-Object -First 1 -ExpandProperty Source
}
# Runs a program and returns its output as one string, '' when it fails. stderr is dropped.
# Arguments must not contain double quotes: PowerShell 5.1 loses them on the way to the program.
function Read-Output([string]$Program, [string[]]$Arguments) {
    if (-not $Program) { return '' }
    try { $out = & $Program @Arguments 2>$null } catch { return '' }
    if ($LASTEXITCODE -ne 0) { return '' }
    return (@($out) -join "`n").Trim()
}
# Shows a program's output. Without the pipe, PowerShell 5.1 prints stderr lines as red errors.
function Invoke-Shown([string]$Program, [string[]]$Arguments) {
    & $Program @Arguments 2>&1 | ForEach-Object { Write-Host "  $_" }
    return
}
function Get-File([string]$Url, [string]$Path) {
    for ($i = 1; $i -le 3; $i++) {
        try { Invoke-WebRequest -Uri $Url -OutFile $Path -UseBasicParsing -ErrorAction Stop; return $true }
        catch { if ($i -eq 3) { Warn "Download failed: $Url ($($_.Exception.Message))" } else { Start-Sleep -Seconds (2 * $i) } }
    }
    return $false
}
function Get-Sha256([string]$Path) {
    $sha = [Security.Cryptography.SHA256]::Create()
    $stream = [IO.File]::OpenRead($Path)
    try { return [BitConverter]::ToString($sha.ComputeHash($stream)).Replace('-', '').ToLowerInvariant() } finally { $stream.Dispose(); $sha.Dispose() }
}

# PATH now = this window + what installers saved in the registry since it opened.
function Update-Path {
    $saved = @([Environment]::GetEnvironmentVariable('Path', 'User'), [Environment]::GetEnvironmentVariable('Path', 'Machine')) -join ';'
    $seen = @{}
    $env:Path = (("$env:Path;$saved" -split ';') | Where-Object { $_ -and -not $seen[$_.TrimEnd('\')] } | ForEach-Object { $seen[$_.TrimEnd('\')] = $true; $_ }) -join ';'
}
# Puts a folder first in the user's PATH, keeping %VARIABLES% in the other entries as they are.
function Add-UserPath([string]$Dir) {
    $env:Path = (@($Dir) + @($env:Path -split ';' | Where-Object { $_ -and $_.TrimEnd('\') -ne $Dir })) -join ';'
    $key = [Microsoft.Win32.Registry]::CurrentUser.OpenSubKey('Environment', $true)
    try {
        $raw = [string]$key.GetValue('Path', '', 'DoNotExpandEnvironmentNames')
        $entries = @($raw -split ';' | Where-Object { $_ })
        if (@($entries | Where-Object { [Environment]::ExpandEnvironmentVariables($_).TrimEnd('\') -eq $Dir }).Count) { return }
        $key.SetValue('Path', ((@($Dir) + $entries) -join ';'), 'ExpandString')
        $script:pathAdded = $true
    } finally { $key.Dispose() }
    # Tells Explorer, so new windows get the new PATH.
    [Environment]::SetEnvironmentVariable('PAN_PATH_REFRESH', '1', 'User')
    [Environment]::SetEnvironmentVariable('PAN_PATH_REFRESH', $null, 'User')
}

function Get-Architecture {
    $arch = ''
    try { $arch = [Runtime.InteropServices.RuntimeInformation]::OSArchitecture.ToString() } catch { }
    if (-not $arch) { $arch = if ($env:PROCESSOR_ARCHITEW6432) { $env:PROCESSOR_ARCHITEW6432 } else { $env:PROCESSOR_ARCHITECTURE } }
    if ($arch -match '^arm64$') { return 'arm64' }
    if ($arch -match '^(x64|amd64)$') { return 'x64' }
    return ''
}

function Get-NodeVersion { (Read-Output (Find-Program 'node') @('--version')) -replace '^v', '' }
function Test-Node { $v = Get-NodeVersion; return ($v -and [int]($v -split '\.')[0] -ge $nodeMajor) }

# Node.js goes to %USERPROFILE%\.pan\node for this user only. A Node.js you already have stays where it is.
function Install-Node([string]$Arch) {
    $base = "https://nodejs.org/dist/latest-v$nodeMajor.x"
    $work = Join-Path ([IO.Path]::GetTempPath()) ("pan-" + [Guid]::NewGuid().ToString('N'))
    New-Item -ItemType Directory -Path $work -Force | Out-Null
    try {
        $sums = Join-Path $work 'sums.txt'
        if (-not (Get-File "$base/SHASUMS256.txt" $sums)) { Fail 'Could not reach nodejs.org.'; return }
        $line = Select-String -LiteralPath $sums -Pattern "^([0-9a-f]{64})\s+(node-v[\d.]+-win-$Arch\.zip)$" | Select-Object -First 1
        if (-not $line) { Fail "Node.js has no build for Windows $Arch."; return }
        $hash = $line.Matches[0].Groups[1].Value
        $name = $line.Matches[0].Groups[2].Value
        $zip = Join-Path $work $name
        Write-Host "  Downloading $name"
        if (-not (Get-File "$base/$name" $zip)) { Fail 'Node.js download failed.'; return }
        if ((Get-Sha256 $zip) -ne $hash) { Fail 'The Node.js download does not match its checksum.'; return }
        # tar.exe ships with Windows and unpacks thousands of small files much faster than Expand-Archive
        $tar = Join-Path $env:SystemRoot 'System32\tar.exe'
        if (Test-Path $tar) { & $tar -xf $zip -C $work 2>&1 | Out-Null } else { Expand-Archive -LiteralPath $zip -DestinationPath $work -Force }
        $unpacked = Join-Path $work ([IO.Path]::GetFileNameWithoutExtension($name))
        if (-not (Test-Path (Join-Path $unpacked 'node.exe'))) { Fail 'Could not unpack Node.js.'; return }
        New-Item -ItemType Directory -Path $panDir -Force | Out-Null
        if (Test-Path $nodeDir) {
            try { Remove-Item -LiteralPath $nodeDir -Recurse -Force -ErrorAction Stop }
            catch { Fail "Node.js in $nodeDir is in use. Close Pan Studio and other terminals, then run this again."; return }
        }
        # Virus scanners hold new files for a moment.
        for ($i = 0; $i -lt 20 -and -not (Test-Path $nodeDir); $i++) {
            try { Move-Item -LiteralPath $unpacked -Destination $nodeDir -ErrorAction Stop } catch { Start-Sleep -Milliseconds 500 }
        }
        Add-UserPath $nodeDir
    } finally { Remove-Item -LiteralPath $work -Recurse -Force -ErrorAction SilentlyContinue }
}

# Runs a downloaded installer only when Windows confirms who signed it.
function Invoke-Installer([string]$Url, [string]$Signer, [string[]]$Arguments, [string]$Sha256 = '') {
    $file = Join-Path ([IO.Path]::GetTempPath()) ("pan-" + [Guid]::NewGuid().ToString('N') + '.exe')
    try {
        Write-Host "  Downloading $(([Uri]$Url).Segments[-1])"
        if (-not (Get-File $Url $file)) { return $false }
        if ($Sha256 -and (Get-Sha256 $file) -ne $Sha256) { Warn 'The download does not match its checksum.'; return $false }
        $signature = Get-AuthenticodeSignature -LiteralPath $file
        if ($signature.Status -ne 'Valid' -or $signature.SignerCertificate.Subject -notmatch $Signer) { Warn "The download is not signed by the expected publisher ($($signature.Status))."; return $false }
        # -Wait would also wait for programs the installer leaves running, and forever if it shows a hidden question.
        $process = Start-Process -FilePath $file -ArgumentList $Arguments -PassThru
        $null = $process.Handle # without it PowerShell 5.1 loses the exit code
        if (-not $process.WaitForExit($installerMinutes * 60000)) {
            & (Join-Path $env:SystemRoot 'System32\taskkill.exe') /PID $process.Id /T /F 2>&1 | Out-Null
            Warn "The installer did not finish in $installerMinutes minutes and was stopped."
            return $false
        }
        if ($process.ExitCode -ne 0) { Warn "The installer ended with code $($process.ExitCode)." }
        return $process.ExitCode -eq 0
    } finally { Remove-Item -LiteralPath $file -Force -ErrorAction SilentlyContinue }
}
function Install-Git([string]$Arch) {
    try { $release = Invoke-RestMethod 'https://api.github.com/repos/git-for-windows/git/releases/latest' -UseBasicParsing -ErrorAction Stop } catch { $release = $null }
    $pattern = if ($Arch -eq 'arm64') { '^Git-[\d.]+-arm64\.exe$' } else { '^Git-[\d.]+-64-bit\.exe$' }
    $asset = $release.assets | Where-Object { $_.name -match $pattern } | Select-Object -First 1
    if ($asset) {
        $done = Invoke-Installer $asset.browser_download_url 'Johannes Schindelin|Git for Windows' @('/VERYSILENT', '/SUPPRESSMSGBOXES', '/NORESTART', '/NOCANCEL', '/SP-', '/CURRENTUSER') ([string]$asset.digest -replace '^sha256:', '')
        if ($done) { Update-Path; $cmd = Join-Path $env:LOCALAPPDATA 'Programs\Git\cmd'; if (Test-Path $cmd) { Add-UserPath $cmd } }
    }
    if (-not (Find-Program 'git')) { Warn 'Install Git from https://git-scm.com/download/win' }
}

# python.exe may be the Microsoft Store placeholder: only a real version number counts.
function Get-Python {
    foreach ($try in @(@('python'), @('py', '-3'), @('python3'))) {
        $exe = Find-Program $try[0]
        if (-not $exe) { continue }
        $path = Read-Output $exe (@($try | Select-Object -Skip 1) + @('-c', 'import sys; print(sys.executable if sys.version_info >= (3, 9) else chr(0))'))
        if ($path -and (Test-Path -LiteralPath $path -ErrorAction SilentlyContinue)) { return $path }
    }
    return ''
}
function Install-Python([string]$Arch) {
    $suffix = if ($Arch -eq 'arm64') { 'arm64' } else { 'amd64' }
    $done = Invoke-Installer "https://www.python.org/ftp/python/$pythonVersion/python-$pythonVersion-$suffix.exe" 'Python Software Foundation' @('/quiet', 'InstallAllUsers=0', 'PrependPath=1', 'Include_launcher=0', 'Include_test=0')
    if ($done) {
        Update-Path
        $dir = Join-Path $env:LOCALAPPDATA ("Programs\Python\Python" + (($pythonVersion -split '\.')[0..1] -join '') + $(if ($Arch -eq 'arm64') { '-arm64' } else { '' }))
        # before WindowsApps, where the Store placeholder lives
        if (Test-Path (Join-Path $dir 'python.exe')) { Add-UserPath (Join-Path $dir 'Scripts'); Add-UserPath $dir }
    }
    if (-not (Get-Python)) { Warn 'Install Python from https://www.python.org/downloads/ and tick "Add python.exe to PATH".' }
}
function Get-PythonPackages { $py = Get-Python; if ($py) { Read-Output $py @('-c', "import yaml; from importlib.metadata import version; print(version('playwright'))") } else { '' } }

function Get-GlobalRoot { Read-Output (Find-Program 'npm.cmd') @('root', '-g') }
function Get-PackageVersion([string]$Name) {
    $root = Get-GlobalRoot
    if (-not $root) { return '' }
    $file = Join-Path $root (($Name -replace '/', '\') + '\package.json')
    if (Test-Path -LiteralPath $file) { return (Get-Content -LiteralPath $file -Raw -Encoding UTF8 | ConvertFrom-Json).version }
    return ''
}
function Install-Package([string]$Name) {
    $npm = Find-Program 'npm.cmd'
    $now = Get-PackageVersion $Name
    $latest = Read-Output $npm @('view', $Name, 'version', "--@pan-stack:registry=$registry")
    if ($now -and $now -eq $latest) { Ok "$Name $now (latest)"; return }
    $want = if ($latest) { $latest } else { 'latest' }
    Invoke-Shown $npm @('install', '-g', "$Name@$want", "--@pan-stack:registry=$registry", '--no-audit', '--no-fund', '--loglevel=error')
    $new = Get-PackageVersion $Name
    if ($new -and ($new -eq $latest -or -not $latest)) { Ok "$Name $(if ($now) { "$now -> " })$new" }
    else { Fail "$Name could not be installed. The npm message is above. If a file is in use, close Pan Studio and try again." }
}
# npm writes pan.cmd and pan.ps1. PowerShell prefers the .ps1, which its default policy refuses to run
# ("running scripts is disabled on this system"). Without the .ps1 it uses pan.cmd, which always works.
function Remove-BlockedShims {
    $prefix = Read-Output (Find-Program 'npm.cmd') @('prefix', '-g')
    foreach ($file in @((Join-Path $prefix 'pan.ps1'), (Join-Path $prefix 'pan-test.ps1'), (Join-Path $prefix 'pan-test-doc.ps1'), (Join-Path $nodeDir 'npm.ps1'), (Join-Path $nodeDir 'npx.ps1'), (Join-Path $nodeDir 'corepack.ps1'))) {
        Remove-Item -LiteralPath $file -Force -ErrorAction SilentlyContinue
    }
}

function Get-PlaywrightCli { $root = Get-GlobalRoot; if ($root) { $root + '\@pan-stack\test\node_modules\playwright\cli.js' } else { '' } }
function Test-Chromium {
    $file = Get-PlaywrightCli
    if (-not $file -or -not (Test-Path -LiteralPath $file)) { return $false }
    $code = "const { createRequire } = require('module'); console.log(createRequire(process.argv[1])('playwright').chromium.executablePath())"
    $exe = Read-Output (Find-Program 'node') @('-e', $code, $file)
    return ($exe -and (Test-Path -LiteralPath $exe))
}

# AI tools come from their vendors' own installers, which also keep them up to date.
$aiTools = @{
    claude = @{ Name = 'Claude Code'; Url = 'https://claude.ai/install.ps1'; Login = 'claude' }
    codex  = @{ Name = 'Codex'; Url = 'https://chatgpt.com/codex/install.ps1'; Login = 'codex login' }
    grok   = @{ Name = 'Grok'; Url = 'https://x.ai/cli/unified/install.ps1'; Login = 'grok login' }
}
function Install-AiTools([string[]]$Names) {
    $Names = @($Names | ForEach-Object { $_ -split ',' } | Where-Object { $_ })
    if ($Names -contains 'none') { return }
    if (-not $Names.Count) {
        if ($env:CI -or [Console]::IsInputRedirected -or [Console]::IsOutputRedirected -or -not [Environment]::UserInteractive) { return }
        if (@('claude', 'codex', 'grok' | Where-Object { Find-Program $_ }).Count) { return }
        Step 'AI tool'
        Write-Host '  Pan works with these AI tools. Install one now?'
        Write-Host '    1) Claude Code   2) Codex   3) Grok   Enter) not now'
        $Names = @(switch (Read-Host '  Your choice') { '1' { 'claude' } '2' { 'codex' } '3' { 'grok' } })
        if (-not $Names.Count) { return }
    } else { Step 'AI tools' }
    foreach ($id in $Names) {
        $tool = $aiTools[$id]
        if (-not $tool) { Warn "Unknown AI tool: $id"; continue }
        if (Find-Program $id) { Ok "$($tool.Name) is already installed"; continue }
        # Its own process: a vendor script may call "exit".
        $env:CODEX_NON_INTERACTIVE = '1'
        $command = "[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12; irm $($tool.Url) | iex"
        Invoke-Shown (Join-Path $PSHOME $(if ($PSVersionTable.PSEdition -eq 'Core') { 'pwsh.exe' } else { 'powershell.exe' })) @('-NoProfile', '-ExecutionPolicy', 'Bypass', '-Command', $command)
        Remove-Item Env:CODEX_NON_INTERACTIVE -ErrorAction SilentlyContinue
        Update-Path
        $bin = Join-Path $env:USERPROFILE '.local\bin'
        if (-not (Find-Program $id) -and (Test-Path (Join-Path $bin "$id.exe"))) { Add-UserPath $bin }
        if (Find-Program $id) { Ok "$($tool.Name) installed. Sign in with: $($tool.Login)" } else { Warn "$($tool.Name) was not installed. Its installer: irm $($tool.Url) | iex" }
    }
}

function Show-Report {
    Step 'Result'
    if (Test-Node) { Ok "Node.js $(Get-NodeVersion)" } else { Fail "Node.js $nodeMajor or later" }
    $v = Read-Output (Find-Program 'git') @('--version')
    if ($v) { Ok ($v -replace '^git version ', 'Git ') } else { Fail 'Git' }
    $v = Get-PackageVersion $cli; if ($v) { Ok "Pan CLI $v" } else { Fail 'Pan CLI' }
    $v = Get-PackageVersion $test; if ($v) { Ok "Pan Test $v" } else { Fail 'Pan Test' }
    if (-not $NoBrowser) { if (Test-Chromium) { Ok 'Chromium for Playwright' } else { Fail 'Chromium for Playwright' } }
    if (-not $NoPython) {
        $py = Get-Python
        if ($py) { Ok (Read-Output $py @('--version')) } else { Fail 'Python 3.9 or later' }
        $v = Get-PythonPackages; if ($v) { Ok "Python packages: playwright $v, pyyaml" } else { Fail 'Python packages: playwright, pyyaml' }
    }
}

# --- start ---
$arch = Get-Architecture
if (-not $arch) { Fail 'Pan needs 64-bit Windows.'; return $false }
Update-Path
$npmDir = Join-Path $env:APPDATA 'npm'
foreach ($dir in @($npmDir, $nodeDir)) { if ((Test-Path $dir) -and ($env:Path -split ';') -notcontains $dir) { $env:Path = "$dir;$env:Path" } }
if ($Check) { Show-Report; return (-not $script:failed) }

Step "Node.js $nodeMajor or later"
# nvm-windows users keep one Node.js manager. "nvm use" may ask for permission; when refused, Pan gets its own copy below.
$nvm = if ($env:NVM_HOME) { Join-Path $env:NVM_HOME 'nvm.exe' } else { '' }
if (-not (Test-Node) -and $nvm -and (Test-Path -LiteralPath $nvm)) {
    $old = Get-NodeVersion
    if ($old) { Warn "nvm uses Node.js $old. It switches to Node.js $nodeMajor; to go back: nvm use $old" }
    Invoke-Shown $nvm @('install', "$nodeMajor")
    Invoke-Shown $nvm @('use', "$nodeMajor")
    if ($env:NVM_SYMLINK -and ($env:Path -split ';') -notcontains $env:NVM_SYMLINK) { $env:Path = "$env:NVM_SYMLINK;$env:Path" }
    if (-not (Test-Node)) { Warn "nvm could not switch to Node.js $nodeMajor. Using a separate copy for Pan." }
}
if (Test-Node) { Ok "Node.js $(Get-NodeVersion)" }
else {
    $old = Get-NodeVersion
    if ($old) { Warn "Node.js $old is too old for Pan. It stays installed; new windows use the new one first." }
    Install-Node $arch
    # A machine-wide PATH entry comes before the user's: say so instead of leaving a silent mismatch.
    if (Test-Node) { Ok "Node.js $(Get-NodeVersion) in $nodeDir" }
    if ($old) { Warn 'If a new window still shows the old version, uninstall the old Node.js in Settings > Apps.' }
}
if (-not (Test-Node)) { Show-Report; return $false }

Step 'Git and Python'
if (-not (Find-Program 'git')) { Install-Git $arch }
$v = Read-Output (Find-Program 'git') @('--version'); if ($v) { Ok $v }
if (-not $NoPython) {
    if (-not (Get-Python)) { Install-Python $arch }
    $py = Get-Python; if ($py) { Ok (Read-Output $py @('--version')) }
}

Step 'Pan CLI and Pan Test'
Install-Package $cli
Install-Package $test
$prefix = Read-Output (Find-Program 'npm.cmd') @('prefix', '-g')
if ($prefix -and (Test-Path $prefix)) { Add-UserPath $prefix }
Remove-BlockedShims

if (-not $NoBrowser) {
    Step 'Chromium for Playwright'
    if (Test-Chromium) { Ok 'Already downloaded' } elseif (Get-PlaywrightCli) { Invoke-Shown (Find-Program 'node') @((Get-PlaywrightCli), 'install', 'chromium') }
}
if (-not $NoPython -and (Get-Python)) {
    Step 'Python packages'
    $v = Get-PythonPackages
    if ($v) { Ok "playwright $v, pyyaml" } else { Invoke-Shown (Get-Python) @('-m', 'pip', 'install', '--user', '--quiet', '--disable-pip-version-check', '--no-warn-script-location', 'playwright', 'pyyaml') }
}

Install-AiTools $Ai

$pan = Find-Program 'pan.cmd'
if (-not $NoSkills -and $pan) {
    Step 'PAN skills for AI tools'
    if (@('claude', 'codex', 'grok', 'cursor-agent', 'copilot', 'gemini', 'opencode' | Where-Object { Find-Program $_ }).Count) { Invoke-Shown $pan @('harness', 'setup', '--all') }
    else { Ok 'No AI tool yet. After you install one, run: pan harness setup' }
}

Show-Report
Write-Host ''
if ($script:failed) { Write-Host 'Some items are missing. Fix them, then run this script again. ' -ForegroundColor Yellow -NoNewline }
else { Write-Host 'Ready. ' -ForegroundColor Green -NoNewline }
Write-Host "$(if ($script:pathAdded) { 'Open a new window, then try' } else { 'Try' }): pan --version"
return (-not $script:failed)
} $Check $Ai $NoPython $NoBrowser $NoSkills

if ($panEncoding) { try { [Console]::OutputEncoding = $panEncoding } catch { } }
Remove-Variable panEncoding -ErrorAction SilentlyContinue

# For scripts that read it; nothing exits, so an interactive window stays open.
$global:LASTEXITCODE = if (@($panOk)[-1]) { 0 } else { 1 }

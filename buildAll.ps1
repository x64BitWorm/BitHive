<#
.SYNOPSIS
    Builds everything that is released.

.DESCRIPTION
    Steps (each one can be skipped for a partial rebuild):
      1. Go library for Android (arm64-v8a, armeabi-v7a, x86_64) and Windows
             BackendLib\build\android.ps1 and windows.ps1
      2. hivetool for Linux (static binary) - BackendLib\build\linux.sh inside WSL
      3. Bee  - flutter build apk --release
      4. Hive - flutter build windows --release
      5. Packaging:
             bithive-android-<version>.apk
             bithive-windows-<version>.zip   (bithive.exe, the dlls and the data folder)
             bithive-linux-<version>.zip     (hivetool-amd64, hivetool.yaml, hivetool.service)

    The script stops at the first failed step.
    Only the files listed above are packed: the output folder may hold private notes.

.PARAMETER Version
    Version used in the file names. By default it is read from Frontend\bee\pubspec.yaml.

.PARAMETER OutDir
    Where the release files are written. Default: BackendLib\build\out (git-ignored).

.PARAMETER Flutter
    The "flutter" command, or the full path to flutter.bat when it is not in PATH.

.PARAMETER WslDistro
    WSL distribution used for the Linux build. -SkipLinux makes WSL unnecessary.

.PARAMETER WslGoBin
    Directory with the Go toolchain inside WSL. It is added to PATH for the build,
    because a non-interactive shell does not read the profile where Go is usually added.

.EXAMPLE
    .\buildAll.ps1

.EXAMPLE
    .\buildAll.ps1 -SkipLinux

.EXAMPLE
    .\buildAll.ps1 -SkipGo -SkipFlutter -SkipLinux
    Packages the artifacts that already exist.
#>
[CmdletBinding()]
param(
    [string] $Version = '',
    [switch] $SkipGo,
    [switch] $SkipLinux,
    [switch] $SkipFlutter,
    [switch] $Clean,
    [string] $OutDir = '',
    [string] $Flutter = 'flutter',
    [string] $WslDistro = 'Ubuntu',
    [string] $WslGoBin = '/usr/local/go/bin'
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

$RepoRoot = $PSScriptRoot
$BackendLib = Join-Path $RepoRoot 'BackendLib'
$GoBuildDir = Join-Path $BackendLib 'build'
$Bee = Join-Path $RepoRoot 'Frontend\bee'
$Hive = Join-Path $RepoRoot 'Frontend\hive'
$PowerShellExe = (Get-Process -Id $PID).Path
$LinuxTool = Join-Path $GoBuildDir 'out\hivetool-amd64'

function Write-Step {
    param([string] $Message)
    Write-Host ''
    Write-Host "==> $Message" -ForegroundColor Cyan
}

function Invoke-NativeCapture {
    # Runs a native command and passes its output through. A line written by the
    # command to the error stream (even a harmless warning) must not abort the
    # script when the output is redirected, so "Stop" is lifted for the call.
    param([scriptblock] $Command, [string] $What)
    $preference = $ErrorActionPreference
    $ErrorActionPreference = 'Continue'
    try {
        & $Command
        $code = $LASTEXITCODE
    }
    finally {
        $ErrorActionPreference = $preference
    }
    if ($code -ne 0) {
        throw "$What failed with exit code $code"
    }
}

function Invoke-Native {
    # Runs an external command and fails when its exit code is not zero.
    param(
        [Parameter(Mandatory = $true)] [string] $File,
        [Parameter(ValueFromRemainingArguments = $true)] [string[]] $Arguments
    )
    Invoke-NativeCapture -Command { & $File @Arguments } -What "'$File $($Arguments -join ' ')'"
}

function Invoke-InDirectory {
    # Runs a scriptblock with both the PowerShell location and the process working
    # directory set to the given path (child processes use the latter).
    param([string] $Path, [scriptblock] $Script)
    Push-Location -LiteralPath $Path
    $previous = [Environment]::CurrentDirectory
    [Environment]::CurrentDirectory = (Get-Location).Path
    try {
        & $Script
    }
    finally {
        [Environment]::CurrentDirectory = $previous
        Pop-Location
    }
}

function Get-Stamps {
    param([string[]] $Paths)
    $stamps = @{}
    foreach ($path in $Paths) {
        if (Test-Path -LiteralPath $path) {
            $stamps[$path] = (Get-Item -LiteralPath $path).LastWriteTimeUtc.Ticks
        }
    }
    return $stamps
}

function Assert-Updated {
    # The existing build scripts do not stop on a failed "go build", so the result
    # is checked by the files: every output must exist and be rewritten by this run.
    param([hashtable] $Stamps, [string[]] $Paths, [string] $What)
    foreach ($path in $Paths) {
        if (-not (Test-Path -LiteralPath $path)) {
            throw "$What was not created: $path"
        }
        if ($Stamps.ContainsKey($path) -and (Get-Item -LiteralPath $path).LastWriteTimeUtc.Ticks -eq $Stamps[$path]) {
            throw "$What was not rebuilt: $path"
        }
    }
}

function Resolve-Flutter {
    if (Get-Command $Flutter -ErrorAction SilentlyContinue) {
        return $Flutter
    }
    if (Test-Path -LiteralPath $Flutter) {
        return (Resolve-Path -LiteralPath $Flutter).Path
    }
    throw "Flutter is not found ('$Flutter'). Add it to PATH or pass -Flutter <path to flutter.bat>."
}

function ConvertTo-WslPath {
    param([string] $WindowsPath)
    $text = (Invoke-NativeCapture { & wsl -d $WslDistro -- wslpath -a ($WindowsPath.Replace('\', '/')) } "'wslpath $WindowsPath'") -join ''
    if ([string]::IsNullOrWhiteSpace($text)) {
        throw "Cannot convert '$WindowsPath' to a WSL path."
    }
    return $text.Trim()
}

function Build-GoLibrary {
    $jniLibs = Join-Path $Bee 'android\app\src\main\jniLibs'
    $outputs = @(
        (Join-Path $jniLibs 'arm64-v8a\bithive.so'),
        (Join-Path $jniLibs 'armeabi-v7a\bithive.so'),
        (Join-Path $jniLibs 'x86_64\bithive.so'),
        (Join-Path $Hive 'windows\libs\bithive.dll')
    )
    if (-not (Get-Command go -ErrorAction SilentlyContinue)) {
        throw 'Go is not found in PATH. Install it from https://go.dev/dl/ or use -SkipGo.'
    }
    if (-not (Get-Command gcc -ErrorAction SilentlyContinue)) {
        throw 'gcc is not found in PATH. Add the MinGW-w64 bin folder (for example C:\msys64\mingw64\bin) or use -SkipGo.'
    }
    if ([string]::IsNullOrWhiteSpace($env:ANDROID_NDK_HOME)) {
        throw 'ANDROID_NDK_HOME is not set (the Android NDK is needed for the Go library). Set it or use -SkipGo.'
    }
    if (-not (Test-Path -LiteralPath (Join-Path $env:ANDROID_NDK_HOME 'toolchains\llvm\prebuilt\windows-x86_64\bin'))) {
        throw "ANDROID_NDK_HOME points to an unknown folder: $env:ANDROID_NDK_HOME"
    }

    $stamps = Get-Stamps $outputs
    # The build scripts use paths relative to the BackendLib folder.
    Invoke-InDirectory $BackendLib {
        # Arguments go through a variable: an inline array would reach the child as one string.
        $childArgs = @('-NoProfile', '-ExecutionPolicy', 'Bypass', '-File', (Join-Path $GoBuildDir 'android.ps1'))
        Invoke-Native $PowerShellExe @childArgs
        $childArgs = @('-NoProfile', '-ExecutionPolicy', 'Bypass', '-File', (Join-Path $GoBuildDir 'windows.ps1'))
        Invoke-Native $PowerShellExe @childArgs
    }
    Assert-Updated $stamps $outputs 'The Go library'
}

function Build-LinuxTool {
    if (-not (Get-Command wsl -ErrorAction SilentlyContinue)) {
        throw 'wsl.exe is not found. Install WSL or use -SkipLinux.'
    }
    try {
        $names = (Invoke-NativeCapture { & wsl -l -q } "'wsl -l -q'") -join "`n"
    }
    catch {
        throw 'WSL reports an error. Use -SkipLinux to build without the Linux tool.'
    }
    $names = $names -replace "`0", ''
    if ($names -notmatch ('(?m)^' + [regex]::Escape($WslDistro) + '\s*$')) {
        throw "WSL distribution '$WslDistro' is not installed. Pass -WslDistro or use -SkipLinux."
    }

    $linuxBackend = ConvertTo-WslPath $BackendLib
    $stamps = Get-Stamps @($LinuxTool)
    # A non-interactive shell does not read the profile, so Go is added to PATH here.
    # The backslash keeps the outer shell of wsl from expanding $PATH before bash gets the command.
    $command = "cd '$linuxBackend' && PATH=${WslGoBin}:\`$PATH ./build/linux.sh amd64"
    $wslArgs = @('-d', $WslDistro, '--', 'bash', '-lc', $command)
    Invoke-Native wsl @wslArgs
    Assert-Updated $stamps @($LinuxTool) 'The Linux tool'
}

function Build-Applications {
    $flutterCommand = Resolve-Flutter
    if (-not (Test-Path -LiteralPath (Join-Path $Bee 'android\key.properties'))) {
        throw 'Frontend\bee\android\key.properties is missing: the release APK cannot be signed.'
    }
    $flutterArgs = @('build', 'apk', '--release')
    Invoke-InDirectory $Bee {
        if ($Clean) {
            $cleanArgs = @('clean')
            Invoke-Native $flutterCommand @cleanArgs
        }
        Invoke-Native $flutterCommand @flutterArgs
    }
    $flutterArgs = @('build', 'windows', '--release')
    Invoke-InDirectory $Hive {
        if ($Clean) {
            $cleanArgs = @('clean')
            Invoke-Native $flutterCommand @cleanArgs
        }
        Invoke-Native $flutterCommand @flutterArgs
    }
}

function Publish-Artifacts {
        Add-Type -AssemblyName System.IO.Compression
    Add-Type -AssemblyName System.IO.Compression.FileSystem
    New-Item -ItemType Directory -Force -Path $OutDir | Out-Null
    $out = (Resolve-Path -LiteralPath $OutDir).Path

    $apk = Join-Path $Bee 'build\app\outputs\flutter-apk\app-release.apk'
    $releaseDir = Join-Path $Hive 'build\windows\x64\runner\Release'
    foreach ($required in @($apk, $LinuxTool, (Join-Path $releaseDir 'bithive.exe'))) {
        if (-not (Test-Path -LiteralPath $required)) {
            throw "Missing artifact: $required. Build it first (remove the corresponding -Skip... switch)."
        }
    }

    $apkOut = Join-Path $out "bithive-android-$Version.apk"
    $windowsZip = Join-Path $out "bithive-windows-$Version.zip"
    $linuxZip = Join-Path $out "bithive-linux-$Version.zip"
    foreach ($old in @($apkOut, $windowsZip, $linuxZip)) {
        if (Test-Path -LiteralPath $old) {
            Remove-Item -LiteralPath $old -Force
        }
    }

    Copy-Item -LiteralPath $apk -Destination $apkOut

    # Entry names are built by hand: the .NET Framework zipper would write backslashes.
    $releaseRoot = (Resolve-Path -LiteralPath $releaseDir).Path.TrimEnd('\') + '\'
    $archive = [System.IO.Compression.ZipFile]::Open($windowsZip, [System.IO.Compression.ZipArchiveMode]::Create)
    try {
        foreach ($item in Get-ChildItem -LiteralPath $releaseDir -Recurse -File) {
            $name = $item.FullName.Substring($releaseRoot.Length).Replace('\', '/')
            [void][System.IO.Compression.ZipFileExtensions]::CreateEntryFromFile(
                $archive, $item.FullName, $name,
                [System.IO.Compression.CompressionLevel]::Optimal)
        }
    }
    finally {
        $archive.Dispose()
    }

    $archive = [System.IO.Compression.ZipFile]::Open($linuxZip, [System.IO.Compression.ZipArchiveMode]::Create)
    try {
        $entries = @(
            @{ File = $LinuxTool; Name = 'hivetool-amd64' },
            @{ File = (Join-Path $BackendLib 'cmd\daemontool\hivetool.yaml'); Name = 'hivetool.yaml' },
            @{ File = (Join-Path $BackendLib 'cmd\daemontool\hivetool.service'); Name = 'hivetool.service' }
        )
        foreach ($entry in $entries) {
            if (-not (Test-Path -LiteralPath $entry.File)) {
                throw "Missing file for the Linux archive: $($entry.File)"
            }
            $created = [System.IO.Compression.ZipFileExtensions]::CreateEntryFromFile(
                $archive, $entry.File, $entry.Name,
                [System.IO.Compression.CompressionLevel]::Optimal)
            if ($entry.Name -eq 'hivetool-amd64') {
                # Keeps the executable bit (rwxr-xr-x) when the archive is unpacked on Linux.
                $created.ExternalAttributes = -2115174400
            }
        }
    }
    finally {
        $archive.Dispose()
    }

    return @($apkOut, $windowsZip, $linuxZip)
}

try {
    if ([string]::IsNullOrWhiteSpace($Version)) {
        $versionLine = Select-String -LiteralPath (Join-Path $Bee 'pubspec.yaml') -Pattern '^version:\s*(\d+\.\d+\.\d+)'
        if (-not $versionLine) {
            throw 'Cannot read the version from Frontend\bee\pubspec.yaml. Pass -Version.'
        }
        $Version = $versionLine.Matches[0].Groups[1].Value
    }
    if ([string]::IsNullOrWhiteSpace($OutDir)) {
        $OutDir = Join-Path $GoBuildDir 'out'
    }
    $OutDir = [System.IO.Path]::GetFullPath($OutDir)

    Write-Host "BitHive $Version" -ForegroundColor Green
    Write-Host "Output folder: $OutDir"

    if (-not $SkipGo) {
        Write-Step 'Go library: Android and Windows'
        Build-GoLibrary
    }
    if (-not $SkipLinux) {
        Write-Step 'hivetool: Linux'
        Build-LinuxTool
    }
    if (-not $SkipFlutter) {
        Write-Step 'Bee: release APK'
        Write-Step 'Hive: release build for Windows'
        Build-Applications
    }

    Write-Step 'Packaging'
    $files = Publish-Artifacts

    Write-Host ''
    Write-Host 'Done. Release files:' -ForegroundColor Green
    foreach ($file in $files) {
        $item = Get-Item -LiteralPath $file
        $hash = (Get-FileHash -LiteralPath $file -Algorithm SHA256).Hash.ToLower()
        Write-Host ('  {0,-32} {1,8:N1} MB  sha256 {2}' -f $item.Name, ($item.Length / 1MB), $hash)
    }
}
catch {
    Write-Host ''
    Write-Host "BUILD FAILED: $($_.Exception.Message)" -ForegroundColor Red
    exit 1
}

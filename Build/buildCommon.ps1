<#
    Shared part of the build scripts in the Build folder of the repository:
        buildAll.ps1, buildUniversalApk.ps1, buildArm64Apk.ps1, buildWin.ps1, buildLinux.ps1
    They dot-source this file. It is not meant to be run directly.
#>

# All paths are relative to the repository root: the parent of this folder.
$RepoRoot = Split-Path -Parent $PSScriptRoot
$BackendLib = Join-Path $RepoRoot 'BackendLib'
$GoBuildDir = Join-Path $BackendLib 'build'
$Bee = Join-Path $RepoRoot 'Frontend\bee'
$Hive = Join-Path $RepoRoot 'Frontend\hive'
$PowerShellExe = (Get-Process -Id $PID).Path
$ApkOutputDir = Join-Path $Bee 'build\app\outputs\flutter-apk'
$HiveReleaseDir = Join-Path $Hive 'build\windows\x64\runner\Release'
$LinuxTool = Join-Path $GoBuildDir 'out\hivetool-amd64'

$AllAbis = @('arm64-v8a', 'armeabi-v7a', 'x86_64')
# ABI folder inside the APK -> Flutter target platform.
$AbiPlatforms = @{
    'arm64-v8a' = 'android-arm64'
    'armeabi-v7a' = 'android-arm'
    'x86_64' = 'android-x64'
}

function Invoke-BuildScript {
    # Runs the steps of a script and reports the first failure as the exit code.
    param([scriptblock] $Steps)
    try {
        & $Steps
    }
    catch {
        Write-Host ''
        Write-Host "BUILD FAILED: $($_.Exception.Message)" -ForegroundColor Red
        exit 1
    }
}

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

function Resolve-Flutter {
    param([string] $Flutter)
    if (Get-Command $Flutter -ErrorAction SilentlyContinue) {
        return $Flutter
    }
    if (Test-Path -LiteralPath $Flutter) {
        return (Resolve-Path -LiteralPath $Flutter).Path
    }
    throw "Flutter is not found ('$Flutter'). Add it to PATH or pass -Flutter <path to flutter.bat>."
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

function Get-BitHiveVersion {
    # The version from the parameter, or the one from Frontend\bee\pubspec.yaml.
    param([string] $Version)
    if (-not [string]::IsNullOrWhiteSpace($Version)) {
        return $Version
    }
    $versionLine = Select-String -LiteralPath (Join-Path $Bee 'pubspec.yaml') -Pattern '^version:\s*(\d+\.\d+\.\d+)'
    if (-not $versionLine) {
        throw 'Cannot read the version from Frontend\bee\pubspec.yaml. Pass -Version.'
    }
    return $versionLine.Matches[0].Groups[1].Value
}

function Resolve-BitHiveOutDir {
    # The release files go to BackendLib\build\out (git-ignored) unless another folder is given.
    param([string] $OutDir)
    if ([string]::IsNullOrWhiteSpace($OutDir)) {
        $OutDir = Join-Path $GoBuildDir 'out'
    }
    return [System.IO.Path]::GetFullPath($OutDir)
}

function ConvertTo-WslPath {
    param([string] $WindowsPath, [string] $WslDistro)
    $text = (Invoke-NativeCapture { & wsl -d $WslDistro -- wslpath -a ($WindowsPath.Replace('\', '/')) } "'wslpath $WindowsPath'") -join ''
    if ([string]::IsNullOrWhiteSpace($text)) {
        throw "Cannot convert '$WindowsPath' to a WSL path."
    }
    return $text.Trim()
}

function Invoke-GoAndroidLibrary {
    # BackendLib\build\android.ps1 -> Frontend\bee\android\app\src\main\jniLibs\<abi>\bithive.so
    param([string[]] $Abis)
    if (-not (Get-Command go -ErrorAction SilentlyContinue)) {
        throw 'Go is not found in PATH. Install it from https://go.dev/dl/ or use -SkipGo.'
    }
    if ([string]::IsNullOrWhiteSpace($env:ANDROID_NDK_HOME)) {
        throw 'ANDROID_NDK_HOME is not set (the Android NDK is needed for the Go library). Set it or use -SkipGo.'
    }
    if (-not (Test-Path -LiteralPath (Join-Path $env:ANDROID_NDK_HOME 'toolchains\llvm\prebuilt\windows-x86_64\bin'))) {
        throw "ANDROID_NDK_HOME points to an unknown folder: $env:ANDROID_NDK_HOME"
    }

    $outputs = @($Abis | ForEach-Object { Join-Path $Bee "android\app\src\main\jniLibs\$_\bithive.so" })
    $stamps = Get-Stamps $outputs
    # The build script uses paths relative to the BackendLib folder.
    Invoke-InDirectory $BackendLib {
        # Arguments go through a variable: an inline array would reach the child as one string.
        $childArgs = @('-NoProfile', '-ExecutionPolicy', 'Bypass', '-File', (Join-Path $GoBuildDir 'android.ps1'))
        Invoke-Native $PowerShellExe @childArgs
    }
    Assert-Updated $stamps $outputs 'The Go library'
}

function Invoke-GoWindowsLibrary {
    # BackendLib\build\windows.ps1 -> Frontend\hive\windows\libs\bithive.dll
    if (-not (Get-Command go -ErrorAction SilentlyContinue)) {
        throw 'Go is not found in PATH. Install it from https://go.dev/dl/ or use -SkipGo.'
    }
    if (-not (Get-Command gcc -ErrorAction SilentlyContinue)) {
        throw 'gcc is not found in PATH. Add the MinGW-w64 bin folder (for example C:\msys64\mingw64\bin) or use -SkipGo.'
    }

    $outputs = @((Join-Path $Hive 'windows\libs\bithive.dll'))
    $stamps = Get-Stamps $outputs
    Invoke-InDirectory $BackendLib {
        $childArgs = @('-NoProfile', '-ExecutionPolicy', 'Bypass', '-File', (Join-Path $GoBuildDir 'windows.ps1'))
        Invoke-Native $PowerShellExe @childArgs
    }
    Assert-Updated $stamps $outputs 'The Go library'
}

function Invoke-LinuxTool {
    # BackendLib\build\linux.sh inside WSL -> BackendLib\build\out\hivetool-amd64
    param([string] $WslDistro, [string] $WslGoBin)
    if (-not (Get-Command wsl -ErrorAction SilentlyContinue)) {
        throw 'wsl.exe is not found. Install WSL to build the Linux tool.'
    }
    try {
        $names = (Invoke-NativeCapture { & wsl -l -q } "'wsl -l -q'") -join "`n"
    }
    catch {
        throw 'WSL reports an error. The Linux tool cannot be built without it.'
    }
    $names = $names -replace "`0", ''
    if ($names -notmatch ('(?m)^' + [regex]::Escape($WslDistro) + '\s*$')) {
        throw "WSL distribution '$WslDistro' is not installed. Pass -WslDistro."
    }

    $linuxBackend = ConvertTo-WslPath -WindowsPath $BackendLib -WslDistro $WslDistro
    $stamps = Get-Stamps @($LinuxTool)
    # A non-interactive shell does not read the profile, so Go is added to PATH here.
    # The backslash keeps the outer shell of wsl from expanding $PATH before bash gets the command.
    $command = "cd '$linuxBackend' && PATH=${WslGoBin}:\`$PATH ./build/linux.sh amd64"
    $wslArgs = @('-d', $WslDistro, '--', 'bash', '-lc', $command)
    Invoke-Native wsl @wslArgs
    Assert-Updated $stamps @($LinuxTool) 'The Linux tool'
}

function Invoke-BeeApk {
    # flutter build apk --release -> Frontend\bee\build\app\outputs\flutter-apk\app-release.apk
    # (the next build overwrites the file, so it is copied right after this step).
    # Returns nothing: the output of Flutter goes to the console.
    param([string[]] $Abis, [string] $Flutter, [switch] $Clean)
    $flutterCommand = Resolve-Flutter -Flutter $Flutter
    if (-not (Test-Path -LiteralPath (Join-Path $Bee 'android\key.properties'))) {
        throw 'Frontend\bee\android\key.properties is missing: the release APK cannot be signed.'
    }
    if (-not (Test-Path -LiteralPath $ApkOutputDir)) {
        New-Item -ItemType Directory -Force -Path $ApkOutputDir | Out-Null
    }
    $output = Join-Path $ApkOutputDir 'app-release.apk'
    # The stale output is removed first, so an aborted build cannot pass for a fresh one.
    if (Test-Path -LiteralPath $output) {
        Remove-Item -LiteralPath $output -Force
    }

    $flutterArgs = @('build', 'apk', '--release')
    if ($Abis.Count -lt $AllAbis.Count) {
        # Without the flag Flutter packs all three ABIs.
        $platforms = @($Abis | ForEach-Object { $AbiPlatforms[$_] })
        $flutterArgs += @('--target-platform', ($platforms -join ','))
        # The flag filters only libflutter.so and libapp.so. bithive.so and the plugin
        # libraries are cut by abiFilters in android\app\build.gradle.kts, which reads
        # this property.
        $flutterArgs += "--android-project-arg=target-abis=$($Abis -join ',')"
    }
    Write-Host "flutter $($flutterArgs -join ' ')"

    Invoke-InDirectory $Bee {
        if ($Clean) {
            $cleanArgs = @('clean')
            Invoke-Native $flutterCommand @cleanArgs
        }
        Invoke-Native $flutterCommand @flutterArgs
    }

    # No stamps: the output was removed above, so it only has to exist now.
    Assert-Updated @{} @($output) 'The APK'
}

function Publish-BeeApk {
    # Copies the APK built by Invoke-BeeApk to the output folder.
    param([string] $Version, [string] $Out, [string] $Suffix = '')
    $built = Join-Path $ApkOutputDir 'app-release.apk'
    New-Item -ItemType Directory -Force -Path $Out | Out-Null
    $target = Join-Path $Out "bithive-android-$Version$Suffix.apk"
    Copy-Item -LiteralPath $built -Destination $target -Force
    return $target
}

function Show-ApkSize {
    # Size breakdown of the APKs: totals per ABI and the largest entries.
    param([string[]] $Apks, [int] $Top = 12)
    Add-Type -AssemblyName System.IO.Compression
    Add-Type -AssemblyName System.IO.Compression.FileSystem
    foreach ($apk in $Apks) {
        $zip = [System.IO.Compression.ZipFile]::OpenRead($apk)
        try {
            $size = (Get-Item -LiteralPath $apk).Length / 1MB
            Write-Host ''
            Write-Host ('{0}  {1:N2} MB  ({2} files)' -f [System.IO.Path]::GetFileName($apk), $size, $zip.Entries.Count) -ForegroundColor Green

            Write-Host '  lib/<abi>:'
            $zip.Entries |
                Where-Object { $_.FullName -like 'lib/*' } |
                Group-Object { ($_.FullName -split '/')[1] } |
                Sort-Object Name |
                ForEach-Object {
                    $abiSum = ($_.Group | Measure-Object CompressedLength -Sum).Sum / 1MB
                    Write-Host ('    {0,-12} {1,7:N2} MB' -f $_.Name, $abiSum)
                    $_.Group | Sort-Object CompressedLength -Descending | ForEach-Object {
                        Write-Host ('      {0,7:N2} MB  {1}' -f ($_.CompressedLength / 1MB), $_.Name)
                    }
                }

            $rest = ($zip.Entries | Where-Object { $_.FullName -notlike 'lib/*' } | Measure-Object CompressedLength -Sum).Sum / 1MB
            Write-Host ('  everything else: {0:N2} MB' -f $rest)
            Write-Host "  largest $Top entries:"
            $zip.Entries |
                Sort-Object CompressedLength -Descending |
                Select-Object -First $Top |
                ForEach-Object {
                    $packed = 'stored'
                    if ($_.CompressedLength -ne $_.Length) { $packed = 'packed' }
                    Write-Host ('    {0,7:N2} MB  {1,-6} {2}' -f ($_.CompressedLength / 1MB), $packed, $_.FullName)
                }
        }
        finally {
            $zip.Dispose()
        }
    }
}

function Invoke-HiveWindows {
    # flutter build windows --release -> Frontend\hive\build\windows\x64\runner\Release
    param([string] $Flutter, [switch] $Clean)
    $flutterCommand = Resolve-Flutter -Flutter $Flutter
    $flutterArgs = @('build', 'windows', '--release')
    Write-Host "flutter $($flutterArgs -join ' ')"

    Invoke-InDirectory $Hive {
        if ($Clean) {
            $cleanArgs = @('clean')
            Invoke-Native $flutterCommand @cleanArgs
        }
        Invoke-Native $flutterCommand @flutterArgs
    }
}

function Publish-WindowsZip {
    # bithive-windows-<version>.zip: bithive.exe, the dlls and the data folder.
    param([string] $Version, [string] $Out)
    $exe = Join-Path $HiveReleaseDir 'bithive.exe'
    if (-not (Test-Path -LiteralPath $exe)) {
        throw "Missing artifact: $exe. Build it first (remove -SkipFlutter, and -SkipGo when the Go library is not built yet)."
    }
    New-Item -ItemType Directory -Force -Path $Out | Out-Null
    $zip = Join-Path $Out "bithive-windows-$Version.zip"
    if (Test-Path -LiteralPath $zip) {
        Remove-Item -LiteralPath $zip -Force
    }

    Add-Type -AssemblyName System.IO.Compression
    Add-Type -AssemblyName System.IO.Compression.FileSystem
    # Entry names are built by hand: the .NET Framework zipper would write backslashes.
    $releaseRoot = (Resolve-Path -LiteralPath $HiveReleaseDir).Path.TrimEnd('\') + '\'
    $archive = [System.IO.Compression.ZipFile]::Open($zip, [System.IO.Compression.ZipArchiveMode]::Create)
    try {
        foreach ($item in Get-ChildItem -LiteralPath $HiveReleaseDir -Recurse -File) {
            $name = $item.FullName.Substring($releaseRoot.Length).Replace('\', '/')
            [void][System.IO.Compression.ZipFileExtensions]::CreateEntryFromFile(
                $archive, $item.FullName, $name,
                [System.IO.Compression.CompressionLevel]::Optimal)
        }
    }
    finally {
        $archive.Dispose()
    }
    return $zip
}

function Publish-LinuxZip {
    # bithive-linux-<version>.zip: hivetool-amd64, hivetool.yaml, hivetool.service.
    param([string] $Version, [string] $Out)
    if (-not (Test-Path -LiteralPath $LinuxTool)) {
        throw "Missing artifact: $LinuxTool. Build it first (remove -SkipLinux)."
    }
    New-Item -ItemType Directory -Force -Path $Out | Out-Null
    $zip = Join-Path $Out "bithive-linux-$Version.zip"
    if (Test-Path -LiteralPath $zip) {
        Remove-Item -LiteralPath $zip -Force
    }

    Add-Type -AssemblyName System.IO.Compression
    Add-Type -AssemblyName System.IO.Compression.FileSystem
    $archive = [System.IO.Compression.ZipFile]::Open($zip, [System.IO.Compression.ZipArchiveMode]::Create)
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
    return $zip
}

function Write-ReleaseFiles {
    param([string[]] $Files, [string] $Title = 'Done. Release files:')
    Write-Host ''
    Write-Host $Title -ForegroundColor Green
    foreach ($file in $Files) {
        $item = Get-Item -LiteralPath $file
        $hash = (Get-FileHash -LiteralPath $file -Algorithm SHA256).Hash.ToLower()
        Write-Host ('  {0,-40} {1,8:N1} MB  sha256 {2}' -f $item.Name, ($item.Length / 1MB), $hash)
    }
}

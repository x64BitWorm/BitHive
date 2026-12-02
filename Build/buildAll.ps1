<#
.SYNOPSIS
    Builds everything that is released.

.DESCRIPTION
    Steps (each one can be skipped for a partial rebuild):
      1. Go library for Android (arm64-v8a, armeabi-v7a, x86_64) and Windows
              BackendLib\build\android.ps1 and windows.ps1                 (-SkipGo)
      2. hivetool for Linux (static binary) - BackendLib\build\linux.sh inside WSL
                                                                          (-SkipLinux)
      3. Bee  - two release APKs: the universal one and the one for arm64 only
         Hive - flutter build windows --release                            (-SkipFlutter)
      4. Packaging:
              bithive-android-<version>.apk         all three ABIs
              bithive-android-<version>-arm64.apk   arm64 only, for the stores with a size limit
              bithive-windows-<version>.zip         (bithive.exe, the dlls and the data folder)
              bithive-linux-<version>.zip           (hivetool-amd64, hivetool.yaml, hivetool.service)

    The same steps are available one at a time:
        buildUniversalApk.ps1, buildArm64Apk.ps1, buildWin.ps1, buildLinux.ps1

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

.PARAMETER Analyze
    Print the size breakdown of both APKs: totals per ABI and the largest entries.

.EXAMPLE
    .\Build\buildAll.ps1

.EXAMPLE
    .\Build\buildAll.ps1 -SkipLinux

.EXAMPLE
    .\Build\buildAll.ps1 -SkipGo -SkipFlutter -SkipLinux
    Packages the artifacts that already exist.
#>
[CmdletBinding(PositionalBinding = $false)]
param(
    [string] $Version = '',
    [switch] $SkipGo,
    [switch] $SkipLinux,
    [switch] $SkipFlutter,
    [switch] $Clean,
    [switch] $Analyze,
    [string] $OutDir = '',
    [string] $Flutter = 'flutter',
    [string] $WslDistro = 'Ubuntu',
    [string] $WslGoBin = '/usr/local/go/bin'
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'
. (Join-Path $PSScriptRoot 'buildCommon.ps1')

Invoke-BuildScript -Steps {
    $Version = Get-BitHiveVersion -Version $Version
    $OutDir = Resolve-BitHiveOutDir -OutDir $OutDir

    Write-Host "BitHive $Version" -ForegroundColor Green
    Write-Host "Output folder: $OutDir"

    if (-not $SkipGo) {
        Write-Step 'Go library: Android and Windows'
        Invoke-GoAndroidLibrary -Abis $AllAbis
        Invoke-GoWindowsLibrary
    }
    if (-not $SkipLinux) {
        Write-Step 'hivetool: Linux'
        Invoke-LinuxTool -WslDistro $WslDistro -WslGoBin $WslGoBin
    }

    $files = @()
    if (-not $SkipFlutter) {
        Write-Step "Bee: universal release APK ($($AllAbis -join ', '))"
        Invoke-BeeApk -Abis $AllAbis -Flutter $Flutter -Clean:$Clean
        $files += Publish-BeeApk -Version $Version -Out $OutDir

        Write-Step 'Bee: arm64 release APK'
        Invoke-BeeApk -Abis @('arm64-v8a') -Flutter $Flutter
        $files += Publish-BeeApk -Version $Version -Out $OutDir -Suffix '-arm64'

        Write-Step 'Hive: release build for Windows'
        Invoke-HiveWindows -Flutter $Flutter -Clean:$Clean
    }

    Write-Step 'Packaging'
    $files += Publish-WindowsZip -Version $Version -Out $OutDir
    $files += Publish-LinuxZip -Version $Version -Out $OutDir

    Write-ReleaseFiles -Files $files

    if ($Analyze) {
        Write-Step 'Size breakdown'
        Show-ApkSize -Apks @($files | Where-Object { $_ -like '*.apk' })
    }
}

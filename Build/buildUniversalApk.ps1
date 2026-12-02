<#
.SYNOPSIS
    Builds the Bee release APK with all three ABIs (the universal one).

.DESCRIPTION
    Steps (the first one can be skipped for a partial rebuild):
      1. Go library for Android - BackendLib\build\android.ps1   (-SkipGo)
      2. flutter build apk --release
      3. Copy to the output folder as bithive-android-<version>.apk

    The result goes to BackendLib\build\out (git-ignored), like all release files.

.PARAMETER Analyze
    Print the size breakdown of the APK: totals per ABI and the largest entries.

.PARAMETER Version
    Version used in the file name. By default it is read from Frontend\bee\pubspec.yaml.

.PARAMETER OutDir
    Where the APK is written. Default: BackendLib\build\out.

.PARAMETER Flutter
    The "flutter" command, or the full path to flutter.bat when it is not in PATH.

.EXAMPLE
    .\Build\buildUniversalApk.ps1 -SkipGo -Analyze
#>
[CmdletBinding(PositionalBinding = $false)]
param(
    [switch] $SkipGo,
    [switch] $Clean,
    [switch] $Analyze,
    [string] $Version = '',
    [string] $OutDir = '',
    [string] $Flutter = 'flutter'
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'
. (Join-Path $PSScriptRoot 'buildCommon.ps1')

Invoke-BuildScript -Steps {
    $Version = Get-BitHiveVersion -Version $Version
    $OutDir = Resolve-BitHiveOutDir -OutDir $OutDir

    Write-Host "BitHive $Version (universal APK)" -ForegroundColor Green
    Write-Host "Output folder: $OutDir"

    if (-not $SkipGo) {
        Write-Step 'Go library: Android'
        Invoke-GoAndroidLibrary -Abis $AllAbis
    }

    Write-Step "Bee: release APK ($($AllAbis -join ', '))"
    Invoke-BeeApk -Abis $AllAbis -Flutter $Flutter -Clean:$Clean

    Write-Step 'Copy'
    $files = @(Publish-BeeApk -Version $Version -Out $OutDir)
    Write-ReleaseFiles -Files $files

    if ($Analyze) {
        Write-Step 'Size breakdown'
        Show-ApkSize -Apks $files
    }
}

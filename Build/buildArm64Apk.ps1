<#
.SYNOPSIS
    Builds the Bee release APK for arm64 only.

.DESCRIPTION
    For the stores with a size limit: the universal APK is about 81 MB, this one about 28 MB.
    It has the same versionCode as the universal APK, so a phone can switch between the two
    in both directions. It installs only on arm64 devices (practically every phone since 2015).

    Steps (the first one can be skipped for a partial rebuild):
      1. Go library for Android - BackendLib\build\android.ps1   (-SkipGo)
      2. flutter build apk --release --target-platform android-arm64 --android-project-arg=target-abis=arm64-v8a
         The property turns on abiFilters in android\app\build.gradle.kts: without it
         bithive.so and the plugin libraries of the other ABIs stay in the APK.
      3. Copy to the output folder as bithive-android-<version>-arm64.apk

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
    .\Build\buildArm64Apk.ps1 -SkipGo -Analyze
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

    Write-Host "BitHive $Version (arm64 APK)" -ForegroundColor Green
    Write-Host "Output folder: $OutDir"

    if (-not $SkipGo) {
        Write-Step 'Go library: Android'
        Invoke-GoAndroidLibrary -Abis @('arm64-v8a')
    }

    Write-Step 'Bee: release APK (arm64-v8a only)'
    Invoke-BeeApk -Abis @('arm64-v8a') -Flutter $Flutter -Clean:$Clean

    Write-Step 'Copy'
    $files = @(Publish-BeeApk -Version $Version -Out $OutDir -Suffix '-arm64')
    Write-ReleaseFiles -Files $files

    if ($Analyze) {
        Write-Step 'Size breakdown'
        Show-ApkSize -Apks $files
    }
}

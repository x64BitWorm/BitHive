<#
.SYNOPSIS
    Builds the Hive release for Windows.

.DESCRIPTION
    Steps (the first one can be skipped for a partial rebuild):
      1. Go library for Windows - BackendLib\build\windows.ps1 -> Frontend\hive\windows\libs\bithive.dll
      2. flutter build windows --release
      3. bithive-windows-<version>.zip   (bithive.exe, the dlls and the data folder)

    The result goes to BackendLib\build\out (git-ignored), like all release files.

.PARAMETER Version
    Version used in the file name. By default it is read from Frontend\bee\pubspec.yaml.

.PARAMETER OutDir
    Where the zip is written. Default: BackendLib\build\out.

.PARAMETER Flutter
    The "flutter" command, or the full path to flutter.bat when it is not in PATH.

.EXAMPLE
    .\Build\buildWin.ps1 -SkipGo
#>
[CmdletBinding(PositionalBinding = $false)]
param(
    [switch] $SkipGo,
    [switch] $Clean,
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

    Write-Host "BitHive $Version (Hive for Windows)" -ForegroundColor Green
    Write-Host "Output folder: $OutDir"

    if (-not $SkipGo) {
        Write-Step 'Go library: Windows'
        Invoke-GoWindowsLibrary
    }

    Write-Step 'Hive: release build for Windows'
    Invoke-HiveWindows -Flutter $Flutter -Clean:$Clean

    Write-Step 'Packaging'
    $files = @(Publish-WindowsZip -Version $Version -Out $OutDir)
    Write-ReleaseFiles -Files $files
}

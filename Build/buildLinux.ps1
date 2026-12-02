<#
.SYNOPSIS
    Builds hivetool for Linux and packs it.

.DESCRIPTION
    Steps:
      1. BackendLib\build\linux.sh inside WSL -> BackendLib\build\out\hivetool-amd64 (a static binary)
      2. bithive-linux-<version>.zip   (hivetool-amd64, hivetool.yaml, hivetool.service)

    The result goes to BackendLib\build\out (git-ignored), like all release files.

.PARAMETER Version
    Version used in the file name. By default it is read from Frontend\bee\pubspec.yaml.

.PARAMETER OutDir
    Where the zip is written. Default: BackendLib\build\out.

.PARAMETER WslDistro
    WSL distribution used for the build.

.PARAMETER WslGoBin
    Directory with the Go toolchain inside WSL. It is added to PATH for the build,
    because a non-interactive shell does not read the profile where Go is usually added.

.EXAMPLE
    .\Build\buildLinux.ps1
#>
[CmdletBinding(PositionalBinding = $false)]
param(
    [string] $Version = '',
    [string] $OutDir = '',
    [string] $WslDistro = 'Ubuntu',
    [string] $WslGoBin = '/usr/local/go/bin'
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'
. (Join-Path $PSScriptRoot 'buildCommon.ps1')

Invoke-BuildScript -Steps {
    $Version = Get-BitHiveVersion -Version $Version
    $OutDir = Resolve-BitHiveOutDir -OutDir $OutDir

    Write-Host "BitHive $Version (hivetool for Linux)" -ForegroundColor Green
    Write-Host "Output folder: $OutDir"

    Write-Step 'hivetool: Linux'
    Invoke-LinuxTool -WslDistro $WslDistro -WslGoBin $WslGoBin

    Write-Step 'Packaging'
    $files = @(Publish-LinuxZip -Version $Version -Out $OutDir)
    Write-ReleaseFiles -Files $files
}

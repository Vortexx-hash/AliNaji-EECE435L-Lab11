$ErrorActionPreference = 'Stop'
$repoRoot = (Resolve-Path (Join-Path $PSScriptRoot '../..')).Path
$csc = Join-Path $env:WINDIR 'Microsoft.NET/Framework64/v4.0.30319/csc.exe'
$wix = Get-Command wix.exe -ErrorAction Stop

Push-Location $repoRoot
try {
    New-Item -ItemType Directory -Force -Path build/windows, build/packages | Out-Null

    & $csc /nologo /target:exe /platform:x64 /optimize+ '/out:build\windows\helloworld.exe' 'src\windows\Program.cs'
    if ($LASTEXITCODE -ne 0) {
        throw "C# compilation failed with exit code $LASTEXITCODE."
    }

    $package = 'build/packages/helloworld_Ali_Naji.msi'
    $wixArguments = @(
        'build', 'packaging/windows/Package.wxs', '-arch', 'x64',
        '-d', 'ExePath=build/windows/helloworld.exe',
        '-d', 'ReadmePath=README.md',
        '-d', 'GuidePath=docs/user_guide.txt',
        '-pdb', 'build/windows/helloworld.wixpdb',
        '-out', $package
    )
    Write-Host "WiX Toolset $(& $wix.Source --version)"
    Write-Host "wix $($wixArguments -join ' ')"
    & $wix.Source @wixArguments
    if ($LASTEXITCODE -ne 0) {
        throw "WiX build failed with exit code $LASTEXITCODE."
    }
    Get-Item -LiteralPath $package | Select-Object Name, Length
}
finally {
    Pop-Location
}

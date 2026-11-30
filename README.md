# EECE435L Lab 11 Configuration and Deployment Tools

Ali Naji's Hello World console application prints `Hello, World from Ali_Naji!`.
The Windows version is written in C# and the Linux version is written in C.

For screenshots and explanations of how both packages were built, inspected,
and installed, and how the installed application ran on each platform, see the
[Lab 11 report](https://github.com/Vortexx-hash/AliNaji-EECE435L-Lab11/blob/main/AliNaji-Lab11-Report.docx).

| Submission file | Purpose |
| --- | --- |
| [Windows MSI](packages/helloworld_Ali_Naji.msi) | 64-bit Windows installer |
| [Debian DEB](packages/helloworld_Ali_Naji.deb) | amd64 Debian or Ubuntu package |
| [Source ZIP](source.zip) | Application source, build scripts, packaging definitions, and documentation |
| [WiX package definition](packaging/windows/Package.wxs) | MSI metadata, feature, components, and install paths |
| [Debian control file](packaging/debian/DEBIAN/control) | Package metadata and runtime dependency |

## Windows

Use x64 Windows with the .NET Framework 4.x C# compiler. Building the MSI also
requires the .NET 8 SDK and WiX 4.0.6. From the repository root in PowerShell, set
up the build tool and build the installer.

```powershell
$wixTools = Join-Path $env:LOCALAPPDATA 'EECE435L-Lab11/WiX'
dotnet tool install wix --version 4.0.6 --tool-path $wixTools --add-source https://api.nuget.org/v3/index.json
$env:Path = "$wixTools;$env:Path"
powershell -ExecutionPolicy Bypass -File .\packaging\windows\build-msi.ps1
```

The script compiles `src/windows/Program.cs` to `build/windows/helloworld.exe`
and writes the rebuilt MSI to `build/packages/helloworld_Ali_Naji.msi`. To
compile and run the C# program directly, use the following commands.

```powershell
New-Item -ItemType Directory -Force build/windows | Out-Null
& "$env:WINDIR\Microsoft.NET\Framework64\v4.0.30319\csc.exe" /nologo /target:exe /platform:x64 /optimize+ '/out:build\windows\helloworld.exe' 'src\windows\Program.cs'
& .\build\windows\helloworld.exe
```

To install the rebuilt MSI and run the installed copy, use the Windows
administrator prompt if requested. An exit code of `0` indicates a successful
installation. For the submitted MSI, use the file under `packages/`.

```powershell
$msi = (Resolve-Path .\build\packages\helloworld_Ali_Naji.msi).Path
$install = Start-Process msiexec.exe -ArgumentList "/i `"$msi`" /qb /norestart" -Wait -PassThru
$install.ExitCode
& "$env:ProgramFiles\Hello World - Ali Naji\helloworld.exe"
```

The MSI's `HelloWorld` feature groups the executable, README and user guide into
three components. Each component tracks one file as its key path. The directory
tree puts the executable in `Program Files\Hello World - Ali Naji` and the
documentation in its `docs` subdirectory. To remove the package, select
**Hello World - Ali Naji** in Windows **Programs and Features** (`appwiz.cpl`).

## Debian or Ubuntu

Use amd64 Debian 12, Ubuntu 22.04 or newer releases with glibc 2.34 or newer.
WSL works for building and testing. From the repository root in Bash, install
the build tools, then compile, package, install and run the application.

```bash
sudo apt-get update
sudo apt-get install -y build-essential dpkg-dev
bash packaging/debian/build-deb.sh
sudo dpkg -i build/packages/helloworld_Ali_Naji.deb
helloworld
```

The submitted DEB is available under `packages/`.

To compile and run the C program directly from the repository root, use the
following commands.

```bash
mkdir -p build/linux
gcc -Wall -Wextra -Werror -O2 -o build/linux/helloworld src/linux/helloworld.c
./build/linux/helloworld
```

The DEB stores `DEBIAN/control` with its package metadata. Its payload installs
the executable to `/usr/local/bin/helloworld` and the README and user guide to
`/usr/share/doc/helloworld/`, following the lab's requested directory layout.
Use `dpkg-deb -I packages/helloworld_Ali_Naji.deb` to inspect the metadata or
`dpkg-deb -c packages/helloworld_Ali_Naji.deb` to list the payload. Use
`sudo dpkg -r helloworld` to uninstall the package.

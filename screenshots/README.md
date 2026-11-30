# Lab 11 screenshot checklist

Run the Windows steps in PowerShell and the Linux steps in Ubuntu or Debian.
Start from the repository root in each shell. On Windows, use **Win + Shift + S**
to capture each screenshot and save the PNGs in this directory. For build
screenshots, the scripts write to `build/packages/`. For installation and
metadata screenshots, use the submitted copies under `packages/`.

## Windows MSI

1. **`01-msi-build.png`**. Set the WiX path in the current PowerShell session, then
   rebuild the MSI. Capture the WiX version, `wix build` command, and MSI filename
   from the output. If WiX is missing, follow the setup in the [README](../README.md#windows).

   ```powershell
   $env:Path = "$(Join-Path $env:LOCALAPPDATA 'EECE435L-Lab11/WiX');$env:Path"
   powershell -ExecutionPolicy Bypass -File .\packaging\windows\build-msi.ps1
   ```

2. **`02-msi-metadata.png`**. Use WiX to read the package and capture the output
   showing the product name, manufacturer, version and upgrade code.

   ```powershell
   wix msi decompile .\packages\helloworld_Ali_Naji.msi -out .\build\windows\inspected.wxs
   Select-String -Path .\build\windows\inspected.wxs -Pattern '<Package\b'
   ```

3. **`03-msi-install.png`**. If a previous test copy is listed in Programs and
   Features, uninstall it first. Run these commands and capture both the install
   command and `Windows Installer exit code: 0`. The `/qb` option also shows a
   Windows Installer progress dialog during installation.

   ```powershell
   $msi = (Resolve-Path .\packages\helloworld_Ali_Naji.msi).Path
   $install = Start-Process msiexec.exe -ArgumentList "/i `"$msi`" /qb /norestart" -Wait -PassThru
   "Windows Installer exit code: $($install.ExitCode)"
   ```

4. **`04-msi-programs-and-features.png`**. Run `appwiz.cpl`, select **Hello World -
   Ali Naji**, and capture its row with the publisher and version visible.

5. **`05-msi-run.png`**. Run the installed application and capture the command and
   `Hello, World from Ali_Naji!`.

   ```powershell
   & "$env:ProgramFiles\Hello World - Ali Naji\helloworld.exe"
   ```

## Debian package

If using this Windows workspace, start Ubuntu in the repository from PowerShell
with `wsl -d Lab11-Ubuntu --cd "$PWD"`. For another distro name, check `wsl -l -v`.
Use the [Linux setup in the README](../README.md#debian-or-ubuntu) if the build
tools are missing.

6. **`06-deb-build.png`**. Run `bash packaging/debian/build-deb.sh`. Capture the
   terminal with the traced `dpkg-deb ... -b` command and the output confirming
   the `.deb` filename.

7. **`07-deb-metadata.png`**. Run `dpkg-deb -I packages/helloworld_Ali_Naji.deb`.
   Capture the control fields, including package name, version, architecture and
   maintainer.

8. **`08-deb-install-and-run.png`**. Run the following commands and capture the
   successful install output, the `ii` row, the installed executable path and the
   personalized greeting. On a root WSL shell, `sudo` is optional.

   ```bash
   sudo dpkg -i packages/helloworld_Ali_Naji.deb
   dpkg -l helloworld
   command -v helloworld
   helloworld
   ```

## GitHub and Moodle

After saving the PNGs, run these commands in PowerShell from the repository root.

```powershell
git add -- 'screenshots/*.png'
git commit -m "Add Lab 11 installation and packaging screenshots"
git push
```

Confirm the screenshots appear on GitHub, then submit the repository page URL
in Moodle.

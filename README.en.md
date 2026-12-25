<p align="center"><img src="data/logo.png" width="120" alt="LAWindows"></p>

<h1 align="center">LAWindows</h1>
<p align="center"><b>Clean up, uninstall apps cleanly and optimize Windows 10/11</b> · Vietnamese & English interface · runs well on low-end PCs</p>
<p align="center"><a href="../../releases/latest"><b>⬇️ Download LAWindows.exe</b></a> · Developed by <a href="https://linhanhdigital.com">Linh Anh Digital</a></p>
<p align="center"><a href="README.md">Tiếng Việt</a> · <b>English</b></p>

LAWindows combines the best ideas from many open-source tools into one app. It is a single `LAWindows.exe` with no extra libraries to install. File scanning and deletion are written in C# and run in the background, so it stays fast and does not freeze low-end PCs.

## Features

- **Modern interface, light or dark:** sidebar menu, each page split into sub-tabs; works well on small screens. **Vietnamese or English**, switchable at any time.
- **Overview:** live CPU / RAM / GPU, PC details (serial, BIOS, motherboard), operating system, network adapters, drives; **Find drivers** from the manufacturer; a 0–100 PC score and **One-click optimize**.
- **Cleanup:** 37 junk categories (temp files, Windows Update, Recycle Bin, browser caches, Zalo, CapCut, Teams, Discord, developer caches, old app versions), disk usage by folder, duplicate & large files, broken shortcuts, old drivers.
- **Optimize:** 5 **automatic optimization presets** (Basic, Office, Gaming, Maximum security, Maximum speed); 35 tweaks filtered by group (theme, performance, security, privacy, Windows Update), every one can be undone; startup apps, services & Windows Update, processes.
- **Software library:** 61 popular apps in groups, silent install / reinstall via winget; software updates; clean uninstall with a leftover scan.
- **Troubleshoot:** common Windows problems, DISM + SFC, chkdsk; **network** (Internet check, change DNS, renew IP); **printers** (automatic scan & fix, by error code 0x0000011b, 0x00000709…, Spooler tools, credentials, sharing, Local Port).
- **Backup & restore:** restore points; back up drivers and Wi-Fi passwords; scheduled cleanup; export/import settings for many PCs; command-line mode.
- **Self-updating** from GitHub Releases, with a SHA-256 check before installing.

**Safety:** always previews and asks for confirmation; creates restore points automatically, backs up the registry, moves leftover files to the Recycle Bin; tweaks are undone to their exact original values; never deletes system folders or follows junctions. See [Pages](#pages) for details.

## Where the ideas come from

| Inspired by | What LAWindows took from it |
|---|---|
| **Bulk Crap Uninstaller** | Bulk and silent uninstall (MSI, Inno Setup, NSIS, Squirrel), broken entry detection, leftover scan with confidence scores |
| **RID Uninstaller** | A clear reason for each leftover, name-only matches never preselected, a warning when a folder contains documents, a re-check right before deleting |
| **BleachBit** | Cleanup by category, always scan first, clear caches only (never passwords/cookies), skip browsers that are open |
| **WinUtil, Win11Debloat, Sophia, privacy.sexy** | Privacy, ads, Copilot/Recall and performance tweaks, each with a status and an undo button; Store bloatware removal; restore points; winget |
| **MangoDisk, optimizer** | Folder size analysis, startup management, developer caches (npm, pip, NuGet, Yarn) |
| **Ninite, winstall, dupeGuru, Czkawka** | Bulk install from a catalog, duplicates by content, large files |
| **UniGetUI, DriverStore Explorer, CCleaner** | Bulk software updates, old drivers in the DriverStore, broken shortcuts and entries |
| **WindowsPrinterSharingFix** + Microsoft guidance | The list of printer sharing problems and related registry keys (ideas only, rewritten from scratch; LAWindows never lowers default security) |

> LAWindows **does not copy source code or definition files** from these projects. Some of them use GPL/AGPL/PolyForm licenses, so all code and path lists were written from scratch.

## Getting started

**Option 1 – exe (recommended):** download **`LAWindows.exe`** from [Releases](https://github.com/ngank491/LAWindows/releases/latest), double-click it and click **Yes** when Windows asks for administrator rights.

- On first run, LAWindows installs itself to `C:\Program Files\LAWindows` and adds a **LAWindows** shortcut to the Start Menu. After that, open it from the Start Menu; you don't need to keep the exe.
- The exe is not code-signed, so Windows SmartScreen may show *"Windows protected your PC"*: click **More info → Run anyway** (see the [code signing policy](CODE_SIGNING.md)). Some antivirus programs may also flag it by mistake because the exe starts PowerShell.

**Silent install (many PCs):** `LAWindows.exe /S` installs or upgrades without opening the app; exit code 0 means success. Uninstall from **Windows Settings › Apps › LAWindows**, or silently: `powershell -ExecutionPolicy Bypass -File "C:\Program Files\LAWindows\LAWindows-Setup.ps1" -Uninstall -Silent`.

**Option 2 – folder:** download `LAWindows.zip`, extract it and double-click **`Start-LAWindows.cmd`**.

Requirements: Windows 10 or 11 with Windows PowerShell 5.1 and .NET Framework 4.5 or later (both are built into Windows 10/11).

## Language and theme

LAWindows starts in **Vietnamese**. To switch, use the **VI / EN** toggle in the sidebar, under the administrator badge, next to the **☀ / ☾** light/dark toggle. You can also use **About › Language**. LAWindows restarts to apply the change.

## Pages

| Page | Sub-tabs | What it does |
|---|---|---|
| 🏠 **Overview** | Overview · PC health · Detailed report | Live CPU / RAM / GPU; manufacturer, model, motherboard, serial (copy button), BIOS, **Find drivers** (Dell and Lenovo by serial, others by model); OS, install date, uptime (correct even with Fast Startup); network adapters (connected / disconnected, IP); drives and partitions. A 0–100 PC score with suggestions and **Go to** buttons; **One-click optimize** cleans the preselected junk, flushes the DNS cache and trims RAM. Detailed report: SSD/HDD health, battery wear, upgrade suggestions, save to file. |
| 🧹 **Cleanup** | Junk cleanup · Disk usage · Duplicate & large files · Broken shortcuts & entries · Old Windows files & drivers | 37 junk categories, always **Scan** first, then **Clean**; scheduled automatic cleanup. See which folders take up space. Find duplicates **by content**, large files, build folders of old coding projects. Broken shortcuts and uninstall entries. Old driver versions kept by Windows (often 1–5 GB), the WinSxS store and Windows.old. |
| ⚡ **Optimize** | Automatic · Tweaks · Startup · Services & Windows Update · Processes | **Automatic:** pick a preset, review each step, untick what you don't want, then click **Start** (creates a restore point, needs administrator rights). **Tweaks:** 35 items filtered by group, status *Applied / Not applied / Partial*, undo each one. Apps that start with Windows; disable / restore rarely used services, pause Windows Update; apps hogging RAM/CPU or not responding. |
| 📚 **Software library** | Software library · Windows components · Software updates · Uninstall apps | 61 apps in 11 groups, an **Installed** badge, **Install / Reinstall** per row or tick several and click **Install (N)**; to add apps, edit `data/apps.json`. Older Windows 10 without winget still works: LAWindows downloads the original installer listed in the winget manifest repository and checks its SHA-256. **Windows components:** check and install Visual C++ 2008–2022, .NET Framework 4.8, WebView2, DirectX 9.0c, .NET Desktop Runtime 8 and winget. Update installed software via winget. Bulk and silent uninstall, bloatware suggestions, automatic leftover scan (folders, registry, shortcuts, services, tasks). |
| 🔧 **Troubleshoot** | System · Devices & drivers · Network · Printers | Stuck Windows Update, PrintScreen key, Microsoft Store, icons, sound, wrong clock, Start search, DISM + SFC, chkdsk. **Devices & drivers:** lists devices with missing or faulty drivers or turned off, with how to fix each one, and searches the Microsoft driver catalog by hardware ID. **Network:** IP / gateway / DNS of the active adapter, step-by-step **Internet check**, **change DNS**, renew IP, network reset. **Printers:** **Scan & Fix** (Print Spooler, Private network, firewall, RPC, SMB, Point and Print), **error code** lookup, log; **Tools**: clear the print queue, Spooler folder permissions, Print Management, credentials, share all printers, connect a shared printer by PC name / IP, create a Local Port and open the Add Printer Wizard. Items that lower security are marked ⚠, never preselected, and can be undone. |
| 🛠 **Backup & restore** | – | Restore points, export / import settings, back up / restore **drivers** and **Wi-Fi passwords**. |
| ⚙️ **Setup** | Identity · Accounts · Personalization · Battery & power · Licensing | Rename the PC, description, workgroup. Manage local accounts (add, admin rights, lock, password, delete). Windows color mode, desktop icons. Battery, wear level, battery report, power plan, Fast Startup, hibernate, sleep timers. **Activation status of Windows / Office / Visio / Project**, antivirus, installed commercial software; activate with a product key or the BIOS key, clean up activation. |
| 📝 **Log** | | Every action is recorded. |

## Scheduled junk cleanup

On the **Junk cleanup** tab, tick the items you want, click **⏰ Schedule automatic…**, then choose *daily / weekly / every 2 weeks / every 4 weeks* and a time.

- LAWindows creates the task `\LAWindows\LAWindows Auto Clean` in Task Scheduler. It runs with highest privileges while you are signed in, and catches up when the PC was off at the scheduled time.
- The copy used by the schedule lives in `C:\Program Files\LAWindows` (writable by admins only), so other software cannot modify the script and run it as admin. **After updating LAWindows, open the schedule dialog and click Save again.**
- A PowerShell window may flash briefly while it runs. Results go to the log in `%LOCALAPPDATA%\LAWindows\logs`.
- If you include the **Recycle Bin**, LAWindows asks again, because the Recycle Bin will be emptied permanently on schedule.

## Configuration for many PCs

Click **💾 Export configuration** at the top. LAWindows saves a `.json` file with the items ticked on the Junk cleanup, Optimize, Uninstall apps and Software library tabs.

There are two ways to use that file on another PC:

1. **Interface:** click **📂 Import configuration**. LAWindows only **pre-ticks** items and runs nothing by itself; review each tab, then click the action buttons yourself. Apps missing on that PC are skipped.
2. **Command line** (PowerShell as admin, in the LAWindows folder):

```powershell
# Preview – changes nothing
powershell -ExecutionPolicy Bypass -File .\LAWindows-Cli.ps1 -Config .\settings.json -All
# Do it for real
powershell -ExecutionPolicy Bypass -File .\LAWindows-Cli.ps1 -Config .\settings.json -All -Yes
```

| Parameter | Meaning |
|---|---|
| `-Clean` `-Tweaks` `-Uninstall` `-Install` | Only the selected parts; `-All` = all four |
| `-Yes` | Apply for real (without it, it's a dry run) |
| `-RemoveLeftovers` | After uninstalling, remove **High** confidence leftovers |
| `-NoRestorePoint` | Don't create a restore point |
| `-Quiet` | No console output, log only |

The command line only uninstalls apps that support silent removal; apps that need clicks are reported so you can remove them in the interface. Exit codes: `0` success, `1` errors, `2` bad parameters or missing admin rights. The command line is in Vietnamese only.

## Fast on low-end PCs

- Browsing, sizing, deleting and duplicate search run in precompiled C# (`bin\LAWindows.Core.*.dll`) on low-priority background threads: 5–10× faster than before, and the PC stays usable while scanning.
- On SSDs the Disk usage tab sizes several folders in parallel; on HDDs it goes one at a time so the drive head doesn't jump around.
- Each tab loads its data only when first opened, so LAWindows starts faster.
- **Lite mode** (About › Lite mode, on automatically for PCs with ≤ 2 CPU threads or ≤ 4 GB RAM) refreshes the Overview less often.
- The window shrinks to fit small screens (for example 1366×768 laptops).

## Self-update from GitHub

When it opens (at most once an hour), LAWindows checks GitHub in the background for a new version. If there is one, an **Update available** button appears under the version number next to the logo. Click it to read the release notes and choose:

- **Yes:** download that version's `LAWindows.zip`, verify its SHA-256 against `SHA256SUMS.txt` from the same release, replace the program files and restart.
- **No:** skip this version.
- **Cancel:** later.

You can check manually or turn off automatic checks on the **About** page. The GitHub repository is set in `data/update.json`.

## Safety

- **Always preview:** junk cleanup must scan first, and every delete, uninstall or apply asks for confirmation with the list of items.
- **Restore points:** created automatically before uninstalling apps or applying tweaks (can be turned off).
- **Leftovers are never deleted permanently:** leftover files and folders go to the **Recycle Bin**. Registry keys, services and tasks are **exported to backup files** (`.reg`, `.xml`) before removal.
- **Exact undo for tweaks:** the original value is saved the first time a tweak is applied, so undo restores exactly that value rather than a guessed "default".
- **Protected paths:** never deletes `C:\`, `Windows`, `Program Files`, `ProgramData`, user profile folders, Desktop, Documents, Downloads, OneDrive…
- **Never follows junctions/symlinks**, so deletion cannot spread into other folders. When deleting, each file is reopened and its real path is checked to still be inside the scanned folder, so turning a folder into a junction after the scan cannot trick it.
- **No mix-ups with other apps:** folders or keys that belong to another installed app are excluded from leftovers.
- **Leftover confidence:** only **High** items (8 points or more, no documents inside) are preselected. **Medium** and **Low** items must be ticked by hand.
- **Software installs only from the official winget source** (`--source winget`, exact ID match), never from random websites.
- **Drivers:** only old versions of third-party drivers are removed, with `pnputil /delete-driver` (no `/force`), so Windows refuses if a driver is still in use.
- **LAWindows updates** come only from the GitHub repository in `data/update.json`, over HTTPS, and are checked with SHA-256 before replacing files.
- **Printer fixes never lower security on their own:** items such as `RpcAuthnLevelPrivacyEnabled = 0` (error 0x0000011b), allowing driver installs without admin, disabling SMB signing and guest logons are marked ⚠, only run when you tick them, and undo restores the original values.
- **System Store apps are protected:** Store, App Installer (winget), Calculator, Photos, Terminal, Teams (new)… cannot be uninstalled.
- **Microsoft apps are left alone when looking for leftovers:** for Microsoft apps, LAWindows relies only on direct evidence, never on name matching.

Backups and logs are in `%LOCALAPPDATA%\LAWindows\` (the Log page has a button that opens this folder). To restore a registry key, double-click the matching `.reg` file.

## Privacy and anonymous statistics

On first launch LAWindows asks before sending anonymous statistics (random PC ID, LAWindows and Windows version, RAM, CPU threads, language; at most once a day). Change it under **About › Send anonymous statistics**. Details: [privacy policy](PRIVACY.md).

## Notes

- **Home/Pro** editions don't allow telemetry to be turned off completely; the tweak reduces it to the lowest level that edition allows.
- Some uninstallers have no silent mode, for example Office setup and printer drivers. Their uninstall window shows as usual.
- Edge often runs in the background, so its cache is frequently skipped. Turn off Edge *Startup boost*, or use the **Stop Edge from running in the background** tweak.
- If you use a standard account and enter a different admin's password when starting LAWindows, `HKCU` tweaks apply to that admin account, not to yours.

## For developers

### Translations

Vietnamese is the source language in the code. English lives in `data/lang/en.json` (one `"Vietnamese string": "English"` pair per line; strings with variables use `{0}`, `{1}`…) and is applied when text is displayed, so program logic is unchanged. After adding or changing text in the code, run:

```powershell
powershell -ExecutionPolicy Bypass -File .\tools\Update-TWLangKeys.ps1
```

It adds new strings (an empty value means untranslated and shows in Vietnamese), removes unused ones and reports how many are missing. To check the English UI, set `LAWINDOWS_LANG=en` and `LAWINDOWS_I18N_QA=1` and run with `-RenderTo`; any Vietnamese still on screen is written to `<name>-vi.txt`.

### Releasing a new version

1. Bump **`version.txt`** (for example `3.0.8` → `3.0.9`).
2. Add a `## 3.0.9` section to **`CHANGELOG.md`** (shown in the update dialog).
3. Commit to `main`.

GitHub Actions (`.github/workflows/release.yml`) checks the syntax, builds `LAWindows.exe` + `LAWindows.zip` + `SHA256SUMS.txt` and creates the `v3.0.9` release. Installed copies pick it up the next time they open. Changes without a `version.txt` bump don't create a release.

Local build: `powershell -ExecutionPolicy Bypass -File .\build.ps1` (output in `dist\`). Tests:

```powershell
powershell -ExecutionPolicy Bypass -File tests\Test-LAWindows.ps1 -Verbose
```

The repository layout is described in the [Vietnamese README](README.md#cấu-trúc). To add a cleanup item or tweak, edit the JSON files in `data/`; no code changes needed.

## Code signing policy

LAWindows is applying for free code signing provided by [SignPath.io](https://signpath.io), certificate by [SignPath Foundation](https://signpath.org). Current releases are not signed yet. See [CODE_SIGNING.md](CODE_SIGNING.md).

## ⚖️ License

- **Source code:** [MIT](LICENSE): free to use, modify and distribute, as long as attribution is kept.
- **The LAWindows / Linh Anh Digital name and logo** are Linh Anh Digital's brand identity and are not covered by the MIT license: don't use them to present another product as if it were made by Linh Anh Digital.

---

Idea & development: **Linh Anh Digital** · [linhanhdigital.com](https://linhanhdigital.com) · 📞 +84 328 083 886 · ✉️ hotro@linhanhdigital.com

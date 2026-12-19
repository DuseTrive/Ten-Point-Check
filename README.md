<p align="center">
  <img src="docs/assets/header.gif" alt="Ten-Point Check" width="900">
</p>

<p align="center">
  <img alt="HTML/CSS/JS" src="https://img.shields.io/badge/web-HTML%20%7C%20CSS%20%7C%20JS-b14dff">
  <img alt="PowerShell" src="https://img.shields.io/badge/tools-PowerShell%205.1-5391FE?logo=powershell&logoColor=white">
  <img alt="GitHub Pages" src="https://img.shields.io/badge/hosted-GitHub%20Pages-222">
  <img alt="Status" src="https://img.shields.io/badge/status-active-brightgreen">
</p>

# Ten-Point Check: device assessment tool

A static web page that scores a used laptop or PC on hardware tests, specification, physical condition, warranty and age, then recommends **REUSE**, **DONATE** or **E-WASTE**. Model years come from a small JSON list that you edit with a Windows Forms tool.

Live page: https://dusetrive.github.io/Ten-Point-Check/

<p align="center">
  <img src="docs/assets/usage.gif" alt="Commands to run the tool locally" width="900">
</p>

## What it does

- **Device details:** serial number, asset tag, brand and model. Brand and model have type-ahead lists built from `data/device-database.json`.
- **Age and warranty:** picking a known model fills the manufacturing year, works out the age, and sets warranty to "Under Warranty" when the device is under 3 years old. You can change warranty by hand.
- **Scoring:** a half-circle meter shows the score out of 12 as you fill the form.
- **Decision:** REUSE, DONATE or E-WASTE, with a one-line reason.
- **Copy results:** copies a formatted table (HTML for Word/Outlook plus a plain-text version) to the clipboard. For Dell and HP it adds a warranty-check link.

## Scoring

Every device starts at full points and loses points per factor.

| Factor | Full | Deduction |
| --- | --- | --- |
| Hardware testing | 3 | Fails: -3 |
| Specification vs SOE | 3 | Exceeds: +1 bonus (4). Below: -3 |
| Physical condition | 2 | Not reasonable: -2 |
| Warranty | 2 | Out of warranty: -2 |
| Age | 2 | 4 years or older: -2. Each year beyond 5: a further -1 off the total |

Primary = hardware + specification + condition (8, or 9 with the bonus). Secondary = warranty + age (4).

| Decision | Rule |
| --- | --- |
| REUSE | Total 10 or more, primary 6 or more, secondary 2 or more, **and** passes hardware testing **and** reasonable condition |
| DONATE | Total 5 to 9, passes hardware testing and reasonable condition |
| E-WASTE | Anything else, so any device that fails hardware testing or is not in reasonable condition |

The logic is in `calculateScore()` and `updateDecision()` in `script/script.js`; `script/circle-progress.js` replaces `updateDecision()` with the same rules plus the meter styling.

## Requirements

- Any modern browser. The page loads Lucide icons (unpkg), anime.js (cdnjs) and Google Fonts from the internet.
- For the local server and the database tool: Windows with Windows PowerShell 5.1 (the database tool uses Windows Forms).

## Run it

**Option 1: GitHub Pages.** Open the live page above. The workflow in `.github/workflows/static.yml` publishes the repository on every push to `main`.

**Option 2: local PowerShell server.**

```powershell
.\Start-WebServer.ps1                 # port 8080, opens your browser
.\Start-WebServer.ps1 -Port 3000      # another port
.\Start-WebServer.ps1 -OpenBrowser:$false
.\Start-WebServer.ps1 -Path "C:\path\to\Ten-Point-Check"
```

It serves files only from the chosen folder and only on `localhost`. Press Ctrl+C to stop. If the window was closed and the port is still in use:

```powershell
.\Killlocalhost.ps1 -Port 8080 -WhatIf   # show what would be stopped
.\Killlocalhost.ps1 -Port 8080           # stop it (asks for confirmation)
```

**Option 3: any static server**, for example `python -m http.server 8000`. Opening `index.html` straight from disk will not load the device list, because browsers block `fetch()` of local files.

## Edit the device list

Run `data\Run Database Manager.bat` (or `data\DeviceDatabaseManager.ps1`). Add or delete brands, and add, update or delete models with a 4-digit year. Deletes ask for confirmation. Changes are saved to `data/device-database.json` straight away; reload the web page to see them. More detail: [data/README-DatabaseManager.md](data/README-DatabaseManager.md).

The file format:

```json
{
  "last_updated": "2025-09-19T11:34:03.000Z",
  "version": "2.0",
  "description": "Device resale date database for asset assessment",
  "brands": {
    "Dell": { "Latitude 7440": "2023" },
    "HP":   { "EliteBook 840 G8": "2021" }
  }
}
```

## Project layout

```
index.html                      Main page (form, meter, decision, copy buttons)
script/script.js                Brand/model look-up, age, scoring, decision
script/circle-progress.js       Half-circle meter and decision display
script/clipboard-manager.js     Copy results as HTML/plain text
script/retro-background.js      Optional background effect (not loaded by index.html)
style/styles.css                Theme
data/device-database.json       Brand -> model -> year list
data/DeviceDatabaseManager.ps1  Windows Forms editor for the list
data/Run Database Manager.bat   Launcher for the editor
Start-WebServer.ps1             Local static web server (HttpListener)
Killlocalhost.ps1               Stops whatever listens on a local port
docs/                           Clipboard sample, scoring notes, README GIFs
icon/                           Logo and icon notes
debug/                          Manual debug checklist
.github/workflows/static.yml    GitHub Pages deployment
```

## Security notes

- Everything runs in the browser; nothing you type is sent anywhere. The copy feature only writes to your clipboard, and typed values are HTML-escaped first.
- Serial numbers and asset tags are not stored. Do not commit real asset registers to this repository: it is public and the whole repository is published to GitHub Pages.
- `Start-WebServer.ps1` listens on `localhost` only and refuses paths outside the served folder.
- The batch launcher runs PowerShell with `-ExecutionPolicy Bypass` for that one script.

## Licence

No licence file is included yet.

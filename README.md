# Tech Genius Desktop Apps (Windows)

Two separate Windows desktop apps, one per platform. Each is an Electron
window that loads the live site — exactly the same idea as the mobile APKs
(Capacitor wrappers). Any update deployed to the site appears in the app
automatically; no reinstall, no new build. Only a change to the app shell
itself (icon, splash, app name, native feature) needs a rebuild.

## The apps

| App | Site it opens | appId | Window |
| --- | --- | --- | --- |
| Tech Genius CBT | https://tech-genius-cbt.vercel.app | com.techgenius.cbt | 1280×800, resizable, menu-less |
| Tech Genius JAMB Practice | https://tech-genius-jamb-practice.vercel.app | com.techgenius.jambpractice | 1280×800, resizable, menu-less |

- Paystack checkout stays inside the app (`*.paystack.com` is allowed to
  navigate in-window). Any other external link opens in the system browser.
- If the site is unreachable (offline), the app shows a simple local page
  with a Retry button instead of a blank window.
- No code signing certificate: Windows SmartScreen will warn on first run.
  That is normal for an unsigned app — the user clicks "More info" →
  "Run anyway".

## Files

Each app is fully separate (own package.json, config, icon) so it can be
updated independently:

```
tech-genius-desktop/
  cbt-app/    main.js, offline.html, icon.png, icon.ico, package.json
  jamb-app/   main.js, offline.html, icon.png, icon.ico, package.json
```

Icons are the same as the mobile apps (Tech Genius logo for CBT, JAMB seal
for JAMB Practice), converted to multi-size `.ico` for Windows.

## Build / rebuild the .exe

Prereqs: Node.js 20+ and npm. First install (downloads Electron):

```sh
cd cbt-app   && npm install
cd jamb-app  && npm install
```

Build the portable .exe (runs without installing — the deliverable):

```sh
cd cbt-app   && npm run dist:portable
cd jamb-app  && npm run dist:portable
```

Outputs land in each app's `dist/` folder:

```
cbt-app/dist/Tech Genius CBT-1.0.0-portable.exe      (~90 MB)
jamb-app/dist/Tech Genius JAMB Practice-1.1.0-portable.exe  (~90 MB)
```

`npm run dist` builds portable + NSIS installer. **NSIS needs Wine** to run
on Linux (`wine process failed ENOENT` without it); installing Wine needs
`sudo apt-get install wine64`, which is a user-approved step. The portable
.exe builds fine without Wine and is the recommended shareable file.

## Versions

- Electron 38.8.6, electron-builder 26.18.0 (both apps).
- App versions: CBT 1.0.0, JAMB Practice 1.1.0. Bump `version` in the app's package.json for the next
  release — the output file name follows it.
- To run the app from source for a quick check: `npm start` in the app
  folder (needs a display; on this headless VM it will not open a window).

## Verification (2026-12-04)

- Both portable .exes are valid Windows PE executables (`file` reports
  `PE32 executable (GUI) ... Nullsoft Installer self-extracting archive`).
- The packaged app code was inspected: each loads its own live site URL
  and allows `*.paystack.com` in-window.
- No GUI smoke test was run: there is no Windows machine or Wine here, so
  the .exe was not executed. The first real run should be on a Windows PC.

## NSIS installer (setup.exe) — built 2026-12-04

The setup.exe installers are built with **native Linux NSIS** (`makensis`
v3.09), NOT electron-builder's Wine path. Reason: electron-builder's NSIS
target needs Wine (32-bit), and `wine32` cannot install on this VM — the
image's `libzstd1` is a custom `+hatch2` rebuild, so its version never
matches the stock i386 candidate and multiarch refuses it; forcing the
downgrade would also remove the +hatch image libraries (graphicsmagick,
libheif). Wine 9.0 (64-bit) IS installed but cannot run the 32-bit NSIS
compiler, so do not retry the electron-builder NSIS target here.

How it works: `installer.nsi` in each app folder packages the already-built
`dist/win-unpacked/` into a per-user installer (no admin/UAC prompt,
installs to `%LOCALAPPDATA%\Programs\<App>`, Start Menu + Desktop
shortcuts, Add/Remove Programs entry, working uninstaller). Rebuild:

```sh
cd cbt-app   && makensis installer.nsi
cd jamb-app  && makensis installer.nsi
```

Outputs (CBT 1.0.0, JAMB 1.1.0, ~95 MB each, verified NSIS-3 Unicode via `7z l`):
- `cbt-app/dist/Tech Genius CBT-1.0.0-setup.exe` (78 files, incl. uninstaller)
- `jamb-app/dist/Tech Genius JAMB Practice-1.1.0-setup.exe` (79 files, incl. uninstaller)

No GUI smoke test was run (no Windows machine here) — first real install
should be on a Windows PC. Unsigned, so SmartScreen warns on first run
("More info" → "Run anyway"); the installer itself asks no admin rights.

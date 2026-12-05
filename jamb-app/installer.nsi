; Tech Genius JAMB Practice — Windows installer (NSIS, compiled with native makensis on Linux).
; Per-user, one-click style installer: installs to %LOCALAPPDATA%\Programs,
; creates Start Menu + Desktop shortcuts, registers Add/Remove Programs,
; and ships a working uninstaller. No admin rights needed (no UAC prompt).
; Mirrors the electron-builder NSIS config (oneClick, perMachine=false,
; createDesktopShortcut, createStartMenuShortcut) without needing Wine.

!include "MUI2.nsh"

; ---- Product ----
!define PRODUCT "Tech Genius JAMB Practice"
!define VERSION "1.1.0"
!define EXE "Tech Genius JAMB Practice.exe"
!define APPID "com.techgenius.jambpractice"
!define SRCDIR "/home/hatch/workspace/tech-genius-desktop/jamb-app/dist/win-unpacked"
!define ICONFILE "/home/hatch/workspace/tech-genius-desktop/jamb-app/icon.ico"

Name "${PRODUCT}"
OutFile "/home/hatch/workspace/tech-genius-desktop/jamb-app/dist/Tech Genius JAMB Practice-1.1.0-setup.exe"
InstallDir "$LOCALAPPDATA\Programs\${PRODUCT}"
InstallDirRegKey HKCU "Software\Tech Genius\${PRODUCT}" "InstallDir"
RequestExecutionLevel user
Icon "${ICONFILE}"
BrandingText "Tech Genius"
SetCompressor /SOLID lzma

; ---- Modern UI ----
!define MUI_ABORTWARNING
!define MUI_ICON "${ICONFILE}"
!define MUI_UNICON "${ICONFILE}"
!define MUI_FINISHPAGE_RUN "$INSTDIR\${EXE}"
!define MUI_FINISHPAGE_RUN_TEXT "Run ${PRODUCT}"
!define MUI_FINISHPAGE_NOAUTOCLOSE

!insertmacro MUI_PAGE_WELCOME
!insertmacro MUI_PAGE_DIRECTORY
!insertmacro MUI_PAGE_INSTFILES
!insertmacro MUI_PAGE_FINISH
!insertmacro MUI_UNPAGE_CONFIRM
!insertmacro MUI_UNPAGE_INSTFILES
!insertmacro MUI_LANGUAGE "English"

Section "Install" SecInstall
  SetOutPath "$INSTDIR"
  ; Copy the whole unpacked app (exe, resources, dlls, locales)
  File /r "${SRCDIR}\*.*"

  ; Uninstaller
  WriteUninstaller "$INSTDIR\Uninstall ${PRODUCT}.exe"

  ; Shortcuts
  CreateDirectory "$SMPROGRAMS\${PRODUCT}"
  CreateShortcut "$SMPROGRAMS\${PRODUCT}\${PRODUCT}.lnk" "$INSTDIR\${EXE}" "" "$INSTDIR\${EXE}" 0
  CreateShortcut "$SMPROGRAMS\${PRODUCT}\Uninstall ${PRODUCT}.lnk" "$INSTDIR\Uninstall ${PRODUCT}.exe"
  CreateShortcut "$DESKTOP\${PRODUCT}.lnk" "$INSTDIR\${EXE}" "" "$INSTDIR\${EXE}" 0

  ; Remember install dir
  WriteRegStr HKCU "Software\Tech Genius\${PRODUCT}" "InstallDir" "$INSTDIR"

  ; Add/Remove Programs entry
  WriteRegStr HKCU "Software\Microsoft\Windows\CurrentVersion\Uninstall\${PRODUCT}" "DisplayName" "${PRODUCT}"
  WriteRegStr HKCU "Software\Microsoft\Windows\CurrentVersion\Uninstall\${PRODUCT}" "DisplayVersion" "${VERSION}"
  WriteRegStr HKCU "Software\Microsoft\Windows\CurrentVersion\Uninstall\${PRODUCT}" "Publisher" "Tech Genius"
  WriteRegStr HKCU "Software\Microsoft\Windows\CurrentVersion\Uninstall\${PRODUCT}" "DisplayIcon" "$INSTDIR\${EXE}"
  WriteRegStr HKCU "Software\Microsoft\Windows\CurrentVersion\Uninstall\${PRODUCT}" "UninstallString" "$INSTDIR\Uninstall ${PRODUCT}.exe"
  WriteRegDWORD HKCU "Software\Microsoft\Windows\CurrentVersion\Uninstall\${PRODUCT}" "NoModify" 1
  WriteRegDWORD HKCU "Software\Microsoft\Windows\CurrentVersion\Uninstall\${PRODUCT}" "NoRepair" 1
SectionEnd

Section "Uninstall" SecUninstall
  Delete "$DESKTOP\${PRODUCT}.lnk"
  Delete "$SMPROGRAMS\${PRODUCT}\${PRODUCT}.lnk"
  Delete "$SMPROGRAMS\${PRODUCT}\Uninstall ${PRODUCT}.lnk"
  RMDir "$SMPROGRAMS\${PRODUCT}"
  DeleteRegKey HKCU "Software\Microsoft\Windows\CurrentVersion\Uninstall\${PRODUCT}"
  DeleteRegKey HKCU "Software\Tech Genius\${PRODUCT}"
  ; Delete the uninstaller itself (NSIS opens it with delete sharing, so this works)
  Delete "$INSTDIR\Uninstall ${PRODUCT}.exe"
  RMDir /r "$INSTDIR"
SectionEnd

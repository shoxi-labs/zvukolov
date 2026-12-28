; Pokreće ga izrada.sh: SRC je mapa s programom i mapom ffmpeg, a VERSION broj verzije.
Unicode true
!include MUI2.nsh
!include LogicLib.nsh
!include FileFunc.nsh
!ifndef VERSION
  !error "makensis -DVERSION=... -DSRC=..."
!endif
!define UNKEY "Software\Microsoft\Windows\CurrentVersion\Uninstall\Zvukolov"
Name "Zvukolov"
OutFile "Zvukolov-Setup.exe"
RequestExecutionLevel user
InstallDir "$LOCALAPPDATA\Programs\Zvukolov"
SetCompressor /SOLID lzma
BrandingText "Shoxi Labs"
ManifestDPIAware true
VIProductVersion ${VERSION}.0.0
VIAddVersionKey ProductName "Zvukolov"
VIAddVersionKey CompanyName "Shoxi Labs"
VIAddVersionKey LegalCopyright "© 2026 Shoxi Labs"
VIAddVersionKey FileDescription "Zvukolov Setup"
VIAddVersionKey FileVersion "${VERSION}"
VIAddVersionKey ProductVersion "${VERSION}"

!define MUI_ICON "zvukolov.ico"
!define MUI_UNICON "zvukolov.ico"
!define MUI_ABORTWARNING
!define MUI_WELCOMEFINISHPAGE_BITMAP "side.bmp"
!define MUI_WELCOMEFINISHPAGE_BITMAP_STRETCH FitControl
!define MUI_UNWELCOMEFINISHPAGE_BITMAP "side.bmp"
!define MUI_WELCOMEPAGE_TITLE "Zvukolov ${VERSION}"
!define MUI_WELCOMEPAGE_TEXT "$(Welcome)"
!define MUI_PAGE_CUSTOMFUNCTION_SHOW ShowLanguages
!insertmacro MUI_PAGE_WELCOME
!insertmacro MUI_PAGE_INSTFILES
!define MUI_FINISHPAGE_RUN "$INSTDIR\Zvukolov.exe"
!insertmacro MUI_PAGE_FINISH
!insertmacro MUI_UNPAGE_CONFIRM
!insertmacro MUI_UNPAGE_INSTFILES
!insertmacro MUI_LANGUAGE "English"
!insertmacro MUI_LANGUAGE "Croatian"

LangString Welcome ${LANG_CROATIAN} "Zvukolov izvlači zvuk iz videa i učitava ga u Soniox.$\r$\n$\r$\nInstalira se samo za tebe i ne treba administratorsku lozinku. Ikona će biti na radnoj površini i u izborniku Start.$\r$\n$\r$\nZvukolov je besplatan. Koristiš ga na vlastitu odgovornost. Nije službeni proizvod tvrtke Soniox. Sadrži FFmpeg pod licencom LGPL."
LangString Welcome ${LANG_ENGLISH} "Zvukolov extracts the sound from a video and uploads it to Soniox.$\r$\n$\r$\nIt is installed only for you and needs no administrator password. The icon will be on the desktop and in the Start menu.$\r$\n$\r$\nZvukolov is free. You use it at your own risk. It is not an official Soniox product. It contains FFmpeg under the LGPL licence."
LangString Running ${LANG_CROATIAN} "Zvukolov je otvoren. Zatvori ga, pa klikni Retry."
LangString Running ${LANG_ENGLISH} "Zvukolov is open. Close it, then click Retry."

!macro WaitClosed
  ${If} ${FileExists} "$INSTDIR\Zvukolov.exe"
    again:
    ClearErrors
    FileOpen $0 "$INSTDIR\Zvukolov.exe" a ; fails while the program runs
    ${If} ${Errors}
      MessageBox MB_RETRYCANCEL|MB_ICONEXCLAMATION "$(Running)" /SD IDCANCEL IDRETRY again
      Abort
    ${EndIf}
    FileClose $0
  ${EndIf}
!macroend

; Croatian also when only the region of Windows is Croatian, Bosnian or Serbian, as in the program itself.
!macro PickLanguage
  StrCpy $LANGUAGE ${LANG_ENGLISH}
  ReadRegStr $0 HKCU "Control Panel\International" "LocaleName"
  StrCpy $0 $0 2
  System::Call 'kernel32::GetUserDefaultUILanguage() i.r1'
  IntOp $1 $1 & 0x3FF
  ${If} $0 == "hr"
  ${OrIf} $0 == "bs"
  ${OrIf} $0 == "sr"
  ${OrIf} $1 = 26
    StrCpy $LANGUAGE ${LANG_CROATIAN}
  ${EndIf}
!macroend

Function .onInit
  !insertmacro PickLanguage
  ; The link on the first page starts the installer again with /LANG.
  ${GetParameters} $0
  ClearErrors
  ${GetOptions} $0 "/LANG=" $1
  ${IfNot} ${Errors}
    ${If} $1 == "hr"
      StrCpy $LANGUAGE ${LANG_CROATIAN}
    ${ElseIf} $1 == "en"
      StrCpy $LANGUAGE ${LANG_ENGLISH}
    ${EndIf}
  ${EndIf}
FunctionEnd
Function un.onInit
  !insertmacro PickLanguage
  ReadRegStr $0 HKCU "${UNKEY}" "SetupLanguage"
  ${If} $0 == "hr"
    StrCpy $LANGUAGE ${LANG_CROATIAN}
  ${ElseIf} $0 == "en"
    StrCpy $LANGUAGE ${LANG_ENGLISH}
  ${EndIf}
FunctionEnd

; HR / EN at the bottom of the first page: the current one is plain text and the other one is a link.
Function ShowLanguages
  ${If} $LANGUAGE == ${LANG_CROATIAN}
    ${NSD_CreateLabel} 120u 177u 22u 12u "HR  /"
    Pop $0
    ${NSD_CreateLink} 143u 177u 60u 12u "English"
  ${Else}
    ${NSD_CreateLabel} 120u 177u 22u 12u "EN  /"
    Pop $0
    ${NSD_CreateLink} 143u 177u 60u 12u "Hrvatski"
  ${EndIf}
  Pop $1
  SetCtlColors $0 "" "${MUI_BGCOLOR}"
  SetCtlColors $1 "0000EE" "${MUI_BGCOLOR}"
  ${NSD_OnClick} $1 OtherLanguage
FunctionEnd

Function OtherLanguage
  Pop $0
  ${If} $LANGUAGE == ${LANG_CROATIAN}
    Exec '"$EXEPATH" /LANG=en'
  ${Else}
    Exec '"$EXEPATH" /LANG=hr'
  ${EndIf}
  Quit
FunctionEnd

Section
  !insertmacro WaitClosed
  SetOutPath "$INSTDIR"
  File "${SRC}/Zvukolov.exe"
  File "${SRC}/Zvukolov.exe.config"
  File "${SRC}/README.txt"
  SetOutPath "$INSTDIR\ffmpeg"
  File "${SRC}/ffmpeg/*.*"
  SetOutPath "$INSTDIR"
  CreateShortcut "$DESKTOP\Zvukolov.lnk" "$INSTDIR\Zvukolov.exe"
  CreateShortcut "$SMPROGRAMS\Zvukolov.lnk" "$INSTDIR\Zvukolov.exe"
  WriteUninstaller "$INSTDIR\Uninstall.exe"
  WriteRegStr HKCU "${UNKEY}" "DisplayName" "Zvukolov"
  WriteRegStr HKCU "${UNKEY}" "DisplayVersion" "${VERSION}"
  WriteRegStr HKCU "${UNKEY}" "Publisher" "Shoxi Labs"
  WriteRegStr HKCU "${UNKEY}" "URLInfoAbout" "https://shoxi-labs.github.io/zvukolov/"
  WriteRegStr HKCU "${UNKEY}" "DisplayIcon" "$INSTDIR\Zvukolov.exe"
  WriteRegStr HKCU "${UNKEY}" "InstallLocation" "$INSTDIR"
  WriteRegStr HKCU "${UNKEY}" "UninstallString" '"$INSTDIR\Uninstall.exe"'
  WriteRegStr HKCU "${UNKEY}" "QuietUninstallString" '"$INSTDIR\Uninstall.exe" /S'
  WriteRegDWORD HKCU "${UNKEY}" "NoModify" 1
  WriteRegDWORD HKCU "${UNKEY}" "NoRepair" 1
  StrCpy $1 "en"
  ${If} $LANGUAGE == ${LANG_CROATIAN}
    StrCpy $1 "hr"
  ${EndIf}
  WriteRegStr HKCU "${UNKEY}" "SetupLanguage" $1
  ; A first installation starts the program in the same language. The lines are read by MainWindow.LoadChoice.
  ${IfNot} ${FileExists} "$APPDATA\Zvukolov\nacin.txt"
    CreateDirectory "$APPDATA\Zvukolov"
    FileOpen $0 "$APPDATA\Zvukolov\nacin.txt" w
    FileWrite $0 "Translator$\r$\n$\r$\n$1$\r$\n"
    FileClose $0
  ${EndIf}
  SectionGetSize 0 $0
  WriteRegDWORD HKCU "${UNKEY}" "EstimatedSize" $0
SectionEnd

; Removes only what was installed; the MP3 files in Music stay.
Section Uninstall
  !insertmacro WaitClosed
  Delete "$INSTDIR\Zvukolov.exe"
  Delete "$INSTDIR\Zvukolov.exe.config"
  Delete "$INSTDIR\README.txt"
  !include "list.nsh"
  RMDir "$INSTDIR\ffmpeg"
  Delete "$INSTDIR\Uninstall.exe"
  RMDir "$INSTDIR"
  Delete "$DESKTOP\Zvukolov.lnk"
  Delete "$SMPROGRAMS\Zvukolov.lnk"
  Delete "$APPDATA\Zvukolov\nacin.txt"
  RMDir "$APPDATA\Zvukolov"
  DeleteRegKey HKCU "${UNKEY}"
SectionEnd

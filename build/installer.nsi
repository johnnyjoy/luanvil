# The Windows installer, for winget and for a double click: for one player, without administrator's rights.
# Worlds and settings are in %APPDATA%\Minetest, as with Luanti's own .exe: nothing here touches them.
# build/windows gives RELEASE, FILES (the folder to pack) and OUT (the file to make).
Target amd64-unicode # Ubuntu's NSIS has it, others may not; a 32-bit one doesn't run under a 64-bit Wine
!include MUI2.nsh
!include FileFunc.nsh

Name "Luanvil"
OutFile "${OUT}"
RequestExecutionLevel user
SetCompressor /SOLID lzma
!define PROGRAM "$INSTDIR\bin\luanti.exe"
!define SHORTCUT "$SMPROGRAMS\Luanti (Luanvil).lnk"
!define KEY "Software\Microsoft\Windows\CurrentVersion\Uninstall\Luanvil"

!define MUI_ICON "${FILES}\luanti-icon.ico"
!define MUI_FINISHPAGE_RUN "${PROGRAM}"
!insertmacro MUI_PAGE_INSTFILES
!insertmacro MUI_PAGE_FINISH
!insertmacro MUI_UNPAGE_CONFIRM
!insertmacro MUI_UNPAGE_INSTFILES
!insertmacro MUI_LANGUAGE "English"

# Always this folder, whatever the command line says: it is deleted whole, before an upgrade too.
!macro clear
	StrCpy $INSTDIR "$LOCALAPPDATA\Programs\Luanvil"
	SetOutPath "$TEMP" # a folder somebody is in can't be deleted
	Delete "${PROGRAM}"
	${If} ${FileExists} "${PROGRAM}"
		MessageBox MB_ICONSTOP "Luanti is running. Close it and try again." /SD IDOK
		SetErrorLevel 2
		Quit
	${EndIf}
	RMDir /r "$INSTDIR"
!macroend

Section
	!insertmacro clear
	SetOutPath "$INSTDIR"
	File /r "${FILES}\*.*"
	WriteUninstaller "$INSTDIR\uninstall.exe"
	SetOutPath "$INSTDIR\bin" # where the shortcut starts the program
	CreateShortcut "${SHORTCUT}" "${PROGRAM}"
	WriteRegStr HKCU "${KEY}" DisplayName "Luanvil"
	WriteRegStr HKCU "${KEY}" DisplayVersion "${RELEASE}"
	WriteRegStr HKCU "${KEY}" Publisher "Luanvil"
	WriteRegStr HKCU "${KEY}" URLInfoAbout "https://github.com/johnnyjoy/luanvil"
	WriteRegStr HKCU "${KEY}" DisplayIcon "${PROGRAM}"
	WriteRegStr HKCU "${KEY}" InstallLocation "$INSTDIR"
	WriteRegStr HKCU "${KEY}" UninstallString '"$INSTDIR\uninstall.exe"'
	WriteRegStr HKCU "${KEY}" QuietUninstallString '"$INSTDIR\uninstall.exe" /S'
	WriteRegDWORD HKCU "${KEY}" NoModify 1
	WriteRegDWORD HKCU "${KEY}" NoRepair 1
	${GetSize} "$INSTDIR" "/S=0K" $0 $1 $2
	WriteRegDWORD HKCU "${KEY}" EstimatedSize $0
SectionEnd

Section Uninstall
	!insertmacro clear
	Delete "${SHORTCUT}"
	DeleteRegKey HKCU "${KEY}"
SectionEnd

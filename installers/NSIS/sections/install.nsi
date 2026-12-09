Section /o "Fluxer Stable" InstallStable

	SetOutPath "$INSTDIR\Stable"
	File "/oname=influx.exe" "${BINARIES_ROOT}\influx-stable.exe"
	File "${BINARIES_ROOT}\influx_launcher.dll"

	WriteRegStr HKCU "Software\influx Launcher\Stable" "" "$INSTDIR\Stable"

	WriteRegStr HKCU "Software\Microsoft\Windows\CurrentVersion\Uninstall\influx" "DisplayName" "influx"
	WriteRegStr HKCU "Software\Microsoft\Windows\CurrentVersion\Uninstall\influx" "HelpLink" "https://influx-mod.github.io"
	WriteRegStr HKCU "Software\Microsoft\Windows\CurrentVersion\Uninstall\influx" "InstallLocation" "$INSTDIR\Stable"
	WriteRegStr HKCU "Software\Microsoft\Windows\CurrentVersion\Uninstall\influx" "InstallSource" "https://influx-mod.github.io"
	WriteRegStr HKCU "Software\Microsoft\Windows\CurrentVersion\Uninstall\influx" "UninstallString" "$\"$INSTDIR\Uninstall influx.exe$\" /Stable"
	WriteRegStr HKCU "Software\Microsoft\Windows\CurrentVersion\Uninstall\influx" "QuietUninstallString" "$\"$INSTDIR\Uninstall influx.exe$\" /Stable /S"
	WriteRegStr HKCU "Software\Microsoft\Windows\CurrentVersion\Uninstall\influx" "DisplayIcon" "$INSTDIR\Stable\influx.exe"

	CreateDirectory "$SMPROGRAMS\influx"
	CreateShortCut "$SMPROGRAMS\influx\influx.lnk" "$INSTDIR\Stable\influx.exe" "" "$INSTDIR\Stable\influx.exe"

SectionEnd


Section /o "Fluxer PTB" InstallPTB

	SetOutPath "$INSTDIR\PTB"
	File "/oname=influx PTB.exe" "${BINARIES_ROOT}\influx-ptb.exe"
	File "${BINARIES_ROOT}\influx_launcher.dll"

	WriteRegStr HKCU "Software\influx Launcher\PTB" "" "$INSTDIR\PTB"

	WriteRegStr HKCU "Software\Microsoft\Windows\CurrentVersion\Uninstall\influx PTB" "DisplayName" "influx PTB"
	WriteRegStr HKCU "Software\Microsoft\Windows\CurrentVersion\Uninstall\influx PTB" "HelpLink" "https://influx-mod.github.io"
	WriteRegStr HKCU "Software\Microsoft\Windows\CurrentVersion\Uninstall\influx PTB" "InstallSource" "https://influx-mod.github.io"
	WriteRegStr HKCU "Software\Microsoft\Windows\CurrentVersion\Uninstall\influx PTB" "InstallLocation" "$INSTDIR\PTB"
	WriteRegStr HKCU "Software\Microsoft\Windows\CurrentVersion\Uninstall\influx PTB" "UninstallString" "$\"$INSTDIR\Uninstall influx.exe$\" /PTB"
	WriteRegStr HKCU "Software\Microsoft\Windows\CurrentVersion\Uninstall\influx PTB" "QuietUninstallString" "$\"$INSTDIR\Uninstall influx.exe$\" /PTB /S"
	WriteRegStr HKCU "Software\Microsoft\Windows\CurrentVersion\Uninstall\influx PTB" "DisplayIcon" "$INSTDIR\PTB\influx PTB.exe"

	CreateDirectory "$SMPROGRAMS\influx"
	CreateShortCut "$SMPROGRAMS\influx\influx PTB.lnk" "$INSTDIR\PTB\influx PTB.exe" "" "$INSTDIR\PTB\influx PTB.exe"

SectionEnd


Section /o "Fluxer Canary" InstallCanary

	SetOutPath "$INSTDIR\Canary"
	File "/oname=influx Canary.exe" "${BINARIES_ROOT}\influx-canary.exe"
	File "${BINARIES_ROOT}\influx_launcher.dll"

	WriteRegStr HKCU "Software\influx Launcher\Canary" "" "$INSTDIR\Canary"

	WriteRegStr HKCU "Software\Microsoft\Windows\CurrentVersion\Uninstall\influx Canary" "DisplayName" "influx Canary"
	WriteRegStr HKCU "Software\Microsoft\Windows\CurrentVersion\Uninstall\influx Canary" "HelpLink" "https://influx-mod.github.io"
	WriteRegStr HKCU "Software\Microsoft\Windows\CurrentVersion\Uninstall\influx Canary" "InstallSource" "https://influx-mod.github.io"
	WriteRegStr HKCU "Software\Microsoft\Windows\CurrentVersion\Uninstall\influx Canary" "InstallLocation" "$INSTDIR\Canary"
	WriteRegStr HKCU "Software\Microsoft\Windows\CurrentVersion\Uninstall\influx Canary" "UninstallString" "$\"$INSTDIR\Uninstall influx.exe$\" /Canary"
	WriteRegStr HKCU "Software\Microsoft\Windows\CurrentVersion\Uninstall\influx Canary" "QuietUninstallString" "$\"$INSTDIR\Uninstall influx.exe$\" /Canary /S"
	WriteRegStr HKCU "Software\Microsoft\Windows\CurrentVersion\Uninstall\influx Canary" "DisplayIcon" "$INSTDIR\Canary\influx Canary.exe"

	CreateDirectory "$SMPROGRAMS\influx"
	CreateShortCut "$SMPROGRAMS\influx\influx Canary.lnk" "$INSTDIR\Canary\influx Canary.exe" "" "$INSTDIR\Canary\influx Canary.exe"

SectionEnd

Function .onInstSuccess

	WriteUninstaller "$INSTDIR\Uninstall influx.exe"

	CreateDirectory "$SMPROGRAMS\influx"

FunctionEnd

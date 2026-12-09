Section /o "un.Stable" UninstallStable

  Delete "$INSTDIR\Stable\influx.exe"
  Delete "$INSTDIR\Stable\influx_launcher.dll"
  RMDir "$INSTDIR\Stable"

  Delete "$SMPROGRAMS\influx\influx.lnk"

  DeleteRegKey HKCU "Software\influx Launcher\Stable"

	DeleteRegKey HKCU "Software\Microsoft\Windows\CurrentVersion\Uninstall\influx"

SectionEnd


Section /o "un.PTB" UninstallPTB

  Delete "$INSTDIR\PTB\influx PTB.exe"
  Delete "$INSTDIR\PTB\influx_launcher.dll"
  RMDir "$INSTDIR\PTB"

  Delete "$SMPROGRAMS\influx\influx PTB.lnk"

  DeleteRegKey HKCU "Software\influx Launcher\PTB"

	DeleteRegKey HKCU "Software\Microsoft\Windows\CurrentVersion\Uninstall\influx PTB"

SectionEnd


Section /o "un.Canary" UninstallCanary

  Delete "$INSTDIR\Canary\influx Canary.exe"
  Delete "$INSTDIR\Canary\influx_launcher.dll"
  RMDir "$INSTDIR\Canary"

  Delete "$SMPROGRAMS\influx\influx Canary.lnk"

  DeleteRegKey HKCU "Software\influx Launcher\Canary"
  
	DeleteRegKey HKCU "Software\Microsoft\Windows\CurrentVersion\Uninstall\influx Canary"

SectionEnd

# If Canary, PTB, and Stable are all uninstalled, remove the cache folder and uninstaller
Function un.onUninstSuccess
  IfFileExists "$INSTDIR\Canary" EndFunc 0
  IfFileExists "$INSTDIR\PTB" EndFunc 0
  IfFileExists "$INSTDIR\Stable" EndFunc 0

  RMDir /r "$INSTDIR\cache"
  Delete "$INSTDIR\Uninstall influx.exe"
  RMDir "$INSTDIR"

  DeleteRegKey HKCU "Software\influx Launcher"

  IfFileExists "$SMPROGRAMS\influx\influx.lnk" EndFunc 0
  IfFileExists "$SMPROGRAMS\influx\influx PTB.lnk" EndFunc 0
  IfFileExists "$SMPROGRAMS\influx\influx Canary.lnk" EndFunc 0

  RMDir "$SMPROGRAMS\influx"

  EndFunc:
FunctionEnd

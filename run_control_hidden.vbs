' Zapusk lokalnogo obrabotchika komand BEZ okna.
' Ves vyvod (stdout+stderr) idet v crash.log: inache pri padenii bota
' traceback teryaetsya nasovsem, a okno skryto i nikto ego ne uvidit.
' Vnimanie: "log" - zarezervirovannoe imya v VBScript (naturalnyy logarifm).
Set fso = CreateObject("Scripting.FileSystemObject")
Set sh = CreateObject("WScript.Shell")
here = fso.GetParentFolderName(WScript.ScriptFullName)
py = "C:\Users\o2385\AppData\Local\Microsoft\WindowsApps\PythonSoftwareFoundation.Python.3.12_qbz5n2kfra8p0\python.exe"
logfile = here & "\crash.log"
' Bez etogo Python pishet v pereadresovannyy potok v cp1251 i log nechitaem.
sh.Environment("PROCESS")("PYTHONIOENCODING") = "utf-8"
' Rotaciya: crash.log bolshe 5 MB -> crash.log.old (staryy .old zatiraetsya).
' Bez etogo log ros bez predela (u GoBid dorastal do 322 MB).
On Error Resume Next
If fso.FileExists(logfile) Then
  If fso.GetFile(logfile).Size > 5000000 Then
    If fso.FileExists(logfile & ".old") Then fso.DeleteFile logfile & ".old", True
    fso.MoveFile logfile, logfile & ".old"
  End If
End If
On Error Goto 0
' Metka starta - dobrovolnaya: poka staryy ekzemplyar zhiv, on derzhit
' crash.log i zapis syuda daet "otkazano v dostupe". Zapusk bota vazhnee metki.
On Error Resume Next
Set f = fso.OpenTextFile(logfile, 8, True)
f.WriteLine "=== START " & Now() & " ==="
f.Close
On Error Goto 0
sh.CurrentDirectory = here
sh.Run "cmd /c """"" & py & """ -u """ & here & "\control_daemon.py"" >> """ & logfile & """ 2>&1""", 0, False

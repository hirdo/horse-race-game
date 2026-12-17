' Chay run-server.cmd (cung thu muc) an cua so. Duoc goi boi shortcut trong thu muc Startup.
Set fso = CreateObject("Scripting.FileSystemObject")
dir = fso.GetParentFolderName(WScript.ScriptFullName)
CreateObject("WScript.Shell").Run """" & dir & "\run-server.cmd""", 0, False

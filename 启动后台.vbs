Set fso = CreateObject("Scripting.FileSystemObject")
dir = fso.GetParentFolderName(WScript.ScriptFullName)
Set sh = CreateObject("WScript.Shell")
For Each f In fso.GetFolder(dir).Files
  If LCase(fso.GetExtensionName(f.Name)) = "cmd" Then
    If InStr(fso.OpenTextFile(f.Path, 1).ReadAll, "val_shop_fetcher.py") > 0 Then
      sh.Run "cmd /c """ & f.Path & """", 0, False
      WScript.Quit
    End If
  End If
Next

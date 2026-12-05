Option Explicit

Dim fso, repository, connection, records
Set fso = CreateObject("Scripting.FileSystemObject")
repository = fso.GetParentFolderName(fso.GetParentFolderName(WScript.ScriptFullName))
Set connection = CreateObject("ADODB.Connection")
connection.Open "Provider=Microsoft.Jet.OLEDB.4.0;Data Source=" & _
    fso.BuildPath(repository, "database\laravel-asp.mdb")

Set records = connection.Execute("SELECT COUNT(*) FROM [migrations]")
If records.Fields(0).Value <> 1 Then
    Err.Raise vbObjectError + 230, "fresh migration test", "Expected one migration"
End If
records.Close
Set records = connection.Execute("SELECT COUNT(*) FROM [users]")
If records.Fields(0).Value <> 0 Then
    Err.Raise vbObjectError + 231, "fresh migration test", "Old user data remains"
End If
records.Close

connection.Close
WScript.Echo "Fresh migration passed."

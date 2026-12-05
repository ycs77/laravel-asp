Option Explicit

Dim fso, repository, connection, records
Set fso = CreateObject("Scripting.FileSystemObject")
repository = fso.GetParentFolderName(fso.GetParentFolderName(WScript.ScriptFullName))
Set connection = CreateObject("ADODB.Connection")
connection.Open "Provider=Microsoft.Jet.OLEDB.4.0;Data Source=" & _
    fso.BuildPath(repository, "database\laravel-asp.mdb")

It "records one migration after a fresh run", GetRef("TestMigrationCount")
It "removes old user data", GetRef("TestUsersCleared")

connection.Close

Sub TestMigrationCount()
    Set records = connection.Execute("SELECT COUNT(*) FROM [migrations]")
    If records.Fields(0).Value <> 1 Then
        Err.Raise vbObjectError + 230, "fresh migration test", "Expected one migration"
    End If
    records.Close
End Sub

Sub TestUsersCleared()
    Set records = connection.Execute("SELECT COUNT(*) FROM [users]")
    If records.Fields(0).Value <> 0 Then
        Err.Raise vbObjectError + 231, "fresh migration test", "Old user data remains"
    End If
    records.Close
End Sub

Sub It(name, testCase)
    Call testCase()
    WScript.Echo "PASS: " & name
End Sub

Option Explicit

Dim fso, repository, databaseFile, connection, records
Set fso = CreateObject("Scripting.FileSystemObject")
repository = fso.GetParentFolderName(fso.GetParentFolderName(WScript.ScriptFullName))
databaseFile = fso.BuildPath(repository, "database\laravel-asp.mdb")

Set connection = CreateObject("ADODB.Connection")
connection.Open "Provider=Microsoft.Jet.OLEDB.4.0;Data Source=" & databaseFile

It "records the users migration once", GetRef("TestMigrationRecord")
It "seeds two users", GetRef("TestSeededUsers")

connection.Close

Sub TestMigrationRecord()
    Set records = connection.Execute("SELECT [migration], [batch] FROM [migrations]")
    If records.EOF Then Err.Raise vbObjectError + 210, "migration test", "Migration was not recorded"
    If records.Fields("migration").Value <> "0001_01_01_000000_create_users_table" Then
        Err.Raise vbObjectError + 211, "migration test", "Unexpected migration name"
    End If
    If records.Fields("batch").Value <> 1 Then
        Err.Raise vbObjectError + 212, "migration test", "Unexpected migration batch"
    End If
    records.MoveNext
    If Not records.EOF Then Err.Raise vbObjectError + 213, "migration test", "Migration ran more than once"
    records.Close
End Sub

Sub TestSeededUsers()
    Set records = connection.Execute("SELECT COUNT(*) FROM [users]")
    If records.Fields(0).Value <> 2 Then
        Err.Raise vbObjectError + 214, "migration test", "Expected two seeded users"
    End If
    records.Close
End Sub

Sub It(name, testCase)
    Call testCase()
    WScript.Echo "PASS: " & name
End Sub

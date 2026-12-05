Option Explicit

Dim fso, repository, databaseFile, connectionString, catalog
Dim connection, DB, query, values, rows, row
Set fso = CreateObject("Scripting.FileSystemObject")
repository = fso.GetParentFolderName(fso.GetParentFolderName(WScript.ScriptFullName))
databaseFile = fso.BuildPath(fso.GetSpecialFolder(2).Path, "laravel-asp-" & _
    fso.GetBaseName(fso.GetTempName()) & ".mdb")
connectionString = "Provider=Microsoft.Jet.OLEDB.4.0;Data Source=" & databaseFile
Set catalog = CreateObject("ADOX.Catalog")
catalog.Create connectionString & ";Jet OLEDB:Engine Type=5"
Set catalog = Nothing

Set connection = CreateObject("ADODB.Connection")
connection.Open connectionString
connection.Execute "CREATE TABLE notes (id COUNTER PRIMARY KEY, title TEXT(60))"
connection.Close

LoadAsp fso.BuildPath(repository, "framework\src\Database\DatabaseIdentifier.asp")
LoadAsp fso.BuildPath(repository, "framework\src\Database\DatabaseRow.asp")
LoadAsp fso.BuildPath(repository, "framework\src\Database\DatabaseQuery.asp")
LoadAsp fso.BuildPath(repository, "framework\src\Database\DatabaseFacade.asp")
Set DB = New DatabaseFacade
DB.Configure connectionString
Set query = DB.Table("notes")
Set values = CreateObject("Scripting.Dictionary")
values.Add "title", "Another table"

It "inserts and fetches a row", GetRef("TestInsertAndFetch")
It "finds a row by id", GetRef("TestFind")

Set row = Nothing
Set query = Nothing
Set DB = Nothing
fso.DeleteFile databaseFile

Sub TestInsertAndFetch()
    query.Insert values
    rows = query.Fetch()
    If UBound(rows) <> 0 Then Err.Raise vbObjectError + 201, "database test", "Unexpected row count"
    If rows(0).Item("title") <> "Another table" Then
        Err.Raise vbObjectError + 202, "database test", "Fetch returned the wrong data"
    End If
End Sub

Sub TestFind()
    Set row = query.Find(1)
    If row Is Nothing Then Err.Raise vbObjectError + 203, "database test", "Find returned no row"
    If row.Item("title") <> "Another table" Then
        Err.Raise vbObjectError + 204, "database test", "Find returned the wrong data"
    End If
End Sub

Sub It(name, testCase)
    Call testCase()
    WScript.Echo "PASS: " & name
End Sub

Sub LoadAsp(filePath)
    Dim stream, source
    Set stream = fso.OpenTextFile(filePath, 1)
    source = stream.ReadAll
    stream.Close
    ExecuteGlobal Replace(Replace(source, "<%", ""), "%>", "")
End Sub

Option Explicit

Dim fso, repository, databaseFile, connectionString, catalog, connection, Schema, table, records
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

LoadAsp fso.BuildPath(repository, "framework\src\Database\Schema\SchemaIdentifier.asp")
LoadAsp fso.BuildPath(repository, "framework\src\Database\Schema\SchemaBlueprint.asp")
LoadAsp fso.BuildPath(repository, "framework\src\Database\Schema\SchemaBuilder.asp")
Set Schema = New SchemaBuilder
Schema.Configure connection

It "creates and reads a table with typed columns", GetRef("TestCreateTable")
It "drops the table", GetRef("TestDropTable")

connection.Close
Set Schema = Nothing
fso.DeleteFile databaseFile

Sub TestCreateTable()
    Set table = Schema.Table("reports")
    table.Id
    table.StringColumn "title", 120
    table.IntegerColumn "views"
    Schema.Create table

    connection.Execute "INSERT INTO [reports] ([title], [views]) VALUES ('Example', 3)"
    Set records = connection.Execute("SELECT [id], [title], [views] FROM [reports]")
    If records.Fields("id").Value <> 1 Or records.Fields("title").Value <> "Example" Or _
        records.Fields("views").Value <> 3 Then
        Err.Raise vbObjectError + 220, "schema test", "Schema columns were not created"
    End If
    records.Close
End Sub

Sub TestDropTable()
    Schema.Drop "reports"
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

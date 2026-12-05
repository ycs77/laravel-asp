Option Explicit

Dim fso, repository, connection, Schema, table, records
Set fso = CreateObject("Scripting.FileSystemObject")
repository = fso.GetParentFolderName(fso.GetParentFolderName(WScript.ScriptFullName))
Set connection = CreateObject("ADODB.Connection")
connection.Open "Provider=Microsoft.Jet.OLEDB.4.0;Data Source=" & _
    fso.BuildPath(repository, "database\laravel-asp.mdb")

LoadAsp fso.BuildPath(repository, "framework\src\Database\Schema\SchemaIdentifier.asp")
LoadAsp fso.BuildPath(repository, "framework\src\Database\Schema\SchemaBlueprint.asp")
LoadAsp fso.BuildPath(repository, "framework\src\Database\Schema\SchemaBuilder.asp")
Set Schema = New SchemaBuilder
Schema.Configure connection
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
Schema.Drop "reports"
connection.Close
WScript.Echo "Schema builder passed."

Sub LoadAsp(filePath)
    Dim stream, source
    Set stream = fso.OpenTextFile(filePath, 1)
    source = stream.ReadAll
    stream.Close
    ExecuteGlobal Replace(Replace(source, "<%", ""), "%>", "")
End Sub

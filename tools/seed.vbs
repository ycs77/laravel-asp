Option Explicit

Dim fso, repository, databaseFile, connectionString
Dim catalog, connection, DB, seeder
Set fso = CreateObject("Scripting.FileSystemObject")
repository = fso.GetParentFolderName(fso.GetParentFolderName(WScript.ScriptFullName))
databaseFile = fso.BuildPath(repository, "database\laravel-asp.mdb")
connectionString = "Provider=Microsoft.Jet.OLEDB.4.0;Data Source=" & databaseFile

If fso.FileExists(databaseFile) Then
    WScript.Echo "Database already exists: " & databaseFile
    WScript.Quit 0
End If

Set catalog = CreateObject("ADOX.Catalog")
catalog.Create connectionString & ";Jet OLEDB:Engine Type=5"
Set catalog = Nothing

Set connection = CreateObject("ADODB.Connection")
connection.Open connectionString
connection.Execute "CREATE TABLE users (id COUNTER PRIMARY KEY, name TEXT(60), email TEXT(120))"
connection.Close

LoadAsp fso.BuildPath(repository, "framework\src\Database.asp")
LoadAsp fso.BuildPath(repository, "database\seeders\DatabaseSeeder.asp")
Set DB = New DatabaseFacade
DB.Configure connectionString
Set seeder = New DatabaseSeeder
seeder.Run
WScript.Echo "Seeded demo users: " & databaseFile

Sub LoadAsp(filePath)
    Dim stream, source
    Set stream = fso.OpenTextFile(filePath, 1)
    source = stream.ReadAll
    stream.Close
    source = Replace(Replace(source, "<%", ""), "%>", "")
    ExecuteGlobal source
End Sub

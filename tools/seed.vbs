Option Explicit

Dim fso, repository, dataDirectory, databaseFile, connectionString
Dim catalog, connection, DB, seeder
Set fso = CreateObject("Scripting.FileSystemObject")
repository = fso.GetParentFolderName(fso.GetParentFolderName(WScript.ScriptFullName))
dataDirectory = fso.BuildPath(repository, "database\data")
databaseFile = fso.BuildPath(dataDirectory, "laravel-asp.mdb")
connectionString = "Provider=Microsoft.Jet.OLEDB.4.0;Data Source=" & databaseFile

If Not fso.FolderExists(dataDirectory) Then fso.CreateFolder dataDirectory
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

LoadAsp fso.BuildPath(repository, "framework\Database.asp")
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

Option Explicit

Dim fso, repository, DB, Route, View, HttpResponse
Set fso = CreateObject("Scripting.FileSystemObject")
repository = fso.GetParentFolderName(WScript.ScriptFullName)

If WScript.Arguments.Count = 0 Then
    ListCommands
    WScript.Quit 0
End If

Select Case LCase(WScript.Arguments(0))
    Case "list"
        RequireArgumentCount 1
        ListCommands
    Case "route:list"
        RequireArgumentCount 1
        ListRoutes
    Case "db:setup"
        RequireArgumentCount 1
        SetupDatabase
    Case "make:controller"
        RequireArgumentCount 2
        MakeController WScript.Arguments(1)
    Case Else
        WScript.Echo "Unknown command: " & WScript.Arguments(0)
        ListCommands
        WScript.Quit 1
End Select

Sub RequireArgumentCount(expected)
    If WScript.Arguments.Count <> expected Then
        WScript.Echo "Invalid arguments."
        ListCommands
        WScript.Quit 1
    End If
End Sub

Sub ListCommands()
    WScript.Echo "Laravel ASP commands:"
    WScript.Echo "  list                            Show available commands"
    WScript.Echo "  route:list                      Show registered routes"
    WScript.Echo "  db:setup                        Create and seed the demo database"
    WScript.Echo "  make:controller NameController  Create a controller"
End Sub

Sub ListRoutes()
    Dim entries, entry
    LoadAsp fso.BuildPath(repository, "framework\src\Routing.asp")
    LoadAsp fso.BuildPath(repository, "app\Models\User.asp")
    LoadControllers fso.GetFolder(fso.BuildPath(repository, "app\Http\Controllers"))
    LoadAsp fso.BuildPath(repository, "app\Http\Middleware\Authenticate.asp")
    Set Route = New RouteRegistry
    LoadAsp fso.BuildPath(repository, "routes\web.asp")
    LoadAsp fso.BuildPath(repository, "routes\api.asp")
    entries = Route.All()
    For Each entry In entries
        WScript.Echo entry.Method & " " & entry.Path & " " & _
            TypeName(entry.Controller) & "@" & entry.Action
    Next
End Sub

Sub LoadControllers(folder)
    Dim file, child
    For Each file In folder.Files
        If LCase(fso.GetExtensionName(file.Name)) = "asp" Then LoadAsp file.Path
    Next
    For Each child In folder.SubFolders
        LoadControllers child
    Next
End Sub

Sub SetupDatabase()
    Dim databaseFile, connectionString, catalog, connection, seeder
    databaseFile = fso.BuildPath(repository, "database\laravel-asp.mdb")
    connectionString = "Provider=Microsoft.Jet.OLEDB.4.0;Data Source=" & databaseFile

    If fso.FileExists(databaseFile) Then
        WScript.Echo "Database already exists: " & databaseFile
        Exit Sub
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
End Sub

Sub MakeController(name)
    Dim pattern, filePath, stream
    Set pattern = New RegExp
    pattern.Pattern = "^[A-Za-z][A-Za-z0-9]*Controller$"
    If Not pattern.Test(name) Then
        WScript.Echo "Use a name such as ReportController (letters and digits only)."
        WScript.Quit 1
    End If

    filePath = fso.BuildPath(repository, "app\Http\Controllers\" & name & ".asp")
    If fso.FileExists(filePath) Then
        WScript.Echo "Controller already exists: " & filePath
        WScript.Quit 1
    End If

    Set stream = fso.CreateTextFile(filePath, False)
    stream.WriteLine "<%"
    stream.WriteLine "Class " & name
    stream.WriteLine "    Public Function Handle(action, request)"
    stream.WriteLine "        Select Case action"
    stream.WriteLine "            Case ""Index"": Set Handle = Index(request)"
    stream.WriteLine "            Case Else: Err.Raise vbObjectError + 102, """ & name & """, ""Unknown action"""
    stream.WriteLine "        End Select"
    stream.WriteLine "    End Function"
    stream.WriteLine ""
    stream.WriteLine "    Public Function Index(request)"
    stream.WriteLine "        Set Index = HttpResponse.NotFound()"
    stream.WriteLine "    End Function"
    stream.WriteLine "End Class"
    stream.WriteLine "%>"
    stream.Close
    WScript.Echo "Created controller: " & filePath
    WScript.Echo "Include it in public/index.asp and register a route in routes/."
End Sub

Sub LoadAsp(filePath)
    Dim stream, source
    Set stream = fso.OpenTextFile(filePath, 1)
    source = stream.ReadAll
    stream.Close
    ExecuteGlobal Replace(Replace(source, "<%", ""), "%>", "")
End Sub

Option Explicit

Dim fso, repository, DB, Route, View, HttpResponse, Migration, Schema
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
    Case "db:create"
        RequireArgumentCount 1
        CreateDatabase
    Case "migrate"
        RequireArgumentCount 1
        Migrate
    Case "migrate:fresh"
        RequireArgumentCount 1
        FreshMigrate
    Case "db:seed"
        RequireArgumentCount 1
        SeedDatabase
    Case "make:migration"
        RequireArgumentCount 2
        MakeMigration WScript.Arguments(1)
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
    WScript.Echo "  db:create                       Create the database file"
    WScript.Echo "  migrate                         Run pending migrations"
    WScript.Echo "  migrate:fresh                   Recreate the database and run migrations"
    WScript.Echo "  db:seed                         Seed the demo users"
    WScript.Echo "  make:migration name             Create a migration"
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

Sub CreateDatabase()
    Dim databaseFile, connectionString, catalog
    databaseFile = fso.BuildPath(repository, "database\laravel-asp.mdb")
    connectionString = "Provider=Microsoft.Jet.OLEDB.4.0;Data Source=" & databaseFile

    If fso.FileExists(databaseFile) Then
        WScript.Echo "Database already exists: " & databaseFile
        Exit Sub
    End If

    Set catalog = CreateObject("ADOX.Catalog")
    catalog.Create connectionString & ";Jet OLEDB:Engine Type=5"
    Set catalog = Nothing
    WScript.Echo "Created database: " & databaseFile
End Sub

Sub FreshMigrate()
    Dim databaseFile
    databaseFile = fso.BuildPath(repository, "database\laravel-asp.mdb")
    If fso.FileExists(databaseFile) Then fso.DeleteFile databaseFile
    CreateDatabase
    Migrate
End Sub

Function DatabaseConnectionString()
    Dim databaseFile
    databaseFile = fso.BuildPath(repository, "database\laravel-asp.mdb")
    If Not fso.FileExists(databaseFile) Then
        WScript.Echo "Database does not exist. Run artisan db:create first."
        WScript.Quit 1
    End If
    DatabaseConnectionString = "Provider=Microsoft.Jet.OLEDB.4.0;Data Source=" & databaseFile
End Function

Sub SeedDatabase()
    Dim seeder
    LoadAsp fso.BuildPath(repository, "framework\src\Database.asp")
    LoadAsp fso.BuildPath(repository, "database\seeders\DatabaseSeeder.asp")
    Set DB = New DatabaseFacade
    DB.Configure DatabaseConnectionString()
    Set seeder = New DatabaseSeeder
    seeder.Run
    WScript.Echo "Seeded demo users."
End Sub

Sub Migrate()
    Dim connection, applied, records, files, filePath, name, batch, ran
    Set connection = CreateObject("ADODB.Connection")
    connection.Open DatabaseConnectionString()
    EnsureMigrationsTable connection
    LoadAsp fso.BuildPath(repository, "framework\src\Schema.asp")
    Set Schema = New SchemaBuilder
    Schema.Configure connection

    Set applied = CreateObject("Scripting.Dictionary")
    applied.CompareMode = 1
    Set records = connection.Execute("SELECT [migration] FROM [migrations]")
    Do Until records.EOF
        applied.Item(CStr(records.Fields(0).Value)) = True
        records.MoveNext
    Loop
    records.Close

    Set records = connection.Execute("SELECT MAX([batch]) FROM [migrations]")
    If IsNull(records.Fields(0).Value) Then
        batch = 1
    Else
        batch = CLng(records.Fields(0).Value) + 1
    End If
    records.Close

    files = MigrationFiles()
    ran = 0
    For Each filePath In files
        name = fso.GetBaseName(filePath)
        If Not applied.Exists(name) Then
            Set Migration = Nothing
            LoadAsp filePath
            If Migration Is Nothing Then
                Err.Raise vbObjectError + 301, "migrate", "Migration not registered: " & name
            End If
            Migration.Up connection

            Set records = CreateObject("ADODB.Recordset")
            records.Open "SELECT * FROM [migrations] WHERE 1 = 0", connection, 1, 3, 1
            records.AddNew
            records.Fields("migration").Value = name
            records.Fields("batch").Value = batch
            records.Update
            records.Close
            WScript.Echo "Migrated: " & name
            ran = ran + 1
        End If
    Next
    If ran = 0 Then WScript.Echo "Nothing to migrate."
    connection.Close
End Sub

Sub EnsureMigrationsTable(connection)
    Dim tables, exists
    exists = False
    Set tables = connection.OpenSchema(20)
    Do Until tables.EOF
        If LCase(CStr(tables.Fields("TABLE_NAME").Value)) = "migrations" Then
            exists = True
            Exit Do
        End If
        tables.MoveNext
    Loop
    tables.Close
    If Not exists Then
        connection.Execute "CREATE TABLE [migrations] " & _
            "([id] COUNTER PRIMARY KEY, [migration] TEXT(255), [batch] LONG)"
    End If
End Sub

Function MigrationFiles()
    Dim files(), count, file, folder, i, j, current
    count = 0
    Set folder = fso.GetFolder(fso.BuildPath(repository, "database\migrations"))
    For Each file In folder.Files
        If LCase(fso.GetExtensionName(file.Name)) = "asp" Then
            If count = 0 Then
                ReDim files(0)
            Else
                ReDim Preserve files(count)
            End If
            files(count) = file.Path
            count = count + 1
        End If
    Next

    For i = 1 To count - 1
        current = files(i)
        j = i - 1
        Do While j >= 0
            If StrComp(fso.GetFileName(files(j)), fso.GetFileName(current), 1) <= 0 Then Exit Do
            files(j + 1) = files(j)
            j = j - 1
        Loop
        files(j + 1) = current
    Next

    If count = 0 Then
        MigrationFiles = Array()
    Else
        MigrationFiles = files
    End If
End Function

Sub MakeMigration(name)
    Dim pattern, className, part, timestamp, currentTime, filePath, stream, tableName, file
    Set pattern = New RegExp
    pattern.Pattern = "^[a-z][a-z0-9]*(_[a-z0-9]+)*$"
    If Not pattern.Test(name) Then
        WScript.Echo "Use a name such as create_posts_table (lowercase letters, digits, and underscores)."
        WScript.Quit 1
    End If
    For Each file In fso.GetFolder(fso.BuildPath(repository, "database\migrations")).Files
        If LCase(fso.GetExtensionName(file.Name)) = "asp" Then
            If LCase(Right(fso.GetBaseName(file.Name), Len(name) + 1)) = "_" & name Then
                WScript.Echo "Migration already exists: " & file.Path
                WScript.Quit 1
            End If
        End If
    Next

    className = ""
    For Each part In Split(name, "_")
        className = className & UCase(Left(part, 1)) & Mid(part, 2)
    Next
    currentTime = Now
    timestamp = Year(currentTime) & "_" & Right("0" & Month(currentTime), 2) & "_" & _
        Right("0" & Day(currentTime), 2) & "_" & Right("0" & Hour(currentTime), 2) & _
        Right("0" & Minute(currentTime), 2) & Right("0" & Second(currentTime), 2)
    filePath = fso.BuildPath(repository, "database\migrations\" & timestamp & "_" & name & ".asp")
    If fso.FileExists(filePath) Then
        WScript.Echo "Migration already exists: " & filePath
        WScript.Quit 1
    End If

    tableName = ""
    If Left(name, 7) = "create_" And Right(name, 6) = "_table" Then
        tableName = Mid(name, 8, Len(name) - 13)
    End If
    Set stream = fso.CreateTextFile(filePath, False)
    stream.WriteLine "<%"
    stream.WriteLine "Class " & className
    stream.WriteLine "    Public Sub Up(connection)"
    If Len(tableName) > 0 Then
        stream.WriteLine "        Dim table"
        stream.WriteLine "        Set table = Schema.Table(""" & tableName & """)"
        stream.WriteLine "        table.Id"
        stream.WriteLine "        Schema.Create table"
    Else
        stream.WriteLine "        ' Add schema changes here."
    End If
    stream.WriteLine "    End Sub"
    stream.WriteLine ""
    stream.WriteLine "    Public Sub Down(connection)"
    If Len(tableName) > 0 Then
        stream.WriteLine "        Schema.Drop """ & tableName & """"
    Else
        stream.WriteLine "        ' Reverse schema changes here."
    End If
    stream.WriteLine "    End Sub"
    stream.WriteLine "End Class"
    stream.WriteLine ""
    stream.WriteLine "Set Migration = New " & className
    stream.WriteLine "%>"
    stream.Close
    WScript.Echo "Created migration: " & filePath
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

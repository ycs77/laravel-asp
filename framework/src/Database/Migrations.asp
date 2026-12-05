<%
Sub CreateDatabase()
    Dim connectionString, catalog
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
    If fso.FileExists(databaseFile) Then fso.DeleteFile databaseFile
    CreateDatabase
    Migrate
End Sub

Function DatabaseConnectionString()
    If Not fso.FileExists(databaseFile) Then
        WScript.Echo "Database does not exist. Run artisan db:create first."
        WScript.Quit 1
    End If
    DatabaseConnectionString = "Provider=Microsoft.Jet.OLEDB.4.0;Data Source=" & databaseFile
End Function

Sub Migrate()
    Dim connection, applied, records, files, filePath, name, batch, ran
    Set connection = CreateObject("ADODB.Connection")
    connection.Open DatabaseConnectionString()
    EnsureMigrationsTable connection
    LoadAsp fso.BuildPath(repository, "framework\src\Database\Schema\SchemaIdentifier.asp")
    LoadAsp fso.BuildPath(repository, "framework\src\Database\Schema\SchemaBlueprint.asp")
    LoadAsp fso.BuildPath(repository, "framework\src\Database\Schema\SchemaBuilder.asp")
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
    Set folder = fso.GetFolder(migrationDirectory)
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
%>

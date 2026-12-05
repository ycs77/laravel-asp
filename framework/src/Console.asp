<%
Sub RequireArgumentCount(expected)
    If WScript.Arguments.Count <> expected Then
        WScript.Echo "Invalid arguments."
        ListCommands
        WScript.Quit 1
    End If
End Sub

Sub ListCommands()
    WScript.Echo "Laravel ASP commands:"
    WScript.Echo "  db:create                       Create the database file"
    WScript.Echo "  db:seed                         Run the database seeder"
    WScript.Echo "  make:controller NameController  Create a controller"
    WScript.Echo "  make:migration name             Create a migration"
    WScript.Echo "  migrate                         Run pending migrations"
    WScript.Echo "  migrate:fresh                   Recreate the database and run migrations"
    WScript.Echo "  route:list                      Show registered routes"
End Sub

Sub MakeMigration(name)
    Dim pattern, className, part, timestamp, currentTime, filePath, stream, tableName, file
    Set pattern = New RegExp
    pattern.Pattern = "^[a-z][a-z0-9]*(_[a-z0-9]+)*$"
    If Not pattern.Test(name) Then
        WScript.Echo "Use a name such as create_posts_table (lowercase letters, digits, and underscores)."
        WScript.Quit 1
    End If
    For Each file In fso.GetFolder(migrationDirectory).Files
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
    filePath = fso.BuildPath(migrationDirectory, timestamp & "_" & name & ".asp")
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

    filePath = fso.BuildPath(controllerDirectory, name & ".asp")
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
%>

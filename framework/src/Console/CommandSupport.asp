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
    WScript.Echo "  key:generate                    Generate an API key in .env"
    WScript.Echo "  make:controller NameController  Create a controller"
    WScript.Echo "  make:migration name             Create a migration"
    WScript.Echo "  migrate                         Run pending migrations"
    WScript.Echo "  migrate:fresh                   Recreate the database and run migrations"
    WScript.Echo "  route:list                      Show registered routes"
End Sub
%>

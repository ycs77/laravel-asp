Option Explicit

Dim fso, repository, databaseFile, migrationDirectory, controllerDirectory
Dim DB, Route, View, HttpResponse, Migration, Schema
Set fso = CreateObject("Scripting.FileSystemObject")
repository = fso.GetParentFolderName(WScript.ScriptFullName)
databaseFile = fso.BuildPath(repository, "database\laravel-asp.mdb")
migrationDirectory = fso.BuildPath(repository, "database\migrations")
controllerDirectory = fso.BuildPath(repository, "app\Http\Controllers")
LoadAsp fso.BuildPath(repository, "framework\src\Console\CommandSupport.asp")
LoadAsp fso.BuildPath(repository, "framework\src\Foundation\Environment.asp")
LoadAsp fso.BuildPath(repository, "framework\src\Console\GenerateKey.asp")
LoadAsp fso.BuildPath(repository, "framework\src\Console\MakeController.asp")
LoadAsp fso.BuildPath(repository, "framework\src\Console\MakeMigration.asp")
LoadAsp fso.BuildPath(repository, "framework\src\Database\Migrations.asp")

If WScript.Arguments.Count = 0 Then
    ListCommands
    WScript.Quit 0
End If

Select Case LCase(WScript.Arguments(0))
    Case "db:create"
        RequireArgumentCount 1
        CreateDatabase
    Case "db:seed"
        RequireArgumentCount 1
        SeedDatabase
    Case "key:generate"
        RequireArgumentCount 1
        GenerateKey
    Case "make:controller"
        RequireArgumentCount 2
        MakeController WScript.Arguments(1)
    Case "make:migration"
        RequireArgumentCount 2
        MakeMigration WScript.Arguments(1)
    Case "migrate"
        RequireArgumentCount 1
        Migrate
    Case "migrate:fresh"
        RequireArgumentCount 1
        FreshMigrate
    Case "route:list"
        RequireArgumentCount 1
        ListRoutes
    Case Else
        WScript.Echo "Unknown command: " & WScript.Arguments(0)
        ListCommands
        WScript.Quit 1
End Select

Sub ListRoutes()
    Dim entries, entry
    LoadAsp fso.BuildPath(repository, "framework\src\Routing\RouteEntry.asp")
    LoadAsp fso.BuildPath(repository, "framework\src\Routing\RouteRegistry.asp")
    LoadAsp fso.BuildPath(repository, "framework\src\Routing\RouteFunctions.asp")
    LoadAsp fso.BuildPath(repository, "app\Models\User.asp")
    LoadControllers fso.GetFolder(controllerDirectory)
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

Sub SeedDatabase()
    Dim seeder
    LoadAsp fso.BuildPath(repository, "framework\src\Database\DatabaseIdentifier.asp")
    LoadAsp fso.BuildPath(repository, "framework\src\Database\DatabaseRow.asp")
    LoadAsp fso.BuildPath(repository, "framework\src\Database\DatabaseQuery.asp")
    LoadAsp fso.BuildPath(repository, "framework\src\Database\DatabaseFacade.asp")
    LoadAsp fso.BuildPath(repository, "database\seeders\DatabaseSeeder.asp")
    Set DB = New DatabaseFacade
    DB.Configure DatabaseConnectionString()
    Set seeder = New DatabaseSeeder
    seeder.Run
    WScript.Echo "Seeded demo users."
End Sub

Sub LoadAsp(filePath)
    Dim stream, source
    Set stream = fso.OpenTextFile(filePath, 1)
    source = stream.ReadAll
    stream.Close
    ExecuteGlobal Replace(Replace(source, "<%", ""), "%>", "")
End Sub

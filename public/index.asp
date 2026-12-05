<%@ Language="VBScript" CodePage=65001 %>
<!--#include file="../framework/src/Support/Csrf.asp"-->
<!--#include file="../framework/src/Support/Json.asp"-->
<!--#include file="../framework/src/Support/Logger.asp"-->
<!--#include file="../framework/src/Foundation/Environment.asp"-->
<!--#include file="../framework/src/Http/HttpRequest.asp"-->
<!--#include file="../framework/src/Http/HttpResult.asp"-->
<!--#include file="../framework/src/Http/HttpResponseFactory.asp"-->
<!--#include file="../framework/src/Database/DatabaseIdentifier.asp"-->
<!--#include file="../framework/src/Database/DatabaseRow.asp"-->
<!--#include file="../framework/src/Database/DatabaseQuery.asp"-->
<!--#include file="../framework/src/Database/DatabaseFacade.asp"-->
<!--#include file="../framework/src/View/Blade.asp"-->
<!--#include file="../framework/src/View/ViewFactory.asp"-->
<!--#include file="../framework/src/Routing/RouteEntry.asp"-->
<!--#include file="../framework/src/Routing/RouteRegistry.asp"-->
<!--#include file="../framework/src/Routing/RouteFunctions.asp"-->
<!--#include file="../framework/src/Routing/MiddlewareNext.asp"-->
<!--#include file="../app/Models/User.asp"-->
<!--#include file="../app/Http/Controllers/WelcomeController.asp"-->
<!--#include file="../app/Http/Controllers/UserController.asp"-->
<!--#include file="../app/Http/Controllers/Api/UserController.asp"-->
<!--#include file="../app/Http/Middleware/ConfigureResponseHeaders.asp"-->
<!--#include file="../app/Http/Middleware/VerifyCsrfToken.asp"-->
<!--#include file="../app/Http/Middleware/Authenticate.asp"-->
<!--#include file="../app/Http/Kernel.asp"-->
<%
Response.Buffer = True
Response.CodePage = 65001
Response.Charset = "UTF-8"
Dim Route, DB, View, HttpResponse, AppEnv, AppLog, fileSystem, databasePath, projectRoot
Set Route = New RouteRegistry
Set DB = New DatabaseFacade
Set View = New ViewFactory
Set HttpResponse = New HttpResponseFactory
Set AppEnv = New EnvironmentConfig
Set AppLog = New Logger
Set fileSystem = CreateObject("Scripting.FileSystemObject")
projectRoot = fileSystem.GetAbsolutePathName(Server.MapPath(".") & "\..")
AppEnv.Load fileSystem.BuildPath(projectRoot, ".env")
AppLog.Configure fileSystem.BuildPath(projectRoot, "storage\logs\laravel.log")
databasePath = fileSystem.BuildPath(projectRoot, "database\laravel-asp.mdb")
DB.Configure "Provider=Microsoft.Jet.OLEDB.4.0;Data Source=" & databasePath
View.Configure fileSystem.BuildPath(projectRoot, "resources\views")
%>
<!--#include file="../routes/web.asp"-->
<!--#include file="../routes/api.asp"-->
<%
Dim kernel, result
Set kernel = New HttpKernel
Set result = kernel.Handle(Route)
result.Send
%>

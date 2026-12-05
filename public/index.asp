<%@ Language="VBScript" CodePage=65001 %>
<!--#include file="../framework/src/Support/Csrf.asp"-->
<!--#include file="../framework/src/Support/Json.asp"-->
<!--#include file="../framework/src/Http.asp"-->
<!--#include file="../framework/src/Database.asp"-->
<!--#include file="../framework/src/View.asp"-->
<!--#include file="../framework/src/Routing.asp"-->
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
Dim Route, DB, View, HttpResponse, fileSystem, databasePath
Set Route = New RouteRegistry
Set DB = New DatabaseFacade
Set View = New ViewFactory
Set HttpResponse = New HttpResponseFactory
Set fileSystem = CreateObject("Scripting.FileSystemObject")
databasePath = fileSystem.GetAbsolutePathName(Server.MapPath(".") & "\..\database\laravel-asp.mdb")
DB.Configure "Provider=Microsoft.Jet.OLEDB.4.0;Data Source=" & databasePath
View.Configure fileSystem.GetAbsolutePathName(Server.MapPath(".") & "\..\resources\views")
%>
<!--#include file="../routes/web.asp"-->
<!--#include file="../routes/api.asp"-->
<%
Dim kernel, result
Set kernel = New HttpKernel
Set result = kernel.Handle(Route)
result.Send
%>

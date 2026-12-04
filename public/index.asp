<%@ Language="VBScript" %>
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
Dim requestPath, currentRequest, matched, kernel, chain, result, header, errorNumber, errorDescription
requestPath = CStr(Request.QueryString("__path"))
If Len(requestPath) = 0 Then requestPath = CStr(Request.ServerVariables("URL"))
If requestPath = "/index.asp" Then requestPath = "/"

Set currentRequest = New HttpRequest
currentRequest.Method = CStr(Request.ServerVariables("REQUEST_METHOD"))
currentRequest.Path = requestPath
Set matched = Route.Match(currentRequest.Method, requestPath)

If matched Is Nothing Then
    Set result = HttpResponse.NotFound()
Else
    currentRequest.SetRouteParameters matched.Parameters
    Set kernel = New HttpKernel
    Set chain = New MiddlewareNext
    chain.Configure kernel.MiddlewareFor(matched), 0, matched
    On Error Resume Next
    Set result = chain.Handle(currentRequest)
    If Err.Number <> 0 Then
        errorNumber = Err.Number
        errorDescription = Left(Replace(Replace(Replace(Err.Description, ",", ";"), vbCr, " "), vbLf, " "), 30)
        Err.Clear
        Response.AppendToLog "ASP " & Hex(errorNumber) & " " & errorDescription
        Err.Clear
        If Left(requestPath, 5) = "/api/" Then
            Set result = HttpResponse.JsonError(500, "Internal Server Error")
        Else
            Set result = New HttpResult
            result.StatusCode = 500
            result.Body = "Internal Server Error"
        End If
    End If
    On Error GoTo 0
End If

Select Case result.StatusCode
    Case 200: Response.Status = "200 OK"
    Case 302: Response.Status = "302 Found"
    Case 404: Response.Status = "404 Not Found"
    Case 401: Response.Status = "401 Unauthorized"
    Case 419: Response.Status = "419 Page Expired"
    Case 422: Response.Status = "422 Unprocessable Entity"
    Case Else: Response.Status = "500 Internal Server Error"
End Select
Response.ContentType = result.ContentType
For Each header In result.Headers.Keys
    Response.AddHeader header, result.Headers.Item(header)
Next
Response.Write result.Body
%>

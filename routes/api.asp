<%
' The /api prefix is explicit until route groups exist.
Dim apiUsersHandler, apiAuth
Set apiUsersHandler = New ApiUserController
Set apiAuth = New Authenticate

RouteGet "/api/users", apiUsersHandler, "Index"
RouteMiddleware apiAuth

RouteGet "/api/users/{id}", apiUsersHandler, "Show"
RouteMiddleware apiAuth
%>

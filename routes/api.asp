<%
' The /api prefix is explicit until route groups exist.
Dim apiUsersHandler
Set apiUsersHandler = New ApiUserController
RouteGet "/api/users", apiUsersHandler, "Index"
RouteGet "/api/users/{id}", apiUsersHandler, "Show"
%>

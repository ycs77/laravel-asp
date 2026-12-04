<%
Dim welcomeHandler, webUsersHandler
Set welcomeHandler = New WelcomeController
Set webUsersHandler = New UserController

RouteGet "/", welcomeHandler, "Index"
RouteGet "/users", webUsersHandler, "Index"
RouteGet "/users/{id}", webUsersHandler, "Show"
RoutePost "/users", webUsersHandler, "Store"
%>

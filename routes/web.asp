<%
' Application API draft: route registration is not loaded by public/index.asp.
Route.Get "/", "WelcomeController@Index"
Route.Get "/users", "UserController@Index"
Route.Get "/users/{id}", "UserController@Show"
%>

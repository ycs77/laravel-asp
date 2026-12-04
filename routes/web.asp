<%
' Application API draft: route registration is not loaded by public/index.asp.
Route.MapGet "/", "WelcomeController@Index"
Route.MapGet "/users", "UserController@Index"
Route.MapGet "/users/{id}", "UserController@Show"
%>

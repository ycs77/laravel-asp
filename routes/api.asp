<%
' Application API draft: /api is explicit until route groups exist.
Route.MapGet "/api/users", "ApiUserController@Index"
Route.MapGet "/api/users/{id}", "ApiUserController@Show"
%>

<%
' Application API draft: /api is explicit until route groups exist.
Route.Get "/api/users", "ApiUserController@Index"
Route.Get "/api/users/{id}", "ApiUserController@Show"
%>

<%
' The /api prefix is explicit until route groups exist.
RouteGet "/api/users", "ApiUserController@Index"
RouteGet "/api/users/{id}", "ApiUserController@Show"
%>

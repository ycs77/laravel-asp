<%
RouteGet "/", "WelcomeController@Index"
RouteGet "/users", "UserController@Index"
RouteGet "/users/{id}", "UserController@Show"
%>

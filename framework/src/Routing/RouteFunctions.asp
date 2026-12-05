<%
Sub RouteGet(path, controller, action)
    Route.MapGet path, controller, action
End Sub

Sub RoutePost(path, controller, action)
    Route.MapPost path, controller, action
End Sub

Sub RouteMiddleware(handler)
    Route.AddMiddleware handler
End Sub
%>

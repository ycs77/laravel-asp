<%
' VBScript has no namespaces, so the class name includes its API context.
Class ApiUserController
    Public Function Index(request)
        Dim model, users
        Set model = New User
        Set users = model.All()

        Set Index = HttpResponse.Json(users)
    End Function

    Public Function Show(request)
        Dim model, user
        Set model = New User
        Set user = model.Find(request.Route("id"))

        Set Show = HttpResponse.Json(user)
    End Function
End Class
%>

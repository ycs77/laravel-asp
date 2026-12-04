<%
' VBScript has no namespaces, so the class name includes its API context.
Class ApiUserController
    Public Function Index(request)
        Dim model, users
        Set model = New User
        users = model.All()

        Set Index = HttpResponse.Json(users)
    End Function

    Public Function Show(request)
        Dim model, user
        Set model = New User
        Set user = model.Find(request.Route("id"))
        If user Is Nothing Then
            Set Show = HttpResponse.JsonError(404, "User not found")
            Exit Function
        End If

        Set Show = HttpResponse.Json(user)
    End Function
End Class
%>

<%
Class UserController
    Public Function Handle(action, request)
        Select Case action
            Case "Index": Set Handle = Index(request)
            Case "Show": Set Handle = Show(request)
            Case Else: Err.Raise vbObjectError + 102, "UserController", "Unknown action"
        End Select
    End Function

    Public Function Index(request)
        Dim model, users, data
        Set model = New User
        users = model.All()
        Set data = CreateObject("Scripting.Dictionary")
        data.Add "users", users

        Set Index = View.Render("users.index", data)
    End Function

    Public Function Show(request)
        Dim model, userRow, data
        Set model = New User
        Set userRow = model.Find(request.Route("id"))
        If userRow Is Nothing Then
            Set Show = HttpResponse.NotFound()
            Exit Function
        End If
        Set data = CreateObject("Scripting.Dictionary")
        data.Add "user", userRow

        Set Show = View.Render("users.show", data)
    End Function
End Class
%>

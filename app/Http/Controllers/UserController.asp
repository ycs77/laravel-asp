<%
Class UserController
    Public Function Handle(action, request)
        Select Case action
            Case "Index": Set Handle = Index(request)
            Case "Show": Set Handle = Show(request)
            Case "Store": Set Handle = Store(request)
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

    Public Function Store(request)
        Dim name, email, model, newId, result
        name = Trim(request.Input("name"))
        email = Trim(request.Input("email"))
        If Len(name) = 0 Or Len(name) > 60 Or Len(email) = 0 Or Len(email) > 120 _
            Or InStr(email, "@") = 0 Or InStr(email, "@") <> InStrRev(email, "@") Then
            Set result = New HttpResult
            result.StatusCode = 422
            result.Body = "Name and valid email are required."
            Set Store = result
            Exit Function
        End If

        Set model = New User
        newId = model.Create(name, email)
        Set Store = HttpResponse.Redirect("/users/" & CStr(newId))
    End Function
End Class
%>

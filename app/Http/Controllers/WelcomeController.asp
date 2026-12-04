<%
Class WelcomeController
    Public Function Handle(action, request)
        If action <> "Index" Then Err.Raise vbObjectError + 102, "WelcomeController", "Unknown action"
        Set Handle = Index(request)
    End Function

    Public Function Index(request)
        Dim model, userRow, data
        Set model = New User
        Set userRow = model.Find(1)
        If userRow Is Nothing Then
            Set Index = HttpResponse.NotFound()
            Exit Function
        End If
        Set data = CreateObject("Scripting.Dictionary")
        data.Add "user", userRow

        Set Index = View.Render("welcome", data)
    End Function
End Class
%>

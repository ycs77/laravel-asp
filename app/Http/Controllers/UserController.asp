<%
Class UserController
    Public Function Index(request)
        Dim model, users, data
        Set model = New User
        Set users = model.All()
        Set data = CreateObject("Scripting.Dictionary")
        data.Add "users", users

        Set Index = View.Render("users.index", data)
    End Function

    Public Function Show(request)
        Dim model, user, data
        Set model = New User
        Set user = model.Find(request.Route("id"))
        Set data = CreateObject("Scripting.Dictionary")
        data.Add "user", user

        Set Show = View.Render("users.show", data)
    End Function
End Class
%>

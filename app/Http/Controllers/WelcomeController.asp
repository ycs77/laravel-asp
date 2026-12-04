<%
Class WelcomeController
    Public Function Index(request)
        Dim model, user, data
        Set model = New User
        Set user = model.Find(1)
        Set data = CreateObject("Scripting.Dictionary")
        data.Add "user", user

        Set Index = View.Render("welcome", data)
    End Function
End Class
%>

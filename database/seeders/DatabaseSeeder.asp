<%
Class DatabaseSeeder
    Public Sub Run()
        Dim user, query
        Set user = CreateObject("Scripting.Dictionary")
        user.Add "name", "Ada Lovelace"
        user.Add "email", "ada@example.test"

        Set query = DB.Table("users")
        query.Insert user
    End Sub
End Class
%>

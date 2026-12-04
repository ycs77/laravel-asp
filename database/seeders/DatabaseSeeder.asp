<%
Class DatabaseSeeder
    Public Sub Run()
        Dim attributes, query
        Set attributes = CreateObject("Scripting.Dictionary")
        attributes.Add "name", "Ada Lovelace"
        attributes.Add "email", "ada@example.test"

        Set query = DB.Table("users")
        query.Insert attributes

        attributes.Item("name") = "Grace & Hopper"
        attributes.Item("email") = "grace@example.test"
        query.Insert attributes
    End Sub
End Class
%>

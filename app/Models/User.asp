<%
Class User
    Public Function All()
        Dim query
        Set query = DB.Table("users")
        All = query.Fetch()
    End Function

    Public Function Find(id)
        Dim query
        Set query = DB.Table("users")
        Set Find = query.Find(id)
    End Function

    Public Function Create(name, email)
        Dim query, attributes
        Set attributes = CreateObject("Scripting.Dictionary")
        attributes.Add "name", name
        attributes.Add "email", email
        Set query = DB.Table("users")
        Create = query.Insert(attributes)
    End Function
End Class
%>

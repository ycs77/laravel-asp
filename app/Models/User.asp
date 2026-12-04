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
End Class
%>

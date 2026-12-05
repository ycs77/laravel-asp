<%
Class CreateUsersTable
    Public Sub Up(connection)
        Dim table
        Set table = Schema.Table("users")
        table.Id
        table.StringColumn "name", 60
        table.StringColumn "email", 120
        Schema.Create table
    End Sub

    Public Sub Down(connection)
        Schema.Drop "users"
    End Sub
End Class

Set Migration = New CreateUsersTable
%>

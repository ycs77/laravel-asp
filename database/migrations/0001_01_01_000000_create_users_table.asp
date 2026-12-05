<%
Class CreateUsersTable
    Public Sub Up(connection)
        connection.Execute "CREATE TABLE users (id COUNTER PRIMARY KEY, name TEXT(60), email TEXT(120))"
    End Sub

    Public Sub Down(connection)
        connection.Execute "DROP TABLE users"
    End Sub
End Class

Set Migration = New CreateUsersTable
%>

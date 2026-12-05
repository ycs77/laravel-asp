<%
Class DatabaseFacade
    Private m_connectionString

    Public Sub Configure(connectionString)
        m_connectionString = connectionString
    End Sub

    Public Function Table(name)
        Dim query
        If Not DatabaseIdentifier(name) Then
            Err.Raise vbObjectError + 110, "DB.Table", "Invalid table name"
        End If
        Set query = New DatabaseQuery
        query.Configure m_connectionString, name
        Set Table = query
    End Function
End Class
%>

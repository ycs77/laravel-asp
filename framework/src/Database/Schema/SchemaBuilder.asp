<%
Class SchemaBuilder
    Private m_connection

    Public Sub Configure(connection)
        Set m_connection = connection
    End Sub

    Public Function Table(name)
        Dim blueprint
        If Not SchemaIdentifier(name) Then Err.Raise vbObjectError + 320, "Schema.Table", "Invalid table name"
        Set blueprint = New SchemaBlueprint
        blueprint.Configure name
        Set Table = blueprint
    End Function

    Public Sub Create(blueprint)
        m_connection.Execute "CREATE TABLE [" & blueprint.Name & "] (" & blueprint.Columns & ")"
    End Sub

    Public Sub Drop(name)
        If Not SchemaIdentifier(name) Then Err.Raise vbObjectError + 321, "Schema.Drop", "Invalid table name"
        m_connection.Execute "DROP TABLE [" & name & "]"
    End Sub
End Class
%>

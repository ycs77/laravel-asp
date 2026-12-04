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

Class DatabaseQuery
    Private m_connectionString
    Private m_table

    Public Sub Configure(connectionString, table)
        m_connectionString = connectionString
        m_table = table
    End Sub

    Public Function Fetch()
        Dim connection, recordset, rows(), count
        Set connection = CreateObject("ADODB.Connection")
        connection.Open m_connectionString
        Set recordset = connection.Execute("SELECT * FROM [" & m_table & "] ORDER BY [id]")
        count = 0
        Do Until recordset.EOF
            If count = 0 Then
                ReDim rows(0)
            Else
                ReDim Preserve rows(count)
            End If
            Set rows(count) = DatabaseRow(recordset)
            count = count + 1
            recordset.MoveNext
        Loop
        recordset.Close
        connection.Close
        If count = 0 Then
            Fetch = Array()
        Else
            Fetch = rows
        End If
    End Function

    Public Function Find(id)
        Dim connection, command, recordset, validId
        Set Find = Nothing
        Set validId = New RegExp
        validId.Pattern = "^[1-9][0-9]*$"
        If Not validId.Test(CStr(id)) Then Exit Function
        If Len(CStr(id)) > 9 Then Exit Function

        Set connection = CreateObject("ADODB.Connection")
        connection.Open m_connectionString
        Set command = CreateObject("ADODB.Command")
        Set command.ActiveConnection = connection
        command.CommandType = 1
        command.CommandText = "SELECT * FROM [" & m_table & "] WHERE [id] = ?"
        command.Parameters.Append command.CreateParameter("id", 3, 1, 4, CLng(id))
        Set recordset = command.Execute
        If Not recordset.EOF Then Set Find = DatabaseRow(recordset)
        recordset.Close
        connection.Close
    End Function

    Public Function Insert(values)
        Dim connection, recordset, identityRow, column
        For Each column In values.Keys
            If Not DatabaseIdentifier(column) Then
                Err.Raise vbObjectError + 111, "DB.Insert", "Invalid column name"
            End If
        Next

        Set connection = CreateObject("ADODB.Connection")
        connection.Open m_connectionString
        Set recordset = CreateObject("ADODB.Recordset")
        recordset.Open "SELECT * FROM [" & m_table & "] WHERE 1 = 0", connection, 1, 3, 1
        recordset.AddNew
        For Each column In values.Keys
            recordset.Fields(column).Value = values.Item(column)
        Next
        recordset.Update
        Set identityRow = connection.Execute("SELECT @@IDENTITY")
        Insert = CLng(identityRow.Fields(0).Value)
        identityRow.Close
        recordset.Close
        connection.Close
    End Function
End Class

Function DatabaseIdentifier(name)
    Dim expression
    Set expression = New RegExp
    expression.Pattern = "^[A-Za-z_][A-Za-z0-9_]*$"
    DatabaseIdentifier = expression.Test(CStr(name))
End Function

Function DatabaseRow(recordset)
    Dim row, field
    Set row = CreateObject("Scripting.Dictionary")
    row.CompareMode = 1
    For Each field In recordset.Fields
        row.Add field.Name, field.Value
    Next
    Set DatabaseRow = row
End Function
%>

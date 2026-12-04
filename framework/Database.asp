<%
Class DatabaseFacade
    Private m_connectionString

    Public Sub Configure(connectionString)
        m_connectionString = connectionString
    End Sub

    Public Function Table(name)
        Dim query
        If name <> "users" Then
            Err.Raise vbObjectError + 110, "DB.Table", "Unknown table"
        End If
        Set query = New DatabaseQuery
        query.Configure m_connectionString
        Set Table = query
    End Function
End Class

Class DatabaseQuery
    Private m_connectionString

    Public Sub Configure(connectionString)
        m_connectionString = connectionString
    End Sub

    Public Function Fetch()
        Dim connection, recordset, rows(), count
        Set connection = CreateObject("ADODB.Connection")
        connection.Open m_connectionString
        Set recordset = connection.Execute("SELECT id, name, email FROM users ORDER BY id")
        count = 0
        Do Until recordset.EOF
            If count = 0 Then
                ReDim rows(0)
            Else
                ReDim Preserve rows(count)
            End If
            Set rows(count) = UserRow(recordset)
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
        command.CommandText = "SELECT id, name, email FROM users WHERE id = ?"
        command.Parameters.Append command.CreateParameter("id", 3, 1, 4, CLng(id))
        Set recordset = command.Execute
        If Not recordset.EOF Then Set Find = UserRow(recordset)
        recordset.Close
        connection.Close
    End Function

    Public Sub Insert(values)
        Dim connection, command, name, email
        If Not values.Exists("name") Or Not values.Exists("email") Then
            Err.Raise vbObjectError + 111, "DB.Insert", "Missing user fields"
        End If
        name = CStr(values.Item("name"))
        email = CStr(values.Item("email"))
        If Len(name) = 0 Or Len(name) > 60 Or Len(email) = 0 Or Len(email) > 120 Then
            Err.Raise vbObjectError + 112, "DB.Insert", "Invalid user fields"
        End If

        Set connection = CreateObject("ADODB.Connection")
        connection.Open m_connectionString
        Set command = CreateObject("ADODB.Command")
        Set command.ActiveConnection = connection
        command.CommandType = 1
        command.CommandText = "INSERT INTO users (name, email) VALUES (?, ?)"
        command.Parameters.Append command.CreateParameter("name", 202, 1, 60, name)
        command.Parameters.Append command.CreateParameter("email", 202, 1, 120, email)
        command.Execute
        connection.Close
    End Sub
End Class

Function UserRow(recordset)
    Dim row
    Set row = CreateObject("Scripting.Dictionary")
    row.CompareMode = 1
    row.Add "id", CLng(recordset.Fields("id").Value)
    row.Add "name", CStr(recordset.Fields("name").Value)
    row.Add "email", CStr(recordset.Fields("email").Value)
    Set UserRow = row
End Function
%>

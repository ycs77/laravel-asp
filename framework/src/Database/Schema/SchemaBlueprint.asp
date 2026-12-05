<%
Class SchemaBlueprint
    Private m_name, m_columns, m_names

    Private Sub Class_Initialize()
        m_columns = ""
        Set m_names = CreateObject("Scripting.Dictionary")
        m_names.CompareMode = 1
    End Sub

    Public Sub Configure(name)
        m_name = name
    End Sub

    Public Property Get Name()
        Name = m_name
    End Property

    Public Property Get Columns()
        If Len(m_columns) = 0 Then Err.Raise vbObjectError + 322, "Schema.Create", "Table has no columns"
        Columns = m_columns
    End Property

    Public Sub Id()
        AddColumn "id", "COUNTER PRIMARY KEY"
    End Sub

    Public Sub StringColumn(name, length)
        If Not IsNumeric(length) Then Err.Raise vbObjectError + 323, "Schema.StringColumn", "Invalid length"
        If CLng(length) < 1 Or CLng(length) > 255 Then
            Err.Raise vbObjectError + 323, "Schema.StringColumn", "Invalid length"
        End If
        AddColumn name, "TEXT(" & CLng(length) & ")"
    End Sub

    Public Sub IntegerColumn(name)
        AddColumn name, "LONG"
    End Sub

    Private Sub AddColumn(name, definition)
        If Not SchemaIdentifier(name) Then Err.Raise vbObjectError + 324, "Schema", "Invalid column name"
        If m_names.Exists(name) Then Err.Raise vbObjectError + 325, "Schema", "Duplicate column name"
        m_names.Add name, True
        If Len(m_columns) > 0 Then m_columns = m_columns & ", "
        m_columns = m_columns & "[" & name & "] " & definition
    End Sub
End Class
%>

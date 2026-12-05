<%
Function ReadEnvironmentFile(filePath)
    Dim stream
    Set stream = CreateObject("ADODB.Stream")
    stream.Type = 2
    stream.Charset = "utf-8"
    stream.Open
    stream.LoadFromFile filePath
    ReadEnvironmentFile = stream.ReadText
    stream.Close
End Function

Sub WriteEnvironmentFile(filePath, contents)
    Dim stream
    Set stream = CreateObject("ADODB.Stream")
    stream.Type = 2
    stream.Charset = "utf-8"
    stream.Open
    stream.WriteText contents
    stream.SaveToFile filePath, 2
    stream.Close
End Sub

Class EnvironmentConfig
    Private values

    Private Sub Class_Initialize()
        Set values = CreateObject("Scripting.Dictionary")
        values.CompareMode = vbTextCompare
    End Sub

    Public Sub Load(filePath)
        Dim files, lines, line, separator, name, value
        Set files = CreateObject("Scripting.FileSystemObject")
        If Not files.FileExists(filePath) Then Exit Sub

        lines = Split(Replace(ReadEnvironmentFile(filePath), vbCr, ""), vbLf)
        For Each line In lines
            line = Trim(line)
            If Len(line) > 0 And Left(line, 1) <> "#" Then
                separator = InStr(line, "=")
                If separator > 1 Then
                    name = Trim(Left(line, separator - 1))
                    value = Mid(line, separator + 1)
                    values(name) = value
                End If
            End If
        Next
    End Sub

    Public Function Value(name)
        Dim shell, processEnvironment, processValue
        Set shell = CreateObject("WScript.Shell")
        Set processEnvironment = shell.Environment("PROCESS")
        processValue = CStr(processEnvironment(name))
        If Len(processValue) > 0 Then
            Value = processValue
        ElseIf values.Exists(name) Then
            Value = values(name)
        Else
            Value = ""
        End If
    End Function
End Class
%>

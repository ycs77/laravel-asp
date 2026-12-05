<%
Sub MakeController(name)
    Dim pattern, filePath, stream
    Set pattern = New RegExp
    pattern.Pattern = "^[A-Za-z][A-Za-z0-9]*Controller$"
    If Not pattern.Test(name) Then
        WScript.Echo "Use a name such as ReportController (letters and digits only)."
        WScript.Quit 1
    End If

    filePath = fso.BuildPath(controllerDirectory, name & ".asp")
    If fso.FileExists(filePath) Then
        WScript.Echo "Controller already exists: " & filePath
        WScript.Quit 1
    End If

    Set stream = fso.CreateTextFile(filePath, False)
    stream.WriteLine "<%"
    stream.WriteLine "Class " & name
    stream.WriteLine "    Public Function Handle(action, request)"
    stream.WriteLine "        Select Case action"
    stream.WriteLine "            Case ""Index"": Set Handle = Index(request)"
    stream.WriteLine "            Case Else: Err.Raise vbObjectError + 102, """ & name & """, ""Unknown action"""
    stream.WriteLine "        End Select"
    stream.WriteLine "    End Function"
    stream.WriteLine ""
    stream.WriteLine "    Public Function Index(request)"
    stream.WriteLine "        Set Index = HttpResponse.NotFound()"
    stream.WriteLine "    End Function"
    stream.WriteLine "End Class"
    stream.WriteLine "%>"
    stream.Close
    WScript.Echo "Created controller: " & filePath
    WScript.Echo "Include it in public/index.asp and register a route in routes/."
End Sub
%>

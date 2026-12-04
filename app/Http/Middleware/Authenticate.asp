<%
Class Authenticate
    Public Function Handle(request, nextHandler)
        Dim shell, environment, expectedKey
        Set shell = CreateObject("WScript.Shell")
        Set environment = shell.Environment("PROCESS")
        expectedKey = CStr(environment("LARAVEL_ASP_API_KEY"))
        If Len(expectedKey) = 0 Then
            Set Handle = HttpResponse.JsonError(500, "API authentication is not configured")
            Exit Function
        End If

        If StrComp(request.Header("X-API-Key"), expectedKey, vbBinaryCompare) <> 0 Then
            Set Handle = HttpResponse.JsonError(401, "Unauthenticated")
            Exit Function
        End If

        Set Handle = nextHandler.Handle(request)
    End Function
End Class
%>

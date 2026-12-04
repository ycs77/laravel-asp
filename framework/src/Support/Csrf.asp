<%
Function CsrfToken()
    Dim token, generator
    token = CStr(Session("laravelAspCsrfToken"))
    If Len(token) = 0 Then
        Set generator = CreateObject("Scriptlet.TypeLib")
        token = Left(CStr(generator.Guid), 38)
        Session("laravelAspCsrfToken") = token
    End If
    CsrfToken = token
End Function
%>

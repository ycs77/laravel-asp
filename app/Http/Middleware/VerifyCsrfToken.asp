<%
Class VerifyCsrfToken
    Public Function Handle(request, nextHandler)
        Dim result
        If request.Method = "POST" And Left(request.Path, 5) <> "/api/" Then
            If StrComp(request.Input("_token"), CsrfToken(), vbBinaryCompare) <> 0 Then
                Set result = New HttpResult
                result.StatusCode = 419
                result.Body = "Page Expired"
                Set Handle = result
                Exit Function
            End If
        End If
        Set Handle = nextHandler.Handle(request)
    End Function
End Class
%>

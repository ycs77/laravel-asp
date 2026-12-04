<%
Class HttpKernel
    Public Property Get Middleware()
        Dim responseHeaders, csrfMiddleware
        Set responseHeaders = New ConfigureResponseHeaders
        Set csrfMiddleware = New VerifyCsrfToken
        Middleware = Array(responseHeaders, csrfMiddleware)
    End Property
End Class
%>

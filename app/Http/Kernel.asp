<%
Class HttpKernel
    Public Property Get Middleware()
        Dim responseHeaders
        Set responseHeaders = New ConfigureResponseHeaders
        Middleware = Array(responseHeaders)
    End Property
End Class
%>

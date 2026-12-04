<%
Class HttpKernel
    Public Property Get Middleware()
        Dim appHeader
        Set appHeader = New AddAppHeader
        Middleware = Array(appHeader)
    End Property
End Class
%>

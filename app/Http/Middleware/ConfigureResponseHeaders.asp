<%
Class ConfigureResponseHeaders
    Public Function Handle(request, nextHandler)
        Dim response
        Set response = nextHandler.Handle(request)
        response.SetHeader "X-App", "Laravel ASP"
        response.SetHeader "X-Powered-By", "Laravel ASP"
        response.SetHeader "X-Understanding", "optional"
        Set Handle = response
    End Function
End Class
%>

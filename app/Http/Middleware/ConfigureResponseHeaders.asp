<%
Class ConfigureResponseHeaders
    Public Function Handle(request, nextHandler)
        Dim response
        Set response = nextHandler.Handle(request)
        response.SetHeader "X-App", "Laravel ASP"
        Set Handle = response
    End Function
End Class
%>

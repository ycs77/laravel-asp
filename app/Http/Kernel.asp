<%
Class HttpKernel
    Public Function MiddlewareFor(route)
        Dim responseHeaders, csrfMiddleware, routeMiddleware, handlers(), count, handler
        Set responseHeaders = New ConfigureResponseHeaders
        Set csrfMiddleware = New VerifyCsrfToken
        routeMiddleware = route.Middleware
        ReDim handlers(UBound(routeMiddleware) + 2)
        Set handlers(0) = responseHeaders
        Set handlers(1) = csrfMiddleware
        count = 2
        For Each handler In routeMiddleware
            Set handlers(count) = handler
            count = count + 1
        Next
        MiddlewareFor = handlers
    End Function
End Class
%>

<%
Class HttpKernel
    Public Function Handle(routeRegistry)
        Dim requestPath, currentRequest, matched, chain, result, errorNumber, errorSource, errorDescription
        requestPath = CStr(Request.QueryString("__path"))
        If Len(requestPath) = 0 Then requestPath = CStr(Request.ServerVariables("URL"))
        If requestPath = "/index.asp" Then requestPath = "/"

        Set currentRequest = New HttpRequest
        currentRequest.Method = CStr(Request.ServerVariables("REQUEST_METHOD"))
        currentRequest.Path = requestPath
        Set matched = routeRegistry.Match(currentRequest.Method, requestPath)

        If matched Is Nothing Then
            Set result = HttpResponse.NotFound()
        Else
            currentRequest.SetRouteParameters matched.Parameters
            Set chain = New MiddlewareNext
            chain.Configure MiddlewareFor(matched), 0, matched
            On Error Resume Next
            Set result = chain.Handle(currentRequest)
            If Err.Number <> 0 Then
                errorNumber = Err.Number
                errorSource = Err.Source
                errorDescription = Err.Description
                Err.Clear
                AppLog.Error errorNumber, errorSource, errorDescription, currentRequest.Method, requestPath
                If Err.Number <> 0 Then
                    Err.Clear
                    Response.AppendToLog "ASP " & Hex(errorNumber) & " " & _
                        Left(Replace(Replace(Replace(errorDescription, ",", ";"), vbCr, " "), vbLf, " "), 30)
                    Err.Clear
                End If
                If Left(requestPath, 5) = "/api/" Then
                    Set result = HttpResponse.JsonError(500, "Internal Server Error")
                Else
                    Set result = New HttpResult
                    result.StatusCode = 500
                    result.Body = "Internal Server Error"
                End If
            End If
            On Error GoTo 0
        End If

        Set Handle = result
    End Function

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

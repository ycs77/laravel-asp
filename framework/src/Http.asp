<%
Class HttpRequest
    Public Method
    Public Path
    Private m_params

    Public Sub SetRouteParameters(parameters)
        Set m_params = parameters
    End Sub

    Public Function Route(name)
        Route = ""
        If m_params.Exists(name) Then Route = m_params.Item(name)
    End Function

    Public Function Input(name)
        Input = CStr(Request.Form(name))
    End Function

    Public Function Header(name)
        Header = CStr(Request.ServerVariables("HTTP_" & UCase(Replace(name, "-", "_"))))
    End Function
End Class

Class HttpResult
    Public StatusCode
    Public ContentType
    Public Body
    Private m_headers

    Private Sub Class_Initialize()
        StatusCode = 200
        ContentType = "text/plain"
        Body = ""
        Set m_headers = CreateObject("Scripting.Dictionary")
    End Sub

    Public Sub SetHeader(name, value)
        m_headers.Item(name) = value
    End Sub

    Public Property Get Headers()
        Set Headers = m_headers
    End Property
End Class

Class HttpResponseFactory
    Public Function Redirect(location)
        Dim result
        Set result = New HttpResult
        result.StatusCode = 302
        result.SetHeader "Location", location
        Set Redirect = result
    End Function

    Public Function Json(value)
        Dim result
        Set result = New HttpResult
        result.ContentType = "application/json"
        result.Body = JsonEncode(value)
        Set Json = result
    End Function

    Public Function JsonError(statusCode, message)
        Dim data, result
        Set data = CreateObject("Scripting.Dictionary")
        data.Add "message", message
        Set result = Json(data)
        result.StatusCode = statusCode
        Set JsonError = result
    End Function

    Public Function NotFound()
        Dim result
        Set result = New HttpResult
        result.StatusCode = 404
        result.Body = "Not Found"
        Set NotFound = result
    End Function
End Class
%>

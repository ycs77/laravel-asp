<%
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

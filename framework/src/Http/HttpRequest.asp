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
%>

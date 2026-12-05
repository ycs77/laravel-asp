<%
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

    Public Sub Send()
        Dim header
        Select Case StatusCode
            Case 200: Response.Status = "200 OK"
            Case 302: Response.Status = "302 Found"
            Case 404: Response.Status = "404 Not Found"
            Case 401: Response.Status = "401 Unauthorized"
            Case 419: Response.Status = "419 Page Expired"
            Case 422: Response.Status = "422 Unprocessable Entity"
            Case Else: Response.Status = "500 Internal Server Error"
        End Select
        Response.ContentType = ContentType
        For Each header In m_headers.Keys
            Response.AddHeader header, m_headers.Item(header)
        Next
        Response.Write Body
    End Sub
End Class
%>

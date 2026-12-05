<%
Class RouteEntry
    Public Method
    Public Path
    Public Controller
    Public Action
    Public Parameters
    Private m_middleware
    Private m_middlewareCount

    Private Sub Class_Initialize()
        Set Parameters = CreateObject("Scripting.Dictionary")
        Set m_middleware = CreateObject("Scripting.Dictionary")
        m_middlewareCount = 0
    End Sub

    Public Sub AddMiddleware(handler)
        m_middleware.Add CStr(m_middlewareCount), handler
        m_middlewareCount = m_middlewareCount + 1
    End Sub

    Public Property Get Middleware()
        Dim handlers(), i
        If m_middlewareCount = 0 Then
            Middleware = Array()
            Exit Property
        End If
        ReDim handlers(m_middlewareCount - 1)
        For i = 0 To m_middlewareCount - 1
            Set handlers(i) = m_middleware.Item(CStr(i))
        Next
        Middleware = handlers
    End Property
End Class
%>

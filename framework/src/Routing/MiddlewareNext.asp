<%
Class MiddlewareNext
    Private m_middleware
    Private m_position
    Private m_route

    Public Sub Configure(middleware, position, route)
        m_middleware = middleware
        m_position = position
        Set m_route = route
    End Sub

    Public Function Handle(request)
        Dim nextHandler, middleware
        If m_position > UBound(m_middleware) Then
            Set Handle = m_route.Controller.Handle(m_route.Action, request)
            Exit Function
        End If

        Set middleware = m_middleware(m_position)

        Set nextHandler = New MiddlewareNext
        nextHandler.Configure m_middleware, m_position + 1, m_route
        Set Handle = middleware.Handle(request, nextHandler)
    End Function
End Class
%>

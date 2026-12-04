<%
Class RouteEntry
    Public Handler
    Public Parameters

    Private Sub Class_Initialize()
        Set Parameters = CreateObject("Scripting.Dictionary")
    End Sub
End Class

Class RouteRegistry
    Private m_routes
    Private m_count

    Private Sub Class_Initialize()
        Set m_routes = CreateObject("Scripting.Dictionary")
        m_count = 0
    End Sub

    Public Sub MapGet(path, handler)
        Dim route
        Set route = CreateObject("Scripting.Dictionary")
        route.Add "path", path
        route.Add "handler", handler
        m_routes.Add CStr(m_count), route
        m_count = m_count + 1
    End Sub

    Public Function Match(method, path)
        Dim i, route, expression, matches, matched
        Set Match = Nothing
        If method <> "GET" Then Exit Function

        For i = 0 To m_count - 1
            Set route = m_routes.Item(CStr(i))
            Set expression = New RegExp
            expression.IgnoreCase = True
            expression.Pattern = "^" & Replace(route.Item("path"), "{id}", "([0-9]+)") & "$"
            If expression.Test(path) Then
                Set matches = expression.Execute(path)
                Set matched = New RouteEntry
                matched.Handler = route.Item("handler")
                If matches(0).SubMatches.Count > 0 Then
                    matched.Parameters.Add "id", matches(0).SubMatches(0)
                End If
                Set Match = matched
                Exit Function
            End If
        Next
    End Function
End Class

Sub RouteGet(path, handler)
    Route.MapGet path, handler
End Sub

Function DispatchHandler(handler, request)
    Dim controller
    Select Case handler
        Case "WelcomeController@Index"
            Set controller = New WelcomeController
            Set DispatchHandler = controller.Index(request)
        Case "UserController@Index"
            Set controller = New UserController
            Set DispatchHandler = controller.Index(request)
        Case "UserController@Show"
            Set controller = New UserController
            Set DispatchHandler = controller.Show(request)
        Case "ApiUserController@Index"
            Set controller = New ApiUserController
            Set DispatchHandler = controller.Index(request)
        Case "ApiUserController@Show"
            Set controller = New ApiUserController
            Set DispatchHandler = controller.Show(request)
        Case Else
            Err.Raise vbObjectError + 102, "DispatchHandler", "Unknown route handler"
    End Select
End Function

Class MiddlewareNext
    Private m_names
    Private m_position
    Private m_handler

    Public Sub Configure(names, position, handler)
        m_names = names
        m_position = position
        m_handler = handler
    End Sub

    Public Function Handle(request)
        Dim nextHandler, middleware
        If m_position > UBound(m_names) Then
            Set Handle = DispatchHandler(m_handler, request)
            Exit Function
        End If

        Select Case m_names(m_position)
            Case "AddAppHeader": Set middleware = New AddAppHeader
            Case Else: Err.Raise vbObjectError + 103, "MiddlewareNext", "Unknown middleware"
        End Select

        Set nextHandler = New MiddlewareNext
        nextHandler.Configure m_names, m_position + 1, m_handler
        Set Handle = middleware.Handle(request, nextHandler)
    End Function
End Class
%>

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

Class RouteRegistry
    Private m_routes
    Private m_count

    Private Sub Class_Initialize()
        Set m_routes = CreateObject("Scripting.Dictionary")
        m_count = 0
    End Sub

    Public Sub MapGet(path, controller, action)
        Register "GET", path, controller, action
    End Sub

    Public Sub MapPost(path, controller, action)
        Register "POST", path, controller, action
    End Sub

    Public Sub AddMiddleware(handler)
        Dim route
        If m_count = 0 Then Err.Raise vbObjectError + 112, "RouteMiddleware", "No route registered"
        Set route = m_routes.Item(CStr(m_count - 1))
        route.AddMiddleware handler
    End Sub

    Public Function All()
        Dim entries(), i
        If m_count = 0 Then
            All = Array()
            Exit Function
        End If
        ReDim entries(m_count - 1)
        For i = 0 To m_count - 1
            Set entries(i) = m_routes.Item(CStr(i))
        Next
        All = entries
    End Function

    Private Sub Register(method, path, controller, action)
        Dim route
        Set route = New RouteEntry
        route.Method = method
        route.Path = path
        Set route.Controller = controller
        route.Action = action
        m_routes.Add CStr(m_count), route
        m_count = m_count + 1
    End Sub

    Public Function Match(method, path)
        Dim i, j, route, expression, tokens, tokenExpression, matches, matched, middleware, routeMiddleware
        Set Match = Nothing

        Set tokenExpression = New RegExp
        tokenExpression.Global = True
        tokenExpression.Pattern = "\{([A-Za-z_][A-Za-z0-9_]*)\}"
        For i = 0 To m_count - 1
            Set route = m_routes.Item(CStr(i))
            If route.Method = method Then
                Set tokens = tokenExpression.Execute(route.Path)
                Set expression = New RegExp
                expression.IgnoreCase = True
                expression.Pattern = "^" & tokenExpression.Replace(route.Path, "([0-9]+)") & "$"
                If expression.Test(path) Then
                    Set matches = expression.Execute(path)
                    Set matched = New RouteEntry
                    Set matched.Controller = route.Controller
                    matched.Action = route.Action
                    routeMiddleware = route.Middleware
                    For Each middleware In routeMiddleware
                        matched.AddMiddleware middleware
                    Next
                    For j = 0 To tokens.Count - 1
                        matched.Parameters.Add tokens(j).SubMatches(0), matches(0).SubMatches(j)
                    Next
                    Set Match = matched
                    Exit Function
                End If
            End If
        Next
    End Function
End Class

Sub RouteGet(path, controller, action)
    Route.MapGet path, controller, action
End Sub

Sub RoutePost(path, controller, action)
    Route.MapPost path, controller, action
End Sub

Sub RouteMiddleware(handler)
    Route.AddMiddleware handler
End Sub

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

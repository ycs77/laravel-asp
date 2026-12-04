<%
Class WelcomeController
    Public Function Index()
        Dim model
        Set model = New WelcomeModel
        Index = model.Message()
    End Function
End Class
%>

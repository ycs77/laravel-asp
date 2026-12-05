<%
Class ViewFactory
    Private m_root

    Public Sub Configure(root)
        m_root = root
    End Sub

    Public Function Render(name, data)
        Dim validName, filePath, stream, template, result
        Set validName = New RegExp
        validName.Pattern = "^[A-Za-z0-9_]+(\.[A-Za-z0-9_]+)*$"
        If Not validName.Test(name) Then
            Err.Raise vbObjectError + 104, "View.Render", "Invalid view name"
        End If

        filePath = m_root & "\" & Replace(name, ".", "\") & ".blade.asp"
        Set stream = CreateObject("ADODB.Stream")
        stream.Type = 2
        stream.Charset = "utf-8"
        stream.Open
        stream.LoadFromFile filePath
        template = stream.ReadText
        stream.Close

        Set result = New HttpResult
        result.ContentType = "text/html"
        result.Body = RenderBlade(template, data)
        Set Render = result
    End Function
End Class
%>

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

        filePath = m_root & "\" & Replace(name, ".", "\") & ".blade.html"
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

Function RenderBlade(template, data)
    Dim lines, i, j, output, loopLine, collectionName, itemName
    Dim loopExpression, matches, items, item, scope, key, bodyLine
    lines = Split(Replace(template, vbCrLf, vbLf), vbLf)
    Set loopExpression = New RegExp
    loopExpression.IgnoreCase = True
    loopExpression.Pattern = "^\s*@foreach\s*\(\s*([A-Za-z_][A-Za-z0-9_]*)\s+as\s+([A-Za-z_][A-Za-z0-9_]*)\s*\)\s*$"
    output = ""
    i = 0

    Do While i <= UBound(lines)
        loopLine = Trim(lines(i))
        If loopExpression.Test(loopLine) Then
            Set matches = loopExpression.Execute(loopLine)
            collectionName = matches(0).SubMatches(0)
            itemName = matches(0).SubMatches(1)
            If Not data.Exists(collectionName) Then
                Err.Raise vbObjectError + 105, "RenderBlade", "Missing collection"
            End If
            items = data.Item(collectionName)
            j = i + 1
            Do While j <= UBound(lines)
                If Trim(lines(j)) = "@endforeach" Then Exit Do
                j = j + 1
            Loop
            If j > UBound(lines) Then
                Err.Raise vbObjectError + 106, "RenderBlade", "Unclosed foreach"
            End If

            For Each item In items
                Set scope = CreateObject("Scripting.Dictionary")
                For Each key In data.Keys
                    scope.Add key, data.Item(key)
                Next
                scope.Add itemName, item
                For bodyLine = i + 1 To j - 1
                    output = output & RenderBladeVariables(lines(bodyLine), scope) & vbLf
                Next
            Next
            i = j + 1
        ElseIf loopLine = "@csrf" Then
            output = output & "<input type=""hidden"" name=""_token"" value=""" & Server.HTMLEncode(CsrfToken()) & """>" & vbLf
            i = i + 1
        ElseIf loopLine = "@endforeach" Then
            Err.Raise vbObjectError + 107, "RenderBlade", "Unexpected endforeach"
        Else
            output = output & RenderBladeVariables(lines(i), data) & vbLf
            i = i + 1
        End If
    Loop

    RenderBlade = output
End Function

Function RenderBladeVariables(ByVal line, data)
    Dim expression, matches, i, match, value
    Set expression = New RegExp
    expression.Global = True
    expression.Pattern = "\{\{\s*([A-Za-z_][A-Za-z0-9_]*(\.[A-Za-z_][A-Za-z0-9_]*)?)\s*\}\}"
    Set matches = expression.Execute(line)
    For i = matches.Count - 1 To 0 Step -1
        Set match = matches(i)
        value = ResolveBladeValue(match.SubMatches(0), data)
        line = Left(line, match.FirstIndex) & Server.HTMLEncode(CStr(value)) & Mid(line, match.FirstIndex + match.Length + 1)
    Next
    RenderBladeVariables = line
End Function

Function ResolveBladeValue(expression, data)
    Dim parts, record
    parts = Split(expression, ".")
    If Not data.Exists(parts(0)) Then
        Err.Raise vbObjectError + 108, "ResolveBladeValue", "Missing view variable"
    End If
    If UBound(parts) = 0 Then
        ResolveBladeValue = data.Item(parts(0))
    Else
        Set record = data.Item(parts(0))
        If Not record.Exists(parts(1)) Then
            Err.Raise vbObjectError + 109, "ResolveBladeValue", "Missing view field"
        End If
        ResolveBladeValue = record.Item(parts(1))
    End If
End Function
%>

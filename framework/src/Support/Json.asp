<%
Function JsonEncode(value)
    Dim key, i, parts(), count
    If IsObject(value) Then
        If value Is Nothing Then
            JsonEncode = "null"
        ElseIf TypeName(value) = "Dictionary" Then
            If value.Count = 0 Then
                JsonEncode = "{}"
                Exit Function
            End If
            ReDim parts(value.Count - 1)
            count = 0
            For Each key In value.Keys
                parts(count) = JsonQuote(CStr(key)) & ":" & JsonEncode(value.Item(key))
                count = count + 1
            Next
            JsonEncode = "{" & Join(parts, ",") & "}"
        Else
            Err.Raise vbObjectError + 101, "JsonEncode", "Unsupported JSON object"
        End If
    ElseIf IsArray(value) Then
        If UBound(value) < LBound(value) Then
            JsonEncode = "[]"
        Else
            ReDim parts(UBound(value) - LBound(value))
            count = 0
            For i = LBound(value) To UBound(value)
                parts(count) = JsonEncode(value(i))
                count = count + 1
            Next
            JsonEncode = "[" & Join(parts, ",") & "]"
        End If
    ElseIf IsNull(value) Or IsEmpty(value) Then
        JsonEncode = "null"
    ElseIf VarType(value) = vbBoolean Then
        If value Then JsonEncode = "true" Else JsonEncode = "false"
    ElseIf IsNumeric(value) And VarType(value) <> vbString Then
        JsonEncode = CStr(value)
    Else
        JsonEncode = JsonQuote(CStr(value))
    End If
End Function

Function JsonQuote(value)
    Dim quoted, i, code, character
    quoted = Chr(34)
    For i = 1 To Len(value)
        character = Mid(value, i, 1)
        code = AscW(character)
        Select Case code
            Case 34: quoted = quoted & "\" & Chr(34)
            Case 92: quoted = quoted & "\\"
            Case 8: quoted = quoted & "\b"
            Case 9: quoted = quoted & "\t"
            Case 10: quoted = quoted & "\n"
            Case 12: quoted = quoted & "\f"
            Case 13: quoted = quoted & "\r"
            Case Else
                If code >= 0 And code < 32 Then
                    quoted = quoted & "\u" & Right("0000" & Hex(code), 4)
                Else
                    quoted = quoted & character
                End If
        End Select
    Next
    JsonQuote = quoted & Chr(34)
End Function
%>

<%
Function DatabaseIdentifier(name)
    Dim expression
    Set expression = New RegExp
    expression.Pattern = "^[A-Za-z_][A-Za-z0-9_]*$"
    DatabaseIdentifier = expression.Test(CStr(name))
End Function
%>

<%
Function DatabaseRow(recordset)
    Dim row, field
    Set row = CreateObject("Scripting.Dictionary")
    row.CompareMode = 1
    For Each field In recordset.Fields
        row.Add field.Name, field.Value
    Next
    Set DatabaseRow = row
End Function
%>

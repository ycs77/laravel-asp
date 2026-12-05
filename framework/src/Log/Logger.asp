<%
Class Logger
    Private logPath

    Public Sub Configure(filePath)
        logPath = filePath
    End Sub

    Public Sub Error(errorNumber, errorSource, errorDescription, requestMethod, requestPath)
        Dim files, stream, stamp, message
        stamp = Now()
        message = "[" & Year(stamp) & "-" & Right("0" & Month(stamp), 2) & "-" & _
            Right("0" & Day(stamp), 2) & " " & Right("0" & Hour(stamp), 2) & ":" & _
            Right("0" & Minute(stamp), 2) & ":" & Right("0" & Second(stamp), 2) & _
            "] local.ERROR: " & CleanLogText(requestMethod) & " " & _
            CleanLogText(requestPath) & " ASP " & Hex(errorNumber) & " " & _
            CleanLogText(errorSource) & ": " & CleanLogText(errorDescription)

        Set files = CreateObject("Scripting.FileSystemObject")
        Set stream = files.OpenTextFile(logPath, 8, True)
        stream.WriteLine message
        stream.Close
    End Sub

    Private Function CleanLogText(value)
        CleanLogText = Replace(Replace(Replace(CStr(value), vbCr, " "), vbLf, " "), vbTab, " ")
    End Function
End Class
%>

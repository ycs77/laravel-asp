<%
Sub GenerateKey()
    Dim path, examplePath, contents, lines, line, index, found, currentKey
    Dim shell, command, process, generatedKey
    path = fso.BuildPath(repository, ".env")
    examplePath = fso.BuildPath(repository, ".env.example")
    If fso.FileExists(path) Then
        contents = ReadEnvironmentFile(path)
    Else
        contents = ReadEnvironmentFile(examplePath)
    End If

    lines = Split(Replace(contents, vbCr, ""), vbLf)
    found = False
    For index = 0 To UBound(lines)
        line = Trim(lines(index))
        If Left(line, 8) = "API_KEY=" Then
            currentKey = Mid(line, 9)
            If Len(currentKey) > 0 Then
                WScript.Echo "API_KEY already exists in .env."
                WScript.Quit 1
            End If
            found = True
            Exit For
        End If
    Next

    Set shell = CreateObject("WScript.Shell")
    command = "powershell.exe -NoProfile -NonInteractive -Command " & Chr(34) & _
        "$bytes = New-Object byte[] 32; " & _
        "$rng = [System.Security.Cryptography.RandomNumberGenerator]::Create(); " & _
        "$rng.GetBytes($bytes); $rng.Dispose(); " & _
        "[Convert]::ToBase64String($bytes)" & Chr(34)
    Set process = shell.Exec(command)
    generatedKey = Trim(Replace(Replace(process.StdOut.ReadAll, vbCr, ""), vbLf, ""))
    If process.ExitCode <> 0 Or Len(generatedKey) <> 44 Then
        WScript.Echo "Could not generate API_KEY (exit " & process.ExitCode & _
            ", output length " & Len(generatedKey) & "): " & Trim(process.StdErr.ReadAll)
        WScript.Quit 1
    End If

    If found Then
        lines(index) = "API_KEY=base64:" & generatedKey
        contents = Join(lines, vbCrLf)
    Else
        contents = contents & vbCrLf & "API_KEY=base64:" & generatedKey & vbCrLf
    End If
    WriteEnvironmentFile path, contents
    WScript.Echo "API_KEY written to .env."
End Sub
%>

<%@ Language="VBScript" %>
<!--#include file="app/models/welcome.asp"-->
<!--#include file="app/controllers/welcome.asp"-->
<%
Dim controller, viewMessage
Set controller = New WelcomeController
viewMessage = controller.Index()

Response.ContentType = "text/plain"
%>
<!--#include file="app/views/welcome.asp"-->

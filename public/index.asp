<%@ Language="VBScript" %>
<!--#include file="app/models/user.asp"-->
<!--#include file="app/controllers/welcome.asp"-->
<%
Dim controller, viewUser
Set controller = New WelcomeController
Set viewUser = controller.Index()

Response.ContentType = "text/plain"
%>
<!--#include file="app/views/welcome.asp"-->

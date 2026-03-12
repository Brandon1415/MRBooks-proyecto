<%-- 
    Document   : index
    Created on : 10/03/2026, 16:14:57
    Author     : ASUS
--%>
<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%
    /**
     * index.jsp — MR Books
     * Página de entrada de la aplicación.
     * Redirige al dashboard si hay sesión activa,
     * o al login si no hay sesión.
     */
    if (session.getAttribute("usuario") != null) {
        // Hay sesión activa → ir al dashboard
        response.sendRedirect("vistas/dashboard.jsp");
    } else {
        // Sin sesión → ir al login
        response.sendRedirect("vistas/login.jsp");
    }
%>

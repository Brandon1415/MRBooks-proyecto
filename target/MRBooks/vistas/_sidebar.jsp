<%-- 
    Document   : _sidebar
    Created on : 10/03/2026, 20:19:31
    Author     : ASUS
--%>
<%-- 
    _sidebar.jsp — MR Books
    Fragmento del sidebar de navegación lateral.
    Se incluye en TODOS los módulos con <%@ include file="_sidebar.jsp" %>
    La variable 'moduloActivo' debe definirse antes del include
    para marcar el ítem activo del menú.
    Ejemplo: <% String moduloActivo = "libros"; %>
--%>
<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="modelo.Usuario" %>
<%
    // Obtener el usuario de la sesión para mostrar en el footer del sidebar
    Usuario usuarioSesion = (Usuario) session.getAttribute("usuario");
    String  rolSesion     = (usuarioSesion != null) ? usuarioSesion.getRol() : "";
    // Obtener la inicial del nombre para el avatar
    String inicialAvatar  = (usuarioSesion != null && !usuarioSesion.getNombre().isEmpty())
                            ? String.valueOf(usuarioSesion.getNombre().charAt(0)).toUpperCase() : "U";
%>
<!-- ═══════════════════════════════════════════════════════
     SIDEBAR DE NAVEGACIÓN
═══════════════════════════════════════════════════════ -->
<meta name="ctx" content="${pageContext.request.contextPath}">
<nav class="sidebar" id="sidebar">

    <!-- Header: logo y nombre de la app -->
    <div class="sidebar-header">
        <div class="sidebar-logo">📚</div>
        <span class="sidebar-nombre">MR Books</span>
    </div>

    <!-- Menú principal de navegación -->
    <div class="sidebar-nav">

        <!-- Sección: Principal -->
        <div class="sidebar-seccion-label">Principal</div>

        <!-- Dashboard -->
        <a href="dashboard.jsp"
           class="sidebar-item <%= "dashboard".equals(moduloActivo) ? "activo" : "" %>">
            <span class="sidebar-item-icono">🏠</span>
            <span class="sidebar-item-texto">Dashboard</span>
        </a>

        <!-- Sección: Gestión -->
        <div class="sidebar-seccion-label">Gestión</div>

        <!-- Libros -->
        <a href="libros.jsp"
           class="sidebar-item <%= "libros".equals(moduloActivo) ? "activo" : "" %>">
            <span class="sidebar-item-icono">📖</span>
            <span class="sidebar-item-texto">Catálogo de Libros</span>
        </a>

        <!-- Lectores -->
        <a href="lectores.jsp"
           class="sidebar-item <%= "lectores".equals(moduloActivo) ? "activo" : "" %>">
            <span class="sidebar-item-icono">👤</span>
            <span class="sidebar-item-texto">Lectores</span>
        </a>

        <!-- Préstamos -->
        <a href="prestamos.jsp"
           class="sidebar-item <%= "prestamos".equals(moduloActivo) ? "activo" : "" %>">
            <span class="sidebar-item-icono">📋</span>
            <span class="sidebar-item-texto">Préstamos</span>
        </a>

        <!-- Reservas -->
        <a href="reservas.jsp"
           class="sidebar-item <%= "reservas".equals(moduloActivo) ? "activo" : "" %>">
            <span class="sidebar-item-icono">🔖</span>
            <span class="sidebar-item-texto">Reservas</span>
        </a>

        <!-- Bajas Bibliográficas -->
        <a href="bajas.jsp"
           class="sidebar-item <%= "bajas".equals(moduloActivo) ? "activo" : "" %>">
            <span class="sidebar-item-icono">🗑️</span>
            <span class="sidebar-item-texto">Bajas Bibliográficas</span>
        </a>

        <!-- Sección: Reportes -->
        <div class="sidebar-seccion-label">Reportes</div>

        <!-- Reportes -->
        <a href="reportes.jsp"
           class="sidebar-item <%= "reportes".equals(moduloActivo) ? "activo" : "" %>">
            <span class="sidebar-item-icono">📊</span>
            <span class="sidebar-item-texto">Reportes</span>
        </a>

        <!-- Sección: Admin (solo visible para Administradores) -->
        <% if ("Administrador".equals(rolSesion)) { %>
        <div class="sidebar-seccion-label">Administración</div>
        <a href="usuarios.jsp"
           class="sidebar-item <%= "usuarios".equals(moduloActivo) ? "activo" : "" %>">
            <span class="sidebar-item-icono">⚙️</span>
            <span class="sidebar-item-texto">Usuarios del Sistema</span>
        </a>
        <% } %>

    </div><!-- /.sidebar-nav -->

    <!-- Footer: datos del usuario logueado -->
    <div class="sidebar-footer">
        <!-- Avatar con la inicial del nombre -->
        <div class="sidebar-avatar"><%= inicialAvatar %></div>
        <div class="sidebar-usuario-info">
            <div class="sidebar-usuario-nombre">
                <%= usuarioSesion != null ? usuarioSesion.getNombre() + " " + usuarioSesion.getApellido() : "Usuario" %>
            </div>
            <div class="sidebar-usuario-rol"><%= rolSesion %></div>
        </div>
    </div>

</nav><!-- /.sidebar -->

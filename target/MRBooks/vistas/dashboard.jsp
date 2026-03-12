<%-- 
    Document   : dashboard
    Created on : 10/03/2026, 20:21:17
    Author     : ASUS
--%>

<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="modelo.Usuario, dao.LibroDAO, dao.LectorDAO, dao.PrestamoDAO, dao.ReservaDAO" %>
<%
    /**
     * dashboard.jsp — MR Books
     * Panel principal post-login.
     * Muestra tarjetas de resumen con conteos de cada entidad
     * y el banner de bienvenida al usuario logueado.
     */
    // Verificar sesión activa
    if (session.getAttribute("usuario") == null) {
        response.sendRedirect("login.jsp"); return;
    }
    Usuario usuario = (Usuario) session.getAttribute("usuario");

    // Cargar conteos para las tarjetas del dashboard
    int totalLibros    = new LibroDAO().listarTodos().size();
    int totalLectores  = new LectorDAO().listarTodos().size();
    int totalPrestamos = new PrestamoDAO().listarTodos().size();
    int totalReservas  = new ReservaDAO().listarActivas().size();
    int totalAtrasados = new PrestamoDAO().listarAtrasados().size();

    // Variable para marcar el ítem activo en el sidebar
    String moduloActivo = "dashboard";

    // Obtener mensajes del Servlet (si los hay)
    String msgExito = (String) session.getAttribute("msgExito");
    String msgError = (String) session.getAttribute("msgError");
    session.removeAttribute("msgExito");
    session.removeAttribute("msgError");
%>
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>MR Books — Dashboard</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/global.css">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/dashboard.css">
</head>
<body data-msg-exito="<%= msgExito != null ? msgExito : "" %>"
      data-msg-error="<%= msgError != null ? msgError : "" %>">

<div class="app-layout">

    <!-- Sidebar de navegación -->
    <%@ include file="_sidebar.jsp" %>

    <!-- Contenido principal -->
    <div class="main-contenido">

        <!-- Topbar -->
        <header class="topbar">
            <button class="btn-toggle-sidebar" id="btn-toggle-sidebar">☰</button>
            <span class="topbar-titulo">Dashboard</span>
            <div class="topbar-espaciador"></div>
            <span class="topbar-reloj" id="topbar-reloj"></span>
            <button class="btn-logout" onclick="confirmarLogout()">🚪 Cerrar Sesión</button>
        </header>

        <!-- Área de página -->
        <div class="pagina-contenido">

            <!-- Banner de bienvenida -->
            <div class="dashboard-bienvenida">
                <div>
                    <h2>¡Bienvenido, <%= usuario.getNombre() %>! 👋</h2>
                    <p>Panel de gestión — <%= usuario.getRol() %> · MR Books</p>
                </div>
                <div class="dashboard-bienvenida-icono">📚</div>
            </div>

            <!-- Tarjetas de resumen -->
            <div class="dashboard-cards">

                <!-- Total de libros -->
                <div class="dashboard-card">
                    <div class="dashboard-card-header">
                        <span class="dashboard-card-titulo">Libros en Catálogo</span>
                        <div class="dashboard-card-icono">📖</div>
                    </div>
                    <div class="dashboard-card-numero"><%= totalLibros %></div>
                    <div class="dashboard-card-desc">Títulos registrados</div>
                </div>

                <!-- Total de lectores -->
                <div class="dashboard-card">
                    <div class="dashboard-card-header">
                        <span class="dashboard-card-titulo">Lectores</span>
                        <div class="dashboard-card-icono">👥</div>
                    </div>
                    <div class="dashboard-card-numero"><%= totalLectores %></div>
                    <div class="dashboard-card-desc">Lectores registrados</div>
                </div>

                <!-- Total de préstamos -->
                <div class="dashboard-card">
                    <div class="dashboard-card-header">
                        <span class="dashboard-card-titulo">Préstamos</span>
                        <div class="dashboard-card-icono">📋</div>
                    </div>
                    <div class="dashboard-card-numero"><%= totalPrestamos %></div>
                    <div class="dashboard-card-desc">Préstamos totales</div>
                </div>

                <!-- Reservas activas -->
                <div class="dashboard-card">
                    <div class="dashboard-card-header">
                        <span class="dashboard-card-titulo">Reservas Activas</span>
                        <div class="dashboard-card-icono">🔖</div>
                    </div>
                    <div class="dashboard-card-numero"><%= totalReservas %></div>
                    <div class="dashboard-card-desc">Reservas vigentes</div>
                </div>

                <!-- Préstamos atrasados -->
                <div class="dashboard-card">
                    <div class="dashboard-card-header">
                        <span class="dashboard-card-titulo">Atrasados</span>
                        <div class="dashboard-card-icono">⏰</div>
                    </div>
                    <div class="dashboard-card-numero" style="color:<%= totalAtrasados > 0 ? "var(--rojo-error)" : "var(--morado-oscuro)" %>">
                        <%= totalAtrasados %>
                    </div>
                    <div class="dashboard-card-desc">Préstamos sin devolver</div>
                </div>

            </div><!-- /.dashboard-cards -->

        </div><!-- /.pagina-contenido -->
    </div><!-- /.main-contenido -->
</div><!-- /.app-layout -->

<script src="${pageContext.request.contextPath}/js/global.js"></script>
<script src="${pageContext.request.contextPath}/js/dashboard.js"></script>
</body>
</html>

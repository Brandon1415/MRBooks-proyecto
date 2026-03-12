<%-- 
    Document   : login
    Created on : 10/03/2026, 20:24:25
    Author     : ASUS
--%>
<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%
    /**
     * login.jsp — MR Books
     * Pantalla de autenticación del sistema.
     * Si ya hay sesión activa, redirige al dashboard.
     * El Servlet gestiona la validación y el bloqueo por intentos fallidos.
     */
    if (session.getAttribute("usuario") != null) {
        response.sendRedirect("dashboard.jsp");
        return;
    }
    // Obtener mensajes de error y segundos de bloqueo desde el Servlet
    String errorLogin      = (String)  request.getAttribute("errorLogin");
%>
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>MR Books — Iniciar Sesión</title>
    <!-- CSS global y específico del login -->
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/global.css">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/login.css">
</head>
<body class="login-page">

    <!-- ═══════════════════════════════════════════════════════
         PANEL IZQUIERDO DECORATIVO
    ═══════════════════════════════════════════════════════ -->
    <div class="login-panel-izquierdo">
        <div class="login-logo-contenedor">
            <!-- Ícono animado de libro -->
            <div class="login-icono-libro">📚</div>

            <!-- Nombre de la aplicación -->
            <h1 class="login-titulo-app">MR Books</h1>
            <p class="login-subtitulo-app">Sistema de Gestión Bibliotecaria</p>

            <!-- Decorador de línea -->
            <div class="login-decorador">
                <span></span>
                <em>Acceso Seguro</em>
                <span></span>
            </div>
        </div>
    </div>

    <!-- ═══════════════════════════════════════════════════════
         PANEL DERECHO: FORMULARIO DE LOGIN
    ═══════════════════════════════════════════════════════ -->
    <div class="login-panel-derecho">
        <div class="login-card">

            <!-- Encabezado del formulario -->
            <div class="login-card-header">
                <h2>Bienvenido</h2>
                <p>Ingresa tus credenciales para continuar</p>
            </div>

            <!-- ── ALERTA DE ERROR ── -->
            <% if (errorLogin != null && !errorLogin.isEmpty()) { %>
            <div class="alerta-error-login">
                <span class="alerta-icono">⚠️</span>
                <span><%= errorLogin %></span>
            </div>
            <% } %>
<!-- ── FORMULARIO DE AUTENTICACIÓN ── -->
            <form id="form-login" action="${pageContext.request.contextPath}/MainServlet" method="post">
                <!-- Campo oculto con la acción para el Servlet -->
                <input type="hidden" name="accion" value="login">

                <!-- Campo: Usuario -->
                <div class="campo-grupo">
                    <label for="username">Usuario</label>
                    <div class="campo-input-contenedor">
                        <input
                            type="text"
                            id="username"
                            name="username"
                            placeholder="Ingresa tu usuario"
                            autocomplete="username"
                        >
                    </div>
                </div>

                <!-- Campo: Contraseña -->
                <div class="campo-grupo">
                    <label for="password">Contraseña</label>
                    <div class="campo-input-contenedor">
                        <input
                            type="password"
                            id="password"
                            name="password"
                            placeholder="Ingresa tu contraseña"
                            autocomplete="current-password"
                        >
                        <!-- Botón para mostrar/ocultar contraseña -->
                        <button type="button"
                                id="btn-toggle-pass"
                                class="btn-toggle-password"
                                onclick="togglePassword('password','btn-toggle-pass')"
                                tabindex="-1">
                            👁️
                        </button>
                    </div>
                </div>

                <!-- Botón de acceso -->
                <button
                    type="submit"
                    id="btn-login"
                    class="btn-login">
                    Ingresar al Sistema
                </button>
            </form>

        </div><!-- /.login-card -->
    </div><!-- /.login-panel-derecho -->

    <!-- JS: lógica del login -->
    <script src="${pageContext.request.contextPath}/js/login.js"></script>

</body>
</html>

<%-- 
    Document   : usuarios
    Created on : 10/03/2026, 20:27:05
    Author     : ASUS
--%>
<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="modelo.Usuario, dao.UsuarioDAO, java.util.List" %>
<%
    /**
     * usuarios.jsp — MR Books
     * Módulo exclusivo del Administrador para gestionar usuarios del sistema.
     * Redirige al dashboard si el rol no es Administrador.
     * No permite eliminar el propio usuario logueado.
     */
    if (session.getAttribute("usuario") == null) { response.sendRedirect("login.jsp"); return; }
    Usuario usuario = (Usuario) session.getAttribute("usuario");
    // Acceso exclusivo al Administrador
    if (!"Administrador".equals(usuario.getRol())) { response.sendRedirect("dashboard.jsp"); return; }
    List<Usuario> usuarios = new UsuarioDAO().listarTodos();
    String moduloActivo = "usuarios";
    String msgExito = (String) session.getAttribute("msgExito");
    String msgError = (String) session.getAttribute("msgError");
    session.removeAttribute("msgExito"); session.removeAttribute("msgError");
%>
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8"><meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>MR Books — Usuarios del Sistema</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/global.css">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/dashboard.css">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/formularios.css">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/tablas.css">
</head>
<body data-msg-exito="<%= msgExito != null ? msgExito : "" %>"
      data-msg-error="<%= msgError != null ? msgError : "" %>">
<div class="app-layout">
    <%@ include file="_sidebar.jsp" %>
    <div class="main-contenido">
        <header class="topbar">
            <button class="btn-toggle-sidebar" id="btn-toggle-sidebar">☰</button>
            <span class="topbar-titulo">Usuarios del Sistema</span>
            <div class="topbar-espaciador"></div>
            <span class="topbar-reloj" id="topbar-reloj"></span>
            <button class="btn-logout" onclick="confirmarLogout()">🚪 Cerrar Sesión</button>
        </header>
        <div class="pagina-contenido">
            <div class="modulo-header">
                <div>
                    <h1 class="modulo-titulo">Usuarios del Sistema</h1>
                    <p class="modulo-descripcion">Administración de accesos — solo Administrador</p>
                </div>
                <button class="btn-primario" onclick="nuevoUsuario()">＋ Agregar Usuario</button>
            </div>
            <div class="barra-filtros">
                <div class="busqueda-contenedor">
                    <span class="busqueda-icono">🔍</span>
                    <input type="text" id="busqueda-usuarios" class="busqueda-input"
                           placeholder="Buscar por nombre, username, rol...">
                </div>
                <span class="filtro-contador" id="contador-usuarios">
                    <%= usuarios.size() %> usuario<%= usuarios.size() != 1 ? "s" : "" %>
                </span>
            </div>
            <div class="tabla-contenedor"><div class="tabla-scroll">
                <table class="tabla-datos" id="tabla-usuarios">
                    <thead><tr>
                        <th>#</th><th>Nombre</th><th>Username</th><th>Rol</th>
                        <th class="col-acciones">Acciones</th>
                    </tr></thead>
                    <tbody>
                    <% if (usuarios.isEmpty()) { %>
                        <tr><td colspan="5"><div class="tabla-vacia">
                            <span class="tabla-vacia-icono">⚙️</span>
                            <p class="tabla-vacia-texto">No hay usuarios registrados</p>
                        </div></td></tr>
                    <% } else { for (Usuario u : usuarios) { %>
                        <tr>
                            <td><%= u.getIdUsuario() %></td>
                            <td class="td-dos-lineas">
                                <span class="td-nombre-principal"><%= u.getNombre() %> <%= u.getApellido() %></span>
                            </td>
                            <td><%= u.getUsername() %></td>
                            <td><span class="badge badge-<%= u.getRol().toLowerCase() %>"><%= u.getRol() %></span></td>
                            <td class="col-acciones"><div class="acciones-fila">
                                <button class="btn-editar" title="Editar"
                                    onclick="editarUsuario(<%= u.getIdUsuario() %>,'<%= u.getNombre().replace("'","\\'") %>','<%= u.getApellido().replace("'","\\'") %>','<%= u.getUsername() %>','<%= u.getRol() %>')">✏️</button>
                                <!-- No mostrar botón eliminar para el usuario activo -->
                                <% if (u.getIdUsuario() != usuario.getIdUsuario()) { %>
                                <form id="form-eliminar-usuario-<%= u.getIdUsuario() %>"
                                      action="${pageContext.request.contextPath}/MainServlet" method="post" style="display:none">
                                    <input type="hidden" name="accion" value="eliminarUsuario">
                                    <input type="hidden" name="idUsuario" value="<%= u.getIdUsuario() %>">
                                </form>
                                <button class="btn-eliminar" title="Eliminar"
                                    onclick="confirmarEliminacion('form-eliminar-usuario-<%= u.getIdUsuario() %>','<%= (u.getNombre()+" "+u.getApellido()).replace("'","\\'") %>')">🗑️</button>
                                <% } else { %>
                                <!-- Usuario logueado: botón deshabilitado con tooltip -->
                                <button class="btn-eliminar" disabled title="No puede eliminar su propio usuario"
                                        style="opacity:0.3;cursor:not-allowed">🗑️</button>
                                <% } %>
                            </div></td>
                        </tr>
                    <% } } %>
                    </tbody>
                </table>
            </div></div>
        </div>
    </div>
</div>

<!-- MODAL: AGREGAR / EDITAR USUARIO -->
<div class="modal-overlay" id="modal-usuario" style="display:none">
    <div class="modal">
        <div class="modal-header">
            <h3 class="modal-titulo" id="modal-usuario-titulo">Agregar Usuario</h3>
            <button class="modal-cerrar" onclick="cerrarModal('modal-usuario')">✕</button>
        </div>
        <form id="form-usuario" action="${pageContext.request.contextPath}/MainServlet" method="post">
            <input type="hidden" name="accion"    id="usuario-accion"   value="insertarUsuario">
            <input type="hidden" name="idUsuario" id="usuario-id">
            <div class="modal-body"><div class="form-grid">
                <div class="form-campo">
                    <label for="usuario-nombre">Nombre <span class="requerido">*</span></label>
                    <input type="text" id="usuario-nombre" name="nombre" placeholder="Nombre">
                </div>
                <div class="form-campo">
                    <label for="usuario-apellido">Apellido <span class="requerido">*</span></label>
                    <input type="text" id="usuario-apellido" name="apellido" placeholder="Apellido">
                </div>
                <div class="form-campo">
                    <label for="usuario-username">Username <span class="requerido">*</span></label>
                    <input type="text" id="usuario-username" name="username" placeholder="usuario123">
                </div>
                <div class="form-campo">
                    <label for="usuario-rol">Rol <span class="requerido">*</span></label>
                    <select id="usuario-rol" name="rol">
                        <option value="Empleado">Empleado</option>
                        <option value="Administrador">Administrador</option>
                    </select>
                </div>
                <div class="form-campo form-campo-completo">
                    <label for="usuario-password">Contraseña <span class="requerido">*</span></label>
                    <input type="password" id="usuario-password" name="password"
                           placeholder="Contraseña segura">
                    <span id="hint-password" class="td-detalle" style="display:none;margin-top:4px">
                        Dejar vacío para conservar la contraseña actual
                    </span>
                </div>
            </div></div>
            <div class="modal-footer">
                <button type="button" class="btn-secundario" onclick="cerrarModal('modal-usuario')">Cancelar</button>
                <button type="submit" class="btn-primario">💾 Guardar</button>
            </div>
        </form>
    </div>
</div>

<!-- MODAL DE CONFIRMACIÓN -->
<div class="modal-overlay" id="modal-confirmacion" style="display:none">
    <div class="modal modal-confirmacion">
        <span class="modal-confirmacion-icono">⚠️</span>
        <h3>¿Eliminar usuario?</h3>
        <p>¿Eliminar a <strong id="confirmacion-nombre"></strong>? Esta acción no se puede deshacer.</p>
        <div class="modal-confirmacion-acciones">
            <button class="btn-secundario" onclick="cerrarModal('modal-confirmacion')">Cancelar</button>
            <button class="btn-peligro" id="btn-confirmar-eliminar">Sí, eliminar</button>
        </div>
    </div>
</div>
<script src="${pageContext.request.contextPath}/js/global.js"></script>
<script src="${pageContext.request.contextPath}/js/dashboard.js"></script>
<script src="${pageContext.request.contextPath}/js/modulos.js"></script>
<script>iniciarBusqueda('busqueda-usuarios','tabla-usuarios','contador-usuarios');</script>
</body>
</html>

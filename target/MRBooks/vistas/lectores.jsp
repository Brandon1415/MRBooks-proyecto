<%-- 
    Document   : lectores
    Created on : 10/03/2026, 20:23:03
    Author     : ASUS
--%>

<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="modelo.Usuario, modelo.Lector, dao.LectorDAO, java.util.List" %>
<%
    /**
     * lectores.jsp — MR Books
     * Módulo de gestión de lectores registrados en la biblioteca.
     * Operaciones: agregar, editar, eliminar lector.
     */
    if (session.getAttribute("usuario") == null) {
        response.sendRedirect("login.jsp"); return;
    }
    Usuario usuario = (Usuario) session.getAttribute("usuario");
    List<Lector> lectores = new LectorDAO().listarTodos();
    String moduloActivo = "lectores";
    String msgExito = (String) session.getAttribute("msgExito");
    String msgError = (String) session.getAttribute("msgError");
    session.removeAttribute("msgExito"); session.removeAttribute("msgError");
%>
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>MR Books — Lectores</title>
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
            <span class="topbar-titulo">Lectores</span>
            <div class="topbar-espaciador"></div>
            <span class="topbar-reloj" id="topbar-reloj"></span>
            <button class="btn-logout" onclick="confirmarLogout()">🚪 Cerrar Sesión</button>
        </header>
        <div class="pagina-contenido">
            <div class="modulo-header">
                <div>
                    <h1 class="modulo-titulo">Lectores</h1>
                    <p class="modulo-descripcion">Registro de usuarios de la biblioteca</p>
                </div>
                <button class="btn-primario" onclick="nuevoLector()">＋ Agregar Lector</button>
            </div>
            <div class="barra-filtros">
                <div class="busqueda-contenedor">
                    <span class="busqueda-icono">🔍</span>
                    <input type="text" id="busqueda-lectores" class="busqueda-input"
                           placeholder="Buscar por nombre, apellido, cédula, email...">
                </div>
                <span class="filtro-contador" id="contador-lectores">
                    <%= lectores.size() %> lector<%= lectores.size() != 1 ? "es" : "" %>
                </span>
            </div>
            <div class="tabla-contenedor">
                <div class="tabla-scroll">
                    <table class="tabla-datos" id="tabla-lectores">
                        <thead>
                            <tr>
                                <th>#</th>
                                <th>Nombre</th>
                                <th>Cédula (C.I)</th>
                                <th>Teléfono</th>
                                <th>Email</th>
                                <th>Dirección</th>
                                <th>Registrado</th>
                                <th class="col-acciones">Acciones</th>
                            </tr>
                        </thead>
                        <tbody>
                        <% if (lectores.isEmpty()) { %>
                            <tr><td colspan="8">
                                <div class="tabla-vacia">
                                    <span class="tabla-vacia-icono">👤</span>
                                    <p class="tabla-vacia-texto">No hay lectores registrados</p>
                                    <p class="tabla-vacia-subtexto">Haz clic en "Agregar Lector" para comenzar</p>
                                </div>
                            </td></tr>
                        <% } else { for (Lector l : lectores) { %>
                            <tr>
                                <td><%= l.getIdLector() %></td>
                                <td class="td-dos-lineas">
                                    <span class="td-nombre-principal"><%= l.getNombre() %> <%= l.getApellido() %></span>
                                </td>
                                <td><%= l.getCedula() %></td>
                                <td><%= l.getTelefono() != null ? l.getTelefono() : "—" %></td>
                                <td><%= l.getEmail() != null ? l.getEmail() : "—" %></td>
                                <td><%= l.getDireccion() != null ? l.getDireccion() : "—" %></td>
                                <td><%= l.getFechaRegistro() %></td>
                                <td class="col-acciones">
                                    <div class="acciones-fila">
                                        <button class="btn-editar" title="Editar"
                                            onclick="editarLector(
                                                <%= l.getIdLector() %>,
                                                '<%= l.getNombre().replace("'","\\'") %>',
                                                '<%= l.getApellido().replace("'","\\'") %>',
                                                '<%= l.getCedula() %>',
                                                '<%= l.getTelefono() != null ? l.getTelefono() : "" %>',
                                                '<%= l.getEmail() != null ? l.getEmail().replace("'","\\'") : "" %>',
                                                '<%= l.getDireccion() != null ? l.getDireccion().replace("'","\\'") : "" %>'
                                            )">✏️</button>
                                        <form id="form-eliminar-lector-<%= l.getIdLector() %>"
                                              action="${pageContext.request.contextPath}/MainServlet" method="post" style="display:none">
                                            <input type="hidden" name="accion" value="eliminarLector">
                                            <input type="hidden" name="idLector" value="<%= l.getIdLector() %>">
                                        </form>
                                        <button class="btn-eliminar" title="Eliminar"
                                            onclick="confirmarEliminacion(
                                                'form-eliminar-lector-<%= l.getIdLector() %>',
                                                '<%= (l.getNombre()+" "+l.getApellido()).replace("'","\\'") %>'
                                            )">🗑️</button>
                                    </div>
                                </td>
                            </tr>
                        <% } } %>
                        </tbody>
                    </table>
                </div>
            </div>
        </div>
    </div>
</div>

<!-- MODAL: AGREGAR / EDITAR LECTOR -->
<div class="modal-overlay" id="modal-lector" style="display:none">
    <div class="modal">
        <div class="modal-header">
            <h3 class="modal-titulo" id="modal-lector-titulo">Agregar Lector</h3>
            <button class="modal-cerrar" onclick="cerrarModal('modal-lector')">✕</button>
        </div>
        <form id="form-lector" action="${pageContext.request.contextPath}/MainServlet" method="post"
              onsubmit="return validarFormLector()">
            <input type="hidden" name="accion"   id="lector-accion" value="insertarLector">
            <input type="hidden" name="idLector" id="lector-id">
            <div class="modal-body">
                <div class="form-grid">
                    <div class="form-campo">
                        <label for="lector-nombre">Nombre <span class="requerido">*</span></label>
                        <input type="text" id="lector-nombre" name="nombre"
                               placeholder="Nombre" oninput="limpiarError(this)">
                    </div>
                    <div class="form-campo">
                        <label for="lector-apellido">Apellido <span class="requerido">*</span></label>
                        <input type="text" id="lector-apellido" name="apellido"
                               placeholder="Apellido" oninput="limpiarError(this)">
                    </div>
                    <div class="form-campo">
                        <label for="lector-cedula">Cédula (C.I) <span class="requerido">*</span></label>
                        <input type="text" id="lector-cedula" name="cedula"
                               placeholder="0000000000" oninput="limpiarError(this)">
                    </div>
                    <div class="form-campo">
                        <label for="lector-telefono">Teléfono <span class="requerido">*</span></label>
                        <input type="text" id="lector-telefono" name="telefono"
                               placeholder="0999999999" oninput="limpiarError(this)">
                    </div>
                    <div class="form-campo">
                        <label for="lector-email">Email</label>
                        <input type="email" id="lector-email" name="email"
                               placeholder="correo@ejemplo.com" oninput="limpiarError(this)">
                    </div>
                    <div class="form-campo">
                        <label for="lector-direccion">Dirección</label>
                        <input type="text" id="lector-direccion" name="direccion"
                               placeholder="Dirección domiciliaria">
                    </div>
                    <div class="form-campo">
                        <label for="lector-fecha-registro">Fecha de Registro <span class="requerido">*</span></label>
                        <input type="date" id="lector-fecha-registro" name="fechaRegistro"
                               oninput="limpiarError(this)">
                    </div>
                </div>
            </div>
            <div class="modal-footer">
                <button type="button" class="btn-secundario" onclick="cerrarModal('modal-lector')">Cancelar</button>
                <button type="submit" class="btn-primario">💾 Guardar</button>
            </div>
        </form>
    </div>
</div>

<!-- MODAL DE CONFIRMACIÓN -->
<div class="modal-overlay" id="modal-confirmacion" style="display:none">
    <div class="modal modal-confirmacion">
        <span class="modal-confirmacion-icono">⚠️</span>
        <h3>¿Eliminar lector?</h3>
        <p>¿Eliminar a <strong id="confirmacion-nombre"></strong>?
           Se eliminarán también sus préstamos y reservas.</p>
        <div class="modal-confirmacion-acciones">
            <button class="btn-secundario" onclick="cerrarModal('modal-confirmacion')">Cancelar</button>
            <button class="btn-peligro" id="btn-confirmar-eliminar">Sí, eliminar</button>
        </div>
    </div>
</div>

<script src="${pageContext.request.contextPath}/js/global.js"></script>
<script src="${pageContext.request.contextPath}/js/dashboard.js"></script>
<script src="${pageContext.request.contextPath}/js/modulos.js"></script>
<script>iniciarBusqueda('busqueda-lectores', 'tabla-lectores', 'contador-lectores');</script>
</body>
</html>

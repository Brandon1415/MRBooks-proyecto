<%-- 
    Document   : reservas
    Created on : 10/03/2026, 20:25:46
    Author     : ASUS
--%>

<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="modelo.*, dao.*, java.util.List" %>
<%
    if (session.getAttribute("usuario") == null) { response.sendRedirect("login.jsp"); return; }
    Usuario usuario = (Usuario) session.getAttribute("usuario");
    List<Reserva> reservas = new ReservaDAO().listarTodos();
    List<Lector>  lectores = new LectorDAO().listarTodos();
    List<Libro>   libros   = new LibroDAO().listarDisponibles();
    String moduloActivo = "reservas";
    String msgExito = (String) session.getAttribute("msgExito");
    String msgError = (String) session.getAttribute("msgError");
    session.removeAttribute("msgExito"); session.removeAttribute("msgError");
%>
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8"><meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>MR Books — Reservas</title>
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
            <span class="topbar-titulo">Reservas</span>
            <div class="topbar-espaciador"></div>
            <span class="topbar-reloj" id="topbar-reloj"></span>
            <button class="btn-logout" onclick="confirmarLogout()">🚪 Cerrar Sesión</button>
        </header>
        <div class="pagina-contenido">
            <div class="modulo-header">
                <div>
                    <h1 class="modulo-titulo">Reservas</h1>
                    <p class="modulo-descripcion">Gestión de reservas de libros</p>
                </div>
                <button class="btn-primario" onclick="nuevaReserva()">＋ Registrar Reserva</button>
            </div>
            <div class="barra-filtros">
                <div class="busqueda-contenedor">
                    <span class="busqueda-icono">🔍</span>
                    <input type="text" id="busqueda-reservas" class="busqueda-input"
                           placeholder="Buscar por lector, libro, estado...">
                </div>
                <span class="filtro-contador" id="contador-reservas">
                    <%= reservas.size() %> reserva<%= reservas.size() != 1 ? "s" : "" %>
                </span>
            </div>
            <div class="tabla-contenedor"><div class="tabla-scroll">
                <table class="tabla-datos" id="tabla-reservas">
                    <thead><tr>
                        <th>#</th><th>Lector</th><th>Libro</th><th>Empleado</th>
                        <th>Fecha Reserva</th><th>Expira</th><th>Estado</th>
                        <th class="col-acciones">Acciones</th>
                    </tr></thead>
                    <tbody>
                    <% if (reservas.isEmpty()) { %>
                        <tr><td colspan="8"><div class="tabla-vacia">
                            <span class="tabla-vacia-icono">🔖</span>
                            <p class="tabla-vacia-texto">No hay reservas registradas</p>
                        </div></td></tr>
                    <% } else { for (Reserva r : reservas) { %>
                        <tr>
                            <td><%= r.getIdReserva() %></td>
                            <td class="td-dos-lineas">
                                <span class="td-nombre-principal"><%= r.getNombreLector() != null ? r.getNombreLector() : "—" %></span>
                                <span class="td-detalle"><%= r.getCedulaLector() != null ? r.getCedulaLector() : "" %></span>
                            </td>
                            <td><%= r.getTituloLibro() != null ? r.getTituloLibro() : "—" %></td>
                            <td><%= r.getNombreEmpleado() != null ? r.getNombreEmpleado() : "—" %></td>
                            <td><%= r.getFechaReserva() %></td>
                            <td><%= r.getFechaExpiracion() %></td>
                            <td><span class="badge badge-<%= r.getEstado() %>"><%= r.getEstado() %></span></td>
                            <td class="col-acciones"><div class="acciones-fila">
                                <button class="btn-editar" title="Editar"
                                    onclick="editarReserva(<%= r.getIdReserva() %>,<%= r.getIdLibro() %>,'<%= r.getFechaReserva() %>','<%= r.getFechaExpiracion() %>','<%= r.getEstado() %>')">✏️</button>
                                <form id="form-eliminar-reserva-<%= r.getIdReserva() %>"
                                      action="${pageContext.request.contextPath}/MainServlet" method="post" style="display:none">
                                    <input type="hidden" name="accion" value="eliminarReserva">
                                    <input type="hidden" name="idReserva" value="<%= r.getIdReserva() %>">
                                </form>
                                <button class="btn-eliminar" title="Eliminar"
                                    onclick="confirmarEliminacion('form-eliminar-reserva-<%= r.getIdReserva() %>','Reserva #<%= r.getIdReserva() %>')">🗑️</button>
                            </div></td>
                        </tr>
                    <% } } %>
                    </tbody>
                </table>
            </div></div>
        </div>
    </div>
</div>

<!-- MODAL: REGISTRAR / EDITAR RESERVA -->
<div class="modal-overlay" id="modal-reserva" style="display:none">
    <div class="modal">
        <div class="modal-header">
            <h3 class="modal-titulo" id="modal-reserva-titulo">Registrar Reserva</h3>
            <button class="modal-cerrar" onclick="cerrarModal('modal-reserva')">✕</button>
        </div>
        <form id="form-reserva" action="${pageContext.request.contextPath}/MainServlet" method="post">
            <input type="hidden" name="accion"    id="reserva-accion"   value="insertarReserva">
            <input type="hidden" name="idReserva" id="reserva-id">
            <input type="hidden" name="idLibro"   id="reserva-id-libro">
            <input type="hidden" name="idUsuario" value="<%= usuario.getIdUsuario() %>">
            <div class="modal-body"><div class="form-grid">
                <div class="form-campo form-campo-completo">
                    <label for="reserva-id-lector">Lector <span class="requerido">*</span></label>
                    <select id="reserva-id-lector" name="idLector">
                        <option value="">— Seleccionar lector —</option>
                        <% for (Lector l : lectores) { %>
                        <option value="<%= l.getIdLector() %>"><%= l.getNombre() %> <%= l.getApellido() %> — CI: <%= l.getCedula() %></option>
                        <% } %>
                    </select>
                </div>
                <div class="form-campo form-campo-completo">
                    <label for="reserva-id-libro-sel">Libro <span class="requerido">*</span></label>
                    <select id="reserva-id-libro-sel" name="idLibroSel"
                            onchange="document.getElementById('reserva-id-libro').value=this.value">
                        <option value="">— Seleccionar libro disponible —</option>
                        <% for (Libro lb : libros) { %>
                        <option value="<%= lb.getIdLibro() %>"><%= lb.getTitulo() %> (disp: <%= lb.getCantidadDisponible() %>)</option>
                        <% } %>
                    </select>
                </div>
                <div class="form-campo">
                    <label for="reserva-fecha">Fecha de Reserva <span class="requerido">*</span></label>
                    <input type="date" id="reserva-fecha" name="fechaReserva">
                </div>
                <div class="form-campo">
                    <label for="reserva-fecha-expiracion">Fecha de Expiración <span class="requerido">*</span></label>
                    <input type="date" id="reserva-fecha-expiracion" name="fechaExpiracion">
                </div>
                <div class="form-campo form-campo-completo">
                    <label for="reserva-estado">Estado</label>
                    <select id="reserva-estado" name="estado">
                        <option value="activa">Activa</option>
                        <option value="cancelada">Cancelada</option>
                        <option value="completada">Completada</option>
                    </select>
                </div>
            </div></div>
            <div class="modal-footer">
                <button type="button" class="btn-secundario" onclick="cerrarModal('modal-reserva')">Cancelar</button>
                <button type="submit" class="btn-primario">💾 Guardar</button>
            </div>
        </form>
    </div>
</div>

<!-- MODAL DE CONFIRMACIÓN -->
<div class="modal-overlay" id="modal-confirmacion" style="display:none">
    <div class="modal modal-confirmacion">
        <span class="modal-confirmacion-icono">⚠️</span>
        <h3>¿Eliminar reserva?</h3>
        <p>¿Eliminar <strong id="confirmacion-nombre"></strong>?</p>
        <div class="modal-confirmacion-acciones">
            <button class="btn-secundario" onclick="cerrarModal('modal-confirmacion')">Cancelar</button>
            <button class="btn-peligro" id="btn-confirmar-eliminar">Sí, eliminar</button>
        </div>
    </div>
</div>
<script src="${pageContext.request.contextPath}/js/global.js"></script>
<script src="${pageContext.request.contextPath}/js/dashboard.js"></script>
<script src="${pageContext.request.contextPath}/js/modulos.js"></script>
<script>iniciarBusqueda('busqueda-reservas','tabla-reservas','contador-reservas');</script>
</body>
</html>

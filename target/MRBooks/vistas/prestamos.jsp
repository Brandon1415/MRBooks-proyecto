<%-- 
    Document   : prestamos
    Created on : 10/03/2026, 20:25:07
    Author     : ASUS
--%>

<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="modelo.*, dao.*, java.util.List" %>
<%
    /**
     * prestamos.jsp — MR Books
     * Módulo de gestión de préstamos y devoluciones.
     * La devolución se registra editando el préstamo (sin tabla aparte).
     * Carga lectores y libros disponibles para los selectores del formulario.
     */
    if (session.getAttribute("usuario") == null) {
        response.sendRedirect("login.jsp"); return;
    }
    Usuario usuario = (Usuario) session.getAttribute("usuario");
    List<Prestamo> prestamos = new PrestamoDAO().listarTodos();
    List<Lector>   lectores  = new LectorDAO().listarTodos();
    List<Libro>    libros    = new LibroDAO().listarDisponibles();
    String moduloActivo = "prestamos";
    String msgExito = (String) session.getAttribute("msgExito");
    String msgError = (String) session.getAttribute("msgError");
    session.removeAttribute("msgExito"); session.removeAttribute("msgError");
%>
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>MR Books — Préstamos</title>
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
            <span class="topbar-titulo">Préstamos</span>
            <div class="topbar-espaciador"></div>
            <span class="topbar-reloj" id="topbar-reloj"></span>
            <button class="btn-logout" onclick="confirmarLogout()">🚪 Cerrar Sesión</button>
        </header>
        <div class="pagina-contenido">
            <div class="modulo-header">
                <div>
                    <h1 class="modulo-titulo">Préstamos</h1>
                    <p class="modulo-descripcion">Gestión de préstamos y devoluciones</p>
                </div>
                <button class="btn-primario" onclick="nuevoPrestamo()">＋ Registrar Préstamo</button>
            </div>
            <div class="barra-filtros">
                <div class="busqueda-contenedor">
                    <span class="busqueda-icono">🔍</span>
                    <input type="text" id="busqueda-prestamos" class="busqueda-input"
                           placeholder="Buscar por lector, libro, estado...">
                </div>
                <span class="filtro-contador" id="contador-prestamos">
                    <%= prestamos.size() %> préstamo<%= prestamos.size() != 1 ? "s" : "" %>
                </span>
            </div>
            <div class="tabla-contenedor">
                <div class="tabla-scroll">
                    <table class="tabla-datos" id="tabla-prestamos">
                        <thead>
                            <tr>
                                <th>#</th>
                                <th>Lector</th>
                                <th>Libro</th>
                                <th>Empleado</th>
                                <th>Fecha Préstamo</th>
                                <th>Fecha Esperada</th>
                                <th>Fecha Real</th>
                                <th>Observaciones</th>
                                <th>Estado</th>
                                <th class="col-acciones">Acciones</th>
                            </tr>
                        </thead>
                        <tbody>
                        <% if (prestamos.isEmpty()) { %>
                            <tr><td colspan="9">
                                <div class="tabla-vacia">
                                    <span class="tabla-vacia-icono">📋</span>
                                    <p class="tabla-vacia-texto">No hay préstamos registrados</p>
                                    <p class="tabla-vacia-subtexto">Registra el primer préstamo haciendo clic arriba</p>
                                </div>
                            </td></tr>
                        <% } else { for (Prestamo p : prestamos) { %>
                            <tr>
                                <td><%= p.getIdPrestamo() %></td>
                                <td class="td-dos-lineas">
                                    <span class="td-nombre-principal"><%= p.getNombreLector() != null ? p.getNombreLector() : "—" %></span>
                                    <span class="td-detalle"><%= p.getCedulaLector() != null ? p.getCedulaLector() : "" %></span>
                                </td>
                                <td><%= p.getTituloLibro() != null ? p.getTituloLibro() : "—" %></td>
                                <td><%= p.getNombreEmpleado() != null ? p.getNombreEmpleado() : "—" %></td>
                                <td><%= p.getFechaPrestamo() %></td>
                                <td><%= p.getFechaDevolucionEsperada() %></td>
                                <td><%= p.getFechaDevolucionReal() != null ? p.getFechaDevolucionReal() : "—" %></td>
                                <td><%= p.getObservaciones() != null && !p.getObservaciones().isEmpty() ? p.getObservaciones() : "—" %></td>
                                <td><span class="badge badge-<%= p.getEstado() %>"><%= p.getEstado() %></span></td>
                                <td class="col-acciones">
                                    <div class="acciones-fila">
                                        <button class="btn-editar" title="Editar / Registrar Devolución"
                                            onclick="editarPrestamo(
                                                <%= p.getIdPrestamo() %>,
                                                <%= p.getIdLibro() %>,
                                                '<%= p.getFechaDevolucionEsperada() %>',
                                                '<%= p.getFechaDevolucionReal() != null ? p.getFechaDevolucionReal() : "" %>',
                                                '<%= p.getObservaciones() != null ? p.getObservaciones().replace("'","\\'") : "" %>',
                                                '<%= p.getEstado() %>'
                                            )">✏️</button>
                                        <form id="form-eliminar-prestamo-<%= p.getIdPrestamo() %>"
                                              action="${pageContext.request.contextPath}/MainServlet" method="post" style="display:none">
                                            <input type="hidden" name="accion" value="eliminarPrestamo">
                                            <input type="hidden" name="idPrestamo" value="<%= p.getIdPrestamo() %>">
                                        </form>
                                        <button class="btn-eliminar" title="Eliminar"
                                            onclick="confirmarEliminacion(
                                                'form-eliminar-prestamo-<%= p.getIdPrestamo() %>',
                                                'Préstamo #<%= p.getIdPrestamo() %>'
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

<!-- MODAL: REGISTRAR / EDITAR PRÉSTAMO -->
<div class="modal-overlay" id="modal-prestamo" style="display:none">
    <div class="modal">
        <div class="modal-header">
            <h3 class="modal-titulo" id="modal-prestamo-titulo">Registrar Préstamo</h3>
            <button class="modal-cerrar" onclick="cerrarModal('modal-prestamo')">✕</button>
        </div>
        <form id="form-prestamo" action="${pageContext.request.contextPath}/MainServlet" method="post"
              onsubmit="return validarFormPrestamo()">
            <input type="hidden" name="accion"     id="prestamo-accion"   value="insertarPrestamo">
            <input type="hidden" name="idPrestamo" id="prestamo-id">
            <input type="hidden" name="idLibro"    id="prestamo-id-libro">
            <!-- ID del empleado logueado -->
            <input type="hidden" name="idUsuario"  value="<%= usuario.getIdUsuario() %>">
            <div class="modal-body">
                <div class="form-grid">
                    <!-- Selector de lector -->
                    <div class="form-campo form-campo-completo">
                        <label for="prestamo-id-lector">Lector <span class="requerido">*</span></label>
                        <select id="prestamo-id-lector" name="idLector" oninput="limpiarError(this)">
                            <option value="">— Seleccionar lector —</option>
                            <% for (Lector l : lectores) { %>
                            <option value="<%= l.getIdLector() %>">
                                <%= l.getNombre() %> <%= l.getApellido() %> — CI: <%= l.getCedula() %>
                            </option>
                            <% } %>
                        </select>
                    </div>
                    <!-- Selector de libro disponible -->
                    <div class="form-campo form-campo-completo">
                        <label for="prestamo-id-libro-sel">Libro <span class="requerido">*</span></label>
                        <select id="prestamo-id-libro-sel" name="idLibroSel"
                                onchange="document.getElementById('prestamo-id-libro').value=this.value"
                                oninput="limpiarError(this)">
                            <option value="">— Seleccionar libro disponible —</option>
                            <% for (Libro lb : libros) { %>
                            <option value="<%= lb.getIdLibro() %>">
                                <%= lb.getTitulo() %> — <%= lb.getAutor() %>
                                (disponibles: <%= lb.getCantidadDisponible() %>)
                            </option>
                            <% } %>
                        </select>
                    </div>
                    <!-- Fecha de préstamo -->
                    <div class="form-campo">
                        <label for="prestamo-fecha">Fecha de Préstamo <span class="requerido">*</span></label>
                        <input type="date" id="prestamo-fecha" name="fechaPrestamo"
                               oninput="limpiarError(this)">
                    </div>
                    <!-- Fecha de devolución esperada -->
                    <div class="form-campo">
                        <label for="prestamo-fecha-esperada">Fecha Devolución Esperada <span class="requerido">*</span></label>
                        <input type="date" id="prestamo-fecha-esperada" name="fechaDevolucionEsperada"
                               oninput="limpiarError(this)">
                    </div>
                    <!-- Fecha de devolución real (al registrar devolución) -->
                    <div class="form-campo">
                        <label for="prestamo-fecha-real">Fecha Devolución Real</label>
                        <input type="date" id="prestamo-fecha-real" name="fechaDevolucionReal">
                    </div>
                    <!-- Estado del préstamo -->
                    <div class="form-campo">
                        <label for="prestamo-estado">Estado</label>
                        <select id="prestamo-estado" name="estado">
                            <option value="activo">Activo</option>
                            <option value="devuelto">Devuelto</option>
                            <option value="atrasado">Atrasado</option>
                        </select>
                    </div>
                    <!-- Observaciones -->
                    <div class="form-campo form-campo-completo">
                        <label for="prestamo-observaciones">Observaciones</label>
                        <textarea id="prestamo-observaciones" name="observaciones"
                                  placeholder="Notas adicionales sobre el préstamo o devolución..."></textarea>
                    </div>
                </div>
            </div>
            <div class="modal-footer">
                <button type="button" class="btn-secundario" onclick="cerrarModal('modal-prestamo')">Cancelar</button>
                <button type="submit" class="btn-primario">💾 Guardar</button>
            </div>
        </form>
    </div>
</div>

<!-- MODAL DE CONFIRMACIÓN -->
<div class="modal-overlay" id="modal-confirmacion" style="display:none">
    <div class="modal modal-confirmacion">
        <span class="modal-confirmacion-icono">⚠️</span>
        <h3>¿Eliminar préstamo?</h3>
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
<script>iniciarBusqueda('busqueda-prestamos', 'tabla-prestamos', 'contador-prestamos');</script>
</body>
</html>

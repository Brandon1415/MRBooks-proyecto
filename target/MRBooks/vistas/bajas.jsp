<%-- 
    Document   : bajas
    Created on : 10/03/2026, 20:20:06
    Author     : ASUS
--%>
<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="modelo.*, dao.*, java.util.List" %>
<%
    if (session.getAttribute("usuario") == null) { response.sendRedirect("login.jsp"); return; }
    Usuario usuario = (Usuario) session.getAttribute("usuario");
    List<BajaBibliografica> bajas  = new BajaDAO().listarTodos();
    List<Libro>             libros = new LibroDAO().listarTodos();
    String moduloActivo = "bajas";
    String msgExito = (String) session.getAttribute("msgExito");
    String msgError = (String) session.getAttribute("msgError");
    session.removeAttribute("msgExito"); session.removeAttribute("msgError");
%>
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8"><meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>MR Books — Bajas Bibliográficas</title>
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
            <span class="topbar-titulo">Bajas Bibliográficas</span>
            <div class="topbar-espaciador"></div>
            <span class="topbar-reloj" id="topbar-reloj"></span>
            <button class="btn-logout" onclick="confirmarLogout()">🚪 Cerrar Sesión</button>
        </header>
        <div class="pagina-contenido">
            <div class="modulo-header">
                <div>
                    <h1 class="modulo-titulo">Bajas Bibliográficas</h1>
                    <p class="modulo-descripcion">Registro de libros retirados del catálogo</p>
                </div>
                <button class="btn-primario" onclick="nuevaBaja()">＋ Registrar Baja</button>
            </div>
            <div class="barra-filtros">
                <div class="busqueda-contenedor">
                    <span class="busqueda-icono">🔍</span>
                    <input type="text" id="busqueda-bajas" class="busqueda-input"
                           placeholder="Buscar por libro, motivo, empleado...">
                </div>
                <span class="filtro-contador" id="contador-bajas">
                    <%= bajas.size() %> baja<%= bajas.size() != 1 ? "s" : "" %>
                </span>
            </div>
            <div class="tabla-contenedor"><div class="tabla-scroll">
                <table class="tabla-datos" id="tabla-bajas">
                    <thead><tr>
                        <th>#</th><th>Libro</th><th>Motivo</th><th>Estado Anterior</th>
                        <th>Fecha Baja</th><th>Registrado por</th>
                        <th class="col-acciones">Acciones</th>
                    </tr></thead>
                    <tbody>
                    <% if (bajas.isEmpty()) { %>
                        <tr><td colspan="7"><div class="tabla-vacia">
                            <span class="tabla-vacia-icono">🗑️</span>
                            <p class="tabla-vacia-texto">No hay bajas registradas</p>
                        </div></td></tr>
                    <% } else { for (BajaBibliografica b : bajas) { %>
                        <tr>
                            <td><%= b.getIdBaja() %></td>
                            <td><%= b.getTituloLibro() != null ? b.getTituloLibro() : "—" %></td>
                            <td><%= b.getMotivo() %></td>
                            <td><span class="badge badge-<%= b.getEstadoAnterior() %>"><%= b.getEstadoAnterior() %></span></td>
                            <td><%= b.getFechaBaja() %></td>
                            <td><%= b.getNombreEmpleado() != null ? b.getNombreEmpleado() : "—" %></td>
                            <td class="col-acciones"><div class="acciones-fila">
                                <button class="btn-editar" title="Editar"
                                    onclick="editarBaja(<%= b.getIdBaja() %>,<%= b.getIdLibro() %>,'<%= b.getFechaBaja() %>','<%= b.getMotivo().replace("'","\\'") %>','<%= b.getEstadoAnterior() %>')">✏️</button>
                                <form id="form-eliminar-baja-<%= b.getIdBaja() %>"
                                      action="${pageContext.request.contextPath}/MainServlet" method="post" style="display:none">
                                    <input type="hidden" name="accion" value="eliminarBaja">
                                    <input type="hidden" name="idBaja" value="<%= b.getIdBaja() %>">
                                </form>
                                <button class="btn-eliminar" title="Eliminar"
                                    onclick="confirmarEliminacion('form-eliminar-baja-<%= b.getIdBaja() %>','Baja #<%= b.getIdBaja() %>')">🗑️</button>
                            </div></td>
                        </tr>
                    <% } } %>
                    </tbody>
                </table>
            </div></div>
        </div>
    </div>
</div>

<!-- MODAL: REGISTRAR / EDITAR BAJA -->
<div class="modal-overlay" id="modal-baja" style="display:none">
    <div class="modal">
        <div class="modal-header">
            <h3 class="modal-titulo" id="modal-baja-titulo">Registrar Baja</h3>
            <button class="modal-cerrar" onclick="cerrarModal('modal-baja')">✕</button>
        </div>
        <form id="form-baja" action="${pageContext.request.contextPath}/MainServlet" method="post">
            <input type="hidden" name="accion"   id="baja-accion"   value="insertarBaja">
            <input type="hidden" name="idBaja"   id="baja-id">
            <input type="hidden" name="idUsuario" value="<%= usuario.getIdUsuario() %>">
            <div class="modal-body"><div class="form-grid">
                <div class="form-campo form-campo-completo">
                    <label for="baja-id-libro">Libro <span class="requerido">*</span></label>
                    <select id="baja-id-libro" name="idLibro">
                        <option value="">— Seleccionar libro —</option>
                        <% for (Libro lb : libros) { %>
                        <option value="<%= lb.getIdLibro() %>">
                            <%= lb.getTitulo() %> (Estado actual: <%= lb.getEstado() %>)
                        </option>
                        <% } %>
                    </select>
                </div>
                <div class="form-campo">
                    <label for="baja-fecha">Fecha de Baja <span class="requerido">*</span></label>
                    <input type="date" id="baja-fecha" name="fechaBaja">
                </div>
                <div class="form-campo">
                    <label for="baja-estado-anterior">Estado Anterior</label>
                    <select id="baja-estado-anterior" name="estadoAnterior">
                        <option value="disponible">Disponible</option>
                        <option value="prestado">Prestado</option>
                        <option value="reservado">Reservado</option>
                    </select>
                </div>
                <div class="form-campo form-campo-completo">
                    <label for="baja-motivo">Motivo de la Baja <span class="requerido">*</span></label>
                    <textarea id="baja-motivo" name="motivo"
                              placeholder="Describa el motivo: deterioro, pérdida, obsolescencia..."></textarea>
                </div>
            </div></div>
            <div class="modal-footer">
                <button type="button" class="btn-secundario" onclick="cerrarModal('modal-baja')">Cancelar</button>
                <button type="submit" class="btn-primario">💾 Guardar</button>
            </div>
        </form>
    </div>
</div>

<!-- MODAL DE CONFIRMACIÓN -->
<div class="modal-overlay" id="modal-confirmacion" style="display:none">
    <div class="modal modal-confirmacion">
        <span class="modal-confirmacion-icono">⚠️</span>
        <h3>¿Eliminar baja?</h3>
        <p>¿Eliminar <strong id="confirmacion-nombre"></strong>?
           El libro volverá a su estado anterior.</p>
        <div class="modal-confirmacion-acciones">
            <button class="btn-secundario" onclick="cerrarModal('modal-confirmacion')">Cancelar</button>
            <button class="btn-peligro" id="btn-confirmar-eliminar">Sí, eliminar</button>
        </div>
    </div>
</div>
<script src="${pageContext.request.contextPath}/js/global.js"></script>
<script src="${pageContext.request.contextPath}/js/dashboard.js"></script>
<script src="${pageContext.request.contextPath}/js/modulos.js"></script>
<script>iniciarBusqueda('busqueda-bajas','tabla-bajas','contador-bajas');</script>
</body>
</html>

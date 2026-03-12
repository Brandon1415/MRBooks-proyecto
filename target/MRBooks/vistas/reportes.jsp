<%-- 
    Document   : reportes
    Created on : 10/03/2026, 20:25:26
    Author     : ASUS
--%>

<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="modelo.*, dao.*, java.util.List" %>
<%
    /**
     * reportes.jsp — MR Books
     * Panel de reportes con sistema de pestañas.
     * Pestañas: Préstamos atrasados, Reservas activas,
     *           Catálogo completo, Bajas bibliográficas.
     * Administrador ve todos los reportes.
     * Empleado ve reportes operativos.
     */
    if (session.getAttribute("usuario") == null) { response.sendRedirect("login.jsp"); return; }
    Usuario usuario = (Usuario) session.getAttribute("usuario");
    // Cargar datos de todos los reportes
    List<Prestamo>          atrasados  = new PrestamoDAO().listarAtrasados();
    List<Reserva>           activas    = new ReservaDAO().listarActivas();
    List<Libro>             catalogo   = new LibroDAO().listarTodos();
    List<BajaBibliografica> bajas      = new BajaDAO().listarTodos();
    List<Prestamo>          prestamos  = new PrestamoDAO().listarTodos();
    String moduloActivo = "reportes";
%>
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8"><meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>MR Books — Reportes</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/global.css">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/dashboard.css">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/formularios.css">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/tablas.css">
</head>
<body>
<div class="app-layout">
    <%@ include file="_sidebar.jsp" %>
    <div class="main-contenido">
        <header class="topbar">
            <button class="btn-toggle-sidebar" id="btn-toggle-sidebar">☰</button>
            <span class="topbar-titulo">Reportes</span>
            <div class="topbar-espaciador"></div>
            <span class="topbar-reloj" id="topbar-reloj"></span>
            <button class="btn-logout" onclick="confirmarLogout()">🚪 Cerrar Sesión</button>
        </header>
        <div class="pagina-contenido">
            <div class="modulo-header">
                <div>
                    <h1 class="modulo-titulo">Reportes</h1>
                    <p class="modulo-descripcion">Consultas y resúmenes operativos del sistema</p>
                </div>
            </div>

            <!-- Sistema de tabs -->
            <div class="tabs-contenedor">
                <div class="tabs-lista">
                    <button class="tab-btn activo" onclick="activarTab('tab-atrasados', this)">
                        ⏰ Préstamos Atrasados
                        <% if (!atrasados.isEmpty()) { %>
                        <span class="badge badge-atrasado"><%= atrasados.size() %></span>
                        <% } %>
                    </button>
                    <button class="tab-btn" onclick="activarTab('tab-reservas', this)">
                        🔖 Reservas Activas
                        <span class="badge badge-activa"><%= activas.size() %></span>
                    </button>
                    <button class="tab-btn" onclick="activarTab('tab-catalogo', this)">
                        📖 Catálogo Completo
                    </button>
                    <button class="tab-btn" onclick="activarTab('tab-bajas', this)">
                        🗑️ Bajas Bibliográficas
                    </button>
                    <button class="tab-btn" onclick="activarTab('tab-prestamos', this)">
                        📋 Todos los Préstamos
                    </button>
                </div>
            </div>

            <!-- ── TAB 1: PRÉSTAMOS ATRASADOS ── -->
            <div class="tab-panel activo" id="tab-atrasados">
                <div class="tabla-contenedor"><div class="tabla-scroll">
                    <table class="tabla-datos">
                        <thead><tr>
                            <th>#</th><th>Lector</th><th>Libro</th>
                            <th>Fecha Esperada</th><th>Días de Atraso</th><th>Estado</th>
                        </tr></thead>
                        <tbody>
                        <% if (atrasados.isEmpty()) { %>
                            <tr><td colspan="6"><div class="tabla-vacia">
                                <span class="tabla-vacia-icono">✅</span>
                                <p class="tabla-vacia-texto">No hay préstamos atrasados</p>
                                <p class="tabla-vacia-subtexto">¡Todo al día!</p>
                            </div></td></tr>
                        <% } else { for (Prestamo p : atrasados) { %>
                            <tr>
                                <td><%= p.getIdPrestamo() %></td>
                                <td class="td-dos-lineas">
                                    <span class="td-nombre-principal"><%= p.getNombreLector() != null ? p.getNombreLector() : "—" %></span>
                                    <span class="td-detalle"><%= p.getCedulaLector() != null ? p.getCedulaLector() : "" %></span>
                                </td>
                                <td><%= p.getTituloLibro() != null ? p.getTituloLibro() : "—" %></td>
                                <td><%= p.getFechaDevolucionEsperada() %></td>
                                <td style="color:var(--rojo-error);font-weight:700">
                                    <%= p.getDiasAtraso() %> día<%= p.getDiasAtraso() != 1 ? "s" : "" %>
                                </td>
                                <td><span class="badge badge-atrasado">Atrasado</span></td>
                            </tr>
                        <% } } %>
                        </tbody>
                    </table>
                </div></div>
            </div>

            <!-- ── TAB 2: RESERVAS ACTIVAS ── -->
            <div class="tab-panel" id="tab-reservas">
                <div class="tabla-contenedor"><div class="tabla-scroll">
                    <table class="tabla-datos">
                        <thead><tr>
                            <th>#</th><th>Lector</th><th>Libro</th>
                            <th>Fecha Reserva</th><th>Expira</th><th>Estado</th>
                        </tr></thead>
                        <tbody>
                        <% if (activas.isEmpty()) { %>
                            <tr><td colspan="6"><div class="tabla-vacia">
                                <span class="tabla-vacia-icono">🔖</span>
                                <p class="tabla-vacia-texto">No hay reservas activas</p>
                            </div></td></tr>
                        <% } else { for (Reserva r : activas) { %>
                            <tr>
                                <td><%= r.getIdReserva() %></td>
                                <td class="td-dos-lineas">
                                    <span class="td-nombre-principal"><%= r.getNombreLector() != null ? r.getNombreLector() : "—" %></span>
                                    <span class="td-detalle"><%= r.getCedulaLector() != null ? r.getCedulaLector() : "" %></span>
                                </td>
                                <td><%= r.getTituloLibro() != null ? r.getTituloLibro() : "—" %></td>
                                <td><%= r.getFechaReserva() %></td>
                                <td><%= r.getFechaExpiracion() %></td>
                                <td><span class="badge badge-activa">Activa</span></td>
                            </tr>
                        <% } } %>
                        </tbody>
                    </table>
                </div></div>
            </div>

            <!-- ── TAB 3: CATÁLOGO COMPLETO ── -->
            <div class="tab-panel" id="tab-catalogo">
                <div class="tabla-contenedor"><div class="tabla-scroll">
                    <table class="tabla-datos">
                        <thead><tr>
                            <th>#</th><th>Título</th><th>Autor</th><th>Categoría</th>
                            <th>Total</th><th>Disponibles</th><th>Estado</th>
                        </tr></thead>
                        <tbody>
                        <% for (Libro lb : catalogo) { %>
                            <tr>
                                <td><%= lb.getIdLibro() %></td>
                                <td class="td-dos-lineas">
                                    <span class="td-nombre-principal"><%= lb.getTitulo() %></span>
                                    <span class="td-detalle"><%= lb.getEditorial() %> · <%= lb.getAnioPublicacion() %></span>
                                </td>
                                <td><%= lb.getAutor() %></td>
                                <td><%= lb.getCategoria() %></td>
                                <td><%= lb.getCantidadTotal() %></td>
                                <td><%= lb.getCantidadDisponible() %></td>
                                <td><span class="badge badge-<%= lb.getEstado() %>"><%= lb.getEstado() %></span></td>
                            </tr>
                        <% } %>
                        </tbody>
                    </table>
                </div></div>
            </div>

            <!-- ── TAB 4: BAJAS BIBLIOGRÁFICAS ── -->
            <div class="tab-panel" id="tab-bajas">
                <div class="tabla-contenedor"><div class="tabla-scroll">
                    <table class="tabla-datos">
                        <thead><tr>
                            <th>#</th><th>Libro</th><th>Motivo</th>
                            <th>Estado Anterior</th><th>Fecha</th><th>Registrado por</th>
                        </tr></thead>
                        <tbody>
                        <% if (bajas.isEmpty()) { %>
                            <tr><td colspan="6"><div class="tabla-vacia">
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
                            </tr>
                        <% } } %>
                        </tbody>
                    </table>
                </div></div>
            </div>

            <!-- ── TAB 5: TODOS LOS PRÉSTAMOS ── -->
            <div class="tab-panel" id="tab-prestamos">
                <div class="tabla-contenedor"><div class="tabla-scroll">
                    <table class="tabla-datos">
                        <thead><tr>
                            <th>#</th><th>Lector</th><th>Libro</th>
                            <th>Empleado</th><th>F. Préstamo</th>
                            <th>F. Esperada</th><th>F. Real</th><th>Estado</th>
                        </tr></thead>
                        <tbody>
                        <% if (prestamos.isEmpty()) { %>
                            <tr><td colspan="8"><div class="tabla-vacia">
                                <span class="tabla-vacia-icono">📋</span>
                                <p class="tabla-vacia-texto">No hay préstamos registrados</p>
                            </div></td></tr>
                        <% } else { for (Prestamo p : prestamos) { %>
                            <tr>
                                <td><%= p.getIdPrestamo() %></td>
                                <td><%= p.getNombreLector() != null ? p.getNombreLector() : "—" %></td>
                                <td><%= p.getTituloLibro() != null ? p.getTituloLibro() : "—" %></td>
                                <td><%= p.getNombreEmpleado() != null ? p.getNombreEmpleado() : "—" %></td>
                                <td><%= p.getFechaPrestamo() %></td>
                                <td><%= p.getFechaDevolucionEsperada() %></td>
                                <td><%= p.getFechaDevolucionReal() != null ? p.getFechaDevolucionReal() : "—" %></td>
                                <td><span class="badge badge-<%= p.getEstado() %>"><%= p.getEstado() %></span></td>
                            </tr>
                        <% } } %>
                        </tbody>
                    </table>
                </div></div>
            </div>

        </div>
    </div>
</div>
<script src="${pageContext.request.contextPath}/js/global.js"></script>
<script src="${pageContext.request.contextPath}/js/dashboard.js"></script>
<script src="${pageContext.request.contextPath}/js/modulos.js"></script>
</body>
</html>

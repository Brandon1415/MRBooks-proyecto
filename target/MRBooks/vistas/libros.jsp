<%-- 
    Document   : libros
    Created on : 10/03/2026, 20:23:23
    Author     : ASUS
--%>

<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="modelo.Usuario, modelo.Libro, dao.LibroDAO, java.util.List" %>
<%
    /**
     * libros.jsp — MR Books
     * Módulo de gestión del catálogo de libros.
     * Muestra todos los libros en una tabla con opciones CRUD.
     * Operaciones: agregar, editar, eliminar libro.
     */
    if (session.getAttribute("usuario") == null) {
        response.sendRedirect("login.jsp"); return;
    }
    Usuario usuario = (Usuario) session.getAttribute("usuario");

    // Cargar la lista completa de libros desde la BD
    LibroDAO libroDAO = new LibroDAO();
    List<Libro> libros = libroDAO.listarTodos();

    String moduloActivo = "libros";

    // Recuperar y limpiar mensajes del Servlet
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
    <title>MR Books — Libros</title>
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
            <span class="topbar-titulo">Catálogo de Libros</span>
            <div class="topbar-espaciador"></div>
            <span class="topbar-reloj" id="topbar-reloj"></span>
            <button class="btn-logout" onclick="confirmarLogout()">🚪 Cerrar Sesión</button>
        </header>

        <div class="pagina-contenido">

            <!-- Encabezado del módulo -->
            <div class="modulo-header">
                <div>
                    <h1 class="modulo-titulo">Catálogo de Libros</h1>
                    <p class="modulo-descripcion">Gestión del inventario bibliográfico</p>
                </div>
                <button class="btn-primario" onclick="nuevoLibro()">
                    ＋ Agregar Libro
                </button>
            </div>

            <!-- Barra de filtros y búsqueda -->
            <div class="barra-filtros">
                <div class="busqueda-contenedor">
                    <span class="busqueda-icono">🔍</span>
                    <input type="text" id="busqueda-libros" class="busqueda-input"
                           placeholder="Buscar por título, autor, ISBN, categoría...">
                </div>
                <span class="filtro-contador" id="contador-libros">
                    <%= libros.size() %> libro<%= libros.size() != 1 ? "s" : "" %>
                </span>
            </div>

            <!-- Tabla de libros -->
            <div class="tabla-contenedor">
                <div class="tabla-scroll">
                    <table class="tabla-datos" id="tabla-libros">
                        <thead>
                            <tr>
                                <th>#</th>
                                <th>Título</th>
                                <th>ISBN</th>
                                <th>Autor</th>
                                <th>Categoría</th>
                                <th>Editorial</th>
                                <th>Año</th>
                                <th>Total</th>
                                <th>Disponibles</th>
                                <th>Estado</th>
                                <th class="col-acciones">Acciones</th>
                            </tr>
                        </thead>
                        <tbody>
                        <% if (libros.isEmpty()) { %>
                            <tr>
                                <td colspan="11">
                                    <div class="tabla-vacia">
                                        <span class="tabla-vacia-icono">📚</span>
                                        <p class="tabla-vacia-texto">No hay libros en el catálogo</p>
                                        <p class="tabla-vacia-subtexto">Haz clic en "Agregar Libro" para registrar el primero</p>
                                    </div>
                                </td>
                            </tr>
                        <% } else { %>
                            <% for (Libro lb : libros) { %>
                            <tr>
                                <td><%= lb.getIdLibro() %></td>
                                <td class="td-dos-lineas">
                                    <span class="td-nombre-principal"><%= lb.getTitulo() %></span>
                                </td>
                                <td><%= lb.getIsbn() %></td>
                                <td><%= lb.getAutor() %></td>
                                <td><%= lb.getCategoria() %></td>
                                <td><%= lb.getEditorial() %></td>
                                <td><%= lb.getAnioPublicacion() %></td>
                                <td><%= lb.getCantidadTotal() %></td>
                                <td><%= lb.getCantidadDisponible() %></td>
                                <td>
                                    <span class="badge badge-<%= lb.getEstado() %>">
                                        <%= lb.getEstado() %>
                                    </span>
                                </td>
                                <td class="col-acciones">
                                    <div class="acciones-fila">
                                        <!-- Botón editar: pasa los datos del libro al modal -->
                                        <button class="btn-editar" title="Editar"
                                            onclick="editarLibro(
                                                <%= lb.getIdLibro() %>,
                                                '<%= lb.getTitulo().replace("'","\\'") %>',
                                                '<%= lb.getIsbn() %>',
                                                '<%= lb.getAutor().replace("'","\\'") %>',
                                                '<%= lb.getCategoria().replace("'","\\'") %>',
                                                '<%= lb.getEditorial().replace("'","\\'") %>',
                                                <%= lb.getAnioPublicacion() %>,
                                                <%= lb.getCantidadTotal() %>,
                                                '<%= lb.getEstado() %>'
                                            )">✏️</button>
                                        <!-- Formulario oculto para eliminar este libro -->
                                        <form id="form-eliminar-libro-<%= lb.getIdLibro() %>"
                                              action="${pageContext.request.contextPath}/MainServlet" method="post" style="display:none">
                                            <input type="hidden" name="accion" value="eliminarLibro">
                                            <input type="hidden" name="idLibro" value="<%= lb.getIdLibro() %>">
                                        </form>
                                        <button class="btn-eliminar" title="Eliminar"
                                            onclick="confirmarEliminacion(
                                                'form-eliminar-libro-<%= lb.getIdLibro() %>',
                                                '<%= lb.getTitulo().replace("'","\\'") %>'
                                            )">🗑️</button>
                                    </div>
                                </td>
                            </tr>
                            <% } %>
                        <% } %>
                        </tbody>
                    </table>
                </div>
            </div><!-- /.tabla-contenedor -->

        </div><!-- /.pagina-contenido -->
    </div><!-- /.main-contenido -->
</div><!-- /.app-layout -->

<!-- ═══════════════════════════════════════════════════════
     MODAL: AGREGAR / EDITAR LIBRO
═══════════════════════════════════════════════════════ -->
<div class="modal-overlay" id="modal-libro" style="display:none">
    <div class="modal">
        <div class="modal-header">
            <h3 class="modal-titulo" id="modal-libro-titulo">Agregar Libro</h3>
            <button class="modal-cerrar" onclick="cerrarModal('modal-libro')">✕</button>
        </div>
        <form id="form-libro" action="${pageContext.request.contextPath}/MainServlet" method="post"
              onsubmit="return validarFormLibro()">
            <input type="hidden" name="accion"   id="libro-accion" value="insertarLibro">
            <input type="hidden" name="idLibro"  id="libro-id">
            <div class="modal-body">
                <div class="form-grid">
                    <!-- Título (ancho completo) -->
                    <div class="form-campo form-campo-completo">
                        <label for="libro-titulo">Título <span class="requerido">*</span></label>
                        <input type="text" id="libro-titulo" name="titulo"
                               placeholder="Título del libro" oninput="limpiarError(this)">
                    </div>
                    <!-- ISBN -->
                    <div class="form-campo">
                        <label for="libro-isbn">ISBN <span class="requerido">*</span></label>
                        <input type="text" id="libro-isbn" name="isbn"
                               placeholder="978-XXXXXXXXXX" oninput="limpiarError(this)">
                    </div>
                    <!-- Año de publicación -->
                    <div class="form-campo">
                        <label for="libro-anio">Año de Publicación <span class="requerido">*</span></label>
                        <input type="number" id="libro-anio" name="anioPublicacion"
                               min="1000" max="2099" placeholder="2024" oninput="limpiarError(this)">
                    </div>
                    <!-- Autor -->
                    <div class="form-campo">
                        <label for="libro-autor">Autor <span class="requerido">*</span></label>
                        <input type="text" id="libro-autor" name="autor"
                               placeholder="Nombre del autor" oninput="limpiarError(this)">
                    </div>
                    <!-- Editorial -->
                    <div class="form-campo">
                        <label for="libro-editorial">Editorial <span class="requerido">*</span></label>
                        <input type="text" id="libro-editorial" name="editorial"
                               placeholder="Editorial" oninput="limpiarError(this)">
                    </div>
                    <!-- Categoría -->
                    <div class="form-campo">
                        <label for="libro-categoria">Categoría <span class="requerido">*</span></label>
                        <input type="text" id="libro-categoria" name="categoria"
                               placeholder="Ej: Novela, Ciencia..." oninput="limpiarError(this)">
                    </div>
                    <!-- Cantidad total -->
                    <div class="form-campo">
                        <label for="libro-cantidad">Cantidad Total <span class="requerido">*</span></label>
                        <input type="number" id="libro-cantidad" name="cantidadTotal"
                               min="1" placeholder="1" oninput="limpiarError(this)">
                    </div>
                    <!-- Cantidad disponible -->
                    <div class="form-campo">
                        <label for="libro-cantidad-disp">Cantidad Disponible <span class="requerido">*</span></label>
                        <input type="number" id="libro-cantidad-disp" name="cantidadDisponible"
                               min="0" placeholder="0" oninput="limpiarError(this)">
                    </div>
                    <!-- Estado (solo en edición) -->
                    <div class="form-campo">
                        <label for="libro-estado">Estado</label>
                        <select id="libro-estado" name="estado">
                            <option value="disponible">Disponible</option>
                            <option value="prestado">Prestado</option>
                            <option value="reservado">Reservado</option>
                            <option value="baja">Baja</option>
                        </select>
                    </div>
                </div>
            </div>
            <div class="modal-footer">
                <button type="button" class="btn-secundario" onclick="cerrarModal('modal-libro')">Cancelar</button>
                <button type="submit" class="btn-primario">💾 Guardar</button>
            </div>
        </form>
    </div>
</div>

<!-- ═══════════════════════════════════════════════════════
     MODAL DE CONFIRMACIÓN DE ELIMINACIÓN
═══════════════════════════════════════════════════════ -->
<div class="modal-overlay" id="modal-confirmacion" style="display:none">
    <div class="modal modal-confirmacion">
        <span class="modal-confirmacion-icono">⚠️</span>
        <h3>¿Eliminar libro?</h3>
        <p>¿Estás seguro de que deseas eliminar <strong id="confirmacion-nombre"></strong>?
           Esta acción no se puede deshacer.</p>
        <div class="modal-confirmacion-acciones">
            <button class="btn-secundario" onclick="cerrarModal('modal-confirmacion')">Cancelar</button>
            <button class="btn-peligro" id="btn-confirmar-eliminar">Sí, eliminar</button>
        </div>
    </div>
</div>

<script src="${pageContext.request.contextPath}/js/global.js"></script>
<script src="${pageContext.request.contextPath}/js/dashboard.js"></script>
<script src="${pageContext.request.contextPath}/js/modulos.js"></script>
<script>
    // Iniciar búsqueda en tiempo real sobre la tabla de libros
    iniciarBusqueda('busqueda-libros', 'tabla-libros', 'contador-libros');
</script>
</body>
</html>

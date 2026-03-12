/* 
 * To change this license header, choose License Headers in Project Properties.
 * To change this template file, choose Tools | Templates
 * and open the template in the editor.
 */


/* ============================================================
   modulos.js — MR Books
   Lógica específica de cada módulo CRUD:
   - Cargar datos al abrir modal de edición
   - Establecer fechas por defecto en formularios
   - Validaciones específicas por entidad
   - Limpiar formularios al abrir modal de creación
   - Sistema de tabs para reportes
   ============================================================ */

/* ── MÓDULO: LIBROS ─────────────────────────────────────────── */

/**
 * Carga los datos de un libro en el modal de edición.
 * Los datos llegan como atributos data-* del botón editar de la fila.
 *
 * @param {number} id         - ID del libro
 * @param {string} titulo     - Título del libro
 * @param {string} isbn       - ISBN del libro
 * @param {string} autor      - Autor del libro
 * @param {string} categoria  - Categoría del libro
 * @param {string} editorial  - Editorial del libro
 * @param {number} anio       - Año de publicación
 * @param {number} cantTotal  - Cantidad total de ejemplares
 * @param {string} estado     - Estado actual del libro
 */
function editarLibro(id, titulo, isbn, autor, categoria, editorial, anio, cantTotal, cantDisponible, estado) {
    // Cambiar el título del modal a "Editar Libro"
    document.getElementById('modal-libro-titulo').textContent = 'Editar Libro';

    // Cambiar la acción del formulario a actualizar
    document.getElementById('libro-accion').value = 'actualizarLibro';

    // Cargar los datos del libro en los campos del formulario
    document.getElementById('libro-id').value        = id;
    document.getElementById('libro-titulo').value    = titulo;
    document.getElementById('libro-isbn').value      = isbn;
    document.getElementById('libro-autor').value     = autor;
    document.getElementById('libro-categoria').value = categoria;
    document.getElementById('libro-editorial').value = editorial;
    document.getElementById('libro-anio').value      = anio;
    document.getElementById('libro-cantidad').value      = cantTotal;
    document.getElementById('libro-cantidad-disp').value = cantDisponible;
    document.getElementById('libro-estado').value         = estado;

    abrirModal('modal-libro'); // Abrir el modal de libro
}

/**
 * Limpia el formulario de libro y lo prepara para crear uno nuevo.
 * Se llama al hacer clic en "Agregar Libro".
 */
function nuevoLibro() {
    document.getElementById('modal-libro-titulo').textContent = 'Agregar Libro';
    document.getElementById('libro-accion').value = 'insertarLibro';
    document.getElementById('form-libro').reset();
    document.getElementById('libro-id').value = '';
    abrirModal('modal-libro');
}

/**
 * Valida el formulario de libro antes de enviarlo.
 * @returns {boolean} true si todos los campos requeridos tienen valor
 */
function validarFormLibro() {
    const campos = ['libro-titulo', 'libro-isbn', 'libro-autor',
                    'libro-categoria', 'libro-editorial', 'libro-anio', 'libro-cantidad'];
    let valido = true;
    campos.forEach(function(id) {
        const campo = document.getElementById(id);
        if (campo && !validarRequerido(campo)) valido = false;
    });
    return valido;
}

/* ── MÓDULO: LECTORES ───────────────────────────────────────── */

/**
 * Carga los datos de un lector en el modal de edición.
 *
 * @param {number} id        - ID del lector
 * @param {string} nombre    - Nombre del lector
 * @param {string} apellido  - Apellido del lector
 * @param {string} cedula    - Cédula del lector
 * @param {string} telefono  - Teléfono del lector
 * @param {string} email     - Email del lector
 * @param {string} direccion - Dirección del lector
 */
function editarLector(id, nombre, apellido, cedula, telefono, email, direccion, fechaRegistro) {
    document.getElementById('modal-lector-titulo').textContent = 'Editar Lector';
    document.getElementById('lector-accion').value = 'actualizarLector';

    // Cargar datos del lector en los campos del formulario
    document.getElementById('lector-id').value               = id;
    document.getElementById('lector-nombre').value           = nombre;
    document.getElementById('lector-apellido').value         = apellido;
    document.getElementById('lector-cedula').value           = cedula;
    document.getElementById('lector-telefono').value         = telefono;
    document.getElementById('lector-email').value            = email;
    document.getElementById('lector-direccion').value        = direccion;
    document.getElementById('lector-fecha-registro').value   = fechaRegistro;

    abrirModal('modal-lector');
}

/**
 * Limpia el formulario de lector para crear uno nuevo.
 */
function nuevoLector() {
    document.getElementById('modal-lector-titulo').textContent = 'Agregar Lector';
    document.getElementById('lector-accion').value = 'insertarLector';
    document.getElementById('form-lector').reset();
    document.getElementById('lector-id').value = '';
    abrirModal('modal-lector');
}

/**
 * Valida el formulario de lector antes de enviarlo.
 */
function validarFormLector() {
    const campos = ['lector-nombre', 'lector-apellido', 'lector-cedula', 'lector-telefono'];
    let valido = true;
    campos.forEach(function(id) {
        const campo = document.getElementById(id);
        if (campo && !validarRequerido(campo)) valido = false;
    });
    // Validar email si tiene valor
    const emailCampo = document.getElementById('lector-email');
    if (emailCampo && emailCampo.value.trim() !== '') {
        if (!validarEmail(emailCampo)) valido = false;
    }
    return valido;
}

/* ── MÓDULO: PRÉSTAMOS ──────────────────────────────────────── */

/**
 * Carga los datos de un préstamo en el modal de edición.
 *
 * @param {number} id               - ID del préstamo
 * @param {number} idLibro          - ID del libro prestado
 * @param {string} fechaEsperada    - Fecha de devolución esperada (YYYY-MM-DD)
 * @param {string} fechaReal        - Fecha real de devolución (o vacío si activo)
 * @param {string} observaciones    - Observaciones del préstamo
 * @param {string} estado           - Estado actual del préstamo
 */
function editarPrestamo(id, idLibro, fechaEsperada, fechaReal, observaciones, estado) {
    document.getElementById('modal-prestamo-titulo').textContent = 'Editar Préstamo';
    document.getElementById('prestamo-accion').value = 'actualizarPrestamo';

    // Cargar datos del préstamo en los campos del formulario
    document.getElementById('prestamo-id').value                    = id;
    document.getElementById('prestamo-id-libro').value             = idLibro;
    document.getElementById('prestamo-fecha-esperada').value       = fechaEsperada;
    document.getElementById('prestamo-fecha-real').value           = fechaReal || '';
    document.getElementById('prestamo-observaciones').value        = observaciones || '';
    document.getElementById('prestamo-estado').value               = estado;

    abrirModal('modal-prestamo');
}

/**
 * Limpia el formulario de préstamo y establece la fecha de hoy por defecto.
 */
function nuevoPrestamo() {
    document.getElementById('modal-prestamo-titulo').textContent = 'Registrar Préstamo';
    document.getElementById('prestamo-accion').value = 'insertarPrestamo';
    document.getElementById('form-prestamo').reset();
    document.getElementById('prestamo-id').value = '';

    // Fecha de préstamo = hoy
    const hoy = obtenerFechaHoy();
    document.getElementById('prestamo-fecha').value = hoy;

    // Fecha de devolución esperada = hoy + 7 días por defecto
    const en7dias = obtenerFechaEnDias(7);
    document.getElementById('prestamo-fecha-esperada').value = en7dias;

    abrirModal('modal-prestamo');
}

/**
 * Valida el formulario de préstamo antes de enviarlo.
 */
function validarFormPrestamo() {
    const campos = ['prestamo-id-lector', 'prestamo-id-libro',
                    'prestamo-fecha', 'prestamo-fecha-esperada'];
    let valido = true;
    campos.forEach(function(id) {
        const campo = document.getElementById(id);
        if (campo && !validarRequerido(campo)) valido = false;
    });
    // Validar que fecha esperada sea posterior a fecha de préstamo
    const fechaInicio = document.getElementById('prestamo-fecha');
    const fechaFin    = document.getElementById('prestamo-fecha-esperada');
    if (fechaInicio && fechaFin) {
        if (!validarFechasPrestamo(fechaInicio, fechaFin)) valido = false;
    }
    return valido;
}

/* ── MÓDULO: RESERVAS ───────────────────────────────────────── */

/**
 * Carga los datos de una reserva en el modal de edición.
 *
 * @param {number} id            - ID de la reserva
 * @param {number} idLibro       - ID del libro reservado
 * @param {string} fechaExpiracion - Fecha de expiración (YYYY-MM-DD)
 * @param {string} estado        - Estado actual de la reserva
 */
function editarReserva(id, idLibro, fechaReserva, fechaExpiracion, estado) {
    document.getElementById('modal-reserva-titulo').textContent = 'Editar Reserva';
    document.getElementById('reserva-accion').value = 'actualizarReserva';

    // Cargar datos de la reserva en los campos del formulario
    document.getElementById('reserva-id').value               = id;
    document.getElementById('reserva-id-libro').value         = idLibro;
    document.getElementById('reserva-fecha').value            = fechaReserva;
    document.getElementById('reserva-fecha-expiracion').value = fechaExpiracion;
    document.getElementById('reserva-estado').value           = estado;

    abrirModal('modal-reserva');
}

/**
 * Limpia el formulario de reserva y establece fechas por defecto.
 */
function nuevaReserva() {
    document.getElementById('modal-reserva-titulo').textContent = 'Registrar Reserva';
    document.getElementById('reserva-accion').value = 'insertarReserva';
    document.getElementById('form-reserva').reset();
    document.getElementById('reserva-id').value = '';

    // Fecha de reserva = hoy
    document.getElementById('reserva-fecha').value = obtenerFechaHoy();

    // Fecha de expiración = hoy + 3 días por defecto
    document.getElementById('reserva-fecha-expiracion').value = obtenerFechaEnDias(3);

    abrirModal('modal-reserva');
}

/* ── MÓDULO: BAJAS ──────────────────────────────────────────── */

/**
 * Carga los datos de una baja bibliográfica en el modal de edición.
 *
 * @param {number} id             - ID de la baja
 * @param {number} idLibro        - ID del libro dado de baja
 * @param {string} fechaBaja      - Fecha de la baja (YYYY-MM-DD)
 * @param {string} motivo         - Motivo de la baja
 * @param {string} estadoAnterior - Estado previo del libro
 */
function editarBaja(id, idLibro, fechaBaja, motivo, estadoAnterior) {
    document.getElementById('modal-baja-titulo').textContent = 'Editar Baja';
    document.getElementById('baja-accion').value = 'actualizarBaja';

    // Cargar datos de la baja en los campos del formulario
    document.getElementById('baja-id').value               = id;
    document.getElementById('baja-id-libro').value         = idLibro;
    document.getElementById('baja-fecha').value            = fechaBaja;
    document.getElementById('baja-motivo').value           = motivo;
    document.getElementById('baja-estado-anterior').value  = estadoAnterior;

    abrirModal('modal-baja');
}

/**
 * Limpia el formulario de baja para registrar una nueva.
 */
function nuevaBaja() {
    document.getElementById('modal-baja-titulo').textContent = 'Registrar Baja Bibliográfica';
    document.getElementById('baja-accion').value = 'insertarBaja';
    document.getElementById('form-baja').reset();
    document.getElementById('baja-id').value = '';

    // Fecha de baja = hoy por defecto
    document.getElementById('baja-fecha').value = obtenerFechaHoy();

    abrirModal('modal-baja');
}

/* ── MÓDULO: USUARIOS ───────────────────────────────────────── */

/**
 * Carga los datos de un usuario en el modal de edición.
 *
 * @param {number} id       - ID del usuario
 * @param {string} nombre   - Nombre del usuario
 * @param {string} apellido - Apellido del usuario
 * @param {string} username - Username del usuario
 * @param {string} rol      - Rol del usuario
 */
function editarUsuario(id, nombre, apellido, username, rol) {
    document.getElementById('modal-usuario-titulo').textContent = 'Editar Usuario';
    document.getElementById('usuario-accion').value = 'actualizarUsuario';

    // Cargar datos del usuario en los campos del formulario
    document.getElementById('usuario-id').value        = id;
    document.getElementById('usuario-nombre').value    = nombre;
    document.getElementById('usuario-apellido').value  = apellido;
    document.getElementById('usuario-username').value  = username;
    document.getElementById('usuario-rol').value       = rol;

    // Limpiar el campo de contraseña (se deja vacío = no cambiar)
    document.getElementById('usuario-password').value  = '';

    // Mostrar el hint de "dejar vacío para no cambiar"
    const hint = document.getElementById('hint-password');
    if (hint) hint.style.display = 'block';

    abrirModal('modal-usuario');
}

/**
 * Limpia el formulario de usuario para crear uno nuevo.
 */
function nuevoUsuario() {
    document.getElementById('modal-usuario-titulo').textContent = 'Agregar Usuario';
    document.getElementById('usuario-accion').value = 'insertarUsuario';
    document.getElementById('form-usuario').reset();
    document.getElementById('usuario-id').value = '';

    // Ocultar el hint de contraseña al crear nuevo usuario
    const hint = document.getElementById('hint-password');
    if (hint) hint.style.display = 'none';

    abrirModal('modal-usuario');
}

/* ── SISTEMA DE TABS (REPORTES) ─────────────────────────────── */

/**
 * Activa una pestaña del sistema de tabs.
 * Oculta todas las demás y muestra solo el panel seleccionado.
 *
 * @param {string} idPanel - ID del panel de la pestaña a activar
 * @param {HTMLElement} btnActivo - Botón de la pestaña clicada
 */
function activarTab(idPanel, btnActivo) {
    // Desactivar todos los botones y paneles
    document.querySelectorAll('.tab-btn').forEach(function(btn) {
        btn.classList.remove('activo');
    });
    document.querySelectorAll('.tab-panel').forEach(function(panel) {
        panel.classList.remove('activo');
    });

    // Activar el botón y panel seleccionados
    if (btnActivo) btnActivo.classList.add('activo');
    const panel = document.getElementById(idPanel);
    if (panel) panel.classList.add('activo');
}

/* ── UTILIDADES DE FECHAS ───────────────────────────────────── */

/**
 * Retorna la fecha de hoy en formato YYYY-MM-DD.
 * Usado para establecer valores por defecto en campos de fecha.
 *
 * @returns {string} Fecha actual en formato YYYY-MM-DD
 */
function obtenerFechaHoy() {
    const hoy = new Date();
    const anio = hoy.getFullYear();
    const mes  = String(hoy.getMonth() + 1).padStart(2, '0');
    const dia  = String(hoy.getDate()).padStart(2, '0');
    return anio + '-' + mes + '-' + dia;
}

/**
 * Retorna una fecha futura en formato YYYY-MM-DD sumando N días a hoy.
 *
 * @param {number} dias - Número de días a agregar a la fecha actual
 * @returns {string} Fecha futura en formato YYYY-MM-DD
 */
function obtenerFechaEnDias(dias) {
    const fecha = new Date();
    fecha.setDate(fecha.getDate() + dias);
    const anio = fecha.getFullYear();
    const mes  = String(fecha.getMonth() + 1).padStart(2, '0');
    const dia  = String(fecha.getDate()).padStart(2, '0');
    return anio + '-' + mes + '-' + dia;
}

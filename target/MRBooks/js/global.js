/* 
 * To change this license header, choose License Headers in Project Properties.
 * To change this template file, choose Tools | Templates
 * and open the template in the editor.
 */

/* ============================================================
   global.js — MR Books
   Funciones compartidas por TODOS los módulos:
   - Sistema de modales (abrir, cerrar, confirmación)
   - Sistema de toasts (éxito, error, aviso)
   - Búsqueda en tiempo real sobre tablas
   - Confirmación de eliminación
   - Validaciones genéricas de formulario
   ============================================================ */

/* ── SISTEMA DE MODALES ─────────────────────────────────────── */

/**
 * Abre un modal por su ID, mostrando el overlay.
 * Bloquea el scroll del body mientras el modal está abierto.
 * @param {string} idModal - ID del elemento modal a mostrar
 */
function abrirModal(idModal) {
    const modal = document.getElementById(idModal);
    if (!modal) return;
    modal.style.display = 'flex';
    document.body.style.overflow = 'hidden'; // Bloquear scroll del fondo
}

/**
 * Cierra un modal por su ID y restaura el scroll del body.
 * @param {string} idModal - ID del elemento modal a cerrar
 */
function cerrarModal(idModal) {
    const modal = document.getElementById(idModal);
    if (!modal) return;
    modal.style.display = 'none';
    document.body.style.overflow = ''; // Restaurar scroll
}

/**
 * Cierra cualquier modal al hacer clic fuera de su contenido.
 * Se vincula automáticamente al cargar el DOM.
 */
document.addEventListener('click', function(e) {
    // Verificar si el clic fue directamente sobre el overlay (fondo)
    if (e.target.classList.contains('modal-overlay')) {
        e.target.style.display = 'none';
        document.body.style.overflow = '';
    }
});

/**
 * Cierra modales al presionar la tecla Escape.
 */
document.addEventListener('keydown', function(e) {
    if (e.key === 'Escape') {
        // Cerrar todos los modales abiertos
        document.querySelectorAll('.modal-overlay').forEach(function(m) {
            if (m.style.display === 'flex') {
                m.style.display = 'none';
                document.body.style.overflow = '';
            }
        });
    }
});

/* ── CONFIRMACIÓN DE ELIMINACIÓN ────────────────────────────── */

/**
 * Muestra el modal de confirmación antes de eliminar un registro.
 * Carga dinámicamente el formulario de eliminación del registro.
 *
 * @param {string} idFormEliminar - ID del formulario hidden de eliminación
 * @param {string} nombreEntidad  - Nombre del registro (para mostrar en el modal)
 */
function confirmarEliminacion(idFormEliminar, nombreEntidad) {
    const form = document.getElementById(idFormEliminar);
    if (!form) return;

    // Actualizar el mensaje del modal con el nombre de la entidad
    const msgEl = document.getElementById('confirmacion-nombre');
    if (msgEl) msgEl.textContent = '"' + nombreEntidad + '"';

    // Al confirmar, enviar el formulario de eliminación
    const btnConfirmar = document.getElementById('btn-confirmar-eliminar');
    if (btnConfirmar) {
        // Eliminar listeners anteriores para evitar doble envío
        const nuevoBtn = btnConfirmar.cloneNode(true);
        btnConfirmar.parentNode.replaceChild(nuevoBtn, btnConfirmar);
        nuevoBtn.addEventListener('click', function() {
            form.submit(); // Enviar el formulario de eliminación
        });
    }

    abrirModal('modal-confirmacion');
}

/* ── SISTEMA DE TOASTS ──────────────────────────────────────── */

/**
 * Muestra un toast de notificación en la esquina inferior derecha.
 * El toast desaparece automáticamente en 4 segundos.
 *
 * @param {string} tipo    - 'exito' | 'error' | 'aviso'
 * @param {string} mensaje - Texto a mostrar en el toast
 */
function mostrarToast(tipo, mensaje) {
    // Obtener o crear el contenedor de toasts
    let contenedor = document.getElementById('toast-contenedor');
    if (!contenedor) {
        contenedor = document.createElement('div');
        contenedor.id = 'toast-contenedor';
        contenedor.className = 'toast-container';
        document.body.appendChild(contenedor);
    }

    // Iconos según el tipo de toast
    const iconos = { exito: '✅', error: '❌', aviso: '⚠️' };

    // Crear el elemento toast
    const toast = document.createElement('div');
    toast.className = 'toast toast-' + tipo;
    toast.innerHTML =
        '<span class="toast-icon">' + (iconos[tipo] || 'ℹ️') + '</span>' +
        '<span>' + mensaje + '</span>' +
        '<button class="toast-cerrar" onclick="this.parentElement.remove()">✕</button>';

    contenedor.appendChild(toast);

    // Eliminar el toast automáticamente después de 4 segundos
    setTimeout(function() {
        if (toast.parentElement) toast.remove();
    }, 4000);
}

/**
 * Lee los atributos data-msg-exito y data-msg-error del body
 * y muestra el toast correspondiente al cargar la página.
 * Usado para mostrar mensajes del Servlet después de un redirect.
 */
function mostrarMensajesServlet() {
    const body = document.body;

    // Verificar si hay mensaje de éxito desde el Servlet
    const msgExito = body.getAttribute('data-msg-exito');
    if (msgExito && msgExito !== 'null' && msgExito !== '') {
        mostrarToast('exito', msgExito);
    }

    // Verificar si hay mensaje de error desde el Servlet
    const msgError = body.getAttribute('data-msg-error');
    if (msgError && msgError !== 'null' && msgError !== '') {
        mostrarToast('error', msgError);
    }
}

/* ── BÚSQUEDA EN TIEMPO REAL ────────────────────────────────── */

/**
 * Inicializa la búsqueda en tiempo real sobre una tabla.
 * Filtra las filas que contengan el texto buscado (insensible a mayúsculas).
 * Actualiza el contador de resultados si existe.
 *
 * @param {string} idInput   - ID del campo de búsqueda
 * @param {string} idTabla   - ID de la tabla de datos
 * @param {string} idContador - ID del span que muestra el conteo (opcional)
 */
function iniciarBusqueda(idInput, idTabla, idContador) {
    const input = document.getElementById(idInput);
    const tabla = document.getElementById(idTabla);
    if (!input || !tabla) return;

    input.addEventListener('input', function() {
        const texto = this.value.toLowerCase().trim();
        const filas = tabla.querySelectorAll('tbody tr');
        let visibles = 0;

        filas.forEach(function(fila) {
            // Obtener todo el texto de la fila y buscar la coincidencia
            const contenidoFila = fila.textContent.toLowerCase();
            const coincide = texto === '' || contenidoFila.includes(texto);
            fila.style.display = coincide ? '' : 'none';
            if (coincide) visibles++;
        });

        // Actualizar el contador si existe
        if (idContador) {
            const contador = document.getElementById(idContador);
            if (contador) {
                const total = filas.length;
                contador.textContent = texto === ''
                    ? total + ' registro' + (total !== 1 ? 's' : '')
                    : visibles + ' de ' + total + ' resultado' + (visibles !== 1 ? 's' : '');
            }
        }
    });
}

/* ── VALIDACIONES DE FORMULARIO ─────────────────────────────── */

/**
 * Valida que un campo no esté vacío.
 * Muestra estilo de error y retorna false si está vacío.
 *
 * @param {HTMLElement} campo - Elemento input o select a validar
 * @returns {boolean} true si el campo tiene valor
 */
function validarRequerido(campo) {
    if (!campo.value.trim()) {
        campo.classList.add('campo-invalido');
        return false;
    }
    campo.classList.remove('campo-invalido');
    return true;
}

/**
 * Valida el formato de una dirección de correo electrónico.
 *
 * @param {HTMLElement} campo - Input de email a validar
 * @returns {boolean} true si el email tiene formato válido
 */
function validarEmail(campo) {
    const regex = /^[^\s@]+@[^\s@]+\.[^\s@]+$/;
    if (!regex.test(campo.value.trim())) {
        campo.classList.add('campo-invalido');
        return false;
    }
    campo.classList.remove('campo-invalido');
    return true;
}

/**
 * Valida que la fecha de devolución esperada sea posterior a la de préstamo.
 *
 * @param {HTMLElement} campoInicio - Input de fecha de inicio
 * @param {HTMLElement} campoFin    - Input de fecha de fin
 * @returns {boolean} true si la fecha de fin es posterior
 */
function validarFechasPrestamo(campoInicio, campoFin) {
    if (!campoInicio.value || !campoFin.value) return true;
    const inicio = new Date(campoInicio.value);
    const fin    = new Date(campoFin.value);
    if (fin <= inicio) {
        campoFin.classList.add('campo-invalido');
        return false;
    }
    campoFin.classList.remove('campo-invalido');
    return true;
}

/**
 * Elimina el estilo de error de un campo cuando el usuario empieza a escribir.
 * Se llama con oninput en cada campo del formulario.
 *
 * @param {HTMLElement} campo - Campo que perdió el error
 */
function limpiarError(campo) {
    campo.classList.remove('campo-invalido');
}

/* ── INICIALIZACIÓN AL CARGAR LA PÁGINA ─────────────────────── */
document.addEventListener('DOMContentLoaded', function() {
    // Mostrar toasts de mensajes del Servlet (éxito/error)
    mostrarMensajesServlet();
});


/* 
 * To change this license header, choose License Headers in Project Properties.
 * To change this template file, choose Tools | Templates
 * and open the template in the editor.
 */
/* ============================================================
   dashboard.js — MR Books
   Lógica del layout principal post-login:
   - Colapso y expansión del sidebar
   - Marcado del ítem activo del menú
   - Reloj en tiempo real en la topbar
   - Confirmación de cierre de sesión
   ============================================================ */

/* ── SIDEBAR: COLAPSO Y EXPANSIÓN ───────────────────────────── */

/**
 * Alterna el estado colapsado/expandido del sidebar.
 * Persiste el estado en sessionStorage para mantenerlo entre páginas.
 */
function toggleSidebar() {
    const sidebar = document.getElementById('sidebar');
    if (!sidebar) return;

    // Alternar la clase 'colapsado' en el sidebar
    sidebar.classList.toggle('colapsado');

    // Guardar el estado en sessionStorage para recordarlo al navegar
    const estaColapsado = sidebar.classList.contains('colapsado');
    sessionStorage.setItem('sidebarColapsado', estaColapsado ? '1' : '0');
}

/**
 * Restaura el estado del sidebar al cargar la página.
 * Lee el estado guardado en sessionStorage.
 */
function restaurarEstadoSidebar() {
    const sidebar = document.getElementById('sidebar');
    if (!sidebar) return;

    // Si el sidebar estaba colapsado, aplicar la clase
    const estabaColapsado = sessionStorage.getItem('sidebarColapsado') === '1';
    if (estabaColapsado) {
        sidebar.classList.add('colapsado');
    }
}

/* ── ÍTEM ACTIVO DEL MENÚ ───────────────────────────────────── */

/**
 * Marca como activo el ítem del sidebar que corresponde a la URL actual.
 * Compara el href de cada ítem con la URL de la página actual.
 */
function marcarItemActivo() {
    const urlActual = window.location.pathname;
    const items = document.querySelectorAll('.sidebar-item');

    items.forEach(function(item) {
        const href = item.getAttribute('href');
        if (!href) return;

        // Verificar si el href coincide con la URL actual
        if (urlActual.includes(href) || href.includes(urlActual.split('/').pop())) {
            item.classList.add('activo');
        } else {
            item.classList.remove('activo');
        }
    });
}

/* ── RELOJ EN TIEMPO REAL ───────────────────────────────────── */

/**
 * Muestra el tiempo actual en la topbar y lo actualiza cada segundo.
 * Formato: "Lunes, 10 de marzo de 2025 — 14:30:55"
 */
function iniciarReloj() {
    const relojEl = document.getElementById('topbar-reloj');
    if (!relojEl) return;

    /**
     * Actualiza el texto del reloj con la fecha y hora actuales.
     */
    function actualizarReloj() {
        const ahora = new Date();

        // Opciones de formato para la fecha
        const opcionesFecha = {
            weekday: 'long',
            day: 'numeric',
            month: 'long',
            year: 'numeric'
        };

        // Obtener la fecha formateada en español
        const fecha = ahora.toLocaleDateString('es-EC', opcionesFecha);

        // Obtener la hora en formato HH:MM:SS
        const horas   = String(ahora.getHours()).padStart(2, '0');
        const minutos = String(ahora.getMinutes()).padStart(2, '0');
        const segundos = String(ahora.getSeconds()).padStart(2, '0');
        const hora = horas + ':' + minutos + ':' + segundos;

        // Capitalizar la primera letra de la fecha
        const fechaCap = fecha.charAt(0).toUpperCase() + fecha.slice(1);

        // Actualizar el elemento del reloj
        relojEl.textContent = fechaCap + ' — ' + hora;
    }

    actualizarReloj(); // Mostrar inmediatamente al cargar
    setInterval(actualizarReloj, 1000); // Actualizar cada segundo
}

/* ── CONFIRMACIÓN DE LOGOUT ─────────────────────────────────── */

/**
 * Muestra un diálogo de confirmación antes de cerrar sesión.
 * Si el usuario confirma, redirige al MainServlet con acción logout.
 */
function confirmarLogout() {
    const confirmado = confirm('¿Seguro que desea cerrar sesión?');
    if (confirmado) {
        // Enviar la petición de logout al Servlet
        var ctx = document.querySelector('meta[name="ctx"]') ? document.querySelector('meta[name="ctx"]').content : '/MRBooks';
        window.location.href = ctx + '/MainServlet?accion=logout';
    }
}

/* ── INICIALIZACIÓN AL CARGAR LA PÁGINA ─────────────────────── */
document.addEventListener('DOMContentLoaded', function() {

    // 1. Restaurar el estado del sidebar (colapsado o expandido)
    restaurarEstadoSidebar();

    // 2. Marcar el ítem activo en el menú lateral
    marcarItemActivo();

    // 3. Iniciar el reloj en tiempo real en la topbar
    iniciarReloj();

    // 4. Vincular el botón hamburguesa al toggle del sidebar
    const btnToggle = document.getElementById('btn-toggle-sidebar');
    if (btnToggle) {
        btnToggle.addEventListener('click', toggleSidebar);
    }
});
/* 
 * To change this license header, choose License Headers in Project Properties.
 * To change this template file, choose Tools | Templates
 * and open the template in the editor.
 */


/* ============================================================
   login.js — MR Books
   Lógica de la pantalla de login:
   - Toggle mostrar/ocultar contraseña
   - Validación del formulario antes de enviar
   - Contador regresivo de bloqueo de cuenta
   ============================================================ */

/* ── TOGGLE DE VISIBILIDAD DE CONTRASEÑA ────────────────────── */

/**
 * Alterna la visibilidad del campo de contraseña.
 * Cambia el tipo de input entre 'password' y 'text'.
 * Actualiza el ícono del botón (👁️ / 🙈).
 *
 * @param {string} idInput   - ID del input de contraseña
 * @param {string} idBoton   - ID del botón toggle
 */
function togglePassword(idInput, idBoton) {
    const input = document.getElementById(idInput);
    const boton = document.getElementById(idBoton);
    if (!input || !boton) return;

    if (input.type === 'password') {
        input.type = 'text';         // Mostrar la contraseña
        boton.textContent = '🙈';   // Cambiar ícono a "ocultar"
    } else {
        input.type = 'password';     // Ocultar la contraseña
        boton.textContent = '👁️';   // Cambiar ícono a "mostrar"
    }
}

/* ── VALIDACIÓN DEL FORMULARIO DE LOGIN ─────────────────────── */

/**
 * Valida el formulario de login antes de enviarlo.
 * Verifica que el username y la contraseña no estén vacíos.
 * Si hay errores, los muestra inline y cancela el envío.
 *
 * @returns {boolean} true si el formulario es válido
 */
function validarFormLogin() {
    const username  = document.getElementById('username');
    const password  = document.getElementById('password');
    let valido = true;

    // Validar que el username no esté vacío
    if (!username || !username.value.trim()) {
        marcarErrorCampo(username, 'El usuario es requerido');
        valido = false;
    } else {
        limpiarErrorCampo(username);
    }

    // Validar que la contraseña no esté vacía
    if (!password || !password.value.trim()) {
        marcarErrorCampo(password, 'La contraseña es requerida');
        valido = false;
    } else {
        limpiarErrorCampo(password);
    }

    return valido;
}

/**
 * Marca un campo con estilo de error y muestra un mensaje.
 *
 * @param {HTMLElement} campo   - Input a marcar como error
 * @param {string}      mensaje - Texto del mensaje de error
 */
function marcarErrorCampo(campo, mensaje) {
    if (!campo) return;
    campo.classList.add('campo-invalido');
    // Buscar o crear el elemento de mensaje de error debajo del campo
    let msg = campo.parentElement.nextElementSibling;
    if (!msg || !msg.classList.contains('campo-error-msg')) {
        msg = document.createElement('span');
        msg.className = 'campo-error-msg';
        msg.style.display = 'block';
        campo.parentElement.insertAdjacentElement('afterend', msg);
    }
    msg.textContent = mensaje;
    msg.style.display = 'block';
}

/**
 * Limpia el estilo de error de un campo.
 *
 * @param {HTMLElement} campo - Input a limpiar
 */
function limpiarErrorCampo(campo) {
    if (!campo) return;
    campo.classList.remove('campo-invalido');
    const msg = campo.parentElement.nextElementSibling;
    if (msg && msg.classList.contains('campo-error-msg')) {
        msg.style.display = 'none';
    }
}

/* ── CONTADOR REGRESIVO DE BLOQUEO ──────────────────────────── */

/**
 * Inicia el contador regresivo de bloqueo de cuenta.
 * Muestra la cuenta regresiva en segundos y deshabilita el formulario.
 * Cuando llega a 0, habilita el formulario nuevamente.
 *
 * @param {number} segundos - Segundos restantes de bloqueo
 */
function iniciarContadorBloqueo(segundos) {
    const contenedor = document.getElementById('bloqueo-contenedor');
    const contadorEl = document.getElementById('bloqueo-contador');
    const btnLogin   = document.getElementById('btn-login');
    const inputUser  = document.getElementById('username');
    const inputPass  = document.getElementById('password');

    if (!contenedor || !contadorEl) return;

    // Mostrar el contenedor del contador
    contenedor.style.display = 'block';

    // Deshabilitar el formulario durante el bloqueo
    if (btnLogin)   btnLogin.disabled  = true;
    if (inputUser)  inputUser.disabled = true;
    if (inputPass)  inputPass.disabled = true;

    let restantes = segundos;
    contadorEl.textContent = formatearTiempo(restantes);

    // Intervalo de 1 segundo para actualizar el contador
    const intervalo = setInterval(function() {
        restantes--;
        if (restantes <= 0) {
            // El bloqueo terminó — habilitar el formulario
            clearInterval(intervalo);
            contenedor.style.display = 'none';
            if (btnLogin)  btnLogin.disabled  = false;
            if (inputUser) inputUser.disabled = false;
            if (inputPass) inputPass.disabled = false;
            contadorEl.textContent = '0:00';
        } else {
            // Actualizar el texto del contador
            contadorEl.textContent = formatearTiempo(restantes);
        }
    }, 1000);
}

/**
 * Formatea los segundos como "M:SS" (ej: 4:55).
 *
 * @param {number} segundos - Total de segundos a formatear
 * @returns {string} Tiempo formateado como "M:SS"
 */
function formatearTiempo(segundos) {
    const min = Math.floor(segundos / 60);
    const seg = segundos % 60;
    return min + ':' + (seg < 10 ? '0' : '') + seg;
}

/* ── INICIALIZACIÓN AL CARGAR LA PÁGINA ─────────────────────── */
document.addEventListener('DOMContentLoaded', function() {

    // Enfocar automáticamente el campo de username al cargar la página
    const inputUsername = document.getElementById('username');
    if (inputUsername && !inputUsername.disabled) {
        inputUsername.focus();
    }

    // Limpiar errores al escribir en cualquier campo del formulario
    ['username', 'password'].forEach(function(id) {
        const campo = document.getElementById(id);
        if (campo) {
            campo.addEventListener('input', function() {
                limpiarErrorCampo(this);
            });
        }
    });

    // Manejar el envío del formulario de login con validación
    const formLogin = document.getElementById('form-login');
    if (formLogin) {
        formLogin.addEventListener('submit', function(e) {
            if (!validarFormLogin()) {
                e.preventDefault(); // Cancelar envío si hay errores
            }
        });
    }
});
